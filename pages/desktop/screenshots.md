---
id: screenshots
title: "Capture the part that matters"
label: "Screenshots"
precis: "Freeze a frame, mark a split and check which version ends up in the PNG."
type: task
reader: both
status: draft
part: desktop
order: 100
covers:
  - presentation:generix-screenshot
  - presentation:screenshot-selection
  - cmd:open-screenshot-studio
  - cmd:capture-active-window
  - cmd:capture-full-screen
  - key:open-meta-run
  - cmd:capture-region
  - cmd:screenshot-region-overlay
  - cmd:screenshot-active-window
  - cmd:screenshot-full-screen
  - app:screenshot-studio
  - sym:capture-compositor-rgba
  - sym:capture-active-window-direct
  - sym:capture-window-screenshot
  - sym:screenshot-pixel-rect
  - sym:copy-image-png-to-clipboard
  - sym:save-screenshot-png
  - sym:write-screenshot-png
  - file:generix/lisp/screenshot-overlay.lisp
  - file:generix/apps/image-studio/screenshot-studio.lisp
verified: "2026-12-18 generix@83b63cc"
---

# Capture the part that matters

Suppose the gap between two tiles looks too wide. To show someone what happened, include both edges and a little of the content on either side. You can leave most of the desktop out of the picture.

**A successful capture can replace the clipboard.** Put anything you need to keep somewhere safe first. For practice use two harmless windows like the ones in [[windows]]. Check for sensitive text, including notifications, before you release the mouse.

## Take a practice shot {#region}

1. Press {key:screenshot-region-overlay}. Look for **SCREENSHOT REGION** and a crosshair over a dimmed, frozen desktop. Start dragging with the left button. While still holding it, press Escape. Release the button. You've cancelled before copying.
2. Open the overlay again. Drag across the gap, watching the dimensions beside the rectangle. Either direction works. Release to commit. If the crosshair returns, try a larger rectangle. Both dimensions must reach four logical pixels.
3. Look for **Copied ✓**. If you see **Copy failed · Retry**, click that message to try again or choose **Save** to keep the image. The default destination is `~/Pictures/Screenshots/`. Look for **Screenshot Saved** and the timestamped filename. If the name is taken, the new file gets a suffix such as `-1.png`.
4. After a successful copy, press Return or Escape to dismiss the controls and paste the PNG into a local image editor to verify the contents. At this point Escape leaves the copy in place.

**Switchyard** requests publication of an artifact. **Agent** saves the capture and presents it to the active agent. Leave both alone for a local capture.

## Put an arrow on it {#annotate}

Make another selection. Choose **Annotate in Studio** to open {app:screenshot-studio} with the original region. If you want to trim the shot, choose **Crop**, drag a rectangle and choose **Apply**. Then choose **Arrow** and drag on the image. Try **Undo** and redraw it.

Choose **Save PNG**. Check the path in the status line and open that file to verify the arrow. The clipboard still holds the earlier, unmarked capture. **Copy Path** puts the filename on the clipboard as text. Save again after edits before copying the path or sharing a file, since Studio can reuse an existing saved path.

In Studio, **Inspect** shows the shot's capture mode and source. **Splice** puts an object reference in the Listener. To check the saved pixels including the arrow, [[files#image|reopen the PNG in the Browser]].

## Skip the drag {#direct}

- {key:screenshot-active-window} runs {cmd:screenshot-active-window}. It crops a picture of the desktop to the focused window's rectangle. Anything covering the window can appear. **With no focused window it captures the whole output.**
- {key:screenshot-full-screen} runs {cmd:screenshot-full-screen}. It captures the focused output. If you have two displays, move focus to a window on the display you want and check the picture before sharing.

Both commands try to copy immediately. Even if you see **Clipboard copy failed**, you can click the notification within five seconds to open the image in Studio and save it. If you miss it, take another shot. Pasting after a failed copy could give you an older picture.

### Start inside Studio

If you want to crop before copying, use {key:open-meta-run} and type `>capture-region`. The command {cmd:capture-region} takes the whole output into Studio with Crop selected. Drag and apply the crop there. Check the bounds before saving. The Studio commands {cmd:capture-full-screen} and {cmd:capture-active-window} also start with an image on successful capture, with the same whole-output fallback for a missing focused window. To open an empty Studio use {cmd:open-screenshot-studio}.

## Under the hood

### Trace one drag {#pixels}

{sym:screenshot-overlay-open} takes a copy of a frame through {sym:capture-compositor-rgba}. Motion updates the selection against that frozen array. The crosshair and measurements are drawn later, so they stay out of the result.

For a small example, imagine a logical area 80 by 64 backed by a 160 by 128 image. Drag backwards from `(20,15)` to `(8,9)`. The displayed rectangle starts at `(8,9)` and measures 12 by 6. {sym:%finalize-region-selection} scales it into the captured image. The first source pixel is `(16,18)` and the PNG is 24 by 12. With four bytes per pixel the first red byte comes from offset `4 × (18 × 160 + 16) = 11584`.

The {presentation:screenshot-selection} holds both a {presentation:generix-screenshot} and encoded PNG bytes. {sym:copy-png-to-clipboard} offers the bytes as `image/png`. {sym:open-selection-in-studio} passes along the object. {sym:save-screenshot-png} bakes annotations into a new encoding. That separation explains why the arrow shows up in the file while a paste can still give you the original.

Try two quick saves, first from the overlay and then from Studio. Both may ask for the same timestamp. {sym:write-screenshot-png} opens a new file only if the name is free. If it is taken, the writer tries the next suffix using the same encoded bytes. A Lisp caller that supplies an explicit `:path` can still replace that file.

The first result from {sym:copy-image-png-to-clipboard} is a PNG you can still save. The second tells you whether the backend accepted **all** its bytes. A short count or an error leaves the success flag off. The wlroots implementation in {file:generix/c/hal_wlroots.c|hal_wlroots.c} rejects a PNG larger than 32 MiB. An accepted PNG replaces the earlier text selection. A program that has already started a paste can finish reading the earlier selection. Follow [[clipboard#slow|the slow reader experiment]] to see both results at once.

## System design

### When is a capture trustworthy? {#readback}

The window manager knows where a window lives. The capture backend has pixels from an output. Those two pieces of information must refer to the same output at the same scale.

Imagine the second monitor begins at desktop x = −800. A window starts at x = −750 and is 300 logical pixels wide. Its local left edge is 50. At twice the density you want pixels 100 through 699. Applying −750 to the primary monitor, or cropping only 300 physical pixels, would each give you the wrong image.

{sym:capture-active-window-direct} uses {sym:capture-window-screenshot} to select the window's own output. {sym:default-capture-rgba} reads that requested output. The capture path puts the pixels upright, subtracts the output origin from the window coordinates and uses {sym:screenshot-pixel-rect} to scale and clip **both edges**. The region overlay, Studio and the desktop agent tools use the same coordinate rules.

In the Generix test `tests/test-multimon.lisp`, two headless wlroots outputs have distinguishable contents. The check looks for pixels from the intended window after rotation and reflection. Checking only the title or PNG dimensions would let a picture of the wrong desktop through.

There's one further trap for automated checks. If neither the capture hook nor backend returns a complete frame, the overlay capture helper can synthesize a grid on a themed background. A valid PNG proves the encoder worked. To verify a rendering fix, check a recognizable feature in the picture, such as the two tile edges and the gap you set out to measure.

## See also

[[windows]] · [[presentations]] · [[files]]
