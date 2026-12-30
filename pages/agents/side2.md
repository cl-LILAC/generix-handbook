---
id: side2
title: "Which machine owns this shell?"
label: "SIDE2"
precis: "Find a shell from Generix, check its host and distinguish a tab from a running process."
type: concept
reader: both
status: draft
part: agents
order: 10
aliases:
  - side2d
  - side2ctl
  - side2.v2
  - agent.v1
  - Nanocoder
covers:
  - file:generix/lisp/atlas-live.lisp
  - mode:side2
  - app:side2-mission-control
  - key:open-side2-mission-control
  - key:open-workbench
  - file:generix/apps/side2/side2-workbench.lisp
  - file:generix/apps/side2/side2-ui.lisp
  - file:generix/apps/side2/side2-dialogs.lisp
  - file:generix/apps/side2/side2-cleanup.lisp
  - file:generix/apps/side2/side2-activity.lisp
  - file:generix/apps/side2/side2-detach.lisp
  - file:generix/apps/side2/side2-actions.lisp
  - file:generix/apps/side2/side2-client.lisp
  - file:generix/apps/side2/side2-ui-ext.lisp
  - file:generix/apps/side2/side2-chat-ui.lisp
  - file:generix/apps/side2/side2-markdown.lisp
  - sym:side2-terminal-path-at-cell
  - sym:open-file-at-line
  - file:generix/lisp/session.lisp
  - file:cl-side2/src/client.lisp
  - file:cl-side2/src/model.lisp
  - file:side2d/rust/crates/side2-core/src/terminal_timestamps.rs
  - file:side2d/rust/crates/side2-core/src/proc_probe.rs
  - file:side2d/rust/crates/side2-core/src/proc_probe/agy.rs
  - file:side2d/rust/crates/side2-net/src/server/resume.rs
  - file:side2d/rust/crates/side2-core/src/transcript_watch.rs
  - file:side2d/rust/crates/side2-net/src/transcript_lookup.rs
  - file:side2d/rust/crates/side2-vt/src/nanocoder.rs
  - presentation:side2-space
  - presentation:side2-tab
  - presentation:side2-pane
  - cmd:select-side2-shell
  - cmd:add-side2-shell
  - presentation:side2-prompt
  - presentation:side2-agent
  - cmd:side2-answer-prompt
  - cmd:side2-cancel-prompt
  - file:generix/apps/side2/side2-cl-backend.lisp
  - cmd:create-side2-space
  - cmd:create-side2-tab
  - cmd:select-side2-space
  - cmd:select-side2-tab
  - cmd:focus-side2-pane
  - cmd:rename-side2-space
  - cmd:open-side2-cleanup
  - cmd:detach-side2-host
  - cmd:detach-side2-space
  - cmd:detach-side2-tab
  - cmd:detach-side2-agent
  - cmd:side2-toggle-sidebar-only
  - sym:side2-app-may-claim-terminal-p
  - sym:side2-session-display-state
  - sym:side2-session-prompt
  - sym:toggle-side2-activity-overlay
verified: "2026-12-22 generix@c67eb49 cl-side2@95c943c side2d@5a2eaf6"
---

# Which machine owns this shell?

A shell is running a long build. You want to check it from another screen and go back to what you were doing. The useful address is **host, then session**. A space and tab help you find it. The terminal process lives with SIDE2 on the host. Generix and [[cadrlet|Cadrlet]] can each have a view of it.

## Find the right shell {#find}

Opening {app:side2-mission-control} can connect to a local daemon and configured remote hosts. Use a setup where you're ready to contact those machines. You can follow the [[side2#views|trace below]] without a running service.

Selecting a terminal can mark it viewed. The embedded Workbench view can automatically [[terminals#size|claim its size]], changing the grid on another person's screen. For a shared terminal start with the standalone window, check for **observer** and skip the Workbench step. An observer with input permission can still send keystrokes.

**No side2d endpoint** is expected in the [[inside-generix#practice|practice desktop]]. It starts with automatic connections disabled. **RECONNECT ALL** has no hosts to retry. Follow the trace here or [[two-writers#run|try a private daemon with two clients]] from the Handbook checkout.

In a configured session open the standalone window with {key:open-side2-mission-control}.

1. If you see **Spaces & Shells**, press **CMPT** to leave compact mode. Wait for **CONNECTED** and for **(syncing)** to clear. This badge reports the local endpoint or the first available entry. Locate your actual host under **Daemons / Spaces / Tabs / Shells**.
2. With a terminal you can resize, press {key:open-workbench}, then `Ctrl+Alt+S` for the embedded {mode:side2} view. Press `Ctrl+K` (or `Ctrl+Shift+K` from any Workbench mode) to open the unified Workbench Quick-Jump pre-filtered to `#` (**Agents & Shells**). In the standalone Mission Control window, `Ctrl+K` still opens its dedicated finder (`#` tabs, `/` spaces, `:` hosts, `@` agents, `$` shells). Move with the arrows, check the host and tab before choosing a shell, press Enter to jump and Escape to back out.

Remember the words of a message instead of a shell name? In [[first-steps#atlas-chat|Meta-Run]], type `?` followed by the phrase. On a `[CHAT]` row, Return takes you to the shell in Workbench and `Ctrl+Return` shows the matching message. Check the host in the chooser if the same agent appears on two machines.

The **DETACH** button in the Workbench header opens or focuses the standalone Mission Control. It leaves the embedded view in place. Neither moving to another mode nor opening a second window creates a second copy of the process.

## Follow a Markdown file back to its host {#markdown}

Suppose both machines have a file called `README.md`. Check the host above the shell before following the link.

1. In **Terminal**, click a visible path such as `docs/guide.md:12:4` or the label in `[Guide](docs/guide.md#L12)`. Keep the link on one screen row. A drag selects text. `Ctrl+click` opens immediately.
2. In **Chat**, click the label, a path in the text or its file button. With the text focused, use the left and right arrows to choose a link and Enter to open it.
3. For a local file, look in [[editor#pickers|Workbench's editor or Notes]]. You have the original file. A remote file opens in a separate **[read-only]** window named for the host and path. Close that window to dismiss the copy. Open the link again to fetch a newer copy.

Both `.md` and `.markdown` work. A path can be absolute, start with `~/` or use the directory SIDE2 reports for the pane or space. Use an absolute path if the shell has since changed directory. For spaces in a link destination try `[Guide](docs/my%20guide.md)`. An HTTP or HTTPS link (or local `.html` file) opens in Generix's default browser ({setting:default-browser}, stock `"firefox"` — routing through the live Firefox bridge when connected, or launching Firefox directly).

Remote viewing needs an SSH destination configured for that peer, a trusted host key and a login that works without a prompt. Only open links from sources you trust. The viewer requests a readable regular file of at most 1 MiB and displays its UTF-8 source. A failed remote lookup never substitutes your local `README.md`.

## Preview a change without making one {#add}

Click **MANAGE** (`Ctrl+Shift+M`) on a connected host to open the unified **Create / Rename / Delete** modal. **+ NEW** (`Ctrl+N`) opens the same modal directly on **CREATE**, and **DELETE** (`Ctrl+Shift+D`) opens it directly on **DELETE**.

Inside the modal, explicit **Host → Space → Tab → Shell** picker cyclers let you verify or change every level of the target without leaving the dialog. Switch between **SPACE**, **TAB**, and **SHELL / AGENT** (under **CREATE**, choose a starter template — `shell`, `claude`, `codex`, `agy` or `nanocoder` — and compare **CURRENT TAB** with **NEW TAB**). Watch the **live ASCII tree preview** update before committing: additions appear as `[+ ...]`, renames as `[~ ...]`, and removals as `[- ...]`. Choose **CANCEL** or press `Escape` to back out cleanly. This is a safe rehearsal before a command starts on another machine.

To rename the shell you are currently looking at without opening the full modal, press `F2` even while keyboard focus is inside the terminal grid. The inline quick-rename bar displays a `<host> / <space> / <tab>` breadcrumb above the input so you can verify which shell you are naming. You can also right-click any Space, Tab, or Shell row in the navigation tree to open its context menu (**Rename**, **Delete / Close**, **Detach into Window**, and **Copy CWD**); **Delete / Close** routes through the pre-targeted confirmation dialog so a misclick never kills a live agent. Hovering the prominent shell identity button in the terminal header (or any truncated sidebar row) displays a Toolkit Tooltip with the full untruncated name, host/space/tab location, status, and working directory. `F2`, `Ctrl+N`, `Ctrl+Shift+M`, `Ctrl+Shift+D`, `Ctrl+Shift+T`, and `Ctrl+Shift+[` / `]` are intercepted by `ui-side2-terminal` before PTY input forwarding so the running program never receives them as escape sequences.

For the [[terminals#marker|process experiment]], use a disposable host where you can launch a shell. Open **CREATE** (`Ctrl+N`), choose **SPACE**, enter a distinctive name like `lamp-test`, keep **shell**, give an existing absolute directory on that host or leave **CWD** empty and press **CREATE** once. Expect a new space with a starter tab. Wait for it to appear. If the space appears alone, select it and check for the tab before adding one there.

- **Workspace changed** means the dialog's saved target is stale. Close the dialog and choose the destination again.
- **Saved. Refresh pending.** means the service acknowledged a change. Use **RESNAPSHOT** on the full toolbar to ask for current data. Check by host and object before doing anything twice.
- With a lost connection, **RECONNECT ALL** (the circular arrow in compact mode) affects multiple endpoints. Start with [[fleet|the failing link]] when only one host is missing.

## Sort, filter, and clean up stale threads {#cleanup}

Above the navigation tree, three controls keep busy fleets legible:

- **SORT:** cycles `Default`, `Active`, `Recent`, and `Stale>48h`. `Default` keeps the full **Host → Space → Tab → Shell** tree; non-default sorts (`Active`, `Recent`, `Stale>48h`) flatten into globally sorted individual agent/shell units with a compact `[space]` or `[host/space]` suffix while keeping the **Unread** section pinned at the top.
- **SHOW:** cycles `All`, `Active`, and `Stale>48h` to hide non-matching threads (in tree mode, containers stay visible only when they hold at least one matching descendant).
- **`/` (inline search):** press `/` while the tree is focused (or click **`/`** in the header bar) to filter visible rows live by name, space, tab, host, harness, or working directory. Press Enter to jump straight to the first match, or Escape to clear and close.

Every terminal row carries a cached ASCII age badge (`now`, `4m`, `3h`, `3d`), dimmed once a thread reaches `>= 48h` without activity. Agent rows (including entries under **Unread**) also display a compact HiDPI vector harness emblem right after the status glyph — a 4-point star (`✦`) for Antigravity (`agy`), `>_` for Codex, a 6-ray starburst (`✳`) for Claude, and a hollow diamond (`◇`) for other harnesses — while plain shells omit the emblem so AI agents stand out at a glance.

Click **CLEANUP** (or run {cmd:open-side2-cleanup}) to open the **Safe Stale Thread Cleanup** modal:

1. Adjust the editable hours threshold (default `24h`, with quick presets `12h`, `24h`, `48h`, and `7d`).
2. Active work is skipped automatically: sessions that are `:working`, `:blocked`, `:done-unread`, or holding an open prompt stay excluded by default unless you explicitly enable including active threads.
3. Click or press `Space` on any listed candidate to exclude or re-include individual threads. **CANCEL** receives initial focus so an accidental Enter never closes shells.
4. Confirming executes sequentially: each checked thread receives `TerminalClose`, its pane is removed, and **only** tabs and spaces that become newly empty as a result of that cleanup are pruned.

## Detach a host, space, tab, or agent {#detach}

Besides the full **DETACH** Mission Control window, the Super-Workbench Side2 header and scoped detach picker let you open focused secondary windows tracked alongside the main view:

- {cmd:detach-side2-host} (**DETACH HOST**) scopes a window strictly to one host. Its **SIDEBAR ONLY** / **FULL** button ({cmd:side2-toggle-sidebar-only}) collapses the window into a narrow host/agent rail whose clicks route the chosen shell back to Super-Workbench (or the primary standalone window).
- {cmd:detach-side2-space} (**DETACH SPACE**) and {cmd:detach-side2-tab} (**DETACH TAB**) pin a window to one Space or one Tab.
- {cmd:detach-side2-agent} (**DETACH AGENT**) opens a minimal pane-only window for a single terminal or agent, with **BACK TO WB** to jump back to Super-Workbench and **SHOW TREE** to reveal its scoped navigation tree on demand.

Re-invoking detach for an already-detached scope focuses the existing window rather than duplicating it. If the scoped host disconnects or the space/tab/agent disappears, the window displays a status banner (with **RECONNECT** for a dropped host) instead of silently retargeting. When the same shell is visible in two Generix windows at once, only the focused window claims its PTY size.

If a daemon restarts while an agent is running, the terminal process can survive. When the agent has a known thread ID, Mission Control tries to reopen that thread in the same window. If **SELECT A SHELL** appears, pick the intended row in the tree. A selection you make during reconnection takes priority.

The client reads the thread ID from session metadata in {file:cl-side2/src/client.lisp}. A partial update such as an unread flag keeps it. Changing the harness clears the old ID. Mission Control matches the endpoint, shell number, harness and external session ID from {file:generix/apps/side2/side2-cl-backend.lisp} inside the window's scope. It attaches a fresh view and asks the reconnected host for the current prompts.

## Read a shell's activity {#activity}

Expand a tab to check each shell. The tab and space show the highest priority state among their children.

| Mark | What it means | Where to look |
| --- | --- | --- |
| ◆ Blocked | A session needs an answer or approval. | Open the shell and check the question panel, then the terminal itself. |
| Moving dots | The agent is working. | The same animation can run in several windows. |
| λ | The agent finished work and the result is still unread after a minute of idle time. | Open the shell to acknowledge it. |
| ○ Idle | No work is indicated. A plain shell can also show this mark. | Check the terminal or the job's exit status before relying on completion. |

A separate **?** marks an inline Codex question. Codex can keep working while you decide. A structured SIDE2 question blocks the shell's display until it closes. The tree, Chat, and agent counts then show the latest activity. Two routes to the same daemon contribute one set of agents.

### Which shell has the chat? {#conversation}

If Antigravity shuts down but leaves its process holding the conversation lock, you may briefly see the old Chat in one shell and a working terminal in another. Leave the resumed shell open. Once SIDE2 verifies the handoff, the old shell disappears and the resumed shell has both Chat and Term. SIDE2 Remote 0.12.3 follows the same conversation if the old view is open. Check the last user message before sending again. SIDE2 never replays input from the old terminal.

{file:side2d/rust/crates/side2-core/src/proc_probe/agy.rs} checks the two processes and their stream records. {file:side2d/rust/crates/side2-net/src/server/resume.rs} waits for a second check after a grace period, then saves the new owner before closing the old process. An unanswered SIDE2 question delays the handoff. Pinning the old tab protects it. Two working agents, a shared project directory or an ambiguous log are insufficient evidence. If SIDE2 cannot verify the handoff, **Other Antigravity shells** still lists registered alternatives on that host.

A reply can contain a byte count where the middle should be. Antigravity writes that marker into its compact log. {file:side2d/rust/crates/side2-core/src/transcript_watch.rs} checks the companion full log for the same conversation and compares the last complete step and record type before using it. The compact log remains available if its companion is missing or stale. {file:side2d/rust/crates/side2-net/src/transcript_lookup.rs} rejects a guessed match that conflicts with another shell.

If several chats on one host report that the watcher is unavailable, check that host's inotify and open file limits. Retry after capacity returns. The daemon can acquire the watcher without a restart.

### Peek at thinking and tool actions without leaving Terminal {#activity-overlay}

Press `Ctrl+Shift+A` from anywhere inside Side2 (Super-Workbench `:SIDE2` mode, standalone Mission Control, or a detached window) to open a compact right-anchored floating **Activity** overlay over the current view. It filters the active shell's live transcript to **thinking blocks** and **tool actions** only, keeping the main terminal uncluttered and leaving PTY dimensions untouched (no resize or TUI reflow).

- **Default scope (`TURN`):** shows only the current turn (items after the last user message) with the newest thinking block auto-expanded. Press `a` or click **TURN / ALL** to switch between the current turn and full history.
- **Navigation & dismiss:** use `j`/`k` (or arrows), `PageUp`/`PageDown`, and `G`/`g` to scroll while the overlay is focused. Press `Esc` (when focused) or `Ctrl+Shift+A` (from anywhere, including while focused in the PTY) to close it and restore focus.
- **Plain shells and Nanocoder:** sessions without a live streaming transcript display a **PTY ONLY** badge and a status note rather than opening an empty error state.

### Nanocoder has a red mark but no card {#nanocoder}

Select the shell with the **N** emblem and open **Terminal**. Nanocoder asks about folder trust, tools, plans and Architect edits there. A native question also waits there. Review the request on the intended host before answering. A SIDE2 question has its own [[side2#approvals|question panel]]. In normal mode Nanocoder may first ask permission in the terminal to call the question tool. On SIDE2 Remote, use **Term** for those native controls and **Agent Inbox** for a SIDE2 card.

To try the starter without launching it, open **CREATE**, choose **SHELL / AGENT** and select **nanocoder**. The hint below the preview points to [[side2#observation|saved Chat in SIDE2 Remote]]. Workbench keeps this shell in **Terminal**. Check the host, directory and preview, then choose **CANCEL**. Starting it requires `nanocoder` on the destination daemon's PATH. If only your interactive shell can find the program, start it there. The same shell can gain and lose the **N** as the foreground program changes.

Working covers a running request. The input box can still be visible during work. Idle means the prompt is ready again, including after an error or cancellation. An unfamiliar layout can leave the state unknown. Use [[command-lines#nanocoder|the installer previews]] to check the optional status hooks and question tool. The published Nanocoder 1.32.0 client gives a SIDE2 tool call 60 seconds.

## Who is asking? {#approvals}

Terminal and Chat share the question panel for the shell you see. A space or tab filter left over from browsing the detail lists won't hide that shell's question. To reopen a minimized panel, use **Show Prompt** or press `Ctrl+Shift+Q`. Hiding a question leaves it open.

An agent can be waiting for input inside a terminal. Look in **Prompts** for a structured question. Select the row and read the card. If the list is empty, check the program's own screen. If a question or option is clipped, establish its full meaning and target before acting. **Dismiss question** sends a cancellation. Switch views to leave it unanswered.

Read the `@endpoint` on the prompt row and approval heading. Imagine two machines that both have session 41 and question 7. Those numbers only make sense inside their daemon. Open chat on the second machine while the first is asking. Its question should stay on the first host. A button left over from a previous connection should no longer be able to answer. On older builds that lack these labels, verify the owning host independently before acting on an ambiguous request.

A notification can outlive the connection that supplied the question. [[attention#drop|Follow the same question through a disconnect]] before interpreting a missing card as an answer.

## Under the hood

### Where the second view comes from {#views}

{file:generix/apps/side2/side2-workbench.lisp} registers a mode with a lightweight host. `%ensure-side2-host-mounted` creates and attaches the Mission Control widget tree on entry or layout. Connection setup can happen earlier. In a normal interactive session with configuration saving enabled the mode builder calls `ensure-side2-connection` for the badge. That function checks the auto-connect flag and existing endpoints. Closing a panel and disconnecting an endpoint are separate operations.

The views navigate a common set of Lisp objects. In {file:generix/apps/side2/side2-client.lisp} start at `side2-daemon-active-space`. Follow `side2-space-active-tab`, then `side2-tab-active-pane`. A pane is a place in the tab's ordered layout. A terminal pane refers to a session. An editor pane can refer to a buffer. The active pane helper even falls back to the first pane. Check `side2-tab-active-session-id` before assuming there's a terminal to address.

Read the Inspector for a {presentation:side2-space} from the top down. The directory belongs to the Space. Its {presentation:side2-tab} links lead to lists of panes. On a {presentation:side2-pane}, look for the kind and the terminal or buffer link. Stop at the action buttons. **SELECT SHELL** runs {cmd:select-side2-shell} on that pane. **+ SHELL** runs {cmd:add-side2-shell} on its **tab**. That explains why the same add button appears one level up.

Here's a trap when writing your own shortcut. Suppose the build is in the second pane of an inactive tab in a different Space. {cmd:focus-side2-pane} delegates to `side2-select-shell` with tab selection enabled. After confirming the shell selection, that can issue the equivalent of {cmd:select-side2-tab} **within** the Space. Look for a call to {cmd:select-side2-space} in that path. There isn't one. Check the daemon's active Space separately. These selections change shared workspace state and can affect another viewer.

### What can you infer from a prompt? {#observation}

Imagine two programs drawing an identical Nanocoder input box. Which one gets the emblem? {file:side2d/rust/crates/side2-core/src/proc_probe.rs} checks the foreground process. For an npm launch it checks both the interpreter and the resolved package entry point. {file:side2d/rust/crates/side2-vt/src/nanocoder.rs} then reads the current controls. A short hook can reveal work between two screen samples. A visible wait takes precedence over that hint.

The controls tell you about activity. They cannot identify a saved conversation or guarantee that a message can be sent safely. Use Terminal for Nanocoder input. Managed agent launch, automatic messages and [[terminals#recovery|conversation recovery]] are unavailable for this harness.

On SIDE2 Remote, choose **Chat** to read saved turns from an active Nanocoder terminal. This requires the optional SIDE2 launcher on that host. Open a new terminal after installing it. The default save interval is 30 seconds. Unsaved turns may take time to appear. Use **Term** to type or run `/resume`. Clearing the conversation clears Chat when the launcher reports the change. If no saved turns appear, check that the daemon finds the launcher first on its PATH, that Nanocoder saves sessions and that the connection has permission to read transcripts.

### Which result can you reuse? {#switch}

Click back and forth between two shells before the host answers. In the visible Terminal view, `pick-tree-row` in {file:generix/apps/side2/side2-ui.lisp} changes the observed session immediately. A pane already active in its tab only needs a tab selection if the tab itself is inactive. While a selection is pending, `%select-view-pane` in {file:generix/apps/side2/side2-actions.lisp} keeps the last choice for that space. Even a click back on the starting shell counts.

The daemon can send `workspace.updated` before acknowledging a selection. Once the acknowledgement arrives, a newer workspace on the same connection that shows the requested selection saves a second download. An unchanged or mismatched workspace still needs a readback. Creates and deletes keep their own confirmation checks.

File links preserve their source too. {sym:side2-terminal-path-at-cell} returns the target, line, column, HTML suffix and an optional remote origin. A Chat card retains its origin when you switch hosts. Local files go through {sym:open-file-at-line}. In {file:generix/apps/side2/side2-markdown.lisp}, the worker sends a remote path and directory over standard input to a fixed SSH command. It unlinks the temporary file before writing any content. The preview has no save path. A late reply cannot reopen a closed window.

### Why Add can succeed halfway {#receipt}

Follow `side2-open-tree-ops-dialog`, `side2-tree-ops-preview-lines`, and `side2-tree-ops-commit` (and the compatibility wrapper `side2-commit-add-dialog`) in {file:generix/apps/side2/side2-dialogs.lisp}. The unified modal captures the daemon, workspace revision and target objects across **Host → Space → Tab → Shell**, and re-validates them on submit. For **SPACE**, a successful create with a resolved space object leads to selection and a separate tab creation. For a fresh shell tab, `side2-create-tab` delegates to `create-shell-tab` in {file:cl-side2/src/client.lisp}. An existing terminal can instead be placed in a tab by ID.

Inside {file:generix/apps/side2/side2-ui.lisp}, `ui-side2-terminal`'s `ui-handle-key` method calls `side2-handle-dialog-shortcut` in {file:generix/apps/side2/side2-dialogs.lisp} before forwarding bytes to the PTY. That is why `F2` quick-rename (targeting the viewed shell via `%viewed-terminal-context-for-app` in {file:generix/apps/side2/side2-ui-ext.lisp}, even when picked from Unread) and `Ctrl+N` / `Ctrl+Shift+M` / `Ctrl+Shift+D` work reliably without leaking control sequences into the remote shell.

What if the Space already exists with the wrong spelling? {cmd:rename-side2-space} takes that Space and a name. Starting again with {cmd:create-side2-space} addresses an endpoint and requests a new object. Even a correctly named empty Space is a reason to stop and check the original tab request. {cmd:create-side2-tab} on that Space can start another shell.

A workspace mutation and its readback have separate replies. `%workspace-edit` in {file:generix/apps/side2/side2-actions.lisp} follows a successful call with `workspace.get`. If that fails, a receipt remembers the daemon, returned identity where available and operation. A repeat of that operation with an outstanding receipt takes the readback route first. A missing reply to the **original** mutation is a different case. There may be no receipt. Inspect the workspace before retrying.

### Activity timestamps, cached age badges, and multi-window focus {#activity-and-detach}

Authoritative `created_at_ms` and `last_activity_ms` timestamps arrive from `side2d` ({file:side2d/rust/crates/side2-core/src/terminal_timestamps.rs}) through `cl-side2` (`cl-side2:session-created-at-ms` and `cl-side2:session-last-activity-ms` in {file:cl-side2/src/model.lisp}) and are projected by `%sync-session-activity-timestamps` in {file:generix/apps/side2/side2-client.lisp}. When connected to an older `side2d` peer that omits those fields, Generix tracks activity locally and persists a monotonic fallback table to `~/.local/share/generix/side2-activity.sexp` (`*side2-activity-path*`, flushed on a bounded interval). Container rollups (`side2-space-last-activity-ms`, `side2-tab-last-activity-ms`, `side2-daemon-last-activity-ms`) power `SORT:` and `SHOW:` in {file:generix/apps/side2/side2-cleanup.lisp}, while `side2-refresh-age-badge-cache` pre-formats ASCII badges once per minute or generation change so `ui-render` allocates 0 bytes on idle frames. Sidebar harness emblems are resolved with 0-byte normalization by `side2-node-harness-kind` (with Unicode/ASCII text sigils from `side2-harness-sigil`) and painted directly into the canvas via `paint-side2-harness-emblem` in {file:generix/apps/side2/side2-ui-ext.lisp}.

Scoped detached windows live in {file:generix/apps/side2/side2-detach.lisp} and are registered on the active desktop session via `session-side2-detached-windows` in {file:generix/lisp/session.lisp}. `find-detached-side2-window` compares scopes (`:host`, `:space`, `:tab`, `:agent`) so repeat commands focus the live window. To prevent PTY resize thrashing when two windows view the same terminal, {sym:side2-app-may-claim-terminal-p} grants the resize claim only to the focused window (`%demote-other-terminal-claims` and `sync-detach-focus-claim` transfer ownership when focus moves, allocating 0 bytes when focus is unchanged).

The floating Activity/Thinking overlay ({sym:toggle-side2-activity-overlay} in {file:generix/apps/side2/side2-activity.lisp}) mounts inside a `side2-overlay-stage` container wrapping `:main-col`, so `:main-col` and `:terminal-view` keep identical layout bounds open or closed. While closed in PTY mode, `%sync-chat-watch-ext` in {file:generix/apps/side2/side2-ui-ext.lisp} skips transcript subscription; opening the overlay subscribes live, caches dedicated `chat-thinking-card` and `chat-tool-card` instances independently of `:chat-messages`, and guards `terminal-paint-dirty` in {file:generix/apps/side2/side2-ui.lisp} so incremental row blits do not paint over the floating card.

## System design

### Two sessions numbered 41

Try opening a host window, selecting one space, then picking a shell under a different space. {sym:side2-session-prompt} matches the displayed shell by daemon and session. {sym:side2-session-display-state} combines the result with the current activity without changing the agent's recorded state. A detached view still enforces its host, space, tab or shell boundary.

Terminal and Chat share a prompt sheet. In {file:generix/apps/side2/side2-chat-ui.lisp}, `refresh-moshi-chat-prompt-bar` keeps the old inline bar hidden. Follow `answer` in {file:generix/apps/side2/side2-ui.lisp}. It checks that the captured {presentation:side2-prompt} is still the current one. A prompt can link back to its {presentation:side2-agent}. The question itself is the object that takes the answer. Even a perfectly reliable connection can deliver an answer to the wrong agent if the view selected the wrong prompt.

For example, the Inspector labels the first option **[1]**. Its button invokes {cmd:side2-answer-prompt} with index `0`. Dismissing from the card uses {cmd:side2-cancel-prompt}, which passes `-1`. In {file:generix/apps/side2/side2-cl-backend.lisp}, `%cl-send-prompt-answer` checks the connection, live daemon, membership, open state and option range. It sends the question ID and epoch with the choice or cancellation. **Answer sent to side2d** can still mean `:answering`. An error reply can return the question to `:open`.

Here's a test for that view. Put session 41 on each of two daemons and open a question only on the first. View the second. The second session should have no prompt. Now open a question there too, even using the same prompt number. The second question alone belongs on its sheet. Compare the lookup with `%terminal-has-open-prompt-p` in {file:generix/apps/side2/side2-ui-ext.lisp}. A search by session number needs a daemon boundary, as in [[fleet#identity|a terminal grid lookup]].

### Give the view a job it can finish

You can see both sides of that division by [[two-writers#rename|renaming a tab while a second client edits it]]. The desktop and the daemon can each stop the edit, using information from different points in time.

The interface can prevent submission against a visibly stale selection. It can't make a chain of requests atomic. When adding a new sidebar action, trace which steps the daemon commits, the identity returned at each step and what the client will show after a reconnect. A title alone makes a poor receipt. Two spaces on different hosts can have the same title.

Try applying that test to **Delete**. Removing a tab changes the workspace. Sending a signal changes the life of a process. [[terminals#close|The distinction matters even for a tab containing only one shell.]]
