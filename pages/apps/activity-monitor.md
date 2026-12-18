---
id: activity-monitor
title: "Which process is busy right now?"
label: "Activity Monitor"
precis: "Separate two CPU readings, trace a process and compare host memory with the Lisp heap."
type: task
reader: both
status: draft
part: apps
order: 30
covers:
  - presentation:lisp-thread-entry
  - presentation:init-service
  - presentation:hw-device
  - presentation:process-map
  - presentation:process-fd
  - presentation:process-thread
  - presentation:os-process
  - app:process-inspector
  - cmd:open-process-inspector
  - sym:display-processes
  - sym:compile-process-filter
  - sym:sample-host-telemetry
  - sym:process-matches-filter-p
  - sym:poll-activity-monitors
  - file:generix/apps/process-inspector/telemetry.lisp
  - file:generix/apps/process-inspector/process-inspector.lisp
requires: []
verified: "2026-12-18 generix@cc259c1"
---

# Which process is busy right now?

A long-running player has started dropping audio. You sort **CPU %** and it sits near the bottom. Could it have spent the last second flat out? Yes. That column averages over its lifetime. An hour of idling can hide an expensive second.

Open {key:open-meta-run}, enter `>open-process-inspector` and press Return. The window is called {app:process-inspector}. Keep it on **Processes** with **Live** showing for several seconds. The normal interval is a second and a half. At 60 Hz about 90 display frames pass between samples. For one missed frame, this is a coarse instrument.

## Catch a burst {#burst}

1. In **Flat**, click **Filter** and type part of a process name or the digits of a PID. Try a name already visible in the table. Click the row. Compare **Live CPU** and **Lifetime** below the process name with the number in the table. A dash under Live CPU can mean the monitor still needs a second reading.
2. Click **Live** to get **Paused** and hold the sample still. **Freeze** is dangerous here. It can immediately stop the selected process or continue a stopped one. Leave the signal buttons alone. **SIGTERM** and **SIGKILL** have a separate arm and confirm sequence. A new list disarms them. A tab change, a filter edit or even the next live refresh can make a confirmation disappear. Pausing the table keeps the picture still. The process itself can keep working or exit.
3. Click the filter and press Escape to clear it. Type `(> delta-cpu 5)`. Now every row should have used more than five percent of one CPU over the measured interval. The **CPU %** column can still read less than five. Select a row and use the detail line to check. An idle machine may give you an empty list. Try `(>= delta-cpu 0)` to include idle and unsampled processes.
4. Clear the filter again. Try `(and (> rss 100) (> threads 1))` to look for processes with over 100 MiB resident and more than one thread. Switch to **Tree**. Filtering happens before tree construction, so a missing parent may have failed the test. Clear the filter before tracing ancestry.
5. Click **Paused** to resume. With a row selected, open **Threads** to look for a busy worker. The ticks there accumulate. Use **Detail Refresh** and compare the same thread ID twice. The normal process refresh can reuse cached detail. **FDs** and **Maps** can expose personal paths. Take care with screen sharing and the **Agent** button.

Keep the process selected and compare **Inspect** with the detail table. The toolbar acts on the {presentation:os-process}. **Splice** sends that process to the Listener even when you're looking at an individual thread. Each detail row has its own object. Follow a {presentation:process-thread} by TID. If you see the same filename in **FDs** and **Maps**, compare the columns. A {presentation:process-fd} gives you a descriptor number and its target. A {presentation:process-map} describes a range of memory. Several ranges with different permissions can share one backing file.

For a native app there may be no process with the app's name. Several windows can share one Lisp image. An external player followed by [[lispamp]] can have a PID of its own.

## Check the rest of the machine {#host}

On **Hardware**, look at **Per-Core CPU Load** alongside **CPU TOTAL / SYS**. One saturated core and seven quiet ones can average 12.5 percent. Read **Linux Pressure Stall (PSI avg10)** alongside the usage plots for clues about time spent waiting for CPU, memory or I/O. These averages cover a different interval from the last CPU sample.

Look for **Thermal Sensors (hwmon)**. **No thermal sensors exposed** tells you what the probe could see. A GPU marked **n/a** likewise gives no evidence that it was idle. To identify hardware, try **Devices**, **Rescan /sys**, then expand a bus and select an entry to see its attributes. Here **Inspect** targets the selected {presentation:hw-device}. For actual controls go to [[hardware-rack]]. On **Services**, **Inspect** takes a selected {presentation:init-service}. The list comes from lilac-init, which may account for only a fraction of the running processes.

On **Lisp VM**, read **HEAP**, **Cons rate** and **Total GC** together. Try **Sample VM** before and after doing a few calculations in [[lispcalc]]. The heap measures SBCL dynamic space. The rate estimates bytes allocated per second across that image. Total GC accumulates collector time in milliseconds. A rising total alongside a falling heap is quite plausible. Old objects may have been collected. Other windows and the monitor itself contribute.

Select a thread on **Lisp VM** and click **Inspect Thread**. The {presentation:lisp-thread-entry} includes the SBCL thread object and its sampled status. Use **Splice Thread** to bring that entry into the Listener. For CPU ticks by Linux thread ID, return to the process details.

For a suspected leak, repeat the same work and compare the low points after collections. Record the heap, total GC and process RSS separately. RSS includes other resident pages such as mapped files. Leave **Run Full GC** and **Reset Layout Guard** alone. Both intervene in the system you're observing. On this tab even typing `g` outside a text input can run a full collection.

## Under the hood

### Give the filter a contradictory row {#filter}

Open the Listener with {key:open-listener}, paste this single line and click **Eval**. Read the `=>` status for the whole result. The invented worker averages one percent over its life and has recently used half a CPU. Its resident set is exactly 100 MiB. Predict which tests succeed.

```lisp
(let ((p (make-instance 'generix.process-inspector:os-process :cpu 1 :delta-cpu 50 :rss 104857600))) (mapcar (lambda (q) (generix.process-inspector:process-matches-filter-p p q)) '("(> lifetime-cpu 5)" "(> cpu 5)" "(> rss 100)" "(= rss-bytes 104857600)")))
```

Expect `(NIL T NIL T)`. Remove `:delta-cpu 50` and the second result turns false. The field `cpu` prefers a recent reading and falls back to lifetime CPU. For a missing recent reading, `delta-cpu` alone uses zero. {sym:display-processes} orders the table by lifetime CPU when sorting that column.

Try an unfinished `(> rss` in the window. The status says **Lisp filter: editing...** and the list opens back up. Finish it with the wrong field, as in `(> rs 100)`, and the list can empty. {sym:compile-process-filter} passes every row during a read error. After a successful read, the interpreter rejects a row on an evaluation error. Check the field spelling before believing a count of zero. Only a small set of operators and fields have meaning here. Compare the evaluation rules in [[lispcalc#trust|LispCalc]].

## System design

### Keep two clocks together {#clock}

In {file:generix/apps/process-inspector/telemetry.lisp}, {sym:sample-host-telemetry} pairs a PID with its start time. That keeps a new process from inheriting the ticks of a previous occupant of that PID. On four cores with 400 new host ticks and 50 new process ticks, the calculation is `100 × 4 × 50 / 400`, or 50 percent. Multiple busy threads can take a process above 100 percent.

The same identity check matters even more for a signal. Suppose the paused list shows PID 510, but that process exits and a new one gets number 510. The signal path in `telemetry.lisp` rules out PID 1, Generix itself and other owners. It opens a process handle (`pidfd`), reads the identity again and checks the start time and ownership before sending through that handle. A different start time stops the request. You can follow this in `send-signal-to-process` without sending a signal.

Now switch to **Hardware**, wait for a few readings, then return to **Processes**. {sym:poll-activity-monitors} sampled the host while you were gone. It skipped the process table. Which of those readings belongs in the denominator?

Give the aggregate counter 1,000 ticks and the process 10 on the first visit. At 1,200 and 1,300 you look at Hardware. At 1,400 you're back, and the process is at 60. Comparing the process's 50 new ticks with the last **100** host ticks would show 200 percent. The process started its interval at **1,000**. There were **400** ticks, so the answer is still 50 percent.

`sample-cpu-telemetry` keeps a host baseline alongside the process table. Both advance on a process survey. The per-core plot has its own more recent baseline. This separation is what lets a single window display two true percentages covering different spans of time. You can test the design by inserting any number of host-only samples between the same two surveys. The process rate must stay the same.

## See also

[[hardware-rack]] · [[displays]] · [[lispcalc]] · [[lispamp]]
