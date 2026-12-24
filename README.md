# .dotfiles

My Linux setup: Zsh, Neovim, tmux, AI coding agents and a Hyprland desktop. GNU Stow links it into place, and one installer sets up the rest.

| Part | What it covers |
|---|---|
| [Shell](docs/shell.md) | Zsh, git, jj, command-line tools |
| [Neovim](docs/nvim.md) | Keys, plugins, Vim reminders |
| [Tmux](docs/tmux.md) | Keys, agent sidebar, save and restore |
| [AI](docs/ai.md) | Claude Code, Codex, lanes, skills, guardrails |
| [Desktop](docs/desktop.md) | Hyprland, bar, launchers, keyboard, VS Code |
| [Installer](docs/install.md) | What it does, and how to leave things out |

Decisions and hard-won facts are in [Notes.md](Notes.md).

## Quick start

You need `git` and Fedora, or Debian/Ubuntu on a best-effort basis.

```bash
git clone --recursive https://github.com/Sean-Leishman/dotfiles.git
cd dotfiles
./install.sh            # add --server for a machine with no desktop
```

The Neovim config is a submodule. If you cloned without `--recursive`, run `git submodule update --init --recursive`.

## Layout

Each top-level folder such as `zsh/` or `tmux/` is a Stow package whose contents mirror your home folder. `packages/` lists what to
install, and `bin/.local/scripts/` holds scripts that end up on `$PATH`.
