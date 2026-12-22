---
id: workbench
title: "Put a command beside its source"
label: "The Workbench"
precis: "Trace Docs to its own definition, arrange two panes and take them to another Activity."
type: concept
reader: both
status: draft
part: workbench
order: 10
covers:
  - mode:docs
  - presentation:desktop-command
  - app:lisp-workbench
  - key:open-workbench
  - key:open-workbench-docs
  - key:toggle-super-workbench
  - file:generix/apps/workbench/workbench.lisp
  - file:generix/apps/workbench/workbench-tour.lisp
  - file:generix/lisp/session.lisp
  - file:generix/lisp/windows.lisp
  - cmd:pop-out-super-workbench
  - cmd:dock-super-workbench
  - mcp:wb_status
  - mcp:wb_ui
  - protocol:window-protocol
  - presentation:desktop-application
  - presentation:desktop-protocol
  - presentation:desktop-setting
  - presentation:worker-handle
  - file:generix/apps/workbench/workbench-mcp.lisp
verified: "2026-12-22 generix@94c8290"
---

# Put a command beside its source

Ask the {app:lisp-workbench} how it opens its own documentation. We'll leave the running command's description on one side and the Lisp that registered it on the other. You'll be able to leave the desk, return and continue reading at the same place.

## Follow the command {#examiner}

**On a connected desktop**, opening Workbench can connect to the local SIDE2 service and load saved hosts. Its [[side2#views|rail badge]] can be active before you've visited that pane. The [[inside-generix#practice|practice desktop]] turns off automatic SIDE2 connections and starts without saved hosts. Leave the connection controls alone for this exercise.

Press {key:open-workbench}. The strip on the left, the **rail**, chooses a mode for the large central area. Some modes, such as [[git|Git Workbench]] and [[lispamp#dock|LispAmp]], have editors or workflows of their own. The legacy [[repl|REPL]] button is hidden from the rail by default (`:workbench-show-repl-in-rail` is `nil`) and reappears temporarily whenever you enter it with `Ctrl+2`. The **drawer** on the right can follow what you're examining across changes of mode. If two modes are already visible, click inside the one to keep and press `Ctrl+Alt+W` to work in a single pane.

1. Press {key:open-workbench-docs}. This goes directly to the **Examiner** inside {mode:docs}. Select **Commands** and replace any text in **Filter** with `open-workbench-docs`. Leave out package prefixes. The search checks for a substring anywhere in the displayed columns and ignores case.
2. Left-click the command row. Read the description in Inspector. You've selected a {presentation:desktop-command} descriptor, a Lisp object with a name, documentation and information about its implementation. Middle-click has a side effect here. It splices a reference into your Editor buffer.
3. Click **HANDBOOK** beside **OPEN SOURCE**. You should see the published command in this Workbench. **Read in context** leads back to the passage about opening Docs. Use the [[first-steps#handbook|Handbook in a separate window]] if you want to keep both pages visible. Press {key:open-workbench-docs} and select the row again.
4. Click **OPEN SOURCE**. In a source checkout look for `(define-command open-workbench-docs` in `workbench.lisp`. Find the call to `display-docs`. Its second argument explains why the shortcut can take you straight back to **Commands** on a subsequent visit.

If the button stays grey, check that you selected an entry with a recorded definition. An installed generation can offer the button even when the source tree is unavailable. Check the status message. If the file opened but the declaration wasn't found, search the buffer for the command name. You can do the next exercise with `Ctrl+1` to enter Editor from Docs even without source.

## Two panes and one set of actions {#split}

Starting in Editor with Docs as the previous mode, press `Ctrl+Alt+V`. Docs should appear to the right. Close the drawer with `Ctrl+\` if you need width. Press `Ctrl+Alt+V` again to move Docs below Editor.

Click in the Docs filter. Look for the accent around that pane, then look up at the header. You can type into the filter while **EVAL FORM** still belongs to Editor. Keep your hands off Eval until you've checked the buffer and target.

- `Ctrl+Alt+O` moves focus between panes. Watch the border move.
- `Ctrl+4` makes Docs primary. Since it's already on screen the panes trade places. Look for **Guided Tour** and **REFRESH** in the header.
- `Ctrl+Alt+X` swaps the panes explicitly. Click in Editor and press `Ctrl+Alt+W`. The label **Close Split** means that the focused mode **stays** on screen.

Quick Split picks the previous distinct mode. With no suitable history it can open Notes and start sync. To choose explicitly, press `Ctrl+Shift+P`, keep the `>` prompt and search for `Split Right`. Pick the row naming your second mode. To compare two files in Editor, switch documents using [[workbench-tools|Buffers]]. A split gives you two different modes.

## Leave a place to return to {#stow}

With Workbench focused, press {key:toggle-super-workbench} (Super plus the grave-accent key) twice, pausing between presses. The first **stows** it. The second brings back the same work. If another window had focus the first press would have brought Workbench forward instead.

**POP OUT** invokes {cmd:pop-out-super-workbench}. The window floats across Activity switches and the drawer closes to give you room. **DOCK** invokes {cmd:dock-super-workbench}, tiles the window in the current Activity and opens the drawer.

Closing the window normally tears down live resources. Save work you need before doing that. Stowing keeps it in memory and gives you no protection against losing the session. Try [[lifetimes#rows|stowing a stopped calculation]] and see if you can still answer its question.

## Under the hood

### Which Docs did I open? {#docs}

`Ctrl+4` selects a mode. That mode has another selector inside it. **Examiner** shows live registries, **Guided Tour** opens lessons with their own buffers and evaluators, **Quick guides** shows built-in help and **Handbook** can mount a separate reader. Without a registered reader the Handbook link falls back to Quick guides. Pick **Examiner** to return to the registry buttons.

Look up {cmd:open-workbench-docs} in {file:generix/apps/workbench/workbench.lisp}. A caller can pass an existing Workbench directly. Otherwise `surface-workbench` brings the session's Workbench here. The command asks for the last registry section. `display-docs` preserves the filter unless explicitly asked to clear it. An empty Workers list might mean your command name is still in Filter.

`refresh-docs` joins two sorts of evidence under **Keymaps**. Registry rows come from `docs-rows` in {file:generix/apps/workbench/workbench-tour.lisp}. The local Workbench shortcut table lives separately in `*shortcut-rows*`. Check a surprising shortcut against the handler. A help row alone can't tell you whether a focused control receives a keystroke.

Try narrowing the filter until your selected row disappears. Both buttons above the results should turn grey. The Examiner holds onto the descriptor until the selection goes away. Source navigation asks the running definition where it came from. The Handbook asks the edition for a declaration with that kind and name. For commands and protocols it checks the Lisp package too. A newly loaded definition might have source but no passage in the published book.

### Find the registration behind a control {#registrations}

Go back to the Examiner and pick **Apps**. Filter for `lisp-workbench`. The row gives the default Activity from a {presentation:desktop-application}. Move the window to another Activity and the registration still says the same thing. A change of location belongs to the window.

Try **Settings** with `editor-font-size`. This {presentation:desktop-setting} row includes a value and who last set it. Switch to **Protocols** and replace the filter with `window-protocol`. The number beside this {presentation:desktop-protocol} counts the generic operations in {protocol:window-protocol}. Open a second window and predict what will happen to that count.

Clear the filter and choose **Workers** before and after a sandbox evaluation in [[editor#point|scratch]]. If a {presentation:worker-handle} appears, look for its PID and job count. Compare them after a second evaluation. A rising count on the same PID helps explain why a definition can still be there on the next run. The row can disappear when the worker exits.

### Following the pane {#owner}

Find {sym:workbench-split-open} and `%mount-secondary-split-pane`. The Workbench keeps a deck of mode widgets. To split, it leaves a placeholder in the deck and reparents the chosen widget under a second frame. Closing restores the widget. This is how the filter, cursor and selection can travel together. A second Editor would require another view and a decision about which view receives operations on the current document.

There are three separate answers to "where am I?" The deck index selects the primary mode and its header actions. `workbench-focused-split` records which side to keep. The UI root's focused node receives ordinary typing. The Workbench's `app-handle-key` around method gets a chance before that last step. For example, `Alt+P` can toggle the Notes sidebar even while you work in the opposite pane, because it checks **both** visible modes.

### Ask a client which side owns the header {#mode}

Follow [[agent-tools#practice|the practice connection check]] first. Attach explicitly to `P/run/generix/workbench-mcp.sock` under the printed temporary home. Confirm `wb_status.socket_path` matches before continuing.

With a trusted client connected to that practice Workbench, recreate the Editor and Docs split. Start with Editor primary. Call {mcp:wb_status} with empty arguments, then click in the Docs filter and repeat. Compare `mode`, `active_buffer_name` and `available_modes`. The first should still read `code`. The second comes from the retained Editor. Neither field tells the client where the next character will land.

To promote Docs, give {mcp:wb_ui} these arguments. The [[notes-mcp#choose|notes exchange]] shows where the arguments fit into a complete request.

```json
{"mode":"docs"}
```

Compare the previous status with the returned `mode`, now `docs`. Look for the swapped panes. Select `code` again to reverse the swap. Choose from the published modes deliberately. Entering Notes can resume sync and entering a shell can start a process.

For a narrower experiment outside Zen, read {mcp:wb_ui} with empty arguments. Record `rail_mode`, send `{"rail_mode":"slim"}` if the rail was full, then restore `full`. Leave the other fields out. The tool changes the surrounding controls. It has no operation to put a second mode beside the first. In {file:generix/apps/workbench/workbench-mcp.lisp}, compare the call to `select-mode` with the separate setters for the rail and drawer.

## System design

### What survives a missing window? {#window}

Follow {cmd:open-workbench} in {file:generix/lisp/session.lisp}. The session remembers a native window wrapper. A live wrapper can be revealed. In {file:generix/lisp/windows.lisp}, check `native-window-live-p` before treating a remembered window as a usable surface. The compositor can reuse the old slot.

{cmd:toggle-super-workbench} exploits that separation. It destroys the native window under a dynamic `*stowing*` flag, gives the old wrapper a detached entry and marks the app stowed. The `lisp-workbench` constructor can recover that app and retire the old wrapper. The next window gets the same editor, mode tree and running jobs.

If you add a tool with a background worker, put cleanup beside `close-shell` in the normal close path and decide whether work should continue while stowed. Destroying a surface happens on both paths. Saving a file, stopping a job and dropping a view each have a different lifetime. [[editor|Next, make a buffer you can safely change.]]
