# Pick up and pause

## Picking up

1. Read the latest `LOG.md` entry's **State of play · Next · Learned** line, `PLAN.md` if present, and the `DECISIONS.md` Constraint lines.
2. **Trust the trail, but verify its claims** against the real artifact before building on them. If a test is "passing", run it. If a branch was "pushed", check the remote. Re-deriving everything wastes the trail, and trusting it blindly carries stale claims forward.
3. Check for divergence: unpushed commits, un-pulled changes, uncommitted files, stale worktrees.
4. Reply in ≤5 lines: what this is, where it's at, what's left, the next step. Then continue.

## Pausing (or before context runs out)

1. **Commit work in progress** as `wip: <what>` on the branch (never on main), so nothing exists only in the working tree.
2. **Write the LOG entry now**, from full context: State of play · Next · Learned, then what changed, decisions, and open questions. Write it for someone who wasn't there.
3. If someone else (or another agent) picks it up next, use `handoff` for a fuller note.
4. If the project's status changed (killed, shipped, blocked), update the board in the same pass.

**Reply:** the resume note, or the 5-line pickup summary.

**Alternatives:** `handoff` (a fuller document for another agent) · the vault `/eod` agents for overnight catch-up across all projects.

Adapted from pstack's Session pickup and Pause safely playbooks. The steps mirror our AGENTS.md session start and end.
