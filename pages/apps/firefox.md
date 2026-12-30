---
id: firefox
title: "Keep Firefox tabs visible in a Vim modeline"
label: "Firefox Modeline"
precis: "Run Firefox with a 20px Vim-modeline tab strip, Meta-Run omnibox, and zero-eval bridge."
type: task
reader: both
status: draft
part: apps
order: 72
covers:
  - app:firefox-bridge
  - cmd:open-firefox-bridge
  - cmd:firefox-cycle-tab-bar-mode
  - cmd:firefox-focus-tab
  - cmd:firefox-focus-tab-index
  - cmd:firefox-close-tab
  - cmd:firefox-detach-tab
  - cmd:firefox-open-url
  - cmd:firefox-sync-theme
  - setting:firefox-tab-bar-mode
  - setting:default-browser
  - presentation:firefox-resource
  - presentation:firefox-tab
  - presentation:firefox-bookmark
  - presentation:firefox-history-entry
  - sym:firefox-modeline-sync
  - sym:firefox-modeline-render
  - sym:firefox-tab-bar-mode
  - sym:firefox-ytm-like-state
  - sym:firefox-ytm-toggle-like
  - sym:default-browser-preference
  - sym:resolve-browser-command
  - sym:browser-command-argv
  - sym:register-foreign-strip-provider
  - sym:surface-entry-extra-bottom-inset
  - file:generix/apps/firefox-bridge/firefox-bridge.lisp
  - file:generix/apps/firefox-bridge/firefox-modeline.lisp
  - file:generix/apps/firefox-bridge/host/generix-firefox-host.py
requires: []
---

# Keep Firefox tabs visible in a Vim modeline

You hid Firefox's horizontal tab strip with `userChrome.css` to reclaim vertical space, and now you cannot tell which tabs are open, playing audio, muted, pinned, or loading without opening Meta-Run first. Generix attaches a single-line compositor tab strip flush to the bottom of every Firefox window so tabs stay legible without duplicating browser chrome.

## Switch and configure the tab modeline {#modeline}

Install the zero-eval native messaging bridge and minimal single-bar stylesheet once from the Generix checkout:

```sh
apps/firefox-bridge/install.sh --userchrome
```

Load the extension from `apps/firefox-bridge/extension/manifest.json` (temporarily via `about:debugging`, or permanently after signing with `--sign`). Restart Firefox so `userChrome.css` hides `#TabsToolbar` while the native host pushes live tab snapshots to Generix.

By default, {setting:firefox-tab-bar-mode} is `:modeline` (20 px tall at the bottom of each Firefox window). You can switch modes live without restarting Firefox:

1. From inside Firefox, press `SPC b t` (or click **Cycle Tab Modeline** in the bridge popup) to cycle `:modeline` (20 px) -> `:full` (26 px with wider titles and a `MOD` button) -> `:hidden` (0 px).
2. From Generix, run {cmd:firefox-cycle-tab-bar-mode} in {key:open-meta-run}, click **Tab Bar:** inside {app:firefox-bridge} ({cmd:open-firefox-bridge}), or change {setting:firefox-tab-bar-mode} in Settings Studio.
3. Prefer Firefox's own `#TabsToolbar` styled as a 20 px modeline instead of the compositor strip? Set {setting:firefox-tab-bar-mode} to `:hidden` and run `apps/firefox-bridge/install.sh --userchrome --modeline-tabs`.

Each tab segment shows its 1-based number (`1:`, `2:`, ...), title, and vector status cues for pinned, audible, muted, and loading tabs. Use `g1` through `g9` inside Firefox (or {cmd:firefox-focus-tab-index}) to jump directly to a numbered tab, `J`/`K` to step tabs, or the mouse directly on the strip:

- **Left-click a tab:** runs {cmd:firefox-focus-tab} for that {presentation:firefox-tab}.
- **Shift+Left-click a tab** (or left-click the pop-out window icon next to `+` when the window has two or more tabs): runs {cmd:firefox-detach-tab} to split that tab out into a new browser window. You can also split the active tab from the Generix Bridge popup (**Split Tab -> New Window**, extension `v1.4.0`), `SPC b w`, `Alt+Shift+D`, or **Split Window** in {app:firefox-bridge}.
- **Middle-click a tab** (or left-click `x` on the active tab): runs {cmd:firefox-close-tab}.
- **Right-click a tab:** toggles pin; Super with the right mouse button inspects the live {presentation:firefox-tab} object in Object Inspector.
- **Scroll wheel** over the strip: steps previous or next tab.
- **Left-click `FF n/N` or `+`:** opens Meta-Run in `%` Web mode for tab switching or opening a new tab.

When Firefox enters fullscreen (such as video playback), the compositor drops the bottom inset to zero and hides the strip automatically until fullscreen ends.

## Default browser for desktop links {#default-browser}

Generix uses Firefox by default when opening links from SIDE2 terminals and transcripts, Switchyard artifacts, Hacker News, and Akiba, controlled by {setting:default-browser} (stock value `"firefox"`):

- When {setting:default-browser} (or `$BROWSER`) prefers Firefox and the Firefox bridge is connected, HTTP(S) links open in a new tab of the running Firefox window via {cmd:firefox-open-url}.
- When the bridge is offline—or when opening a local `file://` HTML page—Generix resolves the browser executable via {sym:resolve-browser-command} and {sym:browser-command-argv} (`$BROWSER`, then {setting:default-browser}, then `firefox` -> `xdg-open` -> `gio open` -> `nyxt`) and launches it with Generix's Wayland environment. Desktop apps and terminals launched by Generix also receive `BROWSER` from the resolved default when unset.
- To inspect what command Generix will run without launching anything, evaluate `(generix.protocol:browser-command-argv "https://example.org/")` or `(generix.protocol:default-browser-preference)` in {key:open-listener}.

## Under the hood

### Check strip height and steady-state sync {#inspect}

Open {key:open-listener} and check the live tab-bar mode, pixel height, and cached tabs without touching Firefox sockets:

```lisp
(list (generix.firefox-bridge:firefox-tab-bar-mode)
      (generix.firefox-bridge:firefox-modeline-height)
      (length (generix.firefox-bridge:firefox-tabs)))
```

{sym:firefox-modeline-sync} runs during workspace sync via {sym:register-foreign-strip-provider}. When no snapshot, focus, window size, setting, theme generation, or hover box changed, it returns `NIL` with zero heap allocation. Each Firefox window matches its own `windowId` against the surface title so two side-by-side Firefox windows each render only their own tabs.

To test the renderer offline across themes without a browser process, inspect {file:generix/apps/firefox-bridge/firefox-modeline.lisp} (`firefox-modeline-render`) and `tests/test-firefox-bridge.lisp`.

## System design

### Why the compositor owns the modeline {#ownership}

A WebExtension content script cannot inject UI onto privileged pages (`about:config`, `about:addons`, or extension stores) and risks covering fixed-bottom page toolbars. Putting the strip in Generix's compositor solves both:

- {sym:surface-entry-extra-bottom-inset} in `lisp/tier1.lisp` reduces the height sent to Firefox in Wayland `configure` events (for both client-side and server-side decorated Firefox windows), so web content is never overlapped.
- The strip uploads as a per-surface `:firefox-modeline` GPU sub-quad positioned flush inside the active theme's frame border (`2 px` under Chroma Lithograph, `5 px` under Motif, `0 px` on CSD windows). Because `wlr_scene_node_at` hits the compositor quad rather than Firefox's Wayland surface, clicks and scroll events on the modeline never leak into the web page.
- All data crossing from Firefox (`extension/background.js` -> {file:generix/apps/firefox-bridge/host/generix-firefox-host.py} -> {file:generix/apps/firefox-bridge/firefox-bridge.lisp}) is validated as pure data with `*read-eval*` disabled; neither side evaluates arbitrary Lisp or JavaScript from the peer. Starting with extension `v1.3.0`, two bounded pure-data helpers ({sym:firefox-ytm-like-state} and {sym:firefox-ytm-toggle-like}) let [[lispamp]] query and toggle the Like button on an open `music.youtube.com` tab without exposing arbitrary script execution.

## See also

[[nyxt]] · [[themes]] · [[settings]]
