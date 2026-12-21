---
id: transfer
title: "How much of this machine should travel?"
label: "Transfer"
precis: "Choose what leaves the machine and predict what a recipient can safely try."
type: task
reader: both
status: draft
part: system
order: 75
covers:
  - file:generix/apps/epoch/views.lisp
  - file:generix/apps/epoch/operations.lisp
  - file:generix/apps/epoch/herbarium.lisp
  - file:generix/lisp/hostd-client.lisp
  - file:lilac-os/lisp/epoch-inventory.lisp
  - file:lilac-os/lisp/epoch-approval.lisp
  - file:lilac-os/c/lilac_approve.c
  - file:lilac-os/lisp/replica.lisp
  - file:lilac-os/lisp/replica-envelope.lisp
  - file:lilac-os/lisp/replica-storage.lisp
requires: []
verified: "2026-12-18 generix@83b63cc lilac-os@80b7f3f"
---

# How much of this machine should travel?

A second machine needs your fix to a window command. Does it also need your password database? In **Transfer** in [[epoch]], that question matters even with **Leave /home on each machine** selected. The password database lives on the root filesystem.

For a code change, start at **Send desktop**. For a recovery copy that must include packages and files from the operating system, consider **Replicate system**. If you are still trying to work out which files changed, **Source changes** can compare a local working copy without uploading it.

## Predict the controls {#exercise}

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

## Read the review twice {#review}

Publication runs under your account with its configured publisher credentials. A **Development checkout** goes further than sending retained bytes. **Build and publish** runs the build from the named local sources under your identity. Trust those sources and check the new ID. An absolute pathname in a review leaves room for changes to the files before the build.

Private export needs an installed host with compatible support, a configured exchange, paired peers and separate Btrfs subvolumes for root, `/home` and `/var/lib/lilac` on the same filesystem. An older host may still show desktops while lacking approval or replication support. For the administrator’s prerequisites see {file:lilac-os/docs/epoch.md}.

**Review private export…** describes the proposal. **Request OS approval** would hand it to the host. For an intended operation the second review belongs on the LILAC OS text console on VT 12, reached with `Ctrl+Alt+F12`. Compare the request code and account. For export also compare the desktop digest, root source, peer and home scope. If anything differs, cancel with `Esc`. The approval console should say **LILAC OS / SINGLE ACTION APPROVAL / VT 12**. It asks for the displayed account’s login password. If VT 12 is already in use or shows an ordinary login prompt, stop. Never enter this password in Epoch. If you suspect a fake screen or compromised input path, stop and use a trusted administrative session.

**Cancel request** applies while approval is pending. The request expires after 90 seconds. Once **Running on host** appears, closing the window cannot undo the work. If the connection breaks, check **Activity** and refresh inventory before considering another request. A missing reply leaves the outcome uncertain.

Read the administrator’s dispatch in {file:lilac-os/lisp/replica.lisp} before setting up a peer. The four requests require root and the expected mount boundaries. `lilac-ctl replica list` reports machine and trusted peers. `init NAME` creates a public card. Verify its digest independently before `trust CARD SHA256`, which authorizes a privileged sender and recipient. `exchange UID` establishes a transfer directory for that account. None of those steps selects a desktop to send.

## Under the hood

### What can change between reviews? {#stale}

Start with `send-plan` and `system-plan` in {file:generix/apps/epoch/operations.lisp}. Both build a preview containing display lines and a function to call later. `accept-plan` requires the same plan object to be current. The fixture replaces a preview with an identical-looking one and invokes the old handler with a harmless action. It gets “This plan changed” and neither action runs. This protects against a stale button. It says nothing about files changing on disk.

Now keep the preview open and change the destination. Selecting another registry cancels the review. Editing the channel can leave the review on screen. The handler compares the registry object and the current channel with the ones it showed you and stops with **Publication destination changed**. Review the new pair before proceeding. In contrast, the pull command you copy for a second machine deliberately omits your configuration path. Its registry name will be resolved against the recipient’s own keys.

Publication asks Herbarium to preserve the current channel default. A new channel starts with its first release. After upload, `verify-publication` in {file:generix/apps/epoch/herbarium.lisp} checks the signed index for the expected digest. A failed receipt check can happen **after** publication. Inspect the signed entry before trying again. See [[herbarium]] for the recipient’s checks.

For private export, follow the arguments assembled by `replica-info` in {file:generix/apps/epoch/views.lisp}. The client sends the desktop ID, digest, peer, source, home flag and restore identity, together with session and expected state. {file:generix/lisp/hostd-client.lisp} can retry a status query using the request ID. It does not silently repeat the submission.

On the host, `%epoch-actor` in {file:lilac-os/lisp/epoch-approval.lisp} checks the calling process and UID against the active managed compositor session and checks policy. Stock policy lets wheel users request system operations. The daemon validates the operation’s fields and builds its own description. The separate helper in {file:lilac-os/c/lilac_approve.c} handles the console interaction and uses PAM authentication. The desktop receives no reusable privilege.

Suppose the next login changes from `gen-011` to `local-012` during review. Digest A still matches. Should export proceed? Look up `:login` in `%epoch-state` in {file:lilac-os/lisp/epoch-inventory.lisp}. It is part of the expected state alongside running and trial selections. The host rechecks identity, authority, state and plan before applying the decision. The changed login invalidates this request. Refresh and review again. Ordinary writes into a running root can still occur until the actual snapshot.

## System design

### Follow the file across three decisions {#receipt}

**Export** creates one encrypted `.epoch` file in the sender’s exchange outbox. The host checks the installed desktop and archive. The root stream includes files such as logs stored inside that root. Separate log volumes, nested subvolumes, EFI and running processes stay behind. Someone must arrange delivery of the completed file to the recipient’s inbox. Epoch has no automatic network delivery step.

**Receive** is another privileged decision. At this point the reviewer chooses an inbox file and expected sender. Read the short field list for `:replica-import` in {file:lilac-os/lisp/replica.lisp}. The filename cannot establish what is inside. Each administrator has independently pinned the other’s public card, which identifies an age encryption recipient and an Ed25519 signer. {file:lilac-os/lisp/replica-envelope.lisp} verifies the signed manifest, intended recipient and the ordered parts with their lengths and hashes before filesystem import. Trust the sender as someone who could supply an entire privileged OS. A valid signature can authenticate a dangerous root.

**Prepare** starts from a **Sealed replica** in host-owned storage. Now the reviewer can compare the authenticated desktop digest, root origin, capture times and home inclusion and choose a **New OS ID**. Preparation checks architecture, kernel release, desktop compatibility, modules and boot services. It derives a clone with local account databases, machine identity, mounts and network settings. The explicit list in `*replica-local-paths*` leaves other incoming files in place. An included home stays sealed separately. Preparation never applies it over local homes.

### A good signature and a failed preparation {#collision}

Give birch a desktop already called `gen-011` with different bytes. Suppose the incoming copy from alder authenticates as A and all boot checks pass. Will birch have a new OS pair after preparation fails?

Read the final calls of `%replica-prepare` in {file:lilac-os/lisp/replica-storage.lisp}. The provider creates the OS pair **before** `%replica-install-desktop` checks whether the existing desktop can be reused. A digest conflict stops the operation. The existing desktop survives and an inactive OS pair may now occupy the requested ID. Changing only the OS ID and retrying would leave the desktop conflict intact.

Inspect the sealed receipt, local desktop identity and inactive pair before any retry. Check the four selections in [[generations]]. Even successful preparation leaves boot and login choices alone. A later recovery would test the OS first, establish a working login, then consider a separate desktop trial. Keep the known-good choices available as described in [[recovery]].
