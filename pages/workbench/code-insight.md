---
id: code-insight
title: "Explore repository architecture and live image state"
label: "Code Insight"
precis: "Map subsystems, coupling, churn, live SBCL state, and agent summaries in Workbench."
type: concept
reader: both
status: draft
part: workbench
order: 54
aliases:
  - code-insight
  - ui-code-insight-view
covers:
  - mode:insight
  - app:code-insight
  - cmd:open-workbench-insight
  - setting:code-insight-code-search-url
  - setting:code-insight-summarizer-target
  - setting:code-insight-repo-paths
  - sym:build-insight-graph
  - sym:register-insight-provider
  - sym:annotate-graph-from-live-sbcl
  - sym:register-summarizer-target
  - sym:summarize-module
  - sym:format-insight-ir-packet
  - sym:open-code-insight
  - sym:code-insight-package-version
  - sym:code-insight-package-self-check
  - file:generix/apps/code-insight/package.lisp
  - file:generix/apps/code-insight/ir.lisp
  - file:generix/apps/code-insight/providers.lisp
  - file:generix/apps/code-insight/summarizer.lisp
  - file:generix/apps/code-insight/canvas-widget.lisp
  - file:generix/apps/code-insight/workbench-mode.lisp
verified: "2026-12-24 generix@837a7b4"
---

# Explore repository architecture and live image state

When autonomous agents or rapid refactors touch dozens of files across repositories, flat file trees make it hard to see where structural weight, coupling cycles, and recent change blast radii are concentrated. {app:code-insight} runs both inside Super-Workbench as {mode:insight} and as a detachable standalone window, presenting one view-agnostic architectural graph through three synchronized views.

## Open Code Insight and switch lenses {#open}

- Inside Super-Workbench, press `Ctrl+Alt+I` or run {cmd:open-workbench-insight} to open {mode:insight} on the left mode rail. Click **DETACH** in the header (or call {sym:open-code-insight}) to open the same interactive widget in its own window.
- Switch between three views with the top segmented control or keyboard:
  1. **Map** — Deterministic isometric architecture map built from a squarified treemap of subsystems and modules. Drag to pan, scroll to zoom, press `R` to rotate 90 degrees, `F` to fit the full map, click a module to inspect it and light only its incoming (cyan), outgoing (amber), and cycle/warning (red dashed) edges, or double-click / press `Tab` to enter Focus View.
  2. **Focus** — Pure engineering three-column neighborhood (`Upstream` ← `Top-Level Forms` → `Downstream`). Click any neighbor to recenter, or click a parsed top-level form (or press `Enter` on the Map) to jump straight to that file and line in Workbench Editor.
  3. **Ledger** — Filterable table of modules (`All`, `Hot Churn`, `Live Drift`, `Cycles/Warns`, `Large (>1.5k)`). Clicking any row focuses and centers that module on the Map.
- Flip data overlays without moving a single module on screen: **Layers**, **Git Churn** (7-day activity), **Live Image** (SBCL loaded vs. disk-only vs. live-vs-disk drift), **Coupling & Drift** (fan-in/fan-out hubs, mutual cycles, and layering warnings), and **Docs & Handbook**.
- Use **Diff Slice** (`Full Repo`, `Last 5 Commits`, `Last 12 Commits`) to dim untouched modules and isolate recent change blast radii, and toggle **Tests** or **Flow** (inter-subsystem dependency arcs) as needed.

## Pluggable providers and Agent Summarize {#providers-and-summarize}

- **Data providers:** Switch **Source** between **Local Git** (scans any local repository path on disk with git history, ASDF/package/import dependency parsing, and live SBCL introspection) and **Code Search** (queries a remote code-search REST gateway configured via {setting:code-insight-code-search-url} or `CODE_SEARCH_URL`). Add extra local repositories via {setting:code-insight-repo-paths}.
- **Agent Summarize:** The Module Inspector always shows deterministic intent first (leading file docstrings, live SBCL package details, Handbook topic, and recent git commits). Clicking **Summarize** formats a bounded deterministic S-expression IR packet ({sym:format-insight-ir-packet}) and dispatches it to the selected target configured by {setting:code-insight-summarizer-target}.
  - By default (`:side2-agy`), Code Insight opens a fresh `side2d` `agy` session primed with the module's IR packet so you can explore interactively without letting an agent guess structure.
  - Cycle **Target** to launch other `side2d` harnesses (`:side2-claude`, `:side2-codex`, `:side2-nanocoder`), run cached headless CLI summaries (`:cli-agy`, `:cli-claude`, `:cli-codex`), or synthesize an offline `:deterministic` IR summary. Cached summaries track the module's commit SHA and badge themselves `FRESH` or `STALE` as commits advance.

## Under the hood (Lisp hacker) {#under-the-hood}

All views project a single normalized `insight-graph` in {file:generix/apps/code-insight/ir.lisp}:

- Call {sym:build-insight-graph} with `:provider :local-git` or `:provider :code-search` from the REPL to inspect the raw graph, subsystems, modules, edges, and cycle/boundary metrics.
- Register new repository backends with {sym:register-insight-provider} or new summarization backends with {sym:register-summarizer-target}.
- {sym:annotate-graph-from-live-sbcl} in {file:generix/apps/code-insight/providers.lisp} inspects loaded packages and `sb-introspect` definition-source timestamps directly in the live SBCL image, marking modules whose on-disk write date has moved ahead of the compiled image as `:redefined`.
- {file:generix/apps/code-insight/canvas-widget.lisp} renders the isometric map onto an offscreen BGRA cache canvas and blits it via `canvas-blit-bgra-canvas`, keeping steady-state idle frames and polls at 0 bytes allocated.
- Check Tier 2 hot-load readiness via {sym:code-insight-package-version} and {sym:code-insight-package-self-check}.

## System design {#system-design}

Code Insight separates **truth extraction**, **view projection**, and **agent synthesis** across explicit seams:

- **Truth IR (`ir.lisp`, `providers.lisp`):** Deterministic static analysis (local git + pure-CL Lisp/ASDF/C/Python scanning, or remote `code-search` REST queries) merges with optional live SBCL introspection into one view-agnostic graph. Neither the isometric layout nor any LLM output can alter the underlying dependency edges.
- **Dual-hosted UI (`canvas-widget.lisp`, `workbench-mode.lisp`):** One `ui-code-insight-view` widget mounts lazily inside Super-Workbench `:insight` mode (`code-insight-host`) and inside standalone `code-insight-app` windows.
- **Two-way MCP loop (`workbench-mode.lisp`):** Registers `wb_insight_status`, `wb_insight_focus`, and `wb_insight_packet` on Super-Workbench's MCP server so external agents can query the exact IR packet or spotlight a multi-file change blast radius directly on the user's Architecture Map.
