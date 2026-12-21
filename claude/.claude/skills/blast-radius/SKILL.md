---
name: blast-radius
description: "Find what a change could break outside its own diff, and prove the one fact it is safe because of by running real code. Use for 'blast radius of X', 'what could this break', or a small diff you don't trust."
disable-model-invocation: true
---

# Blast radius

`how` says what the code does, `why` says why it is shaped that way, this says **what a change breaks somewhere else**. Listing callers is not the job (grep does that in a second); the job is the breakage grep won't show.

## How sure are you

A writeup that sounds right is worthless: it reads the same whether or not it's true. For each fact the change's safety depends on, get it as far down this list as is cheap and **say where it stopped**:

1. You said so. Worthless alone.
2. You pointed at the line: a real `file:line`, or the library's own source.
3. You showed the bad case can't happen: walked the failure step by step and it doesn't reach.
4. **You ran it:** a script or test that calls the real code and fails loudly if you're wrong.
5. You reproduced it in the running app.

## Steps

1. **Read the change:** the diff, the symbols it adds, changes and deletes, and what now behaves differently, including what the diff doesn't spell out.
2. **Find the one fact it's safe because of** (e.g. "this only drops cache entries that are already dead"). If it holds, most risks clear at once. Spend the time here, not on a long list of maybes.
3. **Look where grep stops:** the source and pinned version of a library you call; when things run (async, teardown, retries); data that crosses a boundary (API JSON, DB column, wire format, another language reading the same bytes, a feature flag, code three hops downstream). Check `DECISIONS.md` Constraint lines for rules this change touches.
4. **Be honest about each risk:** real likelihood, real cost. Confirmed risks and checked-and-cleared ones in separate lists. Cite real `file:line`; a search that finds nothing is still an answer; never invent a caller or an API.
5. **Prove the one fact** at level 4: write the script, run it, paste the output.

## Hand back

- **What it does,** including the non-obvious part.
- **The one fact it's safe because of,** the level reached, and the proof, or **unproven**.
- **Risks:** how it breaks, `file:line`, likelihood and cost, how to check.
- **Cleared:** what you checked and why it's fine.
- **Before merge:** the cheapest test or repro that would catch the real bug, including your script.

**Alternatives:** `arena` (a big or wide change: ask several independent attempts the same question) · `how` (understand the area first) · the built-in code review (bugs in the diff itself, not its reach).

Adapted from pstack `blast-radius` (MIT, Lauren Tan; see LICENSE-pstack).
