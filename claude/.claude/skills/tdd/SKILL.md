---
name: tdd
description: "Test-first, in vertical slices: agree the seams to test with the user, then one failing test → the least code to pass → repeat. Use for /tdd, 'red-green', or building a feature or fix test-first."
disable-model-invocation: true
---

# TDD

Red → green, one slice at a time, at seams agreed up front. Read `GLOSSARY.md` if the project has one, so test names match the domain language, and respect the `DECISIONS.md` Constraint lines for the area.

## 1. Agree the seams first

A **seam** is the public boundary where you observe behaviour without reaching inside. Before writing any test, list the seams you propose to test, each with one line on **what it catches and what it misses**, and confirm them with the user. No test is written at an unconfirmed seam. This puts the effort on the critical paths, not on every edge case. If the interface itself is in question, use `codebase-design` for the vocabulary.

**Team/legacy mode:** if the area has no tests, first write characterisation tests that record what the code does *now* (the `refactoring` playbook, step 1). Then the new behaviour's tests.

## 2. The loop

- **Red first.** Write one failing test at an agreed seam. Run it and see it fail *for the right reason*.
- **Green.** Write only enough code to pass it. No anticipating later tests, no speculative features.
- **Repeat**, one seam, one test, one minimal implementation per cycle. Each test is a tracer bullet that responds to what the last cycle taught you.
- **Refactoring is not part of the loop.** It belongs to review (`review-change`) or its own `refactoring` pass.

## 3. What makes a test worth keeping

Tests verify behaviour through public interfaces, so the code can change entirely without breaking them. A good test reads like a specification ("user can check out with a valid cart"). Reject these:

- **Implementation-coupled:** mocks internal collaborators, tests private methods, or checks through a side channel (querying the database instead of the interface). The tell: it breaks on a refactor when behaviour didn't change.
- **Tautological:** the expected value is computed the way the code computes it, so the test can never disagree with the code. Expected values come from an independent source: a known-good literal, a worked example, the spec.
- **Mock drift:** a mock returns or raises something the real dependency never would. Base mocks on a recorded response, the dependency's docs or types, or a contract test. Mock only at system boundaries (network, clock, filesystem, third parties).
- **Horizontal slicing:** all the tests first, then all the code. It tests imagined behaviour and locks in test structure before you understand the problem.

**Keep it proportionate.** One test per behaviour, not per code path. If proving a fix needs an expensive test that wouldn't clear the repo's bar, prove it with a throwaway reproduction instead and say so (`Tests kept: none, proof below`).

**Reply:** the seams agreed, the tests written (each red, then green), and what is deliberately left untested and why.

**Alternatives:** the `bug-fix` playbook (reproduction-first, when a full TDD loop is overkill) · `blast-radius` (to find the seam worth testing) · no tests, in results mode, when a run of the real thing is the proof.

Adapted from Matt Pocock's `tdd` (MIT; see LICENSE-mattpocock-skills).
