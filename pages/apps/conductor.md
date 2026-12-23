---
id: conductor
title: "Play a color"
label: "Conductor"
precis: "Follow a swatch through five modules, then use it to change a running Afterimage patch."
part: apps
order: 52
type: task
reader: both
status: draft
covers:
  - app:conductor
  - cmd:open-conductor
  - sym:open-for-target
  - sym:swatch-hue
  - sym:item-pinned
  - file:generix/apps/conductor/graph.lisp
  - file:generix/apps/conductor/documents.lisp
  - file:generix/apps/conductor/runtime.lisp
  - file:generix/apps/conductor/board.lisp
  - file:generix/apps/conductor/conductor.lisp
  - file:generix/lisp/object-shelf.lisp
  - file:generix/lisp/patch-geometry.lisp
  - file:generix/tests/test-conductor.lisp
requires: []
verified: "2026-12-22 generix@9e3a6c7"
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

## Build your own rule {#wire}

Choose **New** and **+ Module**, then add **Shelf pin**. Drag from the solid output into empty space. The picker offers **Is swatch?** because its input accepts a pin. Choose it. Drag from its output into empty space and choose **Notify**. Test a file and a color, then arm the board. Pin a different swatch to see its hex value in a desktop notification. Click **Stop** before editing again.

- Drag from socket to socket or click the two in turn. Click an input twice to unplug it. Escape cancels an unfinished cable.
- Drag the background to pan, turn the wheel to zoom and press **F** to fit the board. **Arrange** moves connected cards into dependency order.
- With the board focused, press **A** to add a module. Use Left and Right to select one. Press **O** for its output, move to the destination and press **I** for its input. Delete removes the selected card. Use **Undo** or **Redo** to revisit a change.
- Select **Glide** or **At least** and click the value beside **Lisp** to cycle the duration or threshold. Return on the card also cycles it.

Enter a name at the top and choose **Save**. Confirm a replacement with a second click. **Open** lists the built-in example and saved patches. The document keeps the modules, their positions, cables and parameters. It opens stopped. Choose the live destination again after opening a saved patch.

## Under the hood

Select **Hue** and choose **Lisp** to open its definition in Workbench. Predict what changing only the alpha byte will do to the result. Try this in the Listener.

```lisp
(round (* 360 (generix.conductor:swatch-hue #x25CABAFF)))
```

The result is 174. Change the last two digits to `00`. The result stays 174. {sym:swatch-hue} reads red, green and blue from the high three bytes. It returns a fraction of a turn. A gray sample returns `NIL`. A red sample gives zero, which is a valid level.

An explicit pin that changes the Shelf calls {sym:item-pinned}. Moving an older pin to the front counts. Pinning the first row again does nothing. The board takes only the packed color or a marker for another kind of object. Moving through Recent, taking a sample or clearing the Shelf cannot fire this rule.

## System design

{app:conductor} checks socket types and rejects event loops before committing a cable. It can save an unfinished board. Arming requires a complete path from the event to each action. The same evaluator produces both kinds of trace. Only the live pin handler dispatches actions.

The editors share cable drawing, picking and zoom calculations. Conductor sends a normalized destination and duration once through {sym:drive-live-target}. Afterimage maps it into the knob's range and advances the transition. Conductor reads {sym:live-target-level} to paint the meter. Reading a meter cannot advance the picture or issue another desktop command.

The return trip uses {sym:open-for-target}. It checks the window and control against the live editor. Saving writes a small JSON document under `generix/conductor/` in the user data directory. No live handle, Shelf value or permission to run travels in that file.

## See also

[[afterimage]] · [[pixels]] · [[presentations#shelf|Object Shelf]]
