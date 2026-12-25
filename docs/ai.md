# AI agents

Claude Code and Codex run in ordinary tmux panes. The sidebar, pickers, review key, and what comes back after a restart
are in [tmux.md](tmux.md).

## Which way to work

Size decides. Take the first row that fits:

| The work | What to do |
|---|---|
| A question | Ask in any session. `/how` explains how code works; `/why` finds the reason behind it |
| A change you could read in one message | Ask in any session |
| One piece you'd review on its own | Give it a lane: a card on the [Agent Board](#the-agent-board), or `agent-lane new` |
| Several pieces, all known now | Ask Claude to "split this into lanes" |
| A list of tasks to get through over days | Start a [meta thread](#meta-thread) |

Not sure? `/playbook <task>` picks for you and gives the steps. `/plan-work` plans before anything is built, and `/catch-up`
says where a project stands.

A *lane* is one agent with its own checkout and tmux window, so several can work on one repo at once.

## Meta thread

A Claude session that runs the lanes for you, so you talk to it and not to each agent. It takes tasks from `Todo.md` in
batches you approve, keeps two lanes working, checks what they did, and brings you the decisions. Each morning it also looks
for new failures and issues, and starts on bugs it can reproduce without asking. Nothing merges until you accept it.

### Start one

Lanes start from the repo's last commit, so first check that:

- the main checkout is up to date, with nothing uncommitted that a lane would need;
- `AGENTS.md` has a `## How to verify` section, and `Todo.md` has tasks an agent could prove done.

Then open the project (`prefix s`) and run:

```
claude --name meta --autocompact 200k "be the meta thread for this project"
```

It proposes up to 6 tasks, each with a short name such as `ruck-fix`, and starts when you say go. The lane and its card use the
same name. Its window moves to the `<repo> lanes` session, next to its lanes, which are called `meta: <lane>`.

A project can have two if each has its own area: `"be the meta thread for this project's animation"`.

### Answer it

`/decide` gives you a menu of what's finished and what to start next. Or say it:

| You say | It does |
|---|---|
| "accept ruck-fix" | Merges the lane into the main checkout, runs the checks there, removes the lane, ticks the task and moves the card to Done. Doesn't push |
| "redo ruck-fix: why" | Sends your words to the same agent, which carries on in the same lane |
| "drop ruck-fix" | Throws the lane and its card away. If there's unmerged work, it says what and asks first |
| "finish what's running, then stop" | Starts nothing new |

If a lane asks a question, answer it with `prefix A` in tmux or at the top of brotty's page: the meta thread won't answer for you.
`/decide` works in any other project session too. There, the tasks you pick become Queued cards.

### Keep its context small

What matters is on the board and in the lanes, so the conversation can be thrown away.

- **`--autocompact 200k`** makes Claude summarise at 200,000 tokens. The default can be about 400,000.
  After a restart, type `/autocompact 200k`, because the tmux restore reopens the conversation without the option.
- **`/clear` after each batch**, then "be the meta thread for this project" again. It picks up from the board. Running lanes aren't affected.
- **Ask elsewhere.** Use another session for how and why questions, and for pasting logs. Tell the meta thread only what changes a task.
- **`/context`** shows how full it is.

## The Agent Board

One card per piece of agent work, across every project. `Todo.md` lists what a project could do; the board shows what agents
are doing and what's waiting on you. It is one file in the vault, `08 Trackers/Agent Board.md`, shown in Obsidian, in
tmux (`prefix B`) and on brotty's home page on the phone.

| Column | How cards get there |
|---|---|
| Queued | You add them: **+ Card** on the phone, or a line in the file: `- [ ] **<project>** — <name>: <task>` |
| Running, Needs you, Review | They follow the agent's session. A meta thread's cards reach Review only after it has checked the work |
| Done | You tick them, or the meta thread does when you accept |

- **Start a card** with ▶ Start on the phone, or `Enter` in `prefix B`. It opens in a lane named after the task's first four words,
  or in the project's folder if that has no repo.
  A meta thread starts its own cards. On any later card, `Enter` goes to its session.
- **✓ Done only moves the card.** It doesn't merge. For that, use `/decide`, or merge it yourself and run `agent-lane done`.

## Lanes

A lane is one piece of work you could review and merge on its own. Lanes open in the `<repo> lanes` tmux session, so the sidebar
lists them apart from the sessions you start yourself. Run these inside tmux, from the repo or any of its lanes:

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

### On another machine

Put `--on <ssh host>:<repo>` first, for example `agent-lane --on seanleishman@pop-os:Projects/Rugby new ruck-fix claude`.
The repo path is relative to the home folder there. The lane opens in a `<repo> lanes` tmux session there (`tmux attach -t '<repo> lanes'`)
and keeps running if the connection drops. The machine needs tmux, a signed-in agent, and agenmux built in `~/.tmux/plugins/agenmux`.
`agent-lane` itself is sent each time.

`prefix e` lists the agents there too, including ones started by hand, and opens the one you pick over ssh. Leave it with `Ctrl-a Ctrl-a d`.

### Good to know

- **Where:** `~/Projects/.worktrees/<repo>/<lane>`: a jj workspace if the repo uses jj, else a git worktree on a branch named after the lane.
- **What's in it:** tracked files as of the last commit. Uncommitted changes, `.env`, `.vault` and installed packages stay in the main checkout.
- **Closing the window** or quitting the agent keeps the checkout. `agent-lane new` on the same lane goes back in with a new conversation; `claude --resume` in the folder reopens the old one.
- **`done` refuses** if an agent is still working, if there are uncommitted edits, or if the lane has work that isn't in what the main checkout has checked out. A squash merge counts as unmerged. Ignored files in the lane are deleted.
- **Dropping work** is by hand. git: `git worktree remove --force <dir>` and `git branch -D <lane>`. jj: `jj workspace forget <lane>`, then delete the folder.
- **Merging and pushing:** lanes started from the board, or by a session that splits work into lanes, are told to commit and not to merge or push. Say so yourself in the prompt when you start one by hand.
- **First lane in a repo:** Claude and Codex each ask once whether you trust it.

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
| `bin/.local/scripts/agent-lane` | `~/.local/scripts/` | Lanes. A link: it and the `lanes` skill live in `~/Projects/brotty` |
| `bin/.local/scripts/tuicr-popup` | `~/.local/scripts/` | Diff review. Also a link into `~/Projects/brotty` |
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

Lanes and diff review also need brotty cloned to `~/Projects/brotty`.

If `/tuicr` is unknown in Claude, run `claude plugin install tuicr@dotfiles --scope user`.

Tests: `python3 bin/.local/scripts/test_agent_guard.py`; the lanes' are in brotty (`python3 bin/test_agent_lane.py`).
