---
name: review-branches
description: Review unmerged branches (night-shift and others) with one fresh reviewer agent per branch, and turn them into merge / fix / drop decisions in one vault report per project. Never merges, pushes, deletes or posts.
disable-model-invocation: true
---

Turn a pile of unmerged branches into decisions the user can make in a minute each. Arguments: vault project names (default: every project in the registry).

## Hard rules

- **Read-only on repos.** Never merge, rebase, push, delete a branch, or commit. Checks run in a throwaway detached worktree under `/tmp` that is removed afterwards; never in the main checkout or in a worktree someone else made.
- **Write only into `$VAULT`**: the report files below and one Inbox line.
- **Never post** (no PR comments, no messages). A comment worth posting goes under `## Draft comments (not posted)`.
- **One reviewer agent per branch**, fresh context, never the agent that wrote the branch. At most 4 at once. It returns only its block; you do not re-review its work.

## Steps

1. **List the queue:** `$VAULT/scripts/vault-project branches [names…]`. It fetches and measures against the remote's main branch. Never measure against local `master`: a stale local master once made seven merged branches look unmerged. Use only what it lists.
2. **Per branch, brief one reviewer** with: repo path, branch, base, the repo's `## How to verify` section from `AGENTS.md`, and the matching `LOG.md` entry if the branch is `night/<ID>` (grep the vault project's `LOG.md` for `<ID>`). The reviewer:
   - reads `git log <base>..<branch>` and `git diff <base>...<branch>` in full;
   - runs `git merge-tree --write-tree <base> <branch>` to see whether it still merges cleanly;
   - runs the cheap verify steps (compile, unit tests) in a detached worktree. It does **not** run steps that rewrite shared state, need hours, or need network the task did not need (for example a `check.sh` that reloads a shared database), and says so;
   - returns exactly this block:

     ```
     ### <branch>  ·  <commits> commits · <shortstat>
     **Verdict:** merge | fix first | drop | needs you
     **What it changes:** one or two sentences, in user terms.
     **Risk:** the one thing most likely to be wrong, or "none found".
     **Checked:** commands run and their result; what was not run and why.
     **Merges cleanly:** yes | conflicts in <files>
     **To act:** the exact command(s) for the user to run, or the question for the user.
     ```
   - "needs you" is for a decision only the user can make (scope, data licence, product call); say which.
3. **Report per project** at `$VAULT/07 Projects/<name>/reports/YYYY-MM-DD-branch-review.md`, frontmatter `type: eod-report`, `visibility: private`. Top: a three-line summary (how many merge / fix / drop / needs you) and the merge commands in one block. Then the blocks, `merge` first, `drop` last.
4. **Inbox:** one line at the bottom of `$VAULT/08 Trackers/Inbox.md`: `- [ ] Review branch verdicts YYYY-MM-DD: [[<project>]] (N merge, N fix, N drop, N needs you), …`
5. End by printing the report paths and the totals.
