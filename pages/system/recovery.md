---
id: recovery
title: "Which change would you undo?"
label: "Recovery decisions"
precis: "Read desktop and OS trial records and check whether a restore point still matches."
type: task
reader: both
status: draft
part: system
order: 60
covers:
  - file:lilac-os/lisp/world-storage.lisp
  - file:lilac-os/lisp/hostd-session.lisp
  - file:lilac-os/lisp/world-client.lisp
  - file:lilac-os/lisp/install.lisp
  - file:lilac-os/lisp/hostd-providers.lisp
  - file:lilac-init/lisp/initrd.lisp
  - file:lilac-init/lisp/supervisor.lisp
  - sym:report-trial-ready
requires: []
verified: "2026-12-18 generix@bb92f7f lilac-os@04f60be lilac-init@a2d78a9"
---

# Which change would you undo?

The safest time to understand recovery is while the machine still works. We'll take the same report three ways and decide what we'd want to recover. All the IDs below are examples. Leave the real selections alone.

## Draw a line around the problem {#triage}

- **One service keeps exiting.** In our [[services|sample case]] the synchronizer reported a database lock on the old desktop. The new desktop hadn't run yet. Changing the next login wouldn't establish who holds the lock. Preserve the first warning and investigate the service and its data.
- **One account can no longer reach a working desktop.** If the greeter works and the failure follows a change in that account's desktop selection, find its trial record. Another account's success is useful evidence because personal choices can differ. A previous desktop is a plausible recovery candidate. A shared startup preference in the same home could still break both versions.
- **The machine can't get as far as the greeter.** First distinguish a failed early boot from a [[pid1|waiting login service]]. If the root filesystem can't be selected, a personal desktop rollback can't help. If the host supervisor can report a waiting greeter, the machine has already progressed further.

These choices have different owners. A service may have its own managed generation slot. The host daemon governs the desktop launched for an account. Early boot code chooses an OS root for the machine. Keep a copy of the exact status reports with the affected account, running IDs, first failure and last known success. A change to the machine-wide boot choice deserves evidence at that scope.

## Read a desktop trial as a timeline {#trial}

Take the initial [[generations#status|desktop report]] and suppose the candidate is about to start.

```text
Next login gen-011    Known good gen-010    Trial gen-011    Failures 0
```

In a sample trial with a 15-second grace interval, imagine the first committed frame arrives four seconds after the timer starts. At second 16 the compositor crashes. Had it already passed the test?

**No.** There are two intervals. The first limits how long startup has to report readiness. The first accepted report begins another full interval for stability. Here that deadline is second 19. An additional report at second 12 wouldn't push it back. The host daemon must observe the ready compositor survive the deadline to promote it automatically.

After this failure expect a count of one. Suppose the next attempt never draws a frame and the readiness deadline expires. With the default limit of two and a valid fallback, the next selection becomes `gen-010`. The ledger marks `gen-011` unhealthy, clears the trial and resets its failure counter. **A zero after recovery can hide a pair of failures.** Read the selected ID and unhealthy list too.

## Under the hood

### Why a clean exit can still matter {#outcome}

Follow {sym:report-trial-ready} into the host's session logic in {file:lilac-os/lisp/hostd-session.lisp}. An exit with code zero before readiness can count as a failed launch. The user got no usable desktop. An orderly exit with code zero after readiness can count as logout, leaving a short trial undecided. A caller can't keep an unready program alive indefinitely by replaying readiness messages from an old session.

In {file:lilac-os/lisp/world-storage.lisp}, `%world-current-trial` checks the selected ID, trial ID and trial token. Why a token when the name already agrees? Imagine cancelling a trial, then trying the same generation again. A late exit from the first attempt has the right name but belongs to a different decision.

On success `%world-promote` moves the previous known good into `:previous-good` and makes the candidate known good. This changes how a rollback target is chosen. With a trial pending, the implicit target is the known good. After promotion it's normally the previous good, with the active generation's parent as a further fallback. An explicit target takes precedence. The target must pass launch checks, and an unhealthy entry needs a new trial before it can earn trust again.

### Does this OS point belong to this desktop? {#epoch}

An **epoch** report relates a desktop to the OS recorded when it was saved. Consider these fields from a hypothetical `lilac-ctl world epoch gen-011` inquiry and a local OS descriptor.

```lisp
(:os-snapshot "os-004" :os-restore-id "local")
(:id "os-004" :restore-id "local" :restore-subvol "@restore-points/os-004")
```

Read `%world-restore-point` in {file:lilac-os/lisp/world-client.lisp}. The sample matches. Now change the desktop's tag to `"elsewhere"`. The answer becomes `:different`, even though the names agree. Two machines could each have numbered a point 004. Remove the local descriptor instead and the point is `:missing`. Without a recorded tag the reference is `:untracked`. Without a recorded OS ID there's no reference at all.

A match identifies a recorded source. It doesn't switch roots, prove the current writable filesystem has identical contents or recreate changes to home. The installation layout explains why. In {file:lilac-os/lisp/install.lisp}, the initial Btrfs generation uses writable `@root` and a read-only baseline at `@snapshots/os-001`. Later generations created through {file:lilac-os/lisp/hostd-providers.lisp} can have a read-only `@restore-points/<id>` and a separate writable boot target at `@snapshots/<id>`. Live ext4 media lack those Btrfs points.

## System design

### One more counter {#boot}

The early userspace program in {file:lilac-init/lisp/initrd.lisp} must choose a root before any desktop can report readiness. The [[lilac-ctl#offline|offline exercise]] calls `resolve-os-generation-boot` three times on invented descriptors, carrying the returned state forward. Both candidate paths are available and nothing confirms the trial between calls.

```text
Active os-005    Known good os-004    Trial os-005    Maximum trial boots 2

choice 1     os-005
choice 2     os-005
choice 3     os-004     os-005 marked unhealthy, trial cleared
```

The test models unconfirmed boot selections. It never mounts a filesystem. The [[pid1#budget|service retry count]] in {file:lilac-init/lisp/supervisor.lisp} and the desktop's readiness timer play no part in it.

There is still a connection between the two selections. A different root can change native libraries such as glibc or wlroots. At login, `%world-login-selection` rechecks desktop integrity and binary compatibility. If the selected desktop fails, it can look for a usable known good, previous good and, for a personal choice, the system known good. If none passes it reports a failure. The incompatible generation can remain available for inspection.

That's why a useful recovery report ends with two observations. Which OS actually supplied the libraries? Which desktop actually started with them? Compare those with the original report before attributing a remaining problem to the recovered code.
