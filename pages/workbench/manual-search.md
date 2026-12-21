---
id: manual-search
title: "Find the manual for a running program"
label: "Find a manual"
precis: "Start with a utility name and find its flags, owner and recovery procedure."
type: task
reader: both
status: draft
part: workbench
order: 55
aliases:
  - lilac-handbook
  - lilac-handbook-mcp
  - wb_handbook
  - handbook_search
  - handbook_lookup
  - handbook_excerpt
covers:
  - mcp:wb_handbook
  - file:generix/apps/handbook/edition.lisp
  - file:generix/apps/workbench/workbench-mcp.lisp
---

# Find the manual for a running program

Open {cmd:open-handbook} or the reader in [[workbench|Workbench]]. Search for `lilac-logd` and follow the first chapter to [[logs]]. Use Back to restore your search. The same edition can answer questions away from the desktop.

```sh
bin/lilac-handbook which lilac-logd
bin/lilac-handbook search 'lilac-ctl pkg pull'
bin/lilac-handbook show lilac-logd --reader designer
```

### Update the readers {#packages}

In Epoch, open **Packages** and refresh the list. The `handbook` package supplies the reader shared by the Handbook window and the Workbench panel. The `workbench` package adds exact names to the `wb_handbook` tool. Install both at version 0.1.0 or later to use the same lookup in all three places. See [[packages]] for activation and rollback.

The book is a separate file. If a search still finds only passing mentions of `lilac-logd`, check which edition the reader opened. Older editions lack the manual names. Open an edition with aliases and use **Reload**. Search again, then try `wb_handbook` with `action` set to `read` and `chapter_id` set to `lilac-logd`. Both should open the logs chapter.

## Under the hood

Try a command name in place of a daemon. Predict whether the exact name or an incidental mention comes first. The source reader consults page aliases and the checked command index. Refresh the snapshot with `make snapshot` to include uncited stock commands and protocols. Compare `lookup` for mentions with `which` for direct references. Use `show` with an ID and `--reader user`, `hacker` or `designer` to choose the depth.

### Try a reader without a desktop {#offline}

From a trusted checkout, build the preview and the companion with `make preview mcp`. Set an MCP client's command to `bin/lilac-handbook` and arguments to `mcp --edition build/handbook.json`. Use absolute paths if the client starts in another directory. With the binary and the edition, launch `lilac-handbook-mcp --edition handbook.json` instead. Exit by closing the client's input stream.

After initialization, predict which query can return incidental mentions. Try the following tool arguments in order.

- `handbook_search` with `{"query":"lilac-logd","limit":1}` puts the [[logs|daemon manual]] first. Increase the limit up to five to include other matches.
- `handbook_lookup` with `{"query":"lilac-logd"}` considers exact names only. Look for the chapter ID, verification state and the passage offset.
- `handbook_excerpt` with `{"id":"logs","offset":0,"max_chars":240}` starts at the beginning. Continue at the returned `next_offset` until it disappears. Keep the same edition and depth. Offsets count Unicode characters in the flattened text.

## System design

{mcp:wb_handbook} accepts `info`, `search`, `reference` and `read`. Workbench reads the installed edition and can substitute live shortcuts. An offline process has the published bindings. Compare the edition revision with the program on your machine before relying on a flag. Follow [[agent-tools|the connection check]] to diagnose the desktop endpoint.


The standalone reader loads one JSON file at startup. Requests cannot change the file, open a socket or evaluate examples. Each tool takes `depth` set to `user`, `hacker` or `designer`. The latter two include earlier layers. The default is user text and 320 characters per hit, with a maximum of 1200. A missing name yields an empty hit list. An unknown chapter or an invalid offset is an argument error.

A voice client such as Familiar can ask for one short user passage and indicate when verification is pending. The reader reports the edition’s Generix revision. That identifies the code used for the book. A different host might be running another generation. See [[builder]] before treating the answer as evidence about that host.
