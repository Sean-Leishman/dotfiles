---
name: how
description: "Use for \"how does X work\", a walkthrough before changing something, or \"where should this live / which layer owns this\". Explains a subsystem's architecture and runtime flow from the code. Use why for the reasons behind it."
disable-model-invocation: true
---

# How

Answer "how does X work?" from the code. If the scope is ambiguous, state your reading and go; the user can redirect.

1. **Check what is already written.** If `.vault/` exists, read the project's `Notes.md` (and the `notes/<area>.md` branch it points to for X). Treat it as a claim to check against the code, not as the answer.
2. **Explain.** Spawn one read-only subagent (Claude Code: the `Explore` agent; a tool without subagents: do it yourself in one pass, reading only) with the question and this brief:

   > Write an architectural explanation for a senior engineer who has never seen this area. Explore the code and give them a mental model good enough to start changing it confidently: Overview, Key concepts, How it works (the runtime flow, step by step), Where things live (`file:line`), Gotchas. Read only. Cite real paths; never invent a caller.

3. **Present** its answer. Light edits for clarity are fine; don't rewrite it. Where it contradicts `Notes.md`, say so in one line.

**Then offer, don't do:** save it as a proposed diff to `Notes.md` or `notes/<area>.md` (documentation; the user approves), or `/teach` to be quizzed on it if the user wants to *learn* this area rather than look it up.

**Alternatives:** `why` (reasons, history) · `blast-radius` (what a change here would break) · `codebase-design` (judging the interface, not explaining it) · `/teach` (retrieval practice on it).

Adapted from pstack `how` (MIT, Lauren Tan; see LICENSE-pstack).
