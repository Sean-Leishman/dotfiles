---
name: arena
description: "Run several independent attempts at the same task, judge them against a rubric, pick a base and graft the best parts of the others into it. Use for /arena or a non-trivial design where one attempt would lock in the wrong shape. Expensive: not for routine work."
disable-model-invocation: true
---

# Arena

**Cost check first.** This spends roughly N times the tokens. Use it for a contested design, an interface others will depend on, or a choice that's hard to undo, not for routine features. For results-mode work one `architect` sketch is usually enough.

## A. Frame (the prompt is the contract)

1. State the artifact each candidate produces (a design sketch, a function, a doc).
2. Write the **rubric**: 3–6 concrete, gradeable criteria for success on *this* task. Candidates never see it; it is for picking.
3. **Choose 2–3 runners, as different as you can get,** from the options in `../reviewers.md`: another vendor, another Claude model, or a fresh session. For code, give a Codex runner its own worktree with `-s workspace-write`. If only one model is available, vary the **framing** instead ("simplest possible", "most extensible", "fewest moving parts").
4. Give each its own output place: a git worktree for code, otherwise a separate scratch directory.

## B. Fan out

Launch all candidates at once, in the background, each with the task, the shared context, its output path, and "end with a short rationale: alternatives you considered and rejected". If one produces nothing, carry on with N−1 and say so.

## C. Judge

One read-only judge, chosen per `../reviewers.md` but **from a different model or vendor than the one that will pick**, scores each candidate per rubric criterion and recommends a base. If no different judge is available, say the check didn't run.

## D. Pick a base

Read every candidate in full. Score criterion by criterion, not on overall feel, and compare with the judge. Disagreement means the rubric was ambiguous or someone is biased: read both rationales before deciding. Pick the one a future maintainer can extend most easily without breaking its rules; when tied, the smaller interface.

## E. Graft

Walk each losing candidate once for the one or two things worth porting. Fold them in by hand so the result has one coherent shape; never paste mechanically. All candidates converged → strong agreement, ship that shape. Wildly divergent → step A was under-specified: reframe and rerun, don't average.

## F. Verify

Check the result like any other work (the repo's How to verify commands). If verification finds what the arena missed, either the framing was wrong (back to A) or you skipped a graft (back to E).

**Output:** the artifact plus a short note: the base and why, the judge's verdict (or that it didn't run), each graft and its source, what was rejected, convergence or dropouts, the verification result.

**Alternatives:** `architect` (one careful sketch, much cheaper) · the `prototype` playbook (build throwaway variants behind one switch) · `blast-radius` (a risk question, not a design question).

Adapted from pstack `arena` (MIT, Lauren Tan; see LICENSE-pstack), made model- and vendor-agnostic.
