---
name: correct
description: "After an agent or human mistake, store the lesson in the cheapest form that stops a repeat (design, type, setting, hook, lint, test) instead of another prose rule, and prove the check fails on the real mistake. Use for /correct, 'make sure this never happens again', or when the same mistake comes back."
disable-model-invocation: true
---

# Correct

A note asking the next agent to be careful is the weakest fix there is. Agents follow prose unreliably, and prose that works keeps costing context on every task. Turn the mistake into something that **fails loudly**.

## 1. Name the mistake class

State what went wrong in one line, and the general class it belongs to ("edited the generated region of AGENTS.md", "pushed with AI attribution", "test mocked the clock wrongly"). Find earlier instances: `grep` the project's `LOG.md`, `DECISIONS.md` and `git log`. **A class counts once it has happened twice.** For a one-off, a LOG note is enough. Stop there unless the damage was serious.

## 2. Climb the ladder: use the first rung that works

1. **Make it impossible**, through design: one way to do the thing, the bad state unrepresentable.
2. **A type**, so the compiler rejects it.
3. **A harness setting or deny rule** (`permissions.deny`, `attribution`), where the model is never consulted.
4. **A git hook or CI check.** These catch every tool, not just Claude.
5. **A Claude Code hook** (PreToolUse exit 2 to block, or a Stop hook until the checks pass).
6. **A lint rule whose error message names the fix** ("use `vault-project sync`, not a hand edit").
7. **A test.**
8. **Prose, last:** one line in the repo's `AGENTS.md` below the shared region (or the template, if every repo needs it), naming the failure that caused it.

## 3. Prove it

Show the new check **fails on the real mistake**: revert the fix in a scratch copy or worktree, or replay the bad input, and paste the failure. Then show it passes on correct code. A check that has never failed has proved nothing.

## 4. Record it

- If the project has a **rule → enforcer** table (in `AGENTS.md`), add a row. If not, start one.
- If prose existed for this rule and the check now enforces it, **delete the prose**.
- If the lesson matters beyond this project, say so and offer it for the vault (a Base Note, or the shared template).
- A previous fix for this class failed (it happened again despite a note) → move it **up** the ladder; never add a second note.

**Reply:**
- the mistake class and how many times it has happened;
- the rung chosen, and why the rungs above it don't work;
- the check, with its failing and passing output;
- what prose was deleted;
- anything left *unenforced*.

**Alternatives:** `no-prose` (auditing a whole instruction file, not one mistake) · a LOG note (a genuine one-off) · `review-change` (catching it in review instead).

Adapted from pstack `correct` (MIT, Lauren Tan) and Every's compound step. The ladder matches our template's session-end step 4.
