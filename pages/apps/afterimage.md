---
id: afterimage
title: "Make the kick open a ring"
label: "Afterimage"
precis: "Shape a pulse, connect it to a GLisp uniform and keep the picture running while you edit."
part: apps
order: 51
type: task
reader: both
status: draft
covers:
  - app:afterimage
  - cmd:open-afterimage
  - sym:corona-graph
  - sym:compile-graph
  - sym:process-block
  - sym:signal-value
  - sym:running-graph
  - sym:find-signal
  - sym:signal-nodes
  - sym:afterimage-package-self-check
  - file:generix/apps/afterimage/signals.lisp
  - file:generix/apps/afterimage/audio.lisp
  - file:generix/apps/afterimage/patch.lisp
  - file:generix/apps/afterimage/afterimage.lisp
  - file:generix/tests/test-afterimage.lisp
requires: []
verified: "2026-12-22 generix@d5879f9"
---

# Make the kick open a ring

Choose **Applications → Afterimage** or press {key:open-meta-run} and run {cmd:open-afterimage}. The picture starts moving on a silent drum loop at 108 beats per minute. You can use {app:afterimage} without a music player.

## Change the shape while the beat continues

1. Watch **Kick** and **Punch** in **Signals**. They jump together. Kick falls quickly while Punch lingers. The radius of the ring follows Punch.
2. Click **GLisp**. Change `(petals 5.0)` to `(petals 8.0)` and press **Ctrl+Enter**. Count the lobes while the ring is open. Try leaving out a closing parenthesis and compiling again. The message at the bottom tells you what went wrong. The last working picture keeps playing. Restore the parenthesis before continuing.
3. Switch to **Patch**. Find `(:envelope :punch :kick 0.004 0.36)`. The last two numbers are attack and release in seconds. Change `0.36` to `0.08`, compile, then return to **Signals**. The ring should close more quickly.
4. In the **radius** row, cycle the **Signal** button to **Wave**. Right-click cycles backwards. Watch the radius breathe slowly across several kicks. **Base** sets its resting size. **Depth** determines how far the signal moves it. Try dragging Depth left of centre to make the ring contract. **Live** shows the value the shader receives. Select **Manual** to use Base alone.
5. Enter a new name such as `Eight` beside **Patch** at the top and click **Save**. Save compiles both editors first. It replaces the file with that name. **Factory** restores the five-lobed Corona. Cycle the saved-name button beside Save to **Eight** and press **Load** to bring back your edit. Save first if you want to keep the current draft. Loading, restoring the factory patch and closing the window discard unsaved edits.

## Follow music in Firefox

Play a song in Firefox, then select **Firefox**. The monitor prefers a running Firefox output labelled YouTube Music. It leaves playback and volume alone. When the player creates a new stream, click **Firefox** again to reconnect.

**Output mix** follows everything on the default playback sink, including other applications. **Loop** switches back to the silent reference. **Pause / Run** stops or restarts analysis and animation in this window. It leaves the player running. Close the window to release the monitor.

## Under the hood

### Predict which signal wins

Try adding `(:mix :motion :punch :wave 0.25)` before the last closing parenthesis of the Patch list. Compile, then select **Motion** for **radius**. Predict what happens when the last number becomes `1.0`. The output is now entirely Wave. Restore `0.25` to use three parts Punch and one part Wave.

Each entry names an operation, a new keyword and its inputs or numbers. Inputs must come earlier in the list. A patch can hold up to 64 entries. Before removing a signal, disconnect any uniform that uses it.

| Form | Output |
| --- | --- |
| `(:audio :in)` | Stereo input to the FFT |
| `(:fft :bins :in)` | Power spectrum for both channels |
| `(:band :low :bins 35 190 3.0)` | Level from 35 Hz up to 190 Hz, multiplied by 3 and capped at 1 |
| `(:onset :hit :low 0.08 4.6)` | Pulse when the level rises above its moving average by more than 0.08, with gain 4.6 |
| `(:envelope :tail :hit 0.004 0.36)` | Separate attack and release times in seconds |
| `(:smooth :slow :low 0.2)` | The same time constant in both directions |
| `(:sine :lfo 0.14)` | Oscillator from 0 to 1 at 0.14 Hz |
| `(:constant :one 1.0)` | Fixed value |
| `(:scale :small :lfo 0.66 0.06)` | Multiply by 0.66 and add 0.06 |
| `(:offset :shift :small -0.1)` | Add a signed offset |
| `(:clamp :limit :shift 0.0 1.0)` | Restrict a value to a range |
| `(:mix :both :tail :limit 0.5)` | Interpolate between two signals |

Run this in the Listener. Predict which signal moves even when all 512 input pairs are silent.

```lisp
(let ((g (generix.afterimage:compile-graph (generix.afterimage:corona-graph)))
      (b (make-array 1024 :element-type 'single-float :initial-element 0f0)))
  (dotimes (i 10) (generix.afterimage:process-block g b))
  (list (generix.afterimage:signal-value g :kick)
        (generix.afterimage:signal-value g :wave)))
```

Expect zero for Kick and a little over 0.54 for Wave. {sym:compile-graph} links a fresh set of processors. With a live application object, use {sym:running-graph} and {sym:find-signal} to inspect the actual oscillator. Leave stepping the live graph to its audio reader.

## System design

### Catch a hit between pictures

The reader processes 512 stereo frames at 48 kHz per call to {sym:process-block}. It advances about 94 times per second. Each FFT uses the latest 2,048 frames with a Hann window. Combining channel powers lets a bass note survive even when the channels have opposite polarity. Kick measures a sudden increase in bass. A sharp bass guitar attack can also trigger it.

The display copies completed signal values and about two seconds of history under a lock. It releases the lock before painting. A slow shader can miss pictures while the envelope continues to follow every block.

GLisp float uniforms become rows. The application clamps the sum of Base and the scaled signal to the uniform limits. A sampler named `feedback` receives the preceding picture, starting with black. Recompiling only the shader preserves the oscillator and envelope state. A changed signal graph starts with fresh state.

The patch reader accepts data and disables read-time evaluation. Named patches live under `generix/afterimage/` in the XDG configuration directory. They contain the linked graph's source forms, shader source and control settings. Captured audio and the selected monitor stay out of the file.

## See also

[[lispamp]]
