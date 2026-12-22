---
id: clipboard
title: "Where did the second line go?"
label: "Clipboard and splices"
precis: "Paste two lines into two windows, then recover an object after replacing its text."
type: task
reader: both
status: draft
part: desktop
order: 45
covers:
  - sym:editor-cut
  - sym:copy-text-or-notify
  - file:generix/lisp/terminal.lisp
  - file:generix/apps/side2/side2-ui.lisp
  - app:handbook
  - app:presentation-listener
  - cmd:open-calendar
  - key:open-listener
  - key:open-workbench
  - key:open-meta-run
  - presentation:desktop-command
  - cmd:toggle-shelf-history
  - cmd:open-object-shelf
  - file:generix/lisp/object-shelf.lisp
  - file:generix/lisp/hal-abi.lisp
  - file:generix/lisp/session.lisp
  - file:generix/apps/passwords/passwords.lisp
  - file:generix/apps/firefox-bridge/firefox-bridge.lisp
  - file:generix/apps/nyxt-bridge/nyxt-bridge.lisp
  - file:generix/tests/test-object-shelf.lisp
  - sym:copy-clipboard-text
  - sym:editor-paste
  - sym:listener-app-splice-object
  - sym:session-eval-listener-input
  - file:generix/apps/handbook/handbook.lisp
  - file:generix/lisp/ui-widgets.lisp
  - file:generix/lisp/editor.lisp
  - file:generix/lisp/apps.lisp
  - file:generix/c/hal_wlroots.c
  - file:generix/c/hal_input.c
  - file:generix/tests/test-clipboard-selection.c
  - file:generix/tests/test-clipboard-editor.lisp
verified: "2026-12-22 generix@2cc42c5"
---

# Where did the second line go?

You copy a question about Calendar and a reminder for yourself. Both arrive in the Editor. Only the question arrives in the Listener. Middle-click the answer and you get a third piece of text. Which of the three will the next paste bring back?

## One copy, two pastes {#paste}

Use a [[inside-generix#practice|practice desktop]]. **Copying replaces the clipboard contents.** Preserve anything important first. Inside the [[inside-generix#outer|practice window]], choose **λ → Applications → Handbook**. This keeps {app:handbook} in the same desktop as both places you'll paste. In **Contents** look for **Clipboard and splices**.

Click **Copy example** below these two lines in the inner Handbook. Look for **Copied to the clipboard**.

```lisp
(find-command 'generix.calendar:open-calendar)
"Meet at the clock."
```

1. Choose **λ → Meta-Run...** inside that window and enter `>open-workbench`. In [[editor#point|a fresh scratch buffer]], click the text area and press `Ctrl+V`. Look for both lines, including the quotation marks. Leave the text there without running it.
2. Find the {app:presentation-listener} already open in the practice desktop. Click the empty field beside `CL-USER>` and press `Ctrl+V`. Check that the input contains exactly the first line. If it contains anything else, stop here.
3. Press Return. Look for a button reading `#<COMMAND OPEN-CALENDAR>`. You asked for the description of {cmd:open-calendar}. Calendar itself can stay closed.

If the field is empty or shows older text, check where you copied. In a nested desktop a program outside the practice window can have a different clipboard. Repeat **Copy example** inside, then click the Listener field again before pasting. A [[bindings|global shortcut]] can also take a key before the field gets it. Never use Return as a test for whether a paste worked. The Listener runs Lisp in your desktop.

## Trade the words for a handle {#handle}

Middle-click the command button. You should see something like `(%obj 1)` in the Listener input. Remember the number. Generix has put the {presentation:desktop-command} in a table and written a way to retrieve it. This is a [[presentations#splice|splice]].

Click the field. Press `Ctrl+A`, then `Ctrl+V`. What shows up? The line starting with `(find-command` returns. The middle click left the clipboard alone. Now select the field contents again and **type** the short `(%obj 1)` form, using your own number. Press Return. The command button comes back even though you replaced the text of its handle.

Press Escape in the Listener to release the keyboard. Return to the end of your scratch buffer. Start a new line and paste again. Look for **both** original lines. The reminder survived every trip through the Listener. You can discard this scratch buffer.

## Recover a copy or pause history {#history}

Press {key:open-object-shelf} and search for `find-command`. The [[presentations#shelf|Object Shelf]] keeps successful native text copies in **Recent** by default. Return shows actions. Choose **Inspect** to read the copy without changing what you can paste, or **Copy** to put both lines back on the clipboard. The list shows a short, single-line preview. The stored text keeps its line breaks.

**Pause before you copy something private.** Press {key:open-inspector}, show **Shelf** and choose **Pause**. You can also run {cmd:toggle-shelf-history} from Meta-Run. Pause stops automatic additions to Recent, including file previews and color picks. Paste and manual pinning still work. **Resume** starts with the next copy.

**Clear Recent** removes unpinned entries. To forget a pin, select it and use **Remove**. These controls leave the current clipboard contents alone. Replace the clipboard separately if needed. Locking clears Recent and turns off external capture. Pins survive until the session ends.

### Include external apps {#external}

External clipboard history starts off. Normal Wayland paste works with this setting off. To include text from Wayland clients and clipboard events sent by the Firefox and Nyxt bridges, choose **External...** in the Inspector and read the warning. Choose **Enable until lock** to start, or **Cancel** to leave it off. **External on** turns it off immediately. Existing copies do not enter the list when you enable it.

Generix Passwords bypasses history. Generix also skips Wayland offers carrying recognized privacy markers, including the KDE password manager hint. **Unmarked secrets can still enter Recent**, even when copied from a native editor. Anyone using your unlocked session can see them. Keep external capture off if you are unsure what other apps put on the clipboard.

## Under the hood

### Find the cut {#line}

In {file:generix/apps/handbook/handbook.lisp}, `chapter-widgets` joins the lines of a listing with newlines. The button calls {sym:copy-clipboard-text}. On the wlroots backend that function compares the accepted byte count with the UTF-8 length of the text. A 40,000-character string of `é` in its single-code-point form needs 80,000 UTF-8 bytes. The native backend declines that copy because its text limit is 65,535 bytes. The old selection stays put. Even a successful copy says nothing about the receiving field.

Find the text input's `ui-handle-key` method in {file:generix/lisp/ui-widgets.lisp}. With Control held and the keysym for `v`, it reads the clipboard, looks for the first carriage return or newline, then replaces the selection with the prefix. A leading newline can even replace a selection with an empty string. In {file:generix/lisp/editor.lisp}, {sym:editor-paste} can insert the whole string. When the clipboard has no text, the editor can also fall back to its own yank register. Try to explain why pasting into the Editor after a [[screenshots#region|successful screenshot]] might insert an earlier line. The screenshot took the clipboard. The editor kept a second copy of the line.

What if a copy fails while the clipboard still has text? The previous text wins on `Ctrl+V`. In the editor, a **register only** message means Copy still saved your selection locally. Move to a blank buffer in the same view, enter Insert mode and use `Ctrl+Y` before another operation replaces the register. A rejected **Cut** leaves both the selection and the previous register alone. Look for the early return in {sym:editor-cut}. A modal delete has different rules.

[[terminals#size|SIDE2]] and the Workbench terminal both use {sym:copy-text-or-notify}. If you see **Copy failed**, keep your hands off the paste keys in a live terminal. The old text could end in a newline. Try copying a shorter selection. Paste in a scratch buffer first and read the whole result.

This gives you two places to investigate a missing result. If a line is missing **before** Return, look at the field. If two expressions fit on one line but only one runs, read {sym:session-eval-listener-input}. It reads one form and evaluates it. For a program with several forms, use the [[editor#point|Editor's buffer evaluation]] after checking the whole buffer and its target.

### Find the object {#table}

In {file:generix/lisp/apps.lisp}, {sym:listener-app-splice-object} assigns a number, stores the object and appends a lookup to the end of the current input. It can append even when the caret is somewhere in the middle. Pasting uses the caret or selection.

The stock Listener retains the latest 128 splices. Its table and the text you type have separate lifetimes. A new Listener can reuse a number. If you want a lookup you can save and run tomorrow, keep the first line of the example. It asks tomorrow's command registry for the definition then in force.

## System design

### Which clipboard did the client see? {#seat}

Suppose a Wayland text editor appears as a [[inside-generix#neighbors|foreign window]] in the same Listener list. In an empty document there, use the editor's ordinary Paste action. Check for the reminder. Avoid a terminal for this check. A newline can submit a command. A client running on the outer desktop asks a different compositor for its selection.

In {file:generix/c/hal_wlroots.c}, `hal_clipboard_set_text` updates a text buffer in the compositor and queues work. The Listener can already read that buffer. In {file:generix/c/hal_input.c}, `publish_clip` checks whether that copy is still current and offers it on the Wayland seat, the group of input devices whose focused client gets the offer.

The reverse trip also takes time. Generix retires the old text when the client takes ownership. The compositor reads the incoming pipe until the end of the text. During that interval a native reader can see no text. An unsupported format or an oversized offer leaves it that way. The foreign client can still own a perfectly good image even though native code imports only text.

If the foreign editor fails to paste, make a fresh copy and check what formats the editor accepts. Generix offers this listing as plain text. Selecting text with the mouse in a Wayland application can set a separate primary selection. Use its explicit Copy action when trying the return trip.

Look at {file:generix/tests/test-clipboard-editor.lisp}. The external client creates a small surface, gets keyboard focus and asks for the offer. The test checks the exact line break and the accented letter, then sends two lines the other way. Merely starting a client on the right display can leave it waiting for focus.

A successful paste into scratch establishes what a native widget could read. A successful paste into the foreign window gives you evidence about the Wayland exchange too. Neither one transports the Lisp object behind the command button. Design a cross-application handoff around something both sides can interpret, such as a complete filename. Save the object handle for use in the Listener that issued it.

### Why does a private copy stay out of history? {#privacy}

Follow {sym:copy-clipboard-text} in {file:generix/lisp/hal-abi.lisp}. The Shelf gets a native copy only after the backend accepts the whole string. Pass `:history nil` for a private copy. The raw backend setter used by {file:generix/apps/passwords/passwords.lisp} bypasses that notification. Browser bridges identify incoming text with `:history :external`.

For a Wayland client, `on_request_set_selection` checks eligibility when the offer arrives. Only a complete, current text transfer can reach the external queue. It holds at most eight waiting copies and drops the oldest on overflow. A pause, clear or change in consent discards waiting entries and excludes transfers already in flight. The desktop drains the queue into {file:generix/lisp/object-shelf.lisp}. It skips malformed UTF-8 and embedded NUL bytes. Binary clipboard payloads stay out of Recent.

### Two copies and a slow reader {#slow}

A client begins pasting a large screenshot. Before it finishes, you copy `next`. What should the client see? What should the Listener see?

In `slow_reader` in {file:generix/tests/test-clipboard-selection.c}, a pipe stands in for a client that hasn't started reading. The sender has two MiB of bytes. The pipe fills well before the last byte. Earlier the compositor waited inside `write`. No other display work could run, including the second copy.

Now `hal_clip_source_send` holds the offer the client actually requested. On a full pipe it asks the event loop for another turn when space becomes available. The Listener can then paste `next` while the first client finishes receiving the original bytes. The test compares every byte. It also closes a reader early. A real paste can still fail. The compositor bounds the work to four pending transfers and retires an idle writer after fifteen seconds.
