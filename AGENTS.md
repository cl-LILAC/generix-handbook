# Agent Instructions (`cl-LILAC/generix-handbook`)

This repository is the canonical source for the **Generix Handbook** — seven volumes covering Generix, Workbench, Applications, Sessions, LILAC OS, Building Generix, and CHROMA Studio, bundled offline into Generix desktops and published as HTML/Markdown/EPUB.

## Rules for Agents

1. **Work in a dedicated git worktree** on a feature branch; never edit directly on `main`.
2. **Edit sources under `pages/`, never generated outputs in `examples/`** (use `make preview` / `make edition` to regenerate reading copies, `handbook.json`, `REFERENCE.md`, EPUB, and `evidence.sexp`).
3. **Follow `CONTRIBUTING.md`:**
   - Organize chapters across the three depths (**User** task + undo, **Under the hood** Lisp hacker prediction/experiment, **System design** cross-boundary ownership).
   - Use typed refs (`{cmd:...}`, `{key:...}`, `{setting:...}`, `{sym:...}`), keep `covers` accurate, refresh `command-lines.sexp` (`make refresh-commands`) on CLI dispatch changes, and record bugs/open questions in `INVESTIGATIONS.md`.
   - When features, apps, commands, or host tools are removed in upstream repos, remove or rewrite obsolete chapters/sections and delete dead `covers` and broken `[[...]]` links.
   - **Never advance a chapter's `verified` commit line** without actually running the relevant verification checks against that revision.
   - **Human promotion of drafts:** do not silently promote draft chapters to stable without review.
4. **Public repository hygiene:** never include private LAN hostnames, internal fleet infrastructure, personal device names, or sensitive screenshots.
5. **Verification before merge:**
   - Run `make test lint`, `make check`, and the affected volume/integration checks (`make desktop-test`, `make system-test`, `make integration`, `make preview`).
   - For full edition updates: `make verify-roots`, `make check integration`, `make edition`, `make verify-published`, `git diff --check`.
   - When staging into Generix for a desktop release: `make -C ../generix stage-handbook HANDBOOK_DIR="$PWD" && make check-staged`.
