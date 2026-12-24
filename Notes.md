# Notes

Running log of decisions made in this repo. Newest first.

### 2026-12-24 — meta thread

- A mode of the `lanes` skill, not a new tool: `night-shift` already ran tasks well, but stopped when nobody filled its queue. The meta thread proposes the batches; you still approve each one.
- The morning check is Dara's loop from Matt Feroz's "We Maintain T3 Code" video, minus its automatic merge.
- Two lanes by default, because the homelab box has 15 GB of memory and little of it free.

### 2026-12-24 — lanes on other machines

- `agent-lane --on <ssh host>:<repo>` sends the script over ssh instead of installing it, so there is one copy. Chosen over Herdr, which would replace the sidebar and doesn't do jj lanes.
- The record of lanes stays on the machine that started them. The picker (`prefix e`) asks each machine in that record what is running, so agents started by hand there show up without anything linking back.
- `systemd/tmux-boot.service` starts tmux at boot on machines that enable it. Continuum's own restore and boot unit aren't used: its restore did nothing in 6 of 15 simulated restarts on pop-os; calling resurrect directly worked in 15 of 15.
- pop-os has tmux 3.2a: it calls Codex "node", and without a UTF-8 locale (ssh commands have none) it prints tabs as "_".

### 2026-12-23 — agent lanes

- `agent-lane` plus the `lanes` skill: one checkout and tmux window per agent, with a Claude session as orchestrator. Setup and use: `docs/ai.md`.
- Built on tmux rather than moving to T3 Code or Herdr: the sidebar, pickers, review and restore were already here. T3 Code would add a phone app and PR review; Herdr, several machines in one list.
- Lanes are found by folder, not a tmux pane option: options are lost when resurrect rebuilds the panes.
- jj 0.48 can start a new workspace from the empty root commit, so `agent-lane` passes `-r @-`.
- agenmux reports an agent as idle while it shows some menus (folder trust, Codex's model switch). `agent-lane send` once accepted a model switch that way, so it also reads the screen for a menu first.

### 2026-11-28 — tuicr: agent replies, correct session for clearing

- Agents reply inside tuicr: the delivered prompt gives a `tuicr review add ... --username "agent: <model>"` command per comment. The launcher now builds the prompt from the saved session (not the export) and skips `agent:` authors, so replies are never sent back.
- Sent comments are no longer deleted: `review delete`/`clearc` drop the whole session file once it is empty (no comments, no marks, no live tuicr), so the agent's reply had nowhere to land. The launcher now records sent ids in `~/.local/share/tuicr-popup/delivered-ids` and skips them; question and reply stay side by side until deleted in the TUI.
- Bug fixed: the `tuicr-session:` slug on stderr is printed at startup, before the commit picker; picking a commit switches session, so the launcher was clearing the wrong one and comments got resent. Slug now comes from the export's `## Session:` line, else the repo's session updated since launch, else stderr.
- In tuicr, `R` marks a hunk reviewed and hides it with its comments; `R` again unhides.

### 2026-11-19 — tuicr review workflow, agenmux, opencode plugins

**What was built**

- `bin/.local/scripts/tuicr-popup`: opens tuicr in its own tmux window, hands the review back. `prefix R` pastes it into the launching pane; `/tuicr` in Claude Code (mod, `claude-plugins/tuicr`) and opencode (TUI plugin, `opencode/.config/opencode/plugins/tuicr`) run it with no model turn and submit the comments as a prompt.
- agenmux via tpm (`prefix A` sidebar, `prefix e` popup) plus an agent count in the status bar.
- `detach-on-destroy off`: closing a session's last window goes to the last-used session.

**Decisions and why**

- tuicr over Plannotator/Crit/revdiff: wanted a terminal reviewer; revdiff has no Alacritty overlay; Hunk's notes run agent to human, the wrong way.
- Own window, not a tmux popup: asked for after trying the popup.
- Comments are cleared after each send and appended to `~/.local/share/tuicr-popup/reviews.md`; recurring comments there are candidates for CLAUDE.md rules or lints.
- Slash commands moved from markdown commands to a mod / TUI plugin because the markdown versions cost a model turn just to launch.

**Hard-won facts**

- tuicr exports only on `:wq`/`:x`/`ZZ`/`y`; after `:q` the comments are in the saved session, which resolves only from the repo root. The launcher cds to the root and reads the session as a fallback.
- tuicr names a session on stderr even when it saved none (no comments); treat lookup failure as "no comments".
- From a parent repo tuicr shows a submodule as a one-line pointer change; review from inside the submodule.
- agenmux fills `#{agenmux}` only during first-time setup, and the tokyo-night theme rewrites status-right on every load, so the placeholder never sticks. The config calls the documented `agenmux status` command instead.
- tpm clones agenmux past its release tag, so it builds its engine with cargo on first load.
- A Claude Code session keeps refusing a mod's command name that a user markdown command held when the session started (seen once; it cleared without a restart).
- opencode 2.3.0 TUI plugins: `router.current()`, `data.session.create` and `data.session.prompt` are undocumented, found by inspecting the context. Same for server plugins' tool-event `sessionID` and `session.execution.*` events. Expect breakage on upgrade.
- A markdown command and a plugin slash command with the same name both show in opencode's menu, and the markdown one wins on Enter.

**Open**

- Real usage is unproven: as of 2026-11-18 no real review had delivered comments on this machine.
- opencode: the no-comments toast and question logging in md-log are unconfirmed.
- Possible upstream issue for agenmux's placeholder not being refilled on reload (not filed).

### 2026-11-29 — personal skills as plugins

- mock-interview lives in its own private repo (Sean-Leishman/claude-mock-interview) so dotfiles can stay public; both it and teach are listed as a GitHub source (Sean-Leishman/claude-teach, a private repo, so a new machine needs git auth to GitHub).
- ponytail is not republished. It is upstream DietrichGebert/ponytail (MIT); install it from there. The local ~/.claude copy is an older snapshot.
- `plugin marketplace add` has no subpath option. For a marketplace in claude-plugins/, a new machine declares it in extraKnownMarketplaces with `path`.
- Open: agents/svg-maker.md in claude-teach hard-codes ~/Projects/claude-teach/scripts/svg-check.sh, so it breaks where that repo isn't cloned.
- Tested with an isolated CLAUDE_CONFIG_DIR: a GitHub plugin source the machine can't reach fails only its own install ("Repository not found"). The marketplace still adds and other plugins are fine. Clones go over SSH.
- Marketplace moved to the repo root (.claude-plugin/marketplace.json, sources ./claude-plugins/<name>). Tested: `plugin marketplace add owner/repo --sparse <subdir>` still looks for the file at the root, and the CLI doesn't pick up a marketplace that's only declared in settings (extraKnownMarketplaces with `path`). A root file is the only setup a plain `marketplace add Sean-Leishman/dotfiles` handles.
