---
id: compositor
title: "Who resizes the other half?"
label: "The compositor"
precis: "Fit two windows into one screen and catch the moment a request leaves Lisp."
type: task
reader: both
status: draft
part: hacking
order: 60
covers:
  - protocol:display-backend
  - protocol:window-protocol
  - setting:xwayland-scaling
  - cmd:close-window
  - sym:configure-entry
  - sym:emit-desktop-layout
  - sym:default-hal-library
  - sym:backend-set-output-power
  - sym:backend-get-output-power
  - cmd:blank-displays
  - cmd:wake-displays
  - sym:start-wl-bridge
  - sym:stop-wl-bridge
  - sym:wl-bridge-running-p
  - sym:backend-bridge-socket
  - cmd:toggle-wl-bridge
  - file:generix/lisp/tier1.lisp
  - file:generix/lisp/hal-abi.lisp
  - file:generix/c/hal.h
  - file:generix/c/hal_wlroots.c
  - file:generix/c/hal_xwayland.c
  - file:generix/c/hal_scene.c
  - file:generix/c/hal_kms.c
  - file:generix/c/hal_kms_gl.c
  - file:generix/c/hal_kms_input.c
  - file:generix/c/hal_kms_bridge.c
  - file:generix/c/hal_kms_bridge_proto.h
  - file:generix/c/generix_wl_bridge.c
requires: []
verified: "2026-12-18 generix@83b63cc"
---

# Who resizes the other half?

Your Listener and a terminal share a screen. Turn the vertical split into a horizontal one. The Listener says the terminal got wider. The terminal still has the old number of columns. Could both reports be right?

Generix has two jobs here. As window manager it decides how much space each window gets. As **compositor** it assembles the picture you see from the images available now. The terminal runs in another process. It gets a say in when a new picture becomes available.

## Take two readings {#readings}

Use the [[architecture#practice|practice desktop]] with only the Listener open. For a second opinion you'll need a standalone Wayland terminal. This example assumes the `foot` executable and `stty` are installed. If they're unavailable, skip to the measured example below.

In the practice Listener paste the following line and click **Eval**. It asks the Generix launcher to start a fresh terminal running `/bin/sh` on the inner display. Like any program you launch here it runs with your permissions.

```lisp
(let ((d (session-display-name *active-session*))) (when (plusp (length d)) (generix.palette::%spawn-raw-command "foot /bin/sh" d nil)))
```

1. Look for a **FOREIGN** row in **Active windows**. The launcher can return the command string even if the program failed to start. If the row never appears, stop here. A window on the outer desktop would be talking to a different compositor.
2. In the new terminal run `stty size`. Copy down the **rows then columns**. Compare with the Listener's **width then height** for that window. The Listener counts logical screen units across the entire tile. The terminal counts whole cells that fit inside its own margins and decorations.
3. With the two windows tiled in BSP, choose **λ → Meta-Run...** in the inner desktop and enter `>bsp-toggle-split-axis`. On a desktop that gets Super keys directly, use {key:bsp-toggle-split-axis}. Read the Listener again. Run `stty size` again too. The old numbers in the terminal scrollback are a record of the previous measurement. On a landscape screen split left and right to start with, expect more columns and fewer rows.
4. Repeat the command to put the split back. In the disposable shell type `exit`. Watch the row disappear and the Listener take the space back. Close the outer practice window when finished.

A small size change can disappear in the rounding to whole cells. A large change that leaves the terminal stuck at the old size is worth investigating. Check whether its frame moved, whether its text reflowed and whether a fresh command runs. Each observation tells you something different. If neither frame moved, first check that the desktop received the shortcut and that you're in BSP mode.

## Account for 37 missing units {#budget}

Take away the panels and gaps. Give Generix a 1280 × 720 screen, two equal tiles and visible titlebars. Put a native Lisp window on the left. On the right put a Wayland client that lets Generix draw its frame.

```text
                           Left   Top   Width   Height
Native tile                   0     0     640      720
Foreign frame               640     0     640      720
Space offered to client     646    31     628      683
```

The frame takes 6 on each side, 31 at the top and 6 at the bottom. The last row describes a **request** for 628 × 683 and a **placement** at (646, 31). You can check the arithmetic before the client even answers. The right edge of the content is 1274. There's room for exactly one more border.

Now suppose the client draws its own titlebar. Predict how much space it will get and which part of the drawing Generix can skip. We'll change that one fact in a running window manager below.

## Under the hood

### Build the pair in memory {#measure}

Open `tests/compositor.lisp` in the Handbook checkout. Complete the [[architecture#practice|build prerequisites]]. This target also runs the [[colophon#fallback|typography measurements]]. Build Generix’s `font` target, use FreeType with BDF support and put `generix-font` next to the two checkouts or set `GENERIX_FONT_DIR` to the font checkout root. Then run the book’s checks from the Handbook directory.

```sh
make build-test
```

Look for the line beginning `Configure`. The experiment uses a private Lisp framebuffer. It never connects to a Wayland server. The subclass `compositor-recorder` keeps the latest requests at the front of two lists. Its most important method fits on two lines.

```lisp
(defmethod generix.hal:backend-configure-surface ((b compositor-recorder) id w h flags)
  (push (list id w h flags) (compositor-configures b)))
```

This method gives the engine no new pixels. That's intentional. We can pause between a request and any response without a race against another process.

Before reading the packet, predict how many textures Generix needs to paint for the pair. Follow `check-compositor-session`. The software backend supplies one output. {sym:make-native-lisp-window} gives the left tile a Lisp object called its **peer**. For the other tile we inject a `SURFACE_MAP` event advertising 320 × 240. {sym:%handle-hal-event} calls {sym:%register-surface}. Both windows now have entries in the same layout. The second entry has a handle and a null peer. Its starting dimensions have already lost to the split.

The latest configure should contain `(4294967303 628 683 1)`. The final 1 marks activation. The large number is `#x100000007`, deliberately too big for 32 bits. In {file:generix/c/hal_wlroots_priv.h}, `make_handle` packs a generation above a one-based slot number. Our synthetic handle names slot index 6 at generation 1. In the real backend `hal_priv_find_surface` checks that the slot is in use and the generation still matches. A late command for a previous occupant should die there.

### Read what the compositor would draw {#packet}

The experiment supplies two tiny textures as stand-ins for finished paintings. {sym:emit-desktop-layout} writes a frame. `compositor-placements` reads two kinds of records out of that frame before it could reach a display. Each row gives kind, handle, x, y, width and height.

```text
5           1     0   0   640   720
5           2   640   0   640   720
7  4294967303   646  31   628   683
```

Kind 5 draws a texture. On a desktop the first texture comes from painting the native application into a canvas in {file:generix/lisp/windows.lisp}. The second comes from `%sync-foreign-ssd-frames` in {file:generix/lisp/session-chrome.lisp}. SSD means server-side decoration. Generix painted the terminal's **frame**. Where is the texture containing the letters?

Kind 7 names a whole foreign surface. Look up `HAL_OP_FOREIGN_SURFACE` in {file:generix/c/hal_scene.c}. For a mapped Wayland toplevel, wlroots already has a tree of scene nodes for the client. The compositor places that tree at the requested origin and enables it. The width and height on this operation don't stretch the client's buffer to fit. Compare the texture path, which calls `wlr_scene_buffer_set_dest_size`. This is why a correct frame can surround old content.

For the second reading, the test injects a `SURFACE_META` event with flags 6. Bit value 4 says the decoration information is valid and 2 says the client draws its own. Find the two assertions after that injection. The new configure ends in `640 720 1`. The middle texture disappears from the packet and the last row starts at (640, 0). The old decoration texture is still available in the fixture. The choice to skip it happens in `%emit-one-window`.

For a small experiment in a scratch checkout, change the test's top inset from 31 to 32. Predict the two assertions that need updating. The first configure height should fall to 682. In the first packet the foreign origin moves down to 32 and its height falls to 682, leaving the bottom edge fixed. The client-decorated assertions should still pass untouched. Restore the fixture when finished.

### Find the other half of resize {#configure}

Start at {sym:configure-entry} in {file:generix/lisp/tier1.lisp}. For an ordinary framed window it subtracts the insets set by `%sync-foreign-frame-insets` in {file:generix/lisp/session.lisp}. Client decoration and fullscreen both bypass that subtraction. With titlebars hidden the theme matters. Don't hard-code our 37 into a new layout.

Follow {protocol:display-backend} through {file:generix/lisp/hal-abi.lisp}. On the wlroots backend the request reaches `hal_surface_configure` in {file:generix/c/hal_wlroots.c}. It queues a control message. On the Wayland side `hal_priv_surface_command` handles it in {file:generix/c/hal_xwayland.c}. Despite the filename, the branch for an initialized Wayland xdg toplevel calls `wlr_xdg_toplevel_set_size` and sets states including activation, fullscreen and tiled edges.

Look in that same file for `on_surface_commit`. An initial commit schedules configuration. Once mapped, the client can submit new pictures over and over. The C code emits `HAL_EV_SURFACE_COMMIT` (34) only when the stored width or height changes. And the Lisp event dispatcher at this revision has **no branch for 34**. Counting those events would miss same-size repaints. Reading the Lisp entry gives you the assigned rectangle even if no matching picture ever arrives.

## System design

### Close tests the ownership rule {#close}

Read {cmd:close-window} with {protocol:window-protocol} open beside it. A native peer receives `window-close-request`. The native method destroys the window and unregisters its entry. There's also a class named `foreign-wayland-window`. If you put a breakpoint only on its close method, you'll miss the path taken by the mapped guest in this exercise. The command checks the entry kind and calls `backend-close-surface` directly.

On wlroots, the Wayland branch sends `wlr_xdg_toplevel_send_close`. The client may need to ask about unsaved work. The last assertions in the test deliberately separate two moments.

1. Request Close on the guest. The recorder sees one handle. Both entries still occupy their halves.
2. Inject `SURFACE_UNMAP` (33), the event produced by `on_surface_unmap`. Only now does the native entry grow to width 1280. Closing it empties the list with no second backend close.

An unmap ends this mapped window's participation in the layout. The process can still own other windows. Conversely a window can be absent from one frame merely because a different tab is visible. Keep the distinction if you add an animation or a window switcher. Freeing every unplaced entry would turn hiding a window into losing it.

### Decide where to investigate {#diagnosis}

- **Wrong outer rectangle.** Inspect the shared layout and the work area. Check panel reservations and gaps before investigating either renderer.
- **Correct outer rectangle, wrong inset.** Compare the outgoing configure and the kind 7 origin with the same decoration flags. Repairing only the painting can leave the client laying out text for a different width.
- **Correct requests, wrong content.** The fixture ends at the Lisp boundary. On a real backend check which handle reached the Wayland handler and what the client committed. For an X11 application follow the separate XWayland branch, which converts positions and dimensions for X. {setting:xwayland-scaling} affects that route. The Wayland terminal above doesn't exercise it.
- **Close appears to do nothing.** Check for a client dialog and for an unmap. A return from the command alone proves neither delivery nor refusal.

There is one more possibility worth testing **if** a resize or Close goes missing under load. In `hal_priv_push_ctrl` the control ring has 2048 slots with one left empty to distinguish full from empty. Frame and texture notifications have separate flags. If the ring is full when a configure or close arrives, the producer skips the write, signals the consumer and returns `false`.

Find the callers in `hal_wlroots.c`. Both `hal_surface_configure` and `hal_surface_close` ignore that return value. A client could keep displaying its previous size or never see Close. Now look at `stage_clip_locked`. It checks the same result before replacing the [[clipboard#seat|previous clipboard selection]]. If the queue refuses a copy, the old selection survives and the caller can report failure.

This is a reading of the full-ring branch. The private experiment never enters that C queue and supplies no evidence that it filled on a desktop. Count skipped writes by message kind and correlate the target handle before attributing a symptom to saturation.

If you change the record format itself, compare {file:generix/c/hal.h} with the Lisp writer and the fixture reader. The draw records are 64 bytes each. The kind is at byte 0, the 64-bit handle at 8 and four single floats begin at 16. A size check alone can't detect swapping two fields. Keeping a nonzero origin, unequal dimensions and a handle above 32 bits in the test makes those mistakes visible.

### Direct bare-metal KMS backend (zero Wayland) {#kms}

Because the Lisp side talks only through {file:generix/c/hal.h} ABI v1, `build/libhal_wlroots.so` is not the only real Tier 0 display backend. `make kms` builds a drop-in sibling library, `build/libhal_kms.so` ({file:generix/c/hal_kms.c}, {file:generix/c/hal_kms_gl.c}, {file:generix/c/hal_kms_input.c}), with zero `libwayland` or `libwlroots` linkage:

- **Bare-metal mode:** Talks directly to `libseat` (hardware `Ctrl+Alt+F1..F12` VT switching and pause/resume), `libdrm` (connector/CRTC/mode discovery, 128-byte EDID `make`/`model`/`serial` decoding for automatic `displays.sexp` profile matching, multi-output `hal_probe_output`/`hal_apply_output_config` with live mode-switching, enable/disable, 90°/180°/270° rotation, integer & fractional HiDPI scaling, VRR activation, hardware DPMS power blanking/waking via {sym:backend-set-output-power}/{sym:backend-get-output-power} and {cmd:blank-displays}/{cmd:wake-displays}, page flips, scale-aware 64×64 hardware DRM cursor plane with automatic GLES software cursor fallback on rotated displays or ARM/embedded DRM drivers without HW cursors, and live `udev` connector hotplug rescanning), `libgbm` + `libEGL`/`libGLESv2` (one shared GLES context matching `EGL_NATIVE_VISUAL_ID` for scanout and Tier 0 shaders / GPU-UI), and `libinput` + `libxkbcommon` (keyboards with Caps/Num/Scroll Lock LED sync, pointers, touchscreens, touchpad policies, 3/4-finger swipe/pinch gestures, laptop lid-switch DPMS blank/wake, and emergency chord).
- **Headless surfaceless EGL mode:** When started with `headless_p` set, runs the same GLES scene compositor, HiDPI scaling, output rotation, live FBO resize, Tier 0 `hal_shader_*` + `:gpu-ui` instanced batcher, event ring, clipboard, synthetic input injection, and `glReadPixels` capture into an offscreen FBO without touching a VT.
- **Selecting a backend:** {sym:default-hal-library} defaults to `build/libhal_wlroots.so` for daily sessions that host Wayland and X11 apps. Pass `--backend kms` to `scripts/generix-session.sh` or set `GENERIX_HAL_BACKEND=kms` (or `:backend :kms` to `make-workspace-session` / `run-standalone-session`) to boot pure native Generix on `build/libhal_kms.so`. Verify zero Wayland linkage, GPU-UI rendering, HiDPI scaling, rotation, live mode resize, and the 0 B idle gate with `make test-hal-kms` ({file:generix/tests/test-hal-kms.lisp}).

### Out-of-process rootless Wayland & X11 compatibility bridge {#wl-bridge}

To run Linux Wayland and X11 apps on `build/libhal_kms.so` without pulling Wayland or `wlroots` back into SBCL or the KMS backend, `make wl-bridge` builds an optional, fault-isolated helper daemon, `build/generix-wl-bridge` ({file:generix/c/generix_wl_bridge.c}):

- **Wayland-agnostic IPC boundary:** `build/libhal_kms.so` ({file:generix/c/hal_kms_bridge.c}) exposes only a local `AF_UNIX` `SOCK_SEQPACKET` + `SCM_RIGHTS` server ({file:generix/c/hal_kms_bridge_proto.h}, queryable via {sym:backend-bridge-socket}) and keeps zero `libwayland` or `libwlroots` linkage. In `GXBR` v2 the bridge supports up to 16 simultaneous peers (namespaced per peer with optional `[host]` title prefixes and per-peer fault isolation) plus relative pointer (`KMS_K2B_INPUT_POINTER_REL`) and pointer-lock (`KMS_B2K_POINTER_LOCK`) events, which also powers [[remote-streaming|remote QUIC window streaming]].
- **Zero-copy DMA-BUF + subsurface compositing & daily-driver protocols:** `build/generix-wl-bridge` auto-discovers an accessible DRM GPU render node (`/dev/dri/renderD*` via `WLR_RENDER_DRM_DEVICE`, falling back cleanly to software rendering when unavailable) and speaks `xdg-shell` (toplevels and `xdg_popup` context menus/dropdowns), `xdg-decoration`, `wl_subcompositor`, `wl_shm`, `zwp_linux_dmabuf_v1`, `zxdg_output_manager_v1` (backed by `wlr_output_layout`), `wp_fractional_scale_v1`, `wp_cursor_shape_v1`, `xdg-activation-v1`, `wl_seat`, `wl_data_device`, `zwp_primary_selection_v1`, and optional lazy XWayland (announcing its allocated `DISPLAY` immediately on startup so X11/CEF apps connect on demand, including `override_redirect` popups) in its own OS process. Simple single-buffer GPU clients forward Linux DMA-BUF fds zero-copy directly into `libhal_kms.so`'s GLES compositor (`HAL_OP_FOREIGN_SURFACE`); surfaces with child `wl_subsurface` trees or client-side decoration shadow margins (`xdg_surface.geometry`) composite through an offscreen render pass that strips CSD shadows, dispatches child `frame_done` callbacks, and forwards the composited buffer zero-copy via DMA-BUF (or persistent per-surface `memfd` SHM fallback), while pointer events route through `wlr_surface_surface_at` with the exact CSD geometry offset. Popups composite above all tiled windows (honoring `HAL_HIDE_POPUPS`) with priority pointer hit-testing; live XKB/repeat settings, XWayland scale, client cursor shapes, and non-blocking bidirectional UTF-8 + binary MIME clipboard payloads (`memfd` via `SCM_RIGHTS`, including external clipboard history via `hal_clipboard_watch_external` / `hal_clipboard_take_external`) flow across the bridge.
- **Fault isolation & on-demand lifecycle:** When the bridge is not running, Wayland/XWayland consumes 0 MB RAM. Start or stop it live with {sym:start-wl-bridge}, {sym:stop-wl-bridge}, {cmd:toggle-wl-bridge}, or `--backend kms --with-wl-bridge` (`GENERIX_WL_BRIDGE=1`). If `generix-wl-bridge` crashes or is killed (`SIGKILL`), `libhal_kms.so` cleanly emits `HAL_EV_SURFACE_UNMAP` for all bridged surfaces, keeps Generix and its native apps alive with zero faults, and accepts a fresh reconnect immediately. Verify end-to-end with `make test-phase-c-bridge` ({file:generix/tests/test-phase-c-bridge.lisp}).

## See also

- [[architecture|Follow a click through Generix]]
- [[protocols|What protocol checks can establish]]
- [[ui-toolkit|Painting a native application]]
