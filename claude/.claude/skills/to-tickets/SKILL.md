---
name: to-tickets
description: Break an RFC, a plan, a Jira ticket or the current conversation into tracer-bullet slices, each declaring what blocks it, written as one vault plan per slice under plans/active/.
argument-hint: "An RFC slug, a ticket key, a plan path, or nothing to use the conversation"
disable-model-invocation: true
---

# To Tickets

Break work into **tickets**: tracer-bullet vertical slices, each declaring the tickets that **block** it. In the vault a ticket is a **plan**: one file in `plans/active/`, one hand-off.

The project is the row in `$VAULT/07 Projects/registry.tsv` whose path is this repo; its folder is `$VAULT/07 Projects/<name>/` (reachable as `.vault/07 Projects/<name>/`). Read the *Plan revisions* and *Tickets, RFCs and hand-offs* sections of `$VAULT/04 Indexes/Working with Claude.md` first: they fix the file names, frontmatter and revision rules this skill writes to. If the repo has no registry row, stop and tell the user; do not write plans into the repo.

## Process

### 1. Gather context

Work from what is already in the conversation. If the user passed an argument, read it in full:

- an RFC slug → `rfcs/<slug>.md` and its `rfcs/HISTORY.md` entries;
- a ticket key → read the ticket (summary, acceptance criteria, comments) with whatever Jira tool this machine has; if none, ask the user to paste it;
- a plan path → that plan.

### 2. Explore the codebase (optional)

If you have not explored the code yet, do so. Use the project's `GLOSSARY.md` vocabulary in titles and descriptions, and respect the **Constraint** lines in `DECISIONS.md` for the areas you touch.

Look for prefactoring that makes the work easier: "make the change easy, then make the easy change."

### 3. Draft vertical slices

<vertical-slice-rules>

- Each slice cuts a narrow but COMPLETE path through every layer (schema, API, UI, tests): vertical, NOT a horizontal slice of one layer
- A completed slice is demoable or verifiable on its own, by commands from the repo's `## How to verify`
- Each slice is sized to fit in a single fresh context window: one hand-off, one worktree, one tuicr review
- Any prefactoring comes first

</vertical-slice-rules>

Give each slice its **blocking edges**: the other slices that must be done before it can start. A slice with no blockers can start immediately.

**Wide refactors are the exception to vertical slicing.** A **wide refactor** is one mechanical change (rename a column, retype a shared symbol) whose **blast radius** fans across the codebase, so no vertical slice can land green. Sequence it as **expand–contract**: first expand (add the new form beside the old so nothing breaks); then migrate call sites in batches sized by blast radius (per package, per directory), each batch its own slice blocked by the expand; finally contract (delete the old form) in a slice blocked by every batch. When even the batches can't stay green alone, keep the sequence but let them share an integration branch that all block a final integrate-and-verify slice; green is promised only there.

### 4. Quiz the user

Present the breakdown as a numbered list. For each slice show:

- **Title**: short descriptive name
- **Blocked by**: which slices, if any, must finish first
- **What it delivers**: the end-to-end behaviour it makes work

Then ask, with the AskUserQuestion tool, whether the granularity is right (too coarse / too fine), whether each blocking edge is real, and whether any slices should merge or split. Iterate until the user approves.

### 5. Write the plans

Write one file per approved slice in `plans/active/`, in dependency order (blockers first):

- **Name:** `<KEY>-<slug>.md` when the slice has its own Jira ticket; otherwise `<parent>-<NN>-<slug>.md`, where `<parent>` is the RFC slug or the source ticket key and `NN` counts from `01` in dependency order.
- Record each new file as **v1** in `plans/HISTORY.md`, as the *Plan revisions* convention describes.
- `PLAN.md` becomes (or stays) the index: one line per active plan with its key or name, one-line goal, status and path.
- For an RFC, add the new plans to its child-plan list. Listing children is bookkeeping, not a revision: do not bump `version`.

Never create, edit or transition Jira tickets. If a slice should have its own ticket, say so; the user makes it, and you rename the file to its key. A comment back to the source ticket (e.g. the breakdown) follows the vault rule: draft it, show it, post only after the user approves that comment.

Do not modify the parent RFC's content or the source ticket.

<plan-template>

---
title: PLAN — <slice title>
created: <YYYY-MM-DD>
type: project-plan
visibility: private
ticket: <KEY>                  # only when the slice has its own ticket
parent: <rfc-slug> v<N>        # only when it implements an RFC
blocked_by: [<file stems>]     # [] when it can start now
status: ready
---

# PLAN — <slice title>

## Ticket

Summary, acceptance criteria and link copied from Jira. Omit when there is no ticket.

## What to build

The end-to-end behaviour this slice makes work, from the user's perspective, not a layer-by-layer implementation list.

## Acceptance criteria

- [ ] Criterion 1
- [ ] Criterion 2

## How to verify

Which commands from the repo's `## How to verify` prove the criteria, plus any slice-specific check (a test name, a command and its expected output).

## Blocked by

The plans that gate this one, by file stem, or "None (can start immediately)".

</plan-template>

Avoid file paths and code snippets in the plan body: they go stale. The exception is a snippet a prototype produced that encodes a decision more precisely than prose (state machine, schema, type shape): inline the decision-rich part and say it came from a prototype.

### 6. Check and hand off

Run `$VAULT/scripts/vault-project check` and fix what it flags for this project.

Then name the **frontier**: the plans whose blockers are all done. Each frontier plan is one hand-off, in its own worktree, reviewed in tuicr before the plans it unblocks start.
