---
id: studio-frame
title: "How a key press becomes a frame"
label: "One frame"
precis: "Follow the Right key from the desktop to the knight’s next step in Slime Arena."
type: concept
reader: both
status: draft
part: apps
order: 30
covers:
  - sym:gbc-studio-tick
  - sym:gbc-set-button
  - sym:gbc-step-frame
  - sym:gbc-blit-screen
  - sym:gbc-machine-protocol
  - file:generix/apps/gbc-studio/sameboy-backend.lisp
  - file:generix/c/gbc_sameboy_shim.c
requires: [libsameboy]
verified: "2026-12-18 generix@2f70796"
---

# How a key press becomes a frame

The knight in Slime Arena moves one and a half pixels at a time. The screen has no half pixels. Where does the other half go?

You can work this out with the game paused. You’ll need a running copy of Slime Arena in CHROMA Studio, a few seconds of play and a way to count frames. The game provides its own counter. The emulator provides another. Seeing them disagree will tell you something about both.

## Walk two frames

1. Open CHROMA Studio and choose **OPEN** → **CHROMA** → **Slime Arena** → **LOAD**. Press **RUN** if the machine is paused. If you see moving squares on a checkerboard, see [[chroma#no-libsameboy|the emulator setup notes]]. Wait for the knight and four slimes to appear. Leave the controls alone so the knight stays at his starting position.
2. In **DEBUG** view, press **PAUSE**. The button now says **RUN**. Find **FR** in the strip under the game and write down the number. Click the game screen once. You can change the selection, move the window or change its scale. Check **FR** again. You’ve seen the window draw the same instant several ways.
3. Hold the **Right arrow**. Count to two without touching the transport controls. The knight stays still. Keep holding Right and press **F6** once. This is the keyboard equivalent of **+1F**. Watch **FR** advance by one. Press **F6** a second time, then release Right.
4. The knight should now be three game pixels farther right. Press **+1F** twice with no direction held. The slimes carry on with their patrol. The knight keeps his new position.

If the motion is hard to see, repeat with more magnification. To return to the starting point, **RST** resets the game and clears rewind history. Press **RUN**, wait for the arena, then pause again. Keep the game screen focused for keyboard input. An arrow key in a text field can move a cursor instead.

### Measure the movement in memory {#motion}

After **RST**, press **RUN**, let the slimes move for a few seconds without touching a direction, pause and select **LAB** → **Memory** → **WRAM**. The first line starts at `$C000`. These are hexadecimal addresses. The two-digit numbers after the address are the bytes the game can read and write. Count from zero. The first byte is the game’s frame counter and the next two hold the current and previous button samples.

Click once on the game to give it keyboard focus. Hold Right through two separate presses of **F6**. Watch the second and third bytes change from `00 00` to `01 00` to `01 01`. The knight moved twice although you only pressed Right once. On the same row, look five bytes past the start, at `$C005` and `$C006`. Those two bytes went from `00 30` through `80 31` to `00 33`. That disappearing `80` is the half pixel. Release Right and step twice more. You should see `00 01` and then `00 00`.

That last pair explains why a short tap can disappear. If you press and release Right while paused, then advance a frame, the game samples a released button. A recording of desktop key events would prove that you tapped it. A recording of the game’s button samples would show no press at all.

### Compare the counters {#counters}

While paused, write down **FR** and the first byte at `$C000`. Press **REW** twice, checking both readings after each press. The second snapshot should take the game counter back four turns from the first. **FR** stays put. The snapshot restores the cartridge’s work RAM. The emulator keeps its own count of display frames it has completed. [[studio-debug|Catch the knight before he moves]] uses this distinction to replay a turn.

We tripped over this difference when we tried to reproduce the [[chroma#look|opening picture]] on a fresh install. With SameBoy’s fast boot image, at display frame 176 the game counter read `$9F` (159) and sprite 2 was at (82, 44). With the standard boot image, frame 176 showed an empty sprite table. The same game turn arrived on frame 349. Both machines agreed on all twenty bytes for the first five sprites. If you’re writing a test, wait for the game to finish startup and check what you can see in game memory. The one-byte counter wraps after 255, so check more than the counter alone.

## Under the hood

### Read the game once from top to bottom

Look up `MainLoop` in {file:generix/apps/chroma/goal-game.lisp}. This is CHROMA source. The calls in that loop turn into instructions for the Game Boy CPU, the SM83. The desktop can be busy redrawing windows while that CPU is waiting in `HALT`.

The display enters vertical blanking, or VBlank, after drawing the visible lines. Slime Arena arranges for a VBlank interrupt to run `VBlankHandler`. The handler sets a flag in work RAM and returns. The main loop checks that flag, clears it and increments `game.frame` before calling `ReadJoypad`. This gives us a place to stop between counting a turn and taking input. We’ll use it in [[studio-debug|the debugger exercise]].

Inside `ReadJoypad`, the previous button sample moves into `prev-joypad`. The code emitted by `read-joypad-mask` in {file:generix/apps/chroma/macros.lisp} selects the direction keys and the action buttons in turn through the joypad register at `$FF00`. A pressed switch reads low. The code complements the bits and combines the two groups into a byte in which a set bit means pressed. Right occupies bit zero. That explains the `01` at `$C001`.

`UpdatePlayer` tests the current bit on every turn. Find the line that adds `1.5` to `player.x`. The type of X, `:fixed8.8`, reserves eight bits for a fraction. Think of each pixel as 256 units. A step adds 384 units, or `$0180`. Starting at 48 pixels, the arithmetic goes like this.

```text
                     stored X       pixels      X sent to sprite
Start                  $3000         48             $30
After one Right        $3180         49.5           $31
After two Rights       $3300         51             $33
```

`SyncPlayerOam` takes the high byte and writes it to `$FE01`, the horizontal coordinate of sprite zero in object attribute memory (OAM). The low byte stays in work RAM. Memory shows the low byte first, so `80 31` represents `$3180`. Its two halves add up to the extra pixel on the second turn. You can verify the last column by selecting **Memory** → **OAM** and reading the second byte of the first row. Compare differences in X, since the hardware uses an offset for sprite coordinates.

At the right wall the experiment changes. `UpdatePlayer` clamps X to 152. Right can stay set in memory and the slimes can keep moving while the knight stands still. You now have a way to tell a movement rule from a lost key.

### Follow the key from the other end

Open {file:generix/apps/gbc-studio/studio-ui.lisp} and find `%keysym->gbc-button`. Both the Right arrow and D map to `:right`. The screen’s key handler updates a keyboard mask and calls {sym:gbc-set-button}. Holding a direction works with keyboard repeat disabled. The bit stays high until a release clears it.

Follow the writer for `gbc-key-mask` in {file:generix/apps/gbc-studio/sameboy-backend.lisp}. The C entry point `gx_gbc_set_key_mask` passes the mask to SameBoy. That’s as far as the key handler needs to go. The cartridge will read the emulated joypad when its own instructions reach `ReadJoypad`. That lets you hold Right indefinitely while paused, then decide exactly when to sample it.

## System design

### Who owns the clock?

A desktop poll gives Studio a chance to run. Studio decides how many frames are due. SameBoy determines when the emulated display reaches VBlank. Slime Arena decides what to do with that interrupt. Keep those decisions separate when tracing a slow frame.

Start at {sym:session-step} in {file:generix/lisp/session.lisp}. It calls {sym:poll-session} before waiting for events. An open, running Studio requests high-rate polling. In that mode the session caps its requested wait at two milliseconds and polls again after the wait, before draining input events. A key delivered during that drain can first affect a later machine step. Two milliseconds limits a wait request. It gives no guarantee about the duration of all the work around it.

The poller registered in `studio-ui.lisp` calls {sym:gbc-studio-tick} with a null tick argument. For each open running machine, `%studio-tick-running` compares host time with a deadline. The nominal period is about 16.74 milliseconds at 59.7275 frames per second.

- **First poll after RUN** takes one step and sets the next deadline. Subsequent early polls do no frame work.
- **A little late** means Studio can take up to two due steps, advancing the deadline by a period each time. For instance, if the deadline was 17 ms and the poll arrives at 36 ms, both the 17 ms and roughly 34 ms steps are due. The next deadline stays near 50 ms.
- **More than three periods late** means Studio takes one step and starts timing again from now. Paying back every missed frame after a long stall would keep the desktop busy catching up.

Fast-forward multiplies the due count, with a ceiling of four forward steps per poll. One poll can therefore show you the result of several game turns. When writing a test, take care with the optional tick argument. An explicit tick selects a separate path that requests one step for a changed tick value. Passing a sequence of timestamps there won’t exercise the desktop’s catch-up calculation.

### Where a frame ends

The operation {sym:gbc-step-frame} belongs to {sym:gbc-machine-protocol}. The SameBoy method calls `gx_gbc_step_frame` in {file:generix/c/gbc_sameboy_shim.c}. The C loop calls `GB_run` until a VBlank callback, a debugger stop or a cycle limit. The callback marks the boundary and increments the counter shown as **FR**. The game CPU may still have interrupt handling to do. The desktop can return from a frame step before the cartridge counts that VBlank.

Lisp receives a stop event. A breakpoint, a read or write watchpoint, or an error interrupts the running batch and stops audio. On the ordinary path Studio samples rewind history after each step. After the batch it advances a revision number and refreshes the views. The screen draws from the latest 160 by 144 framebuffer. At ordinary display scale {sym:gbc-blit-screen} copies and scales the pixels into a clipped canvas. Higher display densities have separate scaling paths. Drawing that buffer again runs no cartridge code.

### Diagnose a hitch

First try **+1F** while paused. A stop reported in **LAB** → **Breaks** can explain why a requested frame never completed. If **FR** advances and the knight alone sticks, compare the button sample, player position and OAM in that order. If the slimes also hesitate during **RUN**, try **1x** and compare **PLAY** with **DEBUG**. The same scheduler drives both. A difference points toward work in active inspectors or drawing. To investigate in code, time three points in `%studio-tick-running` with `get-internal-real-time`. Record entry, the return from the last frame step, and the end of `%studio-sync`. Keep the number of steps with each sample. Compare single-step batches first. A long gap between one exit and the next entry sends you back to the session loop. A long first interval includes emulation and any rewind captures. A long second interval points to refreshing the views. Actual canvas drawing happens later, so the last measurement alone can’t rule out a rendering problem.

Two useful controls can mislead you. **REW** restores saved machine state, so a new drawing can show an older game turn. And the software mock in {file:generix/apps/gbc-studio/protocol.lisp} increments its own frame count, writes a byte at `$C000` and repaints a test pattern. Even a changing counter can look convincing. The Right experiment tests the whole path, including whether the cartridge actually ran.
