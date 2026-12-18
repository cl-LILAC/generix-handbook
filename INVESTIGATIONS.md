# Desktop investigations

[Walk through one repair](examples/DESKTOP.md#chapter-ownership) · [Run the experiments](CONTRIBUTING.md#test-the-claims) · [Find the supporting source](evidence.sexp)

The first five problems below reproduced on [Generix 12362c3](https://github.com/cl-LILAC/generix/tree/12362c3a4d644205f8545a792a157167ae9a9d1d). Testing screenshot delivery exposed a separate error in the pixels being delivered. This edition checks the repairs on [Generix bb92f7f](https://github.com/cl-LILAC/generix/tree/bb92f7fc5d30ae69130832fee57c619232a9b6e3). To revisit an earlier result, use [the original experiments](https://github.com/cl-LILAC/generix-handbook/tree/1a80ba2c550986ace827eaf4ad8629fea804fa5e/tests) with that earlier desktop. Use throwaway files.

## What is safe to write?

### Saving the first 64 KiB as the whole document

Write 65,536 ordinary bytes followed by `TAIL`. The old File Browser gave its preview the file's pathname. Enabling writing and invoking Save replaced all 65,540 bytes with the visible prefix. A test that stopped at the read-only indicator missed the loss.

[File Browser](examples/DESKTOP.md#chapter-files-save) now reads one extra byte to distinguish a file exactly at the limit from a longer one. A partial or lossy preview stays read-only. The editor also asks the Browser to check the original before saving, even if someone clears the read-only flag from Lisp. [The chapter test](tests/desk-objects.lisp) forces that route and checks the tail. [The Browser tests](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/tests/test-file-browser-v2.lisp) also exercise decoding, the exact boundary and a change on disk.

**Limit.** A comparison catches changes visible at the time of the check. Another writer can still race the replacement. Treat a refusal as a reason to preserve your edits separately and read the file again.

### Saving defaults over unread settings

Put an error in `settings.lisp` before the form setting the window gap to 23. Startup leaves 12 live. The old desktop exported that value over the unread 23 when you changed the font. The control that saved the file had no way to know how much of it the loader had seen.

[The settings loader](examples/DESKTOP.md#chapter-settings-partial) remembers which file failed. Edits still take effect. Automatic writes pause and explicit export to that destination is refused. [The two-file experiment](tests/desk-config.lisp) reloads only `config.lisp` first. That leaves the protection in place. Repair and successfully reload the generated file and the gap becomes 23. Then an unrelated font edit can save it. [Settings tests](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/tests/test-settings.lisp) cover rebinding, an alternative spelling of the same file, the warning and export to a separate recovery file.

**Limit.** Successfully evaluated forms can already have changed the desktop before a later form failed. Make a copy before repairing the file. Reloading can reapply earlier forms.

### Deleting every event with a matching UID

[The calendar experiment](tests/desk-calendar.lisp) puts a repeating meeting on February 29 and March 1, and a copy with the same UID in a second calendar. The old delete operation removed both entries. Selecting one day had provided the program with more information than the write operation kept.

[Skip once](examples/DESKTOP.md#chapter-calendar-skip) carries the source file, UID and original occurrence start to the backend. It adds an exception to the series. **Delete series** requires a separate request. Try deleting the series using the March 1 selection made before the skip. The backend refuses the stale request. Fetch a fresh row and the delete affects just that calendar. [Calendar tests](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/tests/test-calendar.lisp) also check all-day spans, local and UTC times, imported properties and ambiguous identifiers. Rules with unsupported constraints such as `BYMONTHDAY` or ordinal `BYDAY` remain protected from deletion.

**Limit.** This is a local calendar with a subset of recurrence rules. Preserve the original of an unfamiliar import. An existing [daily note](examples/DESKTOP.md#chapter-calendar-note) remains your document even after the agenda changes.

## What did an action actually accomplish?

### Returning a window that the user cannot see

Open Calendar in DEV, pick a different date, switch to WEB and run `>open-calendar`. On the older desktop the result was the very same Calendar object, with the right date, hidden on DEV. The window chooser knew how to follow it. The command did less.

[Three routes](examples/DESKTOP.md#chapter-ownership-routes) now use a session operation, `reveal-window`. The application decides which object to reuse. The session verifies the live window, follows it to its Activity or brings it here when requested, raises it and focuses it. [The workspace test](tests/workspace.lisp) checks identity, date, visibility and focus together. [Session tests](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/tests/test-wave-k1.lisp) exercise a second output, a floating target and a stale reference.

**Try next.** Open Handbook, switch Activity and invoke its command again. Compare this with **Workbench → Docs → Handbook**. How many independent reading positions should those actions produce?

### Reporting a clipboard copy that failed

[The rejecting clipboard](tests/desk-windows.lisp) accepts a call with a valid PNG signature and returns −1. The old overlay showed **Copied**. Encoding had succeeded. Delivery had failed.

[The overlay and Image Studio](examples/DESKTOP.md#chapter-screenshots) now keep the encoded bytes and separately check whether the clipboard accepted the full length. A failed transfer leaves the picture available to save or retry. [Overlay tests](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/tests/test-screenshot-overlay.lisp) exercise rejection, a short write and retry. For the positive case a separate Wayland client read a 169,610-byte image with `wl-paste -n --type image/png` in a private headless session. Its bytes matched the encoded PNG.

**Try two saves.** The overlay and Studio used timestamped names precise only to the second. Repeating a save could replace the first image. Both now open a new file exclusively and add a numeric suffix on collision. The [chapter test](tests/desk-windows.lisp) follows a rejected copy with two saves and decodes both files. Explicit Lisp paths still allow replacement.

**Limit.** Acceptance says what the compositor took. It cannot promise which format the next application's Paste command will request.

### Copying the wrong output successfully

Move a window to an output left of the primary one. Then try a 2× output. In the first experiment the old direct capture showed the primary monitor. In the second, Image Studio produced a one-pixel sliver. A successful clipboard check would have passed both.

[Readback](examples/DESKTOP.md#chapter-screenshots-readback) now starts at the selected physical output, orients its pixels and converts the logical rectangle relative to that output into pixel bounds. [The two-output test](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/tests/test-multimon.lisp) compares actual image content. In a headless run all eight rotations and reflections of the same window produced identical upright captures.

**Limit.** These are software-rendered wlroots outputs. Physical scanout, GPU-specific paths and a window spanning displays with different scales merit separate checks.

## Where else does this distinction matter?

In [Save World](examples/DESKTOP.md#chapter-world-handoff), Workbench can see unsaved documents. The client can check the frozen parent against its expected digest. The service can identify the user and the selected generation. Each knows a different fact about the proposed save.

Take the [two-window CHROMA Studio experiment](examples/CHROMA.md#chapter-studio-design) next. If two editors could write to the same machine, which object could tell you which build it loaded? Which operation has to check that fact again? The extra byte in File Browser is a small example of the same design problem.
