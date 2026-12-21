---
id: pid1
title: "Why the greeter is waiting"
label: "Inside PID 1"
precis: "Walk the login dependencies, then predict which failure ends a restart loop."
type: task
reader: both
status: draft
part: system
order: 50
aliases:
  - cl-init
  - lilac-init
  - cl-init protocol
  - control.sock
  - cl-init v0
covers:
  - file:lilac-init/lisp/main.lisp
  - file:lilac-init/lisp/service.lisp
  - file:lilac-init/lisp/supervisor.lisp
  - file:lilac-init/lisp/manifest.lisp
  - file:lilac-os/image/desktop/mkosi.extra/etc/lilac/services.lisp
requires: []
verified: "2026-12-18 generix@83b63cc lilac-os@80b7f3f lilac-init@a2d78a9"
---

# Why the greeter is waiting

Imagine receiving these four service states from a machine that hasn't reached its login screen. Which service would you investigate first?

```text
greeter       waiting
lilac-hostd   running
seatd         starting
lilac-logd    failed
```

The log daemon has the most alarming status. The better lead for the missing greeter is **seatd**. We can explain why using the desktop virtual machine's shipped service declarations. Other images can have different sets of services.

## Which cl-init is this? {#program}

`cl-init` is the executable built by lilac-init. PID 1 takes the boot path and can enter initrd mode. Another invocation can check definitions with `--dry-run`, start a supervisor with `--serve` or send `--ctl SOCKET EXPR`. Use `cl-init --ctl /run/cl-init/control.sock ping` for the system instance. The user instance normally listens at `$XDG_RUNTIME_DIR/cl-init.sock`.

Compare `--manifest FILE` and `--manifest-dir DIR` with `/etc/lilac/services.lisp` and the configured service directory. `--socket PATH`, `--control-dev DEV`, `--console` and `--generations-root DIR` select local resources. In the v0 protocol a shortcut such as `list` sends a request with an ID, operation and arguments. Check the matching reply before assuming a process started. Follow [[boot-helpers]] for the difference between launching and reporting ready.

## Draw the path to login {#graph}

Open {file:lilac-os/image/desktop/mkosi.extra/etc/lilac/services.lisp}. A **manifest** is a set of declarations describing how to start programs, what they need and what to do when they exit. Find the entry named `:greeter`. Put a finger on `:dependencies` and trace each name backward.

```text
udevd → udev-trigger → seatd       → greeter
                     → lilac-hostd → greeter
```

There is one greeter. Both paths must reach it. After it appears, [[login#greeter|follow a login request to the desktop]]. Device management starts first. The trigger service brings existing devices into the picture. The seat daemon manages access to display and input devices. The host daemon provides the session operations the greeter needs.

A **waiting** service is held back before launch. A **starting** one may already have a process but still owes a signal of readiness. In the sample, seatd must satisfy the test `(:path "/run/seatd.sock")`. It has ten seconds. Look for evidence of the socket appearing or a readiness timeout in subsequent records.

What about **lilac-logd**? Both the greeter and host daemon list it in `:wants`. That brings a registered logging service into the startup order without requiring it to become healthy. If seatd reaches running while logging stays down, the greeter can start. If seatd fails, the greeter can acquire a failure of its own without ever executing. In the latter case an exit code for the greeter would be the wrong evidence to look for.

## Under the hood

### Who launches the launcher? {#loop}

The Linux process with ID 1 has special duties. It has to get the machine far enough to run ordinary services and collect the exit status of orphaned processes it inherits. On this image those duties belong to **cl-init**, a Lisp program. In {file:lilac-init/lisp/main.lisp}, `%boot-pid1` sets up early mounts, reads startup options and prepares the supervisor. The supervisor also has a smaller role available to a [[lilac-ctl#scope|user session]].

In {file:lilac-init/lisp/service.lisp}, `resolve-start-order` first collects all the named targets, their hard dependencies and registered wants. Then it orders that set, detecting cycles. A third kind of relationship, `:after`, affects order only when both services are already in the set. If you replace a hard dependency with an ordering hint in your drawing, you lose both the guarantee of including the other program and the readiness check.

Startup remains an ongoing decision. Read `supervisor-step` in {file:lilac-init/lisp/supervisor.lisp}. One pass handles pending signals, control requests and device events, reaps orphans when configured and checks the services. That last step can let a waiting service run, recognize a timeout or notice a scheduled retry is due. The machine can still answer an inspection request while a program takes seconds to become ready.

### What counts as ready? {#readiness}

In our manifest, udevd has a path test too. The trigger and host daemon use `:notify-fd`, which requires a notification from the program. The greeter uses `:immediate`. Once launched successfully it can be counted as running before anyone has seen a login prompt. Another available mode, `:control-ack`, waits for an explicit acknowledgement through the control protocol.

Each test can miss something. A path can outlive its creator. A child can send a notification before its last initialization step. When a service shows running but the feature doesn't work, inspect the gap between that service's readiness promise and the operation you actually need.

### Count the attempts {#budget}

Return to the [[services#find|sample synchronizer]]. Its logs summarized a restart budget. Here's a separate teaching declaration for the real supervisor's failure logic. This is test data, with no executable behind it.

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

The [[lilac-ctl#offline|offline script]] supplies four failure reports directly. It checks the actual delay records and answers the fault with `:mark-failed`. The pending list empties while the service remains failed, exactly as in Service Manager. It never waits for a timer or launches a child, so this exercise tests the decisions only.

## System design

A supervisor separates the installed declaration from the current process and from the policy decision after a failure. For example, `reload-service-manifests` in {file:lilac-init/lisp/manifest.lisp} adds new definitions and updates stopped services with no live PID. It skips active ones. Editing a file and reloading declarations can leave a running instance entirely unchanged.

A further decision comes before ordinary backoff. A service with a trial generation can exhaust its trial budget and fall back to a known version. That's a different counter from the three retries above. The desktop and boot environment have their own tests for success. We'll use [[recovery|three recovery decisions]] to work out which one could actually help.
