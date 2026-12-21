---
id: repl
title: "A prompt with two interpreters"
label: "REPL"
precis: "See which lines reach Lisp or a shell and carry a live object back to the Editor."
type: concept
reader: both
status: draft
part: workbench
order: 30
covers:
  - mode:repl
  - setting:workbench-show-repl-in-rail
  - mcp:wb_eval_lisp
  - file:generix/apps/workbench/workbench.lisp
  - file:generix/apps/workbench/workbench-eval.lisp
  - file:generix/apps/workbench/workbench-settings.lisp
  - file:generix/apps/workbench/workbench-jump.lisp
  - file:generix/apps/workbench/workbench-mcp.lisp
  - file:generix/lisp/settings.lisp
  - file:generix/lisp/shell.lisp
  - file:generix/lisp/session.lisp
  - file:generix/lisp/apps.lisp
  - key:open-listener
  - sym:result-object
  - cmd:open-workbench-shell
  - cmd:eval-listener
verified: "2026-12-21 generix@7455f14"
---

# A prompt with two interpreters

In Workbench press `Ctrl+2` to select {mode:repl}. The desktop command {cmd:open-workbench-shell} takes you to this same prompt. By default {setting:workbench-show-repl-in-rail} is `nil`, so the legacy **REPL** button stays hidden from the mode rail until you need it; entering {mode:repl} via `Ctrl+2`, {cmd:open-workbench-shell}, or `wb_ui` temporarily reveals its rail button while active (including inside a split pane) and hides it again when you leave. To keep the rail button always visible, toggle **Show REPL in rail** under Workbench Settings (`Ctrl+,`), adjust {setting:workbench-show-repl-in-rail} in Settings Studio, or run **Toggle REPL in Mode Rail** from `Ctrl+Shift+P` (saved in `workbench-state.sexp` under `:show-repl-in-rail`). For everyday terminal work that also reaches the live compositor, see [[glish#live-bridge|`generix-eval` and `generix-repl` inside glish]].

Enter each of these lines separately in the REPL input, waiting for the answer before the next line.

```text
(+ 20 22)
printf '%s\n' 42
```

Look at the echoed input. The **λ** line ran Common Lisp in the live desktop, even if the Editor says **SANDBOX**. The **$** line ran a command through a shell. Both answers look like 42. The first is an integer you can hand back to Lisp. The second arrived as output bytes.

## Keep hold of an object {#object}

Use `Ctrl+Shift+P` and choose **New Scratch Buffer**. Leave it empty, switch back with `Ctrl+2` and submit this one line.

```lisp
(list :window :buffer :view)
```

Right-click the result chip below `=>` to inspect the list. Middle-click the same chip. Workbench should take you back to Editor and insert an expression resembling `(generix.workbench:result-object -1)`. Keep your own number. Check the text before evaluating it.

With **LIVE** selected in Editor, press `Ctrl+Enter` inside the expression. You have the same list back. To ask for the second item, put `(second ` before the expression and `)` after it. Evaluate again. Expect `:BUFFER`. Restore the previous evaluation target when you're done.

That number has a short lifetime. If you want a reproducible example, keep the original `list` form. If you need to examine the exact object produced by an earlier operation, a reference is valuable precisely because rebuilding a similar list would give you another object.

## Choose a prompt {#route}

For a one-off desktop question, try `(package-name *package*)` both here and in the {app:presentation-listener} opened by {key:open-listener}. Expect `"GENERIX.SESSION"` in both, despite the Listener's `CL-USER>` label. Click the Listener field to type and press Escape to release its keyboard grab. It reads one Lisp form and has its own splice syntax, `(%obj …)`.

In the Workbench REPL, start a Lisp call with an opening parenthesis. Leading quote, backquote, double quote, colon and `#` also choose Lisp. The whole name of a bound variable visible in `GENERIX.SESSION`, or a number like `-42`, can take that route too. Bare `list` can go to the shell even though `list` names a Lisp function. Avoid pasting an unfamiliar line to find out which.

For a Linux command, try `pwd` before assuming anything about the current directory. The shell model has its own directory. Use `cd` with a plain directory name on a line of its own, then `pwd` again. Each ordinary external command starts a new process. Leave pipelines that need a persistent interactive shell to a terminal. The separate [[glish|glish]] mode has its own input language.

Up and Down recall earlier input. `Ctrl+L` clears the transcript. For a running shell process use **INTERRUPT** or `Ctrl+C`. With no such process `Ctrl+C` clears the prompt. For suspended Lisp, look in the Debugger drawer. Pressing Enter with another line can submit new work, even while the header button says **INTERRUPT**.

## Under the hood

### Read the switch before the evaluator {#switch}

Find `enter-shell` in {file:generix/apps/workbench/workbench.lisp}. It builds a Lisp shell app once, moves its widget subtree into Workbench and changes the input widget's class. Enter now calls `submit-shell`. This is why reading only the standalone shell's help can give you the wrong model.

`shell-lisp-input-p` classifies a trimmed, nonempty line without trying the Lisp reader. For numerical input it tests characters. Even `1-2` qualifies. For bare names it calls `find-symbol` and `boundp`. Binding a variable can therefore change how tomorrow's identical input is dispatched. A Lisp error stays on the Lisp path.

The Lisp branch calls `submit-evaluation` with `:live` and the session package. It competes for the same active evaluation slot as Editor. External callers using {mcp:wb_eval_lisp} in {file:generix/apps/workbench/workbench-mcp.lisp} can pass an optional `"package"` parameter (defaulting to `"GENERIX.SESSION"` for `"live"` and `"CL-USER"` for `"sandbox"`), which is the same endpoint used by [[glish#live-bridge|`generix-eval` and `generix-repl`]]. The shell branch calls `shell-run-command` in {file:generix/lisp/shell.lisp}. It handles `cd` and `clear` itself, can hand recognised full-screen programs off to another terminal and spawns ordinary commands on a pseudoterminal. That child has a separate active job slot. The header button checks this slot. The input's Return handler goes directly to `submit-shell`.

Try this small routing test in the Listener. Submit `(+ 1 2) (+ 4 5)` as a single line. Expect 3. In {file:generix/lisp/session.lisp}, {cmd:eval-listener} forwards to `session-eval-listener-input`. It clears the input, calls `read-from-string` once and evaluates the first form. It ignores the returned position where a reader could continue. To run both expressions deliberately and see both answers, enter `(list (+ 1 2) (+ 4 5))`. Keep Listener experiments short and trusted. This is the desktop process.

### Why a reference expires {#retention}

Follow `shell-result` to `wire-shell-rows` and `splice-doc-object`. Symbols can be inserted as quoted names. Other objects get negative IDs in a shared live table. Each Workbench keeps the latest 64 such references across these splices, including Docs. {sym:result-object} checks the second return value of `gethash` so it can distinguish a retained `nil` from a missing entry.

Middle-clicking an inline **LIVE** result in Editor uses the evaluation's positive job ID instead. Its retention depends on a separate list of 32 Editor result chips, including sandbox results. A sandbox chip inserts a string containing the printed result. Ordinary close drops both sets of live references. Clearing a transcript and disposing of the Workbench have different effects.

## System design

### Decide what crosses the boundary

Three screens can present clickable results. The Listener stores exact splices on its own app in {file:generix/lisp/apps.lisp}. The Workbench evaluator in {file:generix/apps/workbench/workbench-eval.lisp} can deliver a live value to the REPL or Editor. A process writing text to a pseudoterminal gives the shell a chance to recognise a pathname or source location and construct a new presentation from it.

If you're designing a tool that reports a source error, try both paths. Print a file and line for a shell user. Return an object containing the source location and condition for a live Lisp user. Test whether the file opens after a restart and whether the condition can still be inspected. That separates the durable address of a piece of source from a temporary handle to an event in this image.
