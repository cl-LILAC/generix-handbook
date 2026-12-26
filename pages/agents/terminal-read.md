---
id: terminal-read
title: "Did the command finish?"
label: "Reading a terminal"
precis: "Recover 91 missing rows and catch a successful wait while the program is still blocked."
type: task
reader: both
status: draft
part: agents
order: 43
covers:
  - cli:side2d ctl term-list
  - cli:side2d ctl term-new
  - cli:side2d ctl read
  - cli:side2d ctl wait
  - cli:side2d ctl send
  - cli:side2d ctl report-agent
  - cli:side2d ctl register-session
  - cli:side2d ctl buf-list
  - cli:side2d ctl recover-sessions
  - presentation:side2-terminal
  - sym:side2-terminal-screen-text
  - sym:side2-terminal-row-text
  - sym:side2-terminal-transcript-entries
  - file:generix/apps/side2/side2-ui.lisp
  - file:generix/apps/side2/side2-ui-ext.lisp
  - file:generix/apps/side2/side2-cl-backend.lisp
  - file:generix/lisp/front-panel.lisp
  - file:cl-side2/src/client.lisp
  - file:side2d/rust/crates/side2-cli/src/ctl.rs
  - file:side2d/rust/crates/side2-vt/src/pty.rs
  - file:side2d/rust/crates/side2-vt/src/screen.rs
  - file:side2d/rust/crates/side2-net/src/holder.rs
  - file:side2d/rust/crates/side2-net/src/server.rs
  - file:side2d/rust/crates/side2-net/src/mcp_edits.rs
  - file:side2d/rust/crates/side2-net/src/transcript_lookup.rs
  - file:side2d/rust/crates/side2-vt/src/agent_status.rs
verified: "2026-12-22 generix@82a6328 cl-side2@353079b side2d@a181965"
---

# Did the command finish?

A job checked 530 parts. Part 500 is the one you care about. You ask SIDE2 for the last 500 lines and find part 416 immediately followed by 508. The screen ends with `phase=failed`. Your script waited for the session and got a return code of zero.

Would you send the job again? In this case the original process is **still waiting for input**. Part 500 is still in memory too. Asking for fewer lines will bring it back.

## Check before typing {#evidence}

Start with [[side2#find|the host and session number]]. A tab title can change while you are looking at it. A number from one daemon can name a different process on another. Keep terminal contents private. The examples below use invented output.

**After a restart**, check for [[terminals#recovery|a pending recovery]] before opening the terminal. Even {cli:side2d ctl read} can start a replacement process. On the intended host, {cli:side2d ctl recover-sessions} with `--status` asks for a dry run. Keep that flag. This inquiry uses the local v2 WebSocket. With custom sockets, supply its path with `--ws-socket` in the recovery arguments and verify it belongs to the same daemon as your control socket. If you can't establish that, stop.

For an already attached {presentation:side2-terminal|terminal} in Mission Control, use **FOLLOW TAIL** to see the bottom. Check whether the program is asking a question. An agent's **CHAT** can show a tool call without the program's last screen. An ordinary shell can have a full screen and no conversation at all.

For the rest of this chapter imagine session 41 on a known practice daemon. Read these as examples on paper. The [[command-lines|control client]] takes the socket path before the verb. The script below supplies its own path and discovers its own number.

```text
side2d ctl --socket PATH term-list
41 80x24 running

side2d ctl --socket PATH wait 41 --timeout 0
blocked    source=handbook    detail=
```

{cli:side2d ctl term-list} says the terminal's process is alive. If you typed a command at a shell prompt, the shell itself can stay alive long after the command returns. {cli:side2d ctl wait} already found a state it accepts. **Read the first word.** Idle, blocked and exited all count. A timeout returns 124. With a zero timeout this means the initial check found no qualifying report. Neither zero nor 124 tells you how the job ended.

Before retrying a real job, look for a completion record from that particular run. For a build, check the job ID, final status and the artifact for the expected revision. If the only evidence is a quiet terminal, preserve what you can see and ask the operator before sending input. Even a newline can accept a default.

## Recover part 500 {#gap}

You can run the case from a Handbook checkout with Python 3 and a built `../side2d/build/side2d`. Set `SIDE2D` to the full binary path for another checkout. The script creates a temporary home, empty fleet and private Unix sockets. Its only terminal runs a small shell script. It needs no agent or desktop.

```sh
python3 tests/terminal-read.py
```

The shell prints 530 numbered rows, then one progress row and waits. Here is what four reads of that stationary 80-column screen give us. Every answer also ends in `phase=failed`.

| Arguments after the socket | Numbered parts returned |
|---|---|
| `read 41` | 508 through 530 |
| `read 41 --lines 2` | 506 through 530 |
| `read 41 --lines 500` | 008 through 416, then 508 through 530 |
| `read 41 --lines 91` | 417 through 530 |

The number after `--lines` asks for **extra rows above the screen**. In our last read 91 is exactly enough to bridge the gap. If all you wanted was part 500, eight extra rows would do it.

The script then checks the blocked state and releases the shell. Look for zero from both waits, first for `blocked` and then for `exited`. The shell prints `result=7` and exits with code 7. The second zero belongs to the reader.

## Under the hood

### Find the missing interval {#rows}

Follow `"read"` in {file:side2d/rust/crates/side2-cli/src/ctl.rs}. The client asks for a frame using `TerminalAttach` with no previous generation. In {file:side2d/rust/crates/side2-net/src/server.rs} a missing terminal ID takes a detour through `recover_pending_session`. That's the reason for the recovery check. With a live session, `Terminal::attach` in {file:side2d/rust/crates/side2-vt/src/pty.rs} returns the full screen for this request.

An attached viewer can also ask for changes since a frame it has already painted. Suppose row 7 changed in generations 51 and 53. A viewer at 50 receives one copy of row 7, from generation 53. In {file:side2d/rust/crates/side2-vt/src/screen.rs}, `TerminalScreen` records the latest change to each row alongside the current screen. The PTY and the daemon's copy in {file:side2d/rust/crates/side2-net/src/holder.rs} use the same rule. A gap, a new full snapshot or a delay of more than 32 generations sends the viewer a full screen. A [[side2#switch|resize while switching]] can cause that reset.

The last row holds the progress field. That leaves 23 rows for numbered parts, so 507 have scrolled off. For a positive line count the client makes a tiny history request to learn the total, then asks once for the requested range. The starting index for 500 rows is `507 − 500 = 7`. History starts at zero. The first part we get is 008.

Now read `Terminal::history`. Each reply is limited to `floor(32768 / columns)` rows. Try the calculation in the Listener. The second value tells you how many cells remain after allocating whole rows.

```lisp
(multiple-value-list (floor 32768 80))
```

Expect `(409 48)`. Count 409 rows starting with part 008 and you finish at 416. The client prints them, then prints the screen it collected earlier. A busy program can even scroll a screen row into history between those requests. There is no second page request or gap marker. Increasing the width to 120 would lower the limit to 273. Resizing can also reflow the actual text. Leave the geometry alone while comparing reads.

There is one detail even a perfect pager couldn't recover. Find this line in the fixture.

```sh
printf 'phase=queued\rphase=failed'
```

The carriage return moved the cursor back to the first column. The new text occupied the same cells. Only the final value reaches our snapshot. `row_plain` also drops trailing spaces. If you need a record of every transition, record it where the program emits it.

### Which copy did I put in Workbench? {#copies}

In an attached SIDE2 terminal, `Ctrl+Shift+E` asks for Copy Mode. **Open Workbench first** if you want the stock action to create a buffer there. With no live Workbench window it can copy the screen to the desktop clipboard instead. Try it only on harmless text.

Follow {sym:side2-terminal-screen-text} in {file:generix/apps/side2/side2-ui.lisp}. It asks {sym:side2-terminal-row-text} for each visible row of the client grid and removes trailing blank lines. The default handler creates a local Editor buffer named `*side2-copy: …*`. New output won't update it. {cli:side2d ctl buf-list} enumerates the daemon's file buffers. The headless Rust daemon always returns an empty list here, even while you read this copy in Workbench.

**CHAT** follows another path. Find `%sync-chat-watch-ext` in {file:generix/apps/side2/side2-ui-ext.lisp}. It can show cached entries before the subscription replies. {sym:side2-terminal-transcript-entries} in {file:generix/apps/side2/side2-cl-backend.lisp} reads the Lisp client's ordered conversation. In {file:cl-side2/src/client.lisp}, `%trim-transcript` limits that cache to 600 entries and also honors the lower bound supplied by the server. A revised tool result can replace an entry with the same UID. Counting conversation entries won't locate a row in scrollback.

If you run a different agent in the same shell, reopen CHAT after the switch. SIDE2 retires the previous conversation and its reboot target when it detects the replacement. A temporary foreground command leaves the association intact. If the new identity is ambiguous, check the agent’s session ID before registering it.

When two Codex sessions share a directory, the newest file can belong to either one. In {file:side2d/rust/crates/side2-net/src/transcript_lookup.rs} the daemon checks the foreground process and rejects ambiguous matches. CHAT can stay empty while the agent starts. If it stays empty, check the terminal and the agent's own session ID. Once you know which conversation belongs to that terminal, {cli:side2d ctl register-session} can associate the two on the owning host.

Why can a busy terminal leave the panel lights steady? A grid frame tells the terminal which rows to repaint. The agent bank in {file:generix/lisp/front-panel.lisp} follows the SIDE2 model generation. A change to agent counts, an open prompt or a link retry can refresh the bank even when the terminal text stays the same.

Compare the [[side2#activity|shell indicator]] with the harness report. While a structured SIDE2 question is open, the panel can show **Blocked** even when a hook reports **Working**. Closing the question reveals the current activity. A native approval can also produce a blocked report without a SIDE2 card.

## System design

### What should an automation wait for? {#receipt}

The fixture uses {cli:side2d ctl term-new} to start a single program directly. As in [[two-writers#run|the tab experiment]], terminal sessions and workspace panes can exist independently. Here we have a process without adding a tab.

The shell deliberately stops at `read`. The fixture uses {cli:side2d ctl report-agent} to supply the `blocked` state. This is a **write** to the test session's status. No one inferred it from `phase=failed`. In {file:side2d/rust/crates/side2-vt/src/agent_status.rs}, `AgentStatusTracker::recompute` gives a known explicit report priority while the process lives. Process exit takes priority over that report.

Screen evidence has its own path. For approval prompts, `observe_screen` checks up to 16 recent nonempty lines, newest first. It lowercases each line once to look for phrases such as `approve tool`. The detail keeps the original spelling, so you can compare it with the text on screen.

Codex can run its `SessionStart` hook again during a long turn. When that event carries `source` set to `compact`, {file:side2d/rust/crates/side2-cli/src/ctl.rs} leaves the current state and turn alone. The next `Stop` can still report idle.

Back in `ctl.rs`, the client checks existing reports before it starts its timer. That explains how a zero-second wait can succeed. It also explains why waiting again immediately after submitting work can return an earlier idle report. As in [[two-writers#interval|the title race]], ask which observation your request actually depends on.

The fixture checks that {cli:side2d ctl send} with `--safe` refuses the blocked session. The same guard allows a working session. It samples state before a separate input request and can't reserve the keyboard. Our test owns both ends and sends a known release line to a program that compares it as data. Keep that step inside the fixture.

For a fleet call, inspect `side2_list_spaces` and choose the peer by ID or an unambiguous label. Pass the same `host` to `side2_list_terminals`, `side2_terminal_read` and `side2_terminal_send`. Session numbers can repeat on different hosts. A disconnected peer can leave an old listing on screen. Wait for a live read before relying on it.

With `submit=true`, the MCP tool queues a separate Enter 60 milliseconds after a nonempty message, unless the message already ends in a carriage return. This keeps a terminal application from interpreting Enter as part of a paste. Later input for the session waits behind that Enter. The tool answers only after that Enter has been handed to the terminal, so a reply takes at least those 60 milliseconds. A receipt tells you the daemon delivered the message and the Enter. If the terminal goes away in between, the tool fails with a message that starts `outcome_unknown`: the text may have arrived without its Enter. Don't send it again blind. Read the session first. Check for fresh output or an application acknowledgement before deciding what to send next. If you lose the reply, inspect the session first.

To remove a shell from the layout while keeping its process alive, use `side2_close_pane` with `terminate_terminal=false`. To do that for a whole tab, use `side2_close_tab` with the plural `terminate_terminals=false`. Both tools normally terminate the processes. Update the hub and owner before using these options. The Rust hub checks the owner's capabilities in {file:side2d/rust/crates/side2-net/src/mcp_edits.rs}. An earlier Rust daemon could ignore the option and terminate the process.

Compare that result with [[jobs#wait|collecting a status in glish]]. There a second wait can fail because the first one consumed the exit status. Ask which program owns the record and what happens to it when you read it.

For a build runner I'd give each invocation a fresh ID. Have the runner save the exit status and artifact identity under that ID after finishing. Then a reader can distinguish a missing finish record, a completed failure and a successful result from a previous run. A terminal gives you a way to investigate all three.
