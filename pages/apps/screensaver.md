---
id: screensaver
title: "Choose a screensaver for an idle desktop"
label: "Screensaver"
precis: "Choose an idle animation, remix a GLisp shader and compare two frames drawn by Lisp."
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
  - setting:screensaver-uniforms
  - cmd:open-shader-playground
  - setting:screensaver-speed
  - setting:screensaver-minutes
  - sym:define-screensaver
  - sym:render-scene
  - sym:*screensaver-renderer*
  - sym:session-screensaver-active-p
  - sym:limit-session-wait
  - file:generix/apps/screensaver/scenes.lisp
  - file:generix/apps/screensaver/screensaver.lisp
  - file:generix/lisp/session-workspace.lisp
  - file:generix/lisp/session-chrome.lisp
  - file:generix/lisp/ui-shader-view.lisp
  - file:glisp/lisp/compiler.lisp
  - file:generix/tests/bench-screensaver.lisp
  - file:generix/lisp/session-input.lisp
  - file:generix/lisp/tier1.lisp
  - file:generix/c/hal_input.c
  - file:generix/tests/test-screensaver.lisp
requires: []
verified: "2026-12-22 generix@8414844 glisp@6ee04b3"
---

# Choose a screensaver for an idle desktop

## Try a scene {#preview}

Open **Applications → Screensaver** or press {key:open-meta-run} and run `>open-screensaver`. The preview moves while the window has focus. Choose **Horizon** to fly over a wireframe valley, **Starfield** to fly through stars, **Ribbons** for bouncing neon outlines or **Plasma** for waves of color. Try **Slow** and **Fast**. With the keyboard, use Tab to reach a row and the left and right arrows to change the selection.

Drag the control below **Scene**. Horizon changes cruising speed, Starfield stretches the stars into streaks, Ribbons changes the spacing of the trails and Plasma changes the density of the ripples. Switch scenes and return. Each keeps its own value. **Speed** changes the clock for all scenes.

Click **Full screen**. Each active display shows the selected animation. Move the pointer or press a key to return. To run it directly, use `>start-screensaver` in Meta-Run. This also works with **Idle (min)** set to **Off**.

**Anyone can dismiss the animation.** To bring up the desktop's lock prompt, use {cmd:lock-session}. Check [[settings#private|how the passphrase works]] before relying on that prompt.

## Set a timer {#timer}

Choose **1** in **Idle (min)**, close {app:screensaver} and leave the desktop alone for a minute. Input restarts the countdown. A full-screen client, open menu or active drag can postpone the start. To undo the change, use {cmd:open-screensaver} and choose **Off**, the default. The original scene and speed are **Horizon** and **Normal**.

The desktop saves {setting:screensaver-scene}, {setting:screensaver-speed}, {setting:screensaver-uniforms} and {setting:screensaver-minutes} through [[settings#save|the usual settings file]]. If the choices disappear after login, check [[settings#partial|whether autosave was suspended]].

## Use a patch from Afterimage

In [[afterimage#desktop|Afterimage]], open **Cathedral**, then choose **Connect** → **Set screensaver**. Preview the result in Screensaver. Time and direct sine motion continue after you close Afterimage. The scene uses a snapshot of the other controls. It requires no open microphone, player or camera. **Restore** beside **Set screensaver** returns to the previous scene if this one is still selected. The idle timer is unchanged.

## Make a copy before editing {#remix}

Save any unfinished text in the [[shaders|Workbench Shader Playground]] first. Both buttons load source into that editor. Choose **Plasma**, then **Remix**. The new **Custom** entry has its own name. In the editor, change the first colour channel of the final `vec4` to `0.0` and press Ctrl+Enter. Return to Screensaver. Compare the copy with Plasma, then select Plasma to undo the switch. **Edit Lisp** opens the selected shader itself. Compiling there changes every view using that name.

A remix and its source edits live in the running Lisp image. The settings file keeps the scene name and slider values. Save a copy of the definition separately to use it again after login. If a saved shader is missing, the desktop plays Horizon until the shader is registered again.

## Under the hood

### Add a scene from the Listener {#tide}

Evaluate this form, then focus Screensaver and choose **Tide** under **Custom**. Predict what happens to the distance between bright bands when you double **Waves**.

```lisp
(generix.screensaver:define-screensaver :tide
    (:title "Tide"
     :uniforms ((u-waves :float :default 2.0 :min 1.0 :max 8.0 :step 0.5)))
  (let* ((phase (+ u-time (* 6.283185 u-waves (.x uv))))
         (crest (+ 0.5 (* 0.5 (sin phase)))))
    (vec4 0.05 (* 0.75 crest) crest 1.0)))
```

The bands move closer together. {sym:define-screensaver} registers an animated GLisp shader. Ranged float and integer uniforms become sliders. Boolean uniforms become switches. Workbench has separate preview values. For a permanent scene keep the definition in your startup Lisp, loaded after the app. To remove this example, choose Horizon and evaluate `(glisp:remove-shader :tide)`.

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

Expect `T`. Change 600 to 900 and expect `NIL`. The scene computes its positions from elapsed time. It can draw a later frame without replaying the ones in between. {sym:render-scene} draws a CPU reference frame. The settings preview and full screen use the same shader and saved parameters with independent clocks.

From the Generix source directory, run `make bench-screensaver` to measure the four scenes at 320 by 180 pixels. Each result averages 32 warm frames. EGL includes readback. Check the renderer name before comparing machines. Mesa's llvmpipe runs on the CPU.

## System design

### Who owns the timer? {#ownership}

The badge identifies the preview backend. **GPU** draws directly to a compositor texture. **ES2** and **ES3** use EGL with readback. **CPU** runs GLisp's Lisp evaluator. These are three ways to run one definition. The preview uses {file:generix/lisp/ui-shader-view.lisp}.

The settings window asks {sym:limit-session-wait} for short waits while its preview has focus. Closing the window ends those requests. The desktop session still records input and checks the delay **after** draining queued events. A key already waiting in the queue wins the race with the timer.

{cmd:start-screensaver} skips the wait. The session grabs input, hides the cursor and prepares a drawing surface per output. The compositor scales each drawing to its display. The session shares shader programs with the desktop through {file:generix/lisp/session-chrome.lisp}. It starts with a 1280 pixel limit on the longest edge. Slow frames reduce the limit and leave time for input. Sustained fast frames raise it to at most 1920. The Lisp fallback also evaluates a smaller grid of samples. On a display change the session rebuilds the surfaces. A wake event releases them and leaves the original window focused.

The app installs {sym:*screensaver-renderer*}. Its calling convention changed with the GLisp port. The session passes elapsed milliseconds once per frame. The function returns the GLisp program, scaled time in seconds, a CPU uniform association list and GPU bindings. All displays receive the same time and parameters.

The saver has its own state, exposed by {sym:session-screensaver-active-p}. The session lock takes precedence and owns its own textures and input handling. If a scene fails to draw, the session dismisses the saver and records a compositor incident. Inspect {file:generix/tests/test-screensaver.lisp} for the failure, wake and two-display exercises.

## See also

- [[displays]] for arranging outputs.
- [[input]] for the lock shortcut and keyboard layout.
