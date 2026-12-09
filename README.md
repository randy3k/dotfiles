# dotfiles

Unified personal dotfiles and server/devbox bootstrap (bare git repo in `~/.dotfiles` with a safe `~/.local/bin/dot` wrapper).

## Install / Bootstrap

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/randy3k/dotfiles/master/.config/dotfiles/install.sh)
```

Options:
- `--profile macos` (default on macOS) or `--profile devbox` (default on Linux)
- `--ssh` or `--https` (auto-detected by default)
- `-y` / `--yes` for non-interactive install

## Usage

```bash
dot st                        # status of tracked dotfiles
dot pull                      # pull updates (rebase enabled)
dot doctor                    # verify repo config, tracking branch, and host hooks
dot profile [--list | <name>] # show, list, or switch sparse-checkout profile
dot run --list                # list setup scripts in ~/.config/dotfiles/scripts/
dot run --cat zsh-plugins     # inspect a setup script
dot run zsh-plugins           # run a setup script
dot help                      # show custom subcommands and blocked commands
```

### Design Notes

- Host-owned entrypoints (`~/.bashrc`, `~/.bash_profile`, `~/.profile`) and machine-local configs (`~/.gitlocal`, `~/.gnupg`, `~/.profile.local`, `~/.zshrc.local`, `~/.aliases.local`) are **untracked** so OS/devbox customizations are never overwritten or deleted.
- Shared modules live in `~/.bashrc.d/`, `~/.profile.d/`, `~/.aliases`, `~/.zshrc`, `~/.gitconfig`, etc.
- `~/.local/bin/dot` blocks `$HOME`-destructive git commands (`cl`/`clean`, `qc`/`qf`, `add -A`, `undo`/`reset --hard`).

Credit: inspired by https://www.atlassian.com/git/tutorials/dotfiles
