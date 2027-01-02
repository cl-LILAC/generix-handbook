<!-- Generated from pages/ by make preview. Edit the chapter sources. -->

# Working in the live desktop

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

Look up a command, open its definition and follow the next keystroke to the right pane. Before saving anything, find out which copy you have. Each chapter begins at the controls. **Under the hood** follows the Lisp. **System design** asks where the behavior belongs.

[Download the searchable offline edition](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/handbook.html) · [Setup and verification](../CONTRIBUTING.md)

## Contents

1. [Put a command beside its source](#chapter-workbench) — Trace Docs to its own definition, arrange two panes and take them to another Activity.
2. [Teach Lisp a function, then take it away](#chapter-tour) — Run a lesson twice, resume a calculation and discover what Revert can undo.
3. [Which expression did I run?](#chapter-editor) — Edit a scratch buffer, evaluate a form and follow a Lisp call into the running system.
4. [A prompt with two interpreters](#chapter-repl) — See which lines reach Lisp or a shell and carry a live object back to the Editor.
5. [What will Save do to this note?](#chapter-notes) — Trace a local page and a Switchyard draft from the same editor to different stores.
6. [Which Lamp did the agent read?](#chapter-notes-mcp) — Distinguish an open buffer from saved text and a remote note before proposing an edit.
7. [Find your place in a project](#chapter-workbench-tools) — Find the right copy of a file, pin a command and predict what will survive a restart.
8. [Inspect a repository without losing your branch](#chapter-git) — Follow the active checkout, pin a repository or browse disk, and stage hunks safely.
9. [Explore repository architecture and live image state](#chapter-code-insight) — Map ~/Repos to symbols with 2D Blueprints, 4 Lenses, live SBCL, and SIDE2 agy.
10. [Find the manual for a running program](#chapter-manual-search) — Start with a utility name and find its flags, owner and recovery procedure.
11. [What crossed the pipe?](#chapter-glish) — Count arguments, then insert cat into a Lisp pipeline to see where numbers become text.
12. [What survives a glish subshell?](#chapter-shell-state) — Change a directory, an export and a Lisp value. Find out what reaches the next tab.
13. [Which tab can resume my job?](#chapter-jobs) — Stop a reader mid-conversation. Find the shell that can give it the keyboard again.
14. [Predict two pixels before pressing Compile](#chapter-shaders) — Read a fragment shader, test it on two pixels and see what Apply Backdrop shares.

---

<a id="chapter-workbench"></a>

## 01 · Put a command beside its source

> **Needs review.** Last checked against 2026-12-22 generix@94c8290. This preview uses different or uncommitted sources.

Ask the [Generix Super-Workbench](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L3718) how it opens its own documentation. We'll leave the running command's description on one side and the Lisp that registered it on the other. You'll be able to leave the desk, return and continue reading at the same place.

<a id="chapter-workbench-examiner"></a>

### Follow the command

![The filter leaves one command. Its documentation and the Open Source button come from the running Workbench.](../examples/figures/examiner.png)

*Examiner. The filter leaves one command. Its documentation and the Open Source button come from the running Workbench.*

![The reference identifies the package and the accepted argument. Read in context takes you to a chapter that uses this command.](../examples/figures/declaration.png)

*Handbook. The reference identifies the package and the accepted argument. Read in context takes you to a chapter that uses this command.*

**On a connected desktop**, opening Workbench can connect to the local SIDE2 service and load saved hosts. Its [rail badge](SESSIONS.md#chapter-side2-views) can be active before you've visited that pane. The [practice desktop](DESKTOP.md#chapter-inside-generix-practice) turns off automatic SIDE2 connections and starts without saved hosts. Leave the connection controls alone for this exercise.

Press [`UNBOUND`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1411). The strip on the left, the **rail**, chooses a mode for the large central area. Some modes, such as [Git Workbench](#chapter-git) and [LispAmp](APPS.md#chapter-lispamp-dock), have editors or workflows of their own. The legacy [REPL](#chapter-repl) button is hidden from the rail by default (`:workbench-show-repl-in-rail` is `nil`) and reappears temporarily whenever you enter it with `Ctrl+2`. The **drawer** on the right can follow what you're examining across changes of mode. If two modes are already visible, click inside the one to keep and press `Ctrl+Alt+W` to work in a single pane.

1. Press [`Super+d`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2237). This goes directly to the **Examiner** inside [`Docs`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L3370). Select **Commands** and replace any text in **Filter** with `open-workbench-docs`. Leave out package prefixes. The search checks for a substring anywhere in the displayed columns and ignores case.
2. Left-click the command row. Read the description in Inspector. You've selected a [`desktop-command`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L763) descriptor, a Lisp object with a name, documentation and information about its implementation. Middle-click has a side effect here. It splices a reference into your Editor buffer.
3. Click **HANDBOOK** beside **OPEN SOURCE**. You should see the published command in this Workbench. **Read in context** leads back to the passage about opening Docs. Use the [Handbook in a separate window](DESKTOP.md#chapter-first-steps-handbook) if you want to keep both pages visible. Press [`Super+d`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2237) and select the row again.
4. Click **OPEN SOURCE**. In a source checkout look for `(define-command open-workbench-docs` in `workbench.lisp`. Find the call to `display-docs`. Its second argument explains why the shortcut can take you straight back to **Commands** on a subsequent visit.

If the button stays grey, check that you selected an entry with a recorded definition. An installed generation can offer the button even when the source tree is unavailable. Check the status message. If the file opened but the declaration wasn't found, search the buffer for the command name. You can do the next exercise with `Ctrl+1` to enter Editor from Docs even without source.

<a id="chapter-workbench-split"></a>

### Two panes and one set of actions

![Read down from the highlighted definition at left to (display-docs app (docs-section app)). The right pane still has the same filter.](../examples/figures/workbench-split.png)

*Find the call. Read down from the highlighted definition at left to (display-docs app (docs-section app)). The right pane still has the same filter.*

Starting in Editor with Docs as the previous mode, press `Ctrl+Alt+V`. Docs should appear to the right. Close the drawer with `Ctrl+\` if you need width. Press `Ctrl+Alt+V` again to move Docs below Editor.

Click in the Docs filter. Look for the accent around that pane, then look up at the header. You can type into the filter while **EVAL FORM** still belongs to Editor. Keep your hands off Eval until you've checked the buffer and target.

- `Ctrl+Alt+O` moves focus between panes. Watch the border move.
- `Ctrl+4` makes Docs primary. Since it's already on screen the panes trade places. Look for **Guided Tour** and **REFRESH** in the header.
- `Ctrl+Alt+X` swaps the panes explicitly. Click in Editor and press `Ctrl+Alt+W`. The label **Close Split** means that the focused mode **stays** on screen.

Quick Split picks the previous distinct mode. With no suitable history it can open Notes and start sync. To choose explicitly, press `Ctrl+Shift+P`, keep the `>` prompt and search for `Split Right`. Pick the row naming your second mode. To compare two files in Editor, switch documents using [Buffers](#chapter-workbench-tools). A split gives you two different modes.

<a id="chapter-workbench-stow"></a>

### Leave a place to return to

With Workbench focused, press [`` Super+` ``](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2951) (Super plus the grave-accent key) twice, pausing between presses. The first **stows** it. The second brings back the same work. If another window had focus the first press would have brought Workbench forward instead.

**POP OUT** invokes [`pop-out-super-workbench`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2940). The window floats across Activity switches and the drawer closes to give you room. **DOCK** invokes [`dock-super-workbench`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2943), tiles the window in the current Activity and opens the drawer.

Closing the window normally tears down live resources. Save work you need before doing that. Stowing keeps it in memory and gives you no protection against losing the session. Try [stowing a stopped calculation](BUILD.md#chapter-lifetimes-rows) and see if you can still answer its question.

### Under the hood

<a id="chapter-workbench-docs"></a>

#### Which Docs did I open?

`Ctrl+4` selects a mode. That mode has another selector inside it. **Examiner** shows live registries, **Guided Tour** opens lessons with their own buffers and evaluators, **Quick guides** shows built-in help and **Handbook** can mount a separate reader. Without a registered reader the Handbook link falls back to Quick guides. Pick **Examiner** to return to the registry buttons.

Look up [`open-workbench-docs`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2237) in [`generix/apps/workbench/workbench.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp). A caller can pass an existing Workbench directly. Otherwise `surface-workbench` brings the session's Workbench here. The command asks for the last registry section. `display-docs` preserves the filter unless explicitly asked to clear it. An empty Workers list might mean your command name is still in Filter.

`refresh-docs` joins two sorts of evidence under **Keymaps**. Registry rows come from `docs-rows` in [`generix/apps/workbench/workbench-tour.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-tour.lisp). The local Workbench shortcut table lives separately in `*shortcut-rows*`. Check a surprising shortcut against the handler. A help row alone can't tell you whether a focused control receives a keystroke.

Try narrowing the filter until your selected row disappears. Both buttons above the results should turn grey. The Examiner holds onto the descriptor until the selection goes away. Source navigation asks the running definition where it came from. The Handbook asks the edition for a declaration with that kind and name. For commands and protocols it checks the Lisp package too. A newly loaded definition might have source but no passage in the published book.

<a id="chapter-workbench-registrations"></a>

#### Find the registration behind a control

Go back to the Examiner and pick **Apps**. Filter for `lisp-workbench`. The row gives the default Activity from a [`desktop-application`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L751). Move the window to another Activity and the registration still says the same thing. A change of location belongs to the window.

Try **Settings** with `editor-font-size`. This [`desktop-setting`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L757) row includes a value and who last set it. Switch to **Protocols** and replace the filter with `window-protocol`. The number beside this [`desktop-protocol`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L760) counts the generic operations in [`window-protocol`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L7). Open a second window and predict what will happen to that count.

Clear the filter and choose **Workers** before and after a sandbox evaluation in [scratch](#chapter-editor-point). If a [`worker-handle`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L766) appears, look for its PID and job count. Compare them after a second evaluation. A rising count on the same PID helps explain why a definition can still be there on the next run. The row can disappear when the worker exits.

<a id="chapter-workbench-owner"></a>

#### Following the pane

Find [`workbench-split-open`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L982) and `%mount-secondary-split-pane`. The Workbench keeps a deck of mode widgets. To split, it leaves a placeholder in the deck and reparents the chosen widget under a second frame. Closing restores the widget. This is how the filter, cursor and selection can travel together. A second Editor would require another view and a decision about which view receives operations on the current document.

There are three separate answers to "where am I?" The deck index selects the primary mode and its header actions. `workbench-focused-split` records which side to keep. The UI root's focused node receives ordinary typing. The Workbench's `app-handle-key` around method gets a chance before that last step. For example, `Alt+P` can toggle the Notes sidebar even while you work in the opposite pane, because it checks **both** visible modes.

<a id="chapter-workbench-mode"></a>

#### Ask a client which side owns the header

Follow [the practice connection check](SESSIONS.md#chapter-agent-tools-practice) first. Attach explicitly to `P/run/generix/workbench-mcp.sock` under the printed temporary home. Confirm `wb_status.socket_path` matches before continuing.

With a trusted client connected to that practice Workbench, recreate the Editor and Docs split. Start with Editor primary. Call [`wb_status`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L568) with empty arguments, then click in the Docs filter and repeat. Compare `mode`, `active_buffer_name` and `available_modes`. The first should still read `code`. The second comes from the retained Editor. Neither field tells the client where the next character will land.

To promote Docs, give [`wb_ui`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L647) these arguments. The [notes exchange](#chapter-notes-mcp-choose) shows where the arguments fit into a complete request.

```json
{"mode":"docs"}
```

Compare the previous status with the returned `mode`, now `docs`. Look for the swapped panes. Select `code` again to reverse the swap. Choose from the published modes deliberately. Entering Notes can resume sync and entering a shell can start a process.

For a narrower experiment outside Zen, read [`wb_ui`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L647) with empty arguments. Record `rail_mode`, send `{"rail_mode":"slim"}` if the rail was full, then restore `full`. Leave the other fields out. The tool changes the surrounding controls. It has no operation to put a second mode beside the first. In [`generix/apps/workbench/workbench-mcp.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp), compare the call to `select-mode` with the separate setters for the rail and drawer.

### System design

<a id="chapter-workbench-window"></a>

#### What survives a missing window?

Follow [`open-workbench`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1411) in [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp). The session remembers a native window wrapper. A live wrapper can be revealed. In [`generix/lisp/windows.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp), check `native-window-live-p` before treating a remembered window as a usable surface. The compositor can reuse the old slot.

[`toggle-super-workbench`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2951) exploits that separation. It destroys the native window under a dynamic `*stowing*` flag, gives the old wrapper a detached entry and marks the app stowed. The `lisp-workbench` constructor can recover that app and retire the old wrapper. The next window gets the same editor, mode tree and running jobs.

If you add a tool with a background worker, put cleanup beside `close-shell` in the normal close path and decide whether work should continue while stowed. Destroying a surface happens on both paths. Saving a file, stopping a job and dropping a view each have a different lifetime. [Next, make a buffer you can safely change.](#chapter-editor)

[Back to contents](#contents)

---

<a id="chapter-tour"></a>

## 02 · Teach Lisp a function, then take it away

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

A lesson can remember a function after you've erased every line of its definition. It can also forget the function while every line is still on screen. Let's make both happen.

<a id="chapter-tour-start"></a>

### Start with a prediction

Open Docs with [`Super+d`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2237). Inside the [practice window](DESKTOP.md#chapter-inside-generix-outer), use **λ → Meta-Run...** and `>open-workbench-docs`. Click **Guided Tour** in the Docs header. The table says where each lesson normally runs. Begin with **Sandbox**. Review the code first. The worker runs with your file access and can retain definitions between attempts. Leave **Live** until you've read what the example does. Live forms run in the desktop itself and you can edit all the examples.

Choose [`Your first form`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-tour.lisp#L16). The lesson opens in Editor. Look for **Tour 1/8** above the code. Use **RUN SANDBOX** on that strip. The whole lesson runs, wherever the cursor is.

In `(+ 20 22)` the first item names a function. Lisp evaluates the arguments, then calls the function with those values. Expect a result below the line, **42**. Click in the text. If the mode says **NORMAL**, press `i` for Insert. Change `22` to `23` and run again. The result should be **43**. Click **REVERT**. Read the text again. On this card it goes back to `(+ 20 22)`.

Press `Ctrl+4` to go back to Docs. If you see the table, choose the next row directly. The **Guided Tour** button toggles back to the Examiner when you're already in the Tour. Returning to a lesson in this Workbench brings back its buffer, including your edits.

<a id="chapter-tour-square"></a>

### Separate text from a definition

Choose [`Teach Lisp a function`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-tour.lisp#L19). Read it as two instructions.

```lisp
(defun square (n) (* n n))
(mapcar #'square '(1 2 3 4))
```

The first gives the function a name and one parameter. Calling `(square 3)` binds `n` to 3 for that call. The second passes the function itself, `#'square`, to `mapcar`. The quote on the list tells Lisp to use the numbers as data. Without it Lisp would try to treat the first number as an operator.

1. Click **RUN SANDBOX**. The last form supplies the displayed value. You should see `(1 4 9 16)`. Try changing the last input to `-5`. Predict the last output before running both forms again.
2. Replace **both** lines with the probe below. Run it on the same card. You took away the text and the sandbox still answers `T`.
3. Click **REVERT**. Check that the probe is still on screen. Run it again. Expect `NIL`. This card starts a fresh sandbox on the next run. To teach it again, put the two lines above back in the buffer and run them.

```lisp
(not (null (fboundp 'square)))
```

The quote gives `fboundp` a name to look up. The two outer calls turn any non-nil answer into `T`. For a further check, run both original lines again. Leave the definition visible, click **REVERT** and put the cursor inside the second form. Check the Editor header says **SANDBOX** and click **EVAL FORM**. Only the call runs. If the Debugger opens on an undefined function, choose **ABORT** or **CANCEL** and run the whole lesson again.

<a id="chapter-tour-restart"></a>

### Supply a missing argument

Choose [`Resume a stopped calculation`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-tour.lisp#L31). Look for the outer multiplication by 2. The inner expression deliberately signals an error. The `restart-case` around it offers a way to supply the missing factor.

Click **RUN SANDBOX**. In the Debugger drawer type `21` into **USE-VALUE argument** first. Then click **USE-VALUE / Supply the missing factor**. Execution resumes inside that multiplication and the result is **42**. Repeat with `-3` for **-6**.

Enter one literal. If you type `(+ 20 1)`, the argument is a list. Trying to multiply by that list can stop you again. Use **CANCEL** to abandon a stuck job, then run afresh. Cancelling a sandbox job can cost you that worker's definitions.

<a id="chapter-tour-objects"></a>

### Read the desktop without invoking a command

The next two stock forms read the live registries. Check the text if you've visited these cards before. **REVERT** on either restores the supplied text. Any side effects introduced by your own edits are yours to undo.

Choose [`Inspect a live command`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-tour.lisp#L23) and click **RUN LIVE**. The quoted name designates [`open-editor`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1496). The form asks for its description. Right-click the result to open Inspector. Click **NAME**, use **Back**, then inspect **FUNCTION**. You can find the implementation without opening another editor. Middle-clicking a live result inserts a handle into your code, so stick to right-click for inspection.

Now choose [`Follow a live keybinding`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-tour.lisp#L38). Before **RUN LIVE**, look for `let`. It gives the name `binding` to the first value from a key lookup. The command lookup uses that name inside the body.

```lisp
(let ((binding (generix.protocol:lookup-key :global-wm #x40 #x65)))
  (generix.protocol:find-command binding))
```

Here `#x` introduces hexadecimal. The modifier mask `40` means Super and the keysym `65` means lowercase e. Inspect **NAME** again. On the stock desktop expect `OPEN-WORKBENCH`. Your bindings can differ. Even `NIL` is possible if the lookup yields no registered command. Click **?** in the header and check **Keymaps** for the chord. The registry also knows the optional argument, which this single-variable `let` drops.

<a id="chapter-tour-effects"></a>

### Three cards that change the desktop

You can rehearse all three by reading the forms and predicting the next value without pressing Run. For a hands-on trial use a disposable session with private configuration. A nested window can still share your settings files. Try one card at a time, wait for completion and **REVERT** before going on.

**A setting.** [`Change the window gap`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-tour.lisp#L26) queues a function using `lambda`. Inside it, `setf` writes 20 to [`window-gap`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L773). Record the old value first. Both **RUN LIVE** and **REVERT** can trigger settings autosave. Revert writes back the value captured before the first live submission, even if you adjusted the gap elsewhere in between. Closing Workbench leaves a completed gap change in place.

**A preview.** [`Try two desktop themes`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-tour.lisp#L35) switches [`active-theme`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/theme.lisp#L1769) to Genera BeOS, or to Amiga Workbench if Genera BeOS is already active. Run twice to see both. Revert restores the original theme and [`backdrop-pattern`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/theme.lisp#L1813) only if the last preview theme is still active and the Tour is still its recorded author. A separate backdrop edit alone can be overwritten. The preview suppresses its own autosave. Another settings export during the preview can capture it.

**A rule.** [`Route a window to an Activity`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-tour.lisp#L42) creates a tiled Activity and registers a real rule for app IDs containing `tour.notebook`. It tests the match with a string. No demo window opens. Inspect **CAR** for the Activity and **CDR**, then **CAR**, for the list of matching rules. Running again reuses the Activity. Leave it empty and inactive and revert immediately. Activity creation and deletion can save configuration.

Revert removes an unchanged example rule. It keeps an Activity that's active, renamed, occupied, still referenced by a rule or changed to another layout. An ordinary Workbench close also attempts to release theme and Activity previews. [Stowing](#chapter-workbench-stow) keeps the Workbench alive. The rule matching and Activity save calls are in [session.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp).

### Under the hood

<a id="chapter-tour-targets"></a>

#### Follow the two Run paths

In [workbench.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp), [`select-card`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2388) pairs a card with a lesson. Each lesson has its own editor buffer and evaluator. Switching cards changes the selected target. Returning via **Buffers** can leave a target selected from another card. Check the header before using a shortcut.

The lesson buttons call [`run-lesson`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-tour.lisp#L168) with an explicit target. The Editor's **EVAL FORM** and **EVAL BUFFER** use the current target and find the lesson by its buffer. Both paths meet in [`submit-lesson-source`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-tour.lisp#L153). Only the arithmetic lesson offers both targets. If the status says **Use RUN SANDBOX for this lesson**, nothing started. Use that button for the entire lesson or switch the header to **SANDBOX** for one form. Moving text to [a scratch buffer](#chapter-editor) leaves the lesson's restrictions and Revert behavior behind.

In [the evaluator](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-eval.lisp), the sandbox uses a separate worker process. LIVE uses a thread in the running image. A debugger stop identifies the job, the stop within it and a restart index. [`resume-job`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-eval.lisp#L196) checks those identifiers. The decision returns to the waiting evaluation, where [the worker code](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/worker.lisp) can invoke the actual restart on its original stack. A click left over from a previous stop cannot resume a later one.

<a id="chapter-tour-results"></a>

#### Where did the answer go?

[`workbench-sync`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L3623) observes the active job on the desktop thread. A stopped job opens Debugger. A successful one reaches [`remember-result`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2457). Check **Output** in the drawer if you typed before the answer arrived. Output can show the value even when the submitted buffer revision is too old for an inline result.

Try the original sum once on each target. Inspect both results. The sandbox sends printed text and Workbench wraps it in a worker result object. LIVE keeps the number itself. The identical-looking answers lead to different objects, which is why the command lesson uses LIVE.

### System design

<a id="chapter-tour-queue"></a>

#### When has the change happened?

The window-gap form returns a receipt from [`queue-desktop-command`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-eval.lisp#L248). The evaluator can finish successfully with the function still queued. Workbench drains queued commands on the desktop thread and does a final drain when collecting completion. The setting setter can then notify the layout handler and the save hook. The chip alone cannot tell you whether a file was written. For the save path, follow `*setting-change-hook*` in [settings.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp). The exporter writes the values of all registered settings. That explains how an unrelated save could capture a theme preview.

The theme and Activity examples need the actual objects to inspect. Find `on-lesson-desktop` in [workbench-tour.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-tour.lisp). It queues a function and makes the evaluator thread wait. The desktop thread runs the change, records the result or fault and signals the waiter. This is why copying the theme form to a REPL loses something important. The helper needs the lesson that owns the preview.

To design another lesson, start with the question the square example answered. What must disappear when I press Revert, and what must stay? Read [`revert-lesson`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-tour.lisp#L173) beside `close-lesson`. A text replacement, a fresh process and a conditional change to shared desktop state each need different evidence. For a shared change, decide how you'll recognize someone else's later edit before offering to restore the old value.

[Back to contents](#contents)

---

<a id="chapter-editor"></a>

## 03 · Which expression did I run?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

Put the cursor on `+` in `(* 2 (+ 3 4))`. Will Eval give you 7 or 14? There's a second question hiding here. Does that answer depend on what you've highlighted?

<a id="chapter-editor-point"></a>

### An experiment in scratch

Use forms you trust. **SANDBOX** runs in another SBCL process with your file access. It can remember earlier definitions. [Compare process IDs](DESKTOP.md#chapter-live-lisp-processes) if you're unsure which Lisp ran the last form.

1. Press `Ctrl+1` in Workbench for [`Editor`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L3364). Press `Ctrl+Shift+P`. Leave the `>` prefix in place, type `New Scratch Buffer` and press Enter on that command. Check for a fresh empty Editor and the **SANDBOX** target. Click **LIVE** to switch it back to **SANDBOX** if needed.
2. Click in the text area. Look for **INSERT**. If it says **NORMAL**, press `i`. Enter these two lines.

```lisp
(* 2 (+ 3 4))
(- 100 1)
```

3. Click inside the sum, then press `Ctrl+Enter`. Expect **14**. Select only the sum by dragging within that line and repeat. The cursor is still inside the same top-level form. Now click inside the subtraction and evaluate again for **99**.

**EVAL FORM** finds the enclosing top-level expression at point, the cursor position. Selecting a fragment won't fence off other operations in that form. **EVAL BUFFER** (`Ctrl+Shift+Enter`) submits both expressions in order. With unfamiliar code, copy the complete expression you intend to run into fresh scratch and review it there.

Click in the first line in Insert and press `Ctrl+E` then `Ctrl+U`. The line's text disappears. `Ctrl+Y` brings the killed text back. This pair uses an editor register. `Ctrl+V` pastes from the desktop clipboard.

<a id="chapter-editor-styles"></a>

### Moving between styles

Press Escape to enter Normal. Try `gg` for the top, `j` to move down a logical line and `0` for the start of that line. With wrapping enabled, compare `k` with the Up arrow. The arrow moves one displayed row. `/100` then Enter searches for the number. Press `i` to resume inserting. Use Escape to dismiss an unfinished search or colon command first.

An ordinary Workbench text view starts in Insert and can retain its mode when you change documents. Look at the badge if letters move the cursor or `:` appears in your text. In Insert, `Ctrl+A` goes to line start and `Alt+F` moves forward a word. `Ctrl+C` and `Ctrl+X` are clipboard commands here. Use `Ctrl+Enter` for evaluation even if you're used to a two-stroke SLIME chord.

You can leave these expressions in scratch. [The live object experiment](#chapter-repl) starts in an empty buffer of its own.

<a id="chapter-editor-save-as"></a>

### Give scratch a file

A scratch buffer lives in memory. Pick an unused filename in a directory you can write to. Press Escape to enter Normal mode, type `:w ` and the **absolute** path, then Return. The title changes. Edit a line, press `Ctrl+S` and check that file from outside Workbench. The new path is now the file you're editing.

Repeat the experiment from a file you opened in [Open File](#chapter-workbench-tools). Call it A. Change the first word and use `:write` with a new **absolute** filename B. A relative name follows Lisp’s working directory, even after **Set Workspace Root**. In the practice run a relative name can land in the temporary home and disappear on exit. Read both files. A still has the old word. B has the edit. Another `:w` with no name writes B. With a name, the destination must be new. A refusal keeps the current file and your edits. The embedded file preview and Notes reject alternate paths.

One more test on a disposable B. Change a word there in another program and try `Ctrl+S` in Workbench after making a different edit. Even a change the same length as the old word can trigger **File changed on disk**. Use `:w` with a third, unused absolute path to preserve your buffer before comparing. `Ctrl+Shift+S` deliberately replaces an externally changed local file. See [Notes](#chapter-notes-conflict) for the different rule on remote data.

<a id="chapter-editor-pickers"></a>

### Switch buffers or open a workspace file

Press [`Super+Ctrl+b`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-meta-run.lisp#L35) or run [`switch-workbench-buffer`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-meta-run.lisp#L35) in Meta-Run. Type part of the name or path. An asterisk marks unsaved changes. If two buffers have the same name, use a few letters of the directory to narrow the list. Press Tab or an arrow key to select a row and Enter to focus Editor. Escape cancels. This also works when Workbench is stowed.

Press [`Super+Ctrl+s`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-meta-run.lisp#L173) (also bound to `Super+Ctrl+P`) or run [`find-workbench-file`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-meta-run.lisp#L173) to fuzzy-find files across the current workspace and any configured `:atlas-folders`. You can type while it scans. The list includes up to 1,500 regular workspace files (plus up to 512 per Atlas folder) and skips links, version control directories, common build artifacts and simple directory or wildcard rules from local `.gitignore` files. Choose a UTF-8 text file up to 2 MiB; if it's already open, you return to the existing buffer with your edits intact. If nothing matches your query, pressing Enter on a valid path opens an empty Editor buffer targeting that path (written directly on `Ctrl+S`), while a non-path query opens an untitled buffer that surfaces the inline **Save As** bar when you press `Ctrl+S`.

If the directory is wrong, open a file in the desired directory in Workbench and choose **Set Workspace Root** in its command menu. Repeat with a file from the old directory to switch back.

Follow a [local Markdown link](SESSIONS.md#chapter-side2-markdown) such as `README.md:8:2` from SIDE2. [`open-file-at-line`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L3010) uses one-based lines and columns. A column past the last character lands at the end of that line. An already open file keeps its buffer, including unsaved changes. A remote preview has no local document to save.

<a id="chapter-editor-completion"></a>

### Autocompletion and hover documentation

Typing an identifier or keyword in Insert mode automatically opens a floating two-pane completion popup anchored to the cursor (wide views place the candidate list and documentation side by side; narrow embedded views stack them vertically). Press `Ctrl+Space` at any time in Insert mode to trigger or refresh completions manually.

- Move through matches with `Tab` / `Shift+Tab`, `Down` / `Up`, or `Ctrl+N` / `Ctrl+P`, or click a row with the pointer.
- Press `Enter` or `Ctrl+Y` (or click the highlighted row) to accept the selected completion as one undoable edit.
- Scroll long docstrings in the documentation pane with `Ctrl+D` / `Ctrl+U` or `PageDown` / `PageUp`.
- Press `Esc` or `Ctrl+E` to dismiss the popup while staying in Insert mode. A second `Esc` returns to Normal mode.
- In Normal mode, place the cursor on any symbol and press `K` to open a compact hover documentation card showing its signature and docstring (`j`/`k` scroll, `Esc` or `q` close).

For Common Lisp buffers, completions combine symbols from the buffer's package (and any packages configured by the host view) with definitions written directly in the current buffer—including newly written `defun`, `defmacro`, `defclass`, `defstruct`, `defvar`, and custom `def*` forms together with their docstrings. Typing `:` inside a call expression inspects the enclosing operator's `&key` parameters (from either the live image or a buffer-local definition) and offers keyword names with their defaults. For non-Lisp files with an attached language server (`[LSP]` in the IDE drawer), Workbench queries `textDocument/completion` and `textDocument/hover` asynchronously through the same popup.

<a id="chapter-editor-jump"></a>

### Follow a call and come back

In a source checkout, revisit [the Docs command](#chapter-workbench-examiner) and open its source. Click in the name `display-docs` in the command body. Press `Alt+.` and look for the function definition. `Alt+,` returns to the saved line and column of the caller. Try `Ctrl+Shift+O` in Editor for an outline of definitions in this file.

A name written into a buffer doesn't by itself make a definition available to the running image. If the jump misses, check the symbol, package and whether that version is loaded. For text you haven't loaded, try `Ctrl+P` and type `@` followed by part of the name to search the current buffer. Cancel with Escape.

### Under the hood

<a id="chapter-editor-lookup"></a>

#### Try a lookup

Make an unsaved edit and switch away. Predict whether searching for the same file by path will replace the buffer. In the Listener, evaluate `(generix.workbench:workbench-workspace-root)` to check the search scope. Reopen the path with [`Super+Ctrl+s`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-meta-run.lisp#L173) and look for your edit. In [`generix/apps/workbench/workbench-meta-run.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-meta-run.lisp), follow the pathname check before and after the worker reads the file.

<a id="chapter-editor-submission"></a>

#### What the evaluator receives

Start at [`workbench-evaluate`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2408) in [`generix/apps/workbench/workbench.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp). The Workbench gets the buffer from its retained Editor view. It rescans up to the first 30 lines for a simple `(in-package ` prefix after leading spaces or tabs. This is a text heuristic with a `CL-USER` fallback. Put the declaration on its own line near the top or qualify symbols explicitly.

[`buffer-form-at-point`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/editor.lisp#L2038) in [`generix/lisp/editor.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/editor.lisp) returns source text and the first and last lines. It uses the Lisp reader with reading suppressed and reader evaluation disabled to find boundaries. A large buffer allows a local scan with a full scan on ambiguity. Whitespace can resolve to a nearby form. Click inside the intended expression.

The Workbench submits that text with the current revision. A Guided Tour buffer has its own lesson evaluator. The Workbench still checks one active job slot before submission. If you get **Evaluation in progress**, check the Debugger drawer for a stopped job before submitting again.

Try changing a line while a slow evaluation is under way. `remember-result` logs the completed value to Output but attaches an inline chip only for a matching revision. Undoing an edit restores text, so evaluate the restored form again for a current result. A missing chip says little about whether side effects occurred.

<a id="chapter-editor-views"></a>

#### Two editors and one long line

Try `>open-editor` in Meta-Run. The [`open-editor`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1496) command finds a standalone [Lisp Editor](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/editor.lisp#L3705). Look at its list of buffers. The scratch buffer you made in Workbench belongs to the other window. If you open the same file in both places, check which copy is newer before saving.

Find `editor-core` in [`generix/lisp/editor.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/editor.lisp). Both the standalone app and the Workbench's `ui-code-view` inherit cursor movement and display preferences from this class. To see one shared decision, look for **Soft Line Wrap** in **Editor & Notes** under [`Settings`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-settings.lisp#L1038) (`Ctrl+7`). Read [`editor-line-wrap`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/editor.lisp#L916) before and after toggling it. A long line breaks across rows without acquiring any newlines. Restore the original value. This is a desktop setting and can be saved as soon as you change it.

Font size follows a different rule. In [`generix/apps/workbench/workbench-settings.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-settings.lisp), compare the `:code` and `:notes` branches of `workbench-set-font-size`. Setting Editor size there updates both its view and [`editor-font-size`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/editor.lisp#L926). Adjusting Notes changes its view. Each view can keep a local override, including one restored with Workbench state. `editor-effective-font-size` consults that override before it falls back to the desktop value. To diagnose two sizes, compare the views before changing the default again.

Follow [the practice connection check](SESSIONS.md#chapter-agent-tools-practice) first. Attach explicitly to `P/run/generix/workbench-mcp.sock` under the printed temporary home. Confirm `wb_status.socket_path` matches before continuing.

To diagnose a size difference from an attached client, call [`wb_ui`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L647) with `{}` and compare `fonts.code` and `fonts.notes`. With permission to change a practice profile, send only `{"fonts":{"notes":16}}`, then restore the recorded pixel size. This restores the appearance and can leave a local override. The tool checks the requested sizes together before applying them. Avoid `scale_all` for this test. It sets an absolute pixel size across several controls, including the desktop UI and SIDE2 terminal. A second call with a single size can't restore a mix of earlier values.

Try `(list ")")` in the standalone editor. Put point on the opening parenthesis, then on the closing one inside the string. Only the final parenthesis closes the list. When the editor redraws, `find-matching-paren` in [`generix/lisp/lisp-structural.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/lisp-structural.lisp) can skip parsing at an ordinary letter or the end of a line. At a parenthesis it needs the surrounding Lisp syntax to decide what counts.

Change the wrap width, then repaint without typing. In [`generix/lisp/editor.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/editor.lisp), `editor-paint-rows` lets each view reuse its visible rows and line numbers until the buffer, scroll position or wrapping changes. Mouse-wheel scrolling in both standalone [Lisp Editor](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/editor.lisp#L3705) and Workbench's `ui-code-view` scrolls freely past the cursor without snapping back on repaint, accumulates fractional smooth-scroll deltas, and invalidates only the editor's damage rectangle (zero full-root layout passes). Workbench and the embedded preview in [`generix/lisp/editor-view.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/editor-view.lisp) draw [ranges of the original lines](BUILD.md#chapter-ui-toolkit-pixels). Look in [`generix/tests/test-perf-editor.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-perf-editor.lisp) for the cost of repeating those paints.

<a id="chapter-editor-margin"></a>

#### Read the margin without running the buffer

Make another scratch buffer and type this line. Leave the evaluation target alone.

```lisp
(cl:mapcar #'cl:1+ '(2 3))
```

Place the cursor inside `mapcar` and open **Margin** with `Ctrl+Alt+M` or **Toggle Semantic Marginalia** in the Workbench palette. Look for **SYMBOL UNDER CURSOR**, **FUNCTION** and **COMMON-LISP**. Move the cursor to the first column. **BUFFER & FILE** counts the line from 1 and the column from 0. Move back into the name. If the card seems stuck, move the mouse out of the drawer.

Try **Inspect Symbol**. Expect the symbol in the Workbench Inspector. This is the same destination as [`open-workbench-inspector`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L3002) with a supplied object. The nearby **Eval Buffer** chip runs the entire buffer. Even with **SANDBOX** selected, the margin takes its symbol information from the desktop image. A function defined only inside a worker can run successfully there and remain unresolved here.

Reopen Margin and try a different inspection path. Arm one-shot inspection with [`Super+?`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1286). Press Escape to practise cancelling it. Arm it again, release the modifiers and left-click the `mapcar` chip. Look for the separate Inspector opened by [`open-inspector`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1647). If you encounter [`toggle-probe-mode`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1292) in older instructions, it calls the same one-shot toggle. Calling both in succession disarms it. Follow `inspect-at-point` in [`generix/lisp/session-input.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp) to see how the desktop intercepts the press and asks the widget for its object.

Follow [`toggle-semantic-marginalia`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-marginalia.lisp#L784) into [`generix/apps/workbench/workbench-marginalia.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-marginalia.lisp). In Editor, `%marginalia-signature-values` tracks the buffer, revision, cursor, modified flag and evaluation target. `refresh-marginalia-pane` can skip an unchanged card or defer a rebuild while you're pointing into it. Otherwise a button could disappear between press and release. With Margin selected, the toggle closes the drawer.

<a id="chapter-editor-completion-internals"></a>

#### Completion providers and zero-allocation popup caching

The completion popup lives in [`generix/lisp/editor-completion.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/editor-completion.lisp) on `editor-core`, so both Workbench's `ui-code-view` and standalone embedded `ui-editor-view` widgets share the same renderer, ranking, and key handling. Candidates use a lazy `completion-candidate` struct: ranking runs across symbol names first, and `sb-introspect:function-lambda-list` plus `documentation` are resolved only when a candidate is selected or rendered.

Hosts attach one or more `completion-provider` instances via `editor-completion-providers`:

- `make-lisp-completion-provider` inspects live SBCL packages, parses top-level buffer definitions via `scan-buffer-definitions` without invoking `cl:read` or interning symbols, skips string literals and comments, and extracts `&key` defaults for enclosing calls.
- `make-callback-completion-provider` bridges asynchronous backends. In [`generix/apps/workbench/workbench-ide.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-ide.lisp), `ide-make-lsp-completion-provider` and `ide-install-completion-providers` connect it to `lsp-request-completion` and `lsp-request-hover` in [`generix/lisp/lsp-client.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/lsp-client.lisp). Each trigger increments a generation counter on the popup state so late LSP responses after typing or dismissal are discarded safely.

`render-editor-completion` caches all formatted ASCII row labels, badges, wrapped signatures, and wrapped docstring lines on the popup state and rebuilds them only when selection, scroll offset, or viewport width changes. Steady-state repaints allocate 0 B whether the popup is closed or open (verified in [`generix/tests/test-editor-completion.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-editor-completion.lisp)).

<a id="chapter-editor-keys"></a>

#### Where a key went

If the desktop passed the key to Workbench, trace the enclosing app before looking up the editor binding. Try `Ctrl+Shift+B` twice with Editor focused. The rail hides and returns. You'll also find that chord attached to the system browser in `ide-handle-code-key` in [`generix/apps/workbench/workbench-ide.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-ide.lisp). The Workbench around method consumes it first. Likewise `Ctrl+Alt+B` toggles the slim rail before the IDE can move backward over an expression.

The view itself handles an active prompt, an open completion or hover popup, definition jumps and the IDE hook before many ordinary keys. When the completion popup is open, `Tab` and `Shift+Tab` cycle candidates; once dismissed, `Tab` returns to focus traversal. Use `Alt+I` for Lisp indentation. Keys that reach `editor-handle-key` still have to pass selection, clipboard and prefix handling. The shared editor has `Ctrl+C` prefix maps. The host decides whether it uses them through `editor-chords-p`.

### System design

#### Who owns the search?

The chooser in [`generix/lisp/palette.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp) ranks the supplied rows. It treats punctuation literally and has no shell fallback in these two modes. Workbench owns the documents. It bounds the directory walk and file reads on a worker and installs results on the session thread. Cancelling the picker prevents a late scan from replacing a newer menu.

#### Three ways to find code

The Examiner follows a **declaration**. For Lisp, `ide-jump-to-definition` asks the image about a **symbol**, tries a definition with a pathname and has a fallback through the editor's source lookup. Other languages need a ready language server for this route. Quick Jump's `@` in [`generix/apps/workbench/workbench-jump.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-jump.lisp) searches **buffer text**. A renamed function can therefore appear under its new name in one place and its old name in another.

Follow a single edit through this division of labour. A buffer owns lines, point, undo and revision. The view owns Insert or Normal and any pending chord. The host decides where to save and what to run. To add a motion that should work in both Editor and Notes, check the shared keymaps and both hosts for earlier handlers. To change how a note is saved, start at [the Notes save method](#chapter-notes). Changing a keymap there would miss menu actions that call the same save method.

[Back to contents](#contents)

---

<a id="chapter-repl"></a>

## 04 · A prompt with two interpreters

> **Needs review.** Last checked against 2026-12-21 generix@7455f14. This preview uses different or uncommitted sources.

In Workbench press `Ctrl+2` to select [`REPL`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L3366). The desktop command [`open-workbench-shell`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2998) takes you to this same prompt. By default [`workbench-show-repl-in-rail`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L61) is `nil`, so the legacy **REPL** button stays hidden from the mode rail until you need it; entering [`REPL`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L3366) via `Ctrl+2`, [`open-workbench-shell`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2998), or `wb_ui` temporarily reveals its rail button while active (including inside a split pane) and hides it again when you leave. To keep the rail button always visible, toggle **Show REPL in rail** under Workbench Settings (`Ctrl+,`), adjust [`workbench-show-repl-in-rail`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L61) in Settings Studio, or run **Toggle REPL in Mode Rail** from `Ctrl+Shift+P` (saved in `workbench-state.sexp` under `:show-repl-in-rail`). For everyday terminal work that also reaches the live compositor, see [`generix-eval` and `generix-repl` inside glish](#chapter-glish-live-bridge).

Enter each of these lines separately in the REPL input, waiting for the answer before the next line.

```text
(+ 20 22)
printf '%s\n' 42
```

Look at the echoed input. The **λ** line ran Common Lisp in the live desktop, even if the Editor says **SANDBOX**. The **$** line ran a command through a shell. Both answers look like 42. The first is an integer you can hand back to Lisp. The second arrived as output bytes.

<a id="chapter-repl-object"></a>

### Keep hold of an object

Use `Ctrl+Shift+P` and choose **New Scratch Buffer**. Leave it empty, switch back with `Ctrl+2` and submit this one line.

```lisp
(list :window :buffer :view)
```

Right-click the result chip below `=>` to inspect the list. Middle-click the same chip. Workbench should take you back to Editor and insert an expression resembling `(generix.workbench:result-object -1)`. Keep your own number. Check the text before evaluating it.

With **LIVE** selected in Editor, press `Ctrl+Enter` inside the expression. You have the same list back. To ask for the second item, put `(second ` before the expression and `)` after it. Evaluate again. Expect `:BUFFER`. Restore the previous evaluation target when you're done.

That number has a short lifetime. If you want a reproducible example, keep the original `list` form. If you need to examine the exact object produced by an earlier operation, a reference is valuable precisely because rebuilding a similar list would give you another object.

<a id="chapter-repl-route"></a>

### Choose a prompt

For a one-off desktop question, try `(package-name *package*)` both here and in the [Presentation Listener](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/apps.lisp#L250) opened by [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638). Expect `"GENERIX.SESSION"` in both, despite the Listener's `CL-USER>` label. Click the Listener field to type and press Escape to release its keyboard grab. It reads one Lisp form and has its own splice syntax, `(%obj …)`.

In the Workbench REPL, start a Lisp call with an opening parenthesis. Leading quote, backquote, double quote, colon and `#` also choose Lisp. The whole name of a bound variable visible in `GENERIX.SESSION`, or a number like `-42`, can take that route too. Bare `list` can go to the shell even though `list` names a Lisp function. Avoid pasting an unfamiliar line to find out which.

For a Linux command, try `pwd` before assuming anything about the current directory. The shell model has its own directory. Use `cd` with a plain directory name on a line of its own, then `pwd` again. Each ordinary external command starts a new process. Leave pipelines that need a persistent interactive shell to a terminal. The separate [glish](#chapter-glish) mode has its own input language.

Up and Down recall earlier input. `Ctrl+L` clears the transcript. For a running shell process use **INTERRUPT** or `Ctrl+C`. With no such process `Ctrl+C` clears the prompt. For suspended Lisp, look in the Debugger drawer. Pressing Enter with another line can submit new work, even while the header button says **INTERRUPT**.

### Under the hood

<a id="chapter-repl-switch"></a>

#### Read the switch before the evaluator

Find `enter-shell` in [`generix/apps/workbench/workbench.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp). It builds a Lisp shell app once, moves its widget subtree into Workbench and changes the input widget's class. Enter now calls `submit-shell`. This is why reading only the standalone shell's help can give you the wrong model.

`shell-lisp-input-p` classifies a trimmed, nonempty line without trying the Lisp reader. For numerical input it tests characters. Even `1-2` qualifies. For bare names it calls `find-symbol` and `boundp`. Binding a variable can therefore change how tomorrow's identical input is dispatched. A Lisp error stays on the Lisp path.

The Lisp branch calls `submit-evaluation` with `:live` and the session package. It competes for the same active evaluation slot as Editor. External callers using [`wb_eval_lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L692) in [`generix/apps/workbench/workbench-mcp.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp) can pass an optional `"package"` parameter (defaulting to `"GENERIX.SESSION"` for `"live"` and `"CL-USER"` for `"sandbox"`), which is the same endpoint used by [`generix-eval` and `generix-repl`](#chapter-glish-live-bridge). The shell branch calls `shell-run-command` in [`generix/lisp/shell.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/shell.lisp). It handles `cd` and `clear` itself, can hand recognised full-screen programs off to another terminal and spawns ordinary commands on a pseudoterminal. That child has a separate active job slot. The header button checks this slot. The input's Return handler goes directly to `submit-shell`.

Try this small routing test in the Listener. Submit `(+ 1 2) (+ 4 5)` as a single line. Expect 3. In [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp), [`eval-listener`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1327) forwards to `session-eval-listener-input`. It clears the input, calls `read-from-string` once and evaluates the first form. It ignores the returned position where a reader could continue. To run both expressions deliberately and see both answers, enter `(list (+ 1 2) (+ 4 5))`. Keep Listener experiments short and trusted. This is the desktop process.

<a id="chapter-repl-retention"></a>

#### Why a reference expires

Follow `shell-result` to `wire-shell-rows` and `splice-doc-object`. Symbols can be inserted as quoted names. Other objects get negative IDs in a shared live table. Each Workbench keeps the latest 64 such references across these splices, including Docs. [`result-object`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L1359) checks the second return value of `gethash` so it can distinguish a retained `nil` from a missing entry.

Middle-clicking an inline **LIVE** result in Editor uses the evaluation's positive job ID instead. Its retention depends on a separate list of 32 Editor result chips, including sandbox results. A sandbox chip inserts a string containing the printed result. Ordinary close drops both sets of live references. Clearing a transcript and disposing of the Workbench have different effects.

### System design

#### Decide what crosses the boundary

Three screens can present clickable results. The Listener stores exact splices on its own app in [`generix/lisp/apps.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/apps.lisp). The Workbench evaluator in [`generix/apps/workbench/workbench-eval.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-eval.lisp) can deliver a live value to the REPL or Editor. A process writing text to a pseudoterminal gives the shell a chance to recognise a pathname or source location and construct a new presentation from it.

If you're designing a tool that reports a source error, try both paths. Print a file and line for a shell user. Return an object containing the source location and condition for a live Lisp user. Test whether the file opens after a restart and whether the condition can still be inspected. That separates the durable address of a piece of source from a temporary handle to an event in this image.

[Back to contents](#contents)

---

<a id="chapter-notes"></a>

## 05 · What will Save do to this note?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

You have two copies of a checklist with the same title. Look above the text. A name ending in `.md` identifies a local SilverBullet page. **Switchyard note** identifies a remote note. This distinction matters before the first keystroke. Remote edits can be sent automatically. Local page writes need an explicit save and may then be synchronised by another program.

Opening Notes can resume queued writes from a previous session. Use a clean practice profile if you have outstanding work. In this edition ordinary save, automatic retry and **SYNC NOW** leave conflicts for you to resolve one at a time. If your build says **SYNC NOW keeps your copy**, that earlier version can overwrite other edits. Preserve both copies before using it.

<a id="chapter-notes-pages"></a>

### Find a page without publishing anything

Press `Ctrl+3` to select [`Notes`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L3368). From elsewhere on the desktop, [`open-workbench-notes`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L3000) brings Workbench forward and selects the same mode. If the sidebar is hidden use **PAGES** or `Alt+P`. The local inventory can arrive while the header still says **Reading Switchyard**. Click a section or folder to fold or expand it. Type part of a title or identifier in **Find**. The list goes flat and matches letters in order, ignoring case and gaps. It doesn't search the body.

In the [practice desktop](DESKTOP.md#chapter-inside-generix-practice), look under **SilverBullet** for **Practice index**. Check for `Index.md` above the page. In this profile the remote list stays empty and publication is disabled. On the link try `Ctrl+click` or place the cursor inside and press `Alt+.`. For this link Workbench looks for a local page whose ID is `Lab/Run`, corresponding to `Lab/Run.md`.

```text
[[Lab/Run#checks|Run the checks]]
```

The first vertical bar or hash sign ends the ID. Expect the page, with no jump to the heading. Check case and folder names when a link fails. The text shown in the sidebar can come from a heading bearing no resemblance to the ID.

In the practice window, clear Find so you can see new entries. Now press **NEW NOTE**. Look for the draft marker and **Switchyard note**. The heading Workbench supplies doesn't itself send a creation request. Switch back to the local page without typing. Even typing and undoing can count as editing, so leave a draft untouched unless you're ready to send it. On a connected desktop, **COPY TO SWITCHYARD** on a local page sends the current buffer contents as a new note, including any unsaved edits.

<a id="chapter-notes-task"></a>

### Toggle a task on a disposable page

To try the edit, choose a disposable local page from SilverBullet, check its filename and enter a line like this one. In the practice notebook, **Practice run** already has the line. Leave all remote drafts untouched.

```text
- [ ] Check the input file
```

Click anywhere on the line. `Ctrl+Enter` changes the space to `x`. Press it again to restore the text. It's an edit both times. In Notes the same key that runs Lisp in [Editor](#chapter-editor) operates on a Markdown task. Recheck the filename and save only if you're ready to write the local page. The **Synced** header summarises the remote queue and can appear while local edits remain unsaved.

If a local page changed on disk, an ordinary save can refuse to overwrite it. Preserve your buffer text separately. Read the disk copy outside Workbench and compare before replacing anything. Reopening a path can return a buffer you already have. The suggested force operation bypasses a safeguard.

<a id="chapter-notes-conflict"></a>

### Recover a remote edit

1. Check the individual row. **queued** means a retry is pending. **conflict** pauses automatic retry for that entry. Another note being sent can temporarily take precedence on the header.
2. Click **REVIEW REMOTE** on the conflicted page. Keep that page selected and Notes primary until the reply arrives. If you switch away, a late reply can be discarded. Return to the page and repeat the review. Workbench opens the current remote text in a separate Editor buffer. Check its title. The remote snapshot has no file, and edits to it stay separate. If fetching failed, return to the page and try again later.
3. Return to Notes with `Ctrl+3`. Your original text should still be there. Bring across any changes you want to keep. For a longer comparison you can [put the two views side by side](#chapter-workbench-split).
4. **KEEP MINE** asks Switchyard to replace the revision you reviewed with the text in **Notes**. If someone else has saved in between, you're back at review. If you don't want to replace the remote note, leave the conflict paused. Closing and reopening can bring your draft back. There is no automatic three-way merge here.

An interrupted creation has no known server ID. Check whether the draft already reached the server before choosing **RETRY CREATE**. Retrying can create a duplicate.

### Under the hood

<a id="chapter-notes-local"></a>

#### One widget and two kinds of ownership

Follow [page](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-notes.lisp#L67) to the three lines that define a notebook entry. Look for `id` and `revision` in the last line. Where are the functions that read them? Common Lisp's `defstruct` makes those functions for you. By default, the name of each reader joins the structure name to the slot name with a hyphen. Try predicting the name of the reader for `title`, then check the next form. That's why the next two reader links take you back to the same structure.

In [`generix/apps/workbench/workbench-notes.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-notes.lisp), `scan-pages` walks the notebook under `*notes-dir*`. It skips symlinks, names beginning with a dot or underscore and files without the lowercase `md` extension. The first `# ` heading in the first hundred lines supplies the title, falling back to the filename stem. The local [`page-id`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-notes.lisp#L67) is the relative name without the extension.

`visit-note` can reuse the same file buffer as Editor. `edit-note` associates that exact buffer with a page in the notebook's table. The `save-document` around method uses the association to select a store. For a local page, `atomic-note-save` checks the path and compares a saved version with the file before renaming a temporary replacement. That version includes the original text. Even a same-size rewrite in the same timestamp tick can be detected.

For a remote note the editor revision counts local changes. [`page-revision`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-notes.lisp#L67) comes from the provider. The entry also holds the remote revision on which the edit is based. Seeing a newer revision in the list doesn't make it safe to publish over it.

<a id="chapter-notes-clock"></a>

#### Watch the clocks

With default timings, an edit at second zero is due at second ten. Edit again at second eight and the deadline moves to second eighteen. Keep typing every eight seconds and the first unsent edit still sets a ten-minute ceiling. These are scheduling deadlines. A busy worker, network failures and conflicts affect when anything reaches the server.

`note-edited` journals the text under `~/.local/state/generix/notes-outbox/`. Treat that directory as private. If the journal write fails, keep a separate copy. The disk cache under `generix/switchyard-notes/` in the XDG cache directory serves a different purpose. Cached content is accepted only for the requested ID and revision.

`publish-entry` captures text and revision together. A worker sends the request. `sync-notes` consumes replies on the UI thread. If you kept typing during the request, `finish-publish` acknowledges only the revision that actually went out and keeps the later edit pending. Normal close can attempt publication and waits for a bounded interval. On opening, `replay-note` restores pending edits and pauses interrupted creations and conflicts for an explicit decision.

### System design

#### The reply you didn't get

Imagine you submit text B against server revision 7. The request reports an error. Did the write fail, or did the answer get lost? Look at `run-note-job`. For a known note ID it tries reading back. Finding B lets it accept the remote revision. Finding different text at a different revision produces a conflict. Other failures can be queued for retry. Even the words in an error message can influence this decision through `conflict-message-p`.

Give the remote text a number. The editor read 7, somebody else wrote 8 and our attempt against 7 failed. `sync-entry-now` skips this entry, even when asked to sync the whole notebook. `resolve-current-note` requests a read. `show-note-review` puts the returned text in Editor and associates 8 with the **original** entry. Keep Mine sends our current Notes buffer with 8 as the expected revision. A server already at 9 can still refuse it. Closing the notebook forgets the permission to replace 8.

A useful test records **every** call to the provider. Save and bulk sync must produce zero writes for the conflicted ID. Review produces a read. The first subsequent write for that ID must carry 8. Checking the final contents alone would miss an unconditional overwrite that happened to win the race.

[Back to contents](#contents)

---

<a id="chapter-notes-mcp"></a>

## 06 · Which Lamp did the agent read?

> **Needs review.** Last checked against no recorded version. This preview uses different or uncommitted sources.

Two documents called Lamp are open. One is a file in your practice profile and the other belongs to a remote notebook. Your agent needs the count on line two. A shared title is a poor way to identify that line.

<a id="chapter-notes-mcp-choose"></a>

### Choose a document

Use [the isolated practice connection](SESSIONS.md#chapter-agent-tools-practice) or follow along on paper. The current Workbench exposes [`wb_buffers`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L704). The old notebook list, read and write tools are gone. List open documents with one JSON-RPC line.

```json
{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"wb_buffers","arguments":{"action":"list"}}}
```

The outer ID pairs a reply with this request. Check the full path, modified flag and `remote_note` in each row. Stop on ambiguity. A missing row says nothing about unopened files. For a unique local path, request `action=read` with that path as `name` and both `start_line` and `end_line` set to 2. Leave the buffer alone.

<a id="chapter-notes-mcp-replace"></a>

### Compare the saved copy

In a disposable local document change the count without saving. Read the same line again. The agent sees the edit. A separate reader of the file still sees the old count. Undo the change in the editor and recheck both copies. Review remote edits in [Notes](#chapter-notes).

### Under the hood

<a id="chapter-notes-mcp-dispatch"></a>

#### Follow the reader

Predict the answer if the client omits the name while Notes is visible. Trace [`handle-workbench-mcp-json-line`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L1051) into [`%tool-wb-buffers`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L704) in [`generix/apps/workbench/workbench-mcp.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp). The default lookup starts at the active Editor buffer. A pane label does not identify a document. Check the actual returned path.

<a id="chapter-notes-mcp-stale"></a>

#### Give two writers the same starting text

The edit operation accepts a complete replacement or an inclusive range. It has no argument for an expected revision. If another writer edits line two between your read and your replacement, your line numbers can still be valid. Ask for a comparison and review the proposed change before authorizing any write.

### System design

<a id="chapter-notes-mcp-promise"></a>

#### What does a read permit?

The desktop owns the retained text and the mapping from buffers to remote pages. Both edit and save pass through the remote-note guard. Even a local-looking name can belong to a remote object. The test in `tests/notes-mcp.lisp` registers one in memory, reads it, tries both operations and checks the unchanged text. Compare [`generix/tests/test-workbench-mcp.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-workbench-mcp.lisp) for the local save path. For documentation alone use [the offline reader](#chapter-manual-search) to keep the whole editor out of reach.

[Back to contents](#contents)

---

<a id="chapter-workbench-tools"></a>

## 07 · Find your place in a project

> **Needs review.** Last checked against 2026-12-22 generix@25f803f. This preview uses different or uncommitted sources.

Search Quick Jump for a file you opened earlier. The same name can appear several times. Which row takes you back to your edits? Start with a file that's safe to read and a known absolute path.

<a id="chapter-workbench-tools-open"></a>

### Open once and find it three ways

1. Press `Ctrl+Shift+P`, keep the `>` prefix, type `Open File` and choose **Open File…**. In the Buffers drawer, enter the absolute path of an existing UTF-8 file in **File path**. Click **Open file**. Try `Ctrl+P` and type `:3`. Check the preview, then press Enter to visit line three or the last line of a shorter file.
2. Choose **New buffer** in Buffers. Return to your file by clicking its row. Look for the cursor position you left behind. A buffer is the working text and its editing state. It can outlive its turn on screen.
3. Press `Ctrl+P` and search for the filename. Look at both the kind and the path. **BUF** selects the buffer. **RECENT** goes through file opening again. Both can lead to exactly the same buffer, even if a process outside Workbench has changed the file. Press Escape to leave the list.

**FILE** results come from the workspace index (and **ATLAS** results from configured `:atlas-folders`). **BUF** and **RECENT** paths suppress duplicates from that index. Inside Workbench, Quick Jump unifies all modes via prefix chips: `>` (**Cmds**), `?` (**Files**, with create-on-miss for new paths), `#` (**Agents**, also opened directly by `Ctrl+K` in Side2 or `Ctrl+Shift+K` anywhere in Workbench), `@` (**Syms**), and `:` (**Line**). To search the folder of the file you're visiting, make Editor primary with `Ctrl+1` and choose **Set Workspace Root** from `Ctrl+Shift+P`. This changes a shared preference. To go back to another directory, visit a file there and repeat. A scratch buffer has no directory to contribute.

<a id="chapter-workbench-tools-pins"></a>

### Pin a route, then take it down

With your file in primary Editor, click **PIN** if the button doesn't already say **UNPIN**. This saves a rail shortcut. Visit [the Examiner](#chapter-workbench-examiner), select a command and return by clicking your new pin. Right-click that pin to remove it. Leave any pre-existing pin alone.

To pin the definition's **reference**, keep Docs primary with a command selected and use **PIN REF** in Inspector. This is a toggle too. Activating the reference inspects the current registration for that name. Other pin kinds can run a command or start a program. Inspect the kind and target in Quick Jump before activating an unfamiliar pin.

Use **Shelf** in the Inspector to keep the inspected object on the desktop [Object Shelf](DESKTOP.md#chapter-presentations-shelf) for this session. Try it with a command descriptor, then press [`Super+Shift+V`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L458). This leaves your Workbench pins and navigation history alone.

Here's the trap. Leave a command in Inspector, then switch to Editor. The same **PIN REF** control now targets the file, or finds nothing to pin in an ordinary scratch buffer. With a split open, use the mode shortcut to make the intended mode primary before pinning. Clicking in the other pane can leave the header unchanged.

<a id="chapter-workbench-tools-pin-call"></a>

### Ask a client to pin a reference

Suppose you'd like a route back to the command that opens the Examiner. An agent offers to pin it for you. Which word in its request tells you what clicking the pin will do?

Use a disposable profile with the full rail visible for this experiment. Follow [the practice connection check](SESSIONS.md#chapter-agent-tools-practice) first. Attach explicitly to `P/run/generix/workbench-mcp.sock` under the printed temporary home. Confirm `wb_status.socket_path` matches before continuing. The pin store belongs to the desktop and an edit affects every Workbench using it, including stowed ones. A list can reveal file paths and program arguments to the client. You can also follow along on paper. These are the argument objects inside [a Workbench tool call](#chapter-notes-mcp-choose).

1. Call [`wb_ui`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L647) with `{"pin_action":"list"}`. Look for the exact pair of `kind` and `target` in the example below. Stop if it already exists. You don't want to remove someone else's shortcut at the end.
2. Give [`wb_ui`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L647) this request.

```json
{"pin_action":"pin","pin_kind":"reference","pin_target":"GENERIX.WORKBENCH:OPEN-WORKBENCH-DOCS","pin_label":"Docs lookup"}
```

3. Check the returned `pins.pin` and list again. In a clean profile expect one pin, labelled **Docs lookup**. Click it. The Inspector should describe the command. The word that mattered was `reference`. A `command` pin with the identical target would invoke it. The label is free text.
4. Repeat the pin request with a different label. Predict whether you'll see two buttons or one. You get one with the **original** label. Repeating the request finds the existing pair and returns it.
5. To undo your addition, send this to the same tool. Check `pins.removed`, then compare the list with the one you started with. Repeating the removal can give you `ok` true with `removed` false.

```json
{"pin_action":"unpin","pin_kind":"reference","pin_target":"GENERIX.WORKBENCH:OPEN-WORKBENCH-DOCS"}
```

### Under the hood

<a id="chapter-workbench-tools-paths"></a>

#### Three roots and one file identity

[`workbench-workspace-root`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-jump.lisp#L44) in [`generix/apps/workbench/workbench-jump.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-jump.lisp) determines where Quick Jump looks. Its fallback starts with the process working directory. The [REPL shell](#chapter-repl) tracks its own directory for child processes. Opening a file takes yet another route. `open-document` passes its argument to `truename`, so a relative path depends on Lisp's pathname defaults. Use an absolute path to remove the ambiguity.

For an index miss try **Refresh File Index** in the command palette. The scan is cached by root, breadth first, capped at 1,500 files by default and skips directories including `.git`, `build` and `node_modules`. Quick Jump ranks and limits its display separately. A newly created file can fail at either stage. Opening by absolute path bypasses both.

To inspect that distinction in the live Workbench REPL without changing the root, try these separately.

```lisp
(generix.workbench:workbench-workspace-root)
(truename ".")
```

The first asks where file discovery starts. The second asks Lisp to resolve a relative directory. Equal answers today don't imply a shared setting. [`set-workbench-workspace-root`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-jump.lisp#L52) changes a special variable and invalidates the index. It leaves pathname defaults and running shell jobs alone.

<a id="chapter-workbench-tools-retention"></a>

#### Follow a document through the cache

In [`generix/apps/workbench/workbench.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp), `read-document` looks for a matching pathname in `documents` before reading bytes. `display-buffer` registers that buffer at the front of the list and routes it to the appropriate view. `select-buffer` also selects the corresponding mode. If [Notes](#chapter-notes) has associated a page with the buffer, it can reappear in Notes even when opened via a file pin.

The limit of 32 counts **evictable** buffers. Modified buffers, the Editor's current document, lessons, active submissions and file pins have protection. Notes extends the rule for its current view, open remote entries and matching pins. A long Buffers list alone doesn't demonstrate that eviction failed. The recent list has a separate default limit of 24 paths. A recent path can remain after the buffer itself has gone.

<a id="chapter-workbench-tools-open-call"></a>

#### Which cursor moved?

Recheck the [practice socket](SESSIONS.md#chapter-agent-tools-practice) if you joined here or restarted the desktop. Try [`wb_buffers`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L704) with `action` set to `open` on the ordinary practice file from the first exercise. Supply the absolute filename as `path` and an integer `line` of 3. Compare the returned `path`, `line`, `lines` and `mode` with what you see. The window can show your **unsaved** working copy while the caller gets its name and position. It records a recent file, selects the view and clamps a line beyond the end. It doesn't save your edits.

Now predict what happens with a retained local note. Say the file has one line on disk and three lines in Notes. Ask for line 9. In this edition you should get `mode` equal to `notes`, `lines` equal to 3 and `line` equal to 3. Editor keeps its own cursor. The suffix `.md` alone can't predict this outcome. Workbench looks up the file, then asks whether Notes owns the buffer it found.

That distinction matters for the next call. In [`generix/apps/workbench/workbench-mcp.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp), `%wb-find-buffer` defaults to the Editor buffer even when you're looking at Notes. Supply the returned full path as `name` to [`wb_buffers`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L704) with `action` set to `read` and compare its text before proposing edits. Compare that with the [saved copy](#chapter-notes-mcp-replace) on disk.

<a id="chapter-workbench-tools-log-call"></a>

#### Check a report without switching modes

An agent says it found no warnings from an application. Ask for the arguments and receipt before drawing a conclusion. The command [`open-workbench-logs`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-logs.lisp#L854) opens the Logs workspace. The tool [`wb_query_logs`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L799) can contact the configured log daemon directly, even without a Workbench window. Opening a simulated Service Manager leaves that connection alone. Review this example offline unless you have permission to share host logs with the client.

```json
{"source":"app","min_level":"warn","contains":"index","limit":5}
```

Read `online` first. A connection failure can produce a normal tool result with `online` false, zero `count`, empty `entries` and a diagnostic in `error`. With `online` true, zero means no rows survived this query. The source restricts the search to app records, the minimum admits warnings and errors, and `contains` looks in the message. A subsystem called `index` alone won't match.

In [`generix/apps/workbench/workbench-logs.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-logs.lisp), `%parse-subsystem-filter` checks for an existing keyword. If it finds one, Workbench can send it to the daemon. Otherwise the MCP handler filters the returned rows locally by name. With a limit of five, a matching sixth record could be missed. That's a reason to keep the filters and limit with any negative result. Check messages and structured `data` for private details before forwarding an extract.

### System design

<a id="chapter-workbench-tools-state"></a>

#### Choose what to remember

Trace `%current-context-pin-spec` and `activate-workbench-pin` in [`generix/apps/workbench/workbench-pins.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-pins.lisp). A file becomes a path, a local note can become a file pin and a remote entry can become an ID or title. Opening a note pin searches available pages by ID or title. Give the inventory time to arrive, and check for duplicate titles if the wrong page opens. A reference pin stores a package and name. Compare that with [a splice](#chapter-repl-retention) that can still refer to the previous descriptor after a redefinition.

Pins and Workbench state live separately in `generix/workbench-pins.sexp` and `generix/workbench-state.sexp` under `XDG_CONFIG_HOME`, defaulting to `~/.config`. Listing pins again checks the in-memory copy. `%save-pins-to-disk` suppresses write errors, so a pin that vanishes after restart warrants checking the file and directory permissions. Treat pin files as trusted configuration. A program target can be an argument vector or a string passed to `/bin/sh -c`.

Choose **Save Workbench State** to checkpoint preferences. Normal window close also requests a save. Read `save-workbench-state` beside `restore-workbench-state`. The snapshot includes an explicit root, recent paths, layout preferences, fonts and a last mode. Restore only selects Editor, Docs or Settings from that last mode. Press `F11` to enter or leave Zen. Saving during Zen takes the hidden controls' previous settings. Neither open buffer contents nor a running terminal are reconstructed by this file.

When adding a new mode, decide which action you mean by "return". A rail pin needs a way to resolve its target again. A retained pane can keep the exact object alive while you work. A restart needs data you can reconstruct safely, especially if entering that mode would start a process or contact a service.

[Back to contents](#contents)

---

<a id="chapter-git"></a>

## 08 · Inspect a repository without losing your branch

> **Needs review.** Last checked against 2026-12-21 generix@7455f14. This preview uses different or uncommitted sources.

You switch from an active shell to an edited file and want to stage one hunk without leaving the desktop or accidentally committing in the wrong worktree. The [Git Workbench](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-workbench.lisp#L50) runs both inside Super-Workbench as [`Git`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-workbench.lisp#L170) and as a standalone window, backed by the same interactive widget.

<a id="chapter-git-open"></a>

### Open it in place or in its own window

- Inside Super-Workbench, press `Ctrl+Alt+G` or run [`open-workbench-git`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-workbench.lisp#L166) to enter [`Git`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-workbench.lisp#L170). The rail sits right below Editor and displays a compact status badge (such as dirty or conflict counts) once a repository is loaded.
- From anywhere on the desktop, press [`UNBOUND`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-workbench.lisp#L69) (`Super+G`) or click **DETACH** in the Workbench Git header to open or focus the standalone [Git Workbench](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-workbench.lisp#L50) window via [`open-git-workbench-cmd`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-workbench.lisp#L69). Passing a [`git-repo`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-model.lisp#L32), [`git-worktree`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-model.lisp#L60), pathname, or path string targets that checkout directly.

If neither your active context nor your recent history resolves to a Git repository, the view does not guess a random directory. It displays an explicit empty state: `No Git repository selected. Press R or click REPO to open or browse a repo.`

<a id="chapter-git-follow"></a>

### Auto-follow versus pinning a repository

Look at the header beside **REPO:**. The latch reads either **AUTO** or **PINNED**.

- In **AUTO** mode, entering [`Git`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-workbench.lisp#L170) resolves the active context repository in strict priority order:
  1. Active [SIDE2](SESSIONS.md#chapter-side2) terminal or pane working directory (`[side2]`)
  2. Active [glish](#chapter-glish) terminal tab working directory (`[glish]`)
  3. Active [Editor](#chapter-editor) buffer pathname (`[editor]`)
  4. Shared [Workbench workspace root](#chapter-workbench-tools-paths) (`[workspace]`)
  5. Most recent valid checkout from persisted MRU (`[recent]`)
  6. First valid checkout from the cached `~/Repos` scan (`[repos]`)
- Selecting a repository from the switcher, opening an explicit path, or switching worktrees from the Worktree transient switches the latch to **PINNED** so changing tabs elsewhere will not pull the diff out from under you.
- Click **PINNED** (or **Auto-follow** inside the switcher) to return to **AUTO**. That unpins the view and immediately resolves the active context checkout again.

<a id="chapter-git-switcher"></a>

### Switch, type a path, or browse disk

Press `R` or click **REPO:** to open the inline Repo Switcher. Focus lands in the **Path:** field with the current path selected.

1. **Pick a discovered repo.** The list deduplicates checkouts across `[side2]`, `[glish]`, `[editor]`, `[workspace]`, `[bus]` (Agent Bus watched repositories), `[recent]`, and `[repos]`. Move with arrows and press Enter, or click a row, to pin and load that checkout.
2. **Type a path directly.** Enter any directory or file inside a Git checkout. Leading `~` and `~/` expand against your home directory (`expand-user-path`). Missing paths or directories outside a Git worktree stay open with inline error feedback instead of silently failing.
3. **Browse folders inline.** Click **BROWSE** to open the directory navigator below the path bar. Subdirectories containing `.git` carry a `[git]` badge. Press Enter or click a folder to descend, select `..` or press `Backspace` to move up, and click **SELECT HERE** to validate and pin the current directory.

Press `Escape` to close the switcher without changing repositories.

<a id="chapter-git-stage"></a>

### Stage, diff, commit, and undo safely

The left navigator holds five panels selected by `1`–`5`: Worktrees (`1`), Files (`2`), Branches (`3`), Log (`4`), and Stashes (`5`). The right stage renders syntax-highlighted diffs for the selected [`git-file-status`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-model.lisp#L138), [`git-commit`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-model.lisp#L112), or [`git-stash`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-model.lisp#L156) (including bounded previews for untracked files).

- Press `Space` in Files to stage or unstage the selected file, `a` to stage all, or `x` to confirm discarding unstaged edits or deleting an untracked file.
- Press `l` to focus the diff stage (`h` returns to the navigator), `D` to toggle **Unified** vs **Split** side-by-side diffs, and `s` / `u` / `x` inside the diff to stage, unstage, or discard a single [`git-hunk`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-model.lisp#L232) or visual selection.
- Press `c` for a one-line quick commit banner, or `C` to open the inline multi-line Evil commit editor (`Ctrl+S` or `:w` commits, `Esc` cancels, **Amend** toggles amending `HEAD`).
- Docked Magit-style transient menus open with `r` (Rebase), `P` (Push), `F` (Fetch & Pull), `b` (Branch), `X` (Reset), `Z` (Stash), and `w` (Worktree). Destructive verbs (`--force-with-lease`, `-D`, `reset --hard`) require typed confirmation in the inline banner.
- Press `z` for **Reflog Undo**, which previews the previous `HEAD` from the view's undo stack (or Git reflog) and asks to confirm `git reset --mixed`.
- Middle-click any [`git-repo`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-model.lisp#L32), [`git-worktree`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-model.lisp#L60), [`git-file-status`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-model.lisp#L138), [`git-branch`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-model.lisp#L86), [`git-commit`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-model.lisp#L112), [`git-stash`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-model.lisp#L156), [`git-file-diff`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-model.lisp#L262), or [`git-hunk`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-model.lisp#L232) to splice the live object into the Workbench REPL.

When an [Agent Bus](SESSIONS.md#chapter-agent-bus) worker is actively `:working` in the displayed worktree, the header displays `AGENT: <name> · READ-ONLY` and guards mutations behind an explicit **Unlock** (`OVERRIDE`) confirmation so you do not race an agent's edits.

### Under the hood

<a id="chapter-git-discovery"></a>

#### Context discovery, MRU, and scan bounds

Follow [`resolve-active-context-repo`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-actions.lisp#L402) and [`discover-known-repo-entries`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-actions.lisp#L427) in [`generix/apps/git-workbench/git-actions.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-actions.lisp). Each candidate path passes through `expand-user-path` and `git-repo-root-for-path` in [`generix/apps/git-workbench/git-plumbing.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-plumbing.lisp) so subdirectories and worktree files normalize to their enclosing worktree root.

Persisted recent checkouts live in `~/.local/share/generix/git-repos.sexp` (capped at 24 entries, written atomically with `mkstemp` + `fsync` + `rename`, and read back with `*read-eval* nil` and `#` reader macros disabled). The fallback disk scan (`scan-repos-directories`) walks `~/Repos` (or `*git-repos-scan-roots*`) up to depth 2, skips hidden directories and stops descending once `.git` is found, capping at 64 results and 512 visited directories. Opening the switcher via [`git-view-open-repo-switcher`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-view.lisp#L1204) invalidates the scan cache so newly cloned repositories appear immediately.

<a id="chapter-git-internals"></a>

#### Pinning, path validation, and async polling

Inspect `git-view-pinned-p`, [`git-view-set-repo`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-view.lisp#L683), [`git-view-unpin`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-view.lisp#L708), [`git-view-open-path`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-view.lisp#L1245), and [`git-view-browse-dir`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-view.lisp#L1275) in [`generix/apps/git-workbench/git-view.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-view.lisp). Calling [`git-view-set-repo`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-view.lisp#L683) with `:pin-p t` pins the view, clears any prior agent read-only override, records the root in MRU, and triggers an asynchronous snapshot. When `%enter-git-workbench-mode` runs in [`generix/apps/git-workbench/git-workbench.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-workbench.lisp), it consults [`resolve-active-context-repo`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-actions.lisp#L402) only while `git-view-pinned-p` is `nil`; otherwise it refreshes the pinned checkout in place.

Heavy Git commands run off the compositor thread and post replies to an async channel drained by [`git-view-poll`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-view.lisp#L742). Sequence counters (`refresh-seq` and `diff-seq`) discard stale replies when you switch files or repositories quickly. When no async jobs are in flight, [`git-view-poll`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-view.lisp#L742) drains an empty channel and `%git-workbench-badge-cb` returns the cached badge string with 0 bytes allocated.

### System design

<a id="chapter-git-hosts"></a>

#### One widget, two hosts, passive bus coupling

[`generix/apps/git-workbench/git-workbench.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-workbench.lisp) mounts the same `ui-git-workbench` widget in two places: inside a lazy `git-workbench-host` container in Super-Workbench (`:git` mode waits until first entry or layout before constructing the widget) and inside `git-workbench-app` for standalone windows opened by [`open-git-workbench`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-workbench.lisp#L55). Detaching passes the current `repo-root` to the standalone window without tearing down the embedded view.

Agent ownership (`worktree-active-agent`), merge-train status (`worktree-train-status`), and cross-worktree file overlaps (`worktree-file-overlaps`) query `generix.agent-bus` passively through public symbols when loaded. [`git-view-read-only-agent-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/git-workbench/git-view.lisp#L290) and the reflog undo stack are per-view safety guards in Lisp, not filesystem or Git index locks: an external shell or another window can still change the same worktree, so press `g` to refresh before staging after out-of-band commands.

### See also

[The Workbench](#chapter-workbench) · [Buffers and pins](#chapter-workbench-tools) · [Agent Bus](SESSIONS.md#chapter-agent-bus) · [SIDE2](SESSIONS.md#chapter-side2) · [glish](#chapter-glish)

[Back to contents](#contents)

---

<a id="chapter-code-insight"></a>

## 09 · Explore repository architecture and live image state

> **Needs review.** Last checked against 2026-12-24 generix@fec7d55. This preview uses different or uncommitted sources.

When autonomous agents or rapid refactors touch dozens of files across repositories, flat file trees make it hard to see where structural weight, coupling cycles, and recent change blast radii are concentrated. [Code Insight](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/workbench-mode.lisp#L1261) runs both inside Super-Workbench as [`Insight`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/workbench-mode.lisp#L1354) and as a detachable standalone window, presenting one view-agnostic architectural graph through a calm 2D Architectural Blueprint with four-level continuous semantic zoom, a three-column Focus view, and a filterable Ledger.

<a id="chapter-code-insight-open"></a>

### Navigate continuously from `~/Repos` down to top-level symbols

- Inside Super-Workbench, press `Ctrl+Alt+I` or run [`open-workbench-insight`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/workbench-mode.lisp#L1350) to open [`Insight`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/workbench-mode.lisp#L1354) on the left mode rail. Click **DETACH** in the header (or call [`open-code-insight`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/workbench-mode.lisp#L1266)) to open the same interactive widget in its own window.
- Code Insight opens in a **calm full-width Blueprint** with **0 dependency arcs** drawn on launch. Scroll the mouse wheel (anchored around the cursor), press `+`/`-`, or click **~/Repos** / **Fit** (`F`) to move continuously across four semantic zoom levels:
  1. **Workspace (`~/Repos`)** — Zooming out past `62%` (or clicking **~/Repos**) reveals discovered local repositories as proportional blueprint cards (language, tracked file count, 7-day commits, active branch). Double-click or zoom in over any repository card to enter it.
  2. **Subsystem Cards** — Default repository overview showing clean 2D subsystem blueprint cards with role/lens stripes, proportional LOC bars, 1-line deterministic summaries, and top-3 file chips.
  3. **File Tiles** — Zooming past `132%` (or double-clicking a subsystem) turns subsystem cards into titled rooms containing proportional nested file tiles labeled with churn, cycle, monolith, or live-drift callouts.
  4. **File Symbols** — Keep zooming past `225%` (or double-click a file tile) to unfold inline docstrings and clickable top-level definitions (`DEFUN`, `DEFMETHOD`, `DEFCLASS`, `DEFSTRUCT`, `COMMAND`) directly inside the blueprint; clicking a symbol row jumps straight to that file and line in Workbench Editor.
- Click **2.5D: ON** (and **Rot 90** / `R`) to project the active lens and dependency traces onto an optional 2.5D isometric elevation view, or switch between **Map**, **Focus** (`Tab`), and **Ledger** in the top bar.

<a id="chapter-code-insight-lenses-and-inspector"></a>

### Switch Question Lenses and inspect dependencies

- Choose one of **4 Question Lenses** in the top bar; the contextual sub-bar and color-swatched visual key update automatically to match only the active question:
  1. **1 Structure** — Architectural layers (`Core`, `App`, `Studio`, `C11 HAL`, `Tests`), test-suite toggle, optional background subsystem flow, and repository/source pickers.
  2. **2 Changed** — Recent git activity and blast radius (`Last 7d`, `Last 5 Commits`, `Last 12 Commits`, or `Pick Commit`) with untouched subsystems and files dimmed.
  3. **3 Health** — Coupling and drift callouts (`All Issues`, `Monoliths`, `Cycles`, `Leaks`, `Undoc`) highlighting mutual dependency cycles, layering warnings, and oversized modules.
  4. **4 Live** — Live SBCL image introspection (`All Loaded` vs. `Drift Only`), distinguishing loaded modules, Tier-2 packages, disk-only files, and modules whose on-disk write date moved ahead of the compiled image.
- **Slide-In Narrative Inspector:** Clicking any repository, subsystem, or file slides open the right Narrative Inspector (press `Esc` or click **Close (Esc)** to return to full width with 0 arcs). The inspector leads with a 1–2 sentence plain-English takeaway before raw metrics, provides independent **`< Callers (N)`** (cyan) and **`Deps (M) >`** (amber) trace toggles (capped cleanly to prevent hairballs; red dashed lines mark cycles or boundary leaks), and lists clickable child modules or top-level forms.

<a id="chapter-code-insight-providers-and-summarize"></a>

### Pluggable providers and context-aware SIDE2 actions

- **Data providers:** Switch **Source** between **Local Git** (scans local repositories under `~/Repos` plus [`code-insight-repo-paths`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/package.lisp#L114) with git history, ASDF/package/import dependency parsing, and live SBCL introspection) and **Code Search** (queries a remote code-search REST gateway configured via [`code-insight-code-search-url`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/package.lisp#L108) or `CODE_SEARCH_URL`).
- **Context-aware SIDE2 `agy` actions:** The inspector's primary action adapts to the active lens ([`context-agent-action`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/summarizer.lisp#L158)): **Explain in agy (SIDE2)** under Structure/Live, **Review Blast Radius in agy** under Changed, and **Plan Refactor in agy** under Health. Clicking it formats a deterministic S-expression IR packet ([`format-insight-ir-packet`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/summarizer.lisp#L59)) and dispatches it via [`summarize-target`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/summarizer.lisp#L444) / [`summarize-module`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/summarizer.lisp#L434) to the target configured by [`code-insight-summarizer-target`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/package.lisp#L111).
  - By default (`:side2-agy`), Code Insight opens a fresh `side2d` `agy` tab primed with the deterministic IR packet.
  - Cycle **Target** to launch other `side2d` harnesses (`:side2-claude`, `:side2-codex`, `:side2-nanocoder`), run cached headless CLI summaries (`:cli-agy`, `:cli-claude`, `:cli-codex`), or synthesize an offline `:deterministic` IR summary.

<a id="chapter-code-insight-under-the-hood"></a>

### Under the hood (Lisp hacker)

All views project one normalized `insight-graph` (and optional `insight-workspace`) in [`generix/apps/code-insight/ir.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/ir.lisp):

- Call [`build-insight-graph`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/providers.lisp#L36) with `:provider :local-git` or `:provider :code-search`, or [`build-insight-workspace`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/providers.lisp#L869) for the `~/Repos` constellation, from the REPL to inspect raw subsystems, modules, edges, and cycle/boundary metrics.
- Register new repository backends with [`register-insight-provider`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/providers.lisp#L16) or new summarization backends with [`register-summarizer-target`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/summarizer.lisp#L221).
- [`annotate-graph-from-live-sbcl`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/providers.lisp#L576) in [`generix/apps/code-insight/providers.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/providers.lisp) inspects loaded packages and `sb-introspect` definition-source timestamps directly in the live SBCL image, marking stale definitions as `:redefined`.
- [`generix/apps/code-insight/canvas-widget.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/canvas-widget.lisp) renders the 2D Blueprint, `~/Repos` workspace, and optional 2.5D Elevation onto an offscreen BGRA cache canvas and blits it via `canvas-blit-bgra-canvas`, keeping steady-state idle frames and session polls at 0 bytes allocated.
- Check Tier 2 hot-load readiness via [`code-insight-package-version`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/workbench-mode.lisp#L1451) and [`code-insight-package-self-check`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/code-insight/workbench-mode.lisp#L1455).

<a id="chapter-code-insight-system-design"></a>

### System design

Code Insight separates **truth extraction**, **view projection**, and **agent synthesis** across explicit seams:

- **Truth IR (`ir.lisp`, `providers.lisp`):** Deterministic static analysis (local git + pure-CL Lisp/ASDF/C/Python scanning, or remote `code-search` REST queries) merges with optional live SBCL introspection into one view-agnostic graph. Neither the 2D Blueprint, optional 2.5D projection, nor any LLM output can alter the underlying dependency edges.
- **Dual-hosted UI (`canvas-widget.lisp`, `workbench-mode.lisp`):** One `ui-code-insight-view` widget mounts lazily inside Super-Workbench `:insight` mode (`code-insight-host`) and inside standalone `code-insight-app` windows, collapsing its split Narrative Inspector drawer when nothing is selected.
- **Two-way MCP loop (`workbench-mode.lisp`):** Registers `wb_insight_status`, `wb_insight_focus`, and `wb_insight_packet` on Super-Workbench's MCP server so external agents can query the exact IR packet or spotlight a multi-file change blast radius directly on the Blueprint.

[Back to contents](#contents)

---

<a id="chapter-manual-search"></a>

## 10 · Find the manual for a running program

> **Needs review.** Last checked against no recorded version. This preview uses different or uncommitted sources.

Open [`open-handbook`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/handbook/handbook.lisp#L801) or the reader in [Workbench](#chapter-workbench). Search for `lilac-logd` and follow the first chapter to [Following a log record](SYSTEM.md#chapter-logs). Use Back to restore your search. The same edition can answer questions away from the desktop.

```sh
bin/lilac-handbook which lilac-logd
bin/lilac-handbook search 'lilac-ctl pkg pull'
bin/lilac-handbook show lilac-logd --reader designer
```

<a id="chapter-manual-search-packages"></a>

#### Update the readers

In Epoch, open **Packages** and refresh the list. The `handbook` package supplies the reader shared by the Handbook window and the Workbench panel. The `workbench` package adds exact names to the `wb_handbook` tool. Install both at version 0.1.0 or later to use the same lookup in all three places. See [Packages and releases](SYSTEM.md#chapter-packages) for activation and rollback.

The book is a separate file. If a search still finds only passing mentions of `lilac-logd`, check which edition the reader opened. Older editions lack the manual names. Open an edition with aliases and use **Reload**. Search again, then try `wb_handbook` with `action` set to `read` and `chapter_id` set to `lilac-logd`. Both should open the logs chapter.

### Under the hood

Try a command name in place of a daemon. Predict whether the exact name or an incidental mention comes first. The source reader consults page aliases and the checked command index. Refresh the snapshot with `make snapshot` to include uncited stock commands and protocols. Compare `lookup` for mentions with `which` for direct references. Use `show` with an ID and `--reader user`, `hacker` or `designer` to choose the depth.

<a id="chapter-manual-search-offline"></a>

#### Try a reader without a desktop

From a trusted checkout, build the preview and the companion with `make preview mcp`. Set an MCP client's command to `bin/lilac-handbook` and arguments to `mcp --edition build/handbook.json`. Use absolute paths if the client starts in another directory. With the binary and the edition, launch `lilac-handbook-mcp --edition handbook.json` instead. Exit by closing the client's input stream.

After initialization, predict which query can return incidental mentions. Try the following tool arguments in order.

- `handbook_search` with `{"query":"lilac-logd","limit":1}` puts the [daemon manual](SYSTEM.md#chapter-logs) first. Increase the limit up to five to include other matches.
- `handbook_lookup` with `{"query":"lilac-logd"}` considers exact names only. Look for the chapter ID, verification state and the passage offset.
- `handbook_excerpt` with `{"id":"logs","offset":0,"max_chars":240}` starts at the beginning. Continue at the returned `next_offset` until it disappears. Keep the same edition and depth. Offsets count Unicode characters in the flattened text.

### System design

[`wb_handbook`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L855) accepts `info`, `search`, `reference` and `read`. Workbench reads the installed edition and can substitute live shortcuts. An offline process has the published bindings. Compare the edition revision with the program on your machine before relying on a flag. Follow [the connection check](SESSIONS.md#chapter-agent-tools) to diagnose the desktop endpoint.


The standalone reader loads one JSON file at startup. Requests cannot change the file, open a socket or evaluate examples. Each tool takes `depth` set to `user`, `hacker` or `designer`. The latter two include earlier layers. The default is user text and 320 characters per hit, with a maximum of 1200. A missing name yields an empty hit list. An unknown chapter or an invalid offset is an argument error.

A voice client such as Familiar can ask for one short user passage and indicate when verification is pending. The reader reports the edition’s Generix revision. That identifies the code used for the book. A different host might be running another generation. See [Desktop builder](SYSTEM.md#chapter-builder) before treating the answer as evidence about that host.

[Back to contents](#contents)

---

<a id="chapter-glish"></a>

## 11 · What crossed the pipe?

> **Needs review.** Last checked against 2026-12-21 generix@7455f14 glish@6dad837. This preview uses different or uncommitted sources.

Someone gave you a list of devices. One is called **Desk lamp**. You need to pass each name to a program as one argument. You could quote each name by hand. What if the list came from a Lisp function?

<a id="chapter-glish-prompt"></a>

### Establish which prompt has the keyboard

Open Workbench with [`UNBOUND`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1411) and press `Ctrl+5`. Choose **+ GLISH** for a new tab. The [`glish`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-terminal.lisp#L543) workspace also accepts programs from pins. An existing tab might be busy running one.

The command [`open-workbench-terminal`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-terminal.lisp#L538) is an alias for the glish workspace. A client selecting `terminal` through [the mode tool](#chapter-workbench-mode) gets `lisp-shell` back. Selecting `shell` there goes to the [REPL](#chapter-repl). Check the actual prompt before sending a line, especially on a restored tab.

Check the top of the new terminal. If you see **glish not found** or **sh (no glish)**, you're in the system shell. Stop here until glish is available. On LILAC OS, signed `:format 2` [host releases](SYSTEM.md#chapter-packages-build) install `/usr/local/bin/glish` and `/usr/local/lib/libglish_spawn.so` together as a matched pair. [`generix/lisp/terminal.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/terminal.lisp) checks the configured executable, `GENERIX_GLISH_BIN`, the search path, local builds and installation directories. The practice launcher clears the inherited environment, including `GENERIX_GLISH_BIN`. In Workbench press `Ctrl+,`, choose **glish & Logs** and put the absolute executable path in **glish Executable**. Click **APPLY**. Open a fresh **+ GLISH** tab after fixing discovery.

At the normal glish prompt, try `type pwd` and `which pwd`. [`type`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/builtins.lisp#L625) can report a builtin while [`which`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/builtins.lisp#L644) finds a file. The first looks inside the shell as well. Try [giving a function the same name as a builtin](SESSIONS.md#chapter-command-lines-shell) to see a case where the answer is misleading.

Now enter the following lines one by one.

```glish
,(package-name *package*)
,(+ 20 22)
```

Expect `GLISH-USER` and `42`. Compare the package with the [Workbench REPL](#chapter-repl-route). You have another Lisp process here. A definition in one won't automatically be available in the other. In glish the comma introduces Lisp. A bare parenthesised shell command can start a subshell. If you switched into the `λ>` Lisp input mode with `Alt+M`, press it again to return to shell syntax. The toggle is in [`glish/lisp/line-editor.lisp`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/line-editor.lisp).

<a id="chapter-glish-arguments"></a>

### Count the brackets

```glish
/usr/bin/printf '[%s]\n' ,(list "Desk lamp" "Fan")
/usr/bin/printf '[%s]\n' ,@(list "Desk lamp" "Fan")
```

The format prints one bracketed line per argument. Read the output before going on.

```text
[(Desk lamp Fan)]
[Desk lamp]
[Fan]
```

The first command gave `printf` one argument, a printed version of the entire list. Adding `@` in the second command **spliced** the list. Two entries became two arguments. The space inside `Desk lamp` survived. The program never had to guess whether it had two names or three. The leading `/usr/bin/` deliberately chooses an external program for this test.

<a id="chapter-glish-completion"></a>

### Tab completion and typing feedback

At a glish prompt, pressing `Tab` (or `Shift-Tab`) inspects commands, `defcmd` flags and choices, variables, filesystem paths, and loaded Lisp symbols or packages. When there is **one** matching candidate, glish inserts it immediately without opening a confirmation menu: directories end with `/`, package prefixes end with `:`, Lisp symbols keep the cursor flush for arguments or `)`, and commands, flags, regular files at end-of-line, and unquoted `$VAR`s append a trailing space. Pressing `Tab` a second time on an already-exact Lisp symbol opens its live signature and docstring panel on demand (`Esc` or `Ctrl-G` dismisses without editing). When **multiple** candidates match, `Tab` opens the browsable live-doc panel (`Tab`/`Shift-Tab` or arrows move, `Enter` inserts, `Esc` cancels). Set `glish.editor:*auto-complete-single-match-p*` to `nil` in `~/.config/glish/init.lisp` to keep a confirmation menu for single matches; both paths live in [`glish/lisp/line-editor.lisp`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/line-editor.lisp).

Inside Workbench's native terminal view ([`generix/lisp/terminal.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/terminal.lisp)), [`terminal-typing-juice`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L59) controls optional keypress particle sparks, Tab/lambda shimmers, and `OSC 133;D` command-exit edge pulses (`:off`, `:subtle` default, or `:arcade` with caret comet echo). Toggle it live from `Ctrl+,` → **glish & Logs** → **Typing Juice**; the fixed-size particle pool allocates 0 bytes when idle and decays cleanly back to zero background repaints once bursts finish.

<a id="chapter-glish-remote"></a>

### Check which machine a tab is on

In a glish tab, start an interactive `ssh` session to another machine. Call it `buildbox`. Within about a quarter of a second the tab changes in three places.

- A frame in one color surrounds the terminal viewport.
- The tab button reads `@buildbox` and carries a stripe in the same color.
- A **REMOTE buildbox** badge appears at the left of the status bar under the terminal.

Log out of `buildbox`. All three go away and the tab shows its own label again. A tab with no frame is running its foreground program on this machine.

The name is the destination you gave `ssh`. An alias from your SSH configuration shows as the alias, and an address shows as the address. Each name gets one of six colors from the theme's terminal palette. The same name gets the same color in every tab and every session, in any letter case, so two tabs on two machines usually look different from each other as well as from a local tab. Six colors can't separate every machine you own. Read the name before you type something you can't take back. A monochrome theme has one ink, so every remote tab uses it and the frame becomes a double rule that the single focus line can't be mistaken for.

The tab is marked while the program in the foreground of the terminal is `ssh`, `slogin`, `dbclient`, `telnet` or `mosh-client` and that program reads its input from the terminal. It also works when one of those runs under a wrapper, such as a script that ends in `ssh`. These cases stay unmarked.

- `git`, `rsync` and `scp` running over SSH. They give the client a pipe for input, so your keystrokes don't go to the other machine.
- A tunnel or control command such as `ssh -N`, `ssh -W` or `ssh -O`.
- A remote login started in the background, or inside `tmux` or `screen`. The multiplexer is the foreground program and hides its children.
- A shell in a container on this machine.

A remote shell can also mark the tab by reporting its own host. Many shells send their working directory to the terminal as an `OSC 7` URL that includes a host name. If that name isn't this machine's and no login program is in the foreground, the tab uses the reported name. glish sends the URL with no host name, which counts as local.

The standalone terminal window uses the same view and gets the same frame. It has no tab strip or badge.

<a id="chapter-glish-live-bridge"></a>

### Talk to the live desktop

A comma form like `,(+ 20 22)` runs inside the child `glish` process (`GLISH-USER`). When you want to query or adjust the running Generix compositor without leaving your terminal, `glish` provides two built-in IPC commands in [`glish/lisp/generix.lisp`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/generix.lisp):

- [`generix-eval`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/generix.lisp#L711) sends one form to the compositor and prints the result (exit `0` on success, `1` on evaluation or socket error). Pass `--live` (default, package `GENERIX.SESSION`) or `--sandbox` (isolated worker, package `CL-USER`), `--pkg` / `-p PKG`, `--socket` / `-s PATH`, and `--timeout` / `-t MS`. Supply the form as arguments, pass `-` to read from standard input, or pipe text into it.
- [`generix-repl`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/generix.lisp#L757) starts an interactive sub-REPL (`generix[GENERIX.SESSION]> `) with multi-line balanced Lisp forms (`... ` continuation prompt). Meta-commands switch context without restarting: `:pkg [PKG]`, `:live`, `:sandbox`, `:socket [PATH]`, `:help` (`:h`, `:?`), and `:quit` (`:q` or `Ctrl-D`) to return to `glish`. Unknown keywords such as `:foo` are evaluated as ordinary Lisp forms.

```glish
generix-eval "(package-name *package*)"
generix-eval --sandbox --pkg CL-USER "(+ 20 22)"
generix-repl --pkg GENERIX.SESSION
```

Both commands speak newline-delimited JSON-RPC 2.0 `tools/call` for [`wb_eval_lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-mcp.lisp#L692) over the desktop's local Unix socket (`--socket`, `glish.generix:*generix-mcp-socket-path*`, `$GENERIX_MCP_SOCKET`, `$XDG_RUNTIME_DIR/generix/generix-mcp.sock`, then `/tmp/generix-mcp.sock`). On the [practice desktop](DESKTOP.md#chapter-inside-generix-practice), point `--socket` or `GENERIX_MCP_SOCKET` at `P/run/generix/generix-mcp.sock` so you do not evaluate in your outer desktop by mistake. Because the client is pure SBCL with no sockets opened at load time, it stays image-dump safe.

### Under the hood

<a id="chapter-glish-numbers"></a>

#### Send numbers through a pipe

Suppose the devices draw 20 and 22 watts. In the same tab, try this pipeline.

```glish
,(list 20 22) | ,(reduce #'+ *pipe-input*)
```

Expect `42`. Now insert a program that copies its input unchanged. What type reaches the next Lisp stage?

```glish
,(list 20 22) | /usr/bin/cat | ,(mapcar #'stringp (lines))
```

Two lines containing `T`. You can get your total back by making the conversion explicit.

```glish
,(list 20 22) | /usr/bin/cat | ,(reduce #'+ (mapcar #'parse-integer (lines)))
```

In [`glish/lisp/eval.lisp`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/eval.lisp), start with `expand-word` for the bracket experiment and `stage-supports-lisp-object-p` for the pipe. Adjacent Lisp stages can hand each other an object through `*pipe-input*`. An external process receives bytes on a file descriptor. `write-for-pipe` walks this list and prints each number on its own line. `lines` in [`glish/lisp/builtins.lisp`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/builtins.lisp) reads strings on the other side. The identity program copied every byte. Putting it there changed which interface the endpoints used.

#### Keep the names until the last moment

```glish
,(list (cons "Desk lamp" 20) (cons "Fan" 22)) | ,(mapcar #'cdr *pipe-input*) | ,(reduce #'+ *pipe-input*)
```

Here the middle stage can take `cdr` because it receives pairs. If an external tool needs this information, choose a representation it understands before handing it the data. A printed Lisp object makes a poor interchange format for arbitrary device names. A character such as a newline can be part of a name.

### System design

<a id="chapter-glish-send"></a>

#### What did Send actually do?

Leave a fresh glish prompt idle in normal shell mode. Return to [Editor](#chapter-editor-point), put the cursor inside `(+ 20 22)` on a line by itself and press `Ctrl+Shift+G`. Expect the workspace to change, the comma to appear before the expression and glish to print `42`. The Editor's evaluation target played no part.

Trace [`send-to-lisp-shell`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L147) in [`generix/apps/workbench/workbench-terminal.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-terminal.lisp). It takes your selection, a form at point or the current line, trims it, adds a comma to a leading opening parenthesis and writes text plus Return to a terminal. The command [`open-workbench-lisp-shell`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-terminal.lisp#L534) merely opens the workspace. The child in [`glish/lisp/main.lisp`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/main.lisp) owns the language.

The bridge checks that the active tab started the configured glish executable. A successful write means the pseudo-terminal accepted the bytes. A program running **inside** that shell can still be reading its input. Check the prompt yourself. When that program is a [remote login](#chapter-glish-remote), the line still goes, and the status line reads **Sent to the remote shell on** followed by the host. A remote glish is a reasonable place to send a form. A remote `bash` isn't. If you need an execution result with an identity and a lifecycle, study [the session protocol](SESSIONS.md#chapter-cl-side2) before building an integration around terminal output.

<a id="chapter-glish-remote-probe"></a>

#### How a tab learns it is remote

The shell can't be trusted to say where it is. A plain `bash` on the far side sends nothing, and whatever the far side does send is output that any program there can write. So [`generix/c/term_emu.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/term_emu.c) asks the kernel on this machine. The terminal already polls its pseudo-terminal every frame. Four times a second that poll also asks which process group holds the terminal's foreground, with `tcgetpgrp` on the controlling side. It reads the leader's name from `/proc/PID/comm`. If the name is one of the five login programs, it checks that `/proc/PID/fd/0` points at this terminal's own device and then parses `/proc/PID/cmdline` for the destination. If the leader is something else, it follows `/proc/PID/task/PID/children` through at most 32 processes and five levels looking for a login program that kept the terminal as its input.

Predict what `ssh buildbox uptime` does to the tab. It is marked for as long as the command runs, because `ssh` inherits the terminal for input even when the remote command never reads it. Now predict `echo hello | ssh buildbox cat`. The input is a pipe, so the tab stays unmarked.

The two sources have a fixed order. A login program the terminal saw for itself decides the answer, and an `OSC 7` host is used only when there is none. Output from the far side can therefore add a mark but can't remove one or change its name. A reported host is forgotten whenever the foreground login program changes, so a name left behind by a closed session doesn't stick to a local prompt.

The result reaches Lisp as ordinary terminal metadata, like a title change. [`terminal-remote-host`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/terminal.lisp#L1070) in [`generix/lisp/terminal.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/terminal.lisp) returns the cached name or `NIL`, and [`terminal-remote-accent`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/terminal.lisp#L919) returns the color for the current theme. Both are free to call from a render method. The check itself runs in C on fixed buffers, so an idle terminal still allocates nothing. The view draws the frame. [`generix/apps/workbench/workbench-terminal.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-terminal.lisp) adds the tab label, the stripe and the badge.

To look at the decision for one command line without starting anything, ask from the [REPL](#chapter-repl).

```lisp
(generix.terminal:terminal-remote-host-from-argv "ssh" '("ssh" "-p" "2222" "me@buildbox"))
(generix.terminal:terminal-remote-host-from-argv "ssh" '("ssh" "-N" "-L" "8080:localhost:80" "buildbox"))
```

Expect `"buildbox"` and `NIL`.

<a id="chapter-glish-viewport"></a>

#### Sizing the viewport before the shell starts

When Workbench opens a new glish tab in [`generix/apps/workbench/workbench-terminal.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-terminal.lisp), it attaches and lays out the terminal widget **before** spawning the child PTY so `glish` inherits the real column and row geometry instead of starting at a default 80×24 and immediately receiving a resize burst. Inside [`generix/lisp/terminal.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/terminal.lisp), `%term-interior-physical-bounds`, `%sync-term-metrics`, and `%resize-to-geometry` derive columns and rows from physical pixel cell sizes at the output's HiDPI scale factor so fractional scaling does not clip the right or bottom edge, while [`generix/c/term_emu.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/term_emu.c) preserves cursor visibility cleanly during vertical shrink.

Each new shell starts its own Lisp process. The `build-image` target in [`glish/Makefile`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/Makefile) saves the core uncompressed. This takes more disk space, but a new shell can map the core directly and several shells can share clean pages. To compare their memory use on Linux, add up the `Pss` entries in each process's `/proc/PID/smaps_rollup`. Adding resident sizes counts shared pages more than once.

<a id="chapter-glish-inherit"></a>

#### What the shell doesn't inherit

An installed desktop runs with settings meant for itself. `SBCL_HOME` names the compiler files it was built with. `LD_LIBRARY_PATH`, `GENERIX_DIR` and `GLISP_DIR` point into its own generation, and `GENERIX_HAL_BACKEND` can name the display hardware. In a new glish tab, look for the first one.

```sh
printenv SBCL_HOME || echo absent
```

Expect `absent`. Now evaluate `(sb-ext:posix-getenv "SBCL_HOME")` in the [REPL](#chapter-repl). An installed desktop answers with a path inside its generation. The setting stopped at the terminal, and it has to. After a system upgrade, a plain `sbcl` handed the desktop's older files stops with **core was built for runtime** before it reads your program.

Terminals, apps started from the desktop and commands typed in the Lisp Shell all leave out the names returned by [`desktop-only-settings`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/async-jobs.lisp#L81) in [`generix/lisp/async-jobs.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/async-jobs.lisp). A path is on that list only while it points into the running generation, so an `SBCL_HOME` you set to your own build is passed on. `LILAC_DESKTOP_GENERATION` is passed on too, because programs use it to tell which desktop they are in. Helpers that the desktop runs for itself still inherit everything.

### See also

[REPL](#chapter-repl) · [Buffers and pins](#chapter-workbench-tools) · [Terminals](SESSIONS.md#chapter-terminals) · [Shaders](#chapter-shaders)

[Back to contents](#contents)

---

<a id="chapter-shell-state"></a>

## 12 · What survives a glish subshell?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc glish@0997500. This preview uses different or uncommitted sources.

You want to try a different color for the desk lamp. An external program reads the color from its environment. A Lisp preview remembers the last shade you chose. Can you put both changes in a subshell and walk away?

<a id="chapter-shell-state-trial"></a>

### A trial in parentheses

Use a fresh disposable [glish tab](#chapter-glish-prompt) in Workbench. Stay at the ordinary shell prompt. These probes stand in for the lamp. They print words and leave the hardware alone. Enter one line at a time.

```glish
/usr/bin/printenv HB_LAMP || echo absent
```

```glish
,(get 'hb-lamp :shade "empty")
```

Expect `absent` and `empty`. Use a clean tab with the stock setup if either name is already in use. The first probe asks an external program to look up one environment variable. If the lookup fails, `||` runs the fallback that prints `absent`. The second asks Lisp for a property of the symbol `HB-LAMP`. The comma introduces a Lisp expression. The quote passes the symbol itself to `get`.

Use [`cd`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/builtins.lisp#L176) to move to a known directory. Then use [`export`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/builtins.lisp#L203) to give child programs a default color.

```glish
cd /usr
```

```glish
export HB_LAMP=amber
```

Now try blue from the root directory. The **outer** parentheses group shell commands in a subshell. Each `&&` continues only if the preceding command succeeded. At the end, `setf` writes the property and returns its new value.

```glish
(cd / && pwd && export HB_LAMP=blue && /usr/bin/printenv HB_LAMP && ,(setf (get 'hb-lamp :shade) "blue"))
```

Expect three lines. The directory is `/`, the child sees `blue` and Lisp reports `blue`. Stop at the next prompt. Which of the two color probes will still say blue?

```glish
/usr/bin/printenv HB_LAMP
```

```glish
,(get 'hb-lamp :shade "empty")
```

**Amber in the child, blue in Lisp.** You can leave this tab open for the next experiment. To undo now, follow [the cleanup steps](#chapter-shell-state-undo).

### Under the hood

<a id="chapter-shell-state-directory"></a>

#### Did the process move back too?

Could glish put the old directory back on the prompt while leaving child programs in `/`? Ask [`pwd`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/builtins.lisp#L170) for the shell's record. Then ask an external program to check the directory it inherited.

```glish
pwd
```

```glish
/usr/bin/pwd
```

Both print `/usr`. Look up `subshell-node-p` in `eval-ast` in [`glish/lisp/eval.lisp`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/eval.lisp). It calls `clone-shell-state` and saves the process's working directory. Why do both?

The clone in [`glish/lisp/env.lisp`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/env.lisp) has its own variable and export tables. Inside the group, `exported-env-list` builds the environment for `printenv` from that copy. After the group, the next child gets the original tables' amber value.

Changing directories reaches further. In [`glish/lisp/builtins.lisp`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/builtins.lisp), `cd` changes the process directory before updating the shell record. Dropping the clone alone would leave the external `pwd` in `/`. The cleanup clause of `unwind-protect` tries to restore the saved directory even on an early exit. If restoration fails, the evaluator ignores the error. If the two directory checks disagree, change to a known accessible absolute path and check both again before writing relative files.

Follow `eval-lisp-source` back in the evaluator. It reads the expression in `GLISH-USER` and calls `eval` in the same Lisp image. Each use of `'hb-lamp` names the same symbol. Its property list lives on that symbol. Cloning the shell tables leaves that identity intact.

### System design

<a id="chapter-shell-state-tab"></a>

#### A new tab with a familiar path

Wait for the prompt in the first tab. Click **+ GLISH**. In the second tab try `pwd` and the [two initial probes](#chapter-shell-state-trial). With stock prompt reporting and a successful launch, expect `/usr`, `absent` and `empty`. Switch back to the first tab and repeat. You should find `/usr`, `amber` and `blue`.

The desktop starts both shells independently. The first shell can suggest where to start the second. At the prompt, [`glish/lisp/line-editor.lisp`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/line-editor.lisp) sends a terminal escape sequence called **OSC 7** carrying the directory. The emulator in [`generix/c/term_emu.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/term_emu.c) remembers the path. In [`generix/apps/workbench/workbench-terminal.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-terminal.lisp), `add-terminal-tab` looks for that report when no explicit directory was given. An empty report sends it back to the desktop process's directory. A failed directory change at launch can also leave the child there.

Before writing a relative filename, check `/usr/bin/pwd` in the new tab. The emulator starts with a copy of the launch path which can go stale. There's also a disagreement about escaping. At this revision glish sends the path verbatim. The emulator decodes percent escapes. A directory named `demo%20run` could suggest a different directory named `demo run`. If the path is wrong, change to the intended absolute path and verify it again.

Suppose you add a **Preview lamp** button beside **+ GLISH**. Opening a new tab in the right directory would still lose the lamp setting. Pass the color explicitly to the job or ask the user to launch it from the shell that exported the value. If a Lisp experiment needs fresh definitions, give it a fresh process. A matching path tells you where a program can look for files. It says little about which values it can see.

Try this distinction with a running program in [two tabs with one stopped job](#chapter-jobs-second). The second shell can start in the right directory without knowing that the job exists.

<a id="chapter-shell-state-undo"></a>

#### Put the first tab back

In the original tab, remove the property, remove the shell variable with [`unset`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/builtins.lisp#L219) and return to the previous directory. Use `cd -` only if you made no other directory changes after the trial.

```glish
,(progn (remprop 'hb-lamp :shade) (get 'hb-lamp :shade "empty"))
```

```glish
unset HB_LAMP
```

```glish
cd -
```

Look for `empty` and the starting path. Repeat the first probe for `absent`. This leaves `/usr` as the previous directory. The Lisp symbol can still exist. Its shade is gone. Once the disposable tabs are idle, you can close them.

[Back to contents](#contents)

---

<a id="chapter-jobs"></a>

## 13 · Which tab can resume my job?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc glish@0997500. This preview uses different or uncommitted sources.

You press `Ctrl+Z` in a terminal. The shell prints `Stopped` and offers another prompt. Is it safe to start the program again? The first copy could still have your half-written message in memory.

**At the original glish prompt, run `jobs -l`.** Match the command and its state. If the row says `[3]` and you want to interact with that program again, use `fg %3` there. When the row is missing, check the tab before trying another number. A different shell can have its own job 3.

<a id="chapter-jobs-reader"></a>

### Get a line back

Try this in a fresh disposable [glish tab](#chapter-glish-prompt) in Workbench. Press `Ctrl+5` and choose **+ GLISH**. Call this tab A. Use the stock Linux setup with `/usr/bin/cat`. Click in the terminal and enter one line at a time. Start with [`jobs`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/builtins.lisp#L778).

```glish
jobs -l
```

Expect no rows. If you see any, leave that shell alone and start fresh. Now run a reader that numbers its input lines. The final `&` lets you keep the prompt.

```glish
/usr/bin/cat -n &
```

```glish
jobs -l
```

If you catch it `Running`, ask again. Look for a line like this one. Your second number will vary.

```text
[1] 4812 Stopped   /usr/bin/cat -n
```

Job 1 tried to read from the terminal in the background. Linux stopped it. Give it the foreground with [`fg`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/builtins.lisp#L802).

```glish
fg %1
```

Once glish prints the command and leaves you without a prompt, type `echo amber` and press Enter. Look for a numbered line containing the **whole** phrase, including `echo`. The reader got those words. The shell would have printed only `amber`.

Press `Ctrl+Z`. Expect `[1]+ Stopped` and the prompt again. Check `jobs -l`. Both numbers should be unchanged. Leave A open.

<a id="chapter-jobs-second"></a>

#### Can a second tab help?

Choose **+ GLISH** again. In this fresh tab B, check `jobs -l`. Only if the table is empty, try `fg %1`. Expect `no such job`. Even a [matching directory](#chapter-shell-state-tab) gives B no handle on A's reader.

Return to A, verify the stopped row and try [`bg`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/builtins.lisp#L806).

```glish
bg %1
```

Check `jobs -l` again. The shell announced a restart. The reader still needs input and stops again. A calculation reading from a file might finish in the background. This reader needs the terminal.

<a id="chapter-jobs-count"></a>

#### One job left. Which one?

Give A a second reader. This one numbers only nonempty lines.

```glish
/usr/bin/cat -b &
```

Wait until `jobs -l` shows both readers stopped, `[1]` with `-n` and `[2]` with `-b`. Use `fg %1` again. Type `echo blue` and press Enter. Predict the line number before looking.

**Line 2** means the first reader kept its place through both stops. On the empty line immediately after the numbered reply, press `Ctrl+D` once. This gives the reader end of input. At an empty shell prompt the same key can exit glish. If you already see a prompt, skip the keystroke.

Look at the stock prompt. It should show `[1]`. Ask `jobs -l` before deciding what to resume. Its only row begins with `[2]`. The prompt counts jobs. The row identifies one. Confirm that the remaining command ends in `-b`. For a Lisp view, try the next probe before finishing.

### Under the hood

<a id="chapter-jobs-table"></a>

#### Ask the shell that owns the table

To repeat the exercise without a desktop, run `make try-jobs` from the Handbook checkout. Point `GENERIX_GLISH_BIN` at the built `glish` executable beside `libglish_spawn.so`. The test uses two private Linux terminals and checks which process group is in front. It can catch a shell mistake. It can't tell you whether Workbench intercepted a key.

Enter this at A's ordinary glish prompt, including the comma.

```glish
,(mapcar #'glish.jobs:job-id (glish.jobs:list-jobs))
```

Expect `2`. The expression returns a list of job IDs. The shell prints one element per line. The line editor in [`glish/lisp/line-editor.lisp`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/line-editor.lisp) takes the length of that same list and passes it to the jobs segment in [`glish/lisp/prompt.lisp`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/prompt.lisp). That's how the prompt got `1`.

Finish the reader in A.

```glish
fg %2
```

Type `echo green` and press Enter. Expect line 1. Press `Ctrl+D` once on the empty line while the reader still has the terminal. Check `jobs -l` for an empty table. You can now close the disposable tabs or keep A for one more experiment.

<a id="chapter-jobs-wait"></a>

#### Where did the exit status go?

Use A with the empty table. Enter the first command as a single line so glish gets no intervening prompt. It launches a child that immediately exits with status 7 and uses [`wait`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/builtins.lisp#L810) to collect the result.

```glish
/bin/sh -c 'exit 7' & wait %1
```

```glish
echo $?
```

Expect `7`. Try collecting it again.

```glish
wait %1
```

```glish
echo $?
```

Expect `127`. Job 1 was available for reuse when the table emptied. The first wait consumed the new entry. The second found no such job. There's another way to lose the entry. Before each prompt, [`glish/lisp/main.lisp`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/main.lisp) calls `notify-completed-jobs`. A fast background command can earn a `Done (7)` notice and disappear before you type a separate wait.

Avoid `wait %1` on a stopped reader. An explicit wait can block waiting for exit without ever continuing the job. Use `fg` to give a reader input again. After the two status checks you can close A.

### System design

<a id="chapter-jobs-control"></a>

#### Who actually gets the keystrokes?

In [`generix/lisp/terminal.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/terminal.lisp), follow `terminal-encode-key`. With ordinary terminal settings, `Ctrl+Z` becomes byte 26. Linux interprets it as a request to suspend the terminal's **foreground process group**, the set of processes currently sharing control of that terminal. The other stop in the exercise comes from a background group trying to read. The two signals are `SIGTSTP` and `SIGTTIN`. The external child starts with normal handling for both in [`glish/c/glish_spawn.c`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/c/glish_spawn.c).

A **job** is glish's record connecting a short ID and command to a process group, member processes and their state. The second number in the long listing is the group ID. A pipeline of external programs can share one group and one row. The asynchronous branch of `eval-ast` in [`glish/lisp/eval.lisp`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/eval.lisp) also supports work on a Lisp thread. The thread itself gets no such row. An empty table answers a narrower question than “Is anything running?”

Follow `fg` and `bg` from [`glish/lisp/builtins.lisp`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/builtins.lisp) to [`glish/lisp/jobs.lisp`](https://github.com/cl-LILAC/glish/blob/6dad837cdf32c4cdf31387de5654387da28d6661/lisp/jobs.lisp). Both ask the group to continue. Only `continue-job-foreground` first hands it the terminal. The foreground wait gives control back to glish on a stop or exit. A stopped foreground command gets a job entry if it needs one. That's why the same recovery works when you started a program without `&`.

If you're looking at a [SIDE2 pane](SESSIONS.md#chapter-terminals-close), the server can keep a terminal alive across changes to the layout. To resume a glish job there you need the original shell still running in that terminal and a chance to type at its prompt. Opening another shell on the same host repeats the tab B experiment. A [SIDE2 wait](SESSIONS.md#chapter-terminal-read-receipt) can succeed on an agent report while the shell still has a stopped child. For a decision about that child, look for the job row or its completion status.

[Back to contents](#contents)

---

<a id="chapter-shaders"></a>

## 14 · Predict two pixels before pressing Compile

> **Needs review.** Last checked against 2026-12-23 generix@f02456c glisp@49f0eeb. This preview uses different or uncommitted sources.

A fragment shader answers a small question many times. At this position on the surface, at this instant, what colour should the compositor draw? The answer has four channels. Red, green, blue and opacity each range from zero to one.

To drive a shader from music, start with [Remix Phosphor](APPS.md#chapter-lispamp-remix). **Edit** on a LispAmp scene such as Phosphor opens a dedicated Workbench editor with a live audio preview. Its **Save** button adds a visualizer to the deck. You can leave your desktop backdrop untouched.

For a visual patch, try [Patches](APPS.md#chapter-lispamp-patches) in the large visualizer. **Edit** on one of those scenes opens Afterimage. Use [Connect](APPS.md#chapter-afterimage-desktop) to send the current GLisp to the desktop. This keeps the running scene independent of the Workbench editor.

<a id="chapter-shaders-preview"></a>

### Stop the clock

Press `Ctrl+8` in Workbench, then choose **Backdrop** in **LispAmp**. The command [`open-shader-playground`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-shaders.lisp#L973) goes there directly, as does **Playground** in Settings. This workspace still uses the [`LispAmp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-shaders.lisp#L982) identifier so old splits keep working. When LispAmp is absent, the rail calls the workspace **Shaders**. If you've edited the source already, save a copy before changing presets. Selecting a preset replaces the editor text.

1. Choose **Plasma**. Pause the animation if the button says **PAUSE**. Press **+0.25s** twice. Watch the time and a recognisable band of colour in the preview.
2. Click **GLSL**. Find `void main()` and the line containing `uv`. Switch back to Lisp. These are two descriptions of the same picture. You edit the Lisp side.
3. Adjust a slider. A **uniform** supplies one value to every pixel in a draw. The pixels can still differ because their positions differ. Observe how the picture changes while the clock remains stopped. Reset the sliders when you're done.

Leave **APPLY BACKDROP** and **CLEAR** alone for now. The preview has its own clock and slider values. The shader program can be shared with the desktop.

To experiment on a copy of an animation, save your current editor text, invoke [`open-screensaver`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/screensaver/screensaver.lisp#L280) and choose [Remix](APPS.md#chapter-screensaver-remix). Workbench opens the new shader by name. Compile an edit and return to Screensaver to see it in motion. **Edit Lisp** loads the original when the original is selected. Applying a backdrop is optional.

### Under the hood

<a id="chapter-shaders-strip"></a>

#### A window two pixels wide

Read the following as the body of a shader. `uv` is a pair of coordinates relative to the surface. `(.x uv)` extracts the horizontal component, measured from zero on the left to one on the right.

```lisp
(vec4 (.x uv) 0.25 (- 1.0 (.x uv)) 1.0)
```

Imagine a surface two pixels wide and one high. The first pixel covers the left half. Its centre lies at one quarter. The other centre lies at three quarters. Work out the red and blue channels at each point before testing them.

Open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638) and evaluate this single form. It gives the compiler a temporary, empty registry. No preset or preference is changed.

```lisp
(let ((gx.shader:*shaders* (make-hash-table :test #'eq))) (let ((p (gx.shader:compile-shader-from-string "(vec4 (.x uv) 0.25 (- 1.0 (.x uv)) 1.0)" :name :strip))) (loop for x in '(0.25 0.75) collect (multiple-value-list (gx.shader:shader-eval-cpu p x 0.5 2 1)))))
```

Expect these two lists, in order.

```text
((0.25 0.25 0.75 1.0) (0.75 0.25 0.25 1.0))
```

The left pixel is blue with a little red and green. The right has swapped the red and blue. `glisp:compile-shader-from-string` in [`glisp/lisp/compiler.lisp`](https://github.com/cl-LILAC/glisp/blob/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf/lisp/compiler.lisp) produced both a Lisp function and GLSL source. `glisp:shader-eval-cpu` called the function with the requested point, surface dimensions and default time. As a second check, rendering the same two pixels with the standalone glisp compiler and Mesa's software GLES implementation gave `64 64 191 255` and `191 64 64 255`. Multiply by 255 and round to see why.

<a id="chapter-shaders-atlas-rows"></a>

#### Which row holds the fourth letter?

Picture twelve glyphs packed three to a row. Number them from zero. Glyphs 0, 1 and 2 share row 0. What red byte should a shader write for glyph 3?

```lisp
(let* ((i (floor (.x frag-coord))) (row (floor (/ i 3.0)))) (vec4 (/ row 255.0) 0.0 0.0 1.0))
```

On a twelve-pixel strip, read the red bytes from left to right. Expect `0 0 0 1 1 1 2 2 2 3 3 3`. The fourth pixel starts row 1. To see the boundaries in a large preview, try dividing `row` by `3.0` for display and inspect the first twelve columns. Restore the original text after the experiment.

Check the GLSL for the first division. The optimizer in [`glisp/lisp/optimize.lisp`](https://github.com/cl-LILAC/glisp/blob/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf/lisp/optimize.lisp) can replace it with multiplication by a reciprocal. If the generated text says `0.3333333`, three times that value is less than one and `floor` picks row 0 again. The literal printer in [`glisp/lisp/compiler.lisp`](https://github.com/cl-LILAC/glisp/blob/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf/lisp/compiler.lisp) now keeps enough digits to recover the original single float. For this reciprocal it emits `0.33333334`. The driver receives the same constant as the CPU. The test in [`glisp/tests/test-glisp-egl.lisp`](https://github.com/cl-LILAC/glisp/blob/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf/tests/test-glisp-egl.lisp) reads all twelve pixels back from the GPU.

<a id="chapter-shaders-sampler-precision"></a>

#### Can two channels hold one position?

Suppose a red byte locates a stem along a branch and a green byte supplies the fine adjustment. Store 127 in green and vary red from 0 through 254. When sampling at the centre of each texel, predict the brightness of this strip.

```lisp
(let* ((p (texel-fetch u-data (ivec2 (int (.x frag-coord)) 0)))
       (pos (+ (.r p) (/ (.g p) 255.0))))
  (vec4 (fract (* pos 255.0)) 0.0 0.0 1.0))
```

With an RGBA8 texture each channel reads back as its byte divided by 255. Multiplying the position by 255 leaves the red byte in the integer part. The fractional part should produce the **same red value of 127** across the strip. Run `make test-egl` in the glisp checkout to try this on the local renderer. The test allows a difference of one byte.

If you see bands, inspect the generated GLSL. A texture lookup can lose precision before the arithmetic starts. For a program with a texture uniform, GLisp emits a `sampler2D` precision declaration matching the requested arithmetic precision. Look for `precision highp sampler2D;` with the default settings. For data passes that use the fourth channel independently, request `:premultiply nil` from `glisp:shader-glsl-for` so opacity cannot scale the position.

<a id="chapter-shaders-fault"></a>

#### What does a failed edit leave behind?

Use a disposable desktop for this edit. Before touching the source or applying a backdrop, read the current name in the [Listener](DESKTOP.md#chapter-inside-generix-query).

```lisp
(setting-value :backdrop-shader)
```

Write down the result. `NIL` means classic. If it's `:PLASMA-PRISM`, skip the shared edit below. Your desktop is using the program we're about to change. The [two-pixel test](#chapter-shaders-strip) above is safe to repeat in its private registry.

In **Plasma**, copy the current source somewhere else and note the revision beside the preview time. Now replace the entire editor text with the short shader body above. Press `Ctrl+Enter`. Look for a blue-to-red gradient. Replace the red channel's `(.x uv)` with `missing` and compile again. The error should appear, but you should still see the previous gradient. Restore the original source you copied and compile it. Clicking the preset again loads the registered version, which may now be your gradient.

Trace [`shader-playground-compile`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-shaders.lisp#L617) in [`generix/apps/workbench/workbench-shaders.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-shaders.lisp). The editor passes the **selected name** into the compiler. Even writing a different name in a `define-shader` form won't protect the selected preset. Read two places together. The badge says what failed. The line with the revision and time tells you which renderer supplied the picture.

- **FAULT · LAST GOOD** means the Lisp compiler rejected your edit. The registered program and its revision survived. You should still see the gradient after typing `missing`.
- **GLES3 FAULT** can occur after the new program has registered. A different revision and **CPU** mean the new Lisp code produced the picture. **PENDING** means the preview hasn't caught up yet.
- **OK · CPU** can be a normal result on a system without a GPU backend.

Why check the revision? The old preview could keep drawing a cached GPU program after a driver rejected its replacement. Its label showed the new revision. In [`generix/tests/test-shader-desktop.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-shader-desktop.lisp) the test registers a red program and simulates that rejection twice, once with a previous GPU handle and once without it. It checks the pixels as well as the label.

#### Check the whole edit

In a private registry, try compiling two complete shaders in a single buffer.

```lisp
(let ((glisp:*shaders* (make-hash-table :test #'eq))) (nth-value 2 (glisp:compile-shader-from-string "(define-shader :red () (vec4 1.0 0.0 0.0 1.0)) (define-shader :green () (vec4 0.0 1.0 0.0 1.0))")))
```

The compiler reports the unexpected form after `DEFINE-SHADER`. Give each definition its own compile call. A raw fragment body can still contain multiple expressions. Comments after a definition are fine.

Two uniform keys also need distinct names on the GPU. For instance, both `low-band` and `low_band` become `low_band` in GLSL. The compiler reports the collision before installing either evaluator. Rename one to `high-band` and keep the built-in names such as `u-time` and `uv` free. These errors leave the previous revision running.

<a id="chapter-shaders-autodiff"></a>

#### Analytic derivatives at compile time

Because GLisp sees the typed Lisp IR before emitting GLSL or native CPU code, `(deriv expr x)`, `(grad expr p)`, and `(sdf-normal expr p)` differentiate scalar expressions at compile time in [`glisp/lisp/autodiff.lisp`](https://github.com/cl-LILAC/glisp/blob/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf/lisp/autodiff.lisp). Acyclic `define-shader-fn` helpers are inlined, differentiated in forward mode with shared primal subexpressions, and simplified through [`glisp/lisp/optimize.lisp`](https://github.com/cl-LILAC/glisp/blob/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf/lisp/optimize.lisp).

Predict the derivative of $x^3 + 2\sin(x)$ at $x = 0$: it should be $3(0)^2 + 2\cos(0) = 2$, so scaling by `0.25` gives `0.5`. Check it in a private registry:

```lisp
(let ((glisp:*shaders* (make-hash-table :test #'eq))) (let ((p (glisp:compile-shader-from-string "(let ((x (.x uv))) (vec4 (* 0.25 (deriv (+ (* x x x) (* 2.0 (sin x))) x)) 0.0 0.0 1.0))" :name :ad-check))) (multiple-value-list (glisp:shader-eval-cpu p 0.0 0.5 2 1))))
```

Expect `(0.5 0.0 0.0 1.0)`. For a 3D signed-distance field, `(sdf-normal (map-scene p u-time) p)` produces an analytic surface normal in a single SDF evaluation on both GPU and CPU instead of six finite-difference taps.


### System design

<a id="chapter-shaders-apply"></a>

#### What Apply Backdrop actually shares

The Playground calls [`set-backdrop-shader`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-chrome.lisp#L1290) with the registered name. The command writes [`backdrop-shader`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L19). In [`generix/lisp/session-chrome.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-chrome.lisp), `%sync-backdrop` looks that name up again and builds the desktop draw using the active theme. The slider list and preview clock stay in Workbench. If the desktop already uses that name, recompiling it can change the live background without another click on Apply.

The unbound [`cycle-backdrop-shader`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-chrome.lisp#L1314) command steps through a list of presets that includes the classic canvas. It starts from the current setting. Stepping through those presets can leave a custom program behind. **CLEAR** selects the classic canvas. To put a preset back, select its original program and apply it again. A custom name might have no button. If your original program is still registered, call `(generix.session:set-backdrop-shader :my-name)` in the Listener, replacing `:my-name` with the keyword you wrote down. Check the setting again. Changing the background can save your preference immediately.

To keep a custom program across sessions, preserve the Lisp source separately. The setting stores a name. On a fresh start the preset definitions come from [`glisp/lisp/library.lisp`](https://github.com/cl-LILAC/glisp/blob/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf/lisp/library.lisp).

#### Where would you add a new operator?

Generix imports the compiler from [`glisp/lisp/compiler.lisp`](https://github.com/cl-LILAC/glisp/blob/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf/lisp/compiler.lisp). The bridge in [`generix/lisp/shader.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/shader.lisp) re-exports the same functions in the `gx.shader` package and supplies theme uniforms. In the Listener, evaluate `(eq 'gx.shader:compile-shader-from-string 'glisp:compile-shader-from-string)`. The result is `T`. Try the same comparison with `gx.shader:*shaders*` and `glisp:*shaders*`. Binding either name isolates the same registry. Add the operator in glisp so both callers can use it. Rebuild the dependent system before trying the change in a running desktop.

The screensavers exercise the same CPU compiler. Before code generation, [`glisp/lisp/optimize.lisp`](https://github.com/cl-LILAC/glisp/blob/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf/lisp/optimize.lisp) folds constants, simplifies algebraic identities and swizzles, eliminates dead bindings, inlines acyclic helpers, and hoists frame-invariant (uniform-only) subexpressions with structural CSE out of the per-pixel loop. [`glisp/lisp/cpu.lisp`](https://github.com/cl-LILAC/glisp/blob/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf/lisp/cpu.lisp) lowers scalars, vectors, and matrices directly into unboxed single-floats with zero per-frame heap allocation in `glisp:render-to-sap`. On vectorizable shaders, [`glisp/lisp/simd-x86-64.lisp`](https://github.com/cl-LILAC/glisp/blob/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf/lisp/simd-x86-64.lisp) compiles 8-wide AVX2+FMA packet kernels via SBCL's `sb-simd` (guarded at runtime so older x86-64 CPUs fall back to scalar SRA) and [`glisp/lisp/simd-arm64.lisp`](https://github.com/cl-LILAC/glisp/blob/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf/lisp/simd-arm64.lisp) provides the 4-wide ARM64 NEON packet backend. [`glisp/lisp/workers.lisp`](https://github.com/cl-LILAC/glisp/blob/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf/lisp/workers.lisp) partitions scanlines across a persistent zero-allocation worker pool controlled by `glisp:*cpu-render-threads*`, `glisp:*cpu-use-simd*`, and `glisp:shutdown-cpu-workers`. The `:byte-offset` argument of `glisp:render-to-sap` lets a caller draw into a subrectangle of an existing buffer; the caller must provide enough space for the offset, all row padding, and the last row of pixels.

Before extending the language, give the CPU evaluator and a GLES draw through [`glisp/lisp/egl.lisp`](https://github.com/cl-LILAC/glisp/blob/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf/lisp/egl.lisp) the same two-pixel input. Compare the channels. Then try a missing symbol and check that the old program still evaluates. This separates language changes from colour conversion and fallback errors.

<a id="chapter-shaders-gpu-pipelines"></a>

#### Offscreen GPU pipelines, render graphs, instancing and compute

The standalone surfaceless EGL/GLES runtime in [`glisp/c/glisp_egl.c`](https://github.com/cl-LILAC/glisp/blob/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf/c/glisp_egl.c) and [`glisp/lisp/egl.lisp`](https://github.com/cl-LILAC/glisp/blob/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf/lisp/egl.lisp) resolves GLES 3.0, GLES 3.1, and EGL extension entrypoints dynamically so one library runs across GLES 2.0, GLES 3.0, and GLES 3.1+ drivers:

- **Batched multi-pass & float FBOs:** `glisp.egl:with-egl-batch` holds one `eglMakeCurrent` across passes. Offscreen targets support `:rgba8`, `:rgba16f`, `:rgba32f`, `:r32f`, and `:rg16f`, 1–4 MRT `:outputs`, `:mipmaps t`, double-buffered async PBO readback (`egl-readback-target-async-sap`), zero-copy DMA-BUF export (`egl-target-export-dmabuf`), and driver program binary caching (`egl-get-program-binary` / `egl-load-program-binary`). [`glisp/lisp/graph.lisp`](https://github.com/cl-LILAC/glisp/blob/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf/lisp/graph.lisp) provides a declarative `make-render-graph` / `run-render-graph` executor for ping-pong simulations and multi-pass post-processing.
- **Unsigned integers & mixed precision:** The shader dialect supports `:uint`/`:uvec2`–`:uvec4`, bitwise operators, IEEE-754 bitcasts, `pcg-hash21`, `:clamp nil` for HDR targets, and per-uniform or per-local `:highp`/`:mediump`/`:lowp` qualifiers.
- **Instanced vertex + fragment pipelines & GLES 3.10 compute:** [`glisp/lisp/stages.lisp`](https://github.com/cl-LILAC/glisp/blob/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf/lisp/stages.lisp) adds `glisp:define-vertex-shader` (with `:attributes`, `:varyings`, `vertex-id`, `instance-id`, and `point-size`) and `glisp:define-compute-shader` (`#version 310 es`, `:local-size`, std430 `:buffers`, `buf-ref`, `buf-len`, `barrier`, `memory-barrier-buffer`, and SSBO atomics). In `glisp/egl`, `egl-compile-pipeline`, `egl-create-mesh`, and `egl-draw-instanced` execute `glDrawArraysInstanced`; when `egl-compute-p` is true, `egl-compile-compute`, `egl-create-ssbo`, and `egl-dispatch-compute` run GPU compute passes whose SSBO handles can attach directly to `egl-create-mesh` (`:divisor 1`) for zero-copy compute-to-instanced rendering.
- **Depth for solid meshes:** `(glisp.egl:egl-target-create w h :depth t)` keeps the nearer of two surfaces. `egl-draw-instanced` then takes `:depth` (`:write` for solid things, `:test` for smoke that solid things should hide), `:cull`, `:clear-depth` and `:first-vertex`. Counter-clockwise triangles are front faces. `egl-depth-p` says whether the loaded library can do this. DEFMESH, the 3D library behind the DEF* games, draws with it.
- **Generix HAL & desktop wiring:** [`generix/lisp/shader-hal.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/shader-hal.lisp) (`gx.shader-hal`) bridges the full `glisp/egl` API (including `with-egl-shader-batch`, `make-render-graph`, float/MRT/mipmap targets, async PBO readback, instanced pipelines, and compute SSBOs) and caches compiled driver binaries on disk in `$XDG_CACHE_HOME/generix/shaders/` (controlled by `gx.shader-hal:*egl-shader-binary-cache-p*` and cleared with `gx.shader-hal:egl-shader-clear-binary-cache`), automatically evicting stale or corrupt entries. On the standalone EGL path, animated [`generix/lisp/ui-shader-view.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-shader-view.lisp) widgets and [`generix/lisp/session-chrome.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-chrome.lisp) desktop backdrops reuse persistent offscreen FBO targets with batched double-buffered async PBO readback, while CPU fallbacks render at full 1× resolution up to 1280 px when `gx.shader:shader-simd-p` is active. On live wlroots GLES3 compositors, [`generix/c/hal_shader.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_shader.c) adds `:uint`/`:uvec2`–`:uvec4` uniform marshaling and zero-copy DMA-BUF import (`gx.shader-hal:hal-shader-import-dmabuf`, `gx.shader-hal:hal-shader-touch-dmabuf`, and `gx.shader-hal:egl-shader-present-to-hal`) so multi-pass or compute-driven `glisp/egl` targets can scan out directly in the compositor scene graph.
- **Experimental shader-drawn desktop GPU UI (`:gpu-ui`), surface materials (`:gpu-ui-materials`), & pointer highlight (`:gpu-ui-pointer-*`):** [`generix/lisp/gpu-ui.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/gpu-ui.lisp) (`generix.gpu-ui`) records toolkit primitives (`canvas-fill-rect`, `canvas-fill-machined-bevel`, `canvas-fill-drop-shadow`, `canvas-fill-disc`, `canvas-draw-line`, `canvas-draw-text`, `canvas-draw-icon`, `canvas-blit-rgba`, `canvas-blit-bgra-canvas`, and native terminal cells in `lisp/terminal.lisp`) into a pre-allocated zero-allocation display list backed by a unified shelf-packed FreeType glyph and icon atlas. Toggle [`gpu-ui`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L25) live (default `NIL` for classic CPU `RGBA-CANVAS`) via **Settings → Theme → GPU Shader UI** or [`toggle-gpu-ui`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2401) to hot-switch native windows and desktop chrome overlays (Front Panel, Top Bar, Tab Strips, Menus, Toasts, Subpanel Drawer, Foreign SSD Chrome, Hover Peek, and X-Ray) without restarting. On live wlroots or bare-metal KMS GLES compositors, [`generix/c/hal_shader.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_shader.c) and [`generix/c/hal_kms_gl.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_kms_gl.c) execute the batch directly inside the compositor's own EGL context with ping-pong double buffering (`hal_shader_create_pipeline`, `hal_shader_upload_atlas`, `hal_shader_draw_ui_batch`, `hal_shader_set_ui_env`, `hal_shader_set_ui_ptr`) using GLES 3.x instanced draws or an automatic GLES 2.0 quad-VBO fallback—eliminating a second Mesa context and DMA-BUF handoff—while Pixman/mock sessions fall back to standalone `glisp/egl`. Single-pass theme-native procedural materials controlled by [`gpu-ui-materials`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L27) (`:off`, `:subtle`, `:rich`, or `:insane`; defaults `:off` under `--minimal` while honoring explicit opt-in) scale from restrained archival cotton-paper grain and gentle brushed metal (`:subtle`), to clearly tactile laid cotton paper with pointer grazing light on Chroma Lithograph and brushed anodized metal with specular pointer catch-light on Motif (`:rich`), up to full demoscene liquid-metal Fresnel iridescence, foil-stamped paper, and monochrome CRT/LCD scanline backlight bloom (`:insane`). Pointer catch-light highlighting is independently configurable via `:gpu-ui-pointer-style` (`:auto`, `:off`, `:white`, `:warm`, `:prismatic`), `:gpu-ui-pointer-diameter` (`60..720` px), and `:gpu-ui-pointer-intensity` (`0..200%`) so hover spotlights can be tuned or disabled without affecting surface grain; compositor window layout springs (`engine-step-window-springs`), `ui-tab-view` indicator glides, and subpanel/overlay reveals step at 120 Hz via `generix.motion` and settle to 0 B idle allocation. Under `--minimal`, the pipeline automatically switches to a compact 512×512 atlas and a branch-minimal flat fragment shader when materials and pointer highlight are `:off`. Verify with `make test-gpu-ui` ([`generix/tests/test-gpu-ui.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-gpu-ui.lisp)).
- **KMS display emulation** runs on each output after window composition. Native text, terminals and bridged clients share its effect. Try [different settings on two displays](DESKTOP.md#chapter-settings-display-lab) with a CRT filter on one and **Off** on the other.

<a id="chapter-shaders-output-filter"></a>

#### Follow one display through a frame

[`generix/lisp/display-emulation.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/display-emulation.lisp) maps CRT, LCD, dot matrix, plasma, VFD and e-ink presets to the shader parameters. [`display-quality`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L37) selects a light single pass, a richer pass with curvature, convergence and bloom, or Ultra with blur and a bounded persistence tail. Off bypasses the postprocessing framebuffer.

The shared entry point in [`generix/c/hal.h`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal.h) is `hal_set_display_filter`. The optional `hal_set_output_display_filter` takes an output handle. A null configuration follows the shared default. An explicit configuration with family zero keeps this display off even when the default changes. [`generix/lisp/display-profiles.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/display-profiles.lisp) resolves the saved identity again when the output list changes.

[`generix/c/hal_kms_priv.h`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_kms_priv.h) holds each override beside its output. [`generix/c/hal_kms.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_kms.c) and [`generix/c/hal_kms_gl.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_kms_gl.c) use the same effective parameters to place the pointer and render the picture. The original side of an A/B split keeps its original pointer coordinates. A filter edit discards the affected output's temporal history. [`generix/tests/test-display-profiles.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-display-profiles.lisp) compares the captures of both heads after a single edit.

When reading back a standalone offscreen target, pass the exact width and height used at creation to `egl-readback-target-octets`. In the updated wrapper a 16 by 16 target requested as 16 by 17 returns `NIL`. The Lisp caller owns the output vector, while the native renderer knows how many rows it will write. The wrapper checks both dimensions under the context lock before allocating the vector.

### See also

[Editor](#chapter-editor) · [Settings and saves](DESKTOP.md#chapter-settings) · [The UI toolkit](BUILD.md#chapter-ui-toolkit) · [From click to frame](BUILD.md#chapter-architecture)

[Back to contents](#contents)
