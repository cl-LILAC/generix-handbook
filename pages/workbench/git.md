---
id: git
title: "Inspect a repository without losing your branch"
label: "Git Workbench"
precis: "Follow the active checkout, pin a repository or browse disk, and stage hunks safely."
type: concept
reader: both
status: draft
part: workbench
order: 52
aliases:
  - git-workbench
  - ui-git-workbench
covers:
  - mode:git
  - app:git-workbench
  - cmd:open-workbench-git
  - cmd:open-git-workbench-cmd
  - key:open-git-workbench-cmd
  - sym:open-git-workbench
  - sym:resolve-active-context-repo
  - sym:discover-known-repo-entries
  - sym:git-view-unpin
  - sym:git-view-set-repo
  - sym:git-view-open-repo-switcher
  - sym:git-view-open-path
  - sym:git-view-browse-dir
  - sym:git-view-poll
  - sym:git-view-read-only-agent-p
  - presentation:git-repo
  - presentation:git-worktree
  - presentation:git-file-status
  - presentation:git-branch
  - presentation:git-commit
  - presentation:git-stash
  - presentation:git-file-diff
  - presentation:git-hunk
  - file:generix/apps/git-workbench/git-workbench.lisp
  - file:generix/apps/git-workbench/git-actions.lisp
  - file:generix/apps/git-workbench/git-view.lisp
  - file:generix/apps/git-workbench/git-plumbing.lisp
verified: "2026-12-21 generix@7455f14"
---

# Inspect a repository without losing your branch

You switch from an active shell to an edited file and want to stage one hunk without leaving the desktop or accidentally committing in the wrong worktree. The {app:git-workbench} runs both inside Super-Workbench as {mode:git} and as a standalone window, backed by the same interactive widget.

## Open it in place or in its own window {#open}

- Inside Super-Workbench, press `Ctrl+Alt+G` or run {cmd:open-workbench-git} to enter {mode:git}. The rail sits right below Editor and displays a compact status badge (such as dirty or conflict counts) once a repository is loaded.
- From anywhere on the desktop, press {key:open-git-workbench-cmd} (`Super+G`) or click **DETACH** in the Workbench Git header to open or focus the standalone {app:git-workbench} window via {cmd:open-git-workbench-cmd}. Passing a {presentation:git-repo}, {presentation:git-worktree}, pathname, or path string targets that checkout directly.

If neither your active context nor your recent history resolves to a Git repository, the view does not guess a random directory. It displays an explicit empty state: `No Git repository selected. Press R or click REPO to open or browse a repo.`

## Auto-follow versus pinning a repository {#follow}

Look at the header beside **REPO:**. The latch reads either **AUTO** or **PINNED**.

- In **AUTO** mode, entering {mode:git} resolves the active context repository in strict priority order:
  1. Active [[side2|SIDE2]] terminal or pane working directory (`[side2]`)
  2. Active [[glish|glish]] terminal tab working directory (`[glish]`)
  3. Active [[editor|Editor]] buffer pathname (`[editor]`)
  4. Shared [[workbench-tools#paths|Workbench workspace root]] (`[workspace]`)
  5. Most recent valid checkout from persisted MRU (`[recent]`)
  6. First valid checkout from the cached `~/Repos` scan (`[repos]`)
- Selecting a repository from the switcher, opening an explicit path, or switching worktrees from the Worktree transient switches the latch to **PINNED** so changing tabs elsewhere will not pull the diff out from under you.
- Click **PINNED** (or **Auto-follow** inside the switcher) to return to **AUTO**. That unpins the view and immediately resolves the active context checkout again.

## Switch, type a path, or browse disk {#switcher}

Press `R` or click **REPO:** to open the inline Repo Switcher. Focus lands in the **Path:** field with the current path selected.

1. **Pick a discovered repo.** The list deduplicates checkouts across `[side2]`, `[glish]`, `[editor]`, `[workspace]`, `[bus]` (Agent Bus watched repositories), `[recent]`, and `[repos]`. Move with arrows and press Enter, or click a row, to pin and load that checkout.
2. **Type a path directly.** Enter any directory or file inside a Git checkout. Leading `~` and `~/` expand against your home directory (`expand-user-path`). Missing paths or directories outside a Git worktree stay open with inline error feedback instead of silently failing.
3. **Browse folders inline.** Click **BROWSE** to open the directory navigator below the path bar. Subdirectories containing `.git` carry a `[git]` badge. Press Enter or click a folder to descend, select `..` or press `Backspace` to move up, and click **SELECT HERE** to validate and pin the current directory.

Press `Escape` to close the switcher without changing repositories.

## Stage, diff, commit, and undo safely {#stage}

The left navigator holds five panels selected by `1`–`5`: Worktrees (`1`), Files (`2`), Branches (`3`), Log (`4`), and Stashes (`5`). The right stage renders syntax-highlighted diffs for the selected {presentation:git-file-status}, {presentation:git-commit}, or {presentation:git-stash} (including bounded previews for untracked files).

- Press `Space` in Files to stage or unstage the selected file, `a` to stage all, or `x` to confirm discarding unstaged edits or deleting an untracked file.
- Press `l` to focus the diff stage (`h` returns to the navigator), `D` to toggle **Unified** vs **Split** side-by-side diffs, and `s` / `u` / `x` inside the diff to stage, unstage, or discard a single {presentation:git-hunk} or visual selection.
- Press `c` for a one-line quick commit banner, or `C` to open the inline multi-line Evil commit editor (`Ctrl+S` or `:w` commits, `Esc` cancels, **Amend** toggles amending `HEAD`).
- Docked Magit-style transient menus open with `r` (Rebase), `P` (Push), `F` (Fetch & Pull), `b` (Branch), `X` (Reset), `Z` (Stash), and `w` (Worktree). Destructive verbs (`--force-with-lease`, `-D`, `reset --hard`) require typed confirmation in the inline banner.
- Press `z` for **Reflog Undo**, which previews the previous `HEAD` from the view's undo stack (or Git reflog) and asks to confirm `git reset --mixed`.
- Middle-click any {presentation:git-repo}, {presentation:git-worktree}, {presentation:git-file-status}, {presentation:git-branch}, {presentation:git-commit}, {presentation:git-stash}, {presentation:git-file-diff}, or {presentation:git-hunk} to splice the live object into the Workbench REPL.

When an [[agent-bus|Agent Bus]] worker is actively `:working` in the displayed worktree, the header displays `AGENT: <name> · READ-ONLY` and guards mutations behind an explicit **Unlock** (`OVERRIDE`) confirmation so you do not race an agent's edits.

## Under the hood

### Context discovery, MRU, and scan bounds {#discovery}

Follow {sym:resolve-active-context-repo} and {sym:discover-known-repo-entries} in {file:generix/apps/git-workbench/git-actions.lisp}. Each candidate path passes through `expand-user-path` and `git-repo-root-for-path` in {file:generix/apps/git-workbench/git-plumbing.lisp} so subdirectories and worktree files normalize to their enclosing worktree root.

Persisted recent checkouts live in `~/.local/share/generix/git-repos.sexp` (capped at 24 entries, written atomically with `mkstemp` + `fsync` + `rename`, and read back with `*read-eval* nil` and `#` reader macros disabled). The fallback disk scan (`scan-repos-directories`) walks `~/Repos` (or `*git-repos-scan-roots*`) up to depth 2, skips hidden directories and stops descending once `.git` is found, capping at 64 results and 512 visited directories. Opening the switcher via {sym:git-view-open-repo-switcher} invalidates the scan cache so newly cloned repositories appear immediately.

### Pinning, path validation, and async polling {#internals}

Inspect `git-view-pinned-p`, {sym:git-view-set-repo}, {sym:git-view-unpin}, {sym:git-view-open-path}, and {sym:git-view-browse-dir} in {file:generix/apps/git-workbench/git-view.lisp}. Calling {sym:git-view-set-repo} with `:pin-p t` pins the view, clears any prior agent read-only override, records the root in MRU, and triggers an asynchronous snapshot. When `%enter-git-workbench-mode` runs in {file:generix/apps/git-workbench/git-workbench.lisp}, it consults {sym:resolve-active-context-repo} only while `git-view-pinned-p` is `nil`; otherwise it refreshes the pinned checkout in place.

Heavy Git commands run off the compositor thread and post replies to an async channel drained by {sym:git-view-poll}. Sequence counters (`refresh-seq` and `diff-seq`) discard stale replies when you switch files or repositories quickly. When no async jobs are in flight, {sym:git-view-poll} drains an empty channel and `%git-workbench-badge-cb` returns the cached badge string with 0 bytes allocated.

## System design

### One widget, two hosts, passive bus coupling {#hosts}

{file:generix/apps/git-workbench/git-workbench.lisp} mounts the same `ui-git-workbench` widget in two places: inside a lazy `git-workbench-host` container in Super-Workbench (`:git` mode waits until first entry or layout before constructing the widget) and inside `git-workbench-app` for standalone windows opened by {sym:open-git-workbench}. Detaching passes the current `repo-root` to the standalone window without tearing down the embedded view.

Agent ownership (`worktree-active-agent`), merge-train status (`worktree-train-status`), and cross-worktree file overlaps (`worktree-file-overlaps`) query `generix.agent-bus` passively through public symbols when loaded. {sym:git-view-read-only-agent-p} and the reflog undo stack are per-view safety guards in Lisp, not filesystem or Git index locks: an external shell or another window can still change the same worktree, so press `g` to refresh before staging after out-of-band commands.

## See also

[[workbench]] · [[workbench-tools]] · [[agent-bus]] · [[side2]] · [[glish]]
