---
id: ui-toolkit
title: "Change a window while it's open"
label: "The UI toolkit"
precis: "Add a label to a running tool and find out why setting text can cost more than drawing."
type: task
reader: both
status: draft
part: hacking
order: 30
covers:
  - file:generix/tests/test-helpers.lisp
  - file:generix/tests/test-wave-g2.lisp
  - file:generix/lisp/session-workspace.lisp
  - sym:ui-widget-protocol
  - sym:ui-attach
  - sym:ui-detach
  - sym:ui-find-node
  - sym:ui-invalidate
  - sym:ensure-layout
  - sym:repaint-native-region
  - sym:pane-begin
  - sym:pane-header
  - sym:canvas-fill-bevel-rect
  - sym:canvas-draw-text
  - sym:measure-text
  - sym:measure-text-at-scale
  - sym:canvas-measure-text
  - file:generix/lisp/canvas.lisp
  - file:generix/lisp/theme.lisp
  - file:generix/lisp/windows.lisp
  - file:generix/tests/test-perf-hidpi-canvas.lisp
  - file:generix/lisp/ui-core.lisp
  - file:generix/lisp/editor-view.lisp
  - file:generix/lisp/ui-widgets.lisp
  - file:generix/lisp/ui-primitives.lisp
  - file:generix/tests/test-ui-toolkit.lisp
  - file:generix/tests/test-ui-primitives.lisp
requires: []
verified: "2026-12-18 generix@83b63cc"
---

# Change a window while it's open

You want to compare two screenshots of the meter under different conditions. A label inside each picture would save you from guessing which trial it shows. Can you add that label without closing the window and losing its readings?

## Take a baseline {#baseline}

Start with the [[architecture#practice|practice desktop]] and exactly one **Paint Meter**. Close any extra meters, including ones in another Activity. Keep the Listener beside it.

1. Click **Set baseline**, then **Sample**. Note **Sample 1** and the content size.
2. Click **Sample** again. The heading should advance and the counts should rise. Look for a layout even if both headings fit the space already available.
3. Make the outer window narrower if your Wayland desktop allows it. Watch the meter. It can rearrange its controls and show scrollbars while it still reports the old size. Click **Sample** to get the new dimensions. Restore the original width.

Try labeling the open window now. In the practice Listener, paste the following as one line and click **Eval**. The expression adds a widget only if the ID is free.

```lisp
(let ((body (handbook.paint-meter::meter-body))) (unless (generix.ui:ui-find-node body :trial-note) (generix.ui:ui-attach body (generix.ui:ui-lbl "Trial A" :id :trial-note))) :done)
```

Look below the line **Counts at the start of each sample.** Scroll down inside the meter if needed. You should see **Trial A**. The sample number survives. Run the same form twice and you still have one label.

Change the text in place.

```lisp
(setf (generix.ui:ui-label-text (generix.ui:ui-find-node (handbook.paint-meter::meter-body) :trial-note)) "Trial B")
```

To undo, remove the widget.

```lisp
(let ((note (generix.ui:ui-find-node (handbook.paint-meter::meter-body) :trial-note))) (when note (generix.ui:ui-detach note) :removed))
```

The first removal returns `:REMOVED`. Repeating it returns `NIL`. Closing and reopening the window also drops the label. The constructor in `examples/paint-meter.lisp` still builds the original tree. If the Listener says **Open exactly one Paint Meter**, the helper couldn't choose a unique target. Check the session's other windows before trying again.

## Try a game rule while the window stays open {#defrl}

[defRL](https://github.com/cl-LILAC/DEFRL) is a separate project that uses the Generix toolkit. With its sources beside Generix, GLisp and cl-side2, run the following from the defRL checkout. The window uses the Generix font library and SDL2 on Linux. The terminal experiment needs only SBCL.

```sh
./bin/defrl demo
./bin/defrl studio
```

Start with a fresh copy of **The Hundred Doors**. In **Design → All**, select **Hemp rope**. Look in the Inspect table for the spearman's next scheduled action. The spearman stands below a raised gate. Press **F** to light its rope. The gate falls at tick 80. Press **R** to rewind. In the Hemp rope form, press **+** three times to change the delay to 140. Press **F** again. The guard moves at tick 100. Press **.** to wait and watch the gate drop behind him.

Try **Undo**. The number in the source changes and the guard stays where he is. Each **R** restores one earlier turn while keeping the current draft. Use **Reset** to start a fresh encounter. **Save** writes the checked project to your local copy. To leave that file unchanged, close the separate window and choose **Discard**.

Drag the divider toward the playtest. Switch to **IDE → Script / DSL** to give the source more space, then **Art → Rooms** to see the same gate as tiles and placements. Return to Design. Its divider stays where you put it. Each workspace remembers its section and split per project.

In **Settings**, increase the workspace text by two steps. The map keeps its 12 px glyphs. Change **Game glyphs** to shrink or enlarge those independently. The starter's floor still contains 27 by 15 cells. Choose **12 px** to restore the game setting and **Default** to follow the desktop UI size again.

## Under the hood

### A tree you can change {#tree}

Read `make-meter` in `examples/paint-meter.lisp`. In the offline HTML reader, press `/` and search for `defun make-meter`. Choose the result in **Example files**. When you picked the [[plugins#source|menu entry]], its action, `open-meter`, called this constructor. Start at `ui-attach` and use the indentation to sketch the parent of each widget.

```text
root
  scroll view
    column   :paint-meter
      row
        button   :sample
        button   :mark
      well
        label    :heading
        label    :size
        label    :events
      label      Counts at the start of each sample.
      label      :trial-note   (while attached)
```

The root belongs to the application. A scroll view can expose a larger child through a smaller viewport. The column stacks children down the page and the row places its buttons side by side. The well groups the results on an inset surface. The toolkit chooses label colors for that surface. You don't have to predict which background color the user's theme will supply.

The helper `meter-body` finds the column by ID. The double colon means we are reaching into the example's private package. The rest of the exercise uses public toolkit operations. {sym:ui-find-node} searches from the node you give it and stops at the first matching ID. IDs can repeat across windows. We keep them distinct within a meter so a query starting at its column has an unambiguous answer.

**Predict the new size.** Attach the label again, leave the tile unchanged and take a reading. Does the content height grow by one line? The session still assigns the window the same rectangle. Its child column has a larger preferred height. The extra row can consume free space or require scrolling. The root still reports the same height.

### One text edit {#invalidation}

Follow that change from the Listener into {file:generix/lisp/ui-core.lisp}. The setter for `ui-label-text` has an **after method**. That means the toolkit runs extra code after storing the string. The method calls {sym:ui-invalidate} with `:layout t`. The root remembers that its layout is stale and asks the native window for a full repaint. The caller doesn't calculate the coordinates of the new text.

When {sym:ensure-layout} next sees a stale root, a changed theme generation or different bounds, it measures and arranges the tree. Measurement asks what each child would like. Layout assigns rectangles. The distinction matters on a narrow tile. A label can measure wider than the available viewport.

Try setting **Trial B** twice in separate Listener submissions. This setter invalidates layout on both writes, even with identical text. Three setters in a single `sample` callback can share one subsequent layout because the root remembers a dirty flag. The flag is cleared at the start of a layout pass. The toolkit can also ensure layout before a pointer hit test, so the pass needn't wait for a paint.

Suppose only one line changed and the widget kept its size. `(ui-invalidate node :top 20 :bottom 40)` asks for logical rows 20 through 39 measured from the widget's top. The host clips and combines the requests. A pending layout still takes precedence. [[terminals#timing|Watch an echoed character]] to see how a terminal maps physical rows back to logical coordinates at fractional scale.

### One input, two histories {#defrl-focus}

In defRL's **Design → All** workspace, choose **Split** and put the caret on an empty line of the source pane and type an opening parenthesis. The preview still shows the last valid turn. Type **f**. It belongs to the buffer. Click **Undo** twice, then press **Escape** to return to the form.

The embedded editor in {file:generix/lisp/editor-view.lisp} owns the text and cursor. The game accepts a command only after the workspace has routed the keystroke. Changing a number in the form replaces a span in the same document. The resulting {sym:ui-invalidate} requests a repaint without advancing simulation time. Switch to **IDE → Script / DSL** to see the same buffer. **Engine / Lisp** and **Shader / GLisp** have their own buffers and undo history. Saving either creates a working copy next to the project. The running game never evaluates those copies automatically. The project's `make test-ui` checks focus, wrapping after a font change and the idle cost of rendering the window.

### Why use attach and detach? {#detach}

{sym:ui-attach} links both sides of the parent relationship. It refuses a cycle, detaches the node from any old parent and asks for layout. {sym:ui-detach} clears the parent and repairs the old root. The repair matters even more for a button than for our label. The window could still be routing keystrokes or a captured drag to a control you removed. Editing the children list behind the toolkit's back would leave those relationships inconsistent.

When you finish, detach the note and use [[plugins#unload|the cleanup steps]]. Keep `make-meter` nearby as a pattern for a tool of your own.

## System design

### Why measure the meter? {#cost}

A tempting design would rebuild the strings every time the window paints. Think through one turn. The paint method writes a label. That marks the layout dirty and asks for another paint. The native window already detached the current batch of damage before calling the app, so the new request can survive into the next turn. A diagnostic window intended to detect wasted work could be the source of it.

Paint Meter formats its strings on demand. A click can allocate new strings. A quiet window can reuse the ones it already has. Hovering a button can invalidate a small rectangle without altering its preferred size. During a partial repaint, {sym:repaint-native-region} clips the canvas and the upload uses the full canvas stride to find each source row. Painting a small region still counts as one paint. A count alone can't tell you how much data crossed that boundary.

### How many times did you paint that pixel? {#pixels}

Trace {sym:repaint-native-region} in {file:generix/lisp/windows.lisp}. By default {sym:pane-begin} clears the clip. Workbench can pass `:clear-p nil` because {sym:pane-header} calls a built-in window painter that covers that whole area. A custom frame class keeps the clear. In {file:generix/lisp/theme.lisp}, the Motif painter passes `nil` as the fill color to {sym:canvas-fill-bevel-rect} to draw only the edges. Change the initial canvas color and compare the resulting pixels, as `frame-coverage-tests` does in {file:generix/tests/test-perf-hidpi-canvas.lisp}.

Text has a similar cost. In {file:generix/lisp/canvas.lisp}, {sym:measure-text}, {sym:measure-text-at-scale}, {sym:canvas-measure-text} and {sym:canvas-draw-text} accept `:start` and `:end` character offsets into the original string. The end is exclusive. Pass the same range for measurement and drawing to avoid copying every visible part of a [[editor#views|wrapped line]].

### What does zero mean? {#zero}

Look for **GC/ARENA** on the Front Panel. It can say **0 B GC** while a click is creating strings. Follow `engine-last-gc-bytes` from {file:generix/lisp/front-panel.lisp} to {sym:engine-tick}. The counter measures the change in SBCL's bytes consed during that call. The normal session has already drained input and synchronized native windows by then. Even a perfect reading of that interval misses the allocations in our callback.

An **arena** is temporary storage the engine can reclaim in one operation. {sym:engine-drain-events} rewinds its arena when the drain ends. The pointer branch of {sym:%handle-hal-event} calls out to the session inside `sb-vm:without-arena`. Think of the new string you stored on a label. It has to live long enough for a later paint, past that rewind. Temporary frame storage would give it the wrong lifetime.

There are two separate costs worth testing.

- **Idle cost.** In {file:generix/tests/test-ui-toolkit.lisp}, look for `allocation-gate`. After warming up and collecting garbage, the test measures 4,096 calls with SBCL's byte counter. For a settled mock session with notifications dismissed it requires zero bytes consed and checks that the layout, paint, upload and engine frame counts stay put. This catches work that shouldn't have run at all.
- **Drawing cost.** {file:generix/tests/test-ui-primitives.lisp} deliberately renders a warmed widget tree repeatedly and checks the allocation delta. Even when drawing is necessary, a recurring allocation in the renderer can create garbage collection pressure. This is a different test from leaving the desktop idle.

Try the two measurements on Meta-Run. A quiet session can skip every candidate row. Forcing a repaint still enters a clip for the label, another for the detail and one for the input caret. In the updated toolkit, `chooser-allocation-tests` exercises both widgets directly. Each clip uses `with-widget-clip` from {file:generix/lisp/ui-core.lisp} so its bounds need only live for the duration of the paint call.

The Handbook's `tests/lisp-machine.lisp` runs a smaller experiment. It arranges the meter on a 540 × 360 canvas and calls `ui-render` directly. Its first sample reads **Layouts 1, Paints 0, Uploads 0**. How can that be? The toolkit laid out the tree, but the test drew straight into memory. The native application's `app-render` method increments the paint count. Its upload notification increments the upload count. The test bypassed both.

### Who spent the bytes? {#idle}

You leave Meta-Run open. Over 4,096 steps its layout stays put. There are no paints or uploads. SBCL reports 32,768 bytes allocated. Should you start by optimizing the dialog?

Ask who else can spend those bytes. `session-step` runs the desktop's pollers. In {file:generix/lisp/session-workspace.lisp}, find `poll-session-widgets`. Even if your hand never touches a key, the clock can require a new label. And SBCL's byte counter includes work by **other threads**, including finalizers that can still be finishing after collection.

We saw that 32 KiB reading once. We couldn't identify its source from the number. We could make the allocation count change without touching the dialog by making the clock due for an update. In {file:generix/tests/test-wave-g2.lisp}, `check-meta-run-idle` now saves the next bar deadline, moves it past both samples and restores it afterwards. This asks a narrower question about steady state. It says nothing about the cost of updating the clock. Compare [[quota#cache|the quota test]], which deliberately makes its poll due 128 times. There the cost of the poll is exactly what we want to measure.

Check the instrument, too. Look up `settled-heap-bytes` in {file:generix/tests/test-helpers.lisp}. It closes the calling thread's unfinished allocation region at each end. Otherwise a small allocation can slip past the second reading or work you did during setup can appear in your sample.

In a disposable checkout, add `(defvar *saved-pair* nil)` above `check-meta-run-idle`. Insert the following lines in the body of the measured `dotimes` immediately before the call to `session-step`.

```lisp
(when (and dialog (zerop i))
  (setf *saved-pair* (cons :a :b)))
```

Run `make test-wave-g2` in your test environment. Predict the result for the second sample before you scroll. In our 64-bit build, the open dialog failed with **16 bytes**. Paints and uploads still passed. After Escape there was no dialog, so the second sample passed with zero. Remove both changes and check that both samples are back at zero.

If you build another tool, choose a measurement that crosses the boundary you care about. A widget test can establish that a canceled press leaves the value alone. To prove the session actually sends the release to the right widget, inject motion and button events into a disposable compositor. To prove that a user can read the label, look at the resulting picture.

### Who owns a preview? {#defrl-preview}

The defRL workspace uses the {sym:ui-widget-protocol} for both its native desktop application and a separate Linux window. Generix owns the tab views, split panes, scrollable tables and editor widgets. The standalone host reads saved appearance values at startup, supplies window events and presents the finished canvas. The game and artwork have their own drawing surfaces. Changing the desktop theme leaves the game's palette alone. The game owns turn order, visibility and random draws. To predict what lighting the rope will do, the form submits the same command as the player to a copy of the world. Its answer can change after a draft edit. Drawing the answer cannot spend a turn in the original run.
