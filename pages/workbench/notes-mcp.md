---
id: notes-mcp
title: "Which Lamp did the agent change?"
label: "Notes over MCP"
precis: "Pick a local page by path, check a replacement and catch a stale writer."
type: task
reader: both
status: draft
part: workbench
order: 45
covers:
  - mcp:wb_open_file
  - file:generix/tests/test-workbench-mcp.lisp
  - mcp:wb_list_notes
  - mcp:wb_read_note
  - mcp:wb_write_note
  - sym:handle-workbench-mcp-json-line
  - sym:%tool-wb-write-note
  - sym:atomic-note-save
  - file:generix/apps/workbench/workbench-mcp.lisp
verified: "2026-12-18 generix@cc259c1"
---

# Which Lamp did the agent change?

The lamp on the bench has survived a second test. You want an agent to change `Count 1` to `Count 2` in the log. An old lamp has its own log in the archive. Both pages start with `# Lamp`. How much authority would you give the agent on the strength of that heading?

Work through the exchange below as a transcript. The Handbook test replays it in a disposable notebook. In a real session even the first response can disclose private page names and paths to the client. A write can change a file with no Workbench window open. Keep the example out of your everyday notebook.

## Set a stopping point {#choose}

Give the agent the first part of the job in words.

> List notes matching Lamp. Show me only local IDs and titles. Wait for me to choose a page before reading any body. Don't write anything.

An MCP client can ask {mcp:wb_list_notes} with this single JSON-RPC line. The outer `id` pairs a reply with a request. Later you'll see a second `id` inside `arguments` that names a page.

```json
{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"wb_list_notes","arguments":{"query":"lamp"}}}
```

Look in `result.structuredContent`. Check `notes_dir` against the intended notebook on the server. In the exercise `count` is 2 and the two rows in `notes` differ in exactly the columns you need.

```text
kind   title   id             path relative to the notebook
local  Lamp    Archive/Run    Archive/Run.md
local  Lamp    Bench/Run      Bench/Run.md
```

Each actual `path` includes the root. A live Workbench may also supply cached Switchyard pages and other sources. Keep the **kind** with the ID. A remote row can have the same ID as a local file. Both the read and write tools here target local pages exclusively. For a remote change use [[notes#conflict|Notes and its review controls]].

Try to predict the result of this impatient request to {mcp:wb_read_note}.

```json
{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"wb_read_note","arguments":{"id":"Lamp"}}}
```

The reply has `error.code` equal to `-32602`. Its message calls the name ambiguous and points back to `wb_list_notes`. Older versions returned the first match, which here would have been the retired lamp. In either version, choose the path before asking for text.

## Verify the whole replacement {#replace}

Authorize a read of the bench log. The returned `kind`, `id` and `path` should agree with your choice. Stop on any discrepancy, including a change in case. For instance, reading `bench/run` can find `Bench/Run` while writing `bench/run` can create a second file on a case-sensitive filesystem.

```json
{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"wb_read_note","arguments":{"id":"Bench/Run"}}}
```

Here is the complete `content`, including a newline after the last line.

```text
# Lamp
Count 1
Keep λ
```

If you have edits open, settle them with the person or program holding the buffer first. Read again after saving. Keep the original text and ask for a preview with that one digit changed. Only after reviewing it, authorize one call to {mcp:wb_write_note} with the literal relative filename or its ID. It replaces the **entire** page. Sending only the changed line discards both the heading and the reminder.

```json
{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"wb_write_note","arguments":{"id":"Bench/Run","content":"# Lamp\nCount 2\nKeep λ\n"}}}
```

Check for a top-level `error` first, then for `result.isError` set to true. Either calls for investigation. On success, check `structuredContent.ok`, the returned ID and the full path. The receipt says `bytes` is 23. There are 22 characters including newlines and the lambda takes two bytes in UTF-8. Even a perfectly matching byte count proves little here. The old page was also 23 bytes. Read the exact path again with a fresh request number and compare the entire body.

## When the title starts working again {#repair}

Suppose someone tries to fix the ambiguous read by writing the ID `Lamp` with the heading `# Hold`. In the exercise this creates a third file, `Lamp.md`. A subsequent read of `Lamp` succeeds and returns the heading **Hold**. The literal path now wins. Listing `lamp` finds all three because the filter checks IDs as well as titles.

Stop further writes. List again, keep the paths, then read the affected local pages individually with permission. Compare them with your saved originals. If the extra page is new, preserve anything useful and move it out of the notebook with your file manager after checking for open edits. If it already existed, you may need an earlier copy from backup or version history. These three tools offer no undo. A timeout also warrants a read before any retry. The disk change can precede a lost reply.

## Under the hood

### Follow the writer {#dispatch}

From a configured Handbook checkout, replay the experiment with the Workbench tests.

```sh
make workbench-test
```

The test in `tests/notes-mcp.lisp` sends those four literal lines through {sym:handle-workbench-mcp-json-line} in a private process. It binds the notebook directory to a fresh temporary directory, with no server, session or live application. {mcp:wb_status} reports `no_workbench` there. All three local note operations still work. Look for `Notes MCP checked duplicate titles, mixed sources, literal writes and stale saves.`

Start in {file:generix/apps/workbench/workbench-mcp.lisp}. Look for the entry pairing the string `wb_write_note` with {sym:%tool-wb-write-note}. This handler receives a parsed arguments object. It has enough information to construct the destination from `*notes-dir*` and `id` alone. The application only comes in for a best-effort refresh of the local page list after writing. An open editor can still show an older buffer.

Follow the other two entries to see where spelling matters.

- {sym:%tool-wb-list-notes} starts with {sym:scan-pages}. {sym:markdown-title} takes the first line beginning with `# ` within the first hundred lines, falling back to the filename stem. The filter looks for a contiguous substring ignoring case. Searching for `Count` returns zero in the exercise. Compare the gap-tolerant [[notes#pages|sidebar Find]].
- In a live Notes model the list can add cached rows and call registered sources. It removes duplicates by kind and ID, using the title when the ID is absent. The test installs one synthetic cached row alongside its local namesake. Both survive. Reading that ID still returns local text.
- {sym:%tool-wb-read-note} tries the literal relative path first. Fallback requires a unique case-insensitive ID match or, failing a match there, a unique case-insensitive title. The writer skips fallback entirely. Both accept an optional final `.md`.

Try a second puzzle with two real filenames, `Run.2.md` and `Run.2.md.md`. Which IDs should the list return? The Notes sidebar can use the stems `Run.2` and `Run.2.md` internally. Passing those strings to the MCP writer would send both writes to the first file. So the MCP list returns `Run.2` and `Run.2.md.md`. Copy the ID exactly, including any repeated suffix. Preserve leading spaces too. A file called ` Plan.md` can live next to `Plan.md`.

There is another subtlety in that first period. In Lisp, printing a pathname with no type can escape a period in its name with a backslash. Workbench rejects backslashes in local IDs. To keep the ID usable, the scanner takes the relative pathname beneath the notebook root and converts its stem with `sb-ext:native-namestring`. The reverse trip uses `sb-ext:parse-native-namestring` so a bracket in a filename stays literal even while checking each directory for symbolic links.

Try following `Bench [1]/Run?.*.md` from a list to an open buffer in {file:generix/tests/test-workbench-mcp.lisp}. The same `path` goes into {mcp:wb_open_file} and comes back as an ordinary filename. The asterisk is a character on disk. Older Workbench replies used Lisp escapes. When both spellings could name different files the opener refuses to guess. Once it's open, the [[workbench-tools#open-call|retained copy]] might have edits you haven't seen on disk.

### Give two writers the same starting text {#stale}

Compare two saves in the test. Record the first text and file status using {sym:file-version}. The version includes the complete original text alongside device, inode, modification time and size. Use the MCP call to change the digit. Then try to save the stale text with the editor's original version via {sym:atomic-note-save}. It signals **Page changed on disk**. The bench log still says 2.

Now let a second MCP request submit the old body. It succeeds. The log says 1 again. The fixture restores 2 and verifies that the archive never changed. The crucial difference is when each writer first took its version. The editor kept the one from opening the file. The MCP writer took a fresh one when the replacement request arrived. By then the value 2 was already on disk.

## System design

### What should a successful write promise? {#promise}

In {file:generix/apps/workbench/workbench-notes.lisp}, {sym:write-note-atomically} writes a temporary file beside the destination and syncs its contents. How does it give the complete file its final name?

- **New page.** Both [[calendar#note|Calendar]] and a new MCP write use a hard link. Suppose another program creates the named document immediately after the writer's last check. The link fails. The other file survives. The directory must support hard links.
- **Existing page.** The writer renames the temporary file over the destination. Beforehand it has to preserve the original owner, group and ordinary permission bits. Why that order? Suppose a research group shares a note with mode `0640`. A temporary file can belong to the writer's default group. Copying the bits alone could let the wrong people read the note. If the writer can't retain ownership it stops. This replacement doesn't copy all extended attributes or custom access lists.

For an **existing** file there's still a gap between the last check and rename. Even within the server, {sym:%wb-call-in-context} serializes an individual dispatch. It releases the lock while the agent shows you a preview. Other programs can write independently throughout. Re-reading shrinks the risk and helps diagnose errors. It gives no reservation.

If your design requires a reviewed update, carry the version from the read into the write as an explicit precondition. For creation, let the caller require that the path **still** be absent. Today, a file that appeared before the request arrived would enter the replacement path. Decide which writers participate in enforcing those conditions before promising protection against simultaneous edits. Until then, the practical way to protect a busy notebook is to ask for the proposed change and apply it in the buffer that already owns your unsaved work.
