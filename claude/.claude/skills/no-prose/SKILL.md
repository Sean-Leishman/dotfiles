---
name: no-prose
description: "Audit agent-facing prose (AGENTS.md, CLAUDE.md, rules, skills), turn every enforceable rule into a check (setting, hook, lint, type, test), delete what restates the code, and keep only judgement calls that earn their place. Use for /no-prose."
disable-model-invocation: true
---

# No prose

Agents follow their instruction files faithfully, so every unneeded line costs on every task, and prose rules still get missed. This skill moves rules to the cheapest thing that **enforces** them and deletes the rest.

**Scope:** the files the user names; otherwise the repo's `AGENTS.md` / `CLAUDE.md` / `.claude/rules/` / skills. Two vault-specific rules:
- The region between `<!-- vault:shared:begin -->` and `<!-- vault:shared:end -->` is generated. Change `.vault/99 Templates/Project AGENTS.md` instead, then `vault-project sync`.
- The vault's own `CLAUDE.md` and the global `~/.claude/CLAUDE.md` are the user's contract: **propose the diff, never apply it unasked.**

## 1. Inventory and classify

List every file in scope with its word count (total before). Classify each **claim** (not each file) as one of:
- **restates** the code, a script, a type, or an existing lint/compiler check;
- **enforceable** by something mechanical;
- **judgement**, which no check can catch.

## 2. Enforce first, then delete

Use the first rung that works (the enforcement ladder):

1. **Make it impossible**, through design or a type.
2. **A harness setting or deny rule** (e.g. `attribution.commit: ""`, a `permissions.deny` path).
3. **A git hook or CI check.** It catches every tool, not just Claude.
4. **A Claude Code hook.** PostToolUse formatter; PreToolUse exit 2 to block; Stop exit 2 until the verify commands pass.
5. **A lint rule whose error message names the fix.**
6. **A test.**
7. Prose, last.

Then:
- Delete every **restates** claim.
- For each **enforceable** claim, build the check and **show it fails on a real violation** (ideally a past mistake from `LOG.md` or `git log`), then delete the prose. Never leave the prose beside its check.
- Never delete an operational, security or data-safety guardrail because of a check you only sketched. It stays until the real check exists and passes.
- Move task-specific **judgement** out of always-loaded files into an on-demand skill or a path-scoped rule. What stays in the root file is short.
- Keep a **rule → enforcer** table at the end of the agent file. Each surviving rule gets its check, or is marked *unenforced*.

If nothing but short, unencodable guardrails survives, stop here and report.

## 3. Optional: test the surviving prose

Only when real doubt remains about whether a block of prose helps:
- Pick one real task with an objective check. Decide the prune rule first (e.g. "drop the block unless it wins by a clear margin with no check regressions").
- Run 3 fresh sessions **with** the prose and 3 **without**, on clean commits that differ only in that text.
- Grade the diffs blind, with the task's checks plus a judge from another model or vendor if available.
- Drop the prose if it misses the bar. Never argue for keeping prose that lost.

## 4. Report

- Words before and after, per file.
- What was deleted.
- Checks added, each with proof it fails on a violation.
- What moved on-demand.
- The rule → enforcer table.
- What is still unenforced.

**Alternatives:** `unslop` (the prose stays, but reads better) · `no-comments` (code comments rather than agent files) · a `Wiki Log` entry when the vault's own contract changes.

Adapted from pstack `no-prose` (MIT, Lauren Tan; see LICENSE-pstack).
