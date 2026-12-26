---
id: hardware-rack
title: "Where did the sound go?"
label: "Hardware Rack"
precis: "Trace a quiet player from stream to sink and learn which controls affect other devices."
type: task
reader: both
status: draft
part: apps
order: 10
covers:
  - cmd:brightness-up
  - cmd:brightness-down
  - presentation:bt-device
  - presentation:bt-scan-state
  - presentation:net-interface
  - presentation:wifi-station-info
  - presentation:storage-volume
  - presentation:power-supply-state
  - cmd:volume-mute
  - cmd:volume-up
  - cmd:volume-down
  - presentation:audio-card
  - presentation:audio-device
  - presentation:audio-stream
  - protocol:hardware-control-protocol
  - app:hardware-rack
  - cmd:open-hardware-rack
  - sym:read-hardware
  - sym:set-audio-volume
  - sym:default-audio-device
  - sym:refresh-hardware-rack
  - sym:eject-volume
  - file:generix/apps/hardware-rack/backends.lisp
  - file:generix/apps/hardware-rack/hardware-rack.lisp
requires: []
verified: "2026-12-18 generix@83b63cc"
---

# Where did the sound go?

Music goes quiet while the browser keeps playing. Turning up the speakers will make the browser louder too. Start with a narrower question. Does the desktop still see an audio stream for the player?

Open {key:open-meta-run}, enter `>open-hardware-rack` and press Return. Choose **1 Audio**. Check the status before drawing conclusions. **Mock hardware** gives you an invented desk with Studio monitors and a Music Player. **Linux hardware** means buttons can make real changes as soon as you press them. You can do the whole investigation by looking.

To try the buttons on a mock rack, open the Listener with {key:open-listener}, paste this line and click **Eval**. Use the new window and verify **Mock hardware** first. Close that window to discard your changes. This demo and the LispAmp demo are separate simulations. Their stream names and levels are independent.

```lisp
(generix.hardware-rack:open-hardware-rack :backend (make-instance 'generix.hardware-rack:mock-hardware-backend))
```

## Follow one stream {#audio}

1. Find **STREAM MIXER**. A player can create a stream only while playing, and the name can belong to a playback helper. Watch which row appears when playback starts. Use **Refresh R** if the list looks stale. With [[lispamp]], check the selected player backend too.
2. Compare that row with a stream you can hear. **MUTE** is a lead. **LIVE** means the rack has no mute flag set for this row. A high level beside it can still accompany silence. The bar shows a volume setting, so it can stay still through a whole song.
3. Read **OUTPUT / Sink**. Is the default device the one you're listening to? Look at its level and mute lamp separately. **Route** buttons change the default. An existing player may still be sending audio elsewhere. **INPUT / Source** controls capture. Leave it alone when investigating speakers.
4. If you have a mock rack, click **-5%** on Music Player. Look for 85 to become 80 while Studio monitors stays at 72 and Web Browser at 40. Click **+5%** on that same row to restore 85. On a real desk, avoid unmuting an unknown level or changing **CARD PROFILES** as a test. A profile switch can change which devices are available.

Why does the player's button leave the other numbers alone? Its row carries one {presentation:audio-stream}. The sink is a separate {presentation:audio-device}. A profile belongs to an {presentation:audio-card} and can change which devices exist. The desktop commands {cmd:volume-down}, {cmd:volume-up} and {cmd:volume-mute} address the default sink. **Even with a mock rack open, those commands can change real sound.**

If you see **No default device**, start with device discovery. If you see **Level unavailable**, the rack has a device but lacks its volume. After **Applying change...**, look for the new setting. If the change failed, read the status before trying again. Refresh once and check whether the target is still there. Repeated clicks can queue several changes.

## Read the scope before pressing {#bays}

The same distinction between a single stream and a whole card matters in the other four tabs. Outside text fields, the bracket keys adjust brightness on **Display** and master volume on every other tab. The `m` key toggles output mute even in **Storage**.

- **2 Display** reports modes and backlight. The desktop commands {cmd:brightness-down} and {cmd:brightness-up} request five percentage points per step. Stepping down has a five percent floor. **No adjustable backlight detected** can appear alongside perfectly good outputs. Use [[displays]] to change their arrangement.
- **3 Power** collects supplies and a power profile. Each {presentation:power-supply-state} contributes a reading to the watts plot for that supply when power data is available. On LILAC, compare the voltage, percentage and charging state with `lilac-ctl power status`. The rack and [[front-panel#battery|Front Panel]] prefer the same host readings. A missing **AC** row can mean the source is unknown. A profile button requests a machine-wide policy. For the cost of one program, start in [[activity-monitor]].
- **4 Network + BT** separates visible Wi-Fi networks, saved profiles and paired Bluetooth devices. **Power ON** shows the current state. Clicking it requests **off** for that entire radio. Check this before risking your remote session or wireless keyboard. Disconnecting leaves a different problem from forgetting a saved network. **Forget Network** confirms removal. Keep names, addresses and pairing codes out of shared captures.
- **5 Storage** shows removable volumes. Match the label, device path, filesystem and size. **MOUNTED** enables **Open in Files**. That hands the mountpoint of the {presentation:storage-volume} to a new [[files|Browser]]. Check its current directory before copying. The window can open even if navigation fails. **IDLE** means the rack has no mountpoint for this volume. Another partition on the same drive might still be in use.

For a network puzzle, start with the adapter. When more than one wireless interface is present (for example, an internal card that is powered off and a hotplugged USB adapter), `read-network` in {file:generix/apps/hardware-rack/backends.lisp} prefers the powered-on adapter that is up with an IPv4 address rather than always probing the first `wl*` device. The Wi-Fi section header and the {presentation:wifi-station-info} row name that active adapter alongside its station state, network and IP when available, and scans or connection controls target it. A visible network in the list can have its own {presentation:net-interface} row even if you're disconnected. For Bluetooth, compare the wizard heading with a device name. **SCANNING** describes the {presentation:bt-scan-state}. A {presentation:bt-device} appearing in the results only establishes discovery. **Stop & Close** requests an end to the scan.

For removal, finish writes and close anything using the drive. Check all its partitions. **Unmount** acts on the selected volume. **Eject** can power off the **parent drive**. It first tries to unmount the selected volume if mounted. If power-off then fails, that volume can already be unmounted. Refresh and check the other users of the drive before deciding it's safe to disconnect.

## Under the hood

### Build a rack you can change freely {#mock}

In the Listener, enter this as one line. The first stream belongs to the mock Music Player. Predict which of the two numbers will change.

```lisp
(let* ((b (make-instance 'generix.hardware-rack:mock-hardware-backend)) (s (generix.hardware-rack:read-hardware b :audio)) (song (first (generix.hardware-rack:rack-state-streams s))) (sink (generix.hardware-rack:default-audio-device s :sink))) (generix.hardware-rack:set-audio-volume b song 80) (mapcar #'generix.hardware-rack:audio-volume (list song sink)))
```

Find `read-hardware` and `set-audio-volume` in {protocol:hardware-control-protocol}. The form calls both with a mock as the first argument. Expect `(80 72)`. Replace `80` with `105` and expect `(100 72)`. Both backends clamp these writes to 0 through 100. Every run creates fresh devices. The mock changes a node already in the snapshot, so this example can read back the answer from the same object.

Linux needs another observation. Follow `audio-change` in {file:generix/apps/hardware-rack/hardware-rack.lisp}. A queued step looks up the node by ID in the latest snapshot and computes its new level. After a write, `sample-bay` forces another read. That matters when two minus clicks arrive before the first redraw. Starting at 85, the second step should subtract five from 80. {sym:refresh-hardware-rack} also bypasses the normal two-second Linux snapshot cache.

## System design

### How much work should one missing number cost? {#probe}

Find `read-audio` in {file:generix/apps/hardware-rack/backends.lisp}. It takes the graph from `pw-dump` and asks `wpctl` about default devices separately. A working default alias can yield a usable master control even with an empty stream list. For streams missing volume information it budgets four extra queries and stops early on a failed query.

That explains why one missing stream level may tell you more about the probe than about the player. To investigate, compare the graph's node properties with the order in which the backend spends those four queries. A fix that shells out once for every stream can delay the next queued button press. Better coverage in the graph parser helps every caller of {sym:read-hardware}.

A different improvement belongs in the view. The storage card has the volume name, but the Linux method for {sym:eject-volume} chooses the power-off target. Showing the parent and its other mounted volumes before committing would let the person at the desk judge the full effect of that click.

## See also

[[displays]] · [[activity-monitor]] · [[lispamp]]
