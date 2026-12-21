---
id: install-hooks
title: "What can I recover after a kernel upgrade?"
label: "Install and boot files"
precis: "Separate disk installation, the pre-upgrade snapshot and the EFI boot files."
type: task
reader: both
status: draft
part: system
order: 61
aliases:
  - lilac-install
  - lilac-sync-kernel
  - lilac-pre-upgrade-snapshot
  - lilac-kernel-sync
  - lilac-ctl os list
  - lilac-ctl os create
  - lilac-ctl os prune
  - lilac-ctl swap
  - Btrfs swap
covers:
  - cli:lilac-ctl swap
  - cli:lilac-ctl swap status
  - cli:lilac-ctl swap enable
  - cli:lilac-ctl swap disable
  - cli:lilac-ctl swap activate
  - file:lilac-os/lisp/local-swap.lisp
  - file:lilac-os/image/hardware/mkosi.extra/etc/lilac/services.lisp
  - file:lilac-os/image/reform/etc/lilac/services.lisp
  - cli:lilac-install
  - cli:lilac-sync-kernel
  - cli:lilac-pre-upgrade-snapshot
  - file:lilac-os/lisp/install.lisp
  - file:lilac-os/lisp/install-spec.lisp
  - file:lilac-os/scripts/lilac-sync-kernel
  - file:lilac-os/scripts/lilac-pre-upgrade-snapshot
  - file:lilac-os/lisp/host-bundle.lisp
---

# What can I recover after a kernel upgrade?

`lilac-pre-upgrade-snapshot` saves a Btrfs root before a package transaction. `lilac-sync-kernel` updates the EFI system partition after kernel changes. Start with `lilac-install --print-default-spec` for an installation plan. A saved root and a bootable kernel are separate recovery choices.

## Inspect the plan {#plan}

On hardware with the pacman hooks, start with read-only checks.

```sh
lilac-ctl os list
lilac-pre-upgrade-snapshot --dry-run
lilac-sync-kernel --dry-run
```

Check for a skip message. A successful exit can mean no action was needed. If the new kernel fails before [[boot-helpers|the root handoff]], compare the previous boot entry with the available kernel and modules. If the machine reaches a login but a service broke, inspect [[logs]] and the OS ledger. Keep a working boot option until both paths have been tested.

### When starting from an empty disk {#install}

`lilac-install --print-default-spec` prints input for review. `--disk DEV`, `--hostname NAME` and `--profile minimal|desktop|hardware` customize it. Save a copy and use `lilac-install --plan FILE` to check the proposed partitions, mount points and target against the actual machine. Stop there for this exercise.

`--apply FILE` requires `--yes-wipe-target`. It can erase the disk. `--mount-root DIR` changes the staging mount point. It does not redirect writes away from the selected device. A snapshot on the disk being wiped cannot serve as its backup. Review {file:lilac-os/lisp/install-spec.lisp} and {file:lilac-os/lisp/install.lisp} before provisioning.

### Where did swap go after reboot? {#swap}

Suppose you staged a host trial, added a local swap service and then rebooted. The next root already existed when you edited `/etc/lilac/services.d/`. That edit stayed on the outgoing root. Check **Running OS** and **Next boot** in [[epoch]]. Read `/proc/swaps` to see what the kernel is using now.

On a host with the `lilac-local-swap` service, a local administrator can inspect both the running state and the shared boot choice.

```sh
doas lilac-ctl swap status
```

The controls apply to one existing file, `/var/lib/lilac/local-swap/swapfile`. The administrator must first prepare that file for swap. Its directory must be a dedicated root-owned Btrfs subvolume with mode 0700 on the separate LILAC volume. The file must be root-owned with mode 0600 and a single link. Check the storage policy before opting in. On an unencrypted volume, paged memory can reach disk in plain text.

- {cli:lilac-ctl swap enable} activates the area and records the boot choice after success. If a local service already activated the same file, check that both fields are true before retiring that service on this root.
- {cli:lilac-ctl swap disable} clears the boot choice. Live swap stays available until shutdown. After a convenient reboot, check for other activation mechanisms. Older roots can still have their own services.
- {cli:lilac-ctl swap activate} applies the saved choice once. A stopped service can indicate a successful exit. Use {cli:lilac-ctl swap status} to check both fields again.

All four operations require local administrator access. They leave the size, contents of the swap header, zswap configuration and other swap areas under separate control. Older images without this service cannot use the shared setting.

## Under the hood

### Predict the next boot {#swap-choice}

In {file:lilac-os/lisp/local-swap.lisp}, compare the `:enable` and `:activate` branches of `%local-swap-apply`. Only the first can create `boot-enabled`. The marker lives beside the swap file. Predict the result of disabling swap after a host trial is staged. The current kernel can still report **active**, while the new root sees **disabled** when its service runs.

Compare {file:lilac-os/image/hardware/mkosi.extra/etc/lilac/services.lisp} and {file:lilac-os/image/reform/etc/lilac/services.lisp}. The hardware boot mounts the volume before starting services. The Reform waits for `:mount-local`. Neither login nor host confirmation depends on successful swap activation.

### Predict a skipped snapshot {#before}

Read {file:lilac-os/scripts/lilac-pre-upgrade-snapshot}. With `--root-fstype ext4 --dry-run` expect a skip even if hostd is present. On Btrfs it also checks the host socket and executable. `--hostd-sock PATH` changes the presence check. The later invocation uses `--ctl PATH` to select the client and does not forward that socket override.

`/etc/lilac/pre-snapshot.conf` accepts `KEEP`, `STRICT` and `SKIP`. The default retention is eight. `--keep 0` disables pruning. `--id SLUG` overrides the UTC-based name. `--read-targets` takes package names on stdin for the description. `--strict` makes a creation failure fatal to the helper. A prune failure still leaves the new snapshot. Check the actual transaction result separately.

### Predict the selected kernel {#after}

In {file:lilac-os/scripts/lilac-sync-kernel}, compare two module directories with different modification times on their `vmlinuz` files. Automatic selection follows the file timestamp. `--kver VERSION` selects explicitly. `--modules-root`, `--boot-dir` and `--efi-dir` default to `/usr/lib/modules`, `/boot` and `/efi`. Without `loader/entries/lilac.conf` under the EFI directory the script skips sync.

## System design

The hardware payload in {file:lilac-os/lisp/host-bundle.lisp} includes the two pacman hooks on x86. The kernel helper maintains `lilac-previous.conf` and writes a boot entry that combines microcode where available, the common LILAC initrd and a kernel-specific modules archive. Hostd owns the OS snapshot ledger. Restoring a root does not rewrite the EFI partition. Verify that the selected kernel can mount that root before retiring either fallback. A desktop [[generations|World trial]] changes a third selection.
