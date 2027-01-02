<!-- Generated from pages/ by make preview. Edit the chapter sources. -->

# Inside CHROMA Studio

Generix Handbook · Draft · Generix `8c7c4da`

<details>
<summary>Source revisions for this edition</summary>

- [generix](https://github.com/cl-LILAC/generix/tree/8c7c4da033c59f135f5f9838015082679b639c4c) `8c7c4da033c59f135f5f9838015082679b639c4c`
- [cl-side2](https://github.com/cl-LILAC/cl-side2/tree/1300f90ed3c12ebefa04834bf53da224e8736342) `1300f90ed3c12ebefa04834bf53da224e8736342`
- [lilac-os](https://github.com/cl-LILAC/lilac-os/tree/b8a273beae47664e6ddb2f0274cd9609a047e819) `b8a273beae47664e6ddb2f0274cd9609a047e819`
- [lilac-init](https://github.com/cl-LILAC/lilac-init/tree/af98561cc56ff5f113f008540e6e9e007e4e7d63) `af98561cc56ff5f113f008540e6e9e007e4e7d63`
- [herbarium](https://github.com/cl-LILAC/herbarium/tree/4a34e9c7dd7c252f9142d91fdabf60dca55fb669) `4a34e9c7dd7c252f9142d91fdabf60dca55fb669`
- [side2d](https://github.com/cl-LILAC/side2d/tree/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75) `bef6c9c3ac523afe46c2fffa07aec3a39f7abd75`
- [cadrlet](https://github.com/cl-LILAC/cadrlet/tree/10a881925e4e775bb998bba387c33c6bc137988a) `10a881925e4e775bb998bba387c33c6bc137988a`
- [glish](https://github.com/cl-LILAC/glish/tree/6dad837cdf32c4cdf31387de5654387da28d6661) `6dad837cdf32c4cdf31387de5654387da28d6661`
- [glisp](https://github.com/cl-LILAC/glisp/tree/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf) `0008bf7b886c82a28cbb965fa9c01ac993a9b3bf`
- [generix-font](https://github.com/cl-LILAC/generix-font/tree/21017a38765e1bda5b551de32589a9eb17b606c6) `21017a38765e1bda5b551de32589a9eb17b606c6`

</details>

Start with a slime, build a cartridge, then find out what happens when two windows edit different games. Each chapter begins at the controls. **Under the hood** follows the Lisp. **System design** asks where the behavior belongs.

[Download the searchable offline edition](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/chroma.html) · [Setup and verification](../CONTRIBUTING.md)

## Contents

1. [Inside CHROMA Studio](#chapter-chroma) — Pick a slime. Follow its position, picture and color into three different memories.
2. [Give CHROMA Studio a launch shortcut](#chapter-studio-keys) — Add a desktop shortcut, move it or undo it, and find the keys the game listens to.
3. [How Generix builds the Studio window](#chapter-studio-anatomy) — Construct two windows on one machine. Find out why only one gets a palette editor.
4. [How a key press becomes a frame](#chapter-studio-frame) — Follow the Right key from the desktop to the knight’s next step in Slime Arena.
5. [Follow a CHROMA instruction into a cartridge](#chapter-chroma-cartridge) — Decode a jump, track a byte of work RAM and locate a gate in a banked ROM.
6. [Build Latch, a one-button timing game](#chapter-chroma-game) — Draw a rail, send a spark across it and judge a catch with one button.
7. [Give one slime a different color](#chapter-studio-palette) — Follow a palette edit into RAM. Then change the game so one enemy stays red.
8. [Change Latch in the middle of a lap](#chapter-studio-live) — Shorten a lap without restarting, then find out why a bigger edit disappears.
9. [Catch the knight before he moves](#chapter-studio-debug) — Catch a write, break on the next instruction and replay the turn from a saved state.
10. [Can one button press score twice?](#chapter-studio-automation) — Give an agent a question about Slime Arena and check its answer on a private emulator.
11. [Build a sprite inspector for CHROMA Studio](#chapter-studio-extension) — Add a Workbench drawer that reads four slimes from the running game on demand.
12. [Two windows, one wrong palette](#chapter-studio-design) — Reproduce a real ownership bug. Decide what the window, compiler and machine should own.

---

<a id="chapter-chroma"></a>

## 01 · Inside CHROMA Studio

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

Click a green slime. You get one little box around it. Change its green to yellow and all four slimes turn yellow. The knight stays gold.

<a id="chapter-chroma-look"></a>

Export the game now and the slimes come back green. Which copy of the color did you edit? What would it take to turn only one slime red?

![Slime Arena paused on game turn 159. The selected slime is sprite 2. Read its row on the right.](../examples/figures/studio.png)

*LAB · OAM. Slime Arena paused on game turn 159. The selected slime is sprite 2. Read its row on the right.*

<a id="chapter-chroma-first-run"></a>

### Find the four slimes

**CHROMA Studio** runs and inspects Game Boy and Game Boy Color cartridges in Generix. **CHROMA** is the language we'll use to build one. The game we need for our first experiment comes with Generix. The window pictures in this chapter show the actual Studio controls with that game running in the SameBoy emulator. You can follow them on a machine without Generix.

1. In Generix press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412) to open Meta-Run. Type `CHROMA Studio` and choose [CHROMA Studio](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L4046). Start with one fresh window. [CHROMA Asset Editors](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/visual-editors.lisp#L1138) opens a separate set of drawing tools.
2. Click **OPEN**. In the picker choose **CHROMA**, select **Slime Arena**, then **LOAD**. If the top button says **RUN**, press it. Wait for a knight and four moving green slimes. Now press **PAUSE**. The same button reads **RUN** again.
3. Check that the mode button reads **DEBUG**. If it says **PLAY** or **BLINK**, click until it reads **DEBUG**. Choose **LAB** at the top of the right pane and then **OAM**. Click once in the middle of a slime on the left.

Look below the playfield for the selected object. In this capture the strip reads `OAM #2 (82,44) tile=$02 B0 P1`. Yours can have a different number and position. If you see a tile alone, you hit the floor. If the right side shows a drawing grid, your second click opened the sprite editor. Return to **LAB** → **OAM**.

<a id="chapter-chroma-row"></a>

### Read the row

OAM stands for **object attribute memory**. It's a table the Game Boy display hardware reads to place small pictures called sprites. Slime Arena uses five of the forty slots. Four rows say tile `$02`, bank `B0`, palette `P1`. One says tile `$01` and palette `P0`. Before changing a color, try to identify the knight in that table. The rows can appear in screen order, so use the number in the first column.

There are three different answers to “which slime?”

- **Which copy?** Slot 2 has its own position in OAM. Press **+1F** a few times. Watch the X and Y columns. A slime can move without changing its picture.
- **Which drawing?** Tile `$02` in video RAM holds a pattern of numbers. Each number chooses one of four colors. A pixel in that pattern can say “color 2” without naming a shade of green.
- **Which paint?** Palette 1 in sprite palette RAM holds the four colors. All four slime rows ask for the same palette. The knight asks for another.

The 2 in slot 2, the 2 in tile 2 and the 2 on a swatch are a coincidence. They index three different things. Pick a different slime. Only the first of those three numbers has to change.

<a id="chapter-chroma-turn-yellow"></a>

### Test your prediction

![MAKE · PAL with the green swatch selected. The three channels read 7, 28 and 13.](../examples/figures/palette.png)

*Before. MAKE · PAL with the green swatch selected. The three channels read 7, 28 and 13.*

![One frame after setting R5 to 31. All four slimes are yellow. The knight still uses palette 0.](../examples/figures/recolored.png)

*After. One frame after setting R5 to 31. All four slimes are yellow. The knight still uses palette 0.*

1. Click the slime again if it moved. Press **EDIT PAL** below the game. The right pane switches to **MAKE** → **PAL**. Check that the heading says `OBJ #1`. The editor numbers swatches from zero. Click **2**, the green third swatch.
2. Click the far right of the **R5** bar. You'll see a yellow swatch. Press **+1F** once so the game draws with the new colors. Count the yellow slimes and check the knight.
3. Click **REVERT** at the bottom of the editor while this palette is still selected. Press **+1F**. The green returns. If you've already changed selections, load Slime Arena again for a fresh start.

Try to turn **only one** slime red. The bar can't do that on its own. You'll need to give that slime a separate palette number and put red into that palette. Change only its OAM row and the next time the game writes all five rows, your choice can disappear. Already we're asking a question about code. Who writes the rows?

<a id="chapter-chroma-no-libsameboy"></a>

### If the window looks different

**Moving squares or a test pattern.** Generix can open a mock machine when the SameBoy library is unavailable. It can draw a screen and answer inspection requests. It can't run Slime Arena. For a development checkout, install the RGBDS tools and run `make lib bootroms` in SameBoy. Then run `make gbc SAMEBOY_DIR=/path/to/SameBoy` in Generix, substituting the actual path. Check that `build/libgenerix_gbc.so` exists. The build can skip it if the library is missing. If you built the shim before the boot ROMs, set `GENERIX_GBC_BOOT_ROM_DIR` to SameBoy's `build/bin/BootROMs` directory. Start a new Generix process with that build. See [how Studio chooses its machine](#chapter-studio-anatomy-backend).

**A big playfield with no table.** Use the mode button to return to **DEBUG**. A view mode changes how much room the game gets. A deck, such as **LAB**, **MAKE** or **HACK**, chooses the tools on the right. A tab, such as **OAM**, chooses one of those tools. The game keeps its place through all three choices.

**Opening your own game.** The [file browser](DESKTOP.md#chapter-files-game) can send a `.gb` or `.gbc` file to Studio. Save your current work first. Opening a game can replace the active cartridge on another Activity without a confirmation. For a clean start copy only the ROM into a fresh writable directory. An adjacent `.chroma-session.sexp` file can restore earlier work, including enabled patches. Closing the window can write that companion file. See [`generix/apps/chroma/session-store.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/session-store.lisp). A cartridge can provide all the bytes the machine needs without providing the CHROMA source, names or layouts the other tools use. Some tools will know much less about it.

### Under the hood

#### Decode four bytes yourself

Take the selected slime in our capture. The Game Boy puts its first sprite at address `$FE00`. Each slot uses four bytes. Slot 2 begins at `$FE00 + 2 × 4 = $FE08`. Choose **LAB** → **Memory** → **OAM**. Count eight bytes from `$FE00` on the first row. Here are the four bytes from our capture in hexadecimal. Your position depends on the frame. The [two counters](#chapter-studio-frame-counters) explain why this picture can arrive later on a fresh install.

```text
address     FE08   FE09   FE0A   FE0B
value         3C     5A     02     01
meaning        Y      X   tile   flags
decimal       60     90      2      1
```

The hardware counts from a point above and to the left of the visible display so that sprites can slide offscreen. Subtract 16 from Y and 8 from X. Our eight-pixel square starts at (82, 44). **OAM** already displays these screen coordinates. Subtracting again would put the box in the wrong place. It covers columns 82 through 89 and rows 44 through 51. The game is 160 by 144 pixels even when Studio draws it at three times that size.

Given a click at game pixel (86, 48), [`gbc-studio-hit-test-screen`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L1894) walks the sprite records and finds a visible rectangle containing the point. If none matches, it uses the scroll registers and background map to find a tile. A click in a transparent corner of the sprite can still select it. Try predicting the result for (89, 51) and for (90, 51). The first point is inside. The second point is one column beyond the right edge.

#### Where does the enemy live?

Open [Slime Arena's source](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/goal-game.lisp) and find `emit-entity-oam-sync`. Trace the inputs to that code. The game's positions live in work RAM. It uses them to write sprite records for the display. You found the display's copy of a position by clicking a picture. You still need to find the game variable if you want a lasting change in movement.

There's a useful reverse experiment in [One frame](#chapter-studio-frame). The knight can move a pixel and a half in a turn. Its sprite can move only a whole number of pixels. We can see both answers for the same turn by reading two different addresses.

### System design

#### Two programs run when you open a game

Generix runs on your computer. Its Lisp image contains the window, the buttons and the CHROMA compiler. SameBoy emulates a much smaller computer. When Slime Arena is playing, its processor fetches Game Boy instructions from a cartridge image. The compiler can finish its work before the first slime moves.

```text
Common Lisp in Generix                  Emulated Game Boy Color
──────────────────────                  ───────────────────────
game definition → CHROMA → ROM bytes → cartridge → CPU
                                                   ↓
Studio window ← machine interface ← screen, registers and memory
      └──────── machine interface → buttons, stepping and writes
```

Pause stops the emulated processor. The Lisp image keeps handling clicks, so you can walk through memory or change colors. The converse is equally useful. You can run the Game Boy with no Studio window at all. The [experiment with an agent](#chapter-studio-automation) uses the same game to prove it.

Here's how to decide where to change something. If the knight should move more slowly **on a cartridge**, edit the game. If you'd like to see the fractional part of its position **while debugging**, teach an inspector to read memory. If the inspector and an agent both need that answer, decide whether the interpretation belongs to the game's data description or to a shared machine operation. We'll make that choice concrete in [Build an inspector](#chapter-studio-extension).

### See also

- [Change a binding](#chapter-studio-keys) if you want a faster way into Studio.
- [Take the window apart](#chapter-studio-anatomy) to see how Generix creates and wires it.
- [Read the cartridge](#chapter-chroma-cartridge) and [build Latch](#chapter-chroma-game) to follow a program small enough to understand in full.
- [Follow the color edit](#chapter-studio-palette) or [try a live code change](#chapter-studio-live) if you're here to modify a game.
- [Investigate two windows](#chapter-studio-design) if you're deciding what ought to be shared.

[Back to contents](#contents)

---

<a id="chapter-studio-keys"></a>

## 02 · Give CHROMA Studio a launch shortcut

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

### Move an existing shortcut

1. Press [`Super+,`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1656) for **Settings & Keybinds**. Select **Keybindings** → **GLOBAL-WM**.
2. In **Filter**, search for the combination you want, for example `Super+Ctrl+g`. Rebinding onto an occupied combination replaces the other command. If you have hand edits in the generated `settings.lisp`, back up that file first. On this desktop, startup runs `config.lisp` and then `settings.lisp` in the Generix config directory, normally `~/.config/generix/`. On the older single-file desktop, protect `config.lisp` before editing.
3. Clear the filter with **Escape**. Search for the command you want to move, for example `open-chroma`. Note its old shortcut so you can restore it later. Click **Rebind**, then press the new combination, or **Escape** to cancel. The change takes effect immediately.

**No matching row?** The list shows keys that already have assignments. On a stock desktop [`open-chroma`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L4062) has none. You can launch it through [`Super+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412), or give it a key of its own.

### Add a shortcut

Let’s try **Super**, **Ctrl** and **G** together.

Press [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638) to open the Presentation Listener. Paste this as one line and click **Eval**. The input field stops at the first line break. The Listener runs Lisp in your desktop. This form checks both cases of the letter and adds a binding only if both are free.

```lisp
(if (some (lambda (k) (nth-value 2 (lookup-key :global-wm #x44 k))) '(#x67 #x47)) :busy (progn (bind-key :global-wm #x44 #x67 'generix.gbc-studio:open-chroma) :added))
```

- **`:BUSY`** means a binding already exists. Nothing changed. Stop here. Look up the shortcut in **Keybindings** before deciding whether to move it.
- **`:ADDED`** means you can try it now. Close Meta-Run if it’s open. Hold Super and Ctrl and tap G once. A new CHROMA Studio window should open in the current activity. In **Keybindings**, filter for `open-chroma` to see the new row.

### Undo it or keep it

If you got **`:ADDED`** and want to undo the experiment, enter this line in the same Listener. It removes the binding only if the command and argument still match.

```lisp
(when (equal (multiple-value-list (lookup-key :global-wm #x44 #x67)) '(generix.gbc-studio:open-chroma nil t)) (unbind-key :global-wm #x44 #x67))
```

**T** means the entry was removed. **NIL** means nothing was removed. If you already moved it, find the new row in **Keybindings** and use **Unbind** there.

The Listener forms change the running desktop. **Export config** in Settings writes the current settings, layout and global key overrides to disk for the next startup. Use it after adding the shortcut to keep it, or after undoing a saved shortcut to keep it removed. If Settings says saving is paused, edits remain live only. Fix the load error in `settings.lisp` and reload it before trying to save again. Interactive Settings changes, including **Rebind** and **Unbind**, can also trigger that export. If you’re trying the shortcut temporarily, undo it before changing other settings.

### Under the hood

The Listener reads in the `generix.session` package. In [`generix/lisp/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp), [`lookup-key`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L651) returns the command, its argument and a third value indicating whether a binding exists. `nth-value 2` takes the third. A wildcard binding for the key also counts. [bind-key](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L562) would replace an existing entry unconditionally. That’s why we check first.

`#x44` combines Super (`#x40`) and Ctrl (`#x04`). The key symbols for lowercase and uppercase G are `#x67` and `#x47`. The desktop tries uppercase first when it receives uppercase, then falls back to lowercase. One lowercase binding covers both on an otherwise free key.

[`unbind-key`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L584) removes the live entry. [`export-user-config`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L184) in [`generix/lisp/settings.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp) compares the live map with its defaults. Adding and removing a previously empty shortcut leaves no override to save. Check for older bindings in `config.lisp` if your changes disappear at login.

### System design

#### Why can’t I find F6 or the A button?

Follow a key press from [`generix/lisp/session-input.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp) into [`generix/apps/gbc-studio/studio-ui.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp). In ordinary desktop use the global map gets first chance. A successful launch consumes the press. During **Rebind**, Settings captures the press even earlier, so you can record a shortcut without launching its command.

Inside CHROMA Studio, `%studio-handle-shortcut` checks **F6** for **+1F** before passing input to the focused widget. A plain **Z** takes a different route. In **HACK** → **CODE** it can type a letter. Click the game screen and Z or J presses the Game Boy’s **A** button. The keyboard’s A key moves left.

Those Studio shortcuts and joypad mappings are defined in code. To change the frame key, look in `%studio-handle-shortcut`. To change the emulated button, look in `%keysym->gbc-button`. Settings exposes neither mapping in this version. A global binding on plain Z would intercept the letter across the desktop, including while you type.

[Back to contents](#contents)

---

<a id="chapter-studio-anatomy"></a>

## 03 · How Generix builds the Studio window

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

[`window-tour.lisp`](../examples/window-tour.lisp) · [`load-studio.lisp`](../examples/load-studio.lisp)

At the top of Studio are two buttons marked **MAKE**. The one in the toolbar can send you back to **LAB**. The one above the tabs keeps you in **MAKE**. Try it. The difference is two small functions that were created when you opened the window. We can find them, inspect the objects they act on and even build a Studio in which the buttons are present but the editors are missing.

### Walk around a paused game

<a id="chapter-studio-anatomy-decks"></a>

Start with the [paused arena](#chapter-chroma-first-run). Take note of the frame number **FR** below the game. Click the right-hand **MAKE** above the tabs, choose **PAL**, then switch to **HACK** and select **CODE**. Leave the sample buffer alone. Click **LAB**, then **MAKE** above the tabs again. You should arrive back at **PAL**. Check **FR**. You visited three work areas on one machine.

![The starter buffer contains sample forms. The game and selection are unchanged.](../examples/figures/code.png)

*HACK. The starter buffer contains sample forms. The game and selection are unchanged.*

Compare [LAB](../examples/figures/studio.png), [MAKE](../examples/figures/palette.png) and [HACK](../examples/figures/code.png) with the game paused on the same frame.

Try a second trip. With **MAKE** visible, press the toolbar **MAKE** beside **L0**. You're back in **LAB**. Press it once more. That button toggles between making and inspecting. If you've lost the right pane altogether, it can also bring back the **DEBUG** layout. When you want a specific deck, use the row immediately above the tabs.

There are three choices here that are easy to confuse.

- **LAB** looks at the Game Boy. Use **OAM** to ask which sprites are on screen or **Memory** to see the bytes the game has written.
- **MAKE** works on a drawing, map, palette, sound or other asset. Some of these tools can change the machine as you edit.
- **HACK** gives you a text editor and tools for working with code and patches. Seeing a program run on the left tells you nothing about whether the text on the right built it. Look at the initial buffer after opening Slime Arena. The game has four enemies. The buffer offers a few example definitions.

**The useful test is what stays put.** The game, its selected object and the step button survive the deck change. A partially edited buffer can survive it too. Switching tools is cheap because the three groups of tools already exist. Studio makes one visible at a time.

### Under the hood

<a id="chapter-studio-anatomy-launch"></a>

#### From a name to an object

Start in [palette.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp) with [`native-launch-item`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L494). Meta-Run needs a label, an object to attach to the row and a function to call if you choose it. A registered application supplies the title “CHROMA Studio” and a constructor. Its stable Lisp name is `gbc-studio`. The launcher uses the name to find [`open-gbc-studio`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L4050). The command [`open-chroma`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L4062) forwards to it too. You can change the title without making someone's saved shortcut point at a missing command.

Open [studio-ui.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp) **at the bottom**. The registration is short enough to read whole.

```lisp
(define-application gbc-studio (:title "CHROMA Studio" :default-activity :dev)
  "Create, play and debug Game Boy Color games in CHROMA Studio."
  (make-instance 'gbc-studio-app))
```

The form installs the recipe. Running the command in a desktop session calls [`launch-application`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L1001) in [windows.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp). That looks up the descriptor, calls its constructor and wraps the result in a native Lisp window. The opener adds the window to the session and requests focus. In the usual launch path it lands in your current activity. When there is no desktop session, the opener can hand back the app object alone.

That last detail lets us study a window without a display server. A native window takes care of matters such as size, focus and sending pointer events to an app. The app owns the controls and decides what those events mean. A third object, the machine, can outlive a window. We'll try it.

#### Read the constructor like a floor plan

Search for `(defmethod initialize-instance :after ((app gbc-studio-app)`. Common Lisp runs this method after the ordinary slot initialization that `make-instance` performs. The method can therefore use a machine supplied by its caller. When none was supplied it makes one, prepares a rewind buffer and looks for the CHROMA patch ledger constructor.

The big `let*` in this method builds children before their parents. Here is a shortened view of the result. The names with leading colons are actual widget IDs. There are more widgets between these levels.

```text
gbc-studio-app
  root
    toolbar                   OPEN, RUN, +1F, STEP, RST, …
    ROM picker                normally hidden
    :main-split
      :left-pane
        :screen               draws the machine's display
        :selection-chip       holds the object you picked
        :selection-bar        offers actions for that object
        :cpu-strip-1, :cpu-strip-2
      right pane
        :deck-bar             LAB, MAKE, HACK
        :inspector-tabs       LAB has nine tabs, including LINK
        :maker-tabs           MAKE has seven tabs
          :tab-make-pal
            :make-pal-view    the editor
            :pal-commit-bar   actions on the editor's changes
        :hack-tabs            HACK has four tabs
          … :hack-code-view
```

<a id="chapter-studio-anatomy-controls"></a>

The helper `reg` gives a node two ways to be found. Its parent can walk to it while laying out the tree. A callback can ask the app for a widget by ID via [`ui-widget`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-core.lisp#L642). Drag the divider or put the editor in a different container and the callback can still find `:make-pal-view`.

Open the Lisp that creates each control in this window.

| Widget ID | Class in the capture |
| --- | --- |
| [`:tab-oam`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L3597) | `ui-vstack` |
| [`:screen`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L3515) | `ui-gbc-screen` |
| [`:selection-chip`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L3518) | `ui-presentation-chip` |
| [`:selection-bar`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L3528) | `ui-chroma-selection-bar` |
| [`:btn-frame`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L3465) | `ui-button` |
| [`:btn-editors`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L3484) | `ui-button` |
| [`:btn-deck-make`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L3714) | `ui-button` |
| [`:hack-code-view`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L3845) | `ui-chroma-code-editor` |
| [`:make-pal-view`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L3811) | `ui-chroma-palette-editor` |
| [`:pal-commit-bar`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L3813) | `ui-chroma-commit-bar` |

Now find `:btn-deck-make`. Its callback is a closure. The `app` in the body refers to the instance under construction. Ten windows could use this line of source and each button would have its own target.

```lisp
(btn :btn-deck-make "MAKE"
     (lambda () (gbc-studio-select-deck app :make)))
```

The toolbar button has the older ID `:btn-editors`. Its callback ensures debug mode and chooses `:lab` or `:make` by looking at the current deck. Both reach [`gbc-studio-select-deck`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L2216). That function changes the app slot, flips the visibility of the three tab views in debug mode and invalidates the layout. Each tab view keeps its own selection. The more specific [`gbc-studio-select-make-tab`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L2239) maps a name such as `:pal` to a position and reveals the deck if necessary.

<a id="chapter-studio-anatomy-experiment"></a>

#### Build it twice

In a source checkout, run this from the Handbook directory with SBCL, Generix in `../generix` and cl-side2 in `../cl-side2`. For other locations set `GENERIX_DIR` and `CL_SIDE2_DIR`. The script creates an isolated Lisp image and supplies a mock machine. It never connects to a running desktop.

```sh
sbcl --script examples/window-tour.lisp
```

Before looking at the result, make a prediction. We will load the debugger, create an app, then load CHROMA and create another app on the same machine. Which app will have a palette editor? Does it matter whether we opened the **MAKE** deck yet?

Here is the heart of the experiment. The example defines `g` as a local nickname for `generix.gbc-studio` and `ui` for `generix.ui`. Run the file in a fresh process. A desktop with CHROMA already loaded has missed the first step.

```lisp
(let* ((machine (g:make-gbc-machine :backend :mock))
       (first (make-instance 'g:gbc-studio-app :machine machine)))
  (asdf:load-system "generix/chroma")
  (let ((second (make-instance 'g:gbc-studio-app :machine machine)))
    (list (ui:ui-widget first :make-pal-view)
          (ui:ui-widget second :make-pal-view))))
```

The first result is `NIL`. The second is a palette editor. The complete script also checks the tab containers, changes decks and closes both apps. Here is the difference between the two object trees.

```text
Widget             First, before load   First, after load   Second
:screen            UI-GBC-SCREEN        UI-GBC-SCREEN       UI-GBC-SCREEN
:maker-tabs        UI-TAB-VIEW          UI-TAB-VIEW         UI-TAB-VIEW
:make-pal-view     absent               absent              UI-CHROMA-PALETTE-EDITOR
:pal-commit-bar    absent               absent              UI-CHROMA-COMMIT-BAR
:hack-code-view    absent               absent              UI-CHROMA-CODE-EDITOR
```

Find the local function `chroma-tab` in the constructor. It asks for a class by name, using `%chroma-sym` and `find-class`. If the class exists it constructs and registers the editor. Otherwise it inserts a label explaining which system is missing. Loading the class later doesn't re-run that decision. A change to a method on an existing editor can affect the next call. A change to this constructor needs a new tree. **When asking whether something can reload live, find the moment when the running object captured the old answer.**

### System design

<a id="chapter-studio-anatomy-backend"></a>

#### How can the debugger run without the compiler?

The load order in [`generix/generix.asd`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/generix.asd) explains our experiment. The system `generix/gbc-studio` depends on the base desktop code and agent support. It defines the machine interface, backends, screen, debugger and automation server. The system `generix/chroma` depends on that debugger. It adds the language, linker, game definitions, editor classes and handlers. The normal Generix desktop loads both. A debugger-only process can load a binary cartridge with no CHROMA compiler at all.

There is a separate choice in [`make-gbc-machine`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/protocol.lisp#L449). With `:auto` it picks SameBoy when the backend is available and otherwise falls back to the mock. With `:sameboy` an unavailable backend is an error. The choice of machine is independent of the presence of editors. You can have a fully populated **MAKE** deck attached to a mock. You can also have a real CPU running with no **MAKE** editors. The tests in this book use both arrangements.

#### Who closes a shared machine?

Look at the end of `examples/window-tour.lisp`. Each constructor pushes its app onto `*gbc-studios*` and makes that app the current one. Closing the second app removes it from the list. The first app still names the machine, so the close method leaves the machine open. Closing the first one releases the machine in this experiment.

Read `%machine-retained-externally-p` before trusting the slot called `owns-machine-p`. The close path actually looks for another open Studio or a running MCP server using the same machine. It can stop audio and pause the machine even when another consumer retains it. Holding a Lisp reference in your own tool doesn't put the tool on that list. This distinction matters if you plan to embed a viewer in another application.

#### Where would you add a tool?

Suppose you want a list of the four enemies. A new **LAB** tab can follow the existing OAM table. You'd have to align its keyword, title, child, selection behavior and refresh work. Look for the eight children of `:inspector-tabs` before estimating the change. There is no call to register a new ninth tab in that constructor. For a first experiment, [build a Workbench drawer](#chapter-studio-extension) that reads the four rows on demand. Once you know what you want it to show, decide whether it needs to be in the window, available to an agent or both.

### See also

- [Follow one key through the frame loop](#chapter-studio-frame) to see why the widgets need a refresh after the machine changes.
- [Open two different games](#chapter-studio-design) to find a piece of state that the constructor doesn't keep per app.

[Back to contents](#contents)

---

<a id="chapter-studio-frame"></a>

## 04 · How a key press becomes a frame

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

The knight in Slime Arena moves one and a half pixels at a time. The screen has no half pixels. Where does the other half go?

You can work this out with the game paused. You’ll need a running copy of Slime Arena in CHROMA Studio, a few seconds of play and a way to count frames. The game provides its own counter. The emulator provides another. Seeing them disagree will tell you something about both.

### Walk two frames

1. Open CHROMA Studio and choose **OPEN** → **CHROMA** → **Slime Arena** → **LOAD**. Press **RUN** if the machine is paused. If you see moving squares on a checkerboard, see [the emulator setup notes](#chapter-chroma-no-libsameboy). Wait for the knight and four slimes to appear. Leave the controls alone so the knight stays at his starting position.
2. In **DEBUG** view, press **PAUSE**. The button now says **RUN**. Find **FR** in the strip under the game and write down the number. Click the game screen once. You can change the selection, move the window or change its scale. Check **FR** again. You’ve seen the window draw the same instant several ways.
3. Hold the **Right arrow**. Count to two without touching the transport controls. The knight stays still. Keep holding Right and press **F6** once. This is the keyboard equivalent of **+1F**. Watch **FR** advance by one. Press **F6** a second time, then release Right.
4. The knight should now be three game pixels farther right. Press **+1F** twice with no direction held. The slimes carry on with their patrol. The knight keeps his new position.

If the motion is hard to see, repeat with more magnification. To return to the starting point, **RST** resets the game and clears rewind history. Press **RUN**, wait for the arena, then pause again. Keep the game screen focused for keyboard input. An arrow key in a text field can move a cursor instead.

<a id="chapter-studio-frame-motion"></a>

#### Measure the movement in memory

After **RST**, press **RUN**, let the slimes move for a few seconds without touching a direction, pause and select **LAB** → **Memory** → **WRAM**. The first line starts at `$C000`. These are hexadecimal addresses. The two-digit numbers after the address are the bytes the game can read and write. Count from zero. The first byte is the game’s frame counter and the next two hold the current and previous button samples.

Click once on the game to give it keyboard focus. Hold Right through two separate presses of **F6**. Watch the second and third bytes change from `00 00` to `01 00` to `01 01`. The knight moved twice although you only pressed Right once. On the same row, look five bytes past the start, at `$C005` and `$C006`. Those two bytes went from `00 30` through `80 31` to `00 33`. That disappearing `80` is the half pixel. Release Right and step twice more. You should see `00 01` and then `00 00`.

That last pair explains why a short tap can disappear. If you press and release Right while paused, then advance a frame, the game samples a released button. A recording of desktop key events would prove that you tapped it. A recording of the game’s button samples would show no press at all.

<a id="chapter-studio-frame-counters"></a>

#### Compare the counters

While paused, write down **FR** and the first byte at `$C000`. Press **REW** twice, checking both readings after each press. The second snapshot should take the game counter back four turns from the first. **FR** stays put. The snapshot restores the cartridge’s work RAM. The emulator keeps its own count of display frames it has completed. [Catch the knight before he moves](#chapter-studio-debug) uses this distinction to replay a turn.

We tripped over this difference when we tried to reproduce the [opening picture](#chapter-chroma-look) on a fresh install. With SameBoy’s fast boot image, at display frame 176 the game counter read `$9F` (159) and sprite 2 was at (82, 44). With the standard boot image, frame 176 showed an empty sprite table. The same game turn arrived on frame 349. Both machines agreed on all twenty bytes for the first five sprites. If you’re writing a test, wait for the game to finish startup and check what you can see in game memory. The one-byte counter wraps after 255, so check more than the counter alone.

### Under the hood

#### Read the game once from top to bottom

Look up `MainLoop` in [`generix/apps/chroma/goal-game.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/goal-game.lisp). This is CHROMA source. The calls in that loop turn into instructions for the Game Boy CPU, the SM83. The desktop can be busy redrawing windows while that CPU is waiting in `HALT`.

The display enters vertical blanking, or VBlank, after drawing the visible lines. Slime Arena arranges for a VBlank interrupt to run `VBlankHandler`. The handler sets a flag in work RAM and returns. The main loop checks that flag, clears it and increments `game.frame` before calling `ReadJoypad`. This gives us a place to stop between counting a turn and taking input. We’ll use it in [the debugger exercise](#chapter-studio-debug).

Inside `ReadJoypad`, the previous button sample moves into `prev-joypad`. The code emitted by `read-joypad-mask` in [`generix/apps/chroma/macros.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/macros.lisp) selects the direction keys and the action buttons in turn through the joypad register at `$FF00`. A pressed switch reads low. The code complements the bits and combines the two groups into a byte in which a set bit means pressed. Right occupies bit zero. That explains the `01` at `$C001`.

`UpdatePlayer` tests the current bit on every turn. Find the line that adds `1.5` to `player.x`. The type of X, `:fixed8.8`, reserves eight bits for a fraction. Think of each pixel as 256 units. A step adds 384 units, or `$0180`. Starting at 48 pixels, the arithmetic goes like this.

```text
                     stored X       pixels      X sent to sprite
Start                  $3000         48             $30
After one Right        $3180         49.5           $31
After two Rights       $3300         51             $33
```

`SyncPlayerOam` takes the high byte and writes it to `$FE01`, the horizontal coordinate of sprite zero in object attribute memory (OAM). The low byte stays in work RAM. Memory shows the low byte first, so `80 31` represents `$3180`. Its two halves add up to the extra pixel on the second turn. You can verify the last column by selecting **Memory** → **OAM** and reading the second byte of the first row. Compare differences in X, since the hardware uses an offset for sprite coordinates.

At the right wall the experiment changes. `UpdatePlayer` clamps X to 152. Right can stay set in memory and the slimes can keep moving while the knight stands still. You now have a way to tell a movement rule from a lost key.

#### Follow the key from the other end

Open [`generix/apps/gbc-studio/studio-ui.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp) and find `%keysym->gbc-button`. Both the Right arrow and D map to `:right`. The screen’s key handler updates a keyboard mask and calls [`gbc-set-button`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/protocol.lisp#L419). Holding a direction works with keyboard repeat disabled. The bit stays high until a release clears it.

Follow the writer for `gbc-key-mask` in [`generix/apps/gbc-studio/sameboy-backend.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/sameboy-backend.lisp). The C entry point `gx_gbc_set_key_mask` passes the mask to SameBoy. That’s as far as the key handler needs to go. The cartridge will read the emulated joypad when its own instructions reach `ReadJoypad`. That lets you hold Right indefinitely while paused, then decide exactly when to sample it.

### System design

#### Who owns the clock?

A desktop poll gives Studio a chance to run. Studio decides how many frames are due. SameBoy determines when the emulated display reaches VBlank. Slime Arena decides what to do with that interrupt. Keep those decisions separate when tracing a slow frame.

Start at [`session-step`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L3381) in [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp). It calls [`poll-session`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-workspace.lisp#L503) before waiting for events. An open, running Studio requests high-rate polling. In that mode the session caps its requested wait at two milliseconds and polls again after the wait, before draining input events. A key delivered during that drain can first affect a later machine step. Two milliseconds limits a wait request. It gives no guarantee about the duration of all the work around it.

The poller registered in `studio-ui.lisp` calls [`gbc-studio-tick`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L3382) with a null tick argument. For each open running machine, `%studio-tick-running` compares host time with a deadline. The nominal period is about 16.74 milliseconds at 59.7275 frames per second.

- **First poll after RUN** takes one step and sets the next deadline. Subsequent early polls do no frame work.
- **A little late** means Studio can take up to two due steps, advancing the deadline by a period each time. For instance, if the deadline was 17 ms and the poll arrives at 36 ms, both the 17 ms and roughly 34 ms steps are due. The next deadline stays near 50 ms.
- **More than three periods late** means Studio takes one step and starts timing again from now. Paying back every missed frame after a long stall would keep the desktop busy catching up.

Fast-forward multiplies the due count, with a ceiling of four forward steps per poll. One poll can therefore show you the result of several game turns. When writing a test, take care with the optional tick argument. An explicit tick selects a separate path that requests one step for a changed tick value. Passing a sequence of timestamps there won’t exercise the desktop’s catch-up calculation.

#### Where a frame ends

The operation [`gbc-step-frame`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/protocol.lisp#L220) belongs to [`gbc-machine-protocol`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/protocol.lisp#L208). The SameBoy method calls `gx_gbc_step_frame` in [`generix/c/gbc_sameboy_shim.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/gbc_sameboy_shim.c). The C loop calls `GB_run` until a VBlank callback, a debugger stop or a cycle limit. The callback marks the boundary and increments the counter shown as **FR**. The game CPU may still have interrupt handling to do. The desktop can return from a frame step before the cartridge counts that VBlank.

Lisp receives a stop event. A breakpoint, a read or write watchpoint, or an error interrupts the running batch and stops audio. On the ordinary path Studio samples rewind history after each step. After the batch it advances a revision number and refreshes the views. The screen draws from the latest 160 by 144 framebuffer. At ordinary display scale [`gbc-blit-screen`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/protocol.lisp#L233) copies and scales the pixels into a clipped canvas. Higher display densities have separate scaling paths. Drawing that buffer again runs no cartridge code.

#### Diagnose a hitch

First try **+1F** while paused. A stop reported in **LAB** → **Breaks** can explain why a requested frame never completed. If **FR** advances and the knight alone sticks, compare the button sample, player position and OAM in that order. If the slimes also hesitate during **RUN**, try **1x** and compare **PLAY** with **DEBUG**. The same scheduler drives both. A difference points toward work in active inspectors or drawing. To investigate in code, time three points in `%studio-tick-running` with `get-internal-real-time`. Record entry, the return from the last frame step, and the end of `%studio-sync`. Keep the number of steps with each sample. Compare single-step batches first. A long gap between one exit and the next entry sends you back to the session loop. A long first interval includes emulation and any rewind captures. A long second interval points to refreshing the views. Actual canvas drawing happens later, so the last measurement alone can’t rule out a rendering problem.

Two useful controls can mislead you. **REW** restores saved machine state, so a new drawing can show an older game turn. And the software mock in [`generix/apps/gbc-studio/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/protocol.lisp) increments its own frame count, writes a byte at `$C000` and repaints a test pattern. Even a changing counter can look convincing. The Right experiment tests the whole path, including whether the cartridge actually ran.

[Back to contents](#contents)

---

<a id="chapter-chroma-cartridge"></a>

## 05 · Follow a CHROMA instruction into a cartridge

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

[`latch.chroma.lisp`](../examples/latch.chroma.lisp)

A spark races across the screen. Every time it reaches the right edge, it reappears at the left. Fourteen bytes of machine code do that work. By the end of this chapter you’ll be able to point to the instruction that moves the spark, the comparison that decides when to wrap and the three tile numbers that mark the gate.

CHROMA is a language for describing a cartridge in Common Lisp. CHROMA Studio is the application that builds it and runs it in an emulator. We’ll use Latch, the one-button game from the next chapter. You can do the arithmetic here on paper.

For a copy you can inspect, open `examples/latch.chroma.lisp` from the Handbook checkout or use the complete listing in [Build Latch](#chapter-chroma-game). Use one CHROMA Studio window. Follow that chapter’s loading directions to replace the **HACK** → **CODE** buffer with the reviewed source.

Keep your source outside the export directory. Export writes `build/latch.gbc`, `build/latch.sym` and `build/latch.chroma.lisp` under the desktop’s working directory and can replace previous exports. Copy any files you want to keep first.

Click **BUILD & RUN**. Check that the editor reports `Built & loaded LATCH` and 65,536 bytes before pressing **EXPORT**. With no machine attached, `Built & assembled LATCH` also gives you a cartridge to inspect. Look for `Exported build/latch.gbc` in Studio. Export uses the active CHROMA program shared across windows. A failed build can leave an earlier program active.

Keep a copy of this first export. Start each experiment below from the original source. After each edit, paste the complete file again, build, check the program name and export again before comparing files.

### Read the first jump

Open the `.sym` file as text and the `.gbc` file in a hex viewer. A ROM is the sequence of bytes stored on the cartridge. The symbols file gives names to places the program uses. Find these lines, which may have other symbols between them.

```text
00:0100 LATCHENTRY
00:0150 LATCHSTART
00:0300 LATCHSTEP
00:C000 SPARKX
02:4120 GATEROW
```

Each line gives a bank number, a processor address and a name. Both numbers are hexadecimal. In prose we’ll write `$0150`. In CHROMA source you’ll see `#x0150`. The following fragments come from the complete program and share its outer parentheses.

```lisp
(defchroma-program latch
    (:title "LATCH" :cgb-mode :cgb-only :mbc :mbc5 :ram-size 0)
  (defwram-var SparkX 1 :fixed-address #xC000)
  (definterrupt +vec-vblank+ LatchBlank (reti))
  (defproc LatchEntry (:fixed-address #x0100)
    (nop)
    (jp LatchStart))
```

Start at file offset `$0100`, counting the first byte of the file as zero. The processor begins this cartridge in bank zero. In its first 16 KiB, addresses and file offsets coincide. You should see four bytes.

```text
0100   00         nop
0101   C3 50 01   jp LatchStart
```

The first instruction does nothing. The next byte, `C3`, tells the Game Boy processor to jump. The two bytes after it supply the destination. Read the low byte first. Multiply the high byte by 256 and add the low byte. That gives 256 + 80 = 336, or `$0150`. Follow it and you land on the first instruction of the startup code.

Why jump at all? The cartridge header occupies `$0104` through `$014F`. It holds identification and hardware information. Look for the five ASCII letters of `LATCH` starting at `$0134`. If you added a second `nop` before that jump, the last byte of the destination would land in the header. CHROMA rejects an entry section longer than four bytes.

<a id="chapter-chroma-cartridge-branch"></a>

### Follow a step across the screen edge

The Game Boy’s processor, the SM83, has an eight-bit register called the accumulator, written `A`. Think of it as the place where the processor holds one number while it works. The game keeps the position between steps in a byte of work RAM named `SparkX`.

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

Go to `$0300` in the ROM. To check the bytes from a terminal in the desktop’s working directory, use this read-only command. The count is in decimal.

```sh
od -An -v -t x1 -j 0x300 -N 14 build/latch.gbc
```

Each row below starts with a hexadecimal offset. The next group is exactly what you should see there.

```text
0300   FA 00 C0   read the byte at $C000 into A
0303   3C         add one to A
0304   FE A1      compare A with 161
0306   38 02      if below, skip the next two bytes
0308   3E 08      put 8 in A
030A   EA 00 C0   write A back to $C000
030D   C9         return to the caller
```

Trace two trips through this table. Start with 159 in memory. After `3C`, A holds 160. The comparison sets the carry flag because subtracting 161 would need a borrow. It leaves A alone. The branch takes you straight to the store at `$030A`. You write 160.

Start again with that 160. This time the increment yields 161. Comparing equal clears carry. Fall through to `$0308`, load 8 and write it back. Those two paths share a single store. There’s no need for a second procedure to reset the spark.

Can you predict the effect of changing `(cp-a 161)` to `(cp-a 81)`? The threshold byte at `$0305` goes from `A1` to `51`. The last position written before wrapping becomes 80. Build and export the changed source, then compare the fourteen bytes. Elsewhere in the file the cartridge checksum will change too.

### Find the gate in the third bank

The cartridge has more bytes than the processor can see at once. Bank zero stays in the first window, `$0000` through `$3FFF`. The second window, `$4000` through `$7FFF`, shows a selected 16 KiB bank. The MBC5 chip on the cartridge controls that selection.

```lisp
  (defdata GateRow (:bank 2 :fixed-address #x4120)
    (db 1 2 1))
```

Find `02:4120 GATEROW` in the symbols. Bank numbers start at zero, so bank 2 begins after two full banks. Subtract the window’s start from the address to get the distance into the chosen bank.

```text
bank 2 starts at     2 × $4000     = $8000
within that bank     $4120 - $4000 = $0120
file offset          $8000 + $0120 = $8120
bytes at $8120       01 02 01
```

These are tile numbers. They mean rail, gate, rail. Go to file offset `$4120` by mistake and you’ll read bank 1. Go to address `$4120` in a running machine and the result depends on which bank is selected at that instant.

Try the same reasoning with `00:C000 SPARKX`. Can you locate the spark by reading file offset `$C000`? That offset is the beginning of ROM bank 3. Processor address `$C000` belongs to work RAM. The spark’s position changes while the cartridge bytes stay still. To find its current value, pause the running game and open **LAB** → **Memory** → **WRAM**. Read the first byte at `$C000`.

### Under the hood

#### How a form becomes an instruction

Start at [`code-editor-build-and-run`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/code-editor.lisp#L484) in [`generix/apps/chroma/code-editor.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/code-editor.lisp). The editor reads the buffer and evaluates the definitions in the CHROMA package. For a buffer with several program definitions the last program name is the one it builds. With a machine attached it passes that name to [`chroma-compile-and-load`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp#L246).

There are two different executions here. When Lisp evaluates [`defchroma-program`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/macros.lisp#L50), the macro defines a zero-argument builder function and registers it under the program name. Calling that function creates a fresh program, runs the body to construct its sections and calls [`assemble-program`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/linker.lisp#L787). Later the SM83 executes the resulting cartridge instructions. You can call the builder several times without advancing the game a single frame.

Follow `(ld :a (:@ SparkX))` through [`generix/apps/chroma/macros.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/macros.lisp). The enclosing [`defproc`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/macros.lisp#L67) opens a code section and emits its global label. In this instruction `:a` names the register. The `:@` operand tells the encoder to fetch the byte stored at the given address. Writing `(ld :a 8)` instead would put the literal value 8 in A.

Inside [`generix/apps/chroma/sm83-asm.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/sm83-asm.lisp), [`emit-asm`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/sm83-asm.lisp#L614) calls [`encode-sm83`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/sm83-asm.lisp#L536) and passes its result to [`emit-item`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/ir.lisp#L394). At this stage the result is an instruction record. It carries the operation, operands, bytes, size, timing, assembly text and, when needed, a fixup. A fixup describes a value to fill in later. The load starts as `FA 00 00` with a 16-bit fixup at byte index 1 for `SPARKX`. Even a fixed address goes through name resolution when the instruction uses a label.

#### Walk two linker passes

In [`generix/apps/chroma/linker.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/linker.lisp), the first pass measures sections, places them and records symbols. The linker reserves the header and places fixed sections first. The floating sections then occupy available space subject to their bank and alignment rules. A label takes no space. Starting at `$0300`, count the instruction sizes up to `.keep`. They sum to ten, so the local symbol `LATCHSTEP.KEEP` names `$030A`.

The second pass encodes the ROM sections. For the load, the symbol table supplies `$C000`. The linker writes `00 C0` into the two reserved bytes. Now inspect the branch. It began as `38 00` with a signed relative fixup. The processor will already have consumed the branch when it applies the displacement. Its reference point is `$0306 + 2 = $0308`. Subtract that from `$030A` to get `02`.

Insert `(nop)` immediately before `(label .keep)`. Predict the branch before you build and export again. The label moves to `$030B`, so you get `38 03`. A signed byte can reach from 128 bytes back to 127 bytes ahead. When a growing procedure exceeds that reach, use an absolute conditional jump like `(jp :c .keep)` within the mapped bank. Allow an extra byte for the larger instruction.

#### Watch the bank switch

Search the startup section for these eleven bytes.

```text
3E 02       load 2 into A
EA 00 20    write A to the MBC5 bank register at $2000
21 20 41    put the source address $4120 in HL
11 08 99    put the destination address $9908 in DE
```

This is the start of `(with-rom-bank 2 (copy-bytes GateRow #x9908 3))`. The register pairs HL and DE hold 16-bit addresses. The copy loop advances each pointer three times, placing the gate at `$9909`. The address operand `20 41` carries no bank number. The earlier write to `$2000` supplies that part of the decision.

The implementation of [`with-rom-bank`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/macros.lisp#L273) switches back to bank 1 after the body. It assumes that convention on entry. Nest two such forms and the inner one can leave the outer one looking at the wrong data. Keep the switching routine in fixed ROM and make the expected bank explicit at each boundary.

### System design

#### Why keep records after building the ROM?

A raw cartridge can tell an emulator how to play the game. The builder groups instructions by section. For `LatchStep`, the section also keeps the enclosing `defproc` form. Look at the program and section records in [`generix/apps/chroma/ir.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/ir.lisp). A section has a resolved bank, starting address, byte length and slot capacity. When you edit a procedure, [`try-patch-section`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/linker.lisp#L857) can use that capacity to decide whether the replacement fits in place. A larger replacement may force a rebuild because other sections can already point to the code beside it.

The builder also emits a sorted symbols listing. The linker parses that listing into a symbol table for CHROMA Studio. The debugger can therefore point at `LATCHSTEP` while the machine fetches `FA`. A standalone export through [`write-rom-files`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/linker.lisp#L832) preserves the names in a companion file. Keep the ROM and symbols from the same build. Adding a byte can move an entire run of labels.

#### Why spend 64 KiB on one moving dot?

The example deliberately places three bytes in bank 2 to make bank selection visible. To include that bank the image needs at least three 16 KiB banks. The linker rounds up to the next supported size, four banks. It fills unused ROM with `FF`, stamps the header and calculates the checksums. [`program-bank-report`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/linker.lisp#L779) shows how much of each bank the sections reserve.

Try a smaller layout. Move `GateRow` to `(:bank :rom0)`, remove the surrounding bank switch and keep the three-byte copy. Its source address can now move with the other fixed-bank data. Build and export again. Expect a 32 KiB image with the same gate. The spark exercise taught us to ask which instruction changed. This experiment asks which placements made an entire bank necessary.

### See also

- [Build Latch](#chapter-chroma-game) builds Latch from the first line to the last.
- [Studio anatomy](#chapter-studio-anatomy) shows where the editor and machine meet.
- [Catch the knight before he moves](#chapter-studio-debug) follows the processor through a running game.
- [Live editing](#chapter-studio-live) explores replacing a section while the game runs.

[Back to contents](#contents)

---

<a id="chapter-chroma-game"></a>

## 06 · Build Latch, a one-button timing game

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

[`latch.chroma.lisp`](../examples/latch.chroma.lisp)

<a id="chapter-chroma-game-latch"></a>

A lilac spark runs along a rail. Hold the Game Boy **A** button to catch it. If its center lands inside the blue gate, the spark glows green. Miss and it glows amber. Release to try again. You can build the entire game in CHROMA Studio with four little drawings, one byte of working memory for the position and no external art.

![A lilac spark travels to the right.](../examples/figures/spark.png)

*Moving. A lilac spark travels to the right.*

![A held outside the gate. The spark is amber.](../examples/figures/miss.png)

*Miss. A held outside the gate. The spark is amber.*

![A held in the gate. The spark is green.](../examples/figures/catch.png)

*Catch. A held in the gate. The spark is green.*

### Set up the cartridge

Press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412), type `CHROMA Studio` and choose CHROMA Studio. In **DEBUG**, open **HACK** → **CODE**. Save any work you want to keep, including the running cartridge. A build evaluates Common Lisp in your desktop and replaces the game on the machine. Use only code you trust. For play you need the emulator described in [the setup notes](#chapter-chroma-no-libsameboy).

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

### Draw the rail and spark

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

### Set the stage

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

### Take one step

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

Read this as a rule for the next position. Add one. Keep the result if it is below 161. Otherwise return to 8. The visible left edge starts eight pixels behind the hardware coordinate, so those limits give a complete trip between the edges of a 160-pixel screen. [Follow a CHROMA instruction into a cartridge](#chapter-chroma-cartridge) follows the fourteen bytes of this procedure through the assembler.

### Add the button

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

### Try it

1. Load your finished file as described above and click **BUILD & RUN**. Look for `Built & loaded LATCH` and a size of 65,536 bytes. Start **RUN** if paused. Click the game screen to give it keyboard focus. You should see one lilac diamond crossing a horizontal rail.
2. Hold `Z` or `J` while the spark is far from the gate. Both keys map to Game Boy **A**. Keep holding for longer than a trip across the screen. The spark should stay amber in exactly one place. Release and watch it resume from that spot.
3. Hold again as the center reaches the gate. Green means you caught it. A catch lasts for as long as you hold the button. Can you catch it on three consecutive trips?

### Move the gate

Move the three-tile strip four columns to the right. Change `#x9908` to `#x990C` and build again. Try a catch in the new gate. Amber? Try the empty rail where the old gate stood. A green spark there tells you the drawing moved while the scoring rule stayed behind.

Each column spans eight pixels, so add 32 to both comparisons in `LatchFrame`. Replace `76` with `108` and `84` with `116`. Rebuild. Test both locations again. The new gate should award green and the old spot amber. Save that version separately. For the remaining experiments return to the original file with the gate strip at `#x9908` and comparisons against `76` and `84`.

### Sharp edges

- **Letters appearing in the listing?** Click the game screen. If you typed into the editor, undo that edit before rebuilding.
- **Assembled but no game?** A build can assemble a ROM without an attached machine. Check the status strip for `loaded` and confirm you have libsameboy.
- **Unexpected end of file?** Check the last line. Three closing parentheses finish the jump, the frame procedure and the program.

### Under the hood

#### Stop at the first visible result

To separate drawing from movement, temporarily replace the whole fifth listing with this stationary loop. The final parenthesis still closes the program.

```text
  (defproc LatchFrame (:bank :rom0)
    (halt)
    (nop)
    (jp LatchFrame)))
```

Paste the revised file, press **BUILD & RUN** and press **RUN** if paused. When the stationary spark appears, press **PAUSE**. You now have a test card. A misplaced gate here rules out the button logic. A correct rail with a missing spark points to the sprite setup. Open **LAB** → **Memory** → **OAM**. Check the four bytes starting at `$FE00` in object attribute memory, or OAM. You want `50 08 03 00` in hex. They mean Y=80, X=8, tile 3, palette 0. Subtract 16 from Y and 8 from X to place the top left pixel at screen position (0, 64). The rail also begins at Y=64 because row 8 starts eight tiles down.

Restore the original loop and paste the complete file back into **HACK** → **CODE**. Press **BUILD & RUN**, then **RUN** if paused. Once the spark moves, press **PAUSE**. Open **LAB** → **Memory** → **WRAM** and step with **+1F**. On an ordinary moving frame the value at `$C000` increases by one. Switch to **OAM** without stepping again. The same value reaches `$FE01` when the frame paints. The wrap goes from `A0` to `08`. See [the debugger exercise](#chapter-studio-debug) for the difference between a frame and one instruction.

<a id="chapter-chroma-game-gate"></a>

#### Derive the hit test

Our eight-pixel spark has two middle columns. Choose the right one as the measuring point. The left edge is `SparkX - 8`, so the point is `SparkX - 4`. The gate covers screen X values 72 through 79. Add four to get raw X values 76 through 83.

`cp-a` sets flags as if it subtracted its operand from the accumulator, leaving the accumulator unchanged. For these unsigned bytes the carry flag means a borrow, hence “below.” The first comparison rejects anything below 76. The second rejects anything at or above 84. Test 75, 76, 83 and 84 on paper. Only the middle pair win. At one pixel per frame that gives you eight chances per trip.

#### Follow the button to the palette byte

The screen widget in [`generix/apps/gbc-studio/studio-ui.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp) translates key events into button state. On the cartridge, [`read-joypad-mask`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/macros.lisp#L469) selects each half of the joypad through `$FF00`, reads the active-low signals and complements them. It places the four action buttons in the high half of the result. Bit 4 means **A**. The instruction `(and-a #x10)` keeps only that bit. A nonzero result takes the held branch.

The register named A also holds the chosen palette for a moment. Storing it at `$FE03` before fetching X matters. Reverse those two operations and the X coordinate becomes the sprite’s attribute byte. Some values would select another video bank or flip the image. A visual glitch can be a register lifetime bug.

### System design

#### Decide who owns each byte

The cartridge owns the tile patterns. At build time [`deftileset`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/assets.lisp#L237) encodes each tile in 16 bytes. At startup the processor copies 64 bytes to video RAM. The map at `$9800` holds indices into those patterns. Each row has space for 32 indices even though the screen shows only 20. That gives `$9800 + 8 × 32 = $9900` for our rail. A second bank of video RAM holds attributes at the same addresses. Clearing those bytes selects the first background palette and tile bank.

The moving spark has a different lifetime. Its position in work RAM survives from one frame to the next. OAM gets a copy for display. That separation lets the game compare a position even when the display hardware restricts access to OAM. You can hide the sprite and keep the simulation running.

#### Give the frame a clock

The program enables only the vertical blank interrupt. Between frames the processor sleeps in `halt`. When the display finishes the visible scanlines, the processor visits the interrupt vector at `$0040`. Our handler returns immediately with `reti`, which also re-enables interrupts. The short input and drawing pass runs in the blank interval.

If you add several moving objects, budget time for those writes. One way to scale up is to prepare a full OAM image in work RAM during the visible frame and transfer it during blanking. Look for `install-oam-dma-hram` and `trigger-oam-dma` in [`generix/apps/chroma/macros.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/macros.lisp). Adding a second interrupt source also changes the design. A wake-up could then mean something other than a new frame. The game in [`generix/apps/chroma/goal-game.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/goal-game.lisp) sets a flag in its vertical blank handler and checks the flag after waking.

#### Make the next change cheaper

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

Where did the multiplication go? In [`generix/apps/chroma/sm83-asm.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/sm83-asm.lisp), `%compile-chroma-expr` recognizes a Lisp lexical variable in the assembler's environment. When the builder runs, `upper` already has a value. The assembler puts that number into the comparison instruction. The Game Boy never runs the multiplication. If you extract `LatchFrame` as a separate top-level form it loses those bindings. Keep that in mind for [live editing](#chapter-studio-live).

We compared the whole cartridge in `tests/language.lisp`. Column 9 gave exactly the same 65,536 bytes as the original source. Column 13 changed three bytes apart from the global checksum. Match the numbers to the three edits you made by hand. All values in the table are hexadecimal.

```text
ROM offset    g = 9    g = 13    meaning
$01A5           08        0C     low byte of $9908 or $990C
$029D           4C        6C     first catch position, 76 or 108
$02A1           54        74     first miss on the far side, 84 or 116
```

### See also

- [Follow a CHROMA instruction into a cartridge](#chapter-chroma-cartridge) follows the actual bytes in this game.
- [How a key press becomes a frame](#chapter-studio-frame) traces a frame on the desktop side.
- [Studio palettes](#chapter-studio-palette) follows a palette through the display.
- [Live editing](#chapter-studio-live) explores which edits can survive a running game.

[Back to contents](#contents)

---

<a id="chapter-studio-palette"></a>

## 07 · Give one slime a different color

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

The first time we moved a color toward yellow, four enemies changed together. Let's break that link. The trick is to leave green alone. Slime Arena already has a red palette. We need to persuade exactly one slime to use it.

<a id="chapter-studio-palette-editor"></a>

### Read the evidence

Return to [the slime experiment](#chapter-chroma-turn-yellow). Use a single Studio and an expendable, fresh Slime Arena. After you pick a slime, **EDIT PAL** brings up `OBJ_PAL_1`. Before the edit the strip at the bottom of the editor says **SYNCED**. Next to it, in this build of the game, it says `ROM $00:$0C1A`.

Choose swatch **2** and click at the far right of **R5**. The three sliders should now read 31, 28 and 13. Step one frame. The editor says **VRAM MODIFIED**. That label is shared with the sprite editor. In this case the bytes you changed are in the Game Boy's sprite palette memory. The tile drawing is untouched.

Now press **REVERT** and step again. The green is back. There's a subtle question here. How did the editor know which green to put back? You could have loaded an arbitrary ROM, even one Studio has never seen before. The editor made a copy when you chose **EDIT PAL**. Picking an object again and loading its palette again takes a new copy. Do that while the slimes are yellow and you can make yellow the new starting point.

### Decide which copy you want

**To try a color for a few seconds**, edit the swatch and use **REVERT** before you load another palette. The game can also replace your colors when it next loads its own palette data. Slime Arena does that during startup.

<a id="chapter-studio-palette-proof"></a>

**To keep the color in a game you own**, edit the game's source and rebuild. In [Slime Arena](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/goal-game.lisp), `ArenaObjPalettes` contains eight groups of four colors. Changing `#38E068` to `#F8E068` in a working copy makes all four slimes yellow on a clean start. The one-slime change below leaves that line alone.

![A new build gives only sprite 2 the red palette. The other three still use green.](../examples/figures/ruby.png)

*Ruby Arena. A new build gives only sprite 2 the red palette. The other three still use green.*

**To patch a cartridge image**, read the last section before using **COMMIT->PATCH**. A patch changes bytes in the machine's copy of the ROM and adds an entry to a list you can reverse. **EXPORT** uses the active CHROMA program's assembled bytes. You can therefore see yellow on screen and export a game that starts green.

**To get Lisp for a selection**, first save the contents of **HACK** → **CODE** somewhere safe. **EMIT->CODE** replaces that buffer. It emits a definition for the asset you loaded. You still need to put the relevant change into your game's source.

#### Change a drawing instead

Double-click a slime. Studio opens **MAKE** → **SPR** with its tile and palette. Right-click one green square in the enlarged drawing to erase it. Step a frame. Look at the same square on another slime. When you change a tile shared by four sprites you change the *shape* of all four. Press **REVERT** while the original drawing is still loaded and step once more. If you want an individual scar on one enemy, give that enemy its own tile number. For a red enemy the palette number is enough.

### Under the hood

#### Read one pixel

The two things you can inspect answer different questions. A [`gbc-vram-tile`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L226) carries a bank, an index and an address. A [`gbc-palette`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L228) tells you which set of four colors to read and whether it's for the background or for sprites. A color index without that second choice can't tell you the color on screen.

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

<a id="chapter-studio-palette-ruby"></a>

#### Give slot 2 palette 5

In the source find the line that generates the slime drawing routine.

```lisp
(emit-entity-oam-sync 'slime :oam-slot-base 1 :tile 2 :palette 1)
```

[`emit-entity-oam-sync`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/entities.lisp#L568) in [entities.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/entities.lisp) walks the four entity slots, hiding inactive ones and writing Y, X, tile and flags for active ones. Changing `:palette 1` to `:palette 5` here would give all four slimes the ruby palette. We need one extra decision after the common work.

Make an independent copy of the **entire** `(defchroma-program chroma-slime-arena …)` form from `goal-game.lisp`, ending immediately before `(defun build-chroma-slime-arena`. Name your program `ruby-arena` in place of `chroma-slime-arena`. Leave the cartridge title `SLIMEARENA` alone. Studio's CHROMA system already has the helper defined above the form.

In `MainLoop`, immediately after `(gcall SLIME_SYNC_OAM)` and **before** the audio tick, insert the following expression. There is also a `call-sub` at startup. Leave that one alone.

```lisp
      (asm
        (ld :a (:@ #xFE0B))
        (and-a #xF8)
        (or-a 5)
        (ld (:@ #xFE0B) :a))
```

Save any work first. Follow the clearing and pasting steps in [Build Latch](#chapter-chroma-game) to put your complete revised definition into a fresh **HACK** → **CODE** buffer. This time check for `(defchroma-program ruby-arena …)` at the start. Review the code before **BUILD & RUN**, which evaluates Lisp in the desktop and replaces the running game. Look for `Built & loaded RUBY-ARENA`. Start **RUN** if paused. After the first few turns use **LAB** → **OAM** to check the **Pal** column against the **#** column.

```text
slot                 0    1    2    3    4
Pal                 P0   P1   P5   P1   P1
Tile               $01  $02  $02  $02  $02
```

Why `$FE0B`? The first record begins at `$FE00`. Add eight bytes for two records, then three to reach the flags. The low three bits select a palette. `$F8` preserves the other five bits, including the tile bank and flips. OR puts 5 in the newly cleared bits. Run the change before the common routine and it would be overwritten. Run it once at startup and it would last until the first update. This is why we changed **where the game writes the row**.

You can get the original game back with **OPEN** → **CHROMA** → **Slime Arena** → **LOAD**. The original builder still has its own name. The exercise deliberately ties red to a slot. If the game ever reuses slot 2, the new occupant inherits the color. To make red a property of one enemy, give it a field and use that field in the code that writes each active record. A fixed slot is a good way to prove the idea and a poor way to represent an identity.

<a id="chapter-studio-palette-lava"></a>

#### Try a second route from the workbench

With the original Slime Arena running in a single Studio, look for `ArenaBgPalettes`. The arena floor alternates between background palettes 0 and 1. We'll change the first two colors in palette 0. Predict which parts of the floor will stay dark.

Use an empty Super-Workbench code buffer. The following command queues work on the desktop. Review it, switch **SANDBOX** to **LIVE**, then choose **EVAL BUFFER**. Only run code you trust in this mode. The isolated sandbox can't reach the game. The Handbook reader never executes the listing.

```lisp
(generix.workbench-eval:queue-desktop-command
 (lambda ()
   (chroma:chroma-workbench-eval-and-patch
    '(defpalette "lava-floor" :bg 0
      '("#401808" "#F08A30" "#5A6C8E" "#161B28")))))
```

Resume or step if paused. Orange lines appear on half the floor tiles. To restore the visible colors replace the first two strings with `#283044` and `#38445E` and repeat. Switch back to **SANDBOX**. Reload the original game before further experiments. Restoring visible bytes leaves a bookkeeping problem we'll examine in [the two-window experiment](#chapter-studio-design).

[`queue-desktop-command`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-eval.lisp#L248) moves the edit from the evaluation worker to the UI thread. [`chroma-workbench-eval-and-patch`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/visual-editors.lisp#L349) recognizes `defpalette` before ordinary evaluation. The string `"lava-floor"` doesn't have to match any symbol in Slime Arena. `:bg 0` tells the writer where to put the four colors.

### System design

<a id="chapter-studio-palette-writer"></a>

#### Two ways to reach the same eight bytes

The selection bar in [studio-flows.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-flows.lisp) turns **EDIT PAL** into a palette object for the selected sprite. [`gbc-studio-open-palette-in-pal`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L2278) finds the editor. [`chroma-load-palette-into-editor`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/live-roundtrip.lisp#L321) remembers the original four colors, scans the cartridge for their eight bytes and gives the editor its starting values.

After that the pointer handler in [visual-editors.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/visual-editors.lisp) can update a single channel. An agent sending [`chroma_hot_patch`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/semantic-debug.lisp#L765) through [semantic-debug.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/semantic-debug.lisp) supplies all four colors at once. Both paths end at [`chroma-hot-patch-palette`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp#L274). The agent doesn't pass through the editor's selection or its undo snapshot. A swatch on screen can therefore disagree with live memory. Loading the palette again takes a fresh snapshot.

Trace `#38E068` through [`rgb888->rgb555`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/assets.lisp#L13). Discard the bottom three bits of each channel. This gives R=7, G=28, B=13. Pack them as `R + 32 × G + 1024 × B`. The result is `$3787`. Raising R to 31 gives `$379F`. The low byte goes first. The writer sends eight bytes to [`gbc-write-region`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/protocol.lisp#L230), beginning at byte 8 of `:obp` because this is sprite palette 1. Only byte 12 changes.

```text
offset in :obp      08 09 10 11 12 13 14 15   (decimal)
before              00 00 FD 7B 87 37 02 11
after               00 00 FD 7B 9F 37 02 11
```

The SameBoy method in [sameboy-backend.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/sameboy-backend.lisp) crosses into `gx_gbc_write_region` in [the C shim](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/gbc_sameboy_shim.c). If your bytes look right but the picture hasn't changed, check the next rendered frame and then the palette cache refresh in the shim. You can capture the game display with [`gbc_screenshot`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-server.lisp#L1558).

<a id="chapter-studio-palette-ledger"></a>

#### What did the commit commit?

We ran both branches of this experiment in `tests/window.lisp`. The first time **REVERT** returned the slimes to green. The second time we committed the yellow edit. Here are the values for swatch 2 after each operation, with no game restart in between.

```text
Operation              Live color    Machine ROM   Builder ROM   Revert target
Load the palette         3787           3787          3787          3787
Press R5                 379F           3787          3787          3787
Commit to patch          379F           379F          3787          379F
Revert in PAL            379F           379F          3787          379F
Disable ROM patch        379F           3787          3787          379F
```

[`chroma-commit-editor-to-patch`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/live-roundtrip.lisp#L490) in [live-roundtrip.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/live-roundtrip.lisp) searches for the original eight bytes and uses the first match. Our match began at `$0C1A`. A match is evidence. Another asset can contain the same bytes, and a compressed asset might never occur verbatim. Inspect the address before relying on it. A successful commit advances the editor's snapshot. **REVERT** now means “restore the committed yellow.”

To disable the patch while the same game is still loaded, open **HACK** → **PATCH**. Click its ledger row once and look for **OFF**. The patch ledger records the original and replacement ROM bytes. [`chroma-toggle-rom-patch`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/rom-patcher.lisp#L334) can restore those original bytes. The game copied the palette out of the ROM earlier, so disabling the patch leaves the on-screen copy yellow. Start the original game afresh to reload its colors. For a lasting source change, rebuild from the edited source and verify a clean boot of that artifact.

### See also

- [Change code while a game runs](#chapter-studio-live) to discover a different rule for replacing a procedure.
- [Investigate the palette writer](#chapter-studio-design) with two games in the same Lisp image.

[Back to contents](#contents)

---

<a id="chapter-studio-live"></a>

## 08 · Change Latch in the middle of a lap

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

[`latch.chroma.lisp`](../examples/latch.chroma.lisp)

How would Latch feel if the spark came back almost twice as often? You can answer that question before the spark finishes its current trip. We’ll change the end of the rail while keeping the spark exactly where it is. Then we’ll make a bigger edit and find out why CHROMA Studio can report success while the game goes back to its original behavior.

### Establish a starting point

Use the original `examples/latch.chroma.lisp` from the Handbook checkout. If you moved the gate in [Build Latch](#chapter-chroma-game), keep that version separately. Follow the loading directions there to build the original game in **DEBUG** → **HACK** → **CODE**. Build from source so CHROMA knows the names and sizes of the procedures in this ROM. Keep only one Studio machine open for this exercise.

Press **RUN** if paused. Let the spark travel the full width of the rail. Release all buttons and **PAUSE** while it’s somewhere to the left of the gate. Use **LAB** → **Memory** → **WRAM** and note the first byte at `$C000`. That’s the spark’s X coordinate. Say you got `28` in hex, or 40 in decimal. After one ordinary frame you’d expect `29`.

Before each patch, check **LAB** → **CPU**. The program counter, **PC**, shows where the processor will fetch its next instruction. If it lies between `$0300` and `$030D`, you’ve stopped inside the procedure we’re changing. Press **STEP** until the processor returns to the frame loop. Check the X coordinate again if you advanced.

Go back to **HACK** → **CODE**. Keep a copy of the complete game in a separate file. For these experiments replace the buffer contents with **one standalone procedure at a time**. Clear the text before copying the next listing. The sequence `Esc`, `gg`, `V`, `G`, `d` puts the deleted text on the clipboard. Now copy the listing, press `i`, paste with `Ctrl+V`, press `Esc` and put the cursor on a nonblank line of the form. Clearing the buffer leaves the built game on the machine. Avoid saving this temporary buffer over the game. **EVAL FORM** runs trusted Lisp inside the desktop process.

### Try it

1. Paste the procedure below. Place the cursor on a line inside it and click **EVAL FORM**. Look for `Hot-patch :SECTION OK` and the name `LATCHSTEP`.
2. Check `$C000` again before advancing. It should still hold the value you wrote down. Press **+1F**. A value of `28` should become `29`, as you predicted.
3. Click **RUN**. The spark should now reappear at the left edge shortly after it passes the gate. The rail itself still spans the screen. Catch the spark to confirm the gate still works.

```lisp
(defproc LatchStep (:fixed-address #x0300)
  (ld :a (:@ SparkX))
  (inc :a)
  (cp-a 97)
  (jr :c .keep)
  (ld :a 8)
  (label .keep)
  (ld (:@ SparkX) :a)
  (ret))
```

The original comparison used 161. This one uses 97. The spark now visits positions 8 through 96, then wraps. To check the boundary, step from `60` in hex and look for `08` on the next frame. At one pixel per frame that’s 89 frames per trip, down from 153. The eight winning positions still run from 76 through 83. You get more attempts per minute with the same amount of time to make each catch.

### Stop the spark without pausing the game

Pause again with the spark away from the gate. Replace the entire temporary buffer with this one line and click **EVAL FORM**.

```lisp
(defproc LatchStep (:fixed-address #x0300) (ret))
```

Press **RUN**. The spark should hang in the air. Click the game screen and hold `Z` for Game Boy **A**. The spark should change to amber. Release and it returns to lilac. That color change is evidence that the frame loop is still running. The movement procedure now returns to its caller immediately.

Pause and put back the first listing. **EVAL FORM** should bring back the short lap. How did a fourteen-byte procedure fit into a space that held only one byte a moment ago?

### Ask for one more byte

This experiment can restart the game. Keep any work you care about before proceeding. Pause and try the next listing as a standalone **EVAL FORM**. It restores the long rail and adds a second increment, so we’d expect the spark to travel two pixels per frame.

```lisp
(defproc LatchStep (:fixed-address #x0300)
  (ld :a (:@ SparkX))
  (inc :a)
  (inc :a)
  (cp-a 161)
  (jr :c .keep)
  (ld :a 8)
  (label .keep)
  (ld (:@ SparkX) :a)
  (ret))
```

With the original Latch builder registered, expect `Hot-patch :FULL OK`. Press **RUN** if paused and wait for the spark to move. The long lap is back. Pause away from the ends and use **+1F** to inspect the movement. You’ll still get **one** pixel per frame. The word `OK` tells you a full load succeeded. The registered game supplied its original movement procedure.

### Keep the faster version

Open your copy of the complete game. Replace its original `LatchStep` with the last listing, in the same place inside `defchroma-program`. Save the complete source. Load that full text into **CODE** and click **BUILD & RUN**. Press **RUN** if paused. Once the spark moves, press **PAUSE** away from the edges, then use **+1F** twice. Starting from `28` you should now see `2A`, then `2C`. The gate gets harder because the spark visits only four winning positions on each trip.

### Sharp edges

- **Unexpected restart on the first edit?** If you put the cursor inside the original game, the outer form was the entire program. Restore the original file, build it, then try the standalone procedure in an otherwise empty buffer.
- **No balanced top-level form at cursor?** Check the final parentheses and place the cursor on the procedure itself. A blank line after it belongs to no form.
- **Need the original game back?** Restore the complete original source and use **BUILD & RUN**. **RST** restarts the cartridge currently in memory, including any procedure bytes already patched into it. It also clears rewind history. Avoid using **REW** across a code change. The saved machine state can come from an earlier program.
- **Unsure which program is loaded?** Stop and rebuild the intended cartridge. The patcher uses the active program’s section addresses. A matching name alone gives you no guarantee about the bytes on another machine.

### Under the hood

#### Which expression did the editor pick?

In [`generix/apps/chroma/code-editor.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/code-editor.lisp), [`code-editor-extract-top-level-form`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/code-editor.lisp#L336) scans the text while tracking parentheses, strings and comments. It starts a form when the depth goes from zero to one. When depth returns to zero, it checks whether the form spans the cursor’s line. The innermost expression under the cursor can be several levels deeper.

That rule explains two outcomes for identical `defproc` text. Alone, it becomes the input to [`code-editor-eval-form-at-cursor`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/code-editor.lisp#L460). Inside `defchroma-program`, the whole program becomes the input. The editor passes that text and the attached machine to [`chroma-workbench-eval-and-patch`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/visual-editors.lisp#L349). The dispatcher recognizes the outermost operator.

**BUILD & RUN** reads the full buffer. If it finds a program definition, it evaluates the definitions and builds the last named program. If the buffer contains only standalone patches, it sends those through the patch dispatcher in order and reports the last result. Pressing that button on the fifteen-byte listing alone cannot insert it into the registered builder.

There’s a trap here if you use desktop commands by name. [`chroma-build-and-run`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp#L851) takes a program object, a builder function or a registered program name. With no target or an unrecognized name it falls back to `CHROMA-DEMO`. [`chroma-reload-demo`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp#L863) always chooses that demo. Both can replace the game in the active Studio window. Save the complete Latch source first and use the editor’s **BUILD & RUN** when you want to test the buffer.

#### Account for the fourteen bytes

The movement procedure occupies `$0300` through `$030D` inclusive. Recall the instruction trace in [Cartridge bytes](#chapter-chroma-cartridge). The first edit changes only the operand of the comparison, at `$0305`. Here’s what the machine’s ROM region contains after each successful in-place edit.

```text
original    FA 00 C0 3C FE A1 38 02 3E 08 EA 00 C0 C9
short lap   FA 00 C0 3C FE 61 38 02 3E 08 EA 00 C0 C9
stop        C9 00 00 00 00 00 00 00 00 00 00 00 00 00
```

The section’s **length** counts the bytes its instructions use. Its **capacity** records how much room the linker reserved for it. After the stop edit those values are 1 and 14. The linker fills the unused space with zeroes, the SM83 instruction `nop`. The first byte, `C9`, returns before the processor reaches the padding. A subsequent edit can use all fourteen bytes again. The bridge reports the number of bytes written, so even the one-byte procedure reports a write of fourteen.

Follow [`chroma-eval-form`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp#L462) into [`generix/apps/chroma/studio-bridge.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp). The evaluator builds the replacement in a temporary program. [`chroma-hot-patch-section`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp#L316) asks [`try-patch-section`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/linker.lisp#L857) to measure the new section at the **old address**. The linker in [`generix/apps/chroma/linker.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/linker.lisp) measures alignment padding there too. If the replacement fits, it resolves the new local labels against the program’s other symbols and encodes the bytes in the original slot. The bridge writes that span to the machine’s ROM region. The SameBoy backend in [`generix/apps/gbc-studio/sameboy-backend.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/sameboy-backend.lisp) passes the offset and bytes to `gx_gbc_write_region` in [`generix/c/gbc_sameboy_shim.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/gbc_sameboy_shim.c). Using direct ROM access matters here. A normal processor write in the cartridge range can select a bank instead of changing the stored instructions.

A second increment costs one extra `3C`. Fifteen exceeds fourteen. The linker declines the replacement before writing any bytes. The outcome now depends on who asked for the edit.

#### Compare the editor and MCP

The editor’s dispatcher in [`generix/apps/chroma/visual-editors.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/visual-editors.lisp) can look up a registered builder by program name and call [`chroma-compile-and-load`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp#L246). A standalone procedure leaves that builder unchanged. That explains why the fallback restores the old game and loses the short-lap patch too. If there’s no registered program to rebuild, look for a failed full load or a request to reload.

The [`chroma_eval`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp#L719) handler calls the lower-level evaluator directly. For the short lap, its response includes `action = section_patched`, `rom_offset = 768` and `byte_length = 14`. Send the oversized replacement and you get `action = reload_required` with `slot_capacity = 14`. The short lap stays on the machine. An automation can stop there and ask whether to rebuild. The similarly named [`chroma_hot_patch`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/semantic-debug.lisp#L765) takes palette colors. Use [Agents and MCP](#chapter-studio-automation) to explore the tool interface.

### System design

#### Follow the change across four copies

The **source file** contains what you saved. The **builder** is the Lisp function registered when the complete program definition ran. The **assembled program** holds the ROM vector and symbol records the linker produced. The **machine** has its own loaded ROM and changing state, including `SparkX`.

An in-place patch changes the last two copies. The linker updates the assembled program’s section and recalculates its global checksum. The bridge sends the slot to the machine. The checksum bytes at `$014E` and `$014F` sit outside this slot, so comparing the entire live ROM with the program vector can show a difference even when the replacement code agrees.

This matters even if you never export. We asked the handler for [`chroma_inspect_program`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp#L725) to identify the current program, omitting the optional name. Before the short-lap patch, both checksums were `$D589` and it succeeded. Afterward the machine still had `$D589`, while the builder had `$D549`. The new comparison byte `$61` is `$40` less than the old `$A1`. The only difference between the two resulting ROMs was at `$014F`. The inspector reported a mismatch even as the spark followed its new route.

Why? The program check in `%program-matches-machine-p` compares lengths and the block from `$0134` through `$014F`, including the checksum. A successful write to a distant procedure can invalidate that test. See `tests/live.lisp` for the comparison on SameBoy. Rebuild from the complete edited source to bring the two copies back into agreement.

That distinction predicts what survives the next action.

- **RST** restarts execution from the current ROM. Latch initializes its position again and uses the patched movement code. **REL** reads a file again when the machine has a ROM path. For an in-memory SameBoy build it falls back to reset.
- **EXPORT** uses the assembled program. A patched procedure can reach the exported ROM. The generated Lisp cart includes emitted bytes and labels. Keep your original, editable procedure source separately.
- **Rebuilding from source** regenerates the cartridge from the complete definition. Closing the desktop also ends the lifetime of the in-memory builder and machine. To reproduce a live change later, put the edit into the saved program and verify a fresh build.

#### Decide when fitting is enough

A patch can fit and still be unsafe to resume. Suppose the processor has already entered the old procedure and paused at `$0306`. After the one-byte edit, that address contains padding. The return at `$0300` is behind the program counter. Continuing would run off the end of the slot. Pause between calls, check the processor is outside the section and consider any pending returns into it. If you can’t establish that, rebuild and start cleanly.

Think about data the same way. A fitting `defdata` edit to `GateRow` changes ROM bytes, but Latch copied the gate to video RAM at startup. A reset runs that copy again. A live tile edit in [One red slime](#chapter-studio-palette) targets display memory directly and can disappear when the game next uploads its art. Ask which copy the next frame will read before choosing a tool.

### See also

- [Build Latch](#chapter-chroma-game) contains the complete game and loading instructions.
- [Cartridge bytes](#chapter-chroma-cartridge) decodes the movement routine.
- [Breaks and rewind](#chapter-studio-debug) shows how to stop at a particular instruction.
- [Agents and MCP](#chapter-studio-automation) follows the MCP path.

[Back to contents](#contents)

---

<a id="chapter-studio-debug"></a>

## 09 · Catch the knight before he moves

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

Suppose you hold Right and the knight stands still. Has the game already decided to ignore you, or is there still time to change its mind?

We’ll stop Slime Arena after it counts a new turn, watch the CPU enter the routine that reads the buttons, then choose a direction. We’ll play that same turn again without pressing a key. The two endings tell us when the game made its decision.

### Establish a starting point

Use a fresh session of CHROMA Studio for this exercise. You’ll need the SameBoy emulator, an unused save slot and an empty list of debugger stops. **CLEAR ALL** removes every breakpoint and watchpoint. **S0** replaces any state in slot zero. If you have work in progress, use a separate machine or finish that work first.

1. Choose **OPEN** → **CHROMA** → **Slime Arena** → **LOAD**. Press **RUN** if needed and let the four slimes move for a couple of seconds at **1x** without touching a direction. This fills some rewind history and gets us past the game’s startup writes.
2. Press **PAUSE**. If the mode button already reads **DEBUG**, leave it there. Otherwise click it until it reads **DEBUG**. Open **LAB** → **Memory** → **WRAM**. Find the row that begins `$C000`. Write down the first three bytes. The first is the game’s turn counter. The next two record the latest button sample and the one before it. Both should be zero.
3. Open **Breaks**. Check that the table is empty and press **S0**. Leave the game paused. We’ll come back to this exact point with **L0**.

Here’s the prediction. If your first byte was `$0C`, its next value should be `$0D`. If yours was `$FF`, a one-byte counter rolls over to `$00`. We can let the debugger find the instruction that makes that change, even if we have never read the game code.

### Catch the write

Press **+WP @MEM** once. A watchpoint asks the emulator to stop when code accesses a particular memory location. This button watches a **write of one byte at the base of the Memory view**. Check for a **WP** row with address `$C000` and state **ON**. The **WATCH** button on the main toolbar belongs to the file reloader. Leave it alone.

Press **+1F** once. The CPU would normally run to the next video frame. The debugger can stop it early. Read the two lines beginning **Last Stop** and **BP ID**. In a run of the bundled game with SameBoy we got these results.

```text
Before       Memory $C000    0C 00 00
Last Stop    WATCHPOINT-WRITE
PC           $092B
Addr         $C000
Val          $0D
```

Your counter will depend on when you paused. The crucial observations are the address and the increment. **Addr** tells you which byte received the write. **Val** tells you what arrived there. **PC**, the program counter, tells you where execution was when the emulator recorded the event. Check **Memory** again. The new counter value is already in RAM.

If you see a different address, check the **WP** row. The Memory view aligns a jump to the start of a 16-byte row. Even entering `C001` can leave the base at `$C000`. If the value jumps to zero unexpectedly, you may have caught initialization. Clear the stops, get the game moving, then repeat from **PAUSE**.

### Catch the call

We know the counter changed. What’s the first thing the game does next?

1. With the machine still stopped, open **LAB** → **CPU**. Look at the instruction at the current PC. In this build it’s a `CALL` at `$092B`. Write down both its address and its destination. If you rebuilt the cartridge, follow the addresses you see.
2. Return to **Breaks**, press **CLEAR ALL**, then **+BP @PC**. Verify that the table now shows a **BP** at the instruction you found. A breakpoint watches execution at a code address. We’ve stopped asking about writes to RAM.
3. Press **+1F** again. Look for **BREAKPOINT**. On our run the stop record showed `$092B` and the value `$CD`. Look at the current CPU strip as well. It showed `$094E`. Both readings are useful. The stop record identifies the call. The CPU is now at its destination.

Before clearing anything, click the **BP** row. The chip under the game now represents a [`gbc-breakpoint`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L230), the rule that can stop you again. Compare its number with **BP ID**. The chip below the stop details represents a [`gbc-stop-event`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L234), the record of what tripped that rule. If you need to know what will execute next, use the CPU strip. It takes a fresh [`gbc-cpu-state`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L222) snapshot.

So far the knight has had no input. Press **CLEAR ALL** while still on **Breaks**. Click the game screen once, hold the Right arrow, press **F6** (the shortcut for **+1F**) and release Right. You’ve let the CPU finish the interrupted frame with a direction held. In **Memory** → **WRAM**, the counter should still have the value from the watchpoint. The next two bytes should read `01 00`. The bytes at `$C005` and `$C006` should read `80 31`. That’s the knight’s new horizontal position, 49½.

While paused, open **LAB** → **OAM**. This is the sprite table. Click row **0**, the knight. Look for `(41,48)` in the chip under the game. Leave that sprite selected for the replay.

#### Play the same turn the other way

With all stops cleared and no buttons held, choose **Breaks** → **L0**. Check that the first byte in **Memory** has returned to your starting value. Press **+1F** once. Compare the two outcomes. Using our example counter, the first seven bytes should look like this.

```text
                  frame  now  prev  flag  mode  X low  X high
Starting slot       0C    00    00    00    00    00     30
Late Right          0D    01    00    00    00    80     31
No direction        0D    00    00    00    00    00     30
```

The game counted the same turn in both runs. You changed its outcome by pressing Right **after** the counter advanced. The half pixel lives in the low byte of X. [How a key press becomes a frame](#chapter-studio-frame) shows how the next Right turns it into a whole pixel.

#### Why does the knight still say 41?

Go back to **LAB** → **OAM**. Read row **0** before clicking it. X should now be **40**. The chip can still say **41**. Which one should we believe?

1. In **Memory** → **OAM**, read the second byte of the first row at `$FE01`. Expect `30` in hexadecimal, or 48 in decimal. The game copies only the whole part of X into sprite memory. Subtract eight from X and sixteen from Y for screen coordinates. The raw position (48,64) puts the knight at (40,48).
2. Return to the **OAM** table and click row **0** again. The chip should change to `(40,48)` without advancing the game. If it does, selecting the sprite again accounts for the difference.

The chip holds the [`gbc-oam-sprite`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L224) you picked. Loading **L0** and stepping gave the table new objects. You were still looking at the old one in the chip. If someone reports that a restore failed, ask which of these they checked.

#### Go farther back

Stay paused and press **REW**. Read the game counter again. The newest snapshot may coincide with your original pause, or lie a few turns before it. Press **REW** once more. During uninterrupted ordinary play the second snapshot should be four turns older than the first. For example, `$0C` goes back to `$08`. Through rollover, `$02` goes back to `$FE`.

If **FR** in the CPU strip stays put, check `$C000` before concluding rewind failed. The game goes back while the emulator’s count of completed display frames stays where it was. A previously drawn image can also linger until the machine draws again.

Finish with **L0** to recover your starting turn, confirm the **Breaks** table is empty, then press **RUN**. The save slot remains in memory. Loading it doesn’t replenish the rewind entries you consumed.

### Under the hood

#### Turn a memory address into a source location

Start in [`generix/apps/chroma/goal-game.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/goal-game.lisp). Find the `defwram game` form. It pins the structure at `$C000`, and `frame` is its first field. The next fields are `joypad`, `prev-joypad`, `vblank-flag` and `mode`. In this build the player structure follows it. The opening bytes of the row give us a compact account of a turn.

Find these lines in `MainLoop`. They are part of the cartridge definition.

```lisp
(set! (field game vblank-flag) 0)
(inc! (field game frame))
(gcall ReadJoypad)
(gcall UpdatePlayer)
```

The watched write completes the increment. The following call goes to `ReadJoypad`. The instruction encoding explains the two PCs. In this build the bytes at `$092B` are `CD 4E 09`. The opcode `CD` means an unconditional call. The address comes low byte first, so `4E 09` means `$094E`. Execution will return to `$092E`, past those three bytes. Look at the stack pointer in **CPU** before and after the call. It should drop by two as the CPU saves that return address.

At `$094E` the routine still has to copy the old sample into `prev-joypad` and read the joypad register. That’s why the late key press works.

Try pressing Right one instruction too late. Pause, load **L0** and repeat the watchpoint and breakpoint steps to reach `$094E`. Press **CLEAR ALL**. Open **CPU** and use **STEP** with no direction held until the next instruction is the `RET` at the end of `ReadJoypad`. The preceding instruction has stored zero at `$C001`.

Open **Memory** → **WRAM**. Click the game screen and hold Right through two presses of **F6**. Which turn gets the new bit? The first press finishes the turn with the zero already in memory. The second gives the game another chance to sample Right. Check for `01 00` at `$C001` and `$C002`, then release Right.

#### Check a name against the bytes

In **Memory**, enter `ReadJoypad` in **Filter/$Addr** and press **FIND**. If you get a match, click the row. It selects a [`gbc-symbol`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L232) and moves the memory view to the row containing its address. Check both **Bank** and **Addr**. For **no matches**, clear the filter and press **FIND** again. **No symbols loaded** means the table is missing. **Empty symbol table** means the table has no rows. Read the two displays separately. **Bank** shows `--` for an unbanked symbol and `$00` for bank zero. The selected symbol’s chip omits the bank in the first case and includes `00:` in the second. You can always enter `$094E` directly for this build.

Here’s how to check an agent’s explanation of that call. These are tool arguments for the recorded stop, so you can work through them on paper. [Agents and MCP](#chapter-studio-automation) explains how to isolate an experiment.

- Ask [`gbc_disassemble`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-server.lisp#L1274) for `{"address":2347,"count":1}`. That’s the stop PC in decimal. Look for `[205,78,9]` in the first instruction’s `bytes`. Using `"PC"` would follow the current CPU into the callee and skip the instruction we want to verify.
- Ask [`gbc_symbols`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-server.lisp#L1334) for `{"address":2382,"bank":0}`, the destination. Check `loaded` first. Then look for a matching `symbol` with zero `offset`. A nearby label plus a distance is a clue about where to read next.

Both tools work with the machine in [`generix/apps/gbc-studio/mcp-server.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-server.lisp). If an agent offers a listing from [`chroma_disassemble_proc`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp#L734), ask which build it used. That tool reads a named section of the assembled program in [`generix/apps/chroma/studio-bridge.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp). [Live code changes](#chapter-studio-live) shows how the two copies can diverge after an edit. Keep the bytes from the stop before rebuilding.

### System design

#### A stop event describes one moment in an instruction

Follow `%studio-add-watch-at-mem` in [`generix/apps/gbc-studio/studio-ui.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp). It calls [`gbc-add-watchpoint`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/protocol.lisp#L241) with length one and a write flag. The corresponding execution control calls [`gbc-add-breakpoint`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/protocol.lisp#L238) with the current address. The table says **ANY** for a breakpoint without a bank restriction. A banked game can map different routines into the same address. Our call sits in the fixed ROM area. For code in the switchable area, record the bank and use the protocol’s bank argument when you need a precise match.

In [`generix/c/gbc_sameboy_shim.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/gbc_sameboy_shim.c), compare `gx_write_mem_cb` with `gx_exec_cb`. Each records the first matching event during a step. The write callback records the address on the bus, the data and the CPU’s PC, then returns true so the write proceeds. The execution callback records the instruction address and opcode. That explains why **Val** changed meaning between the two stops.

Neither callback unwinds the CPU in the middle of `GB_run`. The outer loop regains control when that call returns. It then sees the recorded stop and exits. The next CPU snapshot can therefore point into the called routine. If you investigate a write by disassembling only the instruction at the recorded PC, you can end up blaming the next instruction. Trace the data address and check the preceding control flow.

#### What does a selection own?

At first the chip holds the [`gbc-machine`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L220). Inspecting that machine calls `gbc-snapshot-cpu` and reads the latest stop. After you pick a sprite, `%studio-select-object` puts that particular object and its formatted label in the chip. Look for `gbc-oam-entries` in [`generix/apps/gbc-studio/sameboy-backend.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/sameboy-backend.lisp). Every read constructs fresh objects. In Studio, `%studio-sync-oam-table` replaces the rows when the revision changes. A selection keyed by sprite number could follow row zero across time, but a game can reuse that number for an entirely different character.

You can see the same distinction in a machine reading. For the Late Right turn, [`gbc_oam`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-server.lisp#L1327) with `{}` should give `x` 49 and `screen_x` 41 for `index` 0. Save that reading alongside the turn number and input if you want to compare it with a later selection.

#### What a rewind can restore

In [`generix/apps/gbc-studio/gamepad-rewind.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/gamepad-rewind.lisp), [`gbc-rewind-push`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/gamepad-rewind.lisp#L329) records every fourth sample by default. Studio keeps 180 entries. At normal speed that gives about twelve seconds. Manual **STEP** and **+1F** bypass the running loop that feeds this buffer. An early debugger stop also exits the loop before the usual push. For a repeatable experiment, take a named checkpoint with [`gbc-save-state`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/protocol.lisp#L244) before setting the trap.

[`gbc-rewind-step-back`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/gamepad-rewind.lisp#L353) consumes the newest entry. SameBoy restores its state from a byte buffer. The shim keeps its own frame and cycle counters outside those bytes, and the Lisp backend clears the last stop. The breakpoint tables survive. A saved state can put you right back on course to hit the same trap.

That boundary gives you a practical test for any future debugging session. Choose one piece of evidence the game owns, such as its turn counter or a player coordinate. Choose another the debugger owns, such as a breakpoint address. Restore a checkpoint and check both before continuing. You can then tell which parts of the experiment you’ve repeated and which ones you still need to set up.

[Back to contents](#contents)

---

<a id="chapter-studio-automation"></a>

## 10 · Can one button press score twice?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

[`studio_probe.py`](../examples/studio_probe.py)

Hold the A button in Slime Arena. The knight changes color and the game awards a point. Keep holding. Does the game need a second press to award another point?

An agent could read the game and make a good guess. Ask it for something you can check instead. **On which turn do a held button and a one-turn tap first produce different scores?** Have it show the score and the dash timer on either side of that turn.

We’ll answer with two plays of the same cartridge. Each gets its own emulator. You can leave your game open, and you can run the experiment without an AI account.

### Decide what to share

The **AGENT** and **MCP** buttons sit beside each other in CHROMA Studio. Imagine you’ve paused at the instant the knight changes color.

**AGENT** can send a description of that moment immediately. Check [the active recipient](SESSIONS.md#chapter-agents-at-your-desk-target) before clicking. Studio supplies no explicit target. It can include the ROM path, selected object, current tab, CPU registers and last debugger stop. The toolbar can say **Presented** even if the transport refused the message. Check [the dispatch result](SESSIONS.md#chapter-agents-at-your-desk-receipt) before assuming delivery. A packet gives the agent a starting point. It can explain what the CPU was doing then, but the packet won’t tell it how the score changes ten turns later.

**MCP** starts a local service that accepts commands against the machine in that window. The listener is shared by all Studio windows in the image. If you see `MCP*`, clicking can stop the other window’s listener. An agent using the Model Context Protocol can ask for memory, advance the game or replace the cartridge. The listener also accepts tools that evaluate Lisp. Give only trusted clients access. A request to look at your paused game might warrant a connection like that. This question needs two clean starts, so leave the button alone.

### Run the two plays

The Handbook includes a small MCP client in `examples/studio_probe.py`. Run these commands from the Handbook checkout. The example uses Python’s standard library and the Generix launcher, which requires Python 3.10 or later. It expects a working SameBoy build of Generix next to the Handbook. Use `--generix /path/to/generix` on both commands for another checkout.

```sh
python3 examples/studio_probe.py
python3 examples/studio_probe.py --tap
```

Each command starts a separate headless server, loads the built-in Slime Arena cartridge and waits for the knight to be ready. **Turn 1** is the first turn with A pressed. The initial boot animation doesn’t count. The script checks every row and exits with a failure if the experiment changes.

These are the rows to compare. The timer and score are decimal.

```text
headless sameboy cgb-e SLIMEARENA $4E91E313 83b63cc

       Hold A                Tap A once
turn   A   score  timer      A   score  timer
   1   1       1     10      1       1     10
   2   1       1      9      0       1      9
   9   1       1      2      0       1      2
  10   1       1      1      0       1      1
  11   1       2     10      0       1      0
```

The input histories diverge on turn 2. The scores stay equal through turn 10. On **turn 11** the held button earns a second point. Look at the timer. In the first play it goes straight from 1 to 10. In the other it reaches 0. That’s a clue about the order in which the game checks the timer and the button.

The first line identifies the transport, emulator, machine model, cartridge title, ROM checksum and reported Generix revision in our run. Save that line with the results. Two builds can display the same game title while running different code.

#### Check one row by hand

If you have a spare game in CHROMA Studio, load a fresh Slime Arena, let the slimes start moving and pause. Open **LAB** → **Memory** → **WRAM**. Look at the row beginning `$C000`. Find the third group of four bytes. It starts at `$C008`. Its last two bytes are the score and timer.

Click the game once. Hold **Z** on your keyboard for the Game Boy’s **A** button. The keyboard’s A key moves left. Tap **F6** once to advance a frame. Look for `01 0A` at the end of that group. The memory view shows hexadecimal, so `0A` means ten. Keep Z held for nine more steps. You should see `01 01`. Now choose whether to release Z before the next step. Predict the bytes before you look.

#### Give an agent the same assignment

Here’s a prompt for a coding agent with access to the checkout. You can compare its evidence with your own.

```text
Run examples/studio_probe.py with and without --tap.
Use only the private headless machines the script starts.
Report the ROM checksum, the first turn on which the button
samples differ, and the first turn on which the scores differ.
Explain the timer transition using UpdatePlayer and ScoreBonusFar.
If either run fails, report the failure and stop.
```

If the launcher reports that SameBoy is unavailable, check `build/libgenerix_gbc.so` and the boot ROMs in the Generix checkout. See [Meet Studio](#chapter-chroma-no-libsameboy) for the build steps. A source launch needs SBCL and the `cl-side2` dependency. If the launcher uses an old `build/generix-gbc-mcp.core`, rebuild it with `make gbc-mcp-core` in Generix. An old core can contain earlier game builders, even when the checkout has moved on.

<a id="chapter-studio-automation-cable"></a>

### Can two cartridges talk?

With SameBoy and a cartridge loaded, choose **LAB → LINK → Pair ROM**.
Two private CGBs boot from the current cartridge. Press **+60F** a few times
to reach the title. Use the P1 and P2 rows to tap different buttons. Each tap
advances both machines by five frame intervals, three pressed and two released.
Use **Unplug** to simulate a loose cable, **Plug** to reconnect, and **Close**
to discard both machines. Pair again after changing the ROM.

For the same experiment over MCP, send **gbc_link** the arguments
`{"action":"start"}`, then `{"action":"step","frames":140}`. Try
`{"action":"step","frames":3,"buttons_a":["a"],"buttons_b":["b"]}`.
Inspect the other screen with `{"action":"screenshot","side":"b"}`.
Finish with `{"action":"close"}`. The pair belongs to the debugger machine.
The test cores have no battery file. The main debugger keeps its original game.

### Under the hood

#### Who supplies the clock?

Set one player to internal clock and leave the other listening. Predict
which side's `clock_bits` will grow. The shim runs whichever core has used
fewer clock ticks, then exchanges data bits on the serial callbacks.
Eight clock edges can happen with nobody listening. Check the recipient's
buffer with **gbc_link** using action **read** before claiming success.
The separate lockstep comparison runs the same inputs on two ROMs without
a cable.

#### Why the score changes on the eleventh turn

In [`generix/apps/chroma/goal-game.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/goal-game.lisp), find `UpdatePlayer`. Read the first and last tests together. At entry, a positive `dash-timer` gets decremented. If it reaches zero the knight leaves the dash state. Later in the **same call**, the game checks whether A is held and the timer is zero. If both tests pass, it calls `ScoreBonusFar` in another ROM bank. That routine adds one to the score and loads 10 into the timer.

Turn 1 starts ready to dash. On turn 11 the timer enters at 1, reaches zero, then immediately gets reset in the held case. A measurement at the frame boundary misses that intermediate zero. The tap run makes it visible by removing the condition that restarts the timer.

You can test a different rule in your own copy of the game. Imagine requiring A to be clear in `prev-joypad` as well. Both runs would then end with one point. To distinguish that rule from a broken dash, add a third play in which you release A on turn 10 and press it again on turn 11.

How could an agent check that we counted the bytes correctly? At the end of turn 11 in the held run, before closing that private machine, it could ask [`chroma_inspect_struct`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/semantic-debug.lisp#L549) for `{"struct":"player"}`. Predict `fields.score.value` of 2 and `fields["dash-timer"].value` of 10. Compare their `address_hex` entries with `$C00A` and `$C00B`. The tool uses the compiled field layout to read the same RAM as the probe. Agreement checks our interpretation of the row. Both readings would miss the same brief zero.

Keep the request that small. In [`generix/apps/chroma/semantic-debug.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/semantic-debug.lisp), `%mcp-chroma-inspect-struct` treats a `field` argument as part of a write request. Giving the field alone raises an error. Supplying the field and a valid `value` changes the running game. To read one field, select it from the reply.

<a id="chapter-studio-automation-timer"></a>

#### Catch the missing zero

We can see the zero even with A held. In [the debugger chapter](#chapter-studio-debug), **+WP @MEM** watched the first byte of a row. The timer lives eleven bytes into that row, at `$C00B`. The tool [`gbc_breakpoints`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-server.lisp#L1397) takes an exact address. Add `--watch` and predict how many times each run will stop for a write.

```sh
python3 examples/studio_probe.py --watch
python3 examples/studio_probe.py --watch --tap
```

Here is what happened between the last two rows in our runs. The program counter is the one the stop event reports. Use the watched **address** and **value** to identify the write.

```text
A held    PC $0987   $C00B <-  0   score 1
          PC $427E   $C00B <- 10   score 2

Tap       PC $0987   $C00B <-  0   score 1
```

Read `watch_timer` in `examples/studio_probe.py`. After turn 10, `add_wp` installs a one-byte write watch. The probe requests one frame. The first write stops it early. It reads the score and timer, checks that the turn counter advanced once, then asks for another frame with the same buttons. In the held case, a second write stops the machine **on that same turn**. Only the next request reaches the video boundary. The probe removes its own watch by ID.

A script that counted calls to `gbc_step` would report three frames for the hold and two for the tap. The game advanced one turn in each. Pick the event that represents the unit you want to measure.

#### Follow one request all the way through

The Python function `turn` sends two requests per turn. Here’s the first one from a held turn with an illustrative request number. The launcher expects one JSON object per line.

```json
{"jsonrpc":"2.0","id":41,"method":"tools/call","params":{"name":"gbc_step","arguments":{"mode":"frame","count":1,"buttons":["a"]}}}
```

1. In [`generix/apps/gbc-studio/mcp-stdio.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-stdio.lisp), [`run-gbc-mcp-stdio`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-stdio.lisp#L44) reads the line and calls [`handle-mcp-json-line`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-server.lisp#L2500). The server already holds a machine. The request number matches a reply to a question. It has no bearing on the emulator’s frame count.
2. In [`generix/apps/gbc-studio/mcp-server.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-server.lisp), `%dispatch-mcp-request-inner` looks up [`gbc_step`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-server.lisp#L957) in the built-in dispatch table and calls `%tool-gbc-step` with that machine and the arguments. The handler converts A to the mask `$10`, saves the previous mask and applies the new one.
3. A one-frame request calls [`gbc-step-frame`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/protocol.lisp#L220). The SameBoy backend runs to a video boundary or an earlier stop. Before returning, the handler restores the previous button mask. The response includes a stop event. A breakpoint can interrupt the request, so the probe checks `stop_event.reason` before trusting the result.
4. The second request calls [`gbc_read_memory`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-server.lisp#L1210) with address `$C000` and length 12. The default region is the CPU bus. If you instead choose the `wram` region, use offset zero for the same starting byte. The client uses the `bytes` array inside `result.structuredContent`. Offset 0 is the turn counter, 1 is the game’s last button sample, 10 is the score and 11 is the timer.

At the end of the held run, [`gbc_status`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-server.lisp#L880) reports a key mask of zero. The game’s last sample still reads `$10`. Can both be right? The game remembers what it read during the frame. The emulator reports the switches **now**. Between headless step requests no game instructions run, so supplying A on eleven successive steps looks like one continuous hold to the cartridge.

When adapting the script, keep both error checks. An unknown tool can produce a JSON-RPC `error`. A recognized tool that fails during execution can return a normal response with `result.isError` set. A missing score in either case tells you nothing about the game.

### System design

#### A description has a sender and a recipient

Trace **AGENT** to [`present-gbc-state-to-agent`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/agentic.lisp#L736) in [`generix/apps/gbc-studio/agentic.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/agentic.lisp). It passes the Studio object to [present-to-agent](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agentic/agentic.lisp#L1580) when the agent integration is loaded. The serializer combines window details with a snapshot of the machine. A failed delivery can produce a failed dispatch record without signaling an error to the button. Check the receiving agent or the dispatch history before assuming it saw the game. When the integration is absent the function can return a packet to its Lisp caller without sending anything.

<a id="chapter-studio-automation-transport"></a>

#### Choose who advances time

An MCP client launches [`generix/scripts/generix-gbc-mcp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/scripts/generix-gbc-mcp) and exchanges messages on standard input and output in every mode. What sits behind those streams changes.

**Headless** starts an executable Lisp core or loads the server from source. The probe specifies `--mode headless --backend sameboy`. The first option bypasses socket discovery. The second makes startup fail if the real emulator is unavailable. The client checks `serverInfo.transport` during initialization, announces that initialization is complete, lists the tools and calls `gbc_status`. Before loading a game it checks `mcp_transport`, `studio_attached`, `server_pid` and `backend`.

**How can two machines with the same model disagree?** Both the real emulator and the test double can report `cgb-e`. The model names the hardware we asked for. The backend tells us what is answering. If the probe sees `mock`, a different PID or an old server that can't say, it stops before replacing the cartridge. For an old saved server, rebuild with `make gbc-mcp-core` from the matching Generix checkout.

In Lisp, ask [`gbc-backend`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/protocol.lisp#L213) about the machine. A mock-only image can answer `:mock` even when no SameBoy class exists. A method in [`generix/apps/gbc-studio/sameboy-backend.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/sameboy-backend.lisp) supplies `:sameboy` when that backend is loaded and running. The MCP server translates the answer into a string. Closing the headless client's input stream releases its private machine.

There’s no desktop session poller in that process. Leave the client thinking for a minute and the timer holds its value. You can still request [`gbc_screenshot`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-server.lisp#L1558) to inspect the emulated screen. You give up the window, its current selection, the editor buffer and the desktop’s input and rendering schedule. A headless pass establishes the cartridge’s behavior. It can’t establish that the keyboard reached the right window or that the desktop displayed every frame.

**Attach** (`--mode attach`) connects to a running Unix socket and fails if it can’t connect. In the toolbar, **MCP** passes that window’s machine to [`start-gbc-mcp-server`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-server.lisp#L2636). If another process is already listening there, expect **MCP start failed**. Compare `server_pid` in the status reply with the [Listener's process number](SESSIONS.md#chapter-agent-tools-practice). This can distinguish a separate emulator from your desktop. A client expecting to inspect the visible game should also check for `live-studio`, `studio_attached` true and the expected ROM checksum. For a test of the label, imagine starting MCP on machine A and opening Studio B. The socket still belongs to A. The label can change to `live-socket` because the check compares the server’s machine with the [active Studio](#chapter-studio-extension-active), now B. Clicking back into A does not make it active for that comparison. A starred MCP button in B can stop the server attached to A. An open socket alone is weak evidence about which game you’re looking at. Stop a listener you started with the toolbar button when finished. Closing the window can leave its machine retained by the server.

**Auto** (`--mode auto`) can choose either route. Without a ROM, symbols, model or backend override, it tries the socket first. A different window or a listener started since yesterday can change where the same command goes. Choose an explicit mode whenever the identity of the game matters.

#### Two clients, one timer

Suppose a live client advances turn 10 with A held. Before it reads memory, a second client steps once with no buttons. The first client now reads score 1 and timer 0. It might conclude that a held A failed to restart the dash. The turn counter exposes the extra step. The same interference can happen with one client if the player leaves **RUN** active. The session loop in [One frame](#chapter-studio-frame) can advance the shared machine while the client prepares its next request.

The server locks individual requests. For a live desktop, socket workers send emulator work to the session’s main loop. Long frame requests can be split into slices of up to 200 frames so the desktop gets turns too. A lock on a request gives no exclusive ownership across a separate step and read. For live measurements, pause, agree on one operator, check the starting turn and reject unexpected jumps. For two independent hypotheses, give each its own headless process.

#### Could a failed save cost you a checkpoint?

Work this one out on paper. A player presses **S0** after turn 10, score 1. An attached agent advances the held run to turn 11, score 2. It asks [`gbc_save_state`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-server.lisp#L1448) to save `slot-0` and also write a file. The file write fails. What score will **L0** recover?

**Two.** Studio spells the button’s slot `slot-0`. In [`generix/apps/gbc-studio/sameboy-backend.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/sameboy-backend.lisp), a successful in-memory save replaces the [`gbc-save-slot`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L236) under that name in the machine’s table. The tool does that first. An error in the subsequent file operation leaves the replacement in place.

Give an experiment its own unused slot name on a private machine. For [`gbc_load_state`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/mcp-server.lisp#L1463), supply only one source. A nonempty `file_path` takes precedence over `slot` even though the reply echoes both arguments. Read back the game’s score and timer before deciding which point you recovered.

#### Which version of the game did you test?

The probe sends a program name to [`chroma_compile`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp#L677). This tool comes from the extension registry. In [`generix/apps/chroma/studio-bridge.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp), `%mcp-chroma-compile` hands the name to [`chroma-compile-and-load`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp#L246). The registered builder produces ROM bytes and symbols in that server’s Lisp image. An unsaved change in another window’s **HACK** → **CODE** buffer has no route into that build.

Even on the same machine the editor and service have different entry points. The editor uses [`chroma-workbench-eval-and-patch`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/visual-editors.lisp#L349). The service’s [`chroma_eval`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp#L719) delegates to [`chroma-eval-form`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp#L462). The probe sends no Lisp expressions to evaluate. A named program, a checksum and two input sequences give another reader enough evidence to challenge the result.

[Back to contents](#contents)

---

<a id="chapter-studio-extension"></a>

## 11 · Build a sprite inspector for CHROMA Studio

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

[`inspect-slimes.lisp`](../examples/inspect-slimes.lisp)

<a id="chapter-studio-extension-drawer"></a>

Imagine you've changed the game and three slimes turn yellow. The fourth stays green. Did you miss a color, or did one slime switch palettes? Build a **Slime** drawer in Super-Workbench. Each click gives you the position and palette number of all four slimes in [CHROMA Studio](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L4046).

![The Slime drawer reads game turn 159 in SameBoy. Slot 2 matches the Studio selection in chapter 1.](../examples/figures/drawer.png)

*Workbench. The Slime drawer reads game turn 159 in SameBoy. Slot 2 matches the Studio selection in chapter 1.*

### Try it

1. Run [Slime Arena](#chapter-chroma) in one Studio window. Wait until the knight and slimes appear. Open `examples/inspect-slimes.lisp` from the Handbook checkout and review it. The file defines the inspector. Installing it adds a drawer to open Workbenches for this session.
2. In a fresh Super-Workbench Editor buffer, replace the path below with the file’s absolute path. Choose **LIVE** and **EVAL BUFFER**. This runs the file in your desktop process. The offline reader only shows the code.
3. Open **DRAWER** if hidden. Select **Slime** and click **Sample**. Look for four rows ending in `P1`. Compare samples over a dozen or more frames. Watch the X coordinates. They can hold steady for ten turns while a slime hops. If you loaded [Ruby Arena](#chapter-studio-palette-ruby), look for `P5` in the second row instead.

```lisp
(progn
  (load "/path/to/generix-handbook/examples/inspect-slimes.lisp")
  (generix.workbench-eval:queue-desktop-command
   (lambda () (uiop:symbol-call :handbook.slimes :install))))
```

### Tips & tricks

Pause Studio to compare a row with **LAB** → **OAM**. The first number identifies the hardware sprite slot. `#1  x 64  y 32  P1` means slot 1 starts at screen pixel (64, 32) and uses sprite palette 1. A row ending in `P3` gives you a reason to inspect that sprite’s attributes before [editing the palette](#chapter-studio-palette) again.

Compare the second row in the Workbench picture with the [opening picture of Slime Arena](#chapter-chroma-look). Both were sampled on the same paused frame. One view draws a box around a slime. The other prints `#2  x 82  y 44  P1`. The two tools can agree even though neither reads the other's controls.

<a id="chapter-studio-extension-active"></a>

### Sharp edges

**Two Studios can fool you.** Opening a second Studio makes it the active one. Clicking back into the first window changes keyboard focus, but **Sample** still reads the second machine. Closing the active Studio selects the first remaining entry in Studio’s list. Keep one Studio open for this exercise. If you see **Load Slime Arena**, load it there and sample again. Rows stay frozen between clicks.

To remove the drawer, replace the buffer with this form and evaluate it **LIVE**. Switch back to **SANDBOX** afterwards. The functions remain available until you quit Generix.

```lisp
(generix.workbench-eval:queue-desktop-command
 (lambda () (uiop:symbol-call :handbook.slimes :uninstall)))
```

### Under the hood

#### Start with one sprite

Open [`generix/apps/chroma/goal-game.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/goal-game.lisp). Find this expression inside the game definition.

```lisp
(emit-entity-oam-sync 'slime :oam-slot-base 1 :tile 2 :palette 1)
```

The pool holds four slimes. The knight occupies slot 0. [`emit-entity-oam-sync`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/entities.lisp#L568) generates a routine called `SLIME_SYNC_OAM` that copies the slimes into slots 1 through 4 of object attribute memory (OAM). Each record holds four bytes in order — y, x, tile and flags.

Open a copy of the example. Its package gives `generix.gbc-studio` the local nickname `gbc`. The first function takes a slot number and a list of sprite objects. Here is the calculation for a sprite you already know is on screen.

```lisp
(let ((sp (find slot sprites :key #'gbc:sprite-index)))
  (format nil "#~D  x ~D  y ~D  P~D"
          slot (- (gbc:sprite-x sp) 8) (- (gbc:sprite-y sp) 16)
          (gbc:sprite-palette-index sp)))
```

`find` calls the function after `:key` on each object and compares the result with `slot`. That lets the list arrive in any order. `format` with `nil` as its destination returns a string. Each `~D` consumes one decimal integer.

Try the bytes `48 72 2 33` on paper. Subtract 8 from x and 16 from y to get (64, 32). The flags byte 33 has bits 5 and 0 set. Bit 5 flips the artwork horizontally. Only the low three bits select the palette, so the answer is still `P1`. See [`generix/apps/gbc-studio/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/protocol.lisp) for both calculations.

#### Make an honest reading

The complete `slot-line` uses `cond` to handle three exceptions before formatting a position. A missing record gets **missing**. A sprite outside the screen gets **offscreen**. A different tile gets a question mark. Look at the inactive branch in [`generix/apps/chroma/entities.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/entities.lisp). It clears y and leaves the other bytes alone. Checking [`sprite-visible-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/protocol.lisp#L109) before the tile saves you from diagnosing stale artwork. Visibility here means the sprite rectangle overlaps the screen. Other objects can still hide it.

`snapshot` checks for an open machine and the cartridge title `SLIMEARENA`, then reads once.

```lisp
(let ((sprites (gbc:gbc-oam-entries machine)))
  (loop for slot from 1 to 4 collect (slot-line slot sprites)))
```

Every row uses the same list. To adapt this to your own game, change the title guard, slot range and expected tile together. A title check catches an accidental cartridge switch. Two builds can share a title and use different sprite layouts.

#### Give the reading a button

`build-drawer` creates four labels. Its local function `sample` keeps a reference to those labels after the builder returns. This is a closure. The live Studio lookup happens inside it, so closing a Studio between clicks leaves the button free to find the next one.

```lisp
(let* ((studio gbc:*active-gbc-studio*)
       (lines (snapshot (and studio (gbc:studio-machine studio)))))
  (dolist (row rows)
    (setf (ui:ui-label-text row) (or (pop lines) ""))))
```

`let*` binds `studio` before computing `lines`. The `and` stops at a missing Studio. `pop` consumes one string per label. A one-line error empties the other three labels. When the list runs out, `pop` returns `nil`. The `or` turns that into an empty string for the label.

[`ui-btn`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-primitives.lisp#L552) takes a zero-argument function. The builder passes `#'sample` to it. In the final expression, `apply` spreads the list of labels into individual arguments to [`ui-col`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-primitives.lisp#L525) after the button. Each Workbench gets a fresh column.

#### Flag the odd slime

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

### System design

#### Decide where the inspector belongs

[`define-workbench-drawer`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L304) registers a builder under `:handbook-slimes`. In [`generix/apps/workbench/workbench.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp), follow `extension-pane` to see the check for a fresh, unattached widget. A new `extension-frame` encloses your column. Its methods catch layout or drawing errors and replace a broken pane with an error label. Follow `extension-view` to see how Workbench keeps one view per descriptor per window. Reinstalling creates a new descriptor and replaces those views. The example remembers its own descriptor. If a different extension has since claimed the slot, `uninstall` skips the call to [`remove-workbench-drawer`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L324).

The installation form loads definitions first. `uiop:symbol-call` resolves the installer by name after the package exists. [`queue-desktop-command`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-eval.lisp#L248) moves the registry change onto the UI thread. Button callbacks already run there. Sampling happens on demand, so an idle drawer spends no time reading sprites or formatting rows.

To put the inspector **inside LAB**, open [`generix/apps/gbc-studio/studio-ui.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp). Search for `*studio-tabs*`, `*studio-tab-titles*` and `:inspector-tabs`. Studio builds that ordered set of tab bodies in its own initializer. A new tab needs matching entries, a widget in the same position and a refresh path. The Workbench registry reaches the drawer. Changing LAB requires a Studio source change. See [Studio design](#chapter-studio-design) for the wider boundary.

#### Prove the game stays put

The Handbook’s `tests/extension.lisp` builds two views from the registered descriptor and invokes the first button’s callback on a mock machine. It supplies one flipped slime, one using palette 3, one hidden sprite and a stray tile. It checks the other view stayed blank, then simulates a different cartridge title and closes the machine to catch stale rows.

The test compares frame number, running state, ROM, work RAM, video RAM, both palette banks and OAM before and after the click. Those comparisons cover the inspector’s promised read-only behavior on the mock.

In `tests/window.lisp` we open a private Workbench, install the same drawer and invoke its callback with Slime Arena paused in SameBoy. All four rows agree with the raw sprite bytes. Both the frame number and the full 160-byte OAM table stay fixed. We bypass the desktop event queue and disable Workbench session restore and save.

To check the full route on your desktop, record the frame and slot 1 in **OAM**, sample twice and compare. Resume play and sample again. This last step distinguishes a working snapshot from a drawer that always prints the same answer.

[Back to contents](#contents)

---

<a id="chapter-studio-design"></a>

## 12 · Two windows, one wrong palette

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

[`two-windows.lisp`](../examples/two-windows.lisp) · [`load-studio.lisp`](../examples/load-studio.lisp)

You have Slime Arena open on the left and CHROMA Quest on the right. You change the floor color in Slime Arena. The floor changes. Quest looks exactly as it did a moment ago.

Would you sign off on that test?

It misses a bug. There are more copies of a palette than there are pictures on the screen. In one of those copies the wrong game has changed, and seven palettes have disappeared. We can pin this down without guessing what the compositor did with keyboard focus.

### What to do today

Use one Studio for edits that depend on a CHROMA program. Keep source outside the editor, check the game named in the build result, and rebuild from that source before exporting. If you want to experiment on a second game at the same time, a [separate headless process](#chapter-studio-automation) gives it its own Lisp image. Check its transport before you issue a command.

If the active program might be wrong, save your source. Rebuild the complete game with **BUILD & RUN** or use **OPEN** → **CHROMA**, choose the bundled game and press **LOAD**. For an in-memory game **REL** can reset the machine without rebuilding the program. Load a fresh palette with **EDIT PAL** before changing it. Avoid using **REVERT** across a game switch. A clean build reconstructs the program's asset descriptions. **REVERT** in the palette editor can put the right color back in the game. It goes through the same writer as the original change, so it can't reconstruct the other seven palettes in a shortened asset.

This is an observation about the version named in this book. Both emulator ROMs and both assembled ROMs remained byte-for-byte intact in the experiment. We didn't find an edit to a file on disk. The damage we measured is to a Lisp object used by the development tools.

<a id="chapter-studio-design-prediction"></a>

### Make a prediction

When you choose a color, three places might change.

1. **Palette RAM** holds the colors the Game Boy uses right now.
2. **The palette asset** is the compiler's structured description of a group of colors. A Lisp tool can inspect its name, kind, starting index and color vector.
3. **The ROM** contains the bytes produced at build time. Both the builder and the emulator have a copy.

A preview has to touch the first. We can argue about whether it should touch the second. [Committing a patch](#chapter-studio-palette-ledger) changes the machine’s ROM. **EXPORT** reads the builder’s assembled copy. Whichever policy you choose, a preview in Slime Arena should leave Quest alone.

Run this from the Handbook checkout. It uses two fresh offscreen apps in the same process. The mock run needs the two source repositories. If the SameBoy shim is available you'll get a second run on the real emulator.

```sh
sbcl --script examples/two-windows.lisp
```

The script loads Slime Arena in A, puts its background palette 0 into **MAKE** → **PAL**, then loads Quest in B. It sends a left-button press to the red bar of A's palette editor. The script asserts which RAM changed and checks both ROM copies. It prints the asset sizes and warns if the behavior has changed since this edition. Here are the readings from both backends.

```text
Editor A, most recent program B
                     Palette RAM     Asset colors    Machine ROM    Builder ROM
A   Slime Arena      changed         32 → 32, same   same           same
B   CHROMA Quest     same            32 →  4         same           same
```

Now repeat with fresh apps. Keep the same editor, two machines and two games. For the duration of the press, make A the current CHROMA program. The second run in the script does exactly that.

```text
Editor A, current program bound to A
                     Palette RAM     Asset colors    Machine ROM    Builder ROM
A   Slime Arena      changed         32 →  4         same           same
B   CHROMA Quest     same            32 → 32, same   same           same
```

Read down the first column. The editor found the right machine both times. Read across the second experiment. Even when we arrange for the current program to match, thirty-two colors turn into four. Choosing the right game fixes one problem. Choosing the right part of the asset is a separate problem.

### Under the hood

<a id="chapter-studio-design-pointers"></a>

#### Follow the two references

Open `examples/two-windows.lisp` next to [studio-bridge.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp). In the script, `window-a` owns an editor that has a direct reference to machine A. The following check is made before the press. The nickname `c` denotes `generix.chroma` and `g` denotes `generix.gbc-studio`.

```lisp
(assert (eq (g:studio-machine app) (c::palette-editor-machine editor)))
```

Meanwhile [`chroma-compile-and-load`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp#L246) has put Quest's program object into [`*active-chroma-program*`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/ir.lisp#L331), a special variable defined in [ir.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/ir.lisp). In the absence of a local binding the two windows see the same value. It's possible for this value, the app in [`*active-gbc-studio*`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L14), and the machine attached to a widget to describe different targets.

The real press goes into `ui-handle-pointer` in [visual-editors.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/visual-editors.lisp). It computes a five-bit channel value and calls `%palette-editor-apply-live`. The four arguments it passes to [`chroma-hot-patch-palette`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/studio-bridge.lisp#L274) are a machine, a kind, an index and four colors. Notice which argument is missing. There is no program.

Read the writer in two pieces. The first piece is sufficient for a Game Boy that has no CHROMA source.

```lisp
(gbc:gbc-write-region machine region (* palette-index 8) bytes)
```

For the second piece, the writer gets a program from somewhere else.

```lisp
(when *active-chroma-program*
  (dolist (pal (program-palettes *active-chroma-program*))
    (when (and (eq (palette-asset-kind pal) norm-kind)
               (= (palette-asset-index pal) palette-index))
      (setf (slot-value pal 'colors-rgb555) (copy-seq rgb555)))))
```

A normal write to A can now change B. The check matches background versus sprite and the starting palette index. Both games have a background asset beginning at index 0. The writer replaces the entire vector with the four colors it prepared for one hardware palette. A single asset can hold eight palettes. You saw a similar layout in [Latch](#chapter-chroma-game) when three sprite palettes lived in `LatchLight`.

Here's another prediction you can test by reading the condition. If an asset contains all eight palettes starting at 0, will writing index 1 replace that asset? The equality test fails. That's why the green slime edit and the lava floor edit can produce different bookkeeping results. The hardware accepts both writes.

<a id="chapter-studio-design-preview"></a>

#### Try a preview with no current program

Look at the outer `when` in the writer. What happens if we leave the editor's machine alone and make the condition false? The script's third run selects `:none`. For the duration of the press that amounts to this intervention in the test process.

```lisp
(let ((c:*active-chroma-program* nil))
  (press-red window-a))
```

```text
Editor A, no current program
                     Palette RAM     Asset colors    Machine ROM    Builder ROM
A   Slime Arena      changed         32 → 32, same   same           same
B   CHROMA Quest     same            32 → 32, same   same           same
```

The preview still works. Both 32-color descriptions survive, down to the last entry. We have a way to test one possible contract for the writer. The binding is an experiment. A public preview operation should make its effect clear to callers without asking them to know which special variable to hide.

#### What the experiment rules out

The script copies the arrays before the press. If you keep two references to a mutable array and compare them afterward, both references can show the new bytes. That test can pass while your data changes underneath it.

The second run changes one binding with `let`. Lisp restores the earlier binding on exit. The damage follows the binding, while the hardware write follows the machine. Both the pure Lisp mock and the SameBoy backend show the split. Changing the C shim would leave the assignment in Lisp exactly where it was.

The example calls a real widget's pointer method directly. It bypasses the desktop event loop and the route that chooses a focused window. It proves that the editor and writer accept this combination of targets. It doesn't establish the exact sequence of window-manager clicks that would produce it on a particular running desktop.

### System design

<a id="chapter-studio-design-decision"></a>

#### Put a boundary around the decision

There are two plausible contracts for a live palette edit. One is “preview these eight bytes on this machine.” The other is “edit the identified asset and reflect the change in the running game.” The current operation tries to cover both. A program can be absent, stale, shared by two machines or freshly built but still waiting to be loaded. A machine can run somebody else's binary with no assets at all.

I would make **preview** a shared operation on a machine. It should validate the inputs, encode the colors, write once and report the affected range. Studio's slider, the Workbench dispatcher and [`chroma_hot_patch`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/semantic-debug.lisp#L765) should all use it. Each caller knows how to present the result. None should need to know which other client was used last.

I'd make **editing an asset** a separate, explicit operation. The caller must be able to identify a particular build and a particular asset, or tell the user why it can't. For an asset starting at palette `s`, the four colors of palette `i` occupy offsets `4 × (i − s)` through `4 × (i − s) + 3`. Check that the whole range lies in the vector. Update that range only. If two assets could describe it, require a choice. A patch to the machine's ROM and a rebuild from source need their own explicit meanings too.

That's a proposal. Splitting the calls could surprise tools that rely on the side effect. Before removing it, find every caller and ask what it reads back. In particular, test the slider, **REVERT**, editor evaluation and the MCP tool separately. Auditing the shared writer is only half of changing its contract.

#### Where should a program reference live?

A slot on the window would solve the two-window demonstration. It wouldn't help the headless server. Putting the compiler object directly in the generic machine would make a debugger-only build depend on a language it currently doesn't need. Recall [the debugger without CHROMA](#chapter-studio-anatomy-experiment).

A CHROMA-side association between **a machine and its loaded build** can serve both clients. Create it after a successful compile and load. Invalidate it when the same machine loads an unrelated ROM or closes. If two machines start from the same compiled object, decide explicitly whether an asset edit creates a private copy or intentionally changes a shared project. An immutable build description plus per-machine edits makes the private case easier to reason about.

Be careful with the word “same.” The current `%program-matches-machine-p` checks ROM length and 28 header bytes. Two cartridges can agree there and differ elsewhere. A [legitimate live patch](#chapter-studio-live) can also leave a different checksum in that range. Use the load event to establish identity. Keep patch history separate from identity.

#### Tests to request with the change

- Open the same cartridge on two machines, then two different cartridges. Preview a color in one. Assert that the other machine **and** the other build stayed untouched.
- Start with a 32-color asset. Edit palette 0, palette 1 and palette 7. Check all 32 entries each time. Repeat with a four-color asset starting at a nonzero index.
- Load a binary with no CHROMA program into a machine that previously ran a CHROMA game. Preview should still work. Editing the previous game's asset should be impossible.
- Repeat through a headless request and a Studio control. Check the same bytes, frame count, returned errors and exported ROM. Close the window while the server retains the machine. Check which state survives.

The most useful question from the first chapter turns out to work for the whole system. **What exactly did I select, and who gets to write it next?** A pixel led us to a sprite, a sprite to a palette, a palette to a machine and a machine to a missing relationship in the desktop. You can use that sequence in reverse when you design the next tool.

[Back to contents](#contents)
