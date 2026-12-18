---
id: ownership
title: "The window exists. Why can’t I see it?"
label: "Who owns the fix?"
precis: "Compare three ways to open Calendar. Find which layer can actually fix each failure."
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
verified: "2026-12-17 generix@12362c3"
---

# The window exists. Why can’t I see it?

You switched to WEB. Your Calendar is back in DEV. You run `>open-calendar`. Nothing appears. You try the clock and now Calendar is **gone**. There was a moment between those two actions when the first command had succeeded and you could still have recovered your place.

## Find it without closing it {#visibility}

Press {key:open-meta-run} and type `#Calendar`. On the **[WIN] Calendar & Agenda** row, Return goes to the window. Shift with Return moves it here. The clock toggles the existing window closed even when it lives on another Activity.

Try the following with an empty Calendar and no unfinished event. These steps assume stock Activity order.

1. Start on DEV with Calendar and the Listener open. Pick a conspicuous day in Calendar. Note the number next to DEV.
2. Go to WEB with {key:switch-activity 2}. Open Meta-Run and run `>open-calendar`. Look at DEV's count. The window is still there. WEB remains selected.
3. Search `#Calendar` and use Return on its window row. You're back in DEV with the same day selected. Go to WEB once more, then press {key:open-listener}. This time the **open** command itself takes you back to DEV.

These distinctions are useful elsewhere. If an app shortcut seems to do nothing, look for an existing window by title before trying another opener. [[windows#find|The window list]] can also help you find a window on another display.

## Under the hood

### Three routes to one surface {#routes}

Run [[windows#inventory|the window inventory]] before leaving DEV. A **surface** is the entry used by the window manager. A native window also has an application object with longer-lived state, such as Calendar's selected date. Check three facts independently. Does the native object still own that entry? Which Activity contains it? Which surface has focus?

- {cmd:open-calendar} checks {sym:native-window-live-p} and membership in the current session. It can give the existing app a date. It then asks {cmd:focus-window} to focus the entry. That command sets the focused ID, handles raising a floating window and synchronizes focus. It makes no request to change Activities.
- {sym:meta-run-execute-selected} handles a **window row** differently from a command. It remembers the current Activity before closing the popup. It can switch to the target's Activity or move the target here, then run the row action. That action can select a particular buffer as well as focus its window.
- {cmd:open-listener} checks its cached window. It switches to the entry's Activity, updates focus, raises a floating entry and requests the relevant repaints. Read {cmd:open-inspector} and {cmd:open-settings} immediately below it. You can recognize the same sequence in each.

In `tests/workspace.lisp` the headless desktop calls Calendar's opener from WEB. The returned Lisp object is `eq` to the original. Its entry is absent from {sym:engine-list-active-surfaces}. Selecting the window in Meta-Run changes the active Activity to DEV. The same test checks the Listener shortcut. Counting constructors alone would have missed the difference.

### Where a useful distinction disappears {#identity}

Consider the request “save this file.” In [[files#save|File Browser]] the preview has the original pathname, a buffer of text and a flag allowing writes. What fact would the editor need before trusting that combination?

{sym:preview-file-text} reads at most 65,536 bytes and can replace undecodable input. {sym:buffer-save} writes the buffer to its path. The missing fact is whether the text represents **the whole original document without loss**. A later stage can't derive it from the path or length. A complete file and the prefix of a longer file can both be exactly 65,536 bytes.

Now apply the same test to [[calendar#agenda|Calendar]]. A row identifies a day and an occurrence in a calendar. {sym:backend-delete-event} accepts a backend and a UID. The local implementation scans calendar files for that UID. In a disposable directory one event recurs on two days and a second file contains a copy with the same UID. One deletion removes the series and the copy. A confirmation dialog offering “this occurrence only” would promise a distinction the operation never receives.

## System design

### The smallest change with the right owner {#changes}

These are proposed changes for the recorded revision. They are also tests for a refactor. Run the observations again on the new code before assuming a defect is still present.

1. **Protect file contents first.** Keep lossy or incomplete previews read-only. To offer editing, reload the whole document, check it still corresponds to the selected file and give the editor an explicitly writable buffer. Enforce this at a point shared by the toolbar and the editor's write command. In `tests/desk-objects.lisp` replace the evidence of loss with an assertion that the suffix survives. Try 65,535, 65,536 and 65,537 bytes, a multibyte character across the boundary and a file changed after preview.
2. **Protect unread settings.** A perfectly valid gap of 12 could be the user's choice or the default left after startup [[settings#partial|failed to reach a saved 23]]. Only {sym:load-user-config} saw which file failed. Carry that fact to the automatic save path before {sym:export-user-config} writes a snapshot. In `tests/desk-config.lisp`, change the font and check that the unread 23 survives.
3. **Name the scope of deletion.** Until the Calendar protocol can describe an occurrence or a specific copy, tell the user the actual scope before committing. Keep series, occurrence and source-calendar identity distinct all the way into the backend. Reuse the two calendars in `tests/desk-calendar.lisp`. Open the files again after the write so a stale cache can't produce a passing test.
4. **Share the work of revealing a window.** Let the session expose one operation for following a live entry and one explicit way to bring it here. Use it in the openers that promise to show an existing window. Keep date selection in Calendar, buffer selection in the editor, and {cmd:toggle-calendar} in the clock route. Changing focus globally to switch Activities would also affect callers doing ordinary focus maintenance. Exercise a floating window, a stale entry and a window on another Activity.
5. **Report the result of a copy.** Two wrappers call {sym:backend-clipboard-set-data}. Image Studio's {sym:copy-screenshot-png-to-clipboard} returns encoded PNG bytes even when delivery fails. The overlay's {sym:copy-png-to-clipboard} returns true after the same rejection. Preserve the bytes for saving and report the clipboard result separately. [[screenshots#readback|Check the image as well as the badge]]. A refused copy should leave Save available and the success indicator off.

The first three findings come from real writes to throwaway files. The fourth comes from a compositor session with an isolated output. For the fifth, `tests/desk-windows.lisp` uses a backend that recognizes a PNG and rejects it with the same return code as wlroots. A real second monitor and a receiving clipboard client still need their own checks.

### Take this method to another application {#method}

Pick a verb such as **Open**, **Delete** or **Save**. Reach it through two controls. Stop at the first function they share. List the object, destination and lifetime it receives. Then change one thing outside the foreground window, such as the active Activity, a second copy on disk or a redefined function. Predict the result and inspect the next owner directly.

For example, [[world#handoff|Save World]] has a shared client and a daemon. Workbench can warn about an unsaved tab because it owns the tab. Only the service responsible for the selection can decide which build the next session launches. That is a useful reason to keep two checks at different layers. The three nearly identical blocks that reveal desktop tools are a good place to look for a single shared implementation.

## See also

[[inside-generix#owner|Trace the clock again]] · [[bindings#find|Find a command]] · [[live-lisp#callers|Which callers change?]]
