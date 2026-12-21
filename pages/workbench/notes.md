---
id: notes
title: "What will Save do to this note?"
label: "Notes and sync"
precis: "Trace a local page and a Switchyard draft from the same editor to different stores."
type: concept
reader: both
status: draft
part: workbench
order: 40
covers:
  - mode:notes
  - file:generix/apps/workbench/workbench.lisp
  - file:generix/apps/workbench/workbench-notes.lisp
  - file:generix/lisp/editor.lisp
  - sym:generix.workbench:page
  - sym:page-id
  - sym:page-revision
  - cmd:open-workbench-notes
verified: "2026-12-18 generix@83b63cc"
---

# What will Save do to this note?

You have two copies of a checklist with the same title. Look above the text. A name ending in `.md` identifies a local SilverBullet page. **Switchyard note** identifies a remote note. This distinction matters before the first keystroke. Remote edits can be sent automatically. Local page writes need an explicit save and may then be synchronised by another program.

Opening Notes can resume queued writes from a previous session. Use a clean practice profile if you have outstanding work. In this edition ordinary save, automatic retry and **SYNC NOW** leave conflicts for you to resolve one at a time. If your build says **SYNC NOW keeps your copy**, that earlier version can overwrite other edits. Preserve both copies before using it.

## Find a page without publishing anything {#pages}

Press `Ctrl+3` to select {mode:notes}. From elsewhere on the desktop, {cmd:open-workbench-notes} brings Workbench forward and selects the same mode. If the sidebar is hidden use **PAGES** or `Alt+P`. The local inventory can arrive while the header still says **Reading Switchyard**. Click a section or folder to fold or expand it. Type part of a title or identifier in **Find**. The list goes flat and matches letters in order, ignoring case and gaps. It doesn't search the body.

In the [[inside-generix#practice|practice desktop]], look under **SilverBullet** for **Practice index**. Check for `Index.md` above the page. In this profile the remote list stays empty and publication is disabled. On the link try `Ctrl+click` or place the cursor inside and press `Alt+.`. For this link Workbench looks for a local page whose ID is `Lab/Run`, corresponding to `Lab/Run.md`.

```text
[[Lab/Run#checks|Run the checks]]
```

The first vertical bar or hash sign ends the ID. Expect the page, with no jump to the heading. Check case and folder names when a link fails. The text shown in the sidebar can come from a heading bearing no resemblance to the ID.

In the practice window, clear Find so you can see new entries. Now press **NEW NOTE**. Look for the draft marker and **Switchyard note**. The heading Workbench supplies doesn't itself send a creation request. Switch back to the local page without typing. Even typing and undoing can count as editing, so leave a draft untouched unless you're ready to send it. On a connected desktop, **COPY TO SWITCHYARD** on a local page sends the current buffer contents as a new note, including any unsaved edits.

## Toggle a task on a disposable page {#task}

To try the edit, choose a disposable local page from SilverBullet, check its filename and enter a line like this one. In the practice notebook, **Practice run** already has the line. Leave all remote drafts untouched.

```text
- [ ] Check the input file
```

Click anywhere on the line. `Ctrl+Enter` changes the space to `x`. Press it again to restore the text. It's an edit both times. In Notes the same key that runs Lisp in [[editor|Editor]] operates on a Markdown task. Recheck the filename and save only if you're ready to write the local page. The **Synced** header summarises the remote queue and can appear while local edits remain unsaved.

If a local page changed on disk, an ordinary save can refuse to overwrite it. Preserve your buffer text separately. Read the disk copy outside Workbench and compare before replacing anything. Reopening a path can return a buffer you already have. The suggested force operation bypasses a safeguard.

## Recover a remote edit {#conflict}

1. Check the individual row. **queued** means a retry is pending. **conflict** pauses automatic retry for that entry. Another note being sent can temporarily take precedence on the header.
2. Click **REVIEW REMOTE** on the conflicted page. Keep that page selected and Notes primary until the reply arrives. If you switch away, a late reply can be discarded. Return to the page and repeat the review. Workbench opens the current remote text in a separate Editor buffer. Check its title. The remote snapshot has no file, and edits to it stay separate. If fetching failed, return to the page and try again later.
3. Return to Notes with `Ctrl+3`. Your original text should still be there. Bring across any changes you want to keep. For a longer comparison you can [[workbench#split|put the two views side by side]].
4. **KEEP MINE** asks Switchyard to replace the revision you reviewed with the text in **Notes**. If someone else has saved in between, you're back at review. If you don't want to replace the remote note, leave the conflict paused. Closing and reopening can bring your draft back. There is no automatic three-way merge here.

An interrupted creation has no known server ID. Check whether the draft already reached the server before choosing **RETRY CREATE**. Retrying can create a duplicate.

## Under the hood

### One widget and two kinds of ownership {#local}

Follow {sym:generix.workbench:page|page} to the three lines that define a notebook entry. Look for `id` and `revision` in the last line. Where are the functions that read them? Common Lisp's `defstruct` makes those functions for you. By default, the name of each reader joins the structure name to the slot name with a hyphen. Try predicting the name of the reader for `title`, then check the next form. That's why the next two reader links take you back to the same structure.

In {file:generix/apps/workbench/workbench-notes.lisp}, `scan-pages` walks the notebook under `*notes-dir*`. It skips symlinks, names beginning with a dot or underscore and files without the lowercase `md` extension. The first `# ` heading in the first hundred lines supplies the title, falling back to the filename stem. The local {sym:page-id} is the relative name without the extension.

`visit-note` can reuse the same file buffer as Editor. `edit-note` associates that exact buffer with a page in the notebook's table. The `save-document` around method uses the association to select a store. For a local page, `atomic-note-save` checks the path and compares a saved version with the file before renaming a temporary replacement. That version includes the original text. Even a same-size rewrite in the same timestamp tick can be detected.

For a remote note the editor revision counts local changes. {sym:page-revision} comes from the provider. The entry also holds the remote revision on which the edit is based. Seeing a newer revision in the list doesn't make it safe to publish over it.

### Watch the clocks {#clock}

With default timings, an edit at second zero is due at second ten. Edit again at second eight and the deadline moves to second eighteen. Keep typing every eight seconds and the first unsent edit still sets a ten-minute ceiling. These are scheduling deadlines. A busy worker, network failures and conflicts affect when anything reaches the server.

`note-edited` journals the text under `~/.local/state/generix/notes-outbox/`. Treat that directory as private. If the journal write fails, keep a separate copy. The disk cache under `generix/switchyard-notes/` in the XDG cache directory serves a different purpose. Cached content is accepted only for the requested ID and revision.

`publish-entry` captures text and revision together. A worker sends the request. `sync-notes` consumes replies on the UI thread. If you kept typing during the request, `finish-publish` acknowledges only the revision that actually went out and keeps the later edit pending. Normal close can attempt publication and waits for a bounded interval. On opening, `replay-note` restores pending edits and pauses interrupted creations and conflicts for an explicit decision.

## System design

### The reply you didn't get

Imagine you submit text B against server revision 7. The request reports an error. Did the write fail, or did the answer get lost? Look at `run-note-job`. For a known note ID it tries reading back. Finding B lets it accept the remote revision. Finding different text at a different revision produces a conflict. Other failures can be queued for retry. Even the words in an error message can influence this decision through `conflict-message-p`.

Give the remote text a number. The editor read 7, somebody else wrote 8 and our attempt against 7 failed. `sync-entry-now` skips this entry, even when asked to sync the whole notebook. `resolve-current-note` requests a read. `show-note-review` puts the returned text in Editor and associates 8 with the **original** entry. Keep Mine sends our current Notes buffer with 8 as the expected revision. A server already at 9 can still refuse it. Closing the notebook forgets the permission to replace 8.

A useful test records **every** call to the provider. Save and bulk sync must produce zero writes for the conflicted ID. Review produces a read. The first subsequent write for that ID must carry 8. Checking the final contents alone would miss an unconditional overwrite that happened to win the race.
