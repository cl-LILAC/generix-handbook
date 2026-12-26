---
id: terminals
title: "Did the build survive?"
label: "Terminals"
precis: "Tell a new screen, a surviving PTY and a resumed conversation apart."
type: concept
reader: both
status: draft
part: agents
order: 20
covers:
  - cmd:spawn-terminal
  - setting:terminal-command
  - file:generix/lisp/protocol.lisp
  - file:generix/lisp/session.lisp
  - file:generix/apps/side2/side2-ui.lisp
  - file:generix/apps/side2/side2-ui-ext.lisp
  - file:generix/apps/side2/side2-streams.lisp
  - file:generix/apps/side2/side2-stream-ui.lisp
  - file:generix/apps/side2/side2-actions.lisp
  - file:generix/apps/side2/side2-dialogs.lisp
  - file:generix/apps/side2/side2-cleanup.lisp
  - file:generix/apps/side2/side2-detach.lisp
  - file:generix/apps/side2/side2-client.lisp
  - file:generix/apps/side2/side2-cl-backend.lisp
  - file:generix/tests/side2-integration.py
  - file:generix/tests/side2-switch-bench.lisp
  - file:generix/lisp/session-chrome.lisp
  - sym:side2-terminal-dirty-rows
  - file:side2d/rust/crates/side2-net/src/server.rs
  - file:side2d/rust/crates/side2-net/src/exec_shell.rs
  - file:side2d/rust/crates/side2-net/src/holder.rs
  - file:side2d/rust/crates/side2-core/src/reboot_recovery.rs
  - file:side2d/rust/crates/side2-core/src/workspace.rs
  - file:side2d/rust/crates/side2-net/src/ws_v2.rs
  - file:side2d/rust/crates/side2-core/src/reaper.rs
  - presentation:side2-pane
  - cmd:close-side2-shell
  - presentation:side2-terminal
  - cmd:close-side2-terminal
  - cmd:attach-side2-terminal
  - cmd:detach-side2-terminal
  - presentation:side2-object
  - cmd:close-side2-pane
  - cmd:close-side2-tab
  - cmd:delete-side2-space
  - cmd:open-side2-cleanup
  - sym:side2-app-may-claim-terminal-p
verified: "2026-12-22 generix@767ec89 side2d@5a2eaf6"
---

# Did the build survive?

A shell prompt comes back after a connection drops. You can see yesterday's tab name, the old command and the same session number. Does that prove the build is still running? Start by leaving evidence inside the process.

**Which terminal did you open?** The stock {key:spawn-terminal} invokes {cmd:spawn-terminal}. It starts a separate terminal emulator. It doesn't ask SIDE2 for a new session. Workbench has a [[glish|glish shell]] as well. To follow this experiment, look for a SIDE2 host and a shell number.

## Leave a marker {#marker}

Use a disposable [[side2#add|shell on a practice host]]. Make sure you see a shell prompt in **Terminal**, with **CHAT** off. Click in the grid. In a Bourne-compatible shell, **run the assignment once**.

```sh
handbook_mark="lamp-$$"
```

**Probe the shell.** Run this second block now and after reconnecting.

```sh
printf '%s %s\n' "$handbook_mark" "$$"
```

Record the two matching numbers. The variable belongs to this shell. It isn't exported or saved to disk. Close the standalone Mission Control window normally. Reopen it, find the same shell and copy only the `printf` block again. Both numbers should match the one you wrote down. Repeating the assignment could make a new shell pass the test. A **fresh** reply with the old variable and PID is evidence of continuity. An old line painted back onto a screen tells you less.

If you have a second client, leave the first one alone and try the same read from the second. Take turns typing. You are both writing to one program. End the experiment with `unset handbook_mark`. To retire a disposable shell with nothing left running, use `exit` in that shell. Check for remaining workspace entries afterwards.

## A screen shared by two keyboards {#size}

Look above the terminal for the grid dimensions and **observer** or **claimed**. The Workbench view can claim automatically. A fresh standalone view normally starts with auto-claim off. When you open the same shell in two Generix windows (for instance the embedded Workbench view and a [[side2#detach|scoped detached window]]), focus wins: {sym:side2-app-may-claim-terminal-p} in {file:generix/apps/side2/side2-detach.lisp} lets only the focused window hold the PTY resize claim so the two windows never fight over dimensions. **CLAIM SIZE** (**CLAIM** in compact mode) resizes the terminal to suit this view. Turning it off disables automatic claims here and tries to restore the old dimensions. It doesn't give another client exclusive control. An observer can still send input if authorised.

With this shell to yourself, run `stty size` before and after a claim with a differently shaped window. Compare **rows then columns** from the shell with **columns then rows** in the header. Release the claim when you're done. If the display shifted on a second client too, you've seen the difference between local zoom and changing the dimensions of the host's pseudoterminal (PTY).

To check the right edge in a claimed POSIX shell, run `printf '%*s\n' "$(tput cols)" '!'`. Look for **!** in the last column. Drag the sidebar divider, wait for the header to settle and run it again. On a display with fractional scaling, the number of columns can change even when two windows look equally wide. An observer in a smaller pane can still see a clipped grid. Take the size claim only when the other client can spare it.

- `Ctrl+Shift+F` toggles the focused terminal layout. Press it again inside the terminal if navigation disappeared.
- Use `Shift+PageUp` to revisit output. **FOLLOW TAIL** returns to live output. Typing to return can also send a key to the program.
- Drag and use `Ctrl+Shift+C` to copy. If **Copy failed** appears, the clipboard may still contain an earlier command. Try a smaller selection and [[clipboard#line|check the contents]] in a scratch buffer. Middle-click pastes into a live terminal. Treat clipboard text ending in a newline as a possible command.
- **Terminal unavailable** means the observer could not open the screen. After a timeout, Workbench retries twice. Click the error to request another snapshot of the same terminal. Typing and paste stay disabled while the screen is unavailable or waiting for that snapshot. The retry control lives in {file:generix/apps/side2/side2-stream-ui.lisp}.
- **link lost** means the displayed grid can be stale. Wait for the connection and attachment, then ask for fresh output before resubmitting work.

If the output names a Markdown file, [[side2#markdown|click the path or link label]]. Try dragging across the same text to select it without opening anything.

## Which Close? {#close}

The **LAYOUT** action **CLOSE SHELL** removes a pane and closes its tab if it was the last pane. Removing the last reference can leave a living terminal with no place in the tree. Closing a tab or deleting a space can do the same. Avoid using layout changes to stop work.

**DELETE** (`Ctrl+Shift+D`, or the **DELETE** tab of the unified **MANAGE** modal) with **SHELL** selected is a different operation. Confirmation shows the `[- ...]` tree preview, requests terminal closure, then attempts to remove the pane. To retire many idle threads at once without touching `:working`, `:blocked`, `:done-unread`, or open-prompt sessions, use [[side2#cleanup|Safe Stale Thread Cleanup]] ({cmd:open-side2-cleanup}), which runs `TerminalClose` and pane removal sequentially and prunes only newly-emptied tabs and spaces. A program may handle or ignore the signal and the second operation can fail separately. **Close acknowledged** tells you the daemon answered. Check the process on its owning host before concluding it stopped.

If you see **Pane removal unconfirmed** or **Close outcome unknown**, dismiss the dialog and use **RESNAPSHOT**. Check the original process and the tab independently. The first message means the close got through and the layout is uncertain. The second means the answer to the close request is missing. Repeating a signal can be harmful. Generix disables confirmation on that terminal object, but a fresh client has no such memory. If only the pane still needs removing, verify its tab and use the layout action deliberately.

## Under the hood

Try counting actual sessions in [[two-writers#run|a workspace containing a single terminal pane]]. The answer depends on what the creator asked the daemon to do.

### Why does my preferred terminal never start? {#external}

From the desktop Listener ask for the argument list. This expression launches nothing.

```lisp
(generix.protocol:terminal-command-argv)
```

With the stock {setting:terminal-command}, expect `("alacritty")` even if Alacritty is missing and `$TERMINAL` names an installed program. Follow `resolve-terminal-command` in {file:generix/lisp/protocol.lisp}. Any nonblank configured string wins. An empty setting allows a search for an executable named by `$TERMINAL`, then the built-in list. A string such as `"foot -T Lamp"` would be one program name. In {file:generix/lisp/session.lisp}, `%spawn-terminal` passes that list on and doesn't wait for a successful launch.

### Predict the target before clicking

In the Listener, ask the desktop whether {cmd:close-side2-terminal} takes a {presentation:side2-pane} as its first argument. This reads the registry. You need no shell or connection. Enter one expression at a time.

```lisp
(count 'generix.side2:close-side2-terminal (generix.protocol:find-commands-for-type 'generix.side2:side2-pane) :key #'generix.protocol:command-name)
```

Expect `0`. Now change only the type to {presentation:side2-terminal}.

```lisp
(count 'generix.side2:close-side2-terminal (generix.protocol:find-commands-for-type 'generix.side2:side2-terminal) :key #'generix.protocol:command-name)
```

Expect `1`. In both expressions change `close-side2-terminal` to `close-side2-shell`. Predict the pair before pressing Enter. The layout command {cmd:close-side2-shell} gives you `1` then `0`. The two lists can share other commands because both types descend from {presentation:side2-object}. In {file:generix/lisp/protocol.lisp}, `find-commands-for-type` tests the declared first argument, including supertypes. It has no terminal to check for liveness and a command can require more arguments.

Follow {cmd:close-side2-pane} into `side2-close-pane` in {file:generix/apps/side2/side2-actions.lisp}. It delegates to the same shell removal function. With two panes it edits the layout. With one it takes the same path as {cmd:close-side2-tab}. Go up one more level and {cmd:delete-side2-space} removes the space with its tabs. Which of these requests names the process to signal? None. That requires the terminal operation.

### Time a switch {#timing}

Which screen would you count as ready? A sidebar highlight can change while the terminal is still attaching. A live grid can arrive before the host confirms the requested size.

In a built Generix checkout, {file:generix/tests/side2-integration.py} accepts `--bench mock` and `--bench wlroots`. Set `SIDE2D` to the daemon executable. The experiment uses a temporary home, a private socket and 22 disposable PTYs by default. Add `--ptys 46` to try a larger workspace. Add `--inject` to include pointer routing through the display backend. In {file:generix/tests/side2-switch-bench.lisp}, follow `press-row` through `sample`. Each series drops the warmup, then reports the median and 95th percentile of 40 samples. The first time includes a paint of the new live grid and a Workbench texture upload. The second also requires the acknowledged grid dimensions. Neither measures physical scanout. The upload, pixel and Lisp allocation counts include six follow-up steps. Compare these with the time to paint one echoed character.

During a [[side2#switch|switch]], Workbench requests the new observer before releasing the previous session's size claim. If a live screen was already painted, {file:generix/lisp/session-chrome.lisp} can defer that window's repaint for up to 12 ms to combine attachment and resize. A compact view that automatically sizes a local PTY gets up to 16 ms for its taller grid. A ready grid paints immediately. The other windows keep running. A silent host can still take much longer to deliver a live grid.

For ordinary output, {sym:side2-terminal-dirty-rows} asks which rows changed for this viewer without consuming the change. It returns the first row and the exclusive end. Two zeroes mean the view is clean. A missing query on an older grid library means the whole widget needs a paint. See [[ui-toolkit#invalidation|how the host clips the update]].

The benchmark starts a daemon with `--no-holders`. A desktop with separate PTY holders can show a different echo time. In {file:side2d/rust/crates/side2-net/src/holder.rs}, ordinary output can wait for the 16 ms publication interval. Compare back-to-back input with input sent 20 ms after the last frame. Measure the reply to the key and the frame that shows the character separately.

### Trace three verbs

**Attach** through {cmd:attach-side2-terminal} starts at `%cl-attach-terminal` in {file:generix/apps/side2/side2-streams.lisp}. Generix asks for binary frames as an observer. Attachment can be pending before the grid is ready. `maybe-auto-claim-terminal` in {file:generix/apps/side2/side2-ui-ext.lisp} checks layout, liveness and grid state before a separate resize request. The header's **claimed** status waits for an acknowledgement. That status describes this view's request history.

For the size calculation, compare `terminal-grid-size` with `lay-out-terminal` in {file:generix/apps/side2/side2-ui.lisp}. Both use the visible part of the pane inside its focus ring. The painter rounds each cell to a whole number of physical pixels. A seven-pixel cell at 125% occupies nine pixels. A 700-pixel interior scales to 875 pixels and fits 97 complete cells. Asking for 100 would put the line ending beyond the border.

**Detach** through {cmd:detach-side2-terminal} stops observation. The daemon in {file:side2d/rust/crates/side2-net/src/ws_v2.rs} drops delivery and pending frames for a session on that connection. In Generix, `release-observed-terminal` in {file:generix/apps/side2/side2-ui.lisp} releases a reader. Another reader can still be using the subscription. A layout edit is different again. `emit_detached_terminals` in {file:side2d/rust/crates/side2-net/src/server.rs} compares the set of referenced sessions before and after an edit and emits a lifecycle event when the last reference disappears.

**Close** in the Shell delete dialog calls `side2-delete-terminal`. Follow `TerminalClose` in the server. Signal zero in this request means use the default `SIGHUP` for a live terminal. An already dead terminal can instead be removed. When a restored workspace pane references a session ID with no backing PTY on `side2d` (for instance a transient non-kept pane skipped by reboot recovery, or when recovery is set to `off`), `%cl-project-workspace` in {file:generix/apps/side2/side2-cl-backend.lisp} marks the stub terminal non-alive with lifecycle `:detached` (`no PTY` in the delete dialog), and `side2-delete-terminal` treats a definitive `not_found` reply from `TerminalClose` as confirmation that no process exists so it still proceeds to `side2-close-pane`. In {file:generix/apps/side2/side2-client.lisp} the client captured the original connection, workspace revision and pane. Imagine someone rearranged the tab before the acknowledgement arrived. Even an unchanged terminal number doesn't prove the same pane is still there. If those checks fail the client reports the partial result and skips the layout edit. A successful close reply and a confirmed layout change are different evidence again from an exit status.

The ordinary reaper in {file:side2d/rust/crates/side2-core/src/reaper.rs} skips living terminals. Its configurable exit policy explains why some panes disappear after a clean shell exit while others linger. One case is fixed whatever the policy. A pane that the workspace keeps, whose process was killed by a signal nobody asked SIDE2 to send, stays on screen with its last output. An out-of-memory kill is the usual example. A clean exit, or a close you requested, is still tidied away as before. Find `protect_signal_exit` in the same file.

A holder is the small process that owns one terminal while the daemon restarts. If the daemon can't reach a holder at startup it now tries again, waiting a quarter of a second and then longer each time up to five seconds. An earlier daemon gave up after one attempt and the terminal looked dead until the next restart. A holder has no terminal of its own, so it writes its complaints to `holder.log` in the state directory.

Attaching can start a process. After a reboot a saved pane waits for its first viewer before its shell is started again. A caller needs `term:write` for that first attach. A read-only token can watch a terminal that is running. It can't be the one that brings it back.

## System design

### Three kinds of return {#recovery}

**A client reconnects.** The process may have continued running. A new subscription and grid restore the view. The [[cl-side2|shared client]] has to establish which session it is seeing and whether it can combine new output with old state.

**The daemon restarts.** In the default holder configuration a separate process owns the PTY master and keeps draining it. Follow the read loop in {file:side2d/rust/crates/side2-net/src/holder.rs} and `adopt_holder` in the server. A replacement daemon using the same state directory can recover a surviving holder. A supervisor that kills the whole process group or service can defeat this arrangement. With `--no-holders` the terminal lives directly in the daemon. A matching session number alone proves neither case.

**The agent resumes elsewhere.** An Antigravity process can hold a presence lock after its terminal has shut down. The [[side2#conversation|conversation handoff]] has separate checks for this case. Setting `--auto-close-exited off` disables this cleanup and the consolidation of saved entries.

**The host reboots.** A new process may be started under the old SIDE2 session ID. In {file:side2d/rust/crates/side2-core/src/reboot_recovery.rs}, `collect_reboot_recovery_candidates` examines saved workspace panes, skipping active sessions, preserved holder sockets and invalid non-empty external session IDs. Before launching agents, `consolidate_pending_resumes` in {file:side2d/rust/crates/side2-core/src/workspace.rs} checks for duplicate recovery entries with the same harness and conversation UUID. A live owner takes priority, then a pinned tab, then the first recovery candidate. Only missing, unpinned duplicates can be removed. Kept shells (`keep.enabled`) without a recorded external session ID (including panes whose agent ID was never resolved or whose [[side2#nanocoder|Nanocoder]] hook key cannot be resumed) come back as fresh interactive shells in their saved directory, clearing any stale harness metadata. A local shell variable still does not survive a reboot — only the shell pane and working directory return. For a saved Codex, Claude or agy session ID, recovery builds the harness resume command and launches it through {file:side2d/rust/crates/side2-net/src/exec_shell.rs} (`side2d exec-shell -- ...`), which runs the harness in a foreground process group and `exec`s `$SHELL` in-place when the harness exits so the pane stays alive instead of closing. Exiting an agent back to the shell clears the persisted auto-resume target until a new harness is launched in that shell. Recovery can fall back to the home directory when the saved directory is gone. Check the working directory as well as the conversation.

The defaults in {file:side2d/rust/crates/side2-core/src/reboot_recovery.rs} request eager recovery with a 750 ms stagger and a maximum of 16 automatic starts. Configuration can change these values, defer recovery until needed or disable it. Selecting a tab or attaching to a pending session can itself trigger recovery. To investigate before opening a view, a suitably authorised local v2 caller can ask `workspace.recover_sessions` with `dry_run` set to true for pending, recovered and failed entries. Omitting that flag can launch programs.

A recovered entry records that SIDE2 started a process. It can't tell you that the harness restored the intended conversation or that a compiler finished. For a long build, keep the job's own log, exit status and expected artifact alongside the shell marker. Each answers a different question.
