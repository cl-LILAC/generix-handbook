---
id: signal
title: "Inspect stations, find routes and open a shell"
label: "Generix Signal"
precis: "Inspect Reticulum stations, check RF health, find routes, probe links and open rnsh."
type: task
reader: both
status: draft
part: apps
order: 65
covers:
  - app:signal
  - cmd:open-signal
  - sym:signal-package-version
  - sym:signal-package-self-check
  - file:generix/apps/signal/model.lisp
  - file:generix/apps/signal/telemetry.lisp
  - file:generix/apps/signal/signal.lisp
  - file:generix/apps/signal/snapshot.py
requires: []
---

# Inspect stations, find routes and open a shell

You want to confirm whether a LoRa link carried a packet, check radio health, discover a route to a remote bridge, or open an authenticated `rnsh` emergency shell without memorizing 32-character destination hashes.

Run {cmd:open-signal} on the host attached to your Reticulum radio or LAN transport. {app:signal} reads its local shared Reticulum instance. The time beside **LOCAL** belongs to the last snapshot. Use **Refresh** or **F5** to take another.

## Compare two readings and check RF health {#compare}

1. Select the RNode in **Station**. Check its reported PHY parameters (`frequency`, `bandwidth`, `SF`, `CR`, `txpower`) and the RF health strip (`Noise`, `Air`, `Load`, `Qual`, temperature and battery). An **INTERF** warning badge flags non-decoding RF energy inside the radio passband, such as a peer transmitting with mismatched modulation settings.
2. Press **Refresh**, then **Mark baseline**. This records the displayed counters in the window while the radio keeps counting.
3. Have the peer send a fresh announce. Press **Refresh** and compare **RX gain** on the radio and LAN rows. Each row counts all bytes received there since the mark.
4. In **Target**, enter a peer name, interface name, or partial destination hash. Select the row and check the full 32-character hash. **Show interface** links its cached route to the station row. **Watch** keeps one destination visible across filters and refreshes. **Clear** removes the watch.

A LAN path and zero new radio bytes leave radio reception unconfirmed. Even a fresh one-hop radio path only tells you what this station cached; use **Probe** to verify live round-trip reachability.

A dash in **RX gain** means the comparison broke, for example after an interface disappeared or a counter dropped. Mark again. The plot uses bytes between successive readings, so a long pause can produce a taller peak even at a steady rate.

## Save peers, discover routes and open a shell {#easymode}

Signal keeps passive observations separate from active transmissions: nothing is transmitted until you press an action button.

1. **Bookmark a destination:** Select any cached route or paste a 32-character hexadecimal hash into **Target**, then choose **Save Peer**. Give it a friendly name (for example `Home Bridge Shell`), pick a kind (`Shell`, `Probe`, `LXMF`, or `Peer`), and optionally enter the host's `rnstransport.probe` hash so **Probe** targets the probe responder automatically. Bookmarks are stored as pure-data s-expressions in `~/.config/generix/signal-peers.sexp` and remain selectable even when the path table is cold (`No path`).
2. **Find Route:** Press **Find Route** to run a bounded `rnpath` lookup for the selected hash, display the outcome in the result banner, and refresh the path table and hop diagram.
3. **Probe:** Press **Probe** to run a bounded one-packet `rnprobe` check against the peer's probe hash (or the selected hash itself) and inspect the reported round-trip time, hop count, RSSI, SNR, and link quality.
4. **Open Shell:** Press **Open Shell** to launch a native Generix PTY terminal window running `rnsh` against the selected destination (`--rnsconfig`, `--identity ~/.config/rnsh/identity`, `-w 30`). The terminal stays open on exit so connection errors or authentication messages remain visible.
5. **Check your client identity:** Press **My ID** to read this machine's local `rnsh` identity hash (from `rnsh -p`) so you can add it to the remote listener's `allowed_identities` allowlist.

## Start, stop or recover a station {#recover}

**UNAVAILABLE** means there is no successful sample for the local instance. **STALE** keeps the previous readings visible after a failed refresh.

- On hosts with a per-user `cl-init` `:rnsd` drop-in (`~/.config/lilac/services.d/*rnsd*.lisp`, such as a non-autostart portable radio daemon), Signal shows **Start Radio** / **Stop Radio** in the toolbar and a **Start Radio (rnsd)** button in the offline card.
- Otherwise, start `rnsd` or Sideband on the host and press **Refresh**.
- Signal resolves Python from `GENERIX_SIGNAL_PYTHON`, then `~/venvs/reticulum/bin/python`, then `python3`, and locates `rnpath`, `rnprobe`, and `rnsh` beside that interpreter. Set `GENERIX_SIGNAL_CONFIG` for a nonstandard Reticulum configuration directory and `GENERIX_SIGNAL_RNSH_IDENTITY` for a custom `rnsh` key file.

For an offline comparison, choose **Simulate**, then **LAN only**, **Radio RX**, or **No reception**. Mark a baseline and click **Sample**. Active transmission controls (`Find Route`, `Probe`, `Open Shell`) remain disabled in simulation mode. **Use local** discards the simulation and reads the local instance again.

## Under the hood

### Predict the counter that moves {#fixture}

In the LAN example, what would happen if Signal used the total across both interfaces? The apparent radio gain could be 187 bytes. Run the offline self-check used by the Tier 2 package worker in a Listener:

```lisp
(generix.signal:signal-package-self-check)
```

The result includes `:ok t` and the current {sym:signal-package-version}. {sym:signal-package-self-check} verifies counter attribution, hash normalization, peer bookmark lookup, linked probe target selection, and RF health / interference formatting without invoking Python or transmitting on any radio.

In {file:generix/apps/signal/model.lisp}, `traffic-series` walks backwards until a counter falls or an interface disappears, and the v0.1.0 `port`, `route`, and `sample` structure layouts stay unchanged while RF health (`rf-metrics`), bookmarks (`peer-bookmark`), and active results (`action-report`) live in separate structures so Tier 2 hot-loads never redefine existing structure layouts incompatibly.

## System design

### Who owns the radio and active actions? {#ownership}

Reticulum owns the interfaces and path table. Passive refreshes run {file:generix/apps/signal/snapshot.py} in a bounded worker using a temporary client configuration with no radio interfaces and an allowlisted JSON field set.

Explicit user actions (`Find Route`, `Probe`, `My ID`, and per-user `cl-init` `:rnsd` start/stop) run bounded child processes via {file:generix/apps/signal/telemetry.lisp} on a worker thread and deliver structured `action-report` values back to the desktop poller. **Open Shell** launches a standalone native PTY terminal window via `generix.terminal:launch-native-terminal` with `:auto-close-p nil`. Switching sources retires pending mailboxes so a late reply from an earlier station cannot overwrite current data.

## See also

[[activity-monitor]] · [[hardware-rack]]
