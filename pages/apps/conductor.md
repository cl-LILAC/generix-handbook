---
id: conductor
title: "Play a color"
label: "Conductor"
precis: "Play a Shelf colour, signal a finished build or light a camera when a picture arrives."
part: apps
order: 52
type: task
reader: both
status: draft
covers:
  - app:conductor
  - cmd:open-conductor
  - cmd:open-conductor-resident
  - cmd:stop-all-conductor-rules
  - sym:open-for-target
  - sym:swatch-hue
  - sym:item-pinned
  - sym:build-finished
  - sym:desktop-event
  - sym:instrument-snapshot
  - cmd:open-microbench
  - file:generix/apps/conductor/graph.lisp
  - file:generix/apps/conductor/lisp-eval.lisp
  - file:generix/apps/conductor/modules.lisp
  - file:generix/apps/conductor/documents.lisp
  - file:generix/apps/conductor/runtime.lisp
  - file:generix/apps/conductor/instruments.lisp
  - file:generix/apps/conductor/builds.lisp
  - file:generix/apps/conductor/events.lisp
  - file:generix/apps/conductor/history.lisp
  - file:generix/apps/conductor/resident.lisp
  - file:generix/apps/conductor/board.lisp
  - file:generix/apps/conductor/conductor.lisp
  - file:generix/lisp/object-shelf.lisp
  - file:generix/lisp/protocol.lisp
  - file:generix/lisp/tier1.lisp
  - file:generix/apps/microbench/ui.lisp
  - file:generix/lisp/patch-geometry.lisp
  - file:generix/tests/test-conductor.lisp
  - file:generix/tests/conductor-events.lisp
  - file:generix/tests/conductor-modules.lisp
  - file:generix/tests/conductor-resident.lisp
  - file:generix/tests/conductor-lisp.lisp
requires: []
verified: "2026-12-23 generix@9da072d"
---

# Play a color

Open **Applications → Conductor** or press {key:open-meta-run} and run {cmd:open-conductor}. The **Play a Color** example starts stopped. Leave Afterimage closed for the first experiment.

## Follow a swatch {#sample}

Click **Step** twice. The first step introduces a sample pin. The second lets the turquoise swatch through the filter. Click its card to see the eight digits of the packed color. Hover over a cable to read its type and the last value that reached it.

Click **Test** to run the whole example. **Hue** reads 174 degrees. **Glide** sets a three-second transition. The last meter shows the destination, about 48 percent of a turn. During a test no knob moves and no notification goes out.

Click **Sample** to cycle forward, or right-click to go back. Try **File** and press **Test**. The trace ends at **Is swatch?**. Now try **Gray**. It passes the swatch test, but has no hue. To drive a control with shades of gray, use **Lightness** in place of Hue.

## Change a running picture {#live}

1. Click **Choose an Afterimage control**. If no controls are available, Conductor opens Afterimage. Search for **Hue** and select **Corona / Hue**. Each window has its own entry.
2. Click **Arm**. Existing pins stay quiet. [[pixels#bands|Pick a color]] in Image Viewer. In the [[presentations#shelf|Object Shelf]], open the sample's actions and choose **Pin to Shelf**.
3. Watch the bar on the last card travel toward the mark. Pin another color before it arrives. Hue takes the shorter route around the wheel from its current position.
4. Double-click **Afterimage** or choose **Edit in Afterimage**. The same window shows the selected module and its controls. Use [[afterimage#conductor|Connect]] and the **Conductor** button to return to the board.
5. Click **Stop**. The saved knob, cables and performance take over. Closing Conductor or locking the screen releases the control too.

Opening another copy of Corona leaves the first binding in place. Closing the chosen editor or replacing its patch stops the board. Select a new control and arm it explicitly. A second board cannot arm the same control while the first one is listening.

If Conductor reports an older Afterimage, you can still test samples and build notification rules. Open [[epoch#packages|Epoch → 4 Packages]] and compare **Active** and **Session** for Afterimage. To use this desktop's built-in controls, save and close any Afterimage windows first. Select **Revert to base live...** on the app row and review the change before confirming. Reopen Afterimage and choose the control again.

## Play two controls with one pin {#instruments}

Choose **Open → Color Duet**. The Corona card contains a copy of an Afterimage patch. Start with the turquoise sample. **Test** sends a value down each cable without opening an editor.

1. Follow the top cable. Hue will travel to 174 degrees over three seconds. Follow the bottom cable. Lightness sets **Glow** to 47 percent of its range in half a second.
2. Try **Gray**. It has lightness but no hue. Only the lower cable carries a value.
3. Click **Arm**. Conductor opens the copy in Afterimage and keeps the board in front. Pin a new swatch to the Shelf. The little picture comes from the actual editor. A mark on each bar shows the destination and the fill tracks the current value.
4. Pin a lighter gray. Watch Glow change while Hue keeps its previous setting. **Stop** releases both knobs. The editor stays open.

## Make your own instrument {#copies}

Choose **+ Module → Instrument** and pick a saved patch or a factory preset. You can also drag a level output into empty space and choose **Instrument** to connect its first input. Each copy travels with the board. You can move or rename the original file later.

- Select the card and use **Inputs** to show up to six of the patch's exposed controls. Hover over a row to read the full name and trace the cable. Unplug an input before hiding it. Unwired controls keep their own settings and modulation.
- Connect at least one level to each instrument. The same output can feed several controls. With the keyboard, start at the output with **O**, select the instrument with the arrow keys and press **I**. Pick the input by name.
- **Duplicate** copies the instrument and its cables. Try giving the second Corona nine petals. Each copy gets its own editor. A board can play up to four instruments.

Double-click a card or choose **Edit inside** to [[afterimage#board-instruments|edit the copy in Afterimage]]. **Back to board** leaves a draft in its editor. To keep changes, stop the board, click **Apply to board** in Afterimage, then **Save** in Conductor. Afterimage's own **Save** writes a separate patch file. Applying an edit leaves the original file alone.

**Undo** restores the previous instrument in one step and leaves the edited window open as a separate draft. If you remove a wired knob, unplug it on the board before applying. Closing an editor or loading another document into it stops the board. **Arm** reopens the copy you last applied.

## Group cards into a reusable module {#modules}

Open **Color Duet** while stopped. Select **Hue**, then **Shift-click** **Lightness** and both **Glide** cards (or **Shift-drag** a box around them, or press **Space** on focused cards). Press **G** or click **Group** to collapse all four cards into one module with a shared **Color** input and two outputs, **Hue** and **Glow**.

1. Click **Edit inside** or double-click the module. The same canvas switches to the module interior with a breadcrumb bar at the top, boundary **Input** cards on the left and **Output** cards on the right.
2. Rename the module to **Swatch motion** in the breadcrumb bar. Select the **Glow** output card to rename its socket label or cycle its type, or drag boundary cards vertically to reorder sockets. Outer cables follow each socket's stable key rather than its label or row.
3. Click **Apply** to commit the whole interior draft as one undoable edit on the parent board, or **Cancel** to discard private changes. Removing or incompatibly retyping a socket that is still wired on the parent board blocks **Apply** until you unplug that cable.
4. Choose **Gray** on the **Sample** button and click **Step** through the board. The module runs in one step, leaving **Hue** quiet while sending the 500 ms lightness glide to **Corona**. Hover an output row or cable to read that output directly.
5. Click **Trace inside** (or double-click the module while inspecting a run) to open the recorded interior trace read-only. You can see **Hue** stop at **No hue** while **Lightness** and its **Glide** continue. Click **Back to board** to return to the same parent run without replaying actions.

Click **Duplicate** to place an independent copy on the same board, or **Save module** to store a copy in the local module library. On a new board, **+ Module** (or dropping a compatible cable into empty space) offers saved modules as independent copies that continue working even if the original board is removed. **Ungroup** splices the interior filters and transforms back onto the outer board as one undoable edit.

Modules contain one level of pure filters and transforms with 1 to 6 typed inputs and 1 to 6 typed outputs. Event sources, notifications, live targets and instruments stay visible on the outer board.

## Catch a failed build {#build-bell}

Choose **Open → Build Bell**. The **Build finished** card has one output with two cables. Both carry the same build result. You can try the next two steps without a device, compiler or project.

1. With **Sample** set to **Success**, click **Test**. Follow the heavier cables. **Succeeded?** passes the result to **Build notice** and a **Pulse** lasting 1.5 seconds. The Success input on [[afterimage#beacon|Beacon]] reads 100 percent.
2. Click **Sample** to choose **Failure**. Use **Step** to watch **Succeeded?** say **No match**. The other branch still runs. **Failed?** passes the result to **Offer log** and a three-second pulse on Failure. Tests leave the desktop quiet.
3. Click **Arm**. Run {cmd:open-microbench}, select a configured project and choose **Build**. A success lights a green check. A failure lights a red cross. When the pulse ends, Beacon returns to its own settings. A new build result replaces the previous pulse immediately.
4. If a build fails, fix it and build again. Click the earlier failure notification while it is still on screen. Compare the selected run number and exit code with the newest row. The log belongs to the failed build, even if Beacon is green now.

Build Bell listens to completed **Build** jobs in all tabs of the desktop app. A toolchain error counts as a failure. Flash, Erase, cancelled jobs, the terminal client and the agent server send no build events. If Beacon is unavailable, the example opens with the two notification actions. You can still inspect the log.

## Catch a new picture {#photo-finish}

Choose **Open → Photo Finish**. Look for the two cables leaving **Image ready?**. One sends a notification. The other opens the shutter of [[afterimage#iris|Iris]] for three seconds.

1. Choose **Image** on the sample button. Click **Step** twice. The folder reports a save and the filter accepts `sunset.png`. Click **Test** to see both routes. The preview uses an invented name and leaves the shutter closed.
2. Try **Text** and **Deleted**. The first name ends in `.txt`. The second belongs to a picture that was removed. Both stop at the filter.
3. Use **Places...** to choose an existing directory, or type an absolute path or a path beginning with `~/` in **Folder**. Click **Arm**. Save a PNG there or move one in from another folder. The shutter opens onto a drawn landscape. Click the notification to see the exact event, even if another picture has arrived.
4. Click **Stop**. Another save leaves the board quiet. Change the pulse length or edit the instrument, then arm again.

The board sees names of visible files directly in that directory. It skips subfolders, dotfiles and files already there when you arm it. A save means a writer closed the file. The filter recognises PNG, JPEG, WebP, GIF, BMP, TIFF and AVIF by extension alone. Conductor never opens the pictures. If Iris is unavailable, Photo Finish still offers the notification.

**Folder** belongs to this open board. Stop keeps the path for another take. Opening a board, closing the window or locking the desktop forgets it. File names can appear in notifications and **Runs**. Pick a folder you are comfortable showing.

### Give two knobs different rhythms {#two-pulses}

Stop Photo Finish. Select **Iris**, open **Inputs** and show **Warmth**. Drag another cable from **Folder** into empty space and choose **Name has**. Type `.txt` in the field. Connect that filter to a second **Pulse**, set it to 5000 ms and wire it to Warmth. Try the **Text** sample. Only the new path lights up.

Arm the board. Save a picture and then a text file within three seconds. For a moment, **Expose** and Warmth both read 100 percent. The shutter closes first. Warmth stays up for five seconds from the text save. A second picture during the first pulse restarts the shutter timer and leaves Warmth alone.

## Try another source {#events}

Choose **Open → Desk Signal**. Test the **Open** and **Close** samples. **Arrives?** passes only the opening. Arm and open Calendar to see the application ID in a notification and a pulse on Iris. Stop the board.

Select the **Window** card and click **Source...** beside **Lisp**. Choose **Timer**. The cables and instrument stay in place. **Test** shows a tick immediately. **Arm** waits five seconds for the first tick and repeats until you stop it. A single **Undo** after stopping restores Window. You can try all six sources this way. Photo Finish keeps its **Folder** because **Image ready?** requires file events.

| Source | What reaches the board |
| --- | --- |
| **Window** | An application ID when a native or Wayland window opens or closes. Window titles stay private. |
| **Activity** | The activity you entered. Switching to the same activity again is quiet. |
| **Display** | The resolution of a monitor when it connects or disconnects. Resizing is quiet. |
| **Serial port** | A name such as `ttyACM0` or `ttyUSB1` appearing or disappearing in `/dev`. Conductor leaves the port closed. |
| **Folder** | A file name on save, move in, move out or deletion. |
| **Timer** | One tick each interval, starting a full interval after arming. Click the duration to cycle from five seconds to an hour. Missed ticks are skipped. |

Use **Arrives?** for opens, connections, saves, moves in, activity switches and ticks. Use **Leaves?** for closes, disconnections, moves out and deletions. A **Pulse** converts a passing event or build into a temporary level for a knob. **Event notice** links back to a run. Only a build result can feed **Offer log**.

To follow one activity, choose **New → + Module**. Add **Activity** and drag from its output into empty space. Choose **Name has**, type `dev`, then drag from its output and choose **Event notice**. Compare the **Dev** and **Web** samples. Arm and switch to the Dev activity to get a notification. The filter matches literal text anywhere in a name, ignoring case. Its text is saved with the board.

If the watched folder moves or disappears, or changes arrive too fast for the queue, the board stops. Check the folder and click **Arm** to listen again.

## Review a run {#runs}

**Runs** lists the last 12 live events on this board, newest first. Choose a row or use the arrow keys. Build runs keep their log after the notification disappears. Other runs show a module trace, including events a filter stopped. **Trace on board** shows the recorded inputs without sending any actions. While armed, the board keeps listening. **Latest** returns to the current readings.

**Stop** releases the controls and keeps the history for review. **Clear** in Runs forgets the history and dismisses its notifications. Editing the graph, opening another board in this window, closing it or locking the desktop also clears the history. **Undo** restores the wiring alone.

Compiler output can contain private paths. Conductor keeps up to the last 200 lines in memory, with limits of 1,024 characters per line and 32,768 characters per build. Look for **Output shortened** above the log. The saved board contains no runs or logs.

## Keep a rule running {#resident}

Any saved, complete rule that uses notifications, logs or embedded Afterimage instruments (such as **Build Bell** or **Photo Finish**) can outlive its Conductor window. Rules wired to an external live Afterimage window stay tied to an open board.

1. Give the board a name and click **Arm**, then click **Keep running** (or open **Rules** and click **Run current board**). Conductor saves the board, records its approval and SHA-256 digest in a separate local ledger, and attaches the window live in **RESIDENT** mode.
2. Close the Conductor window. While at least one resident rule is active, a compact **RULES** badge appears on the Front Panel (and disappears again once zero rules run). Clicking a resident **Offer log** or **Event notice** toast reopens Conductor attached live to that exact run and log.
3. Click the Front Panel badge, click **Rules** in Conductor, or run {cmd:open-conductor-resident} to inspect every running, paused, stopped or errored rule. From there you can **Open board** (reusing the single attached window rather than starting a duplicate), inspect **Runs**, **Start** or **Stop**, toggle **Login: On/Off**, **Revoke** approval, or click **Stop all**. Run {cmd:stop-all-conductor-rules} through Meta-Run at any time to stop every resident rule immediately.
4. Click **Stop** on an attached board to release watches and unlock editing. Locking the desktop pauses running resident rules, closes their watches, releases instrument drives and clears their run histories and notifications; unlocking resumes healthy rules automatically while isolating vanished folders or closed instruments to an explicit error state.

Opening or copying a saved board file never grants permission to start. Per-rule **Start at login** is opt-in and checked against the approved board's SHA-256 hash on startup; if the board file changed on disk, Conductor refuses to auto-start it until you review and approve it again.

## Write a Live Lisp transform {#live-lisp}

When a built-in filter or transform is not quite the shape you want, add a **Lisp** card from **+ Module** (or drag a cable into empty space and pick **Lisp**). You can also select any built-in pure filter or transform card on the outer board or inside a reusable module and click **To Lisp** to convert it into an equivalent editable Lisp card in one undoable step.

1. Double-click the **Lisp** card, press Return on it or click **Edit Lisp** while stopped. Conductor switches to an inline split editor with Lisp syntax highlighting on the left and a live sample preview on the right.
2. Give the card a title and use the **In** and **Out** buttons in the top bar to pick its input and output socket types (`Pin`, `Color`, `Level`, `Event`, `Build`, or `Level`, `Color`, `Event`, `Build`).
3. Edit the expression and click **Try** (or hold Control and press Return) to evaluate against the current sample without touching the board. Cycle **Sample** in the preview pane to inspect how different inputs flow through the expression, along with its fuel usage out of 512 steps.
4. Click **Apply** to validate and commit the transform as one undoable edit. If the draft contains a syntax error, disallowed form, incompatible output or exceeds the step budget, Conductor keeps the last working version on the board untouched. Use **Revert** to restore the last working draft or **Cancel** to leave the editor.

Live Lisp cards can live inside reusable modules (including saved copies in the local module library) and run inside approved resident rules. Selecting a built-in card and clicking **Lisp** still opens the card's native Common Lisp implementation in Workbench.

## Build your own rule {#wire}

Choose **New** and **+ Module**, then add **Shelf pin**. Drag from the solid output into empty space. The picker offers **Is swatch?** because its input accepts a pin. Choose it. Drag from its output into empty space and choose **Notify**. Test a file and a color, then arm the board. Pin a different swatch to see its hex value in a desktop notification. Click **Stop** before editing again.

- Drag from socket to socket or click the two in turn. Click an input twice to unplug it. Escape cancels an unfinished cable.
- Drag the background to pan, **Shift-drag** to box-select, **Shift-click** (or **Space** on a focused card) to toggle multi-selection, turn the wheel to zoom and press **F** to fit the board. **Arrange** moves connected cards into dependency order.
- With the board focused, press **A** to add a module and **G** to group selected filters and transforms. Use Left and Right to select a card, or hold Shift with Left and Right to extend selection. Press **O** for its output, move to the destination and press **I** for its input. Delete removes selected cards. Use **Undo** or **Redo** to revisit a change.
- Select **Timer**, **Glide**, **Pulse** or **At least** and click the value beside **Lisp** to cycle the duration or threshold. Return on the card also cycles it. A **Glide** after **Pulse** reaches its destination before the hold time starts.

Enter a name at the top and choose **Save**. Confirm a replacement with a second click. **Open** lists the examples and saved patches. The document keeps the modules, their positions, cables, parameters and instrument copies. It opens stopped. For a card that controls a separate live window, choose its destination again.

## Under the hood

Select **Hue** and choose **Lisp** to open its definition in Workbench. Predict what changing only the alpha byte will do to the result. Try this in the Listener.

```lisp
(round (* 360 (generix.conductor:swatch-hue #x25CABAFF)))
```

The result is 174. Change the last two digits to `00`. The result stays 174. {sym:swatch-hue} reads red, green and blue from the high three bytes. It returns a fraction of a turn. A gray sample returns `NIL`. A red sample gives zero, which is a valid level.

An explicit pin that changes the Shelf calls {sym:item-pinned}. Moving an older pin to the front counts. Pinning the first row again does nothing. The board takes only the packed color or a marker for another kind of object. Moving through Recent, taking a sample or clearing the Shelf cannot fire this rule.

Build Bell shows two inputs on Beacon. How many controls does the instrument offer? Inspect the preset in the Listener.

```lisp
(let ((copy (generix.afterimage:instrument-snapshot "@Beacon")))
  (loop for port in (getf copy :ports) collect (getf port :id)))
```

The result is `(:SUCCESS :FAILURE :HALO)`. Use **Inputs** to show Halo. Until you wire that control, the instrument's own oscillator moves it.

Predict which control the Photo Finish pulse drives. Inspect the factory camera without opening the editor or watching a directory.

```lisp
(let ((copy (generix.afterimage:instrument-snapshot "@Iris")))
  (loop for port in (getf copy :ports) collect (getf port :id)))
```

The result is `(:EXPOSE :DRIFT :WARMTH)`. Only **Expose** has a cable in the example.

## System design

{app:conductor} checks socket types and rejects event loops before committing a cable. It can save an unfinished board. Arming requires one event source and a complete path to each action. The same evaluator produces test and live traces. Only live events dispatch actions.

MicroBench calls {sym:build-finished} on the desktop thread when it receives a worker result. If any build rules are listening, Conductor copies a bounded snapshot once for all of them. Each board records its own route. An **Offer log** notification looks up a run number on its original board. That number is never reused, so an expired action cannot open a newer log.

Tier 1 calls {sym:desktop-event} on a window, activity or display transition. Each interested board queues a copy of the relevant fields. The session poller runs up to four queued events per board per step, after the engine has finished changing the desktop. The queue holds 64 events. Directory and serial sources use nonblocking Linux inotify watches. A timer compares the session clock with its next deadline. Stop, lock and close discard pending work.

The editors share cable drawing, picking and zoom calculations. Conductor sends a normalized destination and duration once through {sym:drive-live-target}. Afterimage maps it into the knob's range and advances the transition. Conductor reads {sym:live-target-level} to paint the meter. Reading a meter cannot advance the picture or issue another desktop command.

The return trip uses {sym:open-for-target}. It checks the window and control against the live editor. Saving writes a JSON document under `generix/conductor/` in the user data directory. No live handle, Shelf value or permission to run travels in that file.

Live Lisp transforms use version 6 of the board format, storing each card's title, socket types and bounded UTF-8 source text. Boards without Live Lisp cards still save in their earlier formats: reusable filter/transform modules use version 5 (where cables from a named module output record both the upstream card ID and its stable port key), desktop event modules use version 4, build modules use version 3, instrument boards without builds use version 2 and plain Shelf boards use version 1.

Opening a saved board or saved module never parses or runs embedded Live Lisp source. Source is parsed only on **Try**, **Apply**, **Step**, **Test** or **Arm** by a custom pure S-expression reader and evaluator that never calls `cl:read`, `cl:eval` or `cl:intern`, eliminating reader macros, side effects and symbol-table growth. Each card is bounded to 4,096 UTF-8 bytes of source, 32 levels of nesting, 256 AST nodes and 512 evaluation steps per event, with a whitelist of pure arithmetic, color, string, event, build, `level` and `stop` helpers.

A board can hold up to 8 reusable modules and counts outer cards together with expanded interior filters and transforms against the 32-card limit so grouping cannot bypass board bounds. Saving a reusable module writes an independent copy under `generix/conductor/modules/` in the user data directory with no outer cables, live handles or runs attached.

Resident rules are owned by the desktop session (up to 16 per session) rather than a window. Local authorization lives separately in `generix/conductor/resident.json` with each approved rule's board name, canonical SHA-256 digest, locally granted folder path and explicit login opt-in flag. Portable board files never carry authorization or watched folder paths, and any modification to a saved Live Lisp board on disk invalidates its digest until re-approved. Locking suspends watches and wipes private runs and toasts before resuming healthy resident rules on unlock; shutdown tears down every resident rule and removes the Front Panel indicator.

Each {sym:instrument-snapshot} includes up to 512 KiB of patch data. Cables identify exposed knobs by key so they survive a change in row order. Opening a saved board, **Step** and **Test** leave embedded source untouched. **Edit inside** and **Arm** use {sym:open-instrument-editor} to validate and open each copy as needed. Conductor reads {sym:instrument-editor-canvas} for the thumbnail. Only Afterimage advances the picture.

## See also

[[afterimage]] · [[pixels]] · [[presentations#shelf|Object Shelf]]
