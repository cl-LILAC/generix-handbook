---
id: logs
title: "Why did the failure disappear from Logs?"
label: "Following a log record"
precis: "Read two sample events, test three filters and find the gap in a live tail."
type: task
reader: both
status: draft
part: system
order: 30
aliases:
  - lilac-logd
  - logd
  - logd.sock
  - lilac-logd protocol
  - logd v0
covers:
  - presentation:service-log-line
  - mode:logs
  - app:service-manager
  - sym:svc-app-open-workbench-logs
  - cmd:open-workbench-logs
  - file:generix/apps/service-manager/service-manager.lisp
  - file:generix/apps/epoch/views.lisp
  - file:generix/lisp/world-session.lisp
  - sym:svc-read-logs
  - file:generix/apps/service-manager/backends.lisp
  - file:generix/apps/workbench/workbench-logs.lisp
  - file:generix/apps/workbench/workbench.lisp
  - file:lilac-init/lisp/log.lisp
  - file:lilac-os/lisp/logd.lisp
  - file:lilac-os/lisp/log-store.lisp
requires: []
verified: "2026-12-18 generix@83b63cc lilac-os@80b7f3f lilac-init@a2d78a9"
---

# Why did the failure disappear from Logs?

You found a lock warning under **RECENT LOGS** in [[services|Service Manager]]. You'd like to see what happened around it. The obvious next button is **Workbench Logs**. Will the same warning be there?

In our sample case there's a good reason to expect it to be missing. Service Manager got those four lines from a simulated machine. Workbench has its own connection to a log daemon. The button can open a window on the real host, even while Service Manager says Mock. Leave it closed for this exercise. We'll read a small invented extract instead.

**Which history?** If you followed **Generix Epoch…** from {app:service-manager}, **Details** opens Epoch's **Activity** page. It lists operations from this desktop session. Use it to see whether an installation finished. To look for the service's warning, go back to the service row or use Workbench Logs. An empty Activity page tells you nothing about the supervisor.

## Ask lilac-logd directly {#daemon}

`lilac-logd` collects structured records for the desktop and command line. Try `lilac-logd --ctl /run/lilac/logd.sock stats` on a configured host. Compare `ping` for liveness and `query` for records. The control interface also accepts a data expression and a destructive `shutdown` operation. In the v0 line protocol check the reply ID and success field before interpreting a short page.

For the supervised `--serve` path check `--socket`, `--store-dir` (normally `/var/log/lilac`) and `--init-socket` (normally `/run/cl-init/control.sock`). `--no-init` and `--no-kmsg` remove separate inputs. A responding daemon with no kernel records can be correctly configured that way. Compare `lilac-ctl logs --source kernel --limit 10` with the service arguments. The [[host-tools|host daemon]] submits its own records.

## Find the fault {#filters}

On a configured desktop, {cmd:open-workbench-logs} opens the {mode:logs} mode of Workbench. Its table shows the newest records first. Here are two rows with times omitted.

```text
#   Level  Source         Subsystem  Message
42  ERROR  service-event  syncthing  service-fault
41  WARN   cl-init        service    Scheduling restart 3/3 for :SYNCTHING
```

Read from the bottom up. One row reports an intention to try again. The next records a fault. Compare **Source** with **Subsystem**. The former tells you how the record arrived. The latter names the component. **Data** starts hidden. Show it to inspect a short rendering of the structured fields, then hide it again for more message space.

Imagine starting with **CLEAR FILTERS** before each of the following inquiries. Predict the rows you'd see after **APPLY**.

- Set **Level** to **WARN**. Both rows qualify. It's a minimum severity.
- Enter `syncthing` in **Search**. Only 41 remains. Case doesn't matter, but the word has to occur in the message. Look carefully at which column contains the name on row 42.
- Put `syncthing` in **Subsys** instead. Only 42 remains. Row 41 belongs to `service`, even though it names the program.

Selecting a row opens its record in the Inspector. The extra data on our sample row 42 includes `(:name :syncthing :exit-code 2)`. That's where to look for a machine-readable field before trying to split a message into words. We deliberately shortened the message in this example. The current event converter usually prints the event data in the message too, so both rows could match a real text search.

**A practical search order.** Start with the connection indicator and **Source: All**. Clear old filters, refresh and find the time window. Narrow to **service-event** to see decisions about services. Widen again to see what preceded them. The warning that best explains a failure might have a different source and lower severity. Keep the sequence numbers and origins with a report. Read the message and Inspector data for private paths, arguments and credentials before sharing anything.

## Under the hood

### Two paths from one window {#stores}

A {presentation:service-log-line} shows a level, a subsystem and a message. Try covering the message with your hand. Would the subsystem alone tell you which service produced the line? Now uncover it and look for the service name inside an error about a dependency. That can be a message **about** the service from an entirely different writer.

Follow {sym:svc-read-logs} in {file:generix/apps/service-manager/backends.lisp}. The systemd implementation consults the journal. The LILAC implementation requests up to 80 recent records from the supervisor and looks for the service name in the subsystem or message. **If none match, it can show the whole batch.** A line beneath a service's name can concern an unrelated program. The supervisor keeps a bounded in-memory ring, by default 1,024 records, in {file:lilac-init/lisp/log.lisp}.

Follow {sym:svc-app-open-workbench-logs} in {file:generix/apps/service-manager/service-manager.lisp}. It can pass the selected service along. The caller catches command errors and can still print **Opened Super-Workbench Logs**. Check the actual window. The Workbench route in {file:generix/apps/workbench/workbench.lisp} selects a mode. Entering it refreshes the query with the existing filter state. Clear any previous investigation's filters before assuming the service name was applied.

In {file:generix/apps/workbench/workbench-logs.lisp}, a background worker asks **lilac-logd** through `/run/lilac/logd.sock` by default. An offline indication can coexist with earlier rows still on screen.

In {file:lilac-os/lisp/logd.lisp}, `%ingest-init-event` converts an ordinary supervisor log into a `:cl-init` record. It turns a service fault event into a `:service-event` error. A report and the event it describes can both appear. Count distinct incidents by correlating the service, time and fault details. Counting every red row can double the estimate. This feed also depends on what the daemon subscribed to. A per-user supervisor can have records outside the system feed.

To explain the third history, find `history-page` in {file:generix/apps/epoch/views.lisp}. Each row starts as a time, operation title and status from `world::*history*`. In {file:generix/lisp/world-session.lisp}, `announce` keeps at most 100 entries, including starts and completions. Closing Epoch leaves that list in the running Lisp image. It has no log daemon sequence number. Compare timestamps and actions across views before assuming two records describe the same event.

### Where did the first five go? {#tail}

**LIVE TAIL** polls roughly once a second while active. Imagine the last sequence number on screen is 42. Between polls, 205 records arrive and all pass the filters. Their numbers run from 43 through 247.

The next request asks for entries strictly after 42, with a limit of 200. In {file:lilac-os/lisp/log-store.lisp}, `query-log-store` takes the newest matching entries and returns them in chronological order. The answer begins at **48** and ends at **247**. The Workbench remembers 247 for the next request. Entries 43 through 47 never crossed the screen. The Handbook's [[lilac-ctl#offline|offline exercise]] checks this arithmetic against the real store.

A second limit applies after the reply. Workbench keeps up to 400 rows by default and reverses them for display. It can send a recognized subsystem keyword to the daemon. For a name handled as a plain string it filters the returned rows locally. An older match can fall outside the batch before the client checks the name.

Watch the total in the connection badge while a filter is active. New entries can raise that total even when no rows match. An empty reply can also clear an offline warning or apply a lower row limit. If nothing changes, **LIVE TAIL** keeps polling without laying out the window again. A full refresh with no matches clears the table.

## System design

The supervisor needs recent context even during early startup. A separate log daemon can combine sources and retain more history on disk. The default store keeps 2,048 recent entries in memory and rotates files under `/var/log/lilac`. For the last ten matches, the daemon walks backward from the newest entry and stops at the tenth match. A selective filter can take it into older files. It still returns the results oldest first.

When a line goes missing, reconstruct the path in order. Which supervisor observed it? Did the daemon ingest it? Did it survive retention and the query limit? Did the interface filter it out? A gap in a filtered view alone settles none of those questions. Next we'll work out [[lilac-ctl|which program receives a request]] when you use the command line.
