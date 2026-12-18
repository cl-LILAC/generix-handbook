#!/bin/sh
# A self-contained train. No bus socket, existing repository or default git configuration.
set -eu
root=$(dirname "$(dirname "$(realpath "$0")")")
generix=$(realpath "${GENERIX_DIR:-$root/../generix}")
side2=$(realpath "${CL_SIDE2_DIR:-$root/../cl-side2}")
umask 077
profile=$(mktemp -d --tmpdir="$(realpath "${TMPDIR:-/tmp}")" handbook-train.XXXXXXXX)
trap 'rm -rf -- "$profile"' EXIT
mkdir -p "$profile/.cache" "$profile/run" "$root/build/practice-cache"
ln -s "$root/build/practice-cache" "$profile/.cache/common-lisp"
cd "$profile"
env -i PATH="$PATH" LANG=C.UTF-8 HOME="$profile" HANDBOOK_PROFILE="$profile" \
    TMPDIR="$profile" XDG_RUNTIME_DIR="$profile/run" \
    GENERIX_DIR="$generix" CL_SIDE2_DIR="$side2" \
    GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null GIT_TERMINAL_PROMPT=0 \
    sbcl --noinform --no-sysinit --no-userinit --script "$root/examples/train.lisp"
