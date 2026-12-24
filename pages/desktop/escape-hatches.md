---
id: escape-hatches
title: "When the desktop seems stuck"
label: "Getting unstuck"
precis: "Find out what still responds, recover the keyboard and leave a nested run safely."
type: task
reader: both
status: draft
part: desktop
order: 27
covers:
  - key:toggle-fullscreen
  - key:quit-session
  - key:open-meta-run
  - key:open-workbench
  - cmd:reset-layout-hook
  - sym:quit-confirmation-input
  - sym:session-step-guarded
  - sym:%handle-session-input
  - sym:reset-native-window-faults
  - sym:engine-toggle-fullscreen
  - sym:run-nested-session
  - sym:engine-output-ready-p
  - sym:show-incidents
  - file:generix/lisp/session-input.lisp
  - file:generix/lisp/session.lisp
  - file:generix/lisp/session-chrome.lisp
  - file:generix/lisp/settings.lisp
  - file:generix/lisp/tier1.lisp
  - file:generix/lisp/isolation.lisp
  - file:generix/c/hal_input.c
  - file:generix/c/hal_wlroots.c
  - file:generix/apps/workbench/workbench.lisp
requires: []
verified: "2026-12-18 generix@83b63cc"
---

# When the desktop seems stuck

**Let go of the modifier keys. Stop typing for a moment.** A busy desktop can catch up and act on several keypresses at once. If you see **Quit Generix session?**, press plain Escape once or click **CANCEL** on the right. Return or another Escape with Super held can end the whole session.

## Keep this page beside you {#card}

Start with the first line that fits. Try one thing and watch for a change.

- **Keys go to the wrong place.** Look for Meta-Run, an inspection prompt or Settings waiting for a new binding. Plain Escape cancels each of those. In Settings look for **Rebind cancelled.** If you're dragging a control, release the mouse button that began the drag. Then click the title of the window you want.
- **One window fills the display.** If it's in Generix full screen and has focus, press {key:toggle-fullscreen} once. Look for the title bar and neighboring tiles. This is a toggle. Repeating it can put you straight back. If only the bottom panel is missing, try the [[front-panel#lamps|bottom edge]] first.
- **An app has stopped answering.** Try {key:open-meta-run}. If the chooser opens and the query changes when you type `?global-wm`, the desktop can still handle keys and draw new text. Press Escape. Save work in the other windows. Closing a native window with {key:close-window} can immediately discard work in it.
- **Workbench shows a running job.** If the rest of the desktop responds, check the job target and the Debugger. A stopped evaluation may be waiting for your decision. See [[live-lisp#recovery|Abort and Cancel]] before choosing. Closing the desktop is a much bigger intervention.
- **Everything inside one desktop window is still.** Try the surrounding desktop. Can you change focus between two outer windows? If so, keep the host running. Follow the nested instructions below.
- **Nothing on the physical display responds.** A moving pointer alone is weak evidence. Look for a fresh response, such as a menu opening. If this is a standalone Linux seat, see [[escape-hatches#seat|another console]]. A frozen image by itself can't tell you whether the OS stopped.

### Leave the inner desktop {#nested}

In a nested run there are two desktops. **On a Generix host the outer desktop takes the Super shortcut.** Save anything you need. Prefer the mouse. Inside the smaller desktop, open **λ → Quit Generix...** and check that the prompt is inside the intended window. Choose **YES, EXIT** only there. If the prompt covers the host or you can't tell which session asked, cancel.

When the inner session is clearly receiving your keys, {key:quit-session} requests its prompt. **Don't repeat a missing quit request.** A second press can confirm a delayed first one. See [[first-steps#recover|the exit controls]].

For the Handbook's `make try-desktop` exercise, you can also use the outer window manager's close control on the **practice window**. Check that the terminal which launched the exercise returns to its prompt. The temporary home, including files you saved there, disappears on normal exit. If the terminal stays busy, a vanished window alone doesn't establish that the inner process finished. The ordinary Generix developer launcher has a different exit loop.

### Another console {#seat}

On standalone Generix with a wlroots session, holding Ctrl and Alt together and pressing a physical function key from `F1` through `F12` requests the corresponding Linux virtual terminal. Use this only if you know the number you're on, a suitable destination and how to switch back on that machine. For example, from a known VT1 with a configured VT2 console, the outward request uses `Ctrl+Alt+F2`. The return target is VT1. Release Shift and Super first.

Switching away leaves the graphical session in place. A responsive console gives you an independent sign of life. An unused terminal can be blank, and a switch request can fail. Neither proves the OS is down. In a nested window the host may handle this gesture. Skip it for the practice exercise. If the problem began before login, see [[recovery#triage|the system recovery guide]].

### Find help {#help}

If Meta-Run works, search for `>open-handbook` and check the highlighted command. [[first-steps#handbook|Handbook's Keys view]] shows the running map. For a report, write down the time, nested or standalone, the last action and the first *other* thing that responded. Include the exact prompt or fault number. Omit private paths and document contents.

## Rehearse a grab {#practice}

Use a fresh [[inside-generix#practice|practice desktop]] with its Listener visible. Keep some of the outer desktop in view. This drill doesn't need a quit request or a real fault.

1. Inside the practice window click **λ → Meta-Run...**. Type `?global-wm` only when you see the inner chooser. The query appears there even with the Listener visible behind it. The chooser has a **grab**, a temporary claim on input.
2. Press Escape. The chooser should vanish. Click inside the Listener. If the host reserves the full screen shortcut, stop here. Otherwise press {key:toggle-fullscreen}. Predict which boundary the Listener will reach.
3. It should fill the inner display. If the whole practice window grew to cover the host instead, the outer manager acted. Undo that change with the host's window controls. If the Listener alone grew, use {key:toggle-fullscreen} again with the Listener focused. The same window should regain its surrounding desktop.

## Under the hood

### Why ordinary shortcuts fail {#routing}

Read {file:generix/lisp/session-input.lisp}. A quit confirmation gets first refusal on keys. {sym:quit-confirmation-input} checks the actual modifier bits on Escape. The two buttons are drawn in {file:generix/lisp/session-chrome.lisp}. This explains the danger of holding Super while trying to dismiss the question.

Meta-Run lets a small set of global commands through, including quit. Full screen isn't on that list. A focused Settings rebind capture gets even the Super chords before the global map. In {file:generix/lisp/settings.lisp}, Escape ends capture without assigning a key. Trying your usual shortcut first could reassign it.

When the toggle does reach {sym:engine-toggle-fullscreen}, the engine compares a surface ID with the currently full screen ID. In {file:generix/lisp/tier1.lisp}, the renderer draws that surface over the bars. The panel can still exist underneath. The Handbook test uses one in-memory surface, checks both toggles and sends plain and modified Escape to a simulated confirmation. It can't tell you which keys an outer compositor will pass through.

### An error and a long wait look different {#fault}

In {file:generix/lisp/session.lisp}, {sym:session-step-guarded} catches uncaught errors at the desktop-turn boundary, while {sym:%handle-session-input} in {file:generix/lisp/session-input.lisp} and {file:generix/lisp/session-chrome.lisp} isolate native-window input and render errors per event and per window. A **Live Fault** or **App Fault** notification means that isolation made progress: the failing HAL event was consumed, repeated pointer-motion faults on the broken window are backed off, and a render-faulted window is quarantined (`native-window-render-faulted-p`) with a safe fallback frame so other windows, global chords, and the titlebar close control keep working. Rapid bursts are rate-limited (`session-fault-suppressed-count`) so logs and toasts do not flood. Once the desktop responds, open Workbench with {key:open-workbench} and look in the Debugger for **Compositor incidents**. {sym:show-incidents} in {file:generix/apps/workbench/workbench.lisp} displays the phase, condition, count and message. Record them before trying **Retry repaint** or reloading with {cmd:reload-generix} (which also clears per-window fault quarantine via {sym:reset-native-window-faults}).

A handler needs an error to handle. A callback that never returns can keep the loop away from the next input event. Even the practice launcher's check of {sym:engine-output-ready-p} has to wait for a step to finish. By comparison {sym:run-nested-session} checks the session running flag alone. This is why an explicit inner exit and an outer close can have different results.

## System design

### Which escape route can still run? {#independent}

The wlroots event loop runs on its own thread in {file:generix/c/hal_wlroots.c}. In {file:generix/c/hal_input.c}, the physical VT gesture can call `wlr_session_change_vt` directly before the normal key reaches Lisp. This can work during a blocked Lisp step if the native input path and seat still work.

The emergency reset in the same file takes a different path. It queues an event. Lisp has to drain that queue to reset the layout hook. {cmd:reset-layout-hook} also concerns that particular hook. Its command declaration mentions `Ctrl+Alt+Delete`, but the stock global map has no binding for this command. Avoid trying that combination on a host that may give it another meaning. In {file:generix/lisp/isolation.lisp} the reset clears the recorded condition and restores the last good function. It can't interrupt arbitrary Lisp or undo an edit. Don't rely on a reset label as a universal rescue shortcut.

Ask what would have to run to carry out each remedy. If the chooser can dismiss itself, you already have a way back. If the entire inner loop is blocked, the outer desktop may still be available. Keep the working layer intact while you find out what the other one needs.
