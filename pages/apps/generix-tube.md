---
id: generix-tube
title: "Watch YouTube with Generix Tube"
label: "Generix Tube"
precis: "LAN YouTube client with embedded mpv, Pop-Out/Fullscreen, Home, and LispAmp handoff."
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
  - sym:tube-play-next
  - sym:tube-play-prev
  - sym:tube-toggle-theater
  - sym:tube-toggle-popout
  - sym:tube-toggle-fullscreen
  - sym:tube-deck-source
  - sym:tube-lispamp-source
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

**Generix Tube** is a lightweight, keyboard-first YouTube browser and player frontend built on `generix.ui` and backed by a LAN `generix-tube` companion daemon. Heavy work—`yt-dlp` stream extraction, JavaScript challenge solving, InnerTube recommendations/related/comments, Atom RSS subscription polling, and PNG thumbnail resizing—runs on the companion daemon while the Generix desktop stays fast and allocates **0 bytes** while idle.

## Opening and configuring Generix Tube

Launch Generix Tube from Meta-Run with {cmd:open-generix-tube}, or open a specific video URL directly with {cmd:generix-tube-open-url}.

Configure the companion daemon endpoint using {setting:generix-tube-url} (or `~/.config/generix-tube/url` / `GENERIX_TUBE_URL`), a `0600` bearer token file at {setting:generix-tube-token-file}, and an optional custom CA certificate at {setting:generix-tube-ca-cert}. Preferred resolution is controlled by {setting:generix-tube-quality} (`:best`, `:1080p`, `:720p`, `:480p`), and the local video player binary by {setting:generix-tube-mpv-binary}.

## Daily workflow and shortcuts

- **Navigation tabs (`1`–`7`):** Switch between personalized **Home** recommendations (`1`), chronological RSS **Feed** (`2`), **Find** / Search (`3`), persistent **Queue** (`4`), authenticated **Watch Later** (`5`), **History** (`6`), and **Subscriptions** (`7`).
- **Browse & search:** Move through rows with `j`/`k`, arrow keys, or single-click; double-click or press `Enter` to play; press `/` to focus the search/URL bar (accepts queries, direct YouTube URLs, or `@handle` subscriptions while on the Subs tab).
- **Embedded video, Theater mode, Pop-Out & Fullscreen:** Pressing `Enter` or clicking **Play** launches `mpv` embedded directly inside Generix Tube's right-hand 16:9 viewport. Click the viewport (or press `Space`) to pause/resume, double-click the viewport (or press `f` / **Full**) for edge-to-edge fullscreen, press `T` (**Theater**, `Esc` to exit) to expand the video to fill the entire Generix Tube window while keeping the bottom controls dock visible, or press `p` (**Pop Out** / **Dock**) to detach `mpv` into its own focused window and dock it back without interrupting playback.
- **Video controls dock:** Drag or click the bottom seek scrubber (with chapter ticks), skip `-10s` / `+10s` (`Left`/`Right` or `[`/`]`, hold `Shift` for `+/-30s`), step Prev/Next video (`<` / `>`), adjust volume (`-`/`=` or drag the volume bar), toggle mute (`v`), cycle speed, or toggle captions (`C` / **CC**).
- **Detail pane (`i` / `c` / `t` / `n` / `m`):** Inspect stream presets and description (`i`), click or jump to chapters (`c`), load searchable timestamped transcripts (`t`), browse **Up Next / Related** videos (`n`), or read paginated top **Comments** (`m`).
- **LispAmp source & 1-key audio handoff (`a`):** Generix Tube registers {sym:tube-deck-source} (`"Generix Tube"`) in LispAmp's **Sources** list so LispAmp can control live Generix Tube video directly—including play/pause, seek, volume, mute, repeat, and a dedicated video-controls bar (`-10s`, `+10s`, `Theater`, `Pop Out`/`Dock`, `Full`, `CC`, `Show Tube`). Pressing `a` stops video playback and hands the audio-only Opus/AAC stream to LispAmp at the exact current timestamp.
- **Queue, Watched & Object Shelf:** Press `q` to toggle queue membership, `w` to toggle watched state, and `s` to pin the video URL (including live timestamp) to the Object Shelf.

## Under the hood

### Pluggable video playback & Tier 1 surface embedding

Video playback is isolated behind {sym:video-player-protocol} in `apps/generix-tube/protocol.lisp`. The default implementation, {sym:mpv-ipc-backend}, launches `mpv` with `--input-ipc-server`, `--wayland-app-id`, and per-header `--http-header-fields-append` flags, communicating over an `AF_UNIX` socket via pure SBCL `sb-bsd-sockets` JSON IPC (passing separate `--audio-file` for adaptive streams and generated `FFMETADATA1` chapters).

During {sym:tube-register-integrations}, Generix Tube registers a Tier 1 embedded-surface claimer (`generix.tier1:register-embedded-surface-claimer`) matching each launch's unique `generix-tube-mpv:` app-id. When `mpv` maps its Wayland surface, Generix claims it before BSP/tabbed placement and composites it directly inside Generix Tube's video rect at 0 B/frame via `surface-entry-attach-foreign-surface`. {sym:tube-toggle-popout} and {sym:tube-toggle-fullscreen} detach/unhide and re-dock the live foreign surface on demand without restarting `mpv`. {sym:mock-video-player-backend} supports deterministic headless testing.

### LispAmp audio handoff

{sym:tube-lispamp-backend} subclasses `generix.lispamp:audio-source` and implements `audio-deck-protocol` over `mpv --no-video` JSON IPC. Calling {sym:tube-handoff-to-lispamp} (or pressing `a` via {sym:tube-handoff-selected-to-lispamp}) stops any active video surface, launches the audio-only stream at the exact current second, and opens LispAmp attached to that backend.

### Secret hygiene and 0 B idle discipline

All HTTP requests in `apps/generix-tube/client.lisp` invoke bounded `curl --config -` so URLs and bearer tokens are passed strictly via stdin (never process arguments) and zeroed after each call. Steady-state rendering caches all formatted strings and embedded surface coordinates on state transitions, and the registered session poller allocates 0 bytes when idle.

### Tier 2 live package

Generix Tube ships as a pure Common Lisp Tier 2 live package (`generix-pkg-generix-tube`, version reported by {sym:generix-tube-package-version} and verified in an isolated worker by {sym:generix-tube-package-self-check}).
