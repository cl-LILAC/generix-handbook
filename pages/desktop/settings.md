---
id: settings
title: "Change the desktop font and decide what sticks"
label: "Settings and saves"
precis: "Try monospace controls, trace the last change and check what the next login will use."
type: task
reader: both
status: draft
part: desktop
order: 60
covers:
  - app:display-lab
  - cmd:open-display-lab
  - cmd:toggle-display-emulation
  - cmd:apply-display-preset-here
  - cmd:bypass-display-here
  - cmd:use-default-display-here
  - setting:display-emulation
  - file:generix/lisp/display-lab.lisp
  - file:generix/lisp/display-profiles.lisp
  - setting:lock-passphrase
  - file:generix/lisp/session-input.lisp
  - sym:setting-display-value
  - app:wm-settings
  - cmd:open-settings
  - setting:ui-font-mode
  - sym:setting-value
  - sym:register-setting-observer
  - sym:export-user-config
  - sym:load-user-config
  - sym:config-write-blocked-p
  - file:generix/lisp/settings.lisp
  - file:generix/lisp/theme.lisp
  - setting:mono-allow-content-color
  - sym:mono-theme-p
  - sym:mono-allow-content-color-p
requires: []
verified: "2026-12-18 generix@83b63cc"
---

# Change the desktop font and decide what sticks

## Try a different face {#font}

Look at a row of buttons, then at a line of Lisp. With the default pairing, a narrow letter like **i** takes less room than **m** on the buttons. In code they each occupy one cell. Let's give the buttons the same spacing as the code.

**A font change can replace the whole generated configuration.** The export can include unrelated settings and a [[settings#private|readable lock passphrase]]. Inspect the file in private. For a rehearsal use a [[inside-generix#practice|practice desktop]] or [[settings#preview|preview without requesting a save]].

**Look for “Live changes only.”** If Settings shows that warning after a load error, a font change can be visible now and gone at the next login. [[settings#partial|Check which file failed]] before relying on autosave.

1. Open {app:wm-settings} with {key:open-settings}. For practice use **λ → Applications → Settings Studio** on the [[inside-generix#outer|inner desktop]]. Choose **Settings**. Scroll past **Input & Power** into the alphabetical list. The filter on the other tab searches shortcuts.
2. Find {setting:ui-font-mode}. Note its current value. The row also shows the default and who last wrote the setting. If you're already using `:MONO`, try **SANS** and reverse the steps below.
3. Click **MONO**. Look at the labels in this window. The text should take up different widths. The selected option gains a `<*>` and the summary should read `:MONO (default :SANS, by :SETTINGS-UI)`. A code buffer may look exactly as before.
4. To undo the change, click the option you wrote down. To keep the change, leave the new option selected. Check the file in either case.

**Reset** means “use the declared default.” Here that's `:SANS`. It can differ from your starting choice. There's also a subtle difference between pressing **Reset** and clicking **SANS**. Both can give you the same buttons today. **Reset** records `:DEFAULT` and skips the automatic save for this write. To make a reset last, click **Export config** afterward.

## Check the next login {#save}

Look under `$XDG_CONFIG_HOME/generix/`, normally `~/.config/generix/`. To check a practice run from an outer editor, replace `~` with the full **Temporary home** path printed at launch. Otherwise you'll be looking at your regular profile. Two files share that directory. On startup and desktop reload they run in this order.

1. `config.lisp` holds your own startup Lisp. **Edit config** opens it, creating the file with a package declaration if needed.
2. `settings.lisp` applies saved choices. **Export config** replaces it with the current desktop choices. The interactive desktop also requests this export on ordinary setting changes.

Open `settings.lisp` in a text editor and search for `UI-FONT-MODE`. After selecting **MONO**, expect this form.

```lisp
(setf (setting-value :UI-FONT-MODE :by :config) :MONO)
```

If the file is absent or stale, **Export config** in Settings writes the current desktop state. Confirm the line on disk afterward. Use a fresh read for this check. A buffer opened before the change may still show the old contents.

At the next ordinary login, look for `:MONO` and `by :CONFIG`. That tag names the last writer. It can't tell you whether a button or a Listener command originally selected the value. If you see `:CONFIG` alongside the default value, a saved file can explain that too. It contains even the settings you left alone.

**Upgrading from the single-file desktop?** At `91d4aed`, Settings wrote everything into `~/.config/generix/config.lisp`. That file stays in place and still runs first with the default paths. If you set `XDG_CONFIG_HOME` elsewhere, compare both directories before moving any startup code. A later generated value for the same font wins. Make a private backup before removing obsolete settings or shortcut overrides. See [[bindings#defaults]] for a case where an old override can come back.

Both files are executable Lisp. Review replacements before loading them. An export writes a new file and renames it over `settings.lisp`. It includes settings, activity and layout information when available, and global shortcut changes. Keep hand-written startup forms in `config.lisp`.

## What else did the save include? {#private}

A font edit can also write {setting:lock-passphrase}. Leave it alone for this exercise. If a helper asks to see your configuration, send only the relevant forms after reviewing them. The desktop masks this row even when the value is empty. **A masked value tells you nothing about whether a passphrase is set.**

The stock session lock accepts Return with the default empty value. A configured passphrase is stored as readable Lisp in the generated settings file. Treat this as a convenience inside the session. Keep your login password out of it. The prompt in {file:generix/lisp/session-input.lisp} accepts [[input#character|direct key symbols]] for ASCII, Latin-1 and Unicode text. Your active keyboard layout still has to produce them. Don't experiment with a different passphrase in a session you need.

New exports are created with access for the owner alone and then renamed into place. Older files and backups retain their existing permissions until replaced. Save only after you've resolved any load errors. [[settings#partial|Check for skipped settings]] first.

## After a configuration error {#partial}

Copy both files that exist to a private backup outside the settings directory. Check the filename in the launch log. In this revision, the loader stops at the error **within that file**. If it was the startup file, the loader still tries the generated file. Earlier changes can already be live.

If the failure was in `settings.lisp`, the warning means that automatic writes to it are paused. **Export config** also refuses to replace it. You can still change the desktop. Write down anything you want to keep before restarting. Repair the file from the backup and start a fresh session, or reload after checking that it is safe to run both files again. Check the previously missing values and make sure the warning has cleared.

If the failure was confined to `config.lisp`, a successful load of `settings.lisp` still permits saving to the latter. Repair the skipped startup forms separately. **Edit config** opens the handwritten startup file.

## Keep a filter on one display {#display-lab}

Suppose you like a CRT effect on your main monitor and want sharp text on a headset. In Meta-Run on the headset, run {cmd:bypass-display-here}. The KMS compositor sends that display the original picture. To follow the shared setting again, run {cmd:use-default-display-here}.

Open {app:display-lab} with {cmd:open-display-lab} to see the assignment. The top row selects what you are editing. A monitor starts by following **Default**. Its first edit gives it an independent copy. Changes take effect immediately.

1. Choose **Default** to inspect the shared tuning. To keep it, enter a name such as `Studio CRT` and choose **Save**. Selecting the factory CRT button again would reset the custom tuning.
2. Select the headset by connector and check the model in the status line. Choose **Off (Bypass)**. To reuse this setup on another display, save it as `Headset`.
3. Choose a destination. Click the name beside **Saved** to cycle through presets. A right click cycles backwards. Choose **Apply** to copy the selected settings. Or run {cmd:apply-display-preset-here} on that display and search by name.
4. **Use default** removes only the selected monitor's assignment. Changes to **Default** reach all monitors that follow it. To switch the default filter off and back on while preserving your tuning, run {cmd:toggle-display-emulation} twice.

Each preset includes the filter, quality, tuning, A/B split and GPU pointer highlight. It leaves the resolution, scale, window layout and theme alone. Saving again under an existing name asks for confirmation. Replacing or deleting a preset leaves copies already applied to displays intact. On a backend without per-display filtering the editor offers the shared default.

## Monochrome themes (`:casio-lcd` and `:eink-mono`) {#monochrome}

Two monochrome themes built on the shared `mono-theme` class trade gradients, drop shadows, and translucent shaders for crisp 1px ink rules and flat chrome:

- **`:casio-lcd`** — reflective sage-olive LCD ground with deep charcoal-green ink, 8x8 subtle pixel grid, and inverted focus headers. Used as the default theme for Pure KMS Minimal sessions when no explicit `:active-theme` override is saved.
- **`:eink-mono`** — warm archival e-paper ground with deep carbon ink, 1-bit stipple fills, and inverted focus headers.

Both themes force `:flat-motif` chrome, zero floating/tiled shadows, 1px borders, and flat GPU-UI materials (`:gpu-ui-materials :off`). By default {setting:mono-allow-content-color} is `NIL`, keeping Terminal ANSI palettes and Workbench/Editor wells strictly monochrome ink. Setting `{setting:mono-allow-content-color}` to `T` enables muted syntax and ANSI hues inside content wells while leaving all desktop chrome strictly monochrome.

## Under the hood

### Preview without requesting a save {#preview}

Open the Presentation Listener with {key:open-listener}. Paste each form as a single line, click **Eval** and read the **=>** status at the bottom. Pasting stops at the first line break. First read the current value.

```lisp
(setting-value :ui-font-mode)
```

Starting at `:SANS`, try the following. If you started at `:MONO`, swap the two values in this pair of forms.

```lisp
(let ((generix.settings:*suppress-config-autosave* t)) (setf (setting-value :ui-font-mode :by :listener) :mono))
```

Look at Settings again. Expect the new spacing and `by :LISTENER`. Restore the original value before making any other desktop changes.

```lisp
(let ((generix.settings:*suppress-config-autosave* t)) (setf (setting-value :ui-font-mode :by :listener) :sans))
```

The temporary part is the save suppression. The changed font remains in the live registry after the form returns. Even moving a shortcut in [[bindings]] or renaming an activity can then save that font. The second form restores the appearance and leaves `:LISTENER` as the last writer. If you accidentally saved the preview, select your original choice in Settings and check the file again.

### Check the two saves {#display-files}

The desktop default uses {setting:display-emulation} and the other settings in `settings.lisp`. Named presets and monitor assignments live beside it in `display-lab.sexp`. {file:generix/lisp/display-profiles.lisp} reads the second file as data. A parse or validation failure leaves it untouched. Repair the file and start a new session before saving again.

{file:generix/lisp/display-lab.lisp} matches the selected monitor to the connected outputs before applying a change. A monitor with a unique serial can change ports. When a serial is missing or shared, keep each monitor on the same connector. Selecting a different target after a disconnect avoids applying the old edit to a replacement screen.

### From a radio button to pixels {#observer}

Follow the declaration in {file:generix/lisp/theme.lisp}. Its type is `(member :sans :mono)`. The row builder in {file:generix/lisp/settings.lisp} uses those members as its radio options. The same builder gives a Boolean a toggle and a bounded integer a slider. **Edit source** beside the row leads to the declaration.

Both a click and the Listener write through {sym:setting-value}. The setter in {file:generix/lisp/protocol.lisp} checks the type before changing the value and its writer tag. It then calls registered observers and finally decides whether to request a save. You could add a third keyword to the declaration and get a third button. You'd still have to teach the drawing code what it means.

## System design

### Diagnose three different failures {#diagnose}

- **The row didn't change.** Read the setting in the Listener. A value outside the declared type is rejected before observers run. Check the setting name and its type first.
- **The row changed but the drawing didn't.** Follow {sym:register-setting-observer} into the session handler for `:ui-font-mode` in {file:generix/lisp/session.lisp}. With an active session it switches the canvas font flag, invalidates UI layouts and schedules native windows for repaint. Inspect the `:ui` and `:ui-bold` choices in {file:generix/lisp/canvas.lisp}. Code text can already be monospaced, and a separate Linux application controls its own fonts. An observer error can also leave a changed value in the registry.
- **It looked right until login.** Check the line on disk, then startup warnings. Automatic saves can fail silently. {sym:export-user-config} takes a snapshot of the current settings. At startup {sym:load-user-config} evaluates the saved forms with automatic saving suppressed. A failing form can leave earlier changes in place and skip the rest of its file. The loader still tries the second file and reports failures afterward.

One practical consequence of saving every value is that an old file can hold on to yesterday's defaults after an upgrade. Compare the row's **default** with the current value before assuming a new release ignored your preferences. Reset the individual setting and export if you want the new default to stick.

### Why a font edit can endanger the window gap {#gap}

In `tests/desk-config.lisp` a disposable `settings.lisp` sets the font to mono, signals an error, then sets {setting:window-gap} to 23. After loading, the font is mono and the live gap is 12, the default. Now change the font to sans. Predict what you'll find on disk. The font in the file is **still mono** and the unread **23** is intact. The desktop is deliberately ahead of the file.

Only the loader saw how far it got. It records a failure by destination path. Try spelling that path with an extra `./` in the directory. Both names still designate the same protected file. {sym:config-write-blocked-p} lets {sym:auto-save-user-config} and the explicit exporter check that same record. Reloading only the healthy startup file leaves the other path protected. Remove the failing form and reload the generated file. The gap becomes 23, saving resumes, and the next font change writes a snapshot containing 23.

The temporary file and rename solve a different problem. A rename lets readers see one complete file at a time. The load record protects a complete file from an incomplete view of its contents. A warning confined to the font control would miss saves triggered by [[bindings|a shortcut edit]].

### Who sees the value? {#display}

Trace the masked row back to {sym:setting-display-value}. The setting descriptor still has a real value and a default. Display code asks for a safe representation. That lets Inspector, the command chooser and the Settings row agree. The lock check and the writer still use `setting-value`. A Lisp form you evaluate can do the same.

To check the boundary without exposing a real value, run `make test-settings` in a disposable Generix checkout. Its test substitutes a made-up string, checks labels and inspection results, writes a temporary file and verifies that the original string loads back correctly. A separate agent test withholds the generated file from automatic excerpts. Review an [[agents-at-your-desk|agent handoff]] yourself, especially if you pasted text or included an image.

### What does a rollback restore? {#rollback}

On a LILAC desktop, rolling back a World selects installed desktop code for your next login. Your home files survive. If a saved preference made the interface hard to read, the previous generation can still pick it up. Repair the preference or restore the file separately.

The {cmd:reload-generix} command also reapplies both files after its source check, then reloads trusted plugins. Even without a source fork, that can undo a temporary font experiment or rerun startup code with side effects. Use a read-only query to check the value. Save a full reload for when you want those effects.

## See also

[[bindings#defaults|Why a shortcut comes back]] · [[world#reload|Reload an edited source file]] · [[ownership]]
