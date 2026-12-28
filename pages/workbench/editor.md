---
id: editor
title: "Which expression did I run?"
label: "Editor"
precis: "Edit a scratch buffer, evaluate a form and follow a Lisp call into the running system."
type: concept
reader: both
status: draft
part: workbench
order: 20
covers:
  - mode:code
  - cmd:switch-workbench-buffer
  - key:switch-workbench-buffer
  - cmd:find-workbench-file
  - key:find-workbench-file
  - file:generix/apps/workbench/workbench-meta-run.lisp
  - file:generix/lisp/palette.lisp
  - mode:settings
  - app:lisp-editor
  - cmd:open-editor
  - setting:editor-font-size
  - setting:editor-line-wrap
  - file:generix/apps/workbench/workbench-settings.lisp
  - file:generix/apps/workbench/workbench.lisp
  - file:generix/apps/workbench/workbench-ide.lisp
  - file:generix/apps/workbench/workbench-jump.lisp
  - file:generix/lisp/editor.lisp
  - file:generix/lisp/editor-completion.lisp
  - file:generix/lisp/editor-view.lisp
  - file:generix/tests/test-editor-completion.lisp
  - file:generix/tests/test-perf-editor.lisp
  - sym:open-file-at-line
  - file:generix/lisp/lisp-structural.lisp
  - sym:buffer-form-at-point
  - sym:workbench-evaluate
  - cmd:toggle-semantic-marginalia
  - cmd:toggle-probe-mode
  - key:toggle-inspection-mode
  - cmd:open-workbench-inspector
  - cmd:open-inspector
  - mcp:wb_ui
  - file:generix/apps/workbench/workbench-marginalia.lisp
  - file:generix/lisp/session-input.lisp
verified: "2026-12-18 generix@83b63cc"
---

# Which expression did I run?

Put the cursor on `+` in `(* 2 (+ 3 4))`. Will Eval give you 7 or 14? There's a second question hiding here. Does that answer depend on what you've highlighted?

## An experiment in scratch {#point}

Use forms you trust. **SANDBOX** runs in another SBCL process with your file access. It can remember earlier definitions. [[live-lisp#processes|Compare process IDs]] if you're unsure which Lisp ran the last form.

1. Press `Ctrl+1` in Workbench for {mode:code}. Press `Ctrl+Shift+P`. Leave the `>` prefix in place, type `New Scratch Buffer` and press Enter on that command. Check for a fresh empty Editor and the **SANDBOX** target. Click **LIVE** to switch it back to **SANDBOX** if needed.
2. Click in the text area. Look for **INSERT**. If it says **NORMAL**, press `i`. Enter these two lines.

```lisp
(* 2 (+ 3 4))
(- 100 1)
```

3. Click inside the sum, then press `Ctrl+Enter`. Expect **14**. Select only the sum by dragging within that line and repeat. The cursor is still inside the same top-level form. Now click inside the subtraction and evaluate again for **99**.

**EVAL FORM** finds the enclosing top-level expression at point, the cursor position. Selecting a fragment won't fence off other operations in that form. **EVAL BUFFER** (`Ctrl+Shift+Enter`) submits both expressions in order. With unfamiliar code, copy the complete expression you intend to run into fresh scratch and review it there.

Click in the first line in Insert and press `Ctrl+E` then `Ctrl+U`. The line's text disappears. `Ctrl+Y` brings the killed text back. This pair uses an editor register. `Ctrl+V` pastes from the desktop clipboard.

## Moving between styles {#styles}

Press Escape to enter Normal. Try `gg` for the top, `j` to move down a logical line and `0` for the start of that line. With wrapping enabled, compare `k` with the Up arrow. The arrow moves one displayed row. `/100` then Enter searches for the number. Press `i` to resume inserting. Use Escape to dismiss an unfinished search or colon command first.

An ordinary Workbench text view starts in Insert and can retain its mode when you change documents. Look at the badge if letters move the cursor or `:` appears in your text. In Insert, `Ctrl+A` goes to line start and `Alt+F` moves forward a word. `Ctrl+C` and `Ctrl+X` are clipboard commands here. Use `Ctrl+Enter` for evaluation even if you're used to a two-stroke SLIME chord.

You can leave these expressions in scratch. [[repl|The live object experiment]] starts in an empty buffer of its own.

## Give scratch a file {#save-as}

A scratch buffer lives in memory. Pick an unused filename in a directory you can write to. Press Escape to enter Normal mode, type `:w ` and the **absolute** path, then Return. The title changes. Edit a line, press `Ctrl+S` and check that file from outside Workbench. The new path is now the file you're editing.

Repeat the experiment from a file you opened in [[workbench-tools|Open File]]. Call it A. Change the first word and use `:write` with a new **absolute** filename B. A relative name follows Lisp’s working directory, even after **Set Workspace Root**. In the practice run a relative name can land in the temporary home and disappear on exit. Read both files. A still has the old word. B has the edit. Another `:w` with no name writes B. With a name, the destination must be new. A refusal keeps the current file and your edits. The embedded file preview and Notes reject alternate paths.

One more test on a disposable B. Change a word there in another program and try `Ctrl+S` in Workbench after making a different edit. Even a change the same length as the old word can trigger **File changed on disk**. Use `:w` with a third, unused absolute path to preserve your buffer before comparing. `Ctrl+Shift+S` deliberately replaces an externally changed local file. See [[notes#conflict|Notes]] for the different rule on remote data.

## Switch buffers or open a workspace file {#pickers}

Press {key:switch-workbench-buffer} or run {cmd:switch-workbench-buffer} in Meta-Run. Type part of the name or path. An asterisk marks unsaved changes. If two buffers have the same name, use a few letters of the directory to narrow the list. Press Tab or an arrow key to select a row and Enter to focus Editor. Escape cancels. This also works when Workbench is stowed.

Press {key:find-workbench-file} (also bound to `Super+Ctrl+P`) or run {cmd:find-workbench-file} to fuzzy-find files across the current workspace and any configured `:atlas-folders`. You can type while it scans. The list includes up to 1,500 regular workspace files (plus up to 512 per Atlas folder) and skips links, version control directories, common build artifacts and simple directory or wildcard rules from local `.gitignore` files. Choose a UTF-8 text file up to 2 MiB; if it's already open, you return to the existing buffer with your edits intact. If nothing matches your query, pressing Enter on a valid path opens an empty Editor buffer targeting that path (written directly on `Ctrl+S`), while a non-path query opens an untitled buffer that surfaces the inline **Save As** bar when you press `Ctrl+S`.

If the directory is wrong, open a file in the desired directory in Workbench and choose **Set Workspace Root** in its command menu. Repeat with a file from the old directory to switch back.

Follow a [[side2#markdown|local Markdown link]] such as `README.md:8:2` from SIDE2. {sym:open-file-at-line} uses one-based lines and columns. A column past the last character lands at the end of that line. An already open file keeps its buffer, including unsaved changes. A remote preview has no local document to save.

## Autocompletion and hover documentation {#completion}

Typing an identifier or keyword in Insert mode automatically opens a floating two-pane completion popup anchored to the cursor (wide views place the candidate list and documentation side by side; narrow embedded views stack them vertically). Press `Ctrl+Space` at any time in Insert mode to trigger or refresh completions manually.

- Move through matches with `Tab` / `Shift+Tab`, `Down` / `Up`, or `Ctrl+N` / `Ctrl+P`, or click a row with the pointer.
- Press `Enter` or `Ctrl+Y` (or click the highlighted row) to accept the selected completion as one undoable edit.
- Scroll long docstrings in the documentation pane with `Ctrl+D` / `Ctrl+U` or `PageDown` / `PageUp`.
- Press `Esc` or `Ctrl+E` to dismiss the popup while staying in Insert mode. A second `Esc` returns to Normal mode.
- In Normal mode, place the cursor on any symbol and press `K` to open a compact hover documentation card showing its signature and docstring (`j`/`k` scroll, `Esc` or `q` close).

For Common Lisp buffers, completions combine symbols from the buffer's package (and any packages configured by the host view) with definitions written directly in the current buffer—including newly written `defun`, `defmacro`, `defclass`, `defstruct`, `defvar`, and custom `def*` forms together with their docstrings. Typing `:` inside a call expression inspects the enclosing operator's `&key` parameters (from either the live image or a buffer-local definition) and offers keyword names with their defaults. For non-Lisp files with an attached language server (`[LSP]` in the IDE drawer), Workbench queries `textDocument/completion` and `textDocument/hover` asynchronously through the same popup.

## Follow a call and come back {#jump}

In a source checkout, revisit [[workbench#examiner|the Docs command]] and open its source. Click in the name `display-docs` in the command body. Press `Alt+.` and look for the function definition. `Alt+,` returns to the saved line and column of the caller. Try `Ctrl+Shift+O` in Editor for an outline of definitions in this file.

A name written into a buffer doesn't by itself make a definition available to the running image. If the jump misses, check the symbol, package and whether that version is loaded. For text you haven't loaded, try `Ctrl+P` and type `@` followed by part of the name to search the current buffer. Cancel with Escape.

## Under the hood

### Try a lookup {#lookup}

Make an unsaved edit and switch away. Predict whether searching for the same file by path will replace the buffer. In the Listener, evaluate `(generix.workbench:workbench-workspace-root)` to check the search scope. Reopen the path with {key:find-workbench-file} and look for your edit. In {file:generix/apps/workbench/workbench-meta-run.lisp}, follow the pathname check before and after the worker reads the file.

### What the evaluator receives {#submission}

Start at {sym:workbench-evaluate} in {file:generix/apps/workbench/workbench.lisp}. The Workbench gets the buffer from its retained Editor view. It rescans up to the first 30 lines for a simple `(in-package ` prefix after leading spaces or tabs. This is a text heuristic with a `CL-USER` fallback. Put the declaration on its own line near the top or qualify symbols explicitly.

{sym:buffer-form-at-point} in {file:generix/lisp/editor.lisp} returns source text and the first and last lines. It uses the Lisp reader with reading suppressed and reader evaluation disabled to find boundaries. A large buffer allows a local scan with a full scan on ambiguity. Whitespace can resolve to a nearby form. Click inside the intended expression.

The Workbench submits that text with the current revision. A Guided Tour buffer has its own lesson evaluator. The Workbench still checks one active job slot before submission. If you get **Evaluation in progress**, check the Debugger drawer for a stopped job before submitting again.

Try changing a line while a slow evaluation is under way. `remember-result` logs the completed value to Output but attaches an inline chip only for a matching revision. Undoing an edit restores text, so evaluate the restored form again for a current result. A missing chip says little about whether side effects occurred.

### Two editors and one long line {#views}

Try `>open-editor` in Meta-Run. The {cmd:open-editor} command finds a standalone {app:lisp-editor}. Look at its list of buffers. The scratch buffer you made in Workbench belongs to the other window. If you open the same file in both places, check which copy is newer before saving.

Find `editor-core` in {file:generix/lisp/editor.lisp}. Both the standalone app and the Workbench's `ui-code-view` inherit cursor movement and display preferences from this class. To see one shared decision, look for **Soft Line Wrap** in **Editor & Notes** under {mode:settings} (`Ctrl+7`). Read {setting:editor-line-wrap} before and after toggling it. A long line breaks across rows without acquiring any newlines. Restore the original value. This is a desktop setting and can be saved as soon as you change it.

Font size follows a different rule. In {file:generix/apps/workbench/workbench-settings.lisp}, compare the `:code` and `:notes` branches of `workbench-set-font-size`. Setting Editor size there updates both its view and {setting:editor-font-size}. Adjusting Notes changes its view. Each view can keep a local override, including one restored with Workbench state. `editor-effective-font-size` consults that override before it falls back to the desktop value. To diagnose two sizes, compare the views before changing the default again.

Follow [[agent-tools#practice|the practice connection check]] first. Attach explicitly to `P/run/generix/workbench-mcp.sock` under the printed temporary home. Confirm `wb_status.socket_path` matches before continuing.

To diagnose a size difference from an attached client, call {mcp:wb_ui} with `{}` and compare `fonts.code` and `fonts.notes`. With permission to change a practice profile, send only `{"fonts":{"notes":16}}`, then restore the recorded pixel size. This restores the appearance and can leave a local override. The tool checks the requested sizes together before applying them. Avoid `scale_all` for this test. It sets an absolute pixel size across several controls, including the desktop UI and SIDE2 terminal. A second call with a single size can't restore a mix of earlier values.

Try `(list ")")` in the standalone editor. Put point on the opening parenthesis, then on the closing one inside the string. Only the final parenthesis closes the list. When the editor redraws, `find-matching-paren` in {file:generix/lisp/lisp-structural.lisp} can skip parsing at an ordinary letter or the end of a line. At a parenthesis it needs the surrounding Lisp syntax to decide what counts.

Change the wrap width, then repaint without typing. In {file:generix/lisp/editor.lisp}, `editor-paint-rows` lets each view reuse its visible rows and line numbers until the buffer, scroll position or wrapping changes. Mouse-wheel scrolling in both standalone {app:lisp-editor} and Workbench's `ui-code-view` scrolls freely past the cursor without snapping back on repaint, accumulates fractional smooth-scroll deltas, and invalidates only the editor's damage rectangle (zero full-root layout passes). Workbench and the embedded preview in {file:generix/lisp/editor-view.lisp} draw [[ui-toolkit#pixels|ranges of the original lines]]. Look in {file:generix/tests/test-perf-editor.lisp} for the cost of repeating those paints.

### Read the margin without running the buffer {#margin}

Make another scratch buffer and type this line. Leave the evaluation target alone.

```lisp
(cl:mapcar #'cl:1+ '(2 3))
```

Place the cursor inside `mapcar` and open **Margin** with `Ctrl+Alt+M` or **Toggle Semantic Marginalia** in the Workbench palette. Look for **SYMBOL UNDER CURSOR**, **FUNCTION** and **COMMON-LISP**. Move the cursor to the first column. **BUFFER & FILE** counts the line from 1 and the column from 0. Move back into the name. If the card seems stuck, move the mouse out of the drawer.

Try **Inspect Symbol**. Expect the symbol in the Workbench Inspector. This is the same destination as {cmd:open-workbench-inspector} with a supplied object. The nearby **Eval Buffer** chip runs the entire buffer. Even with **SANDBOX** selected, the margin takes its symbol information from the desktop image. A function defined only inside a worker can run successfully there and remain unresolved here.

Reopen Margin and try a different inspection path. Arm one-shot inspection with {key:toggle-inspection-mode}. Press Escape to practise cancelling it. Arm it again, release the modifiers and left-click the `mapcar` chip. Look for the separate Inspector opened by {cmd:open-inspector}. If you encounter {cmd:toggle-probe-mode} in older instructions, it calls the same one-shot toggle. Calling both in succession disarms it. Follow `inspect-at-point` in {file:generix/lisp/session-input.lisp} to see how the desktop intercepts the press and asks the widget for its object.

Follow {cmd:toggle-semantic-marginalia} into {file:generix/apps/workbench/workbench-marginalia.lisp}. In Editor, `%marginalia-signature-values` tracks the buffer, revision, cursor, modified flag and evaluation target. `refresh-marginalia-pane` can skip an unchanged card or defer a rebuild while you're pointing into it. Otherwise a button could disappear between press and release. With Margin selected, the toggle closes the drawer.

### Completion providers and zero-allocation popup caching {#completion-internals}

The completion popup lives in {file:generix/lisp/editor-completion.lisp} on `editor-core`, so both Workbench's `ui-code-view` and standalone embedded `ui-editor-view` widgets share the same renderer, ranking, and key handling. Candidates use a lazy `completion-candidate` struct: ranking runs across symbol names first, and `sb-introspect:function-lambda-list` plus `documentation` are resolved only when a candidate is selected or rendered.

Hosts attach one or more `completion-provider` instances via `editor-completion-providers`:

- `make-lisp-completion-provider` inspects live SBCL packages, parses top-level buffer definitions via `scan-buffer-definitions` without invoking `cl:read` or interning symbols, skips string literals and comments, and extracts `&key` defaults for enclosing calls.
- `make-callback-completion-provider` bridges asynchronous backends. In {file:generix/apps/workbench/workbench-ide.lisp}, `ide-make-lsp-completion-provider` and `ide-install-completion-providers` connect it to `lsp-request-completion` and `lsp-request-hover` in {file:generix/lisp/lsp-client.lisp}. Each trigger increments a generation counter on the popup state so late LSP responses after typing or dismissal are discarded safely.

`render-editor-completion` caches all formatted ASCII row labels, badges, wrapped signatures, and wrapped docstring lines on the popup state and rebuilds them only when selection, scroll offset, or viewport width changes. Steady-state repaints allocate 0 B whether the popup is closed or open (verified in {file:generix/tests/test-editor-completion.lisp}).

### Where a key went {#keys}

If the desktop passed the key to Workbench, trace the enclosing app before looking up the editor binding. Try `Ctrl+Shift+B` twice with Editor focused. The rail hides and returns. You'll also find that chord attached to the system browser in `ide-handle-code-key` in {file:generix/apps/workbench/workbench-ide.lisp}. The Workbench around method consumes it first. Likewise `Ctrl+Alt+B` toggles the slim rail before the IDE can move backward over an expression.

The view itself handles an active prompt, an open completion or hover popup, definition jumps and the IDE hook before many ordinary keys. When the completion popup is open, `Tab` and `Shift+Tab` cycle candidates; once dismissed, `Tab` returns to focus traversal. Use `Alt+I` for Lisp indentation. Keys that reach `editor-handle-key` still have to pass selection, clipboard and prefix handling. The shared editor has `Ctrl+C` prefix maps. The host decides whether it uses them through `editor-chords-p`.

## System design

### Who owns the search?

The chooser in {file:generix/lisp/palette.lisp} ranks the supplied rows. It treats punctuation literally and has no shell fallback in these two modes. Workbench owns the documents. It bounds the directory walk and file reads on a worker and installs results on the session thread. Cancelling the picker prevents a late scan from replacing a newer menu.

### Three ways to find code

The Examiner follows a **declaration**. For Lisp, `ide-jump-to-definition` asks the image about a **symbol**, tries a definition with a pathname and has a fallback through the editor's source lookup. Other languages need a ready language server for this route. Quick Jump's `@` in {file:generix/apps/workbench/workbench-jump.lisp} searches **buffer text**. A renamed function can therefore appear under its new name in one place and its old name in another.

Follow a single edit through this division of labour. A buffer owns lines, point, undo and revision. The view owns Insert or Normal and any pending chord. The host decides where to save and what to run. To add a motion that should work in both Editor and Notes, check the shared keymaps and both hosts for earlier handlers. To change how a note is saved, start at [[notes|the Notes save method]]. Changing a keymap there would miss menu actions that call the same save method.
