#!/usr/bin/env bash
set -euo pipefail

# Idempotently wire host-owned shell entrypoints to shared dotfiles modules.
# Host-owned files (~/.profile, ~/.bash_profile, ~/.bashrc) are intentionally
# NOT tracked in dotfiles.git so devbook/OS customizations are preserved.

# ~/.profile (POSIX sh compatible)
touch "$HOME/.profile"

if ! grep -Fq '$HOME/.local/bin' "$HOME/.profile"; then
    cat >> "$HOME/.profile" <<'EOF'

case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) [ -d "$HOME/.local/bin" ] && export PATH="$HOME/.local/bin:$PATH" ;;
esac
EOF
fi

if ! grep -Fq '.profile.d/init.sh' "$HOME/.profile"; then
    cat >> "$HOME/.profile" <<'EOF'

if [ -f "$HOME/.profile.d/init.sh" ]; then
    . "$HOME/.profile.d/init.sh"
fi
EOF
fi

if ! grep -Fq '.profile.local' "$HOME/.profile"; then
    cat >> "$HOME/.profile" <<'EOF'

if [ -f "$HOME/.profile.local" ]; then
    . "$HOME/.profile.local"
fi
EOF
fi

# ~/.bash_profile
touch "$HOME/.bash_profile"

if ! grep -Fq '.profile' "$HOME/.bash_profile"; then
    cat >> "$HOME/.bash_profile" <<'EOF'

if [ -f "$HOME/.profile" ]; then
    . "$HOME/.profile"
fi
EOF
fi

if ! grep -Fq '.bashrc' "$HOME/.bash_profile"; then
    cat >> "$HOME/.bash_profile" <<'EOF'

if [ -f "$HOME/.bashrc" ]; then
    . "$HOME/.bashrc"
fi
EOF
fi

# ~/.bashrc
touch "$HOME/.bashrc"

if ! grep -Fq '.bashrc.d/init.bashrc' "$HOME/.bashrc"; then
    cat >> "$HOME/.bashrc" <<'EOF'

if [ -f "$HOME/.bashrc.d/init.bashrc" ]; then
    . "$HOME/.bashrc.d/init.bashrc"
fi
EOF
fi
