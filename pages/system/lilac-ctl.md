---
id: lilac-ctl
title: "Who answers lilac-ctl?"
label: "Tracing lilac-ctl"
precis: "Locate a missing user service and distinguish a bad request from a denied one."
type: task
reader: both
status: draft
part: system
order: 40
covers:
  - file:lilac-init/lisp/main.lisp
  - file:lilac-os/lisp/world-commands.lisp
  - file:lilac-os/lisp/world-client.lisp
  - file:lilac-os/lisp/ctl.lisp
  - file:lilac-os/lisp/backends/system.lisp
  - file:lilac-os/lisp/hostd-session.lisp
  - file:lilac-os/image/hardware/mkosi.extra/etc/skel/.config/lilac/services.d/40-wireplumber.lisp
  - file:lilac-os/lisp/policy.lisp
  - file:lilac-os/image/hardware/mkosi.extra/etc/lilac/policy.sexp
  - file:lilac-init/lisp/protocol.lisp
  - file:lilac-init/lisp/socket.lisp
  - file:generix/apps/service-manager/backends.lisp
requires: []
verified: "2026-12-18 generix@023ee1c lilac-os@80b7f3f lilac-init@a2d78a9"
---

# Who answers lilac-ctl?

A missing service can be harder to diagnose than a failed one. Imagine that a report from a LILAC machine shows a working audio session, yet the list from `lilac-ctl services` has no WirePlumber. Before deciding the installation is broken, ask which list you read.

## Find the right supervisor {#scope}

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

On the hardware image look in {file:lilac-os/image/hardware/mkosi.extra/etc/skel/.config/lilac/services.d/40-wireplumber.lisp}. This is a template for a new home directory. It gives WirePlumber two dependencies, `:pipewire` and `:dbus-session`. An existing account's files can differ. In {file:lilac-os/lisp/hostd-session.lisp}, follow the launch of `cl-init --serve`. Its arguments point into the user's home at `.config/lilac/services.lisp` and `.config/lilac/services.d/`.

If WirePlumber were missing from the second list too, check whether the request reached that supervisor at all. A connection failure leaves the list unknown. A successful list with no matching row raises a different question about what definitions that instance loaded. A row marked waiting points you toward [[pid1|startup dependencies]].

## Under the hood

### Stop before the socket {#parse}

Read `parse-ctl-args` in {file:lilac-os/lisp/ctl.lisp}. The parser can turn arguments into data without sending anything. Here's a sample input to that function and part of the result.

```lisp
("--user" "--init-sock" "/example/user.sock" "--sexp"
 "service" "inspect" "wireplumber")

(:init-sock "/example/user.sock" :sexp t
 :command :service :subcommand :inspect :name :wireplumber)
```

The explicit socket wins. Without it the system default is `/run/cl-init/control.sock`. The user option normally uses `$XDG_RUNTIME_DIR/cl-init.sock`. If the helper can't supply a path, the parser falls back to `cl-init.sock` in the runtime directory for UID `1000`. On a shared machine, compare that assumption with `id -u` before treating a reply as yours. The `--sexp` option requests a Lisp-readable reply.

Put global options first. Swapping `--user services` to `services --user` produces a parser error. No permission change can make that input valid. You can use the parser to check a desktop client, too. Suppose [[services|Service Manager]] has picked the user supervisor. The direct connection breaks during a refresh. In {file:generix/apps/service-manager/backends.lisp}, `%lilac-cli-args-for-op` can rebuild the service listing as `--init-sock PATH --sexp services`. The socket is the one Service Manager chose. The switch for Lisp output tells the CLI to return a list the desktop can read. An empty list is a valid reply.

Try three other cases on paper. The same fallback can list `faults` and `gen list desktop`. It won't retry a restart. A missing reply can mean the first restart succeeded and only the acknowledgment got lost. Check the service's state and PID before deciding whether to act again. Logs have their own reason to stay off this fallback, which the next example exposes.

### Predict the destination {#route}

In {file:lilac-os/lisp/backends/system.lisp} the client routes operations to different providers.

- `services`, `faults` and `gen list` ask **cl-init** about services, decisions and generation slots.
- `world status` and `os list` ask **lilac-hostd** about the desktop selection and OS generations. The host daemon has its own `--hostd-sock` option.
- `logs --limit 20` tries **lilac-logd**. On a connection error the simple listing can fall back to recent supervisor records. A richer query like `logs --level warn --contains lock` requires the log daemon. It has a separate `--logd-sock` option.

Now predict what changes for `--user logs --limit 20`. Only the init destination changes. A responding log daemon can return the same records either way. If the simple listing succeeds and the filtered query cannot connect, check whether the first answer came from the fallback. That also explains how [[logs|Workbench Logs]] can be offline while a command still returns lines.

### What is the next word allowed to mean? {#names}

Find {cli:cl-init --ctl SOCKET logs} in the Handbook index. `SOCKET` stands for a path, and this name belongs to the supervisor program itself. In {file:lilac-init/lisp/main.lisp} the shortcut expands to `:recent-logs` with a limit of 50. Compare {cli:cl-init --ctl SOCKET list}. It becomes `:list-services`. The shortcut parser even accepts {cli:cl-init --ctl SOCKET generations} although the nearby usage line omits it. The list of shortcuts describes the parser. Permission to use the resulting request is a separate decision.

Now find {cli:lilac-ctl world save}. Suppose the active desktop is `gen-010` and someone has named a child `gen-011`. Does `--id gen-011` tell the builder where to start? Read `*world-commands*` in {file:lilac-os/lisp/world-commands.lisp}. It accepts both `--id` and `--base`. Follow `%ctl-execute-world` into `save-desktop-world` in {file:lilac-os/lisp/world-client.lisp}. The ID names the **child**. The base names the **parent**. Leaving out the base can select a [[generations#route|different login]].

You can check the spelling of {cli:lilac-ctl world discard} and {cli:lilac-ctl world publish} without making either request. The grammar lists permitted options. The code below it separately requires an explicit confirmation for the first operation and a channel for the second. The offline tests check these refusals. Avoid using a live write to discover the grammar.

### Run the offline cases {#offline}

With trusted sibling checkouts of lilac-os and lilac-init and their Common Lisp dependencies installed, run this from the Handbook root. Set `LILAC_OS_DIR` and `LILAC_INIT_DIR` to use other checkout paths.

```sh
sbcl --noinform --no-sysinit --no-userinit --script tests/system-offline.lisp
```

The script loads the source systems, parses the sample arguments and checks the policy decisions below. It exercises log queries in a disposable directory under `build/` and simulates recovery selections and service failures. Look for a final `[PASS]` line. It never starts the supervisor loop or calls a daemon. The service manifest in the test even names an imaginary executable.

## System design

### Who can see, who can act? {#permissions}

A Unix socket has file permissions. A daemon can also ask the kernel who connected and apply its own rules. Look at {file:lilac-init/lisp/socket.lisp}. PID 1 sets its control socket to mode `0666` for local inspection. A separate supervisor uses `0600`. In {file:lilac-init/lisp/protocol.lisp}, listing services and faults is read-only. Changing service state requires root or the supervisor's effective user ID on this transport. The same person can own the session supervisor and have only inspection rights on PID 1.

The host daemon evaluates its own rules in order, with a default denial in {file:lilac-os/lisp/policy.lisp}. Take the shipped hardware example in {file:lilac-os/image/hardware/mkosi.extra/etc/lilac/policy.sexp}. A sample peer in group `seat` can read World status and the OS list, yet receives a denial for OS rollback. A second peer in `wheel` gets a requirement to authenticate for that operation. Neither result confers any rights on the init socket.

When reporting a failure, include the parsed operation, destination, user scope and stage that failed. “Cannot connect”, “unknown service” and “permission denied” now give another person three different places to start.
