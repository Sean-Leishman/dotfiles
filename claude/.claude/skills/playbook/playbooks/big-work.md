# Big work (more than one session)

**Plan only as much as the next hand-off needs.** A plan longer than the code it describes has written the code instead.

1. **Is it really big?** If it is 1–2 files with an obvious approach, use `feature` instead.
2. **Open decisions first.** Several unknowns that block each other → `wayfinder` (a map of decision tickets, resolved one per session). Otherwise go straight to step 3.
3. **Plan it:** `plan-work` (tier 2 or 3) sizes it, settles unknowns, shapes it with `architect`, writes the slices and gets them reviewed by a different model. For tier 3, `to-tickets` then writes one plan per slice under `plans/active/`.
4. **Build one slice per hand-off:** `implement` in its own worktree, verified by the repo's How to verify commands, reviewed before the next slice starts.
5. **Keep `PLAN.md` short:** the goal, the slice list with status, and the open questions. Detail lives in the slice plans, decisions in `DECISIONS.md`, history in `plans/HISTORY.md`.

**Results mode:** skip `wayfinder` unless you are genuinely stuck. A slice list in `PLAN.md` may be enough without `to-tickets`.
**Team mode:** one PR per slice. An RFC (`rfcs/`) if other people must agree first.

**Reply:** the slice list with what blocks what, the next slice to build, and the open decisions.

**Alternatives:** `feature` (it's smaller than it looked) · `prototype` (an unknown can be settled by building) · `grilling` (the goal itself is unclear).

Our own pipeline (Pocock-derived skills). The plan-length rule comes from Superpowers.
