# Prototype

**You own the decision, not the code. The prototype is throwaway.** This is the one playbook where "smallest change" and the quality bar flip: speed over polish, no tests, no abstractions. The rigour goes into picking the right option cheaply.

1. **Name the decision** the prototype exists to make: which layout, which approach, which library, whether X is fast enough. No decision means no prototype; use `feature` instead.
2. **Build in a scratch directory**, outside the production source. Use the lightest thing that shows the idea: a script, a single HTML file, a notebook.
3. **Compare variants side by side.** Build 2–3, behind one switch (a flag, a key press, an argument), each labelled. Include one the user didn't ask for.
4. **Observe** the thing being decided: a screenshot, timings, output. The observation is the test.
5. **Recommend.** Give the variants, the evidence, the trade-offs and your pick.
6. **Hand over.** The chosen direction goes to `feature` (or `architect`) for the real build. **Never promote prototype code into production as-is.**

Same in both modes. In team mode, record the decision as a `D-NNN` with the evidence linked.

**Reply:** the variants, the evidence, the trade-offs, the recommendation, and the scratch path. Say plainly that it is throwaway.

**Alternatives:** `architect` (sketch on paper instead of building) · `arena` (independent attempts at the real thing) · a spike step inside `big-work`.

Adapted from pstack's Prototype playbook.
