---
id: bindings
title: "Move a shortcut without losing another one"
label: "Keyboard shortcuts"
precis: "Page with the arrow keys, remap a shortcut, and play a sequence in a terminal."
type: task
reader: both
status: draft
part: desktop
order: 30
covers:
  - cmd:open-settings
  - cmd:open-meta-run
  - sym:lookup-key
  - sym:invoke-command
  - sym:generix.protocol:bind-key
  - sym:unbind-key
  - sym:generix-user:bind-key
  - sym:generix-user:remap-key
  - sym:generix-user:define-keyboard-macro
  - cmd:send-mapped-key
  - key:send-mapped-key pageup
  - key:send-mapped-key pagedown
  - key:send-mapped-key home
  - key:send-mapped-key end
  - sym:backend-tap-navigation-key
  - file:generix/lisp/key-actions.lisp
  - file:generix/c/hal_input.c
  - file:generix/c/hal_xwayland.c
  - file:generix/lisp/session-input.lisp
  - file:generix/lisp/settings.lisp
requires: []
verified: "2026-12-20 generix@b631772"
---

# Move a shortcut without losing another one

## Page through a conversation on a compact keyboard {#paging}

Focus the terminal running your conversation. Try {key:send-mapped-key pageup} to send Page Up and {key:send-mapped-key pagedown} to send Page Down. Hold the arrow to keep paging. Release it to stop. {key:send-mapped-key home} sends Home and {key:send-mapped-key end} sends End. With Super alone the arrows still [[windows|snap windows]].

The foreground program decides what those keys do. If you want the [[terminals|terminal’s own history]], use Shift with a physical Page Up or bind a separate shortcut to `Shift+PageUp` in a native terminal. To change or remove a shortcut, search for `send-mapped-key` in **Keybindings**. Look at the destination beside each command. **Rebind** changes the trigger and **Unbind** frees it.

## Find the right row {#find}

Open **Settings & Keybinds** with {key:open-settings}. In a practice run choose [[inside-generix#outer|the inner λ menu]] and **Applications → Settings Studio**. Choose **Keybindings** and **GLOBAL-WM**. Type `open-meta-run` into **Filter**. If you only remember a key, try typing its displayed name instead. The filter searches combinations, command names, remap destinations and help text.

Several keys open Meta-Run. On the stock desktop you can keep {key:open-meta-run} handy while moving the spare `Super+p`. Look closely at the row for `Super+r`. Its command is also {cmd:open-meta-run}, but it carries the argument `"!"`. That opens the launcher on Apps. Moving that row would take the argument with it.

A single rebind can rewrite the generated `settings.lisp` alongside your startup `config.lisp`. Back up any hand edits in the generated file before experimenting. If you saw a configuration error, [[settings#partial|protect the skipped settings]] first. See [[settings#save]] for the location and load order.

## Move the spare and put it back {#move}

**Check the host first.** If you're inside another Generix desktop, the outer compositor keeps Super shortcuts. Read the rows and try the Listener queries below. Skip the move. Even a Rebind prompt in the correct window can't learn an event that never reaches it.

1. Confirm that `Super+p` opens the ordinary launcher and **Escape** closes it. Return to **Keybindings**. If your map differs, keep your existing assignments and use the inspection steps below.
2. Press **Escape** in the filter to clear it. Search for `Super+Alt+p`. Leave `Super+Ctrl+p` alone. It opens the Workbench file picker. **Stop if the destination is occupied.** Rebind replaces the destination immediately, without a conflict dialog. Moving back would leave that other command stranded. For a customized map, also check for catch-all bindings in the Listener below.
3. Clear the filter and search for `open-meta-run` again. Click **Rebind** beside `Super+p`. While the prompt is visible you can cancel with **Escape**. Otherwise hold Super and Alt and tap P once, with Caps Lock off. Release all three.
4. Look for `Super+Alt+p` in the same filtered list. Press it again to open Meta-Run. The first press taught Settings the key. The second ran the command.
5. To undo, close Meta-Run, check that `Super+p` is still free, then **Rebind** the new row to the old combination. Verify it opens the launcher again. **Unbind** deletes a row. It won't recover an earlier assignment.

If two shortcuts both matter, move one to a known free combination first. To swap A and B, move A to the spare, B to A, then the spare to B. Write down both commands and their arguments before starting. Each move can save independently.

## Look up a default {#stock}

These are the registered commands with stock global bindings in this edition. A row can list several keys for the same command and argument. Some keys have two spellings because pressing Shift can change the key symbol. Search for `open-meta-run` and compare the two rows. Only one passes `"!"`.

Look up the window rotation key. A shifted Tab can arrive as an ordinary Tab with a Shift modifier or with the distinct name **ISO_Left_Tab**. Both spellings reach the [[dividing|same window rotation]]. The long names starting with **XF86** are key symbols too. For instance, the monitor brightness keys can use **XF86MonBrightnessUp** and **XF86MonBrightnessDown**.

To check a customized desktop use the Keybindings panel or the Listener below. An empty search result here leaves local changes, application bindings and catch-all rules to check.

## Under the hood

### Ask the running map {#lookup}

Open the Presentation Listener with {key:open-listener}. Paste each form as one line and click **Eval**. The input field stops at the first line break. Read the **=>** status line at the bottom. The history can show a clickable `NIL` from inside a result instead of the full list. These queries only read the desktop map. Start with the original shortcut.

```lisp
(multiple-value-list (lookup-key :global-wm #x40 #x70))
```

Expect `(OPEN-META-RUN NIL T)` before the move. The three results are the command symbol, its argument and a flag saying a binding was found. Here the middle `NIL` is a perfectly good argument. The last value tells you whether the key is free.

Check the proposed destination in both letter cases.

```lisp
(loop for k in '(#x70 #x50) collect (multiple-value-list (lookup-key :global-wm #x48 k)))
```

Two `(NIL NIL NIL)` triples mean neither spelling has a match in this map. Super contributes `#x40`, Alt adds `#x08`, and `#x70` and `#x50` are the key symbols for lowercase and uppercase P. {sym:lookup-key} tries the exact modifiers, then an entry accepting `:any` modifiers. That second kind can be hard to spot in a search for a specific combination. The desktop also retries an unmatched uppercase letter in lowercase.

### Restore a missing row {#restore}

If you unbound the stock spare by mistake, there is no row left to select. This Listener form adds it back if both cases are free. It leaves any other launcher shortcuts in place.

```lisp
(if (some (lambda (k) (nth-value 2 (lookup-key :global-wm #x40 k))) '(#x70 #x50)) :busy (progn (bind-key :global-wm #x40 #x70 'generix.palette:open-meta-run nil) :restored))
```

If you get `:BUSY`, inspect the map again. After `:RESTORED`, verify the key and click **Export config** to persist the repair. Calling {sym:generix.protocol:bind-key|bind-key} or {sym:unbind-key} directly changes memory. The Settings buttons also request a save. Even a direct edit can reach disk on the next unrelated export.

### Give a key a second job {#remap}

In the Listener, inspect the stock Page Up shortcut. Super and Alt add up to `#x48`, and Up is `#xff52`.

```lisp
(multiple-value-list (lookup-key :global-wm #x48 #xff52))
```

Expect `(SEND-MAPPED-KEY "PageUp" T)`. Try changing the destination to scroll terminal history instead. {sym:generix-user:remap-key|gx:remap-key} replaces an existing binding. Start only if you got the stock answer.

```lisp
(gx:remap-key "Super+Alt+Up" "Shift+PageUp")
```

Switch to a native terminal with some history and try the same keys. Restore the original destination in the Listener.

```lisp
(gx:remap-key "Super+Alt+Up" "PageUp")
```

### Send a sequence to a terminal {#macro}

Suppose a program uses `Ctrl+t` to open its transcript. You want to open it and read two pages back. First check that both `#x69` and `#x49` are free with modifiers `#x48`, as in [[bindings#lookup]]. In your handwritten `config.lisp`, use {sym:generix-user:define-keyboard-macro|gx:define-keyboard-macro} to name the sequence and {sym:generix-user:bind-key|gx:bind-key} to assign it.

```lisp
(gx:define-keyboard-macro transcript-back
  :when :side2-terminal
  :keys ("Ctrl+t" "PageUp" "PageUp"))
(gx:bind-key "Super+Alt+i" 'transcript-back)
```

After [[settings|loading the configuration]], try `Super+Alt+i` with the transcript closed. This checks for a focused SIDE2 terminal. It cannot tell which program is running or whether the transcript is already open. Every key goes out immediately. Use `:terminal` for either a native terminal widget or SIDE2, or `:native` for any focused native window. The default is `:native`. A macro takes 1 to 64 chord strings.

To undo, remove both forms from your startup file and **Unbind** the row for `transcript-back` in Settings before your next login. Check that the change was saved. The generated file can remember a shortcut but only your startup file defines the macro.

## System design

### Where does the replacement go? {#delivery}

The {cmd:send-mapped-key} command and keyboard macros in {file:generix/lisp/key-actions.lisp} deliver directly to the focused native window. A replacement never starts another global shortcut. A remap keeps the physical keycode for release and uses the destination’s symbol and modifiers for repeat. A macro sends individual taps. It stops if a press goes unhandled or the focused window, widget or SIDE2 terminal changes. The lock screen and Settings capture take priority.

For external windows, {file:generix/c/hal_input.c} already withholds Super combinations. A Super shortcut can send an unmodified Page Up, Page Down, Home or End through {sym:backend-tap-navigation-key}. The Wayland thread in {file:generix/c/hal_xwayland.c} checks the surface and keyboard grab again, sends a press and release together, and restores the modifiers. Other translations and sequences are limited to native windows. An external client can still receive the original key if you pick a trigger without Super.

### Who gets the key? {#route}

Trace a press in {file:generix/lisp/session-input.lisp}. In an ordinary workspace, the focused Settings capture prompt can take the press before global dispatch. That explains how you can record an already bound shortcut without launching anything. Modal interfaces have their own rules. Meta-Run takes most presses while open and explicitly allows a few global commands, including its own toggle.

Outside capture, `%handle-global-chord` keeps Super, Ctrl, Alt and Shift with the mask `#x4D`, looks up the key and calls {sym:invoke-command} with the stored argument. The command registry resolves the symbol's current function. You can redefine what a command does without touching its keys. Conversely, editing a command's shortcut hint won't move a binding. The live map makes that decision.

A missed global lookup gives a focused native window a chance. Try `Ctrl+a` in **Filter** with some text present. On a stock map it selects the text. The `ui-text-input` method in {file:generix/lisp/ui-widgets.lisp} handles that combination directly. Searching the desktop keymap won't turn up a select-all command for this field. Assigning that combination globally could prevent the field from receiving it.

### Why a key can stay missing {#defaults}

In {file:generix/lisp/settings.lisp}, the exporter compares **GLOBAL-WM** with its declared defaults. Moving the spare produces two instructions on disk. One removes the default and one installs its replacement. Moving it back cancels both differences. A new desktop release can supply additional defaults, while a saved removal continues to suppress the old key.

There is one catch if you upgraded from the single-file setup. Suppose your old `config.lisp` moves the spare from `Super+p` to `Super+Alt+p`. You move it back and export. Now `settings.lisp` contains neither change. On a fresh login the old file still moves the key and the new file says nothing about it. Back up the startup file, remove the obsolete pair of `unbind-key` and `bind-key` forms there, then verify at your next login. Reloading a file with a form deleted doesn't reverse what that form did earlier.

Other maps can appear in **Keybindings**. This exporter saves only global overrides. After a rebind, check for **saved** or **live only** in the status line. If a change vanishes at login, check which map you changed, then [[settings#partial|look for a load error]] and inspect the file.
