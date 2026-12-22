---
id: screensaver
title: "Choose a screensaver for an idle desktop"
label: "Screensaver"
precis: "Preview four animations, set an idle timer and compare two frames drawn by Lisp."
type: task
reader: both
status: draft
part: apps
order: 25
covers:
  - app:screensaver
  - cmd:open-screensaver
  - cmd:start-screensaver
  - cmd:lock-session
  - setting:screensaver-scene
  - setting:screensaver-speed
  - setting:screensaver-minutes
  - sym:render-scene
  - sym:session-screensaver-active-p
  - sym:limit-session-wait
  - file:generix/apps/screensaver/scenes.lisp
  - file:generix/apps/screensaver/screensaver.lisp
  - file:generix/lisp/session-workspace.lisp
  - file:generix/lisp/session-input.lisp
  - file:generix/lisp/tier1.lisp
  - file:generix/c/hal_input.c
  - file:generix/tests/test-screensaver.lisp
requires: []
verified: "2026-12-21 generix@890ab0c"
---

# Choose a screensaver for an idle desktop

## Try a scene {#preview}

Open **Applications → Screensaver** or press {key:open-meta-run} and run `>open-screensaver`. The preview moves while the window has focus. Choose **Horizon** to fly over a wireframe valley, **Starfield** to fly through stars, **Ribbons** for bouncing neon outlines or **Plasma** for waves of color. Try **Slow** and **Fast**. With the keyboard, use Tab to reach a row and the left and right arrows to change the selection.

Click **Full screen**. Each active display shows the selected animation. Move the pointer or press a key to return. To run it directly, use `>start-screensaver` in Meta-Run. This also works with **Idle (min)** set to **Off**.

**Anyone can dismiss the animation.** To bring up the desktop's lock prompt, use {cmd:lock-session}. Check [[settings#private|how the passphrase works]] before relying on that prompt.

## Set a timer {#timer}

Choose **1** in **Idle (min)**, close {app:screensaver} and leave the desktop alone for a minute. Input restarts the countdown. A full-screen client, open menu or active drag can postpone the start. To undo the change, use {cmd:open-screensaver} and choose **Off**, the default. The original scene and speed are **Horizon** and **Normal**.

The desktop saves {setting:screensaver-scene}, {setting:screensaver-speed} and {setting:screensaver-minutes} through [[settings#save|the usual settings file]]. If the choices disappear after login, check [[settings#partial|whether autosave was suspended]].

## Under the hood

### Freeze the clock {#frame}

Predict which frame at normal speed matches 300 milliseconds at double speed. In the [[repl|Workbench REPL]], draw both frames on a disposable canvas and compare the pixels.

```lisp
(let ((c (generix.canvas:make-rgba-canvas 96 64)))
  (unwind-protect
       (flet ((frame (ms speed)
                (generix.screensaver:render-scene
                 c 0 0 96 64 ms :scene :ribbons :speed speed)
                (loop for i below (* 96 64)
                      collect (sb-sys:sap-ref-32
                               (generix.canvas:canvas-sap c) (* 4 i)))))
         (equal (frame 300 :fast) (frame 600 :normal)))
    (generix.canvas:destroy-rgba-canvas c)))
```

Expect `T`. Change 600 to 900 and expect `NIL`. The scene computes its positions from elapsed time. It can draw a later frame without replaying the ones in between. The preview and full screen both call {sym:render-scene}. They use different rectangles and clocks.

## System design

### Who owns the timer? {#ownership}

The settings window asks {sym:limit-session-wait} for short waits while its preview has focus. Closing the window ends those requests. The desktop session still records input and checks the delay **after** draining queued events. A key already waiting in the queue wins the race with the timer.

{cmd:start-screensaver} skips the wait. The session grabs input, hides the cursor and prepares a drawing surface per output. The compositor scales each drawing to its display. Its longest edge is capped at 1280 pixels to bound the cost of drawing and uploading frames. On a display change the session rebuilds the surfaces. A wake event releases them and leaves the original window focused.

The saver has its own state, exposed by {sym:session-screensaver-active-p}. The session lock takes precedence and owns its own textures and input handling. If a scene fails to draw, the session dismisses the saver and records a compositor incident. Inspect {file:generix/tests/test-screensaver.lisp} for the failure, wake and two-display exercises.

## See also

- [[displays]] for arranging outputs.
- [[input]] for the lock shortcut and keyboard layout.
