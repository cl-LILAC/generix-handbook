---
id: studio-keys
title: "Give CHROMA Studio a launch shortcut"
label: "Change a shortcut"
precis: "Add a desktop shortcut, move it or undo it, and find the keys the game listens to."
type: task
reader: both
status: draft
part: apps
order: 15
covers:
  - cmd:open-settings
  - cmd:open-listener
  - sym:lookup-key
  - sym:generix.protocol:bind-key
  - sym:unbind-key
  - sym:export-user-config
  - file:generix/lisp/settings.lisp
requires: []
verified: "2026-12-18 generix@83b63cc"
---

# Give CHROMA Studio a launch shortcut

## Move an existing shortcut

1. Press {key:open-settings} for **Settings & Keybinds**. Select **Keybindings** → **GLOBAL-WM**.
2. In **Filter**, search for the combination you want, for example `Super+Ctrl+g`. Rebinding onto an occupied combination replaces the other command. If you have hand edits in the generated `settings.lisp`, back up that file first. On this desktop, startup runs `config.lisp` and then `settings.lisp` in the Generix config directory, normally `~/.config/generix/`. On the older single-file desktop, protect `config.lisp` before editing.
3. Clear the filter with **Escape**. Search for the command you want to move, for example `open-chroma`. Note its old shortcut so you can restore it later. Click **Rebind**, then press the new combination, or **Escape** to cancel. The change takes effect immediately.

**No matching row?** The list shows keys that already have assignments. On a stock desktop {cmd:open-chroma} has none. You can launch it through {key:open-meta-run}, or give it a key of its own.

## Add a shortcut

Let’s try **Super**, **Ctrl** and **G** together.

Press {key:open-listener} to open the Presentation Listener. Paste this as one line and click **Eval**. The input field stops at the first line break. The Listener runs Lisp in your desktop. This form checks both cases of the letter and adds a binding only if both are free.

```lisp
(if (some (lambda (k) (nth-value 2 (lookup-key :global-wm #x44 k))) '(#x67 #x47)) :busy (progn (bind-key :global-wm #x44 #x67 'generix.gbc-studio:open-chroma) :added))
```

- **`:BUSY`** means a binding already exists. Nothing changed. Stop here. Look up the shortcut in **Keybindings** before deciding whether to move it.
- **`:ADDED`** means you can try it now. Close Meta-Run if it’s open. Hold Super and Ctrl and tap G once. A new CHROMA Studio window should open in the current activity. In **Keybindings**, filter for `open-chroma` to see the new row.

## Undo it or keep it

If you got **`:ADDED`** and want to undo the experiment, enter this line in the same Listener. It removes the binding only if the command and argument still match.

```lisp
(when (equal (multiple-value-list (lookup-key :global-wm #x44 #x67)) '(generix.gbc-studio:open-chroma nil t)) (unbind-key :global-wm #x44 #x67))
```

**T** means the entry was removed. **NIL** means nothing was removed. If you already moved it, find the new row in **Keybindings** and use **Unbind** there.

The Listener forms change the running desktop. **Export config** in Settings writes the current settings, layout and global key overrides to disk for the next startup. Use it after adding the shortcut to keep it, or after undoing a saved shortcut to keep it removed. If Settings says saving is paused, edits remain live only. Fix the load error in `settings.lisp` and reload it before trying to save again. Interactive Settings changes, including **Rebind** and **Unbind**, can also trigger that export. If you’re trying the shortcut temporarily, undo it before changing other settings.

## Under the hood

The Listener reads in the `generix.session` package. In {file:generix/lisp/protocol.lisp}, {sym:lookup-key} returns the command, its argument and a third value indicating whether a binding exists. `nth-value 2` takes the third. A wildcard binding for the key also counts. {sym:generix.protocol:bind-key|bind-key} would replace an existing entry unconditionally. That’s why we check first.

`#x44` combines Super (`#x40`) and Ctrl (`#x04`). The key symbols for lowercase and uppercase G are `#x67` and `#x47`. The desktop tries uppercase first when it receives uppercase, then falls back to lowercase. One lowercase binding covers both on an otherwise free key.

{sym:unbind-key} removes the live entry. {sym:export-user-config} in {file:generix/lisp/settings.lisp} compares the live map with its defaults. Adding and removing a previously empty shortcut leaves no override to save. Check for older bindings in `config.lisp` if your changes disappear at login.

## System design

### Why can’t I find F6 or the A button?

Follow a key press from {file:generix/lisp/session-input.lisp} into {file:generix/apps/gbc-studio/studio-ui.lisp}. In ordinary desktop use the global map gets first chance. A successful launch consumes the press. During **Rebind**, Settings captures the press even earlier, so you can record a shortcut without launching its command.

Inside CHROMA Studio, `%studio-handle-shortcut` checks **F6** for **+1F** before passing input to the focused widget. A plain **Z** takes a different route. In **HACK** → **CODE** it can type a letter. Click the game screen and Z or J presses the Game Boy’s **A** button. The keyboard’s A key moves left.

Those Studio shortcuts and joypad mappings are defined in code. To change the frame key, look in `%studio-handle-shortcut`. To change the emulated button, look in `%keysym->gbc-button`. Settings exposes neither mapping in this version. A global binding on plain Z would intercept the letter across the desktop, including while you type.
