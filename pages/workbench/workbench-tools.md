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
  - mcp:wb_buffers
  - mcp:wb_ui
  - mcp:wb_query_logs
  - cmd:open-workbench-logs
  - file:generix/apps/workbench/workbench-mcp.lisp
  - file:generix/apps/workbench/workbench-logs.lisp
verified: "2026-12-22 generix@25f803f"
---

# Find your place in a project

Search Quick Jump for a file you opened earlier. The same name can appear several times. Which row takes you back to your edits? Start with a file that's safe to read and a known absolute path.

## Open once and find it three ways {#open}

1. Press `Ctrl+Shift+P`, keep the `>` prefix, type `Open File` and choose **Open File…**. In the Buffers drawer, enter the absolute path of an existing UTF-8 file in **File path**. Click **Open file**. Try `Ctrl+P` and type `:3`. Check the preview, then press Enter to visit line three or the last line of a shorter file.
2. Choose **New buffer** in Buffers. Return to your file by clicking its row. Look for the cursor position you left behind. A buffer is the working text and its editing state. It can outlive its turn on screen.
3. Press `Ctrl+P` and search for the filename. Look at both the kind and the path. **BUF** selects the buffer. **RECENT** goes through file opening again. Both can lead to exactly the same buffer, even if a process outside Workbench has changed the file. Press Escape to leave the list.

**FILE** results come from the workspace index (and **ATLAS** results from configured `:atlas-folders`). **BUF** and **RECENT** paths suppress duplicates from that index. Inside Workbench, Quick Jump unifies all modes via prefix chips: `>` (**Cmds**), `?` (**Files**, with create-on-miss for new paths), `#` (**Agents**, also opened directly by `Ctrl+K` in Side2 or `Ctrl+Shift+K` anywhere in Workbench), `@` (**Syms**), and `:` (**Line**). To search the folder of the file you're visiting, make Editor primary with `Ctrl+1` and choose **Set Workspace Root** from `Ctrl+Shift+P`. This changes a shared preference. To go back to another directory, visit a file there and repeat. A scratch buffer has no directory to contribute.

## Pin a route, then take it down {#pins}

With your file in primary Editor, click **PIN** if the button doesn't already say **UNPIN**. This saves a rail shortcut. Visit [[workbench#examiner|the Examiner]], select a command and return by clicking your new pin. Right-click that pin to remove it. Leave any pre-existing pin alone.

To pin the definition's **reference**, keep Docs primary with a command selected and use **PIN REF** in Inspector. This is a toggle too. Activating the reference inspects the current registration for that name. Other pin kinds can run a command or start a program. Inspect the kind and target in Quick Jump before activating an unfamiliar pin.

Use **Shelf** in the Inspector to keep the inspected object on the desktop [[presentations#shelf|Object Shelf]] for this session. Try it with a command descriptor, then press {key:open-object-shelf}. This leaves your Workbench pins and navigation history alone.

Here's the trap. Leave a command in Inspector, then switch to Editor. The same **PIN REF** control now targets the file, or finds nothing to pin in an ordinary scratch buffer. With a split open, use the mode shortcut to make the intended mode primary before pinning. Clicking in the other pane can leave the header unchanged.

## Ask a client to pin a reference {#pin-call}

Suppose you'd like a route back to the command that opens the Examiner. An agent offers to pin it for you. Which word in its request tells you what clicking the pin will do?

Use a disposable profile with the full rail visible for this experiment. Follow [[agent-tools#practice|the practice connection check]] first. Attach explicitly to `P/run/generix/workbench-mcp.sock` under the printed temporary home. Confirm `wb_status.socket_path` matches before continuing. The pin store belongs to the desktop and an edit affects every Workbench using it, including stowed ones. A list can reveal file paths and program arguments to the client. You can also follow along on paper. These are the argument objects inside [[notes-mcp#choose|a Workbench tool call]].

1. Call {mcp:wb_ui} with `{"pin_action":"list"}`. Look for the exact pair of `kind` and `target` in the example below. Stop if it already exists. You don't want to remove someone else's shortcut at the end.
2. Give {mcp:wb_ui} this request.

```json
{"pin_action":"pin","pin_kind":"reference","pin_target":"GENERIX.WORKBENCH:OPEN-WORKBENCH-DOCS","pin_label":"Docs lookup"}
```

3. Check the returned `pins.pin` and list again. In a clean profile expect one pin, labelled **Docs lookup**. Click it. The Inspector should describe the command. The word that mattered was `reference`. A `command` pin with the identical target would invoke it. The label is free text.
4. Repeat the pin request with a different label. Predict whether you'll see two buttons or one. You get one with the **original** label. Repeating the request finds the existing pair and returns it.
5. To undo your addition, send this to the same tool. Check `pins.removed`, then compare the list with the one you started with. Repeating the removal can give you `ok` true with `removed` false.

```json
{"pin_action":"unpin","pin_kind":"reference","pin_target":"GENERIX.WORKBENCH:OPEN-WORKBENCH-DOCS"}
```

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

### Which cursor moved? {#open-call}

Recheck the [[agent-tools#practice|practice socket]] if you joined here or restarted the desktop. Try {mcp:wb_buffers} with `action` set to `open` on the ordinary practice file from the first exercise. Supply the absolute filename as `path` and an integer `line` of 3. Compare the returned `path`, `line`, `lines` and `mode` with what you see. The window can show your **unsaved** working copy while the caller gets its name and position. It records a recent file, selects the view and clamps a line beyond the end. It doesn't save your edits.

Now predict what happens with a retained local note. Say the file has one line on disk and three lines in Notes. Ask for line 9. In this edition you should get `mode` equal to `notes`, `lines` equal to 3 and `line` equal to 3. Editor keeps its own cursor. The suffix `.md` alone can't predict this outcome. Workbench looks up the file, then asks whether Notes owns the buffer it found.

That distinction matters for the next call. In {file:generix/apps/workbench/workbench-mcp.lisp}, `%wb-find-buffer` defaults to the Editor buffer even when you're looking at Notes. Supply the returned full path as `name` to {mcp:wb_buffers} with `action` set to `read` and compare its text before proposing edits. Compare that with the [[notes-mcp#replace|saved copy]] on disk.

### Check a report without switching modes {#log-call}

An agent says it found no warnings from an application. Ask for the arguments and receipt before drawing a conclusion. The command {cmd:open-workbench-logs} opens the Logs workspace. The tool {mcp:wb_query_logs} can contact the configured log daemon directly, even without a Workbench window. Opening a simulated Service Manager leaves that connection alone. Review this example offline unless you have permission to share host logs with the client.

```json
{"source":"app","min_level":"warn","contains":"index","limit":5}
```

Read `online` first. A connection failure can produce a normal tool result with `online` false, zero `count`, empty `entries` and a diagnostic in `error`. With `online` true, zero means no rows survived this query. The source restricts the search to app records, the minimum admits warnings and errors, and `contains` looks in the message. A subsystem called `index` alone won't match.

In {file:generix/apps/workbench/workbench-logs.lisp}, `%parse-subsystem-filter` checks for an existing keyword. If it finds one, Workbench can send it to the daemon. Otherwise the MCP handler filters the returned rows locally by name. With a limit of five, a matching sixth record could be missed. That's a reason to keep the filters and limit with any negative result. Check messages and structured `data` for private details before forwarding an extract.

## System design

### Choose what to remember {#state}

Trace `%current-context-pin-spec` and `activate-workbench-pin` in {file:generix/apps/workbench/workbench-pins.lisp}. A file becomes a path, a local note can become a file pin and a remote entry can become an ID or title. Opening a note pin searches available pages by ID or title. Give the inventory time to arrive, and check for duplicate titles if the wrong page opens. A reference pin stores a package and name. Compare that with [[repl#retention|a splice]] that can still refer to the previous descriptor after a redefinition.

Pins and Workbench state live separately in `generix/workbench-pins.sexp` and `generix/workbench-state.sexp` under `XDG_CONFIG_HOME`, defaulting to `~/.config`. Listing pins again checks the in-memory copy. `%save-pins-to-disk` suppresses write errors, so a pin that vanishes after restart warrants checking the file and directory permissions. Treat pin files as trusted configuration. A program target can be an argument vector or a string passed to `/bin/sh -c`.

Choose **Save Workbench State** to checkpoint preferences. Normal window close also requests a save. Read `save-workbench-state` beside `restore-workbench-state`. The snapshot includes an explicit root, recent paths, layout preferences, fonts and a last mode. Restore only selects Editor, Docs or Settings from that last mode. Press `F11` to enter or leave Zen. Saving during Zen takes the hidden controls' previous settings. Neither open buffer contents nor a running terminal are reconstructed by this file.

When adding a new mode, decide which action you mean by "return". A rail pin needs a way to resolve its target again. A retained pane can keep the exact object alive while you work. A restart needs data you can reconstruct safely, especially if entering that mode would start a process or contact a service.
