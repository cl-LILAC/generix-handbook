---
id: voyager
title: "Browse the web with Voyager"
label: "Voyager Browser"
precis: "Native WPE WebKit browser with persistent vertical tabs and :gpu-ui hints."
type: task
reader: both
status: draft
part: apps
order: 69
covers:
  - app:voyager
  - cmd:open-voyager
  - cmd:voyager-open-url
  - sym:voyager-open-window
  - sym:web-open
  - sym:web-navigate
  - sym:web-toggle-js
  - sym:web-toggle-zen
  - sym:web-toggle-rail
  - sym:web-detach-tab
  - sym:web-absorb-window
  - sym:web-hibernate-tab
  - sym:web-wake-tab
  - sym:web-allow-tls
  - sym:voyager-trust-tls-pin
  - sym:voyager-revoke-tls-pin
  - sym:web-set-zoom
  - sym:web-reply-script-dialog
  - sym:web-reply-file-chooser
  - sym:web-sync-scroll
  - sym:voyager-close-group
  - sym:voyager-reopen-group
  - sym:voyager-delete-group
  - sym:voyager-prefer-shm-p
  - sym:web-clip-to-shelf
  - sym:web-read-in-folio
  - sym:web-fill-password
  - sym:resolve-site-policy
  - sym:voyager-resolve-input-url
  - sym:voyager-default-content-filter-json
  - sym:voyager-enforce-live-tab-budget
  - sym:voyager-generate-hint-labels
  - sym:voyager-enter-hints
  - sym:voyager-enter-leader
  - sym:voyager-start-engine
  - sym:voyager-stop-engine
  - sym:voyager-register-integrations
  - sym:voyager-package-version
  - sym:voyager-package-self-check
  - sym:register-embedded-surface-claimer
  - sym:surface-entry-attach-foreign-surface
  - sym:surface-entry-detach-foreign-surface
  - file:generix/apps/voyager/package.lisp
  - file:generix/apps/voyager/policy.lisp
  - file:generix/apps/voyager/session-store.lisp
  - file:generix/apps/voyager/protocol.lisp
  - file:generix/apps/voyager/hints-leader.lisp
  - file:generix/apps/voyager/integrations.lisp
  - file:generix/apps/voyager/voyager-ui.lisp
  - file:generix/apps/voyager/generix-pkg-voyager.asd
  - file:generix/apps/voyager/c/voyager_wpe.h
  - file:generix/apps/voyager/c/main.c
  - file:generix/apps/voyager/c/ctrl_proto.c
  - file:generix/apps/voyager/c/engine_wpe.c
  - file:generix/apps/voyager/c/surface_wayland.c
  - file:generix/apps/voyager/c/surface_gxbr.c
  - file:generix/tests/test-voyager.lisp
  - file:generix/tests/test-voyager-conformance.lisp
requires: []
---

# Browse the web with Voyager

You want a fast, Lisp-programmable daily browser inside Generix that works on both Wayland and pure direct KMS (`--backend kms`) without pulling GTK or Wayland libraries into the compositor, while keeping RAM tight on constrained hardware such as a 4 GB ARM64 laptop. {app:voyager} pairs native Generix chrome (`generix.ui` + `:gpu-ui`) with an isolated out-of-process **WPE WebKit 2.54+** engine (`voyager-wpe`), leaving [[firefox]] available as the escape hatch for banking, DRM, or browser extensions.

## Open Voyager and organize persistent tab groups {#groups}

Open {key:open-meta-run} and run {cmd:open-voyager} (or {cmd:voyager-open-url} to jump directly to an address), or evaluate `(generix.voyager:voyager-open-window)` in the Listener.

Voyager renders its own Litho / Motif / Classic chrome around the live web viewport:

- **Collapsible vertical tab rail:** Click group headers to collapse or expand named tab groups, click `+` for a new tab, click `G` for a new group, or press `Ctrl+B` ({sym:web-toggle-rail}) to hide the rail when you need full width.
- **Close vs. delete tab groups:** Click `_` on a group header (or `Ctrl+Space g x`, {sym:voyager-close-group}) to **close** a group — hiding it from the active list and unloading all its live tabs to `:hibernated` (0 MB WebKit RAM) while preserving its URLs under a `CLOSED (N)` section in the rail so you can reopen it anytime (click to reopen, or `Ctrl+Space g u`, {sym:voyager-reopen-group}). Click `x` on a group header (or `Ctrl+Space g d`, {sym:voyager-delete-group}) to **delete** a group permanently, unloading its live tabs and removing its tab records from the session file.
- **Zero-RAM session persistence across reboots:** Named tab groups, tab URLs, titles, scroll positions, closed groups, and collapsed states persist as S-expressions under `~/.local/state/generix/voyager/session.sexp`. When Generix restarts, every restored tab comes back **`:hibernated`** (0 MB WebKit RAM) and wakes lazily when selected ({sym:web-wake-tab}).
- **Detach to BSP tiles:** Pop any tab out into its own tiled Generix window ({sym:web-detach-tab}) and merge it back into the main window when finished ({sym:web-absorb-window}).
- **Zen mode:** Toggle distraction-free full-viewport chrome ({sym:web-toggle-zen}) to reclaim vertical pixels on compact screens.
- **Zero idle engine footprint:** Closing the last Voyager window stops `voyager-wpe` cleanly ({sym:voyager-stop-engine}) so no background WebKit processes linger when you are not browsing.

## Navigate with modeless chords, Spacemacs leader, and `:gpu-ui` hints {#keys}

Voyager avoids modal input traps so bare keys pass directly to web applications (such as Gmail `j`/`k`/`c`/`e` or text inputs) whenever the web viewport has focus:

- **Contextual cheatsheet:** Press `Super+/` while Voyager is focused to view its modeless chords, Spacemacs leader groups, and tab-group actions in Generix's live keymap cheatsheet.
- **Modeless chords:** `Ctrl+L` focuses the omnibox, `Ctrl+T` / `Ctrl+W` open or close tabs, `Ctrl+Tab` / `Ctrl+Shift+Tab` cycle tabs, `Alt+Left` / `Alt+Right` step history, `Ctrl+R` reloads, `Ctrl+F` opens find-in-page (with live match count), `Ctrl+=` / `Ctrl+-` / `Ctrl+0` adjust zoom ({sym:web-set-zoom}), and `Ctrl+B` toggles the vertical tab rail and reflows the live viewport. Middle-click or `Ctrl+Click` on a link opens it in a background tab without stealing focus.
- **Two-way clipboard & inline dialogs:** `Ctrl+C` / `Ctrl+V` sync bidirectionally between webpages and Generix's compositor clipboard over direct `GXBR`. JavaScript `alert`/`confirm`/`prompt` dialogs ({sym:web-reply-script-dialog}), `<input type="file">` uploads ({sym:web-reply-file-chooser}), and inline group rename (`Ctrl+Space g r`) open a non-blocking prompt strip inside Voyager chrome.
- **Spacemacs-style leader key:** Press `Ctrl+Space` (configurable via `*voyager-leader-key*`, {sym:voyager-enter-leader}) to open the `:gpu-ui` Which-Key leader HUD directly over the live page:
  - `f` — **Follow link** ({sym:voyager-enter-hints}): scans visible interactive elements in an isolated `"voyager-chrome"` script world and composites prefix-free home-row badges (`A S D F G H J K L`) at 120 Hz via `:gpu-ui` without mutating page DOM. Works even when untrusted page JavaScript is disabled.
  - `t` — Tab actions (`n` new, `d` close, `p` detach to BSP tile, `a` absorb, `h` hibernate, `u` reopen closed, `c` trust pending TLS cert once, `C` trust & remember cert SHA-256 via {sym:web-allow-tls}).
  - `g` — Group actions (`n` new group, `r` rename inline, `c` collapse/expand, `x` close group keeping URLs, `u` reopen closed group, `d` permanently delete group).
  - `j` — Toggle JavaScript for the active host ({sym:web-toggle-js}).
  - `p` — Toggle Desktop / Reform policy profile.
  - `z` — Toggle Zen chrome.
  - `s` — Desktop integrations (`c` clip URL/selection to Object Shelf via {sym:web-clip-to-shelf}, `f` read in Folio via {sym:web-read-in-folio}, `p` explicit credential fill via {sym:web-fill-password}, `o` open current URL in Firefox escape hatch).
  - `r` — Reload active tab.
- **Meta-Run integration:** Type `v ` in {key:open-meta-run} to search live and hibernated Voyager tabs, bookmarks, and history across all persistent groups.

## Desktop vs. Reform (`--minimal`) resource policy {#policy}

Voyager chooses its default resource policy automatically from the session profile (or `*voyager-profile-mode*`):

- **Desktop profile:** JavaScript enabled by default, native compiled Safari JSON content-blocker (`WebKitUserContentFilterStore`) blocking ad/tracker domains, and up to `12` live tabs before LRU hibernation.
- **Reform (`--minimal` or ARM64/`etnaviv`) profile:** Untrusted page JavaScript disabled by default (`enable-javascript-markup=FALSE`) with an explicit allowlist for daily web apps (such as Gmail, Reddit, and GitHub), automatic `www.reddit.com` -> `old.reddit.com` rewrite, third-party webfonts blocked in the compiled filter, `WEBKIT_CACHE_MODEL_DOCUMENT_VIEWER`, tight `WebKitMemoryPressureSettings`, smooth scrolling, WebGL, and the back/forward page cache disabled, and a `2`-tab live WebProcess LRU budget ({sym:voyager-enforce-live-tab-budget}) that exempts keep-alive / pinned tabs. On ARM64 / `etnaviv` GPUs, {sym:voyager-prefer-shm-p} automatically selects `--shm` and launches `voyager-wpe` with `WEBKIT_DISABLE_DMABUF_RENDERER=1`, `WEBKIT_DISABLE_COMPOSITING_MODE=1`, `WEBKIT_USE_SINGLE_WEB_PROCESS=1`, and `G_SLICE=always-malloc` to bypass tiled DMA-BUF readback stalls and extra WebProcess forks; {file:generix/apps/voyager/c/surface_gxbr.c} also diffs SHM frames by row and skips identical commits to keep texture upload bandwidth low.

Non-ephemeral profiles persist cookies to SQLite (`cookies.sqlite`) and `localStorage` under `~/.local/state/generix/voyager/profiles/` across daemon restarts, while {sym:web-sync-scroll} captures vertical scroll offsets so hibernated tabs restore their reading position on wake. Per-site overrides save to `~/.local/state/generix/voyager/policy.sexp` and survive restarts.

## Handle self-signed and local-CA TLS certificates {#tls}

When a site presents an untrusted, expired, or hostname-mismatched TLS certificate, `voyager-wpe` intercepts `WebKitWebView::load-failed-with-tls-errors` instead of silently showing a blank viewport. Voyager detaches the embedded surface for that tab, records the host, URL, certificate error flags, and SHA-256 DER fingerprint (`web-tab-tls-error`), and draws a native warning card inside the viewport (network failures, WebProcess terminations, and `voyager-wpe` daemon crashes likewise transition affected tabs to a native `:crashed` recovery card with the exit signal and last error line, so pressing `Ctrl+R` or clicking **Reload Tab** cleanly respawns `voyager-wpe` and reloads the page). Daemon stderr and async-signal-safe crash backtraces are written to `~/.local/state/generix/voyager/voyager-wpe.log`.

- **Trust Once** (`Ctrl+Space t c` or `(generix.voyager:web-allow-tls)`): calls `webkit_network_session_allow_tls_certificate_for_host` for that exact certificate and hostname for the current `voyager-wpe` session only and reloads immediately.
- **Trust & Remember** (`Ctrl+Space t C` or `(generix.voyager:web-allow-tls tab t)`, backed by {sym:voyager-trust-tls-pin} / {sym:voyager-revoke-tls-pin}): persists `(host . sha256-fingerprint)` in `~/.local/state/generix/voyager/tls-pins.sexp` and syncs it to `voyager-wpe` on startup so trusted internal services load without prompting again across restarts while still rejecting any rotated or mismatched certificate on the same host.

## Under the hood

### Inspect policy resolution and hint labels offline {#inspect}

Open {key:open-listener} and check how Voyager resolves a URL under the Reform policy and generates prefix-free link-hint labels without starting `voyager-wpe`:

```lisp
(multiple-value-bind (pol rewritten)
    (generix.voyager:resolve-site-policy "https://www.reddit.com/r/lisp" :reform-p t)
  (list :js (generix.voyager:web-policy-js-p pol)
        :rewritten rewritten
        :hints (generix.voyager:voyager-generate-hint-labels 12)
        :self-check (generix.voyager:voyager-package-self-check)))
```

Predict before running: `www.reddit.com` rewrites to `old.reddit.com` with `:js T`, 12 labels contain no prefix collisions, and {sym:voyager-package-self-check} returns `(:OK T :APP :VOYAGER :VERSION "0.2.1")`.

To run both headless verification suites — the core suite ({file:generix/tests/test-voyager.lisp}) and the externally-grounded conformance suite ({file:generix/tests/test-voyager-conformance.lisp}, covering W3C UI Events input/scroll/clipboard/resize, the upstream `WebKitGLib` embedder contract + `badssl` TLS pin matrix, and Qutebrowser-style hibernation/Reform SHM flows) — run:

```sh
make -C ../generix test-voyager test-voyager-conformance
```

## System design

### Zero HAL entanglement and three-layer isolation {#architecture}

Voyager keeps `generix-desktop` and every display HAL (`c/hal.h`, `build/libhal_kms.so`, `build/libhal_wlroots.so`) 100% free of WebKit, GLib, GStreamer, and GTK linkage so the core compositor remains portable to minimal and future bare-metal kernels:

1. **Generic Tier 1 embedded foreign surface (`lisp/tier1.lisp`, `lisp/session-input.lisp`):** Native Lisp windows gain five unboxed embedded-surface slots attached via {sym:surface-entry-attach-foreign-surface} and claimed before BSP insertion via {sym:register-embedded-surface-claimer} using a random per-session nonce. During frame emission, `HAL_OP_FOREIGN_SURFACE` is emitted *between* native chrome and `%emit-window-gpu-quads`, allowing `:gpu-ui` link-hint badges and the leader HUD to composite cleanly over live web pixels. Closing or killing the foreign surface automatically detaches the slot ({sym:surface-entry-detach-foreign-surface}) without faulting Generix.
2. **Engine-agnostic control protocol (`VYGR` v1):** {file:generix/apps/voyager/protocol.lisp} spawns `voyager-wpe` (resolved from `<gen>/bin/voyager-wpe`, `<gen>/build/voyager-wpe`, `apps/voyager/c/voyager-wpe`, or `PATH`) and exchanges length-prefixed S-expressions over a private `AF_UNIX` stream socket. All chrome, policy, tab groups, history, and hints remain in Lisp.
3. **Out-of-process WPE WebKit daemon (`apps/voyager/c/`):** {file:generix/apps/voyager/c/engine_wpe.c} manages `WebKitWebContext`, `WebKitNetworkSession`, `WebKitUserContentFilterStore`, synchronous `create` (`related-view`) OAuth popups, and the isolated `"voyager-chrome"` script world (keeping `enable-javascript=TRUE` while toggling `enable-javascript-markup` so Voyager's own hint scanner and Folio extractor continue working on JS-blocked pages). Pixel presentation is pluggable: {file:generix/apps/voyager/c/surface_gxbr.c} speaks `GXBR` v2 directly into `libhal_kms.so` with zero Wayland sockets (zero-copy DMA-BUF or persistent `memfd` SHM fallback via `--shm` / `VOYAGER_GXBR_SHM=1`), while {file:generix/apps/voyager/c/surface_wayland.c} handles Wayland and headless modes.

## See also

[[firefox]] · [[nyxt]] · [[compositor]] · [[themes]]
