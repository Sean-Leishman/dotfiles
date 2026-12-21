# Feature

**You own the design. Delegate the typing, not the judgement.**

1. **Goal and check.** Write the success criterion as a command or observable result. Each step of the work is `step → verify: <check>`. More than one or two files, or more than one session → `plan-work` first, then build from its plan.
2. **Trace** the area it touches (`how` if it's unfamiliar). Read the `DECISIONS.md` Constraint lines for that area.
3. **Shape.** If it crosses a function or module boundary, run `architect` (two sketches, pick one). Contested, or others will depend on the interface → `arena`.
4. **Slice it thin.** Each slice cuts through every layer it needs (data, logic, interface, test) and can be checked on its own. Independent slices can go to parallel subagents; slices that write the same files go in sequence.
5. **Build, checking each slice** with its verify step before starting the next. Commit each slice.
6. **Verify on the real thing:** the repo's How to verify commands, and the feature used once the way a user would. "Inconclusive" is not a pass.
7. **Review** with `review-change`: fresh reviewers that haven't seen your reasoning (see the mode notes).

**Results mode:**
- Skip slicing if it's one or two files.
- One review of the whole branch at the end.
- Log your rulings (`what — why — cost if wrong`) instead of stopping to ask.

**Team mode:**
- One PR per slice where possible.
- Two-part review:
  - *standards*: unneeded abstractions, duplication, style matching the code around it, every changed line traces to the request;
  - *spec*: missing, extra, misunderstood.
- List any test, threshold or suppression the diff loosens, and ask about each.
- A load-bearing choice gets a `D-NNN`.

**Reply:** what you built, what you chose and why (a table if there were alternatives), how you verified it, and the open decisions or rulings.

**Alternatives:** `prototype` first if a design question could be settled by running something · `to-tickets` → `implement` when it is several PRs · the plain session, no playbook, for a one-message change.

Adapted from pstack's Feature playbook. The slices are Pocock's tracer bullets.
