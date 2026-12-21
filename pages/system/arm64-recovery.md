---
id: arm64-recovery
title: "Rebuild the ARM64 desktop after losing a build machine"
label: "ARM64 recovery"
precis: "Restore a Debian builder, check ARM execution and rebuild a disposable MNT Reform 2 guest."
type: task
reader: both
status: draft
part: system
order: 66
aliases:
  - MNT Reform 2
  - aarch64
  - binfmt_misc
covers:
  - cli:lilac-release init
  - cli:lilac-release build
  - cli:lilac-release audit
  - cli:lilac-release verify-workers
  - cli:lilac-release rehearse-arm64
  - file:lilac-os/scripts/lilac-release
  - file:lilac-os/scripts/build-reform2-image.sh
  - file:lilac-os/scripts/build-generix-core.lisp
  - file:lilac-os/lisp/hostd-session.lisp
  - file:lilac-init/c/lilac_spawn.c
  - file:generix/Makefile
  - file:generix/tests/test-side2.lisp
verified: "2026-12-21 generix@b631772 lilac-os@b229eb9 lilac-init@2ff1560"
---

# Rebuild the ARM64 desktop after losing a build machine

You have the source checkouts and a working Reform. The old workstation took the compiler wrappers, container and virtual disk with it. **Leave the working computer alone.** You can rebuild and test the desktop before you have a bootable guest.

## Decide what you need back {#start}

- **A particular released desktop.** Start with the [[herbarium#trust|signed catalog]]. Find the desktop slot, `aarch64`, generation ID and SHA-256. Recover that archive by digest. A rebuild from the same commit can produce different bytes.
- **A development build.** Recover the [[arm64-recovery#root|Debian files]], [[arm64-recovery#probe|test nested commands]], then [[arm64-recovery#build|build the libraries and Lisp image]]. Stop after the worker test if you only need to verify a change.
- **An installation trial.** Add a [[arm64-recovery#guest|virtual disk, kernel and initrd]]. Boot a disposable copy before testing a new bundle. Keep the base and its first-login state intact.

Recover any surviving `release.json`, `release-spec.sexp`, manifests and `SHA256SUMS` first. Copy them to a private directory. Read the source pins, architecture and input paths. An old absolute path tells you what to replace. It cannot identify the file that used to be there.

### If the recovery launcher survived {#launcher}

Some build machines have a local `lilac-arm64-build` helper. Check `command -v lilac-arm64-build` and its `--help`. It is optional and separate from {cli:lilac-release init}. Skip to the next section on a new machine.

```sh
lilac-arm64-build probe
lilac-arm64-build build
lilac-arm64-build desktop --test-side2
lilac-arm64-build worker "$verified_bundle"
```

The probe is local. Check which builder the helper selects before sending it sources. The other commands build the host tools, compile a development desktop with offline tests, or exercise an existing verified archive. Keep the printed results directory with the source revisions and logs. A development desktop has no release ID.

## Recover the Debian files {#root}

An ARM64 **sysroot** is a tree of target headers, libraries and tools. A cross-compiler on another architecture reads its headers and links its libraries. QEMU user mode can run the ARM programs in that same tree. The Debian builder contains a compiler. The Reform disk contains a bootable installation. Keep them separate.

Start on disk in a new directory with a trusted Debian archive keyring. The recovery used Debian sid for `arm64`. Save the signed `InRelease`, matching `main/binary-arm64/Packages.xz` and package versions. Verify the signature, the index hash in that release and each package hash in that index. A dated archive helps when sid advances. Include essential packages and the dependencies of these build inputs.

```text
bash perl git sbcl make tar zstd libzstd1 ca-certificates findutils
xz-utils file python3 pkgconf gcc g++ libc6-dev libssl-dev
libarchive-dev libpam0g-dev libdrm-dev libpng-dev libfreetype-dev
libxkbcommon-dev libwayland-dev libwlroots-0.20-dev libpixman-1-dev
libegl-dev libgles-dev libtree-sitter-dev libinput-dev
wayland-protocols libwayland-bin
```

On a Debian build host you can also use `mmdebstrap` with `--architectures=arm64 --variant=extract`. This variant starts empty. Pass the list above **and** the suite's `Essential: yes` packages through `--include`. Choose a dated Debian mirror and keep its metadata. If that produces the root directly, skip the unpacking loop.

For a directory of verified packages dedicated to this root, use a fresh destination. Keep the `all` packages alongside the `arm64` ones. Preserve the merged `usr` links and executable modes.

```sh
set -eu
mkdir "$ARM_SYSROOT"
for deb in "$packages"/*.deb
do
    dpkg-deb -x "$deb" "$ARM_SYSROOT"
done
test -x "$ARM_SYSROOT/bin/sh"
readelf -h "$ARM_SYSROOT/usr/bin/sbcl" | grep AArch64
```

Extraction skips package configuration. Check `gcc`, `g++` and `pkg-config` directly. In the recovered tree `gcc` worked and `cc` was missing. Export `CC=gcc` and `CXX=g++` for builds inside it. Check the permissions on the job's writable temporary and home directories before investigating compiler errors.

If the standard container image is gone, use a fresh local tag. From the directory above, supply a root containing only the Debian files. With GNU tar and rootless Podman, inspect the imported architecture before starting it.

```sh
image=localhost/lilac-arm64-builder:recovered
tar --numeric-owner --owner=0 --group=0 -C "$ARM_SYSROOT" -cf arm-root.tar .
podman import --arch arm64 arm-root.tar "$image"
podman image inspect --format '{{.Architecture}}' "$image"
```

Record the image ID. Pass that choice through `--arm-builder-image` when preparing a [[packages#workspace|new release workspace]]. A tag can move.

## Under the hood

### Can the shell start a second ARM program? {#probe}

Predict the result of running the ARM executable `make` from an ARM shell after launching only the shell with an explicit QEMU command. The shell can start, then the kernel can reject the child with `Exec format error`. The compiler and the saved Lisp image both need this second step.

On an x86-64 Linux machine, obtain the static `qemu-aarch64-static` executable and its matching `qemu-aarch64-static.conf` rule from verified distribution packages. On Arch the pair came from `qemu-user-static` and `qemu-user-static-binfmt`. Use the actual binary, even if a wrapper with the same name is on your path. The Handbook checkout includes a small experiment. Run it as an ordinary user with Bash, util-linux and Bubblewrap.

```sh
examples/arm64-probe.sh "$ARM_SYSROOT" "$static_qemu" "$binfmt_conf"
```

The first line should read `Nested shell reports aarch64`. Expect SBCL, Make, Git and Python versions, two `aarch64-linux-gnu` compiler targets and the wlroots version. The recovered builder reported SBCL 2.6.4.debian and wlroots 0.20.2.

The experiment creates private user, mount, PID and network namespaces. It mounts `binfmt_misc` there and registers the package's `qemu-aarch64` rule. The `F` flag keeps the interpreter available across the change of root. The `P` flag preserves the original argument zero. The example expects that specific `FP` rule. It gives the guest a read-only root and temporary scratch. Exit drops the registration. If namespaces or a private mount are denied, move the job to a compatible host.

### Which compiler built this file? {#build}

Follow `build_arm64` in {file:lilac-os/scripts/lilac-release}. It copies clean source trees, drops existing build outputs and builds the native libraries before invoking the ARM Lisp builder. Mixing a previous desktop's x86-64 libraries into this directory can leave you with a working worker and a compositor that fails to start.

- For the **cross-build**, point `--arm-cc` and `--arm-cxx` to executable wrappers for `aarch64-linux-gnu-gcc` and `aarch64-linux-gnu-g++`. Pass `--sysroot` to both. Search the target's `usr/include/aarch64-linux-gnu` and `usr/lib/aarch64-linux-gnu` ahead of the compiler's defaults. Use the latter for link-time dependency lookup with `-Wl,-rpath-link`. Constrain `PKG_CONFIG_SYSROOT_DIR` and `PKG_CONFIG_LIBDIR` to the target as in the script. Clear `PKG_CONFIG_PATH`.
- For an **emulated development build**, keep the verified root read-only. Bind a clean source copy and disk-backed scratch writable in the private namespace. Set `HOME`, `TMPDIR` and `XDG_CACHE_HOME` inside scratch. Allow at most two CPUs, 4 GiB of RAM and zero swap for the whole job. Verify the effective limits before compiling. The probe alone sets no build limits.
- Supply the matching cl-side2 and glisp trees. Use the chosen SameBoy headers, ARM `build/lib/libsameboy.so` and boot ROMs together. The cross-wrapper must replace the absolute SameBoy search path with the literal `$ORIGIN/../lib`. Set `--side2d-arm64` to the target daemon. Check `side2d --self-check --state-dir DIR` under the target runtime with an empty private directory. Compare architecture, commit and glibc requirement with your pins.

A signed ARM desktop can supply `bin/side2d`, `lib/libsameboy.so` and `build/bootroms/` if their revisions match. Restore the latter two under `SameBoy/build/lib/` and `SameBoy/build/bin/BootROMs/` with matching source headers. For a fresh Side2 build, follow {file:side2d/tools/build.sh} for the pinned Ghostty and tree-sitter inputs. Build the daemon for ARM64. An x86-64 self-check tells you nothing about the ARM binary.

Inside a guarded ARM environment, start with fresh sibling checkouts. Export `SAMEBOY_DIR` as an absolute path. Save this wrapper as `arm-cc` in the parent of the checkouts and make it executable. It changes only the SameBoy linker argument. A cross-wrapper needs the target compiler and sysroot flags above in place of the final `gcc`.

```sh
#!/usr/bin/env bash
set -eu
args=()
for arg in "$@"; do
    if [[ $arg == "-Wl,-rpath,$SAMEBOY_DIR/build/lib" ]]; then
        arg='-Wl,-rpath,$ORIGIN/../lib'
    fi
    args+=("$arg")
done
exec gcc "${args[@]}"
```

Run the two Make steps in that same environment.

```sh
export CC=gcc CXX=g++ SBCL_HEAP_MB=1024
make -C lilac-os -j1 build-bins build-splash
lilac-os/build/lilac-build --help
export CL_SIDE2_DIR="$PWD/cl-side2" GLISP_DIR="$PWD/glisp"
make -C generix -j2 CC="$PWD/arm-cc" SAMEBOY_DIR="$SAMEBOY_DIR" SIDE2_REQUIRE_NATIVE=1 \
    wlroots shader font pty term ts side2 gamepad gbc microbench relay
readelf -h generix/build/*.so | grep Machine
readelf -d generix/build/libgenerix_gbc.so | grep -F '$ORIGIN/../lib'
```

Look for eight host executables and eleven AArch64 libraries. The {file:generix/Makefile|Generix Makefile} can skip optional targets. Count the outputs even when Make succeeds.

**Check against the target runtime.** A newer sysroot can hide a missing library or a newer symbol requirement. On the recovery bench Debian supplied glibc 2.44 while the Reform used 2.43. With a copy of the target loader and libraries in `runtime`, check each executable and shared object. Use an absolute path for `elf`. Resolve every missing library against the target before shipping.

```sh
"$static_qemu" "$runtime/ld-linux-aarch64.so.1" --library-path "$runtime" --list "$elf"
```

Follow {file:lilac-os/scripts/build-generix-core.lisp} to see why the Lisp image expects the related sources beside it at launch. Run the packaged worker check after [[builder#inputs|assembling the tree]]. A healthy worker sends `(:READY)` and answers while a mock host service stalls. For the offline {file:generix/tests/test-side2.lisp|Side2 tests}, keep the checkout's `README.md`. The scrollback link test opens it at line 4, column 2.

## System design

### Who can fix Podman? {#limits}

Try a bounded container with no network. This tests the standard release path independently of the private probe.

```sh
podman run --rm --network=none --arch arm64 --cpus=1 \
    --memory=256m --memory-swap=256m "$image" \
    /bin/bash -ec '/usr/bin/env /bin/sh -ec "uname -m"'
```

- **Permission denied creating a cgroup.** Inspect `/proc/self/cgroup` and the parent under `/sys/fs/cgroup`. A session under a root-owned service may have no right to create a sibling. The proposed OS repair is an empty per-user parent with the CPU, memory and PID controllers enabled. Delegate the directory and delegation controls to that user. Keep the resource ceiling under administrator control. Start the login in one child and create container groups below the same parent. See {file:lilac-os/lisp/hostd-session.lisp} and the existing `--cgroup` option in {file:lilac-init/c/lilac_spawn.c}. Retest after a fresh login.
- **Exec format error with working limits.** Standard containers need an ARM interpreter visible to their kernel. An administrator can register a trusted, root-owned static QEMU binary at boot. Keep user-writable copies confined to the private namespace. Avoid disabling resource limits to get past either failure.

### Rebuild the rehearsal guest {#guest}

For the Classic MNT Reform 2 with the i.MX8MQ module, start with the matching MNT Debian system image. The recovery used the `reform-system-image` project's job 26117 and `reform-system-imx8mq.img.gz`. If that job expires, locate another build for the same module. Verify the download against trusted producer metadata. Check the decompressed ranges against the matching block map. A block map from the same download alone cannot establish who produced it.

Use {file:lilac-os/scripts/build-reform2-image.sh} as the layout and initramfs reference. A stock Debian login alone cannot exercise the LILAC trial.

1. Stage stock LILAC host tools and service files, a known signed ARM desktop and its selection state. Preserve numeric owners and executable modes. Remove machine IDs, host keys and personal configuration. Use a fresh VM-only identity and a locked first-boot account matching the rehearsal script.
2. Use an ext2 boot partition and a Btrfs second partition with `@root`, `@home`, `@var-log` and `@lilac-generations`. The QEMU command expects `/dev/vda2`, `subvol=@root` and `/usr/local/bin/cl-init`. Check the mount table and run `btrfs check --readonly` on the unmounted root filesystem.
3. Keep the external kernel, matching modules and initrd together. The working pair used `7.3.8-mnt-reform-arm64` with `virtio_blk` and Btrfs support. A QEMU `virt` guest boots with these external files. **Never flash this rehearsal disk to a board.**
4. Hash the raw base. Boot only a fresh qcow2 overlay. Check the first password screen, then run the complete trial against a verified archive. A boot screen alone leaves installation and graphical login untested. The script replaces `vm/arm64-rehearsal`. Save any previous evidence first.

The standard release commands need Python with Zstandard support in `tarfile` for the audit. The [[herbarium#coordination|designated release builder]] uses a claimed ID and an isolated, initialized workspace. With a working bounded container and a dedicated VM identity, run from the lilac-os checkout.

```sh
scripts/lilac-release build "$ws" --arch aarch64
scripts/lilac-release audit "$ws" --arch aarch64
scripts/lilac-release verify-workers "$ws" --arch aarch64
scripts/lilac-release rehearse-arm64 "$ws" --base-img "$base" \
    --kernel "$kernel" --initrd "$initrd" --guest-mem 2048 --tb-size 128 --mem-max 4G
```

Use the rehearsal host for the disposable SSH private key. The script looks under the invoking home at `.ssh/id_ed25519`. Only the corresponding public key belongs in the guest. After stopping QEMU, discard the overlay and confirm the raw base still matches its digest.

### What should survive the next disk loss? {#save}

Keep two copies of the source pins, package list with hashes, compiler wrappers, emulator rule, build scripts and release manifests on independent storage. Record the board module, kernel version, image source and hash, loader requirements and expected test results. Keep private VM bases and keys in separate protected storage. Try the nested-shell probe from the second copy. That small test catches a missing interpreter before the next release.
