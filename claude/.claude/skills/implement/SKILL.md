---
name: implement
description: Build one vault plan (a plans/active/ file, or the Jira key that names one) in its own worktree, verify it, stop for the user's tuicr review, and record the ship in the vault.
argument-hint: "A plan file stem, a ticket key, or a plan path"
disable-model-invocation: true
---

Build the work one plan describes. One plan is one hand-off: this skill builds exactly one.

The project is the row in `$VAULT/07 Projects/registry.tsv` whose path is this repo; its plans are in `$VAULT/07 Projects/<name>/plans/active/` (reachable as `.vault/07 Projects/<name>/plans/active/`). The *Plan revisions* and *Tickets, RFCs and hand-offs* sections of `$VAULT/04 Indexes/Working with Claude.md` are the rules for everything written to the vault below.

## 1. Pick the plan

Resolve the argument to one file in `plans/active/`: a stem, a path, or a ticket key (the plan whose `ticket:` matches, or whose name starts with the key). If it is ambiguous or missing, ask. If a ticket key has no plan, stop and suggest `/to-tickets <KEY>`: this skill builds plans, it does not write them.

State the plan's title. Then check its `blocked_by`: every blocker must have left `plans/active/` (shipped). If one has not, stop and name it. If the plan has a `parent:` RFC whose `version` has moved past the pinned one, stop: the plan needs re-pinning or revising first.

## 2. Set up

Create a worktree on a new branch named after the plan's file stem (the EnterWorktree tool, or `git worktree add`). Note the base commit: the review range starts there. Set the plan's `status: in-progress` and update its line in `PLAN.md`.

Read the repo's `## How to verify` in `AGENTS.md`. Those commands, plus the plan's own `## How to verify`, decide whether the work is done. If the repo has no such section, ask the user for the commands before building.

## 3. Build

Work test-first where the plan's acceptance criteria name a behaviour: write the failing test, make it pass, then tidy. Run the narrowest test often and the full verify commands at the end. Keep to the plan: anything it did not ask for goes in a note for the user, not in the diff.

If the plan turns out to be wrong (a criterion can't be met, the approach doesn't fit), stop and say so. Revise the plan only with the user's agreement, recorded as a revision.

Commit to the worktree branch. Then run the `code-review` skill on the diff since the base commit and commit any fixes on top.

## 4. Review

Stop and ask the user to review: `/tuicr -r <base>..HEAD` in the worktree. Their comments arrive as your next prompt; address them, commit, and ask for another round. Repeat until they approve. Do not merge or push unless they ask.

## 5. Ship

Once approved:

- Tick the plan's acceptance criteria, set `status: shipped`, and record the final version as a revision in `plans/HISTORY.md` (archive copy included). Remove the file from `plans/active/` and its line from `PLAN.md`.
- Write the `LOG.md` entry, citing the ticket key, the branch and the head commit.
- If the plan has a `parent:` RFC and this was its last active child, tell the user the RFC can move to `implemented`; that change is theirs.
- Name the plans this one unblocked: they are the new frontier.
- With a ticket, draft a Jira comment (what shipped, where, how it was verified), show it, and post only after the user approves that comment. Never change the ticket's fields.

If the agent made a mistake during the run that a rule would have prevented, add one line to the repo's `AGENTS.md` below the shared region, as the session-end checklist describes.
