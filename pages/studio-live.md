---
id: studio-live
title: "Change Latch in the middle of a lap"
label: "Live code changes"
precis: "Shorten a lap without restarting, then find out why a bigger edit disappears."
type: task
reader: both
status: draft
part: apps
order: 70
covers:
  - sym:chroma-hot-patch-section
  - sym:code-editor-eval-form-at-cursor
  - sym:code-editor-extract-top-level-form
  - sym:chroma-eval-form
  - sym:try-patch-section
  - mcp:chroma_eval
  - mcp:chroma_inspect_program
  - file:generix/apps/chroma/visual-editors.lisp
  - file:generix/apps/chroma/studio-bridge.lisp
  - cmd:chroma-build-and-run
  - cmd:chroma-reload-demo
requires: [libsameboy]
verified: "2026-12-18 generix@83b63cc"
---

# Change Latch in the middle of a lap

How would Latch feel if the spark came back almost twice as often? You can answer that question before the spark finishes its current trip. We’ll change the end of the rail while keeping the spark exactly where it is. Then we’ll make a bigger edit and find out why CHROMA Studio can report success while the game goes back to its original behavior.

## Establish a starting point

Use the original `examples/latch.chroma.lisp` from the Handbook checkout. If you moved the gate in [[chroma-game]], keep that version separately. Follow the loading directions there to build the original game in **DEBUG** → **HACK** → **CODE**. Build from source so CHROMA knows the names and sizes of the procedures in this ROM. Keep only one Studio machine open for this exercise.

Press **RUN** if paused. Let the spark travel the full width of the rail. Release all buttons and **PAUSE** while it’s somewhere to the left of the gate. Use **LAB** → **Memory** → **WRAM** and note the first byte at `$C000`. That’s the spark’s X coordinate. Say you got `28` in hex, or 40 in decimal. After one ordinary frame you’d expect `29`.

Before each patch, check **LAB** → **CPU**. The program counter, **PC**, shows where the processor will fetch its next instruction. If it lies between `$0300` and `$030D`, you’ve stopped inside the procedure we’re changing. Press **STEP** until the processor returns to the frame loop. Check the X coordinate again if you advanced.

Go back to **HACK** → **CODE**. Keep a copy of the complete game in a separate file. For these experiments replace the buffer contents with **one standalone procedure at a time**. Clear the text before copying the next listing. The sequence `Esc`, `gg`, `V`, `G`, `d` puts the deleted text on the clipboard. Now copy the listing, press `i`, paste with `Ctrl+V`, press `Esc` and put the cursor on a nonblank line of the form. Clearing the buffer leaves the built game on the machine. Avoid saving this temporary buffer over the game. **EVAL FORM** runs trusted Lisp inside the desktop process.

## Try it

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

## Stop the spark without pausing the game

Pause again with the spark away from the gate. Replace the entire temporary buffer with this one line and click **EVAL FORM**.

```lisp
(defproc LatchStep (:fixed-address #x0300) (ret))
```

Press **RUN**. The spark should hang in the air. Click the game screen and hold `Z` for Game Boy **A**. The spark should change to amber. Release and it returns to lilac. That color change is evidence that the frame loop is still running. The movement procedure now returns to its caller immediately.

Pause and put back the first listing. **EVAL FORM** should bring back the short lap. How did a fourteen-byte procedure fit into a space that held only one byte a moment ago?

## Ask for one more byte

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

## Keep the faster version

Open your copy of the complete game. Replace its original `LatchStep` with the last listing, in the same place inside `defchroma-program`. Save the complete source. Load that full text into **CODE** and click **BUILD & RUN**. Press **RUN** if paused. Once the spark moves, press **PAUSE** away from the edges, then use **+1F** twice. Starting from `28` you should now see `2A`, then `2C`. The gate gets harder because the spark visits only four winning positions on each trip.

## Sharp edges

- **Unexpected restart on the first edit?** If you put the cursor inside the original game, the outer form was the entire program. Restore the original file, build it, then try the standalone procedure in an otherwise empty buffer.
- **No balanced top-level form at cursor?** Check the final parentheses and place the cursor on the procedure itself. A blank line after it belongs to no form.
- **Need the original game back?** Restore the complete original source and use **BUILD & RUN**. **RST** restarts the cartridge currently in memory, including any procedure bytes already patched into it. It also clears rewind history. Avoid using **REW** across a code change. The saved machine state can come from an earlier program.
- **Unsure which program is loaded?** Stop and rebuild the intended cartridge. The patcher uses the active program’s section addresses. A matching name alone gives you no guarantee about the bytes on another machine.

## Under the hood

### Which expression did the editor pick?

In {file:generix/apps/chroma/code-editor.lisp}, {sym:code-editor-extract-top-level-form} scans the text while tracking parentheses, strings and comments. It starts a form when the depth goes from zero to one. When depth returns to zero, it checks whether the form spans the cursor’s line. The innermost expression under the cursor can be several levels deeper.

That rule explains two outcomes for identical `defproc` text. Alone, it becomes the input to {sym:code-editor-eval-form-at-cursor}. Inside `defchroma-program`, the whole program becomes the input. The editor passes that text and the attached machine to {sym:chroma-workbench-eval-and-patch}. The dispatcher recognizes the outermost operator.

**BUILD & RUN** reads the full buffer. If it finds a program definition, it evaluates the definitions and builds the last named program. If the buffer contains only standalone patches, it sends those through the patch dispatcher in order and reports the last result. Pressing that button on the fifteen-byte listing alone cannot insert it into the registered builder.

There’s a trap here if you use desktop commands by name. {cmd:chroma-build-and-run} takes a program object, a builder function or a registered program name. With no target or an unrecognized name it falls back to `CHROMA-DEMO`. {cmd:chroma-reload-demo} always chooses that demo. Both can replace the game in the active Studio window. Save the complete Latch source first and use the editor’s **BUILD & RUN** when you want to test the buffer.

### Account for the fourteen bytes

The movement procedure occupies `$0300` through `$030D` inclusive. Recall the instruction trace in [[chroma-cartridge]]. The first edit changes only the operand of the comparison, at `$0305`. Here’s what the machine’s ROM region contains after each successful in-place edit.

```text
original    FA 00 C0 3C FE A1 38 02 3E 08 EA 00 C0 C9
short lap   FA 00 C0 3C FE 61 38 02 3E 08 EA 00 C0 C9
stop        C9 00 00 00 00 00 00 00 00 00 00 00 00 00
```

The section’s **length** counts the bytes its instructions use. Its **capacity** records how much room the linker reserved for it. After the stop edit those values are 1 and 14. The linker fills the unused space with zeroes, the SM83 instruction `nop`. The first byte, `C9`, returns before the processor reaches the padding. A subsequent edit can use all fourteen bytes again. The bridge reports the number of bytes written, so even the one-byte procedure reports a write of fourteen.

Follow {sym:chroma-eval-form} into {file:generix/apps/chroma/studio-bridge.lisp}. The evaluator builds the replacement in a temporary program. {sym:chroma-hot-patch-section} asks {sym:try-patch-section} to measure the new section at the **old address**. The linker in {file:generix/apps/chroma/linker.lisp} measures alignment padding there too. If the replacement fits, it resolves the new local labels against the program’s other symbols and encodes the bytes in the original slot. The bridge writes that span to the machine’s ROM region. The SameBoy backend in {file:generix/apps/gbc-studio/sameboy-backend.lisp} passes the offset and bytes to `gx_gbc_write_region` in {file:generix/c/gbc_sameboy_shim.c}. Using direct ROM access matters here. A normal processor write in the cartridge range can select a bank instead of changing the stored instructions.

A second increment costs one extra `3C`. Fifteen exceeds fourteen. The linker declines the replacement before writing any bytes. The outcome now depends on who asked for the edit.

### Compare the editor and MCP

The editor’s dispatcher in {file:generix/apps/chroma/visual-editors.lisp} can look up a registered builder by program name and call {sym:chroma-compile-and-load}. A standalone procedure leaves that builder unchanged. That explains why the fallback restores the old game and loses the short-lap patch too. If there’s no registered program to rebuild, look for a failed full load or a request to reload.

The {mcp:chroma_eval} handler calls the lower-level evaluator directly. For the short lap, its response includes `action = section_patched`, `rom_offset = 768` and `byte_length = 14`. Send the oversized replacement and you get `action = reload_required` with `slot_capacity = 14`. The short lap stays on the machine. An automation can stop there and ask whether to rebuild. The similarly named {mcp:chroma_hot_patch} takes palette colors. Use [[studio-automation]] to explore the tool interface.

## System design

### Follow the change across four copies

The **source file** contains what you saved. The **builder** is the Lisp function registered when the complete program definition ran. The **assembled program** holds the ROM vector and symbol records the linker produced. The **machine** has its own loaded ROM and changing state, including `SparkX`.

An in-place patch changes the last two copies. The linker updates the assembled program’s section and recalculates its global checksum. The bridge sends the slot to the machine. The checksum bytes at `$014E` and `$014F` sit outside this slot, so comparing the entire live ROM with the program vector can show a difference even when the replacement code agrees.

This matters even if you never export. We asked the handler for {mcp:chroma_inspect_program} to identify the current program, omitting the optional name. Before the short-lap patch, both checksums were `$D589` and it succeeded. Afterward the machine still had `$D589`, while the builder had `$D549`. The new comparison byte `$61` is `$40` less than the old `$A1`. The only difference between the two resulting ROMs was at `$014F`. The inspector reported a mismatch even as the spark followed its new route.

Why? The program check in `%program-matches-machine-p` compares lengths and the block from `$0134` through `$014F`, including the checksum. A successful write to a distant procedure can invalidate that test. See `tests/live.lisp` for the comparison on SameBoy. Rebuild from the complete edited source to bring the two copies back into agreement.

That distinction predicts what survives the next action.

- **RST** restarts execution from the current ROM. Latch initializes its position again and uses the patched movement code. **REL** reads a file again when the machine has a ROM path. For an in-memory SameBoy build it falls back to reset.
- **EXPORT** uses the assembled program. A patched procedure can reach the exported ROM. The generated Lisp cart includes emitted bytes and labels. Keep your original, editable procedure source separately.
- **Rebuilding from source** regenerates the cartridge from the complete definition. Closing the desktop also ends the lifetime of the in-memory builder and machine. To reproduce a live change later, put the edit into the saved program and verify a fresh build.

### Decide when fitting is enough

A patch can fit and still be unsafe to resume. Suppose the processor has already entered the old procedure and paused at `$0306`. After the one-byte edit, that address contains padding. The return at `$0300` is behind the program counter. Continuing would run off the end of the slot. Pause between calls, check the processor is outside the section and consider any pending returns into it. If you can’t establish that, rebuild and start cleanly.

Think about data the same way. A fitting `defdata` edit to `GateRow` changes ROM bytes, but Latch copied the gate to video RAM at startup. A reset runs that copy again. A live tile edit in [[studio-palette]] targets display memory directly and can disappear when the game next uploads its art. Ask which copy the next frame will read before choosing a tool.

## See also

- [[chroma-game]] contains the complete game and loading instructions.
- [[chroma-cartridge]] decodes the movement routine.
- [[studio-debug]] shows how to stop at a particular instruction.
- [[studio-automation]] follows the MCP path.
