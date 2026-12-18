#!/bin/sh
# Real Generix, a private headless Wayland output and an empty home.
set -eu
root=$(dirname "$(dirname "$(realpath "$0")")")
generix=$(realpath "${GENERIX_DIR:-$root/../generix}")
side2=$(realpath "${CL_SIDE2_DIR:-$root/../cl-side2}")
mkdir -p "$root/build"
private=$(mktemp -d "$root/build/session.XXXXXXXX")
trap 'rm -rf -- "$private"' EXIT
mkdir -m 700 "$private/run" "$private/config" "$private/data"
cd "$generix"
test -f build/libhal_wlroots.so && test -f build/libgenerix_font.so || {
    echo 'Build wlroots and font in Generix before make desktop-smoke.' >&2
    exit 2
}
env -u DISPLAY -u WAYLAND_DISPLAY -u GENERIX_MCP_SOCKET -u DBUS_SESSION_BUS_ADDRESS \
    -u HERBARIUM_LIVE -u CL_SOURCE_REGISTRY \
    HOME="$private" XDG_CONFIG_HOME="$private/config" XDG_RUNTIME_DIR="$private/run" \
    XDG_DATA_HOME="$private/data" XDG_CACHE_HOME="$root/build/workspace-cache" \
    GENERIX_DIR="$generix" CL_SIDE2_DIR="$side2" GENERIX_HANDBOOK_DIR="${GENERIX_HANDBOOK_DIR:-$root}" WLR_RENDERER=pixman \
    sbcl --noinform --no-sysinit --no-userinit --script "$root/tests/workspace.lisp" "$@"
