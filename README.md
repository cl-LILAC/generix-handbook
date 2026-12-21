# Generix Handbook

**[Start at the clock](examples/DESKTOP.md#chapter-inside-generix) · [Download the offline reader](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/handbook.html) · [Download the EPUB](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/Generix-Handbook.epub) · [Look up a name](examples/REFERENCE.md)**

[Generix](https://github.com/cl-LILAC/generix) is a Common Lisp desktop and a Wayland compositor. Click its clock and pick a date. Open Calendar again from the keyboard. Will there be two windows? Which Lisp object remembers the date? What happens if you do it from another workspace?

You can try this with the pictures in the book. At a running desktop you can ask the object itself.

## A first evening with the system

1. **Open one window twice.** [Follow the clock](examples/DESKTOP.md#chapter-inside-generix) to a running Calendar. Then [compare three ways of opening it](examples/DESKTOP.md#chapter-ownership). They share code for finding a window. Why would one close it?
2. **Ask the desktop about itself.** [Put a command beside its source](examples/WORKBENCH.md#chapter-workbench). Use the command that opens Docs. The Examiner can take you to both the definition in your image and the passage in this book.
3. **Leave a calculation waiting.** Predict what you'll get back after stowing Workbench, closing it and restoring its saved state. [Try all three](examples/BUILD.md#chapter-lifetimes). Then [mark a practice shell](examples/SESSIONS.md#chapter-terminals) and work out why a build running there might outlive the desktop.
4. **Give two people the same tab.** [Run the two-writer experiment](examples/SESSIONS.md#chapter-two-writers). A stale layout is refused. A stale title wins. Trace the Rename button to the request it actually sends and decide where you'd fix it.

For a much shorter trip, [change a spare shortcut and put it back](examples/DESKTOP.md#chapter-bindings-move). For a longer one, [build a tiny instrument](examples/BUILD.md#chapter-architecture), count the paints caused by a cancelled click and change it while it runs.

**If Generix won't start**, begin with [the recovery keys and consoles](examples/DESKTOP.md#chapter-escape-hatches). For a job running under SIDE2, [find the terminal from a text login](examples/SESSIONS.md#chapter-rescue). Before you type, check [which host answered](examples/SESSIONS.md#chapter-rescue-host).

## Seven books

| Open the book | A question to take with you |
| --- | --- |
| [The desktop](examples/DESKTOP.md) | [Where did my window go?](examples/DESKTOP.md#chapter-first-steps-find) Why did [my setting change back](examples/DESKTOP.md#chapter-settings-save)? |
| [Workbench](examples/WORKBENCH.md) | [Which Lisp image ran this form?](examples/WORKBENCH.md#chapter-repl) Which [copy of a note](examples/WORKBENCH.md#chapter-notes-mcp) can an agent edit? |
| [Applications](examples/APPS.md) | How does [a passage in Nyxt](examples/APPS.md#chapter-nyxt) get to Workbench? What happens when I [stop an answer](examples/APPS.md#chapter-llm-studio)? |
| [Sessions](examples/SESSIONS.md) | What will [an agent see](examples/SESSIONS.md#chapter-agents-at-your-desk)? Who knows [whether a request was answered](examples/SESSIONS.md#chapter-attention)? |
| [LILAC OS](examples/SYSTEM.md) | What starts [when I log in twice](examples/SYSTEM.md#chapter-login)? How can a [service still be down](examples/SYSTEM.md#chapter-services) after I clear a fault? |
| [Building Generix](examples/BUILD.md) | How do I [add a menu action](examples/BUILD.md#chapter-plugins)? Who [resizes the other half](examples/BUILD.md#chapter-compositor) of a split? |
| [Inside CHROMA Studio](examples/CHROMA.md) | I edited one slime and all four changed. Why did they [turn green again on the cartridge](examples/CHROMA.md#chapter-chroma)? |

**Three short experiments about evidence.** Which color survives a [glish subshell](examples/WORKBENCH.md#chapter-shell-state)? How do you recover [91 missing rows](examples/SESSIONS.md#chapter-terminal-read) from a command an agent thinks has finished? When two logins disagree, how can you tell [which working copy made a saved desktop](examples/SYSTEM.md#chapter-next-login)? Try predicting the answers before you read the transcripts.

[The reference](examples/REFERENCE.md) connects application names, commands, settings, protocols, tools and command lines to their definitions and the chapters that use them. [Investigations](INVESTIGATIONS.md) collects bugs and open questions that came out of writing the book.

## One chapter, three depths

**User** gives the task, expected result and a way back. **Lisp hacker** adds the experiments and implementation. **System designer** includes the whole chapter, down to the points where one component hands responsibility to another. The reading copies here on GitHub include all three in order.

**Inside Generix**, type `>open-handbook` in Meta-Run, or open **Workbench → Docs → Handbook**. Try **Read by question**. In **Keys**, [look up `open-meta-run` without an argument](examples/DESKTOP.md#chapter-first-steps-handbook). Compare the live bindings with the book, then choose **Find in Settings**. Can you explain the extra key there?

[![Native Handbook beside Settings. Three keys open Meta-Run without arguments. A fourth opens it with an Apps filter.](examples/figures/native.png)](examples/DESKTOP.md#chapter-first-steps-handbook)

In a source session put this checkout beside `generix` and choose **Reload**. For a packaged desktop, [include the edition in the build](CONTRIBUTING.md#read-a-preview-in-generix). The [native app](https://github.com/cl-LILAC/generix/tree/main/apps/handbook) reads [a local edition](examples/handbook.json) and its figures. With no edition you can still look up live keys and use the built-in guides.

**Away from Generix**, save [the HTML file](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/handbook.html) and open it in a browser. Choose **Guide** for reading paths and bookmarks. Press **/** to search every depth, including examples. Try `Super+r` or `defun make-meter`. The diagrams replay recorded experiments. The file neither runs Lisp nor connects to a desktop. Following a source link opens GitHub.

[![Offline reader with the clock selected in a Generix workspace.](examples/desktop.png)](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/handbook.html)

The [EPUB](examples/Generix-Handbook.epub) includes the examples and outcomes for reading offline. You can also [make a printable PDF](CONTRIBUTING.md#reading-copies) or [download just the Studio reader](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/chroma.html). CHROMA Studio is the application. CHROMA is the language.

**Want to try it?** On Linux under Wayland, [build the two native libraries](CONTRIBUTING.md#try-the-desktop) and run `make try-desktop` here. It opens Generix in a window with a temporary home and a Listener. Use the inner λ menu. Programs can still reach your real files, so use sample data. Ordinary exit removes what you saved in that home.

## Find a manual by name

In this source checkout, use SBCL to find a [utility, command or protocol](pages/workbench/manual-search.md). Quote names that contain spaces.

```sh
bin/lilac-handbook which lilac-hostd
bin/lilac-handbook lookup 'lilac-ctl pkg pull'
bin/lilac-handbook search 'cl-init protocol'
bin/lilac-handbook show lilac-spawn --reader designer
```

The first result for an exact name is its manual. Other matches explain where the program is used. For desktop registry names, run `make snapshot` against [trusted companion sources](CONTRIBUTING.md) first. Try `which cmd:open-calendar` or `which protocol:display-backend`. The source changes here are ahead of the published reading copies in `examples/`.

### Headless MCP

Use Go 1.22 or later to build the dependency-free stdio server. Build the preview with the same sources used for the desktop. Copy only the executable and JSON file to a machine that needs to answer queries. No Lisp runtime or desktop is needed there.

```sh
make preview mcp-test
build/lilac-handbook-mcp --edition build/handbook.json
```

The equivalent launcher is `bin/lilac-handbook mcp`. Use absolute paths in client configurations and provide the edition at startup. The server reads one v2 edition (up to 8 MiB) and JSON-RPC messages on stdin (under 64 KiB per line). It writes only protocol replies to stdout. EOF ends the process. Use a trusted, read-only copy and restart the process when replacing it.

| Tool | Required argument | What comes back |
| --- | --- | --- |
| `handbook_search` | `query` | Exact manual first, then matching passages. `limit` defaults to 3, maximum 5 |
| `handbook_lookup` | `query` | One exact manual or an empty list |
| `handbook_excerpt` | `id` | A chapter passage from `offset` (default 0) |

Each tool accepts `depth` (`user` by default, `hacker`, `designer`) and `max_chars` (1–1200 per hit, default 320). Replies include the revision, depth and hits in `structuredContent` and as JSON text. Continue at `next_offset` using the same ID, revision and depth. Check each hit's verification status before quoting it. The JSON contains plain text and example commands. Treat them as reading material.

For short spoken answers, request one user hit. A local client such as Familiar can use its existing search permission and run the server over private pipes. The desktop's `wb_handbook` also supports live references and shortcuts. Its `read` action can return a whole chapter.

## Using a different revision?

These seven books are drafts. The descriptions and stock bindings refer to the revisions below. Your running image, settings and installed generation can differ. On an older desktop, [read the repair notes](INVESTIGATIONS.md) before experimenting with saves.

[Follow a change through the book](examples/BUILD.md#chapter-maintaining) or run `make drift` with the sibling Generix sources. For another project try `make drift-repo REPO=side2d`. These commands compare Git commits with [published source ranges](evidence.sexp) without loading the candidate. For a reverse lookup with just this checkout and SBCL, try `bin/lilac-handbook which lisp/world.lisp:157`.

<details>
<summary>Open the ten source revisions behind this edition</summary>

- [generix 83b63cc](https://github.com/cl-LILAC/generix/tree/83b63cc28ed3df465b24fe0563d4416ba9cd1557)
- [cl-side2 227b01d](https://github.com/cl-LILAC/cl-side2/tree/227b01d2eb0d9e160258a7b9af8ab4271e7644dc)
- [lilac-os 80b7f3f](https://github.com/cl-LILAC/lilac-os/tree/80b7f3fa86465e16c85b668fec19d2724a3e3be8)
- [lilac-init a2d78a9](https://github.com/cl-LILAC/lilac-init/tree/a2d78a9887461ca42d15274c1058ac412aad4fa7)
- [herbarium cfe2526](https://github.com/cl-LILAC/herbarium/tree/cfe252660a02ac046a4a5e58867d3ba434ddc528)
- [side2d 4ffd5c9](https://github.com/cl-LILAC/side2d/tree/4ffd5c9421a1cb672daa85edb82420dd05dcbd68)
- [cadrlet d8acd89](https://github.com/cl-LILAC/cadrlet/tree/d8acd8967f9d8f109877c924e6abb4a5213da50e)
- [glish 0997500](https://github.com/cl-LILAC/glish/tree/099750024ea4c99141be79d551ba6fdd9a472d27)
- [glisp 4613e58](https://github.com/cl-LILAC/glisp/tree/4613e5899ab5fb0803ad2179d03ad843c779e0be)
- [generix-font 21017a3](https://github.com/cl-LILAC/generix-font/tree/21017a38765e1bda5b551de32589a9eb17b606c6)

</details>

[Build, test or update the Handbook](CONTRIBUTING.md) · [Review the repairs and remaining questions](INVESTIGATIONS.md)
