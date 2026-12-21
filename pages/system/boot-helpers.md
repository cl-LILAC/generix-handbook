---
id: boot-helpers
title: "From the first root to a ready service"
label: "Boot helpers"
precis: "Locate a failed handoff between the initramfs, cl-init and lilac-spawn."
type: task
reader: both
status: draft
part: system
order: 51
aliases:
  - lilac-spawn
  - lilac-switch-root
  - lilac-initrd
  - LILAC_NOTIFY_FD
covers:
  - cli:lilac-spawn
  - cli:lilac-switch-root
  - file:lilac-init/c/lilac_spawn.c
  - file:lilac-init/c/lilac_switch_root.c
  - file:lilac-init/lisp/main.lisp
  - file:lilac-os/scripts/build-initrd.sh
  - file:lilac-os/lisp/hostd.lisp
---

# From the first root to a ready service

`lilac-switch-root` hands PID 1 to the installed system. `lilac-spawn` prepares an individual child process. Neither is a service to restart. If a service has a PID but its dependents keep waiting, inspect that service and its readiness setting before investigating the boot disk.

```sh
lilac-ctl services
lilac-ctl faults
lilac-ctl logs --limit 20
```

When no installed supervisor ever appeared, use the boot console and a known working entry. Compare the root selection and initrd with [[install-hooks]]. When one child fails repeatedly, return to [[service-manifests|the manifest]] and [[recovery]]. Save any local override before reversing it.

## Under the hood

### Change one launch argument {#ready}

Predict what happens if a service with a notification contract inherits an old `LILAC_NOTIFY_FD` but no FIFO. Read {file:lilac-init/c/lilac_spawn.c}. The helper removes that variable. With `--notify-fifo PATH` it supplies descriptor 3. The daemon writes `ready` followed by a newline after initialization. Compare the binding and provider startup in {file:lilac-os/lisp/hostd.lisp}. A successful exec alone cannot satisfy this contract.

The helper takes options followed by `-- PROGRAM ARGS...`. `--cgroup DIR` joins the group before running the program. `--cgroup-optional` turns a join failure into a warning. `--setsid`, `--tty DEVICE` and `--null-stdin` control session and terminal setup. `--chdir DIR`, `--clear-env` and repeated `--env KEY=VALUE` shape the environment. `--user USER` and `--group GROUP` select credentials. Compare the effective UID and directory with the permissions on the intended socket.

### Find the earlier handoff {#root}

The builder in {file:lilac-os/scripts/build-initrd.sh} stages `/init`, `/etc/lilac/initrd-mode` and `/usr/local/libexec/lilac-switch-root` into `lilac-initrd.cpio.zst`. Its helper takes positional `NEWROOT INIT [ARGS...]`. Walk the refusal paths in {file:lilac-init/c/lilac_switch_root.c} on paper. PID 1, an old ramfs or tmpfs, a different mounted filesystem and an executable new init are prerequisites. A missing target init stops the handoff before the old files are removed.

The optional [[lilac-ctl#resume|hibernate restore]] runs before the first filesystem mount. Even a temporary mount to select a Btrfs generation must wait. On a clean boot the initrd reports the activated swap partition in `/run/lilac-resume`. Follow the move of `/run` in the switch helper to see why the new host daemon can read that record.

## System design

The switch helper moves the early mounts, reclaims files on the old root and executes the real init in the new root. It cannot repair a missing storage driver. The installed [[pid1|cl-init]] then owns reaping, service ordering and restart decisions. Both a supervised daemon and an authenticated desktop can use the spawn helper. Their owners supply different credentials, readiness contracts and terminal policies. Changing a default in this small C program can therefore affect both boot and [[login]].
