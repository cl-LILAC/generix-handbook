---
id: code-insight
title: "Explore repository architecture and live image state"
label: "Code Insight"
precis: "Map ~/Repos to symbols with 2D Blueprints, 4 Lenses, live SBCL, and SIDE2 agy."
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
  - sym:build-insight-workspace
  - sym:register-insight-provider
  - sym:annotate-graph-from-live-sbcl
  - sym:register-summarizer-target
  - sym:summarize-module
  - sym:summarize-target
  - sym:context-agent-action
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
verified: "2026-12-24 generix@fec7d55"
---

# Explore repository architecture and live image state

When autonomous agents or rapid refactors touch dozens of files across repositories, flat file trees make it hard to see where structural weight, coupling cycles, and recent change blast radii are concentrated. {app:code-insight} runs both inside Super-Workbench as {mode:insight} and as a detachable standalone window, presenting one view-agnostic architectural graph through a calm 2D Architectural Blueprint with four-level continuous semantic zoom, a three-column Focus view, and a filterable Ledger.

## Navigate continuously from `~/Repos` down to top-level symbols {#open}

- Inside Super-Workbench, press `Ctrl+Alt+I` or run {cmd:open-workbench-insight} to open {mode:insight} on the left mode rail. Click **DETACH** in the header (or call {sym:open-code-insight}) to open the same interactive widget in its own window.
- Code Insight opens in a **calm full-width Blueprint** with **0 dependency arcs** drawn on launch. Scroll the mouse wheel (anchored around the cursor), press `+`/`-`, or click **~/Repos** / **Fit** (`F`) to move continuously across four semantic zoom levels:
  1. **Workspace (`~/Repos`)** — Zooming out past `62%` (or clicking **~/Repos**) reveals discovered local repositories as proportional blueprint cards (language, tracked file count, 7-day commits, active branch). Double-click or zoom in over any repository card to enter it.
  2. **Subsystem Cards** — Default repository overview showing clean 2D subsystem blueprint cards with role/lens stripes, proportional LOC bars, 1-line deterministic summaries, and top-3 file chips.
  3. **File Tiles** — Zooming past `132%` (or double-clicking a subsystem) turns subsystem cards into titled rooms containing proportional nested file tiles labeled with churn, cycle, monolith, or live-drift callouts.
  4. **File Symbols** — Keep zooming past `225%` (or double-click a file tile) to unfold inline docstrings and clickable top-level definitions (`DEFUN`, `DEFMETHOD`, `DEFCLASS`, `DEFSTRUCT`, `COMMAND`) directly inside the blueprint; clicking a symbol row jumps straight to that file and line in Workbench Editor.
- Click **2.5D: ON** (and **Rot 90** / `R`) to project the active lens and dependency traces onto an optional 2.5D isometric elevation view, or switch between **Map**, **Focus** (`Tab`), and **Ledger** in the top bar.

## Switch Question Lenses and inspect dependencies {#lenses-and-inspector}

- Choose one of **4 Question Lenses** in the top bar; the contextual sub-bar and color-swatched visual key update automatically to match only the active question:
  1. **1 Structure** — Architectural layers (`Core`, `App`, `Studio`, `C11 HAL`, `Tests`), test-suite toggle, optional background subsystem flow, and repository/source pickers.
  2. **2 Changed** — Recent git activity and blast radius (`Last 7d`, `Last 5 Commits`, `Last 12 Commits`, or `Pick Commit`) with untouched subsystems and files dimmed.
  3. **3 Health** — Coupling and drift callouts (`All Issues`, `Monoliths`, `Cycles`, `Leaks`, `Undoc`) highlighting mutual dependency cycles, layering warnings, and oversized modules.
  4. **4 Live** — Live SBCL image introspection (`All Loaded` vs. `Drift Only`), distinguishing loaded modules, Tier-2 packages, disk-only files, and modules whose on-disk write date moved ahead of the compiled image.
- **Slide-In Narrative Inspector:** Clicking any repository, subsystem, or file slides open the right Narrative Inspector (press `Esc` or click **Close (Esc)** to return to full width with 0 arcs). The inspector leads with a 1–2 sentence plain-English takeaway before raw metrics, provides independent **`< Callers (N)`** (cyan) and **`Deps (M) >`** (amber) trace toggles (capped cleanly to prevent hairballs; red dashed lines mark cycles or boundary leaks), and lists clickable child modules or top-level forms.

## Pluggable providers and context-aware SIDE2 actions {#providers-and-summarize}

- **Data providers:** Switch **Source** between **Local Git** (scans local repositories under `~/Repos` plus {setting:code-insight-repo-paths} with git history, ASDF/package/import dependency parsing, and live SBCL introspection) and **Code Search** (queries a remote code-search REST gateway configured via {setting:code-insight-code-search-url} or `CODE_SEARCH_URL`).
- **Context-aware SIDE2 `agy` actions:** The inspector's primary action adapts to the active lens ({sym:context-agent-action}): **Explain in agy (SIDE2)** under Structure/Live, **Review Blast Radius in agy** under Changed, and **Plan Refactor in agy** under Health. Clicking it formats a deterministic S-expression IR packet ({sym:format-insight-ir-packet}) and dispatches it via {sym:summarize-target} / {sym:summarize-module} to the target configured by {setting:code-insight-summarizer-target}.
  - By default (`:side2-agy`), Code Insight opens a fresh `side2d` `agy` tab primed with the deterministic IR packet.
  - Cycle **Target** to launch other `side2d` harnesses (`:side2-claude`, `:side2-codex`, `:side2-nanocoder`), run cached headless CLI summaries (`:cli-agy`, `:cli-claude`, `:cli-codex`), or synthesize an offline `:deterministic` IR summary.

## Under the hood (Lisp hacker) {#under-the-hood}

All views project one normalized `insight-graph` (and optional `insight-workspace`) in {file:generix/apps/code-insight/ir.lisp}:

- Call {sym:build-insight-graph} with `:provider :local-git` or `:provider :code-search`, or {sym:build-insight-workspace} for the `~/Repos` constellation, from the REPL to inspect raw subsystems, modules, edges, and cycle/boundary metrics.
- Register new repository backends with {sym:register-insight-provider} or new summarization backends with {sym:register-summarizer-target}.
- {sym:annotate-graph-from-live-sbcl} in {file:generix/apps/code-insight/providers.lisp} inspects loaded packages and `sb-introspect` definition-source timestamps directly in the live SBCL image, marking stale definitions as `:redefined`.
- {file:generix/apps/code-insight/canvas-widget.lisp} renders the 2D Blueprint, `~/Repos` workspace, and optional 2.5D Elevation onto an offscreen BGRA cache canvas and blits it via `canvas-blit-bgra-canvas`, keeping steady-state idle frames and session polls at 0 bytes allocated.
- Check Tier 2 hot-load readiness via {sym:code-insight-package-version} and {sym:code-insight-package-self-check}.

## System design {#system-design}

Code Insight separates **truth extraction**, **view projection**, and **agent synthesis** across explicit seams:

- **Truth IR (`ir.lisp`, `providers.lisp`):** Deterministic static analysis (local git + pure-CL Lisp/ASDF/C/Python scanning, or remote `code-search` REST queries) merges with optional live SBCL introspection into one view-agnostic graph. Neither the 2D Blueprint, optional 2.5D projection, nor any LLM output can alter the underlying dependency edges.
- **Dual-hosted UI (`canvas-widget.lisp`, `workbench-mode.lisp`):** One `ui-code-insight-view` widget mounts lazily inside Super-Workbench `:insight` mode (`code-insight-host`) and inside standalone `code-insight-app` windows, collapsing its split Narrative Inspector drawer when nothing is selected.
- **Two-way MCP loop (`workbench-mode.lisp`):** Registers `wb_insight_status`, `wb_insight_focus`, and `wb_insight_packet` on Super-Workbench's MCP server so external agents can query the exact IR packet or spotlight a multi-file change blast radius directly on the Blueprint.
