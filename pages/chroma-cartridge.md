---
id: chroma-cartridge
title: "Follow a CHROMA instruction into a cartridge"
label: "Cartridge bytes"
precis: "Decode a jump, track a byte of work RAM and locate a gate in a banked ROM."
type: concept
reader: both
status: draft
part: apps
order: 40
covers:
  - sym:defchroma-program
  - sym:defproc
  - sym:assemble-program
  - sym:encode-sm83
  - sym:emit-asm
  - sym:with-rom-bank
  - file:generix/apps/chroma/ir.lisp
  - file:generix/apps/chroma/linker.lisp
  - file:generix/apps/chroma/sm83-asm.lisp
verified: "2026-12-18 generix@bb92f7f"
---

# Follow a CHROMA instruction into a cartridge

A spark races across the screen. Every time it reaches the right edge, it reappears at the left. Fourteen bytes of machine code do that work. By the end of this chapter you’ll be able to point to the instruction that moves the spark, the comparison that decides when to wrap and the three tile numbers that mark the gate.

CHROMA is a language for describing a cartridge in Common Lisp. CHROMA Studio is the application that builds it and runs it in an emulator. We’ll use Latch, the one-button game from the next chapter. You can do the arithmetic here on paper.

For a copy you can inspect, open `examples/latch.chroma.lisp` from the Handbook checkout or use the complete listing in [[chroma-game|Build Latch]]. Use one CHROMA Studio window. Follow that chapter’s loading directions to replace the **HACK** → **CODE** buffer with the reviewed source.

Keep your source outside the export directory. Export writes `build/latch.gbc`, `build/latch.sym` and `build/latch.chroma.lisp` under the desktop’s working directory and can replace previous exports. Copy any files you want to keep first.

Click **BUILD & RUN**. Check that the editor reports `Built & loaded LATCH` and 65,536 bytes before pressing **EXPORT**. With no machine attached, `Built & assembled LATCH` also gives you a cartridge to inspect. Look for `Exported build/latch.gbc` in Studio. Export uses the active CHROMA program shared across windows. A failed build can leave an earlier program active.

Keep a copy of this first export. Start each experiment below from the original source. After each edit, paste the complete file again, build, check the program name and export again before comparing files.

## Read the first jump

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

## Follow a step across the screen edge {#branch}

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

## Find the gate in the third bank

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

## Under the hood

### How a form becomes an instruction

Start at {sym:code-editor-build-and-run} in {file:generix/apps/chroma/code-editor.lisp}. The editor reads the buffer and evaluates the definitions in the CHROMA package. For a buffer with several program definitions the last program name is the one it builds. With a machine attached it passes that name to {sym:chroma-compile-and-load}.

There are two different executions here. When Lisp evaluates {sym:defchroma-program}, the macro defines a zero-argument builder function and registers it under the program name. Calling that function creates a fresh program, runs the body to construct its sections and calls {sym:assemble-program}. Later the SM83 executes the resulting cartridge instructions. You can call the builder several times without advancing the game a single frame.

Follow `(ld :a (:@ SparkX))` through {file:generix/apps/chroma/macros.lisp}. The enclosing {sym:defproc} opens a code section and emits its global label. In this instruction `:a` names the register. The `:@` operand tells the encoder to fetch the byte stored at the given address. Writing `(ld :a 8)` instead would put the literal value 8 in A.

Inside {file:generix/apps/chroma/sm83-asm.lisp}, {sym:emit-asm} calls {sym:encode-sm83} and passes its result to {sym:emit-item}. At this stage the result is an instruction record. It carries the operation, operands, bytes, size, timing, assembly text and, when needed, a fixup. A fixup describes a value to fill in later. The load starts as `FA 00 00` with a 16-bit fixup at byte index 1 for `SPARKX`. Even a fixed address goes through name resolution when the instruction uses a label.

### Walk two linker passes

In {file:generix/apps/chroma/linker.lisp}, the first pass measures sections, places them and records symbols. The linker reserves the header and places fixed sections first. The floating sections then occupy available space subject to their bank and alignment rules. A label takes no space. Starting at `$0300`, count the instruction sizes up to `.keep`. They sum to ten, so the local symbol `LATCHSTEP.KEEP` names `$030A`.

The second pass encodes the ROM sections. For the load, the symbol table supplies `$C000`. The linker writes `00 C0` into the two reserved bytes. Now inspect the branch. It began as `38 00` with a signed relative fixup. The processor will already have consumed the branch when it applies the displacement. Its reference point is `$0306 + 2 = $0308`. Subtract that from `$030A` to get `02`.

Insert `(nop)` immediately before `(label .keep)`. Predict the branch before you build and export again. The label moves to `$030B`, so you get `38 03`. A signed byte can reach from 128 bytes back to 127 bytes ahead. When a growing procedure exceeds that reach, use an absolute conditional jump like `(jp :c .keep)` within the mapped bank. Allow an extra byte for the larger instruction.

### Watch the bank switch

Search the startup section for these eleven bytes.

```text
3E 02       load 2 into A
EA 00 20    write A to the MBC5 bank register at $2000
21 20 41    put the source address $4120 in HL
11 08 99    put the destination address $9908 in DE
```

This is the start of `(with-rom-bank 2 (copy-bytes GateRow #x9908 3))`. The register pairs HL and DE hold 16-bit addresses. The copy loop advances each pointer three times, placing the gate at `$9909`. The address operand `20 41` carries no bank number. The earlier write to `$2000` supplies that part of the decision.

The implementation of {sym:with-rom-bank} switches back to bank 1 after the body. It assumes that convention on entry. Nest two such forms and the inner one can leave the outer one looking at the wrong data. Keep the switching routine in fixed ROM and make the expected bank explicit at each boundary.

## System design

### Why keep records after building the ROM?

A raw cartridge can tell an emulator how to play the game. The builder groups instructions by section. For `LatchStep`, the section also keeps the enclosing `defproc` form. Look at the program and section records in {file:generix/apps/chroma/ir.lisp}. A section has a resolved bank, starting address, byte length and slot capacity. When you edit a procedure, {sym:try-patch-section} can use that capacity to decide whether the replacement fits in place. A larger replacement may force a rebuild because other sections can already point to the code beside it.

The builder also emits a sorted symbols listing. The linker parses that listing into a symbol table for CHROMA Studio. The debugger can therefore point at `LATCHSTEP` while the machine fetches `FA`. A standalone export through {sym:write-rom-files} preserves the names in a companion file. Keep the ROM and symbols from the same build. Adding a byte can move an entire run of labels.

### Why spend 64 KiB on one moving dot?

The example deliberately places three bytes in bank 2 to make bank selection visible. To include that bank the image needs at least three 16 KiB banks. The linker rounds up to the next supported size, four banks. It fills unused ROM with `FF`, stamps the header and calculates the checksums. {sym:program-bank-report} shows how much of each bank the sections reserve.

Try a smaller layout. Move `GateRow` to `(:bank :rom0)`, remove the surrounding bank switch and keep the three-byte copy. Its source address can now move with the other fixed-bank data. Build and export again. Expect a 32 KiB image with the same gate. The spark exercise taught us to ask which instruction changed. This experiment asks which placements made an entire bank necessary.

## See also

- [[chroma-game|Build Latch]] builds Latch from the first line to the last.
- [[studio-anatomy|Studio anatomy]] shows where the editor and machine meet.
- [[studio-debug|Catch the knight before he moves]] follows the processor through a running game.
- [[studio-live|Live editing]] explores replacing a section while the game runs.
