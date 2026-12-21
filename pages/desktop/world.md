---
id: world
title: "What survives a reload, a build or a login?"
label: "Reload and Save World"
precis: "Give F1 a different name. Follow two edits from the running desktop to tomorrow’s login."
type: task
reader: both
status: draft
part: hacking
order: 75
covers:
  - cmd:reload-generix
  - cmd:open-workbench-world
  - cmd:world-fork
  - cmd:save-world
  - cmd:world-status
  - cmd:world-trial
  - cmd:world-confirm
  - cmd:world-rollback
  - cmd:review-world-definition
  - cmd:record-world-definition
  - cmd:open-world-journal
  - sym:generation-id
  - sym:format-key-chord
  - sym:prepare-image
  - sym:plan-reload
  - sym:apply-reload
  - sym:%reload-desktop
  - file:generix/lisp/world.lisp
  - file:generix/lisp/world-session.lisp
requires: []
verified: "2026-12-18 generix@83b63cc lilac-os@80b7f3f"
---

# What survives a reload, a build or a login?

Yesterday you taught the desktop to display a key as **Help**. You tested the change and chose **Save World**. This morning the key is called **F1** again. Before you edit anything, check which desktop started.

## Find the running generation {#generation}

A **generation** is an installed build you can start at login. Ask the Listener with {key:open-listener} and **Eval**.

```lisp
(generix.world:generation-id)
```

- A string identifies the **running** build. Open [[epoch|Generix Epoch]] with {cmd:open-epoch}. Compare **Running desktop**, the child you saved under **Local** and **Next login**. All three can differ.
- `NIL` means you're running from a standalone checkout. Use your source tree and [[world#reload|Reload]]. World needs a desktop prepared by LILAC. You can still follow the exercise with the two results below.

**Save World** builds from saved files and recorded Lisp definitions. Open windows, unsaved work, the Listener's history of evaluations and running processes stay in this session. Save your documents before logging out. Your home directory, including [[settings#save|your settings]], has its own lifetime.

## Give the key a name {#reload}

This exercise changes a source file. Try it in a clean working copy you control. If you only want to diagnose the symptom, run the first probe and compare the outcomes.

```lisp
(generix.protocol:format-key-chord 0 #xffbe)
```

1. On the stock build, expect `"F1"`. The first argument means no modifiers. The number is the key symbol for F1. This experiment changes its printed name. It leaves every binding alone.
2. On LILAC select **Running desktop** in Epoch. In the Inspector choose **Fork World…** then **Open working copy**, or **Open working copy** directly if one exists. Check the ID and path. Reopen any source buffers you opened before the fork. In standalone development, work in your checkout.
3. Press {key:open-workbench}. In the Workbench Editor open **Buffers**, enter the full path to the fork’s `lisp/protocol.lisp` under **File path** and choose **Open file**. Find `(defun format-key-chord`. Inside the `case` change `(#xFFBE "F1")` to `(#xFFBE "Help")`. Save the buffer with `Ctrl+S`.
4. Finish any evaluations you care about. Press {key:reload-generix} for {cmd:reload-generix} and wait for the completion message. Run the probe in the Listener again. You should see `"Help"`. A worker you started earlier can still have another version of the code.
5. To undo the exercise, restore the original label, save and reload again. The old label should return. If you want to keep it, leave it in the file and read on.

If you're running a packaged desktop **without a fork**, Reload still reads your startup Lisp, settings and trusted plugins. It has no edited source tree to load. If a reload reports a partial failure, correct the named file and retry. Even code earlier in the failing file can be live. A fresh login into a known-good generation drops those in-memory changes. It will read your home configuration again.

## Keep the change {#trial}

1. In Epoch finish any pending LIVE review. Save the source buffers in the working tree. Choose **Local**, the working copy for the running ID, **Save World…** and **Build saved desktop**. Wait for the new child on the map. Check its parent and note both IDs. You can stop here and keep the old login selection.
2. To try the child, select its installed desktop under **Local**. Choose **Try at next login…** and check the fallback before **Schedule trial**. Check **Next login**. Save your other work, log out and log back in. Check the running ID and repeat the key probe.
3. A stable trial confirms automatically. While a ready trial is pending you can also choose **Confirm running trial…** then **Confirm**. To return, follow [[epoch#trial|the fallback route]] and log in again. The parent starts from installed code. Its fork can still contain the F1 edit.

If you use commands directly, {cmd:world-trial} and {cmd:world-rollback} ask for the same request twice within 15 seconds. Epoch uses a preview with an explicit action instead. {cmd:open-workbench-world} also opens Epoch.

The working copy belongs to its base generation. If you see a base or digest mismatch, compare the path in Epoch with the result of `(generix.world:working-root)` before editing. If that probe signals an error, stop and check the base and installed metadata. The {file:lilac-os/docs/save-world.md|LILAC recovery guide} describes the corresponding terminal operations.

## Under the hood

### Two implementations of Reload {#loader}

Start at {sym:%reload-desktop}. A standalone image asks ASDF, the Lisp system loader, to load `:generix`. It can consult the system definitions and recompile dependencies. A packaged image has a frozen view of ASDF. During the original build {sym:prepare-image} captured the paths and load order for source components under the Generix tree.

On a packaged desktop, {sym:working-root} follows a discovery link at `$XDG_DATA_HOME/lilac/worlds/<running-id>/`, normally in `~/.local/share`. The actual copy can live on another volume. Generix checks ownership and compares `.lilac/base.sexp` with the installed generation and its digest when available. The interactive command sends {sym:plan-reload} to a worker to read the files. It compares **bytes** against the last successful load, falling back to the installed copy. A same-length edit during one filesystem clock tick still counts. A changed system definition stops this plan.

On the desktop thread {sym:apply-reload} rechecks the root and bytes, then calls `load` in the recorded order. Each file gets a `:partial` marker **before** it runs. Suppose the first form redefines a function and the second signals an error. Restoring the original bytes on disk must still cause another load. The marker makes that happen.

After the source step, Reload expires evaluation jobs, refreshes caches and extensions, reads `config.lisp` followed by `settings.lisp` and reloads trusted plugins. It requests a repaint. A new function can take effect on the next call. Removing its definition from a file leaves the old binding in memory. A changed macro can leave compiled callers using the previous expansion. Use a fresh build and trial for those cases, new dependencies or startup code.

### Keep one LIVE definition {#review}

The other route into a build starts in the Workbench **REPL**, or in its **Editor** with **LIVE** selected. With a working copy for the running ID, evaluate this single form in the REPL if the name is free.

```lisp
(defun world-workbench-result () 73)
```

Choose **EPOCH** in that Workbench header after the successful evaluation. It opens a review in Generix Epoch. Check the package and read the full source, including comments, for private data. **Keep transient** drops the proposal. The function you evaluated still returns 73. If you want the change in the next build, **Record** appends a package form and the definition to `.lilac/changes.lisp` in the fork. Inspect it with **Open journal**.

This is a narrow path. {sym:definition-candidate} checks one `defun` or `defmacro` and retains the function object. A Listener evaluation, a SANDBOX job, multiple forms, a debugger stop or a rejected name can leave you without the proposal you expected. Review one change at a time. {sym:check-current} tests function identity again. If you replaced the function, evaluate the intended definition again. An unrelated evaluation can leave an earlier proposal available.

Suppose another editor saved even a comment in the journal after you opened the review. Record compares the old text with the current file before the rename. Expect **Source changed on disk**. The other edit survives. Choose **Keep transient**, inspect the new journal and request a fresh review. Navigating away with **Back to working copy** leaves the review pending and can still block Save World.

### Predict the next value {#precedence}

Assume the journal contains that definition returning 73. Now put a definition of the **same symbol in the same package** returning 74 in an ordinary source file in the load order. Save the file and Reload. A direct call returns **74**. Build a child, start it and call again. Assuming no later startup overrides, you get **73**.

Reload reads the changed source file. A fresh World build loads ordinary sources, then runs the journal once. The later definition wins. Search the journal for the name when a fix disappears after a successful trial. Move permanent changes into ordinary source and remove any obsolete journal override before rebuilding. A compiler that already expanded a macro may need the change earlier still.

## System design

### Who builds the desktop and who selects it? {#handoff}

1. Epoch’s {sym:save-fork} and the {cmd:save-world} command both reject an open review and call {sym:check-buffers} in {file:generix/lisp/world-session.lisp|world-session.lisp}. Both send `world save --base <id>` to `lilac-ctl`. Epoch takes the ID from the fork you selected. The direct command takes it from this Lisp image. This matters if you have [[generations#route|two logins on one account]]. Earlier direct commands left the choice to the host. {sym:poll-world-jobs} processes its answer. An editor outside Generix can still have an unsaved copy.
2. The CLI dispatches in {file:lilac-os/lisp/world-commands.lisp|world-commands.lisp}. In {file:lilac-os/lisp/world-client.lisp|world-client.lisp}, `save-desktop-world` asks the daemon to freeze a copy. It compares the parent ID and digest with the response. This is why the working tree needs an identity beyond its pathname.
3. Running as the signed-in user, `build-world-generation` in {file:lilac-os/lisp/build.lisp|build.lisp} builds a child archive. Find the journal load in {file:lilac-os/scripts/build-generix-core.lisp|build-generix-core.lisp} after ASDF loads Generix. The client releases the freeze even if building fails. On success it requests installation with the archive digest and parent information.
4. {file:lilac-os/lisp/hostd.lisp|lilac-hostd} handles installation and a **separate** selection request. Follow `%world-select` in {file:lilac-os/lisp/world-storage.lisp|world-storage.lisp} for the per-user selection. When the trial desktop commits its first frame it reports readiness from the running process. LILAC can check the session that reported it before confirming the trial.

That gives you a way to narrow a failure. No child ID points first to the build or its reply. A child ID with the parent still selected points to the trial request. A new ID with the old behavior calls for comparing the fork, journal and startup code. The daemon writes the login choice independently of whether Epoch can display the result.

The desktop exercises use disposable generation files and a synthetic Epoch inventory. An earlier LILAC test, before the stock F1 label was added, built a parent and a child. The parent's worker printed `"0xFFBE"`, the child's printed `"F1"`, and a failed rebuild left the saved archive intact. The 73 and 74 example uses the actual reload and recording functions and reproduces the builder's load order. Selection and recovery were checked against source and isolated service tests. No trial was booted.

## See also

[[live-lisp#binding|Old function objects]] · [[settings#rollback|Settings after rollback]] · [[ownership]]
