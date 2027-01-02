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
aliases:
  - glisp
  - glisp/egl
covers:
  - file:generix/c/hal_kms_gl.c
  - file:generix/c/hal_kms.c
  - file:generix/c/hal_kms_priv.h
  - file:generix/c/hal.h
  - file:generix/lisp/shader-hal.lisp
  - file:generix/lisp/display-emulation.lisp
  - file:generix/lisp/display-profiles.lisp
  - file:generix/tests/test-display-profiles.lisp
  - setting:display-quality
  - file:generix/tests/test-shader-desktop.lisp
  - cmd:cycle-backdrop-shader
  - mode:shaders
  - cmd:open-shader-playground
  - cmd:open-screensaver
  - cmd:set-backdrop-shader
  - cmd:toggle-gpu-ui
  - key:open-listener
  - setting:backdrop-shader
  - setting:gpu-ui
  - setting:gpu-ui-materials
  - sym:shader-playground-compile
  - file:generix/lisp/shader.lisp
  - file:generix/lisp/gpu-ui.lisp
  - file:generix/tests/test-gpu-ui.lisp
  - file:glisp/lisp/library.lisp
  - file:generix/lisp/session-chrome.lisp
  - file:generix/apps/workbench/workbench-shaders.lisp
  - file:glisp/lisp/compiler.lisp
  - file:glisp/tests/test-glisp-egl.lisp
  - file:glisp/lisp/optimize.lisp
  - file:glisp/lisp/autodiff.lisp
  - file:glisp/lisp/stages.lisp
  - file:glisp/lisp/workers.lisp
  - file:glisp/lisp/cpu.lisp
  - file:glisp/lisp/simd-x86-64.lisp
  - file:glisp/lisp/simd-arm64.lisp
  - file:glisp/lisp/egl.lisp
  - file:glisp/lisp/graph.lisp
  - file:glisp/c/glisp_egl.c
verified: "2026-12-23 generix@f02456c glisp@49f0eeb"
---

# Predict two pixels before pressing Compile

A fragment shader answers a small question many times. At this position on the surface, at this instant, what colour should the compositor draw? The answer has four channels. Red, green, blue and opacity each range from zero to one.

To drive a shader from music, start with [[lispamp#remix|Remix Phosphor]]. **Edit** on a LispAmp scene such as Phosphor opens a dedicated Workbench editor with a live audio preview. Its **Save** button adds a visualizer to the deck. You can leave your desktop backdrop untouched.

For a visual patch, try [[lispamp#patches|Patches]] in the large visualizer. **Edit** on one of those scenes opens Afterimage. Use [[afterimage#desktop|Connect]] to send the current GLisp to the desktop. This keeps the running scene independent of the Workbench editor.

## Stop the clock {#preview}

Press `Ctrl+8` in Workbench, then choose **Backdrop** in **LispAmp**. The command {cmd:open-shader-playground} goes there directly, as does **Playground** in Settings. This workspace still uses the {mode:shaders} identifier so old splits keep working. When LispAmp is absent, the rail calls the workspace **Shaders**. If you've edited the source already, save a copy before changing presets. Selecting a preset replaces the editor text.

1. Choose **Plasma**. Pause the animation if the button says **PAUSE**. Press **+0.25s** twice. Watch the time and a recognisable band of colour in the preview.
2. Click **GLSL**. Find `void main()` and the line containing `uv`. Switch back to Lisp. These are two descriptions of the same picture. You edit the Lisp side.
3. Adjust a slider. A **uniform** supplies one value to every pixel in a draw. The pixels can still differ because their positions differ. Observe how the picture changes while the clock remains stopped. Reset the sliders when you're done.

Leave **APPLY BACKDROP** and **CLEAR** alone for now. The preview has its own clock and slider values. The shader program can be shared with the desktop.

To experiment on a copy of an animation, save your current editor text, invoke {cmd:open-screensaver} and choose [[screensaver#remix|Remix]]. Workbench opens the new shader by name. Compile an edit and return to Screensaver to see it in motion. **Edit Lisp** loads the original when the original is selected. Applying a backdrop is optional.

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

The left pixel is blue with a little red and green. The right has swapped the red and blue. `glisp:compile-shader-from-string` in {file:glisp/lisp/compiler.lisp} produced both a Lisp function and GLSL source. `glisp:shader-eval-cpu` called the function with the requested point, surface dimensions and default time. As a second check, rendering the same two pixels with the standalone glisp compiler and Mesa's software GLES implementation gave `64 64 191 255` and `191 64 64 255`. Multiply by 255 and round to see why.

### Which row holds the fourth letter? {#atlas-rows}

Picture twelve glyphs packed three to a row. Number them from zero. Glyphs 0, 1 and 2 share row 0. What red byte should a shader write for glyph 3?

```lisp
(let* ((i (floor (.x frag-coord))) (row (floor (/ i 3.0)))) (vec4 (/ row 255.0) 0.0 0.0 1.0))
```

On a twelve-pixel strip, read the red bytes from left to right. Expect `0 0 0 1 1 1 2 2 2 3 3 3`. The fourth pixel starts row 1. To see the boundaries in a large preview, try dividing `row` by `3.0` for display and inspect the first twelve columns. Restore the original text after the experiment.

Check the GLSL for the first division. The optimizer in {file:glisp/lisp/optimize.lisp} can replace it with multiplication by a reciprocal. If the generated text says `0.3333333`, three times that value is less than one and `floor` picks row 0 again. The literal printer in {file:glisp/lisp/compiler.lisp} now keeps enough digits to recover the original single float. For this reciprocal it emits `0.33333334`. The driver receives the same constant as the CPU. The test in {file:glisp/tests/test-glisp-egl.lisp} reads all twelve pixels back from the GPU.

### Can two channels hold one position? {#sampler-precision}

Suppose a red byte locates a stem along a branch and a green byte supplies the fine adjustment. Store 127 in green and vary red from 0 through 254. When sampling at the centre of each texel, predict the brightness of this strip.

```lisp
(let* ((p (texel-fetch u-data (ivec2 (int (.x frag-coord)) 0)))
       (pos (+ (.r p) (/ (.g p) 255.0))))
  (vec4 (fract (* pos 255.0)) 0.0 0.0 1.0))
```

With an RGBA8 texture each channel reads back as its byte divided by 255. Multiplying the position by 255 leaves the red byte in the integer part. The fractional part should produce the **same red value of 127** across the strip. Run `make test-egl` in the glisp checkout to try this on the local renderer. The test allows a difference of one byte.

If you see bands, inspect the generated GLSL. A texture lookup can lose precision before the arithmetic starts. For a program with a texture uniform, GLisp emits a `sampler2D` precision declaration matching the requested arithmetic precision. Look for `precision highp sampler2D;` with the default settings. For data passes that use the fourth channel independently, request `:premultiply nil` from `glisp:shader-glsl-for` so opacity cannot scale the position.

### What does a failed edit leave behind? {#fault}

Use a disposable desktop for this edit. Before touching the source or applying a backdrop, read the current name in the [[inside-generix#query|Listener]].

```lisp
(setting-value :backdrop-shader)
```

Write down the result. `NIL` means classic. If it's `:PLASMA-PRISM`, skip the shared edit below. Your desktop is using the program we're about to change. The [[shaders#strip|two-pixel test]] above is safe to repeat in its private registry.

In **Plasma**, copy the current source somewhere else and note the revision beside the preview time. Now replace the entire editor text with the short shader body above. Press `Ctrl+Enter`. Look for a blue-to-red gradient. Replace the red channel's `(.x uv)` with `missing` and compile again. The error should appear, but you should still see the previous gradient. Restore the original source you copied and compile it. Clicking the preset again loads the registered version, which may now be your gradient.

Trace {sym:shader-playground-compile} in {file:generix/apps/workbench/workbench-shaders.lisp}. The editor passes the **selected name** into the compiler. Even writing a different name in a `define-shader` form won't protect the selected preset. Read two places together. The badge says what failed. The line with the revision and time tells you which renderer supplied the picture.

- **FAULT · LAST GOOD** means the Lisp compiler rejected your edit. The registered program and its revision survived. You should still see the gradient after typing `missing`.
- **GLES3 FAULT** can occur after the new program has registered. A different revision and **CPU** mean the new Lisp code produced the picture. **PENDING** means the preview hasn't caught up yet.
- **OK · CPU** can be a normal result on a system without a GPU backend.

Why check the revision? The old preview could keep drawing a cached GPU program after a driver rejected its replacement. Its label showed the new revision. In {file:generix/tests/test-shader-desktop.lisp} the test registers a red program and simulates that rejection twice, once with a previous GPU handle and once without it. It checks the pixels as well as the label.

### Check the whole edit

In a private registry, try compiling two complete shaders in a single buffer.

```lisp
(let ((glisp:*shaders* (make-hash-table :test #'eq))) (nth-value 2 (glisp:compile-shader-from-string "(define-shader :red () (vec4 1.0 0.0 0.0 1.0)) (define-shader :green () (vec4 0.0 1.0 0.0 1.0))")))
```

The compiler reports the unexpected form after `DEFINE-SHADER`. Give each definition its own compile call. A raw fragment body can still contain multiple expressions. Comments after a definition are fine.

Two uniform keys also need distinct names on the GPU. For instance, both `low-band` and `low_band` become `low_band` in GLSL. The compiler reports the collision before installing either evaluator. Rename one to `high-band` and keep the built-in names such as `u-time` and `uv` free. These errors leave the previous revision running.

### Analytic derivatives at compile time {#autodiff}

Because GLisp sees the typed Lisp IR before emitting GLSL or native CPU code, `(deriv expr x)`, `(grad expr p)`, and `(sdf-normal expr p)` differentiate scalar expressions at compile time in {file:glisp/lisp/autodiff.lisp}. Acyclic `define-shader-fn` helpers are inlined, differentiated in forward mode with shared primal subexpressions, and simplified through {file:glisp/lisp/optimize.lisp}.

Predict the derivative of $x^3 + 2\sin(x)$ at $x = 0$: it should be $3(0)^2 + 2\cos(0) = 2$, so scaling by `0.25` gives `0.5`. Check it in a private registry:

```lisp
(let ((glisp:*shaders* (make-hash-table :test #'eq))) (let ((p (glisp:compile-shader-from-string "(let ((x (.x uv))) (vec4 (* 0.25 (deriv (+ (* x x x) (* 2.0 (sin x))) x)) 0.0 0.0 1.0))" :name :ad-check))) (multiple-value-list (glisp:shader-eval-cpu p 0.0 0.5 2 1))))
```

Expect `(0.5 0.0 0.0 1.0)`. For a 3D signed-distance field, `(sdf-normal (map-scene p u-time) p)` produces an analytic surface normal in a single SDF evaluation on both GPU and CPU instead of six finite-difference taps.


## System design

### What Apply Backdrop actually shares {#apply}

The Playground calls {cmd:set-backdrop-shader} with the registered name. The command writes {setting:backdrop-shader}. In {file:generix/lisp/session-chrome.lisp}, `%sync-backdrop` looks that name up again and builds the desktop draw using the active theme. The slider list and preview clock stay in Workbench. If the desktop already uses that name, recompiling it can change the live background without another click on Apply.

The unbound {cmd:cycle-backdrop-shader} command steps through a list of presets that includes the classic canvas. It starts from the current setting. Stepping through those presets can leave a custom program behind. **CLEAR** selects the classic canvas. To put a preset back, select its original program and apply it again. A custom name might have no button. If your original program is still registered, call `(generix.session:set-backdrop-shader :my-name)` in the Listener, replacing `:my-name` with the keyword you wrote down. Check the setting again. Changing the background can save your preference immediately.

To keep a custom program across sessions, preserve the Lisp source separately. The setting stores a name. On a fresh start the preset definitions come from {file:glisp/lisp/library.lisp}.

### Where would you add a new operator?

Generix imports the compiler from {file:glisp/lisp/compiler.lisp}. The bridge in {file:generix/lisp/shader.lisp} re-exports the same functions in the `gx.shader` package and supplies theme uniforms. In the Listener, evaluate `(eq 'gx.shader:compile-shader-from-string 'glisp:compile-shader-from-string)`. The result is `T`. Try the same comparison with `gx.shader:*shaders*` and `glisp:*shaders*`. Binding either name isolates the same registry. Add the operator in glisp so both callers can use it. Rebuild the dependent system before trying the change in a running desktop.

The screensavers exercise the same CPU compiler. Before code generation, {file:glisp/lisp/optimize.lisp} folds constants, simplifies algebraic identities and swizzles, eliminates dead bindings, inlines acyclic helpers, and hoists frame-invariant (uniform-only) subexpressions with structural CSE out of the per-pixel loop. {file:glisp/lisp/cpu.lisp} lowers scalars, vectors, and matrices directly into unboxed single-floats with zero per-frame heap allocation in `glisp:render-to-sap`. On vectorizable shaders, {file:glisp/lisp/simd-x86-64.lisp} compiles 8-wide AVX2+FMA packet kernels via SBCL's `sb-simd` (guarded at runtime so older x86-64 CPUs fall back to scalar SRA) and {file:glisp/lisp/simd-arm64.lisp} provides the 4-wide ARM64 NEON packet backend. {file:glisp/lisp/workers.lisp} partitions scanlines across a persistent zero-allocation worker pool controlled by `glisp:*cpu-render-threads*`, `glisp:*cpu-use-simd*`, and `glisp:shutdown-cpu-workers`. The `:byte-offset` argument of `glisp:render-to-sap` lets a caller draw into a subrectangle of an existing buffer; the caller must provide enough space for the offset, all row padding, and the last row of pixels.

Before extending the language, give the CPU evaluator and a GLES draw through {file:glisp/lisp/egl.lisp} the same two-pixel input. Compare the channels. Then try a missing symbol and check that the old program still evaluates. This separates language changes from colour conversion and fallback errors.

### Offscreen GPU pipelines, render graphs, instancing and compute {#gpu-pipelines}

The standalone surfaceless EGL/GLES runtime in {file:glisp/c/glisp_egl.c} and {file:glisp/lisp/egl.lisp} resolves GLES 3.0, GLES 3.1, and EGL extension entrypoints dynamically so one library runs across GLES 2.0, GLES 3.0, and GLES 3.1+ drivers:

- **Batched multi-pass & float FBOs:** `glisp.egl:with-egl-batch` holds one `eglMakeCurrent` across passes. Offscreen targets support `:rgba8`, `:rgba16f`, `:rgba32f`, `:r32f`, and `:rg16f`, 1–4 MRT `:outputs`, `:mipmaps t`, double-buffered async PBO readback (`egl-readback-target-async-sap`), zero-copy DMA-BUF export (`egl-target-export-dmabuf`), and driver program binary caching (`egl-get-program-binary` / `egl-load-program-binary`). {file:glisp/lisp/graph.lisp} provides a declarative `make-render-graph` / `run-render-graph` executor for ping-pong simulations and multi-pass post-processing.
- **Unsigned integers & mixed precision:** The shader dialect supports `:uint`/`:uvec2`–`:uvec4`, bitwise operators, IEEE-754 bitcasts, `pcg-hash21`, `:clamp nil` for HDR targets, and per-uniform or per-local `:highp`/`:mediump`/`:lowp` qualifiers.
- **Instanced vertex + fragment pipelines & GLES 3.10 compute:** {file:glisp/lisp/stages.lisp} adds `glisp:define-vertex-shader` (with `:attributes`, `:varyings`, `vertex-id`, `instance-id`, and `point-size`) and `glisp:define-compute-shader` (`#version 310 es`, `:local-size`, std430 `:buffers`, `buf-ref`, `buf-len`, `barrier`, `memory-barrier-buffer`, and SSBO atomics). In `glisp/egl`, `egl-compile-pipeline`, `egl-create-mesh`, and `egl-draw-instanced` execute `glDrawArraysInstanced`; when `egl-compute-p` is true, `egl-compile-compute`, `egl-create-ssbo`, and `egl-dispatch-compute` run GPU compute passes whose SSBO handles can attach directly to `egl-create-mesh` (`:divisor 1`) for zero-copy compute-to-instanced rendering.
- **Depth for solid meshes:** `(glisp.egl:egl-target-create w h :depth t)` keeps the nearer of two surfaces. `egl-draw-instanced` then takes `:depth` (`:write` for solid things, `:test` for smoke that solid things should hide), `:cull`, `:clear-depth` and `:first-vertex`. Counter-clockwise triangles are front faces. `egl-depth-p` says whether the loaded library can do this. DEFMESH, the 3D library behind the DEF* games, draws with it.
- **Generix HAL & desktop wiring:** {file:generix/lisp/shader-hal.lisp} (`gx.shader-hal`) bridges the full `glisp/egl` API (including `with-egl-shader-batch`, `make-render-graph`, float/MRT/mipmap targets, async PBO readback, instanced pipelines, and compute SSBOs) and caches compiled driver binaries on disk in `$XDG_CACHE_HOME/generix/shaders/` (controlled by `gx.shader-hal:*egl-shader-binary-cache-p*` and cleared with `gx.shader-hal:egl-shader-clear-binary-cache`), automatically evicting stale or corrupt entries. On the standalone EGL path, animated {file:generix/lisp/ui-shader-view.lisp} widgets and {file:generix/lisp/session-chrome.lisp} desktop backdrops reuse persistent offscreen FBO targets with batched double-buffered async PBO readback, while CPU fallbacks render at full 1× resolution up to 1280 px when `gx.shader:shader-simd-p` is active. On live wlroots GLES3 compositors, {file:generix/c/hal_shader.c} adds `:uint`/`:uvec2`–`:uvec4` uniform marshaling and zero-copy DMA-BUF import (`gx.shader-hal:hal-shader-import-dmabuf`, `gx.shader-hal:hal-shader-touch-dmabuf`, and `gx.shader-hal:egl-shader-present-to-hal`) so multi-pass or compute-driven `glisp/egl` targets can scan out directly in the compositor scene graph.
- **Experimental shader-drawn desktop GPU UI (`:gpu-ui`), surface materials (`:gpu-ui-materials`), & pointer highlight (`:gpu-ui-pointer-*`):** {file:generix/lisp/gpu-ui.lisp} (`generix.gpu-ui`) records toolkit primitives (`canvas-fill-rect`, `canvas-fill-machined-bevel`, `canvas-fill-drop-shadow`, `canvas-fill-disc`, `canvas-draw-line`, `canvas-draw-text`, `canvas-draw-icon`, `canvas-blit-rgba`, `canvas-blit-bgra-canvas`, and native terminal cells in `lisp/terminal.lisp`) into a pre-allocated zero-allocation display list backed by a unified shelf-packed FreeType glyph and icon atlas. Toggle {setting:gpu-ui} live (default `NIL` for classic CPU `RGBA-CANVAS`) via **Settings → Theme → GPU Shader UI** or {cmd:toggle-gpu-ui} to hot-switch native windows and desktop chrome overlays (Front Panel, Top Bar, Tab Strips, Menus, Toasts, Subpanel Drawer, Foreign SSD Chrome, Hover Peek, and X-Ray) without restarting. On live wlroots or bare-metal KMS GLES compositors, {file:generix/c/hal_shader.c} and {file:generix/c/hal_kms_gl.c} execute the batch directly inside the compositor's own EGL context with ping-pong double buffering (`hal_shader_create_pipeline`, `hal_shader_upload_atlas`, `hal_shader_draw_ui_batch`, `hal_shader_set_ui_env`, `hal_shader_set_ui_ptr`) using GLES 3.x instanced draws or an automatic GLES 2.0 quad-VBO fallback—eliminating a second Mesa context and DMA-BUF handoff—while Pixman/mock sessions fall back to standalone `glisp/egl`. Single-pass theme-native procedural materials controlled by {setting:gpu-ui-materials} (`:off`, `:subtle`, `:rich`, or `:insane`; defaults `:off` under `--minimal` while honoring explicit opt-in) scale from restrained archival cotton-paper grain and gentle brushed metal (`:subtle`), to clearly tactile laid cotton paper with pointer grazing light on Chroma Lithograph and brushed anodized metal with specular pointer catch-light on Motif (`:rich`), up to full demoscene liquid-metal Fresnel iridescence, foil-stamped paper, and monochrome CRT/LCD scanline backlight bloom (`:insane`). Pointer catch-light highlighting is independently configurable via `:gpu-ui-pointer-style` (`:auto`, `:off`, `:white`, `:warm`, `:prismatic`), `:gpu-ui-pointer-diameter` (`60..720` px), and `:gpu-ui-pointer-intensity` (`0..200%`) so hover spotlights can be tuned or disabled without affecting surface grain; compositor window layout springs (`engine-step-window-springs`), `ui-tab-view` indicator glides, and subpanel/overlay reveals step at 120 Hz via `generix.motion` and settle to 0 B idle allocation. Under `--minimal`, the pipeline automatically switches to a compact 512×512 atlas and a branch-minimal flat fragment shader when materials and pointer highlight are `:off`. Verify with `make test-gpu-ui` ({file:generix/tests/test-gpu-ui.lisp}).
- **KMS display emulation** runs on each output after window composition. Native text, terminals and bridged clients share its effect. Try [[settings#display-lab|different settings on two displays]] with a CRT filter on one and **Off** on the other.

### Follow one display through a frame {#output-filter}

{file:generix/lisp/display-emulation.lisp} maps CRT, LCD, dot matrix, plasma, VFD and e-ink presets to the shader parameters. {setting:display-quality} selects a light single pass, a richer pass with curvature, convergence and bloom, or Ultra with blur and a bounded persistence tail. Off bypasses the postprocessing framebuffer.

The shared entry point in {file:generix/c/hal.h} is `hal_set_display_filter`. The optional `hal_set_output_display_filter` takes an output handle. A null configuration follows the shared default. An explicit configuration with family zero keeps this display off even when the default changes. {file:generix/lisp/display-profiles.lisp} resolves the saved identity again when the output list changes.

{file:generix/c/hal_kms_priv.h} holds each override beside its output. {file:generix/c/hal_kms.c} and {file:generix/c/hal_kms_gl.c} use the same effective parameters to place the pointer and render the picture. The original side of an A/B split keeps its original pointer coordinates. A filter edit discards the affected output's temporal history. {file:generix/tests/test-display-profiles.lisp} compares the captures of both heads after a single edit.

When reading back a standalone offscreen target, pass the exact width and height used at creation to `egl-readback-target-octets`. In the updated wrapper a 16 by 16 target requested as 16 by 17 returns `NIL`. The Lisp caller owns the output vector, while the native renderer knows how many rows it will write. The wrapper checks both dimensions under the context lock before allocating the vector.

## See also

[[editor]] · [[settings]] · [[ui-toolkit]] · [[architecture]]
