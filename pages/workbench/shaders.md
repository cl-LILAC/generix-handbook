---
id: shaders
title: "Predict two pixels before pressing Compile"
label: "Shaders"
precis: "Read a fragment shader, test it on two pixels and see what Apply Backdrop shares."
type: concept
reader: both
status: draft
part: workbench
order: 70
covers:
  - cmd:cycle-backdrop-shader
  - mode:shaders
  - cmd:open-shader-playground
  - cmd:set-backdrop-shader
  - key:open-listener
  - setting:backdrop-shader
  - sym:compile-shader-from-string
  - sym:shader-eval-cpu
  - sym:shader-playground-compile
  - file:generix/lisp/shader.lisp
  - file:generix/lisp/shader-library.lisp
  - file:generix/lisp/session-chrome.lisp
  - file:generix/apps/workbench/workbench-shaders.lisp
  - file:glisp/lisp/compiler.lisp
  - file:glisp/lisp/egl.lisp
verified: "2026-12-18 generix@cc259c1 glisp@4613e58"
---

# Predict two pixels before pressing Compile

A fragment shader answers a small question many times. At this position on the surface, at this instant, what colour should the compositor draw? The answer has four channels. Red, green, blue and opacity each range from zero to one.

## Stop the clock {#preview}

Enter {mode:shaders} with `Ctrl+8` in Workbench or invoke {cmd:open-shader-playground}. If you've edited the source already, save a copy before changing presets. Selecting a preset replaces the editor text.

1. Choose **Plasma**. Pause the animation if the button says **PAUSE**. Press **+0.25s** twice. Watch the time and a recognisable band of colour in the preview.
2. Click **GLSL**. Find `void main()` and the line containing `uv`. Switch back to Lisp. These are two descriptions of the same picture. You edit the Lisp side.
3. Adjust a slider. A **uniform** supplies one value to every pixel in a draw. The pixels can still differ because their positions differ. Observe how the picture changes while the clock remains stopped. Reset the sliders when you're done.

Leave **APPLY BACKDROP** and **CLEAR** alone for now. The preview has its own clock and slider values. The shader program can be shared with the desktop.

## Under the hood

### A window two pixels wide {#strip}

Read the following as the body of a shader. `uv` is a pair of coordinates relative to the surface. `(.x uv)` extracts the horizontal component, measured from zero on the left to one on the right.

```lisp
(vec4 (.x uv) 0.25 (- 1.0 (.x uv)) 1.0)
```

Imagine a surface two pixels wide and one high. The first pixel covers the left half. Its centre lies at one quarter. The other centre lies at three quarters. Work out the red and blue channels at each point before testing them.

Open the Listener with {key:open-listener} and evaluate this single form. It gives the compiler a temporary, empty registry. No preset or preference is changed.

```lisp
(let ((gx.shader:*shaders* (make-hash-table :test #'eq))) (let ((p (gx.shader:compile-shader-from-string "(vec4 (.x uv) 0.25 (- 1.0 (.x uv)) 1.0)" :name :strip))) (loop for x in '(0.25 0.75) collect (multiple-value-list (gx.shader:shader-eval-cpu p x 0.5 2 1)))))
```

Expect these two lists, in order.

```text
((0.25 0.25 0.75 1.0) (0.75 0.25 0.25 1.0))
```

The left pixel is blue with a little red and green. The right has swapped the red and blue. {sym:compile-shader-from-string} produced both a Lisp function and GLSL source. {sym:shader-eval-cpu} called the function with the requested point, surface dimensions and default time. As a second check, rendering the same two pixels with the standalone glisp compiler and Mesa's software GLES implementation gave `64 64 191 255` and `191 64 64 255`. Multiply by 255 and round to see why.

### What does a failed edit leave behind? {#fault}

Try this only in a disposable desktop or with a preset whose **current** source you have copied somewhere else. Make sure that preset isn't your background. In **Plasma**, replace the entire editor text with the short shader body above. Press `Ctrl+Enter`. Look for a blue-to-red gradient. Replace the red channel's `(.x uv)` with `missing` and compile again. The error should appear, but you should still see the previous gradient. Restore the original source you copied and compile it. Clicking the preset again loads the registered version, which may now be your gradient.

Trace {sym:shader-playground-compile} in {file:generix/apps/workbench/workbench-shaders.lisp}. The editor passes the **selected name** into the compiler. Even writing a different name in a `define-shader` form won't protect the selected preset. A Lisp compilation error on an existing name keeps the previous program and revision and records a fault. Check the diagnostic before treating the pixels as a successful result. A driver error can occur later, after registration. Look at the backend badge too. **CPU** tells you the fallback produced the picture.

## System design

### What Apply Backdrop actually shares {#apply}

The Playground calls {cmd:set-backdrop-shader} with the registered name. The command writes {setting:backdrop-shader}. In {file:generix/lisp/session-chrome.lisp}, `%sync-backdrop` looks that name up again and builds the desktop draw using the active theme. The slider list and preview clock stay in Workbench. If the desktop already uses that name, recompiling it can change the live background without another click on Apply.

The unbound {cmd:cycle-backdrop-shader} command steps through a list of presets that includes the classic canvas. It starts from the current setting. Stepping through those presets can leave a custom program behind. **CLEAR** selects the classic canvas. To restore a different previous backdrop, select its original program and apply it again. To keep a custom program across sessions, preserve the Lisp source separately. The setting stores a name. On a fresh start the preset definitions come from {file:generix/lisp/shader-library.lisp}.

### Where would you add a new operator?

Generix builds the compiler in {file:generix/lisp/shader.lisp}. The standalone glisp project builds {file:glisp/lisp/compiler.lisp} and can render offscreen through {file:glisp/lisp/egl.lisp}. They have separate packages and program registries. Editing glisp alone won't change the Workbench compiler.

Before extending the language, give both compilers the same two-pixel input. Compare the channels from the CPU path with a real GLES draw. Then try a missing symbol and check that the old program still evaluates. That experiment distinguishes a change in the language from a changed colour conversion or a broken fallback. It also gives you a test to keep if the compilers eventually share one implementation.

## See also

[[editor]] · [[settings]] · [[ui-toolkit]] · [[architecture]]
