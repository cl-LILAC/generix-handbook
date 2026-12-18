# Desktop investigations

[Read the walkthrough](examples/DESKTOP.md#chapter-ownership) · [Run the checks](CONTRIBUTING.md) · [See the source ranges](evidence.sexp)

These observations describe [Generix 12362c3](https://github.com/cl-LILAC/generix/tree/12362c3a4d644205f8545a792a157167ae9a9d1d). The changes below are recommendations. Reproduce a finding on the intended branch before changing the desktop. Some tests deliberately document a failure of the current implementation. When a repair lands, change the expectation and retire the corresponding warning together.

## First protect writes

### File Browser can overwrite a file with its preview

**Observed.** [The test](tests/desk-objects.lisp) writes 65,536 ordinary bytes followed by `TAIL`. It asks File Browser for its embedded editor, invokes the write command while read-only, then enables writing and invokes it again. The first write leaves all 65,540 bytes. The second leaves 65,536. The test exercises the Browser's buffer and the editor's write command with the status and sound callbacks detached.

**Where to look.** [The preview](examples/DESKTOP.md#chapter-files-save) retains the pathname of the original file. The editor knows whether the view permits writing. Neither fact establishes that the text is complete. The source-file protections added with Save World don't establish that for an ordinary document either.

**A repair to test.** Keep a bounded or lossy preview read-only. Opening an editable document should read a complete, decodable version and check that the file still matches the selection. Exercise every route into Save, including the editor command. Test sizes just below, at and above the boundary, broken UTF-8, a character split across the boundary and an external edit after preview. Check the bytes on disk after each step.

### A later edit can erase the unread part of settings

**Observed.** [The two-file test](tests/desk-config.lisp) uses a private configuration directory. An error in `config.lisp` stops the rest of that file, but the loader still tries `settings.lisp`. When an error occurs inside `settings.lisp` before a gap of 23, the default 12 remains live. An unrelated font edit saves 12 over the unread 23. Handwritten startup Lisp remains intact.

**Where to look.** [The save path](examples/DESKTOP.md#chapter-settings-gap) writes a snapshot. Its input is a registry that can be only partly initialized. Several controls can trigger the same export. The error caught at startup has information those controls lack.

**A repair to test.** Track failure by file, surface the skipped changes and protect the generated file from automatic replacement until recovery. Check an invalid first form, a failing middle form and a malformed final form. Try a shortcut edit as well as a setting change. Verify the original bytes survive until an explicit decision. An unrelated missing plugin and a failed settings load need different recovery actions.

### Deleting a calendar occurrence can delete a series and its copies

**Observed.** [Two disposable calendars](tests/desk-calendar.lisp) contain the same event UID. One event recurs over leap day and March 1. A single backend deletion removes matching entries in both files. A separate event survives. The test re-reads the files. An existing daily note also retains its original agenda after calendar changes, which follows its [document creation policy](examples/DESKTOP.md#chapter-calendar-note).

**Decision.** Decide what the user selected before changing the confirmation text. A copy in a different calendar, a recurring series and one occurrence need distinguishable operations. Carry the requested scope through the [calendar protocol](examples/DESKTOP.md#chapter-ownership-identity). Exercise imported data with fields outside the local writer's supported subset. Until then use copies for experiments.

## Then simplify shared behavior

### Opening an existing window can leave it invisible

**Observed.** [The compositor test](tests/workspace.lisp) opens Calendar on DEV, selects another date, switches to WEB and invokes the open command. The result is the original object and WEB is still active. Its surface is absent from the visible set. Choosing the window in Meta-Run returns to DEV. The Listener shortcut follows its own window automatically.

**Decision.** Which commands promise to reveal their target? For those that do, give the session one operation for following a window and an explicit alternative for moving it here. Compare [the three implementations](examples/DESKTOP.md#chapter-ownership-routes). Keep selecting a date, selecting a buffer and closing a tool in the owning application. A general focus change can affect more callers than the openers.

**Check next.** Repeat with a floating window and a second output. Close and reopen the target between lookup and action. [The surface table test](tests/desk-windows.lisp) shows how a live entry can be reused for an entirely different window.

### A copied flag can survive a failed write

**Observed.** A [test clipboard](tests/desk-windows.lisp) validates the PNG signature and returns −1, the rejection code used by the wlroots implementation for oversized data. The overlay sets its copied flag. The Image Studio helper returns its encoded bytes. A valid PNG is useful for saving even if the clipboard didn't accept it.

**A repair to test.** Preserve the encoded data and return delivery status separately from a shared copy operation. Check initial capture, the Copy button and direct capture. Test reading the result in a separate clipboard client. The [second-output and scaling concern](examples/DESKTOP.md#chapter-screenshots-readback) comes from tracing the code. It still needs a multi-output test with recognizable pixels.

## Keep distinct responsibilities visible

[Save World](examples/DESKTOP.md#chapter-world-handoff) is a useful counterexample to merging similar checks. Workbench can see unsaved documents. The client can check the frozen parent against the expected digest. The service can identify the user and the selected generation. The tests build a child from files and verify the parent independently. A boot and login test would add evidence about starting that child as a desktop.

For a second example, compare [the two-window CHROMA Studio experiment](examples/CHROMA.md#chapter-studio-design) with [File Browser](examples/DESKTOP.md#chapter-files-save). Both writers can reach a destination. One lacks a reliable association between a machine and its loaded build. The other lacks evidence that its input is complete. In each case, identify where that information was available and pass it to the writer. A more specific button label alone can't restore it.
