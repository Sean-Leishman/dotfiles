---
name: plan-work
description: "Plan a piece of work at the right size (none, chat brief, PLAN.md, or RFC + tickets), settle unknowns before writing, get the plan reviewed by a different model, then stop for 'go'. Use for /plan-work [results|team] <task>, 'plan this', or before multi-step work."
disable-model-invocation: true
---

# Plan work

**The plan is the deliverable: don't implement.** A plan is a checklist someone else could run box by box. **It must be shorter than the code it describes**: if it isn't, it has written the code instead.

Mode is picked as in `playbook`: a mode word in the request, else the repo's `mode:` line, else results.

## 1. Play it back

Run `in-your-own-words`: goal, done when, smallest change, not doing. Resuming old work → `catch-up` first.

## 2. Size it: pick the lightest tier that fits

| Tier | When | Output |
|---|---|---|
| **0 None** | Fits in one message | Show the change; no plan |
| **1 Brief** | One session, one or two files | In chat: done-when plus 3–5 lines of `step → verify: <check>` |
| **2 Plan** | Several slices or PRs, or more than one session | `PLAN.md` in the format in `format.md` |
| **3 Map** | Many sessions, or decisions that block each other | `wayfinder` for the open decisions, an RFC if others must agree, then `to-tickets` for the slices |

When unsure, take the lighter tier and move up if a verify step fails or the scope grows. Say which tier you chose and why in one line.

## 3. Understand and settle unknowns *before* writing

Call each only when its trigger applies:
- **Unfamiliar area:** `how`. **A past decision is involved:** `why` (its Constraint lines go into the plan).
- **Fuzzy terms:** `domain-modeling`, which updates `GLOSSARY.md`.
- **A question a run can answer:** the `prototype` playbook. Settle it now, not in the plan.
- **A preference or scope call no run can settle:** `grilling`.
- **"What else could this break":** `blast-radius`. Its proven safety fact goes into Review focus.

## 4. Shape

- Any slice that crosses a function or module boundary: `architect`. Record the two sketches in one line each, plus the pick and why. Use `codebase-design` for the interface vocabulary.
- A contested or hard-to-undo shape: `arena` (its judge comes from `../reviewers.md`).
- A load-bearing choice: propose a `D-NNN` for `DECISIONS.md`.

## 5. Write it

Tier 1 goes in chat. Tier 2 goes in `.vault/07 Projects/<name>/PLAN.md` (never a copy only in the repo), using `format.md`. Each slice's verify line uses the seams `tdd` would test. **Team mode:** when the area has no tests, the first slice pins current behaviour. If `PLAN.md` already holds a different active plan, archive it per *Plan revisions* in `.vault/04 Indexes/Working with Claude.md` before replacing it.

## 6. Cross-model review (tier 2 and 3)

Choose the reviewer as described in `../reviewers.md`, and give it the plan path and this brief:

> Review this plan only; do not edit anything. Read the code it refers to. Report at most 5 findings, each citing a plan line, of these kinds only:
> - a verify step that can't actually be run, or wouldn't catch the failure;
> - a missing slice, or two slices doing the same thing;
> - slices that touch the same files without saying so;
> - a step that breaks a listed Constraint;
> - an unstated assumption the plan depends on;
> - padding (steps or prose that could go).
>
> No style comments and no role-play. Each finding has the form: `[must|should|nit] <plan line> — problem — fix`.

Check each finding yourself. Fold in the ones you accept, decline the rest in one line, and record which reviewer ran.

## 7. Stop

Hand back the plan and wait for "go". **Build in a fresh session** that reads only the plan, one slice per hand-off (`implement`, which runs `tdd` and `review-change`). Tier 3: `to-tickets` turns the slices into `plans/active/` files.

**Reply:**
- the tier and mode;
- the plan, or its path;
- the slices with what blocks what;
- the reviewer that ran, and the findings accepted or declined;
- what is still unproven.

**Alternatives:** none at tier 0 (just do it) · `playbook` (picks the procedure, not the plan) · `wayfinder` (when even the destination is unclear).

Sources: pstack's *Multi-phase plan* playbook (MIT, Lauren Tan); Matt Pocock's to-spec → to-tickets → implement chain and tracer-bullet slices (MIT); Theo's "plan, then a fresh thread"; Superpowers' proportion rule and Review focus. See the LICENSE-* files.
