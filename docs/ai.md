# AI agents

Claude Code and Codex run in ordinary tmux panes. *Lanes* let several work on one repo at once. The sidebar, pickers, review key,
and what comes back after a restart are in [tmux.md](tmux.md).

## Lanes

A lane is one piece of work you could review and merge on its own: one agent, one checkout, one tmux window in
the `<repo> lanes` session, so the sidebar lists lanes apart from the sessions you start yourself. Ask Claude to "split this into lanes" and the `lanes` skill makes that session the
orchestrator: it proposes the split, waits for your go, briefs each lane and checks the diffs.

To keep a project moving, ask for a "meta thread": it works through batches of `Todo.md` tasks you approve, two lanes at a
time, and keeps each one on the Agent Board (`prefix B`), where you see what needs you. Each morning it also looks for new failures and issues, and
starts on the bugs without asking. Nothing merges until you answer "accept ruck-fix"; "redo ruck-fix: why" sends it back.
The meta thread's window moves in with its lanes, and Claude lanes it starts are called `meta: <lane>`. A project can have two, each with its own area.

### Starting a meta thread

One per project, for a project with a list of tasks to get through. First check that the repo is ready, because lanes start from its last commit:

- the main checkout is up to date, with nothing uncommitted that a lane would need;
- `AGENTS.md` has a `## How to verify` section, and `Todo.md` has tasks an agent could prove done.

Then open the project (`prefix s`) and run:

```
claude --name meta --autocompact 200k "be the meta thread for this project"
```

For one of two, add the area: `"be the meta thread for this project's animation"`. It proposes a batch of tasks, each with a short name such as `ruck-fix`, and starts when you say go. The name is also the lane's, so the sidebar and the board show it.
To stop, say "finish what's running, then stop". In between, type `/pick-next` for a menu of what's finished and what to start next. Or answer in words:

| You say | It does |
|---|---|
| "accept ruck-fix" | Merges the lane into the main checkout, runs the checks there, removes the lane, ticks the task and moves the card to Done. Doesn't push |
| "redo ruck-fix: why" | Sends your words to the same agent, which carries on in the same lane |
| "drop ruck-fix" | Throws the lane and its card away. If there's unmerged work, it says what and asks first |

### Keeping its context small

What matters is on the Agent Board and in the lanes, so the conversation can be thrown away.

- **`--autocompact 200k`** makes Claude summarise at 200,000 tokens. The default can be about 400,000.
  After a restart, type `/autocompact 200k`, because the tmux restore reopens the conversation without the option.
- **`/clear` after each batch**, then "be the meta thread for this project" again. It picks up from the board. Running lanes aren't affected.
- **Ask elsewhere.** Open another session for how and why questions, and for pasting logs. Tell the meta thread only what changes a task.
- **`/context`** shows how full it is.

It is told to do its part: read diffs and logs through subagents, and write what you say about a task on its card.

### Lanes by hand


| Command | Does |
|---|---|
| `agent-lane` | Asks for a name and an agent, then goes to the lane (the sidebar's `oa`) |
| `agent-lane new <lane> <claude\|codex> [prompt]` | Starts a lane. On an existing lane, the new agent takes over the same files |
| `agent-lane send <lane> <message>` | Types a message to the lane's agent. Refuses if the agent is asking a question |
| `agent-lane show <lane>` | The lane's state and screen right now |
| `agent-lane wait <lane>...` | Returns when one of them stops working, with its state and screen |
| `agent-lane done <lane>` | After the merge: removes the checkout and its git branch, and closes the lane's agents |
| `agent-lane meta [area]` | Run by an orchestrator: marks it as one, for the whole repo or an area, and moves its window in with the lanes |
| `agent-lane list` | Every lane started from this machine and not done, on any machine, with its state. Works from any folder |

Run these inside tmux, from the repo or any of its lanes.

**On another machine:** put `--on <ssh host>:<repo>` first, for example `agent-lane --on seanleishman@pop-os:Projects/Rugby new ruck-fix claude`.
The repo path is relative to the home folder there. The lane opens in a `<repo> lanes` tmux session there (`tmux attach -t '<repo> lanes'`)
and keeps running if the connection drops. The machine needs tmux, a signed-in agent, and agenmux built in `~/.tmux/plugins/agenmux`.
`agent-lane` itself is sent each time.
`prefix e` lists the agents there too, including ones started by hand, and opens the one you pick over ssh. Leave it with `Ctrl-a Ctrl-a d`.

- **Where:** `~/Projects/.worktrees/<repo>/<lane>`: a jj workspace if the repo uses jj, else a git worktree on a branch named after the lane.
- **What's in it:** tracked files as of the last commit. Uncommitted changes, `.env`, `.vault` and installed packages stay in the main checkout.
- **Closing the window** or quitting the agent keeps the checkout. `agent-lane new` on the same lane goes back in with a new conversation; `claude --resume` in the folder reopens the old one.
- **`done` refuses** if an agent is still working, if there are uncommitted edits, or if the lane has work that isn't in what the main checkout has checked out. A squash merge counts as unmerged. Ignored files in the lane are deleted.
- **Dropping work** is by hand. git: `git worktree remove --force <dir>` and `git branch -D <lane>`. jj: `jj workspace forget <lane>`, then delete the folder.
- **First lane in a repo:** Claude and Codex each ask once whether you trust it.

`/pick-next` works in any project session. Outside a meta thread, the tasks you pick go on the Agent Board, where you start them.

## What's kept

| What | Where |
|---|---|
| Which lanes were started and closed, when, and the prompt | `~/.local/state/agent-lanes.tsv`, on the machine that started them |
| Files and branches | The lane's checkout, and the repo |
| Conversations | `~/.claude` and `~/.codex`. Claude deletes them after `cleanupPeriodDays` (30 unless set in `~/.claude/settings.json`) |
| Which conversation goes in which window | The [tmux save](tmux.md#after-a-restart) |

## Files

Everything is stowed from this repo unless it says otherwise.

| In this repo | Live at | Configures |
|---|---|---|
| `bin/.local/scripts/agent-lane` | `~/.local/scripts/` | Lanes |
| `bin/.local/scripts/tuicr-popup` | `~/.local/scripts/` | Diff review |
| `bin/.local/scripts/agent-guard` | `~/.local/scripts/` | Claude hook: blocks or asks before destructive shell commands |
| `codex/.codex/rules/guard.rules` | `~/.codex/rules/` | The same guard for Codex, by command prefix only |
| `claude/.claude/CLAUDE.md` | `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md` | Rules for every agent in every project |
| `claude/.claude/skills/` | `~/.claude/skills/` | Skills for Claude |
| `agents/.agents/skills/` | `~/.agents/skills/` | Links to the skills that other agents may use too |
| `claude/.claude/skills/reviewers.md` | same folder | Which model reviews which: change it here only |
| `claude-plugins/` | installed as `<name>@dotfiles` | `tuicr` (the `/tuicr` command) and `diff-budget` (flags oversized diffs) |
| `tuicr/.config/tuicr/config.toml` | `~/.config/tuicr/` | Review theme |
| not in the repo | `~/.claude/settings.json` | Claude rewrites this file, so `install.sh` merges in its part: fullscreen, no AI attribution, the guard hook |
| not in the repo | `~/.codex/config.toml` | Codex model and trusted folders |

`eod` and `night-shift` run agents unattended from cron. Each script's header explains it.

## New machine

`./install.sh` links the files, installs the tmux plugins and Claude plugins, and merges the Claude settings. By hand:

1. Install and sign in to `claude` and `codex` first, or the Claude and Codex steps are skipped.
2. Set `cleanupPeriodDays` in `~/.claude/settings.json` if 30 days is wrong.
3. Add the cron lines: `0 1 * * 1-5 $HOME/.local/scripts/eod` and `0 2 * * * . $HOME/.profile; $HOME/.local/scripts/night-shift`.

If `/tuicr` is unknown in Claude, run `claude plugin install tuicr@dotfiles --scope user`.

Tests: `python3 bin/.local/scripts/test_agent_lane.py` and `python3 bin/.local/scripts/test_agent_guard.py`.
