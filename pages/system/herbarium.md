---
id: herbarium
title: "What did Herbarium actually verify?"
label: "Herbarium"
precis: "Trace a signed desktop from a channel card to a private trial and spot an old catalog."
type: task
reader: both
status: draft
part: system
order: 70
covers:
  - sym:herb-pull
  - sym:herb-local-action
  - sym:herb-standalone
  - file:generix/apps/service-manager/herbarium.lisp
  - file:generix/apps/service-manager/service-manager.lisp
  - file:herbarium/lisp/http.lisp
  - file:herbarium/lisp/auth.lisp
  - file:herbarium/lisp/store.lisp
  - file:herbarium/lisp/sexp.lisp
  - file:lilac-os/image/hardware/mkosi.extra/etc/lilac/registries.sexp
  - file:lilac-os/lisp/registry.lisp
  - file:lilac-os/lisp/world-client.lisp
  - file:lilac-os/lisp/world-provenance.lisp
  - file:lilac-os/lisp/hostd.lisp
  - file:lilac-os/lisp/world-storage.lisp
  - file:lilac-os/image/hardware/mkosi.extra/etc/lilac/policy.sexp
requires: []
verified: "2026-12-18 generix@bb92f7f lilac-os@04f60be herbarium@cfe2526"
---

# What did Herbarium actually verify?

Two people compare the **Generations** tab in Service Manager. Both see **Ed25519 verified** for the same channel. One sees `gen-011` marked **latest**. The other sees `gen-012`. Could they both be reading genuine records?

Yes. Imagine one copy of the catalog was saved yesterday. A valid signature on yesterday's catalog survives today's release. We'll trace how far that older copy could take you, and which choices still belong to you.

## Read the card on paper {#card}

Opening Generations starts a registry check, even with sample services. Stay offline for this example. Here is an invented reading of the right side of the tab on an x86-64 machine.

```text
Herbarium      Ed25519 verified     Online
sample         desktop/x86_64
gen-011 · latest                    Pull & Trial
Compatible
Practice desktop
```

**Herbarium** stores downloadable generations. A **registry** names a source and its trust settings on your machine. A **channel** groups releases within it. Here the channel serves the desktop slot for one CPU architecture. Compare these three indicators.

- **Online** means the health request succeeded. A local directory can show **Local** instead.
- **Ed25519 verified** concerns the signed index listing the releases. It doesn't say the bundle is present, downloaded or installed.
- **Compatible** concerns the requirements reported for this build. The CLI can compare the binary interface requirements with the host. Without the CLI the standalone browser lacks that check. It treats absent requirements as compatible and otherwise reports an unknown host interface.

The left side shows local generations. Even a green card on the right may be browse only. In {file:generix/apps/service-manager/herbarium.lisp} and {file:generix/apps/service-manager/service-manager.lisp}, offering a pull requires the CLI, the host daemon socket path, a non-Mock backend, the matching desktop channel and a compatible row. Those checks can't promise the daemon will accept the request.

**Pull & Trial is an action.** Selecting it on a capable host can download executable code and change the next login. There's no separate review button between those steps. For this lesson, use the traces below.

### Compare the catalogs {#latest}

Here is the data behind our puzzle. Letters stand for full SHA-256 digests, fingerprints of the compressed archive bytes. The card carries that information in its backing record even though it doesn't print the digest.

```text
           updated-at    latest     entries
earlier       11         gen-011    gen-011 A
later         21         gen-012    gen-011 A, gen-012 B
```

Asking for the default entry gives different answers. Asking for `gen-011` by ID returns A in either copy. Now suppose the second catalog omits 011. The correct outcome for that explicit request is a missing generation. Silently substituting 012 would change your choice.

The [[lilac-ctl#offline|offline script]] passes both invented catalogs to `validate-registry-index` and selects entries with `registry-index-find-entry`. Both catalog versions pass. A duplicate ID within one channel fails. This tests the data rules without keys or signatures. In {file:lilac-os/lisp/registry.lisp}, the update time must be a nonnegative integer. The pull planner has no check that it exceeds the last one you saw.

## Under the hood

### Where the signature comes from {#publish}

On the server, uploading an archive and naming it in a channel are separate operations. In {file:herbarium/lisp/http.lisp} and {file:herbarium/lisp/auth.lisp}, a server can permit public reads. Publishing needs publishing authority for the target channel. Promoting an entry to another channel checks promotion authority on the destination. Neither operation changes a user's login.

In {file:herbarium/lisp/store.lisp}, the filesystem store checks the uploaded digest and stores the bytes under `blobs/<sha256>.tar.zst`. Publishing requires the blob to exist. It supplies the size, updates the channel and, when configured with a signing key, signs the rendered `index.sexp`. The detached signature lives in `index.sexp.sig`. The signed index binds the name to the digest. It's the index that gets signed.

There's a narrower guarantee in `index-upsert-entry` in {file:herbarium/lisp/sexp.lisp}. If an existing or incoming entry has saved World ancestry, the server rejects reassigning that channel ID to different bytes or ancestry. Older entries can lack ancestry. Keep the digest when comparing reports.

### Whose key? {#trust}

The public hardware image includes a configuration example at {file:lilac-os/image/hardware/mkosi.extra/etc/lilac/registries.sexp}. It describes that image's registry. It gives no evidence about the keys or reachability of a particular installation. Our `sample` registry exists only in the exercise.

Generix looks first for `~/.config/lilac/registries.sexp`, then `/etc/lilac/registries.sexp`. It lists enabled supported entries with trusted keys. {sym:herb-standalone} verifies the index against those pinned public keys before reading its contents, using the OpenSSH signing namespace `lilac-generation-registry`. With the CLI available the desktop asks it for the remote list by registry name. The CLI can also take an explicit configuration path or honor `LILAC_REGISTRIES_CONFIG` ahead of the user and system files. When two listings disagree, check configuration scope alongside the channel and the catalog time.

### Follow one click {#pull}

Trace {sym:herb-pull} with the sample row carrying digest A. The Handbook's `tests/system-book.lisp` runs this callback with invented replies in place of both command runners.

1. **Plan.** The request goes to `gen pull` with both `--activate` and `--plan`. The plan branch stops before downloading. Generix checks the signature result, compatibility, slot, registry, channel, ID and digest. A plan for 011 with digest B stops here.
2. **Install.** A separate `world pull` passes the selected ID and `--sha256` A. In {file:lilac-os/lisp/world-client.lisp}, `pull-desktop-world` plans again and checks that expected digest before downloading. The client checks archive size and digest and supplies a receipt with the signed index. Even if latest has moved to 012, this request still names 011.
3. **Select.** Only an installed reply with the expected ID and digest leads to `world trial gen-011`. The test substitutes B in the installation reply and counts two calls instead of three. A failure here warrants checking the local list. Installation may already have succeeded.

## System design

### What crosses the privilege boundary? {#authority}

In {file:lilac-os/lisp/hostd.lisp}, the host daemon applies local policy and uses the caller's identity for a personal installation. The hardware example in {file:lilac-os/image/hardware/mkosi.extra/etc/lilac/policy.sexp} permits personal World operations for the seat group while restricting OS rollback. A registry token grants no such permission.

The daemon checks a private copy. In {file:lilac-os/lisp/world-provenance.lisp}, `%verify-world-receipt` uses the system's enabled keys for that registry name when available. Otherwise it can verify against the key supplied with the receipt. These paths record different origins, `:verified` and `:user-verified`. It checks the signed channel, slot, ID, size and archive digest again. In {file:lilac-os/lisp/world-storage.lisp}, installation refuses an existing target and records a separate digest for the extracted tree. A personal installation leaves the selection alone.

For a local desktop row using the World provider, **Verify** compares the installed tree with that recorded digest. **Activate Trial** selects a candidate. **Confirm Healthy** asks the host to confirm the running ready trial. In {sym:herb-local-action}, **Rollback** on the active row asks for the implicit recovery choice. On another row it names that ID explicitly. Review the [[recovery#outcome|target rules]] before interpreting either request. The [[generations#status|running and next-login fields]] tell you which decision took effect.

### What if the catalog is compromised? {#limits}

Someone controlling only the download location can withhold content, supply an old signed pair or cause a verification failure. Altering a signed entry invalidates its signature. Substituting other archive bytes breaks the digest check. Replaying a genuine older catalog and its matching archive can still offer a genuine older build, including its old defects.

Someone able to produce trusted signatures, or authorized to publish through the signing service for that channel, can offer new executable code that passes these checks. A signature alone tells you nothing about code review or safety. If the release is unexpected, leave the selection unchanged and compare the channel, generation and full digest with an independently trusted release record. A trial can catch a startup failure. It cannot undo what code already did with your account's access.
