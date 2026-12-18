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
  - sym:herb-local-snapshot
  - file:generix/lisp/session.lisp
  - file:generix/apps/workbench/workbench-world.lisp
  - file:generix/apps/service-manager/herbarium.lisp
  - file:lilac-os/lisp/world-commands.lisp
  - file:lilac-os/lisp/world-storage.lisp
  - file:lilac-os/lisp/world-client.lisp
  - file:lilac-os/lisp/hostd.lisp
  - file:lilac-os/lisp/hostd-session.lisp
requires: []
verified: "2026-12-18 generix@bb92f7f lilac-os@04f60be"
---

# Which desktop are you actually running?

Your desktop looks unchanged after an update. A sync tool has stopped working. A service window shows a failed row. You could spend the afternoon chasing a bad release. First establish whether the release has even run.

In this book we'll follow that report from the screen to the program that started the desktop. The examples use invented generation IDs, a built-in set of sample services and a private log store. You can solve the cases on paper. You don't need to install anything, change a boot target or restart a real service.

## Read one line {#status}

On a managed LILAC desktop, open Workbench with {key:open-workbench}. Look for **World**. The card headed **Desktop** identifies the running generation. **Status** asks LILAC about the selection for your account. The equivalent report comes from `lilac-ctl world status`. For the offline exercise, use this sample.

```text
Running gen-010  Next login gen-011  Known good gen-010  Trial gen-011  Failures 0
```

Cover everything after the first two fields. Which version must contain a bug you're seeing in this session, if the bug came from the installed desktop code? Start with **gen-010**. The new selection hasn't replaced the program you're using. A live edit could also have changed that program since login.

Now uncover the rest. **Known good** is the recorded recovery choice. **Trial** identifies the candidate under evaluation. The zero belongs to its failure counter. It says nothing about the number of failed services. A service problem could predate the selection entirely.

**No World tab?** In an ordinary checkout or the Handbook's nested practice desktop, that's expected. The Workbench registers this mode in a LILAC-prepared image. You can still use the offline readings here and the [[services#mock|sample service window]]. A standalone Generix desktop on another Linux distribution may be managing systemd services.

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

In {file:generix/apps/workbench/workbench-world.lisp}, {sym:world-status} starts a background operation. The Workbench invokes the operator tool with a list of arguments. Read the formatting branch in {file:lilac-os/lisp/world-commands.lisp}. The display label **Next login** comes from the field `:active`. Treating `:active` as the running process would give the wrong answer on the first line of this chapter.

The client asks **lilac-hostd**, the host daemon. In {file:lilac-os/lisp/hostd.lisp}, `%hostd-world-status` combines two sources. It asks the session provider about a running desktop and reads the selection ledger for the peer's user ID. The distinction survives even when both IDs happen to agree.

**Service Manager** has its own **Generations** view. With the host daemon socket and CLI available, {sym:herb-local-snapshot} can combine the personal World list with other supervisor slots. Without that route it asks the service backend. The remote catalog on the right has an independent refresh path. Leave this tab closed for offline practice, even with sample services selected.

## System design

### What does a successful trial prove? {#ready}

In a packaged trial, look for {sym:report-trial-ready} in {file:generix/lisp/session.lisp}. The loop checks that a frame has been counted and the session survived the step without a new fault before sending readiness. The host daemon checks the calling user, compositor process, session, generation and trial deadline. A valid first report starts a stability interval. Repeated readiness messages can't extend it. Surviving that interval can promote the candidate automatically. The owner can also confirm a ready personal trial.

That's an intentionally limited test. A compositor can draw a frame and stay alive while a file synchronizer repeatedly exits. Conversely, a damaged startup preference can affect several generations because the home directory survives selection changes. Keep the desktop report. Next, identify [[services|which supervisor supplied the failure]] before choosing anything to undo.

For the other direction, follow a signed candidate from its [[herbarium#card|Herbarium card]] to this local ledger.
