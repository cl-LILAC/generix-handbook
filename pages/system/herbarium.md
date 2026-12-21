---
id: herbarium
title: "What did Herbarium actually verify?"
label: "Herbarium"
precis: "Spot a stale catalog and trace a signed release through installation and verification."
type: task
reader: both
status: draft
part: system
order: 70
aliases:
  - herbariumd
  - lilac-generation-registry
covers:
  - file:herbarium/lisp/cli.lisp
  - sym:herb-pull
  - sym:pull-release
  - app:epoch
  - sym:herb-standalone
  - file:generix/apps/epoch/herbarium.lisp
  - file:generix/apps/epoch/operations.lisp
  - file:generix/apps/epoch/views.lisp
  - file:herbarium/lisp/http.lisp
  - file:herbarium/lisp/auth.lisp
  - file:herbarium/lisp/store.lisp
  - file:herbarium/lisp/train.lisp
  - file:herbarium/lisp/mcp.lisp
  - file:herbarium/lisp/sexp.lisp
  - file:lilac-os/image/hardware/mkosi.extra/etc/lilac/registries.sexp
  - file:lilac-os/lisp/registry.lisp
  - file:lilac-os/lisp/world-client.lisp
  - file:lilac-os/lisp/world-provenance.lisp
  - file:lilac-os/lisp/hostd.lisp
  - file:lilac-os/lisp/world-storage.lisp
  - file:lilac-os/image/hardware/mkosi.extra/etc/lilac/policy.sexp
requires: []
verified: "2026-12-18 generix@83b63cc lilac-os@80b7f3f herbarium@cfe2526"
---

# What did Herbarium actually verify?

Two people compare **Herbarium** in {app:epoch}. Both see **Signed index** for the same channel. One sees `gen-011` marked **Default**. The other sees `gen-012`. Could they both be reading genuine records?

Yes. Imagine one copy of the catalog was saved yesterday. A valid signature on yesterday's catalog survives today's release. We'll trace how far that older copy could take you, and which choices still belong to you.

## Read the card on paper {#card}

Opening **Herbarium** can contact a registry. Stay offline for this exercise. Here is an invented reading from the release list and the Inspector, with the archive digest abbreviated to A.

```text
Signed index  ·  Online
gen-011        Practice desktop        Default

SIGNED RELEASE   gen-011
Registry   sample
Channel    desktop/x86_64
Default    Yes
Compatible
A
```

**Herbarium** stores downloadable generations. A **registry** names a source and its trust settings on your machine. A **channel** groups releases within it. Here the channel serves the desktop slot for one CPU architecture. Read the indicators separately.

- **Online** means the health request succeeded. A local directory can show **Local** instead. A health check and an index fetch can disagree.
- **Signed index** concerns the catalog listing the releases. The bundle itself could still be missing.
- **Default** means this entry is the channel's current choice in that catalog. Its ID needn't be the largest. The list gives **Installed ID** priority over this label, so read **Default** in the Inspector too.
- **Compatible** concerns the binary interface requirements reported for this build. The CLI can compare them with the host. The standalone browser without that tool treats absent requirements as compatible and otherwise reports an unknown host interface.

### Would this change the next login? {#install}

Older instructions mention **Pull & Trial** in Service Manager. Epoch separates installation from trying a desktop. For a compatible release with a fresh ID and a personal desktop provider, **Pull for me…** opens **Pull for my account** in the Inspector. Compare the registry, channel, ID and full digest with your release record. **Cancel** leaves the review. **Verify and install** starts the actual pull. It can download executable code and consume storage. It leaves the next login unchanged.

If that ID already exists, look for **View installed ID**. Epoch warns about a different or unknown digest. Don't infer that a local copy has the desired bytes from its name. **Copy pull command** can appear even when local installation is unavailable. Executing that text on another machine would ask *that* machine to install the exact digest under its own trust settings.

After a successful install, the release can appear in **Local**. Compare **RUNNING DESKTOP** with **NEXT LOGIN**. Both can still say `gen-010`. Scheduling a trial of `gen-011` requires a separate decision in [[epoch]]. If you want to send a signed reference to another machine or make a private copy, compare the paths in [[transfer]].

### Compare the catalogs {#latest}

Here is the data behind our puzzle. Letters stand for full SHA-256 digests, fingerprints of the compressed archive bytes. You can read the full digest in the selected release's Inspector.

```text
           updated-at    latest     entries
earlier       11         gen-011    gen-011 A
later         21         gen-012    gen-011 A, gen-012 B
```

Asking for the default entry gives different answers. Asking for `gen-011` by ID returns A in either copy. Now suppose the second catalog omits 011. The correct outcome for that explicit request is a missing generation. Silently substituting 012 would change your choice.

The [[lilac-ctl#offline|offline script]] passes both invented catalogs to `validate-registry-index` and selects entries with `registry-index-find-entry`. Both catalog versions pass. A duplicate ID within one channel fails. This tests the data rules without keys or signatures. In {file:lilac-os/lisp/registry.lisp}, the update time must be a nonnegative integer. The pull planner has no check that it exceeds the last one you saw.

## Under the hood

### Where the signature comes from {#publish}

Which end would you look at first? {cli:herbariumd serve} starts the registry. {cli:herbariumd mcp} starts a separate tool interface, with a choice of server configuration or URL. Find both in {file:herbarium/lisp/cli.lisp} by following `parse-cli-args`. A desktop publishing a generation uses a different program, {cli:lilac-ctl world publish}. Follow the archive from there to find out what the registry actually signs.

If a second registry tries to listen on the same address and port, binding fails. The updated `start-herbarium-server` releases the new socket immediately and leaves the original listener running. In a disposable test process, repeated failed starts should leave the number of open descriptors unchanged.

On the server, uploading an archive and naming it in a channel are separate operations. In {file:herbarium/lisp/http.lisp} and {file:herbarium/lisp/auth.lisp}, a server can permit public reads. Publishing needs publishing authority for the target channel. Promoting an entry to another channel checks promotion authority on the destination. Neither operation changes a user's login.

In {file:herbarium/lisp/store.lisp}, the filesystem store checks the uploaded digest and stores the bytes under `blobs/<sha256>.tar.zst`. Publishing requires the blob to exist. It supplies the size, updates the channel and, when configured with a signing key, signs the rendered `index.sexp`. The detached signature lives in `index.sexp.sig`. The signed index binds the name to the digest. It's the index that gets signed.

There's a narrower guarantee in `index-upsert-entry` in {file:herbarium/lisp/sexp.lisp}. If an existing or incoming entry has saved World ancestry, the server rejects reassigning that channel ID to different bytes or ancestry. Older entries can lack ancestry. Keep the digest when comparing reports.

The health request also visits the blob directory. Follow `GET /v1/health` in {file:herbarium/lisp/http.lisp} to `store-stats` in {file:herbarium/lisp/store.lisp}. One metadata lookup per entry supplies both the file type and the byte count. An empty regular file adds one blob and zero bytes. A large directory can make this request slower even when no one is uploading.

### Release coordination and publish leases {#coordination}

Parallel builders can race on channel publishes or pick conflicting generation IDs. In {file:herbarium/lisp/train.lisp}, Herbarium stores coordination state atomically in `coordination.sexp` under the same store lock that serializes index commits.

- **Channel publish leases.** Callers acquire a time-limited lease on a resource such as `pkg/epoch` through `/v1/leases/acquire` (or `herbarium_lease_acquire` in {file:herbarium/lisp/mcp.lisp}). Supplying `:claim-id` checks both `index.sexp` and `packages-index.sexp` up front and rejects already-published IDs with `409 Conflict`. While a lease is active, publishing to that channel requires the matching `:lease-id`; passing `:release-lease t` clears it after the index commits.
- **Tier 1 release train accumulator.** Instead of each merged commit spawning a separate desktop build, callers stage merged commits into an open batch via `/v1/train/stage` (`herbarium_train_stage`). One release builder calls `/v1/train/claim` (`herbarium_train_claim`) to mint the next monotonic ID (`gen-NNN` or `host-NNN`), freeze the staged changes into a `:building` release with a fencing lease, and open a fresh batch for newer merges. If a `:building` lease expires without renewal, its changes roll back to the front of the open batch. Once marked ready via `/v1/train/ready`, the release moves to `:awaiting-approval` and its registered artifact blobs are protected from `/v1/gc` until `/v1/train/complete` or `/v1/train/cancel`.

Legacy clients that publish without `:lease-id` keep working whenever no lease or active train release holds the target channel or slot.

### Whose key? {#trust}

The public hardware image includes a configuration example at {file:lilac-os/image/hardware/mkosi.extra/etc/lilac/registries.sexp}. It describes that image's registry. It gives no evidence about the keys or reachability of a particular installation. Our `sample` registry exists only in the exercise.

Imagine a user registry called `sample` that points to your testing server. A system registry has the same name and points to production. Which public key is going to verify the next download?

In {file:generix/apps/epoch/herbarium.lisp}, a nonempty `LILAC_REGISTRIES_CONFIG` names the configuration file. A missing explicit file stops the lookup. Otherwise Epoch takes the first file it finds in the following order.

1. `$XDG_CONFIG_HOME/lilac/registries.sexp` if that directory is configured.
2. `~/.config/lilac/registries.sexp`.
3. `/etc/lilac/registries.sexp`.

Epoch keeps the resolved path with each eligible registry and passes it to its command-line tools as `--registries-config`. It uses one file. A second definition with the same name inside that file is an error. Without the CLI, {sym:herb-standalone} checks the index with the pinned public keys under the OpenSSH signing namespace `lilac-generation-registry`.

Now move `sample` from first to second in that file. If your cursor is still in **Channel**, typing `R` can edit the name. Leave the field or use the footer button. **Refresh** in the footer, or **R** outside a text field on Herbarium, reloads the configuration and looks up `sample` again by its exact name. It takes the new entry, including any changes to the URL and keys. If you removed it, disabled it or took away its keys, Epoch clears the releases and stops. Refresh again after repairing the file or use **Find registries** to choose anew. It won't fetch whichever registry happens to be first.

The **Refresh** beside the name uses the choices already in memory. The CLI can still reread the file at the saved path. After an edit, use the footer before relying on the list. Compare `refresh-view` in {file:generix/apps/epoch/epoch.lisp} with `fetch-index` in the operations file. A path fixes which file to use. The contents can still change.

### Follow a confirmed install {#pull}

In {file:generix/apps/epoch/views.lisp} the Inspector builds its controls from the selected release. In {file:generix/apps/epoch/operations.lisp}, {sym:pull-release} checks the channel field against the fetched channel before review and again before starting the job. Editing the field doesn't change the signed list underneath. Refresh the channel and reselect the entry if those names disagree.

Trace {sym:herb-pull} with the sample row carrying digest A. The Handbook's `tests/system-book.lisp` runs this callback with invented replies in place of both command runners.

1. **Plan.** The request goes to `gen pull` with `--plan` and an explicit ID. The plan branch stops before downloading. Generix checks the signature result, compatibility, slot, registry, channel, ID and digest. A plan for 011 with digest B stops here.
2. **Install.** A separate `world pull` passes the selected ID and `--sha256` A. In {file:lilac-os/lisp/world-client.lisp}, `pull-desktop-world` plans again and checks that expected digest before downloading. The client checks archive size and digest and supplies a receipt with the signed index. Even if latest has moved to 012, this request still names 011.
3. **Verify files.** Only an installed reply with the expected ID and digest leads to `world verify gen-011`. That check compares the installed tree with its recorded tree digest. Epoch requires the same ID and `:intact`. A modified or untracked tree fails. There is no fourth request for a trial.

The test substitutes B in the installation reply and counts two calls instead of three. It then simulates two bad file checks after successful installation. If either stage fails, refresh **Local**, check the ID and use **Verify files** before considering another download. An error after installation can leave the ID occupied.

## System design

### What crosses the privilege boundary? {#authority}

In {file:lilac-os/lisp/hostd.lisp}, the host daemon applies local policy and uses the caller's identity for a personal installation. The hardware example in {file:lilac-os/image/hardware/mkosi.extra/etc/lilac/policy.sexp} permits personal World operations for the seat group while restricting OS rollback. A registry token grants no such permission.

The daemon checks a private copy. In {file:lilac-os/lisp/world-provenance.lisp}, `%verify-world-receipt` uses the system's enabled keys for that registry name when available. Otherwise it can verify against the key supplied with the receipt. These paths record different origins, `:verified` and `:user-verified`. It checks the signed channel, slot, ID, size and archive digest again. In {file:lilac-os/lisp/world-storage.lisp}, installation refuses an existing target and records a separate digest for the extracted tree. A personal installation leaves the selection alone.

In **Local**, compare **Origin** with **Files**. A desktop can have a system-trusted signature and modified files. Conversely an intact tree can have a user-trusted origin. One check traces authority over the archive. The other compares current contents with a local record. Review the [[recovery#outcome|recovery target]] and the [[generations#status|running and next-login fields]] before judging what a later trial would replace.

### What if the catalog is compromised? {#limits}

Someone controlling only the download location can withhold content, supply an old signed pair or cause a verification failure. Altering a signed entry invalidates its signature. Substituting other archive bytes breaks the digest check. Replaying a genuine older catalog and its matching archive can still offer a genuine older build, including its old defects.

Someone able to produce trusted signatures, or authorized to publish through the signing service for that channel, can offer new executable code that passes these checks. A signature alone tells you nothing about code review or safety. If the release is unexpected, leave the selection unchanged and compare the channel, generation and full digest with an independently trusted release record. A trial can catch a startup failure. It cannot undo what code already did with your account's access.
