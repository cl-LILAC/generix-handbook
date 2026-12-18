#!/bin/sh
# A disposable profile for the book's exercises. Programs still run as your user.
set -eu
root=$(dirname "$(dirname "$(realpath "$0")")")
generix=$(realpath "${GENERIX_DIR:-$root/../generix}")
side2=$(realpath "${CL_SIDE2_DIR:-$root/../cl-side2}")
case ${WAYLAND_DISPLAY:-} in
    "") echo 'Run this from a Wayland session with WAYLAND_DISPLAY set.' >&2; exit 2 ;;
    /*) display=$WAYLAND_DISPLAY ;;
    *)  display="${XDG_RUNTIME_DIR:?Missing Wayland runtime directory}/$WAYLAND_DISPLAY" ;;
esac
test -S "$display" || { echo 'The Wayland display socket is unavailable.' >&2; exit 2; }
test -f "$generix/build/libhal_wlroots.so" && test -f "$generix/build/libgenerix_font.so" || {
    echo 'Build wlroots and font in Generix first. See CONTRIBUTING.md.' >&2
    exit 2
}

umask 077
profile=$(mktemp -d --tmpdir="$(realpath "${TMPDIR:-/tmp}")" handbook.XXXXXXXX)
trap 'rm -rf -- "$profile"' EXIT
mkdir "$profile/run" "$profile/.config" "$profile/Documents"
# Only compiled Lisp is reused across practice sessions.
mkdir -p "$root/build/practice-cache" "$profile/.cache"
ln -s "$root/build/practice-cache" "$profile/.cache/common-lisp"
cp "$root/examples/late-binding.lisp" "$profile/Documents/"
printf 'Meet at the clock.\n' > "$profile/Documents/meeting.txt"
printf 'expected 2\n' > "$profile/Documents/lamp.txt"
notes="$profile/Documents/SilverBulletAiMemory"
mkdir -p "$notes/Lab"
printf '# Practice index\n\n[[Lab/Run#checks|Run the checks]]\n' > "$notes/Index.md"
printf '# Practice run\n\n## Checks\n\n- [ ] Check the input file\n\n[[Index]]\n' > "$notes/Lab/Run.md"
printf 'Temporary home (removed on exit)  %s\nThe first launch compiles Generix.\n' "$profile"
printf 'Practice notes and Switchyard panel offline. Programs still run as you and can reach real files and services.\n'
printf 'Use the inner λ menu. The outer desktop may take keyboard shortcuts.\n'
cd "$profile"
# Keep the absolute address of the outer display, give the inner one its
# own runtime directory and restrict wlroots to the Wayland backend.
env -i PATH="$PATH" LANG=C.UTF-8 HOME="$profile" XDG_CONFIG_HOME="$profile/.config" \
    XDG_RUNTIME_DIR="$profile/run" WAYLAND_DISPLAY="$display" \
    WLR_BACKENDS=wayland WLR_RENDERER=pixman \
    GENERIX_DIR="$generix" CL_SIDE2_DIR="$side2" GENERIX_HANDBOOK_DIR="${GENERIX_HANDBOOK_DIR:-$root}" HANDBOOK_PROFILE="$profile" \
    sbcl --noinform --no-sysinit --no-userinit --script "$root/examples/try-desktop.lisp" "$@"
