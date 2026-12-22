---
id: files
title: "Which file will the Browser send?"
label: "File Browser"
precis: "Find source, copy a batch and predict what Splice will put in the Listener."
type: task
reader: both
status: draft
part: desktop
order: 90
covers:
  - cmd:open-in-gbc-studio
  - sym:open-rom-entry
  - cmd:view-fs-image
  - presentation:fs-image-file
  - cmd:edit-source
  - cmd:edit-lisp-file
  - presentation:fs-text-file
  - presentation:fs-lisp-file
  - cmd:shell-at-directory
  - cmd:browse-directory
  - presentation:fs-directory
  - presentation:fs-entry
  - app:file-browser
  - cmd:open-file-browser
  - cmd:splice-pathname
  - cmd:insert-workbench-pathname
  - sym:compile-file-filter
  - sym:splice-selected-or-marked
  - sym:intern-fs-entry
  - sym:preview-file-text
  - sym:build-embedded-editor-preview
  - sym:check-preview-save
  - sym:buffer-save
  - file:generix/lisp/editor-view.lisp
  - file:generix/apps/file-browser/file-browser.lisp
  - file:generix/apps/file-browser/fs-ops.lisp
verified: "2026-12-22 generix@25f803f"
---

# Which file will the Browser send?

You mark one file, then click another to read it. **Copy** takes the marked file. **Splice** takes the one you're reading. Add a second mark and **Splice** changes its mind. Here's how to tell what will happen before you send anything.

## Find a source file

Press {key:open-meta-run}, type `Browser` and choose {app:file-browser}. Pick a folder under **Places & Bookmarks**. Click a directory in the tree to enter it, or select one in the center and press Return. **Up** goes to the parent. **<** retraces your visits. Try the Handbook's `tests` folder if you have the checkout.

Choose **List** and click **Size** to sort. Click the same heading again to reverse the order. **Dots ON** includes hidden names. Press `/` with the list focused and enter part of a filename in **Filter**. Matching ignores case. For nonempty Lisp sources, replace the search text with this expression.

```lisp
(and lisp-p (> size 0))
```

Press Return in **Filter** to transfer focus to a result. Click the row you want. The preview shows its size and permissions. Click **Inspect** to see the full path, UID and GID. For a directory, **Shell** opens the presentation Shell there. With a file selected it uses the Browser's current directory.

The row represents an {presentation:fs-entry}. Select an {presentation:fs-directory} and try **Browse directory** in the preview. You stay in this window. Go back, select it again and click **Inspect**. The Inspector offers the same label, but its {cmd:browse-directory} opens another Browser. **Open in Shell** runs {cmd:shell-at-directory} on the directory itself.

**Edit Inline** is available for a complete UTF-8 text preview up to 65,536 bytes. If you see a read-only warning, open the full document instead. An {presentation:fs-lisp-file} is a kind of {presentation:fs-text-file} with an extra action. Choose **Edit source** and {cmd:edit-lisp-file} passes the path to {cmd:edit-source}. Return on a selected text file in the listing opens the editor too. Check the encoding before writing a file with invalid UTF-8. **Stay on that row until you've saved.** Choosing another file can throw away the inline editor without a prompt. If a save fails because the file changed, copy your edits into a separate scratch buffer and [[editor|save them under a new name there]] before you filter or navigate. The inline editor won't let you save to a second path. Reopen the original to compare.

When you select several entries in the same folder, look for a single expandable group in the [[presentations#shelf|Object Shelf]]. Open a file, inspect it or use **Copy Path** to give that file its own row. Browsing the Shelf leaves your history in place.

## Open the same image two ways {#image}

Select a PNG you [[screenshots#annotate|saved from Screenshot Studio]]. **Inspect** in the preview header shows the {presentation:fs-image-file}. Check its path and size. Press Return on the row or choose **Pop Out** in the embedded viewer to open the file in a separate viewer. You can also pass the entry to {cmd:view-fs-image}. Try [[pixels#tip|zooming in]] and **Inspect** in the new viewer. Now you can check the dimensions and decoded pixel storage. A small PNG can occupy far more memory than its size on disk.

For [[diffusion-studio#repeat|an img2img source]], use **Send to Diffusion** on the file. Opening Studio can contact the configured renderer. Use an image and endpoint you trust.

## Check the destination before opening a cartridge {#game}

**Save your work in CHROMA Studio first.** Return on a supported game file or **CHROMA Studio** in the preview can replace the current game in an existing Studio window, even on a different Activity. There is no confirmation step. With several windows open, check [[studio-extension#active|which one is active]]. To inspect the file without loading it, stay in the preview.

Try a prediction. You rolled the active Studio window up to its title strip before coming back to the Browser. Will opening a different game replace it behind that strip?

Follow {cmd:open-in-gbc-studio} into {sym:open-rom-entry}. The desktop route checks the session's native window list. With no live target there it can launch a fresh Studio. With a live but shaded target it leaves the game alone. Unshade that window first. A window that vanishes **during** the switch also cancels the load. The Activity may already have changed. Compare the [[ownership#handoff|image handoff]], where selecting the source still leaves a separate render button.

## Copy a pair of files

1. Click the first file and press `m`. Check for `[*]` before its name in List view. Mark a second file the same way. The badge should read **2 marked**. A filter can hide a mark. Clear it and check both names.
2. Choose **Copy**. Enter the destination folder in the same window. The marks clear but the Browser remembers the files.
3. Choose **Paste** and check the resulting names. If `notes.txt` already exists the Browser tries `notes-copy1.txt`, then higher numbers. If a batch fails halfway, check the destination before retrying. A retry can create duplicates.

For the full path as text use **Copy Path** on the selected file. To unmark everything, click a row and press uppercase `U`. Clear marks before **Delete** unless you mean to delete the marked set. Confirmed deletion is permanent and includes the contents of selected directories.

## Splice a path into Lisp {#splice}

Open the Listener with {key:open-listener} and leave its input empty. In a fresh Browser window choose two files in one directory, A and B.

1. Select A and mark it with `m`. Select B without marking it. Press **Splice**. A form such as `(%obj 1)` appears in the Listener. Check the input contains only that form, then press Return in the field. The pathname ends in **B**.
2. Back in the Browser, mark B too. Press **Splice**. Evaluate the new form on its own. This time expect a list of two pathnames in the order you marked them, A then B. Sorting the listing doesn't change that order.
3. Leave both marks in place. Middle-click A's name in the list. Evaluate the new form. You get **A** alone. Finish by clearing the marks.

To reuse the pair, substitute the number from step 2 below. `mapcar` applies `file-namestring` to each pathname. You should get the two filenames without directories. The [[presentations#splice|Listener's object table]] keeps the list available after the Browser's marks have gone.

```lisp
(mapcar #'file-namestring (%obj 2))
```

**Where did my pathname go?** With a live Workbench and no live Listener, a single path goes straight into the Workbench code buffer at its insertion point. Look for a readable pathname literal such as `#P"/tmp/notes.txt"`. This edits the buffer even if you were working in another window. Remove the inserted text before saving or evaluating that buffer. Open the Listener first whenever you want to avoid that edit. A batch of two or more always asks for the Listener, opening it if necessary.

## Under the hood

### Follow the entries through a filter

In {file:generix/apps/file-browser/fs-ops.lisp}, {sym:intern-fs-entry} calls `lstat`. A symlink named `plan.lisp` can therefore show up as a link even when its target is Lisp source. The Browser reuses a retained object for the same absolute path and entry class, updating its stat information. That is how a mark can follow an entry through a refresh. Replacing a file with another of the same class at the same path can also leave you looking at the same Lisp object.

{sym:compile-file-filter} turns the query into a function of an entry and its mark. A leading parenthesis selects a small expression language. Try `(and marked-p)` to see marked entries, with **Dots ON** to include hidden ones. Reading disables reader evaluation. The Browser interprets only the fields and operations in `eval-file-expr`. An unfinished expression like `(and lisp-p` admits everything while you type. A complete expression using an unknown operation can exclude everything. Clearing the field resets both cases.

In {file:generix/apps/file-browser/file-browser.lisp}, `filter-entries` clears a selection that disappears from the results but retains marks. Mark only A, select B and filter B out. With no selection, **Splice** does nothing. **Copy** still has A.

### Follow a middle click {#routing}

Look for the `:around` method on `file-presentation-view`. The widget under the pointer and its parents get a chance to handle a button in {file:generix/lisp/ui-core.lisp}. For a middle press, button 274, the Browser checks the object at the hit position. If it's a filesystem entry, it invokes {cmd:splice-pathname} on that entry and reports the event handled. That's why the ordinary desktop fallback doesn't splice the whole file object.

The toolbar and `s` take another route. Read {sym:splice-selected-or-marked} next to `action-targets`. Copy and Delete use any marks in preference to the selection. Splice tests whether the reversed list of marks has **more than one** member. Only then does it map `entry-path` over that list and pass the result to the Listener in one call. Otherwise it needs a selection and invokes the single pathname command.

That command checks the session's Workbench and Listener windows with {sym:native-window-live-p}. The check in {file:generix/lisp/windows.lisp} includes the link from the active surface back to its window. An old window can still exist in Lisp after another window has taken its surface slot. In the Workbench case {cmd:insert-workbench-pathname} prints the pathname readably, inserts the text and calls `edited`. In the Listener case {sym:listener-app-splice-object} stores the pathname itself.

## System design

### Which rule belongs where?

Suppose one mark should take priority for Splice too. Change how the toolbar and `s` choose entries. You could reuse `action-targets`, send a single result through the existing pathname command and keep the list behavior for larger batches. Check what happens with one hidden mark and no selection. Leave middle-click tied to the object under the pointer. These are Browser decisions. A change to the desktop's default splice action would also affect [[presentations#command|command buttons]] while missing the file widget that handled the event first.

The toolbar hint promises the Listener. One option is to request that destination explicitly. Another is to offer two named actions and identify the buffer a text insertion will modify. Test both choices with the Listener and Workbench open together, with each alone and with neither. `tests/desk-objects.lisp` exercises the existing selection rules and catches dispatch to the Workbench at its command boundary.

### When can a preview become an editor? {#save}

Imagine a file of exactly 65,536 bytes and another with four more letters at the end. Both previews fill the available space. How could a toolbar tell them apart? {sym:preview-file-text} reads one extra byte. It also encodes the decoded text back to UTF-8 and compares the bytes. The second return value distinguishes `:complete`, `:truncated` and `:lossy`. Only the first gets edit controls.

Try a second route. In `tests/desk-objects.lisp` a throwaway file has `TAIL` after 65,536 bytes. The test deliberately clears the read-only flag in {file:generix/lisp/editor-view.lisp|the view} and tries `:w`. The editor reports a failed save. All 65,540 bytes survive. Why? The Browser also gave the buffer a function to call before writing. {sym:buffer-save} runs {sym:check-preview-save} for the toolbar, keyboard and Lisp callers alike.

Changing the selection discards the preview pane's editor. A save check runs only when something asks to save. It can't protect the text of a discarded pane. The check refuses an alternate filename and can reject an incomplete preview immediately. For a complete one it rereads the destination and compares it with the **last saved text**. A same-size edit by another process is enough to stop the save. The comparison catches changes already present when the check runs. Another writer could still race the subsequent write. Compare [[ownership#identity|the evidence Calendar needs before a deletion]].

## See also

[[presentations]] · [[live-lisp]] · [[ownership]]
