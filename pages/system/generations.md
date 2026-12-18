---
id: generations
title: "Which desktop are you actually running?"
label: "Reading a generation"
precis: "Separate the running desktop, the next login and the OS underneath both."
type: task
reader: both
status: draft
part: system
order: 10
covers:
  - sym:world-status
  - sym:report-trial-ready
  - app:epoch
  - cmd:open-epoch
  - sym:read-local
  - sym:epoch-refresh
  - file:generix/lisp/session.lisp
  - file:generix/lisp/world-session.lisp
  - file:generix/apps/epoch/model.lisp
  - file:generix/apps/epoch/views.lisp
  - file:lilac-os/lisp/epoch-inventory.lisp
  - file:lilac-os/lisp/world-commands.lisp
  - file:lilac-os/lisp/world-storage.lisp
  - file:lilac-os/lisp/world-client.lisp
  - file:lilac-os/lisp/hostd.lisp
  - file:lilac-os/lisp/hostd-session.lisp
requires: []
verified: "2026-12-18 generix@2f70796 lilac-os@80b7f3f"
---

# Which desktop are you actually running?

Your desktop looks unchanged after an update. A sync tool has stopped working. A service window shows a failed row. You could spend the afternoon chasing a bad release. First establish whether the release has even run.

In this book we'll follow that report from the screen to the program that started the desktop. The examples use invented generation IDs, a built-in set of sample services and a private log store. You can solve the cases on paper. You don't need to install anything, change a boot target or restart a real service.

## Read one line {#status}

On a managed LILAC desktop use {key:open-meta-run}, enter `>open-epoch` and choose {cmd:open-epoch}. The old Workbench World controls moved into {app:epoch}. Wait for the inventory and read the four tiles across the top. In a narrow window they can wrap. The first pair compares **RUNNING DESKTOP** with **NEXT LOGIN**. The second compares **RUNNING OS** with **NEXT BOOT**.

Suppose the first pair shows `gen-010` and `gen-011`, while both OS tiles show `os-004`. Which change needs a reboot? Neither desktop choice requires one. The machine can keep the same root through two logins that run different versions of Generix.

Compare the desktop pair with the following sample from `lilac-ctl world status`. The report adds the trial record. In Epoch look for a **Desktop trial** banner with a fallback ID. Select the banner to inspect the candidate and read its failed starts. Leave the selection controls alone. To update the local reading, use **Refresh** while on **Local** or **Epoch map**. The same footer button on Herbarium refreshes a registry instead.

```text
Running gen-010  Next login gen-011  Known good gen-010  Trial gen-011  Failures 0
```

Assume one managed login for this account. Cover everything after the first two fields. Which version must contain a bug you're seeing in this session, if the bug came from the installed desktop code? Start with **gen-010**. The new selection hasn't replaced the program you're using. A live edit could also have changed that program since login.

Now uncover the rest. **Known good** is the recorded recovery choice. **Trial** identifies the candidate under evaluation. The zero belongs to its failure counter. It says nothing about the number of failed services. A service problem could predate the selection entirely.

**Standalone** or **Unavailable**? Epoch can open on a checkout with no managed login. A dash for the running desktop means the app found no generation ID. **Local** can still show supervisor slots, or a notice about a missing provider. In the practice desktop use these paper readings and the [[services#mock|sample service window]]. For a tour of the actual map and its Inspector, see [[epoch]].

## Read the next two reports {#timeline}

Suppose you later receive these two lines, in order, from the same account.

```text
Running gen-011  Next login gen-011  Known good gen-010  Trial gen-011  Failures 0
Running gen-011  Next login gen-011  Known good gen-011  Trial -        Failures 0
```

In the first report the candidate is running. In the second it has been promoted. No change to the running ID was needed for that last transition. The ledger changed while the same desktop could stay open.

A **generation** is an installed version with a descriptive record. A desktop generation can include a saved Lisp executable, native libraries, assets and corresponding source. A **ledger** keeps the current choices and trial history. Building another generation makes a candidate available. Selecting it changes the plan for login. Running it starts a new desktop process. Promotion makes it the recovery choice. Those are four separate events.

## Under the hood

### Three identifiers worth writing down {#identity}

A useful report records the user scope, the running desktop ID and the mounted OS identity. The last one matters because a desktop can depend on host libraries. A service in the same machine can have its own independently selected version.

- **Desktop.** `world status` reports the caller's selection. `world list` can show personal and system generations together. A personal selection takes precedence over the system default. Another user's desktop can legitimately differ.
- **Service.** The CLI's `gen list` asks the supervisor about generation slots. A slot is a named place for a choice of implementation. Comparing the newest-looking names in that list won't establish the identity of your running compositor.
- **OS.** `world epoch gen-011` describes the OS recorded at save time and the current OS context. It can report a matching restore point. We'll examine that match in [[recovery#epoch|the recovery exercise]].

To predict which desktop a command will describe, inspect `%world-base` in {file:lilac-os/lisp/world-client.lisp}. An explicit ID wins. Otherwise it prefers the reported running ID, then a generation named in the process environment, then the selected ID. In our first report an unqualified epoch inquiry can describe the old desktop. Include the ID when comparing reports.

### Follow Status through the system {#route}

Open {file:generix/apps/epoch/views.lisp} and follow `status-row`. The running tile uses the packaged image’s generation ID. In a source checkout it can instead show the host's `:running` value. Next login reads `:active`. Running OS reads `:os-snapshot`. Next boot looks for a snapshot row flagged `:active-p`. Swapping the meanings of running and active would put the first fault report against the wrong code.

Where do the records come from? {sym:epoch-refresh} queues a local read. In {file:generix/apps/epoch/model.lisp}, {sym:read-local} normally asks a managed host for `world inventory` and separately asks `gen list` for the other supervisor slots. A slot query can fail without losing the desktop list. Older hosts can fall back to individual status, list and OS queries. When the only provider is a service backend, the rows come from its generation list. A slot named after a desktop can show up there even when the personal ledger is unavailable.

In {file:lilac-os/lisp/world-client.lisp}, `desktop-world-inventory` asks **lilac-hostd** for `:epoch-inventory` and adds details about the installed desktops. Follow that request into {file:lilac-os/lisp/epoch-inventory.lisp}. It asks for the same status as the shorter CLI inquiry. In {file:lilac-os/lisp/hostd.lisp}, `%hostd-world-status` combines the session provider's running desktop with the ledger for the caller's user ID.

**Suppose you have two logins under the same account.** In {file:lilac-os/lisp/hostd-session.lisp}, `%session-user-world` returns the first matching live session it finds, including locked sessions. It needn't be the one with your keyboard. Ask the Listener in front of you for `(generix.world:generation-id)`. Compare that result with the running tile and the ID of the fork you mean to save. If the host disagrees, work through [[next-login|the missing edit]].

Why can a mistake here compile the wrong files? Follow [[world#handoff|Save World]] into `%world-base`. The desktop has checked for unsaved buffers in this image only. Passing `--base` keeps that choice of parent intact when the host has a different default. Two sessions editing the *same* fork can still have different unsaved buffers. Try [[login#predict|the three-login experiment]] to see why the sessions might share a supervisor as well.

If you encounter {sym:world-status} in {file:generix/lisp/world-session.lisp}, that's a separate command. In a packaged image it can open Epoch through the old {cmd:open-workbench-world} name and run `world status` as a job. The short output format lives in {file:lilac-os/lisp/world-commands.lisp}. The tiles get their values from structured records, so changing the CLI's English labels won't rename a tile.

## System design

### What does a successful trial prove? {#ready}

In a packaged trial, follow the call to {sym:report-trial-ready} from {file:generix/lisp/session.lisp} to the World session code. The loop checks that a frame has been counted and the session survived the step without a new fault before sending readiness. The host daemon checks the calling user, compositor process, session, generation and trial deadline. A valid first report starts a stability interval. Repeated readiness messages can't extend it. Surviving that interval can promote the candidate automatically. The owner can also confirm a ready personal trial.

That's an intentionally limited test. A compositor can draw a frame and stay alive while a file synchronizer repeatedly exits. Conversely, a damaged startup preference can affect several generations because the home directory survives selection changes. Keep the desktop report. Next, identify [[services|which supervisor supplied the failure]] before choosing anything to undo.

For the other direction, follow a signed candidate from its [[herbarium#card|signed release entry]] to this local ledger.
