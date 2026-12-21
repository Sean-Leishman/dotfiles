# Refactoring

**The structure changes. The behaviour does not.** If the cleanup uncovers a bug or a missing feature, split it out: ship the structural change first, then the fix.

1. **Pin the behaviour before moving anything.** Write a characterisation test, snapshot or equivalence script that records what the code does *now*, including odd behaviour. Check each pin can fail (break it once on purpose). Type checks and lint are not a pin. **Team/legacy:** the agent may not edit the pinning tests from here on. If one has to change, stop and ask.
2. **Name what's missing.** What concept or boundary would make this code obvious? If the shape is already clear and local, boring code stays.
3. **Target shape.** How would you build it today? Crosses a function boundary → `architect`.
4. **Subtract before you add.** Delete dead code, collapse one-caller wrappers, drop redundant checks, *then* introduce the new shape.
5. **Move in small steps, keeping the pin green after each.** For an API change, migrate every caller and delete the old API in the same change: no compatibility shims or parallel paths, unless other teams call it. In that case use expand–contract: add the new path, move the callers over PR by PR, then delete the old one. Check every rename against strings, configs and docs, not just symbols.
6. **Prove nothing changed** on the real artifact: the pin, plus an old-vs-new output diff for a larger reshape.
7. **Keep it only if it reads better.** If the diff doesn't make some code easier to understand, revert it.
8. **Commits in order:** the deletions, then the reshape, then follow-up cleanup.

**Results mode:** steps 1, 4, 5 and 6. A quick snapshot is enough for the pin.
**Team mode:** all steps, with a separate PR from any behaviour change. State the readability gain in the PR description.

**Reply:** what structure changed, the pin it was held against, the proof nothing changed, what got easier to read, and what was reverted. No new behaviour.

**Alternatives:** `no-comments` / `/simplify` for small cleanups · `improve-codebase-architecture` to find what's worth refactoring · `codebase-design` for the interface vocabulary.

Adapted from pstack's Refactoring playbook. Expand–contract and test-locking come from the legacy-codebase research.
