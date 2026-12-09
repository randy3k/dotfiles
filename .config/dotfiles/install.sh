#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"
REPO_SSH="${DOTFILES_REPO_SSH:-git@github.com:randy3k/dotfiles.git}"
REPO_HTTPS="${DOTFILES_REPO_HTTPS:-https://github.com/randy3k/dotfiles.git}"
BRANCH="${DOTFILES_BRANCH:-master}"

PROFILE=""
TRANSPORT=""
ASSUME_YES=0

usage() {
    cat <<'EOF'
Usage: install.sh [options]

Options:
  --profile <full|devbook>  Sparse-checkout profile (default: full on macOS, devbook on Linux)
  --ssh                     Force SSH remote URL
  --https                   Force HTTPS remote URL
  -y, --yes                 Non-interactive mode (accept defaults)
  -h, --help                Show this help
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --profile)
            PROFILE="${2:?--profile requires a value}"
            shift 2
            ;;
        --ssh)
            TRANSPORT="ssh"
            shift
            ;;
        --https)
            TRANSPORT="https"
            shift
            ;;
        -y|--yes)
            ASSUME_YES=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            usage >&2
            exit 1
            ;;
    esac
done

if ! command -v git >/dev/null 2>&1; then
    echo "Error: git is required. Please install git and re-run." >&2
    exit 1
fi

default_profile() {
    if [[ "$(uname -s)" == "Darwin" ]]; then
        echo "full"
    else
        echo "devbook"
    fi
}

if [[ -z "$PROFILE" ]]; then
    PROFILE="$(default_profile)"
    if [[ "$ASSUME_YES" -eq 0 && -t 0 ]]; then
        read -r -p "Select dotfiles profile [full/devbook] (default: $PROFILE): " reply
        if [[ -n "$reply" ]]; then
            PROFILE="$reply"
        fi
    fi
fi

if [[ "$PROFILE" != "full" && "$PROFILE" != "devbook" ]]; then
    echo "Error: invalid profile '$PROFILE' (expected 'full' or 'devbook')." >&2
    exit 1
fi

detect_repo_url() {
    if [[ "$TRANSPORT" == "ssh" ]]; then
        echo "$REPO_SSH"
        return
    elif [[ "$TRANSPORT" == "https" ]]; then
        echo "$REPO_HTTPS"
        return
    fi

    # Verify actual GitHub SSH auth rather than guessing from $SSH_AUTH_SOCK.
    local ssh_out=""
    ssh_out="$(ssh -o BatchMode=yes -o ConnectTimeout=5 -T git@github.com 2>&1 || true)"
    if [[ "$ssh_out" == *"successfully authenticated"* ]]; then
        echo "$REPO_SSH"
    else
        echo "$REPO_HTTPS"
    fi
}

dot_git() {
    git --git-dir="$DOTFILES_DIR" --work-tree="$HOME" "$@"
}

FRESH_CLONE=0
if [[ -d "$DOTFILES_DIR" ]]; then
    echo "Existing bare repo found at $DOTFILES_DIR; updating..."
else
    FRESH_CLONE=1
    REPO_URL="$(detect_repo_url)"
    echo "Cloning dotfiles from $REPO_URL into $DOTFILES_DIR..."
    git clone --bare "$REPO_URL" "$DOTFILES_DIR"
fi

# Configure bare-repo plumbing properly so dot pull / dot st / origin/master all work.
dot_git config --local status.showUntrackedFiles no
dot_git config --local pull.rebase true
dot_git config --local core.sparseCheckout true
dot_git config --local core.sparseCheckoutCone false
dot_git config --local remote.origin.fetch "+refs/heads/*:refs/remotes/origin/*"
dot_git config --local dotfiles.profile "$PROFILE"

echo "Fetching origin..."
dot_git fetch origin

# Write sparse-checkout directly from origin/$BRANCH (works before initial checkout).
mkdir -p "$DOTFILES_DIR/info"
rm -f "$DOTFILES_DIR/info/sparse-checkout"
if ! dot_git show "origin/$BRANCH:.config/dotfiles/profiles/$PROFILE" > "$DOTFILES_DIR/info/sparse-checkout"; then
    echo "Error: profile '$PROFILE' not found on origin/$BRANCH." >&2
    exit 1
fi

backup_sparse_conflicts() {
    local tmp_idx
    tmp_idx="$(mktemp)"
    rm -f "$tmp_idx"
    trap 'rm -f "$tmp_idx"' RETURN

    local empty_tree
    empty_tree="$(git hash-object -t tree /dev/null)"
    GIT_INDEX_FILE="$tmp_idx" dot_git read-tree -m "$empty_tree" "origin/$BRANCH"

    local backup_dir="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
    local backed_up=0
    while IFS= read -r rel; do
        if [[ -e "$HOME/$rel" || -L "$HOME/$rel" ]]; then
            if [[ "$backed_up" -eq 0 ]]; then
                echo "Backing up conflicting pre-existing files to $backup_dir..."
            fi
            mkdir -p "$backup_dir/$(dirname "$rel")"
            mv "$HOME/$rel" "$backup_dir/$rel"
            echo "  backed up $rel"
            backed_up=1
        fi
    done < <(cd "$HOME" && GIT_INDEX_FILE="$tmp_idx" dot_git ls-files -v | sed -n 's/^H //p')
}

if [[ "$FRESH_CLONE" -eq 1 ]]; then
    echo "Checking out '$BRANCH' with profile '$PROFILE'..."
    backup_sparse_conflicts
    dot_git checkout -f -B "$BRANCH" "origin/$BRANCH"
else
    echo "Applying profile '$PROFILE' to existing checkout..."
    (cd "$HOME" && dot_git read-tree -mu HEAD)
fi
dot_git branch --set-upstream-to="origin/$BRANCH" "$BRANCH" >/dev/null

echo "Wiring host shell entrypoints..."
bash "$HOME/.config/dotfiles/profile_init.sh"

echo ""
echo "Done! Dotfiles installed with profile '$PROFILE'."
echo "  - Run 'dot doctor' to verify setup."
if [[ ! -f "$HOME/.gitlocal" ]]; then
    echo "  - Tip: create ~/.gitlocal from ~/.config/dotfiles/templates/ for machine-local git settings (signing key, credentials)."
fi
echo "  - Start a new shell or run: source ~/.profile"
