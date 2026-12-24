# Shell, git and command-line tools

## Zsh

`zsh/.zshrc` uses Oh My Zsh with autosuggestions, syntax highlighting and history search, and an oh-my-posh prompt
(`oh-my-posh/.config/oh-my-posh/stelbent.minimal.time.json`). A plain text console gets a simple prompt, since it has no icons.

| Key or command | Does |
|---|---|
| `Ctrl-r` | Search history (atuin) |
| `Up` / `Down` | History entries that contain what you've typed |
| `Ctrl-t` / `Alt-c` | Pick a file to insert / a folder to go to (fzf) |
| `z <name>` | Go to a folder you've used before (zoxide) |
| `ff` | Pick a file, with a preview |
| `y` | File manager (yazi); quitting leaves you in its folder |
| `fkill` | Pick processes to kill; `Tab` marks several |
| `lg` | lazygit |

These replace a standard command when they're installed: `ls` (eza), `cat` (bat), `top` (btop), `du` (dust), `df` (duf).
`lt` shows a tree and `pps` searches processes.

## Git and jj

- Diffs go through delta in both.
- `git/.config/git/hooks/` applies to every repo. It runs the repo's own hooks first, then rejects commit messages with AI
  attribution. A repo can opt out: `git config hooks.allowAiAttribution true`.
- `jj` on its own shows the log. `jj l`, `jj d` and `jj s` are log, diff and status.

## Your own scripts

Executables in `bin/.local/scripts/` are on `$PATH`.

## GDB

`gdb/.gdbinit` is [gdb-dashboard](https://github.com/cyrus-and/gdb-dashboard).
