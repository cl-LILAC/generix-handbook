---
id: tour
title: "Teach Lisp a function, then take it away"
label: "Guided Tour"
precis: "Run a lesson twice, resume a calculation and discover what Revert can undo."
type: task
reader: both
status: draft
part: workbench
order: 15
covers:
  - cmd:open-workbench-docs
  - sym:tour-cards
  - sym:select-card
  - sym:run-lesson
  - sym:revert-lesson
  - sym:submit-lesson-source
  - sym:queue-desktop-command
  - sym:workbench-sync
  - file:generix/apps/workbench/workbench-tour.lisp
  - file:generix/apps/workbench/workbench-eval.lisp
  - file:generix/apps/workbench/workbench.lisp
  - file:generix/lisp/worker.lisp
verified: "2026-12-18 generix@9e4b33b"
---

# Teach Lisp a function, then take it away

A lesson can remember a function after you've erased every line of its definition. It can also forget the function while every line is still on screen. Let's make both happen.

## Start with a prediction {#start}

Open Docs with {key:open-workbench-docs}. Inside the [[inside-generix#outer|practice window]], use **λ → Meta-Run...** and `>open-workbench-docs`. Click **Guided Tour** in the Docs header. The table says where each lesson normally runs. Begin with **Sandbox**. Review the code first. The worker runs with your file access and can retain definitions between attempts. Leave **Live** until you've read what the example does. Live forms run in the desktop itself and you can edit all the examples.

Choose {tour:arithmetic}. The lesson opens in Editor. Look for **Tour 1/8** above the code. Use **RUN SANDBOX** on that strip. The whole lesson runs, wherever the cursor is.

In `(+ 20 22)` the first item names a function. Lisp evaluates the arguments, then calls the function with those values. Expect a result below the line, **42**. Click in the text. If the mode says **NORMAL**, press `i` for Insert. Change `22` to `23` and run again. The result should be **43**. Click **REVERT**. Read the text again. On this card it goes back to `(+ 20 22)`.

Press `Ctrl+4` to go back to Docs. If you see the table, choose the next row directly. The **Guided Tour** button toggles back to the Examiner when you're already in the Tour. Returning to a lesson in this Workbench brings back its buffer, including your edits.

## Separate text from a definition {#square}

Choose {tour:functions}. Read it as two instructions.

```lisp
(defun square (n) (* n n))
(mapcar #'square '(1 2 3 4))
```

The first gives the function a name and one parameter. Calling `(square 3)` binds `n` to 3 for that call. The second passes the function itself, `#'square`, to `mapcar`. The quote on the list tells Lisp to use the numbers as data. Without it Lisp would try to treat the first number as an operator.

1. Click **RUN SANDBOX**. The last form supplies the displayed value. You should see `(1 4 9 16)`. Try changing the last input to `-5`. Predict the last output before running both forms again.
2. Replace **both** lines with the probe below. Run it on the same card. You took away the text and the sandbox still answers `T`.
3. Click **REVERT**. Check that the probe is still on screen. Run it again. Expect `NIL`. This card starts a fresh sandbox on the next run. To teach it again, put the two lines above back in the buffer and run them.

```lisp
(not (null (fboundp 'square)))
```

The quote gives `fboundp` a name to look up. The two outer calls turn any non-nil answer into `T`. For a further check, run both original lines again. Leave the definition visible, click **REVERT** and put the cursor inside the second form. Check the Editor header says **SANDBOX** and click **EVAL FORM**. Only the call runs. If the Debugger opens on an undefined function, choose **ABORT** or **CANCEL** and run the whole lesson again.

## Supply a missing argument {#restart}

Choose {tour:restarts}. Look for the outer multiplication by 2. The inner expression deliberately signals an error. The `restart-case` around it offers a way to supply the missing factor.

Click **RUN SANDBOX**. In the Debugger drawer type `21` into **USE-VALUE argument** first. Then click **USE-VALUE / Supply the missing factor**. Execution resumes inside that multiplication and the result is **42**. Repeat with `-3` for **-6**.

Enter one literal. If you type `(+ 20 1)`, the argument is a list. Trying to multiply by that list can stop you again. Use **CANCEL** to abandon a stuck job, then run afresh. Cancelling a sandbox job can cost you that worker's definitions.

## Read the desktop without invoking a command {#objects}

The next two stock forms read the live registries. Check the text if you've visited these cards before. **REVERT** on either restores the supplied text. Any side effects introduced by your own edits are yours to undo.

Choose {tour:objects} and click **RUN LIVE**. The quoted name designates {cmd:open-editor}. The form asks for its description. Right-click the result to open Inspector. Click **NAME**, use **Back**, then inspect **FUNCTION**. You can find the implementation without opening another editor. Middle-clicking a live result inserts a handle into your code, so stick to right-click for inspection.

Now choose {tour:keymaps}. Before **RUN LIVE**, look for `let`. It gives the name `binding` to the first value from a key lookup. The command lookup uses that name inside the body.

```lisp
(let ((binding (generix.protocol:lookup-key :global-wm #x40 #x65)))
  (generix.protocol:find-command binding))
```

Here `#x` introduces hexadecimal. The modifier mask `40` means Super and the keysym `65` means lowercase e. Inspect **NAME** again. On the stock desktop expect `OPEN-WORKBENCH`. Your bindings can differ. Even `NIL` is possible if the lookup yields no registered command. Click **?** in the header and check **Keymaps** for the chord. The registry also knows the optional argument, which this single-variable `let` drops.

## Three cards that change the desktop {#effects}

You can rehearse all three by reading the forms and predicting the next value without pressing Run. For a hands-on trial use a disposable session with private configuration. A nested window can still share your settings files. Try one card at a time, wait for completion and **REVERT** before going on.

**A setting.** {tour:setting} queues a function using `lambda`. Inside it, `setf` writes 20 to {setting:window-gap}. Record the old value first. Both **RUN LIVE** and **REVERT** can trigger settings autosave. Revert writes back the value captured before the first live submission, even if you adjusted the gap elsewhere in between. Closing Workbench leaves a completed gap change in place.

**A preview.** {tour:themes} switches {setting:active-theme} to Genera BeOS, or to Amiga Workbench if Genera BeOS is already active. Run twice to see both. Revert restores the original theme and {setting:backdrop-pattern} only if the last preview theme is still active and the Tour is still its recorded author. A separate backdrop edit alone can be overwritten. The preview suppresses its own autosave. Another settings export during the preview can capture it.

**A rule.** {tour:workspace} creates a tiled Activity and registers a real rule for app IDs containing `tour.notebook`. It tests the match with a string. No demo window opens. Inspect **CAR** for the Activity and **CDR**, then **CAR**, for the list of matching rules. Running again reuses the Activity. Leave it empty and inactive and revert immediately. Activity creation and deletion can save configuration.

Revert removes an unchanged example rule. It keeps an Activity that's active, renamed, occupied, still referenced by a rule or changed to another layout. An ordinary Workbench close also attempts to release theme and Activity previews. [[workbench#stow|Stowing]] keeps the Workbench alive. The rule matching and Activity save calls are in {file:generix/lisp/session.lisp|session.lisp}.

## Under the hood

### Follow the two Run paths {#targets}

In {file:generix/apps/workbench/workbench.lisp|workbench.lisp}, {sym:select-card} pairs a card with a lesson. Each lesson has its own editor buffer and evaluator. Switching cards changes the selected target. Returning via **Buffers** can leave a target selected from another card. Check the header before using a shortcut.

The lesson buttons call {sym:run-lesson} with an explicit target. The Editor's **EVAL FORM** and **EVAL BUFFER** use the current target and find the lesson by its buffer. Both paths meet in {sym:submit-lesson-source}. Only the arithmetic lesson offers both targets. If the status says **Use RUN SANDBOX for this lesson**, nothing started. Use that button for the entire lesson or switch the header to **SANDBOX** for one form. Moving text to [[editor|a scratch buffer]] leaves the lesson's restrictions and Revert behavior behind.

In {file:generix/apps/workbench/workbench-eval.lisp|the evaluator}, the sandbox uses a separate worker process. LIVE uses a thread in the running image. A debugger stop identifies the job, the stop within it and a restart index. {sym:resume-job} checks those identifiers. The decision returns to the waiting evaluation, where {file:generix/lisp/worker.lisp|the worker code} can invoke the actual restart on its original stack. A click left over from a previous stop cannot resume a later one.

### Where did the answer go? {#results}

{sym:workbench-sync} observes the active job on the desktop thread. A stopped job opens Debugger. A successful one reaches {sym:remember-result}. Check **Output** in the drawer if you typed before the answer arrived. Output can show the value even when the submitted buffer revision is too old for an inline result.

Try the original sum once on each target. Inspect both results. The sandbox sends printed text and Workbench wraps it in a worker result object. LIVE keeps the number itself. The identical-looking answers lead to different objects, which is why the command lesson uses LIVE.

## System design

### When has the change happened? {#queue}

The window-gap form returns a receipt from {sym:queue-desktop-command}. The evaluator can finish successfully with the function still queued. Workbench drains queued commands on the desktop thread and does a final drain when collecting completion. The setting setter can then notify the layout handler and the save hook. The chip alone cannot tell you whether a file was written. For the save path, follow `*setting-change-hook*` in {file:generix/lisp/settings.lisp|settings.lisp}. The exporter writes the values of all registered settings. That explains how an unrelated save could capture a theme preview.

The theme and Activity examples need the actual objects to inspect. Find `on-lesson-desktop` in {file:generix/apps/workbench/workbench-tour.lisp|workbench-tour.lisp}. It queues a function and makes the evaluator thread wait. The desktop thread runs the change, records the result or fault and signals the waiter. This is why copying the theme form to a REPL loses something important. The helper needs the lesson that owns the preview.

To design another lesson, start with the question the square example answered. What must disappear when I press Revert, and what must stay? Read {sym:revert-lesson} beside `close-lesson`. A text replacement, a fresh process and a conditional change to shared desktop state each need different evidence. For a shared change, decide how you'll recognize someone else's later edit before offering to restore the old value.
