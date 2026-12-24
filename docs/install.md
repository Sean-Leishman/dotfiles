# Installer

`./install.sh` is safe to run again. In order, it:

1. Installs the packages in `packages/<distro>.txt`. Fedora is tested; Debian and Ubuntu are best effort.
2. Installs Nerd Fonts, the Neovim submodule, Oh My Zsh, oh-my-posh and uv.
3. Links every config folder into your home folder with GNU Stow. Real files in the way are moved to `~/.dotfiles-backup-<time>/`.
4. Installs the tmux plugins and the Claude Code plugins, and merges a few Claude settings.
5. Installs the Flatpak apps, the Rust tools in `packages/cargo.txt`, Tailscale and wallpapers.

## Choosing what to install

Everything belongs to a part: `packages`, `fonts`, `shell`, `nvim`, `tmux`, `tmux-agents`, `tmux-restore`, `agents`, `desktop`, `rust`,
`tailscale`, and `tmux-boot`, which is off unless you name it. `./install.sh --help` says what each one covers.

| Use | Effect |
|---|---|
| `./install.sh --server` | No desktop, fonts, Flatpaks, Rust tools or wallpapers |
| `./install.sh --only tmux,nvim` | Just these parts. Without `packages` or `tailscale` it never asks for sudo |
| `./install.sh --skip rust,desktop` | Everything but these. It doesn't remove what an earlier run installed |
| `./install.sh --server --with tmux-boot` | Adds a part to the usual set |
| `STOW_FOLDERS=bash,nvim ./install.sh` | Links only these folders. Packages and tools are still installed |
| `NERD_FONTS=Iosevka` / `SKIP_NERD_FONTS=1` | Choose the fonts / skip them |
| `SKIP_TAILSCALE=1` | Skip Tailscale |

## By hand afterwards

1. `chsh -s "$(command -v zsh)"`, then log in again. On a desktop, pick the Hyprland session.
2. `sudo tailscale up`.
3. Agents: see [New machine](ai.md#new-machine).

`./test-install.sh` checks the linking step and the options in a temporary home.
