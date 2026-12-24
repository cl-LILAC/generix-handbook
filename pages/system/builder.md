---
id: builder
title: "Which Handbook did we ship?"
label: "Desktop builder"
precis: "Trace a missing edition from the build plan to the desktop selected at login."
type: task
reader: both
status: draft
part: system
order: 65
aliases:
  - lilac-build
covers:
  - cli:lilac-build desktop
  - cli:lilac-build publish
  - file:generix/Makefile
  - file:generix/apps/handbook/edition.lisp
  - file:lilac-os/lisp/build-cli.lisp
  - file:lilac-os/lisp/build.lisp
  - file:lilac-os/Makefile
  - file:lilac-os/lisp/world-storage.lisp
  - file:lilac-os/lisp/registry.lisp
verified: "2026-12-18 generix@83b63cc lilac-os@80b7f3f"
---

# Which Handbook did we ship?

`lilac-build` assembles desktop generations and release artifacts. Use `lilac-build desktop --plan --id gen-012` to inspect the inputs before a build.

If the ARM64 builder or its virtual disk is missing, start with [[arm64-recovery|rebuilding the Reform development environment]].

A colleague can read your new chapter in a checkout. On the machine you delivered, **Handbook** opens an older edition. Both desktops report the expected Generix revision. Before rebuilding anything, ask which file each reader opened.

## Select a builder mode {#modes}

`lilac-build` makes a desktop generation, a host payload or a live application package. Start with `--help` or `--version`. For `desktop`, `--generix-dir`, `--lilac-os-dir`, `--side2-bin` and `--sameboy-lib` choose inputs. `--rebuild-shims` requests a native rebuild. Check `--generations-root` against `/var/lib/lilac/generations`. Prefer a plan alone while checking paths. Separate `--output` from `--install`, `--activate` and `--push`. Follow [[packages]] for the other modes.

A local trial and a registry default are independent. `--activate` requires installation. `--no-trial` skips probation and `--set-known-good` changes the fallback. For publication `--no-latest` leaves the current channel default in place. A published host can recommend a desktop with `--slot host --desktop-id ID --desktop-sha256 SHA`.

Compare the detected ABI with `--abi-glibc VER` and `--abi-wlroots VER` before using either override. Omitting requirements with `--no-abi-requires` removes information the recipient needs to judge compatibility. For an archive check `--arch`, `--id` and `--description`. Check `--channel`, `--registries-config` and the location of `--signing-key` separately. Keep the key itself outside logs and bundles.

## Find the book {#edition}

In the desktop you're investigating, ask the [[inside-generix#query|Listener]] for one path. Keep it local.

```lisp
(generix.handbook:handbook-path)
```

In a checkout, the reader can find `../generix-handbook/examples/handbook.json` beside Generix. With a packaged desktop, look under that generation for `handbook/edition/handbook.json`. An explicit `GENERIX_HANDBOOK_DIR` redirects either reader. The path tells you what the reader would open now. Choose **Reload**, check for an error, then search for a distinctive phrase from your chapter. For `NIL`, see [[first-steps#edition|If only the quick guides appear]].

Now imagine you have the builder's report. Here are the request and two lines from a plan for our example machine.

```text
lilac-build desktop --plan --id gen-012
  Slot / ID:      desktop / gen-012
    1. Assemble self-contained generation tree (2 shims)
```

A **shim** here is a native library the Lisp desktop calls. This plan found two. Which book would arrive if the builder assembled the tree now? What if you changed the book while leaving the plan alone?

## Try three captures {#capture}

Use an offline exercise from the Handbook checkout. It needs SBCL, GNU `cp` and `sha256sum`, and a trusted sibling `lilac-os` checkout. Set `LILAC_OS_DIR` for another source location. Run only the script for this exercise.

```sh
sbcl --no-sysinit --no-userinit --script tests/builder.lisp
```

The script makes a disposable source tree under `build/`. It captures the desktop once with no book, once with the letter A in the edition file, and once after replacing A with B. **The third capture uses the plan made for A.** A spare file is sitting alongside the edition directory. Predict whether it comes along too.

```text
gen-012  same plan  absent -> A -> B  spare.txt included
```

The plan stayed identical in all three cases. The captures held three different answers. A and B stand for file contents. They aren't readable editions. The test copies a placeholder in place of the desktop executable and checks the captured files. It never runs them, packs an archive, installs a generation or contacts a registry.

## Under the hood

### When does a filename become a build input? {#stage}

Start with {cli:lilac-build desktop} in {file:lilac-os/lisp/build-cli.lisp}. Follow `parse-build-cli-args` to the desktop branch. With `--plan` it prints the plan and exits. The normal planner can inspect local directories, Git state and installed generation IDs. Specifying an ID supplies a name for the calculation. It reserves nothing.

In {file:lilac-os/lisp/build.lisp}, compare `plan-desktop-build` with `%build-assemble-desktop-tree`. The planner checks for files including `generix.asd` and the core build script. It lists the native libraries it finds. The assembler later asks whether a directory named `handbook` exists **in the chosen Generix tree**. If present, it copies the whole directory. That's how `spare.txt` got in.

Where did that directory come from? The `stage-handbook` target in the {file:generix/Makefile|Generix Makefile} takes the JSON and PNG figures from the Handbook checkout's `examples/` tree. Editing a chapter or building a preview under `build/` leaves those inputs alone. The target writes into `handbook/edition/` and can leave older files in place.

Generix ignores `handbook/edition/` in Git. Two trees at the same revision with clean Git status can ship different editions. For a release, start with a clean staging tree, check the intended edition and figures, and review **everything** under `handbook/` before assembly. A spare screenshot can travel even when no page mentions it.

From the Handbook checkout, `make check-staged` compares the tree against `examples/handbook.json` and the images that edition names. Set `GENERIX_DIR` to your Generix checkout. The check reports the spare file and leaves it alone. Resolve any differences before you assemble the desktop.

For the OS integration suite, keep a lilac-init checkout beside lilac-os or pass its path with `LILAC_INIT`. The updated test target builds a missing supervisor there and starts a private instance. The machine's own supervisor stays in place.

The {file:lilac-os/Makefile|LILAC OS Makefile} calls the builder for `gen-001` in `build-generix-core`. Its `stage-generation` step copies the assembled tree into the image. When you open Handbook, the lookup rule in {file:generix/apps/handbook/edition.lisp} explains why the packaged reader can miss the edition sitting beside your original checkout.

### Can the compiler catch the mix-up? {#inputs}

In `tests/builder.lisp`, find the comparison of `(first a)` with `(first b)`. Each capture returns a two-element list from `%build-inputs`. For A and B the sorted traversal finds identical names and file modes. Even the two markers' lengths agree. The SHA-256 results differ.

The normal source build writes `bundle-manifest.sexp`, fingerprints the staged inputs, compiles the desktop and checks for a worker greeting. Then it moves the new executable aside and fingerprints the inputs again. Suppose B was present before the first fingerprint and stayed there. **Both checks can agree on B.** The comparison can catch a rewrite during compilation. It has no record that your colleague wanted A.

## System design

### Could installing this change tomorrow's desktop? {#install}

Keep the remaining switches on paper. `--output` requests an archive and can replace an existing file at that path. `--install` asks the builder to install into the chosen generations root. Suppose we request an ordinary system install of `gen-012` with no activation options. The exercise models this decision in memory and prints two predictions.

```text
empty  active gen-012  known good gen-012  trial -
existing  active gen-011  known good gen-011  trial -
```

Find `%world-published-state` in {file:lilac-os/lisp/world-storage.lisp}. With no prior slot record, the first install establishes both the active and known-good choices. With a record already naming 011, the same request leaves that choice alone. Adding `--activate` to this second install would normally put 012 on trial and retain 011 as the fallback. **Known good** on that first line came from initialization. Nobody observed a successful login.

Now follow `%world-install-locked` one step up. For a personal install with an owner UID, the host keeps the existing selection. Even a first [[herbarium#install|Pull for me]] needs a separate trial to select the desktop. To predict a particular account's launch, check its [[generations#status|next login]] as well as the system default.

### Which operation should you repeat? {#publish}

{cli:lilac-build publish} takes an existing archive. It has no `--plan` mode. Publishing can change a registry's channel default. It won't pick up a newer file in your checkout. Follow `publish-generation-to-registry` in {file:lilac-os/lisp/registry.lisp} to see where the archive digest enters the request. For Herbarium, follow [[herbarium#publish|the signing decision]] to the server.

### Native shim ABI & rootfs manifest audit {#abi-audit}

When `scripts/lilac-release audit` validates a desktop generation bundle, it runs `scripts/check-desktop-abi.py` against every ELF inside the `.tar.zst` archive:

- **Host-ABI contract (`DT_NEEDED`):** Every dynamic library dependency must either be a sibling library bundled inside the generation (`build/` or `lib/` with a `$ORIGIN` RPATH/RUNPATH, such as `libgenerix_quic.so` or `libsameboy.so`) or match `HOST_ABI_CONTRACT` for that architecture.
- **Forbidden linkage invariants:** `build/libhal_kms.so`, `build/libgenerix_quic.so`, and `build/libgenerix_gxbr_client.so` are rejected if they link any `libwayland-*` or `libwlroots-*` library.
- **Rootfs manifest parity:** `--check-manifests` verifies that every Arch and Debian runtime/build package declared in `HOST_ABI_CONTRACT` is present in `image/hardware/mkosi.conf`, `image/desktop/mkosi.conf`, `scripts/build-reform2-image.sh`, and `containers/Containerfile.arm64-builder`, so a newly added C shim cannot pass a workstation build and later fail to load on a freshly imaged LILAC OS host.

Run `scripts/check-desktop-abi.py --check-manifests --dir ../generix/build --arch x86_64` locally or `make test` in `lilac-os` (`tests/test-desktop-abi.py`) before cutting a release.

The desktop builder can also take `--push`. In `build-and-push-desktop-generation` any requested local install happens **before** publication. If publication fails, check the installed ID and selection before retrying. If the wrong book was already in the archive, go back to staging. A successful retry of publication alone could deliver exactly the same wrong book.
