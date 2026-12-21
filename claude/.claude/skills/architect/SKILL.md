---
name: architect
description: "Sketch two different shapes (types, signatures, module boundaries) before writing code and pick one. Use for /architect, 'design this', or a change that crosses a function or module boundary where jumping to code would lock in the wrong shape."
disable-model-invocation: true
---

# Architect

1. **Trace** every part of the system the change touches (`how` if the area is unfamiliar). Check `DECISIONS.md` Constraint lines: a shape that breaks one is out.
2. **Sketch two genuinely different shapes**: types, function signatures, module boundaries, who owns which state. Not one shape and a strawman.
3. **Pick** the one where each piece of state has one owner, each task has one way to do it, and callers need to know least. Prefer the smaller interface when tied. If workarounds keep appearing in both, redesign instead of patching.
4. **Show** both sketches and the pick in a short table, then stay in the loop while the code fills in: if the implementation fights the shape, stop and re-sketch rather than bend it.
5. A load-bearing choice → offer a `D-NNN` entry in `DECISIONS.md` with its Constraint line.

**Alternatives:** `arena` (large or contested design: several independent attempts) · `codebase-design` (deep-module vocabulary to judge an interface) · the `prototype` playbook (when running something would settle it faster than sketching) · `grilling` (when the open question is the requirement, not the shape).

Adapted from pstack `architect` (MIT, Lauren Tan; see LICENSE-pstack).
