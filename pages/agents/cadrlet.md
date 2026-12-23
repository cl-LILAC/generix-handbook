---
id: cadrlet
title: "Take the same session to a small screen"
label: "Cadrlet"
precis: "Find the session in Desk, read the log and decide what to do with an unsent key."
type: concept
reader: both
status: draft
part: agents
order: 50
covers:
  - file:cadrlet/lisp/main.lisp
  - file:cadrlet/lisp/ui.lisp
  - file:cadrlet/lisp/ws.lisp
  - file:cadrlet/lisp/side2.lisp
  - file:cadrlet/lisp/hardware.lisp
  - file:cadrlet/lisp/generix.lisp
  - file:cl-side2/src/client.lisp
  - file:cl-side2/src/frame-binary.lisp
  - file:side2d/rust/crates/side2-net/src/ws_v2.rs
  - file:generix/apps/side2/side2-cl-backend.lisp
verified: "2026-12-21 generix@83b63cc cl-side2@227b01d side2d@ae26cd9 cadrlet@d8acd89"
---

# Take the same session to a small screen

Cadrlet is a terminal interface with its own Lisp image. You can use it as a second window onto a SIDE2 shell, including one you started from Generix. The shell stays on the owning host. What changes is the client sending keys and painting its screen.

## Try the navigation with a model fleet {#desk}

From a built Cadrlet checkout, `./build/cadrlet --demo` supplies sample SIDE2 hosts and agents. This replaces the SIDE2 connection for the exercise. Other integrations can still have real configuration. Stay in Desk and Log.

1. Press `F1` (or `Alt+1`) for **DESK**. On a bare Linux console (`TERM=linux`), `decode-csi-sequence` decodes `ESC [ [ A` through `ESC [ [ E` as `F1` through `F5`, and `Alt+1`–`7` / `Alt+0` mirror the room shortcuts. Tab switches between the tree and a flat list. In the tree, move with Up and Down and use Space to fold or unfold groups. Follow `workstation-01` to the `lilac-os` space and the Claude session numbered 101.
2. Highlight the session row and press `F3` for **LOG**. Look for a user request, a tool result and a reply. Use `n` and `p` to move between turns. Return with `F1`.
3. If a session disappears in the tree, check `f` for the recent filter and `e` for exited sessions. Press each twice to see what it changes and restore the setting. A missing row needn't mean a process ended.

With a configured connection, read any question carefully before using number keys in Desk. A digit can choose a visible answer on a simple single-select prompt, or open the interactive **Prompt V2** modal when the question requires multi-select, custom input, or multiple sub-questions. Opening a log can also clear an unread flag.

## Answer structured agent prompts {#prompts}

When an agent calls `side2_ask_user`, Cadrlet surfaces the pending prompt in the Desk attention banner and footer, and lets you open the interactive **Prompt V2** modal from any room:

- Press `Alt+Q` from any room (or `q` in Desk, or click the prompt banner/button) to open the modal for the current or oldest pending prompt. Use `[` and `]` (or `Alt+N` / `Alt+P`) to step across multiple pending prompts.
- **Single-select & multi-select:** Move with `j`/`k` or Up/Down, toggle checkboxes with `Space` (or `1`–`9` for quick selection), and submit with `Enter` (or `Ctrl+S` on multi-select and batched prompts).
- **Custom answers ("Other"):** When `allow_custom` is enabled, select the **Other** row (or press `o` / `Tab`) to focus the inline text input, type a custom response, and press `Enter` to submit.
- **Multi-question batches:** Sub-questions appear as numbered tabs across the modal header (`Tab` / `Shift+Tab` or `h`/`l` move between questions; `Ctrl+S` or `Enter` on the last question submits the full batch).
- **Cancel vs. minimize:** Press `Ctrl+X` to send an explicit prompt cancellation (`cancel: true`) back to the agent, or `Esc` to minimize the modal and keep your in-progress draft intact while inspecting Term or Log. If another client resolves the prompt first, the modal closes automatically.
- From the Listener (`F4`), `(answer 1)` / `(answer :selected '(0 2) :custom "...")` and `(cancel-prompt)` invoke the same `send-question-answer` path directly.

## Read the real terminal {#term}

For a connected practice shell, check the host and session you recorded in [[terminals#marker|the marker experiment]]. Enter on a group opens or closes that group. Enter on the session row goes to **TERM** (`F2`). Ordinary characters now go to the program. Verify the target again after any reconnection.

**desktop-primary** is the default. It leaves the terminal dimensions alone on attach. `F8` toggles **follow-active**, which sends dimensions for the smaller screen. In Term this reattaches immediately. Switching back stops supplying those dimensions. If the desktop needs its earlier size back, reclaim it there.

Page Up and Page Down scroll through the main screen history. On the alternate screen, scrolling can instead send mouse events to the program. For an agent conversation use Log. A plain shell can have plenty of scrollback and no conversation at all.

## A stopped keyboard {#held}

A message about **held** input means the local send queue refused an operation. Read the line on screen before acting. In Term, `F12` then `r` retries held input on the original target. `F12` then `d` discards it. These letters have other meanings outside that menu. More printable characters can have joined the held text. Enter doesn't get appended to it.

After a disconnect, an uncertain delivery calls for [[cl-side2#drop|a different check]]. Inspect the program before repeating a command. A retry of held input can itself be refused if the agent, client or connection generation changed.

With a connection attempt or error strip visible in **Desk**, `r` retries and `i` takes you to the Listener with the current error (`NIL` if still pending). The `o` key pauses retries and moves to the notebook. That room has its own storage and network behaviour. To request a fresh connection on a configured client, return to Desk, open the interactor with `F12`, type `reconnect` and press Enter.

## Local-first minimal session tools {#local}

When Cadrlet runs on a LILAC OS host (including inside a `generix-desktop --minimal` session), three local-first features activate automatically and degrade cleanly on non-LILAC hosts such as Alpine/Eee PC:

- **LILAC OS & Hardware (`F6 HW`).** When `lilac-ctl` and `/etc/lilac` are present, `F6` displays PipeWire volume/mute controls (`{` / `}` / `m`) alongside generalized backlight and battery sensors (including MNT Reform 2) and a right-hand **LILAC OS & Herbarium** pane showing active/known-good/trial generations and `hostd` service states. Press `s` to toggle between the LILAC pane and USB-Serial console, or `r` to refresh.
- **Generix WM switcher & launcher (`/`).** When `generix-mcp` is detected inside a Generix session, the `/` fuzzy picker merges live Wayland windows (`◆ WIN`, `Enter` focuses via `sys_focus_window`), Activity jumpers (`▶ RUN`), and dynamic `!cmd` launches (`sys_meta_run`) alongside SIDE2 agents.
- **Local file browser & editing (`F5 NOTE`).** Press `f` in the `F5` sidebar to toggle between Switchyard `NOTES` and local `FILES` (`j`/`k` move, `Enter`/`l` enter directories or open a file into the Vim modal editor, `Backspace`/`h` go up, `.` toggles dotfiles). Save changes atomically with `:w`, or open/create local files directly with `:e <path>`.

## Under the hood

### Follow the same packet into another image {#handoff}

Start at `run-event-loop` in {file:cadrlet/lisp/ui.lisp}. Cadrlet polls the terminal and connection itself. `ws-poll-events` in {file:cadrlet/lisp/ws.lisp} calls the shared transport and delivers data preceding an end-of-file before reporting the disconnect. A final response in that batch can therefore settle a pending call.

For text, follow `handle-side2-raw-message` in {file:cadrlet/lisp/side2.lisp}. The common library updates its fleet model. Cadrlet's `%on-cl-side2-event` then translates sessions into the agents you see in Desk. A v2 welcome can trigger requests for each connected host's workspace, terminals and prompts. The local snapshot may be usable well before all the remote sessions appear.

For a binary frame, `handle-side2-binary-frame` calls the shared `client-handle-binary-frame` directly. A client negotiating stream IDs can map a frame's trailing tag back to a peer and session, then check the session number in the header. The decoder in {file:cl-side2/src/frame-binary.lisp} updates a Lisp grid. Cadrlet projects that grid onto the agent. Compare the [[cl-side2#grid|native grid in Generix]]. The two displays can diverge even with the same daemon and the same event reducer.

Log has a third path. Leaving Term requests a detach. For a fresh v2 transcript `send-transcript-find` subscribes to entries, while an older path-based transcript can use find and tail. Leaving Log releases the transcript. To debug a missing reply, first ask whether the data was a terminal frame, transcript entry or prompt.

Try a three-line selection in a disposable notebook. Start on the last line, enter visual mode with `v`, move up twice and press `y`. The middle line appears in full between the two partial lines. In {file:cadrlet/lisp/ui.lisp}, `note-visual-bounds` puts the ends in document order. The updated editor advances through the intervening list once. The painter skips the rows above the viewport, then reads the visible lines in order.

## System design

### Reconnecting without typing into someone else's shell

`agent-key` pairs host with session number. During a fleet welcome `handle-side2-post-message!` gives a missing selected remote key a four-second window to return. While waiting, `sync-globals` can leave `*current*` empty. After the window it can fall back to a row by index. When an automatic reattach is pending in Term, a later reply can supply a current agent. Always check which one came back.

The retained-key check in `forward-key-to-side2` is stricter. Even seeing the same session number again doesn't authorise replay across connection generations. An answer to a structured question has another identity. `send-question-answer` keys its v2 idempotency `request_id` on host, prompt identity, epoch and the full answer payload (selected indices, custom text, batched answers or cancel flag). It can dismiss the card optimistically. On error the handler checks that the same question and epoch remain pending before restoring it.

That gives you a design test for another client. Simulate two hosts with session 41, a disconnect after sending an answer and a replacement question reusing the old prompt number. Can old screen output land on the other host? Can a delayed error resurrect the wrong question? Reusing the common client solves part of this. The view still owns selection, pending gestures and what a human sees before acting.
