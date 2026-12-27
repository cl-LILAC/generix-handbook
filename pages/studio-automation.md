---
id: studio-automation
title: "Can one button press score twice?"
label: "Agents and MCP"
precis: "Give an agent a question about Slime Arena and check its answer on a private emulator."
type: task
reader: both
status: draft
part: apps
order: 90
covers:
  - sym:gbc-backend
  - mcp:gbc_status
  - mcp:chroma_compile
  - mcp:gbc_step
  - mcp:gbc_link
  - file:generix/apps/gbc-studio/link-cable.lisp
  - file:generix/c/gbc_sameboy_shim.c
  - mcp:gbc_read_memory
  - mcp:gbc_breakpoints
  - sym:present-gbc-state-to-agent
  - sym:run-gbc-mcp-stdio
  - sym:handle-mcp-json-line
  - file:generix/scripts/generix-gbc-mcp
  - file:generix/apps/gbc-studio/mcp-stdio.lisp
  - file:generix/apps/gbc-studio/mcp-server.lisp
  - mcp:chroma_inspect_struct
  - mcp:gbc_save_state
  - mcp:gbc_load_state
  - presentation:gbc-save-slot
  - file:generix/apps/chroma/semantic-debug.lisp
  - file:generix/apps/gbc-studio/sameboy-backend.lisp
requires: [libsameboy]
verified: "2026-12-18 generix@83b63cc"
---

# Can one button press score twice?

Hold the A button in Slime Arena. The knight changes color and the game awards a point. Keep holding. Does the game need a second press to award another point?

An agent could read the game and make a good guess. Ask it for something you can check instead. **On which turn do a held button and a one-turn tap first produce different scores?** Have it show the score and the dash timer on either side of that turn.

We’ll answer with two plays of the same cartridge. Each gets its own emulator. You can leave your game open, and you can run the experiment without an AI account.

## Decide what to share

The **AGENT** and **MCP** buttons sit beside each other in CHROMA Studio. Imagine you’ve paused at the instant the knight changes color.

**AGENT** can send a description of that moment immediately. Check [[agents-at-your-desk#target|the active recipient]] before clicking. Studio supplies no explicit target. It can include the ROM path, selected object, current tab, CPU registers and last debugger stop. The toolbar can say **Presented** even if the transport refused the message. Check [[agents-at-your-desk#receipt|the dispatch result]] before assuming delivery. A packet gives the agent a starting point. It can explain what the CPU was doing then, but the packet won’t tell it how the score changes ten turns later.

**MCP** starts a local service that accepts commands against the machine in that window. The listener is shared by all Studio windows in the image. If you see `MCP*`, clicking can stop the other window’s listener. An agent using the Model Context Protocol can ask for memory, advance the game or replace the cartridge. The listener also accepts tools that evaluate Lisp. Give only trusted clients access. A request to look at your paused game might warrant a connection like that. This question needs two clean starts, so leave the button alone.

## Run the two plays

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

### Check one row by hand

If you have a spare game in CHROMA Studio, load a fresh Slime Arena, let the slimes start moving and pause. Open **LAB** → **Memory** → **WRAM**. Look at the row beginning `$C000`. Find the third group of four bytes. It starts at `$C008`. Its last two bytes are the score and timer.

Click the game once. Hold **Z** on your keyboard for the Game Boy’s **A** button. The keyboard’s A key moves left. Tap **F6** once to advance a frame. Look for `01 0A` at the end of that group. The memory view shows hexadecimal, so `0A` means ten. Keep Z held for nine more steps. You should see `01 01`. Now choose whether to release Z before the next step. Predict the bytes before you look.

### Give an agent the same assignment

Here’s a prompt for a coding agent with access to the checkout. You can compare its evidence with your own.

```text
Run examples/studio_probe.py with and without --tap.
Use only the private headless machines the script starts.
Report the ROM checksum, the first turn on which the button
samples differ, and the first turn on which the scores differ.
Explain the timer transition using UpdatePlayer and ScoreBonusFar.
If either run fails, report the failure and stop.
```

If the launcher reports that SameBoy is unavailable, check `build/libgenerix_gbc.so` and the boot ROMs in the Generix checkout. See [[chroma#no-libsameboy]] for the build steps. A source launch needs SBCL and the `cl-side2` dependency. If the launcher uses an old `build/generix-gbc-mcp.core`, rebuild it with `make gbc-mcp-core` in Generix. An old core can contain earlier game builders, even when the checkout has moved on.

## Can two cartridges talk? {#cable}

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

## Under the hood

### Who supplies the clock?

Set one player to internal clock and leave the other listening. Predict
which side's `clock_bits` will grow. The shim runs whichever core has used
fewer clock ticks, then exchanges data bits on the serial callbacks.
Eight clock edges can happen with nobody listening. Check the recipient's
buffer with **gbc_link** using action **read** before claiming success.
The separate lockstep comparison runs the same inputs on two ROMs without
a cable.

### Why the score changes on the eleventh turn

In {file:generix/apps/chroma/goal-game.lisp}, find `UpdatePlayer`. Read the first and last tests together. At entry, a positive `dash-timer` gets decremented. If it reaches zero the knight leaves the dash state. Later in the **same call**, the game checks whether A is held and the timer is zero. If both tests pass, it calls `ScoreBonusFar` in another ROM bank. That routine adds one to the score and loads 10 into the timer.

Turn 1 starts ready to dash. On turn 11 the timer enters at 1, reaches zero, then immediately gets reset in the held case. A measurement at the frame boundary misses that intermediate zero. The tap run makes it visible by removing the condition that restarts the timer.

You can test a different rule in your own copy of the game. Imagine requiring A to be clear in `prev-joypad` as well. Both runs would then end with one point. To distinguish that rule from a broken dash, add a third play in which you release A on turn 10 and press it again on turn 11.

How could an agent check that we counted the bytes correctly? At the end of turn 11 in the held run, before closing that private machine, it could ask {mcp:chroma_inspect_struct} for `{"struct":"player"}`. Predict `fields.score.value` of 2 and `fields["dash-timer"].value` of 10. Compare their `address_hex` entries with `$C00A` and `$C00B`. The tool uses the compiled field layout to read the same RAM as the probe. Agreement checks our interpretation of the row. Both readings would miss the same brief zero.

Keep the request that small. In {file:generix/apps/chroma/semantic-debug.lisp}, `%mcp-chroma-inspect-struct` treats a `field` argument as part of a write request. Giving the field alone raises an error. Supplying the field and a valid `value` changes the running game. To read one field, select it from the reply.

### Catch the missing zero {#timer}

We can see the zero even with A held. In [[studio-debug|the debugger chapter]], **+WP @MEM** watched the first byte of a row. The timer lives eleven bytes into that row, at `$C00B`. The tool {mcp:gbc_breakpoints} takes an exact address. Add `--watch` and predict how many times each run will stop for a write.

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

### Follow one request all the way through

The Python function `turn` sends two requests per turn. Here’s the first one from a held turn with an illustrative request number. The launcher expects one JSON object per line.

```json
{"jsonrpc":"2.0","id":41,"method":"tools/call","params":{"name":"gbc_step","arguments":{"mode":"frame","count":1,"buttons":["a"]}}}
```

1. In {file:generix/apps/gbc-studio/mcp-stdio.lisp}, {sym:run-gbc-mcp-stdio} reads the line and calls {sym:handle-mcp-json-line}. The server already holds a machine. The request number matches a reply to a question. It has no bearing on the emulator’s frame count.
2. In {file:generix/apps/gbc-studio/mcp-server.lisp}, `%dispatch-mcp-request-inner` looks up {mcp:gbc_step} in the built-in dispatch table and calls `%tool-gbc-step` with that machine and the arguments. The handler converts A to the mask `$10`, saves the previous mask and applies the new one.
3. A one-frame request calls {sym:gbc-step-frame}. The SameBoy backend runs to a video boundary or an earlier stop. Before returning, the handler restores the previous button mask. The response includes a stop event. A breakpoint can interrupt the request, so the probe checks `stop_event.reason` before trusting the result.
4. The second request calls {mcp:gbc_read_memory} with address `$C000` and length 12. The default region is the CPU bus. If you instead choose the `wram` region, use offset zero for the same starting byte. The client uses the `bytes` array inside `result.structuredContent`. Offset 0 is the turn counter, 1 is the game’s last button sample, 10 is the score and 11 is the timer.

At the end of the held run, {mcp:gbc_status} reports a key mask of zero. The game’s last sample still reads `$10`. Can both be right? The game remembers what it read during the frame. The emulator reports the switches **now**. Between headless step requests no game instructions run, so supplying A on eleven successive steps looks like one continuous hold to the cartridge.

When adapting the script, keep both error checks. An unknown tool can produce a JSON-RPC `error`. A recognized tool that fails during execution can return a normal response with `result.isError` set. A missing score in either case tells you nothing about the game.

## System design

### A description has a sender and a recipient

Trace **AGENT** to {sym:present-gbc-state-to-agent} in {file:generix/apps/gbc-studio/agentic.lisp}. It passes the Studio object to {sym:generix.agentic:present-to-agent|present-to-agent} when the agent integration is loaded. The serializer combines window details with a snapshot of the machine. A failed delivery can produce a failed dispatch record without signaling an error to the button. Check the receiving agent or the dispatch history before assuming it saw the game. When the integration is absent the function can return a packet to its Lisp caller without sending anything.

### Choose who advances time {#transport}

An MCP client launches {file:generix/scripts/generix-gbc-mcp} and exchanges messages on standard input and output in every mode. What sits behind those streams changes.

**Headless** starts an executable Lisp core or loads the server from source. The probe specifies `--mode headless --backend sameboy`. The first option bypasses socket discovery. The second makes startup fail if the real emulator is unavailable. The client checks `serverInfo.transport` during initialization, announces that initialization is complete, lists the tools and calls `gbc_status`. Before loading a game it checks `mcp_transport`, `studio_attached`, `server_pid` and `backend`.

**How can two machines with the same model disagree?** Both the real emulator and the test double can report `cgb-e`. The model names the hardware we asked for. The backend tells us what is answering. If the probe sees `mock`, a different PID or an old server that can't say, it stops before replacing the cartridge. For an old saved server, rebuild with `make gbc-mcp-core` from the matching Generix checkout.

In Lisp, ask {sym:gbc-backend} about the machine. A mock-only image can answer `:mock` even when no SameBoy class exists. A method in {file:generix/apps/gbc-studio/sameboy-backend.lisp} supplies `:sameboy` when that backend is loaded and running. The MCP server translates the answer into a string. Closing the headless client's input stream releases its private machine.

There’s no desktop session poller in that process. Leave the client thinking for a minute and the timer holds its value. You can still request {mcp:gbc_screenshot} to inspect the emulated screen. You give up the window, its current selection, the editor buffer and the desktop’s input and rendering schedule. A headless pass establishes the cartridge’s behavior. It can’t establish that the keyboard reached the right window or that the desktop displayed every frame.

**Attach** (`--mode attach`) connects to a running Unix socket and fails if it can’t connect. In the toolbar, **MCP** passes that window’s machine to {sym:start-gbc-mcp-server}. If another process is already listening there, expect **MCP start failed**. Compare `server_pid` in the status reply with the [[agent-tools#practice|Listener's process number]]. This can distinguish a separate emulator from your desktop. A client expecting to inspect the visible game should also check for `live-studio`, `studio_attached` true and the expected ROM checksum. For a test of the label, imagine starting MCP on machine A and opening Studio B. The socket still belongs to A. The label can change to `live-socket` because the check compares the server’s machine with the [[studio-extension#active|active Studio]], now B. Clicking back into A does not make it active for that comparison. A starred MCP button in B can stop the server attached to A. An open socket alone is weak evidence about which game you’re looking at. Stop a listener you started with the toolbar button when finished. Closing the window can leave its machine retained by the server.

**Auto** (`--mode auto`) can choose either route. Without a ROM, symbols, model or backend override, it tries the socket first. A different window or a listener started since yesterday can change where the same command goes. Choose an explicit mode whenever the identity of the game matters.

### Two clients, one timer

Suppose a live client advances turn 10 with A held. Before it reads memory, a second client steps once with no buttons. The first client now reads score 1 and timer 0. It might conclude that a held A failed to restart the dash. The turn counter exposes the extra step. The same interference can happen with one client if the player leaves **RUN** active. The session loop in [[studio-frame]] can advance the shared machine while the client prepares its next request.

The server locks individual requests. For a live desktop, socket workers send emulator work to the session’s main loop. Long frame requests can be split into slices of up to 200 frames so the desktop gets turns too. A lock on a request gives no exclusive ownership across a separate step and read. For live measurements, pause, agree on one operator, check the starting turn and reject unexpected jumps. For two independent hypotheses, give each its own headless process.

### Could a failed save cost you a checkpoint?

Work this one out on paper. A player presses **S0** after turn 10, score 1. An attached agent advances the held run to turn 11, score 2. It asks {mcp:gbc_save_state} to save `slot-0` and also write a file. The file write fails. What score will **L0** recover?

**Two.** Studio spells the button’s slot `slot-0`. In {file:generix/apps/gbc-studio/sameboy-backend.lisp}, a successful in-memory save replaces the {presentation:gbc-save-slot} under that name in the machine’s table. The tool does that first. An error in the subsequent file operation leaves the replacement in place.

Give an experiment its own unused slot name on a private machine. For {mcp:gbc_load_state}, supply only one source. A nonempty `file_path` takes precedence over `slot` even though the reply echoes both arguments. Read back the game’s score and timer before deciding which point you recovered.

### Which version of the game did you test?

The probe sends a program name to {mcp:chroma_compile}. This tool comes from the extension registry. In {file:generix/apps/chroma/studio-bridge.lisp}, `%mcp-chroma-compile` hands the name to {sym:chroma-compile-and-load}. The registered builder produces ROM bytes and symbols in that server’s Lisp image. An unsaved change in another window’s **HACK** → **CODE** buffer has no route into that build.

Even on the same machine the editor and service have different entry points. The editor uses {sym:chroma-workbench-eval-and-patch}. The service’s {mcp:chroma_eval} delegates to {sym:chroma-eval-form}. The probe sends no Lisp expressions to evaluate. A named program, a checksum and two input sequences give another reader enough evidence to challenge the result.
