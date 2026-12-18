---
id: lifetimes
title: "What survives the close button?"
label: "What survives a close"
precis: "Stow a suspended calculation, resume it and test what a saved workspace remembers."
type: concept
reader: both
status: draft
part: hacking
order: 35
covers:
  - app:lisp-workbench
  - key:open-workbench
  - key:open-listener
  - key:toggle-super-workbench
  - key:close-window
  - cmd:toggle-super-workbench
  - cmd:open-workbench
  - cmd:close-window
  - sym:workbench-evaluate
  - sym:submit-evaluation
  - sym:workbench-sync
  - sym:save-workbench-state
  - sym:restore-workbench-state
  - sym:session-sync-workspace
  - sym:native-window-live-p
  - sym:destroy-native-lisp-window
  - sym:destroy-desktop-session
  - sym:close-evaluator
  - sym:resume-job
  - file:generix/apps/workbench/workbench.lisp
  - file:generix/apps/workbench/workbench-eval.lisp
  - file:generix/apps/workbench/workbench-jump.lisp
  - file:generix/lisp/session.lisp
  - file:generix/lisp/windows.lisp
requires: []
verified: "2026-12-18 generix@83b63cc"
---

# What survives the close button?

You need room on the screen. Workbench has a calculation waiting for your answer and an unsaved page of Lisp that produced it. The command palette offers **Save Workbench State**. Can you use it, close the window and pick up the calculation later?

**For work you care about, save the document and check the file.** To make room while keeping the calculation, [[workbench#stow|stow Workbench]] and stay logged in. Stowing can leave a job running. Before leaving the desktop, finish the work or arrange for the program doing it to save its progress.

## Leave a question open {#rows}

Use a fresh [[inside-generix#practice|practice desktop]] for this experiment. We'll deliberately discard one scratch buffer and a suspended job. The sandbox runs with your file permissions. The example only does arithmetic and asks a question.

1. Click **Workbench** on the inner Front Panel, below its drawer arrow. On a standalone desktop the shortcut for {app:lisp-workbench} is {key:open-workbench}. Press `Ctrl+1` for Editor, then `Ctrl+Shift+P`. Keep the `>` prefix and choose **New Scratch Buffer**. Note the buffer name. Check for **SANDBOX**. If the target reads **LIVE**, click it once and check again.
2. Click in the empty editor and enter this one line. If the mode says **NORMAL**, press `i` before typing. You can also [[clipboard#paste|copy the example inside Generix]].

```lisp
(* 6 (restart-case (error "How many rows?") (use-value (n) :report "Supply the row count" n)))
```

3. Press `Ctrl+Shift+P` again. Choose **Save Workbench State**. Look for **Saved state** and `workbench-state.sexp`. The scratch buffer still has no file. Leave it that way.
4. Click **EVAL BUFFER**. Wait for **SANDBOX stopped** and the Debugger. Look for **How many rows?** and **USE-VALUE**. Leave the answer blank.

Each row holds six seats. Lisp has reached the missing row count. The call to `error` stopped the calculation there. The surrounding `restart-case` offers a way to supply the number and continue inside the multiplication. If no question appears, check the target and [[live-lisp#recovery|the worker]] before continuing.

## Take the window away {#stow}

With Workbench focused, click the same **Workbench** face once. On a standalone desktop use {key:toggle-super-workbench}. The window should disappear. If it came forward instead, you had focus elsewhere. Check the title before pressing again.

Look in the Listener's window list. The Workbench row should be gone. Click **Workbench** again to bring it back. Find the same scratch text. Where did the question go?

The Front Panel opens Workbench as a floating console. When you bring that console back, its drawer closes. Click **DRAWER** to reopen it. Look under **Debugger** (**Debug** or **Dbg** at narrower widths) for the same question. If you started in a tiled Workbench, the drawer can already be open.

Type `7` in **USE-VALUE argument** and click **USE-VALUE / Supply the row count**. Look for **42** below the expression. You never pressed Eval a second time.

## Take the calculation away {#close}

Click **EVAL BUFFER** again. Wait for the same question. Check you're in the disposable Workbench with no other work to keep. This time click the close control on **Workbench’s own title bar**. Keep the outer window open. An outer Generix can take {key:close-window} and close the whole practice desktop. In the Listener the row disappears again.

Click **Workbench** on the inner panel. If the drawer is hidden, click **DRAWER**. Choose **Buffers** and look for your scratch text. Check **Debugger** for the waiting question. In a narrow window look for **Buf** and **Dbg**. Both are gone. Choosing **New Scratch Buffer** can even give you the old name again. Compare the contents. A familiar name, font or drawer position is poor evidence that your job survived.

To recover this exercise, enter the line again and rerun it. For a real document, use [[editor#save-as|Save As]] before closing and verify the contents in a separate reader. A saved program lets you start a new calculation. Repeating a program that has already written a file or sent a request can repeat that action too.

## Under the hood

### Watch from a second window {#probe}

Repeat the experiment with the Listener alongside Workbench. For this pass start with Workbench closed and choose **λ → Meta-Run...** inside the practice desktop. Enter `>open-workbench` for a tiled window. Keep the Listener visible. If you need to open it, use `>open-listener` in the same launcher, or {key:open-listener} on a standalone desktop.

Ask the Listener this question before stowing, while stowed and after bringing the window back. It evaluates Lisp inside the running desktop. Read the single line below before using **Eval**. Click back inside Workbench before trying to stow it. Use the **Workbench** face on the panel to stow and restore it.

```lisp
(let ((w (session-workbench-win *active-session*))) (when w (list (generix.windows:native-window-live-p w) (generix.workbench::observed-state (generix.windows:native-window-app w)))))
```

Read the whole result beside **=>**. A single **NIL** button in the history can stand for one item in a longer list. The first item tests whether the window still has a live surface. The second asks the application for the last evaluation state it observed. The double colon reaches an internal Workbench accessor.

- Before stowing, expect `(T :STOPPED)`.
- While stowed, expect `(NIL :STOPPED)`. There is still a window object to ask.
- Bring it back and expect `(T :STOPPED)`. Supply the answer, wait for the result and ask again for `(T :OK)`.
- Close normally and repeat the probe before reopening. The answer is now a single `NIL`. The session has dropped its Workbench reference. The Listener is still running.

### Follow the two exits {#owner}

Read {cmd:toggle-super-workbench} in {file:generix/apps/workbench/workbench.lisp}. During a stow, the dynamic binding of `*stowing*` changes what two callbacks do. The Workbench close method skips its cleanup. The session's destruction hook keeps the window reference. Both callbacks run through {sym:destroy-native-lisp-window} in {file:generix/lisp/windows.lisp}.

The old wrapper gets a detached surface entry. The engine is free to give the original slot to another window. That explains the checks inside {sym:native-window-live-p}. An active entry must still point back at this wrapper. Once stowed, the wrapper fails that check, yet {sym:session-sync-workspace} still calls {sym:workbench-sync} through the session reference. A job can finish while the window is away.

On {cmd:open-workbench}, follow the `lisp-workbench` constructor. It removes the old wrapper from the session list and gives the new window the **same application**. The application still holds the buffer, evaluator and job.

Look for `set-docking` in the toggle command. When it restores the floating console it passes `:drawer nil`. The stop that originally opened the Debugger has already been observed. Until the job changes state or reaches a new stop, `workbench-sync` has no reason to call `show-stop` again. That's why you can have a waiting restart behind a closed drawer.

To distinguish reuse from reconstruction in a test, keep both wrappers and compare them with `eq`. Expect false for the wrappers and true for their applications.

Through {cmd:close-window}, the same cleanup callbacks run with stowing off. The app asks {sym:save-workbench-state} to write preferences, closes its tools and calls {sym:close-evaluator}. The next constructor starts a new application. Compare the fields that {sym:restore-workbench-state} reads in {file:generix/apps/workbench/workbench-jump.lisp} with the ones you would need to resume. A recent pathname and a mode can bring back [[workbench-tools#state|familiar landmarks]]. There is no scratch text, suspended stack or restart to read back.

## System design

### Who can accept the answer? {#answer}

Follow {sym:workbench-evaluate} into {sym:submit-evaluation} in {file:generix/apps/workbench/workbench-eval.lisp}. The sandbox worker has the suspended call. Workbench holds a job ID and a count of stops within that job. While a question is open, the running-time budget pauses. Stowing alone doesn't pause that clock for a calculation that's still running.

Imagine keeping a copy of the first **USE-VALUE** button and clicking it after the second run reaches the same question. The label still fits. The first job has already finished. {sym:resume-job} requires a stopped job with the matching ID, stop number and restart index. Even a second stop inside the same job needs a fresh button. Normal close invalidates a waiting job and retires its worker. A request to stop [[live-lisp#processes|live Lisp]] can take time to unwind and leaves earlier effects in place.

### Does a new login change the answer? {#login}

Imagine the seating planner now takes ten minutes to rebuild a stadium map. You turn it into a command line program. Can you close Workbench and check the result after lunch?

Find the prompt where you started it. A shell command in the [[repl|Workbench REPL]] has a local job that `close-shell` tries to kill during normal close. In an attached [[terminals#marker|SIDE2 shell]], the terminal is managed on the daemon's host. Closing a view can leave that shell running. Check the host and session, then ask the program for fresh evidence. An old log line can survive the process that wrote it.

A **desktop session** owns the Listener, the Workbench reference and the local workers. Even a stowed wrapper remains on the list that {sym:destroy-desktop-session} walks in {file:generix/lisp/session.lisp}. A new login starts a new desktop. [[world#generation|Save World]] can preserve code for another login. It doesn't freeze your suspended calculation. A SIDE2 session might still be there if its daemon and process survived. Check them independently.

To design a planner you could resume tomorrow, save the seats per row, the question still unanswered and the work already committed. On reopen you could reconstruct the question and validate your answer against the current plan. That is a different promise from keeping a Lisp call alive until you bring a window back.
