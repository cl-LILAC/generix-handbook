---
id: chroma-game
title: "Build Latch, a one-button timing game"
label: "Build Latch"
precis: "Draw a rail, send a spark across it and judge a catch with one button."
type: task
reader: both
status: draft
part: apps
order: 50
covers:
  - sym:read-joypad-mask
  - sym:code-editor-build-and-run
  - sym:deftileset
  - file:generix/apps/chroma/macros.lisp
  - file:generix/apps/chroma/code-editor.lisp
requires: [libsameboy]
verified: "2026-12-17 generix@12362c3"
---

# Build Latch, a one-button timing game

A lilac spark runs along a rail. Hold the Game Boy **A** button to catch it. If its center lands inside the blue gate, the spark glows green. Miss and it glows amber. Release to try again. You can build the entire game in CHROMA Studio with four little drawings, one byte of working memory for the position and no external art. {#latch}

## Set up the cartridge

Press {key:open-meta-run}, type `CHROMA Studio` and choose CHROMA Studio. In **DEBUG**, open **HACK** → **CODE**. Save any work you want to keep, including the running cartridge. A build evaluates Common Lisp in your desktop and replaces the game on the machine. Use only code you trust. For play you need the emulator described in [[chroma#no-libsameboy|the setup notes]].

To play first, open `examples/latch.chroma.lisp` in the Handbook checkout with a text editor. To write your own, make a new file and append the five listings below in order, leaving a blank line between them. The first listing opens one large expression. The final parenthesis arrives in the fifth listing.

Keep your edits in the external file. If **CODE** still holds **DEMO** or **QUEST**, replacing the text leaves the original file path in place. **SAVE** in **CODE** or `:w` can overwrite that source. The main toolbar’s **SAVE** saves a Studio session.

To load either file, click inside Studio’s code editor. With the default editor keys, press `Esc`, then `gg` to go to the top. Press `V`, then `G` to select through the last line. Check the selection and press `d` to clear the buffer. This replaces the clipboard, so copy your complete file **after** clearing. Return to the empty buffer, press `i` and paste with `Ctrl+V`. Press `Esc`. Check that the first two forms begin with `in-package` and `defchroma-program latch` before you build. If the old text came back, clear the buffer and copy the file again. Repeat this transfer after each edit to the external file.

```lisp
(in-package #:generix.chroma)

(defchroma-program latch
    (:title "LATCH" :cgb-mode :cgb-only :mbc :mbc5 :ram-size 0)
  (defwram-var SparkX 1 :fixed-address #xC000)
  (definterrupt +vec-vblank+ LatchBlank (reti))
  (defproc LatchEntry (:fixed-address #x0100)
    (nop)
    (jp LatchStart))
```

The processor starts the cartridge at address `$0100`. It spends one instruction doing nothing with `nop` and jumps past the header to `LatchStart`. The code also names a byte of work RAM `SparkX`. The dollar sign marks hexadecimal in this chapter. Type `#x` in the code. Plain numbers like `80` are decimal.

## Draw the rail and spark

Each pair of lines inside the tile list is an eight-row drawing. Read four rows across, then the next four. A dot selects color zero. The digits select one of the other three colors. Try sketching the fourth tile on squared paper before you run it.

```lisp
  (deftileset 'LatchTiles
    '(("........" "........" "........" "........"
       "........" "........" "........" "........")
      ("........" "........" "........" "11111111"
       "11111111" "........" "........" "........")
      ("33333333" "12222221" "12222221" "12222221"
       "12222221" "12222221" "12222221" "33333333")
      ("...11..." "..1221.." ".122221." "12233221"
       "12233221" ".122221." "..1221.." "...11..."))
    :bank :rom0)
  (defpalette 'LatchSky :bg 0
    '("#101830" "#486098" "#285078" "#90D8F8") :bank :rom0)
  (defpalette 'LatchLight :obj 0
    '("#000000" "#504898" "#C8C0F8" "#FFFFFF"
      "#000000" "#804018" "#FF9830" "#FFF8B8"
      "#000000" "#186848" "#38F898" "#E8FFF8") :bank :rom0)
  (defdata GateRow (:bank 2 :fixed-address #x4120)
    (db 1 2 1))
```

Count from zero. Tile 0 is empty sky, tile 1 is the rail, tile 2 is the gate and tile 3 is the spark. The three numbers in `GateRow` put a gate between two pieces of rail. Each group of four colors in `LatchLight` supplies one version of the spark. The dot pixels of a sprite let the rail show through.

## Set the stage

During part of each scanline the display hardware has exclusive access to video memory. Switch the display off safely for the long startup copy. Reset scrolling so the top left of the map coincides with the top left of the screen.

```lisp
  (defproc LatchStart (:fixed-address #x0150)
    (di)
    (ld :sp #xFFFE)
    (lcd-off-safe)
    (xor-a :a)
    (ldh (:ff00+ +rSCX+) :a)
    (ldh (:ff00+ +rSCY+) :a)
    (ldh (:ff00+ +rVBK+) :a)
    (fill-bytes +oam-base+ 0 160)
    (copy-bytes LatchTiles +vram-tiles+ 64)
    (fill-bytes +vram-map0+ 0 1024)
    (fill-bytes #x9900 1 20)
    (with-rom-bank 2
      (copy-bytes GateRow #x9908 3))
    (ld :a 1)
    (ldh (:ff00+ +rVBK+) :a)
    (fill-bytes +vram-map0+ 0 1024)
    (xor-a :a)
    (ldh (:ff00+ +rVBK+) :a)
    (load-cgb-bg-palettes LatchSky 8)
    (load-cgb-obj-palettes LatchLight 24)

    (ld :a 80)
    (ld (:@ #xFE00) :a)
    (ld :a 8)
    (ld (:@ SparkX) :a)
    (ld (:@ #xFE01) :a)
    (ld :a 3)
    (ld (:@ #xFE02) :a)
    (lcd-on #x93)
    (xor-a :a)
    (ldh (:ff00+ +rIF+) :a)
    (ld :a 1)
    (ldh (:ff00+ +rIE+) :a)
    (ei)
    (jp LatchFrame))
```

The screen shows twenty tiles across. We lay twenty pieces of rail on row 8, then replace three pieces starting at column 8. You should see the gate in column 9, one tile to the left of the screen’s vertical center line. The spark starts over the first eight pixels of the rail.

## Take one step

```lisp
  (defproc LatchStep (:fixed-address #x0300)
    (ld :a (:@ SparkX))
    (inc :a)
    (cp-a 161)
    (jr :c .keep)
    (ld :a 8)
    (label .keep)
    (ld (:@ SparkX) :a)
    (ret))
```

Read this as a rule for the next position. Add one. Keep the result if it is below 161. Otherwise return to 8. The visible left edge starts eight pixels behind the hardware coordinate, so those limits give a complete trip between the edges of a 160-pixel screen. [[chroma-cartridge|Follow a CHROMA instruction into a cartridge]] follows the fourteen bytes of this procedure through the assembler.

## Add the button

```lisp
  (defproc LatchFrame (:bank :rom0)
    (halt)
    (nop)
    (read-joypad-mask)
    (and-a #x10)
    (jr :nz .held)
    (call-sub LatchStep)
    (xor-a :a)
    (jr .paint)
    (label .held)
    (ld :a (:@ SparkX))
    (cp-a 76)
    (jr :c .miss)
    (cp-a 84)
    (jr :nc .miss)
    (ld :a 2)
    (jr .paint)
    (label .miss)
    (ld :a 1)
    (label .paint)
    (ld (:@ #xFE03) :a)
    (ld :a (:@ SparkX))
    (ld (:@ #xFE01) :a)
    (jp LatchFrame)))
```

The first branch is the game’s central decision. With **A** released, move and pick palette zero. With **A** held, skip movement and compare the current position with the two edges of the gate. Both paths meet at `.paint`. There we send the palette and position to the same sprite.

## Try it

1. Load your finished file as described above and click **BUILD & RUN**. Look for `Built & loaded LATCH` and a size of 65,536 bytes. Start **RUN** if paused. Click the game screen to give it keyboard focus. You should see one lilac diamond crossing a horizontal rail.
2. Hold `Z` or `J` while the spark is far from the gate. Both keys map to Game Boy **A**. Keep holding for longer than a trip across the screen. The spark should stay amber in exactly one place. Release and watch it resume from that spot.
3. Hold again as the center reaches the gate. Green means you caught it. A catch lasts for as long as you hold the button. Can you catch it on three consecutive trips?

## Move the gate

Move the three-tile strip four columns to the right. Change `#x9908` to `#x990C` and build again. Try a catch in the new gate. Amber? Try the empty rail where the old gate stood. A green spark there tells you the drawing moved while the scoring rule stayed behind.

Each column spans eight pixels, so add 32 to both comparisons in `LatchFrame`. Replace `76` with `108` and `84` with `116`. Rebuild. Test both locations again. The new gate should award green and the old spot amber. Save that version separately. For the remaining experiments return to the original file with the gate strip at `#x9908` and comparisons against `76` and `84`.

## Sharp edges

- **Letters appearing in the listing?** Click the game screen. If you typed into the editor, undo that edit before rebuilding.
- **Assembled but no game?** A build can assemble a ROM without an attached machine. Check the status strip for `loaded` and confirm you have libsameboy.
- **Unexpected end of file?** Check the last line. Three closing parentheses finish the jump, the frame procedure and the program.

## Under the hood

### Stop at the first visible result

To separate drawing from movement, temporarily replace the whole fifth listing with this stationary loop. The final parenthesis still closes the program.

```text
  (defproc LatchFrame (:bank :rom0)
    (halt)
    (nop)
    (jp LatchFrame)))
```

Paste the revised file, press **BUILD & RUN** and press **RUN** if paused. When the stationary spark appears, press **PAUSE**. You now have a test card. A misplaced gate here rules out the button logic. A correct rail with a missing spark points to the sprite setup. Open **LAB** → **Memory** → **OAM**. Check the four bytes starting at `$FE00` in object attribute memory, or OAM. You want `50 08 03 00` in hex. They mean Y=80, X=8, tile 3, palette 0. Subtract 16 from Y and 8 from X to place the top left pixel at screen position (0, 64). The rail also begins at Y=64 because row 8 starts eight tiles down.

Restore the original loop and paste the complete file back into **HACK** → **CODE**. Press **BUILD & RUN**, then **RUN** if paused. Once the spark moves, press **PAUSE**. Open **LAB** → **Memory** → **WRAM** and step with **+1F**. On an ordinary moving frame the value at `$C000` increases by one. Switch to **OAM** without stepping again. The same value reaches `$FE01` when the frame paints. The wrap goes from `A0` to `08`. See [[studio-debug|the debugger exercise]] for the difference between a frame and one instruction.

### Derive the hit test {#gate}

Our eight-pixel spark has two middle columns. Choose the right one as the measuring point. The left edge is `SparkX - 8`, so the point is `SparkX - 4`. The gate covers screen X values 72 through 79. Add four to get raw X values 76 through 83.

`cp-a` sets flags as if it subtracted its operand from the accumulator, leaving the accumulator unchanged. For these unsigned bytes the carry flag means a borrow, hence “below.” The first comparison rejects anything below 76. The second rejects anything at or above 84. Test 75, 76, 83 and 84 on paper. Only the middle pair win. At one pixel per frame that gives you eight chances per trip.

### Follow the button to the palette byte

The screen widget in {file:generix/apps/gbc-studio/studio-ui.lisp} translates key events into button state. On the cartridge, {sym:read-joypad-mask} selects each half of the joypad through `$FF00`, reads the active-low signals and complements them. It places the four action buttons in the high half of the result. Bit 4 means **A**. The instruction `(and-a #x10)` keeps only that bit. A nonzero result takes the held branch.

The register named A also holds the chosen palette for a moment. Storing it at `$FE03` before fetching X matters. Reverse those two operations and the X coordinate becomes the sprite’s attribute byte. Some values would select another video bank or flip the image. A visual glitch can be a register lifetime bug.

## System design

### Decide who owns each byte

The cartridge owns the tile patterns. At build time {sym:deftileset} encodes each tile in 16 bytes. At startup the processor copies 64 bytes to video RAM. The map at `$9800` holds indices into those patterns. Each row has space for 32 indices even though the screen shows only 20. That gives `$9800 + 8 × 32 = $9900` for our rail. A second bank of video RAM holds attributes at the same addresses. Clearing those bytes selects the first background palette and tile bank.

The moving spark has a different lifetime. Its position in work RAM survives from one frame to the next. OAM gets a copy for display. That separation lets the game compare a position even when the display hardware restricts access to OAM. You can hide the sprite and keep the simulation running.

### Give the frame a clock

The program enables only the vertical blank interrupt. Between frames the processor sleeps in `halt`. When the display finishes the visible scanlines, the processor visits the interrupt vector at `$0040`. Our handler returns immediately with `reti`, which also re-enables interrupts. The short input and drawing pass runs in the blank interval.

If you add several moving objects, budget time for those writes. One way to scale up is to prepare a full OAM image in work RAM during the visible frame and transfer it during blanking. Look for `install-oam-dma-hram` and `trigger-oam-dma` in {file:generix/apps/chroma/macros.lisp}. Adding a second interrupt source also changes the design. A wake-up could then mean something other than a new frame. The game in {file:generix/apps/chroma/goal-game.lisp} sets a flag in its vertical blank handler and checks the flag after waking.

### Make the next change cheaper

The moving-gate exercise exposes one design flaw. The tile address and both comparison constants describe the same target. Pick a single gate column `g` in the Lisp builder. Derive the strip address as `$9900 + g - 1` and the two limits as `8g + 4` and `8g + 12`. For a complete three-tile strip, allow columns 1 through 18. Verify the formulas for 9 and 13 before changing the builder. You can pay for that arithmetic once while assembling the cartridge.

In a copy of the original game, insert the following opening lines immediately before `(defproc LatchStart …)`. This `let*` belongs **inside** `defchroma-program`. It will enclose `LatchStart`, `LatchStep` and `LatchFrame`. Leave all three procedures in place. Add one closing parenthesis at the end, making the last line `(jp LatchFrame))))`.

```lisp
  (let* ((g 9)
         (strip (+ #x9900 (1- g)))
         (lower (+ (* 8 g) 4))
         (upper (+ lower 8)))
    (assert (<= 1 g 18))
```

Make three substitutions. In `copy-bytes GateRow` replace `#x9908` with `strip`. In `LatchFrame` replace `(cp-a 76)` with `(cp-a lower)` and `(cp-a 84)` with `(cp-a upper)`. Use **BUILD & RUN** on the complete definition. The game should feel exactly the same. Now change only `(g 9)` to `(g 13)` and rebuild. Try the old and new gates.

Where did the multiplication go? In {file:generix/apps/chroma/sm83-asm.lisp}, `%compile-chroma-expr` recognizes a Lisp lexical variable in the assembler's environment. When the builder runs, `upper` already has a value. The assembler puts that number into the comparison instruction. The Game Boy never runs the multiplication. If you extract `LatchFrame` as a separate top-level form it loses those bindings. Keep that in mind for [[studio-live|live editing]].

We compared the whole cartridge in `tests/language.lisp`. Column 9 gave exactly the same 65,536 bytes as the original source. Column 13 changed three bytes apart from the global checksum. Match the numbers to the three edits you made by hand. All values in the table are hexadecimal.

```text
ROM offset    g = 9    g = 13    meaning
$01A5           08        0C     low byte of $9908 or $990C
$029D           4C        6C     first catch position, 76 or 108
$02A1           54        74     first miss on the far side, 84 or 116
```

## See also

- [[chroma-cartridge|Follow a CHROMA instruction into a cartridge]] follows the actual bytes in this game.
- [[studio-frame|How a key press becomes a frame]] traces a frame on the desktop side.
- [[studio-palette|Studio palettes]] follows a palette through the display.
- [[studio-live|Live editing]] explores which edits can survive a running game.
