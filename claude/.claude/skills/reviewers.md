# Reviewers: which model checks the work

Shared by `plan-work` (plan reviewer), `review-change` (diff reviewers) and `arena` (runners and judge). **Edit this one file to change reviewers everywhere.**

A reviewer helps most when it **doesn't share the author's blind spots**. gstack measured role-play reviews by the same model at about 0 gain, while independent review of real artifacts paid off. So use the first option in this list that is available:

1. **Another vendor.** Codex CLI (GPT), read-only:
   ```
   codex exec -s read-only --ephemeral --json -C <repo> -o <out-file> "<brief>" > <events-file>
   ```
   Pass the brief and the path of the file to review (the plan or the review package). Read `<out-file>` for its answer; `<events-file>` is its transcript.
2. **Another Claude model.** A subagent with a different `model` from the author (`opus` if the author is on Sonnet, otherwise `sonnet`), started fresh.
3. **The same model, fresh.** A new subagent that sees only the artifact and the brief, never the author's conversation.

Rules for every reviewer:
- It reviews only: no edits, commits, pushes or subagents of its own.
- It gets the artifact and the brief, nothing about how the author got there.
- Add to its brief: "End with the files you opened, the commands you ran and what you skipped." Spot-check that list against its transcript. "No findings" without the list, or with a false one, doesn't count as a review.
- Say in the reply which option ran (e.g. "reviewed by Codex"). If a step was skipped because it wasn't available, say so.
- A tool without subagents or Codex: do the review yourself as a separate pass, and label it "self-review" so nobody mistakes it for an independent one.
