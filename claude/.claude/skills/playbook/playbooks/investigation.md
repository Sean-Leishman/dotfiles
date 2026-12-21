# Investigation

**Read-only. The output is a cited answer or a recommendation, not a code change.**

1. **Pick the question type:** *how does it work* → `how`; *why is it like this* → `why`; *what would break* → `blast-radius`; *which option* → continue below.
2. **Trace** the code and the record (vault `DECISIONS.md`, `LOG.md`, `plans/HISTORY.md`, git) for what the question touches.
3. **Write it up:**
   - for an explanation: Overview / Key concepts / How it works / Where things live (`file:line`) / Gotchas;
   - for a decision: the options in a table (what each costs, what each risks, what each rules out later), then your recommendation with reasons.
4. **Check the premise.** If the question assumes something false, say so first.
5. Run `unslop` on the write-up if it is going to other people.

No code changes. If the investigation turns into a fix, stop and hand back with the right playbook named (`bug-fix` or `feature`).

**Reply:** the answer, with sources. For "are we sure?", give your real judgement and why. Mark inferences as inferences, and name what the record doesn't answer.

**Alternatives:** `teach` to learn the area rather than look it up · the vault Study op for an outside topic (papers, docs) rather than this codebase · `grilling` when the question is really an unmade decision.

Adapted from pstack's Investigation playbook.
