---
id: remote-streaming
title: "Stream a window across two Generix hosts"
label: "Remote window streaming"
precis: "Forward a foreign Linux app or native Generix window over QUIC without proxying Wayland."
type: task
reader: both
status: draft
part: hacking
order: 70
aliases:
  - generix-stream
  - gxbr-v2
covers:
  - cmd:send-window-to-host-cmd
  - cmd:stop-all-streams-cmd
  - sym:generix-quic-available-p
  - sym:remote-stream-surface-p
  - sym:start-native-window-stream
  - sym:stop-native-window-stream
  - sym:active-native-streams
  - sym:send-window-to-host
  - sym:pull-window-from-host
  - sym:stream-remote-app
  - sym:list-active-streams
  - sym:stop-all-streams
  - sym:*stream-remote-launcher*
  - file:generix/c/generix_quic.h
  - file:generix/c/generix_quic.c
  - file:generix/c/generix_stream_wire.h
  - file:generix/c/generix_stream.c
  - file:generix/c/generix_stream_video.h
  - file:generix/c/generix_stream_video.c
  - file:generix/c/generix_stream_audio.h
  - file:generix/c/generix_stream_audio.c
  - file:generix/c/generix_stream_gamepad.h
  - file:generix/c/generix_stream_gamepad.c
  - file:generix/c/generix_stream_wl_sink.h
  - file:generix/c/generix_stream_wl_sink.c
  - file:generix/c/gxbr_client.h
  - file:generix/c/gxbr_client.c
  - file:generix/c/hal_kms_bridge_proto.h
  - file:generix/c/hal_kms_bridge.c
  - file:generix/lisp/stream-export.lisp
  - file:generix/scripts/generix-stream-native.lisp
  - file:generix/tests/test_generix_quic.c
  - file:generix/tests/test_generix_video.c
  - file:generix/tests/test_generix_audio.c
  - file:generix/tests/test-generix-stream.lisp
  - file:generix/tests/test-generix-stream-m2.lisp
  - file:generix/tests/test-generix-stream-m3.lisp
  - file:generix/tests/test-generix-stream-wl-sink.lisp
requires: []
verified: "2026-12-26 generix@fa5b66b"
---

# Stream a window across two Generix hosts

You want to run a heavy browser, compiler UI, or 3D game on a fast workstation while interacting with its window as a normal tiled or floating surface on a thin laptop. Instead of proxying raw Wayland wire traffic over TCP, `generix-stream` extends the local [[compositor#wl-bridge|GXBR bridge]] across a pinned TLS 1.3 QUIC session.

## Run a remote application {#run}

Build the streaming toolchain in Generix with `make check-stream-deps && make quic gxbr-client stream` (`make check-stream-deps` checks headers and libraries and prints exact Arch/Debian package commands if anything is missing). Both hosts only need `ssh` reachability and UDP connectivity on the ephemeral QUIC port chosen during bootstrap.

From a terminal on your local laptop, stream a foreign Linux application or a native Generix app from `workstation.example`:

```sh
# Crisp damage-rect LZ4 frames (best for browsers, editors, UI tools)
generix-stream workstation.example:firefox --lz4

# Hardware VA-API H.264 / HEVC with Opus audio and gamepad forwarding
generix-stream workstation.example:/path/to/game.sh --hardware --audio --gamepad
generix-stream workstation.example:/path/to/game.sh --hevc --bitrate 12000

# Adaptive switching: crisp LZ4 when text is calm, hardware H.264 during sustained motion
generix-stream workstation.example:firefox --auto

# Native Generix / GLisp application with zero double-compositing
generix-stream workstation.example:presentation-listener --native --lz4
```

What to expect:

1. `generix-stream` (bundled in `<gen>/bin/generix-stream` on desktop generations so it is on your session `$PATH`) runs a short Mosh-style SSH bootstrap on `workstation.example`. When `--remote-bin` is omitted, the bootstrap automatically resolves `generix-stream` from `$PATH` or the remote host's active LILAC desktop generation (`bin/` or `build/`, compatible with both POSIX shells and `glish`). The remote daemon binds an ephemeral UDP port, generates an ephemeral Ed25519 TLS 1.3 certificate, prints `GXQUIC <port> <64-hex-sha256>` on stdout, and exits SSH.
2. The local client verifies the pinned certificate fingerprint over QUIC (`libngtcp2` + GnuTLS), opens a local window titled `[workstation.example] <title>`, and begins forwarding keyboard, pointer (including relative pointer and pointer lock), scroll, clipboard, and optional gamepad events.
3. Closing the local window (or pressing `Ctrl+C` in the terminal) tears down the QUIC session and stops the remote sender cleanly. If the remote host drops off the network, the local desktop unmaps the remote surface after the 15-second reconnect grace window without faulting any local windows.

## Hand off a live native window {#handoff}

You can also move an already-running native Generix window off your workstation screen without disturbing your local layout, or pull a remote window into your current desktop from Lisp or Meta-Run:

- **Meta-Run:** Focus a native Generix window and run {cmd:send-window-to-host-cmd} with the destination host name. Run {cmd:stop-all-streams-cmd} to end all active streams and restore parked native windows back to your local Activity.
- **Lisp REPL:**
  - Call {sym:send-window-to-host} to park a live native window in Shadow Realm (hidden from the sender's visible Activity) and stream its offscreen BGRA surface directly to a destination host.
  - Call {sym:pull-window-from-host} to pull a native Generix app from a remote host, or {sym:stream-remote-app} to launch a foreign Linux app remotely.
  - Call {sym:list-active-streams} to inspect both `:outbound` native streams and `:inbound` remote surfaces (matched by {sym:remote-stream-surface-p}).
  - Call {sym:stop-all-streams} to terminate active streams and unpark every locally owned window back into its original Activity.

## Under the hood {#under-the-hood}

### Check transport, codecs, and the 0 B idle gate {#measure}

Before opening a live cross-host stream, verify the local C transport/codec stack and the headless end-to-end Lisp suites in Generix:

```sh
make test-quic
make test-generix-stream
```

Predict what the steady-state memory meter should read while a streamed window sits open with no pixel changes and no user input.

- {file:generix/tests/test_generix_quic.c} tests Ed25519 certificate pinning, fingerprint mismatch rejection, multi-stream framing, RFC 9221 unreliable datagrams, and peer disconnect handling in `build/libgenerix_quic.so` ({file:generix/c/generix_quic.c}).
- {file:generix/tests/test_generix_video.c} exercises the encoder/decoder ladder in {file:generix/c/generix_stream_video.c} (`h264_vaapi` / `hevc_vaapi` with `async_depth=1` for zero-frame lag, `v4l2m2m` hardware decode, and low-delay software fallback).
- {file:generix/tests/test_generix_audio.c} tests 48 kHz stereo `OPUS_APPLICATION_RESTRICTED_LOWDELAY` framing, silence gating, and packet-loss concealment in {file:generix/c/generix_stream_audio.c}.
- {file:generix/tests/test-generix-stream.lisp}, {file:generix/tests/test-generix-stream-m2.lisp}, {file:generix/tests/test-generix-stream-m3.lisp}, and {file:generix/tests/test-generix-stream-wl-sink.lisp} run full sender-to-receiver loopback pipelines across KMS, native Shadow-Realm export, Wayland fallback, VA-API H.264/HEVC, `--auto` switching, and bidirectional clipboard while asserting **0 bytes consed** and **0 redundant commits** across 4,096 idle ticks.

### Follow a native window into Shadow Realm {#shadow-realm}

Open {file:generix/lisp/stream-export.lisp} and trace {sym:start-native-window-stream} and {sym:stop-native-window-stream}:

- {sym:generix-quic-available-p} verifies `build/libgenerix_quic.so` matches `GX_QUIC_ABI_VERSION`.
- When attaching to an existing native window, `start-native-window-stream` parks the window via `engine-park-window` (setting its activity to `NIL`), allocates a padded offscreen BGRA canvas, and crops out the local Motif border using `frame-content-geometry` before calling `gxbr_client_commit_bgra` ({file:generix/c/gxbr_client.c}). Incoming pointer coordinates are shifted by the same chrome inset so the receiver draws a single `[host]` frame while widget hit-testing stays pixel-accurate.
- In steady-state idle ticks, the exporter reuses a single preallocated `gxbr-client-event` alien struct and skips redraws whenever the window's dirty bit is clear, keeping idle allocation at 0 bytes.
- {sym:active-native-streams} returns the currently active outbound stream records, and binding {sym:*stream-remote-launcher*} lets automated tests inspect the exact CLI arguments assembled by {sym:pull-window-from-host} and {sym:stream-remote-app} without spawning SSH.

## System design {#system-design}

### Two senders, two sinks, one wire protocol {#architecture}

`generix-stream` ({file:generix/c/generix_stream.c}, wire format in {file:generix/c/generix_stream_wire.h}) deliberately avoids Wayland protocol proxying across the network. Every frame and input event crosses the same compact `GXBR` v2 boundary:

- **Foreign Linux sender:** Launches a headless `build/generix-wl-bridge --shm-only` process on the remote host to host Wayland/X11 clients (`xdg-shell`, `wl_shm`, `wlr_relative_pointer_v1`, clipboard) and feed clean damage rectangles into `generix-stream`.
- **Native Generix sender:** Streams directly from a live Generix session's Shadow Realm ({file:generix/lisp/stream-export.lisp}) or falls back to a standalone headless runner ({file:generix/scripts/generix-stream-native.lisp}) with zero double-compositing.
- **Native KMS sink (zero Wayland):** `build/libhal_kms.so` ({file:generix/c/hal_kms_bridge.c}, {file:generix/c/hal_kms_bridge_proto.h}) accepts up to 16 simultaneous `GXBR` v2 peers on its `AF_UNIX` `SOCK_SEQPACKET` socket, namespaces each peer's surface IDs, prefixes remote window titles with `[host]`, isolates peer disconnects, and keeps zero `libwayland` or `libwlroots` linkage. Live KMS sessions export `GENERIX_KMS_BRIDGE_SOCK` to child processes and D-Bus, and in the default `--sink auto` mode `generix-stream` also auto-discovers the newest live `generix-kms-bridge-*.sock` in `$XDG_RUNTIME_DIR` or `/run/user/<uid>` (skipping dead PIDs) so one-shot commands work without `--sink` or `--kms-socket` even from SIDE2 terminals or SSH shells.
- **Wayland desktop fallback sink:** When the local desktop runs on `build/libhal_wlroots.so` (which has no `GXBR` socket), `generix-stream` automatically opens a native `xdg-shell` + `wl_shm` client window via {file:generix/c/generix_stream_wl_sink.c}, preserving the same `[host]` title, resize negotiation, and close teardown.

### Multiplexing channels over one QUIC connection {#transport}

A single pinned QUIC session carries independent streams and unreliable datagrams without TCP head-of-line blocking:

- **Control & input stream:** Ordered low-latency keyboard, absolute/relative pointer, pointer lock, resize configure, close, gamepad, and clipboard packets.
- **Video stream:** Carries `--raw`, `--lz4` damage rects, `--hardware` (`--h264`), `--hevc`, or `--auto` frames. In `--auto` mode, five consecutive rapid full-area commits promote the surface to hardware H.264, and 1.5 seconds of calm return it to lossless LZ4.
- **Audio datagrams:** When `--audio` is enabled, {file:generix/c/generix_stream_audio.c} isolates the remote app on a PulseAudio/PipeWire null sink (`libpulse-simple` loaded via `dlopen`) and sends 10 ms Opus packets over QUIC RFC 9221 unreliable datagrams so a dropped audio packet never stalls video or cursor input.
- **Gamepad forwarding:** When `--gamepad` is enabled, {file:generix/c/generix_stream_gamepad.c} reads local Linux `evdev` controllers with zero idle allocation and injects events remotely via `/dev/uinput` or the `GXBR` client channel.

## See also

- [[compositor|Who resizes the other half?]]
- [[windows|Where did my window go?]]
- [[architecture|Follow a click through Generix]]
