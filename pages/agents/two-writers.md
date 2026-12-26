---
id: two-writers
title: "Why did the second title win?"
label: "Two writers"
precis: "Predict which edit sticks, then try both against a throwaway SIDE2 daemon."
type: concept
reader: both
status: draft
part: agents
order: 35
covers:
  - file:generix/apps/side2/side2-ui.lisp
  - file:generix/apps/side2/side2-dialogs.lisp
  - file:generix/apps/side2/side2-ui-ext.lisp
  - file:generix/apps/side2/side2-actions.lisp
  - file:cl-side2/src/client.lisp
  - file:cl-side2/src/desktop.lisp
  - file:side2d/rust/crates/side2-net/src/ws_v2_dispatch.rs
  - file:side2d/rust/crates/side2-net/src/server.rs
  - file:side2d/rust/crates/side2-core/src/workspace.rs
verified: "2026-12-21 generix@7455f14 cl-side2@abb70c7 side2d@ae26cd9"
---

# Why did the second title win?

Two people see a tab called **Index**. You start typing **Plate**. Before you press Save, your colleague calls the tab **Proof**. Both of you have permission to edit it. What should you see when you look up?

## Find out what you selected {#rename}

In Mission Control, you have two ways to rename an object without guessing what it points at:

- Press `F2` for the inline quick-rename bar. It targets the **currently viewed shell** first (even when focus is inside the terminal grid or you jumped there from Unread), falling back to the selected tree row when no live terminal is displayed. Read both the label (**RENAME SHELL:**, **RENAME TAB:**, or **RENAME SPACE:**) and the `<host> / <space> / <tab>` breadcrumb before typing.
- Open **MANAGE** (`Ctrl+Shift+M`) and choose **RENAME** to pick any **Host → Space → Tab → Shell** explicitly and verify the `[~ ...]` line in the live ASCII tree preview before committing.

A **TAB** rename changes the title in the workspace; a **SHELL** rename names a terminal that could also appear in another tab; a **SPACE** rename names the whole group. You can use **CANCEL** or `Escape` to leave the name alone. Picking a shell can itself change the active selection on the server.

If you see **Workspace changed. Reopen Rename to verify the target.**, your client has already learned of a change. Check the host, space, tab and current title before reopening the bar. A colleague could have rearranged the panes or renamed the space. If the title is already the one you wanted, you're done.

## Give two readers the same first page {#run}

The experiment runs from a Handbook checkout with Python 3, SBCL, a sibling `cl-side2` checkout and a built `side2d/build/side2d`. Override `CL_SIDE2_DIR` and `SIDE2D` for other paths. The launcher starts a private daemon with a new home, state directory and Unix sockets. It removes the practice workspace on exit. You can read the whole experiment here without running anything.

```sh
make try-writers
```

Both clients see **Index**. A changes it to **Proof**. B tries to send **Plate** two ways. Pause at each line and decide what the next person will see.

```text
A and B read Index at the same revision.
B updates from Index. revision_conflict leaves Proof.
B sends only a rename. Plate wins.
A renames the space. Same tab, new revision, another conflict.
A fresh reader sees Cover. No terminal sessions.
```

Where did **Cover** come from? After the space changed, B asked for a fresh workspace. The script compared the complete old and new tab records, including every pane, and checked that the title was still **Plate**. Only then did it request **Cover** with the new revision. A third connection read the result back. That rules out a private label painted by B.

There is a terminal-shaped pane in this tab. It has no process. The example uses `create-tab` directly. [[side2#receipt|Mission Control can arrange a new shell]] with an additional operation. Counting panes would have given you the wrong answer about how many shells we ran.

## Under the hood

### Which question did the Lisp client ask? {#calls}

Open `examples/two-writers.lisp` at `experiment`. The small `rpc` helper pumps one client until a callback runs. Waiting makes the order of the edits reproducible. The value saved as `draft` is the exact reply B read, even if newer events subsequently reach its live model.

1. `update` calls `cl-side2:update-tab` in {file:cl-side2/src/desktop.lisp}. Read its positional arguments. They carry the tab ID, B's earlier **workspace revision**, a vector containing one node with `origin` zero, and the active index zero. B is asking to keep the first pane of that layout and set the title. This vector replaces the whole layout. Never copy it into a multi-pane tab.
2. `cl-side2:rename-tab` in {file:cl-side2/src/client.lisp} asks for the same title by tab ID alone. It carries no record of when B saw **Index**. By the time the server handles that request the tab says **Proof**. The server can preserve the latest panes and still replace the newer title.

The wire methods are `tab.update` and `tab.rename`. Try finding which one the **RENAME TAB** button sends before reading on.

### The button takes the longer route {#button}

`pick-tree-row` in {file:generix/apps/side2/side2-ui.lisp} records a layout target. `F2` (intercepted inside `ui-side2-terminal` before PTY forwarding via `side2-handle-dialog-shortcut` in {file:generix/apps/side2/side2-dialogs.lisp}) reaches `side2-begin-rename-target` in {file:generix/apps/side2/side2-ui-ext.lisp}, which resolves the currently viewed shell first (`%viewed-terminal-context-for-app`) and falls back to `layout-target` when no live terminal is viewed; the unified **MANAGE** modal (`Ctrl+Shift+M` → **RENAME**) lets you target any Space, Tab, or Shell explicitly. Both paths remember the object and workspace revision and stop before sending if the target disappeared or the revision changed (`current-rename-target`).

Follow the `side2-tab` branch of `side2-rename-object`. It calls `side2-update-tab-layout` in {file:generix/apps/side2/side2-actions.lisp} with the existing layout and the proposed title. **It sends `tab.update`.** Even if A's change hasn't reached B's screen, the request carries a revision the server can reject. Calling the shorter Lisp function from a new client would change the behavior of this button.

## System design

### When did the clock start? {#interval}

Look up both method names in {file:side2d/rust/crates/side2-net/src/ws_v2_dispatch.rs}. Each builds a `TabUpdateIfRevision`. Seeing the same structure in the debugger can be misleading. Trace the number inside it back to its source.

- `tab.update` checks the revision supplied by the caller before interpreting `origin`. Otherwise yesterday's pane zero could select today's entirely different shell. It forwards that same revision for the final check.
- `tab.rename` reads the workspace while servicing the request. It copies the latest tab it sees, changes the title and forwards **that read's revision**. This protects the interval between the server reading and writing. The time B spent typing lies outside it.

In {file:side2d/rust/crates/side2-net/src/server.rs} the event loop compares the supplied revision against the owning store before changing anything. This catches a stale view even within the server. In {file:side2d/rust/crates/side2-core/src/workspace.rs} follow `workspace_rev += 1`. A successful change to a different part of the workspace can invalidate the number. Our second conflict is the cost of checking one number for a whole workspace.

A possible design for a new title editor is to include the title the person read and ask the owner to compare it at the instant of the write. That would let an unrelated space rename pass. It would also miss **Index → Proof → Index** if you needed to know that someone else had edited the title. Decide which promise your editor makes before choosing the operation.

When is an accepted change safe from a power cut? A change to the structure, such as a new tab, a rename or a moved pane, is written to disk before the daemon acknowledges it. Selecting a tab or a space is different. That is acknowledged at once and saved within two seconds, or at shutdown. After a crash you can find yourself on the tab you were looking at a moment earlier. The titles and layout you were told about are there. Follow `commit_focus` and `flush_focus` in {file:side2d/rust/crates/side2-core/src/workspace.rs}.

There's one more distinction. `revision_conflict` gives you evidence of refusal. **Saved. Refresh pending.** means the write succeeded and the new view is missing. [[cl-side2#drop|A broken link]] may leave even the write in doubt. All three can leave old text on the screen. A fresh read is useful in all three cases. An automatic repeat can destroy the change you wanted to find.
