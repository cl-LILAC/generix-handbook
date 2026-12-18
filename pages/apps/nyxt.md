---
id: nyxt
title: "Bring a browser page into Workbench"
label: "Nyxt Browser Desk"
precis: "Find a buffer, splice an excerpt and distinguish a stale snapshot from an empty browser."
type: task
reader: both
status: draft
part: apps
order: 70
covers:
  - sym:focus-nyxt-window
  - cmd:nyxt-sync-theme
  - presentation:nyxt-resource
  - presentation:nyxt-history-entry
  - presentation:nyxt-bookmark
  - presentation:nyxt-buffer
  - cmd:nyxt-generate-generix-config
  - app:nyxt-bridge
  - cmd:open-nyxt-bridge
  - cmd:nyxt-focus-buffer
  - cmd:nyxt-open-url
  - cmd:nyxt-splice-buffer-to-workbench
  - sym:refresh-nyxt
  - sym:poll-nyxt
  - sym:nyxt-buffers
  - file:generix/apps/nyxt-bridge/nyxt-bridge.lisp
  - file:generix/apps/nyxt-bridge/nyxt-preset.lisp
requires: []
verified: "2026-12-18 generix@9e4b33b"
---

# Bring a browser page into Workbench

After following an article from [[hacker-news]], you have two similar tabs open. You want to keep a passage from the article alongside your code. First find the browser buffer you already have. Opening its URL again can lose your place or repeat a request.

## Check the connection {#connect}

Opening {app:nyxt-bridge} can reveal recent history, bookmarks, open pages and text from the active page. Choosing a harmless page in Nyxt limits the active excerpt. Other titles and URLs can still appear. On a shared screen use the [[nyxt#reply|offline example]] or wait until you have privacy.

Open {key:open-meta-run} and enter `>open-nyxt-bridge`. The Desk asks a separate Nyxt process for a snapshot.

**WORKING** means a request is in flight. Wait for **CONNECTED** and read the counts at the bottom. **Refresh** asks again. Old rows can remain visible when the browser goes **OFFLINE**. An oversized reply can even leave **CONNECTED** showing above an old list. Check the message as well as the lamp.

If the connection is missing, first check that Nyxt is running with the Generix bridge loaded under the same account. A stock browser window alone won't answer this request. If you only want to study the protocol, use the local exercise below.

### Before installing {#install}

While offline, **[G] Install** can have keyboard focus when the window opens. The `g` key outside the filter can run the installer immediately. **Copy config** replaces the clipboard with generated source for review. The preset changes browser behavior, including key bindings and appearance, and enables a local endpoint that evaluates Lisp in Nyxt. Treat access to it as control of the browser.

If you choose to install, first preserve both `nyxt/config.lisp` and `nyxt/generix.lisp` under your XDG config directory, usually `~/.config`. Record which files were absent. The command {cmd:nyxt-generate-generix-config} returns preset text without writing files. **[G] Install** replaces `generix.lisp` and appends a loader to `config.lisp` if the exact loader text isn't present. Inspect both files even after an installation error. The first write can succeed before the second fails.

Restart Nyxt after saving work, then click **Refresh**. **Sync theme** runs {cmd:nyxt-sync-theme} to push the active desktop theme into Nyxt. Leave that button alone if you want to preserve the browser’s current colors. To roll back, quit Nyxt and restore the previous versions. For newly created files remove only what the installer added, preserving later edits. Restart to load your old configuration.

## Reuse the right page {#splice}

1. On **Buffers**, enter part of a title in **Filter or URL**. Stop typing and look at the list. Filtering searches titles and URLs locally across all three tabs. **Return can open a page.** A plain word leaves the selected row as the destination.
2. Select the matching buffer and check the preview. **Focus** uses {cmd:nyxt-focus-buffer} to switch Nyxt to this {presentation:nyxt-buffer} by ID. Return to the Desk and refresh. The ordinary snapshot requests an excerpt for the current buffer only. Blank excerpts in other rows are normal.
3. Reselect the buffer if necessary and click **Splice to Workbench**. Look for **Note added to Workbench**. For a live buffer the command is {cmd:nyxt-splice-buffer-to-workbench}. The new editor buffer named `Nyxt` followed by the ID contains a quoted list with title, URL and excerpt. Save it separately if you want it later. The excerpt comes from the beginning of the page's body text, up to 480 characters. Highlighting a sentence in the browser doesn't select the passage for this button.
4. Compare **Bookmarks** and **History**. Clear the field before selecting an entry to open. If the field starts with lowercase `http://` or `https://`, that address wins over the highlighted row. **Open URL** uses {cmd:nyxt-open-url} to request a new focused buffer. A {presentation:nyxt-bookmark} and a {presentation:nyxt-history-entry} both supply a URL through their common {presentation:nyxt-resource} type. The bridge accepts up to 4096 characters and rejects spaces and control characters at or below character code 32.

When taking text onward to [[llm-studio]], remove access tokens, identifying URL parameters and unrelated page text. A quoted list keeps a passage inert in the editor. A model can still interpret instructions inside the passage.

## Which passage did I send? {#excerpt}

Imagine a page whose first words are `PUBLIC HEADER`. Farther down, past the first 480 characters, you highlight `SELECTED PASSAGE`. Leave that buffer active. Both of these routes write to a Workbench editor. Which words will be there?

- **Splice to Workbench** in the Desk brings the beginning of the page, including `PUBLIC HEADER`.
- In the supplied Nyxt preset, **Space**, then `g`, then `w` in Normal mode prefers the selection after trimming. You get `SELECTED PASSAGE`. With an empty selection you get the beginning of the page again.

Even in the second case, inspect the whole note. Both routes keep the page title and URL. If you use [[llm-studio#wire|a Workbench buffer as an attachment]], those fields go along with the passage. For a private excerpt, make a fresh scratch buffer containing only what you intend to share and check it before attaching.

## Under the hood

### Which window got the page? {#focus}

The bridge makes two choices. Inside Nyxt it can ask for a specific buffer by ID. On the desktop {sym:focus-nyxt-window} looks for the first surface matching its Nyxt test. It follows that window to its Activity and checks the surface ID again. With several browser windows, a successful buffer switch can still leave you looking at the wrong window. Refresh the buffer list and compare the URL before copying anything.

### Rehearse a browser reply {#reply}

Try this one line with {key:open-listener} and **Eval**. It uses the bridge's internal decoder with a made-up buffer. No browser or socket is involved.

```lisp
(let* ((row '("7" "A proof" "https://example.invalid/" "web" "First lemma")) (data (list "snapshot" "7" (list row) nil nil))) (generix.nyxt-bridge::decode-reply :snapshot (write-to-string data :pretty nil)))
```

The second element names the active buffer. The last three elements hold buffers, bookmarks and history. Replace `(list row)` with `(list row row)` to trigger **Invalid Nyxt result**. Two buffers with ID 7 would make **Focus** ambiguous. The decoder requires five strings per row and unique keys inside each group.

Trace `intern-row` in {file:generix/apps/nyxt-bridge/nyxt-bridge.lisp}. The identity includes endpoint, kind and key. A second snapshot with the same buffer ID and a different title updates the existing Lisp object. A reference kept by an inspector can therefore change. The Workbench splice contains printed strings from one moment.

## System design

### Where should the rule change? {#policy}

Suppose the two buttons should always honor the selection. Who needs the change? The desktop constructs `browser-source` in {file:generix/apps/nyxt-bridge/nyxt-bridge.lisp}. That code runs inside Nyxt, reads the body and sends a `splice` reply. The keystroke runs `generix-splice-to-workbench` in the installed preset. Its `generix-buffer-excerpt` checks the selection first and sends a `splice-workbench` event.

Look at the two inputs to `workbench-note`. Each has room for exactly one excerpt. By then, the passage the first route discarded is gone. Fixing the common note formatter is too late. One possible change would give both routes the same browser-side extraction function. That would also require deciding what the Desk should do with an older installed preset.

The offline test in `tests/network-apps.lisp` passes invented replies through the real decoders and note formatter with the window opener replaced. The difference between the two results survives. That establishes what Workbench would receive given those replies. It leaves browser focus, selection and the installed preset to check in Nyxt.

### One connection in each direction {#bridge}

{sym:refresh-nyxt} schedules a request. The browser side in {file:generix/apps/nyxt-bridge/nyxt-preset.lisp} evaluates a form, dispatching work to the renderer thread. The default address is the dedicated `generix/nyxt-bridge.sock` under the user's runtime directory. Keep it private. The reverse event listener in Generix accepts a limited vocabulary including snapshots and clipboard changes. Those are data messages with application effects.

{sym:poll-nyxt} publishes completed work on the desktop thread. If the response exceeds 512 KiB, the previous view survives. A timeout tells you when the desktop stopped waiting. A browser may still have opened the page. Check Nyxt before repeating **Open URL**. A useful repair would label old rows with the last successful snapshot time and show the pending destination separately. That decision belongs in the Desk, where both facts meet.

## See also

[[hacker-news]] · [[llm-studio]]
