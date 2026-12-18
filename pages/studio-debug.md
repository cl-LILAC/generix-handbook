---
id: studio-debug
title: "Catch the knight before he moves"
label: "Breaks and rewind"
precis: "Catch a write, break on the next instruction and replay the turn from a saved state."
type: task
reader: both
status: draft
part: apps
order: 80
covers:
  - sym:gbc-add-watchpoint
  - sym:gbc-add-breakpoint
  - sym:gbc-rewind-step-back
  - sym:gbc-rewind-push
  - sym:gbc-save-state
  - file:generix/apps/gbc-studio/gamepad-rewind.lisp
  - presentation:gbc-breakpoint
  - presentation:gbc-stop-event
  - presentation:gbc-cpu-state
  - presentation:gbc-oam-sprite
  - presentation:gbc-machine
  - presentation:gbc-symbol
  - mcp:gbc_oam
  - mcp:gbc_disassemble
  - mcp:gbc_symbols
  - mcp:chroma_disassemble_proc
  - file:generix/apps/gbc-studio/sameboy-backend.lisp
  - file:generix/apps/gbc-studio/mcp-server.lisp
  - file:generix/apps/chroma/studio-bridge.lisp
requires: [libsameboy]
verified: "2026-12-18 generix@bb92f7f"
---

# Catch the knight before he moves

Suppose you hold Right and the knight stands still. Has the game already decided to ignore you, or is there still time to change its mind?

We’ll stop Slime Arena after it counts a new turn, watch the CPU enter the routine that reads the buttons, then choose a direction. We’ll play that same turn again without pressing a key. The two endings tell us when the game made its decision.

## Establish a starting point

Use a fresh session of CHROMA Studio for this exercise. You’ll need the SameBoy emulator, an unused save slot and an empty list of debugger stops. **CLEAR ALL** removes every breakpoint and watchpoint. **S0** replaces any state in slot zero. If you have work in progress, use a separate machine or finish that work first.

1. Choose **OPEN** → **CHROMA** → **Slime Arena** → **LOAD**. Press **RUN** if needed and let the four slimes move for a couple of seconds at **1x** without touching a direction. This fills some rewind history and gets us past the game’s startup writes.
2. Press **PAUSE**. If the mode button already reads **DEBUG**, leave it there. Otherwise click it until it reads **DEBUG**. Open **LAB** → **Memory** → **WRAM**. Find the row that begins `$C000`. Write down the first three bytes. The first is the game’s turn counter. The next two record the latest button sample and the one before it. Both should be zero.
3. Open **Breaks**. Check that the table is empty and press **S0**. Leave the game paused. We’ll come back to this exact point with **L0**.

Here’s the prediction. If your first byte was `$0C`, its next value should be `$0D`. If yours was `$FF`, a one-byte counter rolls over to `$00`. We can let the debugger find the instruction that makes that change, even if we have never read the game code.

## Catch the write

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

## Catch the call

We know the counter changed. What’s the first thing the game does next?

1. With the machine still stopped, open **LAB** → **CPU**. Look at the instruction at the current PC. In this build it’s a `CALL` at `$092B`. Write down both its address and its destination. If you rebuilt the cartridge, follow the addresses you see.
2. Return to **Breaks**, press **CLEAR ALL**, then **+BP @PC**. Verify that the table now shows a **BP** at the instruction you found. A breakpoint watches execution at a code address. We’ve stopped asking about writes to RAM.
3. Press **+1F** again. Look for **BREAKPOINT**. On our run the stop record showed `$092B` and the value `$CD`. Look at the current CPU strip as well. It showed `$094E`. Both readings are useful. The stop record identifies the call. The CPU is now at its destination.

Before clearing anything, click the **BP** row. The chip under the game now represents a {presentation:gbc-breakpoint}, the rule that can stop you again. Compare its number with **BP ID**. The chip below the stop details represents a {presentation:gbc-stop-event}, the record of what tripped that rule. If you need to know what will execute next, use the CPU strip. It takes a fresh {presentation:gbc-cpu-state} snapshot.

So far the knight has had no input. Press **CLEAR ALL** while still on **Breaks**. Click the game screen once, hold the Right arrow, press **F6** (the shortcut for **+1F**) and release Right. You’ve let the CPU finish the interrupted frame with a direction held. In **Memory** → **WRAM**, the counter should still have the value from the watchpoint. The next two bytes should read `01 00`. The bytes at `$C005` and `$C006` should read `80 31`. That’s the knight’s new horizontal position, 49½.

While paused, open **LAB** → **OAM**. This is the sprite table. Click row **0**, the knight. Look for `(41,48)` in the chip under the game. Leave that sprite selected for the replay.

### Play the same turn the other way

With all stops cleared and no buttons held, choose **Breaks** → **L0**. Check that the first byte in **Memory** has returned to your starting value. Press **+1F** once. Compare the two outcomes. Using our example counter, the first seven bytes should look like this.

```text
                  frame  now  prev  flag  mode  X low  X high
Starting slot       0C    00    00    00    00    00     30
Late Right          0D    01    00    00    00    80     31
No direction        0D    00    00    00    00    00     30
```

The game counted the same turn in both runs. You changed its outcome by pressing Right **after** the counter advanced. The half pixel lives in the low byte of X. [[studio-frame|How a key press becomes a frame]] shows how the next Right turns it into a whole pixel.

### Why does the knight still say 41?

Go back to **LAB** → **OAM**. Read row **0** before clicking it. X should now be **40**. The chip can still say **41**. Which one should we believe?

1. In **Memory** → **OAM**, read the second byte of the first row at `$FE01`. Expect `30` in hexadecimal, or 48 in decimal. The game copies only the whole part of X into sprite memory. Subtract eight from X and sixteen from Y for screen coordinates. The raw position (48,64) puts the knight at (40,48).
2. Return to the **OAM** table and click row **0** again. The chip should change to `(40,48)` without advancing the game. If it does, selecting the sprite again accounts for the difference.

The chip holds the {presentation:gbc-oam-sprite} you picked. Loading **L0** and stepping gave the table new objects. You were still looking at the old one in the chip. If someone reports that a restore failed, ask which of these they checked.

### Go farther back

Stay paused and press **REW**. Read the game counter again. The newest snapshot may coincide with your original pause, or lie a few turns before it. Press **REW** once more. During uninterrupted ordinary play the second snapshot should be four turns older than the first. For example, `$0C` goes back to `$08`. Through rollover, `$02` goes back to `$FE`.

If **FR** in the CPU strip stays put, check `$C000` before concluding rewind failed. The game goes back while the emulator’s count of completed display frames stays where it was. A previously drawn image can also linger until the machine draws again.

Finish with **L0** to recover your starting turn, confirm the **Breaks** table is empty, then press **RUN**. The save slot remains in memory. Loading it doesn’t replenish the rewind entries you consumed.

## Under the hood

### Turn a memory address into a source location

Start in {file:generix/apps/chroma/goal-game.lisp}. Find the `defwram game` form. It pins the structure at `$C000`, and `frame` is its first field. The next fields are `joypad`, `prev-joypad`, `vblank-flag` and `mode`. In this build the player structure follows it. The opening bytes of the row give us a compact account of a turn.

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

### Check a name against the bytes

In **Memory**, enter `ReadJoypad` in **Filter/$Addr** and press **FIND**. If you get a match, click the row. It selects a {presentation:gbc-symbol} and moves the memory view to the row containing its address. Check both **Bank** and **Addr**. For **no matches**, clear the filter and press **FIND** again. **No symbols loaded** means the table is missing. **Empty symbol table** means the table has no rows. Read the two displays separately. **Bank** shows `--` for an unbanked symbol and `$00` for bank zero. The selected symbol’s chip omits the bank in the first case and includes `00:` in the second. You can always enter `$094E` directly for this build.

Here’s how to check an agent’s explanation of that call. These are tool arguments for the recorded stop, so you can work through them on paper. [[studio-automation]] explains how to isolate an experiment.

- Ask {mcp:gbc_disassemble} for `{"address":2347,"count":1}`. That’s the stop PC in decimal. Look for `[205,78,9]` in the first instruction’s `bytes`. Using `"PC"` would follow the current CPU into the callee and skip the instruction we want to verify.
- Ask {mcp:gbc_symbols} for `{"address":2382,"bank":0}`, the destination. Check `loaded` first. Then look for a matching `symbol` with zero `offset`. A nearby label plus a distance is a clue about where to read next.

Both tools work with the machine in {file:generix/apps/gbc-studio/mcp-server.lisp}. If an agent offers a listing from {mcp:chroma_disassemble_proc}, ask which build it used. That tool reads a named section of the assembled program in {file:generix/apps/chroma/studio-bridge.lisp}. [[studio-live]] shows how the two copies can diverge after an edit. Keep the bytes from the stop before rebuilding.

## System design

### A stop event describes one moment in an instruction

Follow `%studio-add-watch-at-mem` in {file:generix/apps/gbc-studio/studio-ui.lisp}. It calls {sym:gbc-add-watchpoint} with length one and a write flag. The corresponding execution control calls {sym:gbc-add-breakpoint} with the current address. The table says **ANY** for a breakpoint without a bank restriction. A banked game can map different routines into the same address. Our call sits in the fixed ROM area. For code in the switchable area, record the bank and use the protocol’s bank argument when you need a precise match.

In {file:generix/c/gbc_sameboy_shim.c}, compare `gx_write_mem_cb` with `gx_exec_cb`. Each records the first matching event during a step. The write callback records the address on the bus, the data and the CPU’s PC, then returns true so the write proceeds. The execution callback records the instruction address and opcode. That explains why **Val** changed meaning between the two stops.

Neither callback unwinds the CPU in the middle of `GB_run`. The outer loop regains control when that call returns. It then sees the recorded stop and exits. The next CPU snapshot can therefore point into the called routine. If you investigate a write by disassembling only the instruction at the recorded PC, you can end up blaming the next instruction. Trace the data address and check the preceding control flow.

### What does a selection own?

At first the chip holds the {presentation:gbc-machine}. Inspecting that machine calls `gbc-snapshot-cpu` and reads the latest stop. After you pick a sprite, `%studio-select-object` puts that particular object and its formatted label in the chip. Look for `gbc-oam-entries` in {file:generix/apps/gbc-studio/sameboy-backend.lisp}. Every read constructs fresh objects. In Studio, `%studio-sync-oam-table` replaces the rows when the revision changes. A selection keyed by sprite number could follow row zero across time, but a game can reuse that number for an entirely different character.

You can see the same distinction in a machine reading. For the Late Right turn, {mcp:gbc_oam} with `{}` should give `x` 49 and `screen_x` 41 for `index` 0. Save that reading alongside the turn number and input if you want to compare it with a later selection.

### What a rewind can restore

In {file:generix/apps/gbc-studio/gamepad-rewind.lisp}, {sym:gbc-rewind-push} records every fourth sample by default. Studio keeps 180 entries. At normal speed that gives about twelve seconds. Manual **STEP** and **+1F** bypass the running loop that feeds this buffer. An early debugger stop also exits the loop before the usual push. For a repeatable experiment, take a named checkpoint with {sym:gbc-save-state} before setting the trap.

{sym:gbc-rewind-step-back} consumes the newest entry. SameBoy restores its state from a byte buffer. The shim keeps its own frame and cycle counters outside those bytes, and the Lisp backend clears the last stop. The breakpoint tables survive. A saved state can put you right back on course to hit the same trap.

That boundary gives you a practical test for any future debugging session. Choose one piece of evidence the game owns, such as its turn counter or a player coordinate. Choose another the debugger owns, such as a breakpoint address. Restore a checkpoint and check both before continuing. You can then tell which parts of the experiment you’ve repeated and which ones you still need to set up.
