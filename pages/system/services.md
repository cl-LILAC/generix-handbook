---
id: services
title: "A failed service with no pending faults"
label: "Service Manager"
precis: "Diagnose a sample sync failure and try two different responses in memory."
type: task
reader: both
status: draft
part: system
order: 20
covers:
  - presentation:managed-service
  - presentation:service-fault-record
  - presentation:system-generation
  - app:service-manager
  - cmd:open-service-manager
  - sym:svc-app-open-epoch
  - protocol:service-manager-protocol
  - file:generix/apps/epoch/model.lisp
  - key:open-listener
  - key:close-window
  - sym:detect-service-backend
  - sym:svc-app-select-tab
  - sym:svc-app-invoke-fault-restart
  - file:generix/apps/service-manager/backends.lisp
  - file:generix/apps/service-manager/service-manager.lisp
  - file:generix/apps/service-manager/protocol.lisp
  - file:lilac-init/lisp/supervisor.lisp
requires: []
verified: "2026-12-18 generix@83b63cc lilac-os@80b7f3f lilac-init@a2d78a9"
---

# A failed service with no pending faults

A file hasn't arrived. The desktop works and the network icon looks fine. Is the synchronizer even alive? We'll use a built-in simulation of a broken machine. Two ways of dealing with the same failure will teach us how much we can infer from a healthy-looking screen.

## Open the sample machine {#mock}

Opening {app:service-manager} with {cmd:open-service-manager} can contact a real supervisor. For this lesson use the Handbook's practice desktop (`make try-desktop` from a prepared Handbook checkout) and explicitly request the **Mock** backend. A temporary home directory alone doesn't prevent a program from acting with your permissions.

Use the Listener that opens in the fresh practice window. If you closed it, use the inner **λ → Meta-Run...** and `>open-listener`. On a standalone desktop its shortcut is {key:open-listener}. Evaluate this as one line.

```lisp
(generix.service-manager:open-service-manager :backend (generix.service-manager:detect-service-backend :prefer :mock) :backend-choice :mock)
```

Check for **Backend: Mock** and **LILAC-INIT (MOCK) · PID 1 · 11 UP · 1 FAIL**. Stop the exercise if you don't see Mock. Stay in **1 Services** and **2 Faults & Restarts**. Leave the backend selector alone, including the `b` shortcut. Skip **Workbench Logs**, agent tools and both **Generix Epoch** buttons. Avoid shortcuts `3` and `4`. Watch where `3` leads. In Service Manager it opens Epoch on **Local**. In Epoch it can open **Herbarium** and contact a registry, even after you came from Mock. We'll use only the sample rows and fault buttons here.

### Find the missing process {#find}

Choose **All** on the Services tab. There are 13 services. The header accounts for 12. Which one is missing from those counts?

Look for **sshd**. It's stopped. The header counts running and failed services, leaving stopped ones out. Choose **Failed** to narrow the list to **syncthing**. Click that row and read the unit details.

- **Enabled** tells us it's meant to start under the sample configuration.
- **PID** has no number. The supervisor has no current process to show us.
- The dependency **iwd** is running. That gives us a reason to investigate the synchronizer first. It doesn't establish that any peer is reachable.

In **RECENT LOGS**, read from the start message at 01:41:00. A warning mentions a database lock. At 01:41:02 the program reports lock contention and exits with code 2. Two seconds later the supervisor reports an exhausted restart budget and registers fault number 1.

Two different programs have spoken. The first describes the problem it encountered. The second explains why waiting for another automatic attempt may get you nowhere. Even a warning that calls a lock stale can't tell you whether another writer currently holds the database. Leave the files alone. In a real incident you'd want to identify any other instance and the database it owns.

### Make a prediction {#ack}

Choose **2 Faults & Restarts** and select fault 1. On this sample machine, what would **Mark Failed** do to the list of services? Write down your guess before you try it.

With **Mock** still selected, click **Mark Failed**. The summary reads **No pending faults reported**. Look up at the header. It still counts **1 FAIL**. Go back to Services and choose **Failed**. The synchronizer is still there. You've answered the supervisor's question about what to do next. You haven't started a process.

Now return to the Listener and evaluate the same line again. It supplies a fresh sample backend even if the window is already open. Check **Mock**, return to fault 1 and choose **Retry Service**. Check **All** and select **syncthing**. This time the sample has given it a PID and moved it to running. The sample never launched a synchronizer or moved any files. Close the focused sample window with {key:close-window}.

## Under the hood

### Which object disappeared? {#records}

Compare the presentation methods in {file:generix/apps/service-manager/protocol.lisp}. A {presentation:managed-service} has a name, a state and sometimes a process ID. A {presentation:service-fault-record} names an incident, the affected service and the condition. A {presentation:system-generation} names a slot, a generation ID and a status.

All three labels can mention the same service. Only the fault row identifies the question you answered with **Mark Failed**. Removing that row leaves the service's state legible. Switching the version in a slot would require yet another operation. That distinction is why the next two tests ask you to check different views.

### What changed between attempts? {#backend}

The form passed a new object into a window that can be reused. Switching tabs with {sym:svc-app-select-tab} leaves that object in place. The object owns the sample services, log lines and pending faults. In {file:generix/apps/service-manager/backends.lisp}, follow {sym:detect-service-backend} through its `:mock` branch. Compare the default path. Auto tries a LILAC supervisor, then picks **systemd User** if it finds `systemctl`, then falls back to sample data. Finding the command on disk doesn't prove the user manager is reachable. A real machine can even display these exact sample failures if detection falls through to Mock.

Read {protocol:service-manager-protocol} in {file:generix/apps/service-manager/protocol.lisp} for the questions every implementation has to answer. Listing services and listing faults are separate calls. In {file:generix/apps/service-manager/service-manager.lisp}, the header counts service states. The empty-fault summary looks at the other list. A failed fault query can also yield an empty list on the LILAC backend. When the two disagree, record the backend, connection status and individual service state before interpreting the summary.

### Where did the third tab go? {#epoch}

Older instructions say to press `3` for **Generations**. Follow the `:generations` branch in {sym:svc-app-select-tab}. Outside a text field, the key and the **Generations…** button both call {sym:svc-app-open-epoch}. It opens or focuses [[epoch]] on **Local**, passing the service backend and the selected name. A selected fault can supply that name too. Look for **From Service Manager**. A matching supervisor slot can be selected automatically. A service can exist with no matching slot. **OS & Btrfs…** or `4` opens the OS view without a selected service.

**Check which supervisor you would change.** Say you came from a user service on a custom socket. On a managed machine, `read-local` can take the host path and fetch service slots with `gen list` through the default control program. It doesn't pass that socket along. A matching name can highlight a system slot. The banner records how you got here. Verify the [[lilac-ctl#scope|scope]], slot and generation separately before considering an operation. A system change can affect everyone.

With Mock, the local inventory uses the backend's sample generation slots. It has no personal desktop ledger. See `read-local` in {file:generix/apps/epoch/model.lisp}. Now compare the third entry of `+pages+` with the third shortcut in the manager. Epoch's third page, [[herbarium|Herbarium]], has its own source of data. A mock service backend can supply a convincing list of slots without isolating the next window's other tools.

### Whose restart is it? {#restart}

{sym:svc-app-invoke-fault-restart} sends a choice associated with a particular fault. Mock handles it immediately. Real work can finish asynchronously. On LILAC, the supervisor in {file:lilac-init/lisp/supervisor.lisp} can start another process for **Retry Service**, suppress future automatic retries for **Disable Service**, or acknowledge the failure. Disabling at runtime doesn't edit the installed service declaration. The ordinary Start, Stop and Restart controls act on a service directly and can affect a live machine.

## System design

A service is a named responsibility. A process is one attempt to fulfill it. A pending fault is a request for a decision after attempts have gone wrong. The sample left the same service name in place, supplied a new process only on retry and removed the fault in both cases.

That distinction matters when writing a monitor. Count failed services if you're answering “what's down?” and pending faults if you're answering “who needs a decision?” To find out what happened before either count changed, follow the [[logs|two paths to the logs]].

### Where does Suspend go? {#sleep-bridge}

On LILAC, **Suspend** and **Hibernate** in Service Manager use the same desktop sleep bridge as Settings. Without the bridge the request stops. The supervisor accepts shutdown actions only. Older supervisors could power off when sent a suspend request, so upgrade clients and supervisor together. Use [[lilac-ctl#sleep|the read-only checks]] to diagnose host policy and storage before trying a transition.
