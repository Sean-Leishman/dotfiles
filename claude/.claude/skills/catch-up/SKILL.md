---
name: catch-up
description: "Where is this project or branch? Checks the live state (git, PRs, CI) against the vault's LOG, PLAN and board, and answers in four lines: what it is, where it's at, what's left, the next step. Use for /catch-up, 'where was I', or before resuming stale work."
disable-model-invocation: true
---

# Catch up

The notes say where things *were*. The repo says where they *are*. Read both, and trust the live state when they disagree.

## 1. The trail

If `.vault/` exists, read from `.vault/07 Projects/<name>/`:
- the latest `LOG.md` entry's **State of play · Next · Learned** line;
- `PLAN.md` if present, and any `plans/active/` file;
- the `DECISIONS.md` entries newer than that LOG entry;
- the project's line in `.vault/08 Trackers/Current WIP.md`.

## 2. The live state

- `git status --short`, the current branch, `git log --oneline -10`.
- Unpushed commits (`git log @{u}..`) and un-pulled ones (`git fetch -q; git log ..@{u}`).
- Other branches and worktrees with recent work (`git branch --sort=-committerdate | head`, `git worktree list`).
- Open PRs and their CI and review state (`gh pr list --author @me`, `gh pr checks`), if `gh` is set up.

## 3. Check the trail against the live state

- Each claim in the LOG line ("tests pass", "pushed", "PR open") is checked once against the live state.
- If the board's `Last:` stamp is older than the newest LOG entry, the board is stale. Say so; the vault rule is to fix it in the same session.
- **Stale branch:** has `main` moved on underneath it? Does it now do the same thing two ways, or restore behaviour someone removed? Give one verdict: **keep and rebase**, **rework**, or **close**.

## 4. Answer in four lines, then stop

- **What:** what this project or branch is for, in one plain sentence.
- **Where:** the true current state, including anything the notes got wrong.
- **Left:** what remains before the current goal is met.
- **Next:** the single next step.

Then wait. Don't start the next step unless asked.

**Alternatives:** the `pickup-and-pause` playbook (pick up *and* continue) · `why` (the reasons behind the state) · the vault `/eod` agents (overnight across all projects) · `handoff` (writing the trail for someone else).

Combines pstack `recall` and `ketchup` (MIT, Lauren Tan) with tstack `catch-up` and `modernize` (MIT, Theo Browne). See the LICENSE-* files.
