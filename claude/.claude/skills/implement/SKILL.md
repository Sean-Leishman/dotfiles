---
name: implement
description: Build one vault plan (a plans/active/ file, or the Jira key that names one) in its own worktree, verify it, stop for the user's tuicr review, and record the ship in the vault.
argument-hint: "A plan file stem, a ticket key, or a plan path"
disable-model-invocation: true
---

Build exactly one plan from `.vault/07 Projects/<name>/plans/active/` (`<name>` is this repo's row in `$VAULT/07 Projects/registry.tsv`). Vault writes follow `$VAULT/04 Indexes/Working with Claude.md`.

1. **Pick it.** Resolve the argument (stem, path, or ticket key) to one plan; ask if ambiguous. No plan for a key → suggest `/to-tickets <KEY>` and stop. Every plan in its `blocked_by` must have left `plans/active/`; if one hasn't, name it and stop.
2. **Set up.** New worktree on a branch named after the plan's stem; note the base commit. The repo's `## How to verify` plus the plan's own decide when it is done; if the repo has none, ask for the commands first.
3. **Build** to the plan, test-first (the `tdd` skill) where a criterion names a behaviour. Anything it didn't ask for goes in a note, not the diff. If the plan proves wrong, stop and say so. Commit, run the `review-change` skill on `<base>..HEAD`, commit fixes.
4. **Review.** Ask the user to run `/tuicr -r <base>..HEAD`; their comments come back as your next prompt. Repeat until they approve. Don't merge or push unless asked.
5. **Ship.** The plan's final version is a revision; remove it from `plans/active/` and `PLAN.md`; then the session-end checklist. Name the plans it unblocked.
