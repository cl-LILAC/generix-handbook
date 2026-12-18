<!-- Generated from pages/ by make preview. Edit the chapter sources. -->

# Working in the live desktop

Generix Handbook · Draft · Generix `83b63cc`

<details>
<summary>Source revisions for this edition</summary>

- [generix](https://github.com/cl-LILAC/generix/tree/83b63cc28ed3df465b24fe0563d4416ba9cd1557) `83b63cc28ed3df465b24fe0563d4416ba9cd1557`
- [cl-side2](https://github.com/cl-LILAC/cl-side2/tree/227b01d2eb0d9e160258a7b9af8ab4271e7644dc) `227b01d2eb0d9e160258a7b9af8ab4271e7644dc`
- [lilac-os](https://github.com/cl-LILAC/lilac-os/tree/80b7f3fa86465e16c85b668fec19d2724a3e3be8) `80b7f3fa86465e16c85b668fec19d2724a3e3be8`
- [lilac-init](https://github.com/cl-LILAC/lilac-init/tree/a2d78a9887461ca42d15274c1058ac412aad4fa7) `a2d78a9887461ca42d15274c1058ac412aad4fa7`
- [herbarium](https://github.com/cl-LILAC/herbarium/tree/cfe252660a02ac046a4a5e58867d3ba434ddc528) `cfe252660a02ac046a4a5e58867d3ba434ddc528`
- [side2d](https://github.com/cl-LILAC/side2d/tree/4ffd5c9421a1cb672daa85edb82420dd05dcbd68) `4ffd5c9421a1cb672daa85edb82420dd05dcbd68`
- [cadrlet](https://github.com/cl-LILAC/cadrlet/tree/d8acd8967f9d8f109877c924e6abb4a5213da50e) `d8acd8967f9d8f109877c924e6abb4a5213da50e`
- [glish](https://github.com/cl-LILAC/glish/tree/099750024ea4c99141be79d551ba6fdd9a472d27) `099750024ea4c99141be79d551ba6fdd9a472d27`
- [glisp](https://github.com/cl-LILAC/glisp/tree/4613e5899ab5fb0803ad2179d03ad843c779e0be) `4613e5899ab5fb0803ad2179d03ad843c779e0be`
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
6. [Which Lamp did the agent change?](#chapter-notes-mcp) — Pick a local page by path, check a replacement and catch a stale writer.
7. [Find your place in a project](#chapter-workbench-tools) — Find the right copy of a file, pin a command and predict what will survive a restart.
8. [What crossed the pipe?](#chapter-glish) — Count arguments, then insert cat into a Lisp pipeline to see where numbers become text.
9. [What survives a glish subshell?](#chapter-shell-state) — Change a directory, an export and a Lisp value. Find out what reaches the next tab.
10. [Which tab can resume my job?](#chapter-jobs) — Stop a reader mid-conversation. Find the shell that can give it the keyboard again.
11. [Predict two pixels before pressing Compile](#chapter-shaders) — Read a fragment shader, test it on two pixels and see what Apply Backdrop shares.

---

<a id="chapter-workbench"></a>

## 01 · Put a command beside its source

Ask the [Generix Super-Workbench](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L3231) how it opens its own documentation. We'll leave the running command's description on one side and the Lisp that registered it on the other. You'll be able to leave the desk, return and continue reading at the same place.

<a id="chapter-workbench-examiner"></a>

### Follow the command

![The filter leaves one command. Its documentation and the Open Source button come from the running Workbench.](../examples/figures/examiner.png)

*Examiner. The filter leaves one command. Its documentation and the Open Source button come from the running Workbench.*

![The reference identifies the package and the accepted argument. Read in context takes you to a chapter that uses this command.](../examples/figures/declaration.png)

*Handbook. The reference identifies the package and the accepted argument. Read in context takes you to a chapter that uses this command.*

**On a connected desktop**, opening Workbench can connect to the local SIDE2 service and load saved hosts. Its [rail badge](SESSIONS.md#chapter-side2-views) can be active before you've visited that pane. The [practice desktop](DESKTOP.md#chapter-inside-generix-practice) turns off automatic SIDE2 connections and starts without saved hosts. Leave the connection controls alone for this exercise.

Press [`Super+e`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session.lisp#L1156). The strip on the left, the **rail**, chooses a mode for the large central area. Some modes, such as [Shaders](#chapter-shaders), have editors of their own. The **drawer** on the right can follow what you're examining across changes of mode. If two modes are already visible, click inside the one to keep and press `Ctrl+Alt+W` to work in a single pane.

1. Press [`Super+d`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L2013). This goes directly to the **Examiner** inside [`Docs`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L2906). Select **Commands** and replace any text in **Filter** with `open-workbench-docs`. Leave out package prefixes. The search checks for a substring anywhere in the displayed columns and ignores case.
2. Left-click the command row. Read the description in Inspector. You've selected a [`desktop-command`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/protocol.lisp#L600) descriptor, a Lisp object with a name, documentation and information about its implementation. Middle-click has a side effect here. It splices a reference into your Editor buffer.
3. Click **HANDBOOK** beside **OPEN SOURCE**. You should see the published command in this Workbench. **Read in context** leads back to the passage about opening Docs. Use the [Handbook in a separate window](DESKTOP.md#chapter-first-steps-handbook) if you want to keep both pages visible. Press [`Super+d`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L2013) and select the row again.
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

With Workbench focused, press [`` Super+` ``](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L2538) (Super plus the grave-accent key) twice, pausing between presses. The first **stows** it. The second brings back the same work. If another window had focus the first press would have brought Workbench forward instead.

**POP OUT** invokes [`pop-out-super-workbench`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L2531). The window floats across Activity switches and the drawer closes to give you room. **DOCK** invokes [`dock-super-workbench`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L2534), tiles the window in the current Activity and opens the drawer.

Closing the window normally tears down live resources. Save work you need before doing that. Stowing keeps it in memory and gives you no protection against losing the session. Try [stowing a stopped calculation](BUILD.md#chapter-lifetimes-rows) and see if you can still answer its question.

### Under the hood

<a id="chapter-workbench-docs"></a>

#### Which Docs did I open?

`Ctrl+4` selects a mode. That mode has another selector inside it. **Examiner** shows live registries, **Guided Tour** opens lessons with their own buffers and evaluators, **Quick guides** shows built-in help and **Handbook** can mount a separate reader. Without a registered reader the Handbook link falls back to Quick guides. Pick **Examiner** to return to the registry buttons.

Look up [`open-workbench-docs`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L2013) in [`generix/apps/workbench/workbench.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp). A caller can pass an existing Workbench directly. Otherwise `surface-workbench` brings the session's Workbench here. The command asks for the last registry section. `display-docs` preserves the filter unless explicitly asked to clear it. An empty Workers list might mean your command name is still in Filter.

`refresh-docs` joins two sorts of evidence under **Keymaps**. Registry rows come from `docs-rows` in [`generix/apps/workbench/workbench-tour.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-tour.lisp). The local Workbench shortcut table lives separately in `*shortcut-rows*`. Check a surprising shortcut against the handler. A help row alone can't tell you whether a focused control receives a keystroke.

Try narrowing the filter until your selected row disappears. Both buttons above the results should turn grey. The Examiner holds onto the descriptor until the selection goes away. Source navigation asks the running definition where it came from. The Handbook asks the edition for a declaration with that kind and name. For commands and protocols it checks the Lisp package too. A newly loaded definition might have source but no passage in the published book.

<a id="chapter-workbench-registrations"></a>

#### Find the registration behind a control

Go back to the Examiner and pick **Apps**. Filter for `lisp-workbench`. The row gives the default Activity from a [`desktop-application`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/protocol.lisp#L588). Move the window to another Activity and the registration still says the same thing. A change of location belongs to the window.

Try **Settings** with `editor-font-size`. This [`desktop-setting`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/protocol.lisp#L594) row includes a value and who last set it. Switch to **Protocols** and replace the filter with `window-protocol`. The number beside this [`desktop-protocol`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/protocol.lisp#L597) counts the generic operations in [`window-protocol`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/windows.lisp#L7). Open a second window and predict what will happen to that count.

Clear the filter and choose **Workers** before and after a sandbox evaluation in [scratch](#chapter-editor-point). If a [`worker-handle`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/protocol.lisp#L603) appears, look for its PID and job count. Compare them after a second evaluation. A rising count on the same PID helps explain why a definition can still be there on the next run. The row can disappear when the worker exits.

<a id="chapter-workbench-owner"></a>

#### Following the pane

Find [`workbench-split-open`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L849) and `%mount-secondary-split-pane`. The Workbench keeps a deck of mode widgets. To split, it leaves a placeholder in the deck and reparents the chosen widget under a second frame. Closing restores the widget. This is how the filter, cursor and selection can travel together. A second Editor would require another view and a decision about which view receives operations on the current document.

There are three separate answers to "where am I?" The deck index selects the primary mode and its header actions. `workbench-focused-split` records which side to keep. The UI root's focused node receives ordinary typing. The Workbench's `app-handle-key` around method gets a chance before that last step. For example, `Alt+P` can toggle the Notes sidebar even while you work in the opposite pane, because it checks **both** visible modes.

<a id="chapter-workbench-mode"></a>

#### Ask a client which side owns the header

Follow [the practice connection check](SESSIONS.md#chapter-agent-tools-practice) first. Attach explicitly to `P/run/generix/workbench-mcp.sock` under the printed temporary home. Confirm `wb_status.socket_path` matches before continuing.

With a trusted client connected to that practice Workbench, recreate the Editor and Docs split. Start with Editor primary. Call [`wb_status`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp#L791) with empty arguments, then click in the Docs filter and repeat. Compare `mode`, `active_buffer_name` and `available_modes`. The first should still read `code`. The second comes from the retained Editor. Neither field tells the client where the next character will land.

To promote Docs, give [`wb_select_mode`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp#L813) these arguments. The [notes exchange](#chapter-notes-mcp-choose) shows where the arguments fit into a complete request.

```json
{"mode":"docs"}
```

Expect `previous_mode` to be `code` and `mode` to be `docs`. Look for the swapped panes. Select `code` again to reverse the swap. Choose from the published modes deliberately. Entering Notes can resume sync and entering a shell can start a process.

For a narrower experiment outside Zen, read [`wb_layout`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp#L1313) with empty arguments. Record `rail_mode`, send `{"rail_mode":"slim"}` if the rail was full, then restore `full`. Leave the other fields out. The tool changes the surrounding controls. It has no operation to put a second mode beside the first. In [`generix/apps/workbench/workbench-mcp.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp), compare the call to `select-mode` with the separate setters for the rail and drawer.

### System design

<a id="chapter-workbench-window"></a>

#### What survives a missing window?

Follow [`open-workbench`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session.lisp#L1156) in [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session.lisp). The session remembers a native window wrapper. A live wrapper can be revealed. In [`generix/lisp/windows.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/windows.lisp), check `native-window-live-p` before treating a remembered window as a usable surface. The compositor can reuse the old slot.

[`toggle-super-workbench`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L2538) exploits that separation. It destroys the native window under a dynamic `*stowing*` flag, gives the old wrapper a detached entry and marks the app stowed. The `lisp-workbench` constructor can recover that app and retire the old wrapper. The next window gets the same editor, mode tree and running jobs.

If you add a tool with a background worker, put cleanup beside `close-shell` in the normal close path and decide whether work should continue while stowed. Destroying a surface happens on both paths. Saving a file, stopping a job and dropping a view each have a different lifetime. [Next, make a buffer you can safely change.](#chapter-editor)

[Back to contents](#contents)

---

<a id="chapter-tour"></a>

## 02 · Teach Lisp a function, then take it away

A lesson can remember a function after you've erased every line of its definition. It can also forget the function while every line is still on screen. Let's make both happen.

<a id="chapter-tour-start"></a>

### Start with a prediction

Open Docs with [`Super+d`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L2013). Inside the [practice window](DESKTOP.md#chapter-inside-generix-outer), use **λ → Meta-Run...** and `>open-workbench-docs`. Click **Guided Tour** in the Docs header. The table says where each lesson normally runs. Begin with **Sandbox**. Review the code first. The worker runs with your file access and can retain definitions between attempts. Leave **Live** until you've read what the example does. Live forms run in the desktop itself and you can edit all the examples.

Choose [`Your first form`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-tour.lisp#L16). The lesson opens in Editor. Look for **Tour 1/8** above the code. Use **RUN SANDBOX** on that strip. The whole lesson runs, wherever the cursor is.

In `(+ 20 22)` the first item names a function. Lisp evaluates the arguments, then calls the function with those values. Expect a result below the line, **42**. Click in the text. If the mode says **NORMAL**, press `i` for Insert. Change `22` to `23` and run again. The result should be **43**. Click **REVERT**. Read the text again. On this card it goes back to `(+ 20 22)`.

Press `Ctrl+4` to go back to Docs. If you see the table, choose the next row directly. The **Guided Tour** button toggles back to the Examiner when you're already in the Tour. Returning to a lesson in this Workbench brings back its buffer, including your edits.

<a id="chapter-tour-square"></a>

### Separate text from a definition

Choose [`Teach Lisp a function`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-tour.lisp#L19). Read it as two instructions.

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

Choose [`Resume a stopped calculation`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-tour.lisp#L31). Look for the outer multiplication by 2. The inner expression deliberately signals an error. The `restart-case` around it offers a way to supply the missing factor.

Click **RUN SANDBOX**. In the Debugger drawer type `21` into **USE-VALUE argument** first. Then click **USE-VALUE / Supply the missing factor**. Execution resumes inside that multiplication and the result is **42**. Repeat with `-3` for **-6**.

Enter one literal. If you type `(+ 20 1)`, the argument is a list. Trying to multiply by that list can stop you again. Use **CANCEL** to abandon a stuck job, then run afresh. Cancelling a sandbox job can cost you that worker's definitions.

<a id="chapter-tour-objects"></a>

### Read the desktop without invoking a command

The next two stock forms read the live registries. Check the text if you've visited these cards before. **REVERT** on either restores the supplied text. Any side effects introduced by your own edits are yours to undo.

Choose [`Inspect a live command`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-tour.lisp#L23) and click **RUN LIVE**. The quoted name designates [`open-editor`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session.lisp#L1203). The form asks for its description. Right-click the result to open Inspector. Click **NAME**, use **Back**, then inspect **FUNCTION**. You can find the implementation without opening another editor. Middle-clicking a live result inserts a handle into your code, so stick to right-click for inspection.

Now choose [`Follow a live keybinding`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-tour.lisp#L38). Before **RUN LIVE**, look for `let`. It gives the name `binding` to the first value from a key lookup. The command lookup uses that name inside the body.

```lisp
(let ((binding (generix.protocol:lookup-key :global-wm #x40 #x65)))
  (generix.protocol:find-command binding))
```

Here `#x` introduces hexadecimal. The modifier mask `40` means Super and the keysym `65` means lowercase e. Inspect **NAME** again. On the stock desktop expect `OPEN-WORKBENCH`. Your bindings can differ. Even `NIL` is possible if the lookup yields no registered command. Click **?** in the header and check **Keymaps** for the chord. The registry also knows the optional argument, which this single-variable `let` drops.

<a id="chapter-tour-effects"></a>

### Three cards that change the desktop

You can rehearse all three by reading the forms and predicting the next value without pressing Run. For a hands-on trial use a disposable session with private configuration. A nested window can still share your settings files. Try one card at a time, wait for completion and **REVERT** before going on.

**A setting.** [`Change the window gap`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-tour.lisp#L26) queues a function using `lambda`. Inside it, `setf` writes 20 to [`window-gap`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/protocol.lisp#L610). Record the old value first. Both **RUN LIVE** and **REVERT** can trigger settings autosave. Revert writes back the value captured before the first live submission, even if you adjusted the gap elsewhere in between. Closing Workbench leaves a completed gap change in place.

**A preview.** [`Try two desktop themes`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-tour.lisp#L35) switches [`active-theme`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/theme.lisp#L1373) to Genera BeOS, or to Amiga Workbench if Genera BeOS is already active. Run twice to see both. Revert restores the original theme and [`backdrop-pattern`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/theme.lisp#L1400) only if the last preview theme is still active and the Tour is still its recorded author. A separate backdrop edit alone can be overwritten. The preview suppresses its own autosave. Another settings export during the preview can capture it.

**A rule.** [`Route a window to an Activity`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-tour.lisp#L42) creates a tiled Activity and registers a real rule for app IDs containing `tour.notebook`. It tests the match with a string. No demo window opens. Inspect **CAR** for the Activity and **CDR**, then **CAR**, for the list of matching rules. Running again reuses the Activity. Leave it empty and inactive and revert immediately. Activity creation and deletion can save configuration.

Revert removes an unchanged example rule. It keeps an Activity that's active, renamed, occupied, still referenced by a rule or changed to another layout. An ordinary Workbench close also attempts to release theme and Activity previews. [Stowing](#chapter-workbench-stow) keeps the Workbench alive. The rule matching and Activity save calls are in [session.lisp](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session.lisp).

### Under the hood

<a id="chapter-tour-targets"></a>

#### Follow the two Run paths

In [workbench.lisp](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp), [`select-card`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L2164) pairs a card with a lesson. Each lesson has its own editor buffer and evaluator. Switching cards changes the selected target. Returning via **Buffers** can leave a target selected from another card. Check the header before using a shortcut.

The lesson buttons call [`run-lesson`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-tour.lisp#L168) with an explicit target. The Editor's **EVAL FORM** and **EVAL BUFFER** use the current target and find the lesson by its buffer. Both paths meet in [`submit-lesson-source`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-tour.lisp#L153). Only the arithmetic lesson offers both targets. If the status says **Use RUN SANDBOX for this lesson**, nothing started. Use that button for the entire lesson or switch the header to **SANDBOX** for one form. Moving text to [a scratch buffer](#chapter-editor) leaves the lesson's restrictions and Revert behavior behind.

In [the evaluator](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-eval.lisp), the sandbox uses a separate worker process. LIVE uses a thread in the running image. A debugger stop identifies the job, the stop within it and a restart index. [`resume-job`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-eval.lisp#L196) checks those identifiers. The decision returns to the waiting evaluation, where [the worker code](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/worker.lisp) can invoke the actual restart on its original stack. A click left over from a previous stop cannot resume a later one.

<a id="chapter-tour-results"></a>

#### Where did the answer go?

[`workbench-sync`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L3136) observes the active job on the desktop thread. A stopped job opens Debugger. A successful one reaches [`remember-result`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L2233). Check **Output** in the drawer if you typed before the answer arrived. Output can show the value even when the submitted buffer revision is too old for an inline result.

Try the original sum once on each target. Inspect both results. The sandbox sends printed text and Workbench wraps it in a worker result object. LIVE keeps the number itself. The identical-looking answers lead to different objects, which is why the command lesson uses LIVE.

### System design

<a id="chapter-tour-queue"></a>

#### When has the change happened?

The window-gap form returns a receipt from [`queue-desktop-command`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-eval.lisp#L248). The evaluator can finish successfully with the function still queued. Workbench drains queued commands on the desktop thread and does a final drain when collecting completion. The setting setter can then notify the layout handler and the save hook. The chip alone cannot tell you whether a file was written. For the save path, follow `*setting-change-hook*` in [settings.lisp](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/settings.lisp). The exporter writes the values of all registered settings. That explains how an unrelated save could capture a theme preview.

The theme and Activity examples need the actual objects to inspect. Find `on-lesson-desktop` in [workbench-tour.lisp](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-tour.lisp). It queues a function and makes the evaluator thread wait. The desktop thread runs the change, records the result or fault and signals the waiter. This is why copying the theme form to a REPL loses something important. The helper needs the lesson that owns the preview.

To design another lesson, start with the question the square example answered. What must disappear when I press Revert, and what must stay? Read [`revert-lesson`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-tour.lisp#L173) beside `close-lesson`. A text replacement, a fresh process and a conditional change to shared desktop state each need different evidence. For a shared change, decide how you'll recognize someone else's later edit before offering to restore the old value.

[Back to contents](#contents)

---

<a id="chapter-editor"></a>

## 03 · Which expression did I run?

Put the cursor on `+` in `(* 2 (+ 3 4))`. Will Eval give you 7 or 14? There's a second question hiding here. Does that answer depend on what you've highlighted?

<a id="chapter-editor-point"></a>

### An experiment in scratch

Use forms you trust. **SANDBOX** runs in another SBCL process with your file access. It can remember earlier definitions. [Compare process IDs](DESKTOP.md#chapter-live-lisp-processes) if you're unsure which Lisp ran the last form.

1. Press `Ctrl+1` in Workbench for [`Editor`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L2900). Press `Ctrl+Shift+P`. Leave the `>` prefix in place, type `New Scratch Buffer` and press Enter on that command. Check for a fresh empty Editor and the **SANDBOX** target. Click **LIVE** to switch it back to **SANDBOX** if needed.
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

<a id="chapter-editor-jump"></a>

### Follow a call and come back

In a source checkout, revisit [the Docs command](#chapter-workbench-examiner) and open its source. Click in the name `display-docs` in the command body. Press `Alt+.` and look for the function definition. `Alt+,` returns to the saved line and column of the caller. Try `Ctrl+Shift+O` in Editor for an outline of definitions in this file.

A name written into a buffer doesn't by itself make a definition available to the running image. If the jump misses, check the symbol, package and whether that version is loaded. For text you haven't loaded, try `Ctrl+P` and type `@` followed by part of the name to search the current buffer. Cancel with Escape.

### Under the hood

<a id="chapter-editor-submission"></a>

#### What the evaluator receives

Start at [`workbench-evaluate`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L2184) in [`generix/apps/workbench/workbench.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp). The Workbench gets the buffer from its retained Editor view. It rescans up to the first 30 lines for a simple `(in-package ` prefix after leading spaces or tabs. This is a text heuristic with a `CL-USER` fallback. Put the declaration on its own line near the top or qualify symbols explicitly.

[`buffer-form-at-point`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/editor.lisp#L1981) in [`generix/lisp/editor.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/editor.lisp) returns source text and the first and last lines. It uses the Lisp reader with reading suppressed and reader evaluation disabled to find boundaries. A large buffer allows a local scan with a full scan on ambiguity. Whitespace can resolve to a nearby form. Click inside the intended expression.

The Workbench submits that text with the current revision. A Guided Tour buffer has its own lesson evaluator. The Workbench still checks one active job slot before submission. If you get **Evaluation in progress**, check the Debugger drawer for a stopped job before submitting again.

Try changing a line while a slow evaluation is under way. `remember-result` logs the completed value to Output but attaches an inline chip only for a matching revision. Undoing an edit restores text, so evaluate the restored form again for a current result. A missing chip says little about whether side effects occurred.

<a id="chapter-editor-views"></a>

#### Two editors and one long line

Try `>open-editor` in Meta-Run. The [`open-editor`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session.lisp#L1203) command finds a standalone [Lisp Editor](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/editor.lisp#L3647). Look at its list of buffers. The scratch buffer you made in Workbench belongs to the other window. If you open the same file in both places, check which copy is newer before saving.

Find `editor-core` in [`generix/lisp/editor.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/editor.lisp). Both the standalone app and the Workbench's `ui-code-view` inherit cursor movement and display preferences from this class. To see one shared decision, look for **Soft Line Wrap** in **Editor & Notes** under [`Settings`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-settings.lisp#L890) (`Ctrl+7`). Read [`editor-line-wrap`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/editor.lisp#L916) before and after toggling it. A long line breaks across rows without acquiring any newlines. Restore the original value. This is a desktop setting and can be saved as soon as you change it.

Font size follows a different rule. In [`generix/apps/workbench/workbench-settings.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-settings.lisp), compare the `:code` and `:notes` branches of `workbench-set-font-size`. Setting Editor size there updates both its view and [`editor-font-size`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/editor.lisp#L926). Adjusting Notes changes its view. Each view can keep a local override, including one restored with Workbench state. `editor-effective-font-size` consults that override before it falls back to the desktop value. To diagnose two sizes, compare the views before changing the default again.

Follow [the practice connection check](SESSIONS.md#chapter-agent-tools-practice) first. Attach explicitly to `P/run/generix/workbench-mcp.sock` under the printed temporary home. Confirm `wb_status.socket_path` matches before continuing.

To diagnose a size difference from an attached client, call [`wb_set_fonts`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp#L1292) with `{}` and compare `code` and `notes`. With permission to change a practice profile, send only `{"notes":16}`, then restore the recorded pixel size. This restores the appearance and can leave a local override. The tool checks the requested sizes together before applying them. Avoid `scale_all` for this test. It sets an absolute pixel size across several controls, including the desktop UI and SIDE2 terminal. A second call with a single size can't restore a mix of earlier values.

<a id="chapter-editor-margin"></a>

#### Read the margin without running the buffer

Make another scratch buffer and type this line. Leave the evaluation target alone.

```lisp
(cl:mapcar #'cl:1+ '(2 3))
```

Place the cursor inside `mapcar` and open **Margin** with `Ctrl+Alt+M` or **Toggle Semantic Marginalia** in the Workbench palette. Look for **SYMBOL UNDER CURSOR**, **FUNCTION** and **COMMON-LISP**. Move the cursor to the first column. **BUFFER & FILE** counts the line from 1 and the column from 0. Move back into the name. If the card seems stuck, move the mouse out of the drawer.

Try **Inspect Symbol**. Expect the symbol in the Workbench Inspector. This is the same destination as [`open-workbench-inspector`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L2584) with a supplied object. The nearby **Eval Buffer** chip runs the entire buffer. Even with **SANDBOX** selected, the margin takes its symbol information from the desktop image. A function defined only inside a worker can run successfully there and remain unresolved here.

Reopen Margin and try a different inspection path. Arm one-shot inspection with [`Super+?`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session.lisp#L1053). Press Escape to practise cancelling it. Arm it again, release the modifiers and left-click the `mapcar` chip. Look for the separate Inspector opened by [`open-inspector`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session.lisp#L1354). If you encounter [`toggle-probe-mode`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session.lisp#L1059) in older instructions, it calls the same one-shot toggle. Calling both in succession disarms it. Follow `inspect-at-point` in [`generix/lisp/session-input.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session-input.lisp) to see how the desktop intercepts the press and asks the widget for its object.

Follow [`toggle-semantic-marginalia`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-marginalia.lisp#L784) into [`generix/apps/workbench/workbench-marginalia.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-marginalia.lisp). In Editor, `%marginalia-signature-values` tracks the buffer, revision, cursor, modified flag and evaluation target. `refresh-marginalia-pane` can skip an unchanged card or defer a rebuild while you're pointing into it. Otherwise a button could disappear between press and release. With Margin selected, the toggle closes the drawer.

<a id="chapter-editor-keys"></a>

#### Where a key went

If the desktop passed the key to Workbench, trace the enclosing app before looking up the editor binding. Try `Ctrl+Shift+B` twice with Editor focused. The rail hides and returns. You'll also find that chord attached to the system browser in `ide-handle-code-key` in [`generix/apps/workbench/workbench-ide.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-ide.lisp). The Workbench around method consumes it first. Likewise `Ctrl+Alt+B` toggles the slim rail before the IDE can move backward over an expression.

The view itself handles an active prompt, definition jumps and the IDE hook before many ordinary keys. It leaves Tab for focus traversal. Use `Alt+I` for Lisp indentation. Keys that reach `editor-handle-key` still have to pass selection, clipboard and prefix handling. The shared editor has `Ctrl+C` prefix maps. The host decides whether it uses them through `editor-chords-p`.

### System design

#### Three ways to find code

The Examiner follows a **declaration**. For Lisp, `ide-jump-to-definition` asks the image about a **symbol**, tries a definition with a pathname and has a fallback through the editor's source lookup. Other languages need a ready language server for this route. Quick Jump's `@` in [`generix/apps/workbench/workbench-jump.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-jump.lisp) searches **buffer text**. A renamed function can therefore appear under its new name in one place and its old name in another.

Follow a single edit through this division of labour. A buffer owns lines, point, undo and revision. The view owns Insert or Normal and any pending chord. The host decides where to save and what to run. To add a motion that should work in both Editor and Notes, check the shared keymaps and both hosts for earlier handlers. To change how a note is saved, start at [the Notes save method](#chapter-notes). Changing a keymap there would miss menu actions that call the same save method.

[Back to contents](#contents)

---

<a id="chapter-repl"></a>

## 04 · A prompt with two interpreters

In Workbench press `Ctrl+2` to select [`REPL`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L2902). The desktop command [`open-workbench-shell`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L2580) takes you to this same prompt. Enter each of these lines separately in the REPL input, waiting for the answer before the next line.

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

For a one-off desktop question, try `(package-name *package*)` both here and in the [Presentation Listener](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/apps.lisp#L244) opened by [`Super+l`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session.lisp#L1345). Expect `"GENERIX.SESSION"` in both, despite the Listener's `CL-USER>` label. Click the Listener field to type and press Escape to release its keyboard grab. It reads one Lisp form and has its own splice syntax, `(%obj …)`.

In the Workbench REPL, start a Lisp call with an opening parenthesis. Leading quote, backquote, double quote, colon and `#` also choose Lisp. The whole name of a bound variable visible in `GENERIX.SESSION`, or a number like `-42`, can take that route too. Bare `list` can go to the shell even though `list` names a Lisp function. Avoid pasting an unfamiliar line to find out which.

For a Linux command, try `pwd` before assuming anything about the current directory. The shell model has its own directory. Use `cd` with a plain directory name on a line of its own, then `pwd` again. Each ordinary external command starts a new process. Leave pipelines that need a persistent interactive shell to a terminal. The separate [glish](#chapter-glish) mode has its own input language.

Up and Down recall earlier input. `Ctrl+L` clears the transcript. For a running shell process use **INTERRUPT** or `Ctrl+C`. With no such process `Ctrl+C` clears the prompt. For suspended Lisp, look in the Debugger drawer. Pressing Enter with another line can submit new work, even while the header button says **INTERRUPT**.

### Under the hood

<a id="chapter-repl-switch"></a>

#### Read the switch before the evaluator

Find `enter-shell` in [`generix/apps/workbench/workbench.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp). It builds a Lisp shell app once, moves its widget subtree into Workbench and changes the input widget's class. Enter now calls `submit-shell`. This is why reading only the standalone shell's help can give you the wrong model.

`shell-lisp-input-p` classifies a trimmed, nonempty line without trying the Lisp reader. For numerical input it tests characters. Even `1-2` qualifies. For bare names it calls `find-symbol` and `boundp`. Binding a variable can therefore change how tomorrow's identical input is dispatched. A Lisp error stays on the Lisp path.

The Lisp branch calls `submit-evaluation` with `:live` and the session package. It competes for the same active evaluation slot as Editor. The shell branch calls `shell-run-command` in [`generix/lisp/shell.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/shell.lisp). It handles `cd` and `clear` itself, can hand recognised full-screen programs off to another terminal and spawns ordinary commands on a pseudoterminal. That child has a separate active job slot. The header button checks this slot. The input's Return handler goes directly to `submit-shell`.

Try this small routing test in the Listener. Submit `(+ 1 2) (+ 4 5)` as a single line. Expect 3. In [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session.lisp), [`eval-listener`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session.lisp#L1094) forwards to `session-eval-listener-input`. It clears the input, calls `read-from-string` once and evaluates the first form. It ignores the returned position where a reader could continue. To run both expressions deliberately and see both answers, enter `(list (+ 1 2) (+ 4 5))`. Keep Listener experiments short and trusted. This is the desktop process.

<a id="chapter-repl-retention"></a>

#### Why a reference expires

Follow `shell-result` to `wire-shell-rows` and `splice-doc-object`. Symbols can be inserted as quoted names. Other objects get negative IDs in a shared live table. Each Workbench keeps the latest 64 such references across these splices, including Docs. [`result-object`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L1221) checks the second return value of `gethash` so it can distinguish a retained `nil` from a missing entry.

Middle-clicking an inline **LIVE** result in Editor uses the evaluation's positive job ID instead. Its retention depends on a separate list of 32 Editor result chips, including sandbox results. A sandbox chip inserts a string containing the printed result. Ordinary close drops both sets of live references. Clearing a transcript and disposing of the Workbench have different effects.

### System design

#### Decide what crosses the boundary

Three screens can present clickable results. The Listener stores exact splices on its own app in [`generix/lisp/apps.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/apps.lisp). The Workbench evaluator in [`generix/apps/workbench/workbench-eval.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-eval.lisp) can deliver a live value to the REPL or Editor. A process writing text to a pseudoterminal gives the shell a chance to recognise a pathname or source location and construct a new presentation from it.

If you're designing a tool that reports a source error, try both paths. Print a file and line for a shell user. Return an object containing the source location and condition for a live Lisp user. Test whether the file opens after a restart and whether the condition can still be inspected. That separates the durable address of a piece of source from a temporary handle to an event in this image.

[Back to contents](#contents)

---

<a id="chapter-notes"></a>

## 05 · What will Save do to this note?

You have two copies of a checklist with the same title. Look above the text. A name ending in `.md` identifies a local SilverBullet page. **Switchyard note** identifies a remote note. This distinction matters before the first keystroke. Remote edits can be sent automatically. Local page writes need an explicit save and may then be synchronised by another program.

Opening Notes can resume queued writes from a previous session. Use a clean practice profile if you have outstanding work. In this edition ordinary save, automatic retry and **SYNC NOW** leave conflicts for you to resolve one at a time. If your build says **SYNC NOW keeps your copy**, that earlier version can overwrite other edits. Preserve both copies before using it.

<a id="chapter-notes-pages"></a>

### Find a page without publishing anything

Press `Ctrl+3` to select [`Notes`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L2904). From elsewhere on the desktop, [`open-workbench-notes`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L2582) brings Workbench forward and selects the same mode. If the sidebar is hidden use **PAGES** or `Alt+P`. The local inventory can arrive while the header still says **Reading Switchyard**. Click a section or folder to fold or expand it. Type part of a title or identifier in **Find**. The list goes flat and matches letters in order, ignoring case and gaps. It doesn't search the body.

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

Follow [`page`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-notes.lisp#L67) to the three lines that define a notebook entry. Look for `id` and `revision` in the last line. Where are the functions that read them? Common Lisp's `defstruct` makes those functions for you. By default, the name of each reader joins the structure name to the slot name with a hyphen. Try predicting the name of the reader for `title`, then check the next form. That's why the next two reader links take you back to the same structure.

In [`generix/apps/workbench/workbench-notes.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-notes.lisp), `scan-pages` walks the notebook under `*notes-dir*`. It skips symlinks, names beginning with a dot or underscore and files without the lowercase `md` extension. The first `# ` heading in the first hundred lines supplies the title, falling back to the filename stem. The local [`page-id`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-notes.lisp#L67) is the relative name without the extension.

`visit-note` can reuse the same file buffer as Editor. `edit-note` associates that exact buffer with a page in the notebook's table. The `save-document` around method uses the association to select a store. For a local page, `atomic-note-save` checks the path and compares a saved version with the file before renaming a temporary replacement. That version includes the original text. Even a same-size rewrite in the same timestamp tick can be detected.

For a remote note the editor revision counts local changes. [`page-revision`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-notes.lisp#L67) comes from the provider. The entry also holds the remote revision on which the edit is based. Seeing a newer revision in the list doesn't make it safe to publish over it.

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

## 06 · Which Lamp did the agent change?

The lamp on the bench has survived a second test. You want an agent to change `Count 1` to `Count 2` in the log. An old lamp has its own log in the archive. Both pages start with `# Lamp`. How much authority would you give the agent on the strength of that heading?

Work through the exchange below as a transcript. The Handbook test replays it in a disposable notebook. In a real session even the first response can disclose private page names and paths to the client. A write can change a file with no Workbench window open. Keep the example out of your everyday notebook.

<a id="chapter-notes-mcp-choose"></a>

### Set a stopping point

Give the agent the first part of the job in words.

> List notes matching Lamp. Show me only local IDs and titles. Wait for me to choose a page before reading any body. Don't write anything.

An MCP client can ask [`wb_list_notes`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp#L998) with this single JSON-RPC line. The outer `id` pairs a reply with a request. Later you'll see a second `id` inside `arguments` that names a page.

```json
{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"wb_list_notes","arguments":{"query":"lamp"}}}
```

Look in `result.structuredContent`. Check `notes_dir` against the intended notebook on the server. In the exercise `count` is 2 and the two rows in `notes` differ in exactly the columns you need.

```text
kind   title   id             path relative to the notebook
local  Lamp    Archive/Run    Archive/Run.md
local  Lamp    Bench/Run      Bench/Run.md
```

Each actual `path` includes the root. A live Workbench may also supply cached Switchyard pages and other sources. Keep the **kind** with the ID. A remote row can have the same ID as a local file. Both the read and write tools here target local pages exclusively. For a remote change use [Notes and its review controls](#chapter-notes-conflict).

Try to predict the result of this impatient request to [`wb_read_note`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp#L1042).

```json
{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"wb_read_note","arguments":{"id":"Lamp"}}}
```

The reply has `error.code` equal to `-32602`. Its message calls the name ambiguous and points back to `wb_list_notes`. Older versions returned the first match, which here would have been the retired lamp. In either version, choose the path before asking for text.

<a id="chapter-notes-mcp-replace"></a>

### Verify the whole replacement

Authorize a read of the bench log. The returned `kind`, `id` and `path` should agree with your choice. Stop on any discrepancy, including a change in case. For instance, reading `bench/run` can find `Bench/Run` while writing `bench/run` can create a second file on a case-sensitive filesystem.

```json
{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"wb_read_note","arguments":{"id":"Bench/Run"}}}
```

Here is the complete `content`, including a newline after the last line.

```text
# Lamp
Count 1
Keep λ
```

If you have edits open, settle them with the person or program holding the buffer first. Read again after saving. Keep the original text and ask for a preview with that one digit changed. Only after reviewing it, authorize one call to [`wb_write_note`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp#L1092) with the literal relative filename or its ID. It replaces the **entire** page. Sending only the changed line discards both the heading and the reminder.

```json
{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"wb_write_note","arguments":{"id":"Bench/Run","content":"# Lamp\nCount 2\nKeep λ\n"}}}
```

Check for a top-level `error` first, then for `result.isError` set to true. Either calls for investigation. On success, check `structuredContent.ok`, the returned ID and the full path. The receipt says `bytes` is 23. There are 22 characters including newlines and the lambda takes two bytes in UTF-8. Even a perfectly matching byte count proves little here. The old page was also 23 bytes. Read the exact path again with a fresh request number and compare the entire body.

<a id="chapter-notes-mcp-repair"></a>

### When the title starts working again

Suppose someone tries to fix the ambiguous read by writing the ID `Lamp` with the heading `# Hold`. In the exercise this creates a third file, `Lamp.md`. A subsequent read of `Lamp` succeeds and returns the heading **Hold**. The literal path now wins. Listing `lamp` finds all three because the filter checks IDs as well as titles.

Stop further writes. List again, keep the paths, then read the affected local pages individually with permission. Compare them with your saved originals. If the extra page is new, preserve anything useful and move it out of the notebook with your file manager after checking for open edits. If it already existed, you may need an earlier copy from backup or version history. These three tools offer no undo. A timeout also warrants a read before any retry. The disk change can precede a lost reply.

### Under the hood

<a id="chapter-notes-mcp-dispatch"></a>

#### Follow the writer

From a configured Handbook checkout, replay the experiment with the Workbench tests.

```sh
make workbench-test
```

The test in `tests/notes-mcp.lisp` sends those four literal lines through [`handle-workbench-mcp-json-line`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp#L1504) in a private process. It binds the notebook directory to a fresh temporary directory, with no server, session or live application. [`wb_status`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp#L791) reports `no_workbench` there. All three local note operations still work. Look for `Notes MCP checked duplicate titles, mixed sources, literal writes and stale saves.`

Start in [`generix/apps/workbench/workbench-mcp.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp). Look for the entry pairing the string `wb_write_note` with [`%tool-wb-write-note`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp#L1092). This handler receives a parsed arguments object. It has enough information to construct the destination from `*notes-dir*` and `id` alone. The application only comes in for a best-effort refresh of the local page list after writing. An open editor can still show an older buffer.

Follow the other two entries to see where spelling matters.

- [`%tool-wb-list-notes`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp#L998) starts with [`scan-pages`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-notes.lisp#L126). [`markdown-title`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-notes.lisp#L121) takes the first line beginning with `# ` within the first hundred lines, falling back to the filename stem. The filter looks for a contiguous substring ignoring case. Searching for `Count` returns zero in the exercise. Compare the gap-tolerant [sidebar Find](#chapter-notes-pages).
- In a live Notes model the list can add cached rows and call registered sources. It removes duplicates by kind and ID, using the title when the ID is absent. The test installs one synthetic cached row alongside its local namesake. Both survive. Reading that ID still returns local text.
- [`%tool-wb-read-note`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp#L1042) tries the literal relative path first. Fallback requires a unique case-insensitive ID match or, failing a match there, a unique case-insensitive title. The writer skips fallback entirely. Both accept an optional final `.md`.

Try a second puzzle with two real filenames, `Run.2.md` and `Run.2.md.md`. Which IDs should the list return? The Notes sidebar can use the stems `Run.2` and `Run.2.md` internally. Passing those strings to the MCP writer would send both writes to the first file. So the MCP list returns `Run.2` and `Run.2.md.md`. Copy the ID exactly, including any repeated suffix. Preserve leading spaces too. A file called ` Plan.md` can live next to `Plan.md`.

There is another subtlety in that first period. In Lisp, printing a pathname with no type can escape a period in its name with a backslash. Workbench rejects backslashes in local IDs. To keep the ID usable, the scanner takes the relative pathname beneath the notebook root and converts its stem with `sb-ext:native-namestring`. The reverse trip uses `sb-ext:parse-native-namestring` so a bracket in a filename stays literal even while checking each directory for symbolic links.

Try following `Bench [1]/Run?.*.md` from a list to an open buffer in [`generix/tests/test-workbench-mcp.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/tests/test-workbench-mcp.lisp). The same `path` goes into [`wb_open_file`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp#L849) and comes back as an ordinary filename. The asterisk is a character on disk. Older Workbench replies used Lisp escapes. When both spellings could name different files the opener refuses to guess. Once it's open, the [retained copy](#chapter-workbench-tools-open-call) might have edits you haven't seen on disk.

<a id="chapter-notes-mcp-stale"></a>

#### Give two writers the same starting text

Compare two saves in the test. Record the first text and file status using [`file-version`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L1677). The version includes the complete original text alongside device, inode, modification time and size. Use the MCP call to change the digit. Then try to save the stale text with the editor's original version via [`atomic-note-save`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-notes.lisp#L1123). It signals **Page changed on disk**. The bench log still says 2.

Now let a second MCP request submit the old body. It succeeds. The log says 1 again. The fixture restores 2 and verifies that the archive never changed. The crucial difference is when each writer first took its version. The editor kept the one from opening the file. The MCP writer took a fresh one when the replacement request arrived. By then the value 2 was already on disk.

### System design

<a id="chapter-notes-mcp-promise"></a>

#### What should a successful write promise?

In [`generix/apps/workbench/workbench-notes.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-notes.lisp), [`write-note-atomically`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-notes.lisp#L663) writes a temporary file beside the destination and syncs its contents. How does it give the complete file its final name?

- **New page.** Both [Calendar](DESKTOP.md#chapter-calendar-note) and a new MCP write use a hard link. Suppose another program creates the named document immediately after the writer's last check. The link fails. The other file survives. The directory must support hard links.
- **Existing page.** The writer renames the temporary file over the destination. Beforehand it has to preserve the original owner, group and ordinary permission bits. Why that order? Suppose a research group shares a note with mode `0640`. A temporary file can belong to the writer's default group. Copying the bits alone could let the wrong people read the note. If the writer can't retain ownership it stops. This replacement doesn't copy all extended attributes or custom access lists.

For an **existing** file there's still a gap between the last check and rename. Even within the server, [`%wb-call-in-context`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp#L270) serializes an individual dispatch. It releases the lock while the agent shows you a preview. Other programs can write independently throughout. Re-reading shrinks the risk and helps diagnose errors. It gives no reservation.

If your design requires a reviewed update, carry the version from the read into the write as an explicit precondition. For creation, let the caller require that the path **still** be absent. Today, a file that appeared before the request arrived would enter the replacement path. Decide which writers participate in enforcing those conditions before promising protection against simultaneous edits. Until then, the practical way to protect a busy notebook is to ask for the proposed change and apply it in the buffer that already owns your unsaved work.

[Back to contents](#contents)

---

<a id="chapter-workbench-tools"></a>

## 07 · Find your place in a project

Search Quick Jump for a file you opened earlier. The same name can appear several times. Which row takes you back to your edits? Start with a file that's safe to read and a known absolute path.

<a id="chapter-workbench-tools-open"></a>

### Open once and find it three ways

1. Press `Ctrl+Shift+P`, keep the `>` prefix, type `Open File` and choose **Open File…**. In the Buffers drawer, enter the absolute path of an existing UTF-8 file in **File path**. Click **Open file**. Try `Ctrl+P` and type `:3`. Check the preview, then press Enter to visit line three or the last line of a shorter file.
2. Choose **New buffer** in Buffers. Return to your file by clicking its row. Look for the cursor position you left behind. A buffer is the working text and its editing state. It can outlive its turn on screen.
3. Press `Ctrl+P` and search for the filename. Look at both the kind and the path. **BUF** selects the buffer. **RECENT** goes through file opening again. Both can lead to exactly the same buffer, even if a process outside Workbench has changed the file. Press Escape to leave the list.

**FILE** results come from the workspace index. **BUF** and **RECENT** paths suppress duplicates from that index. To search the folder of the file you're visiting, make Editor primary with `Ctrl+1` and choose **Set Workspace Root** from `Ctrl+Shift+P`. This changes a shared preference. To go back to another directory, visit a file there and repeat. A scratch buffer has no directory to contribute.

<a id="chapter-workbench-tools-pins"></a>

### Pin a route, then take it down

With your file in primary Editor, click **PIN** if the button doesn't already say **UNPIN**. This saves a rail shortcut. Visit [the Examiner](#chapter-workbench-examiner), select a command and return by clicking your new pin. Right-click that pin to remove it. Leave any pre-existing pin alone.

To pin the definition's **reference**, keep Docs primary with a command selected and use **PIN REF** in Inspector. This is a toggle too. Activating the reference inspects the current registration for that name. Other pin kinds can run a command or start a program. Inspect the kind and target in Quick Jump before activating an unfamiliar pin.

Here's the trap. Leave a command in Inspector, then switch to Editor. The same **PIN REF** control now targets the file, or finds nothing to pin in an ordinary scratch buffer. With a split open, use the mode shortcut to make the intended mode primary before pinning. Clicking in the other pane can leave the header unchanged.

<a id="chapter-workbench-tools-pin-call"></a>

### Ask a client to pin a reference

Suppose you'd like a route back to the command that opens the Examiner. An agent offers to pin it for you. Which word in its request tells you what clicking the pin will do?

Use a disposable profile with the full rail visible for this experiment. Follow [the practice connection check](SESSIONS.md#chapter-agent-tools-practice) first. Attach explicitly to `P/run/generix/workbench-mcp.sock` under the printed temporary home. Confirm `wb_status.socket_path` matches before continuing. The pin store belongs to the desktop and an edit affects every Workbench using it, including stowed ones. A list can reveal file paths and program arguments to the client. You can also follow along on paper. These are the argument objects inside [a Workbench tool call](#chapter-notes-mcp-choose).

1. Call [`wb_list_pins`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp#L1138) with `{}`. Look for the exact pair of `kind` and `target` in the example below. Stop if it already exists. You don't want to remove someone else's shortcut at the end.
2. Give [`wb_pin_item`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp#L1145) this request.

```json
{"action":"pin","kind":"reference","target":"GENERIX.WORKBENCH:OPEN-WORKBENCH-DOCS","label":"Docs lookup"}
```

3. Check the returned `pin` and list again. In a clean profile expect one pin, labelled **Docs lookup**. Click it. The Inspector should describe the command. The word that mattered was `reference`. A `command` pin with the identical target would invoke it. The label is free text.
4. Repeat the pin request with a different label. Predict whether you'll see two buttons or one. You get one with the **original** label. Repeating the request finds the existing pair and returns it.
5. To undo your addition, send this to the same tool. Check `removed`, then compare the list with the one you started with. Repeating the removal can give you `ok` true with `removed` false.

```json
{"action":"unpin","kind":"reference","target":"GENERIX.WORKBENCH:OPEN-WORKBENCH-DOCS"}
```

### Under the hood

<a id="chapter-workbench-tools-paths"></a>

#### Three roots and one file identity

[`workbench-workspace-root`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-jump.lisp#L44) in [`generix/apps/workbench/workbench-jump.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-jump.lisp) determines where Quick Jump looks. Its fallback starts with the process working directory. The [REPL shell](#chapter-repl) tracks its own directory for child processes. Opening a file takes yet another route. `open-document` passes its argument to `truename`, so a relative path depends on Lisp's pathname defaults. Use an absolute path to remove the ambiguity.

For an index miss try **Refresh File Index** in the command palette. The scan is cached by root, breadth first, capped at 1,500 files by default and skips directories including `.git`, `build` and `node_modules`. Quick Jump ranks and limits its display separately. A newly created file can fail at either stage. Opening by absolute path bypasses both.

To inspect that distinction in the live Workbench REPL without changing the root, try these separately.

```lisp
(generix.workbench:workbench-workspace-root)
(truename ".")
```

The first asks where file discovery starts. The second asks Lisp to resolve a relative directory. Equal answers today don't imply a shared setting. [`set-workbench-workspace-root`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-jump.lisp#L52) changes a special variable and invalidates the index. It leaves pathname defaults and running shell jobs alone.

<a id="chapter-workbench-tools-retention"></a>

#### Follow a document through the cache

In [`generix/apps/workbench/workbench.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp), `read-document` looks for a matching pathname in `documents` before reading bytes. `display-buffer` registers that buffer at the front of the list and routes it to the appropriate view. `select-buffer` also selects the corresponding mode. If [Notes](#chapter-notes) has associated a page with the buffer, it can reappear in Notes even when opened via a file pin.

The limit of 32 counts **evictable** buffers. Modified buffers, the Editor's current document, lessons, active submissions and file pins have protection. Notes extends the rule for its current view, open remote entries and matching pins. A long Buffers list alone doesn't demonstrate that eviction failed. The recent list has a separate default limit of 24 paths. A recent path can remain after the buffer itself has gone.

<a id="chapter-workbench-tools-open-call"></a>

#### Which cursor moved?

Recheck the [practice socket](SESSIONS.md#chapter-agent-tools-practice) if you joined here or restarted the desktop. Try [`wb_open_file`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp#L849) on the ordinary practice file from the first exercise. Supply the absolute filename as `path` and an integer `line` of 3. Compare the returned `path`, `line`, `lines` and `mode` with what you see. The window can show your **unsaved** working copy while the caller gets its name and position. It records a recent file, selects the view and clamps a line beyond the end. It doesn't save your edits.

Now predict what happens with a retained local note. Say the file has one line on disk and three lines in Notes. Ask for line 9. In this edition you should get `mode` equal to `notes`, `lines` equal to 3 and `line` equal to 3. Editor keeps its own cursor. The suffix `.md` alone can't predict this outcome. Workbench looks up the file, then asks whether Notes owns the buffer it found.

That distinction matters for the next call. In [`generix/apps/workbench/workbench-mcp.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp), `%wb-find-buffer` defaults to the Editor buffer even when you're looking at Notes. Supply the returned full path as `name` to [`wb_read_buffer`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp#L864) and compare its text before proposing edits. A [local note read](#chapter-notes-mcp-replace) would give you the saved line.

<a id="chapter-workbench-tools-log-call"></a>

#### Check a report without switching modes

An agent says it found no warnings from an application. Ask for the arguments and receipt before drawing a conclusion. The command [`open-workbench-logs`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-logs.lisp#L522) opens the Logs workspace. The tool [`wb_query_logs`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp#L1236) can contact the configured log daemon directly, even without a Workbench window. Opening a simulated Service Manager leaves that connection alone. Review this example offline unless you have permission to share host logs with the client.

```json
{"source":"app","min_level":"warn","contains":"index","limit":5}
```

Read `online` first. A connection failure can produce a normal tool result with `online` false, zero `count`, empty `entries` and a diagnostic in `error`. With `online` true, zero means no rows survived this query. The source restricts the search to app records, the minimum admits warnings and errors, and `contains` looks in the message. A subsystem called `index` alone won't match.

In [`generix/apps/workbench/workbench-logs.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-logs.lisp), `%parse-subsystem-filter` checks for an existing keyword. If it finds one, Workbench can send it to the daemon. Otherwise the MCP handler filters the returned rows locally by name. With a limit of five, a matching sixth record could be missed. That's a reason to keep the filters and limit with any negative result. Check messages and structured `data` for private details before forwarding an extract.

### System design

<a id="chapter-workbench-tools-state"></a>

#### Choose what to remember

Trace `%current-context-pin-spec` and `activate-workbench-pin` in [`generix/apps/workbench/workbench-pins.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-pins.lisp). A file becomes a path, a local note can become a file pin and a remote entry can become an ID or title. Opening a note pin searches available pages by ID or title. Give the inventory time to arrive, and check for duplicate titles if the wrong page opens. A reference pin stores a package and name. Compare that with [a splice](#chapter-repl-retention) that can still refer to the previous descriptor after a redefinition.

Pins and Workbench state live separately in `generix/workbench-pins.sexp` and `generix/workbench-state.sexp` under `XDG_CONFIG_HOME`, defaulting to `~/.config`. Listing pins again checks the in-memory copy. `%save-pins-to-disk` suppresses write errors, so a pin that vanishes after restart warrants checking the file and directory permissions. Treat pin files as trusted configuration. A program target can be an argument vector or a string passed to `/bin/sh -c`.

Choose **Save Workbench State** to checkpoint preferences. Normal window close also requests a save. Read `save-workbench-state` beside `restore-workbench-state`. The snapshot includes an explicit root, recent paths, layout preferences, fonts and a last mode. Restore only selects Editor, Docs or Settings from that last mode. Press `F11` to enter or leave Zen. Saving during Zen takes the hidden controls' previous settings. Neither open buffer contents nor a running terminal are reconstructed by this file.

When adding a new mode, decide which action you mean by "return". A rail pin needs a way to resolve its target again. A retained pane can keep the exact object alive while you work. A restart needs data you can reconstruct safely, especially if entering that mode would start a process or contact a service.

[Back to contents](#contents)

---

<a id="chapter-glish"></a>

## 08 · What crossed the pipe?

Someone gave you a list of devices. One is called **Desk lamp**. You need to pass each name to a program as one argument. You could quote each name by hand. What if the list came from a Lisp function?

<a id="chapter-glish-prompt"></a>

### Establish which prompt has the keyboard

Open Workbench with [`Super+e`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session.lisp#L1156) and press `Ctrl+5`. Choose **+ GLISH** for a new tab. The [`glish`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-terminal.lisp#L440) workspace also accepts programs from pins. An existing tab might be busy running one.

The command [`open-workbench-terminal`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-terminal.lisp#L435) is an alias for the glish workspace. A client selecting `terminal` through [the mode tool](#chapter-workbench-mode) gets `lisp-shell` back. Selecting `shell` there goes to the [REPL](#chapter-repl). Check the actual prompt before sending a line, especially on a restored tab.

Check the top of the new terminal. If you see **glish not found** or **sh (no glish)**, you're in the system shell. Stop here until glish is available. [`generix/lisp/terminal.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/terminal.lisp) checks the configured executable, `GENERIX_GLISH_BIN`, the search path, local builds and installation directories. The practice launcher clears the inherited environment, including `GENERIX_GLISH_BIN`. In Workbench press `Ctrl+,`, choose **glish & Logs** and put the absolute executable path in **glish Executable**. Click **APPLY**. Open a fresh **+ GLISH** tab after fixing discovery.

At the normal glish prompt, try `type pwd` and `which pwd`. [`type`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/builtins.lisp#L594) can report a builtin while [`which`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/builtins.lisp#L612) finds a file. The first looks inside the shell as well. Try [giving a function the same name as a builtin](SESSIONS.md#chapter-command-lines-shell) to see a case where the answer is misleading.

Now enter the following lines one by one.

```glish
,(package-name *package*)
,(+ 20 22)
```

Expect `GLISH-USER` and `42`. Compare the package with the [Workbench REPL](#chapter-repl-route). You have another Lisp process here. A definition in one won't automatically be available in the other. In glish the comma introduces Lisp. A bare parenthesised shell command can start a subshell. If you switched into the `λ>` Lisp input mode with `Alt+M`, press it again to return to shell syntax. The toggle is in [`glish/lisp/line-editor.lisp`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/line-editor.lisp).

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

In [`glish/lisp/eval.lisp`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/eval.lisp), start with `expand-word` for the bracket experiment and `stage-supports-lisp-object-p` for the pipe. Adjacent Lisp stages can hand each other an object through `*pipe-input*`. An external process receives bytes on a file descriptor. `write-for-pipe` walks this list and prints each number on its own line. `lines` in [`glish/lisp/builtins.lisp`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/builtins.lisp) reads strings on the other side. The identity program copied every byte. Putting it there changed which interface the endpoints used.

#### Keep the names until the last moment

```glish
,(list (cons "Desk lamp" 20) (cons "Fan" 22)) | ,(mapcar #'cdr *pipe-input*) | ,(reduce #'+ *pipe-input*)
```

Here the middle stage can take `cdr` because it receives pairs. If an external tool needs this information, choose a representation it understands before handing it the data. A printed Lisp object makes a poor interchange format for arbitrary device names. A character such as a newline can be part of a name.

### System design

<a id="chapter-glish-send"></a>

#### What did Send actually do?

Leave a fresh glish prompt idle in normal shell mode. Return to [Editor](#chapter-editor-point), put the cursor inside `(+ 20 22)` on a line by itself and press `Ctrl+Shift+G`. Expect the workspace to change, the comma to appear before the expression and glish to print `42`. The Editor's evaluation target played no part.

Trace [`send-to-lisp-shell`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp#L123) in [`generix/apps/workbench/workbench-terminal.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-terminal.lisp). It takes your selection, a form at point or the current line, trims it, adds a comma to a leading opening parenthesis and writes text plus Return to a terminal. The command [`open-workbench-lisp-shell`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-terminal.lisp#L431) merely opens the workspace. The child in [`glish/lisp/main.lisp`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/main.lisp) owns the language.

The bridge checks that the active tab started the configured glish executable. A successful write means the pseudo-terminal accepted the bytes. A program running **inside** that shell can still be reading its input. Check the prompt yourself. If you need an execution result with an identity and a lifecycle, study [the session protocol](SESSIONS.md#chapter-cl-side2) before building an integration around terminal output.

### See also

[REPL](#chapter-repl) · [Buffers and pins](#chapter-workbench-tools) · [Terminals](SESSIONS.md#chapter-terminals) · [Shaders](#chapter-shaders)

[Back to contents](#contents)

---

<a id="chapter-shell-state"></a>

## 09 · What survives a glish subshell?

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

Use [`cd`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/builtins.lisp#L160) to move to a known directory. Then use [`export`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/builtins.lisp#L186) to give child programs a default color.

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

Could glish put the old directory back on the prompt while leaving child programs in `/`? Ask [`pwd`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/builtins.lisp#L155) for the shell's record. Then ask an external program to check the directory it inherited.

```glish
pwd
```

```glish
/usr/bin/pwd
```

Both print `/usr`. Look up `subshell-node-p` in `eval-ast` in [`glish/lisp/eval.lisp`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/eval.lisp). It calls `clone-shell-state` and saves the process's working directory. Why do both?

The clone in [`glish/lisp/env.lisp`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/env.lisp) has its own variable and export tables. Inside the group, `exported-env-list` builds the environment for `printenv` from that copy. After the group, the next child gets the original tables' amber value.

Changing directories reaches further. In [`glish/lisp/builtins.lisp`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/builtins.lisp), `cd` changes the process directory before updating the shell record. Dropping the clone alone would leave the external `pwd` in `/`. The cleanup clause of `unwind-protect` tries to restore the saved directory even on an early exit. If restoration fails, the evaluator ignores the error. If the two directory checks disagree, change to a known accessible absolute path and check both again before writing relative files.

Follow `eval-lisp-source` back in the evaluator. It reads the expression in `GLISH-USER` and calls `eval` in the same Lisp image. Each use of `'hb-lamp` names the same symbol. Its property list lives on that symbol. Cloning the shell tables leaves that identity intact.

### System design

<a id="chapter-shell-state-tab"></a>

#### A new tab with a familiar path

Wait for the prompt in the first tab. Click **+ GLISH**. In the second tab try `pwd` and the [two initial probes](#chapter-shell-state-trial). With stock prompt reporting and a successful launch, expect `/usr`, `absent` and `empty`. Switch back to the first tab and repeat. You should find `/usr`, `amber` and `blue`.

The desktop starts both shells independently. The first shell can suggest where to start the second. At the prompt, [`glish/lisp/line-editor.lisp`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/line-editor.lisp) sends a terminal escape sequence called **OSC 7** carrying the directory. The emulator in [`generix/c/term_emu.c`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/c/term_emu.c) remembers the path. In [`generix/apps/workbench/workbench-terminal.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-terminal.lisp), `add-terminal-tab` looks for that report when no explicit directory was given. An empty report sends it back to the desktop process's directory. A failed directory change at launch can also leave the child there.

Before writing a relative filename, check `/usr/bin/pwd` in the new tab. The emulator starts with a copy of the launch path which can go stale. There's also a disagreement about escaping. At this revision glish sends the path verbatim. The emulator decodes percent escapes. A directory named `demo%20run` could suggest a different directory named `demo run`. If the path is wrong, change to the intended absolute path and verify it again.

Suppose you add a **Preview lamp** button beside **+ GLISH**. Opening a new tab in the right directory would still lose the lamp setting. Pass the color explicitly to the job or ask the user to launch it from the shell that exported the value. If a Lisp experiment needs fresh definitions, give it a fresh process. A matching path tells you where a program can look for files. It says little about which values it can see.

Try this distinction with a running program in [two tabs with one stopped job](#chapter-jobs-second). The second shell can start in the right directory without knowing that the job exists.

<a id="chapter-shell-state-undo"></a>

#### Put the first tab back

In the original tab, remove the property, remove the shell variable with [`unset`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/builtins.lisp#L201) and return to the previous directory. Use `cd -` only if you made no other directory changes after the trial.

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

## 10 · Which tab can resume my job?

You press `Ctrl+Z` in a terminal. The shell prints `Stopped` and offers another prompt. Is it safe to start the program again? The first copy could still have your half-written message in memory.

**At the original glish prompt, run `jobs -l`.** Match the command and its state. If the row says `[3]` and you want to interact with that program again, use `fg %3` there. When the row is missing, check the tab before trying another number. A different shell can have its own job 3.

<a id="chapter-jobs-reader"></a>

### Get a line back

Try this in a fresh disposable [glish tab](#chapter-glish-prompt) in Workbench. Press `Ctrl+5` and choose **+ GLISH**. Call this tab A. Use the stock Linux setup with `/usr/bin/cat`. Click in the terminal and enter one line at a time. Start with [`jobs`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/builtins.lisp#L740).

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

Job 1 tried to read from the terminal in the background. Linux stopped it. Give it the foreground with [`fg`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/builtins.lisp#L763).

```glish
fg %1
```

Once glish prints the command and leaves you without a prompt, type `echo amber` and press Enter. Look for a numbered line containing the **whole** phrase, including `echo`. The reader got those words. The shell would have printed only `amber`.

Press `Ctrl+Z`. Expect `[1]+ Stopped` and the prompt again. Check `jobs -l`. Both numbers should be unchanged. Leave A open.

<a id="chapter-jobs-second"></a>

#### Can a second tab help?

Choose **+ GLISH** again. In this fresh tab B, check `jobs -l`. Only if the table is empty, try `fg %1`. Expect `no such job`. Even a [matching directory](#chapter-shell-state-tab) gives B no handle on A's reader.

Return to A, verify the stopped row and try [`bg`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/builtins.lisp#L766).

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

Expect `2`. The expression returns a list of job IDs. The shell prints one element per line. The line editor in [`glish/lisp/line-editor.lisp`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/line-editor.lisp) takes the length of that same list and passes it to the jobs segment in [`glish/lisp/prompt.lisp`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/prompt.lisp). That's how the prompt got `1`.

Finish the reader in A.

```glish
fg %2
```

Type `echo green` and press Enter. Expect line 1. Press `Ctrl+D` once on the empty line while the reader still has the terminal. Check `jobs -l` for an empty table. You can now close the disposable tabs or keep A for one more experiment.

<a id="chapter-jobs-wait"></a>

#### Where did the exit status go?

Use A with the empty table. Enter the first command as a single line so glish gets no intervening prompt. It launches a child that immediately exits with status 7 and uses [`wait`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/builtins.lisp#L769) to collect the result.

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

Expect `127`. Job 1 was available for reuse when the table emptied. The first wait consumed the new entry. The second found no such job. There's another way to lose the entry. Before each prompt, [`glish/lisp/main.lisp`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/main.lisp) calls `notify-completed-jobs`. A fast background command can earn a `Done (7)` notice and disappear before you type a separate wait.

Avoid `wait %1` on a stopped reader. An explicit wait can block waiting for exit without ever continuing the job. Use `fg` to give a reader input again. After the two status checks you can close A.

### System design

<a id="chapter-jobs-control"></a>

#### Who actually gets the keystrokes?

In [`generix/lisp/terminal.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/terminal.lisp), follow `terminal-encode-key`. With ordinary terminal settings, `Ctrl+Z` becomes byte 26. Linux interprets it as a request to suspend the terminal's **foreground process group**, the set of processes currently sharing control of that terminal. The other stop in the exercise comes from a background group trying to read. The two signals are `SIGTSTP` and `SIGTTIN`. The external child starts with normal handling for both in [`glish/c/glish_spawn.c`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/c/glish_spawn.c).

A **job** is glish's record connecting a short ID and command to a process group, member processes and their state. The second number in the long listing is the group ID. A pipeline of external programs can share one group and one row. The asynchronous branch of `eval-ast` in [`glish/lisp/eval.lisp`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/eval.lisp) also supports work on a Lisp thread. The thread itself gets no such row. An empty table answers a narrower question than “Is anything running?”

Follow `fg` and `bg` from [`glish/lisp/builtins.lisp`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/builtins.lisp) to [`glish/lisp/jobs.lisp`](https://github.com/cl-LILAC/glish/blob/099750024ea4c99141be79d551ba6fdd9a472d27/lisp/jobs.lisp). Both ask the group to continue. Only `continue-job-foreground` first hands it the terminal. The foreground wait gives control back to glish on a stop or exit. A stopped foreground command gets a job entry if it needs one. That's why the same recovery works when you started a program without `&`.

If you're looking at a [SIDE2 pane](SESSIONS.md#chapter-terminals-close), the server can keep a terminal alive across changes to the layout. To resume a glish job there you need the original shell still running in that terminal and a chance to type at its prompt. Opening another shell on the same host repeats the tab B experiment. A [SIDE2 wait](SESSIONS.md#chapter-terminal-read-receipt) can succeed on an agent report while the shell still has a stopped child. For a decision about that child, look for the job row or its completion status.

[Back to contents](#contents)

---

<a id="chapter-shaders"></a>

## 11 · Predict two pixels before pressing Compile

A fragment shader answers a small question many times. At this position on the surface, at this instant, what colour should the compositor draw? The answer has four channels. Red, green, blue and opacity each range from zero to one.

<a id="chapter-shaders-preview"></a>

### Stop the clock

Enter [`Shaders`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-shaders.lisp#L859) with `Ctrl+8` in Workbench or invoke [`open-shader-playground`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-shaders.lisp#L854). If you've edited the source already, save a copy before changing presets. Selecting a preset replaces the editor text.

1. Choose **Plasma**. Pause the animation if the button says **PAUSE**. Press **+0.25s** twice. Watch the time and a recognisable band of colour in the preview.
2. Click **GLSL**. Find `void main()` and the line containing `uv`. Switch back to Lisp. These are two descriptions of the same picture. You edit the Lisp side.
3. Adjust a slider. A **uniform** supplies one value to every pixel in a draw. The pixels can still differ because their positions differ. Observe how the picture changes while the clock remains stopped. Reset the sliders when you're done.

Leave **APPLY BACKDROP** and **CLEAR** alone for now. The preview has its own clock and slider values. The shader program can be shared with the desktop.

### Under the hood

<a id="chapter-shaders-strip"></a>

#### A window two pixels wide

Read the following as the body of a shader. `uv` is a pair of coordinates relative to the surface. `(.x uv)` extracts the horizontal component, measured from zero on the left to one on the right.

```lisp
(vec4 (.x uv) 0.25 (- 1.0 (.x uv)) 1.0)
```

Imagine a surface two pixels wide and one high. The first pixel covers the left half. Its centre lies at one quarter. The other centre lies at three quarters. Work out the red and blue channels at each point before testing them.

Open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session.lisp#L1345) and evaluate this single form. It gives the compiler a temporary, empty registry. No preset or preference is changed.

```lisp
(let ((gx.shader:*shaders* (make-hash-table :test #'eq))) (let ((p (gx.shader:compile-shader-from-string "(vec4 (.x uv) 0.25 (- 1.0 (.x uv)) 1.0)" :name :strip))) (loop for x in '(0.25 0.75) collect (multiple-value-list (gx.shader:shader-eval-cpu p x 0.5 2 1)))))
```

Expect these two lists, in order.

```text
((0.25 0.25 0.75 1.0) (0.75 0.25 0.25 1.0))
```

The left pixel is blue with a little red and green. The right has swapped the red and blue. [`compile-shader-from-string`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/shader.lisp#L2401) produced both a Lisp function and GLSL source. [`shader-eval-cpu`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/shader.lisp#L2549) called the function with the requested point, surface dimensions and default time. As a second check, rendering the same two pixels with the standalone glisp compiler and Mesa's software GLES implementation gave `64 64 191 255` and `191 64 64 255`. Multiply by 255 and round to see why.

<a id="chapter-shaders-fault"></a>

#### What does a failed edit leave behind?

Use a disposable desktop for this edit. Before touching the source or applying a backdrop, read the current name in the [Listener](DESKTOP.md#chapter-inside-generix-query).

```lisp
(setting-value :backdrop-shader)
```

Write down the result. `NIL` means classic. If it's `:PLASMA-PRISM`, skip the shared edit below. Your desktop is using the program we're about to change. The [two-pixel test](#chapter-shaders-strip) above is safe to repeat in its private registry.

In **Plasma**, copy the current source somewhere else and note the revision beside the preview time. Now replace the entire editor text with the short shader body above. Press `Ctrl+Enter`. Look for a blue-to-red gradient. Replace the red channel's `(.x uv)` with `missing` and compile again. The error should appear, but you should still see the previous gradient. Restore the original source you copied and compile it. Clicking the preset again loads the registered version, which may now be your gradient.

Trace [`shader-playground-compile`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-shaders.lisp#L554) in [`generix/apps/workbench/workbench-shaders.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-shaders.lisp). The editor passes the **selected name** into the compiler. Even writing a different name in a `define-shader` form won't protect the selected preset. Read two places together. The badge says what failed. The line with the revision and time tells you which renderer supplied the picture.

- **FAULT · LAST GOOD** means the Lisp compiler rejected your edit. The registered program and its revision survived. You should still see the gradient after typing `missing`.
- **GLES3 FAULT** can occur after the new program has registered. A different revision and **CPU** mean the new Lisp code produced the picture. **PENDING** means the preview hasn't caught up yet.
- **OK · CPU** can be a normal result on a system without a GPU backend.

Why check the revision? The old preview could keep drawing a cached GPU program after a driver rejected its replacement. Its label showed the new revision. In [`generix/tests/test-shader-desktop.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/tests/test-shader-desktop.lisp) the test registers a red program and simulates that rejection twice, once with a previous GPU handle and once without it. It checks the pixels as well as the label.

### System design

<a id="chapter-shaders-apply"></a>

#### What Apply Backdrop actually shares

The Playground calls [`set-backdrop-shader`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session-chrome.lisp#L827) with the registered name. The command writes [`backdrop-shader`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/settings.lisp#L17). In [`generix/lisp/session-chrome.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session-chrome.lisp), `%sync-backdrop` looks that name up again and builds the desktop draw using the active theme. The slider list and preview clock stay in Workbench. If the desktop already uses that name, recompiling it can change the live background without another click on Apply.

The unbound [`cycle-backdrop-shader`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session-chrome.lisp#L851) command steps through a list of presets that includes the classic canvas. It starts from the current setting. Stepping through those presets can leave a custom program behind. **CLEAR** selects the classic canvas. To put a preset back, select its original program and apply it again. A custom name might have no button. If your original program is still registered, call `(generix.session:set-backdrop-shader :my-name)` in the Listener, replacing `:my-name` with the keyword you wrote down. Check the setting again. Changing the background can save your preference immediately.

To keep a custom program across sessions, preserve the Lisp source separately. The setting stores a name. On a fresh start the preset definitions come from [`generix/lisp/shader-library.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/shader-library.lisp).

#### Where would you add a new operator?

Generix builds the compiler in [`generix/lisp/shader.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/shader.lisp). The standalone glisp project builds [`glisp/lisp/compiler.lisp`](https://github.com/cl-LILAC/glisp/blob/4613e5899ab5fb0803ad2179d03ad843c779e0be/lisp/compiler.lisp) and can render offscreen through [`glisp/lisp/egl.lisp`](https://github.com/cl-LILAC/glisp/blob/4613e5899ab5fb0803ad2179d03ad843c779e0be/lisp/egl.lisp). They have separate packages and program registries. Editing glisp alone won't change the Workbench compiler.

Before extending the language, give both compilers the same two-pixel input. Compare the channels from the CPU path with a real GLES draw. Then try a missing symbol and check that the old program still evaluates. That experiment distinguishes a change in the language from a changed colour conversion or a broken fallback. It also gives you a test to keep if the compilers eventually share one implementation.

### See also

[Editor](#chapter-editor) · [Settings and saves](DESKTOP.md#chapter-settings) · [The UI toolkit](BUILD.md#chapter-ui-toolkit) · [From click to frame](BUILD.md#chapter-architecture)

[Back to contents](#contents)
