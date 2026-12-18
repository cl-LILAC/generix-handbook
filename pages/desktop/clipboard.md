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
  - app:handbook
  - app:presentation-listener
  - cmd:open-calendar
  - key:open-listener
  - key:open-workbench
  - key:open-meta-run
  - presentation:desktop-command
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
verified: "2026-12-18 generix@3b3a7b2"
---

# Where did the second line go?

You copy a question about Calendar and a reminder for yourself. Both arrive in the Editor. Only the question arrives in the Listener. Middle-click the answer and you get a third piece of text. Which of the three will the next paste bring back?

## One copy, two pastes {#paste}

Use a [[inside-generix#practice|practice desktop]]. **Copying replaces the clipboard contents.** Preserve anything important first. If you're reading on the outer desktop, open {app:handbook} inside the practice window with {key:open-meta-run} and `>open-handbook`. In **Contents** look for **Clipboard and splices**.

Click **Copy example** below these two lines in the inner Handbook. Look for **Copied to the clipboard**.

```lisp
(find-command 'generix.calendar:open-calendar)
"Meet at the clock."
```

1. Open Workbench with {key:open-workbench}. In [[editor#point|a fresh scratch buffer]], click the text area and press `Ctrl+V`. Look for both lines, including the quotation marks. Leave the text there without running it.
2. Open the {app:presentation-listener} with {key:open-listener}. Click the empty field beside `CL-USER>` and press `Ctrl+V`. Check that the input contains exactly the first line. If it contains anything else, stop here.
3. Press Return. Look for a button reading `#<COMMAND OPEN-CALENDAR>`. You asked for the description of {cmd:open-calendar}. Calendar itself can stay closed.

If the field is empty or shows older text, check where you copied. In a nested desktop a program outside the practice window can have a different clipboard. Repeat **Copy example** inside, then click the Listener field again before pasting. A [[bindings|global shortcut]] can also take a key before the field gets it. Never use Return as a test for whether a paste worked. The Listener runs Lisp in your desktop.

## Trade the words for a handle {#handle}

Middle-click the command button. You should see something like `(%obj 1)` in the Listener input. Remember the number. Generix has put the {presentation:desktop-command} in a table and written a way to retrieve it. This is a [[presentations#splice|splice]].

Click the field. Press `Ctrl+A`, then `Ctrl+V`. What shows up? The line starting with `(find-command` returns. The middle click left the clipboard alone. Now select the field contents again and **type** the short `(%obj 1)` form, using your own number. Press Return. The command button comes back even though you replaced the text of its handle.

Press Escape in the Listener to release the keyboard. Return to the end of your scratch buffer. Start a new line and paste again. Look for **both** original lines. The reminder survived every trip through the Listener. You can discard this scratch buffer.

## Under the hood

### Find the cut {#line}

In {file:generix/apps/handbook/handbook.lisp}, `chapter-widgets` joins the lines of a listing with newlines. The button calls {sym:copy-clipboard-text}. On the wlroots backend that function compares the accepted byte count with the UTF-8 length of the text. Even a successful copy says nothing about the receiving field.

Find the text input's `ui-handle-key` method in {file:generix/lisp/ui-widgets.lisp}. With Control held and the keysym for `v`, it reads the clipboard, looks for the first carriage return or newline, then replaces the selection with the prefix. A leading newline can even replace a selection with an empty string. In {file:generix/lisp/editor.lisp}, {sym:editor-paste} can insert the whole string. When the clipboard has no text, the editor can also fall back to its own yank register.

This gives you two places to investigate a missing result. If a line is missing **before** Return, look at the field. If two expressions fit on one line but only one runs, read {sym:session-eval-listener-input}. It reads one form and evaluates it. For a program with several forms, use the [[editor#point|Editor's buffer evaluation]] after checking the whole buffer and its target.

### Find the object {#table}

In {file:generix/lisp/apps.lisp}, {sym:listener-app-splice-object} assigns a number, stores the object and appends a lookup to the end of the current input. It can append even when the caret is somewhere in the middle. Pasting uses the caret or selection.

The stock Listener retains the latest 128 splices. Its table and the text you type have separate lifetimes. A new Listener can reuse a number. If you want a lookup you can save and run tomorrow, keep the first line of the example. It asks tomorrow's command registry for the definition then in force.

## System design

### Which clipboard did the client see? {#seat}

Suppose a Wayland text editor appears as a [[inside-generix#neighbors|foreign window]] in the same Listener list. In an empty document there, use the editor's ordinary Paste action. Check for the reminder. Avoid a terminal for this check. A newline can submit a command. A client running on the outer desktop asks a different compositor for its selection.

There are two steps on the Generix side. In {file:generix/c/hal_wlroots.c}, `hal_clipboard_set_text` updates a text buffer in the compositor and queues work. The Listener can read that buffer. In {file:generix/c/hal_input.c}, `set_selection_from_lisp_on_wlr_thread` offers text on the Wayland seat, the group of input devices whose focused client gets the offer. When a client requests the text, `hal_clip_source_send` writes the bytes to a file descriptor. The reverse trip also takes time. Generix reads an incoming text offer through a pipe before updating its buffer.

If the foreign editor fails to paste, make a fresh copy and check what formats the editor accepts. Generix offers this listing as plain text. Selecting text with the mouse in a Wayland application can set a separate primary selection. Use its explicit Copy action when trying the return trip.

A successful paste into scratch establishes what a native widget could read. A successful paste into the foreign window gives you evidence about the Wayland exchange too. Neither one transports the Lisp object behind the command button. Design a cross-application handoff around something both sides can interpret, such as a complete filename. Save the object handle for use in the Listener that issued it.
