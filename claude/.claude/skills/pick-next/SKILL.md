---
name: pick-next
description: "A menu of what's waiting on the user and what to start next: accept, change or drop finished tasks, then choose the next ones. Use for /pick-next, in a meta thread or any project session."
disable-model-invocation: true
---

# Pick next

Ask with the AskUserQuestion tool, never as a list to answer in text. The user may be on a phone, seeing only the menu, so each question must make sense alone.

`board` is `python3 ~/Projects/brotty/gateway/board.py`. Alone, it prints every project's cards; use this project's. A name in brackets after a card is the orchestrator that owns it. `tmux show -pqv -t "$TMUX_PANE" @meta` prints this session's name if it is one. Cards owned by another orchestrator aren't yours: say in one line which are waiting there, and leave them out.

1. **Finished: the cards in Review.** One question each, up to 4 at a time. Say the task's name, what it did, whether its checks passed and what needs deciding. End with "To send it back, type what to change." Options: **Accept**, **Drop**, **Leave for now**. Put Accept first and mark it recommended only if the checks passed.
2. **Stuck: the cards in Needs you.** Not a menu, because only the user answers a lane's question, in its own window. Say in one line which lane it is and what it asks.
3. **Next: tasks to start.** One multi-select question with the best 2 to 4 open tasks in `Todo.md` that aren't on the board. Best means that an agent can finish and prove it with `## How to verify`, it doesn't touch the same files as work in progress, and others wait on it. Label: a short name such as `ruck-fix`. Description: what it is, why now, and whether it's small, medium or needs a plan first.

Leave out a step that has nothing in it. If all three are empty, say so.

**Then do it**, without asking again:
- Accept, drop, or typed changes ("redo") mean what they do at the end of `../lanes/SKILL.md`.
- Tasks picked in a meta thread are an approved batch: queue and start them by its rules.
- In any other session, put each one on the board with `board add <project> "<name>: <task>"`. The user starts it there with ▶ Start.

End with one line per choice: what you did, and what's running now.
