<!-- Generated from pages/ by make preview. Edit the chapter sources. -->

# Everyday applications

Generix Handbook · Draft · Generix `46057c8`

<details>
<summary>Source revisions for this edition</summary>

- [generix](https://github.com/cl-LILAC/generix/tree/46057c83169a1a4f2d47831e5f31f217e4009f97) `46057c83169a1a4f2d47831e5f31f217e4009f97`
- [cl-side2](https://github.com/cl-LILAC/cl-side2/tree/353079b6dbe1bd407fb6be77aa6e337d83bed293) `353079b6dbe1bd407fb6be77aa6e337d83bed293`
- [lilac-os](https://github.com/cl-LILAC/lilac-os/tree/c5f787b881c169300b1dbdbde257ab4b0c7abfb1) `c5f787b881c169300b1dbdbde257ab4b0c7abfb1`
- [lilac-init](https://github.com/cl-LILAC/lilac-init/tree/af98561cc56ff5f113f008540e6e9e007e4e7d63) `af98561cc56ff5f113f008540e6e9e007e4e7d63`
- [herbarium](https://github.com/cl-LILAC/herbarium/tree/84f2a11a0d24d23e603c7f03dbdd06584ca49042) `84f2a11a0d24d23e603c7f03dbdd06584ca49042`
- [side2d](https://github.com/cl-LILAC/side2d/tree/bbfe61bcaa81f8c3348ac7d5127fa1e646103a37) `bbfe61bcaa81f8c3348ac7d5127fa1e646103a37`
- [cadrlet](https://github.com/cl-LILAC/cadrlet/tree/0fff2facac99a6a9c19b9b7801287e46236f08d6) `0fff2facac99a6a9c19b9b7801287e46236f08d6`
- [glish](https://github.com/cl-LILAC/glish/tree/6dad837cdf32c4cdf31387de5654387da28d6661) `6dad837cdf32c4cdf31387de5654387da28d6661`
- [glisp](https://github.com/cl-LILAC/glisp/tree/7b5f93b457805b95ce3dbccdd3447648e8faca47) `7b5f93b457805b95ce3dbccdd3447648e8faca47`
- [generix-font](https://github.com/cl-LILAC/generix-font/tree/21017a38765e1bda5b551de32589a9eb17b606c6) `21017a38765e1bda5b551de32589a9eb17b606c6`

</details>

Follow a playing song to the right speakers. Measure a window, a process and a frame. Then see what an application can tell you about a service it depends on. Each chapter begins at the controls. **Under the hood** follows the Lisp. **System design** asks where the behavior belongs.

[Download the searchable offline edition](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/handbook.html) · [Setup and verification](../CONTRIBUTING.md)

## Contents

1. [Where did the sound go?](#chapter-hardware-rack) — Trace a quiet player from stream to sink and learn which controls affect other devices.
2. [Make two monitors meet at the right edge](#chapter-displays) — Predict where the pointer will cross and learn what the ten-second timer can recover.
3. [Choose a screensaver for an idle desktop](#chapter-screensaver) — Preview four animations, set an idle timer and compare two frames drawn by Lisp.
4. [Which process is busy right now?](#chapter-activity-monitor) — Separate two CPU readings, trace a process and compare host memory with the Lisp heap.
5. [How long is a frame?](#chapter-lispcalc) — Keep a fraction exact, check the answer three ways and recover a failed division.
6. [What color is an invisible pixel?](#chapter-pixels) — Find a one-pixel flaw, read its neighbors and recover a color hidden by transparency.
7. [The meters move but the room is quiet](#chapter-lispamp) — Choose a player and explain how two loud channels can give a flat spectrum.
8. [Find one story worth revisiting](#chapter-hacker-news) — Compare discussions, preview images, read personal timelines and save public replies.
9. [Return to your IRC channels](#chapter-irc) — Save a login, control which rooms reopen and check how much of a message will fit.
10. [Which interface heard the announce?](#chapter-signal) — Compare radio and LAN counters with the path Reticulum knows for a destination.
11. [Browse Amazon Japan in English with USD totals](#chapter-akiba) — Search Amazon Japan via Canopy, translate listings locally, and build Japan Rabbit orders.
12. [Bring a browser page into Workbench](#chapter-nyxt) — Find a buffer, splice an excerpt and distinguish a stale snapshot from an empty browser.
13. [Keep Firefox tabs visible in a Vim modeline](#chapter-firefox) — Run Firefox with a 20px Vim-modeline tab strip, Meta-Run omnibox, and zero-eval bridge.
14. [Connect an Android phone with Generix Relay](#chapter-relay) — Pair a phone over KDE Connect v8, sync two-way alerts and stay connected in the bar.
15. [Ask twice without losing the first answer](#chapter-llm-studio) — Compare two branches, inspect the outgoing history and see what Stop can leave behind.
16. [Make a second print with one change](#chapter-diffusion-studio) — Compare two prompts at a fixed seed and follow the job from submission to a saved image.
17. [Why did my quota go up while I was offline?](#chapter-quota) — Read the three rings, find the limiting window and catch a reset inferred from the clock.

---

<a id="chapter-hardware-rack"></a>

## 01 · Where did the sound go?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

Music goes quiet while the browser keeps playing. Turning up the speakers will make the browser louder too. Start with a narrower question. Does the desktop still see an audio stream for the player?

Open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/palette.lisp#L2730), enter `>open-hardware-rack` and press Return. Choose **1 Audio**. Check the status before drawing conclusions. **Mock hardware** gives you an invented desk with Studio monitors and a Music Player. **Linux hardware** means buttons can make real changes as soon as you press them. You can do the whole investigation by looking.

To try the buttons on a mock rack, open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L1533), paste this line and click **Eval**. Use the new window and verify **Mock hardware** first. Close that window to discard your changes. This demo and the LispAmp demo are separate simulations. Their stream names and levels are independent.

```lisp
(generix.hardware-rack:open-hardware-rack :backend (make-instance 'generix.hardware-rack:mock-hardware-backend))
```

<a id="chapter-hardware-rack-audio"></a>

### Follow one stream

1. Find **STREAM MIXER**. A player can create a stream only while playing, and the name can belong to a playback helper. Watch which row appears when playback starts. Use **Refresh R** if the list looks stale. With [LispAmp](#chapter-lispamp), check the selected player backend too.
2. Compare that row with a stream you can hear. **MUTE** is a lead. **LIVE** means the rack has no mute flag set for this row. A high level beside it can still accompany silence. The bar shows a volume setting, so it can stay still through a whole song.
3. Read **OUTPUT / Sink**. Is the default device the one you're listening to? Look at its level and mute lamp separately. **Route** buttons change the default. An existing player may still be sending audio elsewhere. **INPUT / Source** controls capture. Leave it alone when investigating speakers.
4. If you have a mock rack, click **-5%** on Music Player. Look for 85 to become 80 while Studio monitors stays at 72 and Web Browser at 40. Click **+5%** on that same row to restore 85. On a real desk, avoid unmuting an unknown level or changing **CARD PROFILES** as a test. A profile switch can change which devices are available.

Why does the player's button leave the other numbers alone? Its row carries one [`audio-stream`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/hardware-rack/protocol.lisp#L215). The sink is a separate [`audio-device`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/hardware-rack/protocol.lisp#L214). A profile belongs to an [`audio-card`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/hardware-rack/protocol.lisp#L216) and can change which devices exist. The desktop commands [`volume-down`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L533), [`volume-up`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L524) and [`volume-mute`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L548) address the default sink. **Even with a mock rack open, those commands can change real sound.**

If you see **No default device**, start with device discovery. If you see **Level unavailable**, the rack has a device but lacks its volume. After **Applying change...**, look for the new setting. If the change failed, read the status before trying again. Refresh once and check whether the target is still there. Repeated clicks can queue several changes.

<a id="chapter-hardware-rack-bays"></a>

### Read the scope before pressing

The same distinction between a single stream and a whole card matters in the other four tabs. Outside text fields, the bracket keys adjust brightness on **Display** and master volume on every other tab. The `m` key toggles output mute even in **Storage**.

- **2 Display** reports modes and backlight. The desktop commands [`brightness-down`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L918) and [`brightness-up`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L914) request five percentage points per step. Stepping down has a five percent floor. **No adjustable backlight detected** can appear alongside perfectly good outputs. Use [Display Arranger](#chapter-displays) to change their arrangement.
- **3 Power** collects supplies and a power profile. Each [`power-supply-state`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/hardware-rack/protocol.lisp#L217) contributes a reading to the watts plot for that supply when power data is available. On LILAC, compare the voltage, percentage and charging state with `lilac-ctl power status`. The rack and [Front Panel](DESKTOP.md#chapter-front-panel-battery) prefer the same host readings. A missing **AC** row can mean the source is unknown. A profile button requests a machine-wide policy. For the cost of one program, start in [Activity Monitor](#chapter-activity-monitor).
- **4 Network + BT** separates visible Wi-Fi networks, saved profiles and paired Bluetooth devices. **Power ON** shows the current state. Clicking it requests **off** for that entire radio. Check this before risking your remote session or wireless keyboard. Disconnecting leaves a different problem from forgetting a saved network. **Forget Network** confirms removal. Keep names, addresses and pairing codes out of shared captures.
- **5 Storage** shows removable volumes. Match the label, device path, filesystem and size. **MOUNTED** enables **Open in Files**. That hands the mountpoint of the [`storage-volume`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/hardware-rack/protocol.lisp#L220) to a new [Browser](DESKTOP.md#chapter-files). Check its current directory before copying. The window can open even if navigation fails. **IDLE** means the rack has no mountpoint for this volume. Another partition on the same drive might still be in use.

For a network puzzle, start with the adapter. The [`wifi-station-info`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/hardware-rack/protocol.lisp#L219) row shows station state, network and IP when available. A visible network in the list can have its own [`net-interface`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/hardware-rack/protocol.lisp#L218) row even if you're disconnected. For Bluetooth, compare the wizard heading with a device name. **SCANNING** describes the [`bt-scan-state`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/hardware-rack/protocol.lisp#L222). A [`bt-device`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/hardware-rack/protocol.lisp#L221) appearing in the results only establishes discovery. **Stop & Close** requests an end to the scan.

For removal, finish writes and close anything using the drive. Check all its partitions. **Unmount** acts on the selected volume. **Eject** can power off the **parent drive**. It first tries to unmount the selected volume if mounted. If power-off then fails, that volume can already be unmounted. Refresh and check the other users of the drive before deciding it's safe to disconnect.

### Under the hood

<a id="chapter-hardware-rack-mock"></a>

#### Build a rack you can change freely

![Studio monitors are at 72%. Music Player has its own 85% slider. Voice Chat is silent with a level of 65%.](../examples/figures/mixer.png)

*Mock hardware. Studio monitors are at 72%. Music Player has its own 85% slider. Voice Chat is silent with a level of 65%.*

In the Listener, enter this as one line. The first stream belongs to the mock Music Player. Predict which of the two numbers will change.

```lisp
(let* ((b (make-instance 'generix.hardware-rack:mock-hardware-backend)) (s (generix.hardware-rack:read-hardware b :audio)) (song (first (generix.hardware-rack:rack-state-streams s))) (sink (generix.hardware-rack:default-audio-device s :sink))) (generix.hardware-rack:set-audio-volume b song 80) (mapcar #'generix.hardware-rack:audio-volume (list song sink)))
```

Find `read-hardware` and `set-audio-volume` in [`hardware-control-protocol`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/hardware-rack/protocol.lisp#L52). The form calls both with a mock as the first argument. Expect `(80 72)`. Replace `80` with `105` and expect `(100 72)`. Both backends clamp these writes to 0 through 100. Every run creates fresh devices. The mock changes a node already in the snapshot, so this example can read back the answer from the same object.

Linux needs another observation. Follow `audio-change` in [`generix/apps/hardware-rack/hardware-rack.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/hardware-rack/hardware-rack.lisp). A queued step looks up the node by ID in the latest snapshot and computes its new level. After a write, `sample-bay` forces another read. That matters when two minus clicks arrive before the first redraw. Starting at 85, the second step should subtract five from 80. [`refresh-hardware-rack`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/hardware-rack/hardware-rack.lisp#L882) also bypasses the normal two-second Linux snapshot cache.

### System design

<a id="chapter-hardware-rack-probe"></a>

#### How much work should one missing number cost?

Find `read-audio` in [`generix/apps/hardware-rack/backends.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/hardware-rack/backends.lisp). It takes the graph from `pw-dump` and asks `wpctl` about default devices separately. A working default alias can yield a usable master control even with an empty stream list. For streams missing volume information it budgets four extra queries and stops early on a failed query.

That explains why one missing stream level may tell you more about the probe than about the player. To investigate, compare the graph's node properties with the order in which the backend spends those four queries. A fix that shells out once for every stream can delay the next queued button press. Better coverage in the graph parser helps every caller of [`read-hardware`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/hardware-rack/protocol.lisp#L57).

A different improvement belongs in the view. The storage card has the volume name, but the Linux method for [`eject-volume`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/hardware-rack/protocol.lisp#L83) chooses the power-off target. Showing the parent and its other mounted volumes before committing would let the person at the desk judge the full effect of that click.

### See also

[Display Arranger](#chapter-displays) · [Activity Monitor](#chapter-activity-monitor) · [LispAmp](#chapter-lispamp)

[Back to contents](#contents)

---

<a id="chapter-displays"></a>

## 02 · Make two monitors meet at the right edge

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

You put a small monitor to the right of a large one. The pointer crosses at the top and sticks at the bottom. Before adjusting the hardware, look at the heights of the two rectangles in [Display Arranger](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/displays/displays.lisp#L1809).

A 3840 × 2160 screen at scale 2 occupies **1920 × 1080** desktop units. A 1280 × 720 neighbor at scale 1 leaves 360 units of that edge without a neighbor. Line up their tops and you have a crossing along the first 720 units. Line up their bottoms and the crossing moves down. You can choose which part of the edge feels like a wall.

<a id="chapter-displays-draft"></a>

### Preview a change

Open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/palette.lisp#L2730), type `>open-display-arranger` and press Return. Use one Arranger window for the exercise. If you already have a draft you care about, finish that work first.

1. Click a rectangle. Match **Selected Display** with the monitor you intend to change. Keep the serial number and fingerprint private when sharing pictures. **No displays reported** means there are no outputs to edit in this view. A nested desktop may see only a virtual output.
2. Check **Resolution**, **Refresh**, **Scale** and **Transform**. The first two buttons cycle through available choices. For a reversible experiment, note the selected scale, then choose another. At the same resolution, a larger scale produces a smaller rectangle in desktop coordinates. Look for **Unapplied changes**.
3. With two monitors, drag the smaller rectangle to the side you want. Watch the edges snap together. Make sure they share a stretch of edge. Touching corners leave no route across. With one monitor, try **90** under **Transform** and watch the width and height exchange places.
4. Press **RESET**. The diagram returns to the layout in force. Nothing in this experiment requires **APPLY**.

**SET PRIMARY** chooses the main output. **FRONT PANEL HERE** lets you place the panel separately. **DISABLE** removes an output from use and can rearrange its neighbors. The Arranger won't let you disable the last enabled output.

<a id="chapter-displays-focus"></a>

### Send the work across, or go there yourself?

You can work on another monitor without rearranging the displays. Imagine the editor on screen A and a shell on B. With the editor focused, [`focus-next-output`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L424) selects the next output and looks for an active window there. If B is empty, it clears keyboard focus and makes B the destination for new windows. The editor stays on A.

Now start from A again. [`move-window-to-next-output`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L486) takes the window, looks for the next output relative to **that window**, moves it and requests focus there. A display profile has no reason to change in either case. The [`display-output`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/displays/displays.lisp#L265) you'll meet below is a specialization of [`desktop-output`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/protocol.lisp#L731). It describes a display. The second command needs a window to move.

<a id="chapter-displays-confirm"></a>

### Decide what survives

- **SAVE PROFILE** writes a draft for this set of monitors. The desktop stays as it was. Reopening the Arranger can bring back this draft even after **RESET**. Reset only discards edits in the open window.
- **APPLY** requests a live change. Save your work first. Keep the monitors connected and the Arranger open. Check the pointer crossing, the panel and the readability of text before committing. Start with a small change on a setup you can recover.
- **REVERT NOW** requests the previous layout. If the screen becomes unreadable, stop pressing keys and give the ten-second countdown time to expire. A running session attempts the same rollback automatically. A stalled session or a backend that rejects the old layout can defeat that protection.
- **KEEP CHANGES** ends the countdown and saves a profile. A future match for that monitor set can apply it automatically, without another countdown. If you see **Kept, but the profile was not saved**, the layout is already live. Check the reported file error before expecting it to survive login.

Why keep the cables in place? Picture a laptop and monitor with four seconds left to decide. The monitor disconnects. The old two-screen snapshot no longer describes what's connected. The manager cancels the countdown and can immediately apply a saved laptop-only profile. Waiting out those four seconds won't bring the original layout back. Check the connected outputs and active profile again after any change in the set.

The usual files are `~/.config/generix/displays-drafts.sexp` for drafts and `~/.config/generix/displays.sexp` for confirmed layouts. A successful keep also tries to remove the matching draft. If you see **Not applied**, check what actually changed on each output. The Arranger keeps the rejected draft available for adjustment.

### Under the hood

<a id="chapter-displays-edge"></a>

#### Measure a crossing without a monitor

Open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L1533). Paste each line separately and click **Eval**. Each [`display-output`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/displays/displays.lisp#L265) represents one monitor. A [`display-profile`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/displays/displays.lisp#L267) groups the outputs into a layout and records where the panel goes. The examples use new display objects with made-up names. They never go to the compositor. Predict the two values in the first result, then change the transform to `:normal`.

```lisp
(multiple-value-list (generix.displays:output-logical-size (make-instance 'generix.displays:display-output :name "A" :width 3840 :height 2160 :scale 2.0 :transform :rotate-90)))
```

Expect `(1080 1920)`, then `(1920 1080)`. [`output-logical-size`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/displays/displays.lisp#L302) divides each dimension by the scale, rounds to whole units and swaps the axes for a quarter turn. Now give the second screen a vertical offset of 360.

```lisp
(flet ((screen (name x y w h) (make-instance 'generix.displays:display-output :name name :x x :y y :width w :height h))) (generix.displays:shared-edge (screen "A" 0 0 1920 1080) (screen "B" 1920 360 1280 720)))
```

The shared edge measures **720**. Change `360` to `1080`. Now it measures **0**. [`layout-contiguous-p`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/displays/displays.lisp#L342) uses a positive shared edge to decide which displays are reachable from one another. [`layout-gap-free-p`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/displays/displays.lisp#L355) also checks for overlaps. An L-shaped desk passes both checks with empty space in one corner.

<a id="chapter-displays-deadline"></a>

#### Follow the deadline

Suppose [`apply-display-layout`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/displays/displays.lisp#L948) receives a clock reading of 5000 milliseconds and the backend accepts the change. It retains the previous profile and marks the manager `:pending-confirm` with a deadline of 15000. At 14999, [`tick-display-confirm`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/displays/displays.lisp#L1051) reports one millisecond left. At 15000 it requests a revert. [`poll-displays`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/displays/displays.lisp#L1064) advances this clock from the session loop even when the panel is hidden. Closing the window removes a view of the countdown.

A connection change matters more. [`update-connected-displays`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/displays/displays.lisp#L845) drops a pending snapshot belonging to the previous set. On the physical backend, [`probe-session-outputs`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/displays/displays.lisp#L870) uses make, model and serial when a serial is present. With no serial it falls back to the output name. Changing ports can therefore change the match.

### System design

<a id="chapter-displays-boundary"></a>

#### Where did the change fail?

[`apply-session-layout`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/displays/displays.lisp#L714) sends the whole proposed configuration through the hardware abstraction layer. Follow the request into [`generix/c/hal_outputs.c`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/c/hal_outputs.c). Only after acceptance does the Lisp side select the primary output and panel location and reconfigure windows. The software framebuffer path can instead use an in-memory implementation. A passing timing test there verifies the manager's decisions. It says little about which modes a particular monitor will accept.

Two failure reports deserve different investigations. For a rejection, compare the requested modes and current output handles with the backend's reply. For a failed save, inspect [`keep-display-changes`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/displays/displays.lisp#L1022). It clears the pending state before writing. Retrying a file write should never require another risky mode change. A useful addition would be a separate retry for saving the confirmed layout.

The refresh value crosses this boundary in millihertz. A reported `60000` means 60 refreshes per second. [Calculate the time available for one frame](#chapter-lispcalc-period) before using [Activity Monitor](#chapter-activity-monitor) to investigate a slow desktop.

### See also

[Hardware Rack](#chapter-hardware-rack) · [LispCalc](#chapter-lispcalc) · [Activity Monitor](#chapter-activity-monitor)

[Back to contents](#contents)

---

<a id="chapter-screensaver"></a>

## 03 · Choose a screensaver for an idle desktop

> **Needs review.** Last checked against 2026-12-21 generix@890ab0c. This preview uses different or uncommitted sources.

<a id="chapter-screensaver-preview"></a>

### Try a scene

![Horizon is running in the preview. Off disables the idle timer. Full screen still works.](../examples/figures/screensaver.png)

*Screensaver. Horizon is running in the preview. Off disables the idle timer. Full screen still works.*

Open **Applications → Screensaver** or press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/palette.lisp#L2730) and run `>open-screensaver`. The preview moves while the window has focus. Choose **Horizon** to fly over a wireframe valley, **Starfield** to fly through stars, **Ribbons** for bouncing neon outlines or **Plasma** for waves of color. Try **Slow** and **Fast**. With the keyboard, use Tab to reach a row and the left and right arrows to change the selection.

Click **Full screen**. Each active display shows the selected animation. Move the pointer or press a key to return. To run it directly, use `>start-screensaver` in Meta-Run. This also works with **Idle (min)** set to **Off**.

**Anyone can dismiss the animation.** To bring up the desktop's lock prompt, use [`lock-session`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L587). Check [how the passphrase works](DESKTOP.md#chapter-settings-private) before relying on that prompt.

<a id="chapter-screensaver-timer"></a>

### Set a timer

Choose **1** in **Idle (min)**, close [Screensaver](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/screensaver/screensaver.lisp#L81) and leave the desktop alone for a minute. Input restarts the countdown. A full-screen client, open menu or active drag can postpone the start. To undo the change, use [`open-screensaver`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/screensaver/screensaver.lisp#L85) and choose **Off**, the default. The original scene and speed are **Horizon** and **Normal**.

The desktop saves [`screensaver-scene`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/screensaver/scenes.lisp#L11), [`screensaver-speed`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/screensaver/scenes.lisp#L13) and [`screensaver-minutes`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/settings.lisp#L17) through [the usual settings file](DESKTOP.md#chapter-settings-save). If the choices disappear after login, check [whether autosave was suspended](DESKTOP.md#chapter-settings-partial).

### Under the hood

<a id="chapter-screensaver-frame"></a>

#### Freeze the clock

Predict which frame at normal speed matches 300 milliseconds at double speed. In the [Workbench REPL](WORKBENCH.md#chapter-repl), draw both frames on a disposable canvas and compare the pixels.

```lisp
(let ((c (generix.canvas:make-rgba-canvas 96 64)))
  (unwind-protect
       (flet ((frame (ms speed)
                (generix.screensaver:render-scene
                 c 0 0 96 64 ms :scene :ribbons :speed speed)
                (loop for i below (* 96 64)
                      collect (sb-sys:sap-ref-32
                               (generix.canvas:canvas-sap c) (* 4 i)))))
         (equal (frame 300 :fast) (frame 600 :normal)))
    (generix.canvas:destroy-rgba-canvas c)))
```

Expect `T`. Change 600 to 900 and expect `NIL`. The scene computes its positions from elapsed time. It can draw a later frame without replaying the ones in between. The preview and full screen both call [`render-scene`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/screensaver/scenes.lisp#L160). They use different rectangles and clocks.

### System design

<a id="chapter-screensaver-ownership"></a>

#### Who owns the timer?

The settings window asks [`limit-session-wait`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session-workspace.lisp#L334) for short waits while its preview has focus. Closing the window ends those requests. The desktop session still records input and checks the delay **after** draining queued events. A key already waiting in the queue wins the race with the timer.

[`start-screensaver`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session-workspace.lisp#L382) skips the wait. The session grabs input, hides the cursor and prepares a drawing surface per output. The compositor scales each drawing to its display. Its longest edge is capped at 1280 pixels to bound the cost of drawing and uploading frames. On a display change the session rebuilds the surfaces. A wake event releases them and leaves the original window focused.

The saver has its own state, exposed by [`session-screensaver-active-p`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session-workspace.lisp#L330). The session lock takes precedence and owns its own textures and input handling. If a scene fails to draw, the session dismisses the saver and records a compositor incident. Inspect [`generix/tests/test-screensaver.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/tests/test-screensaver.lisp) for the failure, wake and two-display exercises.

### See also

- [Display Arranger](#chapter-displays) for arranging outputs.
- [Keyboard and pointer](DESKTOP.md#chapter-input) for the lock shortcut and keyboard layout.

[Back to contents](#contents)

---

<a id="chapter-activity-monitor"></a>

## 04 · Which process is busy right now?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

A long-running player has started dropping audio. You sort **CPU %** and it sits near the bottom. Could it have spent the last second flat out? Yes. That column averages over its lifetime. An hour of idling can hide an expensive second.

Open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/palette.lisp#L2730), enter `>open-process-inspector` and press Return. The window is called [Activity Monitor](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/process-inspector/process-inspector.lisp#L1114). Keep it on **Processes** with **Live** showing for several seconds. The normal interval is a second and a half. At 60 Hz about 90 display frames pass between samples. For one missed frame, this is a coarse instrument.

<a id="chapter-activity-monitor-burst"></a>

### Catch a burst

1. In **Flat**, click **Filter** and type part of a process name or the digits of a PID. Try a name already visible in the table. Click the row. Compare **Live CPU** and **Lifetime** below the process name with the number in the table. A dash under Live CPU can mean the monitor still needs a second reading.
2. Click **Live** to get **Paused** and hold the sample still. **Freeze** is dangerous here. It can immediately stop the selected process or continue a stopped one. Leave the signal buttons alone. **SIGTERM** and **SIGKILL** have a separate arm and confirm sequence. A new list disarms them. A tab change, a filter edit or even the next live refresh can make a confirmation disappear. Pausing the table keeps the picture still. The process itself can keep working or exit.
3. Click the filter and press Escape to clear it. Type `(> delta-cpu 5)`. Now every row should have used more than five percent of one CPU over the measured interval. The **CPU %** column can still read less than five. Select a row and use the detail line to check. An idle machine may give you an empty list. Try `(>= delta-cpu 0)` to include idle and unsampled processes.
4. Clear the filter again. Try `(and (> rss 100) (> threads 1))` to look for processes with over 100 MiB resident and more than one thread. Switch to **Tree**. Filtering happens before tree construction, so a missing parent may have failed the test. Clear the filter before tracing ancestry.
5. Click **Paused** to resume. With a row selected, open **Threads** to look for a busy worker. The ticks there accumulate. Use **Detail Refresh** and compare the same thread ID twice. The normal process refresh can reuse cached detail. **FDs** and **Maps** can expose personal paths. Take care with screen sharing and the **Agent** button.

Keep the process selected and compare **Inspect** with the detail table. The toolbar acts on the [`os-process`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/process-inspector/telemetry.lisp#L122). **Splice** sends that process to the Listener even when you're looking at an individual thread. Each detail row has its own object. Follow a [`process-thread`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/process-inspector/telemetry.lisp#L285) by TID. If you see the same filename in **FDs** and **Maps**, compare the columns. A [`process-fd`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/process-inspector/telemetry.lisp#L248) gives you a descriptor number and its target. A [`process-map`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/process-inspector/telemetry.lisp#L266) describes a range of memory. Several ranges with different permissions can share one backing file.

For a native app there may be no process with the app's name. Several windows can share one Lisp image. An external player followed by [LispAmp](#chapter-lispamp) can have a PID of its own.

<a id="chapter-activity-monitor-host"></a>

### Check the rest of the machine

On **Hardware**, look at **Per-Core CPU Load** alongside **CPU TOTAL / SYS**. One saturated core and seven quiet ones can average 12.5 percent. Read **Linux Pressure Stall (PSI avg10)** alongside the usage plots for clues about time spent waiting for CPU, memory or I/O. These averages cover a different interval from the last CPU sample.

Look for **Thermal Sensors (hwmon)**. **No thermal sensors exposed** tells you what the probe could see. A GPU marked **n/a** likewise gives no evidence that it was idle. To identify hardware, try **Devices**, **Rescan /sys**, then expand a bus and select an entry to see its attributes. Here **Inspect** targets the selected [`hw-device`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/process-inspector/device-tree.lisp#L15). For actual controls go to [Hardware Rack](#chapter-hardware-rack). On **Services**, **Inspect** takes a selected [`init-service`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/process-inspector/telemetry.lisp#L547). The list comes from lilac-init, which may account for only a fraction of the running processes.

On **Lisp VM**, read **HEAP**, **Cons rate** and **Total GC** together. Try **Sample VM** before and after doing a few calculations in [LispCalc](#chapter-lispcalc). The heap measures SBCL dynamic space. The rate estimates bytes allocated per second across that image. Total GC accumulates collector time in milliseconds. A rising total alongside a falling heap is quite plausible. Old objects may have been collected. Other windows and the monitor itself contribute.

Select a thread on **Lisp VM** and click **Inspect Thread**. The [`lisp-thread-entry`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/process-inspector/telemetry.lisp#L611) includes the SBCL thread object and its sampled status. Use **Splice Thread** to bring that entry into the Listener. For CPU ticks by Linux thread ID, return to the process details.

For a suspected leak, repeat the same work and compare the low points after collections. Record the heap, total GC and process RSS separately. RSS includes other resident pages such as mapped files. Leave **Run Full GC** and **Reset Layout Guard** alone. Both intervene in the system you're observing. On this tab even typing `g` outside a text input can run a full collection.

### Under the hood

<a id="chapter-activity-monitor-filter"></a>

#### Give the filter a contradictory row

Open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L1533), paste this single line and click **Eval**. Read the `=>` status for the whole result. The invented worker averages one percent over its life and has recently used half a CPU. Its resident set is exactly 100 MiB. Predict which tests succeed.

```lisp
(let ((p (make-instance 'generix.process-inspector:os-process :cpu 1 :delta-cpu 50 :rss 104857600))) (mapcar (lambda (q) (generix.process-inspector:process-matches-filter-p p q)) '("(> lifetime-cpu 5)" "(> cpu 5)" "(> rss 100)" "(= rss-bytes 104857600)")))
```

Expect `(NIL T NIL T)`. Remove `:delta-cpu 50` and the second result turns false. The field `cpu` prefers a recent reading and falls back to lifetime CPU. For a missing recent reading, `delta-cpu` alone uses zero. [`display-processes`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/process-inspector/process-inspector.lisp#L534) orders the table by lifetime CPU when sorting that column.

Try an unfinished `(> rss` in the window. The status says **Lisp filter: editing...** and the list opens back up. Finish it with the wrong field, as in `(> rs 100)`, and the list can empty. [`compile-process-filter`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/process-inspector/telemetry.lisp#L507) passes every row during a read error. After a successful read, the interpreter rejects a row on an evaluation error. Check the field spelling before believing a count of zero. Only a small set of operators and fields have meaning here. Compare the evaluation rules in [LispCalc](#chapter-lispcalc-trust).

### System design

<a id="chapter-activity-monitor-clock"></a>

#### Keep two clocks together

In [`generix/apps/process-inspector/telemetry.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/process-inspector/telemetry.lisp), [`sample-host-telemetry`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/process-inspector/telemetry.lisp#L866) pairs a PID with its start time. That keeps a new process from inheriting the ticks of a previous occupant of that PID. On four cores with 400 new host ticks and 50 new process ticks, the calculation is `100 × 4 × 50 / 400`, or 50 percent. Multiple busy threads can take a process above 100 percent.

The same identity check matters even more for a signal. Suppose the paused list shows PID 510, but that process exits and a new one gets number 510. The signal path in `telemetry.lisp` rules out PID 1, Generix itself and other owners. It opens a process handle (`pidfd`), reads the identity again and checks the start time and ownership before sending through that handle. A different start time stops the request. You can follow this in `send-signal-to-process` without sending a signal.

Now switch to **Hardware**, wait for a few readings, then return to **Processes**. [`poll-activity-monitors`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/process-inspector/process-inspector.lisp#L688) sampled the host while you were gone. It skipped the process table. Which of those readings belongs in the denominator?

Give the aggregate counter 1,000 ticks and the process 10 on the first visit. At 1,200 and 1,300 you look at Hardware. At 1,400 you're back, and the process is at 60. Comparing the process's 50 new ticks with the last **100** host ticks would show 200 percent. The process started its interval at **1,000**. There were **400** ticks, so the answer is still 50 percent.

`sample-cpu-telemetry` keeps a host baseline alongside the process table. Both advance on a process survey. The per-core plot has its own more recent baseline. This separation is what lets a single window display two true percentages covering different spans of time. You can test the design by inserting any number of host-only samples between the same two surveys. The process rate must stay the same.

### See also

[Hardware Rack](#chapter-hardware-rack) · [Display Arranger](#chapter-displays) · [LispCalc](#chapter-lispcalc) · [LispAmp](#chapter-lispamp)

[Back to contents](#contents)

---

<a id="chapter-lispcalc"></a>

## 05 · How long is a frame?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

A display refreshes 60 times a second. You want the interval in milliseconds. If you round it to 17 and count 60 intervals, you end up at 1020 milliseconds. Where did the extra 20 come from?

<a id="chapter-lispcalc-period"></a>

### Keep the fraction

Launch a fresh [LispCalc](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispcalc/lispcalc.lisp#L596) through [`Super+Space`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/palette.lisp#L2730) with `>open-lispcalc`. Click the input beside **Back** and **CE**. Use only expressions you trust. This calculator can execute Common Lisp in the running desktop, including forms with side effects.

1. Type `1000/60` and press Return. **ANS** shows `50/3` and the line below starts with `16.666`. Look for the calculation on the **Paper tape**.
2. Click **Exact**. The button changes to **Float** and the decimal moves up. Click the tape row. The input still says `50/3`. Append `*60` and press Return. You get 1000 milliseconds back. Click **Float** to restore the exact display.
3. Click the first tape row again. Find **Angle** below the keypad. Click through **Data** to **Time**. The unit buttons should say **ms** and **us**. Click **us** once to get **Hz**. Click **Convert** with the fraction still in the input. Expect 60. The calculator used the period to find the frequency.

Right-click the `1000/60` tape row. That runs [`inspect-calc-entry`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispcalc/lispcalc.lisp#L49) on a [`calc-entry`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispcalc/lispcalc.lisp#L17). Compare **Result**, **Float** and **Lisp type**. The value is a ratio even when the display leads with the decimal.

To calculate with it elsewhere, first clear or preserve the [Workbench REPL](WORKBENCH.md#chapter-repl) input. Middle-click that same row. The command [`splice-calc-entry`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispcalc/lispcalc.lisp#L54) uses [`open-workbench-shell`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/workbench/workbench.lisp#L2714) and inserts the text `50/3` at the cursor. It leaves submission to you. Edit the line to read exactly `(* 60 50/3)` before pressing Return. The parentheses tell the REPL to read Lisp. Expect `1000`.

Now change the question to a 144 Hz display. Try `1000/144`. The answer is `125/18`, a little under seven milliseconds. That's how often the display refreshes. To find out where an application is spending its time, see [Activity Monitor](#chapter-activity-monitor).

<a id="chapter-lispcalc-stack"></a>

### Make a recoverable mistake

![The error appears at the foot of the window. The input still says 0, X still holds 50/3 and the paper tape still has just one entry.](../examples/figures/divide.png)

*Divide by zero. The error appears at the foot of the window. The input still says 0, X still holds 50/3 and the paper tape still has just one entry.*

Click **RPN** to try reverse Polish notation. Here the operator comes after its operands. You see up to four stack positions, with the most recent number at the bottom in **X**. Your earlier answer comes along. For this exercise use **Clear** beside **Roll** to empty the stack. The **Clear** above the paper tape removes the history instead.

1. Type `1000` and press Return. Type `60` and press Return. Check **Y** for 1000 and **X** for 60. Click **/**. The result in X should be `50/3`. Division takes Y divided by X.
2. Type `0` and click **/** without pressing Return first. Look at the error, the input and X. The zero is still editable. X is still `50/3`.
3. Press Escape to clear the input. Type `2` and click **/**. The half-frame interval is `25/3`. Compare the tape with the operations you attempted. Only successful calculations left rows.

In RPN, typing a slash normally applies division immediately. Press Tab first if you want to type a whole expression like `50/3` and submit it as one number. Turn **RPN** off to return to ordinary expressions. Copy out anything you want to keep before closing this calculator.

### Under the hood

<a id="chapter-lispcalc-tape"></a>

#### What does the tape remember?

Imagine a decimal display that wrote its rounded text back into the answer. How would you detect that without counting decimal places? Open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L1533), paste this line and click **Eval**.

```lisp
(let ((e (generix.lispcalc:make-calc-entry "1000/60" (generix.lispcalc:calc-eval "1000/60")))) (list (generix.lispcalc:calc-entry-exact e) (* 60 (generix.lispcalc:calc-entry-value e))))
```

Expect `("50/3" 1000)`. The entry keeps the number as well as printable text. In [`generix/apps/lispcalc/lispcalc.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispcalc/lispcalc.lisp), look at `append-entry`. Each row has an action that copies its exact text into the field. `toggle-float` rebuilds the display. Neither operation changes the number you computed.

Try the same calculation with the stack engine. Predict which position contains the divisor. The list starts with X.

```lisp
(generix.lispcalc:rpn-step '(60 1000) :/)
```

```lisp
(generix.lispcalc:convert-unit 50/3 :ms :hz)
```

The first returns `(50/3)`, a new stack. The second returns the number `60`. [`convert-unit`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispcalc/engine.lisp#L54) divides the period by 1000 to get seconds and then takes the reciprocal. The same path can convert microseconds for a sampler. At 8000 Hz a sample spans 125 microseconds.

#### Why the zero survived

Follow `operate` in the application. It calls `operand-stack` to try a pending operand on a provisional stack. Only after [`rpn-step`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispcalc/engine.lisp#L132) succeeds does `finish-operation` install the stack, clear the field and add a tape row. An arithmetic error returns control to the input with the old stack intact. An error that erased a typed operand would point first to this sequence in the application.

### System design

<a id="chapter-lispcalc-trust"></a>

#### Which language is on the line?

Type `(- 7 -3)` and `(-7 - 3)` separately in ordinary mode. The first gives 10. The second gives −10. [`expression-form`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispcalc/engine.lisp#L244) gives special treatment to a spaced leading plus or minus followed by numeric Lisp arguments. In the second example the infix parser treats the first minus as part of the calculation inside the parentheses.

[`calc-eval`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispcalc/engine.lisp#L256) disables evaluation by the Lisp reader, then deliberately evaluates a form. A numeric result check happens after evaluation. **Define key** uses that same route to install a function in the running image. Look at the label of a [`calc-button`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispcalc/lispcalc.lisp#L38). It gives a name and an argument count. [`define-calc-button`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispcalc/engine.lisp#L114) puts the live function behind the label. Installing another key with the same name replaces it even if the capitalization differs. An old tape row keeps its computed value. Repeating the formula with the replacement function can produce a different one.

Even a rejected result can have changed something outside the calculator. The stack recovery above has no way to undo that.

A tool that accepts formulas from an untrusted document would need a restricted arithmetic language and limits on expensive calculations. Put that decision at the input boundary. Changing the precision of the screen or adding a confirmation to one button would leave other callers of the evaluator unchanged.

### See also

[Display Arranger](#chapter-displays) · [Activity Monitor](#chapter-activity-monitor) · [LispAmp](#chapter-lispamp)

[Back to contents](#contents)

---

<a id="chapter-pixels"></a>

## 06 · What color is an invisible pixel?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

You're checking a tiny icon. One coral pixel sticks out into a field of turquoise. Further down, the icon fades into a checkerboard. Did the artist erase the colors there? Can you tell from a screenshot?

Let's make a specimen with a known answer. You'll be able to tell which of three views to trust when the same pixel looks different in all three.

<a id="chapter-pixels-tip"></a>

### Find the stray pixel

Open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L1533). Paste this as one line and click **Eval**. It builds a 24 × 18 image in memory and opens [Image Viewer & Pixel Loupe](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/image-studio/image-viewer.lisp#L265). The image has no file, so an empty **Directory Images** column and **File 0 / 0** are expected.

```lisp
(generix.image-studio:view-image (generix.image:make-generix-image 24 18 (loop for i below 432 append (append (if (or (< (mod i 24) 12) (= i 228)) '(240 96 72) '(32 192 192)) (list (nth (floor i 144) '(255 128 0))))) :name "Two inks"))
```

Give the viewer a wide window. If the Listener is taking half the space, you can close that spare Listener or enlarge the viewer. Look for **Two inks** on the right. Opening [`open-image-viewer`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/image-studio/image-viewer.lisp#L349) without an image gives you an empty viewer. Use the window with the specimen.

1. Click **1:1**. The picture shrinks to the size of a small icon. **Grid ON** can stay lit even when you see no lines. The lines appear at six times magnification.
2. Click **8x**, then **+** twice. Expect **1800%**. With **Mode: Pan** showing, drag the picture to put the color boundary in a comfortable spot. Move the pointer back over the middle band.
3. Look in the upper right of the viewing area. The white square at the center of the 9 × 9 loupe marks the pixel under the pointer. Ease along the boundary until you see coral projecting one cell into the turquoise. Its coordinates are `(12,9)`. The first pixel at the top left is `(0,0)`.
4. Move one cell right. The loupe should say `(13,9)` and `#20C0C0`. Toggle **Grid ON** off to see how the checkerboard affects this band. Toggle the grid back on.

If the loupe disappears, check **Loupe ON**, move onto a colored cell and give the middle pane more space. The loupe needs a viewport wider than 122 and taller than 150 logical units. **Fit** recenters the picture after a long drag. If you lose the tip, repeat the zoom steps.

<a id="chapter-pixels-bands"></a>

### Keep three samples

![The fourth pick lands on a single coral square at (12, 9). Read A:128 beside the swatch. The other three samples share one RGB value.](../examples/figures/pixels.png)

*Two inks. The fourth pick lands on a single coral square at (12, 9). Read A:128 beside the swatch. The other three samples share one RGB value.*

With the viewer focused, press `e` once to switch from **Mode: Pan** to **Mode: Pick**. Left-click the centers of three cells in column 13, working down the picture. Check the **A** reading under **Pixel Loupe & Swatch** each time. A stands for alpha, the amount of coverage. Zero leaves the background fully visible.

```text
Pixel      Stored RGB    A      Lisp integer
(13,3)     #20C0C0       255    #xFF20C0C0
(13,9)     #20C0C0       128    #x8020C0C0
(13,15)    #20C0C0         0    #x0020C0C0
```

The bottom band looks empty. Move across it from right to left. Watch the big chip turn coral even though the checkerboard continues uninterrupted. The viewer can recover the hidden color because you handed it the original pixels. A screenshot of this pane would record the checkerboard.

Click the coral tip as a fourth sample. In **Picked Swatches** the newest row comes first. Click the row for `(13,9)` to recover its alpha. Move the pointer from the history directly to the swatch buttons. Crossing the picture can replace the chip with a fresh hover reading.

**Copy #HEX** gives the same six digits for all three turquoise samples. It replaces the clipboard contents. **Copied** means the desktop accepted the full string. If you see **Copy failed**, the readout still gives you the value to type by hand. For a comparison that preserves alpha, read the eight digits next to `#x`. **Splice #x** appends a reference like `(%obj 1)` to the Listener input. The number inside the parentheses is a lookup key for the eight-digit color value. Save any unfinished input before trying it. The toolbar's **Splice** acts on the whole [`generix-image`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/image-studio/presentations.lisp#L31). Try **Inspect** beside it. Look for the 24 × 18 dimensions and 1,728 bytes of pixel data, four per pixel.

To sample while panning, switch back with `e` and right-click a cell. Try the empty margin beside the image too. Neither a right click nor a left click in Pick mode adds a row there. Inside the transparent band both can pick a color. Watch for coordinates in the loupe to tell the difference.

Close the specimen with [`Super+q`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L695) while the viewer is focused. The picks belong to that window. Nothing in the exercise requires saving an image.

### Under the hood

<a id="chapter-pixels-address"></a>

#### Reconstruct the address

In the first expression, `i` counts pixels from zero across each row. The first 12 columns use `(240 96 72)`. There's one extra coral pixel at index 228. Divide by 24. The quotient gives row 9, the remainder gives column 12. Every 144 pixels the expression changes alpha. That's six complete rows.

[`make-generix-image`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/image-codec.lisp#L55) expects four bytes per pixel in red, green, blue, alpha order. It checks for exactly 1,728 bytes here. Our tip starts at byte 912. What would move it down one row without changing any colors? Change `228` to `252` and evaluate the opening expression again. You get a second window. The new tip should read `(12,10)` and `#x80F06048`. Add another 48 to the index and the tip disappears into the transparent band. Try finding it by the chip alone.

Now work backwards from a mouse position. The offline experiment in `tests/pixels.lisp` gives the real viewer a 320 × 224 viewport starting at (20, 10) in window content coordinates. At 8x the image occupies 192 × 144 units. Centering leaves 64 units on either side and 40 above and below. Its top left lands at (84, 50).

For the point (192, 126), subtract that origin, divide by 8 and round down. You land on (13, 9). Drag the picture 16 units right and 8 up, then return the pointer to the original point. Predict the new reading before trying this in the Listener.

```lisp
(list (floor (- 192 (+ 84 16)) 8) (floor (- 126 (- 50 8)) 8))
```

Expect `(11 10)`, back on coral. The test sends the press, captured motion and release to the widget, then checks the hover channels. Trace [`viewport-screen-to-image`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/ui-widgets.lisp#L2324) in [`generix/lisp/ui-widgets.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/ui-widgets.lisp). It returns a validity flag **and** coordinates clamped to the image. At x = 83 before the drag, the flag is false and the column is zero. A click here used to produce a plausible pick at column zero. The left eyedropper now consumes the press and returns before reading the clamped pixel. Right-click checks for a valid hover first. Drag a crop beyond the edge in Screenshot Studio and you'll find the other use for that zero. The crop can extend to the first column and stop there.

<a id="chapter-pixels-paint"></a>

#### Compare the three colors

Focus on the half-covered turquoise. In [`generix/lisp/image-codec.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/image-codec.lisp) the image supplies `32 192 192 128` through [`image-pixel-rgba`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/image-codec.lisp#L66). Follow those numbers into the two painters.

- [`vp-blit-image`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/ui-widgets.lisp#L2398) samples the nearest source pixels and blends them against alternating gray squares. In the test's 8x view the background at (13, 9) has 46 in each channel. The painted result is `#277777`.
- [`vp-draw-loupe`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/ui-widgets.lisp#L2484) samples a neighborhood extending four source pixels each way. It blends translucent cells against a uniform gray of 48. The opaque chip below the loupe and the big chip on the right both show the stored RGB, `#20C0C0`.

Reproduce the main view's red channel with `(ash (+ (* 32 128) (* 46 127) 127) -8)`. The answer is 39, hexadecimal 27. The last shift divides by 256 and discards the remainder. The test reads the actual painted word from a private canvas before the grid and highlight are drawn. At the same column in the zero-alpha band it reads `#2E2E2E`. That explains why a screen sampler and the viewer can give different answers even when both land squarely inside a cell.

### System design

<a id="chapter-pixels-handoff"></a>

#### Which value should cross the boundary?

Suppose you want to reuse the middle band's turquoise as a translucent line in another Generix app. The history holds a [`color-swatch`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/image-studio/presentations.lisp#L89). Ask that object for its three representations in the Listener.

```lisp
(let ((s (generix.image-studio:make-color-swatch 32 192 192 128))) (format nil "~A  #x~8,'0X  #x~8,'0X" (generix.image-studio:swatch-hex s) (generix.image-studio:swatch-argb32 s) (generix.image-studio:swatch-rgba32 s)))
```

Expect `#20C0C0  #x8020C0C0  #x20C0C080`. [`copy-swatch-hex`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/image-studio/presentations.lisp#L138) discards alpha. [`splice-swatch-color`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/image-studio/presentations.lisp#L151) puts alpha first. Canvas drawing takes RGBA with alpha last. Passing the spliced integer straight to an RGBA painter would change the red channel to 128 and the alpha to 192. Choose the conversion at the call site where you know what the receiving tool expects. **Motif Ramp** runs [`inspect-motif-ramp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/image-studio/presentations.lisp#L155), a worked example in [`generix/apps/image-studio/presentations.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/image-studio/presentations.lisp). It takes RGBA.

#### Who should remember a pick?

In [`generix/apps/image-studio/image-viewer.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/image-studio/image-viewer.lisp), [`view-image`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/image-studio/image-viewer.lisp#L331) opens the standalone viewer. Motion updates one reusable hover object. [`viewer-record-swatch`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/image-studio/image-viewer.lisp#L63) makes a fresh object on each pick and retains the last 24. If history saved references to the hover object, the entire comparison would change when you moved the pointer. If you step to a different file, the history survives and its rows carry coordinates without a source filename. Use separate windows when provenance matters.

The embedded [`make-image-viewer-panel`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/image-studio/image-viewer.lisp#L269) shares the viewport but wires a pick directly to clipboard copying. The same margin click that once added an unexpected history row in one window could overwrite your clipboard in another. Checking the position in the shared viewport protects both callers. Deciding how many old samples to keep still belongs to the standalone viewer.

There is a second boundary after a valid pick. Follow `copy-text-to-clipboard` in [`generix/apps/image-studio/presentations.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/image-studio/presentations.lisp). It delegates to [`copy-clipboard-text`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/hal-abi.lisp#L1044) in [`generix/lisp/hal-abi.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/hal-abi.lisp). The same check now serves Handbook examples and the [pull command](SYSTEM.md#chapter-transfer) in Epoch. The C backends return the number of UTF-8 bytes accepted. The Lisp framebuffer returns the stored string. What would a test for a true value alone tell you in Lisp? Even −1 and zero count as true.

The chapter test gives the viewer a private backend that accepts six bytes of `#20C0C0`. The hash sign makes seven, so the status must say **Copy failed**. Change the answer to seven and the same action succeeds. That still leaves the receiving application's paste behavior to check separately.

### See also

- [Measure without losing precision](#chapter-lispcalc)
- [Keep a generated image for comparison](#chapter-diffusion-studio-keep)

[Back to contents](#contents)

---

<a id="chapter-lispamp"></a>

## 07 · The meters move but the room is quiet

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

You can learn [LispAmp   ·   Audio Deck](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispamp/lispamp.lisp#L872) with no music library, browser or speakers. Its demo has a four-track playlist, a running clock and a stereo signal made for the meters. Silence is the expected result.

<a id="chapter-lispamp-demo"></a>

### Open directly into the demo

![MOCK identifies the source. The deck is paused 2 minutes and 47 seconds into a simulated track.](../examples/figures/deck.png)

*Demo deck. MOCK identifies the source. The deck is paused 2 minutes and 47 seconds into a simulated track.*

Start with other decks closed. Open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L1533), paste this single line and click **Eval**. It opens a floating window with the demo already selected, paused at 2 minutes 47 seconds. Close the window when you're finished. While open, even a demo can take media keys meant for another player.

```lisp
(generix.lispamp:open-lispamp :backend (make-instance 'generix.lispamp:mock-audio-deck-backend :playing-p nil))
```

1. Verify **MOCK**, **PAUSE** and **Demo · synthesized stereo**. Look for **Midnight on the Ring Road**. The duration beside the long slider should be **04:00**. Click the big digits to show the time remaining. Expect **-01:13**. Click again to return to elapsed time.
2. Click **PL** to open the drawer. Check **Source** for **Demo / Mock**. Read **Up Next**. With shuffle off the next track is **Sprite DMA**. Turn **SHF** on and the first item becomes **After the Last Train**. Turn it off again. This demo has a repeatable shuffle.
3. Click **Sprite DMA** under **Up Next**. The track starts playing. Look for **03:07** at the right of the slider. **Session history** now includes both titles. Click **Midnight on the Ring Road** in **Session history**. The Inspector shows an [`audio-track`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispamp/protocol.lisp#L73) snapshot with the position and duration recorded for that track. **Log** writes to a daily note, even for a demo. Leave that button alone for this exercise.
4. Close the drawer with **PL**. Click the moving display to cycle from the 20-band spectrum to a waveform, stereo meters, off and back. Try the **Vol** slider while watching the meters. **Shade** collapses the deck while playback continues. With focus on the compact deck press `s` to expand it again.
5. Press **||** to pause and **[]** to stop. The second action returns the demo clock to zero. Leave any search and YTM controls untouched if you're staying offline.

Reopen **PL**. With the [Workbench REPL](WORKBENCH.md#chapter-repl) input empty, middle-click **Sprite DMA** in **Session history**. Look for a quoted list with artist, title, album and `:seconds`. The 187 seconds come from the duration, even with the demo clock at zero. The text stays in the input until you use or clear it.

<a id="chapter-lispamp-player"></a>

### Follow a real player

For ordinary use, open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/palette.lisp#L2730) and enter `>open-lispamp`. Expect player discovery, possible artwork fetching and a PipeWire monitor during playback. If another application is already playing, check the source and title before touching any controls. A source switch changes what the deck follows. The previous player can keep playing.

- **Nyxt YT Music** follows YouTube Music in Nyxt. If the connection is missing, **Open YTM in Nyxt** requests the site. This can start a browser and use your session. Treat **Like** as a real account action.
- **MPRIS2** looks for media players via `playerctl`. Start a track in your own player first, open **PL** and choose **MPRIS2**. Look for the player name in the status line. If several players are active, the first reporting **Playing** wins. Pause the others in their own windows if the deck keeps following the wrong one. **No MPRIS player available** means the query yielded no usable player. Check that the player exposes MPRIS and that the desktop can run `playerctl`.
- **Demo / Mock** returns to the silent source. The drawer’s **Search YTM** still targets the online service. A pinned mix is an [`audio-bookmark`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispamp/protocol.lisp#L74). Clicking it can switch the deck back to Nyxt and request the URL.

If the title and clock advance but you hear nothing, check the player's own volume, then [follow its stream to the output](#chapter-hardware-rack-audio). If you can hear music but the spectrum stays flat, expand the deck, check that visualization is on and look for **PipeWire monitor unavailable** or **PipeWire monitor ended**. The player and the meter have separate connections.

### Under the hood

<a id="chapter-lispamp-stereo"></a>

#### Make two loud channels cancel

At 48 kHz, 512 samples per channel span about 10.67 milliseconds. Check `512*1000/48000` in [LispCalc](#chapter-lispcalc). The analyzer expects those samples in a single array, left then right, repeated 512 times. Try the following Listener line. It sends nothing to the speakers.

```lisp
(let ((s (make-array 1024 :element-type 'single-float)) (a (generix.lispamp:make-analyzer))) (dotimes (i 512) (let ((x (if (evenp i) 0.5f0 -0.5f0))) (setf (aref s (* 2 i)) x (aref s (1+ (* 2 i))) (- x)))) (generix.lispamp:analyze-frame a s) (list (subseq (generix.lispamp:analyzer-levels a) 0 4) (reduce #'max (generix.lispamp:analyzer-bins a))))
```

The first four readings are all **0.5**. They're the left and right peaks followed by each channel's root mean square level, a measure of signal strength. The largest frequency bin reads **0**. Look at [`analyze-frame`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispamp/fft.lisp#L83) in [`generix/apps/lispamp/fft.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispamp/fft.lisp). The code computes those four readings separately but averages left and right before analyzing the spectrum. Every pair adds to zero.

Change `(- x)` to `x` and `(evenp i)` to `(evenp (floor i 8))`. Both channels now agree, alternating sign every eight samples. The meter readings stay the same. The largest bin rises above zero. Each full cycle takes 16 samples, giving a 3000 Hz fundamental and 32 cycles in the analysis window. Look for the peak at bin 32.

### System design

<a id="chapter-lispamp-signal"></a>

#### Which signal is on the screen?

[`deck-poll-state`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispamp/protocol.lisp#L32) gets track information. A separate part of the deck needs actual samples. On the demo, `animate-deck` feeds [`mock-excitation`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispamp/fft.lisp#L129) straight into the analyzer. On a real source, `sync-monitor` in [`generix/apps/lispamp/lispamp.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispamp/lispamp.lisp) starts a PipeWire tap when the track is playing, visualization is enabled and the deck is expanded. Shading or disabling visualization detaches that tap.

Automatic targeting can look for a browser stream. For a non-browser MPRIS player the deck can monitor the output mix instead. Other applications can move the meters. If a faithful per-player spectrum matters, expose the selected audio target next to the source name and handle ambiguous matches in the monitor code. Changing the frequency calculation would leave the wrong audio flowing into it.

#### Which player gets a media key?

With the stock LispAmp handler, [`media-play-pause`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L557) toggles playback and [`media-pause`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L563) requests a pause. In the demo, [`media-stop`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L569) also rewinds, while [`media-next`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L575) and [`media-prev`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L581) move between tracks. Follow `active-deck` in the deck source. It takes the first open deck in the session's native window list. Keyboard focus doesn't enter that search. The deck's current [`audio-source`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispamp/protocol.lisp#L75) determines which backend receives the action. If you have two decks open, use the controls in the one showing the right title.

Try explaining how a song title reaches the Front Panel. In the stock setup, a [`now-playing-widget`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/bar-widgets.lisp#L682) can call [`lispamp-now-playing-snapshot`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispamp/lispamp.lisp#L910). The deck supplies the title, artist, playing flag and a copy of its level readings. Making this snapshot sends no request to the music player. The widget can show you the last sample while the deck waits for the next one.

Click the body of **Now Playing** away from the transport buttons. The stock callback [`focus-or-open-lispamp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispamp/lispamp.lisp#L919) follows that deck to its Activity. With no deck it can open the default backend, so start the [silent demo](#chapter-lispamp-demo) first if you're practicing.

The controls have their own timing problem. [`request-deck`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/lispamp/lispamp.lisp#L599) serializes real player jobs and keeps only the latest unsent volume or seek value of each kind. When a request completes, `publish-reply` checks whether its backend still owns the display. Switching sources clears pending actions, but an operation already sent can still affect the previous player. If you're leaving one track for another, pause the first and verify its state before switching.

### See also

[Hardware Rack](#chapter-hardware-rack) · [Activity Monitor](#chapter-activity-monitor) · [LispCalc](#chapter-lispcalc)

[Back to contents](#contents)

---

<a id="chapter-hacker-news"></a>

## 08 · Find one story worth revisiting

> **Needs review.** Last checked against 2026-12-21 generix@ccbab4e. This preview uses different or uncommitted sources.

Suppose you remember a discussion about a Lisp compiler. You want the original article, one good reply and a way to come back tomorrow. Each of those has a different address. The article belongs to its publisher, the reply to a Hacker News discussion and the bookmark to your local reader.

Run [`open-smallweb`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/folio.lisp#L511) from [`Super+Space`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/palette.lisp#L2730) to open [Folio](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/folio.lisp#L507) without fetching a page. On a first visit, try a sample from Pine Ridge. The Sources pane also leads to the feed inbox, Gopher, Gemini and NomadNet. Click **Sources** to reveal it on a narrow screen.

<a id="chapter-hacker-news-search"></a>

### Narrow the list

1. Choose **Hacker News** or run [`open-hacker-news`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/reader.lisp#L737). Both use the same Folio window. Opening a public list while online contacts the provider. Browsing adds nothing to **Unread**. Refresh is manual.
2. Try **Top**, **New**, **Best**, **Ask**, **Show** or **Jobs**. Press `/`, enter `Lisp compiler` and press Return. The query goes to Algolia, so leave private names out. Choose another feed to leave search.
3. Toggle **Boosted** to see only local matches. Toggle it off to recover the other results. Use `j` and `k` to highlight a title. Watch the discussion stay put. Press Return or click the title to request its replies.
4. In **Discussion**, replies fill the reader pane. On a wide screen, use **List** and **Sources** to hide either pane. Replies rewrap as you hide or restore each pane. Use `z` to fold a branch, `Z` to fold or expand all, and `n` and `p` to jump between top-level replies. **Profile** fetches the selected commenter's details. **Submitter** looks up the author of the story. Press Escape to close the profile.
5. Press `h` for the list or `l` for the reader. On a narrow screen **Back** brings the list and its selection back into view. Press `r` to retry the focused pane after a failure.

**Story** uses the matching feed text when available, then falls back to the submission. A link to a publisher can arrive without article text. Try `f` for numbered links here. The same key in the list toggles **Boosted**. **Source** separates the HN discussion address from the article address. Lowercase `o` requests the article in the default browser and uppercase `O` requests the discussion. For the browser bridges, choose **Firefox / Nyxt / copy**. If neither bridge is connected, Folio tries the clipboard.

<a id="chapter-hacker-news-matches"></a>

### Follow the same article on Lobsters

![The feed and both submissions point to the same compiler article. Switch to HN to return to willow’s folded reply.](../examples/figures/matched-news.png)

*One article, two discussions. The feed and both submissions point to the same compiler article. Switch to HN to return to willow’s folded reply.*

1. Choose **Sources → Lobsters**. Try **Hottest**, **Newest** or **Active**. Press `/`, type `lisp` and press Return to read that tag. **Next** and **Prev** keep the tag. If the service asks you to slow down, wait before retrying with `r`.
2. Open a submission. Its tags appear above the title. Fold one branch with `z`. The **Feed**, **HN**, **Lobsters**, **Lemmy** and **Mastodon** buttons appear when Folio has seen the same article in more than one place. Each discussion button shows the reply count. If several submissions on one network match, choose one from the list.
3. Choose **Feed** for the entry from your library. Reading a discussion leaves that entry's unread flag alone. Opening **Feed** marks it read. The **Story** tab also lets you read the matching text while keeping the submission selected.
4. Choose **HN**, then **Lobsters**. Each discussion remembers its selection, folds and scroll position. The first time you open a discussion, Folio requests replies only from the network you chose.
5. To check a surprising match, choose **Source** and compare the two addresses. **Separate this submission** removes it from the group. Return to the same submission and choose **Source → Restore article matches** to undo that choice.

Matching happens in this window using public article links from lists you have browsed and entries in your local library. A matching title alone means nothing. Different paths, query order or fragments keep articles apart. Folio never asks another network to search for a match.

<a id="chapter-hacker-news-lemmy"></a>

### Keep one Lemmy community in your inbox

![North supplies the replies to a post from the radio community. Add to Inbox keeps a local copy.](../examples/figures/lemmy.png)

*Reading through a second server. North supplies the replies to a post from the radio community. Add to Inbox keeps a local copy.*

1. Choose **Sources → Lemmy**. Enter a browsing server such as `lemmy.world`. Folio supports public Lemmy 0.19 servers with API v3. If you see a version or access warning, choose another public server.
2. Enter `technology` beside **!** and press **Go**. For a community hosted elsewhere, enter its full name, such as `!technology@lemmy.world`. Your browsing server must know that community. It supplies the posts and replies.
3. Try **Local** for communities hosted on the browsing server, then **All** for the wider public list it knows. Choose **Hot**, **New**, **Active** or **Top day** and try **Next**. Keys `1`, `2` and `3` switch between **Community**, **Local** and **All**.
4. Return to **Community** and choose **Add to Inbox**. Open **Unread**. Only posts from communities you explicitly include join your feed entries. Loading another page or refreshing the community list with `r` updates this local copy. Folio never follows a community on your behalf.
5. Open a post. **Discussion** names the community and the server supplying the replies. Compare the two addresses in **Source**. The local number belongs to the browsing server. **Open original discussion** uses the address supplied by the original publisher.
6. In **Lemmy → Communities**, choose **Open copy** to read offline or **Remove** to stop including a community. Removing it leaves **Saved** and **Replies** intact. Use `4` or `5` to find them.

A post or community marked NSFW stays hidden until you choose **Show content**. Folio excludes these posts from matching and the local inbox. The inbox keeps up to 100 posts per community and server in `lemmy-inbox.json`. Saved items and read flags live separately in `lemmy.json`. Lemmy clips go to `Clippings/Lemmy/`.

<a id="chapter-hacker-news-mastodon"></a>

### Read a Mastodon account without signing in

![Lee boosted Mira’s post. Browse account opens Mira’s public posts. Ben’s reply stays behind its warning until you select it and choose Show reply.](../examples/figures/mastodon.png)

*Who wrote the post? Lee boosted Mira’s post. Browse account opens Mira’s public posts. Ben’s reply stays behind its warning until you select it and choose Show reply.*

1. In **Sources → Mastodon**, enter `mastodon.social` in **Server**. Enter `@mastodon` in **@ / #** and choose **Go**. Try a remote address such as `@user@server` or a hashtag such as `#opensource`. Your browsing server has to know the account.
2. **Local** shows public posts from this server. **Federated** includes other servers it knows about. Some servers require login for these timelines. Try a public account, a tag or another server if you see that message. Use `1`, `2`, `3` and `4` for **Local**, **Federated**, **Account** and **Tag**.
3. Open a post. On a boost, look for the original author below the name of the person who shared it. **Browse account** opens that author's posts. **Earlier posts** shows the available parent chain. The replies may have gaps because the server only knows part of a conversation.
4. Choose **Show content** to reveal a warning or select a reply and choose **Show reply**. Returning with **Back** closes the warning again. Clips keep the warning in place of the text. **Media** and **Reply media** show descriptions. Opening an attachment in your browser contacts its host.
5. From **Account**, choose **Add to Inbox**. Only the public posts by that account join your local inbox. Boosts, sensitive posts and display-only responses stay out. Loading another account page or pressing `r` updates your copy. This public copy requires no login, follow or automatic polling.
6. Open **Inbox list** to review or remove a copy offline. Removing it leaves **Saved** (`5`) and **Replies** (`6`) intact.

Folio keeps up to 100 posts per account and browsing server in `mastodon-inbox.json`. It stores saved posts, saved replies and read flags in `mastodon.json`. Find clips in `Clippings/Mastodon/`.

<a id="chapter-hacker-news-previews"></a>

### Preview an image or link

![The illustration and its description come with Folio. Use Previews at the foot of the window to fold the picture or keep just the description.](../examples/figures/folio-previews.png)

*Pine Ridge offline. The illustration and its description come with Folio. Use Previews at the foot of the window to fold the picture or keep just the description.*

1. Open **Samples** and choose **A packet from Pine Ridge**. Find **Previews** at the bottom. Choose **Ask first**. The picture folds away. Choose **Show image details** to see it again.
2. Compare **Text only**, which keeps links and image descriptions, with **Inline**, which shows local pictures and summaries supplied by a public feed or server. Try the change offline.
3. On a public post or a feed entry, try **Preview link** or **Load image**. Check the address and choose **Load once** or **Cancel**. Loading contacts that host and reveals your network address. A thumbnail needs its own approval. Opening a warning with **Show content** sends no image request. Use **Hide content** in Discussion to close it again.
4. Use **Clear downloaded previews** to drop the pictures and summaries you fetched. Folio keeps up to six in this window. The links survive a failed request or a trip offline.

Folio can read PNG images. JPEG, WebP and GIF previews also need `ffmpeg`. Only the first frame is shown. An image over 4 MiB or 4,194,304 pixels exceeds the preview limit. A link may have no summary, or its page may redirect to a different site. You can still open the original.

<a id="chapter-hacker-news-accounts"></a>

### Open a personal list

![Connect a personal list or check how a service handles sign-in. Close returns to the article.](../examples/figures/folio-accounts.png)

*Choose a reading account. Connect a personal list or check how a service handles sign-in. Close returns to the article.*

Choose **Accounts** in the footer. Your public document stays open underneath. Pick the service you want to read.

- **Mastodon**. Check the server name and choose **Continue**. Approve read access in your browser, then paste the code within ten minutes. Look for your account and server above **Home** posts.
- **Lemmy**. Check that this is your own v3 server. Enter your username or email, password and one-time code if required. Lemmy can issue a session with write access. Folio uses it only to read **Subscribed**.
- **Lobsters**. Sign in on the web and copy your personal RSS address with its tag filters. Choose **Connect** and paste it into the masked field. Confirm the server to open **Filtered**.
- **RSS / Atom**. Paste a private HTTPS feed address here to read **Members**. Keep the address out of the public subscription box. The **Paste** button leaves the system clipboard unchanged.
- **Hacker News**. Sign in on the website. **Reply in browser** opens a discussion there for voting and replying. Your browser keeps its cookies. Lobsters discussions have the same shortcut.

Use **Refresh** for new items. **Public** returns to your article. Choose **Accounts** again to reopen the list or **Switch** to change accounts. **Disconnect** clears this connection locally. To revoke access on the server, use its website. Private lists show text and descriptions without loading external images. They stay out of the Inbox, history, saved articles, Notes, Inspector and Agent Desk.

Connections end when you close this window or after eight hours, whichever comes first. If access expires earlier, reconnect. If the server refuses authorization, check the server address, credentials and supported login method. You can continue browsing publicly.

**Gemini** asks for an identity on the capsule page. Verify the server key first. If a certificate is requested, check the full address. Enter the absolute path of a private PEM file containing the certificate followed by the matching unencrypted key. Use an ordinary file you own with mode `0600`. Choose **Use once**. The response stays private. Future requests start as a guest. Gopher and NomadNet also use guest access.

<a id="chapter-hacker-news-gopher-art"></a>

### Read a Gopher ring in color

![In Fit the whole 80-column picture is visible. The two links below the tower open local sample pages.](../examples/figures/gopher-art.png)

*Chate Radio at sunset. In Fit the whole 80-column picture is visible. The two links below the tower open local sample pages.*

1. In **Inbox**, choose **All**. If your own library is open, click **Samples** at the bottom of the list. Open **chate.io** under **Bookmarks**. This radio sunset and its two links work offline. To visit the live site separately, enter `gopher://chate.io/1` in the address bar and choose **Open**.
2. Look at the tower in **ANSI**, then switch to **Plain**. The colors disappear and the tower stays in place. **Escapes** shows the instructions behind the picture. Changing views uses the same local copy.
3. On a narrow screen, choose **Fit** to see the whole picture. Choose **80 cols** for larger letters and use the horizontal scrollbar to see the other side. Press `f` to number the links. Follow **Network map.txt** and use **Back** to return.

The controls appear on pages with artwork or formatting. **Save** keeps the artwork for offline reading. **Clip** keeps the text you see, without the terminal commands.

<a id="chapter-hacker-news-save"></a>

### Decide what to keep

Press `b` to save a submission. Choose **Save reply** on one comment, then click **Online** to work offline. Open **Saved** in the library and compare **Stories** and **Replies**. The first keeps the submission at the time of saving. The second opens the selected comment with its ancestors. Neither archives the publisher's page or every reply. The browser actions are blocked offline.

Choose **Unsave reply** to remove that reply. Pressing `b` again on the saved story removes its snapshot and leaves your reading history intact. Click **Offline** to go online again.

Try `i` in the list to inspect a [`hn-story`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/protocol.lisp#L327). In the discussion, select a reply and try `i` again for a [`hn-comment`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/protocol.lisp#L330). Pressing `a` offers the selected object to [Agent Desk](SESSIONS.md#chapter-agents-at-your-desk). Use `c` to preview a Markdown clipping. Check the author, story and reply permalink. Escape cancels. **Write to Notes** creates a new file in `Clippings/HN/`. Notes can sync to another machine. Unsaving in Folio leaves the clipping intact.

In **Saved**, each network has its own **Stories** and **Replies**. Lobsters keeps its snapshots and read flags in `generix/smallweb/lobsters.json` under your data directory. Your choices about separating submissions live in `separate.json` alongside it. A saved reply can include a placeholder for a missing parent.

<a id="chapter-hacker-news-migration"></a>

#### Recover older saves

On first use, Folio reads the standalone reader's `~/.local/share/generix/hn-state.sexp`. It writes its own versioned `generix/smallweb/hacker-news.json` under the data directory, normally `~/.local/share/`. The feed library is separate. If import fails, preserve the files, restore a valid legacy copy from backup and retry. Once the new file exists it takes precedence. Restore that file from backup if it becomes unreadable.

Folio is now the only Hacker News reader. The old file stays intact, so opening the source cannot overwrite the original saves. Only Folio’s JSON file includes replies you saved after moving. Back up that file before attempting recovery.

Existing Listener forms such as `(generix.hacker-news:open-hacker-news :feed :best)` still open Folio. The old package name is an alias for `generix.folio-hn`. There is no separate window or mode switch.

### Under the hood

<a id="chapter-hacker-news-filter"></a>

#### Filter without fetching

Open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L1533). Paste this single line and click **Eval**. Which titles survive? The two bindings last only for the experiment.

```lisp
(let ((generix.folio-hn:*hn-mute-domains* '("quiet")) (generix.folio-hn:*hn-boost-predicates* (list (cons "LONG" (lambda (s) (> (generix.folio-hn:story-descendants s) 5)))))) (flet ((story (title n) (generix.folio-hn:make-hn-story :title title :domain title :descendants n))) (mapcar #'generix.folio-hn:story-title (generix.folio-hn:hn-apply-filters (list (story "first" 6) (story "quiet" 40) (story "last" 20)) :boosted-only-p t))))
```

Read the `=>` line for `("first" "last")`. Raise the threshold to 10 and only `"last"` remains. [`hn-apply-filters`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/protocol.lisp#L532) drops muted stories before testing boosts. A mute pattern matches a substring of the domain or the full URL, ignoring case. Keep these predicates cheap. They run when the desktop rebuilds the list, and an error inside a predicate can look like a missed match.

<a id="chapter-hacker-news-profile"></a>

#### Is a byline a profile?

A story already contains its author's name. To see what a profile adds, ask the local sample provider for one. This form constructs its own mock and sends no request.

```lisp
(generix.folio-hn:hn-fetch-user (make-instance 'generix.folio-hn:mock-hn-backend) "lisper")
```

Look for `lisper (14820 karma)`. The answer is a [`hn-user`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/protocol.lisp#L351). Inspect it for the creation time and About text. If you were adding profiles to a story list, calling [`hn-fetch-user`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/protocol.lisp#L470) for every visible byline could turn one page of stories into a page of extra requests. Fetch the selected profile once and check the author again before displaying a late reply.

#### What does +3 count?

Suppose you loaded a discussion at 12 comments. [`hn-mark-story-read`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/store.lisp#L53) recorded 12 even if you read only the first reply. A fresh feed record with 15 descendants can now show +3. The calculation in [`generix/apps/smallweb/hn/store.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/store.lisp) subtracts the previous count and clamps the result at zero. Deletions can mask additions. Highlighting another row leaves the count alone.

### System design

<a id="chapter-hacker-news-order"></a>

#### Two sources of order, two kinds of delay

Find the five fetch and search operations in [`hn-backend-protocol`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/protocol.lisp#L460). Boosting and muting are absent. For the provider's part in the order, look at [`hn-fetch-feed`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/protocol.lisp#L462) in [`generix/apps/smallweb/hn/backends.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/backends.lisp). The normal **Best** path asks Algolia for stories above 150 points. Its fallback uses the Firebase best-stories list. **Top** uses a front-page tag or the Firebase top-stories list. Both normally request up to 30. A change in order after retry can start at the provider. To reproduce ranking complaints, record the source, received IDs and surviving IDs separately.

[`hn-fetch-comments`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/protocol.lisp#L466) tries an Algolia tree and can fall back to individual Firebase items. The defaults cap the result at 120 comments and depth 8 with roots at zero. A fallback that can't get any usable replies because a request failed reports an error. A successful request can still produce an empty list, for instance when only deleted leaves remain. If one child arrives and another request fails, the first is usable. Check what you have before clipping a reply.

<a id="chapter-hacker-news-identity"></a>

#### Can two stories get mixed up?

![Folio has returned to the compiler story. Its earlier request cannot fill this discussion.](../examples/figures/waiting.png)

*Waiting for replies. Folio has returned to the compiler story. Its earlier request cannot fill this discussion.*

![The reply from maple is nested under willow’s question. The OP badge marks the submitter.](../examples/figures/replies.png)

*The current discussion. The reply from maple is nested under willow’s question. The OP badge marks the submitter.*

Imagine clicking story 5, then story 8, then story 5 again before the first request returns. Pick which replies belong on screen before reading the checks.

1. The reader in [`generix/apps/smallweb/hn/reader.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/reader.lisp) keeps a highlighted row separate from the open discussion. Pressing Return starts a new request when you change stories. Selecting the same story again while its discussion is loading shares the pending request.
2. Folio keeps a separate identity for list and detail requests in [`generix/apps/smallweb/hn/provider.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/provider.lisp). Only the third operation matches the current detail, even though the first has the same story ID. The same check applies to failures. The queue in [`generix/apps/smallweb/folio.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/folio.lisp) keeps one pending request per kind, with the visible detail first.
3. A saved reply starts at the selection. The store walks the parent IDs to the root and validates the chain before publishing the new file. In [`generix/apps/smallweb/hn/store.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/store.lisp), each stored ID carries its provider and instance. Folio's clip preview checks the selection against the submission and includes only the selected reply.

Try the local fixture in [`generix/tests/test-folio-hn.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/tests/test-folio-hn.lisp). Predict which comments survive if you save a nested reply and reopen it offline. The check compares both IDs and the number of provider calls.

#### Why a reply can have a missing parent

The list in [`generix/apps/smallweb/hn/lobsters.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/lobsters.lisp) supplies a [`lobster-story`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/protocol.lisp#L345). A discussion returns a flat array of replies. Folio follows parent IDs to place each [`lobster-comment`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/protocol.lisp#L348) under its parent. An unavailable parent gets a placeholder. A cycle fails the request. Folio displays up to 120 rows, with top-level replies at depth zero and the last visible level at eight.

Try the fixture in [`generix/tests/folio-lobsters.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/tests/folio-lobsters.lisp). Two submissions share a title, but only one has the feed entry's link. In [`generix/apps/smallweb/hn/matches.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/matches.lisp), the match ignores scheme and hostname case and removes the default port. The network and native ID still identify each submission. Saving a reply on one network leaves the other untouched.

#### Whose post 42 is this?

Try the two servers in [`generix/tests/folio-lemmy.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/tests/folio-lemmy.lisp). Each has a post 42 and a reply 11. The provider in [`generix/apps/smallweb/hn/lemmy.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/lemmy.lisp) keeps the server name with each local ID. A [`lemmy-story`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/protocol.lisp#L339) and its [`lemmy-comment`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/protocol.lisp#L342) also carry their original federated addresses. Folio checks those addresses when loading a thread. A second server can rank and number the same article differently. The local list in [`generix/apps/smallweb/hn/communities.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/communities.lisp) preserves the server you chose.

#### Who shared the post?

In [`generix/tests/folio-mastodon.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/tests/folio-mastodon.lisp), two people share the same post. The reader in [`generix/apps/smallweb/hn/mastodon.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/mastodon.lisp) uses the outer boost number to find the next page. The original post number and browsing server identify the [`mastodon-story`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/protocol.lisp#L333). Each [`mastodon-comment`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/protocol.lisp#L336) keeps its own warning. The controls in [`generix/apps/smallweb/hn/timelines.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/hn/timelines.lisp) reset reveals when restoring a view.

#### Can a picture change a link?

For a [`gopher-item`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/protocol.lisp#L36), [`generix/apps/smallweb/pages.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/pages.lisp) separates the address fields first. Drawing a label over an earlier word cannot change the link. The display text uses UTF-8 with a CP437 fallback for older bulletin board art.

The parser in [`generix/apps/smallweb/gopher-art.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/gopher-art.lisp) can move a cursor, set colors and erase cells within an 80-column grid. It ignores clipboard requests, terminal queries and link commands. The widget in [`generix/apps/smallweb/gopher-view.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/gopher-view.lisp) draws that grid. The **Escapes** view shows up to 8,192 characters per block. The shelf in [`generix/apps/smallweb/library.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/library.lisp) keeps the original display text alongside the rendered words. The offline checks in [`generix/tests/folio-gopher-art.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/tests/folio-gopher-art.lisp) reload a saved menu and verify both the colors and the destination.

#### Where do the credentials go?

The feed parser in [`generix/apps/smallweb/feeds.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/feeds.lisp) records an image address and description. The reader in [`generix/apps/smallweb/previews.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/previews.lisp) makes each approved request through the public transport. Every redirect must remain on the same origin. The preview sends no cookies, account credentials or referring page.

The masked input in [`generix/lisp/ui-secret.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/ui-secret.lisp) accepts a per-field capacity of up to 4,096 characters. [`generix/apps/smallweb/accounts.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/accounts.lisp) passes credentials through standard input to a separate HTTPS request with redirects disabled. [`generix/apps/smallweb/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/protocol.lisp) keeps request details out of printed representations. The checks in [`generix/tests/folio-reading.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/tests/folio-reading.lisp) cover switching users on one server and disconnecting before a reply arrives.

For Gemini, [`generix/apps/smallweb/transport.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/smallweb/transport.lisp) passes the chosen file path to [`generix/c/folio_tls.c`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/c/folio_tls.c) for one connection. The helper checks the server key during the handshake before it sends the client certificate. The local server in [`generix/tests/test-folio-transports.py`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/tests/test-folio-transports.py) changes keys to check this behavior.

### See also

[Nyxt Browser Desk](#chapter-nyxt) · [LLM Studio](#chapter-llm-studio)

[Back to contents](#contents)

---

<a id="chapter-irc"></a>

## 09 · Return to your IRC channels

> **Needs review.** Last checked against 2026-12-20 generix@01184e6. This preview uses different or uncommitted sources.

Open [IRC](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/irc/irc.lisp#L549) from Applications or run [`open-irc`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/apps.lisp#L19). Opening the window and choosing a saved profile leave the network idle. **Connect** starts a real connection.

<a id="chapter-irc-login"></a>

### Save a login

Enter the server, port, nickname and username. Keep **Verified TLS** on for passwords. For **SASL PLAIN**, enter your account name as the username. For NickServ, leave SASL off. Click **Password** and paste with `Ctrl+V` or `Shift+Insert`. Check for bullets. `Ctrl+U` clears the field. Your clipboard still contains what you copied.

Choose **Save profile** to keep the connection settings and channels. **Remember password** also turns on profile saving. Use it only if you trust everyone who can read your account and its backups. The password file is unencrypted. Click **Connect**.

When you return, choose the profile. Leave **Password** empty with **Remember password** checked to use the saved login. Changing the server, port, nickname, username or authentication method requires a separate login. To skip the saved password once, uncheck the option. **Forget password** deletes it immediately and keeps your profile.

<a id="chapter-irc-rooms"></a>

### Choose the rooms to reopen

List channels separated by commas in **Channels**. After connecting, try `/join #help` on a network that has a public help room. Wait until you see your own join. Choose **Disconnect**, then **Reconnect**. Look for `#help` in **Channels**. You can remove it here before connecting again. Leaving with `/part #help` or being kicked also removes it once the server confirms the change.

<a id="chapter-irc-draft"></a>

### Check a draft

Select text by dragging or holding Shift with an arrow key. Use `Ctrl+A` to select the whole draft, `Ctrl+C` to copy, `Ctrl+X` to cut and `Ctrl+V` to paste. Pasted lines become one draft with spaces between them. The field grows to six lines, then scrolls.

The counter warns when 40 bytes remain. If you see **OVER LIMIT**, cut a sentence and send the shorter message with `Enter`. Paste the sentence into the next draft. A failed send leaves the original text in place.

### Under the hood

<a id="chapter-irc-bytes"></a>

#### Count a line without connecting

How many bytes does an accented character add? In the Listener, evaluate this form. It formats a message locally.

```lisp
(let ((line (generix.irc:format-irc-line "PRIVMSG" :params '("#room") :trailing "café"))) (list (length line) (length (sb-ext:string-to-octets line :external-format :utf-8))))
```

Expect `(19 20)`. Replace `é` with `e` and both counts become 19. [`format-irc-line`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/irc/protocol.lisp#L94) checks a 510-byte body. The worker adds the two bytes for CRLF. The composer also reserves space for the sender mask the server adds when forwarding. Before seeing your mask it estimates the username and host. Try `/me` to see the nine extra bytes reserved for an action.

### System design

The connection form keeps settings in `generix/irc.tsv` under the XDG configuration directory. Only an opted-in login gets a record in the separate owner-only `irc.credentials` file. IRC checks ownership and mode `0600` before reading. The connection worker handles authentication. A SASL failure ends registration. NickServ identification happens after the welcome and before the desktop requests channels.

The worker parses replies with [`parse-irc-line`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/irc/protocol.lisp#L58). On the desktop, [`poll-irc`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/irc/irc.lisp#L451) drains each connection independently. A join request can fail, so the desktop waits for your membership event before recording a new room. A disconnect clears live rosters while preserving the list for the next login. Unsaved profiles keep this list only until you close the window.

[Back to contents](#contents)

---

<a id="chapter-signal"></a>

## 10 · Which interface heard the announce?

> **Needs review.** Last checked against no recorded version. This preview uses different or uncommitted sources.

You sent a message from a phone near your laptop. Both radios say **Online**. The message arrived. Was the radio involved? If the phone also had Wi-Fi, the local network could have carried it.

Run [`open-signal`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/signal/signal.lisp#L372) on the computer attached to the receiving radio. [Generix Signal](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/signal/signal.lisp#L368) reads its local shared Reticulum instance. The time beside **Local** belongs to the last snapshot. Use **Refresh** or **F5** to take another.

<a id="chapter-signal-compare"></a>

### Compare two readings

1. Select the RNode in **Station**. Check its name and the reported radio parameters. A matching bitrate alone leaves the frequency unknown.
2. Press **Refresh**, then **Mark baseline**. This records the displayed counters in the window. The radio keeps counting.
3. Have the other station send a fresh announce. Press **Refresh** and compare **RX gain** on the radio and LAN rows. Each row counts all bytes received there since the mark.
4. In **Find**, enter part of the destination hash. Select the matching service and check the full hash. **Show interface** links its cached route to the station row. **Watch** keeps one destination visible across filters and refreshes. **Clear** removes the watch.

A LAN path and zero new radio bytes leave radio reception unconfirmed. If radio bytes increased, check when the path changed. Other traffic can move the same counter. Even a fresh one-hop radio path only tells you what this station learned. Check a reply and its delivery proof in your messaging client to test the return direction.

A dash in **RX gain** means the comparison broke, for example after an interface disappeared or a counter dropped. Mark again. The plot uses bytes between successive readings, so a long pause can produce a taller peak even at a steady rate.

<a id="chapter-signal-recover"></a>

### Recover a missing station

**Unavailable** means there is no successful sample for this source. **Stale** keeps the previous readings visible after a failed refresh. Check that Sideband or `rnsd` is sharing an instance on this host. Signal uses `~/venvs/reticulum/bin/python` when available, then `python3`. Set `GENERIX_SIGNAL_PYTHON` to the full interpreter path to override both. Set `GENERIX_SIGNAL_CONFIG` for a nonstandard Reticulum configuration directory. Pass those variables to the desktop before launch.

For an offline comparison, choose **Simulate**, then **LAN only**. Mark a baseline and click **Sample**. Expect a gain of 187 bytes on the local network and zero on the radio. **Use local** discards the simulation and asks the local instance for a fresh reading. Changing sources or closing the window clears the comparison and watch.

### Under the hood

<a id="chapter-signal-fixture"></a>

#### Predict the counter that moves

In the LAN example, what would happen if Signal used the total across both interfaces? The apparent radio gain could be 187 bytes. Run the same offline invariant as the package worker in a Listener.

```lisp
(generix.signal:signal-package-self-check)
```

The result includes `:ok t`. [`signal-package-self-check`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/signal/model.lisp#L96) compares two invented snapshots, then checks which interface owns the new route. In [`generix/apps/signal/model.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/signal/model.lisp), `traffic-series` walks backwards until a counter falls or an interface disappears. Try reversing the samples in a scratch evaluation. The result is an empty series because the newer receive count would be lower.

### System design

<a id="chapter-signal-ownership"></a>

#### Who can change the radio?

Reticulum owns the interfaces and path table. Signal only requests readings. [`generix/apps/signal/telemetry.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/signal/telemetry.lisp) runs a bounded helper on a worker. The helper in [`generix/apps/signal/snapshot.py`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/signal/snapshot.py) uses a temporary client configuration without radio interfaces. It requires a shared instance and returns selected fields from the status and path queries. It never runs a path request, edits the station configuration or sends a test message.

The two queries can straddle a route change. If the path names an unknown interface, refresh before interpreting the result. In [`generix/apps/signal/signal.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/signal/signal.lisp) the desktop thread consumes a complete reply. Changing sources replaces the reply channel, so a late sample cannot turn simulated traffic into a local reading.

### See also

[Activity Monitor](#chapter-activity-monitor) · [Hardware Rack](#chapter-hardware-rack)

[Back to contents](#contents)

---

<a id="chapter-akiba"></a>

## 11 · Browse Amazon Japan in English with USD totals

> **Needs review.** Last checked against no recorded version. This preview uses different or uncommitted sources.

Run [`open-akiba`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/akiba/akiba.lisp#L1491) (or toggle with [`toggle-akiba`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/akiba/akiba.lisp#L1495)) to launch [Akiba - Amazon Japan Browser](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/akiba/akiba.lisp#L1475), a native Generix Master-Detail browser for Amazon Japan (`amazon.co.jp`) with English query expansion, live mid-market JPY-to-USD conversion, inline image gallery with Vision OCR, and a multi-item Japan Rabbit basket estimator.

Place your Canopy REST API key in `~/.config/generix/canopy-api-key` (`chmod 600`), or set `AKIBA_CANOPY_API_KEY` in the session environment. Akiba never prints or stores API keys inside its caches.

<a id="chapter-akiba-browse"></a>

### Search, inspect, and cache credits

1. Press `/` to focus the search input, type an English or Japanese query, and press **Enter** (or click **Search**).
2. Akiba expands English terms into Japanese search queries using a local glossary and an OpenAI-compatible chat endpoint (`*akiba-avalon-url*`), then queries Canopy (`domain=JP`). Click any of the **JP** variant chips or condition modifiers (**Box+Manual**, **Used**, **Tested**, **Junk**) to refine without re-typing.
3. Move through results with `j`/`k`. Product details are **not** prefetched while arrowing; press **Enter** on a row to lazily load full highlights, technical specifications, and gallery images (1 Canopy credit, cached on disk for 7 days).
4. Press `r` to bypass the local cache (24 hours for searches, 7 days for products). The bottom readout strip tracks your monthly Canopy call counter and whether the last response came from `CACHE` or `LIVE`.
5. Press `[` / `]` to step through product images and `v` to run Vision OCR on Japanese infographic specs.
6. Press `c` to copy the clean `https://www.amazon.co.jp/dp/<ASIN>` URL or `o` to open it in your browser. **Hide Ads** filters out `sponsored: true` placements by default.

If the configured local LLM endpoint is unreachable, Akiba degrades gracefully: it applies its built-in hobby/retro glossary for the search query and renders raw Japanese titles with live USD prices immediately. Press `t` later to retry translation.

<a id="chapter-akiba-basket"></a>

### Watchlist and Japan Rabbit Basket

Use the top segmented bar (or keys `1`, `2`, `3`) to switch between **Browse**, **Watchlist**, and **Basket**:

- Press `w` to bookmark the selected item into your local Watchlist (recording passive JPY/USD price snapshots on every visit) and use **Save Current Search** to keep bilingual query presets.
- Press `b` to add or remove items in the **Japan Rabbit Basket**. Switching to **Basket** displays the sliding-tier progress bar (9.9% under $80 down to 2.4% at $336+, $5 minimum, $1 per item, 3.6% processing, plus editable shipping and duty estimates), shows estimated bundle savings versus ordering items individually, and lets you **Batch-Copy DP URLs** or press `J` to open Japan Rabbit.

### Under the hood

<a id="chapter-akiba-fixture"></a>

#### Run the offline package self-check

Akiba separates transport behind the `akiba-backend` CLOS protocol, with a deterministic `mock-akiba-backend` for zero-network verification. Evaluate the Tier 2 self-check in a Listener:

```lisp
(generix.akiba:akiba-package-self-check)
```

The plist returns `:ok t` after exercising mock search, 24h/7d cache hits, lazy product loading, [`japan-rabbit-estimate`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/akiba/protocol.lisp#L499), Watchlist/Basket mutators, and headless UI construction.

<a id="chapter-akiba-mcp"></a>

#### Check MCP tool registration

When Super-Workbench is loaded, Akiba registers four MCP tools. [`akiba_search`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/akiba/akiba.lisp#L1418) and [`akiba_product`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/akiba/akiba.lisp#L1428) use the same cache as the desktop window. A cache miss can spend a Canopy credit. For a local check, pass the `list` action to [`akiba_watchlist`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/akiba/akiba.lisp#L1437) or [`akiba_basket`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/akiba/akiba.lisp#L1445) and compare the ASINs with the corresponding tab. The `add` and `remove` actions change that stored list.

### System design

<a id="chapter-akiba-architecture"></a>

#### Process boundaries and allocation budget

- **Network and LLM isolation:** [`generix/apps/akiba/backends.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/akiba/backends.lisp) runs HTTPS/HTTP requests via bounded `curl` argument vectors (`generix.async:run-bounded-command`, zero shell interpolation) on worker threads and posts completed replies through a lock-free channel drained by `poll-akiba`.
- **Persistence:** [`generix/apps/akiba/state.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/akiba/state.lisp) writes `cache.sexp` and `library.sexp` atomically under `$XDG_STATE_HOME/generix/akiba/` and reads them with `*read-eval*` bound to `nil`.
- **Rendering and idle cost:** [`generix/apps/akiba/akiba.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/akiba/akiba.lisp) switches Browse, Watchlist, and Basket through `ui-deck` and pre-formats readout strings on state updates so steady-state idle frames allocate 0 B.

### See also

[LLM Studio](#chapter-llm-studio) · [Folio networks](#chapter-hacker-news)

[Back to contents](#contents)

---

<a id="chapter-nyxt"></a>

## 12 · Bring a browser page into Workbench

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

After following an article from [Folio networks](#chapter-hacker-news), you have two similar tabs open. You want to keep a passage from the article alongside your code. First find the browser buffer you already have. Opening its URL again can lose your place or repeat a request.

<a id="chapter-nyxt-connect"></a>

### Check the connection

Opening [Nyxt Browser Desk](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/nyxt-bridge/nyxt-bridge.lisp#L1097) can reveal recent history, bookmarks, open pages and text from the active page. Choosing a harmless page in Nyxt limits the active excerpt. Other titles and URLs can still appear. On a shared screen use the [offline example](#chapter-nyxt-reply) or wait until you have privacy.

Open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/palette.lisp#L2730) and enter `>open-nyxt-bridge`. The Desk asks a separate Nyxt process for a snapshot.

**WORKING** means a request is in flight. Wait for **CONNECTED** and read the counts at the bottom. **Refresh** asks again. Old rows can remain visible when the browser goes **OFFLINE**. An oversized reply can even leave **CONNECTED** showing above an old list. Check the message as well as the lamp.

If the connection is missing, first check that Nyxt is running with the Generix bridge loaded under the same account. A stock browser window alone won't answer this request. If you only want to study the protocol, use the local exercise below.

<a id="chapter-nyxt-install"></a>

#### Before installing

While offline, **[G] Install** can have keyboard focus when the window opens. The `g` key outside the filter can run the installer immediately. **Copy config** replaces the clipboard with generated source for review. The preset changes browser behavior, including key bindings and appearance, and enables a local endpoint that evaluates Lisp in Nyxt. Treat access to it as control of the browser.

If you choose to install, first preserve both `nyxt/config.lisp` and `nyxt/generix.lisp` under your XDG config directory, usually `~/.config`. Record which files were absent. The command [`nyxt-generate-generix-config`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/nyxt-bridge/nyxt-bridge.lisp#L817) returns preset text without writing files. **[G] Install** replaces `generix.lisp` and appends a loader to `config.lisp` if the exact loader text isn't present. Inspect both files even after an installation error. The first write can succeed before the second fails.

Restart Nyxt after saving work, then click **Refresh**. **Sync theme** runs [`nyxt-sync-theme`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/nyxt-bridge/nyxt-bridge.lisp#L853) to push the active desktop theme into Nyxt. Leave that button alone if you want to preserve the browser’s current colors. To roll back, quit Nyxt and restore the previous versions. For newly created files remove only what the installer added, preserving later edits. Restart to load your old configuration.

<a id="chapter-nyxt-splice"></a>

### Reuse the right page

1. On **Buffers**, enter part of a title in **Filter or URL**. Stop typing and look at the list. Filtering searches titles and URLs locally across all three tabs. **Return can open a page.** A plain word leaves the selected row as the destination.
2. Select the matching buffer and check the preview. **Focus** uses [`nyxt-focus-buffer`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/nyxt-bridge/nyxt-bridge.lisp#L837) to switch Nyxt to this [`nyxt-buffer`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/nyxt-bridge/nyxt-bridge.lisp#L285) by ID. Return to the Desk and refresh. The ordinary snapshot requests an excerpt for the current buffer only. Blank excerpts in other rows are normal.
3. Reselect the buffer if necessary and click **Splice to Workbench**. Look for **Note added to Workbench**. For a live buffer the command is [`nyxt-splice-buffer-to-workbench`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/nyxt-bridge/nyxt-bridge.lisp#L866). The new editor buffer named `Nyxt` followed by the ID contains a quoted list with title, URL and excerpt. Save it separately if you want it later. The excerpt comes from the beginning of the page's body text, up to 480 characters. Highlighting a sentence in the browser doesn't select the passage for this button.
4. Compare **Bookmarks** and **History**. Clear the field before selecting an entry to open. If the field starts with lowercase `http://` or `https://`, that address wins over the highlighted row. **Open URL** uses [`nyxt-open-url`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/nyxt-bridge/nyxt-bridge.lisp#L844) to request a new focused buffer. A [`nyxt-bookmark`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/nyxt-bridge/nyxt-bridge.lisp#L286) and a [`nyxt-history-entry`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/nyxt-bridge/nyxt-bridge.lisp#L287) both supply a URL through their common [`nyxt-resource`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/nyxt-bridge/nyxt-bridge.lisp#L284) type. The bridge accepts up to 4096 characters and rejects spaces and control characters at or below character code 32.

When taking text onward to [LLM Studio](#chapter-llm-studio), remove access tokens, identifying URL parameters and unrelated page text. A quoted list keeps a passage inert in the editor. A model can still interpret instructions inside the passage.

<a id="chapter-nyxt-excerpt"></a>

### Which passage did I send?

Imagine a page whose first words are `PUBLIC HEADER`. Farther down, past the first 480 characters, you highlight `SELECTED PASSAGE`. Leave that buffer active. Both of these routes write to a Workbench editor. Which words will be there?

- **Splice to Workbench** in the Desk brings the beginning of the page, including `PUBLIC HEADER`.
- In the supplied Nyxt preset, **Space**, then `g`, then `w` in Normal mode prefers the selection after trimming. You get `SELECTED PASSAGE`. With an empty selection you get the beginning of the page again.

Even in the second case, inspect the whole note. Both routes keep the page title and URL. If you use [a Workbench buffer as an attachment](#chapter-llm-studio-wire), those fields go along with the passage. For a private excerpt, make a fresh scratch buffer containing only what you intend to share and check it before attaching.

### Under the hood

<a id="chapter-nyxt-focus"></a>

#### Which window got the page?

The bridge makes two choices. Inside Nyxt it can ask for a specific buffer by ID. On the desktop [`focus-nyxt-window`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/nyxt-bridge/nyxt-bridge.lisp#L347) looks for the first surface matching its Nyxt test. It follows that window to its Activity and checks the surface ID again. With several browser windows, a successful buffer switch can still leave you looking at the wrong window. Refresh the buffer list and compare the URL before copying anything.

<a id="chapter-nyxt-reply"></a>

#### Rehearse a browser reply

Try this one line with [`Super+l`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L1533) and **Eval**. It uses the bridge's internal decoder with a made-up buffer. No browser or socket is involved.

```lisp
(let* ((row '("7" "A proof" "https://example.invalid/" "web" "First lemma")) (data (list "snapshot" "7" (list row) nil nil))) (generix.nyxt-bridge::decode-reply :snapshot (write-to-string data :pretty nil)))
```

The second element names the active buffer. The last three elements hold buffers, bookmarks and history. Replace `(list row)` with `(list row row)` to trigger **Invalid Nyxt result**. Two buffers with ID 7 would make **Focus** ambiguous. The decoder requires five strings per row and unique keys inside each group.

Trace `intern-row` in [`generix/apps/nyxt-bridge/nyxt-bridge.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/nyxt-bridge/nyxt-bridge.lisp). The identity includes endpoint, kind and key. A second snapshot with the same buffer ID and a different title updates the existing Lisp object. A reference kept by an inspector can therefore change. The Workbench splice contains printed strings from one moment.

### System design

<a id="chapter-nyxt-policy"></a>

#### Where should the rule change?

Suppose the two buttons should always honor the selection. Who needs the change? The desktop constructs `browser-source` in [`generix/apps/nyxt-bridge/nyxt-bridge.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/nyxt-bridge/nyxt-bridge.lisp). That code runs inside Nyxt, reads the body and sends a `splice` reply. The keystroke runs `generix-splice-to-workbench` in the installed preset. Its `generix-buffer-excerpt` checks the selection first and sends a `splice-workbench` event.

Look at the two inputs to `workbench-note`. Each has room for exactly one excerpt. By then, the passage the first route discarded is gone. Fixing the common note formatter is too late. One possible change would give both routes the same browser-side extraction function. That would also require deciding what the Desk should do with an older installed preset.

The offline test in `tests/network-apps.lisp` passes invented replies through the real decoders and note formatter with the window opener replaced. The difference between the two results survives. That establishes what Workbench would receive given those replies. It leaves browser focus, selection and the installed preset to check in Nyxt.

<a id="chapter-nyxt-bridge"></a>

#### One connection in each direction

[`refresh-nyxt`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/nyxt-bridge/nyxt-bridge.lisp#L604) schedules a request. The browser side in [`generix/apps/nyxt-bridge/nyxt-preset.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/nyxt-bridge/nyxt-preset.lisp) evaluates a form, dispatching work to the renderer thread. The default address is the dedicated `generix/nyxt-bridge.sock` under the user's runtime directory. Keep it private. The reverse event listener in Generix accepts a limited vocabulary including snapshots and clipboard changes. Those are data messages with application effects.

[`poll-nyxt`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/nyxt-bridge/nyxt-bridge.lisp#L609) publishes completed work on the desktop thread. If the response exceeds 512 KiB, the previous view survives. A timeout tells you when the desktop stopped waiting. A browser may still have opened the page. Check Nyxt before repeating **Open URL**. A useful repair would label old rows with the last successful snapshot time and show the pending destination separately. That decision belongs in the Desk, where both facts meet.

### See also

[Folio networks](#chapter-hacker-news) · [LLM Studio](#chapter-llm-studio)

[Back to contents](#contents)

---

<a id="chapter-firefox"></a>

## 13 · Keep Firefox tabs visible in a Vim modeline

> **Needs review.** Last checked against no recorded version. This preview uses different or uncommitted sources.

You hid Firefox's horizontal tab strip with `userChrome.css` to reclaim vertical space, and now you cannot tell which tabs are open, playing audio, muted, pinned, or loading without opening Meta-Run first. Generix attaches a single-line compositor tab strip flush to the bottom of every Firefox window so tabs stay legible without duplicating browser chrome.

<a id="chapter-firefox-modeline"></a>

### Switch and configure the tab modeline

Install the zero-eval native messaging bridge and minimal single-bar stylesheet once from the Generix checkout:

```sh
apps/firefox-bridge/install.sh --userchrome
```

Load the extension from `apps/firefox-bridge/extension/manifest.json` (temporarily via `about:debugging`, or permanently after signing with `--sign`). Restart Firefox so `userChrome.css` hides `#TabsToolbar` while the native host pushes live tab snapshots to Generix.

By default, [`firefox-tab-bar-mode`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/firefox-bridge/firefox-modeline.lisp#L16) is `:modeline` (20 px tall at the bottom of each Firefox window). You can switch modes live without restarting Firefox:

1. From inside Firefox, press `SPC b t` (or click **Cycle Tab Modeline** in the bridge popup) to cycle `:modeline` (20 px) -> `:full` (26 px with wider titles and a `MOD` button) -> `:hidden` (0 px).
2. From Generix, run [`firefox-cycle-tab-bar-mode`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/firefox-bridge/firefox-modeline.lisp#L43) in [`Super+Space`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/palette.lisp#L2730), click **Tab Bar:** inside [Firefox Browser Desk](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/firefox-bridge/firefox-bridge.lisp#L1392) ([`open-firefox-bridge`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/firefox-bridge/firefox-bridge.lisp#L1396)), or change [`firefox-tab-bar-mode`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/firefox-bridge/firefox-modeline.lisp#L16) in Settings Studio.
3. Prefer Firefox's own `#TabsToolbar` styled as a 20 px modeline instead of the compositor strip? Set [`firefox-tab-bar-mode`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/firefox-bridge/firefox-modeline.lisp#L16) to `:hidden` and run `apps/firefox-bridge/install.sh --userchrome --modeline-tabs`.

Each tab segment shows its 1-based number (`1:`, `2:`, ...), title, and vector status cues for pinned, audible, muted, and loading tabs. Use `g1` through `g9` inside Firefox (or [`firefox-focus-tab-index`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/firefox-bridge/firefox-bridge.lisp#L1021)) to jump directly to a numbered tab, `J`/`K` to step tabs, or the mouse directly on the strip:

- **Left-click a tab:** runs [`firefox-focus-tab`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/firefox-bridge/firefox-bridge.lisp#L931) for that [`firefox-tab`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/firefox-bridge/firefox-bridge.lisp#L307).
- **Middle-click a tab** (or left-click `x` on the active tab): runs [`firefox-close-tab`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/firefox-bridge/firefox-bridge.lisp#L938).
- **Right-click a tab:** toggles pin; Super with the right mouse button inspects the live [`firefox-tab`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/firefox-bridge/firefox-bridge.lisp#L307) object in Object Inspector.
- **Scroll wheel** over the strip: steps previous or next tab.
- **Left-click `FF n/N` or `+`:** opens Meta-Run in `%` Web mode for tab switching or opening a new tab.

When Firefox enters fullscreen (such as video playback), the compositor drops the bottom inset to zero and hides the strip automatically until fullscreen ends.

### Under the hood

<a id="chapter-firefox-inspect"></a>

#### Check strip height and steady-state sync

Open [`Super+l`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L1533) and check the live tab-bar mode, pixel height, and cached tabs without touching Firefox sockets:

```lisp
(list (generix.firefox-bridge:firefox-tab-bar-mode)
      (generix.firefox-bridge:firefox-modeline-height)
      (length (generix.firefox-bridge:firefox-tabs)))
```

[`firefox-modeline-sync`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/firefox-bridge/firefox-modeline.lisp#L618) runs during workspace sync via [`register-foreign-strip-provider`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session-chrome.lisp#L1972). When no snapshot, focus, window size, setting, theme generation, or hover box changed, it returns `NIL` with zero heap allocation. Each Firefox window matches its own `windowId` against the surface title so two side-by-side Firefox windows each render only their own tabs.

To test the renderer offline across themes without a browser process, inspect [`generix/apps/firefox-bridge/firefox-modeline.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/firefox-bridge/firefox-modeline.lisp) (`firefox-modeline-render`) and `tests/test-firefox-bridge.lisp`.

### System design

<a id="chapter-firefox-ownership"></a>

#### Why the compositor owns the modeline

A WebExtension content script cannot inject UI onto privileged pages (`about:config`, `about:addons`, or extension stores) and risks covering fixed-bottom page toolbars. Putting the strip in Generix's compositor solves both:

- [`surface-entry-extra-bottom-inset`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/tier1.lisp#L56) in `lisp/tier1.lisp` reduces the height sent to Firefox in Wayland `configure` events (for both client-side and server-side decorated Firefox windows), so web content is never overlapped.
- The strip uploads as a per-surface `:firefox-modeline` GPU sub-quad positioned flush inside the active theme's frame border (`2 px` under Chroma Lithograph, `5 px` under Motif, `0 px` on CSD windows). Because `wlr_scene_node_at` hits the compositor quad rather than Firefox's Wayland surface, clicks and scroll events on the modeline never leak into the web page.
- All data crossing from Firefox (`extension/background.js` -> [`generix/apps/firefox-bridge/host/generix-firefox-host.py`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/firefox-bridge/host/generix-firefox-host.py) -> [`generix/apps/firefox-bridge/firefox-bridge.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/firefox-bridge/firefox-bridge.lisp)) is validated as pure data with `*read-eval*` disabled; neither side evaluates arbitrary Lisp or JavaScript from the peer.

### See also

[Nyxt Browser Desk](#chapter-nyxt) · [Themes and motion](DESKTOP.md#chapter-themes) · [Settings and saves](DESKTOP.md#chapter-settings)

[Back to contents](#contents)

---

<a id="chapter-relay"></a>

## 14 · Connect an Android phone with Generix Relay

> **Needs review.** Last checked against 2026-12-21 generix@8bab311. This preview uses different or uncommitted sources.

<a id="chapter-relay-pair"></a>

### Pair a phone

Open **Applications -> Generix Relay** or run [`open-relay`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/relay/relay.lisp#L413) in Meta-Run. Choose **Try demo** to inspect the inbox, notification actions, permissions and confirmation flow without opening any network sockets.

To connect a phone on a trusted network, open KDE Connect on Android, enter the phone's private Wi-Fi or Tailscale IPv4 address (for example `192.168.1.20` or `100.64.0.5`) and choose **Connect**. Select **Generix Relay** on the phone, request pairing and compare the eight-character code on both screens before clicking **Codes match**.

Closing the Relay window while connected keeps the link parked in the **Relay** bar widget (showing battery percentage and inbox count). Click the bar widget or run [`open-relay`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/relay/relay.lisp#L413) to reopen the live desk. Clicking **Disconnect** or locking the desktop with [`lock-session`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L587) stops the worker immediately and clears private inbox items and grants.

<a id="chapter-relay-notifications"></a>

### Manage notifications

All optional permissions start off and reset on disconnect. Open the **Permissions** tab to enable only what you want for the current session:

- **Notifications** accepts phone notifications, asks KDE Connect to sync currently active alerts, and surfaces any quick reply, action button (`kdeconnect.notification.action`), mute or phone-dismissal controls the phone provides. Use **Sync alerts** to request active phone alerts again.
- **Rich desktop toasts** replaces the default generic `"New phone item"` toast with the phone app name, title and a short body preview. Clicking a toast still opens Relay directly on that item.
- **Forward desktop alerts** sends new Generix and SIDE2 desktop notifications to the phone (`kdeconnect.notification`; requires Android's Receive Notifications plugin). Relay skips its own toasts and **Passwords** notices so alerts cannot loop or leak vault activity.

Use **Send to phone** or [`send-to-phone`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/relay/relay.lisp#L423) to review a text note, trimmed web link, file or screenshot before transmitting.

### Under the hood

<a id="chapter-relay-check"></a>

#### Run the package self-check

In the [Workbench REPL](WORKBENCH.md#chapter-repl), confirm the pure policy rules, demo inbox and forwarding filters without touching sockets or disk state:

```lisp
(generix.relay:relay-package-self-check)
```

Expect a plist containing `:OK T` and the current SemVer string from [`relay-package-version`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/relay/relay.lisp#L387). The check verifies private-IPv4 filtering, loop/vault exclusion for desktop forwarding, and clean teardown on reset.

### System design

<a id="chapter-relay-worker"></a>

#### Process and TLS boundaries

The compositor owns the window, opaque presentation handles and bar widget text, while an isolated SBCL subprocess running [`generix/apps/relay/worker.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/relay/worker.lisp) owns all UDP `1716` discovery, TCP `1716-1764` control sockets, TLS 1.2+ handshakes via [`generix/c/relay_tls.c`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/c/relay_tls.c), and in-memory file staging. Both control and payload sockets check the peer certificate CN and SHA-256 pin persisted under `~/.local/state/generix/relay/`.

When the window closes while a real backend is live, Relay keeps the active instance attached to the session poller and privacy lock hook so notifications and forwarding continue at 0 B steady-state idle allocation while still guaranteeing full worker termination and state purge on screen lock. Inspect [`generix/tests/test-relay.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/tests/test-relay.lisp) and `tests/test-relay-wire.py` for the headless idle, rich-toast, forwarding, action-button and lock-teardown exercises.

### See also

- [Packages and releases](SYSTEM.md#chapter-packages) for installing and rolling back Tier 2 live packages.
- [Keyboard and pointer](DESKTOP.md#chapter-input) for locking the desktop session.

[Back to contents](#contents)

---

<a id="chapter-llm-studio"></a>

## 15 · Ask twice without losing the first answer

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

You have a design question. A browser desk can keep old rows after the connection fails. Should you dim them or put an age beside each one? Ask for two designs, then explore each with a different follow-up. A fork gives you a shared starting point and two independent transcripts.

The window can probe a configured service and show saved conversations as soon as it opens. Proceed with the window exercise only on a setup where the configured destinations are appropriate. To work offline, [inspect an invented chat](#chapter-llm-studio-wire) in the Listener instead.

<a id="chapter-llm-studio-host"></a>

### Check the destination

Open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/palette.lisp#L2730) and enter `>open-llm-chat`. You may return to an existing [LLM Studio](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/llm-chat/llm-chat.lisp#L1799) window. Wait for any current response to finish. Preserve any unsent draft before starting.

- **Host** selects the [`llm-endpoint`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/llm-chat/protocol.lisp#L302) that will receive the conversation. Even cycling through choices can probe each endpoint. Check the configuration behind an unfamiliar name before using it. The word “local” in the input hint tells you nothing about where a request goes.
- **Model** cycles through choices for the current host. **Refresh** asks for a new model list and telemetry. Wait for the reply and check the model again.
- **Preset** can change the system prompt, temperature and output length limit. Changing it in an existing chat changes the instructions for the next request, with the earlier conversation still in context.

Click **New Chat**. Check **ATTACHMENTS** for **None** and read the composer. Both can retain unsent material from the last chat. Use **Clear** beside attachments to remove pending ones. Clear the text separately. Opening a saved chat can restore its model and preset while leaving the current host active. Recheck **Host** before sending anything from history.

<a id="chapter-llm-studio-branch"></a>

### Branch at a decision

1. In a clean chat with a suitable host, enter `A browser can show stale rows. Give two short designs, one using dimming and one using timestamps.` Click **Send**. Return also sends from the composer. Watch for **Streaming** followed by **Done**. The first line of your prompt supplies up to 44 characters of the sidebar title. Avoid secrets even in the first few words.
2. Click **Fork** beside **CONVERSATIONS**. Look for the branch indicator and **Branched conversation**. The sidebar button copies the whole conversation. The **Fork** on a particular turn copies the history through that message, including it.
3. In the branch send `How would the dimming design distinguish stale from disabled?` Wait for completion. Select the original in the sidebar. The dimming follow-up should be absent. Check the destination again and ask `How would the timestamp design handle a clock adjustment?`
4. Compare the first answer and the two continuations. Use the main **Inspect** on each [`llm-conversation`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/llm-chat/protocol.lisp#L308). Match **Branched From** on the fork to **ID** on the original. Then use **Inspect** on a reply. The [`llm-message`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/llm-chat/protocol.lisp#L305) carries its own role, model and endpoint. Check those fields when the host has changed since that turn. If you want to remove the exercise, identify each test chat before using **Del**. Deletion acts immediately on the active chat, and selection can advance to a different conversation. Deleting one branch leaves the other intact.

The store normally lives under `~/.local/share/generix/chats/`. Each chat has a file and the sidebar uses an index. **Clip Notes** creates a separate copy. **Present to Agent** hands off context. **Speak** can send text to a speech service. Deleting a local conversation cannot recall any of those copies or requests.

<a id="chapter-llm-studio-cancel"></a>

### Stop a long reply

Use **Stop** while a reply is streaming. Escape can first dismiss a confirmation. Look for **Stopped · turn unsaved**. The reply freezes where the desktop got to. The worker has been asked to stop. The host may have already received the entire prompt and attachments.

**Unsaved doesn't mean forgotten.** The prompt and the part of the answer you've received are still in this conversation in memory. You can even have an empty assistant turn. Stop leaves the previous file alone. A later Send in this conversation can include that partial history. Completion or an error on the new turn can then save the whole chat. To leave that context behind, use New Chat and check the composer and attachments again.

Before using **+ Buffer**, review the entire active Workbench buffer. It can include the URL and [the passage Nyxt actually sent](#chapter-nyxt-excerpt). The attachment takes the buffer name and text, including unsaved material. **+ Screenshot** can pick an existing screenshot. Check the exact file before sending. Even after **ATTACHMENTS** clears, previous messages can carry those attachments into a later request or a fork.

If a response includes code, choose **Workbench** on the [`llm-code-block`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/llm-chat/protocol.lisp#L311) you want to review. Check that block in the editor buffer before using any of it. **Eval...** asks **Trust and run**. Press Escape to cancel. Confirming evaluates Lisp **in the desktop process**. Despite the historical name, [`llm-eval-code-block-in-sandbox`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/llm-chat/state.lisp#L544) disables reader evaluation and then calls the Lisp evaluator in this image. The one-second timeout in [`generix/lisp/isolation.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/isolation.lisp) limits how long the attempt can run. Side effects can survive an error or timeout.

To carry a short description into [Diffusion Studio](#chapter-diffusion-studio), open one Studio window and save any prompt draft you care about. **Illustrate** takes up to 360 characters after trimming. Review the text before choosing **Replace prompt**. Verify the prompt in Studio. This changes a draft. Rendering still takes a separate submission. If there are zero or several Studio windows, the default handoff refuses to guess.

### Under the hood

<a id="chapter-llm-studio-wire"></a>

#### Preview the request in memory

Open [`Super+l`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L1533), paste this one line and click **Eval**. The only input is a made-up message with a tiny text attachment. No host is selected.

```lisp
(let* ((m (generix.llm-chat:make-llm-message :role :user :content "Explain." :attachments '((:buffer "example" "(+ 2 3)")))) (rows (generix.llm-chat::%format-openai-messages (list m) "Be brief."))) (list (length rows) (cdr (assoc "content" (aref rows 1) :test #'equal))))
```

Look for two rows and a string with the buffer label and code before **Explain.** The system prompt took row zero. [`llm-app-send-prompt`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/llm-chat/llm-chat.lisp#L1262) passes the conversation's messages plus the new user message to the backend. The empty assistant message visible during generation belongs to the display and is excluded from this request.

The three calls in [`llm-backend-protocol`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/llm-chat/protocol.lisp#L455) list models, probe telemetry and stream a chat. A successful model listing tests only the first of these. To diagnose a rejected conversation, compare the two formatters in [`generix/apps/llm-chat/backends.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/llm-chat/backends.lisp). Both include text attachments in the message body. An image attachment holds a path. When constructing a request, one formatter reads the file into a data URI and the Ollama formatter builds an array of encoded images. A missing file can drop out. A replacement file at the same path can send new pixels in an old conversation.

#### From bytes to a partial answer

Try a single simulated streaming event in the Listener.

```lisp
(getf (generix.llm-chat:parse-openai-sse-line "data: {\"choices\":[{\"delta\":{\"content\":\"Dim\"}}]}") :content)
```

Expect `"Dim"`. A later event could supply the rest of the sentence. [`parse-openai-sse-line`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/llm-chat/backends.lisp#L234) also recognizes `data: [DONE]`. The Ollama adapter takes newline-delimited JSON instead. The desktop receives chunks through a mailbox. When an OpenAI-compatible server omits token counts, the client can use a chunk count as its estimate. A transport chunk can contain many tokens. Treat such rates cautiously when comparing hosts.

### System design

<a id="chapter-llm-studio-identity"></a>

#### Who owns an unfinished turn?

Suppose a completion has already reached the desktop's queue while you are pressing Stop. The producer can check a cancellation flag before writing to the queue. Can that prevent the completion from being handled?

Look at [`llm-app-cancel-stream`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/llm-chat/llm-chat.lisp#L1214) and `%llm-drain-inbox` in [`generix/apps/llm-chat/llm-chat.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/llm-chat/llm-chat.lisp). The consumer checks `%llm-current-turn-p`. A matching sequence alone would admit the completion until the next Send. The desktop also requires a stream in progress, an active assistant message and the same conversation object that started the request. Stop clears that ownership immediately. The first accepted completion releases it before saving, so a second completion can't save twice.

Try predicting which files change in the Generix test `tests/test-llm-chat.lisp`. A mock holds back callbacks while the user switches conversations, forks or deletes. Switching leaves both saved chats alone. Forking explicitly saves the chosen prefix, including any selected partial turn, in the new branch. A late reply can't recreate a deleted chat. Contrast that with the draft and pending attachments, which belong to the app window across selections. A future preview of what the model will receive would have to count attachments in the outgoing history too. A check on **+ Screenshot** alone would miss images inherited through [`fork-conversation`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/llm-chat/state.lisp#L331).

For a smaller handoff, follow [`llm-illustrate-turn`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/llm-chat/state.lisp#L608) in [`generix/apps/llm-chat/state.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/llm-chat/state.lisp). A string of 400 letters becomes 360. A working destination must acknowledge the handoff. A successful result means the text reached the editor. It says nothing about whether the renderer is available or any image exists. If you're writing another receiver, return failure when there's nowhere to put the text.

### See also

[Folio networks](#chapter-hacker-news) · [Nyxt Browser Desk](#chapter-nyxt) · [Diffusion Studio](#chapter-diffusion-studio)

[Back to contents](#contents)

---

<a id="chapter-diffusion-studio"></a>

## 16 · Make a second print with one change

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

Will changing “dawn” to “midnight” turn a pale print dark, move its shadows or change the whole composition? Make two small prints with the same seed. The seed fixes a starting number for the generator. You can still get different images as the words, model or workflow change.

Opening [Diffusion Studio](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/diffusion-studio/diffusion-studio.lisp#L1270) can contact a saved or default endpoint, retrieve history and cache images. Use the window exercise on a renderer you have permission to use, with room for two small jobs. To study queue behavior with no renderer or files, [start with the mock queue](#chapter-diffusion-studio-queue).

<a id="chapter-diffusion-studio-render"></a>

### Make the first print

Open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/palette.lisp#L2730), enter `>open-diffusion-studio` and press Return. You can land in an existing window. Preserve any draft first. If a gallery item is selected, **Copy** can take that item's prompt in preference to the editor text. Check the actual text you've saved.

1. Verify the endpoint and **MODEL**. Let the refresh finish. Stop on **OFFLINE**. Switching endpoints asks the new service for information and its queue. Make that choice before editing the fields. A mode or endpoint switch can overwrite a freshly typed seed with the last one the application recorded. For ComfyUI, record the **Workflow** too.
2. Choose **txt2img** and **Qty** 1. Set a modest size supported by the model, for example 512 × 512. Note **Stp**, **CFG**, **Samp** and **Sched**. These are steps, guidance scale, sampler and scheduler. Keep them fixed for both runs. Clear **Negative Prompt** with **Clear Neg** or keep its existing text for both.
3. Set **Seed** to `42`. **Rand** sets it to −1, a request for variation. Replace the prompt with `A blue footbridge at dawn, two color woodcut on cream paper`. If transferring text from [LLM Studio](#chapter-llm-studio), read the full field. **Return inside Prompt can submit immediately.** Use the mouse to leave the field.
4. Check all the numbers once more. Click **Queue Render** once. Look for **Submitting** on an asynchronous backend and a queue or gallery update. **RENDERING · 0 QUEUED** can mean one job is already running with none waiting.
5. Give the renderer time. Click **Refresh** to ask for current results. Look for a new thumbnail under **GALLERY**. Select it and read the job ID, size and seed under the preview. Check that the prompt belongs to your job. A shared server can show other people's results.

If nothing changes, check the status and refresh before pressing Queue again. A lost response can leave a perfectly good job running. The session poller processes worker replies. It doesn't periodically request new server history.

<a id="chapter-diffusion-studio-repeat"></a>

### Make the comparison

Select the first result and click **Load**. Check for **Loaded settings** and compare the editor with the metadata. This restores the two prompts, dimensions, steps, guidance, sampler, scheduler, seed and denoise. Check the endpoint, model, workflow, mode, source and quantity yourself. **Reuse** or **Seed** alone copies only the selected seed.

Change `dawn` to `midnight`, verify 42 and submit once more. Compare both thumbnails, then use **Viewer** for detail. A useful observation separates what stayed fixed from what moved. Did the bridge keep the same number of spans? Did the background change more than the subject? Keep both files if the difference matters. A seed alone can't reconstruct an old environment.

For a different experiment, **From Selected** in **img2img** uses the selected render as source. Check the source filename before any submission. **From Screenshot** can capture the compositor output immediately, including unrelated windows.

To use a saved PNG, choose **img2img** and click **From File**. Select the file in the [Browser](DESKTOP.md#chapter-files-image) and choose **Send to Diffusion**. That invokes [`send-fs-image-to-diffusion`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/diffusion-studio/diffusion-studio.lisp#L1329). Check for **img2img** and the filename back in Studio. If Studio was already open on another Activity, expect to [follow its window there](DESKTOP.md#chapter-ownership-handoff). This sets the source without queuing a render. Keep the file in place and unchanged until the job has read it.

Before submitting, check the destination. An image can leave the machine when you queue. The Playground and A1111 adapters can embed image bytes. The ComfyUI workflow builder adjusts denoise on recognized sampler nodes but doesn't upload the chosen file for you. Check what the workflow actually reads.

<a id="chapter-diffusion-studio-keep"></a>

### Keep the result

Use **Inspect** on a gallery selection. The [`generated-image`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/diffusion-studio/protocol.lisp#L271) gives you the path and settings from its [`diffusion-job`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/diffusion-studio/protocol.lisp#L268). If you get a [`diffusion-endpoint`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/diffusion-studio/protocol.lisp#L265), check for a missing selection. Copy the image out of the cache to a durable location and open the copy before cleanup. The normal cache is `~/.cache/generix/diffusion-studio/`. **Notes** writes a Markdown clipping with settings and a link. Moving or removing the cached image can break that link. Clipping the same job again can replace the corresponding note. Keep your annotations separately.

**Changing endpoints clears the gallery and the staged source.** Imagine server A has job 12 and server B has a different job 12. While B loads, an old completion notification from A can no longer select B's job. After a successful refresh the first thumbnail can become selected automatically. Recheck the endpoint, job and prompt before **Delete** or **From Selected**. Choose the source file again if you still intend to upload it. Switching endpoints leaves jobs already sent to A alone.

The local cache has a different idea of identity. ComfyUI filenames use a job ID. Two services can reuse the number. Even an endpoint-prefixed name can recur on the same service. If the picture disagrees with the metadata, stop before sharing it or using it as input. Compare the server's copy. A cache hit alone doesn't establish where the pixels came from.

Submission tries to save parameters locally before the renderer answers. Treat even a rejected prompt as potentially present in `~/.local/share/generix/diffusion-studio.sexp`. The next window can restore some parameters while leaving out the seed. Record it yourself. **Delete** acts on the selected job's history and can send a deletion request to the server. It provides no guarantee about other copies.

### Under the hood

#### Trace the source

The Browser passes a path. The object commands [`send-screenshot-to-diffusion`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/diffusion-studio/diffusion-studio.lisp#L1321) and [`send-generix-image-to-diffusion`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/diffusion-studio/diffusion-studio.lisp#L1325) can instead take a screenshot or an image from Lisp. All three arrive at [`diff-app-set-source-image`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/diffusion-studio/diffusion-studio.lisp#L489). For an image it prefers an existing file at the image's path. With no such file it writes the pixels into a fresh PNG in the Studio cache. Two quick captures can share a timestamp and still have different names. For an annotated shot, save and choose the exact file you checked.

<a id="chapter-diffusion-studio-queue"></a>

#### Cancel two of three without rendering

Open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session.lisp#L1533) and submit this single line with **Eval**. Keep both flags set to `nil`. They suppress sample images and automatic rendering. The stock mock can otherwise write PNG files.

```lisp
(let* ((b (make-instance 'generix.diffusion-studio:mock-diffusion-backend :seed-demo-p nil :auto-complete-p nil)) (jobs (generix.diffusion-studio:diff-submit-job b '(:prompt "blue bridge" :seed 42) :batch-count 3))) (generix.diffusion-studio:diff-cancel-queued b) (mapcar (lambda (j) (list (generix.diffusion-studio:job-seed j) (generix.diffusion-studio:job-status j))) jobs))
```

Look at the `=>` line. Expect `((42 :RUNNING) (43 :CANCELLED) (44 :CANCELLED))`. The mock marks the first job running and increments the seed for each subsequent one. Cancel removes the waiting jobs from the queue. Your local list still refers to their job objects, so you can see the status change.

Try a second local experiment with the text that goes into a prompt.

```lisp
(generix.diffusion-studio:diffusion-append-snippet "a footbridge at midnight" "night")
```

The prompt stays unchanged. [`diffusion-append-snippet`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/diffusion-studio/protocol.lisp#L460) finds the letters of “night” inside “midnight” and suppresses the addition. A style button that appears to do nothing may have met this substring rule before the backend saw any text.

<a id="chapter-diffusion-studio-weight"></a>

#### Did the weight change?

A LoRA is an adapter a model can use to change how it renders a prompt. A [`lora-spec`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/diffusion-studio/protocol.lisp#L274) describes the name, weight and text to insert. Before paying for two jobs, try changing the weight in a string.

```lisp
(generix.diffusion-studio:diffusion-append-lora "bridge <lora:ink:0.4>" "ink" :weight 0.9)
```

The old `0.4` survives. In this build [`diffusion-append-lora`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/diffusion-studio/protocol.lisp#L472) checks for the name with a colon after it, ignoring case. On a match it keeps the existing text. [`diff-app-apply-lora`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/diffusion-studio/diffusion-studio.lisp#L461) can still report insertion in the footer. Edit the number in the field and verify the submitted prompt before comparing weights. Whether the chosen renderer even interprets the tag is a separate question.

### System design

<a id="chapter-diffusion-studio-cancel"></a>

#### Whose queue would you cancel?

Look up `diff-cancel-queued` and `diff-delete-job` in [`image-gen-backend-protocol`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/diffusion-studio/protocol.lisp#L491). One asks to change the queue. The other names a job. The two queue controls name the scope of the request. **Clear server queue** and **Interrupt server** both act without a job ID. Avoid them on shared infrastructure unless you intend the full effect. Read the methods for [`diff-cancel-queued`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/diffusion-studio/protocol.lisp#L499) in [`generix/apps/diffusion-studio/backends.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/diffusion-studio/backends.lisp).

- The Playground adapter requests cancellation of queued work.
- The ComfyUI adapter requests a queue clear.
- The A1111 adapter requests an interrupt. That can affect running work. It can also return success to the application after a request error.
- The mock labels the action **Clear queue** and keeps the running job in the experiment above.

Refresh and verify the queue after any intervention. The gallery selection doesn't narrow the cancel request. A future job-specific action would need to carry an ID all the way through the adapter.

#### Which record survives a restart?

In [`generix/apps/diffusion-studio/diffusion-studio.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/diffusion-studio/diffusion-studio.lisp), [`diff-app-queue-render`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/diffusion-studio/diffusion-studio.lisp#L651) saves a snapshot before calling [`diff-submit-job`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/diffusion-studio/protocol.lisp#L497). Completion updates history in memory. The next submission may persist that history. Closing the window unregisters the last poller without a final history write. The cache can therefore contain an image newer than the state file. A durable library needs to record completion alongside the saved pixels, with a separate recovery path for failed writes.

### See also

[LLM Studio](#chapter-llm-studio) · [Nyxt Browser Desk](#chapter-nyxt)

[Back to contents](#contents)

---

<a id="chapter-quota"></a>

## 17 · Why did my quota go up while I was offline?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

The middle ring on the Front Panel was almost empty. A minute later it’s two thirds full. Your machine has been offline the entire time. Did you get more requests?

**The desktop can redraw a ring from an old reading and a clock.** To decide what changed, find the window that supplied the percentage and look at its reset time.

<a id="chapter-quota-rings"></a>

### Read from the outside in

Look for three small dials. From left to right they represent **Claude** (six rays), **Codex** (a `>_` prompt) and **Agy** (the four-point Antigravity star). Each arc runs clockwise from the top and shows a percentage **remaining**. A short arc on a current reading turns the theme’s error colour below 15%.

Left-click anywhere on the three dials to open [AI Quota](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/ai-quota/ai-quota.lisp#L350). They share one click target. If the instrument is hidden or clipped, open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/palette.lisp#L2730), type `>open-ai-quota` and press Return. That invokes [`open-ai-quota`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/ai-quota/ai-quota.lisp#L352) without rearranging the [Front Panel](DESKTOP.md#chapter-front-panel-customize).

1. Read the line above the providers. **Collector snapshot** means the desktop accepted a file. **Awaiting status.json** means it couldn’t find or access one at the last check. Earlier readings can still be visible under an error.
2. Find the provider. Beside its meter are the percentage, any model, plan and source host details the collector supplied, and a freshness cue. **Current** describes the age of the capture. It can appear beside a dash.
3. Look down its rows. A **bucket** is one allowance, such as a short usage window, a weekly limit or a credit balance. Click the provider name to inspect the [`ai-quota-provider`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/ai-quota/ai-quota.lisp#L39). Follow a row in that group or click the bucket name in the window to inspect one [`ai-quota-bucket`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/ai-quota/ai-quota.lisp#L40). Check the provider name, value, countdown and any note together. Treat these details as private if you share a screen.

Two empty rings can be identical down to the pixel. In the provider row, **0%** means a numeric result rounded to zero. **—** means there is no usable percentage. In a bucket row, look for the horizontal meter too. A numeric zero gets an empty meter. A bucket without a percentage skips the meter and can still carry text such as **8 units**.

<a id="chapter-quota-reset"></a>

### Predict the jump

![Short has 12% and Long has 67% left. Reserve shows zero. Which value reached the panel ring?](../examples/figures/quota-before.png)

*Before reset. Short has 12% and Long has 67% left. Reserve shows zero. Which value reached the panel ring?*

![Short now shows 100%. The ring takes 67% from Long and the label warns that the sample is stale. No new data arrived.](../examples/figures/quota-after.png)

*61 seconds later. Short now shows 100%. The ring takes 67% from Long and the label warns that the sample is stale. No new data arrived.*

Here is an invented Codex reading. Follow it on paper. The collector measured quota at second 1000. We first look at second 8199, one second short of two hours later. No new data arrives during the exercise.

```text
Codex      12%     Demo / Test / oak    Current
Short      12%     Resets in 0h 02m
Long       67%     Resets in 0h 14m
Reserve     0%
Other       —
Credits    8 units
```

Short and Long count towards the main reading. Reserve was marked secondary, Other was unavailable, and the credits have no percentage. The ring shows the smaller of 12 and 67. The main number alone won’t tell you whether Reserve can do a particular job.

Short resets at second 8260. Long resets at 9000. Predict the header and the Short row at each step.

- **8199** leaves 61 seconds on Short. The countdown rounds up to two minutes.
- **8200** leaves 60 seconds. The countdown says one minute. The header goes **Stale** at exactly 7200 seconds of age. The ring still shows 12%, now muted.
- **8260** puts Short at **100%** with **Reset passed**. Long now limits the provider to **67%**. The header says **Stale · reset passed** and the affected arc can blink between muted and warning colours.

That last number is a prediction. The desktop substituted 100 for the expired window and took the minimum again. It still holds the original 12. Even a fresh provider can show **Current** while a bucket says **Reset passed**. For evidence of replenishment, look for a new measurement of that allowance.

### Under the hood

<a id="chapter-quota-minimum"></a>

#### Which percentage reached the ring?

Start near the bottom of [`generix/apps/ai-quota/ai-quota.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/ai-quota/ai-quota.lisp). The instrument hands [`render-quota-bar-rings`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/ai-quota/ai-quota.lisp#L552) one canvas. It divides the space between the three providers. The detail window uses [`quota-details`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/ai-quota/ai-quota.lisp#L305) on those same objects. Ring lengths use tenths of a percent, while text rounds to whole numbers. A label of 15% can therefore accompany a low warning colour.

Trace Short back to its source. Here’s the complete item inside the sample provider’s `items` array.

```json
{"key":"short","label":"Short","kind":"percent","available":true,
 "remaining_pct":55,"raw_remaining_pct":12,"resets_at":8260}
```

Why didn’t the label say 55? [`raw-percent`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/ai-quota/ai-quota.lisp#L245) requires a percent item with `available` set to JSON true. It prefers `raw_remaining_pct`, falls back to `remaining_pct` and clamps to 0 through 100. Zero counts. For Other, an unavailable zero never entered the calculation.

Try the calculation without touching the collector. In the Presentation Listener, paste this single line and choose **Eval**. It passes three invented JSON fragments through the same adapter and labels missing values explicitly.

```lisp
(mapcar (lambda (item) (or (generix.ai-quota::raw-percent (generix.ai-quota:parse-json item)) :unknown)) '("{\"kind\":\"percent\",\"available\":true,\"remaining_pct\":55,\"raw_remaining_pct\":12}" "{\"kind\":\"percent\",\"available\":true,\"remaining_pct\":0}" "{\"kind\":\"percent\",\"available\":false,\"remaining_pct\":0}"))
```

Expect `(12 0 :UNKNOWN)`. In Common Lisp, zero is true. The fallback in `or` only runs for the third result.

[`update-provider`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/ai-quota/ai-quota.lisp#L250) treats an omitted `primary` as true. With at least one usable primary percentage it ignores secondary percentages in the summary. Remove both Short and Long from this example and Reserve becomes eligible. The provider drops to **0%**. Remove Reserve too and it shows **—**, even if the collector supplied a perfectly recent timestamp.

For age, the same function takes the provider’s `quota_captured_at` in Unix seconds ahead of `captured_at`. In the example the general capture is 8199. Using that would make the measurement seem nearly two hours younger. With neither time the provider says **Awaiting data**. An item can still have a numeric value in that case.

<a id="chapter-quota-cache"></a>

#### Where did the reading come from?

The adapter reads an external collector’s `status.json`. At load time it takes the directory from `AI_QUOTA_STATE_DIR` if supplied, otherwise from `ai-quota/` under `XDG_STATE_HOME`, normally `~/.local/state/ai-quota/`. The window has no provider sign-in or collection step. A new installation without a collector can stay empty indefinitely.

Follow [`poll-quota`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/ai-quota/ai-quota.lisp#L329) from the panel pollers in [`generix/lisp/session-workspace.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/session-workspace.lisp). In ordinary operation the desktop checks about every five seconds, including while the detail window is closed. Opening the window displays the model already in memory. These are three different kinds of change.

- **File change.** The reader compares path, inode, modification time and size. If all match the last successful read, it can skip parsing. Replacing a complete file with a new inode helps distinguish same-size updates within a timestamp tick. Files above 8 MiB are rejected. Background polls hand parsing above 64 KiB to a worker. If the worker opens a replacement with different metadata, it discards the earlier lookup and lets the desktop check again.
- **Model change.** The parser in [`generix/lisp/json.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/lisp/json.lisp) reads JSON. [`install-snapshot`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/ai-quota/ai-quota.lisp#L97) checks schema version 1 and validates the records before matching provider IDs `claude`, `codex` and `agy`. It can reuse a bucket object by key. A valid snapshot omitting a provider clears its rows. A rejected schema leaves the previous rows available.
- **Clock change.** [`refresh-quota`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/ai-quota/ai-quota.lisp#L321) advances the model even when it reuses the file. Countdown labels, stale cues and reset estimates can all change on this path. A moving countdown is poor evidence that the collector is still running.

What if two readings, **12%** and **67%**, share the same `key`? In older readers the second could change the object already in the first row. Both rows could then show **67%** and the summary could miss the tighter limit. The collector needs distinct provider IDs and distinct keys within each provider. Different providers can reuse a key. The current reader rejects the whole update on a duplicate and keeps the last accepted readings. The clock keeps moving. [`generix/tests/test-wave-b-apps.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/tests/test-wave-b-apps.lisp) tries a bad update and a correction.

There's a cost even to looking for a file that hasn't arrived yet. An earlier poll built a Lisp error object when the collector was absent. That showed up as an intermittent allocation in [another window's idle test](BUILD.md#chapter-ui-toolkit-idle). The five-second deadline belonged to the panel. The current reader asks for the file's metadata as multiple values, handles a missing file on the normal return path and formats the countdown only when the visible minute changes. In [`generix/tests/test-perf-apps.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/tests/test-perf-apps.lisp), look for `poll-bytes`. It advances the deadline 128 times with the window closed, adds a collector file and checks again. Skipping the poll while the file is missing would pass the first measurement and fail to notice the new collector.

The Handbook’s `tests/quota.lisp` supplies a completed parse in memory, advances the timestamps above and checks the real labels. It then renders the same provider twice, first with a current zero and then with a current empty list. The two ring images match. The provider labels differ.

### System design

<a id="chapter-quota-studio"></a>

#### Can I send the next prompt?

Suppose **Codex** reads **67%** and [LLM Studio](#chapter-llm-studio-host) reports an error. Check Studio’s selected **Host** and **Model** and read its error first. The quota subtitle’s `oak` names the source of a sample. It doesn’t route a prompt or establish which account Studio will use.

In [`generix/apps/llm-chat/backends.lisp`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/llm-chat/backends.lisp), the OpenAI-compatible backend can extract prompt and completion token counts from a response. The Ollama backend can report model residency and memory use. Those observations belong to the chosen backend. The quota window reads its own provider list from [`quota-providers`](https://github.com/cl-LILAC/generix/blob/46057c83169a1a4f2d47831e5f31f217e4009f97/apps/ai-quota/ai-quota.lisp#L59). It has no mapping from a conversation to a bucket or from the next reply’s length to a cost.

Use the ring to decide **which allowance to inspect**. Use the collector’s capture and reset evidence to decide **how much confidence to give the estimate**. A request can fail with a full ring, and a local model can answer while every ring is empty.

[Back to contents](#contents)
