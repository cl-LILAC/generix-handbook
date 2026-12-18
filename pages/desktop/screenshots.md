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
  - cmd:screenshot-region-overlay
  - cmd:screenshot-active-window
  - cmd:screenshot-full-screen
  - app:screenshot-studio
  - sym:capture-compositor-rgba
  - sym:capture-active-window-direct
  - sym:save-screenshot-png
  - file:generix/lisp/screenshot-overlay.lisp
  - file:generix/apps/image-studio/screenshot-studio.lisp
verified: "2026-12-17 generix@12362c3"
---

# Capture the part that matters

Suppose the gap between two tiles looks too wide. To show someone what happened, include both edges and a little of the content on either side. You can leave most of the desktop out of the picture.

**Completing a capture takes over the clipboard.** Put anything you need to keep somewhere safe first. For practice use two harmless windows like the ones in [[windows]]. Check for sensitive text, including notifications, before you release the mouse.

## Take a practice shot {#region}

1. Press {key:screenshot-region-overlay}. Look for **SCREENSHOT REGION** and a crosshair over a dimmed, frozen desktop. Start dragging with the left button. While still holding it, press Escape. Release the button. You've cancelled before copying.
2. Open the overlay again. Drag across the gap, watching the dimensions beside the rectangle. Either direction works. Release to commit. If the crosshair returns, try a larger rectangle. Both dimensions must reach four logical pixels.
3. Look for **Copied ✓**. Press Return or Escape to dismiss the controls and paste the PNG into a local image editor to verify the contents before sharing. At this point Escape leaves the copy in place. For a file as well, choose **Save** before dismissing. The default destination is `~/Pictures/Screenshots/`. Look for **Screenshot Saved** and the timestamped filename. If you save twice in the same second the names can collide.

**Switchyard** requests publication of an artifact. **Agent** saves the capture and presents it to the active agent. Leave both alone for a local capture.

## Put an arrow on it {#annotate}

Make another selection. Choose **Annotate in Studio** to open {app:screenshot-studio} with the original region. If you want to trim the shot, choose **Crop**, drag a rectangle and choose **Apply**. Then choose **Arrow** and drag on the image. Try **Undo** and redraw it.

Choose **Save PNG**. Check the path in the status line and open that file to verify the arrow. The clipboard still holds the earlier, unmarked capture. **Copy Path** puts the filename on the clipboard as text. Save again after edits before copying the path or sharing a file, since Studio can reuse an existing saved path.

## Skip the drag {#direct}

- {key:screenshot-active-window} runs {cmd:screenshot-active-window}. It crops a picture of the desktop to the focused window's rectangle. Anything covering the window can appear. **With no focused window it captures the whole output.**
- {key:screenshot-full-screen} runs {cmd:screenshot-full-screen}. Expect a single output. On a multi-monitor desktop, check which display you got before sharing.

Both commands attempt to copy immediately. Click the notification marked **Click to Annotate** within five seconds to open the captured image in Studio. If you miss it, try a local paste to see what made it to the clipboard.

## Under the hood

### Trace one drag {#pixels}

{sym:screenshot-overlay-open} takes a copy of a frame through {sym:capture-compositor-rgba}. Motion updates the selection against that frozen array. The crosshair and measurements are drawn later, so they stay out of the result.

For a small example, imagine a logical area 80 by 64 backed by a 160 by 128 image. Drag backwards from `(20,15)` to `(8,9)`. The displayed rectangle starts at `(8,9)` and measures 12 by 6. {sym:%finalize-region-selection} scales it into the captured image. The first source pixel is `(16,18)` and the PNG is 24 by 12. With four bytes per pixel the first red byte comes from offset `4 × (18 × 160 + 16) = 11584`.

The selection holds both a screenshot object and encoded PNG bytes. {sym:copy-png-to-clipboard} offers the bytes as `image/png`. {sym:open-selection-in-studio} passes along the object. {sym:save-screenshot-png} bakes annotations into a new encoding. That separation explains why the arrow shows up in the file while a paste can still give you the original.

A **Copied** indicator tells you the desktop tried. The Lisp wrapper ignores the backend return code. The wlroots implementation in {file:generix/c/hal_wlroots.c|hal_wlroots.c} rejects a PNG larger than 32 MiB. You could paste an older image. Use **Save** or crop a smaller area if the paste looks wrong.

## System design

### When is a capture trustworthy? {#readback}

The window manager knows where a window lives. The capture backend has pixels from an output. Those two pieces of information must refer to the same output at the same scale.

At this revision the default {sym:default-capture-rgba} reads the engine's primary output. The overlay can take its logical bounds from the focused output. {sym:capture-active-window-direct} subtracts the window's output origin and uses the resulting coordinates directly for cropping. On a second monitor or a scaled display, a plausible window title can accompany the wrong pixels. Move the subject to the primary output and select a region there if the crop looks wrong.

There's one further trap for automated checks. If neither the capture hook nor backend returns a complete frame, the overlay capture helper can synthesize a grid on a themed background. A valid PNG proves the encoder worked. To verify a rendering fix, check a recognizable feature in the picture, such as the two tile edges and the gap you set out to measure.

## See also

[[windows]] · [[presentations]] · [[files]]
