# Performance

**Measure, change one thing, measure again. No optimisation without a number before and after.**

1. **Define the number:** what is slow or heavy, on which input, measured how (a command that prints it). Take a baseline: at least 3 runs, report the median and spread.
2. **Profile, don't guess.** Use a profiler or timing around the suspect sections to find the top cost.
3. **Change one thing:** the top cost only.
4. **Re-measure the same way.** Keep the change only if the gain is larger than the run-to-run noise, and correctness checks still pass. Otherwise revert it.
5. Repeat from step 2 until the target is met, or the top cost is outside your control.

**Results mode:** stop at the first change that meets the target.
**Team mode:**
- Add the benchmark command to the repo, so the number can be checked again.
- Record the target and the result in the PR.
- A threshold that matters becomes a check (a test or CI step that fails if it regresses).

**Reply:** the number before and after (median and spread), what was changed, what was tried and reverted, and the command to re-measure.

**Alternatives:** `investigation` if the question is "why is it slow" without a target · `prototype` to compare approaches before building one properly.

Shape follows pstack's Perf and Hillclimb playbooks (keep-or-revert loop).
