---
name: playbook
description: "Pick how to do a task: match it to a playbook (bug fix, feature, refactor, investigate, prototype, performance, big work, pick up, pause) in results or team mode, then follow its steps. Use for /playbook [results|team] <task>, 'which playbook', or 'how should we do this'."
disable-model-invocation: true
---

# Playbook

The menu for *how* to do a task. Pick one row, open its file, copy its steps into the todo list, and follow them. Say which playbook and mode you chose in one line before starting.

## 1. Mode

**The user picks the mode.** In order:
1. A mode word in the request: `/playbook team fix the login bug`, `/playbook results …`.
2. Otherwise the repo's default: a `mode: team` or `mode: results` line in its `AGENTS.md`, below the shared region.
3. Otherwise **results**.

State the mode in your first line ("Bug fix, results mode"). The user can switch at any point ("switch to team mode"); from then on, apply the other column to the remaining steps.

| | **Results** (solo, outcome is what matters) | **Team / legacy** (others read and maintain it) |
|---|---|---|
| Done means | The success check passes | The success check passes, **and** the diff is small, reviewable and leaves the code no worse |
| Plan | A success criterion plus its check. A plan file only if the work spans sessions | A plan for anything past 1–2 files; one PR per slice |
| Decisions | **Rulings, not stalls.** Stop only for irreversible, security-sensitive or outward-facing actions. Log every other call as `what — why — cost if wrong` and list them at the end | Ask before choices others will live with; record load-bearing ones as `D-NNN` |
| Tests | One check that proves it works | Pin existing behaviour before changing it; the agent may not edit the pinning tests |
| Review | One fresh review of the whole branch at the end | Two-part review (standards, then spec); list anything the diff loosens (tests, thresholds, suppressions) |
| Cleanup | Only what your change orphaned | Only what your change orphaned. Other cleanup goes in its own commit or PR |

## 2. Size triage

If the whole change fits in one message, show it, get a yes, and do it. No playbook.

Size also decides where the work runs. Take the first row that fits:

| Size | Where | Who |
|---|---|---|
| Quick question | This session. No card, no lane | You |
| How or why question | This session | `how` sends a read-only subagent; `why` reads the record |
| Change that fits in one message | This session | You |
| One piece, reviewable on its own | A card on the Agent Board, or `agent-lane new` | One lane |
| Several independent pieces | `plan-work`, then the `lanes` skill | An orchestrator, 2 lanes at a time |
| Contested design | `arena` | 2–3 different models and a judge |

If work outgrows its row, say so and move it down one; don't start a lane or an orchestrator without the user's go.

## 3. Pick

| Situation | Playbook | Lighter alternative | Heavier alternative |
|---|---|---|---|
| Something is broken | `playbooks/bug-fix.md` | Fix directly if the cause is obvious and a check proves it | `blast-radius` on the fix |
| Add or change behaviour | `playbooks/feature.md` | Just build it (results mode, one file) | `arena` for the design; `to-tickets` if it is several PRs |
| Same behaviour, better structure | `playbooks/refactoring.md` | `no-comments` or `/simplify` for small cleanup | `improve-codebase-architecture` to find targets first |
| A question, no code change | `playbooks/investigation.md` | `how` or `why` directly | `teach` to learn it |
| A design choice that running something would settle | `playbooks/prototype.md` | `architect` (sketch instead of build) | `arena` |
| Slow, or using too much memory | `playbooks/performance.md` | Profile once and fix the top item | |
| Too big for one session | `playbooks/big-work.md` | `to-tickets` straight from the conversation | `wayfinder` (a map of open decisions) |
| Resuming, or stopping mid-task | `playbooks/pickup-and-pause.md` | Read the LOG `State of play` line | `handoff` |

Nothing fits? Say so, and propose 4–6 steps in the same shape: owner line, steps, verify, reply. Don't force a bad fit.

## 4. Always

- Start with the goal and the smallest change that meets it (`in-your-own-words` if it could be read two ways).
- Verify with the repo's `## How to verify` commands, on the real artifact. "It compiles" is not a pass.
- End with the playbook's **Reply** block, then the session-end steps from `AGENTS.md` (LOG entry, Todo, decisions).

Structure adapted from pstack `poteto-mode` playbooks (MIT, Lauren Tan; see LICENSE-pstack). Modes, vault wiring and alternatives are ours.
