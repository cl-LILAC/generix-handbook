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
requires: []
---

# Browse the web with Voyager

You want a fast, Lisp-programmable daily browser inside Generix that works on both Wayland and pure direct KMS (`--backend kms`) without pulling GTK or Wayland libraries into the compositor, while keeping RAM tight on constrained hardware such as a 4 GB ARM64 laptop. {app:voyager} pairs native Generix chrome (`generix.ui` + `:gpu-ui`) with an isolated out-of-process **WPE WebKit 2.54+** engine (`voyager-wpe`), leaving [[firefox]] available as the escape hatch for banking, DRM, or browser extensions.

## Open Voyager and organize persistent tab groups {#groups}

Open {key:open-meta-run} and run {cmd:open-voyager} (or {cmd:voyager-open-url} to jump directly to an address), or evaluate `(generix.voyager:voyager-open-window)` in the Listener.

Voyager renders its own Litho / Motif / Classic chrome around the live web viewport:

- **Collapsible vertical tab rail:** Click group headers to collapse or expand named tab groups, click `+` for a new tab, click `G` for a new group, or press `Ctrl+B` ({sym:web-toggle-rail}) to hide the rail when you need full width.
- **Zero-RAM session persistence across reboots:** Named tab groups, tab URLs, titles, scroll positions, and collapsed states persist as S-expressions under `~/.local/state/generix/voyager/session.sexp`. When Generix restarts, every restored tab comes back **`:hibernated`** (0 MB WebKit RAM) and wakes lazily when selected ({sym:web-wake-tab}).
- **Detach to BSP tiles:** Pop any tab out into its own tiled Generix window ({sym:web-detach-tab}) and merge it back into the main window when finished ({sym:web-absorb-window}).
- **Zen mode:** Toggle distraction-free full-viewport chrome ({sym:web-toggle-zen}) to reclaim vertical pixels on compact screens.
- **Zero idle engine footprint:** Closing the last Voyager window stops `voyager-wpe` cleanly ({sym:voyager-stop-engine}) so no background WebKit processes linger when you are not browsing.

## Navigate with modeless chords, Spacemacs leader, and `:gpu-ui` hints {#keys}

Voyager avoids modal input traps so bare keys pass directly to web applications (such as Gmail `j`/`k`/`c`/`e` or text inputs) whenever the web viewport has focus:

- **Modeless chords:** `Ctrl+L` focuses the omnibox, `Ctrl+T` / `Ctrl+W` open or close tabs, `Ctrl+Tab` / `Ctrl+Shift+Tab` cycle tabs, `Alt+Left` / `Alt+Right` step history, `Ctrl+R` reloads, `Ctrl+F` opens find-in-page, and `Ctrl+B` toggles the vertical tab rail.
- **Spacemacs-style leader key:** Press `Ctrl+Space` (configurable via `*voyager-leader-key*`, {sym:voyager-enter-leader}) to open the `:gpu-ui` Which-Key leader HUD directly over the live page:
  - `f` — **Follow link** ({sym:voyager-enter-hints}): scans visible interactive elements in an isolated `"voyager-chrome"` script world and composites prefix-free home-row badges (`A S D F G H J K L`) at 120 Hz via `:gpu-ui` without mutating page DOM. Works even when untrusted page JavaScript is disabled.
  - `t` — Tab actions (`n` new, `w` close, `d` detach to BSP tile, `a` absorb, `h` hibernate inactive, `u` reopen closed).
  - `g` — Group actions (`n` new group, `r` rename, `c` collapse/expand).
  - `j` — Toggle JavaScript for the active host ({sym:web-toggle-js}).
  - `p` — Toggle Desktop / Reform policy profile.
  - `z` — Toggle Zen chrome.
  - `s` — Desktop integrations (`c` clip URL/selection to Object Shelf via {sym:web-clip-to-shelf}, `f` read in Folio via {sym:web-read-in-folio}, `p` explicit credential fill via {sym:web-fill-password}, `o` open current URL in Firefox escape hatch).
  - `r` — Reload active tab.
- **Meta-Run integration:** Type `v ` in {key:open-meta-run} to search live and hibernated Voyager tabs, bookmarks, and history across all persistent groups.

## Desktop vs. Reform (`--minimal`) resource policy {#policy}

Voyager chooses its default resource policy automatically from the session profile (or `*voyager-profile-mode*`):

- **Desktop profile:** JavaScript enabled by default, native compiled Safari JSON content-blocker (`WebKitUserContentFilterStore`) blocking ad/tracker domains, and up to `12` live tabs before LRU hibernation.
- **Reform (`--minimal`) profile:** Untrusted page JavaScript disabled by default (`enable-javascript-markup=FALSE`) with an explicit allowlist for daily web apps (such as Gmail, Reddit, and GitHub), automatic `www.reddit.com` -> `old.reddit.com` rewrite, third-party webfonts blocked in the compiled filter, `WEBKIT_CACHE_MODEL_DOCUMENT_VIEWER`, tight `WebKitMemoryPressureSettings`, and a `2`-tab live WebProcess LRU budget ({sym:voyager-enforce-live-tab-budget}) that exempts keep-alive / pinned tabs.

Per-site overrides save to `~/.local/state/generix/voyager/policy.sexp` and survive restarts.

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

Predict before running: `www.reddit.com` rewrites to `old.reddit.com` with `:js T`, 12 labels contain no prefix collisions, and {sym:voyager-package-self-check} returns `(:OK T :APP :VOYAGER :VERSION "0.1.0")`.

To run the full headless verification suite — including live `voyager-wpe` over direct zero-Wayland `GXBR`, pixel parity, page-JS blocking with `"voyager-chrome"` link discovery, OAuth `window.open()` child tabs, `0 B` idle allocation across 4,096 steps, and `SIGKILL` fault isolation — run:

```sh
make -C ../generix test-voyager
```

## System design

### Zero HAL entanglement and three-layer isolation {#architecture}

Voyager keeps `generix-desktop` and every display HAL (`c/hal.h`, `build/libhal_kms.so`, `build/libhal_wlroots.so`) 100% free of WebKit, GLib, GStreamer, and GTK linkage so the core compositor remains portable to minimal and future bare-metal kernels:

1. **Generic Tier 1 embedded foreign surface (`lisp/tier1.lisp`, `lisp/session-input.lisp`):** Native Lisp windows gain five unboxed embedded-surface slots attached via {sym:surface-entry-attach-foreign-surface} and claimed before BSP insertion via {sym:register-embedded-surface-claimer} using a random per-session nonce. During frame emission, `HAL_OP_FOREIGN_SURFACE` is emitted *between* native chrome and `%emit-window-gpu-quads`, allowing `:gpu-ui` link-hint badges and the leader HUD to composite cleanly over live web pixels. Closing or killing the foreign surface automatically detaches the slot ({sym:surface-entry-detach-foreign-surface}) without faulting Generix.
2. **Engine-agnostic control protocol (`VYGR` v1):** {file:generix/apps/voyager/protocol.lisp} spawns `voyager-wpe` (resolved from `<gen>/bin/voyager-wpe`, `<gen>/build/voyager-wpe`, `apps/voyager/c/voyager-wpe`, or `PATH`) and exchanges length-prefixed S-expressions over a private `AF_UNIX` stream socket. All chrome, policy, tab groups, history, and hints remain in Lisp.
3. **Out-of-process WPE WebKit daemon (`apps/voyager/c/`):** {file:generix/apps/voyager/c/engine_wpe.c} manages `WebKitWebContext`, `WebKitNetworkSession`, `WebKitUserContentFilterStore`, synchronous `create` (`related-view`) OAuth popups, and the isolated `"voyager-chrome"` script world (keeping `enable-javascript=TRUE` while toggling `enable-javascript-markup` so Voyager's own hint scanner and Folio extractor continue working on JS-blocked pages). Pixel presentation is pluggable: {file:generix/apps/voyager/c/surface_gxbr.c} speaks `GXBR` v2 directly into `libhal_kms.so` with zero Wayland sockets (zero-copy DMA-BUF or persistent `memfd` SHM fallback via `--shm` / `VOYAGER_GXBR_SHM=1`), while {file:generix/apps/voyager/c/surface_wayland.c} handles Wayland and headless modes.

## See also

[[firefox]] · [[nyxt]] · [[compositor]] · [[themes]]
