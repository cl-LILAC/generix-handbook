---
id: architecture
title: "Follow a click through Generix"
label: "From click to frame"
precis: "Run a tiny instrument, cancel a click and find out which parts of the desktop did work."
type: task
reader: both
status: draft
part: hacking
order: 10
covers:
  - protocol:application-protocol
  - sym:make-workspace-session
  - sym:session-step
  - sym:engine-drain-events
  - sym:backend-drain-events
  - sym:%handle-hal-event
  - sym:%handle-session-input
  - sym:%dispatch-workspace-input
  - sym:session-sync-workspace
  - sym:reset-native-window-faults
  - sym:engine-tick
  - file:generix/c/hal_input.c
  - file:generix/c/hal.h
  - file:generix/lisp/hal-abi.lisp
  - file:generix/lisp/session-input.lisp
  - file:generix/lisp/windows.lisp
requires: []
verified: "2026-12-18 generix@83b63cc"
---

# Follow a click through Generix

Press a button, hold it down for a second, slide away and let go. You saw the button sink and rise. Its action never ran. Who did all that drawing?

We're going to add a measuring instrument to the desktop, follow one click through the compositor and then change the instrument while it's running. By the end you'll know where to look if a window accepts input but shows old pixels, or keeps repainting when you leave it alone.

## Open a workshop {#practice}

Use a checkout of the Handbook with the matching Generix and cl-side2 sources beside it. On Linux with Wayland, follow the Handbook's `CONTRIBUTING.md` instructions for building the wlroots and font libraries. From the Handbook directory start the practice desktop.

```sh
GENERIX_HANDBOOK_DIR="$PWD" make try-desktop
```

Here `GENERIX_HANDBOOK_DIR` points to the **checkout root**. If you launched the preview with the `build` directory, save any practice work you want to keep and start a new session with the command above. The example below looks for `examples/paint-meter.lisp` under that variable.

The terminal prints a temporary home. The new window contains a whole second desktop with its own Listener. Use that Listener for every experiment in this book. Closing the outer window ends the experiment and removes the temporary home on ordinary exit.

Open `examples/paint-meter.lisp` in a text editor first. It adds one menu item. Each time you choose it, it builds two buttons and a few labels in a native window. The [[plugins|next chapter]] walks through the source. A plugin runs as trusted Lisp with your file permissions, even in this temporary profile. Review the file before loading it.

Open this chapter in the [[first-steps#handbook|Handbook inside the practice desktop]]. Use **Copy example** below. It replaces the inner clipboard contents. Click the empty Listener field beside `CL-USER>` and press `Ctrl+V`. Check the path in the pasted expression and the closing parentheses before clicking **Eval**. If the field is empty or incomplete, check [[clipboard#paste|which desktop received the copy]]. The field stops at the first line break.

```lisp
(generix.plugins:plugin-status (generix.plugins:load-generix-plugin-file (merge-pathnames "examples/paint-meter.lisp" (uiop:getenv-absolute-directory "GENERIX_HANDBOOK_DIR"))))
```

Look for `:LOADED` beside `=>`. If you get `:FAILED`, [[plugins#failure|check the loader's report]] before continuing. Open the **λ** menu on the Front Panel and choose **Paint Meter**, immediately above **Applications**. Give it enough room to see both buttons. The well below them should say **No sample yet**.

## Cancel one click {#cancel}

1. Hold down the left button over **Sample**. Watch the button's edge. Keep holding while you slide onto the text below. Release there. You should still see **No sample yet**.
2. Press and release inside **Sample**. You should see **Sample 1**, the size of the content area and three counts. Moving around can change the appearance of the buttons while those numbers stay still. They record the last reading.
3. Click **Set baseline**. Wait a moment, then click **Sample** again. Expect **Sample 1** and some work since the baseline, even if you changed nothing else. Drawing **Baseline set** was itself work.

In our headless wlroots run, with a 1440 × 900 output and the Listener beside the meter, the result after **Set baseline** and **Sample** was **Layouts 1, Paints 3, Uploads 3**. The three counts depend on when events arrive. The two extra paints show that a button can change appearance while every control stays where it was.

Compare the Listener's **702 × 776** with the meter's **690 × 739**. Both describe the same window. The Listener sees the full surface. The meter sees the content rectangle left after the frame took 12 units of width and 37 of height. A different theme can change the subtraction.

**Layouts** counts passes that measured and positioned this window's controls. **Paints** counts times the window drew its contents. **Uploads** counts notifications that the native window completed its upload step. The numbers belong to this one meter. They tell you nothing directly about how many frames reached your monitor.

For the [[plugins#two|plugin exercise]], close each meter using the close control on its title bar. Leave the practice desktop running and the plugin loaded. If you skip ahead to the [[ui-toolkit|toolkit exercise]], keep exactly one meter open. To remove the menu entry too, use [[plugins#unload|Unload]]. You can always close the outer practice window and start over.

## Under the hood

### Predict what's missing {#counters}

Read **Sample 1**. Does its paint count include the paint that put those words on screen? With exactly one meter open, ask the Listener for the current counters.

```lisp
(let ((r (generix.ui:ui-root-of (handbook.paint-meter::meter-body)))) (list (generix.ui:ui-layout-count r) (generix.ui:ui-paint-count r) (generix.ui:ui-upload-count r)))
```

These are lifetime totals. For a direct comparison, **open a fresh meter, close any other meters and take one sample without setting a baseline**. The live paint count should already be higher than the printed one. The button callback reads the totals and changes text. Only afterward can Generix paint the new text. Moving to the Listener can add more work, so a difference of exactly one would be a poor test.

### What the hardware layer knows {#hal}

Start at `on_cursor_button` in {file:generix/c/hal_input.c}. The wlroots backend receives a button transition. It writes the button code, pressed or released state, and modifiers into a record and pushes it into an event ring. Inspect the `pointer_button` member of `hal_event_t` in {file:generix/c/hal.h}. Where are the coordinates?

Look one member up. Motion has its own record. Generix's hardware abstraction layer, or **HAL**, lets the desktop consume the same kind of records from different backends. On the Lisp side, {sym:engine-drain-events} feeds them to {sym:%handle-hal-event}. Motion updates the engine's stored pointer position. When the left button arrives as code `272`, the engine passes that stored position to the input callback along with the button and state.

That detail matters when writing a test. Sending a click to a newly opened window takes two kinds of input. Move to a known point first. Otherwise the test clicks wherever the previous event left the pointer.

### Who gets the release? {#capture}

{sym:make-workspace-session} installs the callback. Follow the workspace branch into {sym:%dispatch-workspace-input}. A visible menu can consume the event before it reaches a window. That's how the first click could launch the meter. For the next click, with the menu closed, the engine can find the native surface under the pointer.

Compare the five operations of {protocol:application-protocol} with the gesture you're performing. An app can answer `app-handle-click`. How do we cancel a click when the release is outside the button? We need a press and a release, and one widget must see both.

The window hands the event to the application. The toolkit subtracts the surface position and the frame's content inset, then searches the widget tree at that local point. The **Sample** button answers the press with two values. It handled the event, and it wants to own the gesture. The session records the window, button code and widget. This arrangement is called **pointer capture**.

Now move onto the text and release. The session routes the matching release back to the original button. The widget checks where you ended up. It clears its pressed appearance and runs the callback only if the release is inside. That's why moving away and back again before releasing should still sample. Try it.

## System design

### How many frames make a click? {#frame}

Read {sym:session-step} as the schedule for one turn of the desktop. It polls, waits for events, drains them, advances work such as key repeat and animations, then synchronizes the desktop. In workspace mode {sym:session-sync-workspace} visits live, unshaded native windows on the current Activity. Each window can decide whether it needs a paint.

A **dirty** window has work pending. A press can dirty the button's rectangle. Replacing text can change its width and require fresh layout. {sym:repaint-native-region} paints into a CPU canvas and uploads a region of the window texture. Finally {sym:engine-tick} can submit the scene if an output is ready and the scene is dirty. The session asks it to skip a second event drain and allows it to skip the commit altogether.

Imagine a quick press and release already waiting in the ring. Both can run in one drain. The button can reach its released state before drawing starts. Hold the button across several turns and the intermediate state gets a chance to appear. A test that demands two pictures for every click would confuse event order with presentation timing.

Now try the [[terminals#timing|Workbench terminal timing experiment]]. A switch can produce an attachment, a live snapshot and a resize in quick succession. The session can leave that Workbench window dirty briefly while the next frame arrives. The normal wait still watches the terminal socket and has a deadline even if the reply never comes. Compare the time to paint the first live grid with the time to confirm its size.

### Locate the next fault {#diagnose}

- **The wrong control responds.** Check the last motion, the window's position and the content inset. A repeatable offset equal to the titlebar height is a useful clue.
- **The button moves but the action seems lost.** Check capture and the release hit test. Give the button focus by clicking it, then try Return. Keyboard activation reaches the callback without a pointer release.
- **The application state changed but the pixels stayed old.** Check widget invalidation and the window's paint count. If the count moved, inspect the upload region and the scene commit next. An upload count alone can't prove that a particular pixel arrived.

### If a callback fails {#fault}

Fault isolation works in three layers so one broken native app cannot wedge the event loop or freeze other windows:

1. **HAL ring safety.** In {file:generix/lisp/hal-abi.lisp}, {sym:backend-drain-events} advances its local consumer index before calling the event handler and commits the ring's `read_idx` inside `unwind-protect`. Even an unexpected non-local exit consumes the failing record instead of replaying it on the next cycle.
2. **Per-event and per-window input isolation.** Native-window pointer, scroll, key, hover, and `:cancel` callbacks are guarded inside {file:generix/lisp/session-input.lisp} and {file:generix/lisp/session-chrome.lisp}, backed by an outer per-event guard in {sym:%handle-session-input}. Capture, drag, and key repeat reset cleanly on fault; repeated pointer-motion faults enter a short per-window backoff so moving across a broken window cannot flood the log or starve sibling windows. Frame clicks outside content bounds route straight to the window frame so the titlebar close control still works even when layout or hit-testing fails.
3. **Render quarantine and outer turn guard.** In {sym:session-sync-workspace}, a native window whose render callback signals an error is quarantined (`native-window-render-faulted-p`), painted with a safe fallback frame that keeps titlebar controls live, and skipped on later idle frames so healthy siblings keep painting. Fixing the broken code and running {cmd:reload-generix} (or calling {sym:reset-native-window-faults}) clears the quarantine and restores painting. {sym:session-step-guarded} remains as the outer safety net for each turn, and repeated faults are rate-limited (`session-fault-suppressed-count`) to keep logs and notifications bounded.

Continue with [[plugins]] to see how the menu action creates a window. In [[ui-toolkit]] you'll change its contents and watch the cost of the change.
