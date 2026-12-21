---
id: host-tools
title: "Who can put the machine to sleep?"
label: "Host daemon"
precis: "Trace a power request from lilac-ctl through hostd, policy and the kernel."
type: task
reader: both
status: draft
part: system
order: 41
aliases:
  - lilac-hostd
  - hostd
  - hostd.sock
  - hostd v0
  - lilac-hostd protocol
  - power suspend
  - lilac-power-input
  - lilac-hostd --power-input
  - lilac-ctl power suspend
  - lilac-ctl power inhibitors
  - lilac-ctl power policy
  - lilac-os-bridge
covers:
  - cli:lilac-hostd
  - cli:lilac-ctl power
  - cli:lilac-ctl power status
  - cli:lilac-ctl power policy
  - cli:lilac-ctl power inhibitors
  - file:lilac-os/docs/hostd-protocol.md
  - file:lilac-os/lisp/hostd.lisp
  - file:lilac-os/lisp/hostd-power-audio.lisp
  - file:lilac-os/lisp/backends/system.lisp
  - file:lilac-os/lisp/backends/hostd-client.lisp
  - file:lilac-os/plugins/lilac-os-bridge/plugin.lisp
  - file:lilac-os/lisp/policy.lisp
---

# Who can put the machine to sleep?

`lilac-hostd` runs the host services that need privileges. It checks who made the request, applies policy and calls a provider. Start with these observations if a lid close did nothing. They leave the machine awake.

```sh
lilac-ctl providers
lilac-ctl power status
lilac-ctl power policy
lilac-ctl power inhibitors
```

If the first request fails, check `lilac-ctl service inspect lilac-hostd` and [[logs]]. A responding daemon may lack the provider. A policy can ignore the lid on AC while allowing sleep on battery. A client may have reserved time to finish a write. Wait for that job or ask its owner. Repeating a sleep request after a lost reply could suspend a newly awakened machine.

A policy needs an event. Use `lilac-ctl service inspect lilac-power-input` to check the supervised reader. In the graphical profiles it runs {cli:lilac-hostd} in `--power-input` mode. Starting a second copy can duplicate requests. See [[lilac-ctl#sleep|lid settings and undo]] and [[front-panel#battery|how the panel reads a missing gauge]].

## Which interface? {#providers}

- Use [[lilac-ctl|lilac-ctl]] with global `--hostd-sock PATH` for an alternate daemon. `net status`, `links`, `routes` and `dns` inspect networking. Changes include `up IFACE`, `down IFACE`, `dhcp IFACE` and `set-dns IP ... --search DOMAIN`. Record the previous resolver and route first. Dropping your only remote connection can prevent recovery.
- `audio status` identifies the nodes for `volume ID VALUE`, `mute ID on|off|toggle` and `default ID`. Save the old values. Sending an explicit state twice differs from toggling twice. Refresh the IDs after reconnecting hardware.
- `power backlight PERCENT [--device DEV]` and `power profile power-saver|balanced|performance` change hardware state. For sleep the grammar accepts `suspend --state mem|s2idle|deep|freeze|disk|hybrid-sleep`, with shortcuts including `hibernate`. Hardware support varies. Check the active session and lock readiness before considering sleep.
- `power inhibit REASON --seconds N` returns an ID for `power release ID`. The CLI accepts 1 through 86400 seconds. Reservations disappear on daemon restart. The separate authorization for `--force` concerns application inhibitors. Protected host operations still block sleep.

## Under the hood

### Predict the first socket {#provider}

Compare `(cl-lblm:parse-ctl-args '("power" "inhibitors"))` with the same arguments prefixed by `"--user"` in a development image with cl-lblm loaded. Both parse as power commands. Trace `suspend-os` in {file:lilac-os/lisp/backends/system.lisp} to the host client. The user switch selects a different init socket. It cannot turn an unprivileged process into a host administrator.

For the direct client, `lilac-hostd --ctl /run/lilac/hostd.sock ping` tests the control channel. Compare `providers`, `links`, `routes`, `dns`, `status`, `snapshots`, `power`, `audio` and `sessions`. Keep `shutdown` out of probes. The daemon's private `--epoch-job` entry belongs to its worker.

### Read the service definition {#options}

The `--serve` path uses `--socket` for the listening address. Compare `--sys-net-dir`, `--resolv-conf` and `--network-config` with the normal Linux interfaces, `/etc/resolv.conf` and `/etc/lilac/network.sexp`. `--no-auto-dhcp` disables automatic configuration and `--dhcp-timeout` takes seconds. Check `--os-generations-dir` against `/var/lib/lilac/os-generations`.

`--session-config`, `--policy`, `--auth-helper`, `--pam-service`, `--spawn-helper` and `--logd-socket` connect [[login-helpers|login]], authorization, [[boot-helpers|process launch]] and logging. Look for `/etc/lilac/session.sexp`, `/etc/lilac/policy.sexp` and `/etc/lilac/power.sexp`. The last stores event policy. Editing an event action cannot grant the caller permission to perform it.

## System design

The hostd v0 protocol uses one UTF-8 data expression per line over a Unix socket. For example, a client sends `(:id 1 :op :net-links :args nil)`. Match the ID and inspect `:ok` before using `:result`. The 64 KiB request cap, restricted reader and peer checks serve different purposes. A well-formed request can still be denied. See {file:lilac-os/docs/hostd-protocol.md} and compare the dispatch in {file:lilac-os/lisp/hostd.lisp}.

For a new sleep mode follow the parser, provider and inhibition checks through {file:lilac-os/lisp/hostd-power-audio.lisp}. Check the event source too. A desktop menu, lid event and command line should agree on hard blockers. Keep the [[pid1|supervisor]] responsible for process lifetime. Routing sleep through the supervisor's shutdown sequence risks tearing down the session the caller wanted to resume.
