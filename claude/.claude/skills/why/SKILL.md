---
name: why
description: "Use for \"why does X work this way\", \"why did we pick Y\", design rationale, when a regression came in, or a threshold's origin. Answers from the record (vault decisions, logs, plans, commits, PRs), cites it, and says where the record runs out. Use how for what the code does."
disable-model-invocation: true
---

# Why

**Answer from the record, not the code.** The code shows what; only the record shows why.

## Read the record, in this order

1. **Vault project memory** (if `.vault/` exists; paths via `.vault/07 Projects/<name>/`):
   - `DECISIONS.md` and any `decisions/<area>.md` branch: the D-NNN that touches X, its Context, Why and Constraint, and anything that supersedes it.
   - `plans/HISTORY.md` and `rfcs/HISTORY.md`: re-plans that changed the approach, with their stated reasons.
   - `LOG.md` and `log/YYYY-MM.md`: the session that introduced or changed X (`grep` the symbol, file or ticket key).
2. **Git:** `git log -S'<symbol>' --oneline`, `git log -L` on the function, `git blame -w -C -C` on the lines, then the full message of each commit found.
3. **PRs and tickets:** `gh pr list --search <sha>` / `gh pr view <n> --comments`, or the ticket key from the plan's frontmatter.
4. Only if the trail is thin: issues, linked docs, chat transcripts (`.vault/scripts/transcript-digest`).

## Answer

- The reason, **quoting** what the authors wrote, each with its source (`D-012`, `LOG 2026-11-03`, `abc1234`, `PR #41`).
- Your own inferences, marked **inference**.
- **Where the record runs out:** what it does not answer. Never fill that gap with a plausible story.
- If a decision's Constraint is still live, say so: it is a rule for the change being considered.

**Alternatives:** `how` (what the code does now) · `blast-radius` (what changing it would break) · `/teach` to learn it.

Adapted from pstack `why` (MIT, Lauren Tan; see LICENSE-pstack), extended to read the vault.
