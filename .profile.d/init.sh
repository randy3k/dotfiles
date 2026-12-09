# Shared login-shell environment (POSIX sh compatible, OS-guarded).
# Sourced by host-owned ~/.profile. Put machine-only overrides in ~/.profile.local.

if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

[ -d "$HOME/.cargo/bin" ] && export PATH="$HOME/.cargo/bin:$PATH"
[ -d "/opt/local/bin" ] && export PATH="/opt/local/bin:$PATH"

case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) [ -d "$HOME/.local/bin" ] && export PATH="$HOME/.local/bin:$PATH" ;;
esac

# EDITOR
if command -v nvim >/dev/null 2>&1; then
    export GIT_EDITOR='nvim'
elif command -v vim >/dev/null 2>&1; then
    export GIT_EDITOR='vim'
fi

# GitHub token (only export if authenticated)
if command -v gh >/dev/null 2>&1; then
    _gh_token="$(gh auth token 2>/dev/null || true)"
    if [ -n "$_gh_token" ]; then
        export GITHUB_TOKEN="$_gh_token"
    fi
    unset _gh_token
fi
