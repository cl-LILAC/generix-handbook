---
id: login
title: "What starts after you sign in?"
label: "From login to desktop"
precis: "Count three desktops and two supervisors. See which one keeps the old environment."
type: task
reader: both
status: draft
part: system
order: 15
covers:
  - file:generix/lisp/local-listener.lisp
  - app:epoch
  - sym:report-trial-ready
  - file:generix/lisp/world.lisp
  - file:generix/lisp/world-session.lisp
  - file:generix/apps/workbench/workbench-mcp.lisp
  - file:lilac-os/image/desktop/mkosi.extra/etc/lilac/services.lisp
  - file:lilac-os/image/desktop/mkosi.extra/etc/lilac/session.sexp
  - file:lilac-os/image/reform/etc/lilac/session.sexp
  - app:generix-terminal
  - sym:session-pure-kms-p
  - file:lilac-os/lisp/ctl.lisp
  - file:lilac-os/lisp/backends/system.lisp
  - file:lilac-os/lisp/backends/hostd-client.lisp
  - file:lilac-os/lisp/hostd.lisp
  - file:lilac-os/lisp/hostd-session.lisp
  - file:lilac-os/lisp/world-storage.lisp
  - file:lilac-os/lisp/generations.lisp
requires: []
verified: "2026-12-18 generix@83b63cc lilac-os@80b7f3f"
---

# What starts after you sign in?

A new desktop has arrived. A colleague signs in and sees the update. Your second login shows it too. Your original desktop is still open, locked. Which of the new desktops depends on a supervisor that was already running before the update?

We can answer this without a second computer, a password or a reboot. We'll give the program that plans a LILAC session a substitute for its last step. Whenever it would start a process, our substitute will write down the request.

## Start with one report {#report}

On a managed desktop open the [[inside-generix#query|Listener]]. Evaluate this one line. Keep the answer local.

```lisp
(list (uiop:getenvp "XDG_SESSION_ID") (generix.world:generation-id) (sb-posix:getpid))
```

Read the complete result in the **=>** footer as **login**, **build**, **process**. A chip for `NIL` can represent one item in a longer list. One possible answer is `("sess-8" "gen-011" 2307)`. That tells you which desktop is interpreting this question. Compare the middle item with **RUNNING DESKTOP** and **NEXT LOGIN** in [[generations#status|Epoch]]. In a source checkout expect `NIL` for the middle item. The Handbook's `make try-desktop` starts with a fresh environment. Both login and build should be `NIL` there. A manual nested launch can inherit the outer session name. A name by itself is weak evidence.

Away from LILAC, use the letters and numbers below. The experiment starts **after** account selection. The desktop image ships a greeter for one seat. We're giving the session provider three hypothetical seats so we can keep the first login alive through the next two.

## How many programs will start? {#predict}

A seat is a place to sit down and use the machine, with its own input and display. A user ID names an account. A login connects the two for a while.

1. Account **4100** signs in at A. The selected desktop is `gen-010`. A locks the screen.
2. The administrator changes the default for future logins to `gen-011`. Neither account has a personal override.
3. **4100** signs in at B. Account **4200** signs in at C.

Draw three boxes for the three desktops. Now draw a small circle for each copy of the program that looks after a user's background services, the **user supervisor**. Would you draw one, two or three?

## Read the launch requests {#launches}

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

## Under the hood

### The first process has a surprising name {#greeter}

Start in {file:lilac-os/image/desktop/mkosi.extra/etc/lilac/services.lisp}. The [[pid1#graph|greeter service]] runs `lilac-ctl greeter --seat seat0 --vt 1 --loop`. This is another job for the [[lilac-ctl#scope|control program]]. It runs as the greeter user. Read `run-greeter-session` in {file:lilac-os/lisp/ctl.lisp}. It can wait for an existing session on that seat and virtual terminal to end.

Follow `login-os-session` through {file:lilac-os/lisp/backends/system.lisp} to {file:lilac-os/lisp/backends/hostd-client.lisp}. It becomes a `:session-login` request to **lilac-hostd**, the host daemon. In {file:lilac-os/lisp/hostd.lisp} find the matching operation, then `provider-login-session` in {file:lilac-os/lisp/hostd-session.lisp}. The normal password path resolves the account and verifies the login before choosing a compositor.

### Which executable? {#choose}

In {file:lilac-os/image/desktop/mkosi.extra/etc/lilac/session.sexp} you'll see a compositor path containing `gen-001`. On the same screen find `:manage-compositor` and `:generation-slot`. Is this desktop stuck on version 001?

On MNT Reform 2 ({file:lilac-os/image/reform/etc/lilac/session.sexp}), `:default-session` selects `:kms-minimal` (`--backend kms --minimal`, `GENERIX_HAL_BACKEND=kms`, `LILAC_SESSION_PROFILE=minimal`, with no `XDG_SESSION_TYPE=wayland`). That Pure KMS Minimal session boots straight onto DRM/KMS with zero Wayland or wlroots overhead, defaults to the `:casio-lcd` monochrome theme (when no user theme is saved), keeps the slim 24px top bar always visible without a bottom Front Panel or tiled titlebars, lands on a clean desktop, and routes both `Super+Return` and `Super+c` (`cadrlet`) directly into Generix's native {app:generix-terminal} PTY window (which performs dirty-row partial GPU texture uploads and 0 Hz idle scanout). Full Wayland `:generix`, legacy Wayland `:minimal`, `:kms`, and `:kms-bridge` remain selectable at the greeter.

For the ordinary managed login with no command override, `%session-resolve-compositor-spec` consults the slot. Trace `%world-login-selection` into {file:lilac-os/lisp/world-storage.lisp}. A personal ledger can take precedence. The launch check can also reject an incompatible installation and look for a compatible recovery choice. A resolved generation supplies its own command, working directory information and environment. The configured compositor is a fallback when no selection supplies a command. A failed integrity check can stop login.

In our example `stage-os-generation` in {file:lilac-os/lisp/generations.lisp} writes the descriptors under a temporary root. Their commands name files that don't exist. We wanted to know what the host would ask to launch. The example provides no evidence about the contents of an installed generation.

### Where did row 3 come from? {#reuse}

Return to `provider-login-session`. It prepares the runtime directory using the **user ID**. It passes the selected generation environment to `%session-ensure-user-supervisor`. For A the latter asks for a user instance of `cl-init --serve`, giving it a socket and manifest paths. For B it finds an existing live entry keyed by 4100 and returns the earlier process ID. Nobody runs the new environment through that process again.

The provider still calls `%session-open-compositor` for B. The desktop launch combines the compositor settings with B's generation environment. That's why our recorder saw `gen-011` on row 3. The real host records the compositor's process ID on the **session**.

The recorder replaces the final spawn via `:spawn-fn`. Its numeric replies stand in for processes that remain available. It uses the real launch helpers and checks the account lookup, including the case of a locked session. It omits authentication, home setup, process execution, generation pins and trial accounting. The logout prediction follows `%session-close-record`. The experiment checks the decision about other sessions and never asks the operating system to terminate anything.

## System design

### Which key identifies the thing you want? {#identity}

Suppose a trial at B needs to report a successful first frame. Using the supervisor's login name would identify A. Using the user ID could identify **either** A or B. Using the build would confuse B with C. Follow {sym:report-trial-ready} in {file:generix/lisp/world-session.lisp} to `%session-world-ready` in the host. The host can check the session ID, generation, user and sending process against the compositor it launched. The [[generations#ready|stability test]] comes later.

Now look at `workbench-mcp-socket-path` in {file:generix/apps/workbench/workbench-mcp.lisp}. One default is a fixed name beneath `XDG_RUNTIME_DIR`. Our A and B share that directory. A path chosen that way can't tell those two desktops apart. On older images the second Workbench server could remove the first one's address. The first Agent Bus could still be answering at its usual address. One agent could now be reading A's windows and B's files.

The current listeners share the checks in {file:generix/lisp/local-listener.lisp}. The second server refuses a live socket. This preserves the first listener. It still leaves a client pointed at A when you may be looking at B. Each service starts independently.

Give each session distinct private paths for `GENERIX_MCP_SOCKET` and `GENERIX_WORKBENCH_MCP_SOCKET` **before either desktop starts**. Configure each client to match. [[agent-tools#practice|Compare the serving process with the Listener]] before giving an agent a task. If you can't tell the sessions apart, keep the agent out of both.

Here's a useful review question for a new background tool. Would you expect a second copy when the same person signs in at another seat? A file synchronizer might reasonably cover both sessions. An input controller needs a particular desktop. A tool that shows you both needs separate records for the account and each session, and a way to report when one of those sessions has disappeared.
