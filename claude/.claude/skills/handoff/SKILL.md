---
name: handoff
description: Compact the current conversation into a handoff document for another agent to pick up.
argument-hint: "What will the next session be used for?"
disable-model-invocation: true
---

Write a handoff document summarising the current conversation so a fresh agent can continue the work. Save it as `HANDOFF.md` in the project's vault folder, `$VAULT/07 Projects/<name>/`, where `<name>` is the row in `07 Projects/registry.tsv` whose path is this repo; overwrite any previous one, since only the latest handoff is live. Then add one line under `Open / next` in the newest `LOG.md` entry pointing at it, so a session that starts from `LOG.md` finds it.

If the repo has no registry row, save to `$TMPDIR` (else `/tmp`) instead and tell the user the path; never write it into the repo.

Start the document with the date and time you wrote it, and tell the next agent that every claim was true then but may have moved on: check any state (branches, PRs, issues) before acting on it.

Include a "suggested skills" section in the document, naming which skills the next agent should call the Skill tool for.

Do not duplicate content already captured in other artifacts (`PLAN.md`, `DECISIONS.md`, `LOG.md`, issues, commits, diffs). Reference them by path or URL instead.

Redact any sensitive information, such as API keys, passwords, or personally identifiable information.

If the user passed arguments, treat them as a description of what the next session will focus on and tailor the doc accordingly.
