---
id: generix-tube
title: "Watch YouTube with Generix Tube"
label: "Generix Tube"
precis: "LAN-backed YouTube browser, mpv IPC player, and 1-key LispAmp audio handoff."
type: task
reader: both
status: draft
part: apps
order: 70
covers:
  - app:generix-tube
  - cmd:open-generix-tube
  - cmd:generix-tube-open-url
  - setting:generix-tube-url
  - setting:generix-tube-token-file
  - setting:generix-tube-ca-cert
  - setting:generix-tube-quality
  - setting:generix-tube-mpv-binary
  - sym:video-player-protocol
  - sym:mpv-ipc-backend
  - sym:mock-video-player-backend
  - sym:tube-lispamp-backend
  - sym:tube-handoff-to-lispamp
  - sym:tube-play-selected
  - sym:tube-handoff-selected-to-lispamp
  - sym:tube-clip-selected-to-shelf
  - sym:tube-register-integrations
  - sym:generix-tube-package-version
  - sym:generix-tube-package-self-check
  - file:generix/apps/generix-tube/package.lisp
  - file:generix/apps/generix-tube/protocol.lisp
  - file:generix/apps/generix-tube/client.lisp
  - file:generix/apps/generix-tube/mpv-backend.lisp
  - file:generix/apps/generix-tube/tube-ui.lisp
---

# Watch YouTube with Generix Tube

**Generix Tube** is a lightweight, keyboard-first YouTube browser and player frontend built on `generix.ui` and backed by a LAN `generix-tube` companion daemon. Heavy work—`yt-dlp` stream extraction, JavaScript challenge solving, Atom RSS subscription polling, and PNG thumbnail resizing—runs on the companion daemon while the Generix desktop stays fast and allocates **0 bytes** while idle.

## Opening and configuring Generix Tube

Launch Generix Tube from Meta-Run with {cmd:open-generix-tube}, or open a specific video URL directly with {cmd:generix-tube-open-url}.

Configure the companion daemon endpoint using {setting:generix-tube-url} (or `~/.config/generix-tube/url` / `GENERIX_TUBE_URL`), a `0600` bearer token file at {setting:generix-tube-token-file}, and an optional custom CA certificate at {setting:generix-tube-ca-cert}. Preferred resolution is controlled by {setting:generix-tube-quality} (`:best`, `:1080p`, `:720p`, `:480p`), and the local video player binary by {setting:generix-tube-mpv-binary}.

## Daily workflow and shortcuts

- **Navigation tabs (`1`–`6`):** Switch between chronological RSS **Feed** (`1`), **Search** (`2`), persistent **Queue** (`3`), authenticated **Watch Later** (`4`), **History** (`5`), and **Subscriptions** (`6`).
- **Browse & search:** Move through rows with `j`/`k` or arrow keys; press `/` to focus the search/URL bar (accepts queries, direct YouTube URLs, or `@handle` subscriptions while on the Subs tab).
- **Play & transport:** Press `Enter` to resolve and play in `mpv`, `Space` to pause/resume, `[` / `]` to seek `-10s` / `+10s`, and `x` to stop and sync resume position back to the companion daemon.
- **Detail pane (`i` / `c` / `t`):** Inspect stream presets and description (`i`), click or jump to chapters (`c`), or load searchable timestamped transcripts (`t`) where selecting any cue seeks directly to that timestamp.
- **1-key LispAmp handoff (`a`):** Closes the video window and immediately hands the resolved audio-only Opus/AAC stream to LispAmp starting from the exact current playback timestamp, with cached PNG sleeve artwork and live PipeWire FFT meters.
- **Queue, Watched & Object Shelf:** Press `q` to toggle queue membership, `w` to toggle watched state, and `s` to pin the video URL (including live timestamp) to the Object Shelf.

## Under the hood

### Pluggable video playback protocol

Video playback is isolated behind {sym:video-player-protocol} in `apps/generix-tube/protocol.lisp`. The default implementation, {sym:mpv-ipc-backend}, launches `mpv` with `--input-ipc-server` and communicates over an `AF_UNIX` socket using pure SBCL `sb-bsd-sockets` JSON IPC (passing separate `--audio-file` for adaptive streams and generated `FFMETADATA1` chapters). {sym:mock-video-player-backend} supports deterministic headless testing, and future embedded `GXBR` backends can replace `mpv-ipc-backend` without changing the UI layer.

### LispAmp audio handoff

{sym:tube-lispamp-backend} subclasses `generix.lispamp:audio-source` and implements `audio-deck-protocol` over `mpv --no-video` JSON IPC. Calling {sym:tube-handoff-to-lispamp} (or pressing `a` via {sym:tube-handoff-selected-to-lispamp}) stops any active video window, launches the audio-only stream at the exact current second, and opens LispAmp attached to that backend.

### Secret hygiene and 0 B idle discipline

All HTTP requests in `apps/generix-tube/client.lisp` invoke bounded `curl --config -` so URLs and bearer tokens are passed strictly via stdin (never process arguments) and zeroed after each call. Steady-state rendering caches all formatted strings on state transitions, and the registered session poller allocates 0 bytes when idle.

### Tier 2 live package

Generix Tube ships as a pure Common Lisp Tier 2 live package (`generix-pkg-generix-tube`, version reported by {sym:generix-tube-package-version} and verified in an isolated worker by {sym:generix-tube-package-self-check}).
