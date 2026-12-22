---
id: pixels
title: "What color is an invisible pixel?"
label: "Image Viewer"
precis: "Find a one-pixel flaw, read its neighbors and recover a color hidden by transparency."
type: task
reader: both
status: draft
part: apps
order: 45
covers:
  - cmd:inspect-motif-ramp
  - presentation:generix-image
  - sym:copy-clipboard-text
  - file:generix/lisp/hal-abi.lisp
  - app:image-viewer
  - cmd:open-image-viewer
  - cmd:copy-swatch-hex
  - cmd:splice-swatch-color
  - presentation:color-swatch
  - sym:view-image
  - sym:make-generix-image
  - sym:viewport-screen-to-image
  - sym:viewer-record-swatch
  - sym:vp-draw-loupe
  - file:generix/apps/image-studio/image-viewer.lisp
  - file:generix/apps/image-studio/presentations.lisp
  - file:generix/lisp/ui-widgets.lisp
  - file:generix/lisp/image-codec.lisp
requires: []
verified: "2026-12-22 generix@2cc42c5"
---

# What color is an invisible pixel?

You're checking a tiny icon. One coral pixel sticks out into a field of turquoise. Further down, the icon fades into a checkerboard. Did the artist erase the colors there? Can you tell from a screenshot?

Let's make a specimen with a known answer. You'll be able to tell which of three views to trust when the same pixel looks different in all three.

## Find the stray pixel {#tip}

Open the Listener with {key:open-listener}. Paste this as one line and click **Eval**. It builds a 24 × 18 image in memory and opens {app:image-viewer}. The image has no file, so an empty **Directory Images** column and **File 0 / 0** are expected.

```lisp
(generix.image-studio:view-image (generix.image:make-generix-image 24 18 (loop for i below 432 append (append (if (or (< (mod i 24) 12) (= i 228)) '(240 96 72) '(32 192 192)) (list (nth (floor i 144) '(255 128 0))))) :name "Two inks"))
```

Give the viewer a wide window. If the Listener is taking half the space, you can close that spare Listener or enlarge the viewer. Look for **Two inks** on the right. Opening {cmd:open-image-viewer} without an image gives you an empty viewer. Use the window with the specimen.

1. Click **1:1**. The picture shrinks to the size of a small icon. **Grid ON** can stay lit even when you see no lines. The lines appear at six times magnification.
2. Click **8x**, then **+** twice. Expect **1800%**. With **Mode: Pan** showing, drag the picture to put the color boundary in a comfortable spot. Move the pointer back over the middle band.
3. Look in the upper right of the viewing area. The white square at the center of the 9 × 9 loupe marks the pixel under the pointer. Ease along the boundary until you see coral projecting one cell into the turquoise. Its coordinates are `(12,9)`. The first pixel at the top left is `(0,0)`.
4. Move one cell right. The loupe should say `(13,9)` and `#20C0C0`. Toggle **Grid ON** off to see how the checkerboard affects this band. Toggle the grid back on.

If the loupe disappears, check **Loupe ON**, move onto a colored cell and give the middle pane more space. The loupe needs a viewport wider than 122 and taller than 150 logical units. **Fit** recenters the picture after a long drag. If you lose the tip, repeat the zoom steps.

## Keep three samples {#bands}

With the viewer focused, press `e` once to switch from **Mode: Pan** to **Mode: Pick**. Left-click the centers of three cells in column 13, working down the picture. Check the **A** reading under **Pixel Loupe & Swatch** each time. A stands for alpha, the amount of coverage. Zero leaves the background fully visible.

```text
Pixel      Stored RGB    A      Lisp integer
(13,3)     #20C0C0       255    #xFF20C0C0
(13,9)     #20C0C0       128    #x8020C0C0
(13,15)    #20C0C0         0    #x0020C0C0
```

The bottom band looks empty. Move across it from right to left. Watch the big chip turn coral even though the checkerboard continues uninterrupted. The viewer can recover the hidden color because you handed it the original pixels. A screenshot of this pane would record the checkerboard.

Click the coral tip as a fourth sample. In **Picked Swatches** the newest row comes first. Click the row for `(13,9)` to recover its alpha. Move the pointer from the history directly to the swatch buttons. Crossing the picture can replace the chip with a fresh hover reading.

Picked colors also appear in the [[presentations#shelf|Object Shelf]] while Recent is active. **Copy #HEX** keeps a single color entry there, including its alpha. The clipboard gets the six-digit form. [[clipboard#history|Pausing history]] leaves the viewer’s own picks available. Press {key:open-object-shelf}, type `#20C0C0` and choose **Inspect** on a match. Two colors with the same hex digits can have different alpha values. Check the channels before you pin one.

**Copy #HEX** gives the same six digits for all three turquoise samples. It replaces the clipboard contents. **Copied** means the desktop accepted the full string. If you see **Copy failed**, the readout still gives you the value to type by hand. For a comparison that preserves alpha, read the eight digits next to `#x`. **Splice #x** appends a reference like `(%obj 1)` to the Listener input. The number inside the parentheses is a lookup key for the eight-digit color value. Save any unfinished input before trying it. The toolbar's **Splice** acts on the whole {presentation:generix-image}. Try **Inspect** beside it. Look for the 24 × 18 dimensions and 1,728 bytes of pixel data, four per pixel.

To sample while panning, switch back with `e` and right-click a cell. Try the empty margin beside the image too. Neither a right click nor a left click in Pick mode adds a row there. Inside the transparent band both can pick a color. Watch for coordinates in the loupe to tell the difference.

Close the specimen with {key:close-window} while the viewer is focused. The picks belong to that window. Nothing in the exercise requires saving an image.

## Under the hood

### Reconstruct the address {#address}

In the first expression, `i` counts pixels from zero across each row. The first 12 columns use `(240 96 72)`. There's one extra coral pixel at index 228. Divide by 24. The quotient gives row 9, the remainder gives column 12. Every 144 pixels the expression changes alpha. That's six complete rows.

{sym:make-generix-image} expects four bytes per pixel in red, green, blue, alpha order. It checks for exactly 1,728 bytes here. Our tip starts at byte 912. What would move it down one row without changing any colors? Change `228` to `252` and evaluate the opening expression again. You get a second window. The new tip should read `(12,10)` and `#x80F06048`. Add another 48 to the index and the tip disappears into the transparent band. Try finding it by the chip alone.

Now work backwards from a mouse position. The offline experiment in `tests/pixels.lisp` gives the real viewer a 320 × 224 viewport starting at (20, 10) in window content coordinates. At 8x the image occupies 192 × 144 units. Centering leaves 64 units on either side and 40 above and below. Its top left lands at (84, 50).

For the point (192, 126), subtract that origin, divide by 8 and round down. You land on (13, 9). Drag the picture 16 units right and 8 up, then return the pointer to the original point. Predict the new reading before trying this in the Listener.

```lisp
(list (floor (- 192 (+ 84 16)) 8) (floor (- 126 (- 50 8)) 8))
```

Expect `(11 10)`, back on coral. The test sends the press, captured motion and release to the widget, then checks the hover channels. Trace {sym:viewport-screen-to-image} in {file:generix/lisp/ui-widgets.lisp}. It returns a validity flag **and** coordinates clamped to the image. At x = 83 before the drag, the flag is false and the column is zero. A click here used to produce a plausible pick at column zero. The left eyedropper now consumes the press and returns before reading the clamped pixel. Right-click checks for a valid hover first. Drag a crop beyond the edge in Screenshot Studio and you'll find the other use for that zero. The crop can extend to the first column and stop there.

### Compare the three colors {#paint}

Focus on the half-covered turquoise. In {file:generix/lisp/image-codec.lisp} the image supplies `32 192 192 128` through {sym:image-pixel-rgba}. Follow those numbers into the two painters.

- {sym:vp-blit-image} samples the nearest source pixels and blends them against alternating gray squares. In the test's 8x view the background at (13, 9) has 46 in each channel. The painted result is `#277777`.
- {sym:vp-draw-loupe} samples a neighborhood extending four source pixels each way. It blends translucent cells against a uniform gray of 48. The opaque chip below the loupe and the big chip on the right both show the stored RGB, `#20C0C0`.

Reproduce the main view's red channel with `(ash (+ (* 32 128) (* 46 127) 127) -8)`. The answer is 39, hexadecimal 27. The last shift divides by 256 and discards the remainder. The test reads the actual painted word from a private canvas before the grid and highlight are drawn. At the same column in the zero-alpha band it reads `#2E2E2E`. That explains why a screen sampler and the viewer can give different answers even when both land squarely inside a cell.

## System design

### Which value should cross the boundary? {#handoff}

Suppose you want to reuse the middle band's turquoise as a translucent line in another Generix app. The history holds a {presentation:color-swatch}. Ask that object for its three representations in the Listener.

```lisp
(let ((s (generix.image-studio:make-color-swatch 32 192 192 128))) (format nil "~A  #x~8,'0X  #x~8,'0X" (generix.image-studio:swatch-hex s) (generix.image-studio:swatch-argb32 s) (generix.image-studio:swatch-rgba32 s)))
```

Expect `#20C0C0  #x8020C0C0  #x20C0C080`. {cmd:copy-swatch-hex} discards alpha. {cmd:splice-swatch-color} puts alpha first. Canvas drawing takes RGBA with alpha last. Passing the spliced integer straight to an RGBA painter would change the red channel to 128 and the alpha to 192. Choose the conversion at the call site where you know what the receiving tool expects. **Motif Ramp** runs {cmd:inspect-motif-ramp}, a worked example in {file:generix/apps/image-studio/presentations.lisp}. It takes RGBA.

### Who should remember a pick?

In {file:generix/apps/image-studio/image-viewer.lisp}, {sym:view-image} opens the standalone viewer. Motion updates one reusable hover object. {sym:viewer-record-swatch} makes a fresh object on each pick and retains the last 24. If history saved references to the hover object, the entire comparison would change when you moved the pointer. If you step to a different file, the history survives and its rows carry coordinates without a source filename. Use separate windows when provenance matters.

The embedded {sym:make-image-viewer-panel} shares the viewport but wires a pick directly to clipboard copying. The same margin click that once added an unexpected history row in one window could overwrite your clipboard in another. Checking the position in the shared viewport protects both callers. Deciding how many old samples to keep still belongs to the standalone viewer.

There is a second boundary after a valid pick. Follow `copy-text-to-clipboard` in {file:generix/apps/image-studio/presentations.lisp}. It delegates to {sym:copy-clipboard-text} in {file:generix/lisp/hal-abi.lisp}. The same check now serves Handbook examples and the [[transfer|pull command]] in Epoch. The C backends return the number of UTF-8 bytes accepted. The Lisp framebuffer returns the stored string. What would a test for a true value alone tell you in Lisp? Even −1 and zero count as true.

The chapter test gives the viewer a private backend that accepts six bytes of `#20C0C0`. The hash sign makes seven, so the status must say **Copy failed**. Change the answer to seven and the same action succeeds. That still leaves the receiving application's paste behavior to check separately.

## See also

- [[lispcalc|Measure without losing precision]]
- [[diffusion-studio#keep|Keep a generated image for comparison]]
