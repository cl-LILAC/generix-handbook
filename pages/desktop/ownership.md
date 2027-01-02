---
id: ownership
title: "Who should bring a window back?"
label: "Who owns the fix?"
precis: "Compare three ways back to Calendar. Trace the contracts that keep a refactor honest."
type: concept
reader: both
status: draft
part: system
order: 110
covers:
  - cmd:open-calendar
  - cmd:toggle-calendar
  - cmd:open-listener
  - cmd:open-inspector
  - cmd:open-settings
  - cmd:focus-window
  - file:generix/tests/test-studio-reveal.lisp
  - file:generix/tests/test-diffusion-studio.lisp
  - sym:open-session-tool
  - sym:reveal-window
  - sym:meta-run-execute-selected
  - sym:native-window-live-p
  - sym:engine-list-active-surfaces
  - sym:preview-file-text
  - sym:buffer-save
  - sym:load-user-config
  - sym:export-user-config
  - sym:backend-delete-event
  - sym:copy-screenshot-png-to-clipboard
requires: []
verified: "2026-12-18 generix@83b63cc"
---

# Who should bring a window back?

You're on WEB. Your appointment is in a Calendar window back on DEV. Do you want to see it beside the Listener you left there, bring it into WEB beside your browser, or close it? Each request starts with the same window.

## Find it without closing it {#visibility}

Try this with a Calendar that has no unfinished event. These steps assume the stock Activity order.

1. On DEV, open Calendar and the Listener. Select a conspicuous date. Count the Calendar rows in the Listener.
2. Go to WEB with {key:switch-activity 2}. Use {key:open-meta-run} and run `>open-calendar`. **You're back on DEV.** Check your date. There should still be one Calendar row.
3. Return to WEB. In Meta-Run enter `#Calendar` and press Return on the **[WIN] Calendar & Agenda** row. Same result. Now go back to WEB and repeat the window search with `Shift+Return`. **You stay on WEB** and Calendar joins you.
4. With Calendar focused, use {key:move-focused-to-activity 1} to put it back. Try {key:open-listener}. This follows the Listener back to DEV. Check your Calendar row again.

The clock has a different job. It toggles the window. Clicking it on WEB while Calendar is on DEV can close your Calendar. If you're unsure where a window went, [[windows#find|look it up by title]].

## Under the hood

### Three routes to one surface {#routes}

A **surface** is the window manager's entry for something it can put on screen. A native window links that entry to a Lisp application. Run [[windows#inventory|the inventory]] before leaving DEV. Keep three questions separate. Does the application still own a live entry? Is that entry among the surfaces on this Activity? Which surface has focus?

An earlier version of this exercise produced a disconcerting answer. From WEB, the Calendar command returned the exact window we'd left in DEV. It even set the focused ID. The current list from {sym:engine-list-active-surfaces} still excluded it. The Listener shortcut and a Meta-Run window search each had their own code to switch Activities. The clock would happily close the invisible window.

Follow today's three paths with that failure in mind.

- {cmd:open-calendar} offers a remembered window to {sym:open-session-tool}. The session checks {sym:native-window-live-p} and membership in its list. It launches only if necessary. Calendar can then apply a requested date to the result.
- {cmd:open-listener}, {cmd:open-inspector} and {cmd:open-settings} offer their own cached windows to the same function. They get the same policy for crossing Activities. The session has no reason to know what a selected date is.
- A window row already has a target. {sym:meta-run-execute-selected} records the receiving Activity and the display showing the popup before dismissing it. A [[windows#displays|pull]] uses those two destinations and the saved surface ID. An editor buffer row has one more job after the window becomes visible. It selects the buffer.

All three paths reach {sym:reveal-window}. With an explicit `:bring-to` it moves the target to that Activity and uses `:output-id` to choose the display when supplied. Otherwise it follows a visible window to its Activity. A parked window returns on the receiving display. It uses the normal Activity command so the other tools see the switch. Then it looks up the ID **again** before calling {cmd:focus-window}, which can also raise a floating window.

Why repeat a lookup inside one Lisp call? A switch can run other code. That code can close a window. Generix can reuse the same surface entry for a new occupant. A saved ID gives the second lookup something independent to compare against. Focus can run callbacks too. The session checks for the same target and its focused ID once more before returning success. That matters when the caller's next move could [[files#game|replace a game]]. [[windows#inventory|Try the inventory]] again after the move. The Activity should have changed while the ID and your date survived.

### Predict the next Activity {#handoff}

You left [[diffusion-studio#repeat|Diffusion Studio]] in DEV. The File Browser is now on WEB. You choose **Send to Diffusion** on a PNG. Which of those windows should move? Should the renderer start?

Check your prediction against {file:generix/tests/test-diffusion-studio.lisp}. The test uses a local mock and activates the actual button from the preview. The desktop follows Studio back to DEV. Its window gets focus. Studio chooses **img2img** and takes the filename. Neither window has to move. The render queue and gallery keep their old lengths. A test that looks only at the filename would miss the original bug. It was possible to set the right image in a hidden window.

That gives you a useful way to review the next application. The session knows how to reveal the single live window. The application knows what **Send** means. In {file:generix/tests/test-studio-reveal.lisp} you can see which part we can test in exactly the same way for [[llm-studio|LLM Studio]], [[hacker-news|Folio via Hacker News]], [[services|Service Manager]] and [[generations|Epoch]]. The test even calls the opener while the session is unavailable. If that clears the application's cached window, the next call can create an unwanted second copy.

### Where a useful distinction disappears {#identity}

Consider the request “save this file.” In [[files#save|File Browser]] a complete document and the prefix of a larger one can both be exactly 65,536 bytes. {sym:preview-file-text} is in a position to tell them apart. {sym:buffer-save} is in a position to stop **every** write from that buffer. The Browser connects them by putting a check on the buffer. Removing the Edit button alone would leave a Lisp caller another way in.

Now apply the same test to [[calendar#skip|a recurring meeting]]. A day on screen is a poor identifier. An event can span more than one day. A UID is also insufficient. A second calendar can contain a copy. The selected row carries the source file, UID and occurrence start to {sym:backend-delete-event}. A separate operation requests the entire series. The calendar backend can decline both if the file has changed since the selection was made.

## System design

### The smallest change with the right owner {#changes}

Pick a behavior from the previous chapters and ask which layer can actually observe it. Then try to bypass the visible control. Here are five tests you can keep using while the implementation moves.

1. **Save a preview.** In `tests/desk-objects.lisp` we deliberately remove the read-only flag and issue the editor's write command. Check the four trailing bytes on disk. The caller never saw them. That's precisely why we check them.
2. **Save after a partial load.** A window gap of 12 could be a choice or the default left after [[settings#gap|failing to read a saved 23]]. Only {sym:load-user-config} saw which file failed. `tests/desk-config.lisp` changes the font, reads the original text, repairs the file and checks the first successful save through {sym:export-user-config}.
3. **Delete an occurrence.** In `tests/desk-calendar.lisp` two files have a matching UID. Check the next day's agenda, the other file's exact contents and the result of trying the old selection a second time. Each catches a different way to lose information.
4. **Reveal a window.** In `tests/workspace.lisp` we assert object identity, visible membership, focused ID, Activity and selected date. Counting constructors would miss a hidden window. Watching the screen alone would miss an unwanted replacement. {cmd:toggle-calendar} still has permission to close it.
5. **Copy a picture.** In `tests/desk-windows.lisp` the fake clipboard recognizes valid PNG bytes and refuses them. {sym:copy-screenshot-png-to-clipboard} returns both the encoded data and a separate result for the offer to {sym:backend-clipboard-set-data}. [[screenshots#readback|Recognizable pixels on a second output]] test a different promise again.

### Take this method to another application {#method}

Pick a verb such as **Open**, **Delete** or **Save**. Reach it through two controls. Stop at the first function they share. List the object, destination and lifetime it receives. Change one thing outside the foreground window, such as the active Activity, a second copy on disk or a redefined function. Predict the result and inspect the next owner directly.

For example, [[world#handoff|Save World]] has a shared client and a daemon. Workbench sees unsaved tabs. The client can check the frozen parent against an expected digest. Only the service responsible for selection can decide which build the next session launches. Each of those checks has a different source of evidence. Compare that with three desktop tools repeating the same sequence to follow a window. That's a distinction worth making before you consolidate code.

## See also

[[inside-generix#owner|Trace the clock again]] · [[bindings#find|Find a command]] · [[live-lisp#callers|Which callers change?]]
