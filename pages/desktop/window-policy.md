---
id: window-policy
title: "Why did that dialog float?"
label: "Window policy"
precis: "Follow one window through placement, focus and frame changes, then replay a saved layout."
type: task
reader: both
status: draft
part: desktop
order: 55
covers:
  - cmd:toggle-window-titlebars
  - cmd:cycle-layout-mode
  - cmd:open-window-menu
  - cmd:raise-window
  - setting:auto-float-dialogs
  - setting:default-layout
  - setting:focus-policy
  - setting:show-window-titlebars
  - setting:hot-corner-dwell-ms
  - setting:hot-corner-mission-control
  - sym:%register-surface
  - sym:apply-mapped-window-rules
  - sym:engine-set-layout-mode
  - sym:overview-check-hot-corner
  - file:generix/lisp/protocol.lisp
  - file:generix/lisp/session.lisp
  - file:generix/lisp/session-input.lisp
  - file:generix/lisp/tier1.lisp
  - file:generix/lisp/settings.lisp
  - file:generix/lisp/overview.lisp
  - file:generix/c/hal_xwayland.c
verified: "2026-12-18 generix@9e4b33b"
---

# Why did that dialog float?

You're editing a document in a tiled window. Choose **Open** and a file picker lands on top. You turn off automatic floating. The picker stays there. Then you move the pointer across the editor and it gets the keyboard. Why did one window keep its position while the other took focus?

You can explain all three observations by finding **when Generix consults each setting**. Start with the window you have. Leave the document alone. You can do the investigation with the Listener and Settings, even if your application uses an entirely different kind of file picker.

## Take two readings {#read}

Press {key:open-listener}, click beside the prompt and submit this form with **Eval**. Paste each example as a single line. The Listener reads these names in the `GENERIX.SESSION` package.

```lisp
(let ((e (session-engine *active-session*))) (list (engine-active-activity e) (engine-layout-mode e) (setting-value :default-layout) (setting-value :auto-float-dialogs) (setting-value :focus-policy)))
```

An answer of `(:DEV :BSP :BSP T :CLICK-TO-FOCUS)` means the current Activity is DEV. Its layout and the stored layout setting happen to agree. Automatic dialog floating is on. Crossing a window with the pointer ordinarily leaves keyboard focus alone.

Read **Active windows** below the result. Look for **FLOAT** on the dialog's own row. A window can float in BSP. A picker drawn inside the editor's own content has no separate row for Generix to arrange. If the editor lives on another Activity, remember that opening the Listener can take you back to the Listener's Activity.

Try this with the Listener in an ordinary BSP tile. Press Escape to leave its input field. Use {key:switch-layout-mode :toggle-monocle} to switch to tabbed layout, then submit the probe again. Look for `:TABBED` in the second position and the old value in the third. Leave the field and repeat the shortcut to return to BSP. The separate {cmd:cycle-layout-mode} command advances from BSP to tabbed to floating and back to BSP. [[windows#split|Changing a split]] explains why a round trip through floating layout can disturb an arrangement.

## Move focus without moving the dialog {#focus}

Use an Activity where you can see both Settings and the Listener. Under {key:open-settings} → **Settings**, scroll past **Input & Power** to **All Live Settings**. Each row shows the current value, default and last writer. Write down the original choices. Ordinary edits can resave your whole [[settings#save|settings file]]. If you have a carefully tuned desktop, do the reading steps alone.

1. At {setting:focus-policy}, select **CLICK-TO-FOCUS**. Move the pointer from Settings into an empty part of the Listener without pressing a button. Watch the active frame. Avoid hovering over a window row, which can highlight that window separately.
2. Return to Settings and select **SLOPPY**. Cross the same boundary again. The active frame should follow the pointer. Move back to Settings. A gap between the two windows has no target, so the old focus can hold until the pointer reaches a surface.
3. Restore the original choice. Check focus before typing. If the test gave no change, dismiss Meta-Run, end any drag and leave inspection mode. The session protects other input owners during ordinary pointer motion.

Now look at {setting:auto-float-dialogs}. This switch matters when a **new** Wayland window reports a parent. Changing it leaves existing entries in place. To test an application, cancel the picker without choosing a file. With the Activity in BSP, change **Enabled**, request a fresh picker and compare its row. Restore the switch afterward. A client that reuses a mapped window can give you the old answer again.

For the dialog already on screen, {key:toggle-floating} on the focused window changes that individual entry. Doing it twice can give you a different position in the split tree. Keep this separate from testing the automatic rule.

## Check the frame {#frame}

Leave the Settings window in view. Toggle **Enabled** at {setting:show-window-titlebars}. This one should affect existing frames immediately. Restore the starting value with the same control. In Workbench, `Ctrl+7` → **Theme** → **Window Titlebars** offers **Show** and **Hide** for the same setting. After a change there, look for `:WORKBENCH` as the writer in Settings.

The command {cmd:toggle-window-titlebars} flips that same setting. Losing the frame can cost you an easy route to {cmd:open-window-menu}. With the menu open, Escape dismisses it. If your goal was to uncover a buried window, check the window list first. A floating window has a stacking order. {cmd:raise-window} changes that order. [[ownership#routes|Revealing a window]] also handles the case where you are on the wrong Activity.

Which title survived? An application can draw its own header and Open button. Generix can remove the frame it draws around a client. A shaded window deliberately keeps its strip. If a window has rolled up to that strip, {key:toggle-shade-window} on the focused window opens it again.

## Under the hood

### Replay the map event {#map}

Mapping is the moment the compositor learns that a surface has become available for display. In {file:generix/c/hal_xwayland.c|on_surface_map}, a Wayland toplevel with a parent sets bit zero of the event flags. The separate parent handle in this event is empty. The bit is enough to suggest floating. It can't tell Lisp which editor to center the dialog over.

Follow that bit through {sym:%handle-hal-event} to {sym:%register-surface}. The new entry starts on the active Activity. Read the placement branches in order.

1. A transient with automatic floating enabled takes the dialog path. Follow `engine-set-floating` to see the initial centering calculation against the **output**.
2. Otherwise a floating Activity can still float the new entry. Turning off automatic dialog floating in that Activity is a poor test.
3. Otherwise the engine recomputes the layout with the new entry as a tile.

Then comes the mapping hook. In {file:generix/lisp/session.lisp|session.lisp}, {sym:apply-mapped-window-rules} runs matching rules in definition order. For example, a rule matching the app ID could set `:floating-p t`, and a later title match could explicitly set `:floating-p nil`. The dialog ends up tiled even with automatic floating on. Omit the option and the earlier decision stands.

Inspect the matching rules without installing one. In the Listener, substitute the actual application ID and title if you know them. The example uses invented values.

```lisp
(generix.session:match-window-rules "fixture.editor" "Choose")
```

Expect a list, possibly `NIL`. The filters use case-insensitive substring matching. Both must match when both are present. Today's title may differ from the one reported at map time. The same hook also reaches native windows through {sym:engine-register-native-window}, which has its own initial placement path.

### Find the reader of the value {#consumer}

For focus, look in {file:generix/lisp/session-input.lisp|the input dispatcher}. On an eligible pointer motion {sym:engine-surface-at-point} tests floating entries in stacking order before the tiles underneath. Sloppy focus changes the engine's focused ID and calls {sym:%sync-focus-to-backend}. [[windows#seat|The seat]] explains the extra step for foreign clients. Whether a window is visible above another and where the next key goes are separate questions.

For the titlebar, start with `define-session-setting-handler` in {file:generix/lisp/session.lisp|session.lisp}. The handler copies the value into the theme system, updates frame insets, invalidates native layouts and reconfigures surfaces. With titles on, the foreign frame reserves 31 units at the top and 6 below. A 400-unit frame leaves 363 for the client. In {sym:configure-entry}, a client drawing its own decorations bypasses this subtraction. The local exception for a shaded strip lives in {file:generix/lisp/session-chrome.lisp|the frame painter} and {file:generix/lisp/theme.lisp|the theme predicate}.

## System design

### What does the word default promise? {#layout}

Return to the two layout readings. Writing {setting:default-layout} in Settings immediately applies that mode to the **current Activity**. {cmd:switch-layout-mode} also calls {sym:engine-set-layout-mode} but leaves the setting alone. Switching Activities restores the destination's layout. Creating a new Activity through `create-activity` without an explicit layout uses the current engine mode. Predict the new Activity from the second value in the probe.

Now imagine DEV in BSP and WEB in TABBED. You're on WEB when you change the focus setting. Autosave exports every Activity's stable key, display name and layout. A fresh login can start on DEV while retaining WEB's tabbed layout for your return. In the private test we repeat this with the stored default set to FLOATING. The same two Activity layouts survive.

Restoring a floating layout can also place windows while you're looking at another Activity. Suppose DEV has a floating clock and you restore WEB on a 1000 by 700 work area. Two WEB windows can start at (210, 119) and (236, 145). The 26-unit offset counts earlier floating windows on **this Activity and this output**. A window on DEV or a second monitor leaves the count alone. At six the pattern repeats. Seeing one window doesn't tell you how many are there. Check [[windows#inventory|the inventory]].

**Check older exports once.** Search the generated `settings.lisp` for `switch-layout-mode` after `apply-activity-config`. Older exports can end the layout section with an unqualified command such as `(invoke-command 'switch-layout-mode :TABBED)`. That command acts on whichever Activity is current when the file loads. Saving on WEB could make DEV tabbed next time. Review each Activity, correct its mode, then use **Export config** in Settings. Check the new file before relying on the next login. Keep handwritten startup commands in `config.lisp`.

### Who should wake up while the pointer rests? {#corner}

One last pointer experiment shows why timing belongs in the design. With {setting:hot-corner-mission-control} enabled, move into the top-left five by five units of the desktop and pause. {setting:hot-corner-dwell-ms} defaults to 120 milliseconds. In Settings its slider ranges from 0 to 2000 and the buttons step by 20. Zero means trigger on the first eligible sample.

Dismiss Mission Control with Escape. Move well away **after** dismissing it, then return. A small wobble near the corner won't trigger it again. Try this in the Listener to rehearse the timing with a private overview object and the current settings.

```lisp
(let ((o (generix.overview:make-overview-state))) (loop for (x ms) in '((4 0) (4 119) (4 120) (32 200) (4 400) (33 500) (4 600) (4 720)) collect (generix.overview:overview-check-hot-corner o x 4 ms)))
```

Each pair gives a horizontal position and an elapsed time in milliseconds. The vertical position stays at 4. At the defaults expect `(NIL NIL :TRIGGER NIL NIL NIL NIL :TRIGGER)`. The first three calls cross the dwell threshold. After a trigger, at least one coordinate must exceed 32 to arm the corner again. Reaching 32 falls short. The last three calls move to 33, enter the corner and wait 120 ms. With the switch off, all eight results are `NIL`.

{sym:overview-check-hot-corner} owns that timing state. The session decides when to sample it. It waits for pointer motion after startup, uses desktop coordinates and skips the check during several grabs, including the overview itself. With multiple displays, look for the origin of the combined desktop. A nested compositor may never get the corner if the host takes it first.

The session also needs to wake up while the pointer is still. In {file:generix/lisp/session.lisp|session-step}, look for the shorter wait during a dwell. A disabled or already triggered corner can let the session idle again. Checking only whether the pointer is in the right rectangle would keep waking the desktop long after it had made its decision.
