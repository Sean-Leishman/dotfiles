# Tmux

The config is `tmux/.tmux.conf`, and the prefix is `Ctrl-a`. Plugins are installed by TPM into `~/.tmux/plugins`:
`prefix I` installs, `prefix U` updates.

## Parts

[The installer](install.md#choosing-what-to-install) can leave out all but the first:

| Part | Adds | File |
|---|---|---|
| `tmux` | Keys, theme, project picker | `tmux/.tmux.conf` |
| `tmux-agents` | Sidebar, agent count in the status bar, `prefix a`, `e`, `R` and `B` | `tmux-agents/.config/tmux/agents.conf` |
| `tmux-restore` | Saving and restoring the layout, `prefix C-s` and `C-r` | `tmux-restore/.config/tmux/restore.conf` |
| `tmux-boot` | Starting tmux at boot; off unless named | `systemd/tmux-boot.service` |

To remove one later, run `stow -t ~ -D tmux-agents` in this repo, then restart tmux.

## Keys

| Key | Does |
|---|---|
| `prefix s` | Pick a project: one session per `~/Projects` folder, most recent first (`tmux-sessionizer`) |
| `prefix w` | Switch to a window in any session, the last one first and the rest by how often and how recently you used them ([tmux-windows](https://github.com/Sean-Leishman/tmux-windows)) |
| `prefix e` | Pick a running agent, those waiting on you first, then the ones on [other machines](ai.md#lanes). `free+bg`: you can talk to it, but its subagents or background commands are still running (`tmux-agents`) |
| `prefix a` | Open the agent sidebar or go to it; from inside it, go back to your pane. `q` in the sidebar closes it everywhere |
| `prefix R` | Review this pane's diff in tuicr; your comments are pasted back into the pane |
| `prefix c` | New window in the current folder |
| `prefix \|` / `prefix -` | Split side by side / one above the other, in the current folder |
| `prefix h j k l`, `prefix o` | Move between panes, skipping the sidebar |
| `prefix [` | Scroll and copy: `v` selects, `Ctrl-v` selects a block, `y` copies |
| `prefix C-s` / `prefix C-r` | Save / restore the layout by hand |
| `prefix r` | Reload the config and restart an open sidebar |
| `prefix A` | Answer what any Claude is asking, without leaving this pane: a number answers, `Enter` goes to its window. Needs brotty running |
| `prefix P` / `prefix B` | Vault project status / agent board; need the Nordorn vault and brotty repos |

Scrollback is 25,000 lines. Closing a session's last window goes to the last-used session instead of leaving tmux.

## Sidebar

agenmux lists every session, window and pane, with each agent's state. Settings: `tmux/.config/agenmux/config.toml`.
A Claude that is free while its subagents or background commands still run is a steady cyan `⠶`; it blinks green once they finish.

It is installed from a [private copy](https://github.com/Sean-Leishman/agenmux) with two patches, so the machine needs an SSH key on GitHub.
To take a new version of [the original](https://github.com/snirt/agenmux), run this in `~/.tmux/plugins/agenmux`, then `prefix r`, which rebuilds it:

`git pull --no-rebase https://github.com/snirt/agenmux master && git push`

Click a pane to jump to it, or a header to fold it. `Enter` jumps, `/` searches, `f` hides idle agents, `.` shows agents only, `oa` starts a [lane](ai.md#lanes), `?` lists the rest.

## After a restart

tmux-continuum saves the layout every 15 minutes while someone is attached, and `restore.conf` restores it when tmux starts.
Nothing comes back until you start tmux, unless the machine starts it at boot:

`./install.sh --only tmux-boot`

That also saves every 5 minutes with nobody attached, which a machine that runs [lanes](ai.md#lanes) for another one needs.

- Windows, panes and folders come back. Most programs don't, but agents do.
- After each save, `tmux-resurrect-agents` records the command that reopens each agent. Claude panes get their exact
  conversation. Codex and OpenCode panes get the latest one in their folder, so two in one folder reopen the same one.
- A turn that was running stops: tell the agent to continue.

To check that saves work, look for `claude --resume <id>` in `~/.local/share/tmux/resurrect/last`.

## If something's off

| Problem | Fix |
|---|---|
| Sidebar keys fail with "returned 1" | `prefix r` |
| No new files in `~/.local/share/tmux/resurrect` | `tmux show -gv status-right` should mention `continuum_save`; if not, `prefix r` |
| A new sidebar setting has no effect | `~/.tmux/plugins/agenmux/target/release/agenmux config reload` |
