<!-- Generated from pages/ by make preview. Edit the chapter sources. -->

# Everyday applications

Generix Handbook · Draft · Generix `c619967`

<details>
<summary>Source revisions for this edition</summary>

- [generix](https://github.com/cl-LILAC/generix/tree/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269) `c619967f0f4ae9f83e0d4949b4f1f3efde0b7269`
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

Follow a playing song to the right speakers. Measure a window, a process and a frame. Then see what an application can tell you about a service it depends on. Each chapter begins at the controls. **Under the hood** follows the Lisp. **System design** asks where the behavior belongs.

[Download the searchable offline edition](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/handbook.html) · [Setup and verification](../CONTRIBUTING.md)

## Contents

1. [Where did the sound go?](#chapter-hardware-rack) — Trace a quiet player from stream to sink and learn which controls affect other devices.
2. [Make two monitors meet at the right edge](#chapter-displays) — Predict where the pointer will cross and learn what the ten-second timer can recover.
3. [Choose a screensaver for an idle desktop](#chapter-screensaver) — Choose an idle animation, remix a GLisp shader and compare two frames drawn by Lisp.
4. [Which process is busy right now?](#chapter-activity-monitor) — Separate two CPU readings, trace a process and compare host memory with the Lisp heap.
5. [How long is a frame?](#chapter-lispcalc) — Keep a fraction exact, check the answer three ways and recover a failed division.
6. [What color is an invisible pixel?](#chapter-pixels) — Find a one-pixel flaw, read its neighbors and recover a color hidden by transparency.
7. [The meters move but the room is quiet](#chapter-lispamp) — Choose a player and explain how two loud channels can give a flat spectrum.
8. [Make the kick open a ring](#chapter-afterimage) — Shape a pulse, connect it to a GLisp uniform and keep the picture running while you edit.
9. [Play a color](#chapter-conductor) — Play a Shelf colour, signal a finished build or light a camera when a picture arrives.
10. [Move a run in Solitaire](#chapter-solitaire) — Undo a move that revealed a card, then test the rule for placing a queen.
11. [Free a pair in Mahjong Solitaire](#chapter-mahjong) — Find the two birds, reveal five tiles, and follow a blocked tile into the Lisp editor.
12. [Look a year ahead in The Garden](#chapter-garden) — Try a cut, follow a shaded bud into the sun and return to your sapling.
13. [Experiment with local models in Model Lab](#chapter-model-lab) — Inspect token probabilities, sweep diffusion settings, and switch local fleet models.
14. [Find one story worth revisiting](#chapter-hacker-news) — Compare discussions, preview images, read personal timelines and save public replies.
15. [Return to your IRC channels](#chapter-irc) — Save a login, control which rooms reopen and check how much of a message will fit.
16. [Inspect stations, find routes and open a shell](#chapter-signal) — Inspect Reticulum stations, check RF health, find routes, probe links and open rnsh.
17. [Browse the web with Voyager](#chapter-voyager) — Native WPE WebKit browser with persistent vertical tabs and :gpu-ui hints.
18. [Browse Amazon Japan in English with USD totals](#chapter-akiba) — Search Amazon Japan via Canopy, translate listings locally, and build Japan Rabbit orders.
19. [Watch YouTube with Generix Tube](#chapter-generix-tube) — LAN YouTube client with native GXBR libmpv video, Theater mode, and LispAmp handoff.
20. [Bring a browser page into Workbench](#chapter-nyxt) — Find a buffer, splice an excerpt and distinguish a stale snapshot from an empty browser.
21. [Keep Firefox tabs visible in a Vim modeline](#chapter-firefox) — Run Firefox with a 20px Vim-modeline tab strip, Meta-Run omnibox, and zero-eval bridge.
22. [Connect an Android phone with Generix Relay](#chapter-relay) — Pair a phone over KDE Connect v8, sync two-way alerts and stay connected in the bar.
23. [Ask twice without losing the first answer](#chapter-llm-studio) — Compare two branches, inspect the outgoing history and see what Stop can leave behind.
24. [Make a second print with one change](#chapter-diffusion-studio) — Compare two prompts at a fixed seed and follow the job from submission to a saved image.
25. [Why did my quota go up while I was offline?](#chapter-quota) — Read the three rings, find the limiting window and catch a reset inferred from the clock.

---

<a id="chapter-hardware-rack"></a>

## 01 · Where did the sound go?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

Music goes quiet while the browser keeps playing. Turning up the speakers will make the browser louder too. Start with a narrower question. Does the desktop still see an audio stream for the player?

Open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376), enter `>open-hardware-rack` and press Return. Choose **1 Audio**. Check the status before drawing conclusions. **Mock hardware** gives you an invented desk with Studio monitors and a Music Player. **Linux hardware** means buttons can make real changes as soon as you press them. You can do the whole investigation by looking.

To try the buttons on a mock rack, open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L1619), paste this line and click **Eval**. Use the new window and verify **Mock hardware** first. Close that window to discard your changes. This demo and the LispAmp demo are separate simulations. Their stream names and levels are independent.

```lisp
(generix.hardware-rack:open-hardware-rack :backend (make-instance 'generix.hardware-rack:mock-hardware-backend))
```

<a id="chapter-hardware-rack-audio"></a>

### Follow one stream

1. Find **STREAM MIXER**. A player can create a stream only while playing, and the name can belong to a playback helper. Watch which row appears when playback starts. Use **Refresh R** if the list looks stale. With [LispAmp](#chapter-lispamp), check the selected player backend too.
2. Compare that row with a stream you can hear. **MUTE** is a lead. **LIVE** means the rack has no mute flag set for this row. A high level beside it can still accompany silence. The bar shows a volume setting, so it can stay still through a whole song.
3. Read **OUTPUT / Sink**. Is the default device the one you're listening to? Look at its level and mute lamp separately. **Route** buttons change the default. An existing player may still be sending audio elsewhere. **INPUT / Source** controls capture. Leave it alone when investigating speakers.
4. If you have a mock rack, click **-5%** on Music Player. Look for 85 to become 80 while Studio monitors stays at 72 and Web Browser at 40. Click **+5%** on that same row to restore 85. On a real desk, avoid unmuting an unknown level or changing **CARD PROFILES** as a test. A profile switch can change which devices are available.

Why does the player's button leave the other numbers alone? Its row carries one [`audio-stream`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/hardware-rack/protocol.lisp#L215). The sink is a separate [`audio-device`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/hardware-rack/protocol.lisp#L214). A profile belongs to an [`audio-card`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/hardware-rack/protocol.lisp#L216) and can change which devices exist. The desktop commands [`volume-down`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L619), [`volume-up`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L610) and [`volume-mute`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L634) address the default sink. **Even with a mock rack open, those commands can change real sound.**

If you see **No default device**, start with device discovery. If you see **Level unavailable**, the rack has a device but lacks its volume. After **Applying change...**, look for the new setting. If the change failed, read the status before trying again. Refresh once and check whether the target is still there. Repeated clicks can queue several changes.

<a id="chapter-hardware-rack-bays"></a>

### Read the scope before pressing

The same distinction between a single stream and a whole card matters in the other four tabs. Outside text fields, the bracket keys adjust brightness on **Display** and master volume on every other tab. The `m` key toggles output mute even in **Storage**.

- **2 Display** reports modes and backlight. The desktop commands [`brightness-down`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L1004) and [`brightness-up`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L1000) request five percentage points per step. Stepping down has a five percent floor. **No adjustable backlight detected** can appear alongside perfectly good outputs. Use [Display Arranger](#chapter-displays) to change their arrangement.
- **3 Power** collects supplies and a power profile. Each [`power-supply-state`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/hardware-rack/protocol.lisp#L217) contributes a reading to the watts plot for that supply when power data is available. On LILAC, compare the voltage, percentage and charging state with `lilac-ctl power status`. The rack and [Front Panel](DESKTOP.md#chapter-front-panel-battery) prefer the same host readings. A missing **AC** row can mean the source is unknown. A profile button requests a machine-wide policy. For the cost of one program, start in [Activity Monitor](#chapter-activity-monitor).
- **4 Network + BT** separates visible Wi-Fi networks, saved profiles and paired Bluetooth devices. **Power ON** shows the current state. Clicking it requests **off** for that entire radio. Check this before risking your remote session or wireless keyboard. Disconnecting leaves a different problem from forgetting a saved network. **Forget Network** confirms removal. Keep names, addresses and pairing codes out of shared captures.
- **5 Storage** shows removable volumes. Match the label, device path, filesystem and size. **MOUNTED** enables **Open in Files**. That hands the mountpoint of the [`storage-volume`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/hardware-rack/protocol.lisp#L220) to a new [Browser](DESKTOP.md#chapter-files). Check its current directory before copying. The window can open even if navigation fails. **IDLE** means the rack has no mountpoint for this volume. Another partition on the same drive might still be in use.

For a network puzzle, start with the adapter. When more than one wireless interface is present (for example, an internal card that is powered off and a hotplugged USB adapter), `read-network` in [`generix/apps/hardware-rack/backends.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/hardware-rack/backends.lisp) prefers the powered-on adapter that is up with an IPv4 address rather than always probing the first `wl*` device. The Wi-Fi section header and the [`wifi-station-info`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/hardware-rack/protocol.lisp#L219) row name that active adapter alongside its station state, network and IP when available, and scans or connection controls target it. A visible network in the list can have its own [`net-interface`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/hardware-rack/protocol.lisp#L218) row even if you're disconnected. For Bluetooth, compare the wizard heading with a device name. **SCANNING** describes the [`bt-scan-state`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/hardware-rack/protocol.lisp#L222). A [`bt-device`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/hardware-rack/protocol.lisp#L221) appearing in the results only establishes discovery. **Stop & Close** requests an end to the scan.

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

Find `read-hardware` and `set-audio-volume` in [`hardware-control-protocol`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/hardware-rack/protocol.lisp#L52). The form calls both with a mock as the first argument. Expect `(80 72)`. Replace `80` with `105` and expect `(100 72)`. Both backends clamp these writes to 0 through 100. Every run creates fresh devices. The mock changes a node already in the snapshot, so this example can read back the answer from the same object.

Linux needs another observation. Follow `audio-change` in [`generix/apps/hardware-rack/hardware-rack.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/hardware-rack/hardware-rack.lisp). A queued step looks up the node by ID in the latest snapshot and computes its new level. After a write, `sample-bay` forces another read. That matters when two minus clicks arrive before the first redraw. Starting at 85, the second step should subtract five from 80. [`refresh-hardware-rack`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/hardware-rack/hardware-rack.lisp#L893) also bypasses the normal two-second Linux snapshot cache.

### System design

<a id="chapter-hardware-rack-probe"></a>

#### How much work should one missing number cost?

Find `read-audio` in [`generix/apps/hardware-rack/backends.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/hardware-rack/backends.lisp). It takes the graph from `pw-dump` and asks `wpctl` about default devices separately. A working default alias can yield a usable master control even with an empty stream list. For streams missing volume information it budgets four extra queries and stops early on a failed query.

That explains why one missing stream level may tell you more about the probe than about the player. To investigate, compare the graph's node properties with the order in which the backend spends those four queries. A fix that shells out once for every stream can delay the next queued button press. Better coverage in the graph parser helps every caller of [`read-hardware`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/hardware-rack/protocol.lisp#L57).

A different improvement belongs in the view. The storage card has the volume name, but the Linux method for [`eject-volume`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/hardware-rack/protocol.lisp#L83) chooses the power-off target. Showing the parent and its other mounted volumes before committing would let the person at the desk judge the full effect of that click.

### See also

[Display Arranger](#chapter-displays) · [Activity Monitor](#chapter-activity-monitor) · [LispAmp](#chapter-lispamp)

[Back to contents](#contents)

---

<a id="chapter-displays"></a>

## 02 · Make two monitors meet at the right edge

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

You put a small monitor to the right of a large one. The pointer crosses at the top and sticks at the bottom. Before adjusting the hardware, look at the heights of the two rectangles in [Display Arranger](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/displays/displays.lisp#L1809).

A 3840 × 2160 screen at scale 2 occupies **1920 × 1080** desktop units. A 1280 × 720 neighbor at scale 1 leaves 360 units of that edge without a neighbor. Line up their tops and you have a crossing along the first 720 units. Line up their bottoms and the crossing moves down. You can choose which part of the edge feels like a wall.

<a id="chapter-displays-draft"></a>

### Preview a change

Open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376), type `>open-display-arranger` and press Return. Use one Arranger window for the exercise. If you already have a draft you care about, finish that work first.

1. Click a rectangle. Match **Selected Display** with the monitor you intend to change. Keep the serial number and fingerprint private when sharing pictures. **No displays reported** means there are no outputs to edit in this view. A nested desktop may see only a virtual output.
2. Check **Resolution**, **Refresh**, **Scale** and **Transform**. The first two buttons cycle through available choices. For a reversible experiment, note the selected scale, then choose another. At the same resolution, a larger scale produces a smaller rectangle in desktop coordinates. Look for **Unapplied changes**.
3. With two monitors, drag the smaller rectangle to the side you want. Watch the edges snap together. Make sure they share a stretch of edge. Touching corners leave no route across. With one monitor, try **90** under **Transform** and watch the width and height exchange places.
4. Press **RESET**. The diagram returns to the layout in force. Nothing in this experiment requires **APPLY**.

**SET PRIMARY** chooses the main output. **FRONT PANEL HERE** lets you place the panel separately. **DISABLE** removes an output from use and can rearrange its neighbors. The Arranger won't let you disable the last enabled output.

<a id="chapter-displays-focus"></a>

### Send the work across, or go there yourself?

You can work on another monitor without rearranging the displays. Imagine the editor on screen A and a shell on B. With the editor focused, [`focus-next-output`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L510) selects the next output and looks for an active window there. If B is empty, it clears keyboard focus and makes B the destination for new windows. The editor stays on A.

Now start from A again. [`move-window-to-next-output`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L572) takes the window, looks for the next output relative to **that window**, moves it and requests focus there. A display profile has no reason to change in either case. The [`display-output`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/displays/displays.lisp#L265) you'll meet below is a specialization of [`desktop-output`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/protocol.lisp#L754). It describes a display. The second command needs a window to move.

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

Open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L1619). Paste each line separately and click **Eval**. Each [`display-output`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/displays/displays.lisp#L265) represents one monitor. A [`display-profile`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/displays/displays.lisp#L267) groups the outputs into a layout and records where the panel goes. The examples use new display objects with made-up names. They never go to the compositor. Predict the two values in the first result, then change the transform to `:normal`.

```lisp
(multiple-value-list (generix.displays:output-logical-size (make-instance 'generix.displays:display-output :name "A" :width 3840 :height 2160 :scale 2.0 :transform :rotate-90)))
```

Expect `(1080 1920)`, then `(1920 1080)`. [`output-logical-size`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/displays/displays.lisp#L302) divides each dimension by the scale, rounds to whole units and swaps the axes for a quarter turn. Now give the second screen a vertical offset of 360.

```lisp
(flet ((screen (name x y w h) (make-instance 'generix.displays:display-output :name name :x x :y y :width w :height h))) (generix.displays:shared-edge (screen "A" 0 0 1920 1080) (screen "B" 1920 360 1280 720)))
```

The shared edge measures **720**. Change `360` to `1080`. Now it measures **0**. [`layout-contiguous-p`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/displays/displays.lisp#L342) uses a positive shared edge to decide which displays are reachable from one another. [`layout-gap-free-p`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/displays/displays.lisp#L355) also checks for overlaps. An L-shaped desk passes both checks with empty space in one corner.

<a id="chapter-displays-deadline"></a>

#### Follow the deadline

Suppose [`apply-display-layout`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/displays/displays.lisp#L948) receives a clock reading of 5000 milliseconds and the backend accepts the change. It retains the previous profile and marks the manager `:pending-confirm` with a deadline of 15000. At 14999, [`tick-display-confirm`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/displays/displays.lisp#L1051) reports one millisecond left. At 15000 it requests a revert. [`poll-displays`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/displays/displays.lisp#L1064) advances this clock from the session loop even when the panel is hidden. Closing the window removes a view of the countdown.

A connection change matters more. [`update-connected-displays`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/displays/displays.lisp#L845) drops a pending snapshot belonging to the previous set. On the physical backend, [`probe-session-outputs`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/displays/displays.lisp#L870) uses make, model and serial when a serial is present. With no serial it falls back to the output name. Changing ports can therefore change the match.

### System design

<a id="chapter-displays-boundary"></a>

#### Where did the change fail?

[`apply-session-layout`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/displays/displays.lisp#L714) sends the whole proposed configuration through the hardware abstraction layer. Follow the request into [`generix/c/hal_outputs.c`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/c/hal_outputs.c). Only after acceptance does the Lisp side select the primary output and panel location and reconfigure windows. The software framebuffer path can instead use an in-memory implementation. A passing timing test there verifies the manager's decisions. It says little about which modes a particular monitor will accept.

Two failure reports deserve different investigations. For a rejection, compare the requested modes and current output handles with the backend's reply. For a failed save, inspect [`keep-display-changes`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/displays/displays.lisp#L1022). It clears the pending state before writing. Retrying a file write should never require another risky mode change. A useful addition would be a separate retry for saving the confirmed layout.

The refresh value crosses this boundary in millihertz. A reported `60000` means 60 refreshes per second. [Calculate the time available for one frame](#chapter-lispcalc-period) before using [Activity Monitor](#chapter-activity-monitor) to investigate a slow desktop.

### See also

[Hardware Rack](#chapter-hardware-rack) · [LispCalc](#chapter-lispcalc) · [Activity Monitor](#chapter-activity-monitor)

[Back to contents](#contents)

---

<a id="chapter-screensaver"></a>

## 03 · Choose a screensaver for an idle desktop

> **Needs review.** Last checked against 2026-12-22 generix@8414844 glisp@6ee04b3. This preview uses different or uncommitted sources.

<a id="chapter-screensaver-preview"></a>

### Try a scene

![Horizon is running in the preview. Off disables the idle timer. Full screen still works.](../examples/figures/screensaver.png)

*Screensaver. Horizon is running in the preview. Off disables the idle timer. Full screen still works.*

Open **Applications → Screensaver** or press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376) and run `>open-screensaver`. The preview moves while the window has focus. Choose **Horizon** to fly over a wireframe valley, **Starfield** to fly through stars, **Ribbons** for bouncing neon outlines or **Plasma** for waves of color. Try **Slow** and **Fast**. With the keyboard, use Tab to reach a row and the left and right arrows to change the selection.

Drag the control below **Scene**. Horizon changes cruising speed, Starfield stretches the stars into streaks, Ribbons changes the spacing of the trails and Plasma changes the density of the ripples. Switch scenes and return. Each keeps its own value. **Speed** changes the clock for all scenes.

Click **Full screen**. Each active display shows the selected animation. Move the pointer or press a key to return. To run it directly, use `>start-screensaver` in Meta-Run. This also works with **Idle (min)** set to **Off**.

**Anyone can dismiss the animation.** To bring up the desktop's lock prompt, use [`lock-session`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L673). Check [how the passphrase works](DESKTOP.md#chapter-settings-private) before relying on that prompt.

<a id="chapter-screensaver-timer"></a>

### Set a timer

Choose **1** in **Idle (min)**, close [Screensaver](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/screensaver/screensaver.lisp#L276) and leave the desktop alone for a minute. Input restarts the countdown. A full-screen client, open menu or active drag can postpone the start. To undo the change, use [`open-screensaver`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/screensaver/screensaver.lisp#L280) and choose **Off**, the default. The original scene and speed are **Horizon** and **Normal**.

The desktop saves [`screensaver-scene`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/screensaver/screensaver.lisp#L3), [`screensaver-speed`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/screensaver/screensaver.lisp#L5), [`screensaver-uniforms`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/screensaver/screensaver.lisp#L7) and [`screensaver-minutes`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/settings.lisp#L17) through [the usual settings file](DESKTOP.md#chapter-settings-save). If the choices disappear after login, check [whether autosave was suspended](DESKTOP.md#chapter-settings-partial).

### Use a patch from Afterimage

In [Afterimage](#chapter-afterimage-desktop), open **Cathedral**, then choose **Connect** → **Set screensaver**. Preview the result in Screensaver. Time and direct sine motion continue after you close Afterimage. The scene uses a snapshot of the other controls. It requires no open microphone, player or camera. **Restore** beside **Set screensaver** returns to the previous scene if this one is still selected. The idle timer is unchanged.

<a id="chapter-screensaver-remix"></a>

### Make a copy before editing

Save any unfinished text in the [Workbench Shader Playground](WORKBENCH.md#chapter-shaders) first. Both buttons load source into that editor. Choose **Plasma**, then **Remix**. The new **Custom** entry has its own name. In the editor, change the first colour channel of the final `vec4` to `0.0` and press Ctrl+Enter. Return to Screensaver. Compare the copy with Plasma, then select Plasma to undo the switch. **Edit Lisp** opens the selected shader itself. Compiling there changes every view using that name.

A remix and its source edits live in the running Lisp image. The settings file keeps the scene name and slider values. Save a copy of the definition separately to use it again after login. If a saved shader is missing, the desktop plays Horizon until the shader is registered again.

### Under the hood

<a id="chapter-screensaver-tide"></a>

#### Add a scene from the Listener

Evaluate this form, then focus Screensaver and choose **Tide** under **Custom**. Predict what happens to the distance between bright bands when you double **Waves**.

```lisp
(generix.screensaver:define-screensaver :tide
    (:title "Tide"
     :uniforms ((u-waves :float :default 2.0 :min 1.0 :max 8.0 :step 0.5)))
  (let* ((phase (+ u-time (* 6.283185 u-waves (.x uv))))
         (crest (+ 0.5 (* 0.5 (sin phase)))))
    (vec4 0.05 (* 0.75 crest) crest 1.0)))
```

The bands move closer together. [`define-screensaver`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/screensaver/scenes.lisp#L11) registers an animated GLisp shader. Ranged float and integer uniforms become sliders. Boolean uniforms become switches. Workbench has separate preview values. For a permanent scene keep the definition in your startup Lisp, loaded after the app. To remove this example, choose Horizon and evaluate `(glisp:remove-shader :tide)`.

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

Expect `T`. Change 600 to 900 and expect `NIL`. The scene computes its positions from elapsed time. It can draw a later frame without replaying the ones in between. [`render-scene`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/screensaver/screensaver.lisp#L71) draws a CPU reference frame. The settings preview and full screen use the same shader and saved parameters with independent clocks.

From the Generix source directory, run `make bench-screensaver` to measure the four scenes at 320 by 180 pixels. Each result averages 32 warm frames. EGL includes readback. Check the renderer name before comparing machines. Mesa's llvmpipe runs on the CPU.

### System design

<a id="chapter-screensaver-ownership"></a>

#### Who owns the timer?

The badge identifies the preview backend. **GPU** draws directly to a compositor texture. **ES2** and **ES3** use EGL with readback. **CPU** runs GLisp's Lisp evaluator. These are three ways to run one definition. The preview uses [`generix/lisp/ui-shader-view.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/ui-shader-view.lisp).

The settings window asks [`limit-session-wait`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session-workspace.lisp#L337) for short waits while its preview has focus. Closing the window ends those requests. The desktop session still records input and checks the delay **after** draining queued events. A key already waiting in the queue wins the race with the timer.

[`start-screensaver`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session-workspace.lisp#L385) skips the wait. The session grabs input, hides the cursor and prepares a drawing surface per output. The compositor scales each drawing to its display. The session shares shader programs with the desktop through [`generix/lisp/session-chrome.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session-chrome.lisp). It starts with a 1280 pixel limit on the longest edge. Slow frames reduce the limit and leave time for input. Sustained fast frames raise it to at most 1920. The Lisp fallback also evaluates a smaller grid of samples. On a display change the session rebuilds the surfaces. A wake event releases them and leaves the original window focused.

The app installs [`*screensaver-renderer*`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session-workspace.lisp#L321). Its calling convention changed with the GLisp port. The session passes elapsed milliseconds once per frame. The function returns the GLisp program, scaled time in seconds, a CPU uniform association list and GPU bindings. All displays receive the same time and parameters.

The saver has its own state, exposed by [`session-screensaver-active-p`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session-workspace.lisp#L333). The session lock takes precedence and owns its own textures and input handling. If a scene fails to draw, the session dismisses the saver and records a compositor incident. Inspect [`generix/tests/test-screensaver.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/tests/test-screensaver.lisp) for the failure, wake and two-display exercises.

### See also

- [Display Arranger](#chapter-displays) for arranging outputs.
- [Keyboard and pointer](DESKTOP.md#chapter-input) for the lock shortcut and keyboard layout.

[Back to contents](#contents)

---

<a id="chapter-activity-monitor"></a>

## 04 · Which process is busy right now?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

A long-running player has started dropping audio. You sort **CPU %** and it sits near the bottom. Could it have spent the last second flat out? Yes. That column averages over its lifetime. An hour of idling can hide an expensive second.

Open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376), enter `>open-process-inspector` and press Return. The window is called [Activity Monitor](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/process-inspector/process-inspector.lisp#L1114). Keep it on **Processes** with **Live** showing for several seconds. The normal interval is a second and a half. At 60 Hz about 90 display frames pass between samples. For one missed frame, this is a coarse instrument.

<a id="chapter-activity-monitor-burst"></a>

### Catch a burst

1. In **Flat**, click **Filter** and type part of a process name or the digits of a PID. Try a name already visible in the table. Click the row. Compare **Live CPU** and **Lifetime** below the process name with the number in the table. A dash under Live CPU can mean the monitor still needs a second reading.
2. Click **Live** to get **Paused** and hold the sample still. **Freeze** is dangerous here. It can immediately stop the selected process or continue a stopped one. Leave the signal buttons alone. **SIGTERM** and **SIGKILL** have a separate arm and confirm sequence. A new list disarms them. A tab change, a filter edit or even the next live refresh can make a confirmation disappear. Pausing the table keeps the picture still. The process itself can keep working or exit.
3. Click the filter and press Escape to clear it. Type `(> delta-cpu 5)`. Now every row should have used more than five percent of one CPU over the measured interval. The **CPU %** column can still read less than five. Select a row and use the detail line to check. An idle machine may give you an empty list. Try `(>= delta-cpu 0)` to include idle and unsampled processes.
4. Clear the filter again. Try `(and (> rss 100) (> threads 1))` to look for processes with over 100 MiB resident and more than one thread. Switch to **Tree**. Filtering happens before tree construction, so a missing parent may have failed the test. Clear the filter before tracing ancestry.
5. Click **Paused** to resume. With a row selected, open **Threads** to look for a busy worker. The ticks there accumulate. Use **Detail Refresh** and compare the same thread ID twice. The normal process refresh can reuse cached detail. **FDs** and **Maps** can expose personal paths. Take care with screen sharing and the **Agent** button.

Keep the process selected and compare **Inspect** with the detail table. The toolbar acts on the [`os-process`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/process-inspector/telemetry.lisp#L122). **Splice** sends that process to the Listener even when you're looking at an individual thread. Each detail row has its own object. Follow a [`process-thread`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/process-inspector/telemetry.lisp#L285) by TID. If you see the same filename in **FDs** and **Maps**, compare the columns. A [`process-fd`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/process-inspector/telemetry.lisp#L248) gives you a descriptor number and its target. A [`process-map`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/process-inspector/telemetry.lisp#L266) describes a range of memory. Several ranges with different permissions can share one backing file.

For a native app there may be no process with the app's name. Several windows can share one Lisp image. An external player followed by [LispAmp](#chapter-lispamp) can have a PID of its own.

<a id="chapter-activity-monitor-host"></a>

### Check the rest of the machine

On **Hardware**, look at **Per-Core CPU Load** alongside **CPU TOTAL / SYS**. One saturated core and seven quiet ones can average 12.5 percent. Read **Linux Pressure Stall (PSI avg10)** alongside the usage plots for clues about time spent waiting for CPU, memory or I/O. These averages cover a different interval from the last CPU sample.

Look for **Thermal Sensors (hwmon)**. **No thermal sensors exposed** tells you what the probe could see. A GPU marked **n/a** likewise gives no evidence that it was idle. To identify hardware, try **Devices**, **Rescan /sys**, then expand a bus and select an entry to see its attributes. Here **Inspect** targets the selected [`hw-device`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/process-inspector/device-tree.lisp#L15). For actual controls go to [Hardware Rack](#chapter-hardware-rack). On **Services**, **Inspect** takes a selected [`init-service`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/process-inspector/telemetry.lisp#L547). The list comes from lilac-init, which may account for only a fraction of the running processes.

On **Lisp VM**, read **HEAP**, **Cons rate** and **Total GC** together. Try **Sample VM** before and after doing a few calculations in [LispCalc](#chapter-lispcalc). The heap measures SBCL dynamic space. The rate estimates bytes allocated per second across that image. Total GC accumulates collector time in milliseconds. A rising total alongside a falling heap is quite plausible. Old objects may have been collected. Other windows and the monitor itself contribute.

Select a thread on **Lisp VM** and click **Inspect Thread**. The [`lisp-thread-entry`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/process-inspector/telemetry.lisp#L611) includes the SBCL thread object and its sampled status. Use **Splice Thread** to bring that entry into the Listener. For CPU ticks by Linux thread ID, return to the process details.

For a suspected leak, repeat the same work and compare the low points after collections. Record the heap, total GC and process RSS separately. RSS includes other resident pages such as mapped files. Leave **Run Full GC** and **Reset Layout Guard** alone. Both intervene in the system you're observing. On this tab even typing `g` outside a text input can run a full collection.

### Under the hood

<a id="chapter-activity-monitor-filter"></a>

#### Give the filter a contradictory row

Open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L1619), paste this single line and click **Eval**. Read the `=>` status for the whole result. The invented worker averages one percent over its life and has recently used half a CPU. Its resident set is exactly 100 MiB. Predict which tests succeed.

```lisp
(let ((p (make-instance 'generix.process-inspector:os-process :cpu 1 :delta-cpu 50 :rss 104857600))) (mapcar (lambda (q) (generix.process-inspector:process-matches-filter-p p q)) '("(> lifetime-cpu 5)" "(> cpu 5)" "(> rss 100)" "(= rss-bytes 104857600)")))
```

Expect `(NIL T NIL T)`. Remove `:delta-cpu 50` and the second result turns false. The field `cpu` prefers a recent reading and falls back to lifetime CPU. For a missing recent reading, `delta-cpu` alone uses zero. [`display-processes`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/process-inspector/process-inspector.lisp#L534) orders the table by lifetime CPU when sorting that column.

Try an unfinished `(> rss` in the window. The status says **Lisp filter: editing...** and the list opens back up. Finish it with the wrong field, as in `(> rs 100)`, and the list can empty. [`compile-process-filter`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/process-inspector/telemetry.lisp#L507) passes every row during a read error. After a successful read, the interpreter rejects a row on an evaluation error. Check the field spelling before believing a count of zero. Only a small set of operators and fields have meaning here. Compare the evaluation rules in [LispCalc](#chapter-lispcalc-trust).

### System design

<a id="chapter-activity-monitor-clock"></a>

#### Keep two clocks together

In [`generix/apps/process-inspector/telemetry.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/process-inspector/telemetry.lisp), [`sample-host-telemetry`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/process-inspector/telemetry.lisp#L866) pairs a PID with its start time. That keeps a new process from inheriting the ticks of a previous occupant of that PID. On four cores with 400 new host ticks and 50 new process ticks, the calculation is `100 × 4 × 50 / 400`, or 50 percent. Multiple busy threads can take a process above 100 percent.

The same identity check matters even more for a signal. Suppose the paused list shows PID 510, but that process exits and a new one gets number 510. The signal path in `telemetry.lisp` rules out PID 1, Generix itself and other owners. It opens a process handle (`pidfd`), reads the identity again and checks the start time and ownership before sending through that handle. A different start time stops the request. You can follow this in `send-signal-to-process` without sending a signal.

Now switch to **Hardware**, wait for a few readings, then return to **Processes**. [`poll-activity-monitors`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/process-inspector/process-inspector.lisp#L688) sampled the host while you were gone. It skipped the process table. Which of those readings belongs in the denominator?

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

Launch a fresh [LispCalc](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispcalc/lispcalc.lisp#L596) through [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376) with `>open-lispcalc`. Click the input beside **Back** and **CE**. Use only expressions you trust. This calculator can execute Common Lisp in the running desktop, including forms with side effects.

1. Type `1000/60` and press Return. **ANS** shows `50/3` and the line below starts with `16.666`. Look for the calculation on the **Paper tape**.
2. Click **Exact**. The button changes to **Float** and the decimal moves up. Click the tape row. The input still says `50/3`. Append `*60` and press Return. You get 1000 milliseconds back. Click **Float** to restore the exact display.
3. Click the first tape row again. Find **Angle** below the keypad. Click through **Data** to **Time**. The unit buttons should say **ms** and **us**. Click **us** once to get **Hz**. Click **Convert** with the fraction still in the input. Expect 60. The calculator used the period to find the frequency.

Right-click the `1000/60` tape row. That runs [`inspect-calc-entry`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispcalc/lispcalc.lisp#L49) on a [`calc-entry`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispcalc/lispcalc.lisp#L17). Compare **Result**, **Float** and **Lisp type**. The value is a ratio even when the display leads with the decimal.

To calculate with it elsewhere, first clear or preserve the [Workbench REPL](WORKBENCH.md#chapter-repl) input. Middle-click that same row. The command [`splice-calc-entry`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispcalc/lispcalc.lisp#L54) uses [`open-workbench-shell`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/workbench/workbench.lisp#L2998) and inserts the text `50/3` at the cursor. It leaves submission to you. Edit the line to read exactly `(* 60 50/3)` before pressing Return. The parentheses tell the REPL to read Lisp. Expect `1000`.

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

Imagine a decimal display that wrote its rounded text back into the answer. How would you detect that without counting decimal places? Open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L1619), paste this line and click **Eval**.

```lisp
(let ((e (generix.lispcalc:make-calc-entry "1000/60" (generix.lispcalc:calc-eval "1000/60")))) (list (generix.lispcalc:calc-entry-exact e) (* 60 (generix.lispcalc:calc-entry-value e))))
```

Expect `("50/3" 1000)`. The entry keeps the number as well as printable text. In [`generix/apps/lispcalc/lispcalc.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispcalc/lispcalc.lisp), look at `append-entry`. Each row has an action that copies its exact text into the field. `toggle-float` rebuilds the display. Neither operation changes the number you computed.

Try the same calculation with the stack engine. Predict which position contains the divisor. The list starts with X.

```lisp
(generix.lispcalc:rpn-step '(60 1000) :/)
```

```lisp
(generix.lispcalc:convert-unit 50/3 :ms :hz)
```

The first returns `(50/3)`, a new stack. The second returns the number `60`. [`convert-unit`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispcalc/engine.lisp#L54) divides the period by 1000 to get seconds and then takes the reciprocal. The same path can convert microseconds for a sampler. At 8000 Hz a sample spans 125 microseconds.

#### Why the zero survived

Follow `operate` in the application. It calls `operand-stack` to try a pending operand on a provisional stack. Only after [`rpn-step`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispcalc/engine.lisp#L132) succeeds does `finish-operation` install the stack, clear the field and add a tape row. An arithmetic error returns control to the input with the old stack intact. An error that erased a typed operand would point first to this sequence in the application.

### System design

<a id="chapter-lispcalc-trust"></a>

#### Which language is on the line?

Type `(- 7 -3)` and `(-7 - 3)` separately in ordinary mode. The first gives 10. The second gives −10. [`expression-form`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispcalc/engine.lisp#L244) gives special treatment to a spaced leading plus or minus followed by numeric Lisp arguments. In the second example the infix parser treats the first minus as part of the calculation inside the parentheses.

[`calc-eval`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispcalc/engine.lisp#L256) disables evaluation by the Lisp reader, then deliberately evaluates a form. A numeric result check happens after evaluation. **Define key** uses that same route to install a function in the running image. Look at the label of a [`calc-button`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispcalc/lispcalc.lisp#L38). It gives a name and an argument count. [`define-calc-button`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispcalc/engine.lisp#L114) puts the live function behind the label. Installing another key with the same name replaces it even if the capitalization differs. An old tape row keeps its computed value. Repeating the formula with the replacement function can produce a different one.

Even a rejected result can have changed something outside the calculator. The stack recovery above has no way to undo that.

A tool that accepts formulas from an untrusted document would need a restricted arithmetic language and limits on expensive calculations. Put that decision at the input boundary. Changing the precision of the screen or adding a confirmation to one button would leave other callers of the evaluator unchanged.

### See also

[Display Arranger](#chapter-displays) · [Activity Monitor](#chapter-activity-monitor) · [LispAmp](#chapter-lispamp)

[Back to contents](#contents)

---

<a id="chapter-pixels"></a>

## 06 · What color is an invisible pixel?

> **Needs review.** Last checked against 2026-12-22 generix@2cc42c5. This preview uses different or uncommitted sources.

You're checking a tiny icon. One coral pixel sticks out into a field of turquoise. Further down, the icon fades into a checkerboard. Did the artist erase the colors there? Can you tell from a screenshot?

Let's make a specimen with a known answer. You'll be able to tell which of three views to trust when the same pixel looks different in all three.

<a id="chapter-pixels-tip"></a>

### Find the stray pixel

Open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L1619). Paste this as one line and click **Eval**. It builds a 24 × 18 image in memory and opens [Image Viewer & Pixel Loupe](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/image-studio/image-viewer.lisp#L266). The image has no file, so an empty **Directory Images** column and **File 0 / 0** are expected.

```lisp
(generix.image-studio:view-image (generix.image:make-generix-image 24 18 (loop for i below 432 append (append (if (or (< (mod i 24) 12) (= i 228)) '(240 96 72) '(32 192 192)) (list (nth (floor i 144) '(255 128 0))))) :name "Two inks"))
```

Give the viewer a wide window. If the Listener is taking half the space, you can close that spare Listener or enlarge the viewer. Look for **Two inks** on the right. Opening [`open-image-viewer`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/image-studio/image-viewer.lisp#L350) without an image gives you an empty viewer. Use the window with the specimen.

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

Picked colors also appear in the [Object Shelf](DESKTOP.md#chapter-presentations-shelf) while Recent is active. **Copy #HEX** keeps a single color entry there, including its alpha. The clipboard gets the six-digit form. [Pausing history](DESKTOP.md#chapter-clipboard-history) leaves the viewer’s own picks available. Press [`Super+Shift+V`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L456), type `#20C0C0` and choose **Inspect** on a match. Two colors with the same hex digits can have different alpha values. Check the channels before you pin one.

**Copy #HEX** gives the same six digits for all three turquoise samples. It replaces the clipboard contents. **Copied** means the desktop accepted the full string. If you see **Copy failed**, the readout still gives you the value to type by hand. For a comparison that preserves alpha, read the eight digits next to `#x`. **Splice #x** appends a reference like `(%obj 1)` to the Listener input. The number inside the parentheses is a lookup key for the eight-digit color value. Save any unfinished input before trying it. The toolbar's **Splice** acts on the whole [`generix-image`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/image-studio/presentations.lisp#L31). Try **Inspect** beside it. Look for the 24 × 18 dimensions and 1,728 bytes of pixel data, four per pixel.

To sample while panning, switch back with `e` and right-click a cell. Try the empty margin beside the image too. Neither a right click nor a left click in Pick mode adds a row there. Inside the transparent band both can pick a color. Watch for coordinates in the loupe to tell the difference.

Close the specimen with [`Super+q`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L781) while the viewer is focused. The picks belong to that window. Nothing in the exercise requires saving an image.

### Under the hood

<a id="chapter-pixels-address"></a>

#### Reconstruct the address

In the first expression, `i` counts pixels from zero across each row. The first 12 columns use `(240 96 72)`. There's one extra coral pixel at index 228. Divide by 24. The quotient gives row 9, the remainder gives column 12. Every 144 pixels the expression changes alpha. That's six complete rows.

[`make-generix-image`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/image-codec.lisp#L55) expects four bytes per pixel in red, green, blue, alpha order. It checks for exactly 1,728 bytes here. Our tip starts at byte 912. What would move it down one row without changing any colors? Change `228` to `252` and evaluate the opening expression again. You get a second window. The new tip should read `(12,10)` and `#x80F06048`. Add another 48 to the index and the tip disappears into the transparent band. Try finding it by the chip alone.

Now work backwards from a mouse position. The offline experiment in `tests/pixels.lisp` gives the real viewer a 320 × 224 viewport starting at (20, 10) in window content coordinates. At 8x the image occupies 192 × 144 units. Centering leaves 64 units on either side and 40 above and below. Its top left lands at (84, 50).

For the point (192, 126), subtract that origin, divide by 8 and round down. You land on (13, 9). Drag the picture 16 units right and 8 up, then return the pointer to the original point. Predict the new reading before trying this in the Listener.

```lisp
(list (floor (- 192 (+ 84 16)) 8) (floor (- 126 (- 50 8)) 8))
```

Expect `(11 10)`, back on coral. The test sends the press, captured motion and release to the widget, then checks the hover channels. Trace [`viewport-screen-to-image`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/ui-widgets.lisp#L2357) in [`generix/lisp/ui-widgets.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/ui-widgets.lisp). It returns a validity flag **and** coordinates clamped to the image. At x = 83 before the drag, the flag is false and the column is zero. A click here used to produce a plausible pick at column zero. The left eyedropper now consumes the press and returns before reading the clamped pixel. Right-click checks for a valid hover first. Drag a crop beyond the edge in Screenshot Studio and you'll find the other use for that zero. The crop can extend to the first column and stop there.

<a id="chapter-pixels-paint"></a>

#### Compare the three colors

Focus on the half-covered turquoise. In [`generix/lisp/image-codec.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/image-codec.lisp) the image supplies `32 192 192 128` through [`image-pixel-rgba`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/image-codec.lisp#L66). Follow those numbers into the two painters.

- [`vp-blit-image`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/ui-widgets.lisp#L2431) samples the nearest source pixels and blends them against alternating gray squares. In the test's 8x view the background at (13, 9) has 46 in each channel. The painted result is `#277777`.
- [`vp-draw-loupe`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/ui-widgets.lisp#L2525) samples a neighborhood extending four source pixels each way. It blends translucent cells against a uniform gray of 48. The opaque chip below the loupe and the big chip on the right both show the stored RGB, `#20C0C0`.

Reproduce the main view's red channel with `(ash (+ (* 32 128) (* 46 127) 127) -8)`. The answer is 39, hexadecimal 27. The last shift divides by 256 and discards the remainder. The test reads the actual painted word from a private canvas before the grid and highlight are drawn. At the same column in the zero-alpha band it reads `#2E2E2E`. That explains why a screen sampler and the viewer can give different answers even when both land squarely inside a cell.

### System design

<a id="chapter-pixels-handoff"></a>

#### Which value should cross the boundary?

Suppose you want to reuse the middle band's turquoise as a translucent line in another Generix app. The history holds a [`color-swatch`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/image-studio/presentations.lisp#L89). Ask that object for its three representations in the Listener.

```lisp
(let ((s (generix.image-studio:make-color-swatch 32 192 192 128))) (format nil "~A  #x~8,'0X  #x~8,'0X" (generix.image-studio:swatch-hex s) (generix.image-studio:swatch-argb32 s) (generix.image-studio:swatch-rgba32 s)))
```

Expect `#20C0C0  #x8020C0C0  #x20C0C080`. [`copy-swatch-hex`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/image-studio/presentations.lisp#L152) discards alpha. [`splice-swatch-color`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/image-studio/presentations.lisp#L166) puts alpha first. Canvas drawing takes RGBA with alpha last. Passing the spliced integer straight to an RGBA painter would change the red channel to 128 and the alpha to 192. Choose the conversion at the call site where you know what the receiving tool expects. **Motif Ramp** runs [`inspect-motif-ramp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/image-studio/presentations.lisp#L170), a worked example in [`generix/apps/image-studio/presentations.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/image-studio/presentations.lisp). It takes RGBA.

#### Who should remember a pick?

In [`generix/apps/image-studio/image-viewer.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/image-studio/image-viewer.lisp), [`view-image`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/image-studio/image-viewer.lisp#L332) opens the standalone viewer. Motion updates one reusable hover object. [`viewer-record-swatch`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/image-studio/image-viewer.lisp#L63) makes a fresh object on each pick and retains the last 24. If history saved references to the hover object, the entire comparison would change when you moved the pointer. If you step to a different file, the history survives and its rows carry coordinates without a source filename. Use separate windows when provenance matters.

The embedded [`make-image-viewer-panel`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/image-studio/image-viewer.lisp#L270) shares the viewport but wires a pick directly to clipboard copying. The same margin click that once added an unexpected history row in one window could overwrite your clipboard in another. Checking the position in the shared viewport protects both callers. Deciding how many old samples to keep still belongs to the standalone viewer.

There is a second boundary after a valid pick. Follow `copy-text-to-clipboard` in [`generix/apps/image-studio/presentations.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/image-studio/presentations.lisp). It delegates to [`copy-clipboard-text`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/hal-abi.lisp#L1091) in [`generix/lisp/hal-abi.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/hal-abi.lisp). The same check now serves Handbook examples and the [pull command](SYSTEM.md#chapter-transfer) in Epoch. The C backends return the number of UTF-8 bytes accepted. The Lisp framebuffer returns the stored string. What would a test for a true value alone tell you in Lisp? Even −1 and zero count as true.

The chapter test gives the viewer a private backend that accepts six bytes of `#20C0C0`. The hash sign makes seven, so the status must say **Copy failed**. Change the answer to seven and the same action succeeds. That still leaves the receiving application's paste behavior to check separately.

### See also

- [Measure without losing precision](#chapter-lispcalc)
- [Keep a generated image for comparison](#chapter-diffusion-studio-keep)

[Back to contents](#contents)

---

<a id="chapter-lispamp"></a>

## 07 · The meters move but the room is quiet

> **Needs review.** Last checked against 2026-12-22 generix@d8c12ad. This preview uses different or uncommitted sources.

Already playing a song? [Find it in Firefox](#chapter-lispamp-firefox) or [choose a player](#chapter-lispamp-player). To learn [LispAmp | Audio Deck](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/lispamp.lisp#L1046) offline, try its four-track demo. The clock runs, the meters move and the speakers stay silent.

<a id="chapter-lispamp-demo"></a>

### Open directly into the demo

![MOCK identifies the source. The deck is paused 2 minutes and 47 seconds into a simulated track.](../examples/figures/deck.png)

*Demo deck. MOCK identifies the source. The deck is paused 2 minutes and 47 seconds into a simulated track.*

Start with other decks closed. Open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L1619), paste this single line and click **Eval**. It opens a floating window with the demo already selected, paused at 2 minutes 47 seconds. Close the window when you're finished. While open, even a demo can take media keys meant for another player.

```lisp
(generix.lispamp:open-lispamp :backend (make-instance 'generix.lispamp:mock-audio-deck-backend :playing-p nil))
```

1. Check the top of the display for **Demo / LispAmp** and **PAUSED**. The first sleeve shows a sunset. Beside it, look for **Midnight on the Ring Road** by **Glass Meridian**. Click the big **02:47**. The clock changes to **-01:13**. The total stays at **04:00**. Click again to return to elapsed time.
2. Click **Tracks** or press `l`. In **Up next**, the first song is **Sprite DMA**. Click the crossed arrows beside Next. A lamp lights and **After the Last Train** moves to the top. Click again to undo the shuffle.
3. Click **Sprite DMA**. Playback starts. The new total is **03:07**. Choose **Recent** and click **Midnight on the Ring Road**. The Inspector shows an [`audio-track`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/protocol.lisp#L149) with the recorded position and duration. Leave **Log** alone during this exercise. It writes to a daily note, even for a demo.
4. Close **Tracks**. Click the meter to cycle through the twenty-band spectrum, waveform, stereo needles and off. Click once more to restore the spectrum. Move the volume slider. Click the speaker to mute, then press `m` to restore the level.
5. Press `s` to collapse the player to a strip. Click its tiny meter to switch it off and back on. The middle transport key toggles play and pause. Click the lambda at the left or press `s` again to expand. Click Pause, then Stop. The stop lamp lights and the demo returns to **00:00**.

Click the palette button or press `c` to cycle through **Classic**, **Amber**, **Ice**, **Cover**, **Phosphor** and **Crimson**. In **Cover**, try `n` and `p` to change tracks. Watch the display pick up a colour from each sleeve. Click the sleeve to open it in Image Viewer.

Reopen **Tracks** → **Recent**. With the [Workbench REPL](WORKBENCH.md#chapter-repl) input empty, middle-click **Sprite DMA**. Look for a quoted list with artist, title, album and `:seconds`. The 187 seconds come from the duration, even with the demo clock at zero. The text stays in the input until you use or clear it.

<a id="chapter-lispamp-dock"></a>

### Move the deck into Workbench

Open the [silent demo](#chapter-lispamp-demo) and leave it paused. Click **Dock in Workbench**, the small window inside a frame between the palette and shade buttons. It opens [Super-Workbench](WORKBENCH.md#chapter-workbench) on **LispAmp** → **Player**. You can also press `Ctrl+8` in Workbench and choose **Dock here**. Opening **Player** without a floating deck starts discovery.

1. Open **Tracks** and note the title and position. Click **Detach player** in the Workbench header. The whole player moves into its own window. The drawer stays open. You can leave it there and close Workbench.
2. Click the player's dock button to move it back. Switch to the Editor, then click **Now Playing** on the Front Panel. You should be back on **Player**. In a narrow pane the controls split into two rows. Hover over an icon to read its name.
3. **Remix** edits a deck scene. **Backdrop** opens the [desktop Shader Playground](WORKBENCH.md#chapter-shaders-preview). Each has its own draft. **Afterimage** opens the [patch editor](#chapter-afterimage) when installed.

In the large visualizer **Detach** moves the picture alone. **Detach player** moves the transport. **Dock** at the far right of the Workbench header moves the whole Workbench. Closing Workbench with the player still inside releases that deck and its monitor. Browser playback can continue.

<a id="chapter-lispamp-preferences"></a>

#### Studio bays and Preferences

In a tall Workbench pane (or a tall floating window), LispAmp caps the main faceplate height and fills the surplus space with modular studio bays, each toggleable from the gear button in the header or by pressing `,` (**Preferences**, `Esc` to close):

- **Studio Lower Deck** — keeps **Recent Tracks** (with quick **Log current**) and **Sources & Pinned Mixes** open below the player without opening the modal drawer.
- **Multi-Meter Rack** — runs the 20-band spectrum, phosphor oscilloscope, and dual analog L/R VU needles side by side. Click to cycle display colors or re-enable meters; right-click to open **Remix**.
- **Signal & PW Telemetry** — shows the active route (such as `FIREFOX | YTM | PW #54 | 48 kHz STEREO`), live L/R peak, bass and treble micro-gauges, and the current **BG EQ** state.
- **Keybind Reference** — displays a compact single-line keyboard and mouse shortcut bar along the bottom edge.
- **Background Bar EQ** *(off by default)* — keeps the PipeWire audio tap running when LispAmp is dormant behind another Workbench tab so the Front Panel **Now Playing** meter stays animated while you code.

All five toggles are stored via [`deck-pref`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/lispamp.lisp#L108) and [`set-deck-pref`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/lispamp.lisp#L119) in `generix/lispamp/preferences.sexp` under your XDG configuration directory. Opening **Tracks**, **Preferences**, or inline **Visuals** automatically yields the studio bays so compact panes and inline GLisp views keep full room.

<a id="chapter-lispamp-remix"></a>

### Make a visualizer follow the beat

Start playback in the [demo](#chapter-lispamp-demo) or your usual player. Click **Visuals** or press `g`. A larger picture opens below the transport. Use the arrows or `v` to choose a scene. Clicking the small meter still changes its own display.

| Scene | What to look for |
| --- | --- |
| Phosphor | Left and right samples draw a green trace. Older traces fade. |
| Terrain | Each ridge comes from a row of twenty spectrum readings. Look for a bass hit moving into the distance. |
| Afterburner | The previous frame twists outward behind the new pattern. |
| Grooves | Treble changes the spacing of the grooves. The beat changes the size of the record label. |
| Aurora | The two channels bend the ribbons separately. The cover supplies the colour. |

Try **Detach**, resize the new window and put the deck in **Shade**. The picture keeps moving. In the detached window, press `f` for fullscreen, `Esc` to return and **Dock** to put the picture back under the deck. **X** closes the picture and leaves the deck running. With the large view closed, `v` cycles the small meters again. When space is tight the floating player moves up to keep the controls above the Front Panel. Close the picture to return it to its original position. Moving the window yourself keeps your new position.

<a id="chapter-lispamp-patches"></a>

#### Play an Afterimage patch

With Afterimage loaded, choose **Visuals** → **Corona**. Below the picture, drag the **Radius** slider a little to the right. The ring grows and still follows the signal. Click the control name to step through **Glow**, **Warp** and **Hue**. Returning a slider to the centre removes that adjustment. **Reset** removes all the adjustments. Changing scenes also clears them. They stay out of the saved patch and the Remix draft.

Choose **Patches** to cycle through your saved patches and four examples. The **Preset** label marks Nightshift, Prismatica, Reflections and Corona. Choose **Prismatica**. The Media input reads the cover displayed by the player. Change tracks in the demo and watch the folds pick up the new artwork. A track without a cover uses a test card.

Choose **Edit** on an Afterimage scene to open an independent [patch editor](#chapter-afterimage-player). After saving your changes, use **Connect** → **Play saved in LispAmp** to replace the running scene. The player supplies audio to the patch through its existing monitor. Selecting another scene releases the patch. In an embedded player the picture uses the space below the transport.

#### Remix Phosphor

1. Right-click the large **Phosphor** picture or choose **Edit**. Workbench opens **LispAmp** → **Remix**. The left pane holds the GLisp source. The preview on the right follows the same audio as the deck. Your [desktop shader](WORKBENCH.md#chapter-shaders-preview) has a separate buffer.
2. Right-click the **zoom** slider or click **Bass** beside it. Choose **Beat**. Lower **Smooth** for a sharper kick. Raise **Gain** for a bigger excursion. **Manual** disconnects the signal. **Done** closes the controls while keeping your change.
3. Change the green beam colour in the final `vec3` to `(vec3 1.8 0.65 0.08)`. Press `Ctrl+Enter` or **Compile**. Look for an amber trace. **GLSL** toggles the generated source. A failed compile leaves the previous preview running. Correct the code and compile again.
4. Give the preset a new name such as **Amber pulse** and click **Save**. The deck selects it. Return to the deck and press `v` to cycle through the built-ins and saved scenes. Reopen LispAmp to check that the new preset persists.

**Reset** restores the starting parameter settings. **Load deck** replaces the draft with the selected scene from the most recently opened deck. Save a draft you want to keep first. When editing a saved preset, saving under its existing name updates it. Use a different name to keep both versions. The built-ins stay intact.

<a id="chapter-lispamp-player"></a>

### Follow a real player

For ordinary use, open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376) and enter `>open-lispamp`. Expect player discovery, possible artwork fetching and a PipeWire monitor during playback. If another application is already playing, check the source and title before touching any controls. A source switch changes what the deck follows. The previous player can keep playing.

Click the source name above the song, or open **Tracks** → **Sources**. A check mark identifies the selection.

- **YouTube Music / Nyxt** follows YouTube Music in Nyxt. **Open YTM in Nyxt** can start a browser and use your session. Clicking the heart changes **Like** on your account. **Up next** shows the queue rows Nyxt can see.
- **Firefox / MPRIS** follows the media session a player shares with the desktop. If several players are active, the first reporting **Playing** wins. Pause the others in their own windows if the deck keeps following the wrong one. Try **Show player** to bring the selected player forward.
- **Registered external sources** (such as [Generix Tube](#chapter-generix-tube), wired via [`register-audio-source`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/protocol.lisp#L108)) appear automatically in **Sources**. When an external source implements [`deck-video-actions`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/protocol.lisp#L84), LispAmp displays a compact **VIDEO** control strip right below the faceplate (`-10s`, `+10s`, **Theater**, **Pop Out** / **Dock**, **Full**, **CC**, **Show Tube**) alongside full seek, volume, mute, repeat ([`deck-supports-repeat-p`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/protocol.lisp#L98)), and **Show player** ([`deck-can-focus-surface-p`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/protocol.lisp#L91)) controls.
- **Local demo** returns to the silent source. Its likes and queue changes stay local.

In **Tracks** → **Pinned**, type a search and press Enter to open the results in Nyxt. To keep a link for this session, paste a YouTube Music URL and click **Pin URL**. A pinned mix is an [`audio-bookmark`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/protocol.lisp#L150). Clicking one opens it in Nyxt, even from the demo. If you want to keep a record of a song, **Log** beside a row in **Recent** or **Up next** appends that song to today's note without starting it. The **Log** at the top records the current track.

<a id="chapter-lispamp-firefox"></a>

#### Play YouTube Music in Firefox

1. Start a song at `music.youtube.com` in Firefox. Opening the site alone may leave the browser without a media session.
2. Open LispAmp. Look for **YouTube Music / Firefox** above the title, shortened to **YTM / Firefox** in a narrow pane. With no YouTube Music address in the media data, the label reads **MPRIS / Firefox**. The Firefox extension is optional.
3. If the deck was already open and empty, return focus to it to try discovery again. A Nyxt player takes priority on opening, even when paused. Click the source name and choose **Firefox / MPRIS** to switch. A manual choice stays in effect when you return to the window.
4. Check the title before pressing Space to play or pause. Firefox chooses the active tab. If you have the optional Generix Bridge Firefox extension (`v1.3.0+`, see [Firefox Modeline](#chapter-firefox)) installed and a `music.youtube.com` tab open, [`deck-like-available-p`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/protocol.lisp#L79) enables the heart **Like** button right on the LispAmp faceplate to read and toggle your YouTube Music Like state; without the extension, **Like** stays hidden and you use the Firefox tab for likes and queue changes. The player dims controls it knows the session cannot use. With no duration, the total reads **--:--** and the clock stays on elapsed time.

If you see **No MPRIS player available**, check that Firefox is sharing playback with the desktop and that `playerctl` or `busctl` is available in the same user session.

If the title and clock advance but you hear nothing, check the player's own volume, then [follow its stream to the output](#chapter-hardware-rack-audio). If you can hear music but the spectrum stays flat, expand the deck, check that visualization is on and look for **PipeWire monitor unavailable** or **PipeWire monitor ended**. The player and the meter have separate connections.

### Under the hood

#### Test discovery without a browser

Predict what happens when the first player query comes back empty. Run this in the Listener.

```lisp
(getf (generix.lispamp:lispamp-package-self-check) :ok)
```

Expect `T`. The [`lispamp-package-self-check`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/lispamp.lisp#L1133) function supplies an empty reply for `playerctl` and a simulated Firefox player for `busctl`. It also checks the five GLisp programs and their mappings, verifies the bitmap rows and decodes the four demo sleeves. You can run this check with neither player tool installed. Only the [playback exercise](#chapter-lispamp-firefox) checks your browser connection.

<a id="chapter-lispamp-stereo"></a>

#### Make two loud channels cancel

At 48 kHz, 512 samples per channel span about 10.67 milliseconds. Check `512*1000/48000` in [LispCalc](#chapter-lispcalc). The analyzer expects those samples in a single array, left then right, repeated 512 times. Try the following Listener line. It sends nothing to the speakers.

```lisp
(let ((s (make-array 1024 :element-type 'single-float)) (a (generix.lispamp:make-analyzer))) (dotimes (i 512) (let ((x (if (evenp i) 0.5f0 -0.5f0))) (setf (aref s (* 2 i)) x (aref s (1+ (* 2 i))) (- x)))) (generix.lispamp:analyze-frame a s) (list (subseq (generix.lispamp:analyzer-levels a) 0 4) (reduce #'max (generix.lispamp:analyzer-bins a))))
```

The first four readings are all **0.5**. They're the left and right peaks followed by each channel's root mean square level, a measure of signal strength. The largest frequency bin reads **0**. Look at [`analyze-frame`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/fft.lisp#L91) in [`generix/apps/lispamp/fft.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/fft.lisp). The code computes those four readings separately but averages left and right before analyzing the spectrum. Every pair adds to zero.

Change `(- x)` to `x` and `(evenp i)` to `(evenp (floor i 8))`. Both channels now agree, alternating sign every eight samples. The meter readings stay the same. The largest bin rises above zero. Each full cycle takes 16 samples, giving a 3000 Hz fundamental and 32 cycles in the analysis window. Look for the peak at bin 32.

#### Give your shader a slider

Try adding `(spark :float :default 0.5 :min 0.0 :max 1.0)` inside the uniform list in Phosphor. Replace the final use of `beam` with `(* beam spark)`. Compile and map **spark** to **Treble**. The slider sets the resting value. The signal moves it toward the upper bound. Mapping **Album** to a colour moves each channel toward the corresponding component of the cover accent. With no cover, the deck supplies a teal accent.

The editor supports float, int, bool and two-, three- or four-component floating-point vectors. Three special sampler names supply images. Use `trace` for the stereo display, `ridges` for the spectrum history or `feedback` for the last frame. See the source examples in [`generix/apps/lispamp/scenes.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/scenes.lisp) and the input preparation in [`generix/apps/lispamp/visualizer.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/visualizer.lisp).

### System design

#### How does one set of buttons fit two windows?

Look at [`generix/apps/lispamp/buttons.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/buttons.lisp). Each icon has sixteen rows. In each row the high bit is the leftmost pixel. The renderer draws runs of set bits in the current ink. The same Play shape can appear dimmed, raised or lit. [`generix/apps/lispamp/faceplate.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/faceplate.lisp) places those buttons in one or two rows according to the space available. The layout keeps the same player objects when a window changes size.

The demo uses a separate bitmap sheet. [`generix/apps/lispamp/artwork.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/artwork.lisp) cuts a square from it for each song. Ordinary cover photos can use smooth scaling. The pixel sleeves keep their hard edges. The spectrum in [`generix/apps/lispamp/meters.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/meters.lisp) is drawn from the latest analyzer readings.

#### What changes when you save?

The editor in [`generix/apps/lispamp/remix.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/remix.lisp) compiles each candidate in a private shader registry. The deck and editor share one analyzer and keep separate images. A saved preset stores the shader text, slider values, sources, gain and smoothing in `generix/lispamp/visualizers.sexp` under your XDG configuration directory. Audio samples and artwork stay out of the file. To remove all custom scenes, close the deck and editor, move that file aside, then reopen the deck. Restore the file with the deck closed to recover them.

The exercise in [`generix/tests/test-lispamp.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/tests/test-lispamp.lisp) uses a temporary preset file and a silent player. It compiles a broken edit, checks that the preview survives, then saves a corrected version and checks the mapping again after reading the file.

The slider below the picture adds an offset to a live floating-point control after its audio mapping runs. The value stays within the control's range. For a patch containing other instruments, the player needs Afterimage's list of exposed controls. With an older bridge that cannot supply the list, the patch can still play without those sliders. The exercise in [`generix/tests/test-afterimage.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/tests/test-afterimage.lisp) checks that private knobs stay private.

#### How does the deck find Firefox?

The player interface lives in [`generix/apps/lispamp/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/protocol.lisp). The MPRIS adapter in [`generix/apps/lispamp/backends.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/backends.lisp) asks `playerctl` for all players. If that returns no usable rows, it asks `busctl` to list names on the user's D-Bus session. It reads the player properties of running MPRIS services. The selected service name directs subsequent controls to the same instance. An absolute seek also needs the track identifier, and the position goes over the bus in microseconds. The adapter reads the site label from the media URL. It never needs a list of open tabs. A missing shuffle property disables the switch. A value of false leaves it usable and unlit.

For browser MPRIS sessions, volume changes route through the browser's PipeWire `Stream/Output/Audio` node (`pw-dump` and `wpctl`, matched by D-Bus process ID and stream metadata) rather than the browser's MPRIS `Volume` property. Web players such as YouTube Music periodically rewrite their `<video>` volume back to 100% after a browser MPRIS change, whereas PipeWire stream attenuation stays in effect and stays in step with [Hardware Rack](#chapter-hardware-rack-audio). Native desktop MPRIS players continue to use MPRIS `Volume`, and browsers fall back to MPRIS `Volume` when PipeWire is unavailable.

<a id="chapter-lispamp-signal"></a>

#### Which signal is on the screen?

[`deck-poll-state`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/protocol.lisp#L37) gets track information. A separate part of the deck needs actual samples. On the demo, `animate-deck` feeds [`mock-excitation`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/fft.lisp#L137) straight into the analyzer. On a real source, `sync-monitor` in [`generix/apps/lispamp/lispamp.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/lispamp.lisp) starts one PipeWire tap during playback when a meter, expanded view, detached view or active editor needs samples. The strip shows a small spectrum while the meters are enabled. Click that spectrum to turn it off. A detached picture or open preview can still need the tap. Pausing playback releases it.

Automatic targeting can look for a browser stream. For a non-browser MPRIS player the deck can monitor the output mix instead. Other applications can move the meters. If a faithful per-player spectrum matters, expose the selected audio target next to the source name and handle ambiguous matches in the monitor code. Changing the frequency calculation would leave the wrong audio flowing into it.

#### Which player gets a media key?

With the stock LispAmp handler, [`media-play-pause`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L643) toggles playback and [`media-pause`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L649) requests a pause. In the demo, [`media-stop`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L655) also rewinds, while [`media-next`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L661) and [`media-prev`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L667) move between tracks. Follow `active-deck` in the deck source. It checks for a floating deck first, then an embedded player. In [`generix/apps/lispamp/workspace.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/workspace.lisp), docking transfers the original widgets. The track, monitor and playback backend stay with the player. A hidden deck can still accept media keys. A meter hidden behind another mode no longer needs the monitor. Keyboard focus doesn't enter that search. The deck's current [`audio-source`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/protocol.lisp#L151) determines which backend receives the action. If you have two decks open, use the controls in the one showing the right title.

Try explaining how a song title reaches the Front Panel. In the stock setup, a [`now-playing-widget`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/bar-widgets.lisp#L720) can call [`lispamp-now-playing-snapshot`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/lispamp.lisp#L1097). The deck supplies the title, artist, playing flag, current `:position` and `:duration` (driving the micro progress hairline), and a copy of its level readings. Making this snapshot sends no request to the music player. The widget can show you the last sample while the deck waits for the next one. By default, hiding the embedded deck behind another Workbench mode stops the PipeWire monitor to stay zero-cost; toggling **Background Bar EQ** in Preferences keeps the tap running while hidden so the top-bar EQ stays live.

Click the body of **Now Playing** away from the transport buttons. The stock callback [`focus-or-open-lispamp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/lispamp.lisp#L1109) follows that deck to its Activity. With no deck it can open the default backend, so start the [silent demo](#chapter-lispamp-demo) first if you're practicing.

The controls have their own timing problem. [`request-deck`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/lispamp/lispamp.lisp#L738) serializes real player jobs and keeps only the latest unsent volume or seek value of each kind. When a request completes, `publish-reply` checks whether its backend still owns the display. Switching sources clears pending actions, but an operation already sent can still affect the previous player. If you're leaving one track for another, pause the first and verify its state before switching.

### See also

[Generix Tube](#chapter-generix-tube) · [Afterimage](#chapter-afterimage) · [Hardware Rack](#chapter-hardware-rack) · [Activity Monitor](#chapter-activity-monitor) · [LispCalc](#chapter-lispcalc)

[Back to contents](#contents)

---

<a id="chapter-afterimage"></a>

## 08 · Make the kick open a ring

> **Needs review.** Last checked against 2026-12-23 generix@d66daaa. This preview uses different or uncommitted sources.

Choose **Applications → Afterimage** or press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376) and run [`open-afterimage`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/afterimage.lisp#L568). The picture starts moving on a silent drum loop at 108 beats per minute. You can use [Afterimage](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/afterimage.lisp#L564) without a music player.

### Make a picture with four clicks

Click **New**. If you have unsaved changes, save them or click **New** again to discard them. Only Output remains on the canvas. Choose **Modules** and use **Find** for each of these cards.

1. Click **Plasma**. Its square output goes straight to **Output**.
2. Click **Kaleidoscope**. The folds now move with the plasma.
3. Click **Particles**. The stars take over the screen. The first branch stays on the canvas.
4. Click **Screen**. Follow the two cables. The folded picture enters A and the particles enter B. Open **Controls** and move **amount** to fade the stars.

Click **Kaleido1**. The knobs now belong to the kaleidoscope. Select **Show** to send that branch to Output by itself. Click **Screen1** and **Show** to restore the mix. Try connecting a **Sine** signal to **amount**. Round sockets carry signals and square sockets carry pictures. You can click an image input twice to unplug it. An unplugged input supplies a dark background.

Select a picture before adding an effect to insert it on that branch. Remove an effect to reconnect what fed it. **Arrange** lines up the branches. In **Modules**, cycle **All modules** to narrow the search to generators, transforms, effects, blends or signals. Hover over a picture card to animate that example on a GPU. The cards use a sample picture so you can compare effects before committing.

#### Take a picture apart

Open **Cathedral** in the gallery. Select **Prism** and choose **Edit GLisp**. The expression `(input (+ q (vec2 0.2 0.3) offset))` looks up the upstream picture at a folded coordinate. Change `0.2` to `0.6` and press **Ctrl+Enter**. Only this branch changes. A second picture can be sampled with `(layer uv)`. Adding a float uniform creates a knob and a signal socket. Compile or undo text edits before switching the editor to another picture.

Try **Glasshouse** for a kick-driven bloom, **Parallax** for a two-layer tunnel and **Solarwind** for a trail made from the previous frame. Select **Factory** to return to Corona.


### Turn a saved picture into an instrument

1. Open **Reflections** in **Patches**. It mixes two instruments through Screen and sends the result into Feedback. Double-click **Iris** or select it and press Enter. Follow the path at the top of the window. You are inside a copy of Corona.
2. In **GLisp**, change `(petals 5.0)` to `(petals 9.0)`. Press **Ctrl+Enter**, then **Up**. Only Iris has nine petals. Undo on the canvas rolls back the entire visit. To return without applying an edit, choose **Discard inside** and confirm with a second click.
3. Click Iris, then **Controls**. Pick **radius** beside **Knob**. Type `Size` beside it and click **Label**. Size is the same control with a new name. **Hide** takes it off the front of the instrument. **Expose** brings it back. Unplug a control before hiding it.
4. Save the patch under a new name. Click **New**, then **Parts**. Drag the saved patch onto the canvas twice. Each copy follows the same audio input with its own oscillators, envelopes and knobs. The first four controls of a new part are exposed. Choose more in **Controls** if needed.

Saving from inside a part applies your edits up to the outermost level and writes the entire patch under the name at the top. It leaves the original part file alone. Changing or moving that file later leaves both copies intact.

#### Make a two-input effect

Open **Reflections** again. Select **Light** (Screen) and Shift-click **Echo** (Feedback). Click **Group** above the canvas. The two image cables now enter a single module. Double-click it to see Screen and Feedback connected to two input pictures. While you work inside, each input uses the outer control values from the moment you opened the part. Press **Backspace** on the canvas to go up.

A group can receive two outside pictures and must have one picture leaving it. Blend two outputs first if needed. Select **Output** and click **Group** to wrap the entire patch, signals included.

#### Make a loop

Open **Loopback**. Click **Mod** to reveal signal parameter sockets. **Spin** feeds **Past**, a Delay. Past changes the rate of Spin. Select Spin, lower **Depth** towards zero and watch its wave become regular. Drag to the other side of zero to reverse the modulation. Double-click the rate socket to recover the hand setting.

**Feedback** mixes a new picture with a rotated, scaled copy of the preceding output. Reduce **decay** for a shorter trail. **Previous** gives you the preceding output alone. Try sending Previous through a transform and into one side of a blend. **Clear** resets picture history to black. All parts in the patch see the same previous output.

### Patch the ring by hand

1. In **Cables**, follow the line from **Kick** to **Punch** and then to **radius** on the GLisp module. Kick catches the hit. Punch holds the ring open after the hit.
2. Drag the right socket of **Wave** to **radius**. The ring now breathes slowly across several beats. The **Signal** button below the picture changes to **Wave** as well.
3. Click **radius** twice to unplug it. The ring holds its base radius. Click the output of **Punch**, then click **radius** to restore the pulse. Either end can come first. **Esc** cancels a pending cable.
4. Click the body of **Punch**. Drag **Release s** below the canvas to the left. Watch the ring close sooner as you drag. Release the slider, then open **Patch**. The last number in the envelope form has changed. Return to **Cables** and click **Undo** to recover the previous release time.

A socket on the left accepts one cable. A socket on the right can feed several inputs. A processor needs its inputs to run, so drop a new cable onto an occupied input to replace it. Try connecting Punch back into Kick. The message reports a cycle and the old patch keeps playing.

#### Build a second pulse

Select **Kick**. Click **+ Modules** above the canvas or press **A** with the canvas focused. Type `attack` in **Find**. Drag the **Envelope** card onto an empty spot. Clicking a card or pressing Enter places it for you. Use the arrows beside the count or the mouse wheel for more cards. The little graphs illustrate the response to a test signal. The traces on the canvas follow your input.

Hover over the cable from Kick to the new module. The value next to the source name shows how much signal is reaching the envelope. The far end of a dragged cable snaps to a nearby compatible socket. The new envelope takes Kick as its input. Connect its output to **glow**. Click the new envelope. Attack and release appear together below the patch. Shorten its release and compare the brief flash with the longer expansion driven by Punch. To remove the new envelope, reconnect **High** to **glow**, select the envelope and click **Remove**.

Drag a module to move it. Drag empty space to pan. Zoom with the wheel or the **+** and **-** buttons. **Fit** brings every module into view. **Arrange** restores the default layout. Use **Undo** and **Redo** to step through canvas edits. Click **Factory** to start the next exercise with Corona.

### Change the shape while the beat continues

1. Watch **Kick** and **Punch** in **Signals**. They jump together. Kick falls quickly while Punch lingers. The radius of the ring follows Punch.
2. Click **GLisp**. Change `(petals 5.0)` to `(petals 8.0)` and press **Ctrl+Enter**. Count the lobes while the ring is open. Try leaving out a closing parenthesis and compiling again. The message at the bottom tells you what went wrong. The last working picture keeps playing. Restore the parenthesis before continuing.
3. Switch to **Patch**. Find `(:envelope :punch :kick 0.004 0.36)`. The last two numbers are attack and release in seconds. Change `0.36` to `0.08`, compile, then return to **Signals**. The ring should close more quickly.
4. Click **Controls** below the picture. In the **radius** row, cycle the **Signal** button to **Wave**. Right-click cycles backwards. Watch the radius breathe slowly across several kicks. **Base** sets its resting size. **Depth** determines how far the signal moves it. Try dragging Depth left of centre to make the ring contract. **Live** shows the value the shader receives. Select **Manual** to use Base alone.
5. Enter a new name such as `Eight` beside **New** at the top and click **Save**. Save compiles both editors first. **Factory** restores the five-lobed Corona. Click **Gallery**, search for `Eight` and click your thumbnail to bring back the edit.

#### Compare pictures

In **Patches**, try **Loom**, **Meridian**, **Embers**, **Kepler** and **Prism**. Each uses the Corona signal chain with different GLisp. Can you see where the kick lands in each picture?

Loading a different patch over an edited draft asks for another click. Save first to keep your changes. A saved patch can share a name with a factory patch. Check the **Saved** label. Saving the file you loaded replaces it. Choosing another existing name asks before replacing that file. Closing a window discards unsaved edits.

### Perform a patch

Open **Nightshift** in **Patches**. You arrive on **Perform**. The eight bars under Orbit play in order. Draw a new height for each step. Right-click a step to return it to the middle. Move **Folds** to change the symmetry, then **Drift** to spin the trail. Click the **0** beside a macro to return to centre. The little green meters show what the patch receives.

#### Move between two looks

1. Open **Factory**, then **Perform**. Click **Store A**. The star on the button means you have stored this side.
2. Move **hue** and **radius** under **Controls**. Click **Store B**.
3. Play the slider between **A** and **B**, or click either letter. The fader moves the base of each control. The kick continues to open the ring at both ends.
4. Cycle the button at the right of **Morph** to **Sweep**. Watch the marker travel from A to B and back. **Use Base** takes you back to the manual settings under Output.

To store a different look, click **Use Base**, edit the base sliders and store that side again. Both snapshots use the current signal cables and depths. An empty side uses the base sliders.

#### Give one gesture several effects

Select **Macro 1**. Click the name **radius** under Output, then **hue**. Drag the macro. Both knobs move together. Choose hue beside **Rename** and move **Amount** left of centre. Now dragging the macro to the right opens the ring and shifts the colour in the opposite direction. An amount of 0.25 takes the control a quarter of its range from the centre to one end of the macro. Type a name and choose **Rename**.

A highlighted knob name belongs to the selected macro. Click it to remove that assignment. The target button beside **Rename** also reaches knobs on other modules. Cycle to one and click **Link**. Select **Morph** or a macro to draw its eight steps. **Ramp** draws a rising pattern and starts it. **Flat** centres all eight values. Drawing changes the selected lane to **Steps**. Dragging its fader takes it back to **Hand**.

Choose **Tempo** for a regular clock. Tap **Tap** in time or move the BPM slider. At 108 BPM an eight-beat pattern takes about 4.4 seconds. The beat count sets the duration of the whole pattern. **Restart** returns to the first step. Cycle **Tempo** to **Kick** for one beat per hit instead. A new hit crosses 0.4 after falling below 0.15. **Tap** returns to the regular clock.

Save as usual. Snapshots, assignments, step patterns and tempo travel with the patch, even when you load it as a part.

### Put the picture on another screen

Choose **Projector** in **Perform**. The picture opens in a separate window. With a second display connected, the projector prefers a different display from the editor. In that window, press **M** to move to the next screen, **F** for fullscreen and **Escape** to leave fullscreen. **Space** pauses and resumes the patch. **Full** opens the projector directly in fullscreen.

The editor and projector share a single 16 by 9 output. Black bars preserve its proportions. Keep editing in the first window. Closing the projector leaves the patch and any recording running. Closing the editor also closes its projector.

#### Keep a performance

Files go under `~/Videos/Afterimage/` with a patch name and timestamp.

| Button | Result |
| --- | --- |
| **Still** | A PNG of the picture without the desktop or editor |
| **Record** | A silent MP4 of the clean output, normally 1280 by 720 at 30 frames per second |
| **Stop REC** | Finish the file and show its location |
| **Export** | The last working GLisp program, its GLSL ES 3.00 fragment shader and a table of live uniforms in a separate S-expression file |

Recording requires FFmpeg with the libx264 encoder. The CPU renderer uses a smaller picture. Pause holds the recording clock. A slow encoder can skip intermediate pictures. The recorder receives picture data only. To reopen an editable patch with cables and automation, use **Save**.

<a id="chapter-afterimage-player"></a>

### Play a patch in LispAmp

1. With [LispAmp](#chapter-lispamp-dock) open, click **Visuals** and use **Patches** until you see **Preset / Prismatica**. The current album cover fills the Media input. The folds turn slowly. Listen for the kick as the colours separate. With no artwork, you get a test card.
2. Choose **Edit** in the large visualizer. The patch opens in a new Afterimage window with a copy of the current cover. The player can change tracks while you edit this copy.
3. In **Controls**, turn up **amount** for Split. Give the patch a new name and **Save**. In **Connect**, choose **Play saved in LispAmp**. The player loads the saved version and uses its own track artwork and audio. Save and send again after further changes.

LispAmp cycles through saved files and four built-in examples. **Nightshift** includes its performance. **Reflections** includes its instruments. **Corona** opens the single-shader ring directly. Use the [slider under the picture](#chapter-lispamp-patches) to change the radius for this performance. Choose **Edit** to change the number of petals in the shader. A saved copy with a factory name appears as **Afterimage / …**. Each deck has independent signal and picture history.

<a id="chapter-afterimage-conductor"></a>

### Play a colour from the Shelf

Use [Conductor](#chapter-conductor-sample) to try a sample first. These steps need a desktop with the Object Shelf.

1. Open **Corona** and choose **Connect**. The first row reads **Target** and **Hue**. Click the knob name to cycle forwards or right-click to go back. A part offers only its exposed knobs.
2. Choose **Conductor**. The board opens for this window and knob, even if you have two copies of Corona open. Opening the board leaves a new rule disarmed.
3. Arm **Play a Color** in Conductor and pin a colour swatch to the Object Shelf. Watch the ring change colour. Pin another swatch. Hue glides the shorter way around the colour wheel.
4. Return to the editor from Conductor. **Cables** selects the module and **Controls** shows the live value. A vertical mark beside the meter and **Driven** in Connect identify the override. Stop the rule to let the current base, cables and performance take over again.

You can keep editing and saving the patch during a drive. The saved knob, signal connections and undo history stay independent of the drive. Pausing the audio loop still lets you play colours. Closing the window, loading a patch or going inside a part retires the old targets. Choose the new target before arming again.

<a id="chapter-afterimage-board-instruments"></a>

### Reuse a picture on a Conductor board

To keep the picture with a [Conductor board](#chapter-conductor-copies), add an **Instrument** and choose a saved patch or a preset. Each instance gets its own copy. Moving the source file later leaves the board intact. A second copy can have different controls and GLisp.

1. Try **Corona**. Double-click the instrument to open its Afterimage editor. Look for **Instrument copy** above the tabs. Another Corona window can keep playing while you edit this one.
2. Click **GLisp** and change `(petals 5.0)` to `(petals 9.0)`. Choose **Apply to board**. Afterimage checks the GLisp and signal graph together before sending the picture back. A compile error leaves your draft and the last working picture in place.
3. To check the board without applying an edit, choose **Back to board**. Reopen the same instrument to continue editing. **Save** in Afterimage writes a patch file. Choose a new name to keep both versions. Save the board in Conductor to keep its embedded copy.

Try **Reflections** and open **Iris** inside it. While you work there, the parent's knobs and preview are unavailable to the board. **Up** returns to the parent. **Apply to board** finishes the inner edits and sends the whole instrument in one step. Use **Hide** and **Expose** on a part before applying to choose which of its controls reach the board.

Stopping a drive releases its controls. Detaching the instrument leaves the editor and its drafts open. Loading another picture in the editor ends the link, even if it has the same name.

<a id="chapter-afterimage-beacon"></a>

#### Light a build signal

In [Build Bell](#chapter-conductor-build-bell), double-click **Beacon**. The **Success** and **Failure** knobs light a green check and a red cross. Both start at zero, with a blue dot in the centre. In **Cables**, follow the **Breath** oscillator to **Halo**. Turn down its depth for a steadier light. Choose **Apply to board** while the board is stopped to keep the change in this copy.

When a pulse ends, Afterimage releases the driven knob to its own settings. Leave both base values at zero to return to the dot. You can edit the shapes and colours on the **GLisp** tab.

<a id="chapter-afterimage-iris"></a>

#### Open a camera shutter

In [Photo Finish](#chapter-conductor-photo-finish), double-click **Iris** while stopped. Turn **Expose** from zero to one. A ring of blades opens onto a sunset. Adjust **Warmth** to change the sky and the film edges. Follow **Breeze** to **Drift** in **Cables** to see how the hills move. Return **Expose** to zero and choose **Apply to board**. The next picture arrival will open the shutter and the end of the pulse will close it again.

The **GLisp** tab holds the whole scene. Only the pulse reaches the shutter. The name and contents of the incoming file stay outside the instrument.

<a id="chapter-afterimage-media"></a>

### Draw through the kaleidoscope

Open **Connect**, choose **Prismatica**, then **Blank pad**. Pick a brush colour. Draw one short stroke away from the centre of the black pad and watch the copies go around. Right-drag to erase or choose **Undo stroke** for the last change. Tap **Hit** to separate the colours for a moment.

- **Refresh** puts up to five recent Object Shelf swatches beside the brushes. Choose a swatch and press **Tint**. Select Ink on the canvas and inspect the red, green and blue controls. You can wire signals to them. The colour travels with the patch.
- **Pin PNG** writes a picture to `~/Videos/Afterimage/` and pins the file on the Shelf. **Shelf image** cycles through recent and pinned image files. Try feeding the folded picture through the same lens again.
- Paste a local path beside **File**. **Open image** accepts PNG, BMP, PPM and PGM. JPEG and WebP use the desktop image decoder. **Loop movie** plays local MP4, MOV, MKV, WebM, AVI or GIF pictures without sound. Movie playback and camera capture need FFmpeg.
- Enter the device path, usually `/dev/video0`, then choose **Start camera** to use a V4L2 camera. **Stop video** stays beside Output as you change tabs. Stopping or pausing closes the input and holds its last frame. **Run** leaves it closed. **Clear media** restores the test card and clears the feedback history.

If the desktop predates the Object Shelf, use the standalone Afterimage **0.7.1** package. Pick a brush colour for **Tint**. **Save PNG** writes the picture to the same directory and **Use PNG** feeds the last picture saved here back into this window.

All Media modules in a window share its input. Sending an image to a patch without Media adds a generator. The patch saves the cables. It leaves out the file name, device, drawing and captured frames. Keep a PNG for a picture you want to reuse.

<a id="chapter-afterimage-desktop"></a>

### Send a scene to the desktop

Try **Cathedral** in the gallery. In **Connect** choose **Set backdrop**. Choose **Set screensaver** to send the picture to [Screensaver](#chapter-screensaver) as well. Each **Restore** button returns to that destination's previous choice. If you switch to a different scene elsewhere, Restore leaves the new choice alone.

A desktop scene runs its own clock. Direct sine connections keep moving. Other knobs, including audio and macro contributions, hold their values from the moment you set it. Feedback reads black. A Media input needs **Projector** instead. Closing the editor leaves the scene available without an audio monitor. **Set** replaces the saved copy for that destination in `generix/afterimage/scenes/` under the XDG configuration directory. Settings remembers the selected name. Afterimage registers the two scene files when loaded.

### Follow music in Firefox

Play a song in Firefox, then select **Firefox**. The monitor prefers a running Firefox output labelled YouTube Music. It leaves playback and volume alone. When the player creates a new stream, click **Firefox** again to reconnect.

**Output mix** follows everything on the default playback sink, including other applications. **Loop** switches back to the silent reference. **Pause / Run** stops or restarts analysis and animation in this window. It leaves the player running. Close the window to release the monitor.

To follow one other player, open **Connect**, type part of the playing app, stream or track name beside **Playing app**, then click **Listen**. For example, try `ThorTracker` or `PatchCart` when that app is sending audio to PipeWire. If several streams match, give a longer name. **Loop** disconnects.

### Address a single knob from Lisp

On the desktop UI thread, [`live-targets`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L98) returns one property list for each exposed control in each open Afterimage editor. Corona offers `:patch "Corona"`, `:id :hue` and `:label "Hue"`. Use `:window-id` to distinguish copies. Keep the chosen `:handle` while driving. Each lookup gives a fresh handle, and only the one that acquired the knob can change or release it.

Call [`drive-live-target`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L165) with the handle, a value from 0 to 1 and optionally `:glide-ms` from 0 to 3000. The default is 250 milliseconds. Afterimage maps the value to `:min` through `:max`. A failed drive returns `nil` and a reason. Use [`release-live-target`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L198) on stop. [`reveal-live-target`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L233) follows the handle to its editor and preserves pending source edits.

For a live meter, call [`live-target-level`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L128) with the driving handle. It reads the current position from 0 to 1, including the intermediate values of a glide. Reading the meter leaves the clock alone. Zero is a valid position. An idle, released or stale handle returns `nil`, as does a different handle for the same knob.

Use [`live-target-valid-p`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L124) before reusing a handle. Recompiling a patch keeps compatible controls connected. Removing or hiding a knob invalidates its handles, even if you bring it back later. Keep handles out of saved rules.

#### Inspect an instrument copy

On the UI thread, [`instrument-library`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L259) lists saved names and preset keys. The `@` distinguishes a preset from a saved patch of the same name. Inspect the four Corona knobs without opening an editor.

```lisp
(let ((copy (generix.afterimage:instrument-snapshot "@Corona")))
  (loop for port in (getf copy :ports)
        collect (list (getf port :label) (getf port :min) (getf port :max))))
```

[`instrument-snapshot`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L274) returns `:name`, `:text` and `:ports`. The text uses the normal patch format with a 512 KiB UTF-8 limit. Each port has an ID, a label and a range. Match the ID to a fresh target in the same instance after an edit. The document carries no live handles or media capture.

Pass the name, text and a callback to [`open-instrument-editor`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L383). It validates the document before opening a window and returns an opaque ticket. The callback receives that ticket and a new snapshot for **Apply to board** or `nil` for **Back to board**. Return a true value on success or `nil` and a reason to show in the editor.

Use [`instrument-editor-valid-p`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L292) before reusing a ticket. [`reveal-instrument-editor`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L314) brings the existing window to the front. [`instrument-editor-targets`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L297) gives fresh live control handles for the top level. [`instrument-editor-canvas`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L304) borrows its current preview and returns a frame number as the second value. Draw from it on the UI thread without keeping, changing or freeing it. Both lookups return `nil` inside a part. [`detach-instrument-editor`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L335) retires the ticket and its own drives.

<a id="chapter-afterimage-events"></a>

### Trigger the picture from another app

Select **Relay** in **Connect**. Tap **Hit** to kick the image forward. Click **Gate** to change the speed and colour. Slide **Note** to change the rings and **CV** to stretch the trail. Gate, Note and CV hold their values. A Hit fades. The same controls follow events from another program.

Try these calls in the Listener with Relay open.

```lisp
(generix.afterimage:post-event nil :note 0.7)
(generix.afterimage:post-event nil :gate 1)
(generix.afterimage:post-event nil :hit)
(generix.afterimage:post-event nil :cv 0.85)
(generix.afterimage:post-event nil :gate 0)
```

[`post-event`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L17) takes a value between 0 and 1. It returns the number of matching modules, including receivers inside instruments. Zero means the patch has no receiver of that kind. The signal graph picks up the last value on the next audio block. On the UI thread, pass an Afterimage window, its application object or `nil` for the most recent window. From a producer thread pass the application object directly.

An image editor can call `(generix.afterimage:send-image nil image)` on the UI thread. [`send-image`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/media.lisp#L72) copies a Generix image into Media. The editor can reuse its original pixels after the call.

### Under the hood

#### Follow a cable into Lisp

Connect **Wave** to the input of **Punch**. Predict which form must move in **Patch**. Wave used to come after Punch. Its sine form now precedes the envelope that reads it. Undo the cable edit and compare the two listings.

A graph edit on the canvas rewrites the Patch listing in dependency order. Compile pending text changes first. Undo can recover the previous formatting and comments. Connecting a signal directly to a GLisp uniform changes the mapping below the picture and leaves the graph listing alone.

#### Predict which signal wins

Try adding `(:mix :motion :punch :wave 0.25)` before the last closing parenthesis of the Patch list. Compile, then select **Motion** for **radius**. Predict what happens when the last number becomes `1.0`. The output is now entirely Wave. Restore `0.25` to use three parts Punch and one part Wave.

Each entry names an operation, a new keyword and its inputs or numbers. Inputs must come earlier in the list. A patch can hold up to 64 entries. Before removing a signal, disconnect any uniform that uses it.

| Form | Output |
| --- | --- |
| `(:audio :in)` | Stereo input to the FFT |
| `(:fft :bins :in)` | Power spectrum for both channels |
| `(:band :low :bins 35 190 3.0)` | Level from 35 Hz up to 190 Hz, multiplied by 3 and capped at 1 |
| `(:onset :hit :low 0.08 4.6)` | Pulse when the level rises above its moving average by more than 0.08, with gain 4.6 |
| `(:envelope :tail :hit 0.004 0.36)` | Separate attack and release times in seconds |
| `(:smooth :slow :low 0.2)` | The same time constant in both directions |
| `(:sine :lfo 0.14)` | Oscillator from 0 to 1 at 0.14 Hz |
| `(:constant :one 1.0)` | Fixed value |
| `(:hit :tap)` | A decaying trigger |
| `(:gate :held)` | A latched level |
| `(:note :pitch)` | A normalized note value |
| `(:cv :fader)` | A continuous control value |
| `(:scale :small :lfo 0.66 0.06)` | Multiply by 0.66 and add 0.06 |
| `(:offset :shift :small -0.1)` | Add a signed offset |
| `(:clamp :limit :shift 0.0 1.0)` | Restrict a value to a range |
| `(:mix :both :tail :limit 0.5)` | Interpolate between two signals |
| `(:delay :past :spin 0.14)` | Read Spin from about 140 ms ago |
| `(:sine :spin (:mod 0.2 :past 1.8))` | Set Spin's rate to 0.2 Hz plus 1.8 times Past |

A Delay records at the end of the block. Its input can appear later in the list. Use 0 to 2.7 seconds. Even zero introduces one block, about 10.7 ms. Any numeric signal parameter can use `(:mod base source depth)`. The source must be an earlier scalar signal. The result stays within the parameter limits.

Run this in the Listener. Predict which signal moves even when all 512 input pairs are silent.

```lisp
(let ((g (generix.afterimage:compile-graph (generix.afterimage:corona-graph)))
      (b (make-array 1024 :element-type 'single-float :initial-element 0f0)))
  (dotimes (i 10) (generix.afterimage:process-block g b))
  (list (generix.afterimage:signal-value g :kick)
        (generix.afterimage:signal-value g :wave)))
```

Expect zero for Kick and a little over 0.54 for Wave. [`compile-graph`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/signals.lisp#L261) links a fresh set of processors. With a live application object, use [`running-graph`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/afterimage.lisp#L59) and [`find-signal`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/signals.lisp#L103) to inspect the actual oscillator. Leave stepping the live graph to its audio reader.

#### Add a card from the Listener

Run this form and reopen **Modules**. Look for Raspberry.

```lisp
(generix.afterimage:define-visual-module
 :tint "Raspberry" '(vec4 (.x uv) 0.0 0.3 1.0))
```

[`define-visual-module`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/palette.lisp#L269) checks the GLisp before adding the card to the current Lisp session. The source can also be a string. Choose a group with `:group :generator`, `:transform`, `:effect` or `:blend`. A saved instance carries its source even after you restart.

### System design

#### Catch a hit between pictures

The reader processes 512 stereo frames at 48 kHz per call to [`process-block`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/signals.lisp#L304). It advances about 94 times per second. Each FFT uses the latest 2,048 frames with a Hann window. Combining channel powers lets a bass note survive even when the channels have opposite polarity. Kick measures a sudden increase in bass. A sharp bass guitar attack can also trigger it.

The display copies completed signal values and about two seconds of history under a lock. It releases the lock before painting. A slow shader can miss pictures while the envelope continues to follow every block.

GLisp float uniforms become rows. The application clamps the sum of Base and the scaled signal to the uniform limits. A sampler named `feedback` receives the preceding picture, starting with black. A second sampler named `media` reads the current 640 by 360 input. In GLisp, declare `(media :sampler2d)` in `:uniforms` and use `(sample media uv)`. Recompiling only the shader preserves the oscillator and envelope state. Compiling changed Patch text starts a fresh graph.

Canvas edits take a different path. The canvas checks types and orders dependencies before swapping the graph between audio blocks. It carries over the spectrum history and the state of processors whose names and operations still match. A parameter drag updates the running coefficients as you move. Releasing the slider writes one edit to Patch. The shader keeps its previous picture throughout.

The picture compiler starts at Output. Each image cable evaluates the upstream GLisp in the coordinates requested by its consumer. Separate instances have separate uniforms. Afterimage builds one live shader and checks disconnected branches separately. A patch can contain up to 40 picture modules and 56 uniforms including samplers. Effects such as Bloom can sample their input several times. If compilation hits the expression limit, shorten the chain of multi-sample effects. The previous program keeps running.

The patch reader accepts data and disables read-time evaluation. Named patches live under `generix/afterimage/` in the XDG configuration directory. They contain the graph forms, shader source, control settings and module positions. Older files open with the default layout. Single-shader patches still save as version 2. Adding a visual module turns the original shader into a module and preserves its knobs and cables. These patches save as version 3 and require Afterimage 0.4.0 or later. Each module keeps its own editable GLisp source. Instruments, Delay and modulated signal parameters use version 4 and require Afterimage 0.5.0 or later. You can nest instruments six levels deep and use 256 modules across a document. Using Perform settings adds a score to the document and uses version 5, readable from Afterimage 0.6.0. Media and event receivers use version 6, readable from Afterimage 0.7.0. The file limit is 512 KiB. Captured audio and the selected monitor stay out of the file. The gallery reads a separate thumbnail after a save or load. Previously saved patches have a placeholder until opened. Browsing a saved file does not run its shader.

### See also

[LispAmp](#chapter-lispamp)

[Back to contents](#contents)

---

<a id="chapter-conductor"></a>

## 09 · Play a color

> **Needs review.** Last checked against 2026-12-23 generix@9da072d. This preview uses different or uncommitted sources.

Open **Applications → Conductor** or press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376) and run [`open-conductor`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/conductor/conductor.lisp#L1354). The **Play a Color** example starts stopped. Leave Afterimage closed for the first experiment.

<a id="chapter-conductor-sample"></a>

### Follow a swatch

Click **Step** twice. The first step introduces a sample pin. The second lets the turquoise swatch through the filter. Click its card to see the eight digits of the packed color. Hover over a cable to read its type and the last value that reached it.

Click **Test** to run the whole example. **Hue** reads 174 degrees. **Glide** sets a three-second transition. The last meter shows the destination, about 48 percent of a turn. During a test no knob moves and no notification goes out.

Click **Sample** to cycle forward, or right-click to go back. Try **File** and press **Test**. The trace ends at **Is swatch?**. Now try **Gray**. It passes the swatch test, but has no hue. To drive a control with shades of gray, use **Lightness** in place of Hue.

<a id="chapter-conductor-live"></a>

### Change a running picture

1. Click **Choose an Afterimage control**. If no controls are available, Conductor opens Afterimage. Search for **Hue** and select **Corona / Hue**. Each window has its own entry.
2. Click **Arm**. Existing pins stay quiet. [Pick a color](#chapter-pixels-bands) in Image Viewer. In the [Object Shelf](DESKTOP.md#chapter-presentations-shelf), open the sample's actions and choose **Pin to Shelf**.
3. Watch the bar on the last card travel toward the mark. Pin another color before it arrives. Hue takes the shorter route around the wheel from its current position.
4. Double-click **Afterimage** or choose **Edit in Afterimage**. The same window shows the selected module and its controls. Use [Connect](#chapter-afterimage-conductor) and the **Conductor** button to return to the board.
5. Click **Stop**. The saved knob, cables and performance take over. Closing Conductor or locking the screen releases the control too.

Opening another copy of Corona leaves the first binding in place. Closing the chosen editor or replacing its patch stops the board. Select a new control and arm it explicitly. A second board cannot arm the same control while the first one is listening.

If Conductor reports an older Afterimage, you can still test samples and build notification rules. Open [Epoch → 4 Packages](DESKTOP.md#chapter-epoch-packages) and compare **Active** and **Session** for Afterimage. To use this desktop's built-in controls, save and close any Afterimage windows first. Select **Revert to base live...** on the app row and review the change before confirming. Reopen Afterimage and choose the control again.

<a id="chapter-conductor-instruments"></a>

### Play two controls with one pin

Choose **Open → Color Duet**. The Corona card contains a copy of an Afterimage patch. Start with the turquoise sample. **Test** sends a value down each cable without opening an editor.

1. Follow the top cable. Hue will travel to 174 degrees over three seconds. Follow the bottom cable. Lightness sets **Glow** to 47 percent of its range in half a second.
2. Try **Gray**. It has lightness but no hue. Only the lower cable carries a value.
3. Click **Arm**. Conductor opens the copy in Afterimage and keeps the board in front. Pin a new swatch to the Shelf. The little picture comes from the actual editor. A mark on each bar shows the destination and the fill tracks the current value.
4. Pin a lighter gray. Watch Glow change while Hue keeps its previous setting. **Stop** releases both knobs. The editor stays open.

<a id="chapter-conductor-copies"></a>

### Make your own instrument

Choose **+ Module → Instrument** and pick a saved patch or a factory preset. You can also drag a level output into empty space and choose **Instrument** to connect its first input. Each copy travels with the board. You can move or rename the original file later.

- Select the card and use **Inputs** to show up to six of the patch's exposed controls. Hover over a row to read the full name and trace the cable. Unplug an input before hiding it. Unwired controls keep their own settings and modulation.
- Connect at least one level to each instrument. The same output can feed several controls. With the keyboard, start at the output with **O**, select the instrument with the arrow keys and press **I**. Pick the input by name.
- **Duplicate** copies the instrument and its cables. Try giving the second Corona nine petals. Each copy gets its own editor. A board can play up to four instruments.

Double-click a card or choose **Edit inside** to [edit the copy in Afterimage](#chapter-afterimage-board-instruments). **Back to board** leaves a draft in its editor. To keep changes, stop the board, click **Apply to board** in Afterimage, then **Save** in Conductor. Afterimage's own **Save** writes a separate patch file. Applying an edit leaves the original file alone.

**Undo** restores the previous instrument in one step and leaves the edited window open as a separate draft. If you remove a wired knob, unplug it on the board before applying. Closing an editor or loading another document into it stops the board. **Arm** reopens the copy you last applied.

<a id="chapter-conductor-modules"></a>

### Group cards into a reusable module

Open **Color Duet** while stopped. Select **Hue**, then **Shift-click** **Lightness** and both **Glide** cards (or **Shift-drag** a box around them, or press **Space** on focused cards). Press **G** or click **Group** to collapse all four cards into one module with a shared **Color** input and two outputs, **Hue** and **Glow**.

1. Click **Edit inside** or double-click the module. The same canvas switches to the module interior with a breadcrumb bar at the top, boundary **Input** cards on the left and **Output** cards on the right.
2. Rename the module to **Swatch motion** in the breadcrumb bar. Select the **Glow** output card to rename its socket label or cycle its type, or drag boundary cards vertically to reorder sockets. Outer cables follow each socket's stable key rather than its label or row.
3. Click **Apply** to commit the whole interior draft as one undoable edit on the parent board, or **Cancel** to discard private changes. Removing or incompatibly retyping a socket that is still wired on the parent board blocks **Apply** until you unplug that cable.
4. Choose **Gray** on the **Sample** button and click **Step** through the board. The module runs in one step, leaving **Hue** quiet while sending the 500 ms lightness glide to **Corona**. Hover an output row or cable to read that output directly.
5. Click **Trace inside** (or double-click the module while inspecting a run) to open the recorded interior trace read-only. You can see **Hue** stop at **No hue** while **Lightness** and its **Glide** continue. Click **Back to board** to return to the same parent run without replaying actions.

Click **Duplicate** to place an independent copy on the same board, or **Save module** to store a copy in the local module library. On a new board, **+ Module** (or dropping a compatible cable into empty space) offers saved modules as independent copies that continue working even if the original board is removed. **Ungroup** splices the interior filters and transforms back onto the outer board as one undoable edit.

Modules contain one level of pure filters and transforms with 1 to 6 typed inputs and 1 to 6 typed outputs. Event sources, notifications, live targets and instruments stay visible on the outer board.

<a id="chapter-conductor-build-bell"></a>

### Catch a failed build

Choose **Open → Build Bell**. The **Build finished** card has one output with two cables. Both carry the same build result. You can try the next two steps without a device, compiler or project.

1. With **Sample** set to **Success**, click **Test**. Follow the heavier cables. **Succeeded?** passes the result to **Build notice** and a **Pulse** lasting 1.5 seconds. The Success input on [Beacon](#chapter-afterimage-beacon) reads 100 percent.
2. Click **Sample** to choose **Failure**. Use **Step** to watch **Succeeded?** say **No match**. The other branch still runs. **Failed?** passes the result to **Offer log** and a three-second pulse on Failure. Tests leave the desktop quiet.
3. Click **Arm**. Run [`open-microbench`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/microbench/ui.lisp#L1065), select a configured project and choose **Build**. A success lights a green check. A failure lights a red cross. When the pulse ends, Beacon returns to its own settings. A new build result replaces the previous pulse immediately.
4. If a build fails, fix it and build again. Click the earlier failure notification while it is still on screen. Compare the selected run number and exit code with the newest row. The log belongs to the failed build, even if Beacon is green now.

Build Bell listens to completed **Build** jobs in all tabs of the desktop app. A toolchain error counts as a failure. Flash, Erase, cancelled jobs, the terminal client and the agent server send no build events. If Beacon is unavailable, the example opens with the two notification actions. You can still inspect the log.

<a id="chapter-conductor-photo-finish"></a>

### Catch a new picture

Choose **Open → Photo Finish**. Look for the two cables leaving **Image ready?**. One sends a notification. The other opens the shutter of [Iris](#chapter-afterimage-iris) for three seconds.

1. Choose **Image** on the sample button. Click **Step** twice. The folder reports a save and the filter accepts `sunset.png`. Click **Test** to see both routes. The preview uses an invented name and leaves the shutter closed.
2. Try **Text** and **Deleted**. The first name ends in `.txt`. The second belongs to a picture that was removed. Both stop at the filter.
3. Use **Places...** to choose an existing directory, or type an absolute path or a path beginning with `~/` in **Folder**. Click **Arm**. Save a PNG there or move one in from another folder. The shutter opens onto a drawn landscape. Click the notification to see the exact event, even if another picture has arrived.
4. Click **Stop**. Another save leaves the board quiet. Change the pulse length or edit the instrument, then arm again.

The board sees names of visible files directly in that directory. It skips subfolders, dotfiles and files already there when you arm it. A save means a writer closed the file. The filter recognises PNG, JPEG, WebP, GIF, BMP, TIFF and AVIF by extension alone. Conductor never opens the pictures. If Iris is unavailable, Photo Finish still offers the notification.

**Folder** belongs to this open board. Stop keeps the path for another take. Opening a board, closing the window or locking the desktop forgets it. File names can appear in notifications and **Runs**. Pick a folder you are comfortable showing.

<a id="chapter-conductor-two-pulses"></a>

#### Give two knobs different rhythms

Stop Photo Finish. Select **Iris**, open **Inputs** and show **Warmth**. Drag another cable from **Folder** into empty space and choose **Name has**. Type `.txt` in the field. Connect that filter to a second **Pulse**, set it to 5000 ms and wire it to Warmth. Try the **Text** sample. Only the new path lights up.

Arm the board. Save a picture and then a text file within three seconds. For a moment, **Expose** and Warmth both read 100 percent. The shutter closes first. Warmth stays up for five seconds from the text save. A second picture during the first pulse restarts the shutter timer and leaves Warmth alone.

<a id="chapter-conductor-events"></a>

### Try another source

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

<a id="chapter-conductor-runs"></a>

### Review a run

**Runs** lists the last 12 live events on this board, newest first. Choose a row or use the arrow keys. Build runs keep their log after the notification disappears. Other runs show a module trace, including events a filter stopped. **Trace on board** shows the recorded inputs without sending any actions. While armed, the board keeps listening. **Latest** returns to the current readings.

**Stop** releases the controls and keeps the history for review. **Clear** in Runs forgets the history and dismisses its notifications. Editing the graph, opening another board in this window, closing it or locking the desktop also clears the history. **Undo** restores the wiring alone.

Compiler output can contain private paths. Conductor keeps up to the last 200 lines in memory, with limits of 1,024 characters per line and 32,768 characters per build. Look for **Output shortened** above the log. The saved board contains no runs or logs.

<a id="chapter-conductor-resident"></a>

### Keep a rule running

Any saved, complete rule that uses notifications, logs or embedded Afterimage instruments (such as **Build Bell** or **Photo Finish**) can outlive its Conductor window. Rules wired to an external live Afterimage window stay tied to an open board.

1. Give the board a name and click **Arm**, then click **Keep running** (or open **Rules** and click **Run current board**). Conductor saves the board, records its approval and SHA-256 digest in a separate local ledger, and attaches the window live in **RESIDENT** mode.
2. Close the Conductor window. While at least one resident rule is active, a compact **RULES** badge appears on the Front Panel (and disappears again once zero rules run). Clicking a resident **Offer log** or **Event notice** toast reopens Conductor attached live to that exact run and log.
3. Click the Front Panel badge, click **Rules** in Conductor, or run [`open-conductor-resident`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/conductor/conductor.lisp#L1359) to inspect every running, paused, stopped or errored rule. From there you can **Open board** (reusing the single attached window rather than starting a duplicate), inspect **Runs**, **Start** or **Stop**, toggle **Login: On/Off**, **Revoke** approval, or click **Stop all**. Run [`stop-all-conductor-rules`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/conductor/conductor.lisp#L1371) through Meta-Run at any time to stop every resident rule immediately.
4. Click **Stop** on an attached board to release watches and unlock editing. Locking the desktop pauses running resident rules, closes their watches, releases instrument drives and clears their run histories and notifications; unlocking resumes healthy rules automatically while isolating vanished folders or closed instruments to an explicit error state.

Opening or copying a saved board file never grants permission to start. Per-rule **Start at login** is opt-in and checked against the approved board's SHA-256 hash on startup; if the board file changed on disk, Conductor refuses to auto-start it until you review and approve it again.

<a id="chapter-conductor-live-lisp"></a>

### Write a Live Lisp transform

When a built-in filter or transform is not quite the shape you want, add a **Lisp** card from **+ Module** (or drag a cable into empty space and pick **Lisp**). You can also select any built-in pure filter or transform card on the outer board or inside a reusable module and click **To Lisp** to convert it into an equivalent editable Lisp card in one undoable step.

1. Double-click the **Lisp** card, press Return on it or click **Edit Lisp** while stopped. Conductor switches to an inline split editor with Lisp syntax highlighting on the left and a live sample preview on the right.
2. Give the card a title and use the **In** and **Out** buttons in the top bar to pick its input and output socket types (`Pin`, `Color`, `Level`, `Event`, `Build`, or `Level`, `Color`, `Event`, `Build`).
3. Edit the expression and click **Try** (or hold Control and press Return) to evaluate against the current sample without touching the board. Cycle **Sample** in the preview pane to inspect how different inputs flow through the expression, along with its fuel usage out of 512 steps.
4. Click **Apply** to validate and commit the transform as one undoable edit. If the draft contains a syntax error, disallowed form, incompatible output or exceeds the step budget, Conductor keeps the last working version on the board untouched. Use **Revert** to restore the last working draft or **Cancel** to leave the editor.

Live Lisp cards can live inside reusable modules (including saved copies in the local module library) and run inside approved resident rules. Selecting a built-in card and clicking **Lisp** still opens the card's native Common Lisp implementation in Workbench.

<a id="chapter-conductor-wire"></a>

### Build your own rule

Choose **New** and **+ Module**, then add **Shelf pin**. Drag from the solid output into empty space. The picker offers **Is swatch?** because its input accepts a pin. Choose it. Drag from its output into empty space and choose **Notify**. Test a file and a color, then arm the board. Pin a different swatch to see its hex value in a desktop notification. Click **Stop** before editing again.

- Drag from socket to socket or click the two in turn. Click an input twice to unplug it. Escape cancels an unfinished cable.
- Drag the background to pan, **Shift-drag** to box-select, **Shift-click** (or **Space** on a focused card) to toggle multi-selection, turn the wheel to zoom and press **F** to fit the board. **Arrange** moves connected cards into dependency order.
- With the board focused, press **A** to add a module and **G** to group selected filters and transforms. Use Left and Right to select a card, or hold Shift with Left and Right to extend selection. Press **O** for its output, move to the destination and press **I** for its input. Delete removes selected cards. Use **Undo** or **Redo** to revisit a change.
- Select **Timer**, **Glide**, **Pulse** or **At least** and click the value beside **Lisp** to cycle the duration or threshold. Return on the card also cycles it. A **Glide** after **Pulse** reaches its destination before the hold time starts.

Enter a name at the top and choose **Save**. Confirm a replacement with a second click. **Open** lists the examples and saved patches. The document keeps the modules, their positions, cables, parameters and instrument copies. It opens stopped. For a card that controls a separate live window, choose its destination again.

### Under the hood

Select **Hue** and choose **Lisp** to open its definition in Workbench. Predict what changing only the alpha byte will do to the result. Try this in the Listener.

```lisp
(round (* 360 (generix.conductor:swatch-hue #x25CABAFF)))
```

The result is 174. Change the last two digits to `00`. The result stays 174. [`swatch-hue`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/conductor/graph.lisp#L441) reads red, green and blue from the high three bytes. It returns a fraction of a turn. A gray sample returns `NIL`. A red sample gives zero, which is a valid level.

An explicit pin that changes the Shelf calls [`item-pinned`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/object-shelf.lisp#L111). Moving an older pin to the front counts. Pinning the first row again does nothing. The board takes only the packed color or a marker for another kind of object. Moving through Recent, taking a sample or clearing the Shelf cannot fire this rule.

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

### System design

[Conductor](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/conductor/conductor.lisp#L1340) checks socket types and rejects event loops before committing a cable. It can save an unfinished board. Arming requires one event source and a complete path to each action. The same evaluator produces test and live traces. Only live events dispatch actions.

MicroBench calls [`build-finished`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/protocol.lisp#L7) on the desktop thread when it receives a worker result. If any build rules are listening, Conductor copies a bounded snapshot once for all of them. Each board records its own route. An **Offer log** notification looks up a run number on its original board. That number is never reused, so an expired action cannot open a newer log.

Tier 1 calls [`desktop-event`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/protocol.lisp#L18) on a window, activity or display transition. Each interested board queues a copy of the relevant fields. The session poller runs up to four queued events per board per step, after the engine has finished changing the desktop. The queue holds 64 events. Directory and serial sources use nonblocking Linux inotify watches. A timer compares the session clock with its next deadline. Stop, lock and close discard pending work.

The editors share cable drawing, picking and zoom calculations. Conductor sends a normalized destination and duration once through [`drive-live-target`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L165). Afterimage maps it into the knob's range and advances the transition. Conductor reads [`live-target-level`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L128) to paint the meter. Reading a meter cannot advance the picture or issue another desktop command.

The return trip uses [`open-for-target`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/conductor/conductor.lisp#L1381). It checks the window and control against the live editor. Saving writes a JSON document under `generix/conductor/` in the user data directory. No live handle, Shelf value or permission to run travels in that file.

Live Lisp transforms use version 6 of the board format, storing each card's title, socket types and bounded UTF-8 source text. Boards without Live Lisp cards still save in their earlier formats: reusable filter/transform modules use version 5 (where cables from a named module output record both the upstream card ID and its stable port key), desktop event modules use version 4, build modules use version 3, instrument boards without builds use version 2 and plain Shelf boards use version 1.

Opening a saved board or saved module never parses or runs embedded Live Lisp source. Source is parsed only on **Try**, **Apply**, **Step**, **Test** or **Arm** by a custom pure S-expression reader and evaluator that never calls `cl:read`, `cl:eval` or `cl:intern`, eliminating reader macros, side effects and symbol-table growth. Each card is bounded to 4,096 UTF-8 bytes of source, 32 levels of nesting, 256 AST nodes and 512 evaluation steps per event, with a whitelist of pure arithmetic, color, string, event, build, `level` and `stop` helpers.

A board can hold up to 8 reusable modules and counts outer cards together with expanded interior filters and transforms against the 32-card limit so grouping cannot bypass board bounds. Saving a reusable module writes an independent copy under `generix/conductor/modules/` in the user data directory with no outer cables, live handles or runs attached.

Resident rules are owned by the desktop session (up to 16 per session) rather than a window. Local authorization lives separately in `generix/conductor/resident.json` with each approved rule's board name, canonical SHA-256 digest, locally granted folder path and explicit login opt-in flag. Portable board files never carry authorization or watched folder paths, and any modification to a saved Live Lisp board on disk invalidates its digest until re-approved. Locking suspends watches and wipes private runs and toasts before resuming healthy resident rules on unlock; shutdown tears down every resident rule and removes the Front Panel indicator.

Each [`instrument-snapshot`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L274) includes up to 512 KiB of patch data. Cables identify exposed knobs by key so they survive a change in row order. Opening a saved board, **Step** and **Test** leave embedded source untouched. **Edit inside** and **Arm** use [`open-instrument-editor`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L383) to validate and open each copy as needed. Conductor reads [`instrument-editor-canvas`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/afterimage/events.lisp#L304) for the thumbnail. Only Afterimage advances the picture.

### See also

[Afterimage](#chapter-afterimage) · [Image Viewer](#chapter-pixels) · [Object Shelf](DESKTOP.md#chapter-presentations-shelf)

[Back to contents](#contents)

---

<a id="chapter-solitaire"></a>

## 10 · Move a run in Solitaire

> **Needs review.** Last checked against 2026-12-22 generix@1d2c824. This preview uses different or uncommitted sources.

<a id="chapter-solitaire-run"></a>

### Reveal a card and put it back

Open **Applications → Solitaire** or use [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376) to run [`open-solitaire`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/solitaire/solitaire.lisp#L200). In [Solitaire](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/solitaire/solitaire.lisp#L196), build the four foundations from ace to king by suit. In the seven columns below, build down in alternating colours. Only a king can fill an empty column.

Click **Hint**. A selected card and its possible destinations light up. If the hint suggests drawing, click the face-down stock at the top left or press Space. Click the empty stock to recycle the waste. Double-click a playable top card to send it to its foundation.

Look for a move that uncovers a face-down card. Drag the first face-up card of a column onto a highlighted pile, or click the card and then its destination. Every card below it travels with it. The newly exposed card turns over.

Click **Undo**. The entire run returns and the revealed card turns face down again. Click **Redo** to redo it. Moving in a new direction after undo clears the redo history.

**Game** offers a new deal drawing one or three cards at a time. **Restart this deal** restores the original shuffle. Both choices replace the saved progress. To keep playing later, close the window. **Finish** sends the remaining cards home once all cards are exposed, the stock is empty and at most one waste card remains.

### Under the hood

<a id="chapter-solitaire-queen"></a>

#### Can a red queen land here?

Right-click a face-up card. **Inspect card** shows its number, rank, colour and suit. **Inspect pile** shows card numbers in play order, with the playable end first. **Explain move** highlights legal destinations. **View rule definition** asks the editor to find the corresponding Lisp function.

A queen of hearts has number 37. A king of spades has number 51 and a king of diamonds has number 25. Predict what happens when you switch kings, then try these forms in the Listener.

```lisp
(generix.solitaire:tableau-fit-p 37 51)
(generix.solitaire:tableau-fit-p 37 25)
(generix.solitaire:tableau-fit-p 51 nil)
```

The results are T, NIL and T. Both kings are one rank higher. Only the black king accepts the red queen. The third call asks whether the king can start a column. [`tableau-fit-p`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/solitaire/klondike.lisp#L49) checks the boundary between two cards. The game has already checked that the selected run is face up.

### System design

<a id="chapter-solitaire-history"></a>

#### What does undo own?

Dragging changes the position of the picture. The deal stays intact until the rules accept the drop. A successful move creates one new state with the transferred run and the change to the hidden card count. History can therefore undo both changes in one step. A rejected drop adds no history.

The saved game contains the original permutation, draw count and accepted actions. Reopening reconstructs the states by applying the rules again. A change to the rules can make an old sequence impossible to replay. A change to the deck illustration leaves the same sequence playable.

On the CPU renderer, [`generix/apps/solitaire/table.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/solitaire/table.lisp) caches pre-scaled card faces (via [`paint-cached-sprite`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/games.lisp#L285) in [`generix/lisp/games.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/games.lisp)) and retains the stationary felt and piles in an off-heap canvas; dragging invalidates only the union of the old and new lifted-stack bounds. When [`gpu-ui`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/settings.lisp#L25) is enabled, [`paint-sprite`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/games.lisp#L135) routes directly to cached GPU textures and coalesced instanced quads in [`generix/lisp/gpu-ui.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/gpu-ui.lisp) without CPU scaling or per-frame texture uploads.

### See also

[Mahjong Solitaire](#chapter-mahjong) uses the same history to undo a matched pair.

[LispCalc](#chapter-lispcalc) keeps a different kind of history. Compare what the calculator keeps on the tape with the actions Solitaire needs to replay a deal.

[Back to contents](#contents)

---

<a id="chapter-mahjong"></a>

## 11 · Free a pair in Mahjong Solitaire

> **Needs review.** Last checked against 2026-12-22 generix@558d5c4. This preview uses different or uncommitted sources.

<a id="chapter-mahjong-birds"></a>

### Follow the two birds

Choose **Applications → Mahjong Solitaire** or press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376) and run [`open-mahjong`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/mahjong/mahjong.lisp#L232). The first time you open [Mahjong Solitaire](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/mahjong/mahjong.lisp#L228), a bird with a gold lambda on its wing sits on top of the Turtle. A second bird perches at the far right.

Click the top bird, then the one on the right. The counter drops from 144 tiles to 142. The first bird covered a corner of each of the four tiles below it. The other blocked the end of a row. That one pair frees five tiles.

**Undo** puts both birds back. **Redo** removes them again. To cancel a selection, press Escape. Closing the window keeps the current deal and both directions of its history. **Game** lets you restart the same deal or replace it with a new one. Both choices clear your progress.

A tile needs a clear top and at least one open side, left or right. Choose two free tiles with identical faces. Any two flowers marked F also match, as do any two seasons marked S. The numbers on their own are not enough. Keep going until you clear all 72 pairs.

**Hint** or H shows a legal pair. With a tile selected, it looks for a match for that tile. If the board runs out of pairs, undo a move and try another match. Use **Tiles** to browse the illustrations and their Common Lisp examples. The left and right arrow keys turn the pages.

### Under the hood

<a id="chapter-mahjong-dragon"></a>

#### What blocks the white dragon?

In the first deal, right-click the framed purple lambda between EVAL and the seven of atoms in the top row. There is nothing above it. Choose **Show blockers**. Both neighbours turn red. Which one must you remove?

Open the tile again and choose **Rule source** to visit [`free-tile-p`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/mahjong/turtle.lisp#L29) in the Lisp editor. **Inspect** sends a description of that tile to the object inspector, including its position number and the numbers of its neighbours. Try the following calls in the Listener.

```lisp
(generix.mahjong:free-tile-p nil '(4) '(6))
(generix.mahjong:free-tile-p nil '(4) nil)
(generix.mahjong:free-tile-p nil nil '(6))
(generix.mahjong:free-tile-p '(143) nil nil)
```

The results are NIL, T, T and NIL. Opening either side works. The last call describes a tile with both sides clear and a single tile over it. Even the partial overlap of the top bird prevents removal.

[`matching-faces-p`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/mahjong/turtle.lisp#L33) answers a separate question about face numbers. Try 34 with 37, then 37 with 38. The first pair contains two flowers. The second crosses from flowers into seasons.

### System design

<a id="chapter-mahjong-solution"></a>

#### Why can a solvable deal get stuck?

A new deal starts with a plan for removing pairs from an unmarked Turtle. At each step the game chooses two free positions and marks them empty. If the plan stalls, the game retries. After a bounded number of attempts it can reuse the opening plan. It shuffles the matching faces onto the planned pairs. Following the plan from the start always works.

Four copies of each ordinary face give you choices. You can take a matching tile from another planned pair. A hint can still find a legal move, but that choice may leave the final copies stacked on top of each other. Undo lets you explore another branch.

The board stores positions in half-tile units. The painter and the rules share those positions, so resizing changes the picture without changing which pairs are legal. Each accepted pair changes a 144-bit occupancy map. All snapshots of the same deal share the faces and removal plan.

The local save contains those faces, the plan, the moves and the undo cursor. Reopening checks the inventory and replays both the plan and the player's moves through the rules. If the file fails validation, the game reports the problem and opens the original Turtle.

On the CPU renderer, [`generix/apps/mahjong/table.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/mahjong/table.lisp) pre-scales the tile faces, shadows and silk backdrop once per window size and retains the five-layer board in an off-heap canvas so pointer hover and selection repaint only the affected tile rectangles. When [`gpu-ui`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/settings.lisp#L25) is enabled, [`paint-sprite`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/games.lisp#L135) uploads the sprite sheets once to persistent GPU textures and coalesces all 288 shadow and tile quads into batched instanced draw calls.

### See also

[Solitaire](#chapter-solitaire) shares the history and artwork drawing code. Compare the two games' ideas of a single undoable action.

[Back to contents](#contents)

---

<a id="chapter-garden"></a>

## 12 · Look a year ahead in The Garden

> **Needs review.** Last checked against 2026-12-30 generix@27d3ad8. This preview uses different or uncommitted sources.

<a id="chapter-garden-fork"></a>

### Find the first fork

Choose **Applications → The Garden** or open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376) and run [`open-garden`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/garden/garden.lisp#L336). Your Japanese maple starts as a sapling. Its first year lasts 24 real hours. You can leave [The Garden](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/garden/garden.lisp#L332) closed for a season or a month.

Move the pointer over the sky and hold Space for six seconds. Watch the little branch on the lower right. Release Space to come back to the present.

Now point at the branch directly above it, where the trunk splits to the right. A mark shows where the cut would go. Hold Space again. Watch the same lower shoot reach into the light.

Release Space. Both branches are still there. Click a branch to keep the mark on it while you move the pointer. Escape clears the mark. **Prune** makes the cut permanent, including all the shoots beyond the mark. You can leave both branches growing for as long as you like.

<a id="chapter-garden-frame"></a>

### Frame the maple

Widen the window to look out from the veranda across the hills. Press G to send a breeze through the grasses and swing the wind bell. On a clear day, watch for swallows passing behind the leaves. Pull one edge back in for a small garden in the corner of your desktop. The pot keeps its shape and the sky fills the window.

On a fresh sapling, look under the leaves of the low right branch for a cluster of pearl eggs. Scroll over them to zoom in. The twig stays under the pointer as you approach. Drag to pan, even partway through a zoom. Press F or double-click the pot to ease back until you can see the whole tree. As the maple grows, this view keeps the crown in sight until you move the camera again.

<a id="chapter-garden-age"></a>

### Watch the maple mature

Follow one of the low forks from your first autumn. Over the next few weeks its tips can reach out from under the taller branches. Look again in winter to see the wood thicken and roots spread over the moss. The maple carries fuller sprays of leaves as it matures over the following months.

A full crown keeps changing on its own. Occasionally a shaded tip gives way and a bud opens elsewhere. You can leave the tree alone for years. A cut leaves the thickness of the remaining trunk intact.

<a id="chapter-garden-life"></a>

### Follow a silk moth

Press Right to explore the coming year an hour at a time. Left goes back an hour. With no selection, you can leave the pointer over the eggs and keep watching. Select a branch first to explore a possible cut. Escape returns to your maple.

Watch the same twig for the caterpillar, then the silk cocoon. When the sky darkens, look for the pale moth in flight. An empty case stays on the branch through winter. If you prune an occupied branch, the moth finds another place to shelter.

After a shower, look for dew on a web and a snail crossing the moss. Moisture and shade help new tufts spread around the roots. Fireflies appear on clear evenings, mushrooms near the stone in damp autumn weather. In the second spring, look for a nest in a fork.

<a id="chapter-garden-light"></a>

### Change the atmosphere

Open **Light** and try **Watercolour**. Zoom in on a leaf and watch how the pale pools of colour move with it. Pull back until you see the front of the bench. After rain you may catch a reflection of the pot in the wood.

Try **Moon gate** for a darker sky. Choose **Light → Mix** to change the ink, sunlight, moonlight and paper independently. **Reset** restores the chosen preset. L cycles the four treatments. The tree and its light settings come back together when you reopen the window.

Sound starts off. Choose **Sound** or press M to hear the breeze and the patter of showers. G sends another one. **Light → Still print** stops automatic motion, makes camera changes instant and takes a Space preview straight to next year. **Resume motion** brings the breeze back. The seasons keep passing either way.

### Under the hood

<a id="chapter-garden-expression"></a>

#### How many shoots does a cut take?

Right-click the upper right fork on a fresh sapling. Branch 10 holds five shoots. In the expression below, a fork holds its own number followed by its children. **Inspect** opens the expression in the object inspector. **Growth rule** visits the Lisp source.

```lisp
(fork 10 (fork 11 (bud 12) (bud 13)) (bud 14))
```

Try the same experiment with a separate sapling in the Listener. [`sapling`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/garden/maple.lisp#L18) accepts a planting time. [`prune`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/garden/maple.lisp#L217) returns another tree. Neither call touches the maple in the window.

```lisp
(let* ((a (generix.garden:sapling 0))
       (b (generix.garden:prune a 10)))
  (loop for tree in (list a b)
        collect (generix.garden:branch-form
                 (generix.garden:maple-root
                  (generix.garden:grow-to tree 3600)))))
```

Find 16 in each result. After the first hour the shaded shoot is still a bud. In the second tree it has a child. Look at [`branch-form`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/garden/maple.lisp#L38) in [`generix/apps/garden/maple.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/garden/maple.lisp) to see how each branch becomes an expression.

<a id="chapter-garden-inhabitants"></a>

#### Who lives on this branch?

Right-click the lower right shoot before the first hatching. In addition to the branch number you can see a nested form for its inhabitant. Try [`branch-life`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/garden/maple.lisp#L187) in the Listener to see the occupants of an entire tree.

```lisp
(let ((tree (generix.garden:sapling 0)))
  (generix.garden:branch-life tree (generix.garden:maple-root tree)))
```

Look for `(bud 16 (inhabitants (silk-moth :eggs)))`. The expression and the artwork in [`generix/apps/garden/wildlife.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/garden/wildlife.lisp) use the same branch numbers.

### System design

<a id="chapter-garden-clock"></a>

#### Does closing the window change the forecast?

The forecast and the saved maple use the same [`grow-to`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/garden/maple.lisp#L293) function. Each spring and summer the tree distributes a limited supply of energy among its shoots. A bud samples morning, midday and afternoon light. Its neighbours, inherited direction and exposure help it choose an open path up or out. From the second year onward, on alternate flushes, a shaded tip can also reach for low sunlight on its side of the tree. The advantage fades as the tip clears the branches above it.

The woody structure has room for 156 shoots. Every 28 garden years a full crown can shed one shaded tip at budbreak. The original branches, forks and moth host are protected. The next flush can put the freed space to use. Each surviving limb remembers how much wood it needed before a cut or a natural loss. The test in [`generix/tests/test-garden.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/tests/test-garden.lisp) compares 10,958 daily visits with a single jump to the same age.

The save holds the planting time, the last hour of growth, the branches, the moth’s host branch, moss growth and the atmosphere settings. Weather follows from the planting time and garden hour. Older trees keep their branch numbers when loaded. Opening the window processes the intervening growth in order. A preview has its own clock and never writes the save. The reopening test in [`generix/tests/test-garden.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/tests/test-garden.lisp) compares an entire year of predicted growth with the tree that returns after a day away.

<a id="chapter-garden-wind"></a>

#### What moves when the breeze passes?

The Lisp drawing supplies wood, buds and engraved leaf shapes. In [`generix/apps/garden/canopy.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/garden/canopy.lisp), one stem carries a single leaf or a spray of three or five. The biggest crowns use at most 1,750 moving stems. The fine twigs renew under the winter snow. The sprays share the motion of their stems. Two GLisp passes in [`generix/apps/garden/wind.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/garden/wind.lisp) turn the blades about their stems and paint them in depth order. A third pass in [`generix/apps/garden/light.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/garden/light.lisp) moves the branches, changes the light and adds paper grain. Open **Light → Mix → GLisp source** to read it in the editor.

The sky, ridges and tree move by different amounts as you drag. The eaves stay at the edge of the print. Mist, grasses and passing birds share the breeze clock, so the whole scene rests between gusts. The shorter side of the window sets the scale of the tree. Branches, cut marks and inhabitants share its coordinates, so you can pan a twig to the far left of a wide window and still select it. Changing the view keeps the preview at the same instant and leaves the light reaching each bud unchanged.

For small prints the GPU can average up to four samples per pixel before returning the image. Look at the fine gold line on the pot as you narrow the window. [`generix/apps/garden/print.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/garden/print.lisp) keeps the leaf textures through the resize, batches its EGL passes into a single context entry, skips the pose and canopy passes whenever wind, season and crop are unchanged (such as pigment mixing or static glides), and uses double-buffered asynchronous PBO readback during animation so fast GPUs can animate breezes and previews at 60 FPS. [`generix/apps/garden/drawing.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/garden/drawing.lisp) rasterizes wood geometry with unboxed single-float curves, and hovering a branch invalidates only the mark bounds rather than the full viewport.

The stereo rustle follows the same wind front across the crown. Between breezes the window can repaint from a retained picture. Machines without OpenGL ES 3 use a simpler still print.

[Back to contents](#contents)

---

<a id="chapter-model-lab"></a>

## 13 · Experiment with local models in Model Lab

> **Needs review.** Last checked against 2026-12-26 generix@3ccf7c3. This preview uses different or uncommitted sources.

<a id="chapter-model-lab-fleet"></a>

### Open Model Lab and inspect the fleet

Choose **Applications → Model Lab** or open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376) and run [`open-model-lab`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/model-lab/model-lab.lisp#L1544). Direct mode openers ([`open-model-lab-text`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/model-lab/model-lab.lisp#L1549), [`open-model-lab-image`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/model-lab/model-lab.lisp#L1554), [`open-model-lab-director`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/model-lab/model-lab.lisp#L1559)) jump straight into a focused tab, and **New Window** spawns a second window for side-by-side tiling.

The top bar polls the configured fleet model-control service (`*model-ctl-url*`) for router health, GPU VRAM gauges, temperatures, active runtimes, and sibling speech services. When a multi-node session-sticky router is active, the leading router badge shows available versus total nodes (flagging drained nodes when a host switches out of compute mode). Click **Switch Models** (or either VRAM meter) to open the Fleet Model Switcher strip, cycle an LLM runtime target (such as Caldera, Avalon profiles, or Ollama), diffusion checkpoint, or ComfyUI workflow, and send an asynchronous switch request. If a host is mid-generation or mid-render, the control service returns HTTP 409 and refuses the switch until you either wait for idle or toggle **Force**.

<a id="chapter-model-lab-params"></a>

### Learn parameters with Simple, Lab and JSON

The right-hand **Parameter Lab** drawer adapts to the active mode and offers three progressive disclosure tiers:

1. **Simple** shows everyday essentials (`temperature`, `max_tokens`, `reasoning_effort`, `enable_thinking`, `logprobs` in Text Lab; `steps`, `cfg_scale`, `width`, `height` in Image Lab).
2. **Lab** adds local-inference samplers (`min_p`, `top_p`, `top_k`, `dry_multiplier`, `xtc_probability`, `repeat_penalty`, `sampler`, `scheduler`, `denoising_strength`, `lock_seed`).
3. **JSON** shows the active target URL, sticky `X-Session-Id` header, and live indented wire payload built by [`generix/apps/model-lab/params.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/model-lab/params.lisp) as you adjust controls.

Click or move any knob to update the **Field Guide** card below it with a practical explanation and sweet-spot range.

<a id="chapter-model-lab-text"></a>

### Inspect token choices in Text Lab

In **Text Lab**, the top routing strip lets you pick the inference **Route** (the session-sticky multi-node router, a direct primary or secondary compute host, or Ollama), the target **Model**, and the per-turn **Effort** (`auto`, `none`, `low`, `medium`, `high`, `xhigh`, `max` for Caldera/Basalt runtimes). Each window carries an `X-Session-Id` affinity key so repeated turns stay pinned to the same backend's KV cache; click **New Sticky** (or call [`ml-app-reset-session`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/model-lab/model-lab.lisp#L452)) to open a fresh lane. When requests pass through the router, the timings readout shows which backend node served the turn and whether sticky affinity hit.

Switch between **Token X-Ray**, **A/B Compare**, and **Context**:

- **Token X-Ray** shades each generated token by its sampling probability when `logprobs` is enabled. Click any token to inspect its top-5 candidate distribution and click `[Branch]` on a runner-up to prefill the reply from that exact word.
- **A/B Compare** runs the same prompt under two sampler presets side by side (`temperature 0.25 / min_p 0.08` versus `temperature 1.05 / dry_multiplier 0.80`).
- **Context** shows prompt/KV-cache telemetry and an **Assistant Prefill** field for steering exact opening tokens.

Use **+ Buffer** to attach the active Super-Workbench buffer, **Keep on Shelf** to pin the reply on the Object Shelf, **Send -> Image** to pipe text straight into Image Lab, or **Clip Lab Card** to save a reproducible Markdown note.

<a id="chapter-model-lab-image"></a>

### Sweep diffusion settings in Image Lab

**Image Lab** opens with a model-family guardrail banner powered by [`diffusion-family-guardrail`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/model-lab/params.lisp#L349) and an **Apply Defaults** button so distilled turbo models (low CFG, few steps) and full SDXL checkpoints (higher CFG, more steps, negative prompts) start in their working range.

- Toggle **Prompt Anatomy** chips (`Subject`, `Lighting`, `Style`, `Camera`, `LoRA`) on a locked seed to isolate how one fragment changes the picture.
- Switch the viewport between **Single Canvas**, **X/Y Sweep Grid** (**Run 3x3 Sweep** across `CFG` and `steps`; click any cell to load its exact parameters), and **Wipe Compare** (drag horizontally across the canvas to compare the active render against the previous render).
- Use the bottom **Pipelines** bar to inject a pinned Object Shelf color swatch, pin a finished render back to the Shelf, or jump straight into **Director** for a vision critique.

<a id="chapter-model-lab-director"></a>

### Run a text-to-image loop in Director

Switch to **Director** to run a three-step multimodal loop without leaving the window: enter a rough idea, click **1. Expand (LLM)** to tailor a prompt for the active diffusion model family, click **2. Render** to generate an image, and click **3. Critique (Vision)** to send the rendered PNG to a vision-capable local LLM for concrete prompt or parameter refinements. **Voice Lab** provides a Kokoro voice-blend slider and audition trigger in the same shell.

### Under the hood

<a id="chapter-model-lab-offline"></a>

#### Exercise Model Lab offline in the Listener

[`generix/apps/model-lab/fleet.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/model-lab/fleet.lisp) separates live HTTP execution from `mock-model-lab-backend`. You can test parameter guardrails, chip compilation, and the Tier 2 self-check without touching any network host:

```lisp
(generix.model-lab:diffusion-family-guardrail "z_image_turbo-Q4_K")
(generix.model-lab:compile-prompt-chips (generix.model-lab:default-prompt-chips))
(generix.model-lab:model-lab-package-self-check)
```

Live mode switching, tier changes, route selection, and reasoning effort can also be scripted directly on an open `model-lab-app` via [`ml-app-set-mode`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/model-lab/model-lab.lisp#L387), [`ml-app-set-param-tier`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/model-lab/model-lab.lisp#L403), [`ml-app-set-llm-route`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/model-lab/model-lab.lisp#L412), [`ml-app-set-llm-model`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/model-lab/model-lab.lisp#L428), and [`ml-app-set-reasoning-effort`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/model-lab/model-lab.lisp#L439).

### System design

<a id="chapter-model-lab-design"></a>

#### Zero-allocation rendering and Tier 2 hot-loading

Custom views in [`generix/apps/model-lab/views.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/model-lab/views.lisp) (`ml-vram-gauge`, `ml-token-xray-view`, `ml-image-canvas-view`) cache layout rectangles, integer percentages, and resolved theme colors on state or theme changes, and blit RGBA images directly through `canvas-sap` using `canvas-scale-fp`. Background network requests post completion events to an `async-channel` drained by `poll-model-lab`, keeping steady-state idle polling and 64-frame rendering at 0 bytes (verified in [`generix/tests/test-model-lab.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/tests/test-model-lab.lisp)).

[`generix/apps/model-lab/generix-pkg-model-lab.asd`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/model-lab/generix-pkg-model-lab.asd) packages the app as a pure Common Lisp Tier 2 system depending only on `generix/base`, `generix/agentic`, and `generix/image-studio`, so updates precompile and verify via [`model-lab-package-self-check`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/model-lab/model-lab.lisp#L1566) in an isolated worker before hot-loading into a running desktop.

[LLM Studio](#chapter-llm-studio) · [Diffusion Studio](#chapter-diffusion-studio)

[Back to contents](#contents)

---

<a id="chapter-hacker-news"></a>

## 14 · Find one story worth revisiting

> **Needs review.** Last checked against 2026-12-23 generix@4336b9f. This preview uses different or uncommitted sources.

Suppose you remember a discussion about a Lisp compiler. You want the original article, one good reply and a way to come back tomorrow. Each of those has a different address. The article belongs to its publisher, the reply to a Hacker News discussion and the bookmark to your local reader.

Run [`open-smallweb`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/folio.lisp#L594) from [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376) to open [Folio](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/folio.lisp#L590) without fetching a page. On a first visit, try a sample from Pine Ridge. **Sources**, down the left side, leads to the library, the networks, your subscriptions and your bookmarks. Press `s` to hide or show it.

<a id="chapter-hacker-news-layout"></a>

### Move between a list and a post

1. Choose **Hacker News** under **Networks**. The list fills the window with one story per line. Look for its points, replies, site and age.
2. Click a title. The list moves beside the story, and the replies take the rest of the window. Press `h` or Escape for the full list. Your place in it is kept. Press `l` to return to the replies.
3. Press `w` to hide the list beside the replies and `s` to hide **Sources**. Press them again to bring both back. In a narrow window the list and the reader take turns. **List** and **Sources** then appear as buttons.
4. Look at the address field. It names the place you are reading, such as `Hacker News / Top`. Press `Ctrl+L`, type `!technology@lemmy.world` and press Return to go straight to a Lemmy community. `@user@server` opens a Mastodon account and `#tag` opens a tag. Press `Alt+Left` to come back.

A web address in that field brings up a question. Choose **Subscribe** for an RSS or Atom feed or **Open in browser** for a page. Folio contacts nobody until you answer. **Menu** holds **Accounts**, **Previews**, **Samples** and **Shortcuts**. Press `?` for every key.

You can update Folio from [Epoch](SYSTEM.md#chapter-generations) while its window is open. The window moves to the new version and starts from your last local page. Connected accounts stay connected. A desktop older than generation 021 refuses this version and keeps the Folio it has.

<a id="chapter-hacker-news-search"></a>

### Narrow the list

1. Choose **Hacker News** or run [`open-hacker-news`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/reader.lisp#L939). Both use the same Folio window. Opening a public list while online contacts the provider. Browsing adds nothing to **Unread**. Refresh is manual.
2. Open the **Show** menu and try **Top**, **Best**, **New**, **Ask**, **Show** or **Jobs**. The numbers beside them are keys. Press `/`, enter `Lisp compiler` and press Return. The query goes to Algolia, so leave private names out. Choose another feed to leave search.
3. Toggle **Boosted** to see only local matches. Toggle it off to recover the other results. Use `j` and `k` to highlight a title. Watch the discussion stay put. Press Return or click the title to request its replies.
4. In **Discussion**, replies fill the reader pane and rewrap as you hide or restore the list and **Sources**. Use `z` to fold a branch, `Z` to fold or expand all, and `n` and `p` to jump between top-level replies. The words on the selected reply act on that reply. **Profile** there fetches the commenter's details. **Submitter** looks up the author of the story. Press Escape to close the profile.
5. Press `Tab` to move between the list and the replies. Press `r` to retry the focused pane after a failure. The rows you already have stay in place.

**Story** uses the matching feed text when available, then falls back to the submission. A link to a publisher can arrive without article text. Try `f` for numbered links here. The same key in the list toggles **Boosted**. **Source** separates the HN discussion address from the article address. Lowercase `o` requests the article in the default browser and uppercase `O` requests the discussion. For the browser bridges, choose **Firefox / Nyxt / copy**. If neither bridge is connected, Folio tries the clipboard.

<a id="chapter-hacker-news-matches"></a>

### Follow the same article on Lobsters

![The feed and both submissions point to the same compiler article. Switch to HN to return to willow’s folded reply.](../examples/figures/matched-news.png)

*One article, two discussions. The feed and both submissions point to the same compiler article. Switch to HN to return to willow’s folded reply.*

1. Choose **Sources → Lobsters**. Try **Hottest**, **Newest** or **Active**. Press `/`, type `#lisp` and press Return to read that tag. **Load 25 more** at the end of the list, or `m`, adds the next page. An open discussion stays where it is. If the service asks you to slow down, wait before retrying with `r`.
2. Open a submission. Its tags appear above the title. Fold one branch with `z`. The **Also in** row offers **Feed**, **HN**, **Lobsters**, **Lemmy** and **Mastodon** when Folio has seen the same article in more than one place. Each discussion button shows the reply count. If several submissions on one network match, choose one from the list.
3. Choose **Feed** for the entry from your library. Reading a discussion leaves that entry's unread flag alone. Opening **Feed** marks it read. The **Story** tab also lets you read the matching text while keeping the submission selected.
4. Choose **HN**, then **Lobsters**. Each discussion remembers its selection, folds and scroll position. The first time you open a discussion, Folio requests replies only from the network you chose.
5. To check a surprising match, choose **Source** and compare the two addresses. **Separate this submission** removes it from the group. Return to the same submission and choose **Source → Restore article matches** to undo that choice.

Matching happens in this window using public article links from lists you have browsed and entries in your local library. A matching title alone means nothing. Different paths, query order or fragments keep articles apart. Folio never asks another network to search for a match.

<a id="chapter-hacker-news-lemmy"></a>

### Keep one Lemmy community in your inbox

![North supplies the replies to a post from the radio community. Add to Inbox keeps a local copy.](../examples/figures/lemmy.png)

*Reading through a second server. North supplies the replies to a post from the radio community. Add to Inbox keeps a local copy.*

1. Choose **Sources → Lemmy**. Type a browsing server such as `lemmy.world` in the address field and press Return. Folio supports public Lemmy 0.19 servers with API v3. If you see a version or access warning, choose another public server.
2. Press `/`, type `!technology` and press Return. For a community hosted elsewhere, enter its full name, such as `!technology@lemmy.world`. A server name in the same field changes the browsing server. Your browsing server must know that community. It supplies the posts and replies.
3. Try **Local** for communities hosted on the browsing server, then **All** for the wider public list it knows. Use the menu beside **Show** to sort by **Hot**, **New**, **Active** or **Top day** and try **Load 25 more**. Keys `1`, `2` and `3` switch between **Community**, **Local** and **All**.
4. Return to **Community** and choose **Add to Inbox**. Open **Unread**. Only posts from communities you explicitly include join your feed entries. Loading another page or refreshing the community list with `r` updates this local copy. Folio never follows a community on your behalf.
5. Open a post. **Discussion** names the community and the server supplying the replies. They include replies written on other servers. Compare the two addresses in **Source**. The local number belongs to the browsing server. **Open original discussion** uses the address supplied by the original publisher.
6. Find the community under **Lemmy** in **Sources**. Open it there to read your copy offline. Choose **Remove from Inbox** to stop including it. Removing it leaves **Saved** and **Replies** intact. Use `4` or `5` to find them.

A post or community marked NSFW stays hidden until you choose **Show content**. Folio excludes these posts from matching and the local inbox. The inbox keeps up to 100 posts per community and server in `lemmy-inbox.json`. Saved items and read flags live separately in `lemmy.json`. Lemmy clips go to `Clippings/Lemmy/`.

<a id="chapter-hacker-news-mastodon"></a>

### Read a Mastodon account without signing in

![Lee boosted Mira’s post. Browse account opens Mira’s public posts. Ben’s reply stays behind its warning until you select it and choose Show.](../examples/figures/mastodon.png)

*Who wrote the post? Lee boosted Mira’s post. Browse account opens Mira’s public posts. Ben’s reply stays behind its warning until you select it and choose Show.*

1. Choose **Sources → Mastodon**, type `mastodon.social` and press Return. Press `/`, type `@mastodon` and press Return. Try a remote address such as `@user@server` or a hashtag such as `#opensource`. Your browsing server has to know the account.
2. **Local** shows public posts from this server. **Federated** includes other servers it knows about. Some servers require login for these timelines. Try a public account, a tag or another server if you see that message. Use `1`, `2`, `3` and `4` for **Local**, **Federated**, **Account** and **Tag**.
3. Open a post. On a boost, look for the original author below the name of the person who shared it. **Browse account** opens that author's posts. **Earlier posts** shows the available parent chain. The replies may have gaps because the server only knows part of a conversation.
4. Choose **Show content** to reveal a warning or select a reply and choose **Show** on it. Returning with **Back** closes the warning again. Clips keep the warning in place of the text. **Media** shows descriptions, above the post for the post and on a reply for that reply. Opening an attachment in your browser contacts its host.
5. From **Account**, choose **Add to Inbox**. Only the public posts by that account join your local inbox. Boosts, sensitive posts and display-only responses stay out. Loading another account page or pressing `r` updates your copy. This public copy requires no login, follow or automatic polling.
6. Find the account under **Mastodon** in **Sources**. Open it there to read your copy offline. **Remove from Inbox** drops it. Removing it leaves **Saved** (`5`) and **Replies** (`6`) intact.

Folio keeps up to 100 posts per account and browsing server in `mastodon-inbox.json`. It stores saved posts, saved replies and read flags in `mastodon.json`. Find clips in `Clippings/Mastodon/`.

<a id="chapter-hacker-news-previews"></a>

### Preview an image or link

![The illustration and its description come with Folio. Choose Menu, then Previews, to fold the picture or keep just the description.](../examples/figures/folio-previews.png)

*Pine Ridge offline. The illustration and its description come with Folio. Choose Menu, then Previews, to fold the picture or keep just the description.*

1. Choose **Menu → Samples** and open **A packet from Pine Ridge**. Choose **Menu → Previews** and then **Ask first**. The picture folds away. Choose **Show image details** to see it again.
2. Compare **Text only**, which keeps links and image descriptions, with **Inline**, which shows local pictures and summaries supplied by a public feed or server. Try the change offline.
3. On a public post or a feed entry, try **Preview link** or **Load image**. Check the address and choose **Load once** or **Cancel**. Loading contacts that host and reveals your network address. A thumbnail needs its own approval. Opening a warning with **Show content** sends no image request. Use **Hide content** in Discussion to close it again.
4. Use **Clear downloaded previews** to drop the pictures and summaries you fetched. Folio keeps up to six in this window. The links survive a failed request or a trip offline.

Folio can read PNG images. JPEG, WebP and GIF previews also need `ffmpeg`. Only the first frame is shown. An image over 4 MiB or 4,194,304 pixels exceeds the preview limit. A link may have no summary, or its page may redirect to a different site. You can still open the original.

<a id="chapter-hacker-news-accounts"></a>

### Open a personal list

![Connect a personal list or check how a service handles sign-in. Close returns to the article.](../examples/figures/folio-accounts.png)

*Choose a reading account. Connect a personal list or check how a service handles sign-in. Close returns to the article.*

Choose **Menu → Accounts**. Your public document stays open underneath. Pick the service you want to read.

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

1. If your own library is open, choose **Menu → Samples**. Open **chate.io** under **Feeds and places**. This radio sunset and its two links work offline. To visit the live site separately, type `gopher://chate.io/1` in the address field and press Return.
2. Look at the tower in **ANSI**, then switch to **Plain**. The colors disappear and the tower stays in place. **Escapes** shows the instructions behind the picture. Changing views uses the same local copy.
3. On a narrow screen, choose **Fit** to see the whole picture. Choose **80 cols** for larger letters and use the horizontal scrollbar to see the other side. Press `f` to number the links. Follow **Network map.txt** and use **Back** to return.

The controls appear on pages with artwork or formatting. **Save** keeps the artwork for offline reading. **Clip** keeps the text you see, without the terminal commands.

<a id="chapter-hacker-news-save"></a>

### Decide what to keep

Press `b` to save a submission. Choose **Save** on one reply, or press `B`, then click **Online** to work offline. Open the **Show** menu and compare **Saved posts** and **Saved replies**. The first keeps the submission at the time of saving. The second opens the selected comment with its ancestors. Neither archives the publisher's page or every reply. The browser actions are blocked offline.

Choose **Unsave** on it to remove that reply. Pressing `b` again on the saved story removes its snapshot and leaves your reading history intact. Click **Offline** to go online again.

Try `i` in the list to inspect a [`hn-story`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/protocol.lisp#L327). In the discussion, select a reply and try `i` again for a [`hn-comment`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/protocol.lisp#L330). Pressing `a` offers the selected object to [Agent Desk](SESSIONS.md#chapter-agents-at-your-desk). Use `c` to preview a Markdown clipping. Check the author, story and reply permalink. Escape cancels. **Write to Notes** creates a new file in `Clippings/HN/`. Notes can sync to another machine. Unsaving in Folio leaves the clipping intact.

In **Saved** in the library, each network has its own **Posts** and **Replies**. Lobsters keeps its snapshots and read flags in `generix/smallweb/lobsters.json` under your data directory. Your choices about separating submissions live in `separate.json` alongside it. A saved reply can include a placeholder for a missing parent.

<a id="chapter-hacker-news-migration"></a>

#### Recover older saves

On first use, Folio reads the standalone reader's `~/.local/share/generix/hn-state.sexp`. It writes its own versioned `generix/smallweb/hacker-news.json` under the data directory, normally `~/.local/share/`. The feed library is separate. If import fails, preserve the files, restore a valid legacy copy from backup and retry. Once the new file exists it takes precedence. Restore that file from backup if it becomes unreadable.

Folio is now the only Hacker News reader. The old file stays intact, so opening the source cannot overwrite the original saves. Only Folio’s JSON file includes replies you saved after moving. Back up that file before attempting recovery.

Existing Listener forms such as `(generix.hacker-news:open-hacker-news :feed :best)` still open Folio. The old package name is an alias for `generix.folio-hn`. There is no separate window or mode switch.

### Under the hood

<a id="chapter-hacker-news-filter"></a>

#### Filter without fetching

Open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L1619). Paste this single line and click **Eval**. Which titles survive? The two bindings last only for the experiment.

```lisp
(let ((generix.folio-hn:*hn-mute-domains* '("quiet")) (generix.folio-hn:*hn-boost-predicates* (list (cons "LONG" (lambda (s) (> (generix.folio-hn:story-descendants s) 5)))))) (flet ((story (title n) (generix.folio-hn:make-hn-story :title title :domain title :descendants n))) (mapcar #'generix.folio-hn:story-title (generix.folio-hn:hn-apply-filters (list (story "first" 6) (story "quiet" 40) (story "last" 20)) :boosted-only-p t))))
```

Read the `=>` line for `("first" "last")`. Raise the threshold to 10 and only `"last"` remains. [`hn-apply-filters`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/protocol.lisp#L532) drops muted stories before testing boosts. A mute pattern matches a substring of the domain or the full URL, ignoring case. Keep these predicates cheap. They run when the desktop rebuilds the list, and an error inside a predicate can look like a missed match.

<a id="chapter-hacker-news-profile"></a>

#### Is a byline a profile?

A story already contains its author's name. To see what a profile adds, ask the local sample provider for one. This form constructs its own mock and sends no request.

```lisp
(generix.folio-hn:hn-fetch-user (make-instance 'generix.folio-hn:mock-hn-backend) "lisper")
```

Look for `lisper (14820 karma)`. The answer is a [`hn-user`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/protocol.lisp#L351). Inspect it for the creation time and About text. If you were adding profiles to a story list, calling [`hn-fetch-user`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/protocol.lisp#L470) for every visible byline could turn one page of stories into a page of extra requests. Fetch the selected profile once and check the author again before displaying a late reply.

#### What does +3 count?

Suppose you loaded a discussion at 12 comments. [`hn-mark-story-read`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/store.lisp#L53) recorded 12 even if you read only the first reply. A fresh feed record with 15 descendants can now show +3. The calculation in [`generix/apps/smallweb/hn/store.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/store.lisp) subtracts the previous count and clamps the result at zero. Deletions can mask additions. Highlighting another row leaves the count alone.

### System design

<a id="chapter-hacker-news-order"></a>

#### Two sources of order, two kinds of delay

Find the five fetch and search operations in [`hn-backend-protocol`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/protocol.lisp#L460). Boosting and muting are absent. For the provider's part in the order, look at [`hn-fetch-feed`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/protocol.lisp#L462) in [`generix/apps/smallweb/hn/backends.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/backends.lisp). The normal **Best** path asks Algolia for stories above 150 points. Its fallback uses the Firebase best-stories list. **Top** uses a front-page tag or the Firebase top-stories list. Both normally request up to 30. A change in order after retry can start at the provider. To reproduce ranking complaints, record the source, received IDs and surviving IDs separately.

[`hn-fetch-comments`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/protocol.lisp#L466) tries an Algolia tree and can fall back to individual Firebase items. The defaults cap the result at 120 comments and depth 8 with roots at zero. A fallback that can't get any usable replies because a request failed reports an error. A successful request can still produce an empty list, for instance when only deleted leaves remain. If one child arrives and another request fails, the first is usable. Check what you have before clipping a reply.

<a id="chapter-hacker-news-identity"></a>

#### Can two stories get mixed up?

![Folio has returned to the compiler story. Its earlier request cannot fill this discussion.](../examples/figures/waiting.png)

*Waiting for replies. Folio has returned to the compiler story. Its earlier request cannot fill this discussion.*

![The reply from maple is nested under willow’s question. The OP badge marks the submitter.](../examples/figures/replies.png)

*The current discussion. The reply from maple is nested under willow’s question. The OP badge marks the submitter.*

Imagine clicking story 5, then story 8, then story 5 again before the first request returns. Pick which replies belong on screen before reading the checks.

1. The reader in [`generix/apps/smallweb/hn/reader.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/reader.lisp) keeps a highlighted row separate from the open discussion. Pressing Return starts a new request when you change stories. Selecting the same story again while its discussion is loading shares the pending request.
2. Folio keeps a separate identity for list and detail requests in [`generix/apps/smallweb/hn/provider.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/provider.lisp). Only the third operation matches the current detail, even though the first has the same story ID. The same check applies to failures. The queue in [`generix/apps/smallweb/folio.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/folio.lisp) keeps one pending request per kind, with the visible detail first.
3. A saved reply starts at the selection. The store walks the parent IDs to the root and validates the chain before publishing the new file. In [`generix/apps/smallweb/hn/store.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/store.lisp), each stored ID carries its provider and instance. Folio's clip preview checks the selection against the submission and includes only the selected reply.

Try the local fixture in [`generix/tests/test-folio-hn.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/tests/test-folio-hn.lisp). Predict which comments survive if you save a nested reply and reopen it offline. The check compares both IDs and the number of provider calls.

<a id="chapter-hacker-news-rows"></a>

#### What does a long list cost to paint?

The index can show thirty rows on every frame. In [`generix/apps/smallweb/hn/widgets.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/widgets.lisp), each row keeps its shortened title and its column text. They change only when the list, the width or the font changes. The shared controls in [`generix/apps/smallweb/controls.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/controls.lisp) follow the same rule. Predict what a paint allocates once the rows are warm, then run [`generix/tests/folio-dock.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/tests/folio-dock.lisp). It paints the index, the docked list and an open menu 60 times each and expects 0 bytes. It also resizes the window from 340 to 1,600 pixels and looks for controls that overlap or leave the window.

#### Why a reply can have a missing parent

The list in [`generix/apps/smallweb/hn/lobsters.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/lobsters.lisp) supplies a [`lobster-story`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/protocol.lisp#L345). A discussion returns a flat array of replies. Folio follows parent IDs to place each [`lobster-comment`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/protocol.lisp#L348) under its parent. An unavailable parent gets a placeholder. A cycle fails the request. Folio displays up to 120 rows, with top-level replies at depth zero and the last visible level at eight.

Try the fixture in [`generix/tests/folio-lobsters.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/tests/folio-lobsters.lisp). Two submissions share a title, but only one has the feed entry's link. In [`generix/apps/smallweb/hn/matches.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/matches.lisp), the match ignores scheme and hostname case and removes the default port. The network and native ID still identify each submission. Saving a reply on one network leaves the other untouched.

#### Whose post 42 is this?

Try the two servers in [`generix/tests/folio-lemmy.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/tests/folio-lemmy.lisp). Each has a post 42 and a reply 11. The provider in [`generix/apps/smallweb/hn/lemmy.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/lemmy.lisp) keeps the server name with each local ID. It asks for replies with `type_=All`. Without that option a server may return only the replies written by its own members, and a busy post from elsewhere looks silent. A [`lemmy-story`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/protocol.lisp#L339) and its [`lemmy-comment`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/protocol.lisp#L342) also carry their original federated addresses. Folio checks those addresses when loading a thread. A second server can rank and number the same article differently. The local list in [`generix/apps/smallweb/hn/communities.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/communities.lisp) preserves the server you chose.

#### Who shared the post?

In [`generix/tests/folio-mastodon.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/tests/folio-mastodon.lisp), two people share the same post. The reader in [`generix/apps/smallweb/hn/mastodon.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/mastodon.lisp) uses the outer boost number to find the next page. The original post number and browsing server identify the [`mastodon-story`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/protocol.lisp#L333). Each [`mastodon-comment`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/protocol.lisp#L336) keeps its own warning. The controls in [`generix/apps/smallweb/hn/timelines.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/hn/timelines.lisp) reset reveals when restoring a view.

#### Can a picture change a link?

For a [`gopher-item`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/protocol.lisp#L36), [`generix/apps/smallweb/pages.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/pages.lisp) separates the address fields first. Drawing a label over an earlier word cannot change the link. The display text uses UTF-8 with a CP437 fallback for older bulletin board art.

The parser in [`generix/apps/smallweb/gopher-art.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/gopher-art.lisp) can move a cursor, set colors and erase cells within an 80-column grid. It ignores clipboard requests, terminal queries and link commands. The widget in [`generix/apps/smallweb/gopher-view.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/gopher-view.lisp) draws that grid. The **Escapes** view shows up to 8,192 characters per block. The shelf in [`generix/apps/smallweb/library.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/library.lisp) keeps the original display text alongside the rendered words. The offline checks in [`generix/tests/folio-gopher-art.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/tests/folio-gopher-art.lisp) reload a saved menu and verify both the colors and the destination.

#### Where do the credentials go?

The feed parser in [`generix/apps/smallweb/feeds.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/feeds.lisp) records an image address and description. The reader in [`generix/apps/smallweb/previews.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/previews.lisp) makes each approved request through the public transport. Every redirect must remain on the same origin. The preview sends no cookies, account credentials or referring page.

The masked input in [`generix/lisp/ui-secret.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/ui-secret.lisp) accepts a per-field capacity of up to 4,096 characters. [`generix/apps/smallweb/accounts.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/accounts.lisp) passes credentials through standard input to a separate HTTPS request with redirects disabled. [`generix/apps/smallweb/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/protocol.lisp) keeps request details out of printed representations. The checks in [`generix/tests/folio-reading.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/tests/folio-reading.lisp) cover switching users on one server and disconnecting before a reply arrives.

For Gemini, [`generix/apps/smallweb/transport.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/smallweb/transport.lisp) passes the chosen file path to [`generix/c/folio_tls.c`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/c/folio_tls.c) for one connection. The helper checks the server key during the handshake before it sends the client certificate. The local server in [`generix/tests/test-folio-transports.py`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/tests/test-folio-transports.py) changes keys to check this behavior.

### See also

[Nyxt Browser Desk](#chapter-nyxt) · [LLM Studio](#chapter-llm-studio)

[Back to contents](#contents)

---

<a id="chapter-irc"></a>

## 15 · Return to your IRC channels

> **Needs review.** Last checked against 2026-12-20 generix@01184e6. This preview uses different or uncommitted sources.

Open [IRC](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/irc/irc.lisp#L549) from Applications or run [`open-irc`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/apps.lisp#L19). Opening the window and choosing a saved profile leave the network idle. **Connect** starts a real connection.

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

Expect `(19 20)`. Replace `é` with `e` and both counts become 19. [`format-irc-line`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/irc/protocol.lisp#L94) checks a 510-byte body. The worker adds the two bytes for CRLF. The composer also reserves space for the sender mask the server adds when forwarding. Before seeing your mask it estimates the username and host. Try `/me` to see the nine extra bytes reserved for an action.

### System design

The connection form keeps settings in `generix/irc.tsv` under the XDG configuration directory. Only an opted-in login gets a record in the separate owner-only `irc.credentials` file. IRC checks ownership and mode `0600` before reading. The connection worker handles authentication. A SASL failure ends registration. NickServ identification happens after the welcome and before the desktop requests channels.

The worker parses replies with [`parse-irc-line`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/irc/protocol.lisp#L58). On the desktop, [`poll-irc`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/irc/irc.lisp#L451) drains each connection independently. A join request can fail, so the desktop waits for your membership event before recording a new room. A disconnect clears live rosters while preserving the list for the next login. Unsaved profiles keep this list only until you close the window.

[Back to contents](#contents)

---

<a id="chapter-signal"></a>

## 16 · Inspect stations, find routes and open a shell

> **Needs review.** Last checked against no recorded version. This preview uses different or uncommitted sources.

You want to confirm whether a LoRa link carried a packet, check radio health, discover a route to a remote bridge, or open an authenticated `rnsh` emergency shell without memorizing 32-character destination hashes.

Run [`open-signal`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/signal/signal.lisp#L714) on the host attached to your Reticulum radio or LAN transport. [Generix Signal](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/signal/signal.lisp#L710) reads its local shared Reticulum instance. The time beside **LOCAL** belongs to the last snapshot. Use **Refresh** or **F5** to take another.

<a id="chapter-signal-compare"></a>

### Compare two readings and check RF health

1. Select the RNode in **Station**. Check its reported PHY parameters (`frequency`, `bandwidth`, `SF`, `CR`, `txpower`) and the RF health strip (`Noise`, `Air`, `Load`, `Qual`, temperature and battery). An **INTERF** warning badge flags non-decoding RF energy inside the radio passband, such as a peer transmitting with mismatched modulation settings.
2. Press **Refresh**, then **Mark baseline**. This records the displayed counters in the window while the radio keeps counting.
3. Have the peer send a fresh announce. Press **Refresh** and compare **RX gain** on the radio and LAN rows. Each row counts all bytes received there since the mark.
4. In **Target**, enter a peer name, interface name, or partial destination hash. Select the row and check the full 32-character hash. **Show interface** links its cached route to the station row. **Watch** keeps one destination visible across filters and refreshes. **Clear** removes the watch.

A LAN path and zero new radio bytes leave radio reception unconfirmed. Even a fresh one-hop radio path only tells you what this station cached; use **Probe** to verify live round-trip reachability.

A dash in **RX gain** means the comparison broke, for example after an interface disappeared or a counter dropped. Mark again. The plot uses bytes between successive readings, so a long pause can produce a taller peak even at a steady rate.

<a id="chapter-signal-easymode"></a>

### Save peers, discover routes and open a shell

Signal keeps passive observations separate from active transmissions: nothing is transmitted until you press an action button.

1. **Bookmark a destination:** Select any cached route or paste a 32-character hexadecimal hash into **Target**, then choose **Save Peer**. Give it a friendly name (for example `Home Bridge Shell`), pick a kind (`Shell`, `Probe`, `LXMF`, or `Peer`), and optionally enter the host's `rnstransport.probe` hash so **Probe** targets the probe responder automatically. Bookmarks are stored as pure-data s-expressions in `~/.config/generix/signal-peers.sexp` and remain selectable even when the path table is cold (`No path`).
2. **Find Route:** Press **Find Route** to run a bounded `rnpath` lookup for the selected hash, display the outcome in the result banner, and refresh the path table and hop diagram.
3. **Probe:** Press **Probe** to run a bounded one-packet `rnprobe` check against the peer's probe hash (or the selected hash itself) and inspect the reported round-trip time, hop count, RSSI, SNR, and link quality.
4. **Open Shell:** Press **Open Shell** to launch a native Generix PTY terminal window running `rnsh` against the selected destination (`--rnsconfig`, `--identity ~/.config/rnsh/identity`, `-w 30`). The terminal stays open on exit so connection errors or authentication messages remain visible.
5. **Check your client identity:** Press **My ID** to read this machine's local `rnsh` identity hash (from `rnsh -p`) so you can add it to the remote listener's `allowed_identities` allowlist.

<a id="chapter-signal-recover"></a>

### Start, stop or recover a station

**UNAVAILABLE** means there is no successful sample for the local instance. **STALE** keeps the previous readings visible after a failed refresh.

- On hosts with a per-user `cl-init` `:rnsd` drop-in (`~/.config/lilac/services.d/*rnsd*.lisp`, such as a non-autostart portable radio daemon), Signal shows **Start Radio** / **Stop Radio** in the toolbar and a **Start Radio (rnsd)** button in the offline card.
- Otherwise, start `rnsd` or Sideband on the host and press **Refresh**.
- Signal resolves Python from `GENERIX_SIGNAL_PYTHON`, then `~/venvs/reticulum/bin/python`, then `python3`, and locates `rnpath`, `rnprobe`, and `rnsh` beside that interpreter. Set `GENERIX_SIGNAL_CONFIG` for a nonstandard Reticulum configuration directory and `GENERIX_SIGNAL_RNSH_IDENTITY` for a custom `rnsh` key file.

For an offline comparison, choose **Simulate**, then **LAN only**, **Radio RX**, or **No reception**. Mark a baseline and click **Sample**. Active transmission controls (`Find Route`, `Probe`, `Open Shell`) remain disabled in simulation mode. **Use local** discards the simulation and reads the local instance again.

### Under the hood

<a id="chapter-signal-fixture"></a>

#### Predict the counter that moves

In the LAN example, what would happen if Signal used the total across both interfaces? The apparent radio gain could be 187 bytes. Run the offline self-check used by the Tier 2 package worker in a Listener:

```lisp
(generix.signal:signal-package-self-check)
```

The result includes `:ok t` and the current [`signal-package-version`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/signal/model.lisp#L283). [`signal-package-self-check`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/signal/model.lisp#L287) verifies counter attribution, hash normalization, peer bookmark lookup, linked probe target selection, and RF health / interference formatting without invoking Python or transmitting on any radio.

In [`generix/apps/signal/model.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/signal/model.lisp), `traffic-series` walks backwards until a counter falls or an interface disappears, and the v0.1.0 `port`, `route`, and `sample` structure layouts stay unchanged while RF health (`rf-metrics`), bookmarks (`peer-bookmark`), and active results (`action-report`) live in separate structures so Tier 2 hot-loads never redefine existing structure layouts incompatibly.

### System design

<a id="chapter-signal-ownership"></a>

#### Who owns the radio and active actions?

Reticulum owns the interfaces and path table. Passive refreshes run [`generix/apps/signal/snapshot.py`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/signal/snapshot.py) in a bounded worker using a temporary client configuration with no radio interfaces and an allowlisted JSON field set.

Explicit user actions (`Find Route`, `Probe`, `My ID`, and per-user `cl-init` `:rnsd` start/stop) run bounded child processes via [`generix/apps/signal/telemetry.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/signal/telemetry.lisp) on a worker thread and deliver structured `action-report` values back to the desktop poller. **Open Shell** launches a standalone native PTY terminal window via `generix.terminal:launch-native-terminal` with `:auto-close-p nil`. Switching sources retires pending mailboxes so a late reply from an earlier station cannot overwrite current data.

### See also

[Activity Monitor](#chapter-activity-monitor) · [Hardware Rack](#chapter-hardware-rack)

[Back to contents](#contents)

---

<a id="chapter-voyager"></a>

## 17 · Browse the web with Voyager

> **Needs review.** Last checked against no recorded version. This preview uses different or uncommitted sources.

You want a fast, Lisp-programmable daily browser inside Generix that works on both Wayland and pure direct KMS (`--backend kms`) without pulling GTK or Wayland libraries into the compositor, while keeping RAM tight on constrained hardware such as a 4 GB ARM64 laptop. [Voyager](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/voyager-ui.lisp#L1539) pairs native Generix chrome (`generix.ui` + `:gpu-ui`) with an isolated out-of-process **WPE WebKit 2.54+** engine (`voyager-wpe`), leaving [Firefox Modeline](#chapter-firefox) available as the escape hatch for banking, DRM, or browser extensions.

<a id="chapter-voyager-groups"></a>

### Open Voyager and organize persistent tab groups

Open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376) and run [`open-voyager`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/voyager-ui.lisp#L1543) (or [`voyager-open-url`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/voyager-ui.lisp#L1569) to jump directly to an address), or evaluate `(generix.voyager:voyager-open-window)` in the Listener.

Voyager renders its own Litho / Motif / Classic chrome around the live web viewport:

- **Collapsible vertical tab rail:** Click group headers to collapse or expand named tab groups, click `+` for a new tab, click `G` for a new group, or press `Ctrl+B` ([`web-toggle-rail`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/voyager-ui.lisp#L949)) to hide the rail when you need full width.
- **Close vs. delete tab groups:** Click `_` on a group header (or `Ctrl+Space g x`, [`voyager-close-group`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/session-store.lisp#L223)) to **close** a group — hiding it from the active list and unloading all its live tabs to `:hibernated` (0 MB WebKit RAM) while preserving its URLs under a `CLOSED (N)` section in the rail so you can reopen it anytime (click to reopen, or `Ctrl+Space g u`, [`voyager-reopen-group`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/session-store.lisp#L239)). Click `x` on a group header (or `Ctrl+Space g d`, [`voyager-delete-group`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/session-store.lisp#L250)) to **delete** a group permanently, unloading its live tabs and removing its tab records from the session file.
- **Zero-RAM session persistence across reboots:** Named tab groups, tab URLs, titles, scroll positions, closed groups, and collapsed states persist as S-expressions under `~/.local/state/generix/voyager/session.sexp`. When Generix restarts, every restored tab comes back **`:hibernated`** (0 MB WebKit RAM) and wakes lazily when selected ([`web-wake-tab`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/voyager-ui.lisp#L755)).
- **Detach to BSP tiles:** Pop any tab out into its own tiled Generix window ([`web-detach-tab`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/voyager-ui.lisp#L1064)) and merge it back into the main window when finished ([`web-absorb-window`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/voyager-ui.lisp#L1075)).
- **Zen mode:** Toggle distraction-free full-viewport chrome ([`web-toggle-zen`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/voyager-ui.lisp#L937)) to reclaim vertical pixels on compact screens.
- **Zero idle engine footprint:** Closing the last Voyager window stops `voyager-wpe` cleanly ([`voyager-stop-engine`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/protocol.lisp#L492)) so no background WebKit processes linger when you are not browsing.

<a id="chapter-voyager-keys"></a>

### Navigate with modeless chords, Spacemacs leader, and `:gpu-ui` hints

Voyager avoids modal input traps so bare keys pass directly to web applications (such as Gmail `j`/`k`/`c`/`e` or text inputs) whenever the web viewport has focus:

- **Contextual cheatsheet:** Press `Super+/` while Voyager is focused to view its modeless chords, Spacemacs leader groups, and tab-group actions in Generix's live keymap cheatsheet.
- **Modeless chords:** `Ctrl+L` focuses the omnibox, `Ctrl+T` / `Ctrl+W` open or close tabs, `Ctrl+Tab` / `Ctrl+Shift+Tab` cycle tabs, `Alt+Left` / `Alt+Right` step history, `Ctrl+R` reloads, `Ctrl+F` opens find-in-page (with live match count), `Ctrl+=` / `Ctrl+-` / `Ctrl+0` adjust zoom ([`web-set-zoom`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/voyager-ui.lisp#L986)), and `Ctrl+B` toggles the vertical tab rail and reflows the live viewport. Middle-click or `Ctrl+Click` on a link opens it in a background tab without stealing focus.
- **Two-way clipboard & inline dialogs:** `Ctrl+C` / `Ctrl+V` sync bidirectionally between webpages and Generix's compositor clipboard over direct `GXBR`. JavaScript `alert`/`confirm`/`prompt` dialogs ([`web-reply-script-dialog`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/voyager-ui.lisp#L1028)), `<input type="file">` uploads ([`web-reply-file-chooser`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/voyager-ui.lisp#L1040)), and inline group rename (`Ctrl+Space g r`) open a non-blocking prompt strip inside Voyager chrome.
- **Spacemacs-style leader key:** Press `Ctrl+Space` (configurable via `*voyager-leader-key*`, [`voyager-enter-leader`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/voyager-ui.lisp#L1123)) to open the `:gpu-ui` Which-Key leader HUD directly over the live page:
  - `f` — **Follow link** ([`voyager-enter-hints`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/voyager-ui.lisp#L1090)): scans visible interactive elements in an isolated `"voyager-chrome"` script world and composites prefix-free home-row badges (`A S D F G H J K L`) at 120 Hz via `:gpu-ui` without mutating page DOM. Works even when untrusted page JavaScript is disabled.
  - `t` — Tab actions (`n` new, `d` close, `p` detach to BSP tile, `a` absorb, `h` hibernate, `u` reopen closed, `c` trust pending TLS cert once, `C` trust & remember cert SHA-256 via [`web-allow-tls`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/voyager-ui.lisp#L1009)).
  - `g` — Group actions (`n` new group, `r` rename inline, `c` collapse/expand, `x` close group keeping URLs, `u` reopen closed group, `d` permanently delete group).
  - `j` — Toggle JavaScript for the active host ([`web-toggle-js`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/voyager-ui.lisp#L920)).
  - `p` — Toggle Desktop / Reform policy profile.
  - `z` — Toggle Zen chrome.
  - `s` — Desktop integrations (`c` clip URL/selection to Object Shelf via [`web-clip-to-shelf`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/integrations.lisp#L108), `f` read in Folio via [`web-read-in-folio`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/integrations.lisp#L137), `p` explicit credential fill via [`web-fill-password`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/integrations.lisp#L170), `o` open current URL in Firefox escape hatch).
  - `r` — Reload active tab.
- **Meta-Run integration:** Type `v ` in [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376) to search live and hibernated Voyager tabs, bookmarks, and history across all persistent groups.

<a id="chapter-voyager-policy"></a>

### Desktop vs. Reform (`--minimal`) resource policy

Voyager chooses its default resource policy automatically from the session profile (or `*voyager-profile-mode*`):

- **Desktop profile:** JavaScript enabled by default, native compiled Safari JSON content-blocker (`WebKitUserContentFilterStore`) blocking ad/tracker domains, and up to `12` live tabs before LRU hibernation.
- **Reform (`--minimal` or ARM64/`etnaviv`) profile:** Untrusted page JavaScript disabled by default (`enable-javascript-markup=FALSE`) with an explicit allowlist for daily web apps (such as Gmail, Reddit, and GitHub), automatic `www.reddit.com` -> `old.reddit.com` rewrite, third-party webfonts blocked in the compiled filter, `WEBKIT_CACHE_MODEL_DOCUMENT_VIEWER`, tight `WebKitMemoryPressureSettings`, smooth scrolling, WebGL, and the back/forward page cache disabled, and a `2`-tab live WebProcess LRU budget ([`voyager-enforce-live-tab-budget`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/session-store.lisp#L500)) that exempts keep-alive / pinned tabs. On ARM64 / `etnaviv` GPUs, [`voyager-prefer-shm-p`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/protocol.lisp#L48) automatically selects `--shm` and launches `voyager-wpe` with `WEBKIT_DISABLE_DMABUF_RENDERER=1`, `WEBKIT_DISABLE_COMPOSITING_MODE=1`, `WEBKIT_USE_SINGLE_WEB_PROCESS=1`, and `G_SLICE=always-malloc` to bypass tiled DMA-BUF readback stalls and extra WebProcess forks; [`generix/apps/voyager/c/surface_gxbr.c`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/c/surface_gxbr.c) also diffs SHM frames by row and skips identical commits to keep texture upload bandwidth low.

Non-ephemeral profiles persist cookies to SQLite (`cookies.sqlite`) and `localStorage` under `~/.local/state/generix/voyager/profiles/` across daemon restarts, while [`web-sync-scroll`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/voyager-ui.lisp#L1051) captures vertical scroll offsets so hibernated tabs restore their reading position on wake. Per-site overrides save to `~/.local/state/generix/voyager/policy.sexp` and survive restarts.

<a id="chapter-voyager-tls"></a>

### Handle self-signed and local-CA TLS certificates

When a site presents an untrusted, expired, or hostname-mismatched TLS certificate, `voyager-wpe` intercepts `WebKitWebView::load-failed-with-tls-errors` instead of silently showing a blank viewport. Voyager detaches the embedded surface for that tab, records the host, URL, certificate error flags, and SHA-256 DER fingerprint (`web-tab-tls-error`), and draws a native warning card inside the viewport (network failures, WebProcess terminations, and `voyager-wpe` daemon crashes likewise transition affected tabs to a native `:crashed` recovery card with the exit signal and last error line, so pressing `Ctrl+R` or clicking **Reload Tab** cleanly respawns `voyager-wpe` and reloads the page). Daemon stderr and async-signal-safe crash backtraces are written to `~/.local/state/generix/voyager/voyager-wpe.log`.

- **Trust Once** (`Ctrl+Space t c` or `(generix.voyager:web-allow-tls)`): calls `webkit_network_session_allow_tls_certificate_for_host` for that exact certificate and hostname for the current `voyager-wpe` session only and reloads immediately.
- **Trust & Remember** (`Ctrl+Space t C` or `(generix.voyager:web-allow-tls tab t)`, backed by [`voyager-trust-tls-pin`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/session-store.lisp#L471) / [`voyager-revoke-tls-pin`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/session-store.lisp#L483)): persists `(host . sha256-fingerprint)` in `~/.local/state/generix/voyager/tls-pins.sexp` and syncs it to `voyager-wpe` on startup so trusted internal services load without prompting again across restarts while still rejecting any rotated or mismatched certificate on the same host.

### Under the hood

<a id="chapter-voyager-inspect"></a>

#### Inspect policy resolution and hint labels offline

Open [`Super+l`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L1619) and check how Voyager resolves a URL under the Reform policy and generates prefix-free link-hint labels without starting `voyager-wpe`:

```lisp
(multiple-value-bind (pol rewritten)
    (generix.voyager:resolve-site-policy "https://www.reddit.com/r/lisp" :reform-p t)
  (list :js (generix.voyager:web-policy-js-p pol)
        :rewritten rewritten
        :hints (generix.voyager:voyager-generate-hint-labels 12)
        :self-check (generix.voyager:voyager-package-self-check)))
```

Predict before running: `www.reddit.com` rewrites to `old.reddit.com` with `:js T`, 12 labels contain no prefix collisions, and [`voyager-package-self-check`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/voyager-ui.lisp#L1648) returns `(:OK T :APP :VOYAGER :VERSION "0.2.1")`.

To run both headless verification suites — the core suite ([`generix/tests/test-voyager.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/tests/test-voyager.lisp)) and the externally-grounded conformance suite ([`generix/tests/test-voyager-conformance.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/tests/test-voyager-conformance.lisp), covering W3C UI Events input/scroll/clipboard/resize, the upstream `WebKitGLib` embedder contract + `badssl` TLS pin matrix, and Qutebrowser-style hibernation/Reform SHM flows) — run:

```sh
make -C ../generix test-voyager test-voyager-conformance
```

### System design

<a id="chapter-voyager-architecture"></a>

#### Zero HAL entanglement and three-layer isolation

Voyager keeps `generix-desktop` and every display HAL (`c/hal.h`, `build/libhal_kms.so`, `build/libhal_wlroots.so`) 100% free of WebKit, GLib, GStreamer, and GTK linkage so the core compositor remains portable to minimal and future bare-metal kernels:

1. **Generic Tier 1 embedded foreign surface (`lisp/tier1.lisp`, `lisp/session-input.lisp`):** Native Lisp windows gain five unboxed embedded-surface slots attached via [`surface-entry-attach-foreign-surface`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/tier1.lisp#L144) and claimed before BSP insertion via [`register-embedded-surface-claimer`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/tier1.lisp#L117) using a random per-session nonce. During frame emission, `HAL_OP_FOREIGN_SURFACE` is emitted *between* native chrome and `%emit-window-gpu-quads`, allowing `:gpu-ui` link-hint badges and the leader HUD to composite cleanly over live web pixels. Closing or killing the foreign surface automatically detaches the slot ([`surface-entry-detach-foreign-surface`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/tier1.lisp#L154)) without faulting Generix.
2. **Engine-agnostic control protocol (`VYGR` v1):** [`generix/apps/voyager/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/protocol.lisp) spawns `voyager-wpe` (resolved from `<gen>/bin/voyager-wpe`, `<gen>/build/voyager-wpe`, `apps/voyager/c/voyager-wpe`, or `PATH`) and exchanges length-prefixed S-expressions over a private `AF_UNIX` stream socket. All chrome, policy, tab groups, history, and hints remain in Lisp.
3. **Out-of-process WPE WebKit daemon (`apps/voyager/c/`):** [`generix/apps/voyager/c/engine_wpe.c`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/c/engine_wpe.c) manages `WebKitWebContext`, `WebKitNetworkSession`, `WebKitUserContentFilterStore`, synchronous `create` (`related-view`) OAuth popups, and the isolated `"voyager-chrome"` script world (keeping `enable-javascript=TRUE` while toggling `enable-javascript-markup` so Voyager's own hint scanner and Folio extractor continue working on JS-blocked pages). Pixel presentation is pluggable: [`generix/apps/voyager/c/surface_gxbr.c`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/c/surface_gxbr.c) speaks `GXBR` v2 directly into `libhal_kms.so` with zero Wayland sockets (zero-copy DMA-BUF or persistent `memfd` SHM fallback via `--shm` / `VOYAGER_GXBR_SHM=1`), while [`generix/apps/voyager/c/surface_wayland.c`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/voyager/c/surface_wayland.c) handles Wayland and headless modes.

### See also

[Firefox Modeline](#chapter-firefox) · [Nyxt Browser Desk](#chapter-nyxt) · [The compositor](BUILD.md#chapter-compositor) · [Themes and motion](DESKTOP.md#chapter-themes)

[Back to contents](#contents)

---

<a id="chapter-akiba"></a>

## 18 · Browse Amazon Japan in English with USD totals

> **Needs review.** Last checked against no recorded version. This preview uses different or uncommitted sources.

Run [`open-akiba`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/akiba/akiba.lisp#L1498) (or toggle with [`toggle-akiba`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/akiba/akiba.lisp#L1502)) to launch [Akiba - Amazon Japan Browser](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/akiba/akiba.lisp#L1482), a native Generix Master-Detail browser for Amazon Japan (`amazon.co.jp`) with English query expansion, live mid-market JPY-to-USD conversion, inline image gallery with Vision OCR, and a multi-item Japan Rabbit basket estimator.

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

The plist returns `:ok t` after exercising mock search, 24h/7d cache hits, lazy product loading, [`japan-rabbit-estimate`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/akiba/protocol.lisp#L499), Watchlist/Basket mutators, and headless UI construction.

<a id="chapter-akiba-mcp"></a>

#### Check MCP tool registration

When Super-Workbench is loaded, Akiba registers four MCP tools. [`akiba_search`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/akiba/akiba.lisp#L1425) and [`akiba_product`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/akiba/akiba.lisp#L1435) use the same cache as the desktop window. A cache miss can spend a Canopy credit. For a local check, pass the `list` action to [`akiba_watchlist`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/akiba/akiba.lisp#L1444) or [`akiba_basket`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/akiba/akiba.lisp#L1452) and compare the ASINs with the corresponding tab. The `add` and `remove` actions change that stored list.

### System design

<a id="chapter-akiba-architecture"></a>

#### Process boundaries and allocation budget

- **Network and LLM isolation:** [`generix/apps/akiba/backends.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/akiba/backends.lisp) runs HTTPS/HTTP requests via bounded `curl` argument vectors (`generix.async:run-bounded-command`, zero shell interpolation) on worker threads and posts completed replies through a lock-free channel drained by `poll-akiba`.
- **Persistence:** [`generix/apps/akiba/state.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/akiba/state.lisp) writes `cache.sexp` and `library.sexp` atomically under `$XDG_STATE_HOME/generix/akiba/` and reads them with `*read-eval*` bound to `nil`.
- **Rendering and idle cost:** [`generix/apps/akiba/akiba.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/akiba/akiba.lisp) switches Browse, Watchlist, and Basket through `ui-deck` and pre-formats readout strings on state updates so steady-state idle frames allocate 0 B.

### See also

[LLM Studio](#chapter-llm-studio) · [Folio networks](#chapter-hacker-news)

[Back to contents](#contents)

---

<a id="chapter-generix-tube"></a>

## 19 · Watch YouTube with Generix Tube

> **Needs review.** Last checked against no recorded version. This preview uses different or uncommitted sources.

**Generix Tube** is a lightweight, keyboard-first YouTube browser and player frontend built on `generix.ui` and backed by a LAN `generix-tube` companion daemon. Heavy work—`yt-dlp` stream extraction, JavaScript challenge solving, InnerTube recommendations/related/comments, Atom RSS subscription polling, and PNG thumbnail resizing—runs on the companion daemon while the Generix desktop stays fast and allocates **0 bytes** while idle.

### Opening and configuring Generix Tube

Launch Generix Tube from Meta-Run with [`open-generix-tube`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/tube-ui.lisp#L2227), or open a specific video URL directly with [`generix-tube-open-url`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/tube-ui.lisp#L2233).

Configure the companion daemon endpoint using [`generix-tube-url`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L17) (or `~/.config/generix-tube/url` / `GENERIX_TUBE_URL`), a `0600` bearer token file at [`generix-tube-token-file`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L20), and an optional custom CA certificate at [`generix-tube-ca-cert`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L23). Preferred resolution is controlled by [`generix-tube-quality`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L26) (`:best`, `:1080p`, `:720p`, `:480p`). Playback backend selection is controlled by [`generix-tube-player-backend`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L32) (`:auto`, `:gxbr-mpv`, or `:mpv-ipc`), with optional overrides [`generix-tube-gxbr-mpv-binary`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L35), [`generix-tube-gxbr-shm-p`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L38), and [`generix-tube-mpv-binary`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L29).

### Daily workflow and shortcuts

- **Navigation tabs (`1`–`7`):** Switch between personalized **Home** recommendations (`1`), chronological RSS **Feed** (`2`), **Find** / Search (`3`), persistent **Queue** (`4`), authenticated **Watch Later** (`5`), **History** (`6`), and **Subscriptions** (`7`).
- **Browse & search:** Move through rows with `j`/`k`, arrow keys, or single-click; double-click or press `Enter` to play; press `/` to focus the search/URL bar (accepts queries, direct YouTube URLs, or `@handle` subscriptions while on the Subs tab).
- **Embedded video, Theater mode, Pop-Out & Fullscreen:** Pressing `Enter` or clicking **Play** plays video embedded directly inside Generix Tube's right-hand 16:9 viewport. Click the viewport (or press `Space`) to pause/resume, double-click the viewport (or press `f` / **Full**) for edge-to-edge fullscreen, press `T` (**Theater**, `Esc` to exit) to expand the video to fill the entire Generix Tube window while keeping the bottom controls dock visible, or press `p` (**Pop Out** / **Dock**) to detach the video surface into its own focused window and dock it back without interrupting playback.
- **Video controls dock & configurable captions:** Drag or click the bottom seek scrubber (with chapter ticks), skip `-10s` / `+10s` (`Left`/`Right` or `[`/`]`, hold `Shift` for `+/-30s`), step Prev/Next video (`<` / `>`), adjust volume (`-`/`=` or drag the volume bar), toggle mute (`v`), cycle speed, toggle live WebVTT captions (`C` / **CC** via [`tube-toggle-captions`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/tube-ui.lisp#L822)), or open the inline **Caption Style** bar (`S` / **CC+** via [`tube-toggle-sub-style-bar`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/tube-ui.lisp#L801)) to adjust size (`A-`/`A+`), text color, background box / outline-only mode, vertical position, and auto-captions live without restarting playback. Exact styling defaults persist in [`generix-tube-sub-lang`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L41), [`generix-tube-sub-auto-p`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L44), [`generix-tube-sub-size`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L47), [`generix-tube-sub-color`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L50), [`generix-tube-sub-bg-color`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L53), [`generix-tube-sub-border-color`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L56), [`generix-tube-sub-border-size`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L59), [`generix-tube-sub-pos`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L62), and [`generix-tube-sub-font`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L65).
- **Detail pane (`i` / `c` / `t` / `n` / `m`):** Inspect stream presets and description (`i`), click or jump to chapters (`c`), load searchable timestamped transcripts (`t`), browse **Up Next / Related** videos (`n`), or read paginated top **Comments** (`m`).
- **LispAmp source & 1-key audio handoff (`a`):** Generix Tube registers [`tube-deck-source`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/mpv-backend.lisp#L696) (`"Generix Tube"`) in LispAmp's **Sources** list so LispAmp can control live Generix Tube video directly—including play/pause, seek, volume, mute, repeat, and a dedicated video-controls bar (`-10s`, `+10s`, `Theater`, `Pop Out`/`Dock`, `Full`, `CC`, `Show Tube`). Pressing `a` stops video playback and hands the audio-only Opus/AAC stream to LispAmp at the exact current timestamp.
- **Queue, Watched & Object Shelf:** Press `q` to toggle queue membership, `w` to toggle watched state, and `s` to pin the video URL (including live timestamp) to the Object Shelf.

### Under the hood

#### Pluggable video playback: native GXBR v2 `generix-mpv` daemon & `mpv` IPC fallback

Video playback is isolated behind [`video-player-protocol`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L288) in `apps/generix-tube/protocol.lisp`. On startup, [`make-default-tube-player`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/gxbr-mpv-backend.lisp#L638) automatically selects [`gxbr-mpv-backend`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/gxbr-mpv-backend.lisp#L136) whenever [`find-generix-mpv-binary`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/gxbr-mpv-backend.lisp#L32) finds the standalone `generix-mpv` daemon and the active session exposes a Tier 0 `GXBR` bridge socket; otherwise it falls back to [`mpv-ipc-backend`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/mpv-backend.lisp#L138).

- **`generix-mpv` (`c/generix_mpv/`, zero-Wayland Option 1):** A compact C11 daemon (~64 KiB, zero Wayland/wlroots/GTK/GLib/`libhal_*` linkage) wrapping `libmpv`. It speaks 4-byte length-prefixed S-expressions over `AF_UNIX` to [`gxbr-mpv-backend`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/gxbr-mpv-backend.lisp#L136) and streams frames directly into `libhal_kms.so` over `GXBR` v2:
  - **Fast path (`:dmabuf`):** Surfaceless DRM/GBM/EGL GLES context + 2-slot GBM BO FBO ring sending zero-copy `KMS_B2K_SURFACE_COMMIT_DMABUF` (`SCM_RIGHTS`) frames with `hwdec=auto-safe`.
  - **Universal fallback (`:shm`):** `MPV_RENDER_API_TYPE_SW` (`bgr0`) writing straight into a persistent `memfd` (`KMS_B2K_SURFACE_COMMIT_SHM`) for software renderers, headless tests, or `{setting:generix-tube-gxbr-shm-p} t`.
  - One persistent daemon stays alive across video switches (gapless track switching on the same GXBR surface ID, instant resize on Theater/Pop-Out/Fullscreen, live `:load-sub` / `:set-sub-style` caption attachment and styling via [`tube-fetch-subtitle-vtt`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/client.lisp#L558), [`player-load-subtitle`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L308), [`player-set-subtitle-style`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L310), [`player-has-subtitle-p`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L312), [`player-captions-visible-p`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/protocol.lisp#L314), and [`tube-apply-subtitle-style`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/tube-ui.lisp#L787)) and sleeps in `poll()` at 0% CPU when paused or idle.
- **`mpv-ipc-backend` (Option 2 fallback):** Launches external `mpv` with `--input-ipc-server`, `--wayland-app-id`, and per-header `--http-header-fields-append` flags over pure SBCL `sb-bsd-sockets` JSON IPC. [`mock-video-player-backend`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/mpv-backend.lisp#L430) supports deterministic headless testing.

During [`tube-register-integrations`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/tube-ui.lisp#L2279), Generix Tube registers a Tier 1 embedded-surface claimer (`generix.tier1:register-embedded-surface-claimer`) matching each player's nonce-authenticated `generix-mpv:` or `generix-tube-mpv:` surface tag. When the foreign surface maps, Generix claims it before BSP/tabbed placement and composites it directly inside Generix Tube's video rect at 0 B/frame via `surface-entry-attach-foreign-surface`. [`tube-toggle-popout`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/tube-ui.lisp#L612) and [`tube-toggle-fullscreen`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/tube-ui.lisp#L652) detach/unhide and re-dock the live foreign surface on demand without restarting playback.

#### LispAmp audio handoff

[`tube-lispamp-backend`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/mpv-backend.lisp#L534) subclasses `generix.lispamp:audio-source` and implements `audio-deck-protocol` over `mpv --no-video` JSON IPC. Calling [`tube-handoff-to-lispamp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/mpv-backend.lisp#L931) (or pressing `a` via [`tube-handoff-selected-to-lispamp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/tube-ui.lisp#L1515)) stops any active video surface, launches the audio-only stream at the exact current second, and opens LispAmp attached to that backend.

#### Secret hygiene and 0 B idle discipline

All HTTP requests in `apps/generix-tube/client.lisp` invoke bounded `curl --config -` so URLs and bearer tokens are passed strictly via stdin (never process arguments) and zeroed after each call. Steady-state rendering caches all formatted strings and embedded surface coordinates on state transitions, and both the session poller and [`gxbr-mpv-backend`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/gxbr-mpv-backend.lisp#L136)'s non-blocking `read` path allocate 0 bytes when idle.

#### Tier 2 live package

Generix Tube ships as a pure Common Lisp Tier 2 live package (`generix-pkg-generix-tube`, version reported by [`generix-tube-package-version`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/tube-ui.lisp#L2304) and verified in an isolated worker by [`generix-tube-package-self-check`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/generix-tube/tube-ui.lisp#L2308)).

[Back to contents](#contents)

---

<a id="chapter-nyxt"></a>

## 20 · Bring a browser page into Workbench

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

After following an article from [Folio networks](#chapter-hacker-news), you have two similar tabs open. You want to keep a passage from the article alongside your code. First find the browser buffer you already have. Opening its URL again can lose your place or repeat a request.

<a id="chapter-nyxt-connect"></a>

### Check the connection

Opening [Nyxt Browser Desk](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/nyxt-bridge/nyxt-bridge.lisp#L1097) can reveal recent history, bookmarks, open pages and text from the active page. Choosing a harmless page in Nyxt limits the active excerpt. Other titles and URLs can still appear. On a shared screen use the [offline example](#chapter-nyxt-reply) or wait until you have privacy.

Open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376) and enter `>open-nyxt-bridge`. The Desk asks a separate Nyxt process for a snapshot.

**WORKING** means a request is in flight. Wait for **CONNECTED** and read the counts at the bottom. **Refresh** asks again. Old rows can remain visible when the browser goes **OFFLINE**. An oversized reply can even leave **CONNECTED** showing above an old list. Check the message as well as the lamp.

If the connection is missing, first check that Nyxt is running with the Generix bridge loaded under the same account. A stock browser window alone won't answer this request. If you only want to study the protocol, use the local exercise below.

<a id="chapter-nyxt-install"></a>

#### Before installing

While offline, **[G] Install** can have keyboard focus when the window opens. The `g` key outside the filter can run the installer immediately. **Copy config** replaces the clipboard with generated source for review. The preset changes browser behavior, including key bindings and appearance, and enables a local endpoint that evaluates Lisp in Nyxt. Treat access to it as control of the browser.

If you choose to install, first preserve both `nyxt/config.lisp` and `nyxt/generix.lisp` under your XDG config directory, usually `~/.config`. Record which files were absent. The command [`nyxt-generate-generix-config`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/nyxt-bridge/nyxt-bridge.lisp#L817) returns preset text without writing files. **[G] Install** replaces `generix.lisp` and appends a loader to `config.lisp` if the exact loader text isn't present. Inspect both files even after an installation error. The first write can succeed before the second fails.

Restart Nyxt after saving work, then click **Refresh**. **Sync theme** runs [`nyxt-sync-theme`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/nyxt-bridge/nyxt-bridge.lisp#L853) to push the active desktop theme into Nyxt. Leave that button alone if you want to preserve the browser’s current colors. To roll back, quit Nyxt and restore the previous versions. For newly created files remove only what the installer added, preserving later edits. Restart to load your old configuration.

<a id="chapter-nyxt-splice"></a>

### Reuse the right page

1. On **Buffers**, enter part of a title in **Filter or URL**. Stop typing and look at the list. Filtering searches titles and URLs locally across all three tabs. **Return can open a page.** A plain word leaves the selected row as the destination.
2. Select the matching buffer and check the preview. **Focus** uses [`nyxt-focus-buffer`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/nyxt-bridge/nyxt-bridge.lisp#L837) to switch Nyxt to this [`nyxt-buffer`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/nyxt-bridge/nyxt-bridge.lisp#L285) by ID. Return to the Desk and refresh. The ordinary snapshot requests an excerpt for the current buffer only. Blank excerpts in other rows are normal.
3. Reselect the buffer if necessary and click **Splice to Workbench**. Look for **Note added to Workbench**. For a live buffer the command is [`nyxt-splice-buffer-to-workbench`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/nyxt-bridge/nyxt-bridge.lisp#L866). The new editor buffer named `Nyxt` followed by the ID contains a quoted list with title, URL and excerpt. Save it separately if you want it later. The excerpt comes from the beginning of the page's body text, up to 480 characters. Highlighting a sentence in the browser doesn't select the passage for this button.
4. Compare **Bookmarks** and **History**. Clear the field before selecting an entry to open. If the field starts with lowercase `http://` or `https://`, that address wins over the highlighted row. **Open URL** uses [`nyxt-open-url`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/nyxt-bridge/nyxt-bridge.lisp#L844) to request a new focused buffer. A [`nyxt-bookmark`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/nyxt-bridge/nyxt-bridge.lisp#L286) and a [`nyxt-history-entry`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/nyxt-bridge/nyxt-bridge.lisp#L287) both supply a URL through their common [`nyxt-resource`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/nyxt-bridge/nyxt-bridge.lisp#L284) type. The bridge accepts up to 4096 characters and rejects spaces and control characters at or below character code 32.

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

The bridge makes two choices. Inside Nyxt it can ask for a specific buffer by ID. On the desktop [`focus-nyxt-window`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/nyxt-bridge/nyxt-bridge.lisp#L347) looks for the first surface matching its Nyxt test. It follows that window to its Activity and checks the surface ID again. With several browser windows, a successful buffer switch can still leave you looking at the wrong window. Refresh the buffer list and compare the URL before copying anything.

<a id="chapter-nyxt-reply"></a>

#### Rehearse a browser reply

Try this one line with [`Super+l`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L1619) and **Eval**. It uses the bridge's internal decoder with a made-up buffer. No browser or socket is involved.

```lisp
(let* ((row '("7" "A proof" "https://example.invalid/" "web" "First lemma")) (data (list "snapshot" "7" (list row) nil nil))) (generix.nyxt-bridge::decode-reply :snapshot (write-to-string data :pretty nil)))
```

The second element names the active buffer. The last three elements hold buffers, bookmarks and history. Replace `(list row)` with `(list row row)` to trigger **Invalid Nyxt result**. Two buffers with ID 7 would make **Focus** ambiguous. The decoder requires five strings per row and unique keys inside each group.

Trace `intern-row` in [`generix/apps/nyxt-bridge/nyxt-bridge.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/nyxt-bridge/nyxt-bridge.lisp). The identity includes endpoint, kind and key. A second snapshot with the same buffer ID and a different title updates the existing Lisp object. A reference kept by an inspector can therefore change. The Workbench splice contains printed strings from one moment.

### System design

<a id="chapter-nyxt-policy"></a>

#### Where should the rule change?

Suppose the two buttons should always honor the selection. Who needs the change? The desktop constructs `browser-source` in [`generix/apps/nyxt-bridge/nyxt-bridge.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/nyxt-bridge/nyxt-bridge.lisp). That code runs inside Nyxt, reads the body and sends a `splice` reply. The keystroke runs `generix-splice-to-workbench` in the installed preset. Its `generix-buffer-excerpt` checks the selection first and sends a `splice-workbench` event.

Look at the two inputs to `workbench-note`. Each has room for exactly one excerpt. By then, the passage the first route discarded is gone. Fixing the common note formatter is too late. One possible change would give both routes the same browser-side extraction function. That would also require deciding what the Desk should do with an older installed preset.

The offline test in `tests/network-apps.lisp` passes invented replies through the real decoders and note formatter with the window opener replaced. The difference between the two results survives. That establishes what Workbench would receive given those replies. It leaves browser focus, selection and the installed preset to check in Nyxt.

<a id="chapter-nyxt-bridge"></a>

#### One connection in each direction

[`refresh-nyxt`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/nyxt-bridge/nyxt-bridge.lisp#L604) schedules a request. The browser side in [`generix/apps/nyxt-bridge/nyxt-preset.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/nyxt-bridge/nyxt-preset.lisp) evaluates a form, dispatching work to the renderer thread. The default address is the dedicated `generix/nyxt-bridge.sock` under the user's runtime directory. Keep it private. The reverse event listener in Generix accepts a limited vocabulary including snapshots and clipboard changes. Those are data messages with application effects.

[`poll-nyxt`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/nyxt-bridge/nyxt-bridge.lisp#L609) publishes completed work on the desktop thread. If the response exceeds 512 KiB, the previous view survives. A timeout tells you when the desktop stopped waiting. A browser may still have opened the page. Check Nyxt before repeating **Open URL**. A useful repair would label old rows with the last successful snapshot time and show the pending destination separately. That decision belongs in the Desk, where both facts meet.

### See also

[Folio networks](#chapter-hacker-news) · [LLM Studio](#chapter-llm-studio)

[Back to contents](#contents)

---

<a id="chapter-firefox"></a>

## 21 · Keep Firefox tabs visible in a Vim modeline

> **Needs review.** Last checked against no recorded version. This preview uses different or uncommitted sources.

You hid Firefox's horizontal tab strip with `userChrome.css` to reclaim vertical space, and now you cannot tell which tabs are open, playing audio, muted, pinned, or loading without opening Meta-Run first. Generix attaches a single-line compositor tab strip flush to the bottom of every Firefox window so tabs stay legible without duplicating browser chrome.

<a id="chapter-firefox-modeline"></a>

### Switch and configure the tab modeline

Install the zero-eval native messaging bridge and minimal single-bar stylesheet once from the Generix checkout:

```sh
apps/firefox-bridge/install.sh --userchrome
```

Load the extension from `apps/firefox-bridge/extension/manifest.json` (temporarily via `about:debugging`, or permanently after signing with `--sign`). Restart Firefox so `userChrome.css` hides `#TabsToolbar` while the native host pushes live tab snapshots to Generix.

By default, [`firefox-tab-bar-mode`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/firefox-modeline.lisp#L16) is `:modeline` (20 px tall at the bottom of each Firefox window). You can switch modes live without restarting Firefox:

1. From inside Firefox, press `SPC b t` (or click **Cycle Tab Modeline** in the bridge popup) to cycle `:modeline` (20 px) -> `:full` (26 px with wider titles and a `MOD` button) -> `:hidden` (0 px).
2. From Generix, run [`firefox-cycle-tab-bar-mode`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/firefox-modeline.lisp#L43) in [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376), click **Tab Bar:** inside [Firefox Browser Desk](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/firefox-bridge.lisp#L1430) ([`open-firefox-bridge`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/firefox-bridge.lisp#L1434)), or change [`firefox-tab-bar-mode`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/firefox-modeline.lisp#L16) in Settings Studio.
3. Prefer Firefox's own `#TabsToolbar` styled as a 20 px modeline instead of the compositor strip? Set [`firefox-tab-bar-mode`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/firefox-modeline.lisp#L16) to `:hidden` and run `apps/firefox-bridge/install.sh --userchrome --modeline-tabs`.

Each tab segment shows its 1-based number (`1:`, `2:`, ...), title, and vector status cues for pinned, audible, muted, and loading tabs. Use `g1` through `g9` inside Firefox (or [`firefox-focus-tab-index`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/firefox-bridge.lisp#L1027)) to jump directly to a numbered tab, `J`/`K` to step tabs, or the mouse directly on the strip:

- **Left-click a tab:** runs [`firefox-focus-tab`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/firefox-bridge.lisp#L937) for that [`firefox-tab`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/firefox-bridge.lisp#L313).
- **Shift+Left-click a tab** (or left-click the pop-out window icon next to `+` when the window has two or more tabs): runs [`firefox-detach-tab`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/firefox-bridge.lisp#L1073) to split that tab out into a new browser window. You can also split the active tab from the Generix Bridge popup (**Split Tab -> New Window**, extension `v1.4.0`), `SPC b w`, `Alt+Shift+D`, or **Split Window** in [Firefox Browser Desk](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/firefox-bridge.lisp#L1430).
- **Middle-click a tab** (or left-click `x` on the active tab): runs [`firefox-close-tab`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/firefox-bridge.lisp#L944).
- **Right-click a tab:** toggles pin; Super with the right mouse button inspects the live [`firefox-tab`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/firefox-bridge.lisp#L313) object in Object Inspector.
- **Scroll wheel** over the strip: steps previous or next tab.
- **Left-click `FF n/N` or `+`:** opens Meta-Run in `%` Web mode for tab switching or opening a new tab.

When Firefox enters fullscreen (such as video playback), the compositor drops the bottom inset to zero and hides the strip automatically until fullscreen ends.

<a id="chapter-firefox-default-browser"></a>

### Default browser for desktop links

Generix uses Firefox by default when opening links from SIDE2 terminals and transcripts, Switchyard artifacts, Hacker News, and Akiba, controlled by [`default-browser`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/protocol.lisp#L794) (stock value `"firefox"`):

- When [`default-browser`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/protocol.lisp#L794) (or `$BROWSER`) prefers Firefox and the Firefox bridge is connected, HTTP(S) links open in a new tab of the running Firefox window via [`firefox-open-url`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/firefox-bridge.lisp#L1005).
- When the bridge is offline—or when opening a local `file://` HTML page—Generix resolves the browser executable via [`resolve-browser-command`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/protocol.lisp#L889) and [`browser-command-argv`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/protocol.lisp#L921) (`$BROWSER`, then [`default-browser`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/protocol.lisp#L794), then `firefox` -> `xdg-open` -> `gio open` -> `nyxt`) and launches it with Generix's Wayland environment. Desktop apps and terminals launched by Generix also receive `BROWSER` from the resolved default when unset.
- To inspect what command Generix will run without launching anything, evaluate `(generix.protocol:browser-command-argv "https://example.org/")` or `(generix.protocol:default-browser-preference)` in [`Super+l`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L1619).

### Under the hood

<a id="chapter-firefox-inspect"></a>

#### Check strip height and steady-state sync

Open [`Super+l`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L1619) and check the live tab-bar mode, pixel height, and cached tabs without touching Firefox sockets:

```lisp
(list (generix.firefox-bridge:firefox-tab-bar-mode)
      (generix.firefox-bridge:firefox-modeline-height)
      (length (generix.firefox-bridge:firefox-tabs)))
```

[`firefox-modeline-sync`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/firefox-modeline.lisp#L655) runs during workspace sync via [`register-foreign-strip-provider`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session-chrome.lisp#L2056). When no snapshot, focus, window size, setting, theme generation, or hover box changed, it returns `NIL` with zero heap allocation. Each Firefox window matches its own `windowId` against the surface title so two side-by-side Firefox windows each render only their own tabs.

To test the renderer offline across themes without a browser process, inspect [`generix/apps/firefox-bridge/firefox-modeline.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/firefox-modeline.lisp) (`firefox-modeline-render`) and `tests/test-firefox-bridge.lisp`.

### System design

<a id="chapter-firefox-ownership"></a>

#### Why the compositor owns the modeline

A WebExtension content script cannot inject UI onto privileged pages (`about:config`, `about:addons`, or extension stores) and risks covering fixed-bottom page toolbars. Putting the strip in Generix's compositor solves both:

- [`surface-entry-extra-bottom-inset`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/tier1.lisp#L58) in `lisp/tier1.lisp` reduces the height sent to Firefox in Wayland `configure` events (for both client-side and server-side decorated Firefox windows), so web content is never overlapped.
- The strip uploads as a per-surface `:firefox-modeline` GPU sub-quad positioned flush inside the active theme's frame border (`2 px` under Chroma Lithograph, `5 px` under Motif, `0 px` on CSD windows). Because `wlr_scene_node_at` hits the compositor quad rather than Firefox's Wayland surface, clicks and scroll events on the modeline never leak into the web page.
- All data crossing from Firefox (`extension/background.js` -> [`generix/apps/firefox-bridge/host/generix-firefox-host.py`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/host/generix-firefox-host.py) -> [`generix/apps/firefox-bridge/firefox-bridge.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/firefox-bridge.lisp)) is validated as pure data with `*read-eval*` disabled; neither side evaluates arbitrary Lisp or JavaScript from the peer. Starting with extension `v1.3.0`, two bounded pure-data helpers ([`firefox-ytm-like-state`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/firefox-bridge.lisp#L1146) and [`firefox-ytm-toggle-like`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/firefox-bridge/firefox-bridge.lisp#L1151)) let [LispAmp](#chapter-lispamp) query and toggle the Like button on an open `music.youtube.com` tab without exposing arbitrary script execution.

### See also

[Nyxt Browser Desk](#chapter-nyxt) · [Themes and motion](DESKTOP.md#chapter-themes) · [Settings and saves](DESKTOP.md#chapter-settings)

[Back to contents](#contents)

---

<a id="chapter-relay"></a>

## 22 · Connect an Android phone with Generix Relay

> **Needs review.** Last checked against 2026-12-21 generix@8bab311. This preview uses different or uncommitted sources.

<a id="chapter-relay-pair"></a>

### Pair a phone

Open **Applications -> Generix Relay** or run [`open-relay`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/relay/relay.lisp#L413) in Meta-Run. Choose **Try demo** to inspect the inbox, notification actions, permissions and confirmation flow without opening any network sockets.

To connect a phone on a trusted network, open KDE Connect on Android, enter the phone's private Wi-Fi or Tailscale IPv4 address (for example `192.168.1.20` or `100.64.0.5`) and choose **Connect**. Select **Generix Relay** on the phone, request pairing and compare the eight-character code on both screens before clicking **Codes match**.

Closing the Relay window while connected keeps the link parked in the **Relay** bar widget (showing battery percentage and inbox count). Click the bar widget or run [`open-relay`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/relay/relay.lisp#L413) to reopen the live desk. Clicking **Disconnect** or locking the desktop with [`lock-session`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L673) stops the worker immediately and clears private inbox items and grants.

<a id="chapter-relay-notifications"></a>

### Manage notifications

All optional permissions start off and reset on disconnect. Open the **Permissions** tab to enable only what you want for the current session:

- **Notifications** accepts phone notifications, asks KDE Connect to sync currently active alerts, and surfaces any quick reply, action button (`kdeconnect.notification.action`), mute or phone-dismissal controls the phone provides. Use **Sync alerts** to request active phone alerts again.
- **Rich desktop toasts** replaces the default generic `"New phone item"` toast with the phone app name, title and a short body preview. Clicking a toast still opens Relay directly on that item.
- **Forward desktop alerts** sends new Generix and SIDE2 desktop notifications to the phone (`kdeconnect.notification`; requires Android's Receive Notifications plugin). Relay skips its own toasts and **Passwords** notices so alerts cannot loop or leak vault activity.

Use **Send to phone** or [`send-to-phone`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/relay/relay.lisp#L423) to review a text note, trimmed web link, file or screenshot before transmitting.

### Under the hood

<a id="chapter-relay-check"></a>

#### Run the package self-check

In the [Workbench REPL](WORKBENCH.md#chapter-repl), confirm the pure policy rules, demo inbox and forwarding filters without touching sockets or disk state:

```lisp
(generix.relay:relay-package-self-check)
```

Expect a plist containing `:OK T` and the current SemVer string from [`relay-package-version`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/relay/relay.lisp#L387). The check verifies private-IPv4 filtering, loop/vault exclusion for desktop forwarding, and clean teardown on reset.

### System design

<a id="chapter-relay-worker"></a>

#### Process and TLS boundaries

The compositor owns the window, opaque presentation handles and bar widget text, while an isolated SBCL subprocess running [`generix/apps/relay/worker.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/relay/worker.lisp) owns all UDP `1716` discovery, TCP `1716-1764` control sockets, TLS 1.2+ handshakes via [`generix/c/relay_tls.c`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/c/relay_tls.c), and in-memory file staging. Both control and payload sockets check the peer certificate CN and SHA-256 pin persisted under `~/.local/state/generix/relay/`.

When the window closes while a real backend is live, Relay keeps the active instance attached to the session poller and privacy lock hook so notifications and forwarding continue at 0 B steady-state idle allocation while still guaranteeing full worker termination and state purge on screen lock. Inspect [`generix/tests/test-relay.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/tests/test-relay.lisp) and `tests/test-relay-wire.py` for the headless idle, rich-toast, forwarding, action-button and lock-teardown exercises.

### See also

- [Packages and releases](SYSTEM.md#chapter-packages) for installing and rolling back Tier 2 live packages.
- [Keyboard and pointer](DESKTOP.md#chapter-input) for locking the desktop session.

[Back to contents](#contents)

---

<a id="chapter-llm-studio"></a>

## 23 · Ask twice without losing the first answer

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

> **Deprecated:** [LLM Studio (Legacy)](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/llm-chat/llm-chat.lisp#L1799) has been superseded by [Model Lab](#chapter-model-lab) in the **Applications** menu. It remains reachable via [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376) (`>open-llm-chat`) for existing saved conversations.

You have a design question. A browser desk can keep old rows after the connection fails. Should you dim them or put an age beside each one? Ask for two designs, then explore each with a different follow-up. A fork gives you a shared starting point and two independent transcripts.

The window can probe a configured service and show saved conversations as soon as it opens. Proceed with the window exercise only on a setup where the configured destinations are appropriate. To work offline, [inspect an invented chat](#chapter-llm-studio-wire) in the Listener instead.

<a id="chapter-llm-studio-host"></a>

### Check the destination

Open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376) and enter `>open-llm-chat`. You may return to an existing [LLM Studio (Legacy)](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/llm-chat/llm-chat.lisp#L1799) window. Wait for any current response to finish. Preserve any unsent draft before starting.

- **Host** selects the [`llm-endpoint`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/llm-chat/protocol.lisp#L302) that will receive the conversation. Even cycling through choices can probe each endpoint. Check the configuration behind an unfamiliar name before using it. The word “local” in the input hint tells you nothing about where a request goes.
- **Model** cycles through choices for the current host. **Refresh** asks for a new model list and telemetry. Wait for the reply and check the model again.
- **Preset** can change the system prompt, temperature and output length limit. Changing it in an existing chat changes the instructions for the next request, with the earlier conversation still in context.

Click **New Chat**. Check **ATTACHMENTS** for **None** and read the composer. Both can retain unsent material from the last chat. Use **Clear** beside attachments to remove pending ones. Clear the text separately. Opening a saved chat can restore its model and preset while leaving the current host active. Recheck **Host** before sending anything from history.

<a id="chapter-llm-studio-branch"></a>

### Branch at a decision

1. In a clean chat with a suitable host, enter `A browser can show stale rows. Give two short designs, one using dimming and one using timestamps.` Click **Send**. Return also sends from the composer. Watch for **Streaming** followed by **Done**. The first line of your prompt supplies up to 44 characters of the sidebar title. Avoid secrets even in the first few words.
2. Click **Fork** beside **CONVERSATIONS**. Look for the branch indicator and **Branched conversation**. The sidebar button copies the whole conversation. The **Fork** on a particular turn copies the history through that message, including it.
3. In the branch send `How would the dimming design distinguish stale from disabled?` Wait for completion. Select the original in the sidebar. The dimming follow-up should be absent. Check the destination again and ask `How would the timestamp design handle a clock adjustment?`
4. Compare the first answer and the two continuations. Use the main **Inspect** on each [`llm-conversation`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/llm-chat/protocol.lisp#L308). Match **Branched From** on the fork to **ID** on the original. Then use **Inspect** on a reply. The [`llm-message`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/llm-chat/protocol.lisp#L305) carries its own role, model and endpoint. Check those fields when the host has changed since that turn. If you want to remove the exercise, identify each test chat before using **Del**. Deletion acts immediately on the active chat, and selection can advance to a different conversation. Deleting one branch leaves the other intact.

The store normally lives under `~/.local/share/generix/chats/`. Each chat has a file and the sidebar uses an index. **Clip Notes** creates a separate copy. **Present to Agent** hands off context. **Speak** can send text to a speech service. Deleting a local conversation cannot recall any of those copies or requests.

<a id="chapter-llm-studio-cancel"></a>

### Stop a long reply

Use **Stop** while a reply is streaming. Escape can first dismiss a confirmation. Look for **Stopped · turn unsaved**. The reply freezes where the desktop got to. The worker has been asked to stop. The host may have already received the entire prompt and attachments.

**Unsaved doesn't mean forgotten.** The prompt and the part of the answer you've received are still in this conversation in memory. You can even have an empty assistant turn. Stop leaves the previous file alone. A later Send in this conversation can include that partial history. Completion or an error on the new turn can then save the whole chat. To leave that context behind, use New Chat and check the composer and attachments again.

Before using **+ Buffer**, review the entire active Workbench buffer. It can include the URL and [the passage Nyxt actually sent](#chapter-nyxt-excerpt). The attachment takes the buffer name and text, including unsaved material. **+ Screenshot** can pick an existing screenshot. Check the exact file before sending. Even after **ATTACHMENTS** clears, previous messages can carry those attachments into a later request or a fork.

If a response includes code, choose **Workbench** on the [`llm-code-block`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/llm-chat/protocol.lisp#L311) you want to review. Check that block in the editor buffer before using any of it. **Eval...** asks **Trust and run**. Press Escape to cancel. Confirming evaluates Lisp **in the desktop process**. Despite the historical name, [`llm-eval-code-block-in-sandbox`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/llm-chat/state.lisp#L544) disables reader evaluation and then calls the Lisp evaluator in this image. The one-second timeout in [`generix/lisp/isolation.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/isolation.lisp) limits how long the attempt can run. Side effects can survive an error or timeout.

To carry a short description into [Diffusion Studio](#chapter-diffusion-studio), open one Studio window and save any prompt draft you care about. **Illustrate** takes up to 360 characters after trimming. Review the text before choosing **Replace prompt**. Verify the prompt in Studio. This changes a draft. Rendering still takes a separate submission. If there are zero or several Studio windows, the default handoff refuses to guess.

### Under the hood

<a id="chapter-llm-studio-wire"></a>

#### Preview the request in memory

Open [`Super+l`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L1619), paste this one line and click **Eval**. The only input is a made-up message with a tiny text attachment. No host is selected.

```lisp
(let* ((m (generix.llm-chat:make-llm-message :role :user :content "Explain." :attachments '((:buffer "example" "(+ 2 3)")))) (rows (generix.llm-chat::%format-openai-messages (list m) "Be brief."))) (list (length rows) (cdr (assoc "content" (aref rows 1) :test #'equal))))
```

Look for two rows and a string with the buffer label and code before **Explain.** The system prompt took row zero. [`llm-app-send-prompt`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/llm-chat/llm-chat.lisp#L1262) passes the conversation's messages plus the new user message to the backend. The empty assistant message visible during generation belongs to the display and is excluded from this request.

The three calls in [`llm-backend-protocol`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/llm-chat/protocol.lisp#L455) list models, probe telemetry and stream a chat. A successful model listing tests only the first of these. To diagnose a rejected conversation, compare the two formatters in [`generix/apps/llm-chat/backends.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/llm-chat/backends.lisp). Both include text attachments in the message body. An image attachment holds a path. When constructing a request, one formatter reads the file into a data URI and the Ollama formatter builds an array of encoded images. A missing file can drop out. A replacement file at the same path can send new pixels in an old conversation.

#### From bytes to a partial answer

Try a single simulated streaming event in the Listener.

```lisp
(getf (generix.llm-chat:parse-openai-sse-line "data: {\"choices\":[{\"delta\":{\"content\":\"Dim\"}}]}") :content)
```

Expect `"Dim"`. A later event could supply the rest of the sentence. [`parse-openai-sse-line`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/llm-chat/backends.lisp#L234) also recognizes `data: [DONE]`. The Ollama adapter takes newline-delimited JSON instead. The desktop receives chunks through a mailbox. When an OpenAI-compatible server omits token counts, the client can use a chunk count as its estimate. A transport chunk can contain many tokens. Treat such rates cautiously when comparing hosts.

### System design

<a id="chapter-llm-studio-identity"></a>

#### Who owns an unfinished turn?

Suppose a completion has already reached the desktop's queue while you are pressing Stop. The producer can check a cancellation flag before writing to the queue. Can that prevent the completion from being handled?

Look at [`llm-app-cancel-stream`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/llm-chat/llm-chat.lisp#L1214) and `%llm-drain-inbox` in [`generix/apps/llm-chat/llm-chat.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/llm-chat/llm-chat.lisp). The consumer checks `%llm-current-turn-p`. A matching sequence alone would admit the completion until the next Send. The desktop also requires a stream in progress, an active assistant message and the same conversation object that started the request. Stop clears that ownership immediately. The first accepted completion releases it before saving, so a second completion can't save twice.

Try predicting which files change in the Generix test `tests/test-llm-chat.lisp`. A mock holds back callbacks while the user switches conversations, forks or deletes. Switching leaves both saved chats alone. Forking explicitly saves the chosen prefix, including any selected partial turn, in the new branch. A late reply can't recreate a deleted chat. Contrast that with the draft and pending attachments, which belong to the app window across selections. A future preview of what the model will receive would have to count attachments in the outgoing history too. A check on **+ Screenshot** alone would miss images inherited through [`fork-conversation`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/llm-chat/state.lisp#L331).

For a smaller handoff, follow [`llm-illustrate-turn`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/llm-chat/state.lisp#L608) in [`generix/apps/llm-chat/state.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/llm-chat/state.lisp). A string of 400 letters becomes 360. A working destination must acknowledge the handoff. A successful result means the text reached the editor. It says nothing about whether the renderer is available or any image exists. If you're writing another receiver, return failure when there's nowhere to put the text.

### See also

[Folio networks](#chapter-hacker-news) · [Nyxt Browser Desk](#chapter-nyxt) · [Diffusion Studio](#chapter-diffusion-studio)

[Back to contents](#contents)

---

<a id="chapter-diffusion-studio"></a>

## 24 · Make a second print with one change

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

> **Deprecated:** [Diffusion Studio](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/diffusion-studio/diffusion-studio.lisp#L1270) has been superseded by [Model Lab](#chapter-model-lab) in the **Applications** menu. It remains reachable via [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376) (`>open-diffusion-studio`) and File Browser's **Send to Diffusion** action.

Will changing “dawn” to “midnight” turn a pale print dark, move its shadows or change the whole composition? Make two small prints with the same seed. The seed fixes a starting number for the generator. You can still get different images as the words, model or workflow change.

Opening [Diffusion Studio](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/diffusion-studio/diffusion-studio.lisp#L1270) can contact a saved or default endpoint, retrieve history and cache images. Use the window exercise on a renderer you have permission to use, with room for two small jobs. To study queue behavior with no renderer or files, [start with the mock queue](#chapter-diffusion-studio-queue).

<a id="chapter-diffusion-studio-render"></a>

### Make the first print

Open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376), enter `>open-diffusion-studio` and press Return. You can land in an existing window. Preserve any draft first. If a gallery item is selected, **Copy** can take that item's prompt in preference to the editor text. Check the actual text you've saved.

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

To use a saved PNG, choose **img2img** and click **From File**. Select the file in the [Browser](DESKTOP.md#chapter-files-image) and choose **Send to Diffusion**. That invokes [`send-fs-image-to-diffusion`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/diffusion-studio/diffusion-studio.lisp#L1329). Check for **img2img** and the filename back in Studio. If Studio was already open on another Activity, expect to [follow its window there](DESKTOP.md#chapter-ownership-handoff). This sets the source without queuing a render. Keep the file in place and unchanged until the job has read it.

Before submitting, check the destination. An image can leave the machine when you queue. The Playground and A1111 adapters can embed image bytes. The ComfyUI workflow builder adjusts denoise on recognized sampler nodes but doesn't upload the chosen file for you. Check what the workflow actually reads.

<a id="chapter-diffusion-studio-keep"></a>

### Keep the result

Use **Inspect** on a gallery selection. The [`generated-image`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/diffusion-studio/protocol.lisp#L271) gives you the path and settings from its [`diffusion-job`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/diffusion-studio/protocol.lisp#L268). If you get a [`diffusion-endpoint`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/diffusion-studio/protocol.lisp#L265), check for a missing selection. Copy the image out of the cache to a durable location and open the copy before cleanup. The normal cache is `~/.cache/generix/diffusion-studio/`. **Notes** writes a Markdown clipping with settings and a link. Moving or removing the cached image can break that link. Clipping the same job again can replace the corresponding note. Keep your annotations separately.

**Changing endpoints clears the gallery and the staged source.** Imagine server A has job 12 and server B has a different job 12. While B loads, an old completion notification from A can no longer select B's job. After a successful refresh the first thumbnail can become selected automatically. Recheck the endpoint, job and prompt before **Delete** or **From Selected**. Choose the source file again if you still intend to upload it. Switching endpoints leaves jobs already sent to A alone.

The local cache has a different idea of identity. ComfyUI filenames use a job ID. Two services can reuse the number. Even an endpoint-prefixed name can recur on the same service. If the picture disagrees with the metadata, stop before sharing it or using it as input. Compare the server's copy. A cache hit alone doesn't establish where the pixels came from.

Submission tries to save parameters locally before the renderer answers. Treat even a rejected prompt as potentially present in `~/.local/share/generix/diffusion-studio.sexp`. The next window can restore some parameters while leaving out the seed. Record it yourself. **Delete** acts on the selected job's history and can send a deletion request to the server. It provides no guarantee about other copies.

### Under the hood

#### Trace the source

The Browser passes a path. The object commands [`send-screenshot-to-diffusion`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/diffusion-studio/diffusion-studio.lisp#L1321) and [`send-generix-image-to-diffusion`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/diffusion-studio/diffusion-studio.lisp#L1325) can instead take a screenshot or an image from Lisp. All three arrive at [`diff-app-set-source-image`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/diffusion-studio/diffusion-studio.lisp#L489). For an image it prefers an existing file at the image's path. With no such file it writes the pixels into a fresh PNG in the Studio cache. Two quick captures can share a timestamp and still have different names. For an annotated shot, save and choose the exact file you checked.

<a id="chapter-diffusion-studio-queue"></a>

#### Cancel two of three without rendering

Open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session.lisp#L1619) and submit this single line with **Eval**. Keep both flags set to `nil`. They suppress sample images and automatic rendering. The stock mock can otherwise write PNG files.

```lisp
(let* ((b (make-instance 'generix.diffusion-studio:mock-diffusion-backend :seed-demo-p nil :auto-complete-p nil)) (jobs (generix.diffusion-studio:diff-submit-job b '(:prompt "blue bridge" :seed 42) :batch-count 3))) (generix.diffusion-studio:diff-cancel-queued b) (mapcar (lambda (j) (list (generix.diffusion-studio:job-seed j) (generix.diffusion-studio:job-status j))) jobs))
```

Look at the `=>` line. Expect `((42 :RUNNING) (43 :CANCELLED) (44 :CANCELLED))`. The mock marks the first job running and increments the seed for each subsequent one. Cancel removes the waiting jobs from the queue. Your local list still refers to their job objects, so you can see the status change.

Try a second local experiment with the text that goes into a prompt.

```lisp
(generix.diffusion-studio:diffusion-append-snippet "a footbridge at midnight" "night")
```

The prompt stays unchanged. [`diffusion-append-snippet`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/diffusion-studio/protocol.lisp#L460) finds the letters of “night” inside “midnight” and suppresses the addition. A style button that appears to do nothing may have met this substring rule before the backend saw any text.

<a id="chapter-diffusion-studio-weight"></a>

#### Did the weight change?

A LoRA is an adapter a model can use to change how it renders a prompt. A [`lora-spec`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/diffusion-studio/protocol.lisp#L274) describes the name, weight and text to insert. Before paying for two jobs, try changing the weight in a string.

```lisp
(generix.diffusion-studio:diffusion-append-lora "bridge <lora:ink:0.4>" "ink" :weight 0.9)
```

The old `0.4` survives. In this build [`diffusion-append-lora`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/diffusion-studio/protocol.lisp#L472) checks for the name with a colon after it, ignoring case. On a match it keeps the existing text. [`diff-app-apply-lora`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/diffusion-studio/diffusion-studio.lisp#L461) can still report insertion in the footer. Edit the number in the field and verify the submitted prompt before comparing weights. Whether the chosen renderer even interprets the tag is a separate question.

### System design

<a id="chapter-diffusion-studio-cancel"></a>

#### Whose queue would you cancel?

Look up `diff-cancel-queued` and `diff-delete-job` in [`image-gen-backend-protocol`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/diffusion-studio/protocol.lisp#L491). One asks to change the queue. The other names a job. The two queue controls name the scope of the request. **Clear server queue** and **Interrupt server** both act without a job ID. Avoid them on shared infrastructure unless you intend the full effect. Read the methods for [`diff-cancel-queued`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/diffusion-studio/protocol.lisp#L499) in [`generix/apps/diffusion-studio/backends.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/diffusion-studio/backends.lisp).

- The Playground adapter requests cancellation of queued work.
- The ComfyUI adapter requests a queue clear.
- The A1111 adapter requests an interrupt. That can affect running work. It can also return success to the application after a request error.
- The mock labels the action **Clear queue** and keeps the running job in the experiment above.

Refresh and verify the queue after any intervention. The gallery selection doesn't narrow the cancel request. A future job-specific action would need to carry an ID all the way through the adapter.

#### Which record survives a restart?

In [`generix/apps/diffusion-studio/diffusion-studio.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/diffusion-studio/diffusion-studio.lisp), [`diff-app-queue-render`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/diffusion-studio/diffusion-studio.lisp#L651) saves a snapshot before calling [`diff-submit-job`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/diffusion-studio/protocol.lisp#L497). Completion updates history in memory. The next submission may persist that history. Closing the window unregisters the last poller without a final history write. The cache can therefore contain an image newer than the state file. A durable library needs to record completion alongside the saved pixels, with a separate recovery path for failed writes.

### See also

[LLM Studio](#chapter-llm-studio) · [Nyxt Browser Desk](#chapter-nyxt)

[Back to contents](#contents)

---

<a id="chapter-quota"></a>

## 25 · Why did my quota go up while I was offline?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

The middle ring on the Front Panel was almost empty. A minute later it’s two thirds full. Your machine has been offline the entire time. Did you get more requests?

**The desktop can redraw a ring from an old reading and a clock.** To decide what changed, find the window that supplied the percentage and look at its reset time.

<a id="chapter-quota-rings"></a>

### Read from the outside in

Look for three small dials. From left to right they represent **Claude** (six rays), **Codex** (a `>_` prompt) and **Agy** (the four-point Antigravity star). Each arc runs clockwise from the top and shows a percentage **remaining**. A short arc on a current reading turns the theme’s error colour below 15%.

Left-click anywhere on the three dials to open [AI Quota](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/ai-quota/ai-quota.lisp#L351). They share one click target. If the instrument is hidden or clipped, open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/palette.lisp#L3376), type `>open-ai-quota` and press Return. That invokes [`open-ai-quota`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/ai-quota/ai-quota.lisp#L353) without rearranging the [Front Panel](DESKTOP.md#chapter-front-panel-customize).

1. Read the line above the providers. **Collector snapshot** means the desktop accepted a file. **Awaiting status.json** means it couldn’t find or access one at the last check. Earlier readings can still be visible under an error.
2. Find the provider. Beside its meter are the percentage, any model, plan and source host details the collector supplied, and a freshness cue. **Current** describes the age of the capture. It can appear beside a dash.
3. Look down its rows. A **bucket** is one allowance, such as a short usage window, a weekly limit or a credit balance. Click the provider name to inspect the [`ai-quota-provider`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/ai-quota/ai-quota.lisp#L40). Follow a row in that group or click the bucket name in the window to inspect one [`ai-quota-bucket`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/ai-quota/ai-quota.lisp#L41). Check the provider name, value, countdown and any note together. Treat these details as private if you share a screen.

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

Start near the bottom of [`generix/apps/ai-quota/ai-quota.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/ai-quota/ai-quota.lisp). The instrument hands [`render-quota-bar-rings`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/ai-quota/ai-quota.lisp#L577) one canvas. It divides the space between the three providers. The detail window uses [`quota-details`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/ai-quota/ai-quota.lisp#L306) on those same objects. Ring lengths use tenths of a percent, while text rounds to whole numbers. A label of 15% can therefore accompany a low warning colour.

Trace Short back to its source. Here’s the complete item inside the sample provider’s `items` array.

```json
{"key":"short","label":"Short","kind":"percent","available":true,
 "remaining_pct":55,"raw_remaining_pct":12,"resets_at":8260}
```

Why didn’t the label say 55? [`raw-percent`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/ai-quota/ai-quota.lisp#L246) requires a percent item with `available` set to JSON true. It prefers `raw_remaining_pct`, falls back to `remaining_pct` and clamps to 0 through 100. Zero counts. For Other, an unavailable zero never entered the calculation.

Try the calculation without touching the collector. In the Presentation Listener, paste this single line and choose **Eval**. It passes three invented JSON fragments through the same adapter and labels missing values explicitly.

```lisp
(mapcar (lambda (item) (or (generix.ai-quota::raw-percent (generix.ai-quota:parse-json item)) :unknown)) '("{\"kind\":\"percent\",\"available\":true,\"remaining_pct\":55,\"raw_remaining_pct\":12}" "{\"kind\":\"percent\",\"available\":true,\"remaining_pct\":0}" "{\"kind\":\"percent\",\"available\":false,\"remaining_pct\":0}"))
```

Expect `(12 0 :UNKNOWN)`. In Common Lisp, zero is true. The fallback in `or` only runs for the third result.

[`update-provider`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/ai-quota/ai-quota.lisp#L251) treats an omitted `primary` as true. With at least one usable primary percentage it ignores secondary percentages in the summary. Remove both Short and Long from this example and Reserve becomes eligible. The provider drops to **0%**. Remove Reserve too and it shows **—**, even if the collector supplied a perfectly recent timestamp.

For age, the same function takes the provider’s `quota_captured_at` in Unix seconds ahead of `captured_at`. In the example the general capture is 8199. Using that would make the measurement seem nearly two hours younger. With neither time the provider says **Awaiting data**. An item can still have a numeric value in that case.

<a id="chapter-quota-cache"></a>

#### Where did the reading come from?

The adapter reads an external collector’s `status.json`. At load time it takes the directory from `AI_QUOTA_STATE_DIR` if supplied, otherwise from `ai-quota/` under `XDG_STATE_HOME`, normally `~/.local/state/ai-quota/`. The window has no provider sign-in or collection step. A new installation without a collector can stay empty indefinitely.

Follow [`poll-quota`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/ai-quota/ai-quota.lisp#L330) from the panel pollers in [`generix/lisp/session-workspace.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/session-workspace.lisp). In ordinary operation the desktop checks about every five seconds, including while the detail window is closed. Opening the window displays the model already in memory. These are three different kinds of change.

- **File change.** The reader compares path, inode, modification time and size. If all match the last successful read, it can skip parsing. Replacing a complete file with a new inode helps distinguish same-size updates within a timestamp tick. Files above 8 MiB are rejected. Background polls hand parsing above 64 KiB to a worker. If the worker opens a replacement with different metadata, it discards the earlier lookup and lets the desktop check again.
- **Model change.** The parser in [`generix/lisp/json.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/lisp/json.lisp) reads JSON. [`install-snapshot`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/ai-quota/ai-quota.lisp#L98) checks schema version 1 and validates the records before matching provider IDs `claude`, `codex` and `agy`. It can reuse a bucket object by key. A valid snapshot omitting a provider clears its rows. A rejected schema leaves the previous rows available.
- **Clock change.** [`refresh-quota`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/ai-quota/ai-quota.lisp#L322) advances the model even when it reuses the file. Countdown labels, stale cues and reset estimates can all change on this path. A moving countdown is poor evidence that the collector is still running.

What if two readings, **12%** and **67%**, share the same `key`? In older readers the second could change the object already in the first row. Both rows could then show **67%** and the summary could miss the tighter limit. The collector needs distinct provider IDs and distinct keys within each provider. Different providers can reuse a key. The current reader rejects the whole update on a duplicate and keeps the last accepted readings. The clock keeps moving. [`generix/tests/test-wave-b-apps.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/tests/test-wave-b-apps.lisp) tries a bad update and a correction.

There's a cost even to looking for a file that hasn't arrived yet. An earlier poll built a Lisp error object when the collector was absent. That showed up as an intermittent allocation in [another window's idle test](BUILD.md#chapter-ui-toolkit-idle). The five-second deadline belonged to the panel. The current reader asks for the file's metadata as multiple values, handles a missing file on the normal return path and formats the countdown only when the visible minute changes. In [`generix/tests/test-perf-apps.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/tests/test-perf-apps.lisp), look for `poll-bytes`. It advances the deadline 128 times with the window closed, adds a collector file and checks again. Skipping the poll while the file is missing would pass the first measurement and fail to notice the new collector.

The Handbook’s `tests/quota.lisp` supplies a completed parse in memory, advances the timestamps above and checks the real labels. It then renders the same provider twice, first with a current zero and then with a current empty list. The two ring images match. The provider labels differ.

### System design

<a id="chapter-quota-studio"></a>

#### Can I send the next prompt?

Suppose **Codex** reads **67%** and [LLM Studio](#chapter-llm-studio-host) reports an error. Check Studio’s selected **Host** and **Model** and read its error first. The quota subtitle’s `oak` names the source of a sample. It doesn’t route a prompt or establish which account Studio will use.

In [`generix/apps/llm-chat/backends.lisp`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/llm-chat/backends.lisp), the OpenAI-compatible backend can extract prompt and completion token counts from a response. The Ollama backend can report model residency and memory use. Those observations belong to the chosen backend. The quota window reads its own provider list from [`quota-providers`](https://github.com/cl-LILAC/generix/blob/c619967f0f4ae9f83e0d4949b4f1f3efde0b7269/apps/ai-quota/ai-quota.lisp#L60). It has no mapping from a conversation to a bucket or from the next reply’s length to a cost.

Use the ring to decide **which allowance to inspect**. Use the collector’s capture and reset evidence to decide **how much confidence to give the estimate**. A request can fail with a full ring, and a local model can answer while every ring is empty.

[Back to contents](#contents)
