---
id: notes-mcp
title: "Which Lamp did the agent read?"
label: "Notes over MCP"
precis: "Distinguish an open buffer from saved text and a remote note before proposing an edit."
type: task
reader: both
status: draft
part: workbench
order: 45
covers:
  - mcp:wb_buffers
  - sym:handle-workbench-mcp-json-line
  - sym:%tool-wb-buffers
  - file:generix/apps/workbench/workbench-mcp.lisp
  - file:generix/tests/test-workbench-mcp.lisp
---

# Which Lamp did the agent read?

Two documents called Lamp are open. One is a file in your practice profile and the other belongs to a remote notebook. Your agent needs the count on line two. A shared title is a poor way to identify that line.

## Choose a document {#choose}

Use [[agent-tools#practice|the isolated practice connection]] or follow along on paper. The current Workbench exposes {mcp:wb_buffers}. The old notebook list, read and write tools are gone. List open documents with one JSON-RPC line.

```json
{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"wb_buffers","arguments":{"action":"list"}}}
```

The outer ID pairs a reply with this request. Check the full path, modified flag and `remote_note` in each row. Stop on ambiguity. A missing row says nothing about unopened files. For a unique local path, request `action=read` with that path as `name` and both `start_line` and `end_line` set to 2. Leave the buffer alone.

## Compare the saved copy {#replace}

In a disposable local document change the count without saving. Read the same line again. The agent sees the edit. A separate reader of the file still sees the old count. Undo the change in the editor and recheck both copies. Review remote edits in [[notes|Notes]].

## Under the hood

### Follow the reader {#dispatch}

Predict the answer if the client omits the name while Notes is visible. Trace {sym:handle-workbench-mcp-json-line} into {sym:%tool-wb-buffers} in {file:generix/apps/workbench/workbench-mcp.lisp}. The default lookup starts at the active Editor buffer. A pane label does not identify a document. Check the actual returned path.

### Give two writers the same starting text {#stale}

The edit operation accepts a complete replacement or an inclusive range. It has no argument for an expected revision. If another writer edits line two between your read and your replacement, your line numbers can still be valid. Ask for a comparison and review the proposed change before authorizing any write.

## System design

### What does a read permit? {#promise}

The desktop owns the retained text and the mapping from buffers to remote pages. Both edit and save pass through the remote-note guard. Even a local-looking name can belong to a remote object. The test in `tests/notes-mcp.lisp` registers one in memory, reads it, tries both operations and checks the unchanged text. Compare {file:generix/tests/test-workbench-mcp.lisp} for the local save path. For documentation alone use [[manual-search|the offline reader]] to keep the whole editor out of reach.
