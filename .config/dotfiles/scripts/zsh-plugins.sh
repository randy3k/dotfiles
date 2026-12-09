#!/usr/bin/env bash
set -euo pipefail

install_or_update() {
    local repo="$1"
    local dest="$2"
    if [[ -d "$dest/.git" ]]; then
        echo "Updating $dest..."
        git -C "$dest" pull --ff-only
    else
        echo "Cloning $repo -> $dest..."
        git clone --depth=1 "$repo" "$dest"
    fi
}

install_or_update https://github.com/esc/conda-zsh-completion "$HOME/.zsh-conda-completion"
install_or_update https://github.com/zsh-users/zsh-history-substring-search "$HOME/.zsh-history-substring-search"
install_or_update https://github.com/zsh-users/zsh-syntax-highlighting "$HOME/.zsh-syntax-highlighting"
