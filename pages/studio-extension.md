---
id: studio-extension
title: "Build a sprite inspector for CHROMA Studio"
label: "Build an inspector"
precis: "Add a Workbench drawer that reads four slimes from the running game on demand."
type: task
reader: both
status: draft
part: apps
order: 100
covers:
  - sym:define-workbench-drawer
  - sym:remove-workbench-drawer
  - sym:gbc-oam-entries
  - sym:sprite-visible-p
  - sym:emit-entity-oam-sync
requires: [libsameboy]
verified: "2026-12-18 generix@bb92f7f"
---

# Build a sprite inspector for CHROMA Studio

Imagine you've changed the game and three slimes turn yellow. The fourth stays green. Did you miss a color, or did one slime switch palettes? Build a **Slime** drawer in Super-Workbench. Each click gives you the position and palette number of all four slimes in {app:gbc-studio}. {#drawer}

## Try it

1. Run [[chroma|Slime Arena]] in one Studio window. Wait until the knight and slimes appear. Open `examples/inspect-slimes.lisp` from the Handbook checkout and review it. The file defines the inspector. Installing it adds a drawer to open Workbenches for this session.
2. In a fresh Super-Workbench Editor buffer, replace the path below with the file’s absolute path. Choose **LIVE** and **EVAL BUFFER**. This runs the file in your desktop process. The offline reader only shows the code.
3. Open **DRAWER** if hidden. Select **Slime** and click **Sample**. Look for four rows ending in `P1`. Compare samples over a dozen or more frames. Watch the X coordinates. They can hold steady for ten turns while a slime hops. If you loaded [[studio-palette#ruby|Ruby Arena]], look for `P5` in the second row instead.

```lisp try id=install-slime-drawer live scope=workspace
(progn
  (load "/path/to/generix-handbook/examples/inspect-slimes.lisp")
  (generix.workbench-eval:queue-desktop-command
   (lambda () (uiop:symbol-call :handbook.slimes :install))))
```

## Tips & tricks

Pause Studio to compare a row with **LAB** → **OAM**. The first number identifies the hardware sprite slot. `#1  x 64  y 32  P1` means slot 1 starts at screen pixel (64, 32) and uses sprite palette 1. A row ending in `P3` gives you a reason to inspect that sprite’s attributes before [[studio-palette|editing the palette]] again.

Compare the second row in the Workbench picture with the [[chroma#look|opening picture of Slime Arena]]. Both were sampled on the same paused frame. One view draws a box around a slime. The other prints `#2  x 82  y 44  P1`. The two tools can agree even though neither reads the other's controls.

## Sharp edges {#active}

**Two Studios can fool you.** Opening a second Studio makes it the active one. Clicking back into the first window changes keyboard focus, but **Sample** still reads the second machine. Closing the active Studio selects the first remaining entry in Studio’s list. Keep one Studio open for this exercise. If you see **Load Slime Arena**, load it there and sample again. Rows stay frozen between clicks.

To remove the drawer, replace the buffer with this form and evaluate it **LIVE**. Switch back to **SANDBOX** afterwards. The functions remain available until you quit Generix.

```lisp try id=remove-slime-drawer live scope=workspace
(generix.workbench-eval:queue-desktop-command
 (lambda () (uiop:symbol-call :handbook.slimes :uninstall)))
```

## Under the hood

### Start with one sprite

Open {file:generix/apps/chroma/goal-game.lisp}. Find this expression inside the game definition.

```lisp
(emit-entity-oam-sync 'slime :oam-slot-base 1 :tile 2 :palette 1)
```

The pool holds four slimes. The knight occupies slot 0. {sym:emit-entity-oam-sync} generates a routine called `SLIME_SYNC_OAM` that copies the slimes into slots 1 through 4 of object attribute memory (OAM). Each record holds four bytes in order — y, x, tile and flags.

Open a copy of the example. Its package gives `generix.gbc-studio` the local nickname `gbc`. The first function takes a slot number and a list of sprite objects. Here is the calculation for a sprite you already know is on screen.

```lisp
(let ((sp (find slot sprites :key #'gbc:sprite-index)))
  (format nil "#~D  x ~D  y ~D  P~D"
          slot (- (gbc:sprite-x sp) 8) (- (gbc:sprite-y sp) 16)
          (gbc:sprite-palette-index sp)))
```

`find` calls the function after `:key` on each object and compares the result with `slot`. That lets the list arrive in any order. `format` with `nil` as its destination returns a string. Each `~D` consumes one decimal integer.

Try the bytes `48 72 2 33` on paper. Subtract 8 from x and 16 from y to get (64, 32). The flags byte 33 has bits 5 and 0 set. Bit 5 flips the artwork horizontally. Only the low three bits select the palette, so the answer is still `P1`. See {file:generix/apps/gbc-studio/protocol.lisp} for both calculations.

### Make an honest reading

The complete `slot-line` uses `cond` to handle three exceptions before formatting a position. A missing record gets **missing**. A sprite outside the screen gets **offscreen**. A different tile gets a question mark. Look at the inactive branch in {file:generix/apps/chroma/entities.lisp}. It clears y and leaves the other bytes alone. Checking {sym:sprite-visible-p} before the tile saves you from diagnosing stale artwork. Visibility here means the sprite rectangle overlaps the screen. Other objects can still hide it.

`snapshot` checks for an open machine and the cartridge title `SLIMEARENA`, then reads once.

```lisp
(let ((sprites (gbc:gbc-oam-entries machine)))
  (loop for slot from 1 to 4 collect (slot-line slot sprites)))
```

Every row uses the same list. To adapt this to your own game, change the title guard, slot range and expected tile together. A title check catches an accidental cartridge switch. Two builds can share a title and use different sprite layouts.

### Give the reading a button

`build-drawer` creates four labels. Its local function `sample` keeps a reference to those labels after the builder returns. This is a closure. The live Studio lookup happens inside it, so closing a Studio between clicks leaves the button free to find the next one.

```lisp
(let* ((studio gbc:*active-gbc-studio*)
       (lines (snapshot (and studio (gbc:studio-machine studio)))))
  (dolist (row rows)
    (setf (ui:ui-label-text row) (or (pop lines) ""))))
```

`let*` binds `studio` before computing `lines`. The `and` stops at a missing Studio. `pop` consumes one string per label. A one-line error empties the other three labels. When the list runs out, `pop` returns `nil`. The `or` turns that into an empty string for the label.

{sym:ui-btn} takes a zero-argument function. The builder passes `#'sample` to it. In the final expression, `apply` spreads the list of labels into individual arguments to {sym:ui-col} after the button. Each Workbench gets a fresh column.

### Flag the odd slime

Give the inspector a rule of its own. In your copy, insert this clause immediately before the final `(t ...)` in `slot-line`. Use the same file’s `gbc` nickname.

```lisp
((/= 1 (gbc:sprite-palette-index sp))
 (format nil "#~D  check P~D" slot (gbc:sprite-palette-index sp)))
```

Save and rerun the installation form with the new path. The stock game uses P1 throughout. How can you test a warning without changing a running game? In another **LIVE** buffer, give the formatter a synthetic sprite.

```lisp
(handbook.slimes::slot-line
 2 (list (make-instance 'generix.gbc-studio:gbc-oam-sprite
                        :index 2 :x 104 :y 64 :tile 2 :flags 3)))
```

Expect `#2  check P3`. Change `:flags` to 33 and predict the normal row before evaluating again. The double colon reaches the example’s private formatter for this test. Reinstall the original file to restore its behavior.

## System design

### Decide where the inspector belongs

{sym:define-workbench-drawer} registers a builder under `:handbook-slimes`. In {file:generix/apps/workbench/workbench.lisp}, follow `extension-pane` to see the check for a fresh, unattached widget. A new `extension-frame` encloses your column. Its methods catch layout or drawing errors and replace a broken pane with an error label. Follow `extension-view` to see how Workbench keeps one view per descriptor per window. Reinstalling creates a new descriptor and replaces those views. The example remembers its own descriptor. If a different extension has since claimed the slot, `uninstall` skips the call to {sym:remove-workbench-drawer}.

The installation form loads definitions first. `uiop:symbol-call` resolves the installer by name after the package exists. {sym:queue-desktop-command} moves the registry change onto the UI thread. Button callbacks already run there. Sampling happens on demand, so an idle drawer spends no time reading sprites or formatting rows.

To put the inspector **inside LAB**, open {file:generix/apps/gbc-studio/studio-ui.lisp}. Search for `*studio-tabs*`, `*studio-tab-titles*` and `:inspector-tabs`. Studio builds that ordered set of tab bodies in its own initializer. A new tab needs matching entries, a widget in the same position and a refresh path. The Workbench registry reaches the drawer. Changing LAB requires a Studio source change. See [[studio-design|Studio design]] for the wider boundary.

### Prove the game stays put

The Handbook’s `tests/extension.lisp` builds two views from the registered descriptor and invokes the first button’s callback on a mock machine. It supplies one flipped slime, one using palette 3, one hidden sprite and a stray tile. It checks the other view stayed blank, then simulates a different cartridge title and closes the machine to catch stale rows.

The test compares frame number, running state, ROM, work RAM, video RAM, both palette banks and OAM before and after the click. Those comparisons cover the inspector’s promised read-only behavior on the mock.

In `tests/window.lisp` we open a private Workbench, install the same drawer and invoke its callback with Slime Arena paused in SameBoy. All four rows agree with the raw sprite bytes. Both the frame number and the full 160-byte OAM table stay fixed. We bypass the desktop event queue and disable Workbench session restore and save.

To check the full route on your desktop, record the frame and slot 1 in **OAM**, sample twice and compare. Resume play and sample again. This last step distinguishes a working snapshot from a drawer that always prints the same answer.
