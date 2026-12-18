---
id: studio-design
title: "Two windows, one wrong palette"
label: "Who owns the game?"
precis: "Reproduce a real ownership bug. Decide what the window, compiler and machine should own."
type: concept
reader: both
status: draft
part: apps
order: 110
covers:
  - sym:chroma-compile-and-load
  - sym:chroma-hot-patch-palette
  - sym:*active-chroma-program*
  - sym:*active-gbc-studio*
  - file:generix/apps/chroma/studio-bridge.lisp
  - file:generix/apps/chroma/ir.lisp
  - file:generix/apps/chroma/visual-editors.lisp
verified: "2026-12-18 generix@cc259c1"
---

# Two windows, one wrong palette

You have Slime Arena open on the left and CHROMA Quest on the right. You change the floor color in Slime Arena. The floor changes. Quest looks exactly as it did a moment ago.

Would you sign off on that test?

It misses a bug. There are more copies of a palette than there are pictures on the screen. In one of those copies the wrong game has changed, and seven palettes have disappeared. We can pin this down without guessing what the compositor did with keyboard focus.

## What to do today

Use one Studio for edits that depend on a CHROMA program. Keep source outside the editor, check the game named in the build result, and rebuild from that source before exporting. If you want to experiment on a second game at the same time, a [[studio-automation|separate headless process]] gives it its own Lisp image. Check its transport before you issue a command.

If the active program might be wrong, save your source. Rebuild the complete game with **BUILD & RUN** or use **OPEN** → **CHROMA**, choose the bundled game and press **LOAD**. For an in-memory game **REL** can reset the machine without rebuilding the program. Load a fresh palette with **EDIT PAL** before changing it. Avoid using **REVERT** across a game switch. A clean build reconstructs the program's asset descriptions. **REVERT** in the palette editor can put the right color back in the game. It goes through the same writer as the original change, so it can't reconstruct the other seven palettes in a shortened asset.

This is an observation about the version named in this book. Both emulator ROMs and both assembled ROMs remained byte-for-byte intact in the experiment. We didn't find an edit to a file on disk. The damage we measured is to a Lisp object used by the development tools.

## Make a prediction {#prediction}

When you choose a color, three places might change.

1. **Palette RAM** holds the colors the Game Boy uses right now.
2. **The palette asset** is the compiler's structured description of a group of colors. A Lisp tool can inspect its name, kind, starting index and color vector.
3. **The ROM** contains the bytes produced at build time. Both the builder and the emulator have a copy.

A preview has to touch the first. We can argue about whether it should touch the second. [[studio-palette#ledger|Committing a patch]] changes the machine’s ROM. **EXPORT** reads the builder’s assembled copy. Whichever policy you choose, a preview in Slime Arena should leave Quest alone.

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

## Under the hood

### Follow the two references {#pointers}

Open `examples/two-windows.lisp` next to {file:generix/apps/chroma/studio-bridge.lisp|studio-bridge.lisp}. In the script, `window-a` owns an editor that has a direct reference to machine A. The following check is made before the press. The nickname `c` denotes `generix.chroma` and `g` denotes `generix.gbc-studio`.

```lisp
(assert (eq (g:studio-machine app) (c::palette-editor-machine editor)))
```

Meanwhile {sym:chroma-compile-and-load} has put Quest's program object into {sym:*active-chroma-program*}, a special variable defined in {file:generix/apps/chroma/ir.lisp|ir.lisp}. In the absence of a local binding the two windows see the same value. It's possible for this value, the app in {sym:*active-gbc-studio*}, and the machine attached to a widget to describe different targets.

The real press goes into `ui-handle-pointer` in {file:generix/apps/chroma/visual-editors.lisp|visual-editors.lisp}. It computes a five-bit channel value and calls `%palette-editor-apply-live`. The four arguments it passes to {sym:chroma-hot-patch-palette} are a machine, a kind, an index and four colors. Notice which argument is missing. There is no program.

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

A normal write to A can now change B. The check matches background versus sprite and the starting palette index. Both games have a background asset beginning at index 0. The writer replaces the entire vector with the four colors it prepared for one hardware palette. A single asset can hold eight palettes. You saw a similar layout in [[chroma-game|Latch]] when three sprite palettes lived in `LatchLight`.

Here's another prediction you can test by reading the condition. If an asset contains all eight palettes starting at 0, will writing index 1 replace that asset? The equality test fails. That's why the green slime edit and the lava floor edit can produce different bookkeeping results. The hardware accepts both writes.

### Try a preview with no current program {#preview}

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

### What the experiment rules out

The script copies the arrays before the press. If you keep two references to a mutable array and compare them afterward, both references can show the new bytes. That test can pass while your data changes underneath it.

The second run changes one binding with `let`. Lisp restores the earlier binding on exit. The damage follows the binding, while the hardware write follows the machine. Both the pure Lisp mock and the SameBoy backend show the split. Changing the C shim would leave the assignment in Lisp exactly where it was.

The example calls a real widget's pointer method directly. It bypasses the desktop event loop and the route that chooses a focused window. It proves that the editor and writer accept this combination of targets. It doesn't establish the exact sequence of window-manager clicks that would produce it on a particular running desktop.

## System design

### Put a boundary around the decision {#decision}

There are two plausible contracts for a live palette edit. One is “preview these eight bytes on this machine.” The other is “edit the identified asset and reflect the change in the running game.” The current operation tries to cover both. A program can be absent, stale, shared by two machines or freshly built but still waiting to be loaded. A machine can run somebody else's binary with no assets at all.

I would make **preview** a shared operation on a machine. It should validate the inputs, encode the colors, write once and report the affected range. Studio's slider, the Workbench dispatcher and {mcp:chroma_hot_patch} should all use it. Each caller knows how to present the result. None should need to know which other client was used last.

I'd make **editing an asset** a separate, explicit operation. The caller must be able to identify a particular build and a particular asset, or tell the user why it can't. For an asset starting at palette `s`, the four colors of palette `i` occupy offsets `4 × (i − s)` through `4 × (i − s) + 3`. Check that the whole range lies in the vector. Update that range only. If two assets could describe it, require a choice. A patch to the machine's ROM and a rebuild from source need their own explicit meanings too.

That's a proposal. Splitting the calls could surprise tools that rely on the side effect. Before removing it, find every caller and ask what it reads back. In particular, test the slider, **REVERT**, editor evaluation and the MCP tool separately. Auditing the shared writer is only half of changing its contract.

### Where should a program reference live?

A slot on the window would solve the two-window demonstration. It wouldn't help the headless server. Putting the compiler object directly in the generic machine would make a debugger-only build depend on a language it currently doesn't need. Recall [[studio-anatomy#experiment|the debugger without CHROMA]].

A CHROMA-side association between **a machine and its loaded build** can serve both clients. Create it after a successful compile and load. Invalidate it when the same machine loads an unrelated ROM or closes. If two machines start from the same compiled object, decide explicitly whether an asset edit creates a private copy or intentionally changes a shared project. An immutable build description plus per-machine edits makes the private case easier to reason about.

Be careful with the word “same.” The current `%program-matches-machine-p` checks ROM length and 28 header bytes. Two cartridges can agree there and differ elsewhere. A [[studio-live|legitimate live patch]] can also leave a different checksum in that range. Use the load event to establish identity. Keep patch history separate from identity.

### Tests to request with the change

- Open the same cartridge on two machines, then two different cartridges. Preview a color in one. Assert that the other machine **and** the other build stayed untouched.
- Start with a 32-color asset. Edit palette 0, palette 1 and palette 7. Check all 32 entries each time. Repeat with a four-color asset starting at a nonzero index.
- Load a binary with no CHROMA program into a machine that previously ran a CHROMA game. Preview should still work. Editing the previous game's asset should be impossible.
- Repeat through a headless request and a Studio control. Check the same bytes, frame count, returned errors and exported ROM. Close the window while the server retains the machine. Check which state survives.

The most useful question from the first chapter turns out to work for the whole system. **What exactly did I select, and who gets to write it next?** A pixel led us to a sprite, a sprite to a palette, a palette to a machine and a machine to a missing relationship in the desktop. You can use that sequence in reverse when you design the next tool.
