---
id: displays
title: "Make two monitors meet at the right edge"
label: "Display Arranger"
precis: "Predict where the pointer will cross and learn what the ten-second timer can recover."
type: task
reader: both
status: draft
part: apps
order: 20
covers:
  - cmd:focus-next-output
  - cmd:move-window-to-next-output
  - presentation:desktop-output
  - presentation:display-profile
  - presentation:display-output
  - app:display-arranger
  - cmd:open-display-arranger
  - sym:output-logical-size
  - sym:apply-display-layout
  - sym:keep-display-changes
  - sym:revert-display-changes
  - sym:tick-display-confirm
  - sym:apply-session-layout
  - file:generix/apps/displays/displays.lisp
  - file:generix/c/hal_outputs.c
requires: []
verified: "2026-12-18 generix@bb92f7f"
---

# Make two monitors meet at the right edge

You put a small monitor to the right of a large one. The pointer crosses at the top and sticks at the bottom. Before adjusting the hardware, look at the heights of the two rectangles in {app:display-arranger}.

A 3840 × 2160 screen at scale 2 occupies **1920 × 1080** desktop units. A 1280 × 720 neighbor at scale 1 leaves 360 units of that edge without a neighbor. Line up their tops and you have a crossing along the first 720 units. Line up their bottoms and the crossing moves down. You can choose which part of the edge feels like a wall.

## Preview a change {#draft}

Open {key:open-meta-run}, type `>open-display-arranger` and press Return. Use one Arranger window for the exercise. If you already have a draft you care about, finish that work first.

1. Click a rectangle. Match **Selected Display** with the monitor you intend to change. Keep the serial number and fingerprint private when sharing pictures. **No displays reported** means there are no outputs to edit in this view. A nested desktop may see only a virtual output.
2. Check **Resolution**, **Refresh**, **Scale** and **Transform**. The first two buttons cycle through available choices. For a reversible experiment, note the selected scale, then choose another. At the same resolution, a larger scale produces a smaller rectangle in desktop coordinates. Look for **Unapplied changes**.
3. With two monitors, drag the smaller rectangle to the side you want. Watch the edges snap together. Make sure they share a stretch of edge. Touching corners leave no route across. With one monitor, try **90** under **Transform** and watch the width and height exchange places.
4. Press **RESET**. The diagram returns to the layout in force. Nothing in this experiment requires **APPLY**.

**SET PRIMARY** chooses the main output. **FRONT PANEL HERE** lets you place the panel separately. **DISABLE** removes an output from use and can rearrange its neighbors. The Arranger won't let you disable the last enabled output.

## Send the work across, or go there yourself? {#focus}

You can work on another monitor without rearranging the displays. Imagine the editor on screen A and a shell on B. With the editor focused, {cmd:focus-next-output} selects the next output and looks for an active window there. If B is empty, it clears keyboard focus and makes B the destination for new windows. The editor stays on A.

Now start from A again. {cmd:move-window-to-next-output} takes the window, looks for the next output relative to **that window**, moves it and requests focus there. A display profile has no reason to change in either case. The {presentation:display-output} you'll meet below is a specialization of {presentation:desktop-output}. It describes a display. The second command needs a window to move.

## Decide what survives {#confirm}

- **SAVE PROFILE** writes a draft for this set of monitors. The desktop stays as it was. Reopening the Arranger can bring back this draft even after **RESET**. Reset only discards edits in the open window.
- **APPLY** requests a live change. Save your work first. Keep the monitors connected and the Arranger open. Check the pointer crossing, the panel and the readability of text before committing. Start with a small change on a setup you can recover.
- **REVERT NOW** requests the previous layout. If the screen becomes unreadable, stop pressing keys and give the ten-second countdown time to expire. A running session attempts the same rollback automatically. A stalled session or a backend that rejects the old layout can defeat that protection.
- **KEEP CHANGES** ends the countdown and saves a profile. A future match for that monitor set can apply it automatically, without another countdown. If you see **Kept, but the profile was not saved**, the layout is already live. Check the reported file error before expecting it to survive login.

Why keep the cables in place? Picture a laptop and monitor with four seconds left to decide. The monitor disconnects. The old two-screen snapshot no longer describes what's connected. The manager cancels the countdown and can immediately apply a saved laptop-only profile. Waiting out those four seconds won't bring the original layout back. Check the connected outputs and active profile again after any change in the set.

The usual files are `~/.config/generix/displays-drafts.sexp` for drafts and `~/.config/generix/displays.sexp` for confirmed layouts. A successful keep also tries to remove the matching draft. If you see **Not applied**, check what actually changed on each output. The Arranger keeps the rejected draft available for adjustment.

## Under the hood

### Measure a crossing without a monitor {#edge}

Open the Listener with {key:open-listener}. Paste each line separately and click **Eval**. Each {presentation:display-output} represents one monitor. A {presentation:display-profile} groups the outputs into a layout and records where the panel goes. The examples use new display objects with made-up names. They never go to the compositor. Predict the two values in the first result, then change the transform to `:normal`.

```lisp
(multiple-value-list (generix.displays:output-logical-size (make-instance 'generix.displays:display-output :name "A" :width 3840 :height 2160 :scale 2.0 :transform :rotate-90)))
```

Expect `(1080 1920)`, then `(1920 1080)`. {sym:output-logical-size} divides each dimension by the scale, rounds to whole units and swaps the axes for a quarter turn. Now give the second screen a vertical offset of 360.

```lisp
(flet ((screen (name x y w h) (make-instance 'generix.displays:display-output :name name :x x :y y :width w :height h))) (generix.displays:shared-edge (screen "A" 0 0 1920 1080) (screen "B" 1920 360 1280 720)))
```

The shared edge measures **720**. Change `360` to `1080`. Now it measures **0**. {sym:layout-contiguous-p} uses a positive shared edge to decide which displays are reachable from one another. {sym:layout-gap-free-p} also checks for overlaps. An L-shaped desk passes both checks with empty space in one corner.

### Follow the deadline {#deadline}

Suppose {sym:apply-display-layout} receives a clock reading of 5000 milliseconds and the backend accepts the change. It retains the previous profile and marks the manager `:pending-confirm` with a deadline of 15000. At 14999, {sym:tick-display-confirm} reports one millisecond left. At 15000 it requests a revert. {sym:poll-displays} advances this clock from the session loop even when the panel is hidden. Closing the window removes a view of the countdown.

A connection change matters more. {sym:update-connected-displays} drops a pending snapshot belonging to the previous set. On the physical backend, {sym:probe-session-outputs} uses make, model and serial when a serial is present. With no serial it falls back to the output name. Changing ports can therefore change the match.

## System design

### Where did the change fail? {#boundary}

{sym:apply-session-layout} sends the whole proposed configuration through the hardware abstraction layer. Follow the request into {file:generix/c/hal_outputs.c}. Only after acceptance does the Lisp side select the primary output and panel location and reconfigure windows. The software framebuffer path can instead use an in-memory implementation. A passing timing test there verifies the manager's decisions. It says little about which modes a particular monitor will accept.

Two failure reports deserve different investigations. For a rejection, compare the requested modes and current output handles with the backend's reply. For a failed save, inspect {sym:keep-display-changes}. It clears the pending state before writing. Retrying a file write should never require another risky mode change. A useful addition would be a separate retry for saving the confirmed layout.

The refresh value crosses this boundary in millihertz. A reported `60000` means 60 refreshes per second. [[lispcalc#period|Calculate the time available for one frame]] before using [[activity-monitor]] to investigate a slow desktop.

## See also

[[hardware-rack]] · [[lispcalc]] · [[activity-monitor]]
