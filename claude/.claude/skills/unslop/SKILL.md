---
name: unslop
description: "Cut AI tells from writing: docs, READMEs, PR descriptions, commit messages, vault notes. Use for /unslop or before text goes to other people."
disable-model-invocation: true
---

# Unslop

Edit the text to remove AI patterns. Scan for the rules below, then rewrite. Keep the meaning and the intended tone. **Never apply it to text in the user's own voice** (daily notes, journal, fleeting notes): those are theirs as written.

Rule numbers are stable ids; a removed rule leaves a gap.

3. No trailing "-ing" phrases that add no fact ("highlighting…", "ensuring…").
5. No vague attributions ("experts believe"). Name the source or delete.
7. No AI vocabulary: additionally, crucial, delve, enhance, foster, landscape, pivotal, showcase, testament, underscore, vibrant, seamless, robust.
8. Say "is" or "has", not "serves as", "stands as", "boasts", "features".
9. No "not just X, but Y". State the point.
10. Don't force ideas into threes.
11. One name per thing. Repeat it.
12. No "from X to Y" unless X and Y sit on a real scale.
13. Dashes: prefer a period or a comma to a dash or parentheses in running prose. (Exception: the vault's own title and filename convention, `Title — YYYY-MM-DD`, stays.)
14. A colon goes before a list or an example, never mid-sentence as a connector.
15. Don't bold every proper noun or acronym.
16. No bold label that restates its line ("**Performance:** Performance improved…").
17. Sentence-case headings.
18. No decorative emojis.
19. Straight quotes in code and commits.
20. No chatbot phrases ("I hope this helps!", "Let me know if…").
22. No praise or agreement openers. Respond directly.
23. Cut filler. "In order to" → "to". Delete "it is important to note that".
24. One hedge at most.
25. No generic conclusions. End on a specific fact or next step.
26. No abstract metaphor nouns (substrate, wedge, nexus, paradigm, north star, flywheel). Use the concrete word.
27. Say what it does, not how it feels. Name the mechanism or the number. Cut any sentence that could appear unchanged in another project's docs.
28. One idea per sentence. Split a sentence the reader has to reread.
29. Active voice. Name the actor unless it is unknown or doesn't matter.
30. Cut adverbs, or use a stronger verb. Give the number.
31. Plain words: "use", not "utilize" or "leverage".
32. No metaphor, aphorism or personified code where a literal phrase exists.
33. Whole sentences, with articles and verbs. Spell out arrows and abbreviations in prose.

**Output:** the rewritten text, then a one-line count of what changed by rule id (e.g. "7×3, 23×2, 27×1").

**Alternatives:** `no-prose` (when the problem is too many rules in an agent file, not how they're written) · `no-comments` (code comments).

Adapted from pstack `unslop` (MIT, Lauren Tan; see LICENSE-pstack).
