---
id: chroma
title: "Inside CHROMA Studio"
label: "Meet Studio"
precis: "Pick a slime. Follow its position, picture and color into three different memories."
type: task
reader: both
status: draft
part: apps
order: 10
covers:
  - app:gbc-studio
  - app:chroma-visual-studio
  - cmd:open-gbc-studio
  - cmd:open-chroma
  - cmd:open-chroma-visual-studio
  - cmd:open-in-gbc-studio
  - sym:gbc-studio-hit-test-screen
  - file:generix/apps/chroma/goal-game.lisp
requires: [libsameboy]
verified: "2026-12-18 generix@023ee1c"
---

# Inside CHROMA Studio

Click a green slime. You get one little box around it. Change its green to yellow and all four slimes turn yellow. The knight stays gold.

Export the game now and the slimes come back green. Which copy of the color did you edit? What would it take to turn only one slime red? {#look}

## Find the four slimes {#first-run}

**CHROMA Studio** runs and inspects Game Boy and Game Boy Color cartridges in Generix. **CHROMA** is the language we'll use to build one. The game we need for our first experiment comes with Generix. The window pictures in this chapter show the actual Studio controls with that game running in the SameBoy emulator. You can follow them on a machine without Generix.

1. In Generix press {key:open-meta-run} to open Meta-Run. Type `CHROMA Studio` and choose {app:gbc-studio}. Start with one fresh window. {app:chroma-visual-studio} opens a separate set of drawing tools.
2. Click **OPEN**. In the picker choose **CHROMA**, select **Slime Arena**, then **LOAD**. If the top button says **RUN**, press it. Wait for a knight and four moving green slimes. Now press **PAUSE**. The same button reads **RUN** again.
3. Check that the mode button reads **DEBUG**. If it says **PLAY** or **BLINK**, click until it reads **DEBUG**. Choose **LAB** at the top of the right pane and then **OAM**. Click once in the middle of a slime on the left.

Look below the playfield for the selected object. In this capture the strip reads `OAM #2 (82,44) tile=$02 B0 P1`. Yours can have a different number and position. If you see a tile alone, you hit the floor. If the right side shows a drawing grid, your second click opened the sprite editor. Return to **LAB** → **OAM**.

## Read the row {#row}

OAM stands for **object attribute memory**. It's a table the Game Boy display hardware reads to place small pictures called sprites. Slime Arena uses five of the forty slots. Four rows say tile `$02`, bank `B0`, palette `P1`. One says tile `$01` and palette `P0`. Before changing a color, try to identify the knight in that table. The rows can appear in screen order, so use the number in the first column.

There are three different answers to “which slime?”

- **Which copy?** Slot 2 has its own position in OAM. Press **+1F** a few times. Watch the X and Y columns. A slime can move without changing its picture.
- **Which drawing?** Tile `$02` in video RAM holds a pattern of numbers. Each number chooses one of four colors. A pixel in that pattern can say “color 2” without naming a shade of green.
- **Which paint?** Palette 1 in sprite palette RAM holds the four colors. All four slime rows ask for the same palette. The knight asks for another.

The 2 in slot 2, the 2 in tile 2 and the 2 on a swatch are a coincidence. They index three different things. Pick a different slime. Only the first of those three numbers has to change.

## Test your prediction {#turn-yellow}

1. Click the slime again if it moved. Press **EDIT PAL** below the game. The right pane switches to **MAKE** → **PAL**. Check that the heading says `OBJ #1`. The editor numbers swatches from zero. Click **2**, the green third swatch.
2. Click the far right of the **R5** bar. You'll see a yellow swatch. Press **+1F** once so the game draws with the new colors. Count the yellow slimes and check the knight.
3. Click **REVERT** at the bottom of the editor while this palette is still selected. Press **+1F**. The green returns. If you've already changed selections, load Slime Arena again for a fresh start.

Try to turn **only one** slime red. The bar can't do that on its own. You'll need to give that slime a separate palette number and put red into that palette. Change only its OAM row and the next time the game writes all five rows, your choice can disappear. Already we're asking a question about code. Who writes the rows?

## If the window looks different {#no-libsameboy}

**Moving squares or a test pattern.** Generix can open a mock machine when the SameBoy library is unavailable. It can draw a screen and answer inspection requests. It can't run Slime Arena. For a development checkout, install the RGBDS tools and run `make lib bootroms` in SameBoy. Then run `make gbc SAMEBOY_DIR=/path/to/SameBoy` in Generix, substituting the actual path. Check that `build/libgenerix_gbc.so` exists. The build can skip it if the library is missing. If you built the shim before the boot ROMs, set `GENERIX_GBC_BOOT_ROM_DIR` to SameBoy's `build/bin/BootROMs` directory. Start a new Generix process with that build. See [[studio-anatomy#backend|how Studio chooses its machine]].

**A big playfield with no table.** Use the mode button to return to **DEBUG**. A view mode changes how much room the game gets. A deck, such as **LAB**, **MAKE** or **HACK**, chooses the tools on the right. A tab, such as **OAM**, chooses one of those tools. The game keeps its place through all three choices.

**Opening your own game.** The [[files#game|file browser]] can send a `.gb` or `.gbc` file to Studio. Save your current work first. Opening a game can replace the active cartridge on another Activity without a confirmation. For a clean start copy only the ROM into a fresh writable directory. An adjacent `.chroma-session.sexp` file can restore earlier work, including enabled patches. Closing the window can write that companion file. See {file:generix/apps/chroma/session-store.lisp}. A cartridge can provide all the bytes the machine needs without providing the CHROMA source, names or layouts the other tools use. Some tools will know much less about it.

## Under the hood

### Decode four bytes yourself

Take the selected slime in our capture. The Game Boy puts its first sprite at address `$FE00`. Each slot uses four bytes. Slot 2 begins at `$FE00 + 2 × 4 = $FE08`. Choose **LAB** → **Memory** → **OAM**. Count eight bytes from `$FE00` on the first row. Here are the four bytes from our capture in hexadecimal. Your position depends on the frame. The [[studio-frame#counters|two counters]] explain why this picture can arrive later on a fresh install.

```text
address     FE08   FE09   FE0A   FE0B
value         3C     5A     02     01
meaning        Y      X   tile   flags
decimal       60     90      2      1
```

The hardware counts from a point above and to the left of the visible display so that sprites can slide offscreen. Subtract 16 from Y and 8 from X. Our eight-pixel square starts at (82, 44). **OAM** already displays these screen coordinates. Subtracting again would put the box in the wrong place. It covers columns 82 through 89 and rows 44 through 51. The game is 160 by 144 pixels even when Studio draws it at three times that size.

Given a click at game pixel (86, 48), {sym:gbc-studio-hit-test-screen} walks the sprite records and finds a visible rectangle containing the point. If none matches, it uses the scroll registers and background map to find a tile. A click in a transparent corner of the sprite can still select it. Try predicting the result for (89, 51) and for (90, 51). The first point is inside. The second point is one column beyond the right edge.

### Where does the enemy live?

Open {file:generix/apps/chroma/goal-game.lisp|Slime Arena's source} and find `emit-entity-oam-sync`. Trace the inputs to that code. The game's positions live in work RAM. It uses them to write sprite records for the display. You found the display's copy of a position by clicking a picture. You still need to find the game variable if you want a lasting change in movement.

There's a useful reverse experiment in [[studio-frame|One frame]]. The knight can move a pixel and a half in a turn. Its sprite can move only a whole number of pixels. We can see both answers for the same turn by reading two different addresses.

## System design

### Two programs run when you open a game

Generix runs on your computer. Its Lisp image contains the window, the buttons and the CHROMA compiler. SameBoy emulates a much smaller computer. When Slime Arena is playing, its processor fetches Game Boy instructions from a cartridge image. The compiler can finish its work before the first slime moves.

```text
Common Lisp in Generix                  Emulated Game Boy Color
──────────────────────                  ───────────────────────
game definition → CHROMA → ROM bytes → cartridge → CPU
                                                   ↓
Studio window ← machine interface ← screen, registers and memory
      └──────── machine interface → buttons, stepping and writes
```

Pause stops the emulated processor. The Lisp image keeps handling clicks, so you can walk through memory or change colors. The converse is equally useful. You can run the Game Boy with no Studio window at all. The [[studio-automation|experiment with an agent]] uses the same game to prove it.

Here's how to decide where to change something. If the knight should move more slowly **on a cartridge**, edit the game. If you'd like to see the fractional part of its position **while debugging**, teach an inspector to read memory. If the inspector and an agent both need that answer, decide whether the interpretation belongs to the game's data description or to a shared machine operation. We'll make that choice concrete in [[studio-extension|Build an inspector]].

## See also

- [[studio-keys|Change a binding]] if you want a faster way into Studio.
- [[studio-anatomy|Take the window apart]] to see how Generix creates and wires it.
- [[chroma-cartridge|Read the cartridge]] and [[chroma-game|build Latch]] to follow a program small enough to understand in full.
- [[studio-palette|Follow the color edit]] or [[studio-live|try a live code change]] if you're here to modify a game.
- [[studio-design|Investigate two windows]] if you're deciding what ought to be shared.
