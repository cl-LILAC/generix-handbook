---
id: live-lisp
title: "Which Lisp am I changing?"
label: "Changing live Lisp"
precis: "Compare two processes, recover a stopped evaluation and see why old code can keep running."
type: task
reader: both
status: draft
part: hacking
order: 70
covers:
  - app:lisp-workbench
  - cmd:open-workbench
  - cmd:reload-generix
  - sym:session-eval-listener-input
  - sym:workbench-evaluate
  - sym:submit-evaluation
  - sym:invoke-command
  - sym:remember-result
  - sym:%run-live
  - sym:spawn-worker
  - sym:expire-evaluations
  - sym:resolve-chrome-fn
  - sym:theme-paint-bevel
  - file:generix/tests/test-wave-j2.lisp
  - file:generix/lisp/worker.lisp
  - file:generix/apps/workbench/workbench-eval.lisp
  - file:generix/apps/workbench/workbench.lisp
requires: []
verified: "2026-12-18 generix@9e4b33b"
---

# Which Lisp am I changing?

A form works in the Listener. The same form in the Workbench editor can't find your definition. You switch the editor to LIVE, and now it works. The difference is something you can measure.

## Find the two processes {#processes}

Use code you understand. A **SANDBOX** job gets another Lisp process. It can still access files as your user. A **LIVE** job runs in the desktop process. Saving a buffer is a separate action from either kind of evaluation.

1. Press {key:open-listener}, click next to the prompt and submit the form below with **Eval**. Read the `=>` line. Write down the number, which is the Linux process ID. The second item is the current Lisp package, the namespace used for reading names.
2. Press {key:open-workbench}. Choose **Editor** in {app:lisp-workbench}. Open **DRAWER** if needed, choose **Buffers**, then **New buffer**. In the empty buffer enter the same form. If the editor is in normal mode, press `i` to insert text.
3. Check that the target beside **EVAL BUFFER** reads **SANDBOX**. Click the target to switch it if necessary. Press **EVAL BUFFER** twice, waiting for each result. Expect the same worker number both times. It differs from the Listener's number.
4. Switch the editor to **LIVE**. Evaluate the same buffer again. Its number now matches the Listener. Switch back to **SANDBOX** before making another edit.

```lisp
(list (sb-posix:getpid) (package-name *package*))
```

The surprising part is the second item. The Listener uses `"GENERIX.SESSION"`. A new editor buffer without a package declaration normally gives `"COMMON-LISP-USER"`, also called `CL-USER`. **Same process, different package.** If a short function name works in only one place, check the package before reloading anything.

The **REPL** tab has its own rules. A parenthesized Lisp form there runs live in `GENERIX.SESSION`, even if you left the Editor target on SANDBOX. Other input can be a shell command. Use the Editor for the sandbox exercise.

## Stop and recover {#recovery}

In a spare Editor buffer on **SANDBOX**, try the following as the entire contents. You are deliberately asking Lisp to signal an error.

```lisp
(error "Handbook practice")
```

Open the Debugger in the drawer. Find **ABORT** with the description “Abort this evaluation.” Choose it. Replace the contents with `(+ 20 22)` and run again. You should get `42`. Aborting a stopped evaluation normally leaves the same sandbox available. **CANCEL** on a running sandbox job retires the worker, so the next evaluation starts fresh.

If you see a disconnect instead of a result, first try the arithmetic in a fresh sandbox. If that also fails, check worker startup and the source or generation it loads. Switching to LIVE would perform your experiment inside the desktop itself.

If a LIVE edit already changed something, aborting a later form won't undo it. Re-evaluate a known good definition, restore the previous setting or reopen the affected tool after repairing its constructor. If you no longer trust the state of the image, save your documents, check the startup files and start a fresh session. [[world#reload|Reload]] can leave some definitions from a failed attempt in memory.

## Under the hood

### What crosses the process boundary? {#identity}

Evaluate this in the Editor with each target. Look at the result button and try inspecting it.

```lisp
(generix.protocol:find-command 'generix.calendar:open-calendar)
```

A worker and the desktop can both describe a command called `OPEN-CALENDAR`. Only the live result is the desktop's actual command descriptor. {sym:remember-result} wraps the sandbox reply in a worker result with the expression and a printed value. In LIVE it keeps the returned object. A [[presentations#command|presentation]] of one does different work from a presentation of the other.

Here is the path from **EVAL FORM** to that button.

1. {sym:workbench-evaluate} asks {sym:buffer-form-at-point} for source. **EVAL BUFFER** takes the full text. {sym:%detect-buffer-package} scans the first 30 lines for a package declaration. The submission includes the buffer revision.
2. {sym:submit-evaluation} gives the job to an evaluator. An ordinary editor uses its Workbench evaluator. A Guided Tour lesson can supply another. One owner accepts only one active evaluation at a time. A sandbox worker can keep definitions between submissions to that owner.
3. SANDBOX starts or reuses a worker through {sym:spawn-worker}. LIVE runs {sym:%run-live} on a thread in this image. Both use {sym:call-evaluation}. It reads and evaluates successive forms and reports the primary value of the last form. The Listener's own {sym:session-eval-listener-input} reads one form from its input.
4. The Workbench polls for a changed job state. If you edited the buffer while the job ran, the revision test can keep a stale button out of the editor. Check **Output** for the logged result. The revision check doesn't retract effects that already happened.

A live evaluator thread shares objects with the desktop. For short changes that need the UI thread, trusted live code can use {sym:queue-desktop-command}. The evaluator queues a function and the Workbench drains that queue while polling. An expired job can lose queued operations. Work already executed has to be undone separately.

### A live edit that misses one caller {#binding}

Replace the scratch buffer with `examples/late-binding.lisp`. Guess the two days before you evaluate it. This version creates a private, uninterned symbol. It doesn't replace any desktop command.

```lisp
(let ((name (gensym "DAY-")))
  (setf (symbol-function name) (lambda () :monday))
  (let ((saved (symbol-function name)))
    (setf (symbol-function name) (lambda () :tuesday))
    (list (funcall saved) (funcall name))))
```

The result is `(:MONDAY :TUESDAY)`. The first call holds the original function object. The second looks up the symbol's current function. Redefining a function changes the lookup. It can't go back through the heap and replace every reference to the old object.

### What a button caches {#icon}

Suppose you want to change how a button draws its icon. You find a function called `chrome-function` that looks up drawing functions. You replace it in a test. The icon stays the same. Did the reload fail?

Look at the call in `generix.ui:draw-icon`. It uses {sym:resolve-chrome-fn}, a macro. In the Listener, expand one call without touching the renderer.

```lisp
(macroexpand-1 '(generix.ui::resolve-chrome-fn :generix.icons "CANVAS-DRAW-ICON"))
```

Find `LOAD-TIME-VALUE` and `SYMBOL-FUNCTION` in the result. Each compiled call has a cell. Once the lookup succeeds the cell holds the **symbol**. Each draw still asks it for the current **function**. Redefining `canvas-draw-icon` can change an existing button on its next repaint. Editing the macro means recompiling the caller. Editing `chrome-function` won't affect this path at all.

That last mistake once hid a working renderer from its own {file:generix/tests/test-wave-j2.lisp|test}. Follow `call-with-fixtures` there. It temporarily installs an icon painter that draws a tiny square of a known color. Pressing a button should move that square one pixel down and right. The bevel follows a different path through {sym:theme-paint-bevel}. The test restores the original functions before measuring allocations. Run experiments like this in a separate Lisp process. A change to a global function binding affects every thread in the image.

## System design

### Which callers will change? {#callers}

{sym:invoke-command} asks for the descriptor, checks whether its name is currently bound as a function, and if so calls that definition. A plain `defun` can change what the next command invocation does while leaving the registered documentation untouched. If the name is unbound, dispatch falls back to the stored function. Removing the function binding alone can bring back the earlier behavior.

A button can instead hold a closure created while building a particular window. Redefining the constructor changes the next window. For an existing button, ask whether that closure calls the command by name or already holds the function you hoped to replace. The two-day example explains both outcomes. The Listener and a worker can add two more copies of the apparent same name in different packages or processes.

For changes you intend to keep, identify the next reader of the change. A config file is read at startup. A source edit has to reach a loader. A reviewed World definition goes to a journal used by a build. A result chip is evidence of a past evaluation. [[world|Follow the edit to the next login]] before counting it as part of the system.

## See also

[[settings#preview|Try a temporary setting]] · [[world]] · [[ownership]]
