---
id: lispamp
title: "The meters move but the room is quiet"
label: "LispAmp"
precis: "Choose a player and explain how two loud channels can give a flat spectrum."
type: task
reader: both
status: draft
part: apps
order: 50
covers:
  - sym:focus-or-open-lispamp
  - presentation:now-playing-widget
  - sym:lispamp-now-playing-snapshot
  - presentation:audio-source
  - cmd:media-prev
  - cmd:media-next
  - cmd:media-stop
  - cmd:media-pause
  - cmd:media-play-pause
  - presentation:audio-bookmark
  - presentation:audio-track
  - app:lispamp
  - cmd:open-lispamp
  - sym:deck-poll-state
  - sym:lispamp-package-self-check
  - sym:mock-excitation
  - sym:analyze-frame
  - sym:request-deck
  - sym:lispamp-handle-media-command
  - file:generix/apps/lispamp/backends.lisp
  - file:generix/apps/lispamp/fft.lisp
  - file:generix/apps/lispamp/lispamp.lisp
  - file:generix/apps/lispamp/scenes.lisp
  - file:generix/apps/lispamp/visualizer.lisp
  - file:generix/apps/lispamp/remix.lisp
  - file:generix/apps/lispamp/workspace.lisp
  - file:generix/tests/test-lispamp.lisp
requires: []
verified: "2026-12-22 generix@8414844"
---

# The meters move but the room is quiet

You can learn {app:lispamp} with no music library, browser or speakers. Its demo has a four-track playlist, a running clock and a stereo signal made for the meters. Silence is the expected result.

## Open directly into the demo {#demo}

Start with other decks closed. Open the Listener with {key:open-listener}, paste this single line and click **Eval**. It opens a floating window with the demo already selected, paused at 2 minutes 47 seconds. Close the window when you're finished. While open, even a demo can take media keys meant for another player.

```lisp
(generix.lispamp:open-lispamp :backend (make-instance 'generix.lispamp:mock-audio-deck-backend :playing-p nil))
```

1. Verify **MOCK**, **PAUSE** and **Demo · synthesized stereo**. Look for **Midnight on the Ring Road**. The duration beside the long slider should be **04:00**. Click the big digits to show the time remaining. Expect **-01:13**. Click again to return to elapsed time.
2. Click **PL** to open the drawer. Check **Source** for **Demo / Mock**. Read **Up Next**. With shuffle off the next track is **Sprite DMA**. Turn **SHF** on and the first item becomes **After the Last Train**. Turn it off again. This demo has a repeatable shuffle.
3. Click **Sprite DMA** under **Up Next**. The track starts playing. Look for **03:07** at the right of the slider. **Session history** now includes both titles. Click **Midnight on the Ring Road** in **Session history**. The Inspector shows an {presentation:audio-track} snapshot with the position and duration recorded for that track. **Log** writes to a daily note, even for a demo. Leave that button alone for this exercise.
4. Close the drawer with **PL**. Click the moving display to cycle from the 20-band spectrum to a waveform, stereo meters, off and back. Try the **Vol** slider while watching the meters. **Shade** collapses the deck while playback continues. With focus on the compact deck press `s` to expand it again.
5. Press **||** to pause and **[]** to stop. The second action returns the demo clock to zero. Leave any search and YTM controls untouched if you're staying offline.

Reopen **PL**. With the [[repl|Workbench REPL]] input empty, middle-click **Sprite DMA** in **Session history**. Look for a quoted list with artist, title, album and `:seconds`. The 187 seconds come from the duration, even with the demo clock at zero. The text stays in the input until you use or clear it.

## Move the deck into Workbench {#dock}

Open the [[lispamp#demo|silent demo]] and leave it paused. Press `Ctrl+8` in [[workbench|Super-Workbench]], choose **Player** under **LispAmp** and click **Dock here**. If you opened the mode without a floating deck, Player starts discovery itself. Check the source before pressing play.

1. Open **PL** and note the title and position. Click **Detach player** in the Workbench header. The whole player moves into its own window. The drawer stays open. You can leave the player there and close Workbench.
2. Click **Dock player** to move it back. Switch to the Editor, then click **Now Playing** on the Front Panel. You should be back on **Player**. With keyboard focus in the player, `l` toggles the drawer and `s` toggles the compact strip.
3. **Remix** edits a deck scene. **Backdrop** opens the [[shaders#preview|desktop Shader Playground]]. Each has its own draft. **Afterimage** opens the [[afterimage|patch editor]] when installed.

In the large visualizer **Detach** moves the picture alone. **Detach player** moves the transport. **Dock** at the far right of the Workbench header moves the whole Workbench. Closing Workbench with the player still inside releases that deck and its monitor. Browser playback can continue.

## Make a visualizer follow the beat {#remix}

Start playback in the [[lispamp#demo|demo]] or your usual player. Click **[+]** at the right of the small meter or press `g`. A larger picture opens below the transport. Use the arrows or `v` to choose a scene.

| Scene | What to look for |
| --- | --- |
| Phosphor | Left and right samples draw a green trace. Older traces fade. |
| Terrain | Each ridge comes from a row of twenty spectrum readings. Look for a bass hit moving into the distance. |
| Afterburner | The previous frame twists outward behind the new pattern. |
| Grooves | Treble changes the spacing of the grooves. The beat changes the size of the record label. |
| Aurora | The two channels bend the ribbons separately. The cover supplies the colour. |

Try **Detach**, resize the new window and put the deck in **Shade**. The picture keeps moving. In the detached window, press `f` for fullscreen, `Esc` to return and **Dock** to put the picture back under the deck. **X** closes the picture and leaves the deck running. With the large view closed, `v` cycles the small meters again.

### Play an Afterimage patch {#patches}

With Afterimage 0.7.0 loaded, open the large visualizer and click **Patches**. This cycles through your saved patches, then Nightshift, Prismatica, Reflections and Corona. The **Preset** label marks the four examples. Choose **Prismatica**. The Media input reads the cover displayed by the player. Change tracks in the demo and watch the folds pick up the new artwork. A track without a cover uses a test card.

Choose **Edit** on an Afterimage scene to open an independent [[afterimage#player|patch editor]]. After saving your changes, use **Connect** → **Play saved in LispAmp** to replace the running scene. The player supplies audio to the patch through its existing monitor. Selecting another scene releases the patch. In an embedded player the picture uses the space below the transport.

### Remix Phosphor

1. Right-click the large **Phosphor** picture or choose **Edit**. Workbench opens **LispAmp** → **Remix**. The left pane holds the GLisp source. The preview on the right follows the same audio as the deck. Your [[shaders#preview|desktop shader]] has a separate buffer.
2. Right-click the **zoom** slider or click **Bass** beside it. Choose **Beat**. Lower **Smooth** for a sharper kick. Raise **Gain** for a bigger excursion. **Manual** disconnects the signal. **Done** closes the controls while keeping your change.
3. Change the green beam colour in the final `vec3` to `(vec3 1.8 0.65 0.08)`. Press `Ctrl+Enter` or **Compile**. Look for an amber trace. **GLSL** toggles the generated source. A failed compile leaves the previous preview running. Correct the code and compile again.
4. Give the preset a new name such as **Amber pulse** and click **Save**. The deck selects it. Return to the deck and press `v` to cycle through the built-ins and saved scenes. Reopen LispAmp to check that the new preset persists.

**Reset** restores the starting parameter settings. **Load deck** replaces the draft with the selected scene from the most recently opened deck. Save a draft you want to keep first. When editing a saved preset, saving under its existing name updates it. Use a different name to keep both versions. The built-ins stay intact.

## Follow a real player {#player}

For ordinary use, open {key:open-meta-run} and enter `>open-lispamp`. Expect player discovery, possible artwork fetching and a PipeWire monitor during playback. If another application is already playing, check the source and title before touching any controls. A source switch changes what the deck follows. The previous player can keep playing.

- **Nyxt YT Music** follows YouTube Music in Nyxt. If the connection is missing, **Open YTM in Nyxt** requests the site. This can start a browser and use your session. Treat **Like** as a real account action.
- **MPRIS2** follows the media session a player shares with the desktop. If several players are active, the first reporting **Playing** wins. Pause the others in their own windows if the deck keeps following the wrong one.
- **Demo / Mock** returns to the silent source. The drawer’s **Search YTM** still targets the online service. A pinned mix is an {presentation:audio-bookmark}. Clicking it can switch the deck back to Nyxt and request the URL.

### Play YouTube Music in Firefox {#firefox}

1. Start a song at `music.youtube.com` in Firefox. Opening the site alone may leave the browser without a media session.
2. Open LispAmp. Look for **MPRIS**, the track title and a status line naming Firefox. When Firefox supplies the YouTube Music address, the status also says **YouTube Music**. The Firefox extension is optional.
3. If the deck was already open and empty, return focus to it to try discovery again. If a Nyxt player is present, even paused, it has priority on opening. Choose **PL** → **MPRIS2** to switch. A manual choice stays in effect when you return to the window.
4. Check the title before pressing **Play** or **Pause**. Firefox decides which tab is its active media session. Use the tab for **Like** and queue changes. If you see **No MPRIS player available**, check that Firefox is sharing playback with the desktop and that `playerctl` or `busctl` is available in the same user session.

If the title and clock advance but you hear nothing, check the player's own volume, then [[hardware-rack#audio|follow its stream to the output]]. If you can hear music but the spectrum stays flat, expand the deck, check that visualization is on and look for **PipeWire monitor unavailable** or **PipeWire monitor ended**. The player and the meter have separate connections.

## Under the hood

### Test discovery without a browser

Predict what happens when the first player query comes back empty. Run this in the Listener.

```lisp
(getf (generix.lispamp:lispamp-package-self-check) :ok)
```

Expect `T`. The {sym:lispamp-package-self-check} function supplies an empty reply for `playerctl` and a simulated Firefox player for `busctl`. It also checks the five GLisp programs and their mappings. You can run this check with neither player tool installed. Only the [[lispamp#firefox|playback exercise]] checks your browser connection.

### Make two loud channels cancel {#stereo}

At 48 kHz, 512 samples per channel span about 10.67 milliseconds. Check `512*1000/48000` in [[lispcalc]]. The analyzer expects those samples in a single array, left then right, repeated 512 times. Try the following Listener line. It sends nothing to the speakers.

```lisp
(let ((s (make-array 1024 :element-type 'single-float)) (a (generix.lispamp:make-analyzer))) (dotimes (i 512) (let ((x (if (evenp i) 0.5f0 -0.5f0))) (setf (aref s (* 2 i)) x (aref s (1+ (* 2 i))) (- x)))) (generix.lispamp:analyze-frame a s) (list (subseq (generix.lispamp:analyzer-levels a) 0 4) (reduce #'max (generix.lispamp:analyzer-bins a))))
```

The first four readings are all **0.5**. They're the left and right peaks followed by each channel's root mean square level, a measure of signal strength. The largest frequency bin reads **0**. Look at {sym:analyze-frame} in {file:generix/apps/lispamp/fft.lisp}. The code computes those four readings separately but averages left and right before analyzing the spectrum. Every pair adds to zero.

Change `(- x)` to `x` and `(evenp i)` to `(evenp (floor i 8))`. Both channels now agree, alternating sign every eight samples. The meter readings stay the same. The largest bin rises above zero. Each full cycle takes 16 samples, giving a 3000 Hz fundamental and 32 cycles in the analysis window. Look for the peak at bin 32.

### Give your shader a slider

Try adding `(spark :float :default 0.5 :min 0.0 :max 1.0)` inside the uniform list in Phosphor. Replace the final use of `beam` with `(* beam spark)`. Compile and map **spark** to **Treble**. The slider sets the resting value. The signal moves it toward the upper bound. Mapping **Album** to a colour moves each channel toward the corresponding component of the cover accent. With no cover, the deck supplies a teal accent.

The editor supports float, int, bool and two-, three- or four-component floating-point vectors. Three special sampler names supply images. Use `trace` for the stereo display, `ridges` for the spectrum history or `feedback` for the last frame. See the source examples in {file:generix/apps/lispamp/scenes.lisp} and the input preparation in {file:generix/apps/lispamp/visualizer.lisp}.

## System design

### What changes when you save?

The editor in {file:generix/apps/lispamp/remix.lisp} compiles each candidate in a private shader registry. The deck and editor share one analyzer and keep separate images. A saved preset stores the shader text, slider values, sources, gain and smoothing in `generix/lispamp/visualizers.sexp` under your XDG configuration directory. Audio samples and artwork stay out of the file. To remove all custom scenes, close the deck and editor, move that file aside, then reopen the deck. Restore the file with the deck closed to recover them.

The exercise in {file:generix/tests/test-lispamp.lisp} uses a temporary preset file and a silent player. It compiles a broken edit, checks that the preview survives, then saves a corrected version and checks the mapping again after reading the file.

### How does the deck find Firefox?

The MPRIS adapter in {file:generix/apps/lispamp/backends.lisp} asks `playerctl` for all players. If that returns no usable rows, it asks `busctl` to list names on the user's D-Bus session. It reads the player properties of running MPRIS services. The selected service name directs subsequent controls to the same instance. An absolute seek also needs the track identifier, and the position goes over the bus in microseconds. The adapter reads the site label from the media URL. It never needs a list of open tabs.

### Which signal is on the screen? {#signal}

{sym:deck-poll-state} gets track information. A separate part of the deck needs actual samples. On the demo, `animate-deck` feeds {sym:mock-excitation} straight into the analyzer. On a real source, `sync-monitor` in {file:generix/apps/lispamp/lispamp.lisp} starts one PipeWire tap during playback when a meter, expanded view, detached view or active editor needs samples. Shading the deck hides its own meters. A detached picture or open preview can still need the tap. Pausing playback releases it.

Automatic targeting can look for a browser stream. For a non-browser MPRIS player the deck can monitor the output mix instead. Other applications can move the meters. If a faithful per-player spectrum matters, expose the selected audio target next to the source name and handle ambiguous matches in the monitor code. Changing the frequency calculation would leave the wrong audio flowing into it.

### Which player gets a media key?

With the stock LispAmp handler, {cmd:media-play-pause} toggles playback and {cmd:media-pause} requests a pause. In the demo, {cmd:media-stop} also rewinds, while {cmd:media-next} and {cmd:media-prev} move between tracks. Follow `active-deck` in the deck source. It checks for a floating deck first, then an embedded player. In {file:generix/apps/lispamp/workspace.lisp}, docking transfers the original widgets. The track, monitor and playback backend stay with the player. A hidden deck can still accept media keys. A meter hidden behind another mode no longer needs the monitor. Keyboard focus doesn't enter that search. The deck's current {presentation:audio-source} determines which backend receives the action. If you have two decks open, use the controls in the one showing the right title.

Try explaining how a song title reaches the Front Panel. In the stock setup, a {presentation:now-playing-widget} can call {sym:lispamp-now-playing-snapshot}. The deck supplies the title, artist, playing flag and a copy of its level readings. Making this snapshot sends no request to the music player. The widget can show you the last sample while the deck waits for the next one.

Click the body of **Now Playing** away from the transport buttons. The stock callback {sym:focus-or-open-lispamp} follows that deck to its Activity. With no deck it can open the default backend, so start the [[lispamp#demo|silent demo]] first if you're practicing.

The controls have their own timing problem. {sym:request-deck} serializes real player jobs and keeps only the latest unsent volume or seek value of each kind. When a request completes, `publish-reply` checks whether its backend still owns the display. Switching sources clears pending actions, but an operation already sent can still affect the previous player. If you're leaving one track for another, pause the first and verify its state before switching.

## See also

[[afterimage]] · [[hardware-rack]] · [[activity-monitor]] · [[lispcalc]]
