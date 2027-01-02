---
id: first-steps
title: "Find a command, a window or a way out"
label: "Getting around"
precis: "Use Meta-Run without guessing what Return will do. Recover focus and leave safely."
type: task
reader: both
status: draft
part: start
order: 20
covers:
  - cmd:pull-window-here
  - app:meta-run
  - app:command-palette
  - app:run-launcher
  - cmd:open-meta-run
  - cmd:open-palette
  - cmd:open-launcher
  - file:generix/lisp/session.lisp
  - cmd:quit-session
  - app:handbook
  - cmd:open-handbook
  - sym:handbook-path
  - sym:open-workbench-handbook
  - file:generix/apps/handbook/edition.lisp
  - file:generix/apps/handbook/handbook.lisp
  - sym:meta-run-parse-query
  - sym:meta-run-refresh-candidates
  - sym:meta-run-execute-selected
  - sym:warm-meta-run-pool
  - sym:meta-run-pooled-window
  - sym:quit-confirmation-input
  - sym:%dispatch-workspace-input
  - file:generix/lisp/palette.lisp
  - file:generix/tests/test-atlas.lisp
  - file:generix/tests/test-atlas-index.lisp
  - file:generix/lisp/atlas-index.lisp
  - file:generix/lisp/atlas.lisp
  - file:generix/lisp/atlas-live.lisp
  - file:generix/tests/test-atlas-live.lisp
  - file:generix/lisp/atlas-actions.lisp
  - file:generix/tests/test-atlas-actions.lisp
  - setting:atlas-buffers-p
  - setting:atlas-side2-p
  - cmd:atlas-sources
  - setting:atlas-handbook-p
  - setting:atlas-notes-p
  - setting:atlas-folders
  - file:generix/lisp/session-input.lisp
  - file:generix/scripts/run-nested.lisp
requires: []
verified: "2026-12-22 generix@1440457"
---

# Find a command, a window or a way out

Remember one shortcut, {key:open-meta-run}, and two characters, `>` and `#`. The first asks what you can do. The second asks where your work went.

This chapter starts in a running Generix workspace. In a [[inside-generix#outer|nested desktop]] the host can act on Super or `Alt+x`. Click **λ → Meta-Run...** in the smaller desktop wherever these steps ask you to open the launcher. Check where the box appears. The offline book shows default keys. The native reader looks up highlighted shortcuts in your [[bindings|live keymap]]. Use **Reload** after a key change.

## Run a named command {#commands}

Press {key:open-meta-run}. Type `>open-calendar`. You should see the **Cmds** tab light up and a row marked `[CMD]`. Check the name, then press Return. Try once more and press Escape before Return. The dialog goes away without running the row.

**Use Cmds while exploring.** In compact **All** or **Apps**, Return can run what you typed through a shell after a search with no matching row. A recognized program name followed by arguments can do that even while Atlas is searching. Shift with Return can force it. Don't paste unfamiliar text there to see what it means. With `>` and no matching command, Return leaves the search open. A fuzzy match can still run, so check the highlighted name.

## Compare matches in Atlas {#atlas}

Press {key:open-meta-run} and type `>open-`. Move down a few rows. Remember the highlighted name, then press **F2** or click **Expand F2**. The same Meta-Run window grows. Your query, cursor and selected result stay in place.

**Atlas** shows the selected description beside the list. A narrow window puts it below. Drag the divider to give one side more space. Try the arrow keys or click a row to preview it. Page Down skips eight results. When several rows share a title, check the passage on each row before choosing one. Return or the button below the preview runs the selection. The launcher closes.

In Atlas, Return with no selection leaves the query open. If you type a program name with arguments, the program row matches only the name. Check the full command before pressing Shift with Return to run it as typed.

Try again with `>open-calendar`. Press Escape once to return to compact Meta-Run. Press it again to dismiss the launcher. F2 also switches back. In compact view clicking a result still activates it immediately.

You can also match words inside a command description. Atlas hides previews for password entries. The dedicated [[presentations#shelf|Shelf]] search and Workbench pickers keep their own controls.

### Choose an action {#atlas-actions}

Type `>open-calendar` and press **F4** or click **Actions F4**. Try it in compact Meta-Run and in the expanded view. **Run command** starts selected. Move down to **Inspect result** and press Return to read the command’s help without opening Calendar. You can also choose **Pin to Shelf** to [[presentations#shelf|keep the command]] for this session.

To keep searching, press Escape or F4 while the menu is open. Clicking outside the menu or choosing **Cancel** does the same thing. Your query, cursor and selected row stay in place.

The actions depend on the row. With a passage selected, **Open passage** jumps to the match and **View whole document** starts at the top. On a saved file, **Copy path** puts the full path on the clipboard. On a window, **Pull to this display** brings it to the display showing Meta-Run and joins it to the current Activity. A chat offers **Focus shell** and **Show in Chat**. Inspecting a chat result shows its source and line number without copying the conversation into the Inspector.

The menu acts only on the selected result. It stays unavailable for an empty result list, a password or a program name followed by arguments. If the source changes while the menu is open, check the current row and open the menu again.

### Find a passage you remember {#atlas-search}

Press {key:open-meta-run} and type `?the keyboard`. Wait for **Searching local text...** to clear on the first search. Look for a `[BOOK]` row, press F2 and compare the highlighted phrase with its neighbors. Return opens that line in Handbook and reveals the reading depth it needs. This works with a local edition. See [[first-steps#handbook|how to find the book]] if none is installed.

Atlas looks for three or more consecutive characters on one line, ignoring case. You can keep typing to narrow it down. Two lines in one document give you two results. **All** mixes these passages with ordinary launcher results. Use `?` for Handbook, Notes and chats, `#` for open buffers or `@` for files. The existing search by name still works. Check the badge and highlighted name before you press Return.

### Find an edit before you save {#atlas-live}

Type `brass bell` into a scratch buffer in Workbench or Lisp Editor. Leave it unsaved. Press {key:open-meta-run} and type `#brass bell`. Look for a `[LIVE]` row. An asterisk marks unsaved edits or a buffer without a file. Press F2 to read the surrounding lines. Return selects that same buffer and moves the cursor to the phrase.

While a file is open, Atlas searches the editor's copy in place of the saved lines. Closing the buffer reveals any matches from the saved index again. Open local Notes participate only when you enable Workbench Notes.

### Find the shell behind a conversation {#atlas-chat}

With a [[side2#find|SIDE2 agent connected]], search for a few words from a message you remember. Try `?blue pennant` if the message contains those words. Look for `[CHAT]`, check the host and shell, then press F2.

- **Return** focuses the agent's shell in Workbench. If several shells claim that conversation or the agent has no external session ID, pick a shell explicitly or press Escape. **Message source** marks the shell that supplied the passage.
- **Show in Chat** or `Ctrl+Return` takes you to that message in Workbench. This also works for an assistant's reply. Newer messages can appear below it.

Atlas searches recent user and assistant messages. It skips tool output, system messages and reasoning. When the connection drops, the matches disappear. If an edit or a disconnect invalidates a result before you open it, search again.

### Choose what Atlas searches {#atlas-sources}

The Handbook, open buffers and connected SIDE2 chats start enabled. Notes and folder contents start off. In Meta-Run, type `>atlas-sources` and press Return. Choose one change at a time.

- **Disable Open buffers** or **Disable SIDE2 chats** removes that source from passage search. Choose **Enable** to restore it. Neither switch closes a document or disconnects a shell.
- **Enable Workbench Notes** includes saved local Markdown pages in your SilverBullet notebook. Try writing a distinctive line in a note, save it and choose **Rebuild local index**. Search for that line with `?`. Return on the `[NOTE]` row takes you to Notes.
- **Include** shows the current Workbench folder. To choose a different folder, use {cmd:atlas-sources} on a directory in [[files|File Browser]]. Check the whole path before including it. Atlas reads eligible text files in its subfolders too. A `[TEXT]` result opens at the match in the Workbench Editor.
- **Remove** or **Disable** drops that source from search. Your files stay in place. Check for overlapping folders if a file still appears. Removing a folder from content search leaves ordinary filename search alone.

Choose folders you trust. A visible source file can contain private information. Atlas skips dotfiles, symbolic links, binary files and files over 512 KiB. It reads common UTF-8 text and source formats including Markdown, plain text, Lisp and C. It leaves out generated directories named `build`, `dist`, `target` and `node_modules`. The saved index excludes unsaved edits, chat messages and Switchyard notes.

The next search after a minute refreshes the saved index in the background. For an immediate refresh, run {cmd:atlas-sources} and choose **Rebuild local index**. The report lists passages, files and skipped inputs. If you reach a limit, narrow the selected folders. Each scan stops at 1,500 files, 50,000 directory entries, 80,000 passages or 8,388,608 characters. Live search checks up to 1,048,576 characters of editor text and the same amount of chat text, with up to 120 recent entries per connected agent. Up to 48 matching passages join the launcher results.

## Find an answer inside Generix {#handbook}

In Meta-Run type `>open-handbook` and press Return. You can also choose **Applications → Handbook** in the desktop menu. In a wide window the chapter list sits beside the passage. In a narrow window, use **Contents** to switch between the list and the passage. Choose **All volumes** to switch books. Try opening **Workbench**. Its chapters should replace the list on the left. Select a title to start reading.

For a problem that spans several books choose **All volumes → Read by question**. Pick **Which copy did I change?** and follow the files chapter. Choose **Back** to return to the question. Each chapter can live in a different volume.

Try looking up the same thing three ways.

1. **Which keys work here?** Press `Ctrl+f`, type `open-meta-run` and choose **Keys**. Select the command without an argument. Compare **Live global key** with **Published default**. **Find in Settings** filters the global map without assigning a key. Try [[bindings#move|moving the spare]] in a practice desktop.
2. **Who declared this command?** Try **Find** with the same text. Open a declaration to see its documented purpose and source. Choose **Inspect live object** to examine the command in this session. Use **Index** for the published declarations, including entries without worked examples. **Command lines** and **glish** contain selected [[command-lines|companion commands]].
3. **How does it work?** Follow **Read in context** on a declaration, or go back to the search results and choose a passage. **Find** searches across books and depths. **User** shows the task. **Lisp hacker** adds experiments and implementation. **System designer** adds the reasoning behind the boundaries. A link can reveal a deeper section automatically.

Use `Alt+Left` to go back to your previous position. Try `Alt+Right` to return. A figure opens in Image Viewer. **Copy example** replaces the clipboard contents with the original text. Try [[clipboard#paste|one copy and two pastes]] to see what each window receives. Review a form before running it.

If you're already in Workbench, choose **Docs → Handbook**. It has its own place in the book. **Quick guides** opens the built-in chapters. **Examiner** browses the registries in the running desktop.

Reading the HTML edition? Press `/` to search. Try `open-meta-run` there too. Those keys belong to the published map. The file works offline and has no connection to your desktop.

### If only the quick guides appear {#edition}

The six built-in guides work without a local edition. In the [[inside-generix#query|Listener]], click the empty field beside `CL-USER>`, type `(generix.handbook:handbook-path)` and press Return. A pathname tells you which file the reader found. If it returns `NIL`, check how you started Generix.

- **Explicit directory.** If you launched with `GENERIX_HANDBOOK_DIR`, the reader looks there for `examples/handbook.json`, then `handbook.json`. A checkout can also take `HANDBOOK_DIR` when the first variable is unset. An override limits the search to that directory.
- **Developer checkout.** With no override, put the `generix-handbook` checkout beside `generix`. Look for `examples/handbook.json` in the Handbook checkout. The reader also checks for an edition staged in Generix.
- **Packaged desktop.** With no override, the reader looks for `handbook/edition/handbook.json` under the desktop's own root. A sibling checkout won't supply a missing edition here.

Use **Reload** after restoring a file. If the reader found a file but couldn't load it, check its error message. The offline HTML edition stays usable separately.

## Find an existing window {#find}

Open Calendar in the first Activity, normally DEV. Switch to the second Activity with {key:switch-activity 2}. Press {key:open-meta-run} and type `#Calendar`. Find the `[WIN]` row for **Calendar & Agenda** and check its Activity.

- **Return** takes you to the window, changing Activity if needed. Use this when you want the other windows you left beside it.
- **Shift with Return** brings the window to the display showing Meta-Run and the Activity you are using. On a tabbed display the arriving tile becomes the selected tab.

For a list where Return always pulls, type `pull window here` in Meta-Run and choose {cmd:pull-window-here}. Type part of a title, check the display number and press Return. Escape cancels. See [[windows#displays|how to send a window back]].

A row marked `[WIN]` can also be a buffer in the Lisp editor. Selecting one both finds the editor and selects that buffer. If you remember the shape of a window better than its name, try {key:toggle-mission-control} for an overview. Escape backs out.

## Read the tabs {#categories}

Tab advances through the categories. Hold Shift with Tab to go back. Up and Down walk matches, wrapping at the ends. Page Up and Page Down move eight rows. Each prefix below selects a category even when you open Meta-Run on **All**.

- `!` **Apps** includes native applications, desktop launchers and programs on the executable search path. Try `!calendar` and look at the detail on the row for **Calendar & Agenda**.
- `>` **Cmds** lists named Generix operations. Try `>open-`. Some commands expect an object. [[presentations#command|The Listener and Inspector]] can tell you which kind.
- `#` **Wins** searches windows and editor buffers across Activities, including text in open buffers.
- `@` **Files** searches a bounded collection of home and project files. It also includes text in open files and matches from the folders you chose in [[first-steps#atlas-sources|Atlas]]. Try [[files|File Browser]] if a file is missing.
- `%` **Nyxt** uses cached browser information. It can be empty.
- `?` **Docs** includes documentation, protocols, settings, keymaps, Handbook passages, enabled local Notes and connected SIDE2 chats. Try `?global-wm`. For editing shortcuts go directly to {key:open-settings}.

For [[presentations#shelf|Object Shelf]], use {key:open-object-shelf} or run {cmd:open-object-shelf}. This search shows only pins and recent objects. Prefix characters are literal here, and Return opens the object's actions. Ordinary Meta-Run searches leave out Shelf history. Files can still appear independently under **Files**.

A useful distinction when learning your way around is that `F1` inside the {file:generix/apps/workbench/workbench-ide.lisp|Workbench editor} can show its own editing shortcuts. Meta-Run's **Docs** is a desktop search. This Handbook is a separate book. Opening one doesn't search the others.

## Get back to work {#recover}

- **The keyboard seems to be going nowhere.** Look for a floating Meta-Run box first. Press Escape once if the box is compact or twice if you see the Atlas preview. Then click the window you want and try {key:focus-next-window} to see focus move. A nested desktop only gets the keys the host passes through.
- **I want to close this one thing.** On your own desktop save your work, check the focused title and press {key:close-window}. In a practice window use the inner title bar controls. The host shortcut can close the whole exercise. Generix asks a foreign client to close. A native app can disappear immediately. Don't count on a save dialog.
- **I see an exit confirmation.** Plain Escape cancels it. Return confirms exit. Holding Super with Escape also confirms, even if you've rebound the ordinary quit command. Save your work before using {key:quit-session} to leave the entire desktop. For the practice session [[escape-hatches#nested|quit by mouse]] and check which desktop is asking before you confirm.

## Under the hood

### Why similar rows behave differently {#rows}

The prefix is part of the query. {sym:meta-run-parse-query} trims leading spaces, looks up the first character and returns the category and remaining text. Submit this one form in the Listener. Wrapping the call in `multiple-value-list` makes the second return value visible too.

```lisp
(multiple-value-list (generix.palette:meta-run-parse-query "  #Calendar "))
```

Expect `(:WINS "Calendar")`. Change `#` to `>` and you get `:CMDS`. Change it to `!` and you get `:APPS`. With no prefix it's `:ALL`.

On opening, {sym:meta-run-open-with-prefix} samples context before the chooser becomes the focused window. It prefers a hovered panel object and falls back to a focused surface. {sym:meta-run-refresh-candidates} gathers rows from several sources. Two searches can rank a command differently because a different object was under the pointer.

Look at the action on the chosen row in {sym:meta-run-execute-selected}. A command row dispatches the chosen command with its declared arguments. A window row saves its target ID. The dialog records its own output and the active Activity before dismissal can restore focus elsewhere. The window manager then checks that the target still exists. In compact Meta-Run an unmatched runnable query takes a third path to {sym:%spawn-raw-command}, which supplies the text to `/bin/sh -c`. In Atlas, Return acts only on the previewed result. Running typed shell text requires Shift with Return.

### Does expanding repeat the search? {#atlas-results}

Open Meta-Run and move to the second match. F2 changes the split pane around the retained results. It leaves the ranked list and the original actions in place. In {file:generix/tests/test-atlas.lisp} a test source supplies two passages with the same title. Each has a different destination. Check which one opens after expanding, collapsing and expanding again. The source counts how often the launcher asks it for results.

### What changes after the first search? {#atlas-index}

Try two different queries while the first search is still working. Predict which text you will see when the worker finishes. The worker reads saved lines and builds lists of line numbers for groups of three characters. The launcher uses the shortest relevant list and checks the literal phrase on each candidate line. It always uses the query in the field when the worker finishes. See {file:generix/tests/test-atlas-index.lisp} for the same experiment with a small edition.

The saved sources use {setting:atlas-handbook-p}, {setting:atlas-notes-p} and {setting:atlas-folders}. The last holds a vector of directory names. The worker reads its own copy of the source choices. Changing them discards the active results and prevents an older scan from putting them back.

The two in-memory switches are {setting:atlas-buffers-p} and {setting:atlas-side2-p}. Try changing a buffer with Meta-Run open, then compare the preview with the saved file. The checks in {file:generix/tests/test-atlas-live.lisp} also simulate two endpoints advertising the same agent with the same shell number. Predict which window will take focus before you choose a host.

### Why are there three launchers? {#launchers}

Type `>open-palette` in {app:meta-run}, select {cmd:open-palette} and look at the replacement dialog. Dismiss it with Escape. Repeat with `>open-launcher`. The command {cmd:open-launcher} brings up a third window. Press Escape again.

Compare {app:command-palette} with {app:run-launcher}. The first includes objects such as buffers and settings. The second can launch an installed program. Both share drawing and input machinery in {file:generix/lisp/palette.lisp}. The commands in {file:generix/lisp/session.lisp} each dismiss the other choosers and keep separate window references. A binding that invokes an older command can still get the older dialog. To start Meta-Run on Apps, look for `open-meta-run` with argument `"!"` in [[bindings#find|the global map]].

### Jump to a heading from Lisp {#jump}

Try this in the Listener. The heading lives below the user instructions. Which reading depth opens?

```lisp
(generix.handbook:open-handbook "bindings#lookup")
```

{cmd:open-handbook} follows the existing reader, selects **Keyboard shortcuts** and exposes at least the Lisp hacker section. Try passing the object itself.

```lisp
(generix.handbook:open-handbook (find-setting :window-gap))
```

The reader opens the matching setting in the index. The same operation backs **Find in Handbook** in the Inspector for commands, settings, apps and protocols. A live definition missing from the edition starts a text search. For a presented object such as a Hacker News story, the reader looks for its presentation type. The story's text stays out of the query.

Try a direct index lookup. What is the declared type and default of the setting below? Follow **Read in context** to the [[settings#font|font experiment]]. Now open the setting in the Inspector and compare its current value.

```lisp
(generix.handbook:open-handbook "setting:ui-font-mode")
```

The reader asks {sym:handbook-path} for its local edition. If you're comparing versions, evaluate `(generix.handbook:handbook-path)` and compare the footer with your checkout. The edition contains a snapshot of command help and default keys. The highlighted shortcuts in native prose use the running global map when the page opens. Leave a shortcut open and choose **Reload** to compare it again after a change. **Needs review** means the preview was built from different sources than the last check or the chapter has no recorded check. A reviewed chapter can still differ from code you redefined in memory.

### Why my shortcut stopped working

The floating dialog is a native window with special input handling. {sym:%dispatch-workspace-input} checks for it before ordinary desktop dispatch. Escape closes an open action menu first. Otherwise it collapses Atlas or dismisses a compact dialog. A small set of global actions, including the Meta-Run toggle, quit and media controls, can still get through. Most other keys go straight to the chooser. Rebinding a key in the global map won't make it override that decision.

### Warm pooling and the Minimal Command Strip {#minimal-strip}

Dismissing ordinary Meta-Run hides and retains its native window, off-heap canvas, and GPU texture in a warm pool (`*meta-run-pool-enabled-p*`) instead of tearing them down, while excluding the hidden surface from active window lists, focus traversal, hit-testing, and the Shadow Realm. Reopening Meta-Run reuses the same surface with zero window or texture reallocations; Pure KMS Minimal sessions pre-warm the pool at startup via {sym:warm-meta-run-pool}.

During `--minimal` sessions, compact Meta-Run anchors as a full-width top **Command Strip** directly beneath the 24px top bar (reusing the cached window from {sym:meta-run-pooled-window}), hiding the category chip strip and Atlas buttons until you filter by prefix/Tab or expand with **F2**. On an empty `:all` query in `--minimal` mode, heavy filesystem, `$PATH`, discovery, and external bridge providers are deferred and loaded lazily on the first typed character, category switch, or **F2** expansion so opening the launcher stays sub-10ms even on low-power ARM hardware.

## System design

### What survives a restart? {#atlas-cache}

Atlas keeps numeric lookups in an owner-only file named `generix/atlas/postings-v1.bin` under your XDG cache directory. The lookups can reveal patterns in the text. Treat the file as private. The launcher keeps passage text and actions in memory. On the next start, the first search reads the current sources and checks whether the saved lookups still fit those lines. Atlas rebuilds a missing, damaged or outdated cache locally. If it cannot write the replacement, the status says **memory only** and search still works.

Opening a file uses the Workbench file reader. If you inserted lines above the passage, Atlas can follow a unique exact match. If the line disappeared or moved to several places, search again. An open editor buffer keeps its edits.

When you ask for actions, {file:generix/lisp/atlas-actions.lisp} resolves the selection and looks up [[presentations#atlas-actions|commands for that object]]. A file can be replaced while you decide. The menu checks the file’s identity again before passing it to a command. The replacement test in {file:generix/tests/test-atlas-actions.lisp} keeps the old file under a new name and creates a different file at the original path.

The session thread in {file:generix/lisp/atlas-live.lisp} reads open buffers and checks their revisions before moving point. For conversation searches it shares transcript subscriptions with SIDE2 Chat. The query stays on the desktop. Each result identifies a connection, a shell and a message. Atlas checks them again before switching, then locates the message card by its identifier after layout. A reused shell number alone cannot restore a result.

### Who decides how an application starts? {#launch}

Compare `!calendar` and `>open-calendar` when a Calendar is already open. Selecting the native app and selecting the command can reach the same code. Trace {sym:native-launch-item}. It constructs an opener name from the application name or consults an exception list. It searches registered commands by symbol name. Only when it fails to find one does the action fall back to constructing a new window itself.

That convention makes the common case pleasant and an extension easy to get wrong. An application named `example` with a separate `show-example` command can acquire a second window from the Apps tab even though the command carefully reuses the first one. A command found by name can also expect an argument the palette won't supply.

For a new tool, exercise the native app row, the command row and a second invocation from another Activity. Compare both the number of live windows and which one you can see. Try [[ownership#visibility|the same test on the stock desktop]]. The Calendar and Listener commands both follow the existing window to its Activity through `open-session-tool`. The clock has a different job. It toggles Calendar and can close it on another Activity.

### Where should Handbook look up a key? {#reader}

Look at {file:generix/apps/handbook/edition.lisp|edition.lisp} and {file:generix/apps/handbook/handbook.lisp|handbook.lisp}. The first reads the same data as the offline reader and knows how to ask the live keymap for bindings. The second builds the panel and links it to the rest of the desktop. The standalone command and {sym:open-workbench-handbook} each host that panel. They can remember different chapters without implementing search twice.

A command name alone would give you the wrong answer for `open-meta-run`. The row with `"!"` opens the Apps filter. The ordinary row opens All. The lookup groups chords by command **and argument**. Settings owns the actual rebind. This also explains why the offline book can describe the stock shortcut accurately and still disagree with your machine.

## See also

[[bindings]] · [[windows#find|Find a missing window]] · [[live-lisp#recovery|Recover a Lisp edit]]
