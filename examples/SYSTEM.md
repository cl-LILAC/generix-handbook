<!-- Generated from pages/ by make preview. Edit the chapter sources. -->

# Running LILAC OS

Generix Handbook · Draft · Generix `83b63cc`

<details>
<summary>Source revisions for this edition</summary>

- [generix](https://github.com/cl-LILAC/generix/tree/83b63cc28ed3df465b24fe0563d4416ba9cd1557) `83b63cc28ed3df465b24fe0563d4416ba9cd1557`
- [cl-side2](https://github.com/cl-LILAC/cl-side2/tree/227b01d2eb0d9e160258a7b9af8ab4271e7644dc) `227b01d2eb0d9e160258a7b9af8ab4271e7644dc`
- [lilac-os](https://github.com/cl-LILAC/lilac-os/tree/80b7f3fa86465e16c85b668fec19d2724a3e3be8) `80b7f3fa86465e16c85b668fec19d2724a3e3be8`
- [lilac-init](https://github.com/cl-LILAC/lilac-init/tree/a2d78a9887461ca42d15274c1058ac412aad4fa7) `a2d78a9887461ca42d15274c1058ac412aad4fa7`
- [herbarium](https://github.com/cl-LILAC/herbarium/tree/cfe252660a02ac046a4a5e58867d3ba434ddc528) `cfe252660a02ac046a4a5e58867d3ba434ddc528`
- [side2d](https://github.com/cl-LILAC/side2d/tree/4ffd5c9421a1cb672daa85edb82420dd05dcbd68) `4ffd5c9421a1cb672daa85edb82420dd05dcbd68`
- [cadrlet](https://github.com/cl-LILAC/cadrlet/tree/d8acd8967f9d8f109877c924e6abb4a5213da50e) `d8acd8967f9d8f109877c924e6abb4a5213da50e`
- [glish](https://github.com/cl-LILAC/glish/tree/099750024ea4c99141be79d551ba6fdd9a472d27) `099750024ea4c99141be79d551ba6fdd9a472d27`
- [glisp](https://github.com/cl-LILAC/glisp/tree/4613e5899ab5fb0803ad2179d03ad843c779e0be) `4613e5899ab5fb0803ad2179d03ad843c779e0be`
- [generix-font](https://github.com/cl-LILAC/generix-font/tree/21017a38765e1bda5b551de32589a9eb17b606c6) `21017a38765e1bda5b551de32589a9eb17b606c6`

</details>

Find the running generation. Follow an unhealthy service to its supervisor, look for evidence in the log, and learn which decisions survive a reboot. Each chapter begins at the controls. **Under the hood** follows the Lisp. **System design** asks where the behavior belongs.

[Download the searchable offline edition](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/handbook.html) · [Setup and verification](../CONTRIBUTING.md)

## Contents

1. [Which desktop are you actually running?](#chapter-generations) — Separate the running desktop, the next login and the OS underneath both.
2. [What starts after you sign in?](#chapter-login) — Count three desktops and two supervisors. See which one keeps the old environment.
3. [A failed service with no pending faults](#chapter-services) — Diagnose a sample sync failure and try two different responses in memory.
4. [Why did the failure disappear from Logs?](#chapter-logs) — Read two sample events, test three filters and find the gap in a live tail.
5. [Who answers lilac-ctl?](#chapter-lilac-ctl) — Locate a missing user service and distinguish a bad request from a denied one.
6. [Which fork made this desktop?](#chapter-next-login) — Follow three ways to save a desktop and explain how each can return the same ID.
7. [Why the greeter is waiting](#chapter-pid1) — Walk the login dependencies, then predict which failure ends a restart loop.
8. [Which change would you undo?](#chapter-recovery) — Read desktop and OS trial records and check whether a restore point still matches.
9. [Which Handbook did we ship?](#chapter-builder) — Trace a missing edition from the build plan to the desktop selected at login.
10. [What did Herbarium actually verify?](#chapter-herbarium) — Spot a stale catalog and trace a signed release through installation and verification.
11. [How much of this machine should travel?](#chapter-transfer) — Choose what leaves the machine and predict what a recipient can safely try.
12. [Edit a service without starting it](#chapter-service-manifests) — Translate a sample unit, repair its readiness test and see what survives a reload.
13. [What can a guest application reach?](#chapter-guests) — Check a viewer’s file and network access in an offline launch plan.

---

<a id="chapter-generations"></a>

## 01 · Which desktop are you actually running?

Your desktop looks unchanged after an update. A sync tool has stopped working. A service window shows a failed row. You could spend the afternoon chasing a bad release. First establish whether the release has even run.

In this book we'll follow that report from the screen to the program that started the desktop. The examples use invented generation IDs, a built-in set of sample services and a private log store. You can solve the cases on paper. You don't need to install anything, change a boot target or restart a real service.

<a id="chapter-generations-status"></a>

### Read one line

On a managed LILAC desktop use [`Super+Space`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/palette.lisp#L1854), enter `>open-epoch` and choose [`open-epoch`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/epoch.lisp#L153). The old Workbench World controls moved into [Generix Epoch](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/epoch.lisp#L127). Wait for the inventory and read the four tiles across the top. In a narrow window they can wrap. The first pair compares **RUNNING DESKTOP** with **NEXT LOGIN**. The second compares **RUNNING OS** with **NEXT BOOT**.

Suppose the first pair shows `gen-010` and `gen-011`, while both OS tiles show `os-004`. Which change needs a reboot? Neither desktop choice requires one. The machine can keep the same root through two logins that run different versions of Generix.

Compare the desktop pair with the following sample from `lilac-ctl world status`. The report adds the trial record. In Epoch look for a **Desktop trial** banner with a fallback ID. Select the banner to inspect the candidate and read its failed starts. Leave the selection controls alone. To update the local reading, use **Refresh** while on **Local** or **Epoch map**. The same footer button on Herbarium refreshes a registry instead.

```text
Running gen-010  Next login gen-011  Known good gen-010  Trial gen-011  Failures 0
```

Assume one managed login for this account. Cover everything after the first two fields. Which version must contain a bug you're seeing in this session, if the bug came from the installed desktop code? Start with **gen-010**. The new selection hasn't replaced the program you're using. A live edit could also have changed that program since login.

Now uncover the rest. **Known good** is the recorded recovery choice. **Trial** identifies the candidate under evaluation. The zero belongs to its failure counter. It says nothing about the number of failed services. A service problem could predate the selection entirely.

**Standalone** or **Unavailable**? Epoch can open on a checkout with no managed login. A dash for the running desktop means the app found no generation ID. **Local** can still show supervisor slots, or a notice about a missing provider. In the practice desktop use these paper readings and the [sample service window](#chapter-services-mock). For a tour of the actual map and its Inspector, see [Generix Epoch](DESKTOP.md#chapter-epoch).

<a id="chapter-generations-timeline"></a>

### Read the next two reports

Suppose you later receive these two lines, in order, from the same account.

```text
Running gen-011  Next login gen-011  Known good gen-010  Trial gen-011  Failures 0
Running gen-011  Next login gen-011  Known good gen-011  Trial -        Failures 0
```

In the first report the candidate is running. In the second it has been promoted. No change to the running ID was needed for that last transition. The ledger changed while the same desktop could stay open.

A **generation** is an installed version with a descriptive record. A desktop generation can include a saved Lisp executable, native libraries, assets and corresponding source. A **ledger** keeps the current choices and trial history. Building another generation makes a candidate available. Selecting it changes the plan for login. Running it starts a new desktop process. Promotion makes it the recovery choice. Those are four separate events.

### Under the hood

<a id="chapter-generations-identity"></a>

#### Three identifiers worth writing down

A useful report records the user scope, the running desktop ID and the mounted OS identity. The last one matters because a desktop can depend on host libraries. A service in the same machine can have its own independently selected version.

- **Desktop.** `world status` reports the caller's selection. `world list` can show personal and system generations together. A personal selection takes precedence over the system default. Another user's desktop can legitimately differ.
- **Service.** The CLI's `gen list` asks the supervisor about generation slots. A slot is a named place for a choice of implementation. Comparing the newest-looking names in that list won't establish the identity of your running compositor.
- **OS.** `world epoch gen-011` describes the OS recorded at save time and the current OS context. It can report a matching restore point. We'll examine that match in [the recovery exercise](#chapter-recovery-epoch).

To predict which desktop a command will describe, inspect `%world-base` in [`lilac-os/lisp/world-client.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-client.lisp). An explicit ID wins. Otherwise it prefers the reported running ID, then a generation named in the process environment, then the selected ID. In our first report an unqualified epoch inquiry can describe the old desktop. Include the ID when comparing reports.

<a id="chapter-generations-route"></a>

#### Follow Status through the system

Open [`generix/apps/epoch/views.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/views.lisp) and follow `status-row`. The running tile uses the packaged image’s generation ID. In a source checkout it can instead show the host's `:running` value. Next login reads `:active`. Running OS reads `:os-snapshot`. Next boot looks for a snapshot row flagged `:active-p`. Swapping the meanings of running and active would put the first fault report against the wrong code.

Where do the records come from? [`epoch-refresh`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/operations.lisp#L23) queues a local read. In [`generix/apps/epoch/model.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/model.lisp), [`read-local`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/model.lisp#L169) normally asks a managed host for `world inventory` and separately asks `gen list` for the other supervisor slots. A slot query can fail without losing the desktop list. Older hosts can fall back to individual status, list and OS queries. When the only provider is a service backend, the rows come from its generation list. A slot named after a desktop can show up there even when the personal ledger is unavailable.

In [`lilac-os/lisp/world-client.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-client.lisp), `desktop-world-inventory` asks **lilac-hostd** for `:epoch-inventory` and adds details about the installed desktops. Follow that request into [`lilac-os/lisp/epoch-inventory.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/epoch-inventory.lisp). It asks for the same status as the shorter CLI inquiry. In [`lilac-os/lisp/hostd.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/hostd.lisp), `%hostd-world-status` combines the session provider's running desktop with the ledger for the caller's user ID.

**Suppose you have two logins under the same account.** In [`lilac-os/lisp/hostd-session.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/hostd-session.lisp), `%session-user-world` returns the first matching live session it finds, including locked sessions. It needn't be the one with your keyboard. Ask the Listener in front of you for `(generix.world:generation-id)`. Compare that result with the running tile and the ID of the fork you mean to save. If the host disagrees, work through [the missing edit](#chapter-next-login).

Why can a mistake here compile the wrong files? Follow [Save World](DESKTOP.md#chapter-world-handoff) into `%world-base`. The desktop has checked for unsaved buffers in this image only. Passing `--base` keeps that choice of parent intact when the host has a different default. Two sessions editing the *same* fork can still have different unsaved buffers. Try [the three-login experiment](#chapter-login-predict) to see why the sessions might share a supervisor as well.

If you encounter [`world-status`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/world-session.lisp#L114) in [`generix/lisp/world-session.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/world-session.lisp), that's a separate command. In a packaged image it can open Epoch through the old [`open-workbench-world`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/world-session.lisp#L109) name and run `world status` as a job. The short output format lives in [`lilac-os/lisp/world-commands.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-commands.lisp). The tiles get their values from structured records, so changing the CLI's English labels won't rename a tile.

### System design

<a id="chapter-generations-ready"></a>

#### What does a successful trial prove?

In a packaged trial, follow the call to [`report-trial-ready`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/world-session.lisp#L73) from [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session.lisp) to the World session code. The loop checks that a frame has been counted and the session survived the step without a new fault before sending readiness. The host daemon checks the calling user, compositor process, session, generation and trial deadline. A valid first report starts a stability interval. Repeated readiness messages can't extend it. Surviving that interval can promote the candidate automatically. The owner can also confirm a ready personal trial.

That's an intentionally limited test. A compositor can draw a frame and stay alive while a file synchronizer repeatedly exits. Conversely, a damaged startup preference can affect several generations because the home directory survives selection changes. Keep the desktop report. Next, identify [which supervisor supplied the failure](#chapter-services) before choosing anything to undo.

For the other direction, follow a signed candidate from its [signed release entry](#chapter-herbarium-card) to this local ledger.

[Back to contents](#contents)

---

<a id="chapter-login"></a>

## 02 · What starts after you sign in?

[`login-trace.lisp`](../examples/login-trace.lisp)

A new desktop has arrived. A colleague signs in and sees the update. Your second login shows it too. Your original desktop is still open, locked. Which of the new desktops depends on a supervisor that was already running before the update?

We can answer this without a second computer, a password or a reboot. We'll give the program that plans a LILAC session a substitute for its last step. Whenever it would start a process, our substitute will write down the request.

<a id="chapter-login-report"></a>

### Start with one report

On a managed desktop open the [Listener](DESKTOP.md#chapter-inside-generix-query). Evaluate this one line. Keep the answer local.

```lisp
(list (uiop:getenvp "XDG_SESSION_ID") (generix.world:generation-id) (sb-posix:getpid))
```

Read the complete result in the **=>** footer as **login**, **build**, **process**. A chip for `NIL` can represent one item in a longer list. One possible answer is `("sess-8" "gen-011" 2307)`. That tells you which desktop is interpreting this question. Compare the middle item with **RUNNING DESKTOP** and **NEXT LOGIN** in [Epoch](#chapter-generations-status). In a source checkout expect `NIL` for the middle item. The Handbook's `make try-desktop` starts with a fresh environment. Both login and build should be `NIL` there. A manual nested launch can inherit the outer session name. A name by itself is weak evidence.

Away from LILAC, use the letters and numbers below. The experiment starts **after** account selection. The desktop image ships a greeter for one seat. We're giving the session provider three hypothetical seats so we can keep the first login alive through the next two.

<a id="chapter-login-predict"></a>

### How many programs will start?

A seat is a place to sit down and use the machine, with its own input and display. A user ID names an account. A login connects the two for a while.

1. Account **4100** signs in at A. The selected desktop is `gen-010`. A locks the screen.
2. The administrator changes the default for future logins to `gen-011`. Neither account has a personal override.
3. **4100** signs in at B. Account **4200** signs in at C.

Draw three boxes for the three desktops. Now draw a small circle for each copy of the program that looks after a user's background services, the **user supervisor**. Would you draw one, two or three?

<a id="chapter-login-launches"></a>

### Read the launch requests

This table comes from `examples/login-trace.lisp`. The first column numbers requests in order. The last column shows the generation in the environment supplied **at launch**.

```text
Launch  Role          Login  Account  Generation
1       supervisor    A      4100     gen-010
2       desktop       A      4100     gen-010
3       desktop       B      4100     gen-011
4       supervisor    C      4200     gen-011
5       desktop       C      4200     gen-011
```

**Two circles.** Draw a line from both A and B to number 1. Draw a line from C to number 4. The two sessions of account 4100 share a supervisor. The two desktops running `gen-011` use different supervisors.

Cover row 2. Suppose A logs out instead of unlocking. As long as B is still there, the first supervisor stays. Its original environment can now refer to a login that has **ended**. Which desktop is wrong? Neither. What you found is a program whose lifetime belongs to an account.

To reproduce the table from a trusted Handbook checkout with SBCL and a sibling `lilac-os` source tree, run the following from the Handbook directory. Set `LILAC_OS_DIR` if your tree is elsewhere.

```sh
make trace-login
```

This uses a temporary directory under `build/`. The script stages two invented desktop descriptors. It runs neither desktop. The printed numbers are labels, never process IDs. It checks the five requests, the selected commands and the supervisors assigned to the three records.

### Under the hood

<a id="chapter-login-greeter"></a>

#### The first process has a surprising name

Start in [`lilac-os/image/desktop/mkosi.extra/etc/lilac/services.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/image/desktop/mkosi.extra/etc/lilac/services.lisp). The [greeter service](#chapter-pid1-graph) runs `lilac-ctl greeter --seat seat0 --vt 1 --loop`. This is another job for the [control program](#chapter-lilac-ctl-scope). It runs as the greeter user. Read `run-greeter-session` in [`lilac-os/lisp/ctl.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/ctl.lisp). It can wait for an existing session on that seat and virtual terminal to end.

Follow `login-os-session` through [`lilac-os/lisp/backends/system.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/backends/system.lisp) to [`lilac-os/lisp/backends/hostd-client.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/backends/hostd-client.lisp). It becomes a `:session-login` request to **lilac-hostd**, the host daemon. In [`lilac-os/lisp/hostd.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/hostd.lisp) find the matching operation, then `provider-login-session` in [`lilac-os/lisp/hostd-session.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/hostd-session.lisp). The normal password path resolves the account and verifies the login before choosing a compositor.

<a id="chapter-login-choose"></a>

#### Which executable?

In [`lilac-os/image/desktop/mkosi.extra/etc/lilac/session.sexp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/image/desktop/mkosi.extra/etc/lilac/session.sexp) you'll see a compositor path containing `gen-001`. On the same screen find `:manage-compositor` and `:generation-slot`. Is this desktop stuck on version 001?

For the ordinary managed login with no command override, `%session-resolve-compositor-spec` consults the slot. Trace `%world-login-selection` into [`lilac-os/lisp/world-storage.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-storage.lisp). A personal ledger can take precedence. The launch check can also reject an incompatible installation and look for a compatible recovery choice. A resolved generation supplies its own command, working directory information and environment. The configured compositor is a fallback when no selection supplies a command. A failed integrity check can stop login.

In our example `stage-os-generation` in [`lilac-os/lisp/generations.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/generations.lisp) writes the descriptors under a temporary root. Their commands name files that don't exist. We wanted to know what the host would ask to launch. The example provides no evidence about the contents of an installed generation.

<a id="chapter-login-reuse"></a>

#### Where did row 3 come from?

Return to `provider-login-session`. It prepares the runtime directory using the **user ID**. It passes the selected generation environment to `%session-ensure-user-supervisor`. For A the latter asks for a user instance of `cl-init --serve`, giving it a socket and manifest paths. For B it finds an existing live entry keyed by 4100 and returns the earlier process ID. Nobody runs the new environment through that process again.

The provider still calls `%session-open-compositor` for B. The desktop launch combines the compositor settings with B's generation environment. That's why our recorder saw `gen-011` on row 3. The real host records the compositor's process ID on the **session**.

The recorder replaces the final spawn via `:spawn-fn`. Its numeric replies stand in for processes that remain available. It uses the real launch helpers and checks the account lookup, including the case of a locked session. It omits authentication, home setup, process execution, generation pins and trial accounting. The logout prediction follows `%session-close-record`. The experiment checks the decision about other sessions and never asks the operating system to terminate anything.

### System design

<a id="chapter-login-identity"></a>

#### Which key identifies the thing you want?

Suppose a trial at B needs to report a successful first frame. Using the supervisor's login name would identify A. Using the user ID could identify **either** A or B. Using the build would confuse B with C. Follow [`report-trial-ready`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/world-session.lisp#L73) in [`generix/lisp/world-session.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/world-session.lisp) to `%session-world-ready` in the host. The host can check the session ID, generation, user and sending process against the compositor it launched. The [stability test](#chapter-generations-ready) comes later.

Now look at `workbench-mcp-socket-path` in [`generix/apps/workbench/workbench-mcp.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-mcp.lisp). One default is a fixed name beneath `XDG_RUNTIME_DIR`. Our A and B share that directory. A path chosen that way can't tell those two desktops apart. On older images the second Workbench server could remove the first one's address. The first Agent Bus could still be answering at its usual address. One agent could now be reading A's windows and B's files.

The current listeners share the checks in [`generix/lisp/local-listener.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/local-listener.lisp). The second server refuses a live socket. This preserves the first listener. It still leaves a client pointed at A when you may be looking at B. Each service starts independently.

Give each session distinct private paths for `GENERIX_MCP_SOCKET` and `GENERIX_WORKBENCH_MCP_SOCKET` **before either desktop starts**. Configure each client to match. [Compare the serving process with the Listener](SESSIONS.md#chapter-agent-tools-practice) before giving an agent a task. If you can't tell the sessions apart, keep the agent out of both.

Here's a useful review question for a new background tool. Would you expect a second copy when the same person signs in at another seat? A file synchronizer might reasonably cover both sessions. An input controller needs a particular desktop. A tool that shows you both needs separate records for the account and each session, and a way to report when one of those sessions has disappeared.

[Back to contents](#contents)

---

<a id="chapter-services"></a>

## 03 · A failed service with no pending faults

A file hasn't arrived. The desktop works and the network icon looks fine. Is the synchronizer even alive? We'll use a built-in simulation of a broken machine. Two ways of dealing with the same failure will teach us how much we can infer from a healthy-looking screen.

<a id="chapter-services-mock"></a>

### Open the sample machine

Opening [Service Manager](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/service-manager.lisp#L1263) with [`open-service-manager`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/service-manager.lisp#L1286) can contact a real supervisor. For this lesson use the Handbook's practice desktop (`make try-desktop` from a prepared Handbook checkout) and explicitly request the **Mock** backend. A temporary home directory alone doesn't prevent a program from acting with your permissions.

Use the Listener that opens in the fresh practice window. If you closed it, use the inner **λ → Meta-Run...** and `>open-listener`. On a standalone desktop its shortcut is [`Super+l`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session.lisp#L1345). Evaluate this as one line.

```lisp
(generix.service-manager:open-service-manager :backend (generix.service-manager:detect-service-backend :prefer :mock) :backend-choice :mock)
```

Check for **Backend: Mock** and **LILAC-INIT (MOCK) · PID 1 · 11 UP · 1 FAIL**. Stop the exercise if you don't see Mock. Stay in **1 Services** and **2 Faults & Restarts**. Leave the backend selector alone, including the `b` shortcut. Skip **Workbench Logs**, agent tools and **Generix Epoch…**. Beware the `3` shortcut. In Service Manager it opens Epoch on **Local**. In Epoch it can open **Herbarium** and contact a registry, even after you came from Mock. We'll use only the sample rows and fault buttons here.

<a id="chapter-services-find"></a>

#### Find the missing process

![On the mock machine Syncthing is enabled. Its process ID is missing. The last log line ties the failed starts to fault 1.](../examples/figures/failed.png)

*One failed service. On the mock machine Syncthing is enabled. Its process ID is missing. The last log line ties the failed starts to fault 1.*

Choose **All** on the Services tab. There are 13 services. The header accounts for 12. Which one is missing from those counts?

Look for **sshd**. It's stopped. The header counts running and failed services, leaving stopped ones out. Choose **Failed** to narrow the list to **syncthing**. Click that row and read the unit details.

- **Enabled** tells us it's meant to start under the sample configuration.
- **PID** has no number. The supervisor has no current process to show us.
- The dependency **iwd** is running. That gives us a reason to investigate the synchronizer first. It doesn't establish that any peer is reachable.

In **RECENT LOGS**, read from the start message at 01:41:00. A warning mentions a database lock. At 01:41:02 the program reports lock contention and exits with code 2. Two seconds later the supervisor reports an exhausted restart budget and registers fault number 1.

Two different programs have spoken. The first describes the problem it encountered. The second explains why waiting for another automatic attempt may get you nowhere. Even a warning that calls a lock stale can't tell you whether another writer currently holds the database. Leave the files alone. In a real incident you'd want to identify any other instance and the database it owns.

<a id="chapter-services-ack"></a>

#### Make a prediction

![The simulated supervisor has one decision pending. Note the 1 FAIL in the top strip.](../examples/figures/pending.png)

*Before Mark Failed. The simulated supervisor has one decision pending. Note the 1 FAIL in the top strip.*

![The pending list is empty. The top strip still says 1 FAIL.](../examples/figures/acknowledged.png)

*After Mark Failed. The pending list is empty. The top strip still says 1 FAIL.*

Choose **2 Faults & Restarts** and select fault 1. On this sample machine, what would **Mark Failed** do to the list of services? Write down your guess before you try it.

With **Mock** still selected, click **Mark Failed**. The summary reads **No pending faults reported**. Look up at the header. It still counts **1 FAIL**. Go back to Services and choose **Failed**. The synchronizer is still there. You've answered the supervisor's question about what to do next. You haven't started a process.

Now return to the Listener and evaluate the same line again. It supplies a fresh sample backend even if the window is already open. Check **Mock**, return to fault 1 and choose **Retry Service**. Check **All** and select **syncthing**. This time the sample has given it a PID and moved it to running. The sample never launched a synchronizer or moved any files. Close the focused sample window with [`Super+q`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/session.lisp#L573).

### Under the hood

<a id="chapter-services-records"></a>

#### Which object disappeared?

Compare the presentation methods in [`generix/apps/service-manager/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/protocol.lisp). A [`managed-service`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/protocol.lisp#L349) has a name, a state and sometimes a process ID. A [`service-fault-record`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/protocol.lisp#L352) names an incident, the affected service and the condition. A [`system-generation`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/protocol.lisp#L355) names a slot, a generation ID and a status.

All three labels can mention the same service. Only the fault row identifies the question you answered with **Mark Failed**. Removing that row leaves the service's state legible. Switching the version in a slot would require yet another operation. That distinction is why the next two tests ask you to check different views.

<a id="chapter-services-backend"></a>

#### What changed between attempts?

The form passed a new object into a window that can be reused. Switching tabs with [`svc-app-select-tab`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/service-manager.lisp#L721) leaves that object in place. The object owns the sample services, log lines and pending faults. In [`generix/apps/service-manager/backends.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/backends.lisp), follow [`detect-service-backend`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/backends.lisp#L1142) through its `:mock` branch. Compare the default path. Auto tries a LILAC supervisor, then picks **systemd User** if it finds `systemctl`, then falls back to sample data. Finding the command on disk doesn't prove the user manager is reachable. A real machine can even display these exact sample failures if detection falls through to Mock.

Read [`service-manager-protocol`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/protocol.lisp#L501) in [`generix/apps/service-manager/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/protocol.lisp) for the questions every implementation has to answer. Listing services and listing faults are separate calls. In [`generix/apps/service-manager/service-manager.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/service-manager.lisp), the header counts service states. The empty-fault summary looks at the other list. A failed fault query can also yield an empty list on the LILAC backend. When the two disagree, record the backend, connection status and individual service state before interpreting the summary.

<a id="chapter-services-epoch"></a>

#### Where did the third tab go?

Older instructions say to press `3` for **Generations**. Follow the `:generations` branch in [`svc-app-select-tab`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/service-manager.lisp#L721). Outside a text field, the key and the **Generix Epoch…** button both call [`open-generations`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/service-manager.lisp#L715). It opens or focuses [Generix Epoch](DESKTOP.md#chapter-epoch) on **Local**, passing the service backend and the selected name. A selected fault can supply that name too. Look for **From Service Manager**. A matching supervisor slot can be selected automatically. A service can exist with no matching slot.

**Check which supervisor you would change.** Say you came from a user service on a custom socket. On a managed machine, `read-local` can take the host path and fetch service slots with `gen list` through the default control program. It doesn't pass that socket along. A matching name can highlight a system slot. The banner records how you got here. Verify the [scope](#chapter-lilac-ctl-scope), slot and generation separately before considering an operation. A system change can affect everyone.

With Mock, the local inventory uses the backend's sample generation slots. It has no personal desktop ledger. See `read-local` in [`generix/apps/epoch/model.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/model.lisp). Now compare the third entry of `+pages+` with the third shortcut in the manager. Epoch's third page, [Herbarium](#chapter-herbarium), has its own source of data. A mock service backend can supply a convincing list of slots without isolating the next window's other tools.

<a id="chapter-services-restart"></a>

#### Whose restart is it?

[`svc-app-invoke-fault-restart`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/service-manager.lisp#L811) sends a choice associated with a particular fault. Mock handles it immediately. Real work can finish asynchronously. On LILAC, the supervisor in [`lilac-init/lisp/supervisor.lisp`](https://github.com/cl-LILAC/lilac-init/blob/a2d78a9887461ca42d15274c1058ac412aad4fa7/lisp/supervisor.lisp) can start another process for **Retry Service**, suppress future automatic retries for **Disable Service**, or acknowledge the failure. Disabling at runtime doesn't edit the installed service declaration. The ordinary Start, Stop and Restart controls act on a service directly and can affect a live machine.

### System design

A service is a named responsibility. A process is one attempt to fulfill it. A pending fault is a request for a decision after attempts have gone wrong. The sample left the same service name in place, supplied a new process only on retry and removed the fault in both cases.

That distinction matters when writing a monitor. Count failed services if you're answering “what's down?” and pending faults if you're answering “who needs a decision?” To find out what happened before either count changed, follow the [two paths to the logs](#chapter-logs).

[Back to contents](#contents)

---

<a id="chapter-logs"></a>

## 04 · Why did the failure disappear from Logs?

You found a lock warning under **RECENT LOGS** in [Service Manager](#chapter-services). You'd like to see what happened around it. The obvious next button is **Workbench Logs**. Will the same warning be there?

In our sample case there's a good reason to expect it to be missing. Service Manager got those four lines from a simulated machine. Workbench has its own connection to a log daemon. The button can open a window on the real host, even while Service Manager says Mock. Leave it closed for this exercise. We'll read a small invented extract instead.

**Which history?** If you followed **Generix Epoch…** from [Service Manager](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/service-manager.lisp#L1263), **Details** opens Epoch's **Activity** page. It lists operations from this desktop session. Use it to see whether an installation finished. To look for the service's warning, go back to the service row or use Workbench Logs. An empty Activity page tells you nothing about the supervisor.

<a id="chapter-logs-filters"></a>

### Find the fault

On a configured desktop, [`open-workbench-logs`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-logs.lisp#L522) opens the [`Logs`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-logs.lisp#L527) mode of Workbench. Its table shows the newest records first. Here are two rows with times omitted.

```text
#42  ERROR  service-event/syncthing  service-fault
#41  WARN   cl-init/service          Scheduling restart 3/3 for :SYNCTHING
```

Read from the bottom up. One row reports an intention to try again. The next records a fault. The **Origin** column joins two fields. The part before the slash identifies the source of the record. The part after it identifies the subsystem.

Imagine starting with **CLEAR FILTERS** before each of the following inquiries. Predict the rows you'd see after **APPLY**.

- Set **Level** to **WARN**. Both rows qualify. It's a minimum severity.
- Enter `syncthing` in **Search**. Only 41 remains. Case doesn't matter, but the word has to occur in the message. Look carefully at which column contains the name on row 42.
- Put `syncthing` in **Subsys** instead. Only 42 remains. Row 41 belongs to `service`, even though it names the program.

Selecting a row opens its record in the Inspector. The extra data on our sample row 42 includes `(:name :syncthing :exit-code 2)`. That's where to look for a machine-readable field before trying to split a message into words. We deliberately shortened the message in this example. The current event converter usually prints the event data in the message too, so both rows could match a real text search.

**A practical search order.** Start with the connection indicator and **Source: All**. Clear old filters, refresh and find the time window. Narrow to **service-event** to see decisions about services. Widen again to see what preceded them. The warning that best explains a failure might have a different source and lower severity. Keep the sequence numbers and origins with a report. Read the message and Inspector data for private paths, arguments and credentials before sharing anything.

### Under the hood

<a id="chapter-logs-stores"></a>

#### Two paths from one window

A [`service-log-line`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/protocol.lisp#L358) shows a level, a subsystem and a message. Try covering the message with your hand. Would the subsystem alone tell you which service produced the line? Now uncover it and look for the service name inside an error about a dependency. That can be a message **about** the service from an entirely different writer.

Follow [`svc-read-logs`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/protocol.lisp#L523) in [`generix/apps/service-manager/backends.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/backends.lisp). The systemd implementation consults the journal. The LILAC implementation requests up to 80 recent records from the supervisor and looks for the service name in the subsystem or message. **If none match, it can show the whole batch.** A line beneath a service's name can concern an unrelated program. The supervisor keeps a bounded in-memory ring, by default 1,024 records, in [`lilac-init/lisp/log.lisp`](https://github.com/cl-LILAC/lilac-init/blob/a2d78a9887461ca42d15274c1058ac412aad4fa7/lisp/log.lisp).

Follow [`svc-app-open-workbench-logs`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/service-manager.lisp#L901) in [`generix/apps/service-manager/service-manager.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/service-manager.lisp). It can pass the selected service along. The caller catches command errors and can still print **Opened Super-Workbench Logs**. Check the actual window. The Workbench route in [`generix/apps/workbench/workbench.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench.lisp) selects a mode. Entering it refreshes the query with the existing filter state. Clear any previous investigation's filters before assuming the service name was applied.

In [`generix/apps/workbench/workbench-logs.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/workbench/workbench-logs.lisp), a background worker asks **lilac-logd** through `/run/lilac/logd.sock` by default. An offline indication can coexist with earlier rows still on screen.

In [`lilac-os/lisp/logd.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/logd.lisp), `%ingest-init-event` converts an ordinary supervisor log into a `:cl-init` record. It turns a service fault event into a `:service-event` error. A report and the event it describes can both appear. Count distinct incidents by correlating the service, time and fault details. Counting every red row can double the estimate. This feed also depends on what the daemon subscribed to. A per-user supervisor can have records outside the system feed.

To explain the third history, find `history-page` in [`generix/apps/epoch/views.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/views.lisp). Each row starts as a time, operation title and status from `world::*history*`. In [`generix/lisp/world-session.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/world-session.lisp), `announce` keeps at most 100 entries, including starts and completions. Closing Epoch leaves that list in the running Lisp image. It has no log daemon sequence number. Compare timestamps and actions across views before assuming two records describe the same event.

<a id="chapter-logs-tail"></a>

#### Where did the first five go?

**LIVE TAIL** polls roughly once a second while active. Imagine the last sequence number on screen is 42. Between polls, 205 records arrive and all pass the filters. Their numbers run from 43 through 247.

The next request asks for entries strictly after 42, with a limit of 200. In [`lilac-os/lisp/log-store.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/log-store.lisp), `query-log-store` takes the newest matching entries and returns them in chronological order. The answer begins at **48** and ends at **247**. The Workbench remembers 247 for the next request. Entries 43 through 47 never crossed the screen. The Handbook's [offline exercise](#chapter-lilac-ctl-offline) checks this arithmetic against the real store.

A second limit applies after the reply. Workbench keeps up to 400 rows and reverses them for display. It can send a recognized subsystem keyword to the daemon. For a name handled as a plain string it filters the returned rows locally. An older match can fall outside the batch before the client checks the name.

### System design

The supervisor needs recent context even during early startup. A separate log daemon can combine sources and retain more history on disk. The default store keeps 2,048 recent entries in memory and rotates files under `/var/log/lilac`. Retention still has a limit.

When a line goes missing, reconstruct the path in order. Which supervisor observed it? Did the daemon ingest it? Did it survive retention and the query limit? Did the interface filter it out? A gap in a filtered view alone settles none of those questions. Next we'll work out [which program receives a request](#chapter-lilac-ctl) when you use the command line.

[Back to contents](#contents)

---

<a id="chapter-lilac-ctl"></a>

## 05 · Who answers lilac-ctl?

A missing service can be harder to diagnose than a failed one. Imagine that a report from a LILAC machine shows a working audio session, yet the list from `lilac-ctl services` has no WirePlumber. Before deciding the installation is broken, ask which list you read.

<a id="chapter-lilac-ctl-scope"></a>

### Find the right supervisor

Here are two shortened, invented reports. Use them on paper. The command lines identify the requests that could produce such lists on a configured machine.

```text
lilac-ctl services
    seatd          running
    lilac-hostd    running

lilac-ctl --user services
    dbus-session   running
    pipewire       running
    wireplumber    running
```

**lilac-ctl** is the command-line client. The first request normally goes to the system supervisor, the first process on the machine. The second asks a separate supervisor started for a login. Both can speak the same protocol and both can be right.

On the hardware image look in [`lilac-os/image/hardware/mkosi.extra/etc/skel/.config/lilac/services.d/40-wireplumber.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/image/hardware/mkosi.extra/etc/skel/.config/lilac/services.d/40-wireplumber.lisp). This is a template for a new home directory. It gives WirePlumber two dependencies, `:pipewire` and `:dbus-session`. An existing account's files can differ. In [`lilac-os/lisp/hostd-session.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/hostd-session.lisp), follow the launch of `cl-init --serve`. Its arguments point into the user's home at `.config/lilac/services.lisp` and `.config/lilac/services.d/`.

If WirePlumber were missing from the second list too, check whether the request reached that supervisor at all. A connection failure leaves the list unknown. A successful list with no matching row raises a different question about what definitions that instance loaded. A row marked waiting points you toward [startup dependencies](#chapter-pid1).

### Under the hood

<a id="chapter-lilac-ctl-parse"></a>

#### Stop before the socket

Read `parse-ctl-args` in [`lilac-os/lisp/ctl.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/ctl.lisp). The parser can turn arguments into data without sending anything. Here's a sample input to that function and part of the result.

```lisp
("--user" "--init-sock" "/example/user.sock" "--sexp"
 "service" "inspect" "wireplumber")

(:init-sock "/example/user.sock" :sexp t
 :command :service :subcommand :inspect :name :wireplumber)
```

The explicit socket wins. Without it the system default is `/run/cl-init/control.sock`. The user option normally uses `$XDG_RUNTIME_DIR/cl-init.sock`. If the helper can't supply a path, the parser falls back to `cl-init.sock` in the runtime directory for UID `1000`. On a shared machine, compare that assumption with `id -u` before treating a reply as yours. The `--sexp` option requests a Lisp-readable reply.

Put global options first. Swapping `--user services` to `services --user` produces a parser error. No permission change can make that input valid. You can use the parser to check a desktop client, too. Suppose [Service Manager](#chapter-services) has picked the user supervisor. The direct connection breaks during a refresh. In [`generix/apps/service-manager/backends.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/service-manager/backends.lisp), `%lilac-cli-args-for-op` can rebuild the service listing as `--init-sock PATH --sexp services`. The socket is the one Service Manager chose. The switch for Lisp output tells the CLI to return a list the desktop can read. An empty list is a valid reply.

Try three other cases on paper. The same fallback can list `faults` and `gen list desktop`. It won't retry a restart. A missing reply can mean the first restart succeeded and only the acknowledgment got lost. Check the service's state and PID before deciding whether to act again. Logs have their own reason to stay off this fallback, which the next example exposes.

<a id="chapter-lilac-ctl-route"></a>

#### Predict the destination

In [`lilac-os/lisp/backends/system.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/backends/system.lisp) the client routes operations to different providers.

- `services`, `faults` and `gen list` ask **cl-init** about services, decisions and generation slots.
- `world status` and `os list` ask **lilac-hostd** about the desktop selection and OS generations. The host daemon has its own `--hostd-sock` option.
- `logs --limit 20` tries **lilac-logd**. On a connection error the simple listing can fall back to recent supervisor records. A richer query like `logs --level warn --contains lock` requires the log daemon. It has a separate `--logd-sock` option.

Now predict what changes for `--user logs --limit 20`. Only the init destination changes. A responding log daemon can return the same records either way. If the simple listing succeeds and the filtered query cannot connect, check whether the first answer came from the fallback. That also explains how [Workbench Logs](#chapter-logs) can be offline while a command still returns lines.

<a id="chapter-lilac-ctl-names"></a>

#### What is the next word allowed to mean?

Find [`cl-init --ctl SOCKET logs`](https://github.com/cl-LILAC/lilac-init/blob/a2d78a9887461ca42d15274c1058ac412aad4fa7/lisp/main.lisp#L243) in the Handbook index. `SOCKET` stands for a path, and this name belongs to the supervisor program itself. In [`lilac-init/lisp/main.lisp`](https://github.com/cl-LILAC/lilac-init/blob/a2d78a9887461ca42d15274c1058ac412aad4fa7/lisp/main.lisp) the shortcut expands to `:recent-logs` with a limit of 50. Compare [`cl-init --ctl SOCKET list`](https://github.com/cl-LILAC/lilac-init/blob/a2d78a9887461ca42d15274c1058ac412aad4fa7/lisp/main.lisp#L241). It becomes `:list-services`. The shortcut parser even accepts [`cl-init --ctl SOCKET generations`](https://github.com/cl-LILAC/lilac-init/blob/a2d78a9887461ca42d15274c1058ac412aad4fa7/lisp/main.lisp#L244) although the nearby usage line omits it. The list of shortcuts describes the parser. Permission to use the resulting request is a separate decision.

Now find [`lilac-ctl world save`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-commands.lisp#L9). Suppose the active desktop is `gen-010` and someone has named a child `gen-011`. Does `--id gen-011` tell the builder where to start? Read `*world-commands*` in [`lilac-os/lisp/world-commands.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-commands.lisp). It accepts both `--id` and `--base`. Follow `%ctl-execute-world` into `save-desktop-world` in [`lilac-os/lisp/world-client.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-client.lisp). The ID names the **child**. The base names the **parent**. Leaving out the base can select a [different login](#chapter-generations-route).

You can check the spelling of [`lilac-ctl world discard`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-commands.lisp#L8) and [`lilac-ctl world publish`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-commands.lisp#L16) without making either request. The grammar lists permitted options. The code below it separately requires an explicit confirmation for the first operation and a channel for the second. The offline tests check these refusals. Avoid using a live write to discover the grammar.

<a id="chapter-lilac-ctl-offline"></a>

#### Run the offline cases

With trusted sibling checkouts of lilac-os and lilac-init and their Common Lisp dependencies installed, run this from the Handbook root. Set `LILAC_OS_DIR` and `LILAC_INIT_DIR` to use other checkout paths.

```sh
sbcl --noinform --no-sysinit --no-userinit --script tests/system-offline.lisp
```

The script loads the source systems, parses the sample arguments and checks the policy decisions below. It exercises log queries in a disposable directory under `build/` and simulates recovery selections and service failures. Look for a final `[PASS]` line. It never starts the supervisor loop or calls a daemon. The service manifest in the test even names an imaginary executable.

### System design

<a id="chapter-lilac-ctl-permissions"></a>

#### Who can see, who can act?

A Unix socket has file permissions. A daemon can also ask the kernel who connected and apply its own rules. Look at [`lilac-init/lisp/socket.lisp`](https://github.com/cl-LILAC/lilac-init/blob/a2d78a9887461ca42d15274c1058ac412aad4fa7/lisp/socket.lisp). PID 1 sets its control socket to mode `0666` for local inspection. A separate supervisor uses `0600`. In [`lilac-init/lisp/protocol.lisp`](https://github.com/cl-LILAC/lilac-init/blob/a2d78a9887461ca42d15274c1058ac412aad4fa7/lisp/protocol.lisp), listing services and faults is read-only. Changing service state requires root or the supervisor's effective user ID on this transport. The same person can own the session supervisor and have only inspection rights on PID 1.

The host daemon evaluates its own rules in order, with a default denial in [`lilac-os/lisp/policy.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/policy.lisp). Take the shipped hardware example in [`lilac-os/image/hardware/mkosi.extra/etc/lilac/policy.sexp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/image/hardware/mkosi.extra/etc/lilac/policy.sexp). A sample peer in group `seat` can read World status and the OS list, yet receives a denial for OS rollback. A second peer in `wheel` gets a requirement to authenticate for that operation. Neither result confers any rights on the init socket.

When reporting a failure, include the parsed operation, destination, user scope and stage that failed. “Cannot connect”, “unknown service” and “permission denied” now give another person three different places to start.

[Back to contents](#contents)

---

<a id="chapter-next-login"></a>

## 06 · Which fork made this desktop?

You asked someone to package a fix for an older desktop. You saved the [F1 key label](DESKTOP.md#chapter-world-reload) in the working copy of `gen-009`. They send back a single line from Save World, `gen-012`. Before trusting a login to that build, can you tell whether they picked up your edit?

Keep this investigation on paper. We'll use the [two logins for account 4100](#chapter-login-predict). A is locked on `gen-010`. You're at B on `gen-011`, which is also the default for future logins. Imagine you have working copies of all three releases. Each one lives in its own directory. Only the oldest contains the fix.

<a id="chapter-next-login-button"></a>

### Find the missing button

![In this sample inventory, the host found gen-010. Its working copy offers Save World and Source list. Look at the upper left to see which desktop is running here.](../examples/figures/other-fork.png)

*The other login. In this sample inventory, the host found gen-010. Its working copy offers Save World and Source list. Look at the upper left to see which desktop is running here.*

![Same window. Select gen-011 and Reload appears beside Source list. Look for LIVE DEFINITIONS below it.](../examples/figures/live-fork.png)

*The fork for this session. Same window. Select gen-011 and Reload appears beside Source list. Look for LIVE DEFINITIONS below it.*

![Read the first two lines of the review at right. They name gen-009 and its directory. Neither number at the top changed. Cancel leaves the example there.](../examples/figures/save-parent.png)

*The copy with the fix. Read the first two lines of the review at right. They name gen-009 and its directory. Neither number at the top changed. Cancel leaves the example there.*

Here's the report from [`lilac-ctl world status`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-commands.lisp#L4) in our example.

```text
Running gen-010  Next login gen-011  Known good gen-011  Trial -  Failures 0
```

At B, [Generix Epoch](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/epoch.lisp#L127) shows **RUNNING DESKTOP** `gen-011` and **Host reports gen-010** underneath. The [Listener in front of you](#chapter-login-report) reports `gen-011` too. The host found A first when it looked through this account's live sessions. A refresh needn't change either answer.

If you already have working copies on a managed desktop, you can follow along with your own IDs. Open [Epoch](#chapter-generations-status) and stay on **Local**. There's no need to create a fork, run Reload or build anything.

1. Under **Working copies** choose `gen-010`. Find **Save World…**. Look for **Reload** next to **Source list**. In our example it's missing. The Inspector says “This fork belongs to a different base.”
2. Choose `gen-011`. Expect **Reload** and **LIVE DEFINITIONS**. Reload changes the Lisp program you're using at B. Only the fork for B's build gets those controls.
3. Choose `gen-009`. Read its path and compare it with the file you edited. **Save World…** opens a review. Look for “Build a new private child of gen-009” and check the directory again. Choose **Cancel**.

This last check gives you something useful to ask for before anyone starts a build. Have them read back the proposed parent and confirm the relative path of the changed file in that tree. If two copies are open, the filename alone can look right in both.

<a id="chapter-next-login-parent"></a>

### Inspect the result

Select `gen-012` under **Installed desktops** and look for **Parent** in the Inspector. Here's the same investigation using [`lilac-ctl world list`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-commands.lisp#L5). Which column would make you stop?

```text
ID       SCOPE   STATE       ORIGIN    PARENT   OS AT SAVE  DESCRIPTION
gen-009  system  available   verified  -        -           Old release
gen-010  system  available   verified  -        -           First login
gen-011  system  known-good  verified  -        -           Current default
gen-012  user    available   local     gen-010  os-004      Saved from gen-010
```

**Parent is gen-010.** The builder used A's base. Given our one edited file, this child missed the fix. Keep the working copy of `gen-009` and leave the login choice alone. Switching to the child to test the key would put the wrong build on trial.

For a longer report, [`lilac-ctl world epoch`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-commands.lisp#L11) takes a desktop ID immediately after `epoch`. With `gen-012` the first line reads `Desktop gen-012  Origin local  Parent gen-010`. Giving the ID matters. Without it, this inquiry could describe the parent itself.

Now cover **PARENT** and **DESCRIPTION**. Could you reconstruct the two logins from **STATE**? Even the desktop identified as running in the status report says `available`.

### Under the hood

<a id="chapter-next-login-predict"></a>

#### Three ways to get the same answer

Rewind the case to the moment before anyone built `gen-012`. Consider three independent requests. Start each with the same installed IDs. Predict the parent and child for each.

1. Someone in B's terminal uses [`lilac-ctl world save`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-commands.lisp#L9) with no options.
2. In B, someone invokes the direct desktop command [`save-world`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/world-session.lisp#L148).
3. In B's Epoch, someone chooses the working copy of `gen-009` and approves its review.

Here's the calculation in the Handbook's `tests/next-login.lisp`. It uses the [argument parser](#chapter-lilac-ctl-parse) inside the LILAC OS package. It stops before dispatch.

```lisp
(defun predict-save (status args)
  (let ((options (parse-ctl-args args)))
    (assert (eq :world (getf options :command)))
    (assert (eq :save (getf options :subcommand)))
    (list (%world-base status (getf options :base))
          (or (getf options :id) (%next-world-id status)))))
```

For the first request, substitute the two arguments below. The first is the relevant part of the report before the build. The second contains only the words after the program name.

```lisp
(predict-save '(:running "gen-010" :active "gen-011"
                :ids ("gen-009" "gen-010" "gen-011"))
              '("world" "save"))
```

The second request passes `"--base" "gen-011"`. The third passes `"--base" "gen-009"`. The test prints the parent on the left and the plain save reply on the right. What input to `%next-world-id` changed between requests?

```text
gen-010  gen-012
gen-011  gen-012
gen-009  gen-012
```

The inventory stayed the same. In [`lilac-os/lisp/world-client.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-client.lisp), `%world-base` prefers an explicit base. Failing that, the host's running ID wins even over the generation in the terminal's environment. Meanwhile `%next-world-id` looks for the highest generation number in the inventory and adds one. The plain save reply prints only that second column. You can't use it to distinguish these requests. These are alternatives. After the first successful installation a fresh inventory includes `gen-012`.

With SBCL and a trusted sibling checkout of LILAC OS, run this from the Handbook root. Set `LILAC_OS_DIR` if the checkout lives elsewhere.

```sh
sbcl --noinform --no-sysinit --no-userinit --script tests/next-login.lisp
```

The test uses invented records and the real report printer. It also tries giving the first request a child name, `custom`. Predict which column changes. Adding a bare name instead of the `--id` option fails in the parser. No request goes to a host.

<a id="chapter-next-login-labels"></a>

#### Why the labels disagree

Follow `%session-user-world` in [`lilac-os/lisp/hostd-session.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/hostd-session.lisp). A locked desktop can qualify. Hash table traversal decides which match comes first. The order in which you logged in gives no guarantee.

Compare `row-state` in [`generix/apps/epoch/model.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/model.lisp) with `%ctl-print-world` in [`lilac-os/lisp/world-commands.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-commands.lisp). Epoch's installed rows show **Host report** for 010 and **This session** for 011. The CLI leaves out the running flag and prints known good ahead of active. The test moves the running flag from 010 to 011 in a copy of the rows. The entire printed list stays identical.

In [`generix/apps/epoch/views.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/views.lisp) the top tile and the working copy Inspector now agree about which desktop is in front of you. Follow [running](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/model.lisp#L66) and [`fork-info`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/views.lisp#L398). Both consult the packaged image. The second uses that ID to decide whether to offer **Reload**.

For a regression check, use only a disposable [LIVE review](DESKTOP.md#chapter-world-review) of your own in B. Choose **Back to working copy**. You should land on B's fork, 011. The proposal stays open and can still block a save. Reopen **Review LIVE definition…** on 011 and choose **Keep transient** to clear your test proposal without recording it. The evaluation itself remains live. Leave an existing review to its author.

Older builds could show 010 as **Current session** and return you to that fork after recording source in 011. The next save could build a perfectly good child of the wrong desktop. In [`generix/tests/test-epoch.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/tests/test-epoch.lisp), `two-login-test` follows the buttons built by [`live-review`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/views.lisp#L367), then checks the proposed parent in the Save World review without ever starting a build.

### System design

<a id="chapter-next-login-proof"></a>

#### Could a wrong choice pass every check?

Yes. In [`generix/lisp/world-session.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/world-session.lisp), the direct command checks this image's fork and sends its base. In [`generix/apps/epoch/operations.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/operations.lisp), [`save-fork`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/operations.lisp#L229) checks the chosen working directory and sends that fork's ID. A separate terminal can ask for a build without going through either editor check.

Suppose the terminal picked 010. The client requests a frozen copy for 010. If its ID and parent digest match, the builder can truthfully record 010. In [`lilac-os/lisp/world-provenance.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-provenance.lisp), `world-manifest-metadata` compares the build's ancestry with the delivery record. The offline test changes the parent alone in one record, then the digest alone. Both disagreements fail. Two records agreeing on 010 pass that comparison.

In [`lilac-os/lisp/world-storage.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-storage.lisp), the host also checks a local child's parent digest against the installed parent. The offline exercise stops short of that filesystem check. Even an exact match identifies the starting build. It says nothing about a particular edit in a writable directory.

For a second way to get a correct ID and the wrong contents, [build three trees from the same plan](#chapter-builder-capture). One reader has no Handbook. The other two disagree about the edition.

If the recorded parent **does** match your intention, check which edits reached disk before the freeze. Compare the editor's path with the reviewed path. At B, [`working-root`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/world.lisp#L93) follows B's own fork, so it won't locate your 009 edit. Look for a later [journal definition](DESKTOP.md#chapter-world-precedence) too. For the person doing the next build, ask for the parent, child and a check of the changed behavior in that child. Each answers a different question.

[Back to contents](#contents)

---

<a id="chapter-pid1"></a>

## 07 · Why the greeter is waiting

Imagine receiving these four service states from a machine that hasn't reached its login screen. Which service would you investigate first?

```text
greeter       waiting
lilac-hostd   running
seatd         starting
lilac-logd    failed
```

The log daemon has the most alarming status. The better lead for the missing greeter is **seatd**. We can explain why using the desktop virtual machine's shipped service declarations. Other images can have different sets of services.

<a id="chapter-pid1-graph"></a>

### Draw the path to login

Open [`lilac-os/image/desktop/mkosi.extra/etc/lilac/services.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/image/desktop/mkosi.extra/etc/lilac/services.lisp). A **manifest** is a set of declarations describing how to start programs, what they need and what to do when they exit. Find the entry named `:greeter`. Put a finger on `:dependencies` and trace each name backward.

```text
udevd → udev-trigger → seatd       → greeter
                     → lilac-hostd → greeter
```

There is one greeter. Both paths must reach it. After it appears, [follow a login request to the desktop](#chapter-login-greeter). Device management starts first. The trigger service brings existing devices into the picture. The seat daemon manages access to display and input devices. The host daemon provides the session operations the greeter needs.

A **waiting** service is held back before launch. A **starting** one may already have a process but still owes a signal of readiness. In the sample, seatd must satisfy the test `(:path "/run/seatd.sock")`. It has ten seconds. Look for evidence of the socket appearing or a readiness timeout in subsequent records.

What about **lilac-logd**? Both the greeter and host daemon list it in `:wants`. That brings a registered logging service into the startup order without requiring it to become healthy. If seatd reaches running while logging stays down, the greeter can start. If seatd fails, the greeter can acquire a failure of its own without ever executing. In the latter case an exit code for the greeter would be the wrong evidence to look for.

### Under the hood

<a id="chapter-pid1-loop"></a>

#### Who launches the launcher?

The Linux process with ID 1 has special duties. It has to get the machine far enough to run ordinary services and collect the exit status of orphaned processes it inherits. On this image those duties belong to **cl-init**, a Lisp program. In [`lilac-init/lisp/main.lisp`](https://github.com/cl-LILAC/lilac-init/blob/a2d78a9887461ca42d15274c1058ac412aad4fa7/lisp/main.lisp), `%boot-pid1` sets up early mounts, reads startup options and prepares the supervisor. The supervisor also has a smaller role available to a [user session](#chapter-lilac-ctl-scope).

In [`lilac-init/lisp/service.lisp`](https://github.com/cl-LILAC/lilac-init/blob/a2d78a9887461ca42d15274c1058ac412aad4fa7/lisp/service.lisp), `resolve-start-order` first collects all the named targets, their hard dependencies and registered wants. Then it orders that set, detecting cycles. A third kind of relationship, `:after`, affects order only when both services are already in the set. If you replace a hard dependency with an ordering hint in your drawing, you lose both the guarantee of including the other program and the readiness check.

Startup remains an ongoing decision. Read `supervisor-step` in [`lilac-init/lisp/supervisor.lisp`](https://github.com/cl-LILAC/lilac-init/blob/a2d78a9887461ca42d15274c1058ac412aad4fa7/lisp/supervisor.lisp). One pass handles pending signals, control requests and device events, reaps orphans when configured and checks the services. That last step can let a waiting service run, recognize a timeout or notice a scheduled retry is due. The machine can still answer an inspection request while a program takes seconds to become ready.

<a id="chapter-pid1-readiness"></a>

#### What counts as ready?

In our manifest, udevd has a path test too. The trigger and host daemon use `:notify-fd`, which requires a notification from the program. The greeter uses `:immediate`. Once launched successfully it can be counted as running before anyone has seen a login prompt. Another available mode, `:control-ack`, waits for an explicit acknowledgement through the control protocol.

Each test can miss something. A path can outlive its creator. A child can send a notification before its last initialization step. When a service shows running but the feature doesn't work, inspect the gap between that service's readiness promise and the operation you actually need.

<a id="chapter-pid1-budget"></a>

#### Count the attempts

Return to the [sample synchronizer](#chapter-services-find). Its logs summarized a restart budget. Here's a separate teaching declaration for the real supervisor's failure logic. This is test data, with no executable behind it.

```lisp
(:name :syncthing :command ("/example/never-run") :autostart nil
 :max-restarts 3 :backoff-seconds 0.5 :restart-policy :on-failure)
```

Suppose the first launch and each subsequent attempt end with exit code 2. No generation trial is active. Fill in the state after each exit.

```text
exit 1     backoff    retry 1 scheduled in 0.5 seconds
exit 2     backoff    retry 2 scheduled in 1.0 seconds
exit 3     backoff    retry 3 scheduled in 2.0 seconds
exit 4     failed     pending fault 1
```

The initial attempt costs no retry. In `%record-service-failure` the delay is the base multiplied by two raised to the number of retries already scheduled, with the exponent capped at four. These delays measure time from each failure. The time spent running each attempt goes on top. A hard dependency failure bypasses that ordinary retry branch.

The [offline script](#chapter-lilac-ctl-offline) supplies four failure reports directly. It checks the actual delay records and answers the fault with `:mark-failed`. The pending list empties while the service remains failed, exactly as in Service Manager. It never waits for a timer or launches a child, so this exercise tests the decisions only.

### System design

A supervisor separates the installed declaration from the current process and from the policy decision after a failure. For example, `reload-service-manifests` in [`lilac-init/lisp/manifest.lisp`](https://github.com/cl-LILAC/lilac-init/blob/a2d78a9887461ca42d15274c1058ac412aad4fa7/lisp/manifest.lisp) adds new definitions and updates stopped services with no live PID. It skips active ones. Editing a file and reloading declarations can leave a running instance entirely unchanged.

A further decision comes before ordinary backoff. A service with a trial generation can exhaust its trial budget and fall back to a known version. That's a different counter from the three retries above. The desktop and boot environment have their own tests for success. We'll use [three recovery decisions](#chapter-recovery) to work out which one could actually help.

[Back to contents](#contents)

---

<a id="chapter-recovery"></a>

## 08 · Which change would you undo?

The safest time to understand recovery is while the machine still works. We'll take the same report three ways and decide what we'd want to recover. All the IDs below are examples. Leave the real selections alone.

<a id="chapter-recovery-triage"></a>

### Draw a line around the problem

- **One service keeps exiting.** In our [sample case](#chapter-services) the synchronizer reported a database lock on the old desktop. The new desktop hadn't run yet. Changing the next login wouldn't establish who holds the lock. Preserve the first warning and investigate the service and its data.
- **One account can no longer reach a working desktop.** If the greeter works and the failure follows a change in that account's desktop selection, find its trial record. Another account's success is useful evidence because personal choices can differ. A previous desktop is a plausible recovery candidate. A shared startup preference in the same home could still break both versions.
- **The machine can't get as far as the greeter.** First distinguish a failed early boot from a [waiting login service](#chapter-pid1). If the root filesystem can't be selected, a personal desktop rollback can't help. If the host supervisor can report a waiting greeter, the machine has already progressed further.

These choices have different owners. A service may have its own managed generation slot. The host daemon governs the desktop launched for an account. Early boot code chooses an OS root for the machine. Keep a copy of the exact status reports with the affected account, running IDs, first failure and last known success. A change to the machine-wide boot choice deserves evidence at that scope.

<a id="chapter-recovery-trial"></a>

### Read a desktop trial as a timeline

Take the initial [desktop report](#chapter-generations-status) and suppose the candidate is about to start.

```text
Next login gen-011    Known good gen-010    Trial gen-011    Failures 0
```

In a sample trial with a 15-second grace interval, imagine the first committed frame arrives four seconds after the timer starts. At second 16 the compositor crashes. Had it already passed the test?

**No.** There are two intervals. The first limits how long startup has to report readiness. The first accepted report begins another full interval for stability. Here that deadline is second 19. An additional report at second 12 wouldn't push it back. The host daemon must observe the ready compositor survive the deadline to promote it automatically.

After this failure expect a count of one. Suppose the next attempt never draws a frame and the readiness deadline expires. With the default limit of two and a valid fallback, the next selection becomes `gen-010`. The ledger marks `gen-011` unhealthy, clears the trial and resets its failure counter. **A zero after recovery can hide a pair of failures.** Read the selected ID and unhealthy list too.

<a id="chapter-recovery-fallback"></a>

### Find the fallback before you need it

On a managed system open [Generix Epoch](DESKTOP.md#chapter-epoch). Read **RUNNING DESKTOP** and **NEXT LOGIN**. A pending **Desktop trial** banner names the fallback. Click the banner to select the candidate in **Local**. In the example you'd look for **Return to gen-010…**. Read the ID without pressing that button. If you see **Confirm running trial…**, the selected trial has reported readiness. Confirming would make it the recovery choice.

After promotion the banner disappears. Select the old known good in **Local**. For an eligible prior choice you may see **Return at next login…**. For another candidate you may see **Try at next login…**. Those actions affect your account. To tell whether something already changed, reread the top tiles and inspect **Activity** for a completed operation. The highlighted row alone tells you what you're inspecting.

**OS trial** has a different clock. If you see that banner, record **RUNNING OS**, **NEXT BOOT** and the fallback. A trial scheduled from this version of Epoch allows one unconfirmed boot into the candidate when the boot record can be saved. Rebooting to investigate an unrelated problem can consume that opportunity. Leave the machine-wide decisions to the person responsible for the system.

### Under the hood

<a id="chapter-recovery-outcome"></a>

#### Why a clean exit can still matter

Follow [`report-trial-ready`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/world-session.lisp#L73) into the host's session logic in [`lilac-os/lisp/hostd-session.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/hostd-session.lisp). An exit with code zero before readiness can count as a failed launch. The user got no usable desktop. An orderly exit with code zero after readiness can count as logout, leaving a short trial undecided. A caller can't keep an unready program alive indefinitely by replaying readiness messages from an old session.

In [`lilac-os/lisp/world-storage.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-storage.lisp), `%world-current-trial` checks the selected ID, trial ID and trial token. Why a token when the name already agrees? Imagine cancelling a trial, then trying the same generation again. A late exit from the first attempt has the right name but belongs to a different decision.

On success `%world-promote` moves the previous known good into `:previous-good` and makes the candidate known good. This changes how a rollback target is chosen. With a trial pending, the implicit target is the known good. After promotion it's normally the previous good, with the active generation's parent as a further fallback. An explicit target takes precedence. The target must pass launch checks, and an unhealthy entry needs a new trial before it can earn trust again.

<a id="chapter-recovery-stale"></a>

#### Why a review can expire

In [`generix/apps/epoch/operations.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/operations.lisp), [`choose-desktop`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/operations.lisp#L185) shows the intended running and next-login choices before submitting the change. A return from the desktop Inspector names the target ID explicitly. Suppose you leave a review open while the host promotes the running candidate. The fallback you read is now out of date.

While a desktop trial is pending, Epoch normally refreshes the local inventory about every five seconds. It holds off during a review. When you approve the review, the worker asks for fresh status. [`check-selection`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/operations.lisp#L179) compares active, trial, running, known good and OS snapshot with what you reviewed. A difference can stop the request with **The current selection changed**. Refresh and inspect the new fallback before deciding again. The comparison catches this race before submission. It doesn't lock the host ledger or replace the trial token checks. The Handbook's `tests/system-book.lisp` feeds two invented records through this comparison.

<a id="chapter-recovery-epoch"></a>

#### Does this OS point belong to this desktop?

An **epoch** report relates a desktop to the OS recorded when it was saved. Consider these fields from a hypothetical `lilac-ctl world epoch gen-011` inquiry and a local OS descriptor.

```lisp
(:os-snapshot "os-004" :os-restore-id "local")
(:id "os-004" :restore-id "local" :restore-subvol "@restore-points/os-004")
```

Read `%world-restore-point` in [`lilac-os/lisp/world-client.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-client.lisp). The sample matches. Now change the desktop's tag to `"elsewhere"`. The answer becomes `:different`, even though the names agree. Two machines could each have numbered a point 004. Remove the local descriptor instead and the point is `:missing`. Without a recorded tag the reference is `:untracked`. Without a recorded OS ID there's no reference at all.

Compare the app with the CLI. Select the desktop on **Epoch map** and read the link between the two halves. **Different restore identity** and **Restore point missing** explain two of the failures above. In [`generix/apps/epoch/views.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/views.lisp), when the link fails the OS tiles in the diagram can show the *running* OS. A visible restore point below the link can belong to that OS instead of the selected desktop's recorded base.

For **Recorded OS base**, click the link and choose **Inspect recorded point**. Check **Mode** and **Boot**. The point itself says **Never directly**. The CLI checks a recorded subvolume path. Epoch's [`restore-link`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/model.lisp#L103) also recognizes an explicitly missing subvolume, but it can report a match while the mode is **Unverified** or **Writable**. Look for **Read-only** before treating the point as sealed.

The host checks the property of the subvolume itself in [`lilac-os/lisp/epoch-inventory.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/epoch-inventory.lisp). When system approval is available, **Create recovery clone…** on a read-only point proposes a separate writable copy. Creating a clone and choosing a boot target are separate decisions. See [Transfer](#chapter-transfer) for the approval boundary.

A match identifies a recorded source. It doesn't switch roots, prove the current writable filesystem has identical contents or recreate changes to home. The installation layout explains why. In [`lilac-os/lisp/install.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/install.lisp), the initial Btrfs generation uses writable `@root` and a read-only baseline at `@snapshots/os-001`. Later generations created through [`lilac-os/lisp/hostd-providers.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/hostd-providers.lisp) can have a read-only `@restore-points/<id>` and a separate writable boot target at `@snapshots/<id>`. Live ext4 media lack those Btrfs points.

**Which password would work after a rollback?** The installer creates users before taking the baseline. A local recovery clone can bring back older accounts, password hashes and group memberships from the root. The separate home in [`lilac-os/lisp/install-spec.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/install-spec.lisp) can still hold today's files and SSH authorized keys. Verify a trusted login and recovery path before choosing that root. [Preparing a replica](#chapter-transfer) has a separate step for local account files in [`lilac-os/lisp/replica-storage.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/replica-storage.lisp).

### System design

<a id="chapter-recovery-boot"></a>

#### One more counter

The early userspace program in [`lilac-init/lisp/initrd.lisp`](https://github.com/cl-LILAC/lilac-init/blob/a2d78a9887461ca42d15274c1058ac412aad4fa7/lisp/initrd.lisp) must choose a root before any desktop can report readiness. The [offline exercise](#chapter-lilac-ctl-offline) calls `resolve-os-generation-boot` three times on invented descriptors, carrying the returned state forward. Both candidate paths are available and nothing confirms the trial between calls.

```text
Active os-005    Known good os-004    Trial os-005    Maximum trial boots 2

choice 1     os-005
choice 2     os-005
choice 3     os-004     os-005 marked unhealthy, trial cleared
```

The test models the provider's two-boot default. It never mounts a filesystem. Change the maximum to one on paper. The second choice now falls back to `os-004`. That's the path taken when an administrator approves **Try on next boot…** through Epoch. In [`lilac-os/lisp/epoch-approval.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/epoch-approval.lisp) the `:os-activate` operation supplies `:max-trial-boots 1`. After booting a trial, **Keep this OS…** requests confirmation of that running root.

Look for `Failed persisting OS generation state` in [`lilac-init/lisp/initrd.lisp`](https://github.com/cl-LILAC/lilac-init/blob/a2d78a9887461ca42d15274c1058ac412aad4fa7/lisp/initrd.lisp). Early boot can log that warning and still mount the selected root. If the counter didn't reach disk, the next boot can repeat the candidate. Check both the running and selected OS before relying on an automatic fallback.

The [service retry count](#chapter-pid1-budget) in [`lilac-init/lisp/supervisor.lisp`](https://github.com/cl-LILAC/lilac-init/blob/a2d78a9887461ca42d15274c1058ac412aad4fa7/lisp/supervisor.lisp) and the desktop's readiness timer play no part in it.

There is still a connection between the two selections. A different root can change native libraries such as glibc or wlroots. At login, `%world-login-selection` rechecks desktop integrity and binary compatibility. If the selected desktop fails, it can look for a usable known good, previous good and, for a personal choice, the system known good. If none passes it reports a failure. The incompatible generation can remain available for inspection.

That's why a useful recovery report ends with two observations. Which OS actually supplied the libraries? Which desktop actually started with them? Compare those with the original report before attributing a remaining problem to the recovered code.

[Back to contents](#contents)

---

<a id="chapter-builder"></a>

## 09 · Which Handbook did we ship?

A colleague can read your new chapter in a checkout. On the machine you delivered, **Handbook** opens an older edition. Both desktops report the expected Generix revision. Before rebuilding anything, ask which file each reader opened.

<a id="chapter-builder-edition"></a>

### Find the book

In the desktop you're investigating, ask the [Listener](DESKTOP.md#chapter-inside-generix-query) for one path. Keep it local.

```lisp
(generix.handbook:handbook-path)
```

In a checkout, the reader can find `../generix-handbook/examples/handbook.json` beside Generix. With a packaged desktop, look under that generation for `handbook/edition/handbook.json`. An explicit `GENERIX_HANDBOOK_DIR` redirects either reader. The path tells you what the reader would open now. Choose **Reload**, check for an error, then search for a distinctive phrase from your chapter. For `NIL`, see [If only the quick guides appear](DESKTOP.md#chapter-first-steps-edition).

Now imagine you have the builder's report. Here are the request and two lines from a plan for our example machine.

```text
lilac-build desktop --plan --id gen-012
  Slot / ID:      desktop / gen-012
    1. Assemble self-contained generation tree (2 shims)
```

A **shim** here is a native library the Lisp desktop calls. This plan found two. Which book would arrive if the builder assembled the tree now? What if you changed the book while leaving the plan alone?

<a id="chapter-builder-capture"></a>

### Try three captures

Use an offline exercise from the Handbook checkout. It needs SBCL, GNU `cp` and `sha256sum`, and a trusted sibling `lilac-os` checkout. Set `LILAC_OS_DIR` for another source location. Run only the script for this exercise.

```sh
sbcl --no-sysinit --no-userinit --script tests/builder.lisp
```

The script makes a disposable source tree under `build/`. It captures the desktop once with no book, once with the letter A in the edition file, and once after replacing A with B. **The third capture uses the plan made for A.** A spare file is sitting alongside the edition directory. Predict whether it comes along too.

```text
gen-012  same plan  absent -> A -> B  spare.txt included
```

The plan stayed identical in all three cases. The captures held three different answers. A and B stand for file contents. They aren't readable editions. The test copies a placeholder in place of the desktop executable and checks the captured files. It never runs them, packs an archive, installs a generation or contacts a registry.

### Under the hood

<a id="chapter-builder-stage"></a>

#### When does a filename become a build input?

Start with [`lilac-build desktop`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/build-cli.lisp#L239) in [`lilac-os/lisp/build-cli.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/build-cli.lisp). Follow `parse-build-cli-args` to the desktop branch. With `--plan` it prints the plan and exits. The normal planner can inspect local directories, Git state and installed generation IDs. Specifying an ID supplies a name for the calculation. It reserves nothing.

In [`lilac-os/lisp/build.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/build.lisp), compare `plan-desktop-build` with `%build-assemble-desktop-tree`. The planner checks for files including `generix.asd` and the core build script. It lists the native libraries it finds. The assembler later asks whether a directory named `handbook` exists **in the chosen Generix tree**. If present, it copies the whole directory. That's how `spare.txt` got in.

Where did that directory come from? The `stage-handbook` target in the [Generix Makefile](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/Makefile) takes the JSON and PNG figures from the Handbook checkout's `examples/` tree. Editing a chapter or building a preview under `build/` leaves those inputs alone. The target writes into `handbook/edition/` and can leave older files in place.

Generix ignores `handbook/edition/` in Git. Two trees at the same revision with clean Git status can ship different editions. For a release, start with a clean staging tree, check the intended edition and figures, and review **everything** under `handbook/` before assembly. A spare screenshot can travel even when no page mentions it.

From the Handbook checkout, `make check-staged` compares the tree against `examples/handbook.json` and the images that edition names. Set `GENERIX_DIR` to your Generix checkout. The check reports the spare file and leaves it alone. Resolve any differences before you assemble the desktop.

The [LILAC OS Makefile](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/Makefile) calls the builder for `gen-001` in `build-generix-core`. Its `stage-generation` step copies the assembled tree into the image. When you open Handbook, the lookup rule in [`generix/apps/handbook/edition.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/handbook/edition.lisp) explains why the packaged reader can miss the edition sitting beside your original checkout.

<a id="chapter-builder-inputs"></a>

#### Can the compiler catch the mix-up?

In `tests/builder.lisp`, find the comparison of `(first a)` with `(first b)`. Each capture returns a two-element list from `%build-inputs`. For A and B the sorted traversal finds identical names and file modes. Even the two markers' lengths agree. The SHA-256 results differ.

The normal source build writes `bundle-manifest.sexp`, fingerprints the staged inputs, compiles the desktop and checks for a worker greeting. Then it moves the new executable aside and fingerprints the inputs again. Suppose B was present before the first fingerprint and stayed there. **Both checks can agree on B.** The comparison can catch a rewrite during compilation. It has no record that your colleague wanted A.

### System design

<a id="chapter-builder-install"></a>

#### Could installing this change tomorrow's desktop?

Keep the remaining switches on paper. `--output` requests an archive and can replace an existing file at that path. `--install` asks the builder to install into the chosen generations root. Suppose we request an ordinary system install of `gen-012` with no activation options. The exercise models this decision in memory and prints two predictions.

```text
empty  active gen-012  known good gen-012  trial -
existing  active gen-011  known good gen-011  trial -
```

Find `%world-published-state` in [`lilac-os/lisp/world-storage.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-storage.lisp). With no prior slot record, the first install establishes both the active and known-good choices. With a record already naming 011, the same request leaves that choice alone. Adding `--activate` to this second install would normally put 012 on trial and retain 011 as the fallback. **Known good** on that first line came from initialization. Nobody observed a successful login.

Now follow `%world-install-locked` one step up. For a personal install with an owner UID, the host keeps the existing selection. Even a first [Pull for me](#chapter-herbarium-install) needs a separate trial to select the desktop. To predict a particular account's launch, check its [next login](#chapter-generations-status) as well as the system default.

<a id="chapter-builder-publish"></a>

#### Which operation should you repeat?

[`lilac-build publish`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/build-cli.lisp#L237) takes an existing archive. It has no `--plan` mode. Publishing can change a registry's channel default. It won't pick up a newer file in your checkout. Follow `publish-generation-to-registry` in [`lilac-os/lisp/registry.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/registry.lisp) to see where the archive digest enters the request. For Herbarium, follow [the signing decision](#chapter-herbarium-publish) to the server.

The desktop builder can also take `--push`. In `build-and-push-desktop-generation` any requested local install happens **before** publication. If publication fails, check the installed ID and selection before retrying. If the wrong book was already in the archive, go back to staging. A successful retry of publication alone could deliver exactly the same wrong book.

[Back to contents](#contents)

---

<a id="chapter-herbarium"></a>

## 10 · What did Herbarium actually verify?

Two people compare **Herbarium** in [Generix Epoch](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/epoch.lisp#L127). Both see **Signed index** for the same channel. One sees `gen-011` marked **Default**. The other sees `gen-012`. Could they both be reading genuine records?

Yes. Imagine one copy of the catalog was saved yesterday. A valid signature on yesterday's catalog survives today's release. We'll trace how far that older copy could take you, and which choices still belong to you.

<a id="chapter-herbarium-card"></a>

### Read the card on paper

Opening **Herbarium** can contact a registry. Stay offline for this exercise. Here is an invented reading from the release list and the Inspector, with the archive digest abbreviated to A.

```text
Signed index  ·  Online
gen-011        Practice desktop        Default

SIGNED RELEASE   gen-011
Registry   sample
Channel    desktop/x86_64
Default    Yes
Compatible
A
```

**Herbarium** stores downloadable generations. A **registry** names a source and its trust settings on your machine. A **channel** groups releases within it. Here the channel serves the desktop slot for one CPU architecture. Read the indicators separately.

- **Online** means the health request succeeded. A local directory can show **Local** instead. A health check and an index fetch can disagree.
- **Signed index** concerns the catalog listing the releases. The bundle itself could still be missing.
- **Default** means this entry is the channel's current choice in that catalog. Its ID needn't be the largest. The list gives **Installed ID** priority over this label, so read **Default** in the Inspector too.
- **Compatible** concerns the binary interface requirements reported for this build. The CLI can compare them with the host. The standalone browser without that tool treats absent requirements as compatible and otherwise reports an unknown host interface.

<a id="chapter-herbarium-install"></a>

#### Would this change the next login?

Older instructions mention **Pull & Trial** in Service Manager. Epoch separates installation from trying a desktop. For a compatible release with a fresh ID and a personal desktop provider, **Pull for me…** opens **Pull for my account** in the Inspector. Compare the registry, channel, ID and full digest with your release record. **Cancel** leaves the review. **Verify and install** starts the actual pull. It can download executable code and consume storage. It leaves the next login unchanged.

If that ID already exists, look for **View installed ID**. Epoch warns about a different or unknown digest. Don't infer that a local copy has the desired bytes from its name. **Copy pull command** can appear even when local installation is unavailable. Executing that text on another machine would ask *that* machine to install the exact digest under its own trust settings.

After a successful install, the release can appear in **Local**. Compare **RUNNING DESKTOP** with **NEXT LOGIN**. Both can still say `gen-010`. Scheduling a trial of `gen-011` requires a separate decision in [Generix Epoch](DESKTOP.md#chapter-epoch). If you want to send a signed reference to another machine or make a private copy, compare the paths in [Transfer](#chapter-transfer).

<a id="chapter-herbarium-latest"></a>

#### Compare the catalogs

Here is the data behind our puzzle. Letters stand for full SHA-256 digests, fingerprints of the compressed archive bytes. You can read the full digest in the selected release's Inspector.

```text
           updated-at    latest     entries
earlier       11         gen-011    gen-011 A
later         21         gen-012    gen-011 A, gen-012 B
```

Asking for the default entry gives different answers. Asking for `gen-011` by ID returns A in either copy. Now suppose the second catalog omits 011. The correct outcome for that explicit request is a missing generation. Silently substituting 012 would change your choice.

The [offline script](#chapter-lilac-ctl-offline) passes both invented catalogs to `validate-registry-index` and selects entries with `registry-index-find-entry`. Both catalog versions pass. A duplicate ID within one channel fails. This tests the data rules without keys or signatures. In [`lilac-os/lisp/registry.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/registry.lisp), the update time must be a nonnegative integer. The pull planner has no check that it exceeds the last one you saw.

### Under the hood

<a id="chapter-herbarium-publish"></a>

#### Where the signature comes from

Which end would you look at first? [`herbariumd serve`](https://github.com/cl-LILAC/herbarium/blob/cfe252660a02ac046a4a5e58867d3ba434ddc528/lisp/cli.lisp#L39) starts the registry. [`herbariumd mcp`](https://github.com/cl-LILAC/herbarium/blob/cfe252660a02ac046a4a5e58867d3ba434ddc528/lisp/cli.lisp#L125) starts a separate tool interface, with a choice of server configuration or URL. Find both in [`herbarium/lisp/cli.lisp`](https://github.com/cl-LILAC/herbarium/blob/cfe252660a02ac046a4a5e58867d3ba434ddc528/lisp/cli.lisp) by following `parse-cli-args`. A desktop publishing a generation uses a different program, [`lilac-ctl world publish`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-commands.lisp#L16). Follow the archive from there to find out what the registry actually signs.

On the server, uploading an archive and naming it in a channel are separate operations. In [`herbarium/lisp/http.lisp`](https://github.com/cl-LILAC/herbarium/blob/cfe252660a02ac046a4a5e58867d3ba434ddc528/lisp/http.lisp) and [`herbarium/lisp/auth.lisp`](https://github.com/cl-LILAC/herbarium/blob/cfe252660a02ac046a4a5e58867d3ba434ddc528/lisp/auth.lisp), a server can permit public reads. Publishing needs publishing authority for the target channel. Promoting an entry to another channel checks promotion authority on the destination. Neither operation changes a user's login.

In [`herbarium/lisp/store.lisp`](https://github.com/cl-LILAC/herbarium/blob/cfe252660a02ac046a4a5e58867d3ba434ddc528/lisp/store.lisp), the filesystem store checks the uploaded digest and stores the bytes under `blobs/<sha256>.tar.zst`. Publishing requires the blob to exist. It supplies the size, updates the channel and, when configured with a signing key, signs the rendered `index.sexp`. The detached signature lives in `index.sexp.sig`. The signed index binds the name to the digest. It's the index that gets signed.

There's a narrower guarantee in `index-upsert-entry` in [`herbarium/lisp/sexp.lisp`](https://github.com/cl-LILAC/herbarium/blob/cfe252660a02ac046a4a5e58867d3ba434ddc528/lisp/sexp.lisp). If an existing or incoming entry has saved World ancestry, the server rejects reassigning that channel ID to different bytes or ancestry. Older entries can lack ancestry. Keep the digest when comparing reports.

<a id="chapter-herbarium-trust"></a>

#### Whose key?

The public hardware image includes a configuration example at [`lilac-os/image/hardware/mkosi.extra/etc/lilac/registries.sexp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/image/hardware/mkosi.extra/etc/lilac/registries.sexp). It describes that image's registry. It gives no evidence about the keys or reachability of a particular installation. Our `sample` registry exists only in the exercise.

Imagine a user registry called `sample` that points to your testing server. A system registry has the same name and points to production. Which public key is going to verify the next download?

In [`generix/apps/epoch/herbarium.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/herbarium.lisp), a nonempty `LILAC_REGISTRIES_CONFIG` names the configuration file. A missing explicit file stops the lookup. Otherwise Epoch takes the first file it finds in the following order.

1. `$XDG_CONFIG_HOME/lilac/registries.sexp` if that directory is configured.
2. `~/.config/lilac/registries.sexp`.
3. `/etc/lilac/registries.sexp`.

Epoch keeps the resolved path with each eligible registry and passes it to its command-line tools as `--registries-config`. It uses one file. A second definition with the same name inside that file is an error. Without the CLI, [`herb-standalone`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/herbarium.lisp#L80) checks the index with the pinned public keys under the OpenSSH signing namespace `lilac-generation-registry`.

Now move `sample` from first to second in that file. If your cursor is still in **Channel**, typing `R` can edit the name. Leave the field or use the footer button. **Refresh** in the footer, or **R** outside a text field on Herbarium, reloads the configuration and looks up `sample` again by its exact name. It takes the new entry, including any changes to the URL and keys. If you removed it, disabled it or took away its keys, Epoch clears the releases and stops. Refresh again after repairing the file or use **Find registries** to choose anew. It won't fetch whichever registry happens to be first.

The **Refresh** beside the name uses the choices already in memory. The CLI can still reread the file at the saved path. After an edit, use the footer before relying on the list. Compare `refresh-view` in [`generix/apps/epoch/epoch.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/epoch.lisp) with `fetch-index` in the operations file. A path fixes which file to use. The contents can still change.

<a id="chapter-herbarium-pull"></a>

#### Follow a confirmed install

In [`generix/apps/epoch/views.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/views.lisp) the Inspector builds its controls from the selected release. In [`generix/apps/epoch/operations.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/operations.lisp), [`pull-release`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/operations.lisp#L321) checks the channel field against the fetched channel before review and again before starting the job. Editing the field doesn't change the signed list underneath. Refresh the channel and reselect the entry if those names disagree.

Trace [`herb-pull`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/herbarium.lisp#L133) with the sample row carrying digest A. The Handbook's `tests/system-book.lisp` runs this callback with invented replies in place of both command runners.

1. **Plan.** The request goes to `gen pull` with `--plan` and an explicit ID. The plan branch stops before downloading. Generix checks the signature result, compatibility, slot, registry, channel, ID and digest. A plan for 011 with digest B stops here.
2. **Install.** A separate `world pull` passes the selected ID and `--sha256` A. In [`lilac-os/lisp/world-client.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-client.lisp), `pull-desktop-world` plans again and checks that expected digest before downloading. The client checks archive size and digest and supplies a receipt with the signed index. Even if latest has moved to 012, this request still names 011.
3. **Verify files.** Only an installed reply with the expected ID and digest leads to `world verify gen-011`. That check compares the installed tree with its recorded tree digest. Epoch requires the same ID and `:intact`. A modified or untracked tree fails. There is no fourth request for a trial.

The test substitutes B in the installation reply and counts two calls instead of three. It then simulates two bad file checks after successful installation. If either stage fails, refresh **Local**, check the ID and use **Verify files** before considering another download. An error after installation can leave the ID occupied.

### System design

<a id="chapter-herbarium-authority"></a>

#### What crosses the privilege boundary?

In [`lilac-os/lisp/hostd.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/hostd.lisp), the host daemon applies local policy and uses the caller's identity for a personal installation. The hardware example in [`lilac-os/image/hardware/mkosi.extra/etc/lilac/policy.sexp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/image/hardware/mkosi.extra/etc/lilac/policy.sexp) permits personal World operations for the seat group while restricting OS rollback. A registry token grants no such permission.

The daemon checks a private copy. In [`lilac-os/lisp/world-provenance.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-provenance.lisp), `%verify-world-receipt` uses the system's enabled keys for that registry name when available. Otherwise it can verify against the key supplied with the receipt. These paths record different origins, `:verified` and `:user-verified`. It checks the signed channel, slot, ID, size and archive digest again. In [`lilac-os/lisp/world-storage.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/world-storage.lisp), installation refuses an existing target and records a separate digest for the extracted tree. A personal installation leaves the selection alone.

In **Local**, compare **Origin** with **Files**. A desktop can have a system-trusted signature and modified files. Conversely an intact tree can have a user-trusted origin. One check traces authority over the archive. The other compares current contents with a local record. Review the [recovery target](#chapter-recovery-outcome) and the [running and next-login fields](#chapter-generations-status) before judging what a later trial would replace.

<a id="chapter-herbarium-limits"></a>

#### What if the catalog is compromised?

Someone controlling only the download location can withhold content, supply an old signed pair or cause a verification failure. Altering a signed entry invalidates its signature. Substituting other archive bytes breaks the digest check. Replaying a genuine older catalog and its matching archive can still offer a genuine older build, including its old defects.

Someone able to produce trusted signatures, or authorized to publish through the signing service for that channel, can offer new executable code that passes these checks. A signature alone tells you nothing about code review or safety. If the release is unexpected, leave the selection unchanged and compare the channel, generation and full digest with an independently trusted release record. A trial can catch a startup failure. It cannot undo what code already did with your account's access.

[Back to contents](#contents)

---

<a id="chapter-transfer"></a>

## 11 · How much of this machine should travel?

A second machine needs your fix to a window command. Does it also need your password database? In **Transfer** in [Generix Epoch](DESKTOP.md#chapter-epoch), that question matters even with **Leave /home on each machine** selected. The password database lives on the root filesystem.

For a code change, start at **Send desktop**. For a recovery copy that must include packages and files from the operating system, consider **Replicate system**. If you are still trying to work out which files changed, **Source changes** can compare a local working copy without uploading it.

<a id="chapter-transfer-exercise"></a>

### Predict the controls

Work on paper. Here is an invented inventory. A and B stand for different full SHA-256 digests. Each is 64 lowercase hexadecimal characters. The registry is called `sample` and the paired machines are `alder` and `birch`.

```text
Desktop    Origin                        Digest   Account archive   Host can find it
gen-011    signed sample desktop/x86_64  A        yes               yes
local-012  child of gen-011 with fix     B        yes               no

OS         Sealed point                 Writable clone
os-004     Monday                       added a package Tuesday
```

Assume the account can publish to Herbarium and request private transfers. For each of these choices, predict what would leave the machine. Stop at review.

1. **Send desktop** with `gen-011`. Epoch offers **Copy pull command**. The clipboard would get a reference naming the registry, channel, ID and full digest A. Nothing gets uploaded. The recipient needs a matching registry configuration and their own trusted verification keys. Running the command would install a desktop for that account. It would also miss your fix.
2. **Send desktop** with `local-012`. **Review publication…** should show B. **Cancel** leaves the registry alone. **Publish archive** would send the retained archive, including saved code, sources, recorded definitions, native shims and assets. Check these for private material first. A secret pasted into a recorded definition can travel even when the entire home volume stays behind.
3. **Replicate system** with `local-012`. Expect **Review private export…** to be disabled. User publication can find archives under a custom `XDG_DATA_HOME`. Private export looks in the account’s standard `~/.local/share/lilac/bundles/` or the host’s sealed replica store. A valid installed tree alone cannot supply the original archive. Check where the digest-named archive was retained before blaming the peer.
4. **Replicate system** with `gen-011`. The review is available. **Capture current root** would include Tuesday’s package. **Use point** with `os-004` would exclude it. Neither choice adds the fix from B. The desktop selector and the root selector answer independent questions.

One last prediction. Select **Include /home** for alder, then change the peer to birch. Epoch clears that choice. Read the resulting scope again. Opting in would send **every user’s home on that subvolume**, captured separately at a different instant. Even a Monday root could travel with today’s home files. There is no single instant to which you could rewind both.

The Handbook’s `tests/transfer.lisp` drives the actual controls against this invented inventory. It checks the two archive decisions, the digest in the publication review, cancellation, the peer change and selection of the sealed point. It stops before any transfer.

<a id="chapter-transfer-review"></a>

### Read the review twice

Publication runs under your account with its configured publisher credentials. A **Development checkout** goes further than sending retained bytes. **Build and publish** runs the build from the named local sources under your identity. Trust those sources and check the new ID. An absolute pathname in a review leaves room for changes to the files before the build.

Private export needs an installed host with compatible support, a configured exchange, paired peers and separate Btrfs subvolumes for root, `/home` and `/var/lib/lilac` on the same filesystem. An older host may still show desktops while lacking approval or replication support. For the administrator’s prerequisites see [`lilac-os/docs/epoch.md`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/docs/epoch.md).

**Review private export…** describes the proposal. **Request OS approval** would hand it to the host. For an intended operation the second review belongs on the LILAC OS text console on VT 12, reached with `Ctrl+Alt+F12`. Compare the request code and account. For export also compare the desktop digest, root source, peer and home scope. If anything differs, cancel with `Esc`. The approval console should say **LILAC OS / SINGLE ACTION APPROVAL / VT 12**. It asks for the displayed account’s login password. If VT 12 is already in use or shows an ordinary login prompt, stop. Never enter this password in Epoch. If you suspect a fake screen or compromised input path, stop and use a trusted administrative session.

**Cancel request** applies while approval is pending. The request expires after 90 seconds. Once **Running on host** appears, closing the window cannot undo the work. If the connection breaks, check **Activity** and refresh inventory before considering another request. A missing reply leaves the outcome uncertain.

### Under the hood

<a id="chapter-transfer-stale"></a>

#### What can change between reviews?

Start with `send-plan` and `system-plan` in [`generix/apps/epoch/operations.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/operations.lisp). Both build a preview containing display lines and a function to call later. `accept-plan` requires the same plan object to be current. The fixture replaces a preview with an identical-looking one and invokes the old handler with a harmless action. It gets “This plan changed” and neither action runs. This protects against a stale button. It says nothing about files changing on disk.

Now keep the preview open and change the destination. Selecting another registry cancels the review. Editing the channel can leave the review on screen. The handler compares the registry object and the current channel with the ones it showed you and stops with **Publication destination changed**. Review the new pair before proceeding. In contrast, the pull command you copy for a second machine deliberately omits your configuration path. Its registry name will be resolved against the recipient’s own keys.

Publication asks Herbarium to preserve the current channel default. A new channel starts with its first release. After upload, `verify-publication` in [`generix/apps/epoch/herbarium.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/herbarium.lisp) checks the signed index for the expected digest. A failed receipt check can happen **after** publication. Inspect the signed entry before trying again. See [Herbarium](#chapter-herbarium) for the recipient’s checks.

For private export, follow the arguments assembled by `replica-info` in [`generix/apps/epoch/views.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/epoch/views.lisp). The client sends the desktop ID, digest, peer, source, home flag and restore identity, together with session and expected state. [`generix/lisp/hostd-client.lisp`](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/hostd-client.lisp) can retry a status query using the request ID. It does not silently repeat the submission.

On the host, `%epoch-actor` in [`lilac-os/lisp/epoch-approval.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/epoch-approval.lisp) checks the calling process and UID against the active managed compositor session and checks policy. Stock policy lets wheel users request system operations. The daemon validates the operation’s fields and builds its own description. The separate helper in [`lilac-os/c/lilac_approve.c`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/c/lilac_approve.c) handles the console interaction and uses PAM authentication. The desktop receives no reusable privilege.

Suppose the next login changes from `gen-011` to `local-012` during review. Digest A still matches. Should export proceed? Look up `:login` in `%epoch-state` in [`lilac-os/lisp/epoch-inventory.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/epoch-inventory.lisp). It is part of the expected state alongside running and trial selections. The host rechecks identity, authority, state and plan before applying the decision. The changed login invalidates this request. Refresh and review again. Ordinary writes into a running root can still occur until the actual snapshot.

### System design

<a id="chapter-transfer-receipt"></a>

#### Follow the file across three decisions

**Export** creates one encrypted `.epoch` file in the sender’s exchange outbox. The host checks the installed desktop and archive. The root stream includes files such as logs stored inside that root. Separate log volumes, nested subvolumes, EFI and running processes stay behind. Someone must arrange delivery of the completed file to the recipient’s inbox. Epoch has no automatic network delivery step.

**Receive** is another privileged decision. At this point the reviewer chooses an inbox file and expected sender. Read the short field list for `:replica-import` in [`lilac-os/lisp/replica.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/replica.lisp). The filename cannot establish what is inside. Each administrator has independently pinned the other’s public card, which identifies an age encryption recipient and an Ed25519 signer. [`lilac-os/lisp/replica-envelope.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/replica-envelope.lisp) verifies the signed manifest, intended recipient and the ordered parts with their lengths and hashes before filesystem import. Trust the sender as someone who could supply an entire privileged OS. A valid signature can authenticate a dangerous root.

**Prepare** starts from a **Sealed replica** in host-owned storage. Now the reviewer can compare the authenticated desktop digest, root origin, capture times and home inclusion and choose a **New OS ID**. Preparation checks architecture, kernel release, desktop compatibility, modules and boot services. It derives a clone with local account databases, machine identity, mounts and network settings. The explicit list in `*replica-local-paths*` leaves other incoming files in place. An included home stays sealed separately. Preparation never applies it over local homes.

<a id="chapter-transfer-collision"></a>

#### A good signature and a failed preparation

Give birch a desktop already called `gen-011` with different bytes. Suppose the incoming copy from alder authenticates as A and all boot checks pass. Will birch have a new OS pair after preparation fails?

Read the final calls of `%replica-prepare` in [`lilac-os/lisp/replica-storage.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/replica-storage.lisp). The provider creates the OS pair **before** `%replica-install-desktop` checks whether the existing desktop can be reused. A digest conflict stops the operation. The existing desktop survives and an inactive OS pair may now occupy the requested ID. Changing only the OS ID and retrying would leave the desktop conflict intact.

Inspect the sealed receipt, local desktop identity and inactive pair before any retry. Check the four selections in [Reading a generation](#chapter-generations). Even successful preparation leaves boot and login choices alone. A later recovery would test the OS first, establish a working login, then consider a separate desktop trial. Keep the known-good choices available as described in [Recovery decisions](#chapter-recovery).

[Back to contents](#contents)

---

<a id="chapter-service-manifests"></a>

## 12 · Edit a service without starting it

Imagine a report viewer that comes up empty at login. Closing and reopening it a few seconds later works. Its index service has a PID the whole time. Does the service manager know when the index is ready to answer?

We'll translate a small systemd unit and change one promise in the result. The programs and paths here are imaginary. Keep them out of any real service directory. Our exercise runs the actual translator, validator and reload logic against a private set of definitions.

<a id="chapter-service-manifests-translate"></a>

### Read what came across

Here's the entire input for `report-index.service`.

```text
[Service]
Type=notify
ExecStart=/example/report-index --foreground
Restart=on-failure
RestartSec=2s
```

`ExecStart` becomes a list of two strings, one for the executable and one for its argument. The restart policy survives. The two seconds become the **base** of a backoff schedule, so consecutive retries can take longer. See [the retry calculation](#chapter-pid1-budget).

Now look at `Type=notify`. The original service expects to announce when it's ready. In [`lilac-os/lisp/unit-import.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/unit-import.lisp), `translate-systemd-unit` warns about `sd_notify` and emits `:readiness :immediate`. A successful launch can release a waiting dependent too early. The translator starts its output with autostart disabled by default. That's easy to lose when copying selected fields into a new definition.

Suppose this particular indexer also creates a socket only after building its index and reliably removes it when it stops. We can ask the supervisor to wait for that path. We've allowed eight seconds for this example.

```lisp
(:name :report-index
 :command ("/example/report-index" "--foreground")
 :autostart nil
 :restart-policy :on-failure
 :backoff-seconds 2
 :readiness (:path "/example/run/index.sock")
 :readiness-timeout 8)
```

Read the file in pairs. A word beginning with a colon names a property. Its next item is the value, which can itself be a list. The entire entry is one property list, often called a plist. There's no need to put a quote before it or to load it as a Lisp program.

Two predictions should follow from the edit. A path that appears after five seconds can satisfy readiness. If it never appears, the service faces a readiness timeout. An old socket left on disk can give a false positive. For a real edit establish what the program guarantees about that path first. A viewer launched independently can still race the service. Only a dependent managed through the appropriate startup relationship gets the benefit of the new gate.

<a id="chapter-service-manifests-fixture"></a>

### Watch a private reload

Use a Handbook checkout with trusted sibling checkouts of lilac-init and lilac-os and their Common Lisp dependencies installed. From the Handbook root run this in its own process.

```sh
sbcl --noinform --no-sysinit --no-userinit --script tests/definitions.lisp
```

The script accepts `LILAC_INIT_DIR` and `LILAC_OS_DIR` for other checkout locations. It writes only temporary example data under `build/` for the exercise. It never contacts a supervisor. Look for a line containing `immediate -> path, 8 seconds`. The same script also checks [the viewer's guest definition](#chapter-guests).

The script loads the translated definition into a private registry, replaces the example file with the edited one and reloads it. Then it simulates a waiting service. Finally it removes the sample file. Predict the last line before reading it.

```text
First load          added             report-index
Edited, stopped     updated           path check, eight seconds
Waiting             skipped-active    same service object
File removed        total 1           still registered
```

<a id="chapter-service-manifests-marker"></a>

#### Try to fool the path check

The script also creates two service objects in the starting state. Neither has a process. It redirects each path check to the same private temporary directory and passes simulated times to the supervisor's readiness check. At second four, both are still starting. In one case the path stays absent until second eight. The service records a readiness timeout and enters backoff.

In the other case the script creates an ordinary text file before the check at second five. The service moves to **running**. The supervisor calls `probe-file` and finds a path. It never tries to exchange a request with a server. This is how an apparently successful status can survive a bad readiness contract.

### Under the hood

<a id="chapter-service-manifests-keys"></a>

#### The service key guide

These are the fields returned by `%validate-manifest-entry` in [`lilac-init/lisp/manifest.lisp`](https://github.com/cl-LILAC/lilac-init/blob/a2d78a9887461ca42d15274c1058ac412aad4fa7/lisp/manifest.lisp). The offline script compares this list with the validator's output. Use the names exactly. The validator picks out the fields it knows. A misspelling like `:auto-start nil` passes through validation and leaves the real `:autostart` at its default of **true**.

**Identity and startup**

- `:name` is a required non-nil symbol. Use a keyword such as `:report-index` consistently in references.
- `:command` is a required nonempty list of strings. Keep each argument separate. Shell expansion would need an explicit shell.
- `:description` supplies display text, empty by default.
- `:autostart` defaults to true. Nil leaves it out of the initial target set. Dependencies can still bring it in.
- `:dependencies` lists required service names that must reach running first.
- `:wants` pulls in named services when registered without requiring readiness.
- `:after` orders names already in the startup set. All three relationship lists default to empty.

**Process context**

- `:user` and the next field accept a nonempty name or nonnegative numeric ID. Omission supplies no override.
- `:group` requests a group for the child. The account running the supervisor limits what it can set.
- `:env` takes a list of strings like `("REPORT_MODE=preview")`.
- `:clear-env` requests clearing the inherited environment first. Default nil.
- `:working-dir` supplies a directory string, omitted by default.
- `:stdio` defaults to `:pipe`. Other forms are `:null` and `(:tty "/example/tty")`.
- `:setsid` requests a new process session. Default nil. Terminal setup also requests one.
- `:cgroup` specifies the control group path. The default here is `/sys/fs/cgroup/cl-init/report-index`. A computed path alone doesn't establish that the supervisor could attach a process.

**Readiness and failure**

- `:readiness` defaults to `:immediate`. Alternatives are a path test as above, `:notify-fd` for a cooperating program or `:control-ack` for acknowledgement over the control channel.
- `:readiness-timeout` is positive seconds, default 15. Zero fails validation.
- `:restart-policy` takes `:on-failure` by default, `:always` or `:never`.
- `:max-restarts` defaults to five retries. Use a nonnegative integer.
- `:backoff-seconds` defaults to 0.5. Use a nonnegative duration. The validator supplies these last two defaults without thoroughly checking the numbers.
- `:generation-slot` names an optional managed slot. Its selected generation can supply the launch command in place of the manifest's command.
- `:generation-grace-seconds` is a positive override for how long a ready trial should remain stable. Without it the supervisor consults the slot and then its own default.

<a id="chapter-service-manifests-layers"></a>

#### Read, register, start

The CLI exposes the translator through `import-unit`. In [`lilac-os/lisp/ctl.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/ctl.lisp), watch for separate options for autostart, writing a file and requesting a reload. Even a preview can read files named in an input unit's `EnvironmentFile` directive. Our trusted example omits that directive and turns off executable lookup.

The reader disables read-time evaluation. `%parse-manifest-stream` returns descriptions without changing the service registry. `load-service-manifest-stream` goes further and registers service objects. In [`lilac-init/lisp/service.lisp`](https://github.com/cl-LILAC/lilac-init/blob/a2d78a9887461ca42d15274c1058ac412aad4fa7/lisp/service.lisp), the registry is keyed by service name. Two declarations with the same name don't merge their fields. In [`lilac-init/lisp/supervisor.lisp`](https://github.com/cl-LILAC/lilac-init/blob/a2d78a9887461ca42d15274c1058ac412aad4fa7/lisp/supervisor.lisp), `start-autostart-services` makes the separate decision to start targets and their dependencies.

### System design

<a id="chapter-service-manifests-restore"></a>

#### What would it take to undo the change?

The system supervisor normally reads `/etc/lilac/services.lisp` and sorted `.lisp` files under `/etc/lilac/services.d/`. In [`lilac-os/lisp/hostd-session.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/hostd-session.lisp), the per-user supervisor receives paths under `~/.config/lilac/`. Establish [which supervisor owns the name](#chapter-lilac-ctl-scope) before comparing any files.

On reload, the last valid declaration for a name wins among the files read. A malformed file can be logged and skipped while others take effect. Existing services are replaced only when stopped without a live process. Deleting a file doesn't unregister a service in that running supervisor. A successful reload summary can therefore coexist with old behavior.

Keep the original complete definition outside the scanned directory. To reason about recovery, compare the file you would restore, the definition currently registered and the process still running. If the last two differ from your intended state, record the reload counts and service status before deciding on any interruption.

[Back to contents](#contents)

---

<a id="chapter-guests"></a>

## 13 · What can a guest application reach?

Our [report indexer](#chapter-service-manifests) has produced a text file. We'd like to open it in an ordinary Linux viewer. The viewer needs a window and read access to the reports. Why would it need to rewrite them or use the network?

In LILAC a **foreign guest** here is an application launched with a description of its execution environment. The example uses a Linux process and Bubblewrap. There's no virtual machine to boot. The useful artifact for a review is the **launch plan**, a list of arguments and environment settings the launcher would give to the next program.

<a id="chapter-guests-viewer"></a>

### Watch two permissions change

Take the invented viewer below. It expects to find today's file at `/reports/today.txt` inside its environment. The reports would live under `/example/reports` outside. Neither path has to exist for this exercise.

```lisp
(:name :report-viewer
 :command ("/usr/bin/example-viewer" "/reports/today.txt")
 :network-p nil
 :ro-paths (("/example/reports" "/reports"))
 :env (("REPORT_MODE" "preview")))
```

Cover the last three lines. With only a name and command, what network access would you expect from the default tier called **strict**?

The native planner starts with `--unshare-all`, then adds `--share-net` by default. The latter requests the host network namespace. Uncover the `:network-p nil` line. Now the plan retains the first flag and omits the second. That's the concrete change to look for when reviewing this native strict plan.

Read the pair in `:ro-paths` from left to right. The host directory becomes visible **read-only** at the guest destination. That makes the whole directory available, including other people's reports if they share it. A viewer that only needs one file is a reason to narrow the source further. Moving the pair to `:shared-paths` would put it with the **writable** binds.

<a id="chapter-guests-plan"></a>

#### Check the argument list

From the Handbook root with the [offline prerequisites](#chapter-service-manifests-fixture), run the same fixture script. No viewer, display server or Bubblewrap installation is needed for the guest portion.

```sh
sbcl --noinform --no-sysinit --no-userinit --script tests/definitions.lisp
```

Look for `report-viewer` and `no --share-net`. The script supplies the planner with a fictional home, runtime directory and Wayland socket name. Here are selected arguments from the plan in order. The line breaks group options for reading.

```text
/usr/bin/bwrap
--unshare-all --die-with-parent --new-session --clearenv
--bind /example/runtime/wayland-test /example/runtime/wayland-test
--ro-bind /example/reports /reports
--setenv REPORT_MODE preview
-- /usr/bin/example-viewer /reports/today.txt
```

Why is there still a writable bind? The viewer needs to talk to the display. Access to a local socket can let a program ask another process to do work. Removing network sharing doesn't establish that all communication is impossible. A read-only source also doesn't prevent copying what was read.

The last `--` separates Bubblewrap options from the program and its arguments. Check the path there against the **destination** of the reports bind. If the viewer had been given `/example/reports/today.txt`, the mapping above wouldn't put the file where the viewer expected it.

### Under the hood

<a id="chapter-guests-keys"></a>

#### The guest key guide

The script checks this list against `*guest-spec-allowed-keys*` in [`lilac-os/lisp/guests.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/guests.lisp). Guest files accept a narrower vocabulary than Common Lisp. The reader rejects several reader macros and checks for pure data. The property list checker in [`lilac-os/lisp/os-protocol.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/os-protocol.lisp) requires unique keyword keys.

**Identity**

- `:name` is required. Use a keyword or a name string.
- `:command` is a required nonempty list of strings. The first names the executable or identifies the Flatpak application.
- `:description` takes a string, empty by default.
- `:runtime` defaults to `:native`. Alternatives are `:appimage` and `:flatpak`.
- `:tier` defaults to `:strict`. Other choices are `:workspace` and `:passthrough`. Read the generated options before trusting a tier name.

**Access requests** use Lisp booleans `t` and `nil`. The first two default to true. The others default to nil.

- `:wayland-p` requests access to the Wayland display.
- `:network-p` requests network sharing. Check which runtime and tier implement it.
- `:gpu-p` requests graphics device access, including `/dev/dri` in the Bubblewrap plan.
- `:audio-p` requests access to host audio services.
- `:xwayland-p` requests X11 display access.
- `:input-devices-p` requests direct input access. The native planner can expose the entire `/dev/input` directory.
- `:rt-audio-p` requests real-time audio handling. It can produce a warning without granting scheduling privileges.

**Files and process settings**

- `:ro-paths` lists read-only paths. One string uses the same path on both sides. A pair supplies source and destination.
- `:rw-paths` uses the same syntax for writable paths.
- `:shared-paths` joins the writable list. All three lists start empty.
- `:env` takes pairs of strings, unlike the service manifest's `"NAME=value"` entries.
- `:working-dir` requests a starting directory. Use absolute paths or the supported home shorthand `~/`. The path validator rejects `..` components. A valid path can still be absent inside the guest.
- `:cgroup-limits` takes a property list using `:memory-max`, `:memory-high`, `:cpu-max`, `:cpu-weight`, `:pids-max` or `:io-max`. Values can be nonnegative integers or suitable nonempty strings. The kernel has further requirements.

<a id="chapter-guests-typo"></a>

#### What happens to a typo?

Change `:network-p` to `:network` on paper. Unlike the service validator, the guest validator rejects unknown keys. Our test writes a temporary file with one good entry followed by one bad entry. `load-foreign-guest-spec` validates every form before registering any of them. The private registry stays empty. Replacing the file with the viewer alone makes the plan available.

### System design

<a id="chapter-guests-launch"></a>

#### Who actually runs it?

In [`lilac-os/lisp/ctl.lisp`](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/lisp/ctl.lisp), `guest list` and `guest plan` can read the system and user guest directories, `/etc/lilac/guests.d/` and `~/.config/lilac/guests.d/`. Supplying `--dir` before the name selects a separate directory. The loader considers sorted `.lisp` and `.sexp` files. An ordinary plan can reflect your real environment. The exercise supplies synthetic values directly to the native planner and skips executable checks.

The `guest run` branch goes further. It checks the launcher, starts a child and waits. Missing Bubblewrap doesn't trigger a silent switch to passthrough. Control group attachment is best effort after spawning and needs a supplied group root. The CLI call here supplies no such root. A limits field in the descriptor alone gives you no measured resource ceiling.

Changing the tier or runtime changes the interpretation of the file. Native workspace explicitly requests `--unshare-net` when networking is off. Native passthrough launches directly with inherited environment and can't enforce these mount or network restrictions. Flatpak goes through its own planner. For example, its filesystem options use the source path and don't reproduce our two-path remapping.

A plan can show a Wayland socket that a launch leaves out. Planning can skip the existence check. At launch this planner expects a socket name like `wayland-0` under `XDG_RUNTIME_DIR` and rejects an absolute `WAYLAND_DISPLAY`. If the socket is missing, look for a warning and an omitted mount. Compare that rule with the [practice launcher](DESKTOP.md#chapter-inside-generix-practice), which deliberately carries an absolute display address across a change of runtime directory.

If the viewer fails, keep the original definition and compare the plan, warnings and exit status. Check the destination path and display request before considering broader access. Restoring the old descriptor affects future launches. It leaves an existing child unchanged and can't recover overwritten reports. That's a good reason to choose a read-only mapping before the first launch.

[Back to contents](#contents)
