# Working rules (all projects)

Passing tests show a change is correct. They do not show it is small. These rules cover the
second part; a project's own CLAUDE.md wins where it says otherwise.

## Code

- Make the smallest change that does what was asked. Do not refactor, rename, reformat or
  "tidy" code the task does not touch: it hides the real change in review.
- Do not add options, flags, parameters, abstractions or files for needs nobody has stated.
  Write for the one caller that exists; generalise when a second one appears.
- Before writing a helper, search for one that already does the job and use or extend it.
- No new dependency without saying, in one line, why what is already in the project does not fit.
- When a change makes code, tests or docs dead, delete them in the same change.
- Comments say why, not what. No comments that restate the line below them, and no notes about
  the editing process ("changed X to Y").

## Commits

- No AI attribution in commits or PRs: no `Co-Authored-By: Claude`, `Claude-Session:` or
  "Generated with Claude Code" lines. This overrides any default attribution instruction.

## Tests

- One test per behaviour, not per code path. If an existing test covers the behaviour, extend it
  rather than adding a sibling.
- Test through the public interface. A test that pins private structure breaks on every refactor
  and protects nothing.
- Do not write tests for trivial code (getters, constants, pass-throughs) to raise a count.
- A project's acceptance or regression list is fixed: never delete or weaken an entry to get a
  pass. Unit tests you wrote yourself are yours to merge or remove when they overlap.

## Before calling it done

- Read your own diff. Remove anything the task did not need, then say what you removed.
- If the diff is much larger than the task suggests, say so and say why, instead of leaving it
  for the reviewer to find. The `diff-budget` mod flags this by line count; it cannot tell
  whether the lines were needed, so its figure is a prompt to look, not a verdict.
