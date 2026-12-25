<!-- Generated from pages/ by make preview. Edit the chapter sources. -->

# Running LILAC OS

Generix Handbook · Draft · Generix `200e4f5`

<details>
<summary>Source revisions for this edition</summary>

- [generix](https://github.com/cl-LILAC/generix/tree/200e4f50c5dd59439452b3bfede1419023ae7b19) `200e4f50c5dd59439452b3bfede1419023ae7b19`
- [cl-side2](https://github.com/cl-LILAC/cl-side2/tree/95c943ca3d02f0186866d17d46f6ad1162f420ed) `95c943ca3d02f0186866d17d46f6ad1162f420ed`
- [lilac-os](https://github.com/cl-LILAC/lilac-os/tree/7767d3b9fe20a8b3c3942d8da1938d918807ab94) `7767d3b9fe20a8b3c3942d8da1938d918807ab94`
- [lilac-init](https://github.com/cl-LILAC/lilac-init/tree/af98561cc56ff5f113f008540e6e9e007e4e7d63) `af98561cc56ff5f113f008540e6e9e007e4e7d63`
- [herbarium](https://github.com/cl-LILAC/herbarium/tree/4a34e9c7dd7c252f9142d91fdabf60dca55fb669) `4a34e9c7dd7c252f9142d91fdabf60dca55fb669`
- [side2d](https://github.com/cl-LILAC/side2d/tree/c0f5b30d32a75c309a6b1823fc0d50a2cfa43117) `c0f5b30d32a75c309a6b1823fc0d50a2cfa43117`
- [cadrlet](https://github.com/cl-LILAC/cadrlet/tree/be162686feb5aa52afabfe559d2fd37e303933ec) `be162686feb5aa52afabfe559d2fd37e303933ec`
- [glish](https://github.com/cl-LILAC/glish/tree/6dad837cdf32c4cdf31387de5654387da28d6661) `6dad837cdf32c4cdf31387de5654387da28d6661`
- [glisp](https://github.com/cl-LILAC/glisp/tree/49f0eeb5d9b71f72b8508f557c70b14bb08303ef) `49f0eeb5d9b71f72b8508f557c70b14bb08303ef`
- [generix-font](https://github.com/cl-LILAC/generix-font/tree/21017a38765e1bda5b551de32589a9eb17b606c6) `21017a38765e1bda5b551de32589a9eb17b606c6`

</details>

Find the running generation. Follow an unhealthy service to its supervisor, look for evidence in the log, and learn which decisions survive a reboot. Each chapter begins at the controls. **Under the hood** follows the Lisp. **System design** asks where the behavior belongs.

[Download the searchable offline edition](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/handbook.html) · [Setup and verification](../CONTRIBUTING.md)

## Contents

1. [Which desktop are you actually running?](#chapter-generations) — Separate the running desktop, the next login and the OS underneath both.
2. [What starts after you sign in?](#chapter-login) — Count three desktops and two supervisors. See which one keeps the old environment.
3. [The greeter, the account and one approval](#chapter-login-helpers) — Trace lilac-splash, lilac-auth and lilac-approve from the console to hostd.
4. [A failed service with no pending faults](#chapter-services) — Diagnose a sample sync failure and try two different responses in memory.
5. [Why did the failure disappear from Logs?](#chapter-logs) — Read two sample events, test three filters and find the gap in a live tail.
6. [Who answers lilac-ctl?](#chapter-lilac-ctl) — Locate a missing user service and distinguish a bad request from a denied one.
7. [Who can put the machine to sleep?](#chapter-host-tools) — Trace a power request from lilac-ctl through hostd, policy and the kernel.
8. [Which fork made this desktop?](#chapter-next-login) — Follow three ways to save a desktop and explain how each can return the same ID.
9. [Why the greeter is waiting](#chapter-pid1) — Walk the login dependencies, then predict which failure ends a restart loop.
10. [From the first root to a ready service](#chapter-boot-helpers) — Locate a failed handoff between the initramfs, cl-init and lilac-spawn.
11. [Which change would you undo?](#chapter-recovery) — Read desktop and OS trial records and check whether a restore point still matches.
12. [What can I recover after a kernel upgrade?](#chapter-install-hooks) — Separate disk installation, the pre-upgrade snapshot and the EFI boot files.
13. [Which Handbook did we ship?](#chapter-builder) — Trace a missing edition from the build plan to the desktop selected at login.
14. [Rebuild the ARM64 desktop after losing a build machine](#chapter-arm64-recovery) — Restore a Debian builder, check ARM execution and rebuild a disposable MNT Reform 2 guest.
15. [What did Herbarium actually verify?](#chapter-herbarium) — Spot a stale catalog and trace a signed release through installation and verification.
16. [Which update needs a new login?](#chapter-packages) — Trace a package, a desktop generation and a host release from build to rollback.
17. [How much of this machine should travel?](#chapter-transfer) — Choose what leaves the machine and predict what a recipient can safely try.
18. [Edit a service without starting it](#chapter-service-manifests) — Translate a sample unit, repair its readiness test and see what survives a reload.
19. [What can a guest application reach?](#chapter-guests) — Check a viewer’s file and network access in an offline launch plan.

---

<a id="chapter-generations"></a>

## 01 · Which desktop are you actually running?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc lilac-os@80b7f3f. This preview uses different or uncommitted sources.

Your desktop looks unchanged after an update. A sync tool has stopped working. A service window shows a failed row. You could spend the afternoon chasing a bad release. First establish whether the release has even run.

In this book we'll follow that report from the screen to the program that started the desktop. The examples use invented generation IDs, a built-in set of sample services and a private log store. You can solve the cases on paper. You don't need to install anything, change a boot target or restart a real service.

<a id="chapter-generations-status"></a>

### Read one line

On a managed LILAC desktop use [`Super+Space`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/palette.lisp#L3368), enter `>open-epoch` and choose [`open-epoch`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/epoch.lisp#L227). The old Workbench World controls moved into [Generix Epoch](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/epoch.lisp#L201). Wait for the inventory and read the four tiles across the top. In a narrow window they can wrap. The first pair compares **RUNNING DESKTOP** with **NEXT LOGIN**. The second compares **RUNNING OS** with **NEXT BOOT**.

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

To predict which desktop a command will describe, inspect `%world-base` in [`lilac-os/lisp/world-client.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-client.lisp). An explicit ID wins. Otherwise it prefers the reported running ID, then a generation named in the process environment, then the selected ID. In our first report an unqualified epoch inquiry can describe the old desktop. Include the ID when comparing reports.

<a id="chapter-generations-route"></a>

#### Follow Status through the system

Open [`generix/apps/epoch/views.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/views.lisp) and follow `status-row`. The running tile uses the packaged image’s generation ID. In a source checkout it can instead show the host's `:running` value. Next login reads `:active`. Running OS reads `:os-snapshot`. Next boot looks for a snapshot row flagged `:active-p`. Swapping the meanings of running and active would put the first fault report against the wrong code.

Where do the records come from? [`epoch-refresh`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/operations.lisp#L24) queues a local read. In [`generix/apps/epoch/model.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/model.lisp), [`read-local`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/model.lisp#L253) normally asks a managed host for `world inventory` and separately asks `gen list` for the other supervisor slots. A slot query can fail without losing the desktop list. Older hosts can fall back to individual status, list and OS queries. When the only provider is a service backend, the rows come from its generation list. A slot named after a desktop can show up there even when the personal ledger is unavailable.

In [`lilac-os/lisp/world-client.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-client.lisp), `desktop-world-inventory` asks **lilac-hostd** for `:epoch-inventory` and adds details about the installed desktops. Follow that request into [`lilac-os/lisp/epoch-inventory.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/epoch-inventory.lisp). It asks for the same status as the shorter CLI inquiry. In [`lilac-os/lisp/hostd.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/hostd.lisp), `%hostd-world-status` combines the session provider's running desktop with the ledger for the caller's user ID.

**Suppose you have two logins under the same account.** In [`lilac-os/lisp/hostd-session.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/hostd-session.lisp), `%session-user-world` returns the first matching live session it finds, including locked sessions. It needn't be the one with your keyboard. Ask the Listener in front of you for `(generix.world:generation-id)`. Compare that result with the running tile and the ID of the fork you mean to save. If the host disagrees, work through [the missing edit](#chapter-next-login).

Why can a mistake here compile the wrong files? Follow [Save World](DESKTOP.md#chapter-world-handoff) into `%world-base`. The desktop has checked for unsaved buffers in this image only. Passing `--base` keeps that choice of parent intact when the host has a different default. Two sessions editing the *same* fork can still have different unsaved buffers. Try [the three-login experiment](#chapter-login-predict) to see why the sessions might share a supervisor as well.

If you encounter [`world-status`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/world-session.lisp#L114) in [`generix/lisp/world-session.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/world-session.lisp), that's a separate command. In a packaged image it can open Epoch through the old [`open-workbench-world`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/world-session.lisp#L109) name and run `world status` as a job. The short output format lives in [`lilac-os/lisp/world-commands.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-commands.lisp). The tiles get their values from structured records, so changing the CLI's English labels won't rename a tile.

### System design

<a id="chapter-generations-ready"></a>

#### What does a successful trial prove?

In a packaged trial, follow the call to [`report-trial-ready`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/world-session.lisp#L73) from [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/session.lisp) to the World session code. The loop checks that a frame has been counted and the session survived the step without a new fault before sending readiness. The host daemon checks the calling user, compositor process, session, generation and trial deadline. A valid first report starts a stability interval. Repeated readiness messages can't extend it. Surviving that interval can promote the candidate automatically. The owner can also confirm a ready personal trial.

That's an intentionally limited test. A compositor can draw a frame and stay alive while a file synchronizer repeatedly exits. Conversely, a damaged startup preference can affect several generations because the home directory survives selection changes. Keep the desktop report. Next, identify [which supervisor supplied the failure](#chapter-services) before choosing anything to undo.

For the other direction, follow a signed candidate from its [signed release entry](#chapter-herbarium-card) to this local ledger.

[Back to contents](#contents)

---

<a id="chapter-login"></a>

## 02 · What starts after you sign in?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc lilac-os@80b7f3f. This preview uses different or uncommitted sources.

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

Start in [`lilac-os/image/desktop/mkosi.extra/etc/lilac/services.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/image/desktop/mkosi.extra/etc/lilac/services.lisp). The [greeter service](#chapter-pid1-graph) runs `lilac-ctl greeter --seat seat0 --vt 1 --loop`. This is another job for the [control program](#chapter-lilac-ctl-scope). It runs as the greeter user. Read `run-greeter-session` in [`lilac-os/lisp/ctl.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/ctl.lisp). It can wait for an existing session on that seat and virtual terminal to end.

Follow `login-os-session` through [`lilac-os/lisp/backends/system.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/backends/system.lisp) to [`lilac-os/lisp/backends/hostd-client.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/backends/hostd-client.lisp). It becomes a `:session-login` request to **lilac-hostd**, the host daemon. In [`lilac-os/lisp/hostd.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/hostd.lisp) find the matching operation, then `provider-login-session` in [`lilac-os/lisp/hostd-session.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/hostd-session.lisp). The normal password path resolves the account and verifies the login before choosing a compositor.

<a id="chapter-login-choose"></a>

#### Which executable?

In [`lilac-os/image/desktop/mkosi.extra/etc/lilac/session.sexp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/image/desktop/mkosi.extra/etc/lilac/session.sexp) you'll see a compositor path containing `gen-001`. On the same screen find `:manage-compositor` and `:generation-slot`. Is this desktop stuck on version 001?

On MNT Reform 2 ([`lilac-os/image/reform/etc/lilac/session.sexp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/image/reform/etc/lilac/session.sexp)), `:default-session` selects `:kms-minimal` (`--backend kms --minimal`, `GENERIX_HAL_BACKEND=kms`, `LILAC_SESSION_PROFILE=minimal`, with no `XDG_SESSION_TYPE=wayland`). That Pure KMS Minimal session boots straight onto DRM/KMS with zero Wayland or wlroots overhead, defaults to the `:casio-lcd` monochrome theme (when no user theme is saved), keeps the slim 24px top bar always visible without a bottom Front Panel or tiled titlebars, lands on a clean desktop, and routes both `Super+Return` and `Super+c` (`cadrlet`) directly into Generix's native [Terminal](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/terminal.lisp#L1706) PTY window (which performs dirty-row partial GPU texture uploads and 0 Hz idle scanout). Full Wayland `:generix`, legacy Wayland `:minimal`, `:kms`, and `:kms-bridge` remain selectable at the greeter.

For the ordinary managed login with no command override, `%session-resolve-compositor-spec` consults the slot. Trace `%world-login-selection` into [`lilac-os/lisp/world-storage.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-storage.lisp). A personal ledger can take precedence. The launch check can also reject an incompatible installation and look for a compatible recovery choice. A resolved generation supplies its own command, working directory information and environment. The configured compositor is a fallback when no selection supplies a command. A failed integrity check can stop login.

In our example `stage-os-generation` in [`lilac-os/lisp/generations.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/generations.lisp) writes the descriptors under a temporary root. Their commands name files that don't exist. We wanted to know what the host would ask to launch. The example provides no evidence about the contents of an installed generation.

<a id="chapter-login-reuse"></a>

#### Where did row 3 come from?

Return to `provider-login-session`. It prepares the runtime directory using the **user ID**. It passes the selected generation environment to `%session-ensure-user-supervisor`. For A the latter asks for a user instance of `cl-init --serve`, giving it a socket and manifest paths. For B it finds an existing live entry keyed by 4100 and returns the earlier process ID. Nobody runs the new environment through that process again.

The provider still calls `%session-open-compositor` for B. The desktop launch combines the compositor settings with B's generation environment. That's why our recorder saw `gen-011` on row 3. The real host records the compositor's process ID on the **session**.

The recorder replaces the final spawn via `:spawn-fn`. Its numeric replies stand in for processes that remain available. It uses the real launch helpers and checks the account lookup, including the case of a locked session. It omits authentication, home setup, process execution, generation pins and trial accounting. The logout prediction follows `%session-close-record`. The experiment checks the decision about other sessions and never asks the operating system to terminate anything.

### System design

<a id="chapter-login-identity"></a>

#### Which key identifies the thing you want?

Suppose a trial at B needs to report a successful first frame. Using the supervisor's login name would identify A. Using the user ID could identify **either** A or B. Using the build would confuse B with C. Follow [`report-trial-ready`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/world-session.lisp#L73) in [`generix/lisp/world-session.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/world-session.lisp) to `%session-world-ready` in the host. The host can check the session ID, generation, user and sending process against the compositor it launched. The [stability test](#chapter-generations-ready) comes later.

Now look at `workbench-mcp-socket-path` in [`generix/apps/workbench/workbench-mcp.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/workbench/workbench-mcp.lisp). One default is a fixed name beneath `XDG_RUNTIME_DIR`. Our A and B share that directory. A path chosen that way can't tell those two desktops apart. On older images the second Workbench server could remove the first one's address. The first Agent Bus could still be answering at its usual address. One agent could now be reading A's windows and B's files.

The current listeners share the checks in [`generix/lisp/local-listener.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/local-listener.lisp). The second server refuses a live socket. This preserves the first listener. It still leaves a client pointed at A when you may be looking at B. Each service starts independently.

Give each session distinct private paths for `GENERIX_MCP_SOCKET` and `GENERIX_WORKBENCH_MCP_SOCKET` **before either desktop starts**. Configure each client to match. [Compare the serving process with the Listener](SESSIONS.md#chapter-agent-tools-practice) before giving an agent a task. If you can't tell the sessions apart, keep the agent out of both.

Here's a useful review question for a new background tool. Would you expect a second copy when the same person signs in at another seat? A file synchronizer might reasonably cover both sessions. An input controller needs a particular desktop. A tool that shows you both needs separate records for the account and each session, and a way to report when one of those sessions has disappeared.

[Back to contents](#contents)

---

<a id="chapter-login-helpers"></a>

## 03 · The greeter, the account and one approval

> **Needs review.** Last checked against no recorded version. This preview uses different or uncommitted sources.

`lilac-splash` presents the console login. Hostd uses `lilac-auth` to check an account and `lilac-approve` to collect consent for a specific privileged operation. If an unexpected approval appears on VT12, press Escape. Compare the request, account and release details with [Generix Epoch](DESKTOP.md#chapter-epoch) before considering another attempt.

<a id="chapter-login-helpers-demo"></a>

### Try the display without signing in

On a spare terminal run `lilac-splash --demo --ascii`. Press `Ctrl+C` to leave. `--preview` selects the same mode, `--16` limits the palette and `--ascii` changes glyphs. Keep the mode first. A demo tells you about rendering. For a missing native login, check seatd and [hostd](#chapter-host-tools) from the recovery console first.

- Native `--vt1` samples supervisor state and hands login to hostd. Leaving the desktop command unset lets the session provider resolve the user's World. A named public desktop is a one-session choice.
- `--greeter` speaks greetd IPC through `GREETD_SOCK`. `LILAC_SESSION` overrides the desktop executable. A missing socket raises an error. See [`lilac-os/splash/greetd.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/splash/greetd.lisp).
- The CLI also offers `lilac-ctl greeter` with seat, VT and one-shot options. Inspect `lilac-ctl session profiles`, `lilac-ctl session list` and `session status ID` after login. `session lock`, `unlock` and `logout` target an existing session. Logout ends work, so save first.

For `lilac-ctl greeter` compare `--once`, `--wait` and `--loop`. The loop also requests a wait. `--seat`, `--vt` and `--session ID` identify the launch site and requested session profile (`:generix`, `:minimal`, `:kms-bridge`, `:kms`, or host-specific entries declared under `:sessions` and `:default-session` in `/etc/lilac/session.sexp`, with `lilac.session=<id>` kernel cmdline override). At the greeter prompt, `Tab`/`F2` (on a TTY) or `/s` and `/session <id>` cycle or select the active session profile before login; `:minimal` launches `generix-desktop --minimal` with the fullscreen `cadrlet` cockpit on Activity 1 (`Super+c` focuses or respawns it, and a 24px Generix strip appears only when foreign windows or Activities are active), `:kms-bridge` launches the experimental bare-metal KMS backend with the out-of-process Wayland/X11 bridge (`generix-desktop --backend kms --with-wl-bridge`), and `:kms` launches pure Wayland-less KMS (`generix-desktop --backend kms`). Arguments after `--` supply the desktop command. A session login can take the same seat, VT, `--session` and command overrides. Use a protected input stream for `--password-stdin` on login or unlock.

If the session is up but a remote login can’t find its socket, check `XDG_RUNTIME_DIR`. On the hardware image, [`lilac-os/image/hardware/mkosi.extra/etc/profile.d/lilac-runtime-dir.sh`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/image/hardware/mkosi.extra/etc/profile.d/lilac-runtime-dir.sh) supplies the runtime directory named for the numeric UID under `/run/user` to a login shell only when the directory already exists and the variable is empty. The script neither creates the directory nor starts a session.

### Under the hood

Predict which process knows the requested generation. Follow [`lilac-os/lisp/hostd-session.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/hostd-session.lisp) into [`lilac-os/c/lilac_auth.c`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/c/lilac_auth.c). The non-setuid helper accepts `--service NAME` and two NUL-terminated fields on standard input, username then password, within 4096 bytes. Never pass a password in arguments. The hardware PAM stack is [`lilac-os/image/hardware/mkosi.extra/etc/pam.d/lilac-auth`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/image/hardware/mkosi.extra/etc/pam.d/lilac-auth). Exit 0 means success, 1 means denial and 2 means a usage, input or initialization problem. Hostd still has to choose the generation and launch the session.

Now follow [`lilac-os/lisp/epoch-approval.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/epoch-approval.lisp). The root-owned console helper takes positional service, account, originating VT, request identifier and display lines. It checks the active VT while collecting consent. In [`lilac-os/c/lilac_approve.c`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/c/lilac_approve.c), cancellation and expiry have distinct exits, 3 and 4. It cannot run a command or grant a reusable ticket.

### System design

Separate the login, temporary authorization and specific transaction. `lilac-ctl auth status` inspects authorization. `auth login` accepts `--password-stdin` and a `--ttl` in seconds. `auth revoke` withdraws it. `lilac-ctl do` takes an explicit command, optional `--working-dir` and repeated `--env` under host policy. An Epoch approval instead binds a displayed operation to daemon state. The target can change while the user reads the screen. Hostd must recheck it before acting. For a confirmed host followed by an unchanged desktop, continue with [Packages and releases](#chapter-packages) and [The missing edit](#chapter-next-login).

[Back to contents](#contents)

---

<a id="chapter-services"></a>

## 04 · A failed service with no pending faults

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc lilac-os@80b7f3f lilac-init@a2d78a9. This preview uses different or uncommitted sources.

A file hasn't arrived. The desktop works and the network icon looks fine. Is the synchronizer even alive? We'll use a built-in simulation of a broken machine. Two ways of dealing with the same failure will teach us how much we can infer from a healthy-looking screen.

<a id="chapter-services-mock"></a>

### Open the sample machine

Opening [Service Manager](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/service-manager.lisp#L1290) with [`open-service-manager`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/service-manager.lisp#L1313) can contact a real supervisor. For this lesson use the Handbook's practice desktop (`make try-desktop` from a prepared Handbook checkout) and explicitly request the **Mock** backend. A temporary home directory alone doesn't prevent a program from acting with your permissions.

Use the Listener that opens in the fresh practice window. If you closed it, use the inner **λ → Meta-Run...** and `>open-listener`. On a standalone desktop its shortcut is [`Super+l`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/session.lisp#L1619). Evaluate this as one line.

```lisp
(generix.service-manager:open-service-manager :backend (generix.service-manager:detect-service-backend :prefer :mock) :backend-choice :mock)
```

Check for **Backend: Mock** and **LILAC-INIT (MOCK) · PID 1 · 11 UP · 1 FAIL**. Stop the exercise if you don't see Mock. Stay in **1 Services** and **2 Faults & Restarts**. Leave the backend selector alone, including the `b` shortcut. Skip **Workbench Logs**, agent tools and both **Generix Epoch** buttons. Avoid shortcuts `3` and `4`. Watch where `3` leads. In Service Manager it opens Epoch on **Local**. In Epoch it can open **Herbarium** and contact a registry, even after you came from Mock. We'll use only the sample rows and fault buttons here.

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

Now return to the Listener and evaluate the same line again. It supplies a fresh sample backend even if the window is already open. Check **Mock**, return to fault 1 and choose **Retry Service**. Check **All** and select **syncthing**. This time the sample has given it a PID and moved it to running. The sample never launched a synchronizer or moved any files. Close the focused sample window with [`Super+q`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/session.lisp#L781).

### Under the hood

<a id="chapter-services-records"></a>

#### Which object disappeared?

Compare the presentation methods in [`generix/apps/service-manager/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/protocol.lisp). A [`managed-service`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/protocol.lisp#L349) has a name, a state and sometimes a process ID. A [`service-fault-record`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/protocol.lisp#L352) names an incident, the affected service and the condition. A [`system-generation`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/protocol.lisp#L355) names a slot, a generation ID and a status.

All three labels can mention the same service. Only the fault row identifies the question you answered with **Mark Failed**. Removing that row leaves the service's state legible. Switching the version in a slot would require yet another operation. That distinction is why the next two tests ask you to check different views.

<a id="chapter-services-backend"></a>

#### What changed between attempts?

The form passed a new object into a window that can be reused. Switching tabs with [`svc-app-select-tab`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/service-manager.lisp#L738) leaves that object in place. The object owns the sample services, log lines and pending faults. In [`generix/apps/service-manager/backends.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/backends.lisp), follow [`detect-service-backend`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/backends.lisp#L1147) through its `:mock` branch. Compare the default path. Auto tries a LILAC supervisor, then picks **systemd User** if it finds `systemctl`, then falls back to sample data. Finding the command on disk doesn't prove the user manager is reachable. A real machine can even display these exact sample failures if detection falls through to Mock.

Read [`service-manager-protocol`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/protocol.lisp#L501) in [`generix/apps/service-manager/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/protocol.lisp) for the questions every implementation has to answer. Listing services and listing faults are separate calls. In [`generix/apps/service-manager/service-manager.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/service-manager.lisp), the header counts service states. The empty-fault summary looks at the other list. A failed fault query can also yield an empty list on the LILAC backend. When the two disagree, record the backend, connection status and individual service state before interpreting the summary.

<a id="chapter-services-epoch"></a>

#### Where did the third tab go?

Older instructions say to press `3` for **Generations**. Follow the `:generations` branch in [`svc-app-select-tab`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/service-manager.lisp#L738). Outside a text field, the key and the **Generations…** button both call [`svc-app-open-epoch`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/service-manager.lisp#L724). It opens or focuses [Generix Epoch](DESKTOP.md#chapter-epoch) on **Local**, passing the service backend and the selected name. A selected fault can supply that name too. Look for **From Service Manager**. A matching supervisor slot can be selected automatically. A service can exist with no matching slot. **OS & Btrfs…** or `4` opens the OS view without a selected service.

**Check which supervisor you would change.** Say you came from a user service on a custom socket. On a managed machine, `read-local` can take the host path and fetch service slots with `gen list` through the default control program. It doesn't pass that socket along. A matching name can highlight a system slot. The banner records how you got here. Verify the [scope](#chapter-lilac-ctl-scope), slot and generation separately before considering an operation. A system change can affect everyone.

With Mock, the local inventory uses the backend's sample generation slots. It has no personal desktop ledger. See `read-local` in [`generix/apps/epoch/model.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/model.lisp). Now compare the third entry of `+pages+` with the third shortcut in the manager. Epoch's third page, [Herbarium](#chapter-herbarium), has its own source of data. A mock service backend can supply a convincing list of slots without isolating the next window's other tools.

<a id="chapter-services-restart"></a>

#### Whose restart is it?

[`svc-app-invoke-fault-restart`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/service-manager.lisp#L828) sends a choice associated with a particular fault. Mock handles it immediately. Real work can finish asynchronously. On LILAC, the supervisor in [`lilac-init/lisp/supervisor.lisp`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/lisp/supervisor.lisp) can start another process for **Retry Service**, suppress future automatic retries for **Disable Service**, or acknowledge the failure. Disabling at runtime doesn't edit the installed service declaration. The ordinary Start, Stop and Restart controls act on a service directly and can affect a live machine.

### System design

A service is a named responsibility. A process is one attempt to fulfill it. A pending fault is a request for a decision after attempts have gone wrong. The sample left the same service name in place, supplied a new process only on retry and removed the fault in both cases.

That distinction matters when writing a monitor. Count failed services if you're answering “what's down?” and pending faults if you're answering “who needs a decision?” To find out what happened before either count changed, follow the [two paths to the logs](#chapter-logs).

<a id="chapter-services-sleep-bridge"></a>

#### Where does Suspend go?

On LILAC, **Suspend** and **Hibernate** in Service Manager use the same desktop sleep bridge as Settings. Without the bridge the request stops. The supervisor accepts shutdown actions only. Older supervisors could power off when sent a suspend request, so upgrade clients and supervisor together. Use [the read-only checks](#chapter-lilac-ctl-sleep) to diagnose host policy and storage before trying a transition.

[Back to contents](#contents)

---

<a id="chapter-logs"></a>

## 05 · Why did the failure disappear from Logs?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc lilac-os@80b7f3f lilac-init@a2d78a9. This preview uses different or uncommitted sources.

You found a lock warning under **RECENT LOGS** in [Service Manager](#chapter-services). You'd like to see what happened around it. The obvious next button is **Workbench Logs**. Will the same warning be there?

In our sample case there's a good reason to expect it to be missing. Service Manager got those four lines from a simulated machine. Workbench has its own connection to a log daemon. The button can open a window on the real host, even while Service Manager says Mock. Leave it closed for this exercise. We'll read a small invented extract instead.

**Which history?** If you followed **Generix Epoch…** from [Service Manager](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/service-manager.lisp#L1290), **Details** opens Epoch's **Activity** page. It lists operations from this desktop session. Use it to see whether an installation finished. To look for the service's warning, go back to the service row or use Workbench Logs. An empty Activity page tells you nothing about the supervisor.

<a id="chapter-logs-daemon"></a>

### Ask lilac-logd directly

`lilac-logd` collects structured records for the desktop and command line. Try `lilac-logd --ctl /run/lilac/logd.sock stats` on a configured host. Compare `ping` for liveness and `query` for records. The control interface also accepts a data expression and a destructive `shutdown` operation. In the v0 line protocol check the reply ID and success field before interpreting a short page.

For the supervised `--serve` path check `--socket`, `--store-dir` (normally `/var/log/lilac`) and `--init-socket` (normally `/run/cl-init/control.sock`). `--no-init` and `--no-kmsg` remove separate inputs. A responding daemon with no kernel records can be correctly configured that way. Compare `lilac-ctl logs --source kernel --limit 10` with the service arguments. The [host daemon](#chapter-host-tools) submits its own records.

<a id="chapter-logs-filters"></a>

### Find the fault

On a configured desktop, [`open-workbench-logs`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/workbench/workbench-logs.lisp#L854) opens the [`Logs`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/workbench/workbench-logs.lisp#L859) mode of Workbench. Its table shows the newest records first. Here are two rows with times omitted.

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

### Under the hood

<a id="chapter-logs-stores"></a>

#### Two paths from one window

A [`service-log-line`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/protocol.lisp#L358) shows a level, a subsystem and a message. Try covering the message with your hand. Would the subsystem alone tell you which service produced the line? Now uncover it and look for the service name inside an error about a dependency. That can be a message **about** the service from an entirely different writer.

Follow [`svc-read-logs`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/protocol.lisp#L523) in [`generix/apps/service-manager/backends.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/backends.lisp). The systemd implementation consults the journal. The LILAC implementation requests up to 80 recent records from the supervisor and looks for the service name in the subsystem or message. **If none match, it can show the whole batch.** A line beneath a service's name can concern an unrelated program. The supervisor keeps a bounded in-memory ring, by default 1,024 records, in [`lilac-init/lisp/log.lisp`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/lisp/log.lisp).

Follow [`svc-app-open-workbench-logs`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/service-manager.lisp#L919) in [`generix/apps/service-manager/service-manager.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/service-manager.lisp). It can pass the selected service along. The caller catches command errors and can still print **Opened Super-Workbench Logs**. Check the actual window. The Workbench route in [`generix/apps/workbench/workbench.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/workbench/workbench.lisp) selects a mode. Entering it refreshes the query with the existing filter state. Clear any previous investigation's filters before assuming the service name was applied.

In [`generix/apps/workbench/workbench-logs.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/workbench/workbench-logs.lisp), a background worker asks **lilac-logd** through `/run/lilac/logd.sock` by default. An offline indication can coexist with earlier rows still on screen.

In [`lilac-os/lisp/logd.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/logd.lisp), `%ingest-init-event` converts an ordinary supervisor log into a `:cl-init` record. It turns a service fault event into a `:service-event` error. A report and the event it describes can both appear. Count distinct incidents by correlating the service, time and fault details. Counting every red row can double the estimate. This feed also depends on what the daemon subscribed to. A per-user supervisor can have records outside the system feed.

To explain the third history, find `history-page` in [`generix/apps/epoch/views.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/views.lisp). Each row starts as a time, operation title and status from `world::*history*`. In [`generix/lisp/world-session.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/world-session.lisp), `announce` keeps at most 100 entries, including starts and completions. Closing Epoch leaves that list in the running Lisp image. It has no log daemon sequence number. Compare timestamps and actions across views before assuming two records describe the same event.

<a id="chapter-logs-tail"></a>

#### Where did the first five go?

**LIVE TAIL** polls roughly once a second while active. Imagine the last sequence number on screen is 42. Between polls, 205 records arrive and all pass the filters. Their numbers run from 43 through 247.

The next request asks for entries strictly after 42, with a limit of 200. In [`lilac-os/lisp/log-store.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/log-store.lisp), `query-log-store` takes the newest matching entries and returns them in chronological order. The answer begins at **48** and ends at **247**. The Workbench remembers 247 for the next request. Entries 43 through 47 never crossed the screen. The Handbook's [offline exercise](#chapter-lilac-ctl-offline) checks this arithmetic against the real store.

A second limit applies after the reply. Workbench keeps up to 400 rows by default and reverses them for display. It can send a recognized subsystem keyword to the daemon. For a name handled as a plain string it filters the returned rows locally. An older match can fall outside the batch before the client checks the name.

Watch the total in the connection badge while a filter is active. New entries can raise that total even when no rows match. An empty reply can also clear an offline warning or apply a lower row limit. If nothing changes, **LIVE TAIL** keeps polling without laying out the window again. A full refresh with no matches clears the table.

### System design

The supervisor needs recent context even during early startup. A separate log daemon can combine sources and retain more history on disk. The default store keeps 2,048 recent entries in memory and rotates files under `/var/log/lilac`. For the last ten matches, the daemon walks backward from the newest entry and stops at the tenth match. A selective filter can take it into older files. It still returns the results oldest first.

When a line goes missing, reconstruct the path in order. Which supervisor observed it? Did the daemon ingest it? Did it survive retention and the query limit? Did the interface filter it out? A gap in a filtered view alone settles none of those questions. Next we'll work out [which program receives a request](#chapter-lilac-ctl) when you use the command line.

[Back to contents](#contents)

---

<a id="chapter-lilac-ctl"></a>

## 06 · Who answers lilac-ctl?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc lilac-os@80b7f3f lilac-init@a2d78a9. This preview uses different or uncommitted sources.

`lilac-ctl` routes service requests to cl-init, log queries to lilac-logd and host operations to lilac-hostd. Start with `--help` or `--sexp status`. The installed poweroff, reboot, halt and shutdown links can request real power changes. Use the client by its own name for inspection.

A missing service can be harder to diagnose than a failed one. Imagine that a report from a LILAC machine shows a working audio session, yet the list from `lilac-ctl services` has no WirePlumber. Before deciding the installation is broken, ask which list you read.

<a id="chapter-lilac-ctl-families"></a>

### Choose a command family

- Follow [Service Manager](#chapter-services) for `services` and `service inspect NAME`, [Service manifests](#chapter-service-manifests) for `import-unit` and `reload`, [Recovery decisions](#chapter-recovery) for `faults` and `fault resolve`, and [Following a log record](#chapter-logs) for `logs` and `log-submit`.
- Follow [Host daemon](#chapter-host-tools) for `providers`, `mounts`, `net`, `audio` and `power`, [Login helpers](#chapter-login-helpers) for `auth`, `do`, `session` and `greeter`, and [Guest definitions](#chapter-guests) for guest planning.
- Follow [The missing edit](#chapter-next-login) for `world`, [Reading a generation](#chapter-generations) for the older `gen` slot interface, [Packages and releases](#chapter-packages) for `pkg`, [Install and boot files](#chapter-install-hooks) for `os` and [Transfer](#chapter-transfer) for the administrator's `replica` entry. The latter dispatches before the normal global option parser.

<a id="chapter-lilac-ctl-options"></a>

#### Read the options by destination

- **Supervisor.** `service inspect NAME` reads one service. `start`, `stop` and `restart` change its lifetime. For `reload`, compare `--path FILE` and `--dir DIR` with the active manifest and drop-ins. For `import-unit UNIT`, check `--name SLUG`, `--instance STR` and `--dropin-dir DIR` in the preview. `--enable` requests autostart. Review the destination with `--out PATH` before using `--write`. A later `--reload` affects the running supervisor.
- **Logs.** Narrow `logs` with `--source`, `--level`, `--subsystem` and `--contains` before raising `--limit`. `log-submit LEVEL SUBSYSTEM MESSAGE` adds a record. Check the target socket first.
- **Desktop.** `world save --base BASE --id ID --description TEXT` names two generations. Only the base identifies the starting point. For publication, `world publish ID --channel CH` accepts `--registry NAME`, `--registries-config FILE` and `--signing-key FILE`. `--no-latest` leaves the channel default alone. It still publishes.
- **System slots.** In the older `gen` interface compare `remote-list` with `pull SLOT --plan` for the selected slot, registry, architecture and channel. `--allow-abi-mismatch` and `--unsigned` can hide reasons to refuse an install. Prefer compatible signed inputs. Activation options include `--grace` and `--max-failures`. `--no-trial` skips probation. For registry `gc`, review `--keep` and `--grace` in the dry run before considering `--apply`.
- **OS.** `os create ID` accepts `--source`, `--description` and `--pinned`. `os activate ID` changes the next boot. Check `--max-boots` and avoid `--no-trial` while investigating. Check the running system before `confirm`. Inspect the fallback before `rollback`, `delete` or `prune --keep N`.
- **Local swap.** [Compare live swap with the next boot](#chapter-install-hooks-swap) using `swap status`. This family runs locally with administrator access. It rejects `--user` and socket overrides. The one-shot boot service uses `swap activate` to honor an earlier opt-in.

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

On the hardware image look in [`lilac-os/image/hardware/mkosi.extra/etc/skel/.config/lilac/services.d/40-wireplumber.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/image/hardware/mkosi.extra/etc/skel/.config/lilac/services.d/40-wireplumber.lisp). This is a template for a new home directory. It gives WirePlumber two dependencies, `:pipewire` and `:dbus-session`. An existing account's files can differ. In [`lilac-os/lisp/hostd-session.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/hostd-session.lisp), follow the launch of `cl-init --serve`. Its arguments point into the user's home at `.config/lilac/services.lisp` and `.config/lilac/services.d/`.

If WirePlumber were missing from the second list too, check whether the request reached that supervisor at all. A connection failure leaves the list unknown. A successful list with no matching row raises a different question about what definitions that instance loaded. A row marked waiting points you toward [startup dependencies](#chapter-pid1).

<a id="chapter-lilac-ctl-sleep"></a>

### Why did closing the lid do nothing?

Save your work and keep the lid open. These queries leave the machine awake.

```sh
lilac-ctl power status --sexp
lilac-ctl power policy
lilac-ctl power inhibitors
lilac-ctl services
```

Find `:targets` under `:sleep-capabilities` in the [`lilac-ctl power status`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/ctl.lisp#L757) reply. If you see `:mem`, compare `:lid-battery` with `:lid-ac` in [`lilac-ctl power policy`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/ctl.lisp#L804). Both start at `:ignore`. Check `:ac-online-p` as well. Unknown power, an active external display or a missing lid switch can explain why the laptop stayed awake. An inhibitor can also block the transition. Leave other people's inhibitors alone.

Look for **lilac-power-input** in the service list. A running reader needs a kernel input device advertising `SW_LID`. The Classic Reform 2 keyboard can advertise power and sleep buttons without any lid switch. Both use the button setting. A missing battery reading on this model warrants a check for the `reform2_lpc` kernel driver. See [the battery gauge](DESKTOP.md#chapter-front-panel-battery).

To enable lid sleep on battery, first record your policy, make sure you know how to wake the machine and set a [`lock-passphrase`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/session.lisp#L628). As root or an authenticated wheel member, run `lilac-ctl power policy set lid-battery mem`. Restore your previous value to undo it, usually `lilac-ctl power policy set lid-battery ignore`. A change applies to future events. Avoid sending test events on a working machine because they can put it to sleep.

### Under the hood

<a id="chapter-lilac-ctl-parse"></a>

#### Stop before the socket

Time `lilac-ctl --help` to include the cost of starting the client without waiting for a supervisor. The `build-ctl` target in [`lilac-os/Makefile`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/Makefile) saves an uncompressed Lisp core. It uses more space on disk and avoids decompressing the core on each invocation. The long-running daemons have their own build targets.

Read `parse-ctl-args` in [`lilac-os/lisp/ctl.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/ctl.lisp). The parser can turn arguments into data without sending anything. Here's a sample input to that function and part of the result.

```lisp
("--user" "--init-sock" "/example/user.sock" "--sexp"
 "service" "inspect" "wireplumber")

(:init-sock "/example/user.sock" :sexp t
 :command :service :subcommand :inspect :name :wireplumber)
```

The explicit socket wins. Without it the system default is `/run/cl-init/control.sock`. The user option normally uses `$XDG_RUNTIME_DIR/cl-init.sock`. If the helper can't supply a path, the parser falls back to `cl-init.sock` in the runtime directory for UID `1000`. On a shared machine, compare that assumption with `id -u` before treating a reply as yours. The `--sexp` option requests a Lisp-readable reply.

Put global options first. Swapping `--user services` to `services --user` produces a parser error. No permission change can make that input valid. You can use the parser to check a desktop client, too. Suppose [Service Manager](#chapter-services) has picked the user supervisor. The direct connection breaks during a refresh. In [`generix/apps/service-manager/backends.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/service-manager/backends.lisp), `%lilac-cli-args-for-op` can rebuild the service listing as `--init-sock PATH --sexp services`. The socket is the one Service Manager chose. The switch for Lisp output tells the CLI to return a list the desktop can read. An empty list is a valid reply.

Try three other cases on paper. The same fallback can list `faults` and `gen list desktop`. It won't retry a restart. A missing reply can mean the first restart succeeded and only the acknowledgment got lost. Check the service's state and PID before deciding whether to act again. Logs have their own reason to stay off this fallback, which the next example exposes.

<a id="chapter-lilac-ctl-route"></a>

#### Predict the destination

In [`lilac-os/lisp/backends/system.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/backends/system.lisp) the client routes operations to different providers.

- `services`, `faults` and `gen list` ask **cl-init** about services, decisions and generation slots.
- `world status` and `os list` ask **lilac-hostd** about the desktop selection and OS generations. The host daemon has its own `--hostd-sock` option.
- `logs --limit 20` tries **lilac-logd**. On a connection error the simple listing can fall back to recent supervisor records. A richer query like `logs --level warn --contains lock` requires the log daemon. It has a separate `--logd-sock` option.

Now predict what changes for `--user logs --limit 20`. Only the init destination changes. A responding log daemon can return the same records either way. If the simple listing succeeds and the filtered query cannot connect, check whether the first answer came from the fallback. That also explains how [Workbench Logs](#chapter-logs) can be offline while a command still returns lines.

<a id="chapter-lilac-ctl-lid-decision"></a>

#### Predict a lid decision

In a Lisp session with CL-LBLM loaded, try the same policy with three different power readings. Predict which reading permits sleep. This calls a pure decision function.

```lisp
(loop for source in '(t nil :unknown)
      collect (cl-lblm:power-policy-action
               '(:lid-ac :ignore :lid-battery :mem) :lid-close source))
```

Expect `(:ignore :mem :ignore)`. The provider in [`lilac-os/lisp/hostd-power-audio.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/hostd-power-audio.lisp) samples the power source. Follow `:power-event` in [`lilac-os/lisp/hostd.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/hostd.lisp) to see the additional display, inhibitor and session lock checks. The supervised reader runs `lilac-hostd --power-input` in a separate process and sends edges over the host socket. It never writes a kernel sleep state.

<a id="chapter-lilac-ctl-names"></a>

#### What is the next word allowed to mean?

Find [`cl-init --ctl SOCKET logs`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/lisp/main.lisp#L243) in the Handbook index. `SOCKET` stands for a path, and this name belongs to the supervisor program itself. In [`lilac-init/lisp/main.lisp`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/lisp/main.lisp) the shortcut expands to `:recent-logs` with a limit of 50. Compare [`cl-init --ctl SOCKET list`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/lisp/main.lisp#L241). It becomes `:list-services`. The shortcut parser even accepts [`cl-init --ctl SOCKET generations`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/lisp/main.lisp#L244) although the nearby usage line omits it. The list of shortcuts describes the parser. Permission to use the resulting request is a separate decision.

Now find [`lilac-ctl world save`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-commands.lisp#L10). Suppose the active desktop is `gen-010` and someone has named a child `gen-011`. Does `--id gen-011` tell the builder where to start? Read `*world-commands*` in [`lilac-os/lisp/world-commands.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-commands.lisp). It accepts both `--id` and `--base`. Follow `%ctl-execute-world` into `save-desktop-world` in [`lilac-os/lisp/world-client.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-client.lisp). The ID names the **child**. The base names the **parent**. Leaving out the base can select a [different login](#chapter-generations-route).

You can check the spelling of [`lilac-ctl world discard`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-commands.lisp#L9) and [`lilac-ctl world publish`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-commands.lisp#L18) without making either request. The grammar lists permitted options. The code below it separately requires an explicit confirmation for the first operation and a channel for the second. The offline tests check these refusals. Avoid using a live write to discover the grammar.

<a id="chapter-lilac-ctl-offline"></a>

#### Run the offline cases

With trusted sibling checkouts of lilac-os and lilac-init and their Common Lisp dependencies installed, run this from the Handbook root. Set `LILAC_OS_DIR` and `LILAC_INIT_DIR` to use other checkout paths.

```sh
sbcl --noinform --no-sysinit --no-userinit --script tests/system-offline.lisp
```

The script loads the source systems, parses the sample arguments and checks the policy decisions below. It exercises log queries in a disposable directory under `build/` and simulates recovery selections and service failures. Look for a final `[PASS]` line. It never starts the supervisor loop or calls a daemon. The service manifest in the test even names an imaginary executable.

### System design

<a id="chapter-lilac-ctl-resume"></a>

#### Why is disk sleep missing?

A kernel may list `disk` under `:states` while leaving it out of `:targets`. Check `:resume-storage`. A ready configuration uses a dedicated GPT swap partition on the fixed root disk, an offset of zero pages and enough free swap to cover physical memory. Zram and files, including Btrfs swap files, cannot satisfy these checks.

The matching initrd in [`lilac-init/lisp/initrd.lisp`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/lisp/initrd.lisp) must process `lilac.resume=PARTUUID=<GUID>` **before** mounting a filesystem or choosing a Btrfs generation. It attempts to restore a saved image and hands off an activated swap partition on a clean boot. Changing a desktop alone won't install that initrd. Keep the storage trusted and never mount a hibernated system's filesystems elsewhere. Read the storage and recovery instructions in [`lilac-os/docs/hostd-protocol.md`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/docs/hostd-protocol.md) before planning a change.

<a id="chapter-lilac-ctl-permissions"></a>

#### Who can see, who can act?

A Unix socket has file permissions. A daemon can also ask the kernel who connected and apply its own rules. Look at [`lilac-init/lisp/socket.lisp`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/lisp/socket.lisp). PID 1 sets its control socket to mode `0666` for local inspection. A separate supervisor uses `0600`. In [`lilac-init/lisp/protocol.lisp`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/lisp/protocol.lisp), listing services and faults is read-only. Changing service state requires root or the supervisor's effective user ID on this transport. The same person can own the session supervisor and have only inspection rights on PID 1.

The host daemon evaluates its own rules in order, with a default denial in [`lilac-os/lisp/policy.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/policy.lisp). Take the shipped hardware example in [`lilac-os/image/hardware/mkosi.extra/etc/lilac/policy.sexp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/image/hardware/mkosi.extra/etc/lilac/policy.sexp). A sample peer in group `seat` can read World status and the OS list, yet receives a denial for OS rollback. A second peer in `wheel` gets a requirement to authenticate for that operation. Neither result confers any rights on the init socket.

When reporting a failure, include the parsed operation, destination, user scope and stage that failed. “Cannot connect”, “unknown service” and “permission denied” now give another person three different places to start.

[Back to contents](#contents)

---

<a id="chapter-host-tools"></a>

## 07 · Who can put the machine to sleep?

> **Needs review.** Last checked against no recorded version. This preview uses different or uncommitted sources.

`lilac-hostd` runs the host services that need privileges. It checks who made the request, applies policy and calls a provider. Start with these observations if a lid close did nothing. They leave the machine awake.

```sh
lilac-ctl providers
lilac-ctl power status
lilac-ctl power policy
lilac-ctl power inhibitors
```

If the first request fails, check `lilac-ctl service inspect lilac-hostd` and [Following a log record](#chapter-logs). A responding daemon may lack the provider. A policy can ignore the lid on AC while allowing sleep on battery. A client may have reserved time to finish a write. Wait for that job or ask its owner. Repeating a sleep request after a lost reply could suspend a newly awakened machine.

A policy needs an event. Use `lilac-ctl service inspect lilac-power-input` to check the supervised reader. In the graphical profiles it runs [`lilac-hostd`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/hostd.lisp#L1697) in `--power-input` mode. Starting a second copy can duplicate requests. See [lid settings and undo](#chapter-lilac-ctl-sleep) and [how the panel reads a missing gauge](DESKTOP.md#chapter-front-panel-battery).

<a id="chapter-host-tools-providers"></a>

### Which interface?

- Use [lilac-ctl](#chapter-lilac-ctl) with global `--hostd-sock PATH` for an alternate daemon. `net status`, `links`, `routes` and `dns` inspect networking. Changes include `up IFACE`, `down IFACE`, `dhcp IFACE` and `set-dns IP ... --search DOMAIN`. Record the previous resolver and route first. Dropping your only remote connection can prevent recovery.
- `audio status` identifies the nodes for `volume ID VALUE`, `mute ID on|off|toggle` and `default ID`. Save the old values. Sending an explicit state twice differs from toggling twice. Refresh the IDs after reconnecting hardware.
- `power backlight PERCENT [--device DEV]` and `power profile power-saver|balanced|performance` change hardware state. For sleep the grammar accepts `suspend --state mem|s2idle|deep|freeze|disk|hybrid-sleep`, with shortcuts including `hibernate`. Hardware support varies. Check the active session and lock readiness before considering sleep.
- `power inhibit REASON --seconds N` returns an ID for `power release ID`. The CLI accepts 1 through 86400 seconds. Reservations disappear on daemon restart. The separate authorization for `--force` concerns application inhibitors. Protected host operations still block sleep.

### Under the hood

<a id="chapter-host-tools-provider"></a>

#### Predict the first socket

Compare `(cl-lblm:parse-ctl-args '("power" "inhibitors"))` with the same arguments prefixed by `"--user"` in a development image with cl-lblm loaded. Both parse as power commands. Trace `suspend-os` in [`lilac-os/lisp/backends/system.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/backends/system.lisp) to the host client. The user switch selects a different init socket. It cannot turn an unprivileged process into a host administrator.

For the direct client, `lilac-hostd --ctl /run/lilac/hostd.sock ping` tests the control channel. Compare `providers`, `links`, `routes`, `dns`, `status`, `snapshots`, `power`, `audio` and `sessions`. Keep `shutdown` out of probes. The daemon's private `--epoch-job` entry belongs to its worker.

<a id="chapter-host-tools-options"></a>

#### Read the service definition

The `--serve` path uses `--socket` for the listening address. Compare `--sys-net-dir`, `--resolv-conf` and `--network-config` with the normal Linux interfaces, `/etc/resolv.conf` and `/etc/lilac/network.sexp`. `--no-auto-dhcp` disables automatic configuration and `--dhcp-timeout` takes seconds. Check `--os-generations-dir` against `/var/lib/lilac/os-generations`.

`--session-config`, `--policy`, `--auth-helper`, `--pam-service`, `--spawn-helper` and `--logd-socket` connect [login](#chapter-login-helpers), authorization, [process launch](#chapter-boot-helpers) and logging. Look for `/etc/lilac/session.sexp`, `/etc/lilac/policy.sexp` and `/etc/lilac/power.sexp`. The last stores event policy. Editing an event action cannot grant the caller permission to perform it.

### System design

The hostd v0 protocol uses one UTF-8 data expression per line over a Unix socket. For example, a client sends `(:id 1 :op :net-links :args nil)`. Match the ID and inspect `:ok` before using `:result`. The 64 KiB request cap, restricted reader and peer checks serve different purposes. A well-formed request can still be denied. See [`lilac-os/docs/hostd-protocol.md`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/docs/hostd-protocol.md) and compare the dispatch in [`lilac-os/lisp/hostd.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/hostd.lisp).

For a new sleep mode follow the parser, provider and inhibition checks through [`lilac-os/lisp/hostd-power-audio.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/hostd-power-audio.lisp). Check the event source too. A desktop menu, lid event and command line should agree on hard blockers. Keep the [supervisor](#chapter-pid1) responsible for process lifetime. Routing sleep through the supervisor's shutdown sequence risks tearing down the session the caller wanted to resume.

[Back to contents](#contents)

---

<a id="chapter-next-login"></a>

## 08 · Which fork made this desktop?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc lilac-os@80b7f3f. This preview uses different or uncommitted sources.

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

Here's the report from [`lilac-ctl world status`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-commands.lisp#L4) in our example.

```text
Running:     gen-010  [clean]
Next login:  gen-011
Known good:  gen-011   Trial: -   Failures: 0
```

At B, [Generix Epoch](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/epoch.lisp#L201) shows **RUNNING DESKTOP** `gen-011` and **Host reports gen-010** underneath. The [Listener in front of you](#chapter-login-report) reports `gen-011` too. The host found A first when it looked through this account's live sessions. A refresh needn't change either answer.

If you already have working copies on a managed desktop, you can follow along with your own IDs. Open [Epoch](#chapter-generations-status) and stay on **Local**. There's no need to create a fork, run Reload or build anything.

1. Under **Working copies** choose `gen-010`. Find **Save World…**. Look for **Reload** next to **Source list**. In our example it's missing. The Inspector says “This fork belongs to a different base.”
2. Choose `gen-011`. Expect **Reload** and **LIVE DEFINITIONS**. Reload changes the Lisp program you're using at B. Only the fork for B's build gets those controls.
3. Choose `gen-009`. Read its path and compare it with the file you edited. **Save World…** opens a review. Look for “Build a new private child of gen-009” and check the directory again. Choose **Cancel**.

This last check gives you something useful to ask for before anyone starts a build. Have them read back the proposed parent and confirm the relative path of the changed file in that tree. If two copies are open, the filename alone can look right in both.

<a id="chapter-next-login-parent"></a>

### Inspect the result

Select `gen-012` under **Installed desktops** and look for **Parent** in the Inspector. Here's the same investigation using [`lilac-ctl world list`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-commands.lisp#L5). Which login does the star mark?

```text
MARK  ID       SCOPE   STATE                  OVERLAY  ORIGIN    OS AT SAVE  DESCRIPTION
      gen-009  system  available              clean    verified  -           Old release
*     gen-010  system  running                clean    verified  -           First login
>     gen-011  system  next-login,known-good  clean    verified  -           Current default
      gen-012  user    available              clean    local     os-004      Saved from gen-010
```

The star marks the running desktop in the host report. The arrow marks the next login. The description suggests A’s base. Check the recorded parent before relying on it. Given our one edited file, this child missed the fix. Keep the working copy of `gen-009` and leave the login choice alone. Switching to the child to test the key would put the wrong build on trial.

For a longer report, [`lilac-ctl world epoch`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-commands.lisp#L12) takes a desktop ID immediately after `epoch`. With `gen-012` the first line reads `Desktop gen-012  Origin local  Parent gen-010`. Giving the ID matters. Without it, this inquiry could describe the parent itself.

Now cover **DESCRIPTION**. Could you reconstruct both logins from **STATE**? The host lists one running desktop for the account. It can’t tell you which terminal issued the save.

### Under the hood

<a id="chapter-next-login-predict"></a>

#### Three ways to get the same answer

Rewind the case to the moment before anyone built `gen-012`. Consider three independent requests. Start each with the same installed IDs. Predict the parent and child for each.

1. Someone in B's terminal uses [`lilac-ctl world save`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-commands.lisp#L10) with no options.
2. In B, someone invokes the direct desktop command [`save-world`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/world-session.lisp#L148).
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

The inventory stayed the same. In [`lilac-os/lisp/world-client.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-client.lisp), `%world-base` prefers an explicit base. Failing that, the host's running ID wins even over the generation in the terminal's environment. Meanwhile `%next-world-id` looks for the highest generation number in the inventory and adds one. The plain save reply prints only that second column. You can't use it to distinguish these requests. These are alternatives. After the first successful installation a fresh inventory includes `gen-012`.

With SBCL and a trusted sibling checkout of LILAC OS, run this from the Handbook root. Set `LILAC_OS_DIR` if the checkout lives elsewhere.

```sh
sbcl --noinform --no-sysinit --no-userinit --script tests/next-login.lisp
```

The test uses invented records and the real report printer. It also tries giving the first request a child name, `custom`. Predict which column changes. Adding a bare name instead of the `--id` option fails in the parser. No request goes to a host.

<a id="chapter-next-login-labels"></a>

#### Why the labels disagree

Follow `%session-user-world` in [`lilac-os/lisp/hostd-session.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/hostd-session.lisp). A locked desktop can qualify. Hash table traversal decides which match comes first. The order in which you logged in gives no guarantee.

Compare `row-state` in [`generix/apps/epoch/model.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/model.lisp) with `%ctl-print-world` in [`lilac-os/lisp/world-commands.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-commands.lisp). Epoch's installed rows show **Host report** for 010 and **This session** for 011. The CLI combines states. The test moves the running flag from 010 to 011 in a copy of the rows. The running label moves with it. The known good label stays on 011. When that row is also running, the list suppresses the next login label. Check status to confirm the choice.

In [`generix/apps/epoch/views.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/views.lisp) the top tile and the working copy Inspector now agree about which desktop is in front of you. Follow [running](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/model.lisp#L79) and [`fork-info`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/views.lisp#L669). Both consult the packaged image. The second uses that ID to decide whether to offer **Reload**.

For a regression check, use only a disposable [LIVE review](DESKTOP.md#chapter-world-review) of your own in B. Choose **Back to working copy**. You should land on B's fork, 011. The proposal stays open and can still block a save. Reopen **Review LIVE definition…** on 011 and choose **Keep transient** to clear your test proposal without recording it. The evaluation itself remains live. Leave an existing review to its author.

Older builds could show 010 as **Current session** and return you to that fork after recording source in 011. The next save could build a perfectly good child of the wrong desktop. In [`generix/tests/test-epoch.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/tests/test-epoch.lisp), `two-login-test` follows the buttons built by [`live-review`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/views.lisp#L638), then checks the proposed parent in the Save World review without ever starting a build.

### System design

<a id="chapter-next-login-proof"></a>

#### Could a wrong choice pass every check?

Yes. In [`generix/lisp/world-session.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/world-session.lisp), the direct command checks this image's fork and sends its base. In [`generix/apps/epoch/operations.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/operations.lisp), [`save-fork`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/operations.lisp#L265) checks the chosen working directory and sends that fork's ID. A separate terminal can ask for a build without going through either editor check.

Suppose the terminal picked 010. The client requests a frozen copy for 010. If its ID and parent digest match, the builder can truthfully record 010. In [`lilac-os/lisp/world-provenance.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-provenance.lisp), `world-manifest-metadata` compares the build's ancestry with the delivery record. The offline test changes the parent alone in one record, then the digest alone. Both disagreements fail. Two records agreeing on 010 pass that comparison.

In [`lilac-os/lisp/world-storage.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-storage.lisp), the host also checks a local child's parent digest against the installed parent. The offline exercise stops short of that filesystem check. Even an exact match identifies the starting build. It says nothing about a particular edit in a writable directory.

For a second way to get a correct ID and the wrong contents, [build three trees from the same plan](#chapter-builder-capture). One reader has no Handbook. The other two disagree about the edition.

If the recorded parent **does** match your intention, check which edits reached disk before the freeze. Compare the editor's path with the reviewed path. At B, [`working-root`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/world.lisp#L93) follows B's own fork, so it won't locate your 009 edit. Look for a later [journal definition](DESKTOP.md#chapter-world-precedence) too. For the person doing the next build, ask for the parent, child and a check of the changed behavior in that child. Each answers a different question.

[Back to contents](#contents)

---

<a id="chapter-pid1"></a>

## 09 · Why the greeter is waiting

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc lilac-os@80b7f3f lilac-init@a2d78a9. This preview uses different or uncommitted sources.

Imagine receiving these four service states from a machine that hasn't reached its login screen. Which service would you investigate first?

```text
greeter       waiting
lilac-hostd   running
seatd         starting
lilac-logd    failed
```

The log daemon has the most alarming status. The better lead for the missing greeter is **seatd**. We can explain why using the desktop virtual machine's shipped service declarations. Other images can have different sets of services.

<a id="chapter-pid1-program"></a>

### Which cl-init is this?

`cl-init` is the executable built by lilac-init. PID 1 takes the boot path and can enter initrd mode. Another invocation can check definitions with `--dry-run`, start a supervisor with `--serve` or send `--ctl SOCKET EXPR`. Use `cl-init --ctl /run/cl-init/control.sock ping` for the system instance. The user instance normally listens at `$XDG_RUNTIME_DIR/cl-init.sock`.

Compare `--manifest FILE` and `--manifest-dir DIR` with `/etc/lilac/services.lisp` and the configured service directory. `--socket PATH`, `--control-dev DEV`, `--console` and `--generations-root DIR` select local resources. In the v0 protocol a shortcut such as `list` sends a request with an ID, operation and arguments. Check the matching reply before assuming a process started. Follow [Boot helpers](#chapter-boot-helpers) for the difference between launching and reporting ready.

<a id="chapter-pid1-graph"></a>

### Draw the path to login

Open [`lilac-os/image/desktop/mkosi.extra/etc/lilac/services.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/image/desktop/mkosi.extra/etc/lilac/services.lisp). A **manifest** is a set of declarations describing how to start programs, what they need and what to do when they exit. Find the entry named `:greeter`. Put a finger on `:dependencies` and trace each name backward.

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

The Linux process with ID 1 has special duties. It has to get the machine far enough to run ordinary services and collect the exit status of orphaned processes it inherits. On this image those duties belong to **cl-init**, a Lisp program. In [`lilac-init/lisp/main.lisp`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/lisp/main.lisp), `%boot-pid1` sets up early mounts, reads startup options and prepares the supervisor. The supervisor also has a smaller role available to a [user session](#chapter-lilac-ctl-scope).

In [`lilac-init/lisp/service.lisp`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/lisp/service.lisp), `resolve-start-order` first collects all the named targets, their hard dependencies and registered wants. Then it orders that set, detecting cycles. A third kind of relationship, `:after`, affects order only when both services are already in the set. If you replace a hard dependency with an ordering hint in your drawing, you lose both the guarantee of including the other program and the readiness check.

Startup remains an ongoing decision. Read `supervisor-step` in [`lilac-init/lisp/supervisor.lisp`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/lisp/supervisor.lisp). One pass handles pending signals, control requests and device events, reaps orphans when configured and checks the services. That last step can let a waiting service run, recognize a timeout or notice a scheduled retry is due. The machine can still answer an inspection request while a program takes seconds to become ready.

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

A supervisor separates the installed declaration from the current process and from the policy decision after a failure. For example, `reload-service-manifests` in [`lilac-init/lisp/manifest.lisp`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/lisp/manifest.lisp) adds new definitions and updates stopped services with no live PID. It skips active ones. Editing a file and reloading declarations can leave a running instance entirely unchanged.

A further decision comes before ordinary backoff. A service with a trial generation can exhaust its trial budget and fall back to a known version. That's a different counter from the three retries above. The desktop and boot environment have their own tests for success. We'll use [three recovery decisions](#chapter-recovery) to work out which one could actually help.

[Back to contents](#contents)

---

<a id="chapter-boot-helpers"></a>

## 10 · From the first root to a ready service

> **Needs review.** Last checked against no recorded version. This preview uses different or uncommitted sources.

`lilac-switch-root` hands PID 1 to the installed system. `lilac-spawn` prepares an individual child process. Neither is a service to restart. If a service has a PID but its dependents keep waiting, inspect that service and its readiness setting before investigating the boot disk.

```sh
lilac-ctl services
lilac-ctl faults
lilac-ctl logs --limit 20
```

When no installed supervisor ever appeared, use the boot console and a known working entry. Compare the root selection and initrd with [Install and boot files](#chapter-install-hooks). When one child fails repeatedly, return to [the manifest](#chapter-service-manifests) and [Recovery decisions](#chapter-recovery). Save any local override before reversing it.

### Under the hood

<a id="chapter-boot-helpers-ready"></a>

#### Change one launch argument

Predict what happens if a service with a notification contract inherits an old `LILAC_NOTIFY_FD` but no FIFO. Read [`lilac-init/c/lilac_spawn.c`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/c/lilac_spawn.c). The helper removes that variable. With `--notify-fifo PATH` it supplies descriptor 3. The daemon writes `ready` followed by a newline after initialization. Compare the binding and provider startup in [`lilac-os/lisp/hostd.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/hostd.lisp). A successful exec alone cannot satisfy this contract.

The helper takes options followed by `-- PROGRAM ARGS...`. `--cgroup DIR` joins the group before running the program. `--cgroup-optional` turns a join failure into a warning. `--setsid`, `--tty DEVICE` and `--null-stdin` control session and terminal setup. `--chdir DIR`, `--clear-env` and repeated `--env KEY=VALUE` shape the environment. `--user USER` and `--group GROUP` select credentials. Compare the effective UID and directory with the permissions on the intended socket.

<a id="chapter-boot-helpers-root"></a>

#### Find the earlier handoff

The builder in [`lilac-os/scripts/build-initrd.sh`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/scripts/build-initrd.sh) stages `/init`, `/etc/lilac/initrd-mode` and `/usr/local/libexec/lilac-switch-root` into `lilac-initrd.cpio.zst`. Its helper takes positional `NEWROOT INIT [ARGS...]`. Walk the refusal paths in [`lilac-init/c/lilac_switch_root.c`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/c/lilac_switch_root.c) on paper. PID 1, an old ramfs or tmpfs, a different mounted filesystem and an executable new init are prerequisites. A missing target init stops the handoff before the old files are removed.

The optional [hibernate restore](#chapter-lilac-ctl-resume) runs before the first filesystem mount. Even a temporary mount to select a Btrfs generation must wait. On a clean boot the initrd reports the activated swap partition in `/run/lilac-resume`. Follow the move of `/run` in the switch helper to see why the new host daemon can read that record.

### System design

The switch helper moves the early mounts, reclaims files on the old root and executes the real init in the new root. It cannot repair a missing storage driver. The installed [cl-init](#chapter-pid1) then owns reaping, service ordering and restart decisions. Both a supervised daemon and an authenticated desktop can use the spawn helper. Their owners supply different credentials, readiness contracts and terminal policies. Changing a default in this small C program can therefore affect both boot and [From login to desktop](#chapter-login).

[Back to contents](#contents)

---

<a id="chapter-recovery"></a>

## 11 · Which change would you undo?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc lilac-os@80b7f3f lilac-init@a2d78a9. This preview uses different or uncommitted sources.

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

Follow [`report-trial-ready`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/world-session.lisp#L73) into the host's session logic in [`lilac-os/lisp/hostd-session.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/hostd-session.lisp). An exit with code zero before readiness can count as a failed launch. The user got no usable desktop. An orderly exit with code zero after readiness can count as logout, leaving a short trial undecided. A caller can't keep an unready program alive indefinitely by replaying readiness messages from an old session.

In [`lilac-os/lisp/world-storage.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-storage.lisp), `%world-current-trial` checks the selected ID, trial ID and trial token. Why a token when the name already agrees? Imagine cancelling a trial, then trying the same generation again. A late exit from the first attempt has the right name but belongs to a different decision.

On success `%world-promote` moves the previous known good into `:previous-good` and makes the candidate known good. This changes how a rollback target is chosen. With a trial pending, the implicit target is the known good. After promotion it's normally the previous good, with the active generation's parent as a further fallback. An explicit target takes precedence. The target must pass launch checks, and an unhealthy entry needs a new trial before it can earn trust again.

<a id="chapter-recovery-stale"></a>

#### Why a review can expire

In [`generix/apps/epoch/operations.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/operations.lisp), [`choose-desktop`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/operations.lisp#L221) shows the intended running and next-login choices before submitting the change. A return from the desktop Inspector names the target ID explicitly. Suppose you leave a review open while the host promotes the running candidate. The fallback you read is now out of date.

While a desktop trial is pending, Epoch normally refreshes the local inventory about every five seconds. It holds off during a review. When you approve the review, the worker asks for fresh status. [`check-selection`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/operations.lisp#L215) compares active, trial, running, known good and OS snapshot with what you reviewed. A difference can stop the request with **The current selection changed**. Refresh and inspect the new fallback before deciding again. The comparison catches this race before submission. It doesn't lock the host ledger or replace the trial token checks. The Handbook's `tests/system-book.lisp` feeds two invented records through this comparison.

<a id="chapter-recovery-epoch"></a>

#### Does this OS point belong to this desktop?

An **epoch** report relates a desktop to the OS recorded when it was saved. Consider these fields from a hypothetical `lilac-ctl world epoch gen-011` inquiry and a local OS descriptor.

```lisp
(:os-snapshot "os-004" :os-restore-id "local")
(:id "os-004" :restore-id "local" :restore-subvol "@restore-points/os-004")
```

Read `%world-restore-point` in [`lilac-os/lisp/world-client.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-client.lisp). The sample matches. Now change the desktop's tag to `"elsewhere"`. The answer becomes `:different`, even though the names agree. Two machines could each have numbered a point 004. Remove the local descriptor instead and the point is `:missing`. Without a recorded tag the reference is `:untracked`. Without a recorded OS ID there's no reference at all.

Compare the app with the CLI. Select the desktop on **Epoch map** and read the link between the two halves. **Different restore identity** and **Restore point missing** explain two of the failures above. In [`generix/apps/epoch/views.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/views.lisp), when the link fails the OS tiles in the diagram can show the *running* OS. A visible restore point below the link can belong to that OS instead of the selected desktop's recorded base.

For **Recorded OS base**, click the link and choose **Inspect recorded point**. Check **Mode** and **Boot**. The point itself says **Never directly**. The CLI checks a recorded subvolume path. Epoch's [`restore-link`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/model.lisp#L116) also recognizes an explicitly missing subvolume, but it can report a match while the mode is **Unverified** or **Writable**. Look for **Read-only** before treating the point as sealed.

The host checks the property of the subvolume itself in [`lilac-os/lisp/epoch-inventory.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/epoch-inventory.lisp). When system approval is available, **Create recovery clone…** on a read-only point proposes a separate writable copy. Creating a clone and choosing a boot target are separate decisions. See [Transfer](#chapter-transfer) for the approval boundary.

A match identifies a recorded source. It doesn't switch roots, prove the current writable filesystem has identical contents or recreate changes to home. The installation layout explains why. In [`lilac-os/lisp/install.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/install.lisp), the initial Btrfs generation uses writable `@root` and a read-only baseline at `@snapshots/os-001`. Later generations created through [`lilac-os/lisp/hostd-providers.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/hostd-providers.lisp) can have a read-only `@restore-points/<id>` and a separate writable boot target at `@snapshots/<id>`. Live ext4 media lack those Btrfs points.

**Which password would work after a rollback?** The installer creates users before taking the baseline. A local recovery clone can bring back older accounts, password hashes and group memberships from the root. The separate home in [`lilac-os/lisp/install-spec.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/install-spec.lisp) can still hold today's files and SSH authorized keys. Verify a trusted login and recovery path before choosing that root. [Preparing a replica](#chapter-transfer) has a separate step for local account files in [`lilac-os/lisp/replica-storage.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/replica-storage.lisp).

### System design

<a id="chapter-recovery-boot"></a>

#### One more counter

The early userspace program in [`lilac-init/lisp/initrd.lisp`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/lisp/initrd.lisp) must choose a root before any desktop can report readiness. The [offline exercise](#chapter-lilac-ctl-offline) calls `resolve-os-generation-boot` three times on invented descriptors, carrying the returned state forward. Both candidate paths are available and nothing confirms the trial between calls.

```text
Active os-005    Known good os-004    Trial os-005    Maximum trial boots 2

choice 1     os-005
choice 2     os-005
choice 3     os-004     os-005 marked unhealthy, trial cleared
```

The test models the provider's two-boot default. It never mounts a filesystem. Change the maximum to one on paper. The second choice now falls back to `os-004`. That's the path taken when an administrator approves **Try on next boot…** through Epoch. In [`lilac-os/lisp/epoch-approval.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/epoch-approval.lisp) the `:os-activate` operation supplies `:max-trial-boots 1`. After booting a trial, **Keep this OS…** requests confirmation of that running root.

Look for `Failed persisting OS generation state` in [`lilac-init/lisp/initrd.lisp`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/lisp/initrd.lisp). Early boot can log that warning and still mount the selected root. If the counter didn't reach disk, the next boot can repeat the candidate. Check both the running and selected OS before relying on an automatic fallback.

The [service retry count](#chapter-pid1-budget) in [`lilac-init/lisp/supervisor.lisp`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/lisp/supervisor.lisp) and the desktop's readiness timer play no part in it.

There is still a connection between the two selections. A different root can change native libraries such as glibc or wlroots. At login, `%world-login-selection` rechecks desktop integrity and binary compatibility. If the selected desktop fails, it can look for a usable known good, previous good and, for a personal choice, the system known good. If none passes it reports a failure. The incompatible generation can remain available for inspection.

That's why a useful recovery report ends with two observations. Which OS actually supplied the libraries? Which desktop actually started with them? Compare those with the original report before attributing a remaining problem to the recovered code.

[Back to contents](#contents)

---

<a id="chapter-install-hooks"></a>

## 12 · What can I recover after a kernel upgrade?

> **Needs review.** Last checked against no recorded version. This preview uses different or uncommitted sources.

`lilac-pre-upgrade-snapshot` saves a Btrfs root before a package transaction. `lilac-sync-kernel` updates the EFI system partition after kernel changes. Start with `lilac-install --print-default-spec` for an installation plan. A saved root and a bootable kernel are separate recovery choices.

<a id="chapter-install-hooks-plan"></a>

### Inspect the plan

On hardware with the pacman hooks, start with read-only checks.

```sh
lilac-ctl os list
lilac-pre-upgrade-snapshot --dry-run
lilac-sync-kernel --dry-run
```

Check for a skip message. A successful exit can mean no action was needed. If the new kernel fails before [the root handoff](#chapter-boot-helpers), compare the previous boot entry with the available kernel and modules. If the machine reaches a login but a service broke, inspect [Following a log record](#chapter-logs) and the OS ledger. Keep a working boot option until both paths have been tested.

<a id="chapter-install-hooks-install"></a>

#### When starting from an empty disk

`lilac-install --print-default-spec` prints input for review. `--disk DEV`, `--hostname NAME` and `--profile minimal|desktop|hardware` customize it. Save a copy and use `lilac-install --plan FILE` to check the proposed partitions, mount points and target against the actual machine. Stop there for this exercise.

`--apply FILE` requires `--yes-wipe-target`. It can erase the disk. `--mount-root DIR` changes the staging mount point. It does not redirect writes away from the selected device. A snapshot on the disk being wiped cannot serve as its backup. Review [`lilac-os/lisp/install-spec.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/install-spec.lisp) and [`lilac-os/lisp/install.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/install.lisp) before provisioning.

<a id="chapter-install-hooks-swap"></a>

#### Where did swap go after reboot?

Suppose you staged a host trial, added a local swap service and then rebooted. The next root already existed when you edited `/etc/lilac/services.d/`. That edit stayed on the outgoing root. Check **Running OS** and **Next boot** in [Generix Epoch](DESKTOP.md#chapter-epoch). Read `/proc/swaps` to see what the kernel is using now.

On a host with the `lilac-local-swap` service, a local administrator can inspect both the running state and the shared boot choice.

```sh
doas lilac-ctl swap status
```

The controls apply to one existing file, `/var/lib/lilac/local-swap/swapfile`. The administrator must first prepare that file for swap. Its directory must be a dedicated root-owned Btrfs subvolume with mode 0700 on the separate LILAC volume. The file must be root-owned with mode 0600 and a single link. Check the storage policy before opting in. On an unencrypted volume, paged memory can reach disk in plain text.

- [`lilac-ctl swap enable`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/ctl.lisp#L1392) activates the area and records the boot choice after success. If a local service already activated the same file, check that both fields are true before retiring that service on this root.
- [`lilac-ctl swap disable`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/ctl.lisp#L1392) clears the boot choice. Live swap stays available until shutdown. After a convenient reboot, check for other activation mechanisms. Older roots can still have their own services.
- [`lilac-ctl swap activate`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/ctl.lisp#L1392) applies the saved choice once. A stopped service can indicate a successful exit. Use [`lilac-ctl swap status`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/ctl.lisp#L1392) to check both fields again.

All four operations require local administrator access. They leave the size, contents of the swap header, zswap configuration and other swap areas under separate control. Older images without this service cannot use the shared setting.

### Under the hood

<a id="chapter-install-hooks-swap-choice"></a>

#### Predict the next boot

In [`lilac-os/lisp/local-swap.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/local-swap.lisp), compare the `:enable` and `:activate` branches of `%local-swap-apply`. Only the first can create `boot-enabled`. The marker lives beside the swap file. Predict the result of disabling swap after a host trial is staged. The current kernel can still report **active**, while the new root sees **disabled** when its service runs.

Compare [`lilac-os/image/hardware/mkosi.extra/etc/lilac/services.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/image/hardware/mkosi.extra/etc/lilac/services.lisp) and [`lilac-os/image/reform/etc/lilac/services.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/image/reform/etc/lilac/services.lisp). The hardware boot mounts the volume before starting services. The Reform waits for `:mount-local`. Neither login nor host confirmation depends on successful swap activation.

<a id="chapter-install-hooks-before"></a>

#### Predict a skipped snapshot

Read [`lilac-os/scripts/lilac-pre-upgrade-snapshot`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/scripts/lilac-pre-upgrade-snapshot). With `--root-fstype ext4 --dry-run` expect a skip even if hostd is present. On Btrfs it also checks the host socket and executable. `--hostd-sock PATH` changes the presence check. The later invocation uses `--ctl PATH` to select the client and does not forward that socket override.

`/etc/lilac/pre-snapshot.conf` accepts `KEEP`, `STRICT` and `SKIP`. The default retention is eight. `--keep 0` disables pruning. `--id SLUG` overrides the UTC-based name. `--read-targets` takes package names on stdin for the description. `--strict` makes a creation failure fatal to the helper. A prune failure still leaves the new snapshot. Check the actual transaction result separately.

<a id="chapter-install-hooks-after"></a>

#### Predict the selected kernel

In [`lilac-os/scripts/lilac-sync-kernel`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/scripts/lilac-sync-kernel), compare two module directories with different modification times on their `vmlinuz` files. Automatic selection follows the file timestamp. `--kver VERSION` selects explicitly. `--modules-root`, `--boot-dir` and `--efi-dir` default to `/usr/lib/modules`, `/boot` and `/efi`. Without `loader/entries/lilac.conf` under the EFI directory the script skips sync.

### System design

The hardware payload in [`lilac-os/lisp/host-bundle.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/host-bundle.lisp) includes the two pacman hooks on x86. The kernel helper maintains `lilac-previous.conf` and writes a boot entry that combines microcode where available, the common LILAC initrd and a kernel-specific modules archive. Hostd owns the OS snapshot ledger. Restoring a root does not rewrite the EFI partition. Verify that the selected kernel can mount that root before retiring either fallback. A desktop [World trial](#chapter-generations) changes a third selection.

[Back to contents](#contents)

---

<a id="chapter-builder"></a>

## 13 · Which Handbook did we ship?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc lilac-os@80b7f3f. This preview uses different or uncommitted sources.

`lilac-build` assembles desktop generations and release artifacts. Use `lilac-build desktop --plan --id gen-012` to inspect the inputs before a build.

If the ARM64 builder or its virtual disk is missing, start with [rebuilding the Reform development environment](#chapter-arm64-recovery).

A colleague can read your new chapter in a checkout. On the machine you delivered, **Handbook** opens an older edition. Both desktops report the expected Generix revision. Before rebuilding anything, ask which file each reader opened.

<a id="chapter-builder-modes"></a>

### Select a builder mode

`lilac-build` makes a desktop generation, a host payload or a live application package. Start with `--help` or `--version`. For `desktop`, `--generix-dir`, `--lilac-os-dir`, `--side2-bin` and `--sameboy-lib` choose inputs. `--rebuild-shims` requests a native rebuild. Check `--generations-root` against `/var/lib/lilac/generations`. Prefer a plan alone while checking paths. Separate `--output` from `--install`, `--activate` and `--push`. Follow [Packages and releases](#chapter-packages) for the other modes.

A local trial and a registry default are independent. `--activate` requires installation. `--no-trial` skips probation and `--set-known-good` changes the fallback. For publication `--no-latest` leaves the current channel default in place. A published host can recommend a desktop with `--slot host --desktop-id ID --desktop-sha256 SHA`.

Compare the detected ABI with `--abi-glibc VER` and `--abi-wlroots VER` before using either override. Omitting requirements with `--no-abi-requires` removes information the recipient needs to judge compatibility. For an archive check `--arch`, `--id` and `--description`. Check `--channel`, `--registries-config` and the location of `--signing-key` separately. Keep the key itself outside logs and bundles.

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

Start with [`lilac-build desktop`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/build-cli.lisp#L528) in [`lilac-os/lisp/build-cli.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/build-cli.lisp). Follow `parse-build-cli-args` to the desktop branch. With `--plan` it prints the plan and exits. The normal planner can inspect local directories, Git state and installed generation IDs. Specifying an ID supplies a name for the calculation. It reserves nothing.

In [`lilac-os/lisp/build.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/build.lisp), compare `plan-desktop-build` with `%build-assemble-desktop-tree`. The planner checks for files including `generix.asd` and the core build script. It lists the native libraries it finds. The assembler later asks whether a directory named `handbook` exists **in the chosen Generix tree**. If present, it copies the whole directory. That's how `spare.txt` got in.

Where did that directory come from? The `stage-handbook` target in the [Generix Makefile](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/Makefile) takes the JSON and PNG figures from the Handbook checkout's `examples/` tree. Editing a chapter or building a preview under `build/` leaves those inputs alone. The target writes into `handbook/edition/` and can leave older files in place.

Generix ignores `handbook/edition/` in Git. Two trees at the same revision with clean Git status can ship different editions. For a release, start with a clean staging tree, check the intended edition and figures, and review **everything** under `handbook/` before assembly. A spare screenshot can travel even when no page mentions it.

From the Handbook checkout, `make check-staged` compares the tree against `examples/handbook.json` and the images that edition names. Set `GENERIX_DIR` to your Generix checkout. The check reports the spare file and leaves it alone. Resolve any differences before you assemble the desktop.

For the OS integration suite, keep a lilac-init checkout beside lilac-os or pass its path with `LILAC_INIT`. The updated test target builds a missing supervisor there and starts a private instance. The machine's own supervisor stays in place.

The [LILAC OS Makefile](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/Makefile) calls the builder for `gen-001` in `build-generix-core`. Its `stage-generation` step copies the assembled tree into the image. When you open Handbook, the lookup rule in [`generix/apps/handbook/edition.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/handbook/edition.lisp) explains why the packaged reader can miss the edition sitting beside your original checkout.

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

Find `%world-published-state` in [`lilac-os/lisp/world-storage.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-storage.lisp). With no prior slot record, the first install establishes both the active and known-good choices. With a record already naming 011, the same request leaves that choice alone. Adding `--activate` to this second install would normally put 012 on trial and retain 011 as the fallback. **Known good** on that first line came from initialization. Nobody observed a successful login.

Now follow `%world-install-locked` one step up. For a personal install with an owner UID, the host keeps the existing selection. Even a first [Pull for me](#chapter-herbarium-install) needs a separate trial to select the desktop. To predict a particular account's launch, check its [next login](#chapter-generations-status) as well as the system default.

<a id="chapter-builder-publish"></a>

#### Which operation should you repeat?

[`lilac-build publish`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/build-cli.lisp#L522) takes an existing archive. It has no `--plan` mode. Publishing can change a registry's channel default. It won't pick up a newer file in your checkout. Follow `publish-generation-to-registry` in [`lilac-os/lisp/registry.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/registry.lisp) to see where the archive digest enters the request. For Herbarium, follow [the signing decision](#chapter-herbarium-publish) to the server.

<a id="chapter-builder-abi-audit"></a>

#### Native shim ABI & rootfs manifest audit

When `scripts/lilac-release audit` validates a desktop generation bundle, it runs `scripts/check-desktop-abi.py` against every ELF inside the `.tar.zst` archive:

- **Host-ABI contract (`DT_NEEDED`):** Every dynamic library dependency must either be a sibling library bundled inside the generation (`build/` or `lib/` with a `$ORIGIN` RPATH/RUNPATH, such as `libgenerix_quic.so` or `libsameboy.so`) or match `HOST_ABI_CONTRACT` for that architecture.
- **Forbidden linkage invariants:** `build/libhal_kms.so`, `build/libgenerix_quic.so`, and `build/libgenerix_gxbr_client.so` are rejected if they link any `libwayland-*` or `libwlroots-*` library.
- **Rootfs manifest parity:** `--check-manifests` verifies that every Arch and Debian runtime/build package declared in `HOST_ABI_CONTRACT` is present in `image/hardware/mkosi.conf`, `image/desktop/mkosi.conf`, `scripts/build-reform2-image.sh`, and `containers/Containerfile.arm64-builder`, so a newly added C shim cannot pass a workstation build and later fail to load on a freshly imaged LILAC OS host.

Run `scripts/check-desktop-abi.py --check-manifests --dir ../generix/build --arch x86_64` locally or `make test` in `lilac-os` (`tests/test-desktop-abi.py`) before cutting a release.

The desktop builder can also take `--push`. In `build-and-push-desktop-generation` any requested local install happens **before** publication. If publication fails, check the installed ID and selection before retrying. If the wrong book was already in the archive, go back to staging. A successful retry of publication alone could deliver exactly the same wrong book.

[Back to contents](#contents)

---

<a id="chapter-arm64-recovery"></a>

## 14 · Rebuild the ARM64 desktop after losing a build machine

> **Needs review.** Last checked against 2026-12-21 generix@b631772 lilac-os@b229eb9 lilac-init@2ff1560. This preview uses different or uncommitted sources.

You have the source checkouts and a working Reform. The old workstation took the compiler wrappers, container and virtual disk with it. **Leave the working computer alone.** You can rebuild and test the desktop before you have a bootable guest.

<a id="chapter-arm64-recovery-start"></a>

### Decide what you need back

- **A particular released desktop.** Start with the [signed catalog](#chapter-herbarium-trust). Find the desktop slot, `aarch64`, generation ID and SHA-256. Recover that archive by digest. A rebuild from the same commit can produce different bytes.
- **A development build.** Recover the [Debian files](#chapter-arm64-recovery-root), [test nested commands](#chapter-arm64-recovery-probe), then [build the libraries and Lisp image](#chapter-arm64-recovery-build). Stop after the worker test if you only need to verify a change.
- **An installation trial.** Add a [virtual disk, kernel and initrd](#chapter-arm64-recovery-guest). Boot a disposable copy before testing a new bundle. Keep the base and its first-login state intact.

Recover any surviving `release.json`, `release-spec.sexp`, manifests and `SHA256SUMS` first. Copy them to a private directory. Read the source pins, architecture and input paths. An old absolute path tells you what to replace. It cannot identify the file that used to be there.

<a id="chapter-arm64-recovery-launcher"></a>

#### If the recovery launcher survived

Some build machines have a local `lilac-arm64-build` helper. Check `command -v lilac-arm64-build` and its `--help`. It is optional and separate from [`lilac-release init`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/scripts/lilac-release#L1261). Skip to the next section on a new machine.

```sh
lilac-arm64-build probe
lilac-arm64-build build
lilac-arm64-build desktop --test-side2
lilac-arm64-build worker "$verified_bundle"
```

The probe is local. Check which builder the helper selects before sending it sources. The other commands build the host tools, compile a development desktop with offline tests, or exercise an existing verified archive. Keep the printed results directory with the source revisions and logs. A development desktop has no release ID.

<a id="chapter-arm64-recovery-root"></a>

### Recover the Debian files

An ARM64 **sysroot** is a tree of target headers, libraries and tools. A cross-compiler on another architecture reads its headers and links its libraries. QEMU user mode can run the ARM programs in that same tree. The Debian builder contains a compiler. The Reform disk contains a bootable installation. Keep them separate.

Start on disk in a new directory with a trusted Debian archive keyring. The recovery used Debian sid for `arm64`. Save the signed `InRelease`, matching `main/binary-arm64/Packages.xz` and package versions. Verify the signature, the index hash in that release and each package hash in that index. A dated archive helps when sid advances. Include essential packages and the dependencies of these build inputs.

```text
bash perl git sbcl make tar zstd libzstd1 ca-certificates findutils
xz-utils file python3 pkgconf gcc g++ libc6-dev libssl-dev
libarchive-dev libpam0g-dev libdrm-dev libpng-dev libfreetype-dev
libxkbcommon-dev libwayland-dev libwlroots-0.20-dev libpixman-1-dev
libegl-dev libgles-dev libtree-sitter-dev libinput-dev
wayland-protocols libwayland-bin
```

On a Debian build host you can also use `mmdebstrap` with `--architectures=arm64 --variant=extract`. This variant starts empty. Pass the list above **and** the suite's `Essential: yes` packages through `--include`. Choose a dated Debian mirror and keep its metadata. If that produces the root directly, skip the unpacking loop.

For a directory of verified packages dedicated to this root, use a fresh destination. Keep the `all` packages alongside the `arm64` ones. Preserve the merged `usr` links and executable modes.

```sh
set -eu
mkdir "$ARM_SYSROOT"
for deb in "$packages"/*.deb
do
    dpkg-deb -x "$deb" "$ARM_SYSROOT"
done
test -x "$ARM_SYSROOT/bin/sh"
readelf -h "$ARM_SYSROOT/usr/bin/sbcl" | grep AArch64
```

Extraction skips package configuration. Check `gcc`, `g++` and `pkg-config` directly. In the recovered tree `gcc` worked and `cc` was missing. Export `CC=gcc` and `CXX=g++` for builds inside it. Check the permissions on the job's writable temporary and home directories before investigating compiler errors.

If the standard container image is gone, use a fresh local tag. From the directory above, supply a root containing only the Debian files. With GNU tar and rootless Podman, inspect the imported architecture before starting it.

```sh
image=localhost/lilac-arm64-builder:recovered
tar --numeric-owner --owner=0 --group=0 -C "$ARM_SYSROOT" -cf arm-root.tar .
podman import --arch arm64 arm-root.tar "$image"
podman image inspect --format '{{.Architecture}}' "$image"
```

Record the image ID. Pass that choice through `--arm-builder-image` when preparing a [new release workspace](#chapter-packages-workspace). A tag can move.

### Under the hood

<a id="chapter-arm64-recovery-probe"></a>

#### Can the shell start a second ARM program?

Predict the result of running the ARM executable `make` from an ARM shell after launching only the shell with an explicit QEMU command. The shell can start, then the kernel can reject the child with `Exec format error`. The compiler and the saved Lisp image both need this second step.

On an x86-64 Linux machine, obtain the static `qemu-aarch64-static` executable and its matching `qemu-aarch64-static.conf` rule from verified distribution packages. On Arch the pair came from `qemu-user-static` and `qemu-user-static-binfmt`. Use the actual binary, even if a wrapper with the same name is on your path. The Handbook checkout includes a small experiment. Run it as an ordinary user with Bash, util-linux and Bubblewrap.

```sh
examples/arm64-probe.sh "$ARM_SYSROOT" "$static_qemu" "$binfmt_conf"
```

The first line should read `Nested shell reports aarch64`. Expect SBCL, Make, Git and Python versions, two `aarch64-linux-gnu` compiler targets and the wlroots version. The recovered builder reported SBCL 2.6.4.debian and wlroots 0.20.2.

The experiment creates private user, mount, PID and network namespaces. It mounts `binfmt_misc` there and registers the package's `qemu-aarch64` rule. The `F` flag keeps the interpreter available across the change of root. The `P` flag preserves the original argument zero. The example expects that specific `FP` rule. It gives the guest a read-only root and temporary scratch. Exit drops the registration. If namespaces or a private mount are denied, move the job to a compatible host.

<a id="chapter-arm64-recovery-build"></a>

#### Which compiler built this file?

Follow `build_arm64` in [`lilac-os/scripts/lilac-release`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/scripts/lilac-release). It copies clean source trees, drops existing build outputs and builds the native libraries before invoking the ARM Lisp builder. Mixing a previous desktop's x86-64 libraries into this directory can leave you with a working worker and a compositor that fails to start.

- For the **cross-build**, point `--arm-cc` and `--arm-cxx` to executable wrappers for `aarch64-linux-gnu-gcc` and `aarch64-linux-gnu-g++`. Pass `--sysroot` to both. Search the target's `usr/include/aarch64-linux-gnu` and `usr/lib/aarch64-linux-gnu` ahead of the compiler's defaults. Use the latter for link-time dependency lookup with `-Wl,-rpath-link`. Constrain `PKG_CONFIG_SYSROOT_DIR` and `PKG_CONFIG_LIBDIR` to the target as in the script. Clear `PKG_CONFIG_PATH`.
- For an **emulated development build**, keep the verified root read-only. Bind a clean source copy and disk-backed scratch writable in the private namespace. Set `HOME`, `TMPDIR` and `XDG_CACHE_HOME` inside scratch. Allow at most two CPUs, 4 GiB of RAM and zero swap for the whole job. Verify the effective limits before compiling. The probe alone sets no build limits.
- Supply the matching cl-side2 and glisp trees. Use the chosen SameBoy headers, ARM `build/lib/libsameboy.so` and boot ROMs together. The cross-wrapper must replace the absolute SameBoy search path with the literal `$ORIGIN/../lib`. Set `--side2d-arm64` to the target daemon. Check `side2d --self-check --state-dir DIR` under the target runtime with an empty private directory. Compare architecture, commit and glibc requirement with your pins.

A signed ARM desktop can supply `bin/side2d`, `lib/libsameboy.so` and `build/bootroms/` if their revisions match. Restore the latter two under `SameBoy/build/lib/` and `SameBoy/build/bin/BootROMs/` with matching source headers. For a fresh Side2 build, follow [`side2d/tools/build.sh`](https://github.com/cl-LILAC/side2d/blob/c0f5b30d32a75c309a6b1823fc0d50a2cfa43117/tools/build.sh) for the pinned Ghostty and tree-sitter inputs. Build the daemon for ARM64. An x86-64 self-check tells you nothing about the ARM binary.

Inside a guarded ARM environment, start with fresh sibling checkouts. Export `SAMEBOY_DIR` as an absolute path. Save this wrapper as `arm-cc` in the parent of the checkouts and make it executable. It changes only the SameBoy linker argument. A cross-wrapper needs the target compiler and sysroot flags above in place of the final `gcc`.

```sh
#!/usr/bin/env bash
set -eu
args=()
for arg in "$@"; do
    if [[ $arg == "-Wl,-rpath,$SAMEBOY_DIR/build/lib" ]]; then
        arg='-Wl,-rpath,$ORIGIN/../lib'
    fi
    args+=("$arg")
done
exec gcc "${args[@]}"
```

Run the two Make steps in that same environment.

```sh
export CC=gcc CXX=g++ SBCL_HEAP_MB=1024
make -C lilac-os -j1 build-bins build-splash
lilac-os/build/lilac-build --help
export CL_SIDE2_DIR="$PWD/cl-side2" GLISP_DIR="$PWD/glisp"
make -C generix -j2 CC="$PWD/arm-cc" SAMEBOY_DIR="$SAMEBOY_DIR" SIDE2_REQUIRE_NATIVE=1 \
    wlroots shader font pty term ts side2 gamepad gbc microbench relay
readelf -h generix/build/*.so | grep Machine
readelf -d generix/build/libgenerix_gbc.so | grep -F '$ORIGIN/../lib'
```

Look for eight host executables and eleven AArch64 libraries. The [Generix Makefile](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/Makefile) can skip optional targets. Count the outputs even when Make succeeds.

**Check against the target runtime.** A newer sysroot can hide a missing library or a newer symbol requirement. On the recovery bench Debian supplied glibc 2.44 while the Reform used 2.43. With a copy of the target loader and libraries in `runtime`, check each executable and shared object. Use an absolute path for `elf`. Resolve every missing library against the target before shipping.

```sh
"$static_qemu" "$runtime/ld-linux-aarch64.so.1" --library-path "$runtime" --list "$elf"
```

Follow [`lilac-os/scripts/build-generix-core.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/scripts/build-generix-core.lisp) to see why the Lisp image expects the related sources beside it at launch. Run the packaged worker check after [assembling the tree](#chapter-builder-inputs). A healthy worker sends `(:READY)` and answers while a mock host service stalls. For the offline [Side2 tests](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/tests/test-side2.lisp), keep the checkout's `README.md`. The scrollback link test opens it at line 4, column 2.

### System design

<a id="chapter-arm64-recovery-limits"></a>

#### Who can fix Podman?

Try a bounded container with no network. This tests the standard release path independently of the private probe.

```sh
podman run --rm --network=none --arch arm64 --cpus=1 \
    --memory=256m --memory-swap=256m "$image" \
    /bin/bash -ec '/usr/bin/env /bin/sh -ec "uname -m"'
```

- **Permission denied creating a cgroup.** Inspect `/proc/self/cgroup` and the parent under `/sys/fs/cgroup`. A session under a root-owned service may have no right to create a sibling. The proposed OS repair is an empty per-user parent with the CPU, memory and PID controllers enabled. Delegate the directory and delegation controls to that user. Keep the resource ceiling under administrator control. Start the login in one child and create container groups below the same parent. See [`lilac-os/lisp/hostd-session.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/hostd-session.lisp) and the existing `--cgroup` option in [`lilac-init/c/lilac_spawn.c`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/c/lilac_spawn.c). Retest after a fresh login.
- **Exec format error with working limits.** Standard containers need an ARM interpreter visible to their kernel. An administrator can register a trusted, root-owned static QEMU binary at boot. Keep user-writable copies confined to the private namespace. Avoid disabling resource limits to get past either failure.

<a id="chapter-arm64-recovery-guest"></a>

#### Rebuild the rehearsal guest

For the Classic MNT Reform 2 with the i.MX8MQ module, start with the matching MNT Debian system image. The recovery used the `reform-system-image` project's job 26117 and `reform-system-imx8mq.img.gz`. If that job expires, locate another build for the same module. Verify the download against trusted producer metadata. Check the decompressed ranges against the matching block map. A block map from the same download alone cannot establish who produced it.

Use [`lilac-os/scripts/build-reform2-image.sh`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/scripts/build-reform2-image.sh) as the layout and initramfs reference. A stock Debian login alone cannot exercise the LILAC trial.

1. Stage stock LILAC host tools and service files, a known signed ARM desktop and its selection state. Preserve numeric owners and executable modes. Remove machine IDs, host keys and personal configuration. Use a fresh VM-only identity and a locked first-boot account matching the rehearsal script.
2. Use an ext2 boot partition and a Btrfs second partition with `@root`, `@home`, `@var-log` and `@lilac-generations`. The QEMU command expects `/dev/vda2`, `subvol=@root` and `/usr/local/bin/cl-init`. Check the mount table and run `btrfs check --readonly` on the unmounted root filesystem.
3. Keep the external kernel, matching modules and initrd together. The working pair used `7.3.8-mnt-reform-arm64` with `virtio_blk` and Btrfs support. A QEMU `virt` guest boots with these external files. **Never flash this rehearsal disk to a board.**
4. Hash the raw base. Boot only a fresh qcow2 overlay. Check the first password screen, then run the complete trial against a verified archive. A boot screen alone leaves installation and graphical login untested. The script replaces `vm/arm64-rehearsal`. Save any previous evidence first.

The standard release commands need Python with Zstandard support in `tarfile` for the audit. The [designated release builder](#chapter-herbarium-coordination) uses a claimed ID and an isolated, initialized workspace. With a working bounded container and a dedicated VM identity, run from the lilac-os checkout.

```sh
scripts/lilac-release build "$ws" --arch aarch64
scripts/lilac-release audit "$ws" --arch aarch64
scripts/lilac-release verify-workers "$ws" --arch aarch64
scripts/lilac-release rehearse-arm64 "$ws" --base-img "$base" \
    --kernel "$kernel" --initrd "$initrd" --guest-mem 2048 --tb-size 128 --mem-max 4G
```

Use the rehearsal host for the disposable SSH private key. The script looks under the invoking home at `.ssh/id_ed25519`. Only the corresponding public key belongs in the guest. After stopping QEMU, discard the overlay and confirm the raw base still matches its digest.

<a id="chapter-arm64-recovery-save"></a>

#### What should survive the next disk loss?

Keep two copies of the source pins, package list with hashes, compiler wrappers, emulator rule, build scripts and release manifests on independent storage. Record the board module, kernel version, image source and hash, loader requirements and expected test results. Keep private VM bases and keys in separate protected storage. Try the nested-shell probe from the second copy. That small test catches a missing interpreter before the next release.

[Back to contents](#contents)

---

<a id="chapter-herbarium"></a>

## 15 · What did Herbarium actually verify?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc lilac-os@80b7f3f herbarium@cfe2526. This preview uses different or uncommitted sources.

Two people compare **Herbarium** in [Generix Epoch](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/epoch.lisp#L201). Both see **Signed index** for the same channel. One sees `gen-011` marked **Default**. The other sees `gen-012`. Could they both be reading genuine records?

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

The [offline script](#chapter-lilac-ctl-offline) passes both invented catalogs to `validate-registry-index` and selects entries with `registry-index-find-entry`. Both catalog versions pass. A duplicate ID within one channel fails. This tests the data rules without keys or signatures. In [`lilac-os/lisp/registry.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/registry.lisp), the update time must be a nonnegative integer. The pull planner has no check that it exceeds the last one you saw.

### Under the hood

<a id="chapter-herbarium-publish"></a>

#### Where the signature comes from

Which end would you look at first? [`herbariumd serve`](https://github.com/cl-LILAC/herbarium/blob/4a34e9c7dd7c252f9142d91fdabf60dca55fb669/lisp/cli.lisp#L39) starts the registry. [`herbariumd mcp`](https://github.com/cl-LILAC/herbarium/blob/4a34e9c7dd7c252f9142d91fdabf60dca55fb669/lisp/cli.lisp#L125) starts a separate tool interface, with a choice of server configuration or URL. Find both in [`herbarium/lisp/cli.lisp`](https://github.com/cl-LILAC/herbarium/blob/4a34e9c7dd7c252f9142d91fdabf60dca55fb669/lisp/cli.lisp) by following `parse-cli-args`. A desktop publishing a generation uses a different program, [`lilac-ctl world publish`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-commands.lisp#L18). Follow the archive from there to find out what the registry actually signs.

If a second registry tries to listen on the same address and port, binding fails. The updated `start-herbarium-server` releases the new socket immediately and leaves the original listener running. In a disposable test process, repeated failed starts should leave the number of open descriptors unchanged.

On the server, uploading an archive and naming it in a channel are separate operations. In [`herbarium/lisp/http.lisp`](https://github.com/cl-LILAC/herbarium/blob/4a34e9c7dd7c252f9142d91fdabf60dca55fb669/lisp/http.lisp) and [`herbarium/lisp/auth.lisp`](https://github.com/cl-LILAC/herbarium/blob/4a34e9c7dd7c252f9142d91fdabf60dca55fb669/lisp/auth.lisp), a server can permit public reads. Publishing needs publishing authority for the target channel. Promoting an entry to another channel checks promotion authority on the destination. Neither operation changes a user's login.

In [`herbarium/lisp/store.lisp`](https://github.com/cl-LILAC/herbarium/blob/4a34e9c7dd7c252f9142d91fdabf60dca55fb669/lisp/store.lisp), the filesystem store checks the uploaded digest and stores the bytes under `blobs/<sha256>.tar.zst`. Publishing requires the blob to exist. It supplies the size, updates the channel and, when configured with a signing key, signs the rendered `index.sexp`. The detached signature lives in `index.sexp.sig`. The signed index binds the name to the digest. It's the index that gets signed.

There's a narrower guarantee in `index-upsert-entry` in [`herbarium/lisp/sexp.lisp`](https://github.com/cl-LILAC/herbarium/blob/4a34e9c7dd7c252f9142d91fdabf60dca55fb669/lisp/sexp.lisp). If an existing or incoming entry has saved World ancestry, the server rejects reassigning that channel ID to different bytes or ancestry. Older entries can lack ancestry. Keep the digest when comparing reports.

The health request also visits the blob directory. Follow `GET /v1/health` in [`herbarium/lisp/http.lisp`](https://github.com/cl-LILAC/herbarium/blob/4a34e9c7dd7c252f9142d91fdabf60dca55fb669/lisp/http.lisp) to `store-stats` in [`herbarium/lisp/store.lisp`](https://github.com/cl-LILAC/herbarium/blob/4a34e9c7dd7c252f9142d91fdabf60dca55fb669/lisp/store.lisp). One metadata lookup per entry supplies both the file type and the byte count. An empty regular file adds one blob and zero bytes. A large directory can make this request slower even when no one is uploading.

<a id="chapter-herbarium-coordination"></a>

#### Release coordination and publish leases

Parallel builders can race on channel publishes or pick conflicting generation IDs. In [`herbarium/lisp/train.lisp`](https://github.com/cl-LILAC/herbarium/blob/4a34e9c7dd7c252f9142d91fdabf60dca55fb669/lisp/train.lisp), Herbarium stores coordination state atomically in `coordination.sexp` under the same store lock that serializes index commits.

- **Channel publish leases.** Callers acquire a time-limited lease on a resource such as `pkg/epoch` through `/v1/leases/acquire` (or `herbarium_lease_acquire` in [`herbarium/lisp/mcp.lisp`](https://github.com/cl-LILAC/herbarium/blob/4a34e9c7dd7c252f9142d91fdabf60dca55fb669/lisp/mcp.lisp)). Supplying `:claim-id` checks both `index.sexp` and `packages-index.sexp` up front and rejects already-published IDs with `409 Conflict`. While a lease is active, publishing to that channel requires the matching `:lease-id`; passing `:release-lease t` clears it after the index commits.
- **Tier 1 release train accumulator.** Instead of each merged commit spawning a separate desktop build, callers stage merged commits into an open batch via `/v1/train/stage` (`herbarium_train_stage`). One release builder calls `/v1/train/claim` (`herbarium_train_claim`) to mint the next monotonic ID (`gen-NNN` or `host-NNN`), freeze the staged changes into a `:building` release with a fencing lease, and open a fresh batch for newer merges. If a `:building` lease expires without renewal, its changes roll back to the front of the open batch. Once marked ready via `/v1/train/ready`, the release moves to `:awaiting-approval` and its registered artifact blobs are protected from `/v1/gc` until `/v1/train/complete` or `/v1/train/cancel`.

Legacy clients that publish without `:lease-id` keep working whenever no lease or active train release holds the target channel or slot.

<a id="chapter-herbarium-trust"></a>

#### Whose key?

The public hardware image includes a configuration example at [`lilac-os/image/hardware/mkosi.extra/etc/lilac/registries.sexp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/image/hardware/mkosi.extra/etc/lilac/registries.sexp). It describes that image's registry. It gives no evidence about the keys or reachability of a particular installation. Our `sample` registry exists only in the exercise.

Imagine a user registry called `sample` that points to your testing server. A system registry has the same name and points to production. Which public key is going to verify the next download?

In [`generix/apps/epoch/herbarium.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/herbarium.lisp), a nonempty `LILAC_REGISTRIES_CONFIG` names the configuration file. A missing explicit file stops the lookup. Otherwise Epoch takes the first file it finds in the following order.

1. `$XDG_CONFIG_HOME/lilac/registries.sexp` if that directory is configured.
2. `~/.config/lilac/registries.sexp`.
3. `/etc/lilac/registries.sexp`.

Epoch keeps the resolved path with each eligible registry and passes it to its command-line tools as `--registries-config`. It uses one file. A second definition with the same name inside that file is an error. Without the CLI, [`herb-standalone`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/herbarium.lisp#L80) checks the index with the pinned public keys under the OpenSSH signing namespace `lilac-generation-registry`.

Now move `sample` from first to second in that file. If your cursor is still in **Channel**, typing `R` can edit the name. Leave the field or use the footer button. **Refresh** in the footer, or **R** outside a text field on Herbarium, reloads the configuration and looks up `sample` again by its exact name. It takes the new entry, including any changes to the URL and keys. If you removed it, disabled it or took away its keys, Epoch clears the releases and stops. Refresh again after repairing the file or use **Find registries** to choose anew. It won't fetch whichever registry happens to be first.

The **Refresh** beside the name uses the choices already in memory. The CLI can still reread the file at the saved path. After an edit, use the footer before relying on the list. Compare `refresh-view` in [`generix/apps/epoch/epoch.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/epoch.lisp) with `fetch-index` in the operations file. A path fixes which file to use. The contents can still change.

<a id="chapter-herbarium-pull"></a>

#### Follow a confirmed install

In [`generix/apps/epoch/views.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/views.lisp) the Inspector builds its controls from the selected release. In [`generix/apps/epoch/operations.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/operations.lisp), [`pull-release`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/operations.lisp#L357) checks the channel field against the fetched channel before review and again before starting the job. Editing the field doesn't change the signed list underneath. Refresh the channel and reselect the entry if those names disagree.

Trace [`herb-pull`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/herbarium.lisp#L137) with the sample row carrying digest A. The Handbook's `tests/system-book.lisp` runs this callback with invented replies in place of both command runners.

1. **Plan.** The request goes to `gen pull` with `--plan` and an explicit ID. The plan branch stops before downloading. Generix checks the signature result, compatibility, slot, registry, channel, ID and digest. A plan for 011 with digest B stops here.
2. **Install.** A separate `world pull` passes the selected ID and `--sha256` A. In [`lilac-os/lisp/world-client.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-client.lisp), `pull-desktop-world` plans again and checks that expected digest before downloading. The client checks archive size and digest and supplies a receipt with the signed index. Even if latest has moved to 012, this request still names 011.
3. **Verify files.** Only an installed reply with the expected ID and digest leads to `world verify gen-011`. That check compares the installed tree with its recorded tree digest. Epoch requires the same ID and `:intact`. A modified or untracked tree fails. There is no fourth request for a trial.

The test substitutes B in the installation reply and counts two calls instead of three. It then simulates two bad file checks after successful installation. If either stage fails, refresh **Local**, check the ID and use **Verify files** before considering another download. An error after installation can leave the ID occupied.

### System design

<a id="chapter-herbarium-authority"></a>

#### What crosses the privilege boundary?

In [`lilac-os/lisp/hostd.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/hostd.lisp), the host daemon applies local policy and uses the caller's identity for a personal installation. The hardware example in [`lilac-os/image/hardware/mkosi.extra/etc/lilac/policy.sexp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/image/hardware/mkosi.extra/etc/lilac/policy.sexp) permits personal World operations for the seat group while restricting OS rollback. A registry token grants no such permission.

The daemon checks a private copy. In [`lilac-os/lisp/world-provenance.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-provenance.lisp), `%verify-world-receipt` uses the system's enabled keys for that registry name when available. Otherwise it can verify against the key supplied with the receipt. These paths record different origins, `:verified` and `:user-verified`. It checks the signed channel, slot, ID, size and archive digest again. In [`lilac-os/lisp/world-storage.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/world-storage.lisp), installation refuses an existing target and records a separate digest for the extracted tree. A personal installation leaves the selection alone.

In **Local**, compare **Origin** with **Files**. A desktop can have a system-trusted signature and modified files. Conversely an intact tree can have a user-trusted origin. One check traces authority over the archive. The other compares current contents with a local record. Review the [recovery target](#chapter-recovery-outcome) and the [running and next-login fields](#chapter-generations-status) before judging what a later trial would replace.

<a id="chapter-herbarium-limits"></a>

#### What if the catalog is compromised?

Someone controlling only the download location can withhold content, supply an old signed pair or cause a verification failure. Altering a signed entry invalidates its signature. Substituting other archive bytes breaks the digest check. Replaying a genuine older catalog and its matching archive can still offer a genuine older build, including its old defects.

Someone able to produce trusted signatures, or authorized to publish through the signing service for that channel, can offer new executable code that passes these checks. A signature alone tells you nothing about code review or safety. If the release is unexpected, leave the selection unchanged and compare the channel, generation and full digest with an independently trusted release record. A trial can catch a startup failure. It cannot undo what code already did with your account's access.

[Back to contents](#contents)

---

<a id="chapter-packages"></a>

## 16 · Which update needs a new login?

> **Needs review.** Last checked against no recorded version. This preview uses different or uncommitted sources.

`lilac-ctl pkg` manages application versions for one account. A compatible hot package can change a running app. A new desktop core takes effect at login. A host release needs a boot trial before a paired desktop can start.

`lilac-release` coordinates host and desktop releases for maintainers. For an individual app, follow `lilac-build pkg` from the package source to a locally verified bundle.

<a id="chapter-packages-read"></a>

### Read the three selections

```sh
lilac-ctl pkg status
lilac-ctl pkg list
lilac-ctl world status
lilac-ctl os list
```

Suppose the same desktop generation shows two different versions of Calendar for two users. Compare the package selections before rebuilding the desktop. In [Epoch → 4 Packages](DESKTOP.md#chapter-epoch-packages), choose **Installed**, expand Calendar and compare **Session** with **Active**. **Updates** compares the account selection with the latest compatible signed release. A package can require reopening windows or waiting until the next login.

For a configured [registry](#chapter-herbarium), `pkg remote-list` and `world remote-list` accept `--registry NAME`, `--registries-config FILE` and `--channel CHANNEL`. World also accepts `--arch`. Compare the identity and digest with the release you intended. Avoid the signature bypass flags `--no-verify` for package listings and `--unsigned` for World listings.

<a id="chapter-packages-rollback"></a>

#### Keep an exit path

- [`lilac-ctl pkg pull`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/pkg-commands.lisp#L73) takes an ID and optional `--version`, channel and registry options. `pkg install` takes a local bundle. Keep activation separate by leaving out `--activate`. Inspect `pkg verify ID [VERSION]` first.
- `pkg activate ID VERSION` changes selection. `--known-good` records a recovery choice. Keep the previous version until you have tested the change. `pkg rollback ID [VERSION]` can select an older version. Use `base` to return to the built-in app. Recheck the running app after the required reload or login. In a packaged desktop image, `rollback-live-package` in [`generix/lisp/packages.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/packages.lisp) temporarily unmarks the primary `generix` system from ASDF's immutable table while reloading the built-in app's secondary system from the generation's `generix.asd`, routes those base FASLs into the generation-keyed cache, and records `:failed` instead of `:base` if zero source files reload.
- **Fast login & trial-safe startup:** When `precompile-live-package` succeeds inside an isolated `--worker`, it writes a generation- and SBCL-keyed `.precompiled.sexp` verification stamp into `package-fasl-directory`. On login, `plan-active-live-packages` (using `live-package-precompiled-p`) loads stamped packages directly from cached FASLs without spawning workers, while cold packages for a brand-new desktop generation precompile asynchronously in the background and hot-activate on the UI thread after Frame 1 so desktop trial readiness is never blocked by live-package compilation.
- `mark-unhealthy ID VERSION` records a bad version. `fork ID [VERSION]` creates an editable copy. `remove ID VERSION` discards an installed version. Check the selection and recovery target before removal. Avoid `--force` during diagnosis.

### Under the hood

<a id="chapter-packages-pull"></a>

#### Follow one pull

Predict which option requests a version and which starts using it. In a cl-lblm image evaluate the parser alone.

```lisp
(cl-lblm:parse-ctl-args '("pkg" "pull" "calendar" "--version" "1.2.3"))
```

Look for `:version` without `:activate`. Follow `%pkg-client-rpc` in [`lilac-os/lisp/pkg-commands.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/pkg-commands.lisp). Normally the operation goes to hostd. With `--packages-root DIR` a development client operates on that store directly. Use a disposable tree for tests. In [`lilac-os/lisp/packages.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/packages.lisp), the generation root contains `pkg/~users/UID/state.sexp`. The tilde is literal. Selection on disk and code resident in the Lisp image are different observations.

<a id="chapter-packages-build"></a>

#### Choose the build artifact

Start with [lilac-build desktop](#chapter-builder) for core or native changes. For an app, `lilac-build pkg` takes `--source DIR --id ID --version VER`. Check the clean revision and release tag. Use `--entry-asd`, `--system`, `--arch`, `--generix-api`, `--reload-mode hot|reopen-windows|next-login` and `--check-fn PACKAGE:SYMBOL` to describe what must load. A worker can compile and exercise the package before the running desktop adopts it. Inspect the result under `--output PATH`. Adding `--push` changes the registry.

For a package, repeat `--system` or pass a comma-separated `--systems` list. Compare the loaded systems with `--entry-asd`, repeated `--shim` inputs and the declared `--generix-api`. Record `--repo-name`, `--tag` and `--description`. `--allow-dirty` and `--allow-untagged` make it harder to reconstruct a package from its version. Keep those artifacts out of release channels.

`lilac-build host host-ID OUTPUT.tar.zst` packs the built hardware files (`--format 1` flat layout by default for existing receivers, or `--format 2` validated relative-path layout with optional matched `--glish-bin`/`--glish-shim` and `--cl-init-bin`/`--lilac-spawn-bin` pairs plus signed `--adopt RELPATH=SHA256` previous-release digests). `host-baseline ROOT [--format 1|2]` records the original files in a staged image and rejects partial optional pairs. The payload lists in [`lilac-os/lisp/host-bundle.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/host-bundle.lisp) differ by architecture. Migrating from v1 to v2 takes two signed host boots: boot a v1 bridge release whose dual-format `lilac-hostd` accepts both formats first, then approve a v2 release. During migration, [`lilac-os/lisp/host-release.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/host-release.lisp) stops for review if unmanaged local files already occupy newly managed destinations unless their owner, mode and digest match signed `:adopt` entries, refuses to retire managed PID 1 binaries, and retires other previously managed files only when they still match recorded stock. The desktop recommendation in a host publication binds both `--desktop-id` and `--desktop-sha256`. Matching numeric suffixes alone prove nothing.

### System design

<a id="chapter-packages-release"></a>

#### Build and rehearse a pair

The source tree's `scripts/lilac-release` orchestrates the builds. Inspect `init DIR --id gen-NNN --host-id host-NNN --dry-run` with the intended source revisions. Use `--no-host` for a desktop alone. Check the source pins, `--arches` and repeated `--preserve-default ARCH:SLOT:ID`. The workspace holds `release.json`, `release-spec.sexp` and per-architecture bundles, manifests and checksums in `out/`.

If you lost the compiler, image or guest, follow [ARM64 recovery](#chapter-arm64-recovery) before reserving a release ID.

<a id="chapter-packages-workspace"></a>

#### Inspect a release workspace

- Pair `--generix-repo` with `--generix-rev`, `--lilac-os-repo` with `--lilac-os-rev`, `--cl-side2-repo` with `--cl-side2-rev`, `--handbook-repo` with `--handbook-rev` and (with `--host-format 2`) `--glish-repo` with `--glish-rev`. Record `--description` and `--host-description` separately. Inspect an existing workspace before using `--force`.
- Check the platform-specific inputs `--side2d-x86`, `--side2d-arm64`, `--sameboy-x86` and `--sameboy-arm64`. The ARM build also selects `--arm-sysroot`, `--arm-cc`, `--arm-cxx`, `--arm-builder-image`, `--arm-glibc` and `--arm-wlroots`.
- For `build`, `audit` and `verify-workers` the singular `--arch` selects one target or `all`. A rehearsal needs `--base-img`, `--kernel` and `--initrd`. Compare `--guest-mem` and `--tb-size` with `--mem-max`. Keep the memory guard enabled. `--no-guard` removes that protection.
- Check `--registry`, `--registries-config`, `--proof-dir`, `--lilac-build` and (for fenced Herbarium release-train publishes) `--lease-file` or `--desktop-lease-id`/`--host-lease-id` before the registry phases. Single-slot `desktop`, `publish` and `pkg` pushes accept `--lease-id` (or `LILAC_REGISTRY_LEASE_ID`). `--sexp` selects machine-readable output. `--dry-run` previews the operation. `verify` rechecks published entries and downloaded proofs.

Follow `build`, `audit`, `verify-workers` and `rehearse-arm64` in [`lilac-os/scripts/lilac-release`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/scripts/lilac-release). The lower-level `lilac-build release` consumes `--spec FILE` in [`lilac-os/lisp/release.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/release.lisp). A fixture uses a disposable registry. Preflight checks a real registry without publishing. Publication changes shared state and needs explicit approval. The orchestrator requires `--confirm-publish`. Verify the resulting index, defaults and downloads using the proof directory. Keep signing material outside the workspace.

<a id="chapter-packages-pair"></a>

#### Diagnose a partial success

Compare `world fetch-host ID --registry NAME --sha256 DIGEST` with `world pull --id ID --sha256 DIGEST --trial`. The latter requests a desktop trial after download. On a paired host update, follow [console approval](#chapter-login-helpers) and reboot. In [`lilac-os/lisp/host-release.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/host-release.lisp) the offline health check confirms the host first. Personal selection may have changed in the meantime. The daemon rechecks policy, active choice and desktop pin before scheduling the desktop trial. A skipped desktop leaves a confirmed host. Inspect both ledgers before retrying. A successful pairing still needs another login for the new desktop.

[Back to contents](#contents)

---

<a id="chapter-transfer"></a>

## 17 · How much of this machine should travel?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc lilac-os@80b7f3f. This preview uses different or uncommitted sources.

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

Private export needs an installed host with compatible support, a configured exchange, paired peers and separate Btrfs subvolumes for root, `/home` and `/var/lib/lilac` on the same filesystem. An older host may still show desktops while lacking approval or replication support. For the administrator’s prerequisites see [`lilac-os/docs/epoch.md`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/docs/epoch.md).

**Review private export…** describes the proposal. **Request OS approval** would hand it to the host. For an intended operation the second review belongs on the LILAC OS text console on VT 12, reached with `Ctrl+Alt+F12`. Compare the request code and account. For export also compare the desktop digest, root source, peer and home scope. If anything differs, cancel with `Esc`. The approval console should say **LILAC OS / SINGLE ACTION APPROVAL / VT 12**. It asks for the displayed account’s login password. If VT 12 is already in use or shows an ordinary login prompt, stop. Never enter this password in Epoch. If you suspect a fake screen or compromised input path, stop and use a trusted administrative session.

**Cancel request** applies while approval is pending. The request expires after 90 seconds. Once **Running on host** appears, closing the window cannot undo the work. If the connection breaks, check **Activity** and refresh inventory before considering another request. A missing reply leaves the outcome uncertain.

Read the administrator’s dispatch in [`lilac-os/lisp/replica.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/replica.lisp) before setting up a peer. The four requests require root and the expected mount boundaries. `lilac-ctl replica list` reports machine and trusted peers. `init NAME` creates a public card. Verify its digest independently before `trust CARD SHA256`, which authorizes a privileged sender and recipient. `exchange UID` establishes a transfer directory for that account. None of those steps selects a desktop to send.

### Under the hood

<a id="chapter-transfer-stale"></a>

#### What can change between reviews?

Start with `send-plan` and `system-plan` in [`generix/apps/epoch/operations.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/operations.lisp). Both build a preview containing display lines and a function to call later. `accept-plan` requires the same plan object to be current. The fixture replaces a preview with an identical-looking one and invokes the old handler with a harmless action. It gets “This plan changed” and neither action runs. This protects against a stale button. It says nothing about files changing on disk.

Now keep the preview open and change the destination. Selecting another registry cancels the review. Editing the channel can leave the review on screen. The handler compares the registry object and the current channel with the ones it showed you and stops with **Publication destination changed**. Review the new pair before proceeding. In contrast, the pull command you copy for a second machine deliberately omits your configuration path. Its registry name will be resolved against the recipient’s own keys.

Publication asks Herbarium to preserve the current channel default. A new channel starts with its first release. After upload, `verify-publication` in [`generix/apps/epoch/herbarium.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/herbarium.lisp) checks the signed index for the expected digest. A failed receipt check can happen **after** publication. Inspect the signed entry before trying again. See [Herbarium](#chapter-herbarium) for the recipient’s checks.

For private export, follow the arguments assembled by `replica-info` in [`generix/apps/epoch/views.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/apps/epoch/views.lisp). The client sends the desktop ID, digest, peer, source, home flag and restore identity, together with session and expected state. [`generix/lisp/hostd-client.lisp`](https://github.com/cl-LILAC/generix/blob/200e4f50c5dd59439452b3bfede1419023ae7b19/lisp/hostd-client.lisp) can retry a status query using the request ID. It does not silently repeat the submission.

On the host, `%epoch-actor` in [`lilac-os/lisp/epoch-approval.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/epoch-approval.lisp) checks the calling process and UID against the active managed compositor session and checks policy. Stock policy lets wheel users request system operations. The daemon validates the operation’s fields and builds its own description. The separate helper in [`lilac-os/c/lilac_approve.c`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/c/lilac_approve.c) handles the console interaction and uses PAM authentication. The desktop receives no reusable privilege.

Suppose the next login changes from `gen-011` to `local-012` during review. Digest A still matches. Should export proceed? Look up `:login` in `%epoch-state` in [`lilac-os/lisp/epoch-inventory.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/epoch-inventory.lisp). It is part of the expected state alongside running and trial selections. The host rechecks identity, authority, state and plan before applying the decision. The changed login invalidates this request. Refresh and review again. Ordinary writes into a running root can still occur until the actual snapshot.

### System design

<a id="chapter-transfer-receipt"></a>

#### Follow the file across three decisions

**Export** creates one encrypted `.epoch` file in the sender’s exchange outbox. The host checks the installed desktop and archive. The root stream includes files such as logs stored inside that root. Separate log volumes, nested subvolumes, EFI and running processes stay behind. Someone must arrange delivery of the completed file to the recipient’s inbox. Epoch has no automatic network delivery step.

**Receive** is another privileged decision. At this point the reviewer chooses an inbox file and expected sender. Read the short field list for `:replica-import` in [`lilac-os/lisp/replica.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/replica.lisp). The filename cannot establish what is inside. Each administrator has independently pinned the other’s public card, which identifies an age encryption recipient and an Ed25519 signer. [`lilac-os/lisp/replica-envelope.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/replica-envelope.lisp) verifies the signed manifest, intended recipient and the ordered parts with their lengths and hashes before filesystem import. Trust the sender as someone who could supply an entire privileged OS. A valid signature can authenticate a dangerous root.

**Prepare** starts from a **Sealed replica** in host-owned storage. Now the reviewer can compare the authenticated desktop digest, root origin, capture times and home inclusion and choose a **New OS ID**. Preparation checks architecture, kernel release, desktop compatibility, modules and boot services. It derives a clone with local account databases, machine identity, mounts and network settings. The explicit list in `*replica-local-paths*` leaves other incoming files in place. An included home stays sealed separately. Preparation never applies it over local homes.

<a id="chapter-transfer-collision"></a>

#### A good signature and a failed preparation

Give birch a desktop already called `gen-011` with different bytes. Suppose the incoming copy from alder authenticates as A and all boot checks pass. Will birch have a new OS pair after preparation fails?

Read the final calls of `%replica-prepare` in [`lilac-os/lisp/replica-storage.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/replica-storage.lisp). The provider creates the OS pair **before** `%replica-install-desktop` checks whether the existing desktop can be reused. A digest conflict stops the operation. The existing desktop survives and an inactive OS pair may now occupy the requested ID. Changing only the OS ID and retrying would leave the desktop conflict intact.

Inspect the sealed receipt, local desktop identity and inactive pair before any retry. Check the four selections in [Reading a generation](#chapter-generations). Even successful preparation leaves boot and login choices alone. A later recovery would test the OS first, establish a working login, then consider a separate desktop trial. Keep the known-good choices available as described in [Recovery decisions](#chapter-recovery).

[Back to contents](#contents)

---

<a id="chapter-service-manifests"></a>

## 18 · Edit a service without starting it

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc lilac-os@80b7f3f lilac-init@a2d78a9. This preview uses different or uncommitted sources.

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

Now look at `Type=notify`. The original service expects to announce when it's ready. In [`lilac-os/lisp/unit-import.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/unit-import.lisp), `translate-systemd-unit` warns about `sd_notify` and emits `:readiness :immediate`. A successful launch can release a waiting dependent too early. The translator starts its output with autostart disabled by default. That's easy to lose when copying selected fields into a new definition.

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

These are the fields returned by `%validate-manifest-entry` in [`lilac-init/lisp/manifest.lisp`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/lisp/manifest.lisp). The offline script compares this list with the validator's output. Use the names exactly. The validator picks out the fields it knows. A misspelling like `:auto-start nil` passes through validation and leaves the real `:autostart` at its default of **true**.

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

The CLI exposes the translator through `import-unit`. In [`lilac-os/lisp/ctl.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/ctl.lisp), watch for separate options for autostart, writing a file and requesting a reload. Even a preview can read files named in an input unit's `EnvironmentFile` directive. Our trusted example omits that directive and turns off executable lookup.

The reader disables read-time evaluation. `%parse-manifest-stream` returns descriptions without changing the service registry. `load-service-manifest-stream` goes further and registers service objects. In [`lilac-init/lisp/service.lisp`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/lisp/service.lisp), the registry is keyed by service name. Two declarations with the same name don't merge their fields. In [`lilac-init/lisp/supervisor.lisp`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/lisp/supervisor.lisp), `start-autostart-services` makes the separate decision to start targets and their dependencies.

### System design

<a id="chapter-service-manifests-restore"></a>

#### What would it take to undo the change?

The system supervisor normally reads `/etc/lilac/services.lisp` and sorted `.lisp` files under `/etc/lilac/services.d/`. In [`lilac-os/lisp/hostd-session.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/hostd-session.lisp), the per-user supervisor receives paths under `~/.config/lilac/`. Establish [which supervisor owns the name](#chapter-lilac-ctl-scope) before comparing any files.

On reload, the last valid declaration for a name wins among the files read. A malformed file can be logged and skipped while others take effect. Existing services are replaced only when stopped without a live process. Deleting a file doesn't unregister a service in that running supervisor. A successful reload summary can therefore coexist with old behavior.

Keep the original complete definition outside the scanned directory. To reason about recovery, compare the file you would restore, the definition currently registered and the process still running. If the last two differ from your intended state, record the reload counts and service status before deciding on any interruption.

[Back to contents](#contents)

---

<a id="chapter-guests"></a>

## 19 · What can a guest application reach?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc lilac-os@80b7f3f. This preview uses different or uncommitted sources.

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

The script checks this list against `*guest-spec-allowed-keys*` in [`lilac-os/lisp/guests.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/guests.lisp). Guest files accept a narrower vocabulary than Common Lisp. The reader rejects several reader macros and checks for pure data. The property list checker in [`lilac-os/lisp/os-protocol.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/os-protocol.lisp) requires unique keyword keys.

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

In [`lilac-os/lisp/ctl.lisp`](https://github.com/cl-LILAC/lilac-os/blob/7767d3b9fe20a8b3c3942d8da1938d918807ab94/lisp/ctl.lisp), `guest list` and `guest plan` can read the system and user guest directories, `/etc/lilac/guests.d/` and `~/.config/lilac/guests.d/`. Supplying `--dir` before the name selects a separate directory. The loader considers sorted `.lisp` and `.sexp` files. An ordinary plan can reflect your real environment. The exercise supplies synthetic values directly to the native planner and skips executable checks.

The `guest run` branch goes further. It checks the launcher, starts a child and waits. Missing Bubblewrap doesn't trigger a silent switch to passthrough. Control group attachment is best effort after spawning and needs a supplied group root. The CLI call here supplies no such root. A limits field in the descriptor alone gives you no measured resource ceiling.

Changing the tier or runtime changes the interpretation of the file. Native workspace explicitly requests `--unshare-net` when networking is off. Native passthrough launches directly with inherited environment and can't enforce these mount or network restrictions. Flatpak goes through its own planner. For example, its filesystem options use the source path and don't reproduce our two-path remapping.

A plan can show a Wayland socket that a launch leaves out. Planning can skip the existence check. At launch this planner expects a socket name like `wayland-0` under `XDG_RUNTIME_DIR` and rejects an absolute `WAYLAND_DISPLAY`. If the socket is missing, look for a warning and an omitted mount. Compare that rule with the [practice launcher](DESKTOP.md#chapter-inside-generix-practice), which deliberately carries an absolute display address across a change of runtime directory.

If the viewer fails, keep the original definition and compare the plan, warnings and exit status. Check the destination path and display request before considering broader access. Restoring the old descriptor affects future launches. It leaves an existing child unchanged and can't recover overwritten reports. That's a good reason to choose a read-only mapping before the first launch.

[Back to contents](#contents)
