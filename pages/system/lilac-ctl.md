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
aliases:
  - lilac-ctl world
  - lilac-ctl gen
  - lilac-ctl --user
  - poweroff
  - halt
  - shutdown
  - reboot
covers:
  - file:lilac-init/lisp/main.lisp
  - file:lilac-init/lisp/initrd.lisp
  - file:lilac-os/lisp/world-commands.lisp
  - file:lilac-os/lisp/world-client.lisp
  - file:lilac-os/lisp/ctl.lisp
  - file:lilac-os/Makefile
  - file:lilac-os/lisp/backends/system.lisp
  - file:lilac-os/lisp/hostd-session.lisp
  - file:lilac-os/lisp/hostd-power-audio.lisp
  - file:lilac-os/lisp/hostd.lisp
  - file:lilac-os/docs/hostd-protocol.md
  - file:lilac-os/image/hardware/mkosi.extra/etc/skel/.config/lilac/services.d/40-wireplumber.lisp
  - file:lilac-os/lisp/policy.lisp
  - file:lilac-os/image/hardware/mkosi.extra/etc/lilac/policy.sexp
  - file:lilac-init/lisp/protocol.lisp
  - file:lilac-init/lisp/socket.lisp
  - file:generix/apps/service-manager/backends.lisp
requires: []
verified: "2026-12-18 generix@83b63cc lilac-os@80b7f3f lilac-init@a2d78a9"
---

# Who answers lilac-ctl?

`lilac-ctl` routes service requests to cl-init, log queries to lilac-logd and host operations to lilac-hostd. Start with `--help` or `--sexp status`. The installed poweroff, reboot, halt and shutdown links can request real power changes. Use the client by its own name for inspection.

A missing service can be harder to diagnose than a failed one. Imagine that a report from a LILAC machine shows a working audio session, yet the list from `lilac-ctl services` has no WirePlumber. Before deciding the installation is broken, ask which list you read.

## Choose a command family {#families}

- Follow [[services]] for `services` and `service inspect NAME`, [[service-manifests]] for `import-unit` and `reload`, [[recovery]] for `faults` and `fault resolve`, and [[logs]] for `logs` and `log-submit`.
- Follow [[host-tools]] for `providers`, `mounts`, `net`, `audio` and `power`, [[login-helpers]] for `auth`, `do`, `session` and `greeter`, and [[guests]] for guest planning.
- Follow [[next-login]] for `world`, [[generations]] for the older `gen` slot interface, [[packages]] for `pkg`, [[install-hooks]] for `os` and [[transfer]] for the administrator's `replica` entry. The latter dispatches before the normal global option parser.

### Read the options by destination {#options}

- **Supervisor.** `service inspect NAME` reads one service. `start`, `stop` and `restart` change its lifetime. For `reload`, compare `--path FILE` and `--dir DIR` with the active manifest and drop-ins. For `import-unit UNIT`, check `--name SLUG`, `--instance STR` and `--dropin-dir DIR` in the preview. `--enable` requests autostart. Review the destination with `--out PATH` before using `--write`. A later `--reload` affects the running supervisor.
- **Logs.** Narrow `logs` with `--source`, `--level`, `--subsystem` and `--contains` before raising `--limit`. `log-submit LEVEL SUBSYSTEM MESSAGE` adds a record. Check the target socket first.
- **Desktop.** `world save --base BASE --id ID --description TEXT` names two generations. Only the base identifies the starting point. For publication, `world publish ID --channel CH` accepts `--registry NAME`, `--registries-config FILE` and `--signing-key FILE`. `--no-latest` leaves the channel default alone. It still publishes.
- **System slots.** In the older `gen` interface compare `remote-list` with `pull SLOT --plan` for the selected slot, registry, architecture and channel. `--allow-abi-mismatch` and `--unsigned` can hide reasons to refuse an install. Prefer compatible signed inputs. Activation options include `--grace` and `--max-failures`. `--no-trial` skips probation. For registry `gc`, review `--keep` and `--grace` in the dry run before considering `--apply`.
- **OS.** `os create ID` accepts `--source`, `--description` and `--pinned`. `os activate ID` changes the next boot. Check `--max-boots` and avoid `--no-trial` while investigating. Check the running system before `confirm`. Inspect the fallback before `rollback`, `delete` or `prune --keep N`.
- **Local swap.** [[install-hooks#swap|Compare live swap with the next boot]] using `swap status`. This family runs locally with administrator access. It rejects `--user` and socket overrides. The one-shot boot service uses `swap activate` to honor an earlier opt-in.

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

## Why did closing the lid do nothing? {#sleep}

Save your work and keep the lid open. These queries leave the machine awake.

```sh
lilac-ctl power status --sexp
lilac-ctl power policy
lilac-ctl power inhibitors
lilac-ctl services
```

Find `:targets` under `:sleep-capabilities` in the {cli:lilac-ctl power status} reply. If you see `:mem`, compare `:lid-battery` with `:lid-ac` in {cli:lilac-ctl power policy}. Both start at `:ignore`. Check `:ac-online-p` as well. Unknown power, an active external display or a missing lid switch can explain why the laptop stayed awake. An inhibitor can also block the transition. Leave other people's inhibitors alone.

Look for **lilac-power-input** in the service list. A running reader needs a kernel input device advertising `SW_LID`. The Classic Reform 2 keyboard can advertise power and sleep buttons without any lid switch. Both use the button setting. A missing battery reading on this model warrants a check for the `reform2_lpc` kernel driver. See [[front-panel#battery|the battery gauge]].

To enable lid sleep on battery, first record your policy, make sure you know how to wake the machine and set a {setting:lock-passphrase}. As root or an authenticated wheel member, run `lilac-ctl power policy set lid-battery mem`. Restore your previous value to undo it, usually `lilac-ctl power policy set lid-battery ignore`. A change applies to future events. Avoid sending test events on a working machine because they can put it to sleep.

## Under the hood

### Stop before the socket {#parse}

Time `lilac-ctl --help` to include the cost of starting the client without waiting for a supervisor. The `build-ctl` target in {file:lilac-os/Makefile} saves an uncompressed Lisp core. It uses more space on disk and avoids decompressing the core on each invocation. The long-running daemons have their own build targets.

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

### Predict a lid decision {#lid-decision}

In a Lisp session with CL-LBLM loaded, try the same policy with three different power readings. Predict which reading permits sleep. This calls a pure decision function.

```lisp
(loop for source in '(t nil :unknown)
      collect (cl-lblm:power-policy-action
               '(:lid-ac :ignore :lid-battery :mem) :lid-close source))
```

Expect `(:ignore :mem :ignore)`. The provider in {file:lilac-os/lisp/hostd-power-audio.lisp} samples the power source. Follow `:power-event` in {file:lilac-os/lisp/hostd.lisp} to see the additional display, inhibitor and session lock checks. The supervised reader runs `lilac-hostd --power-input` in a separate process and sends edges over the host socket. It never writes a kernel sleep state.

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

### Why is disk sleep missing? {#resume}

A kernel may list `disk` under `:states` while leaving it out of `:targets`. Check `:resume-storage`. A ready configuration uses a dedicated GPT swap partition on the fixed root disk, an offset of zero pages and enough free swap to cover physical memory. Zram and files, including Btrfs swap files, cannot satisfy these checks.

The matching initrd in {file:lilac-init/lisp/initrd.lisp} must process `lilac.resume=PARTUUID=<GUID>` **before** mounting a filesystem or choosing a Btrfs generation. It attempts to restore a saved image and hands off an activated swap partition on a clean boot. Changing a desktop alone won't install that initrd. Keep the storage trusted and never mount a hibernated system's filesystems elsewhere. Read the storage and recovery instructions in {file:lilac-os/docs/hostd-protocol.md} before planning a change.

### Who can see, who can act? {#permissions}

A Unix socket has file permissions. A daemon can also ask the kernel who connected and apply its own rules. Look at {file:lilac-init/lisp/socket.lisp}. PID 1 sets its control socket to mode `0666` for local inspection. A separate supervisor uses `0600`. In {file:lilac-init/lisp/protocol.lisp}, listing services and faults is read-only. Changing service state requires root or the supervisor's effective user ID on this transport. The same person can own the session supervisor and have only inspection rights on PID 1.

The host daemon evaluates its own rules in order, with a default denial in {file:lilac-os/lisp/policy.lisp}. Take the shipped hardware example in {file:lilac-os/image/hardware/mkosi.extra/etc/lilac/policy.sexp}. A sample peer in group `seat` can read World status and the OS list, yet receives a denial for OS rollback. A second peer in `wheel` gets a requirement to authenticate for that operation. Neither result confers any rights on the init socket.

When reporting a failure, include the parsed operation, destination, user scope and stage that failed. “Cannot connect”, “unknown service” and “permission denied” now give another person three different places to start.
