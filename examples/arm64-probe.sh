#!/usr/bin/env bash
# Check nested ARM64 exec on Linux. Only use trusted, distribution-verified
# inputs. No build, no host binfmt registration and no persistent guest writes.
set -euo pipefail
die() { echo "arm64-probe: $*" >&2; exit 1; }
[[ $# == 3 ]] || die 'expected SYSROOT STATIC_QEMU BINFMT_CONF'
(( EUID != 0 )) || die 'run as an ordinary user'
root=$(realpath -e -- "$1")
qemu=$(realpath -e -- "$2")
[[ $root != / && -x "$root/usr/bin/bash" ]] || die 'expected an unpacked ARM64 root'
[[ -x $qemu && $qemu =~ ^/[a-zA-Z0-9_./-]+$ ]] || die 'expected a static emulator at a simple absolute path'
rule=$(cat -- "$3")
[[ $rule == :qemu-aarch64:M::*:/usr/bin/qemu-aarch64-static:FP && $rule != *$'\n'* ]] ||
    die 'expected one qemu-aarch64-static rule with FP flags'
outer=$(readlink /proc/self/ns/user)
# This script has no separate mode that writes to the caller's binfmt mount.
exec unshare --user --map-root-user --mount --propagation private --net \
    --pid --fork --mount-proc bash -seu -- "$outer" "$root" "$qemu" "$rule" <<'INNER'
[[ $EUID == 0 && "$(readlink /proc/self/ns/user)" != "$1" ]]
root=$2
qemu=$3
rule=$4
mount -t binfmt_misc -o nosuid,nodev,noexec binfmt_misc /proc/sys/fs/binfmt_misc
printf '%s\n' "${rule/\/usr\/bin\/qemu-aarch64-static/$qemu}" > /proc/sys/fs/binfmt_misc/register
grep -qx enabled /proc/sys/fs/binfmt_misc/qemu-aarch64
exec bwrap --die-with-parent --new-session --ro-bind "$root" / \
    --proc /proc --dev /dev --tmpfs /tmp --chdir /tmp \
    --clearenv --setenv PATH /usr/bin:/bin --setenv HOME /tmp \
    --setenv LC_ALL C /bin/bash -ec '
        arch=$(/usr/bin/env /bin/sh -ec "uname -m")
        test "$arch" = aarch64
        printf "Nested shell reports %s\n" "$arch"
        sbcl --version
        make --version > /tmp/make-version
        head -1 /tmp/make-version
        git --version
        python3 -V
        gcc -dumpmachine | grep -x aarch64-linux-gnu
        g++ -dumpmachine | grep -x aarch64-linux-gnu
        pkg-config --modversion wlroots-0.20
    ' </dev/null
INNER
