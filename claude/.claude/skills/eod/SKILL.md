---
name: eod
description: End-of-day agents. Triage tickets, research RFC open questions, digest repos and PRs, and check vault health. Writes dated reports into the vault; never posts anywhere.
disable-model-invocation: true
---

Run the end-of-day jobs and leave reports for the user to read tomorrow. Nothing here acts on the outside world.

## Hard rules

- **Write only into `$VAULT`**: the report files below, one Inbox line, and `vault-project roll-log`. Never edit code, commit, push, or change a plan, RFC or decision.
- **Never post.** No Jira comments, no GitHub comments or reviews, no messages. A comment worth posting is written into the report under `## Draft comments (not posted)`, for the user to approve in a later session.
- **Budget:** at most 3 background agents per job (one per project, ticket or RFC). Each gets a fresh context and returns only its report section. If there is more work than that, cover the most recently active and list the rest as skipped.

## Scope

Projects are the rows of `$VAULT/07 Projects/registry.tsv` whose repo exists on this machine, plus vault-only projects that have `rfcs/` or `plans/active/`.

## Jobs

1. **Vault health.** Run `$VAULT/scripts/vault-project check`. For each project it flags with more than 5 LOG entries, run `vault-project roll-log <name>`. Report every other warning as-is: splits by area need the user's approval, so never do them here.
2. **Repo and PR digest.** If you were given an input file (the cron wrapper collects git and `gh` output into one), read it rather than running git yourself. Per repo: the last 24 hours of commits (`git log --all --since='24 hours ago'`), since the run may start after midnight, uncommitted work left behind, and, if `gh` is authenticated, PRs awaiting the user's review and the user's own PRs with new comments.
3. **Ticket triage.** With the machine's configured Jira tool (if there is none, skip and say so): the user's open assigned tickets. Match each to its plan in `plans/active/` by key. Per ticket: where it stands, the next step, and anything missing from the ticket that blocks it. Draft any comment; never post it.
4. **RFC open questions.** For RFCs with status `draft` or `accepted`, and for active plans, collect their open decisions and questions. Research each one in the code, the docs and the web, and write findings with sources. Mark which question each finding answers. Do not edit the RFC or plan.

## Output

Per project and job, `$VAULT/07 Projects/<name>/reports/YYYY-MM-DD-<job>.md` (`<job>`: `vault-health`, `digest`, `tickets`, `rfc-questions`). Each file has frontmatter with `visibility: private` and `type: eod-report`. Skip a file when a job has nothing to say for that project.

If anything was written, add one line at the bottom of `$VAULT/08 Trackers/Inbox.md`:
`- [ ] Read EOD reports YYYY-MM-DD: [[<project>]] (<jobs>), …`

End by printing the list of report paths.
