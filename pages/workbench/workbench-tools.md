---
id: workbench-tools
title: "Find your place in a project"
label: "Buffers and pins"
precis: "Find the right copy of a file, pin a command and predict what will survive a restart."
type: concept
reader: both
status: draft
part: workbench
order: 50
covers:
  - file:generix/apps/workbench/workbench.lisp
  - file:generix/apps/workbench/workbench-jump.lisp
  - file:generix/apps/workbench/workbench-pins.lisp
  - file:generix/apps/workbench/workbench-notes.lisp
  - sym:workbench-workspace-root
  - sym:set-workbench-workspace-root
verified: "2026-12-18 generix@bb92f7f"
---

# Find your place in a project

Search Quick Jump for a file you opened earlier. The same name can appear several times. Which row takes you back to your edits? Start with a file that's safe to read and a known absolute path.

## Open once and find it three ways {#open}

1. Press `Ctrl+Shift+P`, keep the `>` prefix, type `Open File` and choose **Open File…**. In the Buffers drawer, enter the absolute path of an existing UTF-8 file in **File path**. Click **Open file**. Try `Ctrl+P` and type `:3`. Check the preview, then press Enter to visit line three or the last line of a shorter file.
2. Choose **New buffer** in Buffers. Return to your file by clicking its row. Look for the cursor position you left behind. A buffer is the working text and its editing state. It can outlive its turn on screen.
3. Press `Ctrl+P` and search for the filename. Look at both the kind and the path. **BUF** selects the buffer. **RECENT** goes through file opening again. Both can lead to exactly the same buffer, even if a process outside Workbench has changed the file. Press Escape to leave the list.

**FILE** results come from the workspace index. **BUF** and **RECENT** paths suppress duplicates from that index. To search the folder of the file you're visiting, make Editor primary with `Ctrl+1` and choose **Set Workspace Root** from `Ctrl+Shift+P`. This changes a shared preference. To go back to another directory, visit a file there and repeat. A scratch buffer has no directory to contribute.

## Pin a route, then take it down {#pins}

With your file in primary Editor, click **PIN** if the button doesn't already say **UNPIN**. This saves a rail shortcut. Visit [[workbench#examiner|the Examiner]], select a command and return by clicking your new pin. Right-click that pin to remove it. Leave any pre-existing pin alone.

To pin the definition's **reference**, keep Docs primary with a command selected and use **PIN REF** in Inspector. This is a toggle too. Activating the reference inspects the current registration for that name. Other pin kinds can run a command or start a program. Inspect the kind and target in Quick Jump before activating an unfamiliar pin.

Here's the trap. Leave a command in Inspector, then switch to Editor. The same **PIN REF** control now targets the file, or finds nothing to pin in an ordinary scratch buffer. With a split open, use the mode shortcut to make the intended mode primary before pinning. Clicking in the other pane can leave the header unchanged.

## Under the hood

### Three roots and one file identity {#paths}

{sym:workbench-workspace-root} in {file:generix/apps/workbench/workbench-jump.lisp} determines where Quick Jump looks. Its fallback starts with the process working directory. The [[repl|REPL shell]] tracks its own directory for child processes. Opening a file takes yet another route. `open-document` passes its argument to `truename`, so a relative path depends on Lisp's pathname defaults. Use an absolute path to remove the ambiguity.

For an index miss try **Refresh File Index** in the command palette. The scan is cached by root, breadth first, capped at 1,500 files by default and skips directories including `.git`, `build` and `node_modules`. Quick Jump ranks and limits its display separately. A newly created file can fail at either stage. Opening by absolute path bypasses both.

To inspect that distinction in the live Workbench REPL without changing the root, try these separately.

```lisp
(generix.workbench:workbench-workspace-root)
(truename ".")
```

The first asks where file discovery starts. The second asks Lisp to resolve a relative directory. Equal answers today don't imply a shared setting. {sym:set-workbench-workspace-root} changes a special variable and invalidates the index. It leaves pathname defaults and running shell jobs alone.

### Follow a document through the cache {#retention}

In {file:generix/apps/workbench/workbench.lisp}, `read-document` looks for a matching pathname in `documents` before reading bytes. `display-buffer` registers that buffer at the front of the list and routes it to the appropriate view. `select-buffer` also selects the corresponding mode. If [[notes|Notes]] has associated a page with the buffer, it can reappear in Notes even when opened via a file pin.

The limit of 32 counts **evictable** buffers. Modified buffers, the Editor's current document, lessons, active submissions and file pins have protection. Notes extends the rule for its current view, open remote entries and matching pins. A long Buffers list alone doesn't demonstrate that eviction failed. The recent list has a separate default limit of 24 paths. A recent path can remain after the buffer itself has gone.

## System design

### Choose what to remember {#state}

Trace `%current-context-pin-spec` and `activate-workbench-pin` in {file:generix/apps/workbench/workbench-pins.lisp}. A file becomes a path, a local note can become a file pin and a remote entry can become an ID or title. Opening a note pin searches available pages by ID or title. Give the inventory time to arrive, and check for duplicate titles if the wrong page opens. A reference pin stores a package and name. Compare that with [[repl#retention|a splice]] that can still refer to the previous descriptor after a redefinition.

Pins and Workbench state live separately in `generix/workbench-pins.sexp` and `generix/workbench-state.sexp` under `XDG_CONFIG_HOME`, defaulting to `~/.config`. Treat pin files as trusted configuration. A program target can be an argument vector or a string passed to `/bin/sh -c`.

Choose **Save Workbench State** to checkpoint preferences. Normal window close also requests a save. Read `save-workbench-state` beside `restore-workbench-state`. The snapshot includes an explicit root, recent paths, layout preferences, fonts and a last mode. Restore only selects Editor, Docs or Settings from that last mode. Press `F11` to enter or leave Zen. Saving during Zen takes the hidden controls' previous settings. Neither open buffer contents nor a running terminal are reconstructed by this file.

When adding a new mode, decide which action you mean by "return". A rail pin needs a way to resolve its target again. A retained pane can keep the exact object alive while you work. A restart needs data you can reconstruct safely, especially if entering that mode would start a process or contact a service.
