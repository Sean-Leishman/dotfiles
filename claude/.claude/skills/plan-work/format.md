# PLAN.md format (tier 2)

Keep it short enough to read at the start of every session. Detail belongs in the code, decisions in `DECISIONS.md`, history in `LOG.md` and `plans/HISTORY.md`.

```markdown
# <project>: <what this plan delivers>

**Goal:** one or two sentences.
**Done when:** the command or observable result that proves it.
**Mode:** results | team    **Tier:** 2    **Reviewed by:** <reviewer from reviewers.md>

## Constraints
- D-NNN: <Constraint line, copied word for word>

## Shape
<the architect pick in 1–3 lines: the two options, the choice, why>

## Slices (landing order)

### S1: <one change>
- Blocked by: none
- Files it may touch: `src/a.py`, `tests/test_a.py`
- Change: <the one thing this slice does>
- Visible result: <what someone would see working>
- Verify:
  - [ ] unit: `<command>`
  - [ ] live: <a concrete scenario on the real thing, plus what counts as a pass>
  - [ ] perf (only if it matters): <the metric, the baseline, the number that fails>
- [ ] done

### S2: …
- Blocked by: S1

## Review focus
- <the risky input or case> → checked by <S-n verify line>   (3–5 of these)

## Open decisions
- <question>, decided by <whom or what>

## Out of scope
- <deliberately not in this plan>
```

Rules:
- **One slice is one change with its own evidence**: it cuts through every layer it needs, and can be checked on its own.
- Slices that are independent say so (`Blocked by: none`). Two slices that touch the same files are ordered.
- Tests alone don't verify a slice that changes behaviour someone uses. Include the live check.
- Tick boxes as you go; a plan that ships is folded into the `LOG.md` entry and cleared.
