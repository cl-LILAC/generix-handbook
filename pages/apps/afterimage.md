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
  - sym:define-visual-module
  - sym:instrument-library
  - sym:instrument-snapshot
  - sym:open-instrument-editor
  - sym:instrument-editor-valid-p
  - sym:instrument-editor-targets
  - sym:instrument-editor-canvas
  - sym:reveal-instrument-editor
  - sym:detach-instrument-editor
  - sym:live-targets
  - sym:live-target-valid-p
  - sym:live-target-level
  - sym:drive-live-target
  - sym:release-live-target
  - sym:reveal-live-target
  - sym:post-event
  - sym:send-image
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
  - file:generix/apps/afterimage/cables.lisp
  - file:generix/apps/afterimage/library.lisp
  - file:generix/apps/afterimage/pictures.lisp
  - file:generix/apps/afterimage/palette.lisp
  - file:generix/apps/afterimage/instruments.lisp
  - file:generix/apps/afterimage/subpatch.lisp
  - file:generix/apps/afterimage/score.lisp
  - file:generix/apps/afterimage/perform.lisp
  - file:generix/apps/afterimage/projector.lisp
  - file:generix/apps/afterimage/record.lisp
  - file:generix/apps/afterimage/deck.lisp
  - file:generix/apps/afterimage/events.lisp
  - file:generix/apps/afterimage/media.lisp
  - file:generix/apps/afterimage/desktop.lisp
  - file:generix/apps/afterimage/connections.lisp
  - file:generix/tests/test-afterimage.lisp
requires: []
verified: "2026-12-23 generix@22aecad"
---

# Make the kick open a ring

Choose **Applications → Afterimage** or press {key:open-meta-run} and run {cmd:open-afterimage}. The picture starts moving on a silent drum loop at 108 beats per minute. You can use {app:afterimage} without a music player.

## Make a picture with four clicks

Click **New**. If you have unsaved changes, save them or click **New** again to discard them. Only Output remains on the canvas. Choose **Modules** and use **Find** for each of these cards.

1. Click **Plasma**. Its square output goes straight to **Output**.
2. Click **Kaleidoscope**. The folds now move with the plasma.
3. Click **Particles**. The stars take over the screen. The first branch stays on the canvas.
4. Click **Screen**. Follow the two cables. The folded picture enters A and the particles enter B. Open **Controls** and move **amount** to fade the stars.

Click **Kaleido1**. The knobs now belong to the kaleidoscope. Select **Show** to send that branch to Output by itself. Click **Screen1** and **Show** to restore the mix. Try connecting a **Sine** signal to **amount**. Round sockets carry signals and square sockets carry pictures. You can click an image input twice to unplug it. An unplugged input supplies a dark background.

Select a picture before adding an effect to insert it on that branch. Remove an effect to reconnect what fed it. **Arrange** lines up the branches. In **Modules**, cycle **All modules** to narrow the search to generators, transforms, effects, blends or signals. Hover over a picture card to animate that example on a GPU. The cards use a sample picture so you can compare effects before committing.

### Take a picture apart

Open **Cathedral** in the gallery. Select **Prism** and choose **Edit GLisp**. The expression `(input (+ q (vec2 0.2 0.3) offset))` looks up the upstream picture at a folded coordinate. Change `0.2` to `0.6` and press **Ctrl+Enter**. Only this branch changes. A second picture can be sampled with `(layer uv)`. Adding a float uniform creates a knob and a signal socket. Compile or undo text edits before switching the editor to another picture.

Try **Glasshouse** for a kick-driven bloom, **Parallax** for a two-layer tunnel and **Solarwind** for a trail made from the previous frame. Select **Factory** to return to Corona.


## Turn a saved picture into an instrument

1. Open **Reflections** in **Patches**. It mixes two instruments through Screen and sends the result into Feedback. Double-click **Iris** or select it and press Enter. Follow the path at the top of the window. You are inside a copy of Corona.
2. In **GLisp**, change `(petals 5.0)` to `(petals 9.0)`. Press **Ctrl+Enter**, then **Up**. Only Iris has nine petals. Undo on the canvas rolls back the entire visit. To return without applying an edit, choose **Discard inside** and confirm with a second click.
3. Click Iris, then **Controls**. Pick **radius** beside **Knob**. Type `Size` beside it and click **Label**. Size is the same control with a new name. **Hide** takes it off the front of the instrument. **Expose** brings it back. Unplug a control before hiding it.
4. Save the patch under a new name. Click **New**, then **Parts**. Drag the saved patch onto the canvas twice. Each copy follows the same audio input with its own oscillators, envelopes and knobs. The first four controls of a new part are exposed. Choose more in **Controls** if needed.

Saving from inside a part applies your edits up to the outermost level and writes the entire patch under the name at the top. It leaves the original part file alone. Changing or moving that file later leaves both copies intact.

### Make a two-input effect

Open **Reflections** again. Select **Light** (Screen) and Shift-click **Echo** (Feedback). Click **Group** above the canvas. The two image cables now enter a single module. Double-click it to see Screen and Feedback connected to two input pictures. While you work inside, each input uses the outer control values from the moment you opened the part. Press **Backspace** on the canvas to go up.

A group can receive two outside pictures and must have one picture leaving it. Blend two outputs first if needed. Select **Output** and click **Group** to wrap the entire patch, signals included.

### Make a loop

Open **Loopback**. Click **Mod** to reveal signal parameter sockets. **Spin** feeds **Past**, a Delay. Past changes the rate of Spin. Select Spin, lower **Depth** towards zero and watch its wave become regular. Drag to the other side of zero to reverse the modulation. Double-click the rate socket to recover the hand setting.

**Feedback** mixes a new picture with a rotated, scaled copy of the preceding output. Reduce **decay** for a shorter trail. **Previous** gives you the preceding output alone. Try sending Previous through a transform and into one side of a blend. **Clear** resets picture history to black. All parts in the patch see the same previous output.

## Patch the ring by hand

1. In **Cables**, follow the line from **Kick** to **Punch** and then to **radius** on the GLisp module. Kick catches the hit. Punch holds the ring open after the hit.
2. Drag the right socket of **Wave** to **radius**. The ring now breathes slowly across several beats. The **Signal** button below the picture changes to **Wave** as well.
3. Click **radius** twice to unplug it. The ring holds its base radius. Click the output of **Punch**, then click **radius** to restore the pulse. Either end can come first. **Esc** cancels a pending cable.
4. Click the body of **Punch**. Drag **Release s** below the canvas to the left. Watch the ring close sooner as you drag. Release the slider, then open **Patch**. The last number in the envelope form has changed. Return to **Cables** and click **Undo** to recover the previous release time.

A socket on the left accepts one cable. A socket on the right can feed several inputs. A processor needs its inputs to run, so drop a new cable onto an occupied input to replace it. Try connecting Punch back into Kick. The message reports a cycle and the old patch keeps playing.

### Build a second pulse

Select **Kick**. Click **+ Modules** above the canvas or press **A** with the canvas focused. Type `attack` in **Find**. Drag the **Envelope** card onto an empty spot. Clicking a card or pressing Enter places it for you. Use the arrows beside the count or the mouse wheel for more cards. The little graphs illustrate the response to a test signal. The traces on the canvas follow your input.

Hover over the cable from Kick to the new module. The value next to the source name shows how much signal is reaching the envelope. The far end of a dragged cable snaps to a nearby compatible socket. The new envelope takes Kick as its input. Connect its output to **glow**. Click the new envelope. Attack and release appear together below the patch. Shorten its release and compare the brief flash with the longer expansion driven by Punch. To remove the new envelope, reconnect **High** to **glow**, select the envelope and click **Remove**.

Drag a module to move it. Drag empty space to pan. Zoom with the wheel or the **+** and **-** buttons. **Fit** brings every module into view. **Arrange** restores the default layout. Use **Undo** and **Redo** to step through canvas edits. Click **Factory** to start the next exercise with Corona.

## Change the shape while the beat continues

1. Watch **Kick** and **Punch** in **Signals**. They jump together. Kick falls quickly while Punch lingers. The radius of the ring follows Punch.
2. Click **GLisp**. Change `(petals 5.0)` to `(petals 8.0)` and press **Ctrl+Enter**. Count the lobes while the ring is open. Try leaving out a closing parenthesis and compiling again. The message at the bottom tells you what went wrong. The last working picture keeps playing. Restore the parenthesis before continuing.
3. Switch to **Patch**. Find `(:envelope :punch :kick 0.004 0.36)`. The last two numbers are attack and release in seconds. Change `0.36` to `0.08`, compile, then return to **Signals**. The ring should close more quickly.
4. Click **Controls** below the picture. In the **radius** row, cycle the **Signal** button to **Wave**. Right-click cycles backwards. Watch the radius breathe slowly across several kicks. **Base** sets its resting size. **Depth** determines how far the signal moves it. Try dragging Depth left of centre to make the ring contract. **Live** shows the value the shader receives. Select **Manual** to use Base alone.
5. Enter a new name such as `Eight` beside **New** at the top and click **Save**. Save compiles both editors first. **Factory** restores the five-lobed Corona. Click **Gallery**, search for `Eight` and click your thumbnail to bring back the edit.

### Compare pictures

In **Patches**, try **Loom**, **Meridian**, **Embers**, **Kepler** and **Prism**. Each uses the Corona signal chain with different GLisp. Can you see where the kick lands in each picture?

Loading a different patch over an edited draft asks for another click. Save first to keep your changes. A saved patch can share a name with a factory patch. Check the **Saved** label. Saving the file you loaded replaces it. Choosing another existing name asks before replacing that file. Closing a window discards unsaved edits.

## Perform a patch

Open **Nightshift** in **Patches**. You arrive on **Perform**. The eight bars under Orbit play in order. Draw a new height for each step. Right-click a step to return it to the middle. Move **Folds** to change the symmetry, then **Drift** to spin the trail. Click the **0** beside a macro to return to centre. The little green meters show what the patch receives.

### Move between two looks

1. Open **Factory**, then **Perform**. Click **Store A**. The star on the button means you have stored this side.
2. Move **hue** and **radius** under **Controls**. Click **Store B**.
3. Play the slider between **A** and **B**, or click either letter. The fader moves the base of each control. The kick continues to open the ring at both ends.
4. Cycle the button at the right of **Morph** to **Sweep**. Watch the marker travel from A to B and back. **Use Base** takes you back to the manual settings under Output.

To store a different look, click **Use Base**, edit the base sliders and store that side again. Both snapshots use the current signal cables and depths. An empty side uses the base sliders.

### Give one gesture several effects

Select **Macro 1**. Click the name **radius** under Output, then **hue**. Drag the macro. Both knobs move together. Choose hue beside **Rename** and move **Amount** left of centre. Now dragging the macro to the right opens the ring and shifts the colour in the opposite direction. An amount of 0.25 takes the control a quarter of its range from the centre to one end of the macro. Type a name and choose **Rename**.

A highlighted knob name belongs to the selected macro. Click it to remove that assignment. The target button beside **Rename** also reaches knobs on other modules. Cycle to one and click **Link**. Select **Morph** or a macro to draw its eight steps. **Ramp** draws a rising pattern and starts it. **Flat** centres all eight values. Drawing changes the selected lane to **Steps**. Dragging its fader takes it back to **Hand**.

Choose **Tempo** for a regular clock. Tap **Tap** in time or move the BPM slider. At 108 BPM an eight-beat pattern takes about 4.4 seconds. The beat count sets the duration of the whole pattern. **Restart** returns to the first step. Cycle **Tempo** to **Kick** for one beat per hit instead. A new hit crosses 0.4 after falling below 0.15. **Tap** returns to the regular clock.

Save as usual. Snapshots, assignments, step patterns and tempo travel with the patch, even when you load it as a part.

## Put the picture on another screen

Choose **Projector** in **Perform**. The picture opens in a separate window. With a second display connected, the projector prefers a different display from the editor. In that window, press **M** to move to the next screen, **F** for fullscreen and **Escape** to leave fullscreen. **Space** pauses and resumes the patch. **Full** opens the projector directly in fullscreen.

The editor and projector share a single 16 by 9 output. Black bars preserve its proportions. Keep editing in the first window. Closing the projector leaves the patch and any recording running. Closing the editor also closes its projector.

### Keep a performance

Files go under `~/Videos/Afterimage/` with a patch name and timestamp.

| Button | Result |
| --- | --- |
| **Still** | A PNG of the picture without the desktop or editor |
| **Record** | A silent MP4 of the clean output, normally 1280 by 720 at 30 frames per second |
| **Stop REC** | Finish the file and show its location |
| **Export** | The last working GLisp program, its GLSL ES 3.00 fragment shader and a table of live uniforms in a separate S-expression file |

Recording requires FFmpeg with the libx264 encoder. The CPU renderer uses a smaller picture. Pause holds the recording clock. A slow encoder can skip intermediate pictures. The recorder receives picture data only. To reopen an editable patch with cables and automation, use **Save**.

## Play a patch in LispAmp {#player}

1. With [[lispamp#dock|LispAmp]] open, click **Visuals** and use **Patches** until you see **Preset / Prismatica**. The current album cover fills the Media input. The folds turn slowly. Listen for the kick as the colours separate. With no artwork, you get a test card.
2. Choose **Edit** in the large visualizer. The patch opens in a new Afterimage window with a copy of the current cover. The player can change tracks while you edit this copy.
3. In **Controls**, turn up **amount** for Split. Give the patch a new name and **Save**. In **Connect**, choose **Play saved in LispAmp**. The player loads the saved version and uses its own track artwork and audio. Save and send again after further changes.

LispAmp cycles through saved files and four built-in examples. **Nightshift** includes its performance. **Reflections** includes its instruments. **Corona** opens the single-shader ring directly. Use the [[lispamp#patches|slider under the picture]] to change the radius for this performance. Choose **Edit** to change the number of petals in the shader. A saved copy with a factory name appears as **Afterimage / …**. Each deck has independent signal and picture history.

## Play a colour from the Shelf {#conductor}

Use [[conductor#sample|Conductor]] to try a sample first. These steps need a desktop with the Object Shelf.

1. Open **Corona** and choose **Connect**. The first row reads **Target** and **Hue**. Click the knob name to cycle forwards or right-click to go back. A part offers only its exposed knobs.
2. Choose **Conductor**. The board opens for this window and knob, even if you have two copies of Corona open. Opening the board leaves a new rule disarmed.
3. Arm **Play a Color** in Conductor and pin a colour swatch to the Object Shelf. Watch the ring change colour. Pin another swatch. Hue glides the shorter way around the colour wheel.
4. Return to the editor from Conductor. **Cables** selects the module and **Controls** shows the live value. A vertical mark beside the meter and **Driven** in Connect identify the override. Stop the rule to let the current base, cables and performance take over again.

You can keep editing and saving the patch during a drive. The saved knob, signal connections and undo history stay independent of the drive. Pausing the audio loop still lets you play colours. Closing the window, loading a patch or going inside a part retires the old targets. Choose the new target before arming again.

## Reuse a picture on a Conductor board {#board-instruments}

To keep the picture with a [[conductor#copies|Conductor board]], add an **Instrument** and choose a saved patch or a preset. Each instance gets its own copy. Moving the source file later leaves the board intact. A second copy can have different controls and GLisp.

1. Try **Corona**. Double-click the instrument to open its Afterimage editor. Look for **Instrument copy** above the tabs. Another Corona window can keep playing while you edit this one.
2. Click **GLisp** and change `(petals 5.0)` to `(petals 9.0)`. Choose **Apply to board**. Afterimage checks the GLisp and signal graph together before sending the picture back. A compile error leaves your draft and the last working picture in place.
3. To check the board without applying an edit, choose **Back to board**. Reopen the same instrument to continue editing. **Save** in Afterimage writes a patch file. Choose a new name to keep both versions. Save the board in Conductor to keep its embedded copy.

Try **Reflections** and open **Iris** inside it. While you work there, the parent's knobs and preview are unavailable to the board. **Up** returns to the parent. **Apply to board** finishes the inner edits and sends the whole instrument in one step. Use **Hide** and **Expose** on a part before applying to choose which of its controls reach the board.

Stopping a drive releases its controls. Detaching the instrument leaves the editor and its drafts open. Loading another picture in the editor ends the link, even if it has the same name.

### Light a build signal {#beacon}

In [[conductor#build-bell|Build Bell]], double-click **Beacon**. The **Success** and **Failure** knobs light a green check and a red cross. Both start at zero, with a blue dot in the centre. In **Cables**, follow the **Breath** oscillator to **Halo**. Turn down its depth for a steadier light. Choose **Apply to board** while the board is stopped to keep the change in this copy.

When a pulse ends, Afterimage releases the driven knob to its own settings. Leave both base values at zero to return to the dot. You can edit the shapes and colours on the **GLisp** tab.

### Open a camera shutter {#iris}

In [[conductor#photo-finish|Photo Finish]], double-click **Iris** while stopped. Turn **Expose** from zero to one. A ring of blades opens onto a sunset. Adjust **Warmth** to change the sky and the film edges. Follow **Breeze** to **Drift** in **Cables** to see how the hills move. Return **Expose** to zero and choose **Apply to board**. The next picture arrival will open the shutter and the end of the pulse will close it again.

The **GLisp** tab holds the whole scene. Only the pulse reaches the shutter. The name and contents of the incoming file stay outside the instrument.

## Draw through the kaleidoscope {#media}

Open **Connect**, choose **Prismatica**, then **Blank pad**. Pick a brush colour. Draw one short stroke away from the centre of the black pad and watch the copies go around. Right-drag to erase or choose **Undo stroke** for the last change. Tap **Hit** to separate the colours for a moment.

- **Refresh** puts up to five recent Object Shelf swatches beside the brushes. Choose a swatch and press **Tint**. Select Ink on the canvas and inspect the red, green and blue controls. You can wire signals to them. The colour travels with the patch.
- **Pin PNG** writes a picture to `~/Videos/Afterimage/` and pins the file on the Shelf. **Shelf image** cycles through recent and pinned image files. Try feeding the folded picture through the same lens again.
- Paste a local path beside **File**. **Open image** accepts PNG, BMP, PPM and PGM. JPEG and WebP use the desktop image decoder. **Loop movie** plays local MP4, MOV, MKV, WebM, AVI or GIF pictures without sound. Movie playback and camera capture need FFmpeg.
- Enter the device path, usually `/dev/video0`, then choose **Start camera** to use a V4L2 camera. **Stop video** stays beside Output as you change tabs. Stopping or pausing closes the input and holds its last frame. **Run** leaves it closed. **Clear media** restores the test card and clears the feedback history.

If the desktop predates the Object Shelf, use the standalone Afterimage **0.7.1** package. Pick a brush colour for **Tint**. **Save PNG** writes the picture to the same directory and **Use PNG** feeds the last picture saved here back into this window.

All Media modules in a window share its input. Sending an image to a patch without Media adds a generator. The patch saves the cables. It leaves out the file name, device, drawing and captured frames. Keep a PNG for a picture you want to reuse.

## Send a scene to the desktop {#desktop}

Try **Cathedral** in the gallery. In **Connect** choose **Set backdrop**. Choose **Set screensaver** to send the picture to [[screensaver|Screensaver]] as well. Each **Restore** button returns to that destination's previous choice. If you switch to a different scene elsewhere, Restore leaves the new choice alone.

A desktop scene runs its own clock. Direct sine connections keep moving. Other knobs, including audio and macro contributions, hold their values from the moment you set it. Feedback reads black. A Media input needs **Projector** instead. Closing the editor leaves the scene available without an audio monitor. **Set** replaces the saved copy for that destination in `generix/afterimage/scenes/` under the XDG configuration directory. Settings remembers the selected name. Afterimage registers the two scene files when loaded.

## Follow music in Firefox

Play a song in Firefox, then select **Firefox**. The monitor prefers a running Firefox output labelled YouTube Music. It leaves playback and volume alone. When the player creates a new stream, click **Firefox** again to reconnect.

**Output mix** follows everything on the default playback sink, including other applications. **Loop** switches back to the silent reference. **Pause / Run** stops or restarts analysis and animation in this window. It leaves the player running. Close the window to release the monitor.

To follow one other player, open **Connect**, type part of the playing app, stream or track name beside **Playing app**, then click **Listen**. For example, try `ThorTracker` or `PatchCart` when that app is sending audio to PipeWire. If several streams match, give a longer name. **Loop** disconnects.

## Address a single knob from Lisp

On the desktop UI thread, {sym:live-targets} returns one property list for each exposed control in each open Afterimage editor. Corona offers `:patch "Corona"`, `:id :hue` and `:label "Hue"`. Use `:window-id` to distinguish copies. Keep the chosen `:handle` while driving. Each lookup gives a fresh handle, and only the one that acquired the knob can change or release it.

Call {sym:drive-live-target} with the handle, a value from 0 to 1 and optionally `:glide-ms` from 0 to 3000. The default is 250 milliseconds. Afterimage maps the value to `:min` through `:max`. A failed drive returns `nil` and a reason. Use {sym:release-live-target} on stop. {sym:reveal-live-target} follows the handle to its editor and preserves pending source edits.

For a live meter, call {sym:live-target-level} with the driving handle. It reads the current position from 0 to 1, including the intermediate values of a glide. Reading the meter leaves the clock alone. Zero is a valid position. An idle, released or stale handle returns `nil`, as does a different handle for the same knob.

Use {sym:live-target-valid-p} before reusing a handle. Recompiling a patch keeps compatible controls connected. Removing or hiding a knob invalidates its handles, even if you bring it back later. Keep handles out of saved rules.

### Inspect an instrument copy

On the UI thread, {sym:instrument-library} lists saved names and preset keys. The `@` distinguishes a preset from a saved patch of the same name. Inspect the four Corona knobs without opening an editor.

```lisp
(let ((copy (generix.afterimage:instrument-snapshot "@Corona")))
  (loop for port in (getf copy :ports)
        collect (list (getf port :label) (getf port :min) (getf port :max))))
```

{sym:instrument-snapshot} returns `:name`, `:text` and `:ports`. The text uses the normal patch format with a 512 KiB UTF-8 limit. Each port has an ID, a label and a range. Match the ID to a fresh target in the same instance after an edit. The document carries no live handles or media capture.

Pass the name, text and a callback to {sym:open-instrument-editor}. It validates the document before opening a window and returns an opaque ticket. The callback receives that ticket and a new snapshot for **Apply to board** or `nil` for **Back to board**. Return a true value on success or `nil` and a reason to show in the editor.

Use {sym:instrument-editor-valid-p} before reusing a ticket. {sym:reveal-instrument-editor} brings the existing window to the front. {sym:instrument-editor-targets} gives fresh live control handles for the top level. {sym:instrument-editor-canvas} borrows its current preview and returns a frame number as the second value. Draw from it on the UI thread without keeping, changing or freeing it. Both lookups return `nil` inside a part. {sym:detach-instrument-editor} retires the ticket and its own drives.

## Trigger the picture from another app {#events}

Select **Relay** in **Connect**. Tap **Hit** to kick the image forward. Click **Gate** to change the speed and colour. Slide **Note** to change the rings and **CV** to stretch the trail. Gate, Note and CV hold their values. A Hit fades. The same controls follow events from another program.

Try these calls in the Listener with Relay open.

```lisp
(generix.afterimage:post-event nil :note 0.7)
(generix.afterimage:post-event nil :gate 1)
(generix.afterimage:post-event nil :hit)
(generix.afterimage:post-event nil :cv 0.85)
(generix.afterimage:post-event nil :gate 0)
```

{sym:post-event} takes a value between 0 and 1. It returns the number of matching modules, including receivers inside instruments. Zero means the patch has no receiver of that kind. The signal graph picks up the last value on the next audio block. On the UI thread, pass an Afterimage window, its application object or `nil` for the most recent window. From a producer thread pass the application object directly.

An image editor can call `(generix.afterimage:send-image nil image)` on the UI thread. {sym:send-image} copies a Generix image into Media. The editor can reuse its original pixels after the call.

## Under the hood

### Follow a cable into Lisp

Connect **Wave** to the input of **Punch**. Predict which form must move in **Patch**. Wave used to come after Punch. Its sine form now precedes the envelope that reads it. Undo the cable edit and compare the two listings.

A graph edit on the canvas rewrites the Patch listing in dependency order. Compile pending text changes first. Undo can recover the previous formatting and comments. Connecting a signal directly to a GLisp uniform changes the mapping below the picture and leaves the graph listing alone.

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
| `(:hit :tap)` | A decaying trigger |
| `(:gate :held)` | A latched level |
| `(:note :pitch)` | A normalized note value |
| `(:cv :fader)` | A continuous control value |
| `(:scale :small :lfo 0.66 0.06)` | Multiply by 0.66 and add 0.06 |
| `(:offset :shift :small -0.1)` | Add a signed offset |
| `(:clamp :limit :shift 0.0 1.0)` | Restrict a value to a range |
| `(:mix :both :tail :limit 0.5)` | Interpolate between two signals |
| `(:delay :past :spin 0.14)` | Read Spin from about 140 ms ago |
| `(:sine :spin (:mod 0.2 :past 1.8))` | Set Spin's rate to 0.2 Hz plus 1.8 times Past |

A Delay records at the end of the block. Its input can appear later in the list. Use 0 to 2.7 seconds. Even zero introduces one block, about 10.7 ms. Any numeric signal parameter can use `(:mod base source depth)`. The source must be an earlier scalar signal. The result stays within the parameter limits.

Run this in the Listener. Predict which signal moves even when all 512 input pairs are silent.

```lisp
(let ((g (generix.afterimage:compile-graph (generix.afterimage:corona-graph)))
      (b (make-array 1024 :element-type 'single-float :initial-element 0f0)))
  (dotimes (i 10) (generix.afterimage:process-block g b))
  (list (generix.afterimage:signal-value g :kick)
        (generix.afterimage:signal-value g :wave)))
```

Expect zero for Kick and a little over 0.54 for Wave. {sym:compile-graph} links a fresh set of processors. With a live application object, use {sym:running-graph} and {sym:find-signal} to inspect the actual oscillator. Leave stepping the live graph to its audio reader.

### Add a card from the Listener

Run this form and reopen **Modules**. Look for Raspberry.

```lisp
(generix.afterimage:define-visual-module
 :tint "Raspberry" '(vec4 (.x uv) 0.0 0.3 1.0))
```

{sym:define-visual-module} checks the GLisp before adding the card to the current Lisp session. The source can also be a string. Choose a group with `:group :generator`, `:transform`, `:effect` or `:blend`. A saved instance carries its source even after you restart.

## System design

### Catch a hit between pictures

The reader processes 512 stereo frames at 48 kHz per call to {sym:process-block}. It advances about 94 times per second. Each FFT uses the latest 2,048 frames with a Hann window. Combining channel powers lets a bass note survive even when the channels have opposite polarity. Kick measures a sudden increase in bass. A sharp bass guitar attack can also trigger it.

The display copies completed signal values and about two seconds of history under a lock. It releases the lock before painting. A slow shader can miss pictures while the envelope continues to follow every block.

GLisp float uniforms become rows. The application clamps the sum of Base and the scaled signal to the uniform limits. A sampler named `feedback` receives the preceding picture, starting with black. A second sampler named `media` reads the current 640 by 360 input. In GLisp, declare `(media :sampler2d)` in `:uniforms` and use `(sample media uv)`. Recompiling only the shader preserves the oscillator and envelope state. Compiling changed Patch text starts a fresh graph.

Canvas edits take a different path. The canvas checks types and orders dependencies before swapping the graph between audio blocks. It carries over the spectrum history and the state of processors whose names and operations still match. A parameter drag updates the running coefficients as you move. Releasing the slider writes one edit to Patch. The shader keeps its previous picture throughout.

The picture compiler starts at Output. Each image cable evaluates the upstream GLisp in the coordinates requested by its consumer. Separate instances have separate uniforms. Afterimage builds one live shader and checks disconnected branches separately. A patch can contain up to 40 picture modules and 56 uniforms including samplers. Effects such as Bloom can sample their input several times. If compilation hits the expression limit, shorten the chain of multi-sample effects. The previous program keeps running.

The patch reader accepts data and disables read-time evaluation. Named patches live under `generix/afterimage/` in the XDG configuration directory. They contain the graph forms, shader source, control settings and module positions. Older files open with the default layout. Single-shader patches still save as version 2. Adding a visual module turns the original shader into a module and preserves its knobs and cables. These patches save as version 3 and require Afterimage 0.4.0 or later. Each module keeps its own editable GLisp source. Instruments, Delay and modulated signal parameters use version 4 and require Afterimage 0.5.0 or later. You can nest instruments six levels deep and use 256 modules across a document. Using Perform settings adds a score to the document and uses version 5, readable from Afterimage 0.6.0. Media and event receivers use version 6, readable from Afterimage 0.7.0. The file limit is 512 KiB. Captured audio and the selected monitor stay out of the file. The gallery reads a separate thumbnail after a save or load. Previously saved patches have a placeholder until opened. Browsing a saved file does not run its shader.

## See also

[[lispamp]]
