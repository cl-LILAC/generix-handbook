---
id: akiba
title: "Browse Amazon Japan in English with USD totals"
label: "Akiba"
precis: "Search Amazon Japan via Canopy, translate listings locally, and build Japan Rabbit orders."
type: task
reader: both
status: draft
part: apps
order: 70
covers:
  - app:akiba
  - cmd:open-akiba
  - cmd:toggle-akiba
  - mcp:akiba_search
  - mcp:akiba_product
  - mcp:akiba_watchlist
  - mcp:akiba_basket
  - sym:akiba-package-self-check
  - sym:japan-rabbit-estimate
  - file:generix/apps/akiba/protocol.lisp
  - file:generix/apps/akiba/backends.lisp
  - file:generix/apps/akiba/state.lisp
  - file:generix/apps/akiba/akiba.lisp
requires: []
---

# Browse Amazon Japan in English with USD totals

Run {cmd:open-akiba} (or toggle with {cmd:toggle-akiba}) to launch {app:akiba}, a native Generix Master-Detail browser for Amazon Japan (`amazon.co.jp`) with English query expansion, live mid-market JPY-to-USD conversion, inline image gallery with Vision OCR, and a multi-item Japan Rabbit basket estimator.

Place your Canopy REST API key in `~/.config/generix/canopy-api-key` (`chmod 600`), or set `AKIBA_CANOPY_API_KEY` in the session environment. Akiba never prints or stores API keys inside its caches.

## Search, inspect, and cache credits {#browse}

1. Press `/` to focus the search input, type an English or Japanese query, and press **Enter** (or click **Search**).
2. Akiba expands English terms into Japanese search queries using a local glossary and an OpenAI-compatible chat endpoint (`*akiba-avalon-url*`), then queries Canopy (`domain=JP`). Click any of the **JP** variant chips or condition modifiers (**Box+Manual**, **Used**, **Tested**, **Junk**) to refine without re-typing.
3. Move through results with `j`/`k`. Product details are **not** prefetched while arrowing; press **Enter** on a row to lazily load full highlights, technical specifications, and gallery images (1 Canopy credit, cached on disk for 7 days).
4. Press `r` to bypass the local cache (24 hours for searches, 7 days for products). The bottom readout strip tracks your monthly Canopy call counter and whether the last response came from `CACHE` or `LIVE`.
5. Press `[` / `]` to step through product images and `v` to run Vision OCR on Japanese infographic specs.
6. Press `c` to copy the clean `https://www.amazon.co.jp/dp/<ASIN>` URL or `o` to open it in your browser. **Hide Ads** filters out `sponsored: true` placements by default.

If the configured local LLM endpoint is unreachable, Akiba degrades gracefully: it applies its built-in hobby/retro glossary for the search query and renders raw Japanese titles with live USD prices immediately. Press `t` later to retry translation.

## Watchlist and Japan Rabbit Basket {#basket}

Use the top segmented bar (or keys `1`, `2`, `3`) to switch between **Browse**, **Watchlist**, and **Basket**:

- Press `w` to bookmark the selected item into your local Watchlist (recording passive JPY/USD price snapshots on every visit) and use **Save Current Search** to keep bilingual query presets.
- Press `b` to add or remove items in the **Japan Rabbit Basket**. Switching to **Basket** displays the sliding-tier progress bar (9.9% under $80 down to 2.4% at $336+, $5 minimum, $1 per item, 3.6% processing, plus editable shipping and duty estimates), shows estimated bundle savings versus ordering items individually, and lets you **Batch-Copy DP URLs** or press `J` to open Japan Rabbit.

## Under the hood

### Run the offline package self-check {#fixture}

Akiba separates transport behind the `akiba-backend` CLOS protocol, with a deterministic `mock-akiba-backend` for zero-network verification. Evaluate the Tier 2 self-check in a Listener:

```lisp
(generix.akiba:akiba-package-self-check)
```

The plist returns `:ok t` after exercising mock search, 24h/7d cache hits, lazy product loading, {sym:japan-rabbit-estimate}, Watchlist/Basket mutators, and headless UI construction.

### Check MCP tool registration {#mcp}

When Super-Workbench is loaded, Akiba registers four MCP tools. {mcp:akiba_search} and {mcp:akiba_product} use the same cache as the desktop window. A cache miss can spend a Canopy credit. For a local check, pass the `list` action to {mcp:akiba_watchlist} or {mcp:akiba_basket} and compare the ASINs with the corresponding tab. The `add` and `remove` actions change that stored list.

## System design

### Process boundaries and allocation budget {#architecture}

- **Network and LLM isolation:** {file:generix/apps/akiba/backends.lisp} runs HTTPS/HTTP requests via bounded `curl` argument vectors (`generix.async:run-bounded-command`, zero shell interpolation) on worker threads and posts completed replies through a lock-free channel drained by `poll-akiba`.
- **Persistence:** {file:generix/apps/akiba/state.lisp} writes `cache.sexp` and `library.sexp` atomically under `$XDG_STATE_HOME/generix/akiba/` and reads them with `*read-eval*` bound to `nil`.
- **Rendering and idle cost:** {file:generix/apps/akiba/akiba.lisp} switches Browse, Watchlist, and Basket through `ui-deck` and pre-formats readout strings on state updates so steady-state idle frames allocate 0 B.

## See also

[[llm-studio]] · [[hacker-news]]
