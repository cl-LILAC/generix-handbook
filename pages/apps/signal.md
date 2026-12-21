---
id: signal
title: "Which interface heard the announce?"
label: "Generix Signal"
precis: "Compare radio and LAN counters with the path Reticulum knows for a destination."
type: task
reader: both
status: draft
part: apps
order: 65
covers:
  - app:signal
  - cmd:open-signal
  - sym:signal-package-self-check
  - file:generix/apps/signal/model.lisp
  - file:generix/apps/signal/telemetry.lisp
  - file:generix/apps/signal/signal.lisp
  - file:generix/apps/signal/snapshot.py
requires: []
---

# Which interface heard the announce?

You sent a message from a phone near your laptop. Both radios say **Online**. The message arrived. Was the radio involved? If the phone also had Wi-Fi, the local network could have carried it.

Run {cmd:open-signal} on the computer attached to the receiving radio. {app:signal} reads its local shared Reticulum instance. The time beside **Local** belongs to the last snapshot. Use **Refresh** or **F5** to take another.

## Compare two readings {#compare}

1. Select the RNode in **Station**. Check its name and the reported radio parameters. A matching bitrate alone leaves the frequency unknown.
2. Press **Refresh**, then **Mark baseline**. This records the displayed counters in the window. The radio keeps counting.
3. Have the other station send a fresh announce. Press **Refresh** and compare **RX gain** on the radio and LAN rows. Each row counts all bytes received there since the mark.
4. In **Find**, enter part of the destination hash. Select the matching service and check the full hash. **Show interface** links its cached route to the station row. **Watch** keeps one destination visible across filters and refreshes. **Clear** removes the watch.

A LAN path and zero new radio bytes leave radio reception unconfirmed. If radio bytes increased, check when the path changed. Other traffic can move the same counter. Even a fresh one-hop radio path only tells you what this station learned. Check a reply and its delivery proof in your messaging client to test the return direction.

A dash in **RX gain** means the comparison broke, for example after an interface disappeared or a counter dropped. Mark again. The plot uses bytes between successive readings, so a long pause can produce a taller peak even at a steady rate.

## Recover a missing station {#recover}

**Unavailable** means there is no successful sample for this source. **Stale** keeps the previous readings visible after a failed refresh. Check that Sideband or `rnsd` is sharing an instance on this host. Signal uses `~/venvs/reticulum/bin/python` when available, then `python3`. Set `GENERIX_SIGNAL_PYTHON` to the full interpreter path to override both. Set `GENERIX_SIGNAL_CONFIG` for a nonstandard Reticulum configuration directory. Pass those variables to the desktop before launch.

For an offline comparison, choose **Simulate**, then **LAN only**. Mark a baseline and click **Sample**. Expect a gain of 187 bytes on the local network and zero on the radio. **Use local** discards the simulation and asks the local instance for a fresh reading. Changing sources or closing the window clears the comparison and watch.

## Under the hood

### Predict the counter that moves {#fixture}

In the LAN example, what would happen if Signal used the total across both interfaces? The apparent radio gain could be 187 bytes. Run the same offline invariant as the package worker in a Listener.

```lisp
(generix.signal:signal-package-self-check)
```

The result includes `:ok t`. {sym:signal-package-self-check} compares two invented snapshots, then checks which interface owns the new route. In {file:generix/apps/signal/model.lisp}, `traffic-series` walks backwards until a counter falls or an interface disappears. Try reversing the samples in a scratch evaluation. The result is an empty series because the newer receive count would be lower.

## System design

### Who can change the radio? {#ownership}

Reticulum owns the interfaces and path table. Signal only requests readings. {file:generix/apps/signal/telemetry.lisp} runs a bounded helper on a worker. The helper in {file:generix/apps/signal/snapshot.py} uses a temporary client configuration without radio interfaces. It requires a shared instance and returns selected fields from the status and path queries. It never runs a path request, edits the station configuration or sends a test message.

The two queries can straddle a route change. If the path names an unknown interface, refresh before interpreting the result. In {file:generix/apps/signal/signal.lisp} the desktop thread consumes a complete reply. Changing sources replaces the reply channel, so a late sample cannot turn simulated traffic into a local reading.

## See also

[[activity-monitor]] · [[hardware-rack]]
