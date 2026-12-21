# Bug fix

**Every shipped line traces to runtime evidence.** A change that "might help" is a hypothesis, not a fix: it doesn't ship. When evidence refutes a hypothesis, revert what it motivated.

1. **Reproduce it yourself** with one command that shows this exact bug. Don't theorise before that command has run and failed. If it won't reproduce, tighten the conditions, synthesise the trigger, or add logging until it fires. Ask the user only with a specific reason you can't reach it.
2. **Narrow it down.** List candidate causes and rule them out, each time taking the test that eliminates the most. Seed the list with `why` (when did this area last change, and why). When state is unclear, add tagged logging (e.g. `[dbg]`) and read it as the code runs. Don't guess. Confirm the surviving *mechanism* with evidence before fixing.
3. **Fix the root cause** with the smallest change the evidence justifies. Crosses a function boundary → `architect` first.
4. **Verify** with the same reproduction: it now passes. Unit tests show branch behaviour, not that the bug is gone. Remove the `[dbg]` lines (`grep` the tag).
5. **Commit the failing test first, then the fix**, when a cheap test exists. If the test would be expensive, keep the reproduction as proof in the reply instead (`Tests kept: none, proof below`).

**Results mode:** steps 1, 3 and 4 are the minimum. Step 5 is optional.
**Team mode:** all steps. Also run `blast-radius` if the fix touches shared code, and say which tests (if any) the fix changes and why.

**Reply:** what was broken, the root cause, the fix, and how you verified it. Paste the failing-then-passing output verbatim.

**Alternatives:** `investigation` if it turns out not to be a bug · `why` alone for "when did this break" · `/loop` for a long hunt.

Adapted from pstack's Bug fix playbook, plus Pocock's `diagnosing-bugs` reproduction gate.
