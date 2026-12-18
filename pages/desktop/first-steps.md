---
id: first-steps
title: "Find a command, a window or a way out"
label: "Getting around"
precis: "Use Meta-Run without guessing what Return will do. Recover focus and leave safely."
type: task
reader: both
status: draft
part: start
order: 20
covers:
  - cmd:open-meta-run
  - cmd:quit-session
  - sym:meta-run-parse-query
  - sym:meta-run-refresh-candidates
  - sym:meta-run-execute-selected
  - sym:quit-confirmation-input
  - sym:%dispatch-workspace-input
  - file:generix/lisp/palette.lisp
  - file:generix/lisp/session-input.lisp
  - file:generix/scripts/run-nested.lisp
requires: []
verified: "2026-12-17 generix@12362c3"
---

# Find a command, a window or a way out

Remember one shortcut, {key:open-meta-run}, and two characters, `>` and `#`. The first asks what you can do. The second asks where your work went.

This chapter starts in a running Generix workspace. If you're trying Generix inside another Wayland desktop, click inside its window first. The outer desktop may intercept Super. Try holding Alt and pressing `x` inside Generix. That's another stock binding for the same launcher. The keys shown here are defaults. Your [[bindings|live keymap]] wins.

## Run a named command {#commands}

Press {key:open-meta-run}. Type `>open-calendar`. You should see the **Cmds** tab light up and a row marked `[CMD]`. Check the name, then press Return. Try once more and press Escape before Return. The dialog goes away without running the row.

**Use Cmds while exploring.** In **All** or **Apps**, Return can run what you typed through a shell if there's no matching row. A program name followed by arguments can do that too. Shift with Return can force it. Don't paste unfamiliar text there to see what it means. With `>` and no matching command, Return leaves the search open. A fuzzy match can still run, so check the highlighted name.

## Find an existing window {#find}

Open Calendar in the first Activity, normally DEV. Switch to the second Activity with {key:switch-activity 2}. Press {key:open-meta-run} and type `#Calendar`. Find the `[WIN]` row for **Calendar & Agenda** and check its Activity.

- **Return** takes you to the window, changing Activity if needed. Use this when you want the other windows you left beside it.
- **Shift with Return** brings the window here. That changes its placement. If you moved it by mistake, see [[windows#two-windows|how to send a window back]].

A row marked `[WIN]` can also be a buffer in the Lisp editor. Selecting one both finds the editor and selects that buffer. If you remember the shape of a window better than its name, try {key:toggle-mission-control} for an overview. Escape backs out.

## Read the tabs {#categories}

Tab advances through the categories. Hold Shift with Tab to go back. Up and Down walk matches, wrapping at the ends. Page Up and Page Down move eight rows. Each prefix below selects a category even when you open Meta-Run on **All**.

- `!` **Apps** includes native applications, desktop launchers and programs on the executable search path. Try `!calendar` and look at the detail on the row for **Calendar & Agenda**.
- `>` **Cmds** lists named Generix operations. Try `>open-`. Some commands expect an object. [[presentations#command|The Listener and Inspector]] can tell you which kind.
- `#` **Wins** searches windows and editor buffers across Activities.
- `@` **Files** searches a bounded collection of home and project files. A missing match is a reason to look in [[files|File Browser]].
- `%` **Nyxt** uses cached browser information. It can be empty.
- `?` **Docs** includes documentation, protocols, settings and keymaps. Try `?global-wm`. For editing shortcuts go directly to {key:open-settings}.

A useful distinction when learning your way around is that `F1` inside the {file:generix/apps/workbench/workbench-ide.lisp|Workbench editor} can show its own editing shortcuts. Meta-Run's **Docs** is a desktop search. This Handbook is a separate book. Opening one doesn't search the others.

## Get back to work {#recover}

- **The keyboard seems to be going nowhere.** Look for a floating Meta-Run box first. Press Escape on its own. Then click the window you want and try {key:focus-next-window} to see focus move. A nested desktop only gets the keys the host passes through.
- **I want to close this one thing.** Save your work, check the focused title and press {key:close-window}. Generix asks a foreign client to close. A native app can disappear immediately. Don't count on a save dialog.
- **I see an exit confirmation.** Plain Escape cancels it. Return confirms exit. Holding Super with Escape also confirms, even if you've rebound the ordinary quit command. Save your work before using {key:quit-session} to leave the entire desktop.

## Under the hood

### Why similar rows behave differently {#rows}

The prefix is part of the query. {sym:meta-run-parse-query} trims leading spaces, looks up the first character and returns the category and remaining text. Submit this one form in the Listener. Wrapping the call in `multiple-value-list` makes the second return value visible too.

```lisp
(multiple-value-list (generix.palette:meta-run-parse-query "  #Calendar "))
```

Expect `(:WINS "Calendar")`. Change `#` to `>` and you get `:CMDS`. Change it to `!` and you get `:APPS`. With no prefix it's `:ALL`.

On opening, {sym:meta-run-open-with-prefix} samples context before the chooser becomes the focused window. It prefers a hovered panel object and falls back to a focused surface. {sym:meta-run-refresh-candidates} gathers rows from several sources. Two searches can rank a command differently because a different object was under the pointer.

Look at the action on the chosen row in {sym:meta-run-execute-selected}. A command row captures a command name and invokes it with `NIL`. A window row resolves a target, remembers the receiving Activity before dismissing the dialog, then follows or moves the window. An unmatched runnable query takes a third path to {sym:%spawn-raw-command}, which supplies the text to `/bin/sh -c`. The category and kind of row decide what Return means.

### Why my shortcut stopped working

The floating dialog is a native window with special input handling. {sym:%dispatch-workspace-input} checks for it before ordinary desktop dispatch. Escape dismisses it. A small set of global actions, including the Meta-Run toggle, quit and media controls, can still get through. Most other keys go straight to the chooser. Rebinding a key in the global map won't make it override that decision.

## System design

### Who decides how an application starts? {#launch}

Compare `!calendar` and `>open-calendar` when a Calendar is already open. Selecting the native app and selecting the command can reach the same code. Trace {sym:native-launch-item}. It constructs an opener name from the application name or consults an exception list. It searches registered commands by symbol name. Only when it fails to find one does the action fall back to constructing a new window itself.

That convention makes the common case pleasant and an extension easy to get wrong. An application named `example` with a separate `show-example` command can acquire a second window from the Apps tab even though the command carefully reuses the first one. A command found by name can also expect an argument the palette won't supply.

For a new tool, exercise the native app row, the command row and a second invocation from another Activity. Compare both the number of live windows and which one you can see. [[ownership#visibility|The same test on the stock desktop]] exposes a difference between Calendar and the Listener.

## See also

[[bindings]] · [[windows#find|Find a missing window]] · [[live-lisp#recovery|Recover a Lisp edit]]
