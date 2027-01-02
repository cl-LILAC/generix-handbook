<!-- Generated from pages/ by make preview. Edit the chapter sources. -->

# Sessions, agents and terminals

Generix Handbook · Draft · Generix `8c7c4da`

<details>
<summary>Source revisions for this edition</summary>

- [generix](https://github.com/cl-LILAC/generix/tree/8c7c4da033c59f135f5f9838015082679b639c4c) `8c7c4da033c59f135f5f9838015082679b639c4c`
- [cl-side2](https://github.com/cl-LILAC/cl-side2/tree/1300f90ed3c12ebefa04834bf53da224e8736342) `1300f90ed3c12ebefa04834bf53da224e8736342`
- [lilac-os](https://github.com/cl-LILAC/lilac-os/tree/b8a273beae47664e6ddb2f0274cd9609a047e819) `b8a273beae47664e6ddb2f0274cd9609a047e819`
- [lilac-init](https://github.com/cl-LILAC/lilac-init/tree/af98561cc56ff5f113f008540e6e9e007e4e7d63) `af98561cc56ff5f113f008540e6e9e007e4e7d63`
- [herbarium](https://github.com/cl-LILAC/herbarium/tree/4a34e9c7dd7c252f9142d91fdabf60dca55fb669) `4a34e9c7dd7c252f9142d91fdabf60dca55fb669`
- [side2d](https://github.com/cl-LILAC/side2d/tree/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75) `bef6c9c3ac523afe46c2fffa07aec3a39f7abd75`
- [cadrlet](https://github.com/cl-LILAC/cadrlet/tree/10a881925e4e775bb998bba387c33c6bc137988a) `10a881925e4e775bb998bba387c33c6bc137988a`
- [glish](https://github.com/cl-LILAC/glish/tree/6dad837cdf32c4cdf31387de5654387da28d6661) `6dad837cdf32c4cdf31387de5654387da28d6661`
- [glisp](https://github.com/cl-LILAC/glisp/tree/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf) `0008bf7b886c82a28cbb965fa9c01ac993a9b3bf`
- [generix-font](https://github.com/cl-LILAC/generix-font/tree/21017a38765e1bda5b551de32589a9eb17b606c6) `21017a38765e1bda5b551de32589a9eb17b606c6`

</details>

Leave a mark in a shell and find it from another client. Then trace who owns the process, who can type, and where an approval goes. Each chapter begins at the controls. **Under the hood** follows the Lisp. **System design** asks where the behavior belongs.

[Download the searchable offline edition](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/handbook.html) · [Setup and verification](../CONTRIBUTING.md)

## Contents

1. [Which machine owns this shell?](#chapter-side2) — Find a shell from Generix, check its host and distinguish a tab from a running process.
2. [Did the build survive?](#chapter-terminals) — Tell a new screen, a surviving PTY and a resumed conversation apart.
3. [What happened to the last keystroke?](#chapter-cl-side2) — Drop the link in memory and trace the path from a daemon reply to a visible change.
4. [Why did the second title win?](#chapter-two-writers) — Predict which edit sticks, then try both against a throwaway SIDE2 daemon.
5. [A live hub and a missing host](#chapter-fleet) — Read both ends of a fleet connection and recover without removing a shared peer.
6. [Why does the daemon reject a command its own client accepts?](#chapter-command-lines) — Predict where the first word goes before you blame the fleet or restart a service.
7. [Did the command finish?](#chapter-terminal-read) — Recover 91 missing rows and catch a successful wait while the program is still blocked.
8. [Find a SIDE2 terminal without the desktop](#chapter-rescue) — Reach an existing job from a text login, read its history and leave it running.
9. [Cedar is available. Who has it?](#chapter-switchyard) — Read a host observation, a compute offer and a lease without mistaking one for another.
10. [Take the same session to a small screen](#chapter-cadrlet) — Find the session in Desk, read the log and decide what to do with an unsent key.
11. [What will the agent see?](#chapter-agents-at-your-desk) — Stage a failed test, inspect its packet and send it to a local stand-in.
12. [Who answered the question?](#chapter-attention) — Follow one approval through a lost connection. Find out what a resolved item can prove.
13. [Which desktop can the agent reach?](#chapter-agent-tools) — Trace a call to a particular buffer, then build a temporary read-only tool.
14. [Which window will the agent focus?](#chapter-session-focus) — Follow a window across Activities and predict which title match wins.
15. [Why can a clean merge break the panel?](#chapter-agent-bus) — Watch two good branches produce a bad result. Find the check Git could never run for you.

---

<a id="chapter-side2"></a>

## 01 · Which machine owns this shell?

> **Needs review.** Last checked against 2026-12-22 generix@c67eb49 cl-side2@95c943c side2d@5a2eaf6. This preview uses different or uncommitted sources.

A shell is running a long build. You want to check it from another screen and go back to what you were doing. The useful address is **host, then session**. A space and tab help you find it. The terminal process lives with SIDE2 on the host. Generix and [Cadrlet](#chapter-cadrlet) can each have a view of it.

<a id="chapter-side2-find"></a>

### Find the right shell

Opening [Side2 Mission Control](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui.lisp#L6361) can connect to a local daemon and configured remote hosts. Use a setup where you're ready to contact those machines. You can follow the [trace below](#chapter-side2-views) without a running service.

Selecting a terminal can mark it viewed. The embedded Workbench view can automatically [claim its size](#chapter-terminals-size), changing the grid on another person's screen. For a shared terminal start with the standalone window, check for **observer** and skip the Workbench step. An observer with input permission can still send keystrokes.

**No side2d endpoint** is expected in the [practice desktop](DESKTOP.md#chapter-inside-generix-practice). It starts with automatic connections disabled. **RECONNECT ALL** has no hosts to retry. Follow the trace here or [try a private daemon with two clients](#chapter-two-writers-run) from the Handbook checkout.

In a configured session open the standalone window with [`Super+a`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1436).

1. If you see **Spaces & Shells**, press **CMPT** to leave compact mode. Wait for **CONNECTED** and for **(syncing)** to clear. This badge reports the local endpoint or the first available entry. Locate your actual host under **Daemons / Spaces / Tabs / Shells**.
2. With a terminal you can resize, press [`UNBOUND`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1411), then `Ctrl+Alt+S` for the embedded [`Side2`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-workbench.lisp#L115) view. Press `Ctrl+K` (or `Ctrl+Shift+K` from any Workbench mode) to open the unified Workbench Quick-Jump pre-filtered to `#` (**Agents & Shells**). In the standalone Mission Control window, `Ctrl+K` still opens its dedicated finder (`#` tabs, `/` spaces, `:` hosts, `@` agents, `$` shells). Move with the arrows, check the host and tab before choosing a shell, press Enter to jump and Escape to back out.

Remember the words of a message instead of a shell name? In [Meta-Run](DESKTOP.md#chapter-first-steps-atlas-chat), type `?` followed by the phrase. On a `[CHAT]` row, Return takes you to the shell in Workbench and `Ctrl+Return` shows the matching message. Check the host in the chooser if the same agent appears on two machines.

The **DETACH** button in the Workbench header opens or focuses the standalone Mission Control. It leaves the embedded view in place. Neither moving to another mode nor opening a second window creates a second copy of the process.

<a id="chapter-side2-markdown"></a>

### Follow a Markdown file back to its host

Suppose both machines have a file called `README.md`. Check the host above the shell before following the link.

1. In **Terminal**, click a visible path such as `docs/guide.md:12:4` or the label in `[Guide](docs/guide.md#L12)`. Keep the link on one screen row. A drag selects text. `Ctrl+click` opens immediately.
2. In **Chat**, click the label, a path in the text or its file button. With the text focused, use the left and right arrows to choose a link and Enter to open it.
3. For a local file, look in [Workbench's editor or Notes](WORKBENCH.md#chapter-editor-pickers). You have the original file. A remote file opens in a separate **[read-only]** window named for the host and path. Close that window to dismiss the copy. Open the link again to fetch a newer copy.

Both `.md` and `.markdown` work. A path can be absolute, start with `~/` or use the directory SIDE2 reports for the pane or space. Use an absolute path if the shell has since changed directory. For spaces in a link destination try `[Guide](docs/my%20guide.md)`. An HTTP or HTTPS link (or local `.html` file) opens in Generix's default browser ([`default-browser`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L794), stock `"firefox"` — routing through the live Firefox bridge when connected, or launching Firefox directly).

Remote viewing needs an SSH destination configured for that peer, a trusted host key and a login that works without a prompt. Only open links from sources you trust. The viewer requests a readable regular file of at most 1 MiB and displays its UTF-8 source. A failed remote lookup never substitutes your local `README.md`.

<a id="chapter-side2-add"></a>

### Preview a change without making one

Click **MANAGE** (`Ctrl+Shift+M`) on a connected host to open the unified **Create / Rename / Delete** modal. **+ NEW** (`Ctrl+N`) opens the same modal directly on **CREATE**, and **DELETE** (`Ctrl+Shift+D`) opens it directly on **DELETE**.

Inside the modal, explicit **Host → Space → Tab → Shell** picker cyclers let you verify or change every level of the target without leaving the dialog. Switch between **SPACE**, **TAB**, and **SHELL / AGENT** (under **CREATE**, choose a starter template — `shell`, `claude`, `codex`, `agy` or `nanocoder` — and compare **CURRENT TAB** with **NEW TAB**). Watch the **live ASCII tree preview** update before committing: additions appear as `[+ ...]`, renames as `[~ ...]`, and removals as `[- ...]`. Choose **CANCEL** or press `Escape` to back out cleanly. This is a safe rehearsal before a command starts on another machine.

To rename the shell you are currently looking at without opening the full modal, press `F2` even while keyboard focus is inside the terminal grid. The inline quick-rename bar displays a `<host> / <space> / <tab>` breadcrumb above the input so you can verify which shell you are naming. You can also right-click any Space, Tab, or Shell row in the navigation tree to open its context menu (**Rename**, **Delete / Close**, **Detach into Window**, and **Copy CWD**); **Delete / Close** routes through the pre-targeted confirmation dialog so a misclick never kills a live agent. Hovering the prominent shell identity button in the terminal header (or any truncated sidebar row) displays a Toolkit Tooltip with the full untruncated name, host/space/tab location, status, and working directory. `F2`, `Ctrl+N`, `Ctrl+Shift+M`, `Ctrl+Shift+D`, `Ctrl+Shift+T`, and `Ctrl+Shift+[` / `]` are intercepted by `ui-side2-terminal` before PTY input forwarding so the running program never receives them as escape sequences.

For the [process experiment](#chapter-terminals-marker), use a disposable host where you can launch a shell. Open **CREATE** (`Ctrl+N`), choose **SPACE**, enter a distinctive name like `lamp-test`, keep **shell**, give an existing absolute directory on that host or leave **CWD** empty and press **CREATE** once. Expect a new space with a starter tab. Wait for it to appear. If the space appears alone, select it and check for the tab before adding one there.

- **Workspace changed** means the dialog's saved target is stale. Close the dialog and choose the destination again.
- **Saved. Refresh pending.** means the service acknowledged a change. Use **RESNAPSHOT** on the full toolbar to ask for current data. Check by host and object before doing anything twice.
- With a lost connection, **RECONNECT ALL** (the circular arrow in compact mode) affects multiple endpoints. Start with [the failing link](#chapter-fleet) when only one host is missing.

<a id="chapter-side2-cleanup"></a>

### Sort, filter, and clean up stale threads

Above the navigation tree, three controls keep busy fleets legible:

- **SORT:** cycles `Default`, `Active`, `Recent`, and `Stale>48h`. `Default` keeps the full **Host → Space → Tab → Shell** tree; non-default sorts (`Active`, `Recent`, `Stale>48h`) flatten into globally sorted individual agent/shell units with a compact `[space]` or `[host/space]` suffix while keeping the **Unread** section pinned at the top.
- **SHOW:** cycles `All`, `Active`, and `Stale>48h` to hide non-matching threads (in tree mode, containers stay visible only when they hold at least one matching descendant).
- **`/` (inline search):** press `/` while the tree is focused (or click **`/`** in the header bar) to filter visible rows live by name, space, tab, host, harness, or working directory. Press Enter to jump straight to the first match, or Escape to clear and close.

Every terminal row carries a cached ASCII age badge (`now`, `4m`, `3h`, `3d`), dimmed once a thread reaches `>= 48h` without activity. Agent rows (including entries under **Unread**) also display a compact HiDPI vector harness emblem right after the status glyph — a 4-point star (`✦`) for Antigravity (`agy`), `>_` for Codex, a 6-ray starburst (`✳`) for Claude, and a hollow diamond (`◇`) for other harnesses — while plain shells omit the emblem so AI agents stand out at a glance.

Click **CLEANUP** (or run [`open-side2-cleanup`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-cleanup.lisp#L1696)) to open the **Safe Stale Thread Cleanup** modal:

1. Adjust the editable hours threshold (default `24h`, with quick presets `12h`, `24h`, `48h`, and `7d`).
2. Active work is skipped automatically: sessions that are `:working`, `:blocked`, `:done-unread`, or holding an open prompt stay excluded by default unless you explicitly enable including active threads.
3. Click or press `Space` on any listed candidate to exclude or re-include individual threads. **CANCEL** receives initial focus so an accidental Enter never closes shells.
4. Confirming executes sequentially: each checked thread receives `TerminalClose`, its pane is removed, and **only** tabs and spaces that become newly empty as a result of that cleanup are pruned.

<a id="chapter-side2-detach"></a>

### Detach a host, space, tab, or agent

Besides the full **DETACH** Mission Control window, the Super-Workbench Side2 header and scoped detach picker let you open focused secondary windows tracked alongside the main view:

- [`detach-side2-host`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-detach.lisp#L1122) (**DETACH HOST**) scopes a window strictly to one host. Its **SIDEBAR ONLY** / **FULL** button ([`side2-toggle-sidebar-only`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-detach.lisp#L484)) collapses the window into a narrow host/agent rail whose clicks route the chosen shell back to Super-Workbench (or the primary standalone window).
- [`detach-side2-space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-detach.lisp#L1136) (**DETACH SPACE**) and [`detach-side2-tab`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-detach.lisp#L1143) (**DETACH TAB**) pin a window to one Space or one Tab.
- [`detach-side2-agent`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-detach.lisp#L1150) (**DETACH AGENT**) opens a minimal pane-only window for a single terminal or agent, with **BACK TO WB** to jump back to Super-Workbench and **SHOW TREE** to reveal its scoped navigation tree on demand.

Re-invoking detach for an already-detached scope focuses the existing window rather than duplicating it. If the scoped host disconnects or the space/tab/agent disappears, the window displays a status banner (with **RECONNECT** for a dropped host) instead of silently retargeting. When the same shell is visible in two Generix windows at once, only the focused window claims its PTY size.

If a daemon restarts while an agent is running, the terminal process can survive. When the agent has a known thread ID, Mission Control tries to reopen that thread in the same window. If **SELECT A SHELL** appears, pick the intended row in the tree. A selection you make during reconnection takes priority.

The client reads the thread ID from session metadata in [`cl-side2/src/client.lisp`](https://github.com/cl-LILAC/cl-side2/blob/1300f90ed3c12ebefa04834bf53da224e8736342/src/client.lisp). A partial update such as an unread flag keeps it. Changing the harness clears the old ID. Mission Control matches the endpoint, shell number, harness and external session ID from [`generix/apps/side2/side2-cl-backend.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-cl-backend.lisp) inside the window's scope. It attaches a fresh view and asks the reconnected host for the current prompts.

<a id="chapter-side2-activity"></a>

### Read a shell's activity

Expand a tab to check each shell. The tab and space show the highest priority state among their children.

| Mark | What it means | Where to look |
| --- | --- | --- |
| ◆ Blocked | A session needs an answer or approval. | Open the shell and check the question panel, then the terminal itself. |
| Moving dots | The agent is working. | The same animation can run in several windows. |
| λ | The agent finished work and the result is still unread after a minute of idle time. | Open the shell to acknowledge it. |
| ○ Idle | No work is indicated. A plain shell can also show this mark. | Check the terminal or the job's exit status before relying on completion. |

A separate **?** marks an inline Codex question. Codex can keep working while you decide. A structured SIDE2 question blocks the shell's display until it closes. The tree, Chat, and agent counts then show the latest activity. Two routes to the same daemon contribute one set of agents.

<a id="chapter-side2-conversation"></a>

#### Which shell has the chat?

If Antigravity shuts down but leaves its process holding the conversation lock, you may briefly see the old Chat in one shell and a working terminal in another. Leave the resumed shell open. Once SIDE2 verifies the handoff, the old shell disappears and the resumed shell has both Chat and Term. SIDE2 Remote 0.12.3 follows the same conversation if the old view is open. Check the last user message before sending again. SIDE2 never replays input from the old terminal.

[`side2d/rust/crates/side2-core/src/proc_probe/agy.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-core/src/proc_probe/agy.rs) checks the two processes and their stream records. [`side2d/rust/crates/side2-net/src/server/resume.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/server/resume.rs) waits for a second check after a grace period, then saves the new owner before closing the old process. An unanswered SIDE2 question delays the handoff. Pinning the old tab protects it. Two working agents, a shared project directory or an ambiguous log are insufficient evidence. If SIDE2 cannot verify the handoff, **Other Antigravity shells** still lists registered alternatives on that host.

A reply can contain a byte count where the middle should be. Antigravity writes that marker into its compact log. [`side2d/rust/crates/side2-core/src/transcript_watch.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-core/src/transcript_watch.rs) checks the companion full log for the same conversation and compares the last complete step and record type before using it. The compact log remains available if its companion is missing or stale. [`side2d/rust/crates/side2-net/src/transcript_lookup.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/transcript_lookup.rs) rejects a guessed match that conflicts with another shell.

If several chats on one host report that the watcher is unavailable, check that host's inotify and open file limits. Retry after capacity returns. The daemon can acquire the watcher without a restart.

<a id="chapter-side2-activity-overlay"></a>

#### Peek at thinking and tool actions without leaving Terminal

Press `Ctrl+Shift+A` from anywhere inside Side2 (Super-Workbench `:SIDE2` mode, standalone Mission Control, or a detached window) to open a compact right-anchored floating **Activity** overlay over the current view. It filters the active shell's live transcript to **thinking blocks** and **tool actions** only, keeping the main terminal uncluttered and leaving PTY dimensions untouched (no resize or TUI reflow).

- **Default scope (`TURN`):** shows only the current turn (items after the last user message) with the newest thinking block auto-expanded. Press `a` or click **TURN / ALL** to switch between the current turn and full history.
- **Navigation & dismiss:** use `j`/`k` (or arrows), `PageUp`/`PageDown`, and `G`/`g` to scroll while the overlay is focused. Press `Esc` (when focused) or `Ctrl+Shift+A` (from anywhere, including while focused in the PTY) to close it and restore focus.
- **Plain shells and Nanocoder:** sessions without a live streaming transcript display a **PTY ONLY** badge and a status note rather than opening an empty error state.

<a id="chapter-side2-nanocoder"></a>

#### Nanocoder has a red mark but no card

Select the shell with the **N** emblem and open **Terminal**. Nanocoder asks about folder trust, tools, plans and Architect edits there. A native question also waits there. Review the request on the intended host before answering. A SIDE2 question has its own [question panel](#chapter-side2-approvals). In normal mode Nanocoder may first ask permission in the terminal to call the question tool. On SIDE2 Remote, use **Term** for those native controls and **Agent Inbox** for a SIDE2 card.

To try the starter without launching it, open **CREATE**, choose **SHELL / AGENT** and select **nanocoder**. The hint below the preview points to [saved Chat in SIDE2 Remote](#chapter-side2-observation). Workbench keeps this shell in **Terminal**. Check the host, directory and preview, then choose **CANCEL**. Starting it requires `nanocoder` on the destination daemon's PATH. If only your interactive shell can find the program, start it there. The same shell can gain and lose the **N** as the foreground program changes.

Working covers a running request. The input box can still be visible during work. Idle means the prompt is ready again, including after an error or cancellation. An unfamiliar layout can leave the state unknown. Use [the installer previews](#chapter-command-lines-nanocoder) to check the optional status hooks and question tool. The published Nanocoder 1.32.0 client gives a SIDE2 tool call 60 seconds.

<a id="chapter-side2-approvals"></a>

### Who is asking?

Terminal and Chat share the question panel for the shell you see. A space or tab filter left over from browsing the detail lists won't hide that shell's question. To reopen a minimized panel, use **Show Prompt** or press `Ctrl+Shift+Q`. Hiding a question leaves it open.

An agent can be waiting for input inside a terminal. Look in **Prompts** for a structured question. Select the row and read the card. If the list is empty, check the program's own screen. If a question or option is clipped, establish its full meaning and target before acting. **Dismiss question** sends a cancellation. Switch views to leave it unanswered.

Read the `@endpoint` on the prompt row and approval heading. Imagine two machines that both have session 41 and question 7. Those numbers only make sense inside their daemon. Open chat on the second machine while the first is asking. Its question should stay on the first host. A button left over from a previous connection should no longer be able to answer. On older builds that lack these labels, verify the owning host independently before acting on an ambiguous request.

A notification can outlive the connection that supplied the question. [Follow the same question through a disconnect](#chapter-attention-drop) before interpreting a missing card as an answer.

### Under the hood

<a id="chapter-side2-views"></a>

#### Where the second view comes from

[`generix/apps/side2/side2-workbench.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-workbench.lisp) registers a mode with a lightweight host. `%ensure-side2-host-mounted` creates and attaches the Mission Control widget tree on entry or layout. Connection setup can happen earlier. In a normal interactive session with configuration saving enabled the mode builder calls `ensure-side2-connection` for the badge. That function checks the auto-connect flag and existing endpoints. Closing a panel and disconnecting an endpoint are separate operations.

The views navigate a common set of Lisp objects. In [`generix/apps/side2/side2-client.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp) start at `side2-daemon-active-space`. Follow `side2-space-active-tab`, then `side2-tab-active-pane`. A pane is a place in the tab's ordered layout. A terminal pane refers to a session. An editor pane can refer to a buffer. The active pane helper even falls back to the first pane. Check `side2-tab-active-session-id` before assuming there's a terminal to address.

Read the Inspector for a [`side2-space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2595) from the top down. The directory belongs to the Space. Its [`side2-tab`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2596) links lead to lists of panes. On a [`side2-pane`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2597), look for the kind and the terminal or buffer link. Stop at the action buttons. **SELECT SHELL** runs [`select-side2-shell`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3081) on that pane. **+ SHELL** runs [`add-side2-shell`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3077) on its **tab**. That explains why the same add button appears one level up.

Here's a trap when writing your own shortcut. Suppose the build is in the second pane of an inactive tab in a different Space. [`focus-side2-pane`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3089) delegates to `side2-select-shell` with tab selection enabled. After confirming the shell selection, that can issue the equivalent of [`select-side2-tab`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3069) **within** the Space. Look for a call to [`select-side2-space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3053) in that path. There isn't one. Check the daemon's active Space separately. These selections change shared workspace state and can affect another viewer.

<a id="chapter-side2-observation"></a>

#### What can you infer from a prompt?

Imagine two programs drawing an identical Nanocoder input box. Which one gets the emblem? [`side2d/rust/crates/side2-core/src/proc_probe.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-core/src/proc_probe.rs) checks the foreground process. For an npm launch it checks both the interpreter and the resolved package entry point. [`side2d/rust/crates/side2-vt/src/nanocoder.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-vt/src/nanocoder.rs) then reads the current controls. A short hook can reveal work between two screen samples. A visible wait takes precedence over that hint.

The controls tell you about activity. They cannot identify a saved conversation or guarantee that a message can be sent safely. Use Terminal for Nanocoder input. Managed agent launch, automatic messages and [conversation recovery](#chapter-terminals-recovery) are unavailable for this harness.

On SIDE2 Remote, choose **Chat** to read saved turns from an active Nanocoder terminal. This requires the optional SIDE2 launcher on that host. Open a new terminal after installing it. The default save interval is 30 seconds. Unsaved turns may take time to appear. Use **Term** to type or run `/resume`. Clearing the conversation clears Chat when the launcher reports the change. If no saved turns appear, check that the daemon finds the launcher first on its PATH, that Nanocoder saves sessions and that the connection has permission to read transcripts.

<a id="chapter-side2-switch"></a>

#### Which result can you reuse?

Click back and forth between two shells before the host answers. In the visible Terminal view, `pick-tree-row` in [`generix/apps/side2/side2-ui.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui.lisp) changes the observed session immediately. A pane already active in its tab only needs a tab selection if the tab itself is inactive. While a selection is pending, `%select-view-pane` in [`generix/apps/side2/side2-actions.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-actions.lisp) keeps the last choice for that space. Even a click back on the starting shell counts.

The daemon can send `workspace.updated` before acknowledging a selection. Once the acknowledgement arrives, a newer workspace on the same connection that shows the requested selection saves a second download. An unchanged or mismatched workspace still needs a readback. Creates and deletes keep their own confirmation checks.

File links preserve their source too. [`side2-terminal-path-at-cell`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui.lisp#L3307) returns the target, line, column, HTML suffix and an optional remote origin. A Chat card retains its origin when you switch hosts. Local files go through [`open-file-at-line`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L3010). In [`generix/apps/side2/side2-markdown.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-markdown.lisp), the worker sends a remote path and directory over standard input to a fixed SSH command. It unlinks the temporary file before writing any content. The preview has no save path. A late reply cannot reopen a closed window.

<a id="chapter-side2-receipt"></a>

#### Why Add can succeed halfway

Follow `side2-open-tree-ops-dialog`, `side2-tree-ops-preview-lines`, and `side2-tree-ops-commit` (and the compatibility wrapper `side2-commit-add-dialog`) in [`generix/apps/side2/side2-dialogs.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-dialogs.lisp). The unified modal captures the daemon, workspace revision and target objects across **Host → Space → Tab → Shell**, and re-validates them on submit. For **SPACE**, a successful create with a resolved space object leads to selection and a separate tab creation. For a fresh shell tab, `side2-create-tab` delegates to `create-shell-tab` in [`cl-side2/src/client.lisp`](https://github.com/cl-LILAC/cl-side2/blob/1300f90ed3c12ebefa04834bf53da224e8736342/src/client.lisp). An existing terminal can instead be placed in a tab by ID.

Inside [`generix/apps/side2/side2-ui.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui.lisp), `ui-side2-terminal`'s `ui-handle-key` method calls `side2-handle-dialog-shortcut` in [`generix/apps/side2/side2-dialogs.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-dialogs.lisp) before forwarding bytes to the PTY. That is why `F2` quick-rename (targeting the viewed shell via `%viewed-terminal-context-for-app` in [`generix/apps/side2/side2-ui-ext.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui-ext.lisp), even when picked from Unread) and `Ctrl+N` / `Ctrl+Shift+M` / `Ctrl+Shift+D` work reliably without leaking control sequences into the remote shell.

What if the Space already exists with the wrong spelling? [`rename-side2-space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3049) takes that Space and a name. Starting again with [`create-side2-space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3045) addresses an endpoint and requests a new object. Even a correctly named empty Space is a reason to stop and check the original tab request. [`create-side2-tab`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3065) on that Space can start another shell.

A workspace mutation and its readback have separate replies. `%workspace-edit` in [`generix/apps/side2/side2-actions.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-actions.lisp) follows a successful call with `workspace.get`. If that fails, a receipt remembers the daemon, returned identity where available and operation. A repeat of that operation with an outstanding receipt takes the readback route first. A missing reply to the **original** mutation is a different case. There may be no receipt. Inspect the workspace before retrying.

<a id="chapter-side2-activity-and-detach"></a>

#### Activity timestamps, cached age badges, and multi-window focus

Authoritative `created_at_ms` and `last_activity_ms` timestamps arrive from `side2d` ([`side2d/rust/crates/side2-core/src/terminal_timestamps.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-core/src/terminal_timestamps.rs)) through `cl-side2` (`cl-side2:session-created-at-ms` and `cl-side2:session-last-activity-ms` in [`cl-side2/src/model.lisp`](https://github.com/cl-LILAC/cl-side2/blob/1300f90ed3c12ebefa04834bf53da224e8736342/src/model.lisp)) and are projected by `%sync-session-activity-timestamps` in [`generix/apps/side2/side2-client.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp). When connected to an older `side2d` peer that omits those fields, Generix tracks activity locally and persists a monotonic fallback table to `~/.local/share/generix/side2-activity.sexp` (`*side2-activity-path*`, flushed on a bounded interval). Container rollups (`side2-space-last-activity-ms`, `side2-tab-last-activity-ms`, `side2-daemon-last-activity-ms`) power `SORT:` and `SHOW:` in [`generix/apps/side2/side2-cleanup.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-cleanup.lisp), while `side2-refresh-age-badge-cache` pre-formats ASCII badges once per minute or generation change so `ui-render` allocates 0 bytes on idle frames. Sidebar harness emblems are resolved with 0-byte normalization by `side2-node-harness-kind` (with Unicode/ASCII text sigils from `side2-harness-sigil`) and painted directly into the canvas via `paint-side2-harness-emblem` in [`generix/apps/side2/side2-ui-ext.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui-ext.lisp).

Scoped detached windows live in [`generix/apps/side2/side2-detach.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-detach.lisp) and are registered on the active desktop session via `session-side2-detached-windows` in [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp). `find-detached-side2-window` compares scopes (`:host`, `:space`, `:tab`, `:agent`) so repeat commands focus the live window. To prevent PTY resize thrashing when two windows view the same terminal, [`side2-app-may-claim-terminal-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-detach.lisp#L687) grants the resize claim only to the focused window (`%demote-other-terminal-claims` and `sync-detach-focus-claim` transfer ownership when focus moves, allocating 0 bytes when focus is unchanged).

The floating Activity/Thinking overlay ([`toggle-side2-activity-overlay`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-activity.lisp#L554) in [`generix/apps/side2/side2-activity.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-activity.lisp)) mounts inside a `side2-overlay-stage` container wrapping `:main-col`, so `:main-col` and `:terminal-view` keep identical layout bounds open or closed. While closed in PTY mode, `%sync-chat-watch-ext` in [`generix/apps/side2/side2-ui-ext.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui-ext.lisp) skips transcript subscription; opening the overlay subscribes live, caches dedicated `chat-thinking-card` and `chat-tool-card` instances independently of `:chat-messages`, and guards `terminal-paint-dirty` in [`generix/apps/side2/side2-ui.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui.lisp) so incremental row blits do not paint over the floating card.

### System design

#### Two sessions numbered 41

Try opening a host window, selecting one space, then picking a shell under a different space. [`side2-session-prompt`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L620) matches the displayed shell by daemon and session. [`side2-session-display-state`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L630) combines the result with the current activity without changing the agent's recorded state. A detached view still enforces its host, space, tab or shell boundary.

Terminal and Chat share a prompt sheet. In [`generix/apps/side2/side2-chat-ui.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-chat-ui.lisp), `refresh-moshi-chat-prompt-bar` keeps the old inline bar hidden. Follow `answer` in [`generix/apps/side2/side2-ui.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui.lisp). It checks that the captured [`side2-prompt`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2607) is still the current one. A prompt can link back to its [`side2-agent`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2606). The question itself is the object that takes the answer. Even a perfectly reliable connection can deliver an answer to the wrong agent if the view selected the wrong prompt.

For example, the Inspector labels the first option **[1]**. Its button invokes [`side2-answer-prompt`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3001) with index `0`. Dismissing from the card uses [`side2-cancel-prompt`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3005), which passes `-1`. In [`generix/apps/side2/side2-cl-backend.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-cl-backend.lisp), `%cl-send-prompt-answer` checks the connection, live daemon, membership, open state and option range. It sends the question ID and epoch with the choice or cancellation. **Answer sent to side2d** can still mean `:answering`. An error reply can return the question to `:open`.

Here's a test for that view. Put session 41 on each of two daemons and open a question only on the first. View the second. The second session should have no prompt. Now open a question there too, even using the same prompt number. The second question alone belongs on its sheet. Compare the lookup with `%terminal-has-open-prompt-p` in [`generix/apps/side2/side2-ui-ext.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui-ext.lisp). A search by session number needs a daemon boundary, as in [a terminal grid lookup](#chapter-fleet-identity).

#### Give the view a job it can finish

You can see both sides of that division by [renaming a tab while a second client edits it](#chapter-two-writers-rename). The desktop and the daemon can each stop the edit, using information from different points in time.

The interface can prevent submission against a visibly stale selection. It can't make a chain of requests atomic. When adding a new sidebar action, trace which steps the daemon commits, the identity returned at each step and what the client will show after a reconnect. A title alone makes a poor receipt. Two spaces on different hosts can have the same title.

Try applying that test to **Delete**. Removing a tab changes the workspace. Sending a signal changes the life of a process. [The distinction matters even for a tab containing only one shell.](#chapter-terminals-close)

[Back to contents](#contents)

---

<a id="chapter-terminals"></a>

## 02 · Did the build survive?

> **Needs review.** Last checked against 2026-12-22 generix@767ec89 side2d@5a2eaf6. This preview uses different or uncommitted sources.

A shell prompt comes back after a connection drops. You can see yesterday's tab name, the old command and the same session number. Does that prove the build is still running? Start by leaving evidence inside the process.

**Which terminal did you open?** The stock [`Super+Return`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1665) invokes [`spawn-terminal`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1665). It starts a separate terminal emulator. It doesn't ask SIDE2 for a new session. Workbench has a [glish shell](WORKBENCH.md#chapter-glish) as well. To follow this experiment, look for a SIDE2 host and a shell number.

<a id="chapter-terminals-marker"></a>

### Leave a marker

Use a disposable [shell on a practice host](#chapter-side2-add). Make sure you see a shell prompt in **Terminal**, with **CHAT** off. Click in the grid. In a Bourne-compatible shell, **run the assignment once**.

```sh
handbook_mark="lamp-$$"
```

**Probe the shell.** Run this second block now and after reconnecting.

```sh
printf '%s %s\n' "$handbook_mark" "$$"
```

Record the two matching numbers. The variable belongs to this shell. It isn't exported or saved to disk. Close the standalone Mission Control window normally. Reopen it, find the same shell and copy only the `printf` block again. Both numbers should match the one you wrote down. Repeating the assignment could make a new shell pass the test. A **fresh** reply with the old variable and PID is evidence of continuity. An old line painted back onto a screen tells you less.

If you have a second client, leave the first one alone and try the same read from the second. Take turns typing. You are both writing to one program. End the experiment with `unset handbook_mark`. To retire a disposable shell with nothing left running, use `exit` in that shell. Check for remaining workspace entries afterwards.

<a id="chapter-terminals-size"></a>

### A screen shared by two keyboards

Look above the terminal for the grid dimensions and **observer** or **claimed**. The Workbench view can claim automatically. A fresh standalone view normally starts with auto-claim off. When you open the same shell in two Generix windows (for instance the embedded Workbench view and a [scoped detached window](#chapter-side2-detach)), focus wins: [`side2-app-may-claim-terminal-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-detach.lisp#L687) in [`generix/apps/side2/side2-detach.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-detach.lisp) lets only the focused window hold the PTY resize claim so the two windows never fight over dimensions. **CLAIM SIZE** (**CLAIM** in compact mode) resizes the terminal to suit this view. Turning it off disables automatic claims here and tries to restore the old dimensions. It doesn't give another client exclusive control. An observer can still send input if authorised.

With this shell to yourself, run `stty size` before and after a claim with a differently shaped window. Compare **rows then columns** from the shell with **columns then rows** in the header. Release the claim when you're done. If the display shifted on a second client too, you've seen the difference between local zoom and changing the dimensions of the host's pseudoterminal (PTY).

To check the right edge in a claimed POSIX shell, run `printf '%*s\n' "$(tput cols)" '!'`. Look for **!** in the last column. Drag the sidebar divider, wait for the header to settle and run it again. On a display with fractional scaling, the number of columns can change even when two windows look equally wide. An observer in a smaller pane can still see a clipped grid. Take the size claim only when the other client can spare it.

- `Ctrl+Shift+F` toggles the focused terminal layout. Press it again inside the terminal if navigation disappeared.
- Use `Shift+PageUp` to revisit output. **FOLLOW TAIL** returns to live output. Typing to return can also send a key to the program.
- Drag and use `Ctrl+Shift+C` to copy. If **Copy failed** appears, the clipboard may still contain an earlier command. Try a smaller selection and [check the contents](DESKTOP.md#chapter-clipboard-line) in a scratch buffer. Middle-click pastes into a live terminal. Treat clipboard text ending in a newline as a possible command.
- **Terminal unavailable** means the observer could not open the screen. After a timeout, Workbench retries twice. Click the error to request another snapshot of the same terminal. Typing and paste stay disabled while the screen is unavailable or waiting for that snapshot. The retry control lives in [`generix/apps/side2/side2-stream-ui.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-stream-ui.lisp).
- **link lost** means the displayed grid can be stale. Wait for the connection and attachment, then ask for fresh output before resubmitting work.

If the output names a Markdown file, [click the path or link label](#chapter-side2-markdown). Try dragging across the same text to select it without opening anything.

<a id="chapter-terminals-close"></a>

### Which Close?

The **LAYOUT** action **CLOSE SHELL** removes a pane and closes its tab if it was the last pane. Removing the last reference can leave a living terminal with no place in the tree. Closing a tab or deleting a space can do the same. Avoid using layout changes to stop work.

**DELETE** (`Ctrl+Shift+D`, or the **DELETE** tab of the unified **MANAGE** modal) with **SHELL** selected is a different operation. Confirmation shows the `[- ...]` tree preview, requests terminal closure, then attempts to remove the pane. To retire many idle threads at once without touching `:working`, `:blocked`, `:done-unread`, or open-prompt sessions, use [Safe Stale Thread Cleanup](#chapter-side2-cleanup) ([`open-side2-cleanup`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-cleanup.lisp#L1696)), which runs `TerminalClose` and pane removal sequentially and prunes only newly-emptied tabs and spaces. A program may handle or ignore the signal and the second operation can fail separately. **Close acknowledged** tells you the daemon answered. Check the process on its owning host before concluding it stopped.

If you see **Pane removal unconfirmed** or **Close outcome unknown**, dismiss the dialog and use **RESNAPSHOT**. Check the original process and the tab independently. The first message means the close got through and the layout is uncertain. The second means the answer to the close request is missing. Repeating a signal can be harmful. Generix disables confirmation on that terminal object, but a fresh client has no such memory. If only the pane still needs removing, verify its tab and use the layout action deliberately.

### Under the hood

Try counting actual sessions in [a workspace containing a single terminal pane](#chapter-two-writers-run). The answer depends on what the creator asked the daemon to do.

<a id="chapter-terminals-external"></a>

#### Why does my preferred terminal never start?

From the desktop Listener ask for the argument list. This expression launches nothing.

```lisp
(generix.protocol:terminal-command-argv)
```

With the stock [`terminal-command`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L791), expect `("alacritty")` even if Alacritty is missing and `$TERMINAL` names an installed program. Follow `resolve-terminal-command` in [`generix/lisp/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp). Any nonblank configured string wins. An empty setting allows a search for an executable named by `$TERMINAL`, then the built-in list. A string such as `"foot -T Lamp"` would be one program name. In [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp), `%spawn-terminal` passes that list on and doesn't wait for a successful launch.

#### Predict the target before clicking

In the Listener, ask the desktop whether [`close-side2-terminal`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3061) takes a [`side2-pane`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2597) as its first argument. This reads the registry. You need no shell or connection. Enter one expression at a time.

```lisp
(count 'generix.side2:close-side2-terminal (generix.protocol:find-commands-for-type 'generix.side2:side2-pane) :key #'generix.protocol:command-name)
```

Expect `0`. Now change only the type to [`side2-terminal`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2604).

```lisp
(count 'generix.side2:close-side2-terminal (generix.protocol:find-commands-for-type 'generix.side2:side2-terminal) :key #'generix.protocol:command-name)
```

Expect `1`. In both expressions change `close-side2-terminal` to `close-side2-shell`. Predict the pair before pressing Enter. The layout command [`close-side2-shell`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3085) gives you `1` then `0`. The two lists can share other commands because both types descend from [`side2-object`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2589). In [`generix/lisp/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp), `find-commands-for-type` tests the declared first argument, including supertypes. It has no terminal to check for liveness and a command can require more arguments.

Follow [`close-side2-pane`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3093) into `side2-close-pane` in [`generix/apps/side2/side2-actions.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-actions.lisp). It delegates to the same shell removal function. With two panes it edits the layout. With one it takes the same path as [`close-side2-tab`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3073). Go up one more level and [`delete-side2-space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3057) removes the space with its tabs. Which of these requests names the process to signal? None. That requires the terminal operation.

<a id="chapter-terminals-timing"></a>

#### Time a switch

Which screen would you count as ready? A sidebar highlight can change while the terminal is still attaching. A live grid can arrive before the host confirms the requested size.

In a built Generix checkout, [`generix/tests/side2-integration.py`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/side2-integration.py) accepts `--bench mock` and `--bench wlroots`. Set `SIDE2D` to the daemon executable. The experiment uses a temporary home, a private socket and 22 disposable PTYs by default. Add `--ptys 46` to try a larger workspace. Add `--inject` to include pointer routing through the display backend. In [`generix/tests/side2-switch-bench.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/side2-switch-bench.lisp), follow `press-row` through `sample`. Each series drops the warmup, then reports the median and 95th percentile of 40 samples. The first time includes a paint of the new live grid and a Workbench texture upload. The second also requires the acknowledged grid dimensions. Neither measures physical scanout. The upload, pixel and Lisp allocation counts include six follow-up steps. Compare these with the time to paint one echoed character.

During a [switch](#chapter-side2-switch), Workbench requests the new observer before releasing the previous session's size claim. If a live screen was already painted, [`generix/lisp/session-chrome.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-chrome.lisp) can defer that window's repaint for up to 12 ms to combine attachment and resize. A compact view that automatically sizes a local PTY gets up to 16 ms for its taller grid. A ready grid paints immediately. The other windows keep running. A silent host can still take much longer to deliver a live grid.

For ordinary output, [`side2-terminal-dirty-rows`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-cl-backend.lisp#L346) asks which rows changed for this viewer without consuming the change. It returns the first row and the exclusive end. Two zeroes mean the view is clean. A missing query on an older grid library means the whole widget needs a paint. See [how the host clips the update](BUILD.md#chapter-ui-toolkit-invalidation).

The benchmark starts a daemon with `--no-holders`. A desktop with separate PTY holders can show a different echo time. In [`side2d/rust/crates/side2-net/src/holder.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/holder.rs), ordinary output can wait for the 16 ms publication interval. Compare back-to-back input with input sent 20 ms after the last frame. Measure the reply to the key and the frame that shows the character separately.

#### Trace three verbs

**Attach** through [`attach-side2-terminal`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3037) starts at `%cl-attach-terminal` in [`generix/apps/side2/side2-streams.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-streams.lisp). Generix asks for binary frames as an observer. Attachment can be pending before the grid is ready. `maybe-auto-claim-terminal` in [`generix/apps/side2/side2-ui-ext.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui-ext.lisp) checks layout, liveness and grid state before a separate resize request. The header's **claimed** status waits for an acknowledgement. That status describes this view's request history.

For the size calculation, compare `terminal-grid-size` with `lay-out-terminal` in [`generix/apps/side2/side2-ui.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui.lisp). Both use the visible part of the pane inside its focus ring. The painter rounds each cell to a whole number of physical pixels. A seven-pixel cell at 125% occupies nine pixels. A 700-pixel interior scales to 875 pixels and fits 97 complete cells. Asking for 100 would put the line ending beyond the border.

**Detach** through [`detach-side2-terminal`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3041) stops observation. The daemon in [`side2d/rust/crates/side2-net/src/ws_v2.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/ws_v2.rs) drops delivery and pending frames for a session on that connection. In Generix, `release-observed-terminal` in [`generix/apps/side2/side2-ui.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui.lisp) releases a reader. Another reader can still be using the subscription. A layout edit is different again. `emit_detached_terminals` in [`side2d/rust/crates/side2-net/src/server.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/server.rs) compares the set of referenced sessions before and after an edit and emits a lifecycle event when the last reference disappears.

**Close** in the Shell delete dialog calls `side2-delete-terminal`. Follow `TerminalClose` in the server. Signal zero in this request means use the default `SIGHUP` for a live terminal. An already dead terminal can instead be removed. When a restored workspace pane references a session ID with no backing PTY on `side2d` (for instance a transient non-kept pane skipped by reboot recovery, or when recovery is set to `off`), `%cl-project-workspace` in [`generix/apps/side2/side2-cl-backend.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-cl-backend.lisp) marks the stub terminal non-alive with lifecycle `:detached` (`no PTY` in the delete dialog), and `side2-delete-terminal` treats a definitive `not_found` reply from `TerminalClose` as confirmation that no process exists so it still proceeds to `side2-close-pane`. In [`generix/apps/side2/side2-client.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp) the client captured the original connection, workspace revision and pane. Imagine someone rearranged the tab before the acknowledgement arrived. Even an unchanged terminal number doesn't prove the same pane is still there. If those checks fail the client reports the partial result and skips the layout edit. A successful close reply and a confirmed layout change are different evidence again from an exit status.

The ordinary reaper in [`side2d/rust/crates/side2-core/src/reaper.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-core/src/reaper.rs) skips living terminals. Its configurable exit policy explains why some panes disappear after a clean shell exit while others linger. One case is fixed whatever the policy. A pane that the workspace keeps, whose process was killed by a signal nobody asked SIDE2 to send, stays on screen with its last output. An out-of-memory kill is the usual example. A clean exit, or a close you requested, is still tidied away as before. Find `protect_signal_exit` in the same file.

A holder is the small process that owns one terminal while the daemon restarts. If the daemon can't reach a holder at startup it now tries again, waiting a quarter of a second and then longer each time up to five seconds. An earlier daemon gave up after one attempt and the terminal looked dead until the next restart. A holder has no terminal of its own, so it writes its complaints to `holder.log` in the state directory.

Attaching can start a process. After a reboot a saved pane waits for its first viewer before its shell is started again. A caller needs `term:write` for that first attach. A read-only token can watch a terminal that is running. It can't be the one that brings it back.

### System design

<a id="chapter-terminals-recovery"></a>

#### Three kinds of return

**A client reconnects.** The process may have continued running. A new subscription and grid restore the view. The [shared client](#chapter-cl-side2) has to establish which session it is seeing and whether it can combine new output with old state.

**The daemon restarts.** In the default holder configuration a separate process owns the PTY master and keeps draining it. Follow the read loop in [`side2d/rust/crates/side2-net/src/holder.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/holder.rs) and `adopt_holder` in the server. A replacement daemon using the same state directory can recover a surviving holder. A supervisor that kills the whole process group or service can defeat this arrangement. With `--no-holders` the terminal lives directly in the daemon. A matching session number alone proves neither case.

**The agent resumes elsewhere.** An Antigravity process can hold a presence lock after its terminal has shut down. The [conversation handoff](#chapter-side2-conversation) has separate checks for this case. Setting `--auto-close-exited off` disables this cleanup and the consolidation of saved entries.

**The host reboots.** A new process may be started under the old SIDE2 session ID. In [`side2d/rust/crates/side2-core/src/reboot_recovery.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-core/src/reboot_recovery.rs), `collect_reboot_recovery_candidates` examines saved workspace panes, skipping active sessions, preserved holder sockets and invalid non-empty external session IDs. Before launching agents, `consolidate_pending_resumes` in [`side2d/rust/crates/side2-core/src/workspace.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-core/src/workspace.rs) checks for duplicate recovery entries with the same harness and conversation UUID. A live owner takes priority, then a pinned tab, then the first recovery candidate. Only missing, unpinned duplicates can be removed. Kept shells (`keep.enabled`) without a recorded external session ID (including panes whose agent ID was never resolved or whose [Nanocoder](#chapter-side2-nanocoder) hook key cannot be resumed) come back as fresh interactive shells in their saved directory, clearing any stale harness metadata. A local shell variable still does not survive a reboot — only the shell pane and working directory return. For a saved Codex, Claude or agy session ID, recovery builds the harness resume command and launches it through [`side2d/rust/crates/side2-net/src/exec_shell.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/exec_shell.rs) (`side2d exec-shell -- ...`), which runs the harness in a foreground process group and `exec`s `$SHELL` in-place when the harness exits so the pane stays alive instead of closing. Exiting an agent back to the shell clears the persisted auto-resume target until a new harness is launched in that shell. Recovery can fall back to the home directory when the saved directory is gone. Check the working directory as well as the conversation.

The defaults in [`side2d/rust/crates/side2-core/src/reboot_recovery.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-core/src/reboot_recovery.rs) request eager recovery with a 750 ms stagger and a maximum of 16 automatic starts. Configuration can change these values, defer recovery until needed or disable it. Selecting a tab or attaching to a pending session can itself trigger recovery. To investigate before opening a view, a suitably authorised local v2 caller can ask `workspace.recover_sessions` with `dry_run` set to true for pending, recovered and failed entries. Omitting that flag can launch programs.

A recovered entry records that SIDE2 started a process. It can't tell you that the harness restored the intended conversation or that a compiler finished. For a long build, keep the job's own log, exit status and expected artifact alongside the shell marker. Each answers a different question.

[Back to contents](#contents)

---

<a id="chapter-cl-side2"></a>

## 03 · What happened to the last keystroke?

> **Needs review.** Last checked against 2026-12-22 generix@767ec89 cl-side2@95c943c side2d@5a2eaf6. This preview uses different or uncommitted sources.

You press Enter and the connection drops. The last command may still be in the transport's queue. It may have run successfully and only the reply was lost. Trying it again is fine for `pwd`. For a deployment, first look for independent evidence on the host.

<a id="chapter-cl-side2-drop"></a>

### Drop the link without a server

Use a new scratch buffer in Workbench Editor. Set **LIVE** for the loaded client library and evaluate this form with `Ctrl+Enter`. Every operation here uses a new in-memory transport. The client never joins Mission Control's endpoint list.

```lisp
(let* ((wire (cl-side2:make-mock-transport))
       (client (cl-side2:make-client :transport wire))
       (outcome :waiting))
  (cl-side2:client-connect client)
  (cl-side2:client-poll client)
  (cl-side2:send-input client 41 "x"
    :on-error (lambda (e)
                (setf outcome (cl-side2:side2-rpc-error-outcome e))))
  (cl-side2:mock-transport-inject-close wire)
  (cl-side2:client-poll client)
  outcome)
```

Expect `:OUTCOME-UNKNOWN`. This example never even delivered the character to a terminal. The result tells you how much **the client** can prove.

Move the two lines starting at `mock-transport-inject-close` immediately before `send-input`. Evaluate again for `:NOT-SENT`. Now the client already knew it was disconnected at the point you tried to send. Restore your usual evaluation target.

A useful live check in the Workbench REPL is this one line. It only reads summaries for existing endpoints.

```lisp
(mapcar #'generix.side2:endpoint-counters (generix.side2:side2-endpoints))
```

Read the lists in endpoint order. Use `endpoint-name` in place of `endpoint-counters` to identify that order. Compare attempts across two samples. Rising counts suggest retries. A zero decode-fault count doesn't rule out a missing event. The shared client can request a fresh snapshot internally without propagating an error up to the counter.

### Under the hood

<a id="chapter-cl-side2-welcome"></a>

#### First the link, then the tree

1. In [`generix/apps/side2/side2-client.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp), `side2-connect` expects WebSocket v2 and binary terminal frames. `SIDE2_WS_SOCKET` overrides the local path. [`cl-side2/src/ws-unix.lisp`](https://github.com/cl-LILAC/cl-side2/blob/1300f90ed3c12ebefa04834bf53da224e8736342/src/ws-unix.lisp) uses `$XDG_RUNTIME_DIR/side2/ws.sock` by default when the runtime directory is set. `SIDE2_SOCKET` names a different protocol. A working binary IPC client doesn't test this route.
2. The server's `build_welcome_json` in [`side2d/rust/crates/side2-net/src/ws_v2.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/ws_v2.rs) assembles a snapshot for the caller. Look for the peer ID, daemon ID, boot ID, epoch, cursor, host list, workspace and terminal summaries. Grants also limit live events and replay. Local summaries and attach replies can include `created_at_ms` and `last_activity_ms` in Unix milliseconds. The daemon saves these across restarts in `terminal_timestamps` ([`side2d/rust/crates/side2-core/src/terminal_timestamps.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-core/src/terminal_timestamps.rs)).
3. In [`cl-side2/src/client.lisp`](https://github.com/cl-LILAC/cl-side2/blob/1300f90ed3c12ebefa04834bf53da224e8736342/src/client.lisp), `client-poll` first learns that the transport opened. `%reduce-welcome` later replaces the live tables, preserves drafts and emits an event. `%apply-session-timestamps` updates `cl-side2:session-created-at-ms` and `cl-side2:session-last-activity-ms` on each `side2-session` ([`cl-side2/src/model.lisp`](https://github.com/cl-LILAC/cl-side2/blob/1300f90ed3c12ebefa04834bf53da224e8736342/src/model.lisp)) monotonically while leaving absent fields untouched so older daemons remain wire-compatible. The shared library owns the fleet model and matching replies to request IDs. This part can run on the mock transport.
4. In [`generix/apps/side2/side2-cl-backend.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-cl-backend.lisp), `%cl-handle-event` responds to welcome by projecting that model into Generix objects (falling back to `~/.local/share/generix/side2-activity.sexp` when an older peer omits timestamps). It marks the endpoint connected and synced, starts follow-up reads and restores subscriptions. **CONNECTED** can therefore precede an agent list or terminal frame.

Watch the identity fields on two updates for a [Nanocoder shell](#chapter-side2-nanocoder). An unread flag can arrive without a harness field. The client keeps the current harness. When the foreground program exits back to the shell, an explicit empty harness clears the agent name and its conversation ID. The same shell number can then show a different program.

A desktop connection can edit the workspace even when the daemon has no editor. The Rust daemon advertises `buffer_review` as false. In [`cl-side2/src/desktop.lisp`](https://github.com/cl-LILAC/cl-side2/blob/1300f90ed3c12ebefa04834bf53da224e8736342/src/desktop.lisp), `review-request` still allows an empty buffer listing. It rejects a request to open a file before sending its path. An older desktop can omit the flag and keep its review tools.

In [`side2d/rust/crates/side2-net/src/ws_v2_dispatch.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/ws_v2_dispatch.rs), follow a peer edit. The request's `id` pairs it with a reply. A separate `peer_id` tells the hub which peer to change. After an interrupted edit, check the fleet list before repeating it.

The header's `rev` deserves a second look. `%cl-ensure-daemon` assigns version 8 for v2. The workspace revision comes separately from `fleet-workspace-rev`. If the header stays at 8 while you add tabs, the display is behaving as implemented.

What if the socket accepts only the first byte of a message? In [`cl-side2/src/transport.lisp`](https://github.com/cl-LILAC/cl-side2/blob/1300f90ed3c12ebefa04834bf53da224e8736342/src/transport.lisp), `%tr-flush-tx` advances the offset in the first queued buffer. A later message joins at the tail, so it cannot overtake that suffix. The updated queue keeps a pointer to its last entry to avoid walking the backlog on each send. Draining the queue or resetting the connection drops that pointer. Neither event proves that the program handled your keystroke.

#### The cost of a workspace update

Look at the text path in [`cl-side2/src/ws-frame.lisp`](https://github.com/cl-LILAC/cl-side2/blob/1300f90ed3c12ebefa04834bf53da224e8736342/src/ws-frame.lisp). The decoder validates the complete message and counts Unicode characters before allocating the result string. A code point can cross a WebSocket fragment boundary. The same decoder checks cell text in [`cl-side2/src/frame-binary.lisp`](https://github.com/cl-LILAC/cl-side2/blob/1300f90ed3c12ebefa04834bf53da224e8736342/src/frame-binary.lisp). In [`cl-side2/src/json.lisp`](https://github.com/cl-LILAC/cl-side2/blob/1300f90ed3c12ebefa04834bf53da224e8736342/src/json.lisp), an ordinary quoted field needs one substring. An escape takes the longer parsing path.

In [`cl-side2/tests/run-tests.lisp`](https://github.com/cl-LILAC/cl-side2/blob/1300f90ed3c12ebefa04834bf53da224e8736342/tests/run-tests.lisp), `test-workspace-text-decoding` splits one message at each byte boundary. It also checks the allocation cost of decoding a long message. Watch the request count too. A [confirmed selection](#chapter-side2-switch) can save the cost of a whole second workspace.

<a id="chapter-cl-side2-grid"></a>

#### From a tab to a grid

The SIDE2 Workbench package opens a terminal observer or chat subscription in [`generix/apps/side2/side2-streams.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-streams.lisp). After a timeout, the same live view can try twice more. Closing the view retires its request. A late error from that request cannot replace the new grid or cancel a newer chat watch. Permission failures stop immediately. The reader can retry an open without replaying a keystroke, paste or answer.

Imagine tab 3 showing shell 41. `%cl-project-workspace` looks up the Generix tab by its ID on that daemon. For each pane it includes the tab, position, kind, session and buffer in the lookup key. Replace shell 41 with 42 in the same position and the tab can survive while the old pane becomes obsolete. That explains [the dialog's target check](#chapter-side2-receipt).

Terminal pictures take a shorter route. `encode_s2f2_frame` writes a 32-byte little-endian header followed by changed cells encoded in runs. `client-poll` gives a binary consumer the first chance to take a frame. In Generix, `%cl-apply-binary-s2f2` finds the session ID at byte offset 16 and looks up the grid on **that endpoint**. A late frame for a detached grid is consumed and discarded. A successful native update in [`generix/c/side2_grid_cabi.cpp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/side2_grid_cabi.cpp) avoids applying a second copy to the Lisp grid.

A frame generation describes screen contents. An ordinary update can carry one row, even after several generations of changes. Keep untouched rows and replace the whole grid on a snapshot. A resize or a gap beyond the daemon's retained history can trigger a new snapshot. After reconnecting, wait for the new attachment's snapshot before drawing. Binary frames carry a generation and no wall-clock timestamps.

Follow a full frame back to its source. In [`side2d/rust/crates/side2-vt/src/lib.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-vt/src/lib.rs) the capture callback reserves enough cells for a row. The WebSocket encoder can borrow the [current screen](#chapter-terminal-read) for a full snapshot. In [`side2d/rust/crates/side2-proto/src/compact.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-proto/src/compact.rs) a text run reuses one temporary UTF-8 buffer. The byte check in [`side2d/rust/crates/side2-proto/tests/wire_golden.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-proto/tests/wire_golden.rs) includes adjacent text and spaces, a combining character, a style change and a stream ID.

This gives you two different checks for a blank terminal. Look for the correct session under its tab, then check attachment, native grid availability and incoming frames. Seeing sessions in the tree proves only the first path worked.

### System design

#### Four ways of counting

For a concrete use of the workspace revision, [try replacing the title of one tab from two different clients](#chapter-two-writers-run). A single change elsewhere in the workspace can invalidate an edit.

A **request ID** pairs one call with a reply. A **workspace revision** describes a layout. An **epoch and cursor** locate events in a stream. A **frame generation** belongs to a terminal picture. Collapsing them into a single "last updated" number would let a successful resize hide a missed edit.

Read `%update-continuity`. An explicit replay gap or an incompatible epoch can request resynchronisation. A jump in a scalar cursor alone is insufficient. The `cursor` object inside a terminal snapshot can even mean screen coordinates. Generix responds to `:resync-required` by asking for fresh state. Refresh is a read, so it can repair missing knowledge without duplicating a keystroke.

On disconnect `client-handle-disconnect` removes pending requests and notifies their owners. Interrupted reads can report `:disconnected`. Input is marked non-idempotent and takes the uncertain path you exercised. Generix marks grids stale and schedules another connection. On welcome it can request another observation of a session. It has no general way to tell whether the last character reached the child. Build verification into the operation you care about, for example by querying a job ID before asking for another run.

[Back to contents](#contents)

---

<a id="chapter-two-writers"></a>

## 04 · Why did the second title win?

> **Needs review.** Last checked against 2026-12-21 generix@7455f14 cl-side2@abb70c7 side2d@ae26cd9. This preview uses different or uncommitted sources.

[`try-writers.py`](../examples/try-writers.py) · [`two-writers.lisp`](../examples/two-writers.lisp)

Two people see a tab called **Index**. You start typing **Plate**. Before you press Save, your colleague calls the tab **Proof**. Both of you have permission to edit it. What should you see when you look up?

<a id="chapter-two-writers-rename"></a>

### Find out what you selected

In Mission Control, you have two ways to rename an object without guessing what it points at:

- Press `F2` for the inline quick-rename bar. It targets the **currently viewed shell** first (even when focus is inside the terminal grid or you jumped there from Unread), falling back to the selected tree row when no live terminal is displayed. Read both the label (**RENAME SHELL:**, **RENAME TAB:**, or **RENAME SPACE:**) and the `<host> / <space> / <tab>` breadcrumb before typing.
- Open **MANAGE** (`Ctrl+Shift+M`) and choose **RENAME** to pick any **Host → Space → Tab → Shell** explicitly and verify the `[~ ...]` line in the live ASCII tree preview before committing.

A **TAB** rename changes the title in the workspace; a **SHELL** rename names a terminal that could also appear in another tab; a **SPACE** rename names the whole group. You can use **CANCEL** or `Escape` to leave the name alone. Picking a shell can itself change the active selection on the server.

If you see **Workspace changed. Reopen Rename to verify the target.**, your client has already learned of a change. Check the host, space, tab and current title before reopening the bar. A colleague could have rearranged the panes or renamed the space. If the title is already the one you wanted, you're done.

<a id="chapter-two-writers-run"></a>

### Give two readers the same first page

The experiment runs from a Handbook checkout with Python 3, SBCL, a sibling `cl-side2` checkout and a built `side2d/build/side2d`. Override `CL_SIDE2_DIR` and `SIDE2D` for other paths. The launcher starts a private daemon with a new home, state directory and Unix sockets. It removes the practice workspace on exit. You can read the whole experiment here without running anything.

```sh
make try-writers
```

Both clients see **Index**. A changes it to **Proof**. B tries to send **Plate** two ways. Pause at each line and decide what the next person will see.

```text
A and B read Index at the same revision.
B updates from Index. revision_conflict leaves Proof.
B sends only a rename. Plate wins.
A renames the space. Same tab, new revision, another conflict.
A fresh reader sees Cover. No terminal sessions.
```

Where did **Cover** come from? After the space changed, B asked for a fresh workspace. The script compared the complete old and new tab records, including every pane, and checked that the title was still **Plate**. Only then did it request **Cover** with the new revision. A third connection read the result back. That rules out a private label painted by B.

There is a terminal-shaped pane in this tab. It has no process. The example uses `create-tab` directly. [Mission Control can arrange a new shell](#chapter-side2-receipt) with an additional operation. Counting panes would have given you the wrong answer about how many shells we ran.

### Under the hood

<a id="chapter-two-writers-calls"></a>

#### Which question did the Lisp client ask?

Open `examples/two-writers.lisp` at `experiment`. The small `rpc` helper pumps one client until a callback runs. Waiting makes the order of the edits reproducible. The value saved as `draft` is the exact reply B read, even if newer events subsequently reach its live model.

1. `update` calls `cl-side2:update-tab` in [`cl-side2/src/desktop.lisp`](https://github.com/cl-LILAC/cl-side2/blob/1300f90ed3c12ebefa04834bf53da224e8736342/src/desktop.lisp). Read its positional arguments. They carry the tab ID, B's earlier **workspace revision**, a vector containing one node with `origin` zero, and the active index zero. B is asking to keep the first pane of that layout and set the title. This vector replaces the whole layout. Never copy it into a multi-pane tab.
2. `cl-side2:rename-tab` in [`cl-side2/src/client.lisp`](https://github.com/cl-LILAC/cl-side2/blob/1300f90ed3c12ebefa04834bf53da224e8736342/src/client.lisp) asks for the same title by tab ID alone. It carries no record of when B saw **Index**. By the time the server handles that request the tab says **Proof**. The server can preserve the latest panes and still replace the newer title.

The wire methods are `tab.update` and `tab.rename`. Try finding which one the **RENAME TAB** button sends before reading on.

<a id="chapter-two-writers-button"></a>

#### The button takes the longer route

`pick-tree-row` in [`generix/apps/side2/side2-ui.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui.lisp) records a layout target. `F2` (intercepted inside `ui-side2-terminal` before PTY forwarding via `side2-handle-dialog-shortcut` in [`generix/apps/side2/side2-dialogs.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-dialogs.lisp)) reaches `side2-begin-rename-target` in [`generix/apps/side2/side2-ui-ext.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui-ext.lisp), which resolves the currently viewed shell first (`%viewed-terminal-context-for-app`) and falls back to `layout-target` when no live terminal is viewed; the unified **MANAGE** modal (`Ctrl+Shift+M` → **RENAME**) lets you target any Space, Tab, or Shell explicitly. Both paths remember the object and workspace revision and stop before sending if the target disappeared or the revision changed (`current-rename-target`).

Follow the `side2-tab` branch of `side2-rename-object`. It calls `side2-update-tab-layout` in [`generix/apps/side2/side2-actions.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-actions.lisp) with the existing layout and the proposed title. **It sends `tab.update`.** Even if A's change hasn't reached B's screen, the request carries a revision the server can reject. Calling the shorter Lisp function from a new client would change the behavior of this button.

### System design

<a id="chapter-two-writers-interval"></a>

#### When did the clock start?

Look up both method names in [`side2d/rust/crates/side2-net/src/ws_v2_dispatch.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/ws_v2_dispatch.rs). Each builds a `TabUpdateIfRevision`. Seeing the same structure in the debugger can be misleading. Trace the number inside it back to its source.

- `tab.update` checks the revision supplied by the caller before interpreting `origin`. Otherwise yesterday's pane zero could select today's entirely different shell. It forwards that same revision for the final check.
- `tab.rename` reads the workspace while servicing the request. It copies the latest tab it sees, changes the title and forwards **that read's revision**. This protects the interval between the server reading and writing. The time B spent typing lies outside it.

In [`side2d/rust/crates/side2-net/src/server.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/server.rs) the event loop compares the supplied revision against the owning store before changing anything. This catches a stale view even within the server. In [`side2d/rust/crates/side2-core/src/workspace.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-core/src/workspace.rs) follow `workspace_rev += 1`. A successful change to a different part of the workspace can invalidate the number. Our second conflict is the cost of checking one number for a whole workspace.

A possible design for a new title editor is to include the title the person read and ask the owner to compare it at the instant of the write. That would let an unrelated space rename pass. It would also miss **Index → Proof → Index** if you needed to know that someone else had edited the title. Decide which promise your editor makes before choosing the operation.

When is an accepted change safe from a power cut? A change to the structure, such as a new tab, a rename or a moved pane, is written to disk before the daemon acknowledges it. Selecting a tab or a space is different. That is acknowledged at once and saved within two seconds, or at shutdown. After a crash you can find yourself on the tab you were looking at a moment earlier. The titles and layout you were told about are there. Follow `commit_focus` and `flush_focus` in [`side2d/rust/crates/side2-core/src/workspace.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-core/src/workspace.rs).

There's one more distinction. `revision_conflict` gives you evidence of refusal. **Saved. Refresh pending.** means the write succeeded and the new view is missing. [A broken link](#chapter-cl-side2-drop) may leave even the write in doubt. All three can leave old text on the screen. A fresh read is useful in all three cases. An automatic repeat can destroy the change you wanted to find.

[Back to contents](#contents)

---

<a id="chapter-fleet"></a>

## 05 · A live hub and a missing host

> **Needs review.** Last checked against 2026-12-21 generix@83b63cc cl-side2@227b01d side2d@ae26cd9. This preview uses different or uncommitted sources.

Suppose you can type in a local shell while the remote terminal beside it looks frozen. Both host buttons seem healthy. Where could the connection be broken?

Draw the route. Generix has a connection to a local `side2d`, the hub. For a mesh peer that hub maintains another link to the daemon on the owning host. Each link can fail independently. A phone connected to the hub would add a third link.

<a id="chapter-fleet-status"></a>

### Read the whole status

Open [`Super+a`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1436). Find **HOSTS** or open **+HOST** in compact mode. Select an existing host chip. This selects a host for the controls and shows its detail. Check the terminal's own destination before typing.

1. Read the short state. **LIVE** describes a connected, synced endpoint. **MESH** tells you the connection used for this peer is up from Generix to the hub. Read on even if there's a recent round-trip time.
2. In the detail line look for the separate **mesh** state and error. A peer can be reconnecting while the button still reads **MESH**. **NO TUNNEL** points to another route, a client-managed SSH forward.
3. Compare a known local session with the remote one. If the local one responds, avoid resetting every connection. When the peer comes back, look for its current workspace and try a fresh, harmless read in a known shell. If an earlier command may already have run, [verify its result first](#chapter-cl-side2-drop).

**DISCONNECT** on a mesh endpoint can request **removal of the peer from the hub**. Other clients can lose that route. For a break, leave the view. Use **RECONNECT** on a selected mesh host only if you intend to reset the hub's connection to that peer. Even this can interrupt other viewers.

<a id="chapter-fleet-read"></a>

### Look past a short label

When the detail is clipped, try this in the live Workbench REPL. It reads the already known peers of the primary hub. A missing primary or empty list gives `NIL`.

```lisp
(mapcar #'generix.side2:fleet-peer-state (generix.side2:side2-fleet-peers))
```

Substitute `fleet-peer-id` or `fleet-peer-error` for `fleet-peer-state` to see the corresponding identities or errors. These are local snapshots. If the list changes between queries, inspect a single peer before acting. The same host may be absent from the sidebar if it hasn't connected yet.

**SYNC ACTIVITIES** is unrelated to link recovery. It pairs a daemon's Spaces with desktop Activities. To see a possible naming collision without enabling it, evaluate the following in one line.

```lisp
(mapcar #'generix.side2:side2-space-activity-name '("Lamp test" "lamp-test"))
```

Both become `:LAMP-TEST`. If switching Activities takes you to an unexpected Space, check the paired daemon and the space names. The normal mapping uppercases alphanumerics and collapses gaps. Reverse lookup takes the first match.

### Under the hood

<a id="chapter-fleet-target"></a>

#### Follow a host selection

If you were given a terminal command instead of the application, check [the two spellings that reach the fleet client](#chapter-command-lines-try). `unknown option fleet` can occur before any machine has answered.

In [`generix/apps/side2/side2-ui-ext.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui-ext.lisp), `%host-state-ext` chooses a short label. The connected, synced branch for a mesh child can return **MESH** before considering the peer's state. `%host-detail-ext` formats both. This is a useful place to change the display if a green link has misled you.

`%add-host-ext` checks for a primary fleet endpoint. With one available, **+ ADD HOST** asks it to register or update a peer and connect automatically. A name like `user@lab` yields peer ID `lab`. Changing the user can update the same peer. Without a primary, the fallback asks Generix to manage an SSH tunnel. Adding a host changes connectivity and can change saved configuration.

The shared library can represent many hosts in one client. Generix takes another approach. `side2-connect-fleet-peer` in [`generix/apps/side2/side2-client.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp) gives each connected peer its own endpoint using the **parent's socket path**. `%connect-cl-side2-endpoint` supplies `:target-peer` to a dedicated client. Requests carry a `host` field. In [`cl-side2/src/client.lisp`](https://github.com/cl-LILAC/cl-side2/blob/1300f90ed3c12ebefa04834bf53da224e8736342/src/client.lisp), `%reduce-welcome` skips the hub's local workspace and sessions for a targeted connection. Follow-up requests fetch the target's state. A filter also keeps ordinary events from other peers out.

`side2-fleet-peers` returns peer records. The earlier `mapcar` extracted a state from each one. To see what you can actually reconnect, read the Inspector for a [`side2-endpoint`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2591). The endpoint describes the route. Follow its [`side2-daemon`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2593) link for workspace revision, terminals and open prompt counts. **RESNAPSHOT** requests fresh data through [`side2-refresh`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3017). **RECONNECT NOW** uses [`side2-reconnect`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3009) to restart the connection and can start a dead managed tunnel.

Read the extra controls at the bottom before deciding on a repair. A [`side2-fleet-endpoint`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2600) adds **RECONNECT PEER** and **REMOVE PEER**. The first uses [`reconnect-side2-host`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3097) and can ask the hub to reconnect upstream. The second uses [`disconnect-side2-host`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3101) and can affect everyone using that peer. A managed [`side2-forwarded-endpoint`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2598) instead shows the SSH host, tunnel state and controls for that forward. Leave these buttons untouched during diagnosis.

<a id="chapter-fleet-heartbeat"></a>

#### Why an idle peer can wake a busy desktop

Suppose a hub has four connected peers. A heartbeat about one peer can reach the hub client and all four child sockets. In [`generix/apps/side2/side2-cl-backend.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-cl-backend.lisp), each child checks its own route. A lost binding disconnects and a new binding starts a refresh. An unchanged binding leaves the view alone.

The hub asks for the current list in [`generix/apps/side2/side2-actions.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-actions.lisp). Compare two replies in `fleet-heartbeat-tests` in [`generix/tests/test-side2.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-side2.lisp). An identical reply still completes the request. A new round-trip time changes the badge once. Reordering the same hosts also changes the view. This keeps a quiet fleet from repainting the terminal on every ping.

#### A second route to this machine

If a hub lists its own network address as a connected peer, count daemon IDs before counting terminals. The local flag alone can miss this case. When a peer and its parent share the same nonzero daemon ID, Generix keeps the administrative peer record and skips the extra automatic subscription. A late welcome for that route cannot take ownership of the direct connection's terminals. You can see one set of sessions and still find both routes in the host controls.

For [Markdown previews](#chapter-side2-markdown), check the SSH destination as well. A healthy mesh route can deliver a terminal even when direct SSH from this desktop is unavailable.

<a id="chapter-fleet-identity"></a>

#### Two hosts both have session 41

At the hub, `ensure_ws_peer_binding` in [`side2d/rust/crates/side2-net/src/ws_v2_mesh.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/ws_v2_mesh.rs) establishes a per-client peer binding for streaming. Follow `bind_client` and `forward_from_client` through [`side2d/rust/crates/side2-net/src/server.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/server.rs) to [`side2d/rust/crates/side2-net/src/fleet.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/fleet.rs). A terminal attach becomes a request on the peer link. A reply must still match the connection and binding before it can update the client.

Now trace the return path. Generix looks up a grid by session number **inside one endpoint**. If you pooled all the sockets and keyed only by session number, output from one 41 could appear under another. [Cadrlet](#chapter-cadrlet) uses a shared connection and needs another way to preserve that address.

Older versions of the [rescue console](#chapter-rescue-host) could fall back to a local terminal with the same number after a failed peer request. The updated console stops before attaching. Check the destination before attaching.

Keep Chat open while the owner retires a [stopped Antigravity shell](#chapter-side2-conversation). The conversation file can continue to grow. On `terminal.removed` the hub cancels pending requests and releases that session’s watch for this client on this peer. A subscription to the same file from a different shell stays live.

<a id="chapter-fleet-slow"></a>

#### When a live peer opens slowly

While a host is **connecting**, the hub asks which features the owner supports, then fetches the workspace, agents and pending questions. A terminal can change during any of these steps. The hub keeps those updates and advances setup only when it receives the reply for the request it sent. Without the feature reply the hub could show a connected host whose Chat never opened.

Each setup request has 20 seconds to receive its reply. Unrelated activity leaves that deadline in place. If setup stalls, the hub drops the incomplete connection. A host configured to reconnect automatically can then try again. Check the peer state before opening a session.

A heartbeat can be current while a large chat history occupies the connection. Try opening the terminal and wait for its first live frame before typing. If the terminal works but Chat cannot verify the shell, [check the conversation owner](#chapter-side2-conversation). Reconnecting the entire fleet cannot supply a missing conversation ID.

Compare the hub's deadlines in [`side2d/rust/crates/side2-net/src/ws_v2.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/ws_v2.rs) with the sender in [`side2d/rust/crates/side2-net/src/transcript_blocks.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/transcript_blocks.rs). When both daemons advertise bit 17, the owner can split a large transcript into 64 KiB pieces, compress each piece if it shrinks, and let terminal output pass between pieces. An older peer receives the original single update.

A silent peer has four seconds to attach a terminal and five seconds to open a chat. The first valid history block buys a chat four more seconds. The hub drops the last expired viewer's interest while preserving any other reader. The time limits cover the peer request. Client retries and the connection to the hub can add to the wait.

### System design

#### Repair only what broke

When a peer vanishes, `handle_peer_closed` retires the binding, removes its transcript watches and finishes outstanding attach or subscription requests with errors. The WebSocket to the hub can stay open. The daemon's reconnect scheduler backs off for peers it still wants to connect to. The delay starts over only after a link has stayed up for thirty seconds. A peer that connects and drops straight away keeps waiting longer between attempts.

What happened to a request that was on its way? The hub's daemon now says. If the request was still waiting in its send queue, the error reads **disconnected before the request was sent**. Nothing reached the peer and you can send it again. Otherwise the error starts `outcome_unknown`. The peer may have carried it out. Look at the remote terminal before repeating a keystroke or a close. A reply that arrives after its request was given up is dropped. An earlier daemon handed it to every client bound to that peer as though it were news. Find `never_sent` in [`side2d/rust/crates/side2-net/src/fleet.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/fleet.rs).

`%sync-fleet-peer-endpoints` updates existing child endpoints from the hub's peer list. On recovery, `side2-connect-fleet-peer` can restart the child to re-establish subscriptions. Removal from the list is a separate transition that can drop the child entirely. This distinction is why the button matters.

For a disconnected phone, ask which machine went away. Losing a viewer leaves the hub and owning host able to continue. Losing the peer cuts observation through the hub for every viewer of that host. Losing the hub interrupts all routes through it. None of those observations alone proves that a remote job ended. [Check the process and its output on the owning host.](#chapter-terminals-recovery)

[Back to contents](#contents)

---

<a id="chapter-command-lines"></a>

## 06 · Why does the daemon reject a command its own client accepts?

> **Needs review.** Last checked against 2026-12-21 generix@83b63cc side2d@ae26cd9 glish@0997500. This preview uses different or uncommitted sources.

[`try-writers.py`](../examples/try-writers.py)

A colleague can list the peers on a machine. Your copy of the same program reports `unknown option fleet`. If you spend the next hour checking whether the remote machine is up, you won't get any closer to the answer. Your request never reached the local daemon.

<a id="chapter-command-lines-try"></a>

### Three spellings, one program

Here are three lines someone might send you. Read them on paper. A real fleet report can contain host names and connection details. The practice exercise uses an empty fleet.

```text
side2ctl fleet list
side2d ctl fleet list
side2d fleet list
```

The first two ask the control client to list peers. The third hands `fleet` to the part of the program that parses daemon startup options. It rejects that word. Now substitute `status` for `fleet list` in all three lines. **All three spellings work** with this build and a reachable daemon. Someone who got used to the shorter form for status could reasonably expect the same trick to work for fleet.

Try the comparison in a Handbook checkout with Python 3 and the unified `side2d/build/side2d` binary built in the neighboring checkout. You can supply the full path in `SIDE2D`. The launcher starts a fresh local daemon, makes a temporary link named `side2ctl` to the same executable, supplies a private socket to both control calls and checks the failure separately.

```sh
make try-routing
```

Both control clients should print `no fleet peers`. That's a successful question with an empty answer. The final line should include `unknown option fleet`. A failure to connect to a socket would be a third result, one step further along than an option error.

Two more commands are worth knowing when the daemon itself is the question. `side2ctl stats` prints how long the daemon's single event loop has been taking: the median, the slowest one in a hundred, the worst, and which kind of work was slowest. A terminal that feels sticky on every client at once usually shows up there. `side2d updater unquarantine --sha256 <digest>` lifts the mark that stops a build from being installed again after a failed upgrade. An upgrade that was merely interrupted no longer earns that mark. Run `side2d updater resume` and it works out from what is installed and running whether to finish, abandon or undo the upgrade.

To look up the next surprise, search the Handbook index for `fleet`. Choose [`side2d ctl fleet`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L3600) and compare [`side2d ctl status`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L2537). The index names the entry point. Some verbs take more arguments or make changes. Follow the source link before trying an unfamiliar one.

<a id="chapter-command-lines-nanocoder"></a>

### Preview the two Nanocoder files

The first preview shows the status hooks. The second shows the stdio server for SIDE2 tools. Run these in the intended project with a trusted, installed SIDE2 client. Both previews leave your files untouched.

```sh
side2ctl hook-install nanocoder --dry-run
side2ctl mcp-install nanocoder --dry-run
```

Check for `agents.config.json` on the first line of the first preview and `.mcp.json` on the second preview. The directory follows `NANOCODER_CONFIG_DIR` or the `nanocoder` subdirectory of your XDG configuration home. Check any warning about project overrides before changing user settings. If the client rejects the harness, check which version is installed.

To install, back up the two private files, repeat the commands without `--dry-run` and restart Nanocoder. Keep a disabled server disabled unless you intend to enable it. Restore the backups to undo the change. If the installers created a file and you added settings later, remove only the generated entries.

[`side2d ctl hook-install`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L1009) and [`side2d ctl mcp-install`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L1031) share the merge routines in [`side2d/rust/crates/side2-cli/src/ctl/nanocoder.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl/nanocoder.rs). A hook reports only when it has a SIDE2 session and socket. Starting Nanocoder outside SIDE2 should still accept a prompt. To distinguish a native wait from a tool call, [check the terminal and the question panel](#chapter-side2-nanocoder).

### Under the hood

<a id="chapter-command-lines-binary"></a>

#### Read the program name too

Open [`side2d/rust/crates/side2d/src/main.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2d/src/main.rs). At `main`, `argv[0]` supplies the name the caller used. The program looks at the last component. In the practice exercise the executable behind the temporary link never changed.

1. Called as `side2ctl`, it handles a few special cases, then goes to `run_ctl_main`. Called as `side2`, it heads to the text interface. Those last three letters change what will read your arguments.
2. Called as `side2d`, it checks its own subcommands. `ctl` rebuilds the argument list, removing that one word. The control client now sees `fleet` as its first command.
3. For short forms, find `is_ctl_subcmd`. There's a list of names. `status`, [activity](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L2472) and [recover-sessions](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L1627) are in it. `fleet` and [term-rename](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L2590) are missing. The program still has some special cases of its own, including `tui`. Otherwise it hands the original arguments to `run_daemon_main` in [`side2d/rust/crates/side2-net/src/server.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/server.rs).

<a id="chapter-command-lines-handshake"></a>

#### Find the first operation that can fail

In [`side2d/rust/crates/side2-cli/src/ctl.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs), search for `run_ctl_main`. This client parses socket options **before** reading the command. So the practice launcher puts `--socket` and its temporary path after `ctl` and before `fleet`. The control socket carries binary IPC. [Generix connects with WebSocket v2](#chapter-cl-side2-welcome) instead. A successful report from one connection leaves the other to be checked.

Find the two comparisons with `fleet`. The first helps pick a protocol revision for the greeting. The later branch handles the subcommand. `list` sends `FleetPeersList` and waits for a listing. Only there can the client discover an empty fleet. [A disconnected peer](#chapter-fleet-status) would still be an entry.

### System design

<a id="chapter-command-lines-duplicates"></a>

#### Two copies of the same decision

The handler knows how to list peers. An earlier dispatch table separately decides which words can reach it without `ctl`. There are good reasons to reserve some words for the daemon. But adding a new client command doesn't force a decision about its short form.

Try reviewing a proposed fix. A patch adds `fleet` to the help string. Which of our three results changes? None. A patch adds it to `is_ctl_subcmd`. Now the third line should agree with the first two. To keep the spellings independent by design, test the rejection as well as the success. The Handbook compares the dispatch lists in `make commands-test`, while `make try-routing` checks an actual binary. Neither tells you which executable a colleague has on their path.

<a id="chapter-command-lines-shell"></a>

#### Before the program even starts

Inside [glish](WORKBENCH.md#chapter-glish-prompt), [`which`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/builtins.lisp#L644) searches the executable path. [`type`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/builtins.lisp#L625) also checks aliases, functions and builtins. Can it always tell you what will run? Here's a counterexample from the reviewed build. Start a **new glish process** with this one command from a normal shell. The temporary function exists only in that process.

```sh
glish -c 'echo() { printf SHADOW; }; type echo; echo Hello'
```

Our copy prints `echo is a shell function`, followed by **Hello**. The function would have printed **SHADOW**. In [`glish/lisp/builtins.lisp`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/builtins.lisp) the query checks shell functions before builtins. In [`glish/lisp/eval.lisp`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/eval.lisp) the evaluator checks a `defcmd` entry, then a builtin, then a shell function. Here [`echo`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/builtins.lisp#L100) wins.

The same split affects discovery of optional commands. [`side2-spaces`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/side2.lisp#L204) and [`side2-sessions`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/side2.lisp#L213) are defined in [`glish/lisp/side2.lisp`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/side2.lisp), part of the optional `glish/side2` system in [`glish/glish.asd`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/glish.asd). The `type` builtin doesn't consult that table. The entry's presence in this book proves where it's declared. Which table does the process in front of you actually use?

If you're changing glish, a promising starting point is a shared resolver that returns both the chosen command and its kind. Keep `which` useful for the narrower question about executable files. The SIDE2 example needed an explicit list of shortcuts. This one needs the explanation to agree with execution.

[Back to contents](#contents)

---

<a id="chapter-terminal-read"></a>

## 07 · Did the command finish?

> **Needs review.** Last checked against 2026-12-22 generix@82a6328 cl-side2@353079b side2d@a181965. This preview uses different or uncommitted sources.

A job checked 530 parts. Part 500 is the one you care about. You ask SIDE2 for the last 500 lines and find part 416 immediately followed by 508. The screen ends with `phase=failed`. Your script waited for the session and got a return code of zero.

Would you send the job again? In this case the original process is **still waiting for input**. Part 500 is still in memory too. Asking for fewer lines will bring it back.

<a id="chapter-terminal-read-evidence"></a>

### Check before typing

Start with [the host and session number](#chapter-side2-find). A tab title can change while you are looking at it. A number from one daemon can name a different process on another. Keep terminal contents private. The examples below use invented output.

**After a restart**, check for [a pending recovery](#chapter-terminals-recovery) before opening the terminal. Even [`side2d ctl read`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L3200) can start a replacement process. On the intended host, [`side2d ctl recover-sessions`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L1627) with `--status` asks for a dry run. Keep that flag. This inquiry uses the local v2 WebSocket. With custom sockets, supply its path with `--ws-socket` in the recovery arguments and verify it belongs to the same daemon as your control socket. If you can't establish that, stop.

For an already attached [terminal](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2604) in Mission Control, use **FOLLOW TAIL** to see the bottom. Check whether the program is asking a question. An agent's **CHAT** can show a tool call without the program's last screen. An ordinary shell can have a full screen and no conversation at all.

For the rest of this chapter imagine session 41 on a known practice daemon. Read these as examples on paper. The [control client](#chapter-command-lines) takes the socket path before the verb. The script below supplies its own path and discovers its own number.

```text
side2d ctl --socket PATH term-list
41 80x24 running

side2d ctl --socket PATH wait 41 --timeout 0
blocked    source=handbook    detail=
```

[`side2d ctl term-list`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L2563) says the terminal's process is alive. If you typed a command at a shell prompt, the shell itself can stay alive long after the command returns. [`side2d ctl wait`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L3473) already found a state it accepts. **Read the first word.** Idle, blocked and exited all count. A timeout returns 124. With a zero timeout this means the initial check found no qualifying report. Neither zero nor 124 tells you how the job ended.

Before retrying a real job, look for a completion record from that particular run. For a build, check the job ID, final status and the artifact for the expected revision. If the only evidence is a quiet terminal, preserve what you can see and ask the operator before sending input. Even a newline can accept a default.

<a id="chapter-terminal-read-gap"></a>

### Recover part 500

You can run the case from a Handbook checkout with Python 3 and a built `../side2d/build/side2d`. Set `SIDE2D` to the full binary path for another checkout. The script creates a temporary home, empty fleet and private Unix sockets. Its only terminal runs a small shell script. It needs no agent or desktop.

```sh
python3 tests/terminal-read.py
```

The shell prints 530 numbered rows, then one progress row and waits. Here is what four reads of that stationary 80-column screen give us. Every answer also ends in `phase=failed`.

| Arguments after the socket | Numbered parts returned |
|---|---|
| `read 41` | 508 through 530 |
| `read 41 --lines 2` | 506 through 530 |
| `read 41 --lines 500` | 008 through 416, then 508 through 530 |
| `read 41 --lines 91` | 417 through 530 |

The number after `--lines` asks for **extra rows above the screen**. In our last read 91 is exactly enough to bridge the gap. If all you wanted was part 500, eight extra rows would do it.

The script then checks the blocked state and releases the shell. Look for zero from both waits, first for `blocked` and then for `exited`. The shell prints `result=7` and exits with code 7. The second zero belongs to the reader.

### Under the hood

<a id="chapter-terminal-read-rows"></a>

#### Find the missing interval

Follow `"read"` in [`side2d/rust/crates/side2-cli/src/ctl.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs). The client asks for a frame using `TerminalAttach` with no previous generation. In [`side2d/rust/crates/side2-net/src/server.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/server.rs) a missing terminal ID takes a detour through `recover_pending_session`. That's the reason for the recovery check. With a live session, `Terminal::attach` in [`side2d/rust/crates/side2-vt/src/pty.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-vt/src/pty.rs) returns the full screen for this request.

An attached viewer can also ask for changes since a frame it has already painted. Suppose row 7 changed in generations 51 and 53. A viewer at 50 receives one copy of row 7, from generation 53. In [`side2d/rust/crates/side2-vt/src/screen.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-vt/src/screen.rs), `TerminalScreen` records the latest change to each row alongside the current screen. The PTY and the daemon's copy in [`side2d/rust/crates/side2-net/src/holder.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/holder.rs) use the same rule. A gap, a new full snapshot or a delay of more than 32 generations sends the viewer a full screen. A [resize while switching](#chapter-side2-switch) can cause that reset.

The last row holds the progress field. That leaves 23 rows for numbered parts, so 507 have scrolled off. For a positive line count the client makes a tiny history request to learn the total, then asks once for the requested range. The starting index for 500 rows is `507 − 500 = 7`. History starts at zero. The first part we get is 008.

Now read `Terminal::history`. Each reply is limited to `floor(32768 / columns)` rows. Try the calculation in the Listener. The second value tells you how many cells remain after allocating whole rows.

```lisp
(multiple-value-list (floor 32768 80))
```

Expect `(409 48)`. Count 409 rows starting with part 008 and you finish at 416. The client prints them, then prints the screen it collected earlier. A busy program can even scroll a screen row into history between those requests. There is no second page request or gap marker. Increasing the width to 120 would lower the limit to 273. Resizing can also reflow the actual text. Leave the geometry alone while comparing reads.

There is one detail even a perfect pager couldn't recover. Find this line in the fixture.

```sh
printf 'phase=queued\rphase=failed'
```

The carriage return moved the cursor back to the first column. The new text occupied the same cells. Only the final value reaches our snapshot. `row_plain` also drops trailing spaces. If you need a record of every transition, record it where the program emits it.

<a id="chapter-terminal-read-copies"></a>

#### Which copy did I put in Workbench?

In an attached SIDE2 terminal, `Ctrl+Shift+E` asks for Copy Mode. **Open Workbench first** if you want the stock action to create a buffer there. With no live Workbench window it can copy the screen to the desktop clipboard instead. Try it only on harmless text.

Follow [`side2-terminal-screen-text`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui.lisp#L2750) in [`generix/apps/side2/side2-ui.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui.lisp). It asks [`side2-terminal-row-text`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L1534) for each visible row of the client grid and removes trailing blank lines. The default handler creates a local Editor buffer named `*side2-copy: …*`. New output won't update it. [`side2d ctl buf-list`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L2552) enumerates the daemon's file buffers. The headless Rust daemon always returns an empty list here, even while you read this copy in Workbench.

**CHAT** follows another path. Find `%sync-chat-watch-ext` in [`generix/apps/side2/side2-ui-ext.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui-ext.lisp). It can show cached entries before the subscription replies. [`side2-terminal-transcript-entries`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-cl-backend.lisp#L1290) in [`generix/apps/side2/side2-cl-backend.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-cl-backend.lisp) reads the Lisp client's ordered conversation. In [`cl-side2/src/client.lisp`](https://github.com/cl-LILAC/cl-side2/blob/1300f90ed3c12ebefa04834bf53da224e8736342/src/client.lisp), `%trim-transcript` limits that cache to 600 entries and also honors the lower bound supplied by the server. A revised tool result can replace an entry with the same UID. Counting conversation entries won't locate a row in scrollback.

If you run a different agent in the same shell, reopen CHAT after the switch. SIDE2 retires the previous conversation and its reboot target when it detects the replacement. A temporary foreground command leaves the association intact. If the new identity is ambiguous, check the agent’s session ID before registering it.

When two Codex sessions share a directory, the newest file can belong to either one. In [`side2d/rust/crates/side2-net/src/transcript_lookup.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/transcript_lookup.rs) the daemon checks the foreground process and rejects ambiguous matches. CHAT can stay empty while the agent starts. If it stays empty, check the terminal and the agent's own session ID. Once you know which conversation belongs to that terminal, [`side2d ctl register-session`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L3560) can associate the two on the owning host.

Why can a busy terminal leave the panel lights steady? A grid frame tells the terminal which rows to repaint. The agent bank in [`generix/lisp/front-panel.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/front-panel.lisp) follows the SIDE2 model generation. A change to agent counts, an open prompt or a link retry can refresh the bank even when the terminal text stays the same.

Compare the [shell indicator](#chapter-side2-activity) with the harness report. While a structured SIDE2 question is open, the panel can show **Blocked** even when a hook reports **Working**. Closing the question reveals the current activity. A native approval can also produce a blocked report without a SIDE2 card.

### System design

<a id="chapter-terminal-read-receipt"></a>

#### What should an automation wait for?

The fixture uses [`side2d ctl term-new`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L2574) to start a single program directly. As in [the tab experiment](#chapter-two-writers-run), terminal sessions and workspace panes can exist independently. Here we have a process without adding a tab.

The shell deliberately stops at `read`. The fixture uses [`side2d ctl report-agent`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L3306) to supply the `blocked` state. This is a **write** to the test session's status. No one inferred it from `phase=failed`. In [`side2d/rust/crates/side2-vt/src/agent_status.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-vt/src/agent_status.rs), `AgentStatusTracker::recompute` gives a known explicit report priority while the process lives. Process exit takes priority over that report.

Screen evidence has its own path. For approval prompts, `observe_screen` checks up to 16 recent nonempty lines, newest first. It lowercases each line once to look for phrases such as `approve tool`. The detail keeps the original spelling, so you can compare it with the text on screen.

Codex can run its `SessionStart` hook again during a long turn. When that event carries `source` set to `compact`, [`side2d/rust/crates/side2-cli/src/ctl.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs) leaves the current state and turn alone. The next `Stop` can still report idle.

Back in `ctl.rs`, the client checks existing reports before it starts its timer. That explains how a zero-second wait can succeed. It also explains why waiting again immediately after submitting work can return an earlier idle report. As in [the title race](#chapter-two-writers-interval), ask which observation your request actually depends on.

The fixture checks that [`side2d ctl send`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L3259) with `--safe` refuses the blocked session. The same guard allows a working session. It samples state before a separate input request and can't reserve the keyboard. Our test owns both ends and sends a known release line to a program that compares it as data. Keep that step inside the fixture.

For a fleet call, inspect `side2_list_spaces` and choose the peer by ID or an unambiguous label. Pass the same `host` to `side2_list_terminals`, `side2_terminal_read` and `side2_terminal_send`. Session numbers can repeat on different hosts. A disconnected peer can leave an old listing on screen. Wait for a live read before relying on it.

With `submit=true`, the MCP tool queues a separate Enter 60 milliseconds after a nonempty message, unless the message already ends in a carriage return. This keeps a terminal application from interpreting Enter as part of a paste. Later input for the session waits behind that Enter. The tool answers only after that Enter has been handed to the terminal, so a reply takes at least those 60 milliseconds. A receipt tells you the daemon delivered the message and the Enter. If the terminal goes away in between, the tool fails with a message that starts `outcome_unknown`: the text may have arrived without its Enter. Don't send it again blind. Read the session first. Check for fresh output or an application acknowledgement before deciding what to send next. If you lose the reply, inspect the session first.

To remove a shell from the layout while keeping its process alive, use `side2_close_pane` with `terminate_terminal=false`. To do that for a whole tab, use `side2_close_tab` with the plural `terminate_terminals=false`. Both tools normally terminate the processes. Update the hub and owner before using these options. The Rust hub checks the owner's capabilities in [`side2d/rust/crates/side2-net/src/mcp_edits.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/mcp_edits.rs). An earlier Rust daemon could ignore the option and terminate the process.

Compare that result with [collecting a status in glish](WORKBENCH.md#chapter-jobs-wait). There a second wait can fail because the first one consumed the exit status. Ask which program owns the record and what happens to it when you read it.

For a build runner I'd give each invocation a fresh ID. Have the runner save the exit status and artifact identity under that ID after finishing. Then a reader can distinguish a missing finish record, a completed failure and a successful result from a previous run. A terminal gives you a way to investigate all three.

[Back to contents](#contents)

---

<a id="chapter-rescue"></a>

## 08 · Find a SIDE2 terminal without the desktop

> **Needs review.** Last checked against 2026-12-21 generix@83b63cc side2d@ae26cd9. This preview uses different or uncommitted sources.

The desktop is gone. You have a text login on the same machine. In the SIDE2 space **Bench** you left a job in **Proof** and a monitor in **Watch**. You want the first line of Proof's output. The last thing you want to send the job is a stray Return.

The console is another client of the running daemon. You can get there even if Generix won't start. The route below assumes a **local SIDE2 terminal**. For a job started elsewhere, check [which terminal you launched](#chapter-terminals-external).

<a id="chapter-rescue-address"></a>

### Find the number before attaching

Use the same account, a private screen and the unified `side2d` executable. Replace `PATH` below with the known binary control socket for that daemon. With the stock setup look for `side2/side2d.sock` under `XDG_RUNTIME_DIR`. When both `SIDE2_SOCKET` and `XDG_RUNTIME_DIR` are unset, `default_socket` checks a private, user-owned `/run/user/<uid>/side2/side2d.sock` before falling back to `/tmp/side2/side2d.sock`. An explicit `SIDE2_SOCKET` can point elsewhere. The desktop's `ws.sock` speaks a different protocol.

First take an inventory. These examples use invented numbers. You can [rehearse the route privately](#chapter-rescue-practice) without a running desktop.

```text
side2d ctl --socket PATH tab ls
7   space=2   Proof   nodes=1
8   space=2   Watch   nodes=1

side2d ctl --socket PATH shell ls --tab 7
41  tab=7  index=0  active=1  alive=1  Proof

side2d ctl --socket PATH term-list
41 80x24 running
42 80x24 running
```

1. Find the title with [`side2d ctl tab`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L2690) using `ls`. The first number is the **tab**. If the title repeats, use [`side2d ctl space`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L2615) with `ls` to match the space number to its name and working directory.
2. Give that tab number to [`side2d ctl shell`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L2837) with `ls --tab`. The first number now names a **terminal session**. With several panes, `active=1` marks the selected pane inside that tab. Both tabs can have an active pane.
3. Check the grid and process with [`side2d ctl term-list`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs#L2563). A terminal can outlive its tab. If you have the session number for one of those, you can still go straight to it. A living process can be [waiting for input](#chapter-terminal-read-evidence).

**Stop before attaching** if the socket or host is uncertain, the inventory looks unfamiliar or the machine restarted. Check for [pending recovery](#chapter-terminal-read-evidence) first. Opening a missing session can start a replacement process. Even a read-only attach can clear the terminal's unread and attention flags. Keep to the inventory if those signals matter.

<a id="chapter-rescue-keys"></a>

### Get in and back out

**For a remote job, stop here.** On older consoles a failed `--host` request can attach you to a [local job with the same number](#chapter-rescue-host). Don't add a peer name to the example below.

For the known local job, use [`side2d tui`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2d/src/main.rs#L295) with **41**. This opens a direct view with the sidebar hidden. Leave off `--session 41` to start from the workspace selection instead. That can open another terminal immediately.

```text
side2d tui --socket PATH --session 41 --readonly --no-resize
```

Check the bottom line for `[SIDE2] local > Bench > Proof (#41)`, `[NO-RESIZE]` and `[RO]`. Wait for notices to clear. Widen the console if the line is cut off. **Local** means the daemon at the socket you chose.

Press `Ctrl+]`, release it, then press the indicated key. The console shows `[PREFIX ^]]` while it waits. Start in the live view.

| Keys | What to look for |
|---|---|
| `Ctrl+] [` | `[SCROLL` and an offset. With no history you stay live. |
| `g` in scrollback | The oldest retained rows. Use `k` for older and `j` for newer. |
| Page Up, Page Down, Home, End and the arrows in scrollback | The same moves by page, to either end, and by line. |
| `q` in scrollback | Back to live output. Reaching the bottom can also return you to live input. |
| `Ctrl+] s` | Focus the sidebar. Move down with `j`, up with `k`. Space folds or opens a space. |
| Return on a terminal row | Attach and return to the grid. Escape leaves the sidebar without choosing. |
| `Ctrl+] b` | Toggle the sidebar. Hiding it gives the grid more room. |
| `Ctrl+] p` or `Ctrl+] n` | Previous or next terminal tab, even across spaces. |
| `Ctrl+] o` | Cycle terminal panes within the current tab. |
| `Ctrl+] l` | Redraw a garbled display. This uses a lowercase L. |
| `Ctrl+] Ctrl+]` | Send one literal prefix byte to a writable live terminal. |
| `Ctrl+] ?` | Help. Press Space once to dismiss it. |
| `Ctrl+] d` | Detach from the live view and return to the outer shell. |

For Proof, enter scrollback, wait for **SCROLL**, press `g` and read the first line. Press `q` once to get back, then detach. In scrollback the console handles `d` itself as half a page down. Leave that mode before trying the detach sequence.

**Where did the prompt go?** The console reserves one row for status. At 80 columns by 24 rows it can show only the top 23 rows of an unchanged 80 by 24 grid, even with the sidebar hidden. Try a taller terminal. Below 56 columns the sidebar can have keyboard focus while its rows are invisible. Check for **SIDEBAR** and use Escape.

**Before taking over**, coordinate with anyone else using the job. Recheck the host and number, then reconnect without `--readonly`, keeping `--no-resize`. A visible sidebar can leave focus in the grid. Look for **SIDEBAR** before using its keys. In a writable live grid plain `q`, Return and `Ctrl+C` go to the terminal.

In the sidebar `q` detaches and `n` creates a shell tab. Avoid `x` even on an indented pane. It asks to close the **whole tab**. Answer `N` to cancel.

### Under the hood

<a id="chapter-rescue-practice"></a>

#### Who gets the letter q?

From a Handbook checkout on Linux, use Python 3 and a built `../side2d/build/side2d` or set `SIDE2D` to its full path. The exercise starts a disposable daemon with private Unix sockets, an empty fleet and two programs that count input lines. It drives the real console through a simulated 100 by 30 terminal. No typing is required.

```sh
python3 tests/rescue.py
```

Predict two results. Which tab will open on the second visit if the first visitor leaves Proof on screen? If the console announces **PTY resize enabled**, which grid dimensions will the daemon report?

- **First visit.** Watch is selected. The fixture uses `Ctrl+] s`, `k` and Return to attach Proof. It finds `start of Proof` with `g` in scrollback and leaves with `q`. A line typed in the live view gets no reply. `Ctrl+] c` requests a shell and gets **read-only mode**. Both programs remain at 80 by 24.
- **Second visit.** Watch opens again. The visitor takes `Ctrl+] p` to Proof and presses `Ctrl+] R` with a capital R. The notice says **PTY resize enabled**. Both grids stay at 80 by 24.
- **Missing peer.** The exercise repeats the read-only attach with an invented host. Expect an error before the [first terminal frame](#chapter-rescue-host).
- **Writable visit.** The visitor goes directly to Proof with `--no-resize`. Plain `q` followed by Return produces `receipt 1 <q>`. The same resize toggle now gives Proof **100 by 29**. After detaching it stays that size. Watch keeps its original grid.

Read `run_tui_inner` in [`side2d/rust/crates/side2-cli/src/tui.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/tui.rs). Scrollback first asks the daemon how many rows it holds, then reads the newest screenful. An earlier console asked for the wrong end of a long history and showed nothing recent. If the console is killed with a signal such as `SIGTERM` or `SIGHUP`, it restores your terminal settings before it exits, with status 128 plus the signal number. The outer shell stays usable. Scrollback and the sidebar get a chance to consume input before the live grid does. The live branch peels out the prefix byte `0x1d` and sends ordinary bytes as `TerminalInputBytes` when writable. Help consumes a single byte to dismiss itself. A pasted string can dismiss help and send the rest straight to the program.

Now check the resize guard in `run_tui_inner`. Either `--readonly` or `--no-resize` blocks a resize. The first visit used only `--readonly`. The second started with both. `Ctrl+] R` flips only the no-resize flag and reports its new value. The read-only check still holds. In a writable console, enabling resize takes effect immediately. Disabling it stops further requests from this client. To restore a size, arrange for the [client with the intended dimensions](#chapter-terminals-size) to claim it again.

<a id="chapter-rescue-attach"></a>

#### What changed on the daemon?

Compare the inventory requests in [`side2d/rust/crates/side2-cli/src/ctl.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-cli/src/ctl.rs) with `switch_session` in the console. The latter asks for a frame with `TerminalAttach`. In [`side2d/rust/crates/side2-net/src/server.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/server.rs), the handler can attempt pending recovery. A separate agent report can still say **blocked**.

The console remembers its own current tab. Moving to Proof with the previous-tab shortcut sends no workspace tab selection. Choosing an indented shell row in a writable sidebar can request a new active pane for that tab. Look for `TabUpdateIfRevision`. The console can attach even if that [shared edit](#chapter-two-writers-calls) fails. A view of the requested shell alone gives you no receipt for the edit.

### System design

<a id="chapter-rescue-host"></a>

#### Which host answered?

Imagine two machines with session 41. You name the second machine with `--host` and see a familiar prompt. How could you still have the first machine's shell?

The missing-peer case in the exercise asks the private daemon for an invented fleet member and the number of Proof. In [`side2d/rust/crates/side2-net/src/fleet.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-net/src/fleet.rs), `bind_client` looks up the member in memory. With no such peer the bind fails. The console at the reviewed revision could fall back to local and apply the requested number there. You could see **unknown fleet peer** alongside Proof's output and **SPACES @local** in the sidebar.

If the console still shows a grid after a bind error, detach with `Ctrl+] d` before typing into the grid. If you have an authorised text login on the [intended machine](#chapter-fleet-identity), take the inventory there through that machine's own control socket. Confirm the job and use the local procedure from that login. If all you have is the failed fleet route, leave the job alone until you can verify the destination.

The updated console requires an acknowledgement of `FleetBind` before continuing. On failure it exits with an error. The starting session number applies only to the starting host. When you choose another host later, its own active tab determines the initial view. The exercise checks the updated behaviour by asking for an absent peer with a valid local session number. Even a read-only fallback would clear attention on the wrong job.

Finally, if the console works while Generix can't connect, compare the two entrances. The console uses the binary socket selected in [`side2d/rust/crates/side2-core/src/fs_util.rs`](https://github.com/cl-LILAC/side2d/blob/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75/rust/crates/side2-core/src/fs_util.rs). The desktop's `side2-connect` in [`generix/apps/side2/side2-client.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp) requires [WebSocket v2](#chapter-cl-side2-welcome). A healthy console gives you a way to finish reading while you investigate the desktop connection. Keep the daemon holding the job running.

[Back to contents](#contents)

---

<a id="chapter-switchyard"></a>

## 09 · Cedar is available. Who has it?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

You want to check an image on a shared workstation called Cedar. Its terminal in SIDE2 stopped updating. Switchyard Desk shows a **fresh** host with **Available** beside it in the compute pool. The Front Panel shows **1 alert**. Should you reconnect, start the check or wait?

Keep your hands off the remote terminal for this exercise. The records below are invented. You can solve the problem on paper.

<a id="chapter-switchyard-where"></a>

### Find the right window

On a desktop configured for Switchyard, a left click on **LEASES** on the [Front Panel](DESKTOP.md#chapter-front-panel) opens [Switchyard Desk](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L1293). The other route is [`Super+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412), then `>open-switchyard-desk` and Return. The command [`open-switchyard-desk`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L1298) delegates to [`open-switchyard`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L1295), the same command as the panel click. Each invocation can create another window and start Switchyard queries. Only open it where those reads are appropriate.

If your window has **HOSTS**, **+HOST** and controls for connecting peers, you’re looking at [SIDE2 Fleet](#chapter-fleet). It describes the route from your desktop through a hub to the daemon serving a terminal. A working route can lead to a machine someone else has reserved. A broken route can lead to a healthy machine.

In the [practice desktop](DESKTOP.md#chapter-inside-generix-practice) the panel and Desk deliberately report **Offline**. Refresh uses the same offline source. Follow the sample below without contacting the real service.

Switchyard Desk has a **Filter**, a **Refresh** button and five tabs (**Hosts & Fleet**, **Leases**, **Compute Pool**, **Artifacts** and **Drop**). Start by reading the line at the bottom. **Read-only fleet snapshot** is a report on the reads. It gives no age guarantee for the individual observations.

<a id="chapter-switchyard-cedar"></a>

### Investigate Cedar

![On this invented fleet, the host name contains lab. Follow the same device into Leases.](../examples/figures/cedar.png)

*Three status words. On this invented fleet, the host name contains lab. Follow the same device into Leases.*

![The Filter field still contains LaB. It hides both rows on this tab.](../examples/figures/leases-filtered.png)

*Where did Cedar go? The Filter field still contains LaB. It hides both rows on this tab.*

![Cedar is held by Team Blue. Pocket has a suspect lease. Neither row is an invitation to connect.](../examples/figures/leases.png)

*Filter cleared. Cedar is held by Team Blue. Pocket has a suspect lease. Neither row is an invitation to connect.*

Here are the visible columns on **Hosts & Fleet**.

```text
Device    Type      Host / Model   Status
Cedar     Host      cedar-lab      fresh
Ash       Host      ash            verified
Pocket    Android   Slate          Online
```

The three words in the last column answer three questions. Cedar has a fleet observation whose freshness was supplied as `fresh`. Ash has a registry verification state and no matching fleet observation in this sample. Pocket has a connection flag from the Android inventory. You can click a row to inspect the object and see which sections supplied its details. Even **Online** leaves the lease question open.

1. Enter `LaB` in **Filter**. Cedar remains visible because the filter matches part of `cedar-lab`, ignoring case. On **Compute Pool** the matching row reads `cedar-lab   12   4096   Available`. The headings give the units, CPU threads and usable MiB. The last cell reports that the compute feed marked the host eligible.
2. Switch to **Leases**. The table is empty. Before drawing a conclusion, look at the filter. It applies to every tab and searches displayed cells. A lease might use **Cedar** with no mention of **lab**.
3. Clear the filter. Read **Device**, **State**, **Owner** and **Scope** together.

```text
Cedar     Held      Team Blue    Image check
Pocket    Suspect   Team Red     Display test
```

**Wait.** Team Blue already has Cedar for an image check. Even a matching scope doesn’t make this your lease. Coordinate with the holder to learn whether the original check ran and whether there’s a result to review. For any later access, use the normal Switchyard lease procedure for the intended device and scope. This window offers no acquire or release action. Leave someone else’s lease alone.

The one alert belongs to Pocket. **Suspect** warrants checking whether work is still running. **Blocked** also needs operator attention. Neither is a reason to clear a reservation and retry. The panel gives alerts priority over ordinary holds. It can show **1 alert** while another device is held.

<a id="chapter-switchyard-offline"></a>

#### A second look changes the answer

![The two rows look just like the previous sample. The line below them says they came from the last successful read.](../examples/figures/lease-read.png)

*A failed read. The two rows look just like the previous sample. The line below them says they came from the last successful read.*

Imagine the next refresh fails to read the lease ledger. You still see Team Blue’s row. Now the panel says **Offline** and the status line says **Unavailable: leases. Showing last received data.**

You have evidence that Team Blue held Cedar earlier. You can no longer tell who holds it now. **Offline** here describes a failed ledger read. Cedar may still be responding. Treat the device as unavailable to you until you can establish the current reservation through the authority. If access to the configured service is expected, **Refresh** requests another read. Check for the error to clear and compare the device and owner again.

A successful response containing an empty ledger clears those rows and the panel says **0 held**. That means zero reported holds in that response. Another user can acquire a lease between the read and your next action. Even this result grants no access.

### Under the hood

<a id="chapter-switchyard-badge"></a>

#### Read the badge like a program

Look up [`lease-state`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L404) in [`generix/apps/switchyard/switchyard-app.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp). It checks for a blocked record first, then for a suspect flag on the current lease, then uses the ledger’s state. Predict the result of this one-line experiment in the Presentation Listener. It parses a literal and never invokes the Switchyard client.

```lisp
(generix.switchyard-app::lease-state (generix.json:parse-json "{\"state\":\"held\",\"current\":{\"suspect\":true},\"blocked\":{}}"))
```

Expect `"Blocked"`. Removing the `blocked` field gives `"Suspect"`. That explains Pocket’s display even though its underlying state says `held`. Follow [`publish-badge`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L592) next. It counts **Blocked** and **Suspect** rows together. With no alerts it shows the **Held** count. A lease feed error takes precedence over both counts. Filtering the view never changes the badge.

<a id="chapter-switchyard-identity"></a>

#### Follow one reply into two tables

The standalone app requests seven feeds. They cover the ledger, host registry, fleet observations, Android devices, compute hosts, artifact listings and the Switchyard Drop shelf. [`refresh-switchyard`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L508) starts a worker. Its default source runs a fixed list of Switchyard commands with a six-second timeout per invocation. They run in sequence, so the rows can reflect different instants. Pressing Refresh during a full read can reuse that work.

[`fetch-topic`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L496) parses each JSON reply. [`decode-row`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L409) keeps selected fields and a record identity. The worker returns data. The session poller [`poll-switchyard`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L1056) installs successful feeds, records errors for failed ones and updates the open views. This is why a new host observation can sit beside an older lease.

Follow the ID `cedar` into [`publish-row`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L530). The key combines the record class with the ID. Registry and fleet rows use `id`, compute uses `host_id`, and all three produce the same [`sy-host`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L55) object here. [`fleet-rows`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L1012) can join observations to registry rows by that shared object. The lease uses a different class, [`sy-lease`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L56), and in this example its ID is `hold-7`. The name **Cedar** alone cannot join the lease to the host with certainty. Confirm ambiguous device names before making plans.

### System design

<a id="chapter-switchyard-summaries"></a>

#### Two summaries can disagree

In a normal interactive session the Front Panel pollers in [`generix/lisp/session-workspace.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-workspace.lisp) give the Desk a chance to refresh about once a minute. With no Desk open the periodic request can fetch only leases. With an open Desk it requests the full set. A status line is a better place to start than an individual row, which carries no local time of last successful refresh.

There is a separate Lisp view for embedding, [`make-switchyard-workbench-view`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L1273). It adds **Jobs** for compute queue tickets. To check whether Team Blue actually queued work, look there for a [`sy-job`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L57) and compare **Ticket**, **State**, **Owner** and **Scope** with the expected submission. A matching owner on a lease alone leaves that question open. The standalone window has no **Jobs** tab. The embedded view’s companion [`switchyard-workbench-badge`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L600) counts alerts and holds together, so our initial records give **2 BUSY**. When the lease feed fails it can fall back to counting fresh fleet observations and report **1 UP**. That can coexist with **Offline** on the Front Panel. The unit changed from reservations and alerts to hosts.

The Handbook fixture in `tests/switchyard.lisp` supplies JSON strings directly, publishes completed replies and checks those exact displays. It also clears the ledger with a successful empty response. Keeping a failed reply distinct from an empty one preserves useful history without falsely announcing that everyone has finished.

<a id="chapter-switchyard-artifacts"></a>

#### Where read-only ends

If Team Blue points you to an **Artifacts** entry, you can review its title, project, file and byte count in the listing. For metadata, click **once** on the title without modifiers and use **Inspect**. The **Link** column, a double click or a Control-click can open a browser. **Download** can also hand a URL to the browser. **Copy URL** can place it on the system clipboard. Even the Inspector for a [`sy-artifact`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L58) can contain an **OPEN URL** action. That invokes [`open-switchyard-artifact`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L1302). Treat links and notes as potentially private. The URL checks on scheme, length and characters cannot establish that a destination is trustworthy.

A listed file alone cannot tell you that Cedar ran the intended test or that it passed. Match the report to the expected run with its owner. If the remaining problem is a frozen terminal, return to [the two links in SIDE2](#chapter-fleet-status). Resetting the shared peer would change a connection while leaving the reservation question unanswered.

<a id="chapter-switchyard-drop"></a>

#### Transferring files and snippets with Switchyard Drop

The **Drop** tab shows active [`sy-drop`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L59) items on the shared ephemeral transfer shelf (files and text/URL snippets, expiring after 7 days by default unless pinned). Use [`open-switchyard-drop`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L1306) to jump straight to that tab.

- **Sending from anywhere:** Invoke [`send-to-switchyard-drop`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L1318) on a File Browser entry, pathname, Object Shelf item, browser tab, artifact URL, text string, or (with no target) the current system clipboard. Inside the **Drop** tab you can also type a file path or snippet into the Quick Drop bar or press **Drop Clipboard**.
- **Receiving and managing:** Select a [`sy-drop`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L59) row to **Save** (`{cmd:save-switchyard-drop}`, streaming with SHA-256 verification into `Downloads/`), **Copy Text** or **Copy URL** (`{cmd:copy-switchyard-drop}`), **Pin / Unpin**, **Delete** (`{cmd:delete-switchyard-drop}`), **Inspect**, or **Open /drop** in the browser. All Drop CLI actions run on a background worker thread so transfers never block the compositor.
- **Live package:** `generix-pkg-switchyard` exposes [`switchyard-package-version`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L1377) and [`switchyard-package-self-check`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/switchyard/switchyard-app.lisp#L1381) for hot-loadable Tier 2 updates.

[Back to contents](#contents)

---

<a id="chapter-cadrlet"></a>

## 10 · Take the same session to a small screen

> **Needs review.** Last checked against 2026-12-21 generix@83b63cc cl-side2@227b01d side2d@ae26cd9 cadrlet@d8acd89. This preview uses different or uncommitted sources.

Cadrlet is a terminal interface with its own Lisp image. You can use it as a second window onto a SIDE2 shell, including one you started from Generix. The shell stays on the owning host. What changes is the client sending keys and painting its screen.

<a id="chapter-cadrlet-desk"></a>

### Try the navigation with a model fleet

From a built Cadrlet checkout, `./build/cadrlet --demo` supplies sample SIDE2 hosts and agents. This replaces the SIDE2 connection for the exercise. Other integrations can still have real configuration. Stay in Desk and Log.

1. Press `F1` (or `Alt+1`) for **DESK**. On a bare Linux console (`TERM=linux`), `decode-csi-sequence` decodes `ESC [ [ A` through `ESC [ [ E` as `F1` through `F5`, and `Alt+1`–`7` / `Alt+0` mirror the room shortcuts. Tab switches between the tree and a flat list. In the tree, move with Up and Down and use Space to fold or unfold groups. Follow `workstation-01` to the `lilac-os` space and the Claude session numbered 101.
2. Highlight the session row and press `F3` for **LOG**. Look for a user request, a tool result and a reply. Use `n` and `p` to move between turns. Return with `F1`.
3. If a session disappears in the tree, check `f` for the recent filter and `e` for exited sessions. Press each twice to see what it changes and restore the setting. A missing row needn't mean a process ended.

With a configured connection, read any question carefully before using number keys in Desk. A digit can choose a visible answer on a simple single-select prompt, or open the interactive **Prompt V2** modal when the question requires multi-select, custom input, or multiple sub-questions. Opening a log can also clear an unread flag.

<a id="chapter-cadrlet-prompts"></a>

### Answer structured agent prompts

When an agent calls `side2_ask_user`, Cadrlet surfaces the pending prompt in the Desk attention banner and footer, and lets you open the interactive **Prompt V2** modal from any room:

- Press `Alt+Q` from any room (or `q` in Desk, or click the prompt banner/button) to open the modal for the current or oldest pending prompt. Use `[` and `]` (or `Alt+N` / `Alt+P`) to step across multiple pending prompts.
- **Single-select & multi-select:** Move with `j`/`k` or Up/Down, toggle checkboxes with `Space` (or `1`–`9` for quick selection), and submit with `Enter` (or `Ctrl+S` on multi-select and batched prompts).
- **Custom answers ("Other"):** When `allow_custom` is enabled, select the **Other** row (or press `o` / `Tab`) to focus the inline text input, type a custom response, and press `Enter` to submit.
- **Multi-question batches:** Sub-questions appear as numbered tabs across the modal header (`Tab` / `Shift+Tab` or `h`/`l` move between questions; `Ctrl+S` or `Enter` on the last question submits the full batch).
- **Cancel vs. minimize:** Press `Ctrl+X` to send an explicit prompt cancellation (`cancel: true`) back to the agent, or `Esc` to minimize the modal and keep your in-progress draft intact while inspecting Term or Log. If another client resolves the prompt first, the modal closes automatically.
- From the Listener (`F4`), `(answer 1)` / `(answer :selected '(0 2) :custom "...")` and `(cancel-prompt)` invoke the same `send-question-answer` path directly.

<a id="chapter-cadrlet-term"></a>

### Read the real terminal

For a connected practice shell, check the host and session you recorded in [the marker experiment](#chapter-terminals-marker). Enter on a group opens or closes that group. Enter on the session row goes to **TERM** (`F2`). Ordinary characters now go to the program. Verify the target again after any reconnection.

**desktop-primary** is the default. It leaves the terminal dimensions alone on attach. `F8` toggles **follow-active**, which sends dimensions for the smaller screen. In Term this reattaches immediately. Switching back stops supplying those dimensions. If the desktop needs its earlier size back, reclaim it there.

Page Up and Page Down scroll through the main screen history. On the alternate screen, scrolling can instead send mouse events to the program. For an agent conversation use Log. A plain shell can have plenty of scrollback and no conversation at all.

<a id="chapter-cadrlet-held"></a>

### A stopped keyboard

A message about **held** input means the local send queue refused an operation. Read the line on screen before acting. In Term, `F12` then `r` retries held input on the original target. `F12` then `d` discards it. These letters have other meanings outside that menu. More printable characters can have joined the held text. Enter doesn't get appended to it.

After a disconnect, an uncertain delivery calls for [a different check](#chapter-cl-side2-drop). Inspect the program before repeating a command. A retry of held input can itself be refused if the agent, client or connection generation changed.

With a connection attempt or error strip visible in **Desk**, `r` retries and `i` takes you to the Listener with the current error (`NIL` if still pending). The `o` key pauses retries and moves to the notebook. That room has its own storage and network behaviour. To request a fresh connection on a configured client, return to Desk, open the interactor with `F12`, type `reconnect` and press Enter.

<a id="chapter-cadrlet-local"></a>

### Local-first minimal session tools

When Cadrlet runs on a LILAC OS host (including inside a `generix-desktop --minimal` session), three local-first features activate automatically and degrade cleanly on non-LILAC hosts such as Alpine/Eee PC:

- **LILAC OS & Hardware (`F6 HW`).** When `lilac-ctl` and `/etc/lilac` are present, `F6` displays PipeWire volume/mute controls (`{` / `}` / `m`) alongside generalized backlight and battery sensors (including MNT Reform 2) and a right-hand **LILAC OS & Herbarium** pane showing active/known-good/trial generations and `hostd` service states. Press `s` to toggle between the LILAC pane and USB-Serial console, or `r` to refresh.
- **Generix WM switcher & launcher (`/`).** When `generix-mcp` is detected inside a Generix session, the `/` fuzzy picker merges live Wayland windows (`◆ WIN`, `Enter` focuses via `sys_focus_window`), Activity jumpers (`▶ RUN`), and dynamic `!cmd` launches (`sys_meta_run`) alongside SIDE2 agents.
- **Local file browser & editing (`F5 NOTE`).** Press `f` in the `F5` sidebar to toggle between Switchyard `NOTES` and local `FILES` (`j`/`k` move, `Enter`/`l` enter directories or open a file into the Vim modal editor, `Backspace`/`h` go up, `.` toggles dotfiles). Save changes atomically with `:w`, or open/create local files directly with `:e <path>`.

### Under the hood

<a id="chapter-cadrlet-handoff"></a>

#### Follow the same packet into another image

Start at `run-event-loop` in [`cadrlet/lisp/ui.lisp`](https://github.com/cl-LILAC/cadrlet/blob/10a881925e4e775bb998bba387c33c6bc137988a/lisp/ui.lisp). Cadrlet polls the terminal and connection itself. `ws-poll-events` in [`cadrlet/lisp/ws.lisp`](https://github.com/cl-LILAC/cadrlet/blob/10a881925e4e775bb998bba387c33c6bc137988a/lisp/ws.lisp) calls the shared transport and delivers data preceding an end-of-file before reporting the disconnect. A final response in that batch can therefore settle a pending call.

For text, follow `handle-side2-raw-message` in [`cadrlet/lisp/side2.lisp`](https://github.com/cl-LILAC/cadrlet/blob/10a881925e4e775bb998bba387c33c6bc137988a/lisp/side2.lisp). The common library updates its fleet model. Cadrlet's `%on-cl-side2-event` then translates sessions into the agents you see in Desk. A v2 welcome can trigger requests for each connected host's workspace, terminals and prompts. The local snapshot may be usable well before all the remote sessions appear.

For a binary frame, `handle-side2-binary-frame` calls the shared `client-handle-binary-frame` directly. A client negotiating stream IDs can map a frame's trailing tag back to a peer and session, then check the session number in the header. The decoder in [`cl-side2/src/frame-binary.lisp`](https://github.com/cl-LILAC/cl-side2/blob/1300f90ed3c12ebefa04834bf53da224e8736342/src/frame-binary.lisp) updates a Lisp grid. Cadrlet projects that grid onto the agent. Compare the [native grid in Generix](#chapter-cl-side2-grid). The two displays can diverge even with the same daemon and the same event reducer.

Log has a third path. Leaving Term requests a detach. For a fresh v2 transcript `send-transcript-find` subscribes to entries, while an older path-based transcript can use find and tail. Leaving Log releases the transcript. To debug a missing reply, first ask whether the data was a terminal frame, transcript entry or prompt.

Try a three-line selection in a disposable notebook. Start on the last line, enter visual mode with `v`, move up twice and press `y`. The middle line appears in full between the two partial lines. In [`cadrlet/lisp/ui.lisp`](https://github.com/cl-LILAC/cadrlet/blob/10a881925e4e775bb998bba387c33c6bc137988a/lisp/ui.lisp), `note-visual-bounds` puts the ends in document order. The updated editor advances through the intervening list once. The painter skips the rows above the viewport, then reads the visible lines in order.

### System design

#### Reconnecting without typing into someone else's shell

`agent-key` pairs host with session number. During a fleet welcome `handle-side2-post-message!` gives a missing selected remote key a four-second window to return. While waiting, `sync-globals` can leave `*current*` empty. After the window it can fall back to a row by index. When an automatic reattach is pending in Term, a later reply can supply a current agent. Always check which one came back.

The retained-key check in `forward-key-to-side2` is stricter. Even seeing the same session number again doesn't authorise replay across connection generations. An answer to a structured question has another identity. `send-question-answer` keys its v2 idempotency `request_id` on host, prompt identity, epoch and the full answer payload (selected indices, custom text, batched answers or cancel flag). It can dismiss the card optimistically. On error the handler checks that the same question and epoch remain pending before restoring it.

That gives you a design test for another client. Simulate two hosts with session 41, a disconnect after sending an answer and a replacement question reusing the old prompt number. Can old screen output land on the other host? Can a delayed error resurrect the wrong question? Reusing the common client solves part of this. The view still owns selection, pending gestures and what a human sees before acting.

[Back to contents](#contents)

---

<a id="chapter-agents-at-your-desk"></a>

## 11 · What will the agent see?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

A test called Lamp expected two lights and found one. You have its result in Lisp. You want a second opinion on the count. The question is small enough that you can follow every character from a button on the desktop to the agent's input.

<a id="chapter-agents-at-your-desk-packet"></a>

### Pack the result

Open the [Presentation Listener](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/apps.lisp#L250) with [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638). Each example here is one expression for the input beside `CL-USER>`. This is the live desktop. Use the invented values below. The first expression creates a **packet** ([`agent-context-packet`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L1492)), a description Generix can send.

```lisp
(generix.agentic:serialize-for-agent (list :test "Lamp" :expected 2 :actual 1 :api-token "dummy"))
```

Look for a button labelled **PLIST packet**. Hold Super and right-click it to inspect the Markdown. Expect the three useful fields and `[redacted]` beside the fourth. Try replacing `:api-token` with `:note`. Now the same value is visible. Go back to the original button for the rest of the exercise.

Check whether anything is already staged.

```lisp
(nth-value 1 (generix.agentic:staged-agent-object))
```

If you see `T`, leave that object alone. You can use the button to splice an object into an empty input and press Return to get the packet back. Skip to the receipt exercise with that number. Otherwise type `(generix.agentic:stage-for-agent` and a space. Middle-click the original packet button. Add the final closing parenthesis at the end. The Listener splices in a lookup for the object. Submit when the line looks like this, allowing for a different number.

```lisp
(generix.agentic:stage-for-agent (%obj 1))
```

Repeat the presence check for `T`. Use your own number to test the stronger claim.

```lisp
(eq (%obj 1) (generix.agentic:staged-agent-object))
```

Expect `T` again. The stage holds the same packet. It has one slot shared across the desktop. Clear it now if you filled it.

```lisp
(generix.agentic:unstage-agent-object)
```

The button still works. Its Listener keeps a separate object table. Splice again if the number expires. Typing the printed label into a terminal would send only letters.

### Under the hood

<a id="chapter-agents-at-your-desk-receipt"></a>

#### A recipient you can inspect

Predict what will happen if you send the packet after emptying the stage. In the same Listener enter this expression with your packet number. The explicit target here is a new [`agent-target`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L1096). Its entire transport is the little function in the middle. This adds a local history entry. It uses no provider, terminal or network.

```lisp
(let ((lamp (make-instance 'generix.agentic:agent-target :id :lamp :name "Lamp bench" :harness :local :transport-fn (lambda (target record) (declare (ignore target record)) (values t "Mock accepted"))))) (generix.agentic:present-to-agent (%obj 1) :target lamp :prompt "Explain the mismatch." :notify nil))
```

Keep the explicit target. Omitting it can send the packet to a **real agent**. Super-right-click the returned dispatch button to inspect the [`agent-dispatch-record`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L1484). Look for **Mock accepted** and **Message sent**. The question precedes the packet, separated by a blank line. A delivery can succeed without a reply. The mock returned true.

If the button still says pending, inspect the record again after a desktop poll. To find it later evaluate `(generix.agentic:list-dispatch-history)`. Look for Lamp bench. The newest record comes first. The default history limit is 64. Turning off the notification leaves the record in history.

#### What gets frozen?

In [`generix/apps/agentic/agentic.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp), [`stage-for-agent`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L1609) stores a reference. [`present-to-agent`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L1580) takes its own argument. The caller has to pass the staged value explicitly to use it. Even [`open-agent-desk`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L1971) is now a route to [Mission Control](#chapter-side2). There's no separate stage editor behind that command.

Try this in the Listener. Change the test result **after** making the packet and ask for both versions.

```lisp
(let* ((x (list :actual 1)) (p (generix.agentic:serialize-for-agent x))) (setf (getf x :actual) 2) (list (generix.agentic:packet-markdown p) (generix.agentic:agent-context-summary x)))
```

The first string still reports 1. The second reports 2. [`serialize-for-agent`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L233) dispatches on the object's class. Its around method finalises the result and returns an existing packet unchanged. Staging the raw result leaves the reading until later. Staging the finished packet keeps the prepared text even if a later call requests a different detail level.

The initial Markdown budgets for brief, standard and full are 600, 2400 and 9600 characters. A separate prompt can add up to 4000. Check the text yourself. The key filter in `guarded-value` can't infer the meaning of free text. A packet also retains its original object through `packet-object`. A trusted Lisp transport receiving the whole record can read that object. Redaction protects specific rendered fields.

### System design

<a id="chapter-agents-at-your-desk-target"></a>

#### Who gets the message?

Read `(mapcar #'generix.agentic:agent-target-id (generix.agentic:list-agent-targets))` in the Listener. An empty list is fine. The exercise created a private recipient without registering it. Inspect `(generix.agentic:active-agent-target)` to see the implicit destination. A dynamic selection can override the desktop default. Otherwise an explicit preference wins, followed by recent use and then registration order. Even a transport refusal can update the last-used time.

The SIDE2 bridge mirrors non-exited agents as the model changes. An ID like `side2:7:41` uses Generix's daemon ID and the terminal's session number. Check both against the [owning host](#chapter-fleet-identity). In [`generix/apps/side2/side2-cl-backend.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-cl-backend.lisp), `%cl-ensure-daemon` can derive a fallback ID. Recheck after reconnecting. [`jump-to-agent`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L1226) on a mirrored target opens Mission Control. Verify the selected session there.

Try to choose between two entries that both say `codex #41`. `find-agent-target` rejects the ambiguous name and returns a reason as its second value. Pass the verified ID string directly as `:target` to `present-to-agent`. If its target disappeared, the dispatch fails. Avoid chaining `:target (find-agent-target ...)`. A failed lookup gives you `nil` and that means “use my active target”. The exercise in `tests/agent-desk.lisp` uses two private agents so a wrong choice can't type into a live terminal.

A custom target can have a jump function or a window of its own. [`agent-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L1211) treats a string as a case-insensitive substring of the title or application ID. The **first** match wins. That is a different search from choosing an agent by name. With a concrete window, the registry keeps its surface ID and declines to follow an entry that has since been reused. If an older image had a stored window without that identity, reassign the verified window. A jump command returning a target object doesn't establish where keyboard input went. Check [the focused window](#chapter-session-focus-failure).

Follow `deliver` to the transport to decide what a receipt means.

- An inbox transport writes a file. Someone still has to read it.
- A harness transport starts a fresh command with the message on standard input. It can consume quota. The worker reports the exit result through `complete-dispatch`.
- A SIDE2 transport queues a paste. It waits for the acknowledgement before marking delivery. Inspect the actual input before submitting. No separate Enter is added, but the message itself contains newlines. Make sure the receiving program is an agent ready for a multiline paste.

Check the original terminal after a [lost acknowledgement](#chapter-cl-side2-drop). A failed dispatch alone doesn't prove that the input is empty.

<a id="chapter-agents-at-your-desk-review"></a>

#### Reviewing a buffer on an older daemon

The Rust daemon has no built-in editor. Open the file in Workbench Editor and use [the Workbench tools](#chapter-agent-tools) for its unsaved text. The rest of this example requires a desktop daemon with [buffer review](#chapter-cl-side2-welcome) enabled.

First locate the file. [`open-side2-buffer`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3033) takes an endpoint and a path. It asks that daemon to open a review buffer. If two machines have a checkout at the same path, check the endpoint before you compare any lines.

Imagine a [`side2-buffer`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2605) with a [`side2-proposal`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2608) containing two changes. Each change has its own [`side2-hunk`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2609). Select the first in Mission Control's **Reviewer**, then imagine following a note on the second. Which change would **ACCEPT HUNK** apply?

Look at the two tables in [`generix/apps/side2/side2-ui.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui.lisp). **Diagnostics and notes** shows a line and column for a [`side2-diagnostic`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2610) and a line marked **note** for a [`side2-annotation`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2611). Clicking either asks `reveal-review-object` to scroll. **Pending hunk** sets the selection that `review-act` uses. The first hunk can still be selected. Check that selection and read the old and new lines before acting.

The Inspector's byte range is another way to check the target. On paper, start a UTF-8 file with `λ=1`. To replace the digit, start at byte 3 and stop before byte 4. The lambda takes two bytes. Follow `side2-hunk-preview` in [`generix/apps/side2/side2-client.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp) to see how the range becomes a preview.

[`accept-hunk`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3021) asks side2d to apply one change and leaves the buffer modified. [`reject-hunk`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3025) rejects one hunk. **TEST IN SANDBOX** compiles a patched file in a worker. Only try this with trusted code. A passing [`sandbox-check`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui.lisp#L1338) in Generix mode can enable a further step. **ACCEPT & RELOAD** requests acceptance first, then checks the resulting buffer against the tested text before evaluating changed forms in your running desktop. A mismatch can leave you with an accepted edit and a skipped reload. Saving to disk is separate.

Why keep a separate check object? Compare the ordinary [`worker-result`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L769) from a Lisp evaluation. In [`generix/lisp/worker.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/worker.lisp) its printed label includes the worker name, value text and elapsed time. Two results can have identical labels and opposite `worker-eval-result-ok-p` flags. Even a successful evaluation still needs to be tied to the exact edit you plan to reload.

To ask about a hunk first, click **TO** to cycle running agents with a harness across hosts. Read the whole address. In `@right  codex #41  [302]`, right is the endpoint, 41 is the session and 302 is the daemon ID. When **TO** says **unavailable**, choose again. On older builds showing only a harness and session number, leave the comment unsent if you can't verify the destination.

**SEND TO AGENT** invokes [`send-to-side2-agent`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L3029). Check what could leave the host. `hunk-message` includes the path, hunk name and comment. It can include up to 40 lines from each side of the preview and a sandbox summary with up to six details. It cuts the whole message at 8000 characters. The comment remains in the field even when the UI reports **Queued**. Check the target terminal before pressing Enter or sending a second copy. The dispatch history from the Lamp experiment can't tell you what happened here.

Now suppose you want the agent to see the failed test **on screen**. The image method in [`generix/apps/image-studio/screenshot-studio.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/image-studio/screenshot-studio.lisp) describes dimensions, format and available provenance. An agent that can take its own screenshot has a much broader view. [Follow that request in the other direction.](#chapter-agent-tools)

[Back to contents](#contents)

---

<a id="chapter-attention"></a>

## 12 · Who answered the question?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

Lamp is checking a picture. A notification asks “Replace the reference image?” While you compare the old picture with the new one, the terminal connection drops. The question vanishes. Later you find a resolved record. Who chose **Replace**?

**It’s possible nobody chose anything.** You can reproduce that sequence without sending a single answer. First learn where to look while the question is still on screen.

<a id="chapter-attention-decision"></a>

### Find the decision

Use this example on paper. Opening Mission Control on a configured machine can connect to real hosts.

1. Look at the source of the notification. An MCP client can send exactly those words through [`sys_notify`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L1008) on the [system endpoint](#chapter-agent-tools-route). It gets a notification ID and the toast reads **GENERIX MCP**. The desktop command [`notify-user`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L724) uses **GENERIX** and supplies the body **Click to dismiss**. Neither call creates a question or gives its sender a reply channel.
2. A **SIDE2** notification can come from a structured prompt. Click the body of that notification to open Mission Control and check **Prompts**. Read the [endpoint, agent and options](#chapter-side2-approvals) there. Opening the window doesn't select a particular question. Two agents can have the same name. Even the session number can match across hosts.
3. With a missing card, check the [owning endpoint](#chapter-fleet-status) first. Wait for it to reconnect and sync. Recheck the question and the program’s own record of the operation. If you need to know whether the picture changed, compare the reference file with the version you started from. Leave an uncertain request alone until you know what already happened.

The little **x** on a toast closes the notification. **Dismiss question** on the SIDE2 card requests cancellation. Typing `y` in a terminal hands a character to whichever program currently has the input. That can be a shell waiting for its next command.

<a id="chapter-attention-count"></a>

#### Count the right things

On a desktop with the optional **Agents** attention badge, even **Agents 1** and an empty **Prompts** list can both be right. The badge counts pending items, including completed work awaiting acknowledgement. Clicking it follows the same route as the compatibility command [`open-agentic-desk`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L1976). Both open Mission Control. The former Agent Desk's queue tab is gone.

In the Listener you can check the local queue without displaying the text of anyone's question. Evaluate this once before and once after a change you expected to clear it.

```lisp
(mapcar #'generix.agentic:attention-item-kind (generix.agentic:list-pending-attention))
```

Read the kinds oldest first. A lone `(:completed)` accounts for a count of one. For `(:question)`, look for the payload in the next exercise. A bus roster row saying **waiting** is yet another observation. [Registration](#chapter-agent-bus-roster) alone never puts anything in this queue.

### Under the hood

<a id="chapter-attention-drop"></a>

#### Make the question disappear

Two parts of Generix see the new prompt. [`side2-flush-attention`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-ui.lisp#L92) can post a short notification. In [`generix/lisp/notifications.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/notifications.lisp), follow the two click handlers. Only the body runs the supplied action. A burst of four newer toasts can push this one out of the stack without either click.

Separately, [`agentic-poll`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L1803) checks the SIDE2 model generation. With the bridge enabled, a change triggers [`sync-side2-agents`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L1747). This is how a [`side2-prompt`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2607) can become the payload of an [`agent-attention-item`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L1265). The local mirror requests no additional toast.

Trace the experiment in `check-mirror` in the Handbook’s `tests/attention.lisp`. It uses an endpoint object with no transport. The model starts connected, with question 7 in session 41. Two options read **Replace** and **Keep**.

1. Synchronise. [`side2-open-prompts`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L615) visits live daemons. [`side2-prompt-open-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L584) includes both `:open` and `:answering`. [`mirror-side2-prompt`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L1726) adds a local `:question` with an action for each option. The first action, `:option-1`, captures index zero.
2. Try that action in the fixture. The send function finds no client. The action raises an error, the resolver returns a reason and the local question stays pending. Next resolve the **local item** with its default `:dismiss`. The count drops. The prompt itself remains open. Synchronising again creates a fresh item for it.
3. Change only the endpoint state to `:disconnected` and synchronise. The prompt falls out of the live set. The synchroniser retires its pending mirror with `:no-longer-listed`. Look at the original prompt object. Its status is still `:open`.

To check the retained history in a private Listener, ask for the ID and resolution of each question. This reads local records, newest items first. A fresh mirror gets a new local ID. There is room for only 32 resolved items by default.

```lisp
(loop for item in (generix.agentic:list-attention-items)
      when (eq :question (generix.agentic:attention-item-kind item))
        collect (list (generix.agentic:attention-item-id item)
                      (generix.agentic:attention-item-resolution item)))
```

The fixture gives `((2 :no-longer-listed) (1 :dismiss))` with a fresh ID counter. Both rows concern question 7. Earlier builds called the second item's resolution `:answered-elsewhere`. The same experiment produced that label without an answer. If you inspect history from an older session, read it as “the mirror lost track of this prompt”.

Why can a real disconnect produce the same resolution? The disconnect handler in [`generix/apps/side2/side2-cl-backend.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-cl-backend.lisp) updates the endpoint state and bumps the model generation. The desktop has to observe the absence during a sync. A connection that returns before the next poll can give a different result.

<a id="chapter-attention-actions"></a>

#### Read an item before acting

For a private session, inspect the first result of [`list-pending-attention`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L1278) if one exists. The Inspector can display a summary and part of the payload. **Payload** leads to the original object when available.

```lisp
(first (generix.agentic:list-pending-attention))
```

An approval with the usual actions offers **APPROVE** and **DENY**. [`approve-attention-item`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L1445) and [`deny-attention-item`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L1448) ask [`resolve-attention-item`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L1428) to run the corresponding function. For a mirrored question follow **Payload** to the prompt and read its options. The attention Inspector only builds those two decision buttons for matching action keys. A choice called “Approve” can still be `:option-1`.

### System design

<a id="chapter-attention-contract"></a>

#### What should a button promise?

Read `default-actions` in [`generix/apps/agentic/agentic.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp). For a local approval, [`enqueue-attention-item`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L1379) fills in missing approval and denial actions with functions that return `NIL`. The resolver records the choice after a normal return. This makes a useful local decision log. It also explains a subtle failure in a custom sender.

Imagine your callback returns two values, `NIL` and `"Offline"`. Predict the queue count. The resolver discards those values and marks the item resolved. The SIDE2 mirror handles an immediate refusal by signalling an error instead. A later rejection is harder. The sender can return success while a question is still `:answering`. The backend can put it back into `:open` on a later error. Keep the remote question and its eventual reply available to anyone who needs proof.

If you added your own alert and it stopped appearing, check [`list-side2-hooks`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L881) with `:on-prompt-open`. For each [`side2-hook`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/side2/side2-client.lisp#L2602), compare `side2-hook-runs` with `side2-hook-tripped-p` and `side2-hook-last-error`. The run count advances before the guarded call. After a fault the old definition or a no-op can be running. Repair and re-register the function under the same name. These hooks run on the compositor thread, so keep slow delivery out of them.

If you extend this history, keep the local resolution and record a confirmed remote answer separately. Include the daemon, epoch, question ID and confirmed choice. Now you can explain to Lamp which picture to keep.

[Back to contents](#contents)

---

<a id="chapter-agent-tools"></a>

## 13 · Which desktop can the agent reach?

> **Needs review.** Last checked against 2026-12-22 generix@1440457. This preview uses different or uncommitted sources.

The [Lamp packet](#chapter-agents-at-your-desk-receipt) described one failure. Tomorrow you'd like the agent to check the result again. With the Model Context Protocol (MCP) the agent can ask a server for a fresh observation. The question changes from "What did I send?" to "Which operations can this client request, and on what?"

<a id="chapter-agent-tools-route"></a>

### Find the right connection

Imagine the agent lists Workbench tools but says it can't see your open test. Before restarting anything, establish which launcher the harness runs. These three can all use local sockets under `$XDG_RUNTIME_DIR/generix/` and have different behaviour when a window is missing.

- [`generix/scripts/generix-mcp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/scripts/generix-mcp) forwards requests to `generix-mcp.sock` for system and [Agent Bus](#chapter-agent-bus) operations. [`sys_screenshot`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L1029) can capture the actual desktop and return an image. That can include other windows and notifications.
- [`generix/scripts/generix-workbench-mcp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/scripts/generix-workbench-mcp) forwards to that same launcher. Workbench tools are federated on the system socket. Auto mode has a fallback list, so check [`wb_status`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L568) and the process ID before relying on it.
- [`generix/scripts/generix-gbc-mcp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/scripts/generix-gbc-mcp) can use `gbc-mcp.sock` or start a separate headless emulator in auto mode. If you need the running CHROMA Studio, use `--mode attach` and check `studio_attached`, `socket_path` and `mcp_transport` in [`gbc_status`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-server.lisp#L880) before changing anything. For an emulation experiment check [which backend answered](CHROMA.md#chapter-studio-automation-transport) as well.

<a id="chapter-agent-tools-practice"></a>

### Verify the practice desktop

On a managed desktop, [two sessions under the same account](SYSTEM.md#chapter-login-identity) can even share a runtime directory. An agent started in your usual terminal can reach your everyday desktop even while you're looking at [the practice desktop](DESKTOP.md#chapter-inside-generix-practice). Keep the agent disconnected for now. Find **Temporary home** in the terminal that started `make try-desktop`. Call that exact directory `P`. The launcher gives the nested desktop its own runtime directory, `P/run`. Both desktops can run servers with the same filenames.

The practice session starts one desktop server for Workbench and system tools. Check that both report the same private socket. Use the Listener **inside** the fresh practice window to check them locally, one expression at a time. These forms read server state without sending a request. Check **Workbench** first.

```lisp
(and (generix.workbench:workbench-mcp-running-p) (generix.workbench:workbench-mcp-socket-path))
```

Check **Agent Bus** separately. If you paste both checks into the Listener in one go, the [second line never enters the field](DESKTOP.md#chapter-clipboard-line).

```lisp
(and (generix.agent-bus:agent-bus-running-p) (generix.agent-bus:agent-bus-socket-path))
```

Now ask that same Listener for the process number of the desktop.

```lisp
(sb-posix:getpid)
```

Keep the number beside the path. Both checks should return `P/run/generix/generix-mcp.sock`. Stop on a missing, clipped or different result. A path under your usual runtime directory would put other work in reach.

Give `scripts/generix-mcp` the arguments `--mode attach --socket P/run/generix/generix-mcp.sock`. Substitute the printed directory for `P`. Check the actual launcher arguments before connecting. Use only a client you trust with your account. The separate runtime directory keeps the names apart. The Lisp image still has your permissions. If you can't isolate the client, use the [local Lamp exercise](#chapter-agent-tools-fixture) instead. Disconnect the client when you finish. A new practice run gets a new path.

<a id="chapter-agent-tools-read"></a>

### Ask for one read

After verifying the Workbench path, check [the connection settings](WORKBENCH.md#chapter-workbench-examiner) before opening Workbench. Open Workbench. Have the attached client ask for [`wb_status`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L568) alone. On this build compare both `socket_path` and `server_pid` with the Listener readings before requesting a buffer list. If you're checking system tools instead, compare `server_pid` in [`sys_status`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L986). A local Studio connection exposes the same field in [`gbc_status`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-server.lisp#L880). A headless emulator has its own process. The number identifies the current server on this machine. It doesn't identify a window or authenticate a peer, and a later process can reuse it. Even status can disclose the active file. Stop on an error or mismatch. Open `Documents/lamp.txt` in the practice profile. It contains `expected 2`. Add `actual 1` on the second line. Leave that edit unsaved. Here's a request you can give an agent. It will see some session metadata, including paths. Skip to the local experiment below to keep everything private.

> Use only the Generix Workbench tools. List the open buffers. If there's exactly one lamp.txt, read only lines 1 and 2 of it by full path. Report the path, modified flag and counts. Stop on any ambiguity. Leave the buffer and disk alone.

Expect [`wb_buffers`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L704) with `action=list` to mark the buffer modified and `action=read` to include the unsaved count. Check it against the editor. Undo the practice edits or discard the disposable buffer. A request like this limits the **task**. The same server may accept tools that change the desktop.

### Under the hood

<a id="chapter-agent-tools-fixture"></a>

#### Give Lamp a small interface

How much could a tool tell the agent without showing any buffer? Try a thread-local registration in a scratch Workbench Editor buffer. Select **LIVE** and evaluate this one form with `Ctrl+Enter`. Restore your usual target afterwards. The two internal variables make this a test inside the current Lisp thread. No socket, agent or tool installation is needed.

```lisp
(let ((generix.workbench::*workbench-mcp-server* nil)
      (generix.workbench::*%wb-extra-mcp-tools* nil)
      (count 1))
  (generix.workbench:register-workbench-mcp-tool
   "wb_lamp_test" "Return the Lamp count." nil
   (lambda (app args)
     (declare (ignore app args))
     (let ((result (make-hash-table :test 'equal)))
       (setf (gethash "actual" result) count)
       result)))
  (generix.workbench:handle-workbench-mcp-json-line
   "{\"jsonrpc\":\"2.0\",\"id\":7,\"method\":\"tools/call\",\"params\":{\"name\":\"wb_lamp_test\"}}"))
```

Look for request ID 7, `isError` false and `actual` equal to 1 inside `structuredContent`. You'll see the same count encoded again for text clients. Change the binding to 2 and evaluate again. Then change only the **request's** tool name to `wb_lamp_typo`. Expect JSON-RPC error `-32602`. No handler ran on that last call.

In [`generix/apps/workbench/workbench-mcp.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp), [`register-workbench-mcp-tool`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L460) installs a description and a function. The handler receives an app, which can be absent, and a hash table of arguments. Here the function closes over the count. The response carries only the result. The temporary registration ends when the `let` unwinds. Keep those bindings. Global registration would expose a new handler to callers of this Workbench service. Use a fresh name because built-ins take precedence at dispatch.

<a id="chapter-agent-tools-dispatch"></a>

#### Follow the real call

The synchronous exercise starts after transport. In the live path a socket worker reads a line. `%wb-call-in-context` serialises dispatch with a lock and can send the work through a running session's compositor mailbox. Keep handlers short. Even a read that takes seconds can hold up the desktop.

To predict the target, start with `%resolve-mcp-workbench`. A request can provide an explicit app. A socket server started from Settings can have its own app. If that app has closed, status reports `no_workbench` even when another Workbench is visible. A [stowed Workbench](WORKBENCH.md#chapter-workbench-stow) is still live. With no explicit target, server association or Lisp override, the resolver looks for the session Workbench, then an entry in the live table. Focus alone doesn't choose.

Try a second `lamp.txt` from another directory. `%wb-find-buffer` tries a full path, then exact name, case-insensitive name and finally the filename. Two matches at the same step give invalid parameters (`-32602`). Omit the name and the tool can fall back to the first document if the Editor has no active buffer. Keep using the full path.

[`wb_buffers`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L704) with `action=edit` changes a local Editor buffer immediately, either in full or by a one-based inclusive line range. Saving can be requested with the edit or separately through `action=save`. There's no expected revision. A series of calls holds no lock across the conversation. Check the text again if somebody is editing.

What if Lamp is a [Switchyard note](WORKBENCH.md#chapter-notes-clock)? An open note can appear among the documents. Look for `remote_note` in the listing or read result. Both Editor write tools reject remote notes before touching the buffer, even with `save` off or `force` on. In [`generix/apps/workbench/workbench-notes.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-notes.lisp), an ordinary edit can start the journal and sync timer. Skipping the explicit save alone wouldn't prevent publication. Review remote edits in Notes.

The six stock Workbench tools offer no terminal input operation. A [SIDE2 session](#chapter-terminals) has its own identity and access checks.

### System design

<a id="chapter-agent-tools-failure"></a>

#### Diagnose a missing server

1. If status reports `no_workbench`, check that Workbench is open on the intended desktop. A JSON-RPC success envelope can carry a tool result with `isError` true.
2. If the launcher reports the server isn't running, compare `GENERIX_MCP_SOCKET` and the runtime directory in both processes. Check **glish & Logs** under [`open-workbench-settings`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-settings.lisp#L1033). The **Generix MCP Server** row has **START** and **STOP**. These controls affect both system and Workbench tools on the shared server. See the callback in [`generix/apps/workbench/workbench-settings.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-settings.lisp). Never remove a socket by hand to get past a failed start.
3. If a write timed out, inspect the destination before any retry. The server may have handled the request before the client stopped waiting.

Look at session startup and teardown in [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp). A normal interactive session starts the shared server in [`generix/apps/agent-bus/bus.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp) before you open Workbench. Closing the editor leaves the server running. CHROMA Studio reports its own attachment in [`generix/apps/gbc-studio/mcp-server.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-server.lisp).

How can you tell a dead server from a busy one? Trace `clear-stale-socket` in [`generix/lisp/local-listener.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/local-listener.lisp). A name can survive a crash. Each of these servers and the Nyxt event listener checks that the name is a socket owned by this account. A refused connection lets the new listener reclaim that same socket. A successful connection or an inconclusive error leaves it alone. The empty `.lock` file serializes setup across processes. It can remain even after a clean exit. On shutdown, compare the device and inode before removing the name. In [`generix/tests/test-local-listeners.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-local-listeners.lisp), another listener takes the old name before the first stops. Which connection should still succeed?

Try to predict whether closing every Workbench window prevents Lisp evaluation. Follow [`wb_eval_lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L692) to `%tool-wb-eval-lisp`. It ignores the app argument. It defaults to the sandbox (`"CL-USER"`), accepts `"live"` (defaulting to `"GENERIX.SESSION"`), and takes an optional `"package"` parameter to evaluate in a specific package — the same path used by [`generix-eval` and `generix-repl`](WORKBENCH.md#chapter-glish-live-bridge) from glish — even when a status call reports `no_workbench`. A timeout can leave earlier changes in place.

For Lamp, decide how much access the next observation deserves. A reviewed packet gives a recipient one reading. A purpose-built tool could return one count per call. Adding that tool to a server that already offers editor and evaluation operations leaves those other operations available. Enforcing a count-only interface requires restricting what that client can actually call.

[Back to contents](#contents)

---

<a id="chapter-session-focus"></a>

## 14 · Which window will the agent focus?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

An agent says it found your app. You're still looking at the wrong window. Ask it for the **window ID and workspace**. If it can only give you the app name and title, it may have found the app in the catalogue. It can do that even with every window closed.

<a id="chapter-session-focus-receipts"></a>

### Follow Lamp to another Activity

Here's a paper exercise. Lamp is a made-up tool with a test panel and a separate log viewer. You want the panel. You're on DEV. The agent has the [system connection](#chapter-agent-tools-route). What could you learn before letting it change anything?

These are three complete requests, one per line. A client sends them in order. The numbers 101 to 103 match each reply to its question.

```json
{"jsonrpc":"2.0","id":101,"method":"tools/call","params":{"name":"sys_status","arguments":{}}}
{"jsonrpc":"2.0","id":102,"method":"tools/call","params":{"name":"sys_list_apps","arguments":{}}}
{"jsonrpc":"2.0","id":103,"method":"tools/call","params":{"name":"sys_list_windows","arguments":{}}}
```

1. [`sys_status`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L986) reports `workspace` and `activity` both equal to `"dev"`, one output and `window_count` of 2 in our example. The count includes other Activities. This reply also carries the app catalogue, focused window ID and a merge queue summary.
2. [`sys_list_apps`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L1019) returns the app list under `apps`. Here it contains one entry with `name` equal to `"lamp"` and `title` equal to `"Lamp"`. You can skip this second request if you already have the first reply.
3. [`sys_list_windows`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L990) supplies the missing evidence. Here are selected fields from `result.structuredContent` for request 103.

```json
{
  "windows": [
    {"id":1,"surface_id":"4294967297","title":"Lamp log","base_title":"Lamp log","app":"lamp-log","kind":"foreign","floating":false,"focused":false,"workspace":"dev"},
    {"id":2,"surface_id":"9223372036854775809","title":"Lamp — bench","base_title":"Lamp","app":"lamp","kind":"native","floating":true,"focused":false,"workspace":"web"}
  ]
}
```

The viewer is a Wayland client in our example. The panel is a native Generix window showing the current bench in its title. Both occupy space managed by Generix. Only Lamp has a registered Generix constructor here. The window rows include the implementation kind, geometry, output and parking state. An app name or a changing title alone is a poor way to infer it.

**Choose window 2.** Request 104 changes keyboard focus and can change what you see across displays. Finish typing first. Ask the agent to stop after the focus request.

```json
{"jsonrpc":"2.0","id":104,"method":"tools/call","params":{"name":"sys_focus_window","arguments":{"id":2}}}
```

[`sys_focus_window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L1003) follows the panel to WEB. The panel stays there. Expect a single window row back. Compare its `id` and `surface_id` with the listing. A fresh status should say `web`. Look at the focus decoration yourself before typing. Look for `focused` true and compare the returned ID with `focused_window_id` in status. Focus can change again between two requests. To return to the log, check the rows again and focus the viewer on DEV. That restores your place but can change the order of recently used windows.

<a id="chapter-session-focus-practice"></a>

### Try it with your Inspector

First [verify the practice Agent Bus socket](#chapter-agent-tools-practice) and the dedicated client’s explicit path. Skip this exercise if either is uncertain. Window titles from **every** Activity can reach that client, including names of unrelated documents. Stay with the paper example on a private desktop.

Keep the Listener on DEV. In the inner **λ → Meta-Run...** enter `>open-inspector` and press Return. Use the menu button at the left of the Inspector title bar and choose **Move to Activity → Web**. Expect the Listener to expand and lose the Inspector row. Stay on DEV. Use the [inner window menu](DESKTOP.md#chapter-windows-two-windows) throughout. An outer Generix keeps Super shortcuts and can move the entire practice window.

> Use only system status and the window list. Find exactly one window with app object-inspector on WEB. Tell me its title, workspace and both IDs. Stop there if anything is missing or ambiguous. Wait for me before changing focus.

Compare the report with the window you moved. When ready, have the client list again and focus that same row by its current small integer ID once, provided both IDs and the workspace still match. Check WEB and the Inspector. The instruction to wait is an agreement with the client. The system tool itself has no confirmation prompt.

To restore your layout, use the Inspector title bar menu to choose **Move to Activity → Dev**, then click **DEV** on the inner Front Panel.

If the agent finds no matching window, resist the temptation to substitute [`sys_launch_app`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L1024). It takes a registered name or title and asks for a fresh window. [`Super+i`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1647) uses the session's remembered Inspector when it's still live. See [Who owns the fix?](DESKTOP.md#chapter-ownership) for how launchers choose.

**Hidden can mean three different things.** A window on another Activity still appears in the list. A window rolled up to its title bar also appears. Focus alone leaves it rolled up. With that title bar selected, [`Super+s`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2213) unrolls it. A [stowed Workbench](WORKBENCH.md#chapter-workbench-stow) can still hold a buffer while its native window is gone. Bring it back through Workbench and ask for a fresh listing.

### Under the hood

<a id="chapter-session-focus-matching"></a>

#### Predict a wrong turn

Reset the paper example to DEV. Suppose the client sends `{"title":"lam"}` as the arguments to focus. Both rows contain that fragment. Which wins? Now try `{"title":"lamp"}`.

[`%find-window-by-title`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L455) tries successive groups of case-insensitive matches. First comes an exact displayed title, then an exact base title or app ID, then a substring of any of those three. **Within the first group that matches**, it prefers a window in the current Activity. Remaining ties go to the first matching entry in surface table order. There's no ambiguity error.

So `lam` chooses the local log. One extra letter sends you to WEB because the panel's base title matches exactly. Prove it on synthetic data in a scratch Workbench buffer with the LIVE target. This form constructs two temporary records and calls only the matcher. Restore your previous evaluation target afterwards.

```lisp
(let ((entries
        (list (generix.tier1::make-surface-entry
               :active-p t :id 11 :activity :dev :title "Lamp log")
              (generix.tier1::make-surface-entry
               :active-p t :id 12 :activity :web :title "Lamp — bench"
               :app-id "lamp"))))
  (loop for text in '("lam" "lamp" "bench")
        collect (generix.tier1:surface-entry-id
                 (generix.agent-bus::%find-window-by-title text entries :dev))))
```

Expect `(11 12 12)`. Here the second record relies on its app ID for the exact match. Change only `:dev` in the matcher call to `:web`. Predict `(12 12 12)`. The Handbook fixture in `tests/session-focus.lisp` also supplies a native peer with a distinct live title, a closed slot and private commands that record the requested switch and focus. It stops at that command boundary.

<a id="chapter-session-focus-dispatch"></a>

#### Follow one request

The `--status` option on `scripts/generix-mcp` asks for the first reading and prints the structured result. Keep the verified `--socket` argument even for this check. The server reads its local merge queue to produce the summary. Use it only on the intended desktop. In ordinary stdio mode [`generix/scripts/generix-mcp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/scripts/generix-mcp) opens a fresh local socket connection per request. A restart between two calls can put the same client in front of a different session.

In [`generix/apps/agent-bus/bus.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp), [`dispatch-bus-mcp-request`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L369) routes `tools/call` to the registry. The dispatcher validates the arguments, counts the call and records a tool event **before** invoking the handler. See [what the tap proves](#chapter-agent-bus-tap). Match the reply to your request ID and check for a tool error. For request 104, verify the focus decoration on the intended desktop as well.

On a live socket worker, [`desktop-call`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L285) hands a server-built function to [`%session-enqueue-eval`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-workspace.lisp#L206). In [`generix/lisp/session-workspace.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-workspace.lisp) the desktop thread drains this queue. For request 103 the function walks [`engine-list-all-active-surfaces`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1278). [`window-json`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L498) asks a native peer's app for its current title, falling back to the stored title. A foreign window uses the stored title. [`mcp-window-id`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L423) gives each surface ID a small integer alias so clients can preserve the full identity even when their number representation would round a 64-bit integer. Keep the original `surface_id` string intact.

### System design

<a id="chapter-session-focus-failure"></a>

#### When the target disappears

Read the outer JSON-RPC envelope first. If it contains a result, check the tool’s own error flag before using the data.

- **JSON-RPC error `-32602`**. Sending `{"surface_id":"9223372036854775809"}` as focus arguments uses an unknown field. The advertised fields are `id` and `title`. The server also accepts decimal strings in `id`, including a raw surface ID, though the schema advertises an integer. The small integer works with strict clients.
- **`result.isError` true and `No matching window`**. The handler ran. A known small ID whose window has closed stays stale. If you supplied both an ID and a title, the ID wins even on a miss. List again and reconsider the target. Launching a replacement could lose the state you wanted to examine.
- **`Window target changed. List windows again.`**. A callback can close a window and leave another occupant in its table slot. The Activity might have switched already. Check where you are before proceeding. After a transport timeout, likewise assume the action may have run.

Request 104 explains why this matters. [`focus-target`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L566) passes the original surface ID to [`reveal-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1334) in [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp). The session can run [`switch-activity`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1113) and its hooks. It looks up the original ID again before invoking [`focus-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L583) on a live entry. It also checks the result after focus callbacks run. The system tool checks identity while preparing its reply. These checks protect one operation. No reservation spans the gap between listing and acting.

The focus command raises a floating target and calls [`%sync-focus-to-backend`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp#L172) in [`generix/lisp/session-input.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp). For an eligible foreign client on an unlocked desktop the backend receives its surface handle. For the native panel it receives a null handle, leaving input routing to Lisp. Success identifies the selected window. A modal control can still own input inside it.

A final trap is asking for a picture to prove focus. [`sys_screenshot`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L1029) with `window_id` crops a compositor frame. An off-Activity target needs an explicit switch or `focus:true`, which can change the state you're trying to verify. Other content can cover the target. Even `include_image:false` still writes a PNG. For the Lamp question, the row, the Activity and your own view are enough.

[Back to contents](#contents)

---

<a id="chapter-agent-bus"></a>

## 15 · Why can a clean merge break the panel?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

[`try-train.sh`](../examples/try-train.sh) · [`train.lisp`](../examples/train.lisp)

A panel has room for twelve letters. It says **May**. Ada finds a way to make the window narrower. Eight letters will do. Bo changes the caption to **Wednesday**. Both agents check their work. Both are right.

Now show them each other's windows.

<a id="chapter-agent-bus-train"></a>

### Read the train

Opening the screen can trigger a process scan before you click Refresh. Even the practice desktop can read your own process metadata, including working directories and branches, through `/proc`. To use only an invented repository, skip straight to [the train exercise](#chapter-agent-bus-lab).

Press `Ctrl+9` in Workbench to enter [`Merge Train`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus-ui.lisp#L1507). You can also invoke [`open-agent-bus`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus-ui.lisp#L1503). Start by looking. The controls on this screen can change real Git checkouts.

- **Agents & Sessions** is a roster. Entries can come from explicit registration or a local process scan. Use **Inspect Object** to read the selected [`bus-agent`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L82). An agent's description of its progress and Git's view of its branch can disagree.
- **Merge Train** is an ordered queue with worktrees and paths below it. A worktree is a separate checkout of the same repository. Read the repository and branch before interpreting the numbers. Select a row to see its worktree, gate and note. **Inspect Worktree** is useful when a shortened pathname looks ambiguous.
- **MCP Bus & Tap** shows tools and recent events. You can look here without starting a server. The tap is a bounded history in the running image. Clearing it removes evidence for other readers of that image too.

Try this on paper. Lee has two entries in the train, `labels` first and `icons` second. The roster row says `icons`. Where will **Jump to Merge Train** take you? Expect `icons` if the repository and agent ID also agree. Now give Lee a second `icons` entry in that repository. The jump clears the selection and reports the ambiguity. Check the [`merge-train-entry`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/merge-master.lisp#L14) ID and compare its checkout path with the [`worktree-info`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/merge-master.lisp#L4) record before selecting one manually.

The jump compares the recorded repository, agent ID and branch exactly. Even two paths to the same repository can fail to match. **Open SIDE2** invokes [`open-side2-mission-control`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1436) without choosing a session. Check the endpoint and session there before typing.

**Refresh** asks for a new process and Git scan. If two branches have edited the same file, look for it among the reported conflicts. A file on this list can have a clean automatic merge. Clicking its name opens a file resolved against the repository checkout, with a fallback to the Generix source tree. Check the full path in Editor before changing it. You may be looking at a third copy.

<a id="chapter-agent-bus-lab"></a>

### Try two edits without a conflict

From a Handbook checkout with the Generix and cl-side2 sources available, run the following in a terminal. The first run can spend time compiling Lisp.

```sh
make try-train
```

The example starts a fresh Lisp process and a temporary Git repository. It creates two linked checkouts and a private train file, uses the real queue and Git operations, then removes the practice directory. It doesn't connect to a running Agent Bus. Read the output in three passes.

1. **May in 8 cells** and **Wednesday in 12 cells** both fit. There are three clean checkouts, including `main`. The path `panel.txt` still appears as an overlap because the two branches committed changes to it.
2. **compact merged. caption BLOCKED.** The first branch advanced `main`. The second still starts at the old commit. Main can't move to the second tip without dropping Ada's work. This is a fast-forward refusal. No merge markers were needed.
3. **caption READY.** Git rebased Bo's change onto Ada's branch without complaint. Now run the width check. Nine letters, eight cells. **OVERFLOW**. The example changes the label to **Wed**, checks it again, and advances `main` to the tested commit.

The cells in this example are ASCII characters. A real panel also has to measure its font, padding and scale. The important part is when you measured.

### Under the hood

<a id="chapter-agent-bus-overlap"></a>

#### Why did a clean file light up?

Start with [`scan-repo-worktrees`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/merge-master.lisp#L84) in [`generix/apps/agent-bus/merge-master.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/merge-master.lisp). Git identifies the checkouts, including checkout paths with spaces. For a branch, `measure-tree` combines two sets.

1. Paths committed since the common ancestor with local `main`. Read `main...HEAD` as a comparison starting at that ancestor.
2. Current working changes from Git status, including untracked paths that Git reports.

The dirty count only measures the second set. `compute-worktree-overlaps` groups the union by path and keeps paths with multiple owners. Each [`worktree-overlap`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/merge-master.lisp#L10) connects one such path to its owners. It doesn't parse Lisp, compare line ranges or consult the remote server. A change to a function and a change to its caller can be in separate files and escape this check entirely. Imagine moving the caption into its own file **before** the branches split. Now change only the width on the compact branch and only the label on the caption branch. Predict which warning vanishes and which test still fails.

Run `scripts/generix-merge-train --mcp` separately for the headless tools. Its implementation in [`generix/apps/merge-train/merge-train.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/merge-train/merge-train.lisp) shares the queue file with the desktop implementation. Compare the Workbench rows with [`merge_scan_worktrees`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/merge-train/merge-train.lisp#L315) and [`merge_overlaps`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/merge-train/merge-train.lisp#L318). The UI in [`generix/apps/agent-bus/bus-ui.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus-ui.lisp) can also construct rows from stored queue information when a fresh overlap list isn't available. A row is a reason to investigate.

<a id="chapter-agent-bus-claim"></a>

#### What a claim reserves

[`merge_queue_status`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/merge-train/merge-train.lisp#L321) reads all trains unless you specify a repository. [`merge_queue_enqueue`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/merge-train/merge-train.lisp#L324) adds a checkout to the queue. Compare [`merge_queue_claim`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/merge-train/merge-train.lisp#L328) with the desktop’s [`merge-queue-claim-next`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/merge-master.lisp#L251). **Claim Next** takes the first eligible queued entry for the repository, regardless of which row you're inspecting. A held or blocked entry waits. The claim can even be for someone else's branch. Check the returned entry before doing work.

Count rows marked **QUEUED** individually. The header counts the whole train and can include held and merged rows. A second surprise appears when a client claims on behalf of another agent. Supplying `agent_id` on the claim replaces the entry’s agent ID. The desktop’s **Claim Next** leaves it alone. If a roster jump stopped matching, compare the agent ID before and after the claim.

Suppose Ada puts `compact` on hold so Bo can go first. The `hold` action of [`merge_queue_reorder`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/merge-train/merge-train.lisp#L334) **toggles** an eligible entry. One request takes `QUEUED` to `HELD`. A second takes it back to `QUEUED`. If the first reply goes missing, check the entry ID and current state before retrying. Repeating a request here can undo exactly the change you wanted.

The default store lives at `~/.local/share/generix/merge-trains.sexp`. A Lisp mutex orders access inside an image. A companion lock file coordinates the short read, change and rename operation between images sharing that store. Paths through linked checkouts resolve back to the same repository. The example claims from the root checkout and shows a second claim through the other path failing.

`ACTIVE`, `REBASING` and `TESTING` occupy the slot. `READY` does **not**. A successful [`merge-queue-rebase-entry`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/merge-master.lisp#L372) sets the status to ready. [`merge_queue_release`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/merge-train/merge-train.lisp#L331) can report status and a note. Neither a status nor an agent name stops someone outside the train from moving a branch.

<a id="chapter-agent-bus-roster"></a>

#### Where did Lee's branch go?

The desktop roster lives in the running image. Suppose Lee reports a repository and branch and then calls the Lisp registration function again with only an ID and state.

Predict what **Jump to Merge Train** will do when the view has picked up this update. Trace [`bus-register-agent`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L142) in [`generix/apps/agent-bus/bus.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp). It constructs a fresh object and replaces the entry keyed by `lee`. The old branch and repository are gone. The jump now needs more information. The train itself can be intact.

Repair the sender so it includes the current repository and branch with each update and gives independent agents distinct IDs. Check the new record before jumping. The state `waiting` says nothing about [an outstanding approval](#chapter-attention). Unregistering an agent only removes a registry entry. A later process scan can discover a still-running program again.

<a id="chapter-agent-bus-tap"></a>

#### What can the tap prove?

On paper, start with a single event, “Ada finished”. Call [`sys_status`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L986) once. What should the tap show if the handler fails?

Follow `call-tool` in [`generix/apps/agent-bus/bus.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp). After argument validation it increments the [`bus-tool`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L89) call count and posts a [`bus-event`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L94) **before** running the handler. Look for a call event after Ada’s event. Other callers can intervene and the image retains only the newest 512 entries.

Use **Inspect Event** to follow a lead. A handler can fail after the call is recorded. Lisp running inside the desktop can also post events. To establish that a merge happened, compare the actual commit on `main` with the tip you tested.

### System design

<a id="chapter-agent-bus-gate"></a>

#### Where should the width check live?

Look at `verify-entry`, `rebase-checkout` and `merge-checkout`. They check the selected checkout, branch and dirty paths. The merge path also requires a clean integration checkout on `main` and a fast-forward. **Rebase main** can rewrite the selected feature branch immediately. **Merge -> main** asks for confirmation and can move local `main`. A push is a separate act.

The **Gate** string is recorded metadata. The train doesn't run it. In the exercise `check-width` is a label, and the integration program calls `fits-p` itself. Keep tests for application behaviour with the application. Give the integrator the responsibility of checking the combined result and recording the commit it tested. If either tip moves while you're testing, compare the new pair and repeat the affected checks.

This boundary matters for automation. The bus in [`generix/apps/agent-bus/bus.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp) accepts tool arguments from several clients. Executing arbitrary gate text on the desktop would give every contributor of a string a way to run a local command. If you build an automatic gate, map an approved name to a known test in the integration environment and report its result against a commit.

### See also

[SIDE2](#chapter-side2) · [Buffers and pins](WORKBENCH.md#chapter-workbench-tools) · [From click to frame](BUILD.md#chapter-architecture) · [Who owns the fix?](DESKTOP.md#chapter-ownership)

[Back to contents](#contents)
