---
name: no-comments
description: "Strip code comments that narrate, apologise for workarounds or hide dead code, flag the code those comments excuse for reshaping, and offer checks for real constraints. Use for /no-comments on a diff or files."
disable-model-invocation: true
---

# No comments

**Scope:** the files or diff the user names, otherwise the current diff against the base branch (including uncommitted work). Comments only. Never touch code outside the scope.

1. **Review:** spawn one fresh subagent with the brief in `reviewer.md` (next to this file) and the scope. A tool without subagents: apply the brief yourself in a separate pass, before looking at anything else. Don't restate its rules to it.
2. **Check its report.** Reject:
   - edits to application code;
   - anything outside the scope;
   - deleting a comment that matches a keep exception;
   - a `RESHAPE` flag whose stated reason is wrong.
   
   Before accepting a deletion of a comment that says `IMPORTANT` or `do not remove`, run `why` on the symbol. Keep the comment only if the record proves an external constraint that still applies. If it's still ambiguous after that, delete it. If the report is bad, rerun it once with the problem named; if the second report is bad too, stop and report open.
3. **Apply accepted deletions.** Fix trivial flags directly: delete the dead path, drop the unused parameter, call the real API.
4. **Reshape flags** (code that needs a comment to be understood): fix in scope if small. If a fix needs a new shape, run `architect` once and stop at the sketch.
5. **Real constraints** ("talk to X first", "this format is fixed by vendor Y"): offer the cheapest check that enforces it (a type, a test, a lint) and wait for approval. Approved → encode it, then delete the comment. Otherwise keep the comment and list it as unenforced.
6. **Report:**
   - comments deleted;
   - comments kept, with the exception each matches;
   - reshape flags and what was fixed;
   - checks offered or added;
   - what remains open.

**Mode note:** in a team or legacy repo, a comment-only cleanup of code you didn't otherwise change belongs in **its own commit** (or PR), not inside a feature change. Reviewers need to see the behaviour change on its own. Without a request, only clean comments on lines your change touched ("mention, don't delete" for the rest).

**Alternatives:** the global rule "comments say why, not what" (for writing) · `unslop` (docs and prose) · the built-in `/simplify` (wider cleanup, not just comments).

Adapted from pstack `no-comments` and its Comment Sicko agent (MIT, Lauren Tan; see LICENSE-pstack).
