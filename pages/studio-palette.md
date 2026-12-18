---
id: studio-palette
title: "Give one slime a different color"
label: "One red slime"
precis: "Follow a palette edit into RAM. Then change the game so one enemy stays red."
type: task
reader: both
status: draft
part: apps
order: 60
covers:
  - presentation:gbc-vram-tile
  - presentation:gbc-palette
  - sym:gbc-studio-open-palette-in-pal
  - sym:chroma-load-palette-into-editor
  - sym:chroma-workbench-eval-and-patch
  - sym:chroma-hot-patch-palette
  - sym:chroma-commit-editor-to-patch
  - sym:emit-entity-oam-sync
  - mcp:chroma_hot_patch
  - mcp:gbc_screenshot
  - file:generix/apps/chroma/goal-game.lisp
  - file:generix/apps/chroma/assets.lisp
  - file:generix/apps/chroma/visual-editors.lisp
  - file:generix/apps/chroma/live-roundtrip.lisp
  - file:generix/apps/chroma/studio-flows.lisp
requires: [libsameboy]
verified: "2026-12-18 generix@9e4b33b"
---

# Give one slime a different color

The first time we moved a color toward yellow, four enemies changed together. Let's break that link. The trick is to leave green alone. Slime Arena already has a red palette. We need to persuade exactly one slime to use it.

## Read the evidence {#editor}

Return to [[chroma#turn-yellow|the slime experiment]]. Use a single Studio and an expendable, fresh Slime Arena. After you pick a slime, **EDIT PAL** brings up `OBJ_PAL_1`. Before the edit the strip at the bottom of the editor says **SYNCED**. Next to it, in this build of the game, it says `ROM $00:$0C1A`.

Choose swatch **2** and click at the far right of **R5**. The three sliders should now read 31, 28 and 13. Step one frame. The editor says **VRAM MODIFIED**. That label is shared with the sprite editor. In this case the bytes you changed are in the Game Boy's sprite palette memory. The tile drawing is untouched.

Now press **REVERT** and step again. The green is back. There's a subtle question here. How did the editor know which green to put back? You could have loaded an arbitrary ROM, even one Studio has never seen before. The editor made a copy when you chose **EDIT PAL**. Picking an object again and loading its palette again takes a new copy. Do that while the slimes are yellow and you can make yellow the new starting point.

## Decide which copy you want

**To try a color for a few seconds**, edit the swatch and use **REVERT** before you load another palette. The game can also replace your colors when it next loads its own palette data. Slime Arena does that during startup.

**To keep the color in a game you own**, edit the game's source and rebuild. In {file:generix/apps/chroma/goal-game.lisp|Slime Arena}, `ArenaObjPalettes` contains eight groups of four colors. Changing `#38E068` to `#F8E068` in a working copy makes all four slimes yellow on a clean start. The one-slime change below leaves that line alone. {#proof}

**To patch a cartridge image**, read the last section before using **COMMIT->PATCH**. A patch changes bytes in the machine's copy of the ROM and adds an entry to a list you can reverse. **EXPORT** uses the active CHROMA program's assembled bytes. You can therefore see yellow on screen and export a game that starts green.

**To get Lisp for a selection**, first save the contents of **HACK** → **CODE** somewhere safe. **EMIT->CODE** replaces that buffer. It emits a definition for the asset you loaded. You still need to put the relevant change into your game's source.

### Change a drawing instead

Double-click a slime. Studio opens **MAKE** → **SPR** with its tile and palette. Right-click one green square in the enlarged drawing to erase it. Step a frame. Look at the same square on another slime. When you change a tile shared by four sprites you change the *shape* of all four. Press **REVERT** while the original drawing is still loaded and step once more. If you want an individual scar on one enemy, give that enemy its own tile number. For a red enemy the palette number is enough.

## Under the hood

### Read one pixel

The two things you can inspect answer different questions. A {presentation:gbc-vram-tile} carries a bank, an index and an address. A {presentation:gbc-palette} tells you which set of four colors to read and whether it's for the background or for sprites. A color index without that second choice can't tell you the color on screen.

The first two rows of tile 2 in `ArenaTiles` look like this.

```text
..3333..
.312223.
```

Look at the second row. Color 0 is transparent for sprites. The run of three 2s gives three neighboring pixels the green from swatch 2. Two bytes store this whole row. Each byte contributes one bit per pixel, starting at the left with the most significant bit. Separate the low bits of the eight color numbers from the high bits.

```text
color number     0 3 1 2 2 2 3 0
low bits         0 1 1 0 0 0 1 0    $62
high bits        0 1 0 1 1 1 1 0    $5E
```

A tile takes 16 bytes for eight rows. Tile 2 begins 32 bytes into video RAM bank 0. Its second row starts at offset 34. Those `62 5E` bytes stay the same through a palette change. The slot's flags select which four colors the hardware uses to interpret them.

### Give slot 2 palette 5 {#ruby}

In the source find the line that generates the slime drawing routine.

```lisp
(emit-entity-oam-sync 'slime :oam-slot-base 1 :tile 2 :palette 1)
```

{sym:emit-entity-oam-sync} in {file:generix/apps/chroma/entities.lisp|entities.lisp} walks the four entity slots, hiding inactive ones and writing Y, X, tile and flags for active ones. Changing `:palette 1` to `:palette 5` here would give all four slimes the ruby palette. We need one extra decision after the common work.

Make an independent copy of the **entire** `(defchroma-program chroma-slime-arena …)` form from `goal-game.lisp`, ending immediately before `(defun build-chroma-slime-arena`. Name your program `ruby-arena` in place of `chroma-slime-arena`. Leave the cartridge title `SLIMEARENA` alone. Studio's CHROMA system already has the helper defined above the form.

In `MainLoop`, immediately after `(gcall SLIME_SYNC_OAM)` and **before** the audio tick, insert the following expression. There is also a `call-sub` at startup. Leave that one alone.

```lisp
      (asm
        (ld :a (:@ #xFE0B))
        (and-a #xF8)
        (or-a 5)
        (ld (:@ #xFE0B) :a))
```

Save any work first. Follow the clearing and pasting steps in [[chroma-game|Build Latch]] to put your complete revised definition into a fresh **HACK** → **CODE** buffer. This time check for `(defchroma-program ruby-arena …)` at the start. Review the code before **BUILD & RUN**, which evaluates Lisp in the desktop and replaces the running game. Look for `Built & loaded RUBY-ARENA`. Start **RUN** if paused. After the first few turns use **LAB** → **OAM** to check the **Pal** column against the **#** column.

```text
slot                 0    1    2    3    4
Pal                 P0   P1   P5   P1   P1
Tile               $01  $02  $02  $02  $02
```

Why `$FE0B`? The first record begins at `$FE00`. Add eight bytes for two records, then three to reach the flags. The low three bits select a palette. `$F8` preserves the other five bits, including the tile bank and flips. OR puts 5 in the newly cleared bits. Run the change before the common routine and it would be overwritten. Run it once at startup and it would last until the first update. This is why we changed **where the game writes the row**.

You can get the original game back with **OPEN** → **CHROMA** → **Slime Arena** → **LOAD**. The original builder still has its own name. The exercise deliberately ties red to a slot. If the game ever reuses slot 2, the new occupant inherits the color. To make red a property of one enemy, give it a field and use that field in the code that writes each active record. A fixed slot is a good way to prove the idea and a poor way to represent an identity.

### Try a second route from the workbench {#lava}

With the original Slime Arena running in a single Studio, look for `ArenaBgPalettes`. The arena floor alternates between background palettes 0 and 1. We'll change the first two colors in palette 0. Predict which parts of the floor will stay dark.

Use an empty Super-Workbench code buffer. The following command queues work on the desktop. Review it, switch **SANDBOX** to **LIVE**, then choose **EVAL BUFFER**. Only run code you trust in this mode. The isolated sandbox can't reach the game. The Handbook reader never executes the listing.

```lisp try id=lava-floor live scope=snippet
(generix.workbench-eval:queue-desktop-command
 (lambda ()
   (chroma:chroma-workbench-eval-and-patch
    '(defpalette "lava-floor" :bg 0
      '("#401808" "#F08A30" "#5A6C8E" "#161B28")))))
```

Resume or step if paused. Orange lines appear on half the floor tiles. To restore the visible colors replace the first two strings with `#283044` and `#38445E` and repeat. Switch back to **SANDBOX**. Reload the original game before further experiments. Restoring visible bytes leaves a bookkeeping problem we'll examine in [[studio-design|the two-window experiment]].

{sym:queue-desktop-command} moves the edit from the evaluation worker to the UI thread. {sym:chroma-workbench-eval-and-patch} recognizes `defpalette` before ordinary evaluation. The string `"lava-floor"` doesn't have to match any symbol in Slime Arena. `:bg 0` tells the writer where to put the four colors.

## System design

### Two ways to reach the same eight bytes {#writer}

The selection bar in {file:generix/apps/chroma/studio-flows.lisp|studio-flows.lisp} turns **EDIT PAL** into a palette object for the selected sprite. {sym:gbc-studio-open-palette-in-pal} finds the editor. {sym:chroma-load-palette-into-editor} remembers the original four colors, scans the cartridge for their eight bytes and gives the editor its starting values.

After that the pointer handler in {file:generix/apps/chroma/visual-editors.lisp|visual-editors.lisp} can update a single channel. An agent sending {mcp:chroma_hot_patch} through {file:generix/apps/chroma/semantic-debug.lisp|semantic-debug.lisp} supplies all four colors at once. Both paths end at {sym:chroma-hot-patch-palette}. The agent doesn't pass through the editor's selection or its undo snapshot. A swatch on screen can therefore disagree with live memory. Loading the palette again takes a fresh snapshot.

Trace `#38E068` through {sym:rgb888->rgb555}. Discard the bottom three bits of each channel. This gives R=7, G=28, B=13. Pack them as `R + 32 × G + 1024 × B`. The result is `$3787`. Raising R to 31 gives `$379F`. The low byte goes first. The writer sends eight bytes to {sym:gbc-write-region}, beginning at byte 8 of `:obp` because this is sprite palette 1. Only byte 12 changes.

```text
offset in :obp      08 09 10 11 12 13 14 15   (decimal)
before              00 00 FD 7B 87 37 02 11
after               00 00 FD 7B 9F 37 02 11
```

The SameBoy method in {file:generix/apps/gbc-studio/sameboy-backend.lisp|sameboy-backend.lisp} crosses into `gx_gbc_write_region` in {file:generix/c/gbc_sameboy_shim.c|the C shim}. If your bytes look right but the picture hasn't changed, check the next rendered frame and then the palette cache refresh in the shim. You can capture the game display with {mcp:gbc_screenshot}.

### What did the commit commit? {#ledger}

We ran both branches of this experiment in `tests/window.lisp`. The first time **REVERT** returned the slimes to green. The second time we committed the yellow edit. Here are the values for swatch 2 after each operation, with no game restart in between.

```text
Operation              Live color    Machine ROM   Builder ROM   Revert target
Load the palette         3787           3787          3787          3787
Press R5                 379F           3787          3787          3787
Commit to patch          379F           379F          3787          379F
Revert in PAL            379F           379F          3787          379F
Disable ROM patch        379F           3787          3787          379F
```

{sym:chroma-commit-editor-to-patch} in {file:generix/apps/chroma/live-roundtrip.lisp|live-roundtrip.lisp} searches for the original eight bytes and uses the first match. Our match began at `$0C1A`. A match is evidence. Another asset can contain the same bytes, and a compressed asset might never occur verbatim. Inspect the address before relying on it. A successful commit advances the editor's snapshot. **REVERT** now means “restore the committed yellow.”

To disable the patch while the same game is still loaded, open **HACK** → **PATCH**. Click its ledger row once and look for **OFF**. The patch ledger records the original and replacement ROM bytes. {sym:chroma-toggle-rom-patch} can restore those original bytes. The game copied the palette out of the ROM earlier, so disabling the patch leaves the on-screen copy yellow. Start the original game afresh to reload its colors. For a lasting source change, rebuild from the edited source and verify a clean boot of that artifact.

## See also

- [[studio-live|Change code while a game runs]] to discover a different rule for replacing a procedure.
- [[studio-design|Investigate the palette writer]] with two games in the same Lisp image.
