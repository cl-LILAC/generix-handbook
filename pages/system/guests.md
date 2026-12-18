---
id: guests
title: "What can a guest application reach?"
label: "Guest definitions"
precis: "Check a viewer’s file and network access in an offline launch plan."
type: task
reader: both
status: draft
part: system
order: 90
covers:
  - file:lilac-os/lisp/guests.lisp
  - file:lilac-os/lisp/ctl.lisp
  - file:lilac-os/lisp/os-protocol.lisp
requires: []
verified: "2026-12-18 generix@83b63cc lilac-os@80b7f3f"
---

# What can a guest application reach?

Our [[service-manifests|report indexer]] has produced a text file. We'd like to open it in an ordinary Linux viewer. The viewer needs a window and read access to the reports. Why would it need to rewrite them or use the network?

In LILAC a **foreign guest** here is an application launched with a description of its execution environment. The example uses a Linux process and Bubblewrap. There's no virtual machine to boot. The useful artifact for a review is the **launch plan**, a list of arguments and environment settings the launcher would give to the next program.

## Watch two permissions change {#viewer}

Take the invented viewer below. It expects to find today's file at `/reports/today.txt` inside its environment. The reports would live under `/example/reports` outside. Neither path has to exist for this exercise.

```lisp
(:name :report-viewer
 :command ("/usr/bin/example-viewer" "/reports/today.txt")
 :network-p nil
 :ro-paths (("/example/reports" "/reports"))
 :env (("REPORT_MODE" "preview")))
```

Cover the last three lines. With only a name and command, what network access would you expect from the default tier called **strict**?

The native planner starts with `--unshare-all`, then adds `--share-net` by default. The latter requests the host network namespace. Uncover the `:network-p nil` line. Now the plan retains the first flag and omits the second. That's the concrete change to look for when reviewing this native strict plan.

Read the pair in `:ro-paths` from left to right. The host directory becomes visible **read-only** at the guest destination. That makes the whole directory available, including other people's reports if they share it. A viewer that only needs one file is a reason to narrow the source further. Moving the pair to `:shared-paths` would put it with the **writable** binds.

### Check the argument list {#plan}

From the Handbook root with the [[service-manifests#fixture|offline prerequisites]], run the same fixture script. No viewer, display server or Bubblewrap installation is needed for the guest portion.

```sh
sbcl --noinform --no-sysinit --no-userinit --script tests/definitions.lisp
```

Look for `report-viewer` and `no --share-net`. The script supplies the planner with a fictional home, runtime directory and Wayland socket name. Here are selected arguments from the plan in order. The line breaks group options for reading.

```text
/usr/bin/bwrap
--unshare-all --die-with-parent --new-session --clearenv
--bind /example/runtime/wayland-test /example/runtime/wayland-test
--ro-bind /example/reports /reports
--setenv REPORT_MODE preview
-- /usr/bin/example-viewer /reports/today.txt
```

Why is there still a writable bind? The viewer needs to talk to the display. Access to a local socket can let a program ask another process to do work. Removing network sharing doesn't establish that all communication is impossible. A read-only source also doesn't prevent copying what was read.

The last `--` separates Bubblewrap options from the program and its arguments. Check the path there against the **destination** of the reports bind. If the viewer had been given `/example/reports/today.txt`, the mapping above wouldn't put the file where the viewer expected it.

## Under the hood

### The guest key guide {#keys}

The script checks this list against `*guest-spec-allowed-keys*` in {file:lilac-os/lisp/guests.lisp}. Guest files accept a narrower vocabulary than Common Lisp. The reader rejects several reader macros and checks for pure data. The property list checker in {file:lilac-os/lisp/os-protocol.lisp} requires unique keyword keys.

**Identity**

- `:name` is required. Use a keyword or a name string.
- `:command` is a required nonempty list of strings. The first names the executable or identifies the Flatpak application.
- `:description` takes a string, empty by default.
- `:runtime` defaults to `:native`. Alternatives are `:appimage` and `:flatpak`.
- `:tier` defaults to `:strict`. Other choices are `:workspace` and `:passthrough`. Read the generated options before trusting a tier name.

**Access requests** use Lisp booleans `t` and `nil`. The first two default to true. The others default to nil.

- `:wayland-p` requests access to the Wayland display.
- `:network-p` requests network sharing. Check which runtime and tier implement it.
- `:gpu-p` requests graphics device access, including `/dev/dri` in the Bubblewrap plan.
- `:audio-p` requests access to host audio services.
- `:xwayland-p` requests X11 display access.
- `:input-devices-p` requests direct input access. The native planner can expose the entire `/dev/input` directory.
- `:rt-audio-p` requests real-time audio handling. It can produce a warning without granting scheduling privileges.

**Files and process settings**

- `:ro-paths` lists read-only paths. One string uses the same path on both sides. A pair supplies source and destination.
- `:rw-paths` uses the same syntax for writable paths.
- `:shared-paths` joins the writable list. All three lists start empty.
- `:env` takes pairs of strings, unlike the service manifest's `"NAME=value"` entries.
- `:working-dir` requests a starting directory. Use absolute paths or the supported home shorthand `~/`. The path validator rejects `..` components. A valid path can still be absent inside the guest.
- `:cgroup-limits` takes a property list using `:memory-max`, `:memory-high`, `:cpu-max`, `:cpu-weight`, `:pids-max` or `:io-max`. Values can be nonnegative integers or suitable nonempty strings. The kernel has further requirements.

### What happens to a typo? {#typo}

Change `:network-p` to `:network` on paper. Unlike the service validator, the guest validator rejects unknown keys. Our test writes a temporary file with one good entry followed by one bad entry. `load-foreign-guest-spec` validates every form before registering any of them. The private registry stays empty. Replacing the file with the viewer alone makes the plan available.

## System design

### Who actually runs it? {#launch}

In {file:lilac-os/lisp/ctl.lisp}, `guest list` and `guest plan` can read the system and user guest directories, `/etc/lilac/guests.d/` and `~/.config/lilac/guests.d/`. Supplying `--dir` before the name selects a separate directory. The loader considers sorted `.lisp` and `.sexp` files. An ordinary plan can reflect your real environment. The exercise supplies synthetic values directly to the native planner and skips executable checks.

The `guest run` branch goes further. It checks the launcher, starts a child and waits. Missing Bubblewrap doesn't trigger a silent switch to passthrough. Control group attachment is best effort after spawning and needs a supplied group root. The CLI call here supplies no such root. A limits field in the descriptor alone gives you no measured resource ceiling.

Changing the tier or runtime changes the interpretation of the file. Native workspace explicitly requests `--unshare-net` when networking is off. Native passthrough launches directly with inherited environment and can't enforce these mount or network restrictions. Flatpak goes through its own planner. For example, its filesystem options use the source path and don't reproduce our two-path remapping.

A plan can show a Wayland socket that a launch leaves out. Planning can skip the existence check. At launch this planner expects a socket name like `wayland-0` under `XDG_RUNTIME_DIR` and rejects an absolute `WAYLAND_DISPLAY`. If the socket is missing, look for a warning and an omitted mount. Compare that rule with the [[inside-generix#practice|practice launcher]], which deliberately carries an absolute display address across a change of runtime directory.

If the viewer fails, keep the original definition and compare the plan, warnings and exit status. Check the destination path and display request before considering broader access. Restoring the old descriptor affects future launches. It leaves an existing child unchanged and can't recover overwritten reports. That's a good reason to choose a read-only mapping before the first launch.
