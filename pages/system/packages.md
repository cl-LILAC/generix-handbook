---
id: packages
title: "Which update needs a new login?"
label: "Packages and releases"
precis: "Trace a package, a desktop generation and a host release from build to rollback."
type: task
reader: both
status: draft
part: system
order: 71
aliases:
  - lilac-ctl pkg
  - lilac-build pkg
  - lilac-release
  - lilac-build release
  - lilac-ctl world fetch-host
  - Tier 2
covers:
  - cli:lilac-ctl pkg
  - cli:lilac-build pkg
  - cli:lilac-build host
  - cli:lilac-build host-baseline
  - cli:lilac-build release
  - cli:lilac-release
  - file:lilac-os/lisp/packages.lisp
  - file:lilac-os/lisp/pkg-commands.lisp
  - file:lilac-os/lisp/host-bundle.lisp
  - file:lilac-os/lisp/host-release.lisp
  - file:lilac-os/lisp/release.lisp
  - file:lilac-os/scripts/lilac-release
  - file:generix/lisp/packages.lisp
---

# Which update needs a new login?

`lilac-ctl pkg` manages application versions for one account. A compatible hot package can change a running app. A new desktop core takes effect at login. A host release needs a boot trial before a paired desktop can start.

`lilac-release` coordinates host and desktop releases for maintainers. For an individual app, follow `lilac-build pkg` from the package source to a locally verified bundle.

## Read the three selections {#read}

```sh
lilac-ctl pkg status
lilac-ctl pkg list
lilac-ctl world status
lilac-ctl os list
```

Suppose the same desktop generation shows two different versions of Calendar for two users. Compare the package selections before rebuilding the desktop. In [[epoch#packages|Epoch → 4 Packages]], choose **Installed**, expand Calendar and compare **Session** with **Active**. **Updates** compares the account selection with the latest compatible signed release. A package can require reopening windows or waiting until the next login.

For a configured [[herbarium|registry]], `pkg remote-list` and `world remote-list` accept `--registry NAME`, `--registries-config FILE` and `--channel CHANNEL`. World also accepts `--arch`. Compare the identity and digest with the release you intended. Avoid the signature bypass flags `--no-verify` for package listings and `--unsigned` for World listings.

### Keep an exit path {#rollback}

- {cli:lilac-ctl pkg pull} takes an ID and optional `--version`, channel and registry options. `pkg install` takes a local bundle. Keep activation separate by leaving out `--activate`. Inspect `pkg verify ID [VERSION]` first.
- `pkg activate ID VERSION` changes selection. `--known-good` records a recovery choice. Keep the previous version until you have tested the change. `pkg rollback ID [VERSION]` can select an older version. Use `base` to return to the built-in app. Recheck the running app after the required reload or login. In a packaged desktop image, `rollback-live-package` in {file:generix/lisp/packages.lisp} temporarily unmarks the primary `generix` system from ASDF's immutable table while reloading the built-in app's secondary system from the generation's `generix.asd`, routes those base FASLs into the generation-keyed cache, and records `:failed` instead of `:base` if zero source files reload.
- **Fast login & trial-safe startup:** When `precompile-live-package` succeeds inside an isolated `--worker`, it writes a generation- and SBCL-keyed `.precompiled.sexp` verification stamp into `package-fasl-directory`. On login, `plan-active-live-packages` (using `live-package-precompiled-p`) loads stamped packages directly from cached FASLs without spawning workers, while cold packages for a brand-new desktop generation precompile asynchronously in the background and hot-activate on the UI thread after Frame 1 so desktop trial readiness is never blocked by live-package compilation.
- `mark-unhealthy ID VERSION` records a bad version. `fork ID [VERSION]` creates an editable copy. `remove ID VERSION` discards an installed version. Check the selection and recovery target before removal. Avoid `--force` during diagnosis.

## Under the hood

### Follow one pull {#pull}

Predict which option requests a version and which starts using it. In a cl-lblm image evaluate the parser alone.

```lisp
(cl-lblm:parse-ctl-args '("pkg" "pull" "calendar" "--version" "1.2.3"))
```

Look for `:version` without `:activate`. Follow `%pkg-client-rpc` in {file:lilac-os/lisp/pkg-commands.lisp}. Normally the operation goes to hostd. With `--packages-root DIR` a development client operates on that store directly. Use a disposable tree for tests. In {file:lilac-os/lisp/packages.lisp}, the generation root contains `pkg/~users/UID/state.sexp`. The tilde is literal. Selection on disk and code resident in the Lisp image are different observations.

### Choose the build artifact {#build}

Start with [[builder|lilac-build desktop]] for core or native changes. For an app, `lilac-build pkg` takes `--source DIR --id ID --version VER`. Check the clean revision and release tag. Use `--entry-asd`, `--system`, `--arch`, `--generix-api`, `--reload-mode hot|reopen-windows|next-login` and `--check-fn PACKAGE:SYMBOL` to describe what must load. A worker can compile and exercise the package before the running desktop adopts it. Inspect the result under `--output PATH`. Adding `--push` changes the registry.

For a package, repeat `--system` or pass a comma-separated `--systems` list. Compare the loaded systems with `--entry-asd`, repeated `--shim` inputs and the declared `--generix-api`. Record `--repo-name`, `--tag` and `--description`. `--allow-dirty` and `--allow-untagged` make it harder to reconstruct a package from its version. Keep those artifacts out of release channels.

`lilac-build host host-ID OUTPUT.tar.zst` packs the built hardware files (`--format 1` flat layout by default for existing receivers, or `--format 2` validated relative-path layout with optional matched `--glish-bin`/`--glish-shim` and `--cl-init-bin`/`--lilac-spawn-bin` pairs plus signed `--adopt RELPATH=SHA256` previous-release digests). `host-baseline ROOT [--format 1|2]` records the original files in a staged image and rejects partial optional pairs. The payload lists in {file:lilac-os/lisp/host-bundle.lisp} differ by architecture. Migrating from v1 to v2 takes two signed host boots: boot a v1 bridge release whose dual-format `lilac-hostd` accepts both formats first, then approve a v2 release. During migration, {file:lilac-os/lisp/host-release.lisp} stops for review if unmanaged local files already occupy newly managed destinations unless their owner, mode and digest match signed `:adopt` entries, refuses to retire managed PID 1 binaries, and retires other previously managed files only when they still match recorded stock. The desktop recommendation in a host publication binds both `--desktop-id` and `--desktop-sha256`. Matching numeric suffixes alone prove nothing.

## System design

### Build and rehearse a pair {#release}

The source tree's `scripts/lilac-release` orchestrates the builds. Inspect `init DIR --id gen-NNN --host-id host-NNN --dry-run` with the intended source revisions. Use `--no-host` for a desktop alone. Check the source pins, `--arches` and repeated `--preserve-default ARCH:SLOT:ID`. The workspace holds `release.json`, `release-spec.sexp` and per-architecture bundles, manifests and checksums in `out/`.

If you lost the compiler, image or guest, follow [[arm64-recovery|ARM64 recovery]] before reserving a release ID.

### Inspect a release workspace {#workspace}

- Pair `--generix-repo` with `--generix-rev`, `--lilac-os-repo` with `--lilac-os-rev`, `--cl-side2-repo` with `--cl-side2-rev`, `--handbook-repo` with `--handbook-rev` and (with `--host-format 2`) `--glish-repo` with `--glish-rev`. Record `--description` and `--host-description` separately. Inspect an existing workspace before using `--force`.
- Check the platform-specific inputs `--side2d-x86`, `--side2d-arm64`, `--sameboy-x86` and `--sameboy-arm64`. The ARM build also selects `--arm-sysroot`, `--arm-cc`, `--arm-cxx`, `--arm-builder-image`, `--arm-glibc` and `--arm-wlroots`.
- For `build`, `audit` and `verify-workers` the singular `--arch` selects one target or `all`. A rehearsal needs `--base-img`, `--kernel` and `--initrd`. Compare `--guest-mem` and `--tb-size` with `--mem-max`. Keep the memory guard enabled. `--no-guard` removes that protection.
- Check `--registry`, `--registries-config`, `--proof-dir`, `--lilac-build` and (for fenced Herbarium release-train publishes) `--lease-file` or `--desktop-lease-id`/`--host-lease-id` before the registry phases. Single-slot `desktop`, `publish` and `pkg` pushes accept `--lease-id` (or `LILAC_REGISTRY_LEASE_ID`). `--sexp` selects machine-readable output. `--dry-run` previews the operation. `verify` rechecks published entries and downloaded proofs.

Follow `build`, `audit`, `verify-workers` and `rehearse-arm64` in {file:lilac-os/scripts/lilac-release}. The lower-level `lilac-build release` consumes `--spec FILE` in {file:lilac-os/lisp/release.lisp}. A fixture uses a disposable registry. Preflight checks a real registry without publishing. Publication changes shared state and needs explicit approval. The orchestrator requires `--confirm-publish`. Verify the resulting index, defaults and downloads using the proof directory. Keep signing material outside the workspace.

### Diagnose a partial success {#pair}

Compare `world fetch-host ID --registry NAME --sha256 DIGEST` with `world pull --id ID --sha256 DIGEST --trial`. The latter requests a desktop trial after download. On a paired host update, follow [[login-helpers|console approval]] and reboot. In {file:lilac-os/lisp/host-release.lisp} the offline health check confirms the host first. Personal selection may have changed in the meantime. The daemon rechecks policy, active choice and desktop pin before scheduling the desktop trial. A skipped desktop leaves a confirmed host. Inspect both ledgers before retrying. A successful pairing still needs another login for the new desktop.
