---
name: review-change
description: "Review the changes since a fixed point (branch, commit, merge-base) with fresh reviewers on two separate axes, standards and spec, plus a list of anything the diff loosens, then fix findings with the smallest change. Use for /review-change, 'review this branch', or before opening a PR."
disable-model-invocation: true
---

# Review change

Fresh reviewers that haven't seen your reasoning, an evidence bar that keeps noise out, and fixes that shrink the diff rather than grow it.

## 1. Pin the change

- Fixed point: what the user gave, else `git merge-base HEAD origin/main` (or `master`). Check it resolves and the diff isn't empty. A bad ref fails here, not inside the reviewers.
- Write one review package to a scratch file: `git log <base>..HEAD --oneline`, `git diff --stat <base>`, `git diff -U10 <base>`, plus untracked files (`git ls-files --others --exclude-standard`). Record `git diff --shortstat <base>` as **size before**.
- Run the repo's `## How to verify` commands and note the results.

## 2. Gather the sources

- **Spec**, in this order:
  1. the path or ticket the user gave;
  2. the `plans/active/` plan named in the branch or a commit (`.vault/07 Projects/<name>/`);
  3. `PLAN.md`;
  4. issue references in the commits.

  If none exists, the spec axis reports "no spec available".
- **Standards:**
  - the repo's `AGENTS.md` below the shared region, plus `CODING_STANDARDS.md` and `CONTRIBUTING.md` if present;
  - the `DECISIONS.md` **Constraint** lines;
  - the smell baseline in `smells.md` (next to this file).

  A documented repo standard always overrides the baseline. Skip anything a linter or formatter already enforces.

## 3. Review

Mode is picked as in `playbook`: a mode word in the request (`/review-change team`), else the repo's `mode:` line, else results. **Team mode:** spawn two fresh, read-only subagents in parallel, one per axis. **Results mode:** one reviewer covers both axes in one report, which is cheaper and still independent. Choose reviewers as described in `../reviewers.md`: a different model from the author's. In team mode, give the two axes to two different options where possible (e.g. Codex for standards, another Claude model for spec).

Every reviewer gets the package path, the sources, and this brief:

> Review only: do not edit, commit or push. Read the surrounding code, not just the diff. Do not trust the commit messages or any summary; check the code.
>
> **Standards axis.** Every place the diff breaks a documented standard or Constraint: cite the rule. Baseline smells, named as judgement calls. Every changed line should trace to the stated intent; flag lines that don't. Flag unneeded code, guards, options, abstractions or low-value tests, tagged `delete`, `stdlib`, `native`, `speculative` or `shrink`, with the lines removable. Skip style unless it breaks a documented standard or hides a bug.
>
> **Spec axis.** Requirements missing or partial; behaviour not asked for (scope creep); requirements that look implemented but are wrong. Quote the spec line for each.
>
> **Both axes.** Each finding is `[blocker|should|nit] file:line — issue — the concrete harm — fix`. Blocker: intent is broken. Should: a real bug that callers will hit. Everything else is a nit. "Add a test" is a nit unless you name the realistic regression and why existing checks miss it. Report only what this change caused; mark anything that was already there as `pre-existing`. No finding without `file:line`.

## 4. Gates nobody may auto-fix

List **every** test, assertion, threshold, timeout, skip, `xfail`, lint suppression, type-ignore, coverage setting or CI step the diff **loosens or deletes**. For each one, ask the user whether the change justifies it, citing a measurement or a decision visible in the diff. Never fix these silently in either direction. In team or legacy repos, any edit to tests that pin existing behaviour belongs on this list.

## 5. Report

Show the reviewers' findings under `## Standards`, `## Spec` and `## Loosened gates`, **unmerged and unreranked**. A change can pass one axis and fail the other, and merging the lists lets one hide the other. End with one line: findings per axis, and the worst issue *within* each axis.

## 6. Fix (when asked, or as part of `implement`)

- Check each finding and its severity yourself. **Agree:** make the smallest fix, preferring to delete or narrow code over adding helpers, caches or options, and prove it works. **Disagree:** answer with evidence (`file:line`, a test, output). **Nit or out of scope:** decline in one line and list it as a follow-up.
- Re-run the verify commands and `git diff --shortstat <base>`. **If the diff grew meaningfully because of review fixes, stop and ask before doing more.**
- At most 2 rounds (3 for security, auth, data loss or concurrency). Run a second round only if a blocker or should is still open; it checks only the open findings and the changed code. Running out of rounds is not approval: summarise both sides and let the user decide.

**Reply:** findings per axis, loosened gates and their answers, fixes made, declined findings, and the diff size before and after.

**Alternatives:** the built-in `/code-review` (a bug hunt only) · `blast-radius` (what the change breaks outside the diff) · `/simplify` (a cleanup pass that applies its own fixes) · `no-comments`.

Adapted from Matt Pocock's `code-review` (MIT), tstack's `sol-loop` (MIT, Theo Browne), gstack's Gate Integrity check and Superpowers' task-reviewer contract. See the LICENSE-* files.
