---
id: themes
title: "Make a quieter desktop and put it back"
label: "Themes and motion"
precis: "Try Indigo, flatten the controls and discover which changes follow a theme home."
type: task
reader: both
status: draft
part: desktop
order: 66
covers:
  - setting:active-theme
  - setting:ui-chrome-finish
  - setting:ui-motion-profile
  - setting:ui-sounds
  - setting:backdrop-pattern
  - setting:backdrop-shader
  - protocol:theme-protocol
  - cmd:switch-theme
  - cmd:open-workbench-settings
  - file:generix/lisp/theme.lisp
  - file:generix/lisp/session.lisp
  - file:generix/lisp/session-chrome.lisp
  - file:generix/lisp/motion.lisp
  - file:generix/lisp/overview.lisp
  - file:generix/lisp/sound.lisp
  - file:generix/apps/workbench/workbench-settings.lisp
requires: []
verified: "2026-12-18 generix@83b63cc"
---

# Make a quieter desktop and put it back

Suppose you like the blue window frames in Indigo, find its drafting grid distracting and would happily give up the little bounce when Mission Control opens. You can keep the blue, remove the grid and stop the bounce. Now switch to Crimson. Which of those choices will follow you?

## Try Indigo {#quiet}

Open **Settings & Keybinds** with {key:open-settings} and choose **Settings**. Scroll below **Input & Power**. Leave some desktop visible beside the window. An empty Activity works too if you remember how to [[windows#two-windows|get back]].

Changes here are live and normally saved. Write down the selected values of **ACTIVE-THEME**, **BACKDROP-PATTERN**, **UI-CHROME-FINISH**, **UI-MOTION-PROFILE** and **UI-SOUNDS**. If the window warns **Live changes only**, check [[settings#partial]] before relying on a save.

1. In {setting:active-theme}, click **MOTIF-INDIGO**. Look at the focused frame and the pale blue-grey controls. Scroll to {setting:backdrop-pattern} and **write down Indigo’s own pattern**. A fresh Indigo says `:GRID`. A previously used Indigo can surprise you.
2. Check {setting:backdrop-shader}. If it reads `NIL`, look for the fine grid and the tiny crosses at the centres of its squares. Choose **SOLID** in the pattern row. The crosses should disappear while the frame keeps its colour. If you have a shader selected, leave it alone for this exercise. You can follow the pattern in the row even when a shader covers it.
3. Choose **FLAT-MOTIF** for {setting:ui-chrome-finish}. Compare the light along a button edge with **JEWEL-HYBRID**. Flat keeps a bevel. It loses the machined finish. Leave Flat selected.
4. Turn off **Enabled** for {setting:ui-sounds}. Choose **INSTANT** for {setting:ui-motion-profile}. Open Mission Control with {key:toggle-mission-control} and press Escape to return. Expect the cards to arrive directly at their destinations, with no new interface chimes. Audio from a separate music player continues.

Now select **MOTIF-CRIMSON**. Fresh Crimson brings back a woven background. Flat, Instant and the silence stay. Select **MOTIF-INDIGO** again. Its pattern is **still solid**.

To undo the experiment, restore **Indigo’s recorded pattern while Indigo is active**. Then choose your starting theme and check its recorded pattern. Restore your original finish, motion and sound choices. If you started on Indigo, you only have one pattern to restore. **Reset** on the pattern row always selects the setting’s declared default, `:WEAVE`, even on Indigo. See [[settings#save]] to check what will survive login.

## The other set of controls {#workbench}

In Workbench press `Ctrl+,` or invoke {cmd:open-workbench-settings}. Choose **Theme** to see **Theme, Motion & Sound**. **Indigo**, **Flat**, **Instant** and **OFF** under **Tactile UI Sounds** address the same desktop choices you tried. A change here can repaint the window next door.

There are two practical differences. **Shader Backdrop** cycles the live shader on click. **Classic (Off)** means the procedural pattern can show through. Keep using the desktop Settings row to choose the actual pattern. For a custom shader, preserve its source before experimenting and read [[shaders#apply]].

The Workbench theme buttons also go through {cmd:switch-theme}. With the optional Nyxt bridge loaded, that command can synchronise an already connected browser. The direct theme setting in **Settings & Keybinds** skips that extra command callback. A Linux application can otherwise keep its own colours inside a freshly repainted Generix frame.

## Under the hood

### Two names and a live object {#inspect}

Open the Presentation Listener with {key:open-listener}. Paste this as one line and choose **Eval**. It only reads state.

```lisp
(let ((th (generix.theme:active-theme))) (list (setting-value :active-theme) (generix.theme:theme-name th) (generix.theme:theme-backdrop-pattern th) (setting-value :backdrop-pattern) (setting-value :backdrop-shader)))
```

After step two on a classic backdrop, expect `(:MOTIF-INDIGO :MOTIF-INDIGO :SOLID :SOLID NIL)`. Why ask twice?

The first entry names the requested theme. The second names the object currently used to paint. The third reads that object’s pattern. The fourth reads the pattern setting in memory. The last names a possible replacement renderer.

Follow the handler for `:active-theme` in {file:generix/lisp/session.lisp}. It looks up the existing theme object, makes it active, then writes **that object’s pattern** into the pattern setting. The nested write uses `:by :config`. Seeing **by :CONFIG** on the pattern row immediately after a mouse click makes sense even if no file was read.

Now trace the opposite direction. Writing the pattern setting calls a second handler that changes the active object itself. The next trip to Indigo finds that same object. Motion and finish have no such round trip through Indigo. Each has one setting shared by the desktop.

### What decides how a button looks? {#paint}

In {file:generix/lisp/theme.lisp}, {protocol:theme-protocol} describes what painters can ask a theme to supply. For a Motif button, start with the chrome ramp. It offers a highlight, base, selected shade, shadow and foreground derived from one base colour. Focused decorations can use a different active ramp. The frame drawing method also returns geometry, including the content bounds and rectangles for controls. The input code needs to know where the painter put the close button.

Follow `theme-paint-bevel` to see why finish comparisons depend on the theme. On Motif the Flat branch draws a conventional bevel. SGI and Jewel share the machined drawing path there. Other code uses the Jewel choice for extra accents. Lithograph themes take an earlier branch that fills the surface and draws fine ink lines. A finish change can be real yet barely visible on a particular button.

## System design

### What has to be painted again? {#repaint}

The pattern setter increments a theme generation counter. The session marks the bars and native windows dirty and flags foreign decorations for repaint. On the next workspace update a changed generation invalidates UI layouts too. This fairly broad response makes sense for a theme switch that could change frame geometry. A pattern edit pays some of the same cost.

In {file:generix/lisp/session-chrome.lisp}, `%sync-backdrop` checks each display’s cached image against the theme generation, size, scale, shader identity and revision, and other state including whether the Activity is empty. A registered shader takes the shader path. With no matching program the classic painter can reuse a repeated tile. On the primary display an empty desktop can get a crest on top. Even a solid pattern can therefore have something in the middle.

The Handbook fixture in `tests/themes.lisp` renders a single 24 by 24 Indigo cell in memory and counts distinct pixel values. The grid has **three** colours, including the brighter cross and darker ruling. Solid has **one**. Restoring Grid brings back three. This isolates the theme painter from the shader, crest and display hardware. If the two pattern readings agree but changing them has no visible effect, check the fifth Listener value before debugging the tile.

### Who owns the clock and the sound? {#feedback}

Look at `overview-open` and `overview-close` in {file:generix/lisp/overview.lisp}. Opening takes the default motion profile. Closing normally asks for a 150-millisecond Snappy transition, even if you chose Smooth. It explicitly honours Instant. Other callers can specify their own profile. In {file:generix/lisp/motion.lisp} an Instant start returns the destination immediately. At the same clock reading, a new transition with an explicit Snappy profile returns its starting point. An animated shader has its own clock.

Opening and closing also request sound cues. {file:generix/lisp/sound.lisp} checks both the user preference and the interactive desktop’s autosave flag. A standalone test can have the preference enabled and remain silent. The player runs on a worker, with room for one pending cue. Requests in quick succession can be dropped. Counting clicks by ear will miss events.

### What will survive a reload? {#reload}

The generated file stores **one** active name and **one** pattern. Imagine leaving Indigo solid, switching to Crimson with Weave and saving. A fresh desktop starts with stock Grid on the inactive Indigo. Your live change to Indigo existed only on that object. To start in solid Indigo, save with Indigo active and Solid selected. The exporter in {file:generix/lisp/settings.lisp} writes settings alphabetically, so replay selects the theme before applying the pattern.

Source reload adds another wrinkle. Repeating `define-theme` can reinitialise the same instance so an Inspector holding it stays connected. After the bundled definitions, the theme file reapplies the live pattern when the active name agrees. A full {cmd:reload-generix} can then reapply saved choices and load plugins. Use the read-only Listener check above when all you want is a diagnosis.

If you make your own theme, check both registries. In {file:generix/apps/workbench/workbench-settings.lisp}, `%theme-setting-choices` lists registered themes the current `:active-theme` type accepts. Suppose you give an existing palette a new name. `find-theme` can return an object while the name is still absent from **Classic & Custom**. The setting declares a `member` type with a fixed list of permitted names. Workbench checks the name again when you click, since the button can outlive a redefinition. The fixture gives a private preset a new name and shows why registration alone doesn't make it a saved preference.
