---
id: presentations
title: "What did I click?"
label: "Presentations"
precis: "Take a command off the screen, ask it for help and pass it back to Lisp."
type: concept
reader: both
status: draft
part: desktop
order: 40
covers:
  - presentation:presentation-object
  - cmd:toggle-xray-mode
  - cmd:toggle-hover-peek
  - setting:hover-peek-mode
  - file:generix/lisp/litho-overlays.lisp
  - app:presentation-listener
  - app:object-inspector
  - cmd:open-object-shelf
  - cmd:open-inspector
  - file:generix/lisp/object-shelf.lisp
  - sym:item-pinned
  - file:generix/lisp/presentation-menu.lisp
  - file:generix/lisp/session-chrome.lisp
  - file:generix/lisp/atlas-actions.lisp
  - sym:presentation-menu-applicable-commands
  - sym:presentation-menu-open-at
  - sym:open-presentation-menu
  - file:generix/tests/test-object-shelf.lisp
  - cmd:open-listener
  - cmd:inspect-anything
  - cmd:splice-pathname
  - sym:present-object
  - sym:inspect-object
  - sym:find-commands-for-type
  - sym:invoke-command
  - file:generix/lisp/apps.lisp
  - file:generix/lisp/session.lisp
  - file:generix/lisp/protocol.lisp
verified: "2026-12-22 generix@9e3a6c7"
---

# What did I click?

The File Browser has a **Splice** button. Suppose you want to know where it sends a file. You could try the button on a file. You can also pick up the command itself, ask it for its instructions and follow it to its definition.

## Ask a command for help {#command}

Press {key:open-listener} to open the {app:presentation-listener}. Click the input beside `CL-USER>`. Use an empty field and press Return after each complete expression. The Listener evaluates Lisp in the running desktop. The examples here read information from it.

```lisp
(find-command 'generix.file-browser:splice-pathname)
```

Look for a little button reading `#<COMMAND SPLICE-PATHNAME>`. This is a **presentation**. Behind the label is an object, in this case the description of a command registered with Generix. Looking up that description leaves your files alone.

Hold Super and right-click the button without dragging. The {app:object-inspector} should show the command name, a keybinding hint, arguments, documentation and **EDIT SOURCE**. Look for `FS-ENTRY` in the arguments. The documentation mentions both Listener and Workbench. Keep that in mind when you try [[files#splice|Splice in the File Browser]].

Choose **FIND IN HANDBOOK**. Which chapters use this command? Try the same route from a setting or an application descriptor. The results depend on the installed edition. Return to the Inspector when you’re done.

If you have the matching source checkout, **EDIT SOURCE** asks the editor to open the recorded file and find the command by name. You can also search for `(define-command splice-pathname` in {file:generix/apps/file-browser/file-browser.lisp}. Leave the definition alone for now.

You can reach the same command from [[first-steps#atlas-actions|Meta-Run]]. Type `>splice-pathname`, highlight the command and press **F4**. Choose **Inspect result**. Check that the Inspector still lists `FS-ENTRY` as the argument.

## Keep an object for later {#shelf}

Choose **Pin to Shelf** on the command you inspected. You can also right-click a presentation that supports pinning and choose the same action. Close the Inspector, press {key:open-object-shelf} and type `splice-pathname`. Press Return to see the actions. Choose **Inspect** to get back to the command. Escape cancels the menu.

Try this with a [[pixels#bands|color picked in Image Viewer]]. Search for the hex digits, including the leading `#`. Choose **Inspect** and check the alpha and bevel ramp. This route leaves your clipboard alone. The Shelf keeps the sampled color even after you close the image.

Try [[conductor#live|playing the swatch in Afterimage]]. When a pin changes the order or contents of the board, {sym:item-pinned} tells an armed Conductor patch. Browsing Recent and pinning the first pin again leave the patch alone.

Press {key:open-inspector} and use **Shelf** to show or hide the sidebar. Up and Down move through the list. A row displays its details alongside the list. Return on a group of [[files#image|file previews]] expands or folds it. Return on an object opens its actions. **Remove** or Delete forgets the selected row and leaves the source file alone. **Clear Recent** leaves the pins in place.

Recent holds up to 256 objects, newest first. Native text copies, color picks and file selections can add entries. **Pause** stops automatic additions. See [[clipboard#history|clipboard history and privacy]] before enabling capture from external apps. Locking clears Recent and turns off external capture. Up to 128 pins survive locking. Both lists end with this session.

If a file has gone missing or another file has taken its place, review the path in File Browser and pin the new entry yourself. A live Lisp reference can expire when the last owner lets it go. Remove an unavailable row when you no longer need it.

## Use the button as an argument {#splice}

Return to the Listener. If the button has scrolled away, repeat the lookup. Click the input, type the following fragment and add a space. Wait before pressing Return.

```text
(command-documentation
```

Middle-click the command button. The input now ends in something like `(%obj 1)`. Click at the end of the input and add one closing parenthesis. Your number may differ. Check the whole expression before submitting it.

```lisp
(command-documentation (%obj 1))
```

You should get the sentence you read in the Inspector. The words came from the same object both times. To test that claim, substitute your number in this next expression.

```lisp
(eq (%obj 1) (find-command 'generix.file-browser:splice-pathname))
```

Expect `T`. Two objects can print alike. For these command descriptors, `eq` asks whether both expressions returned the same object.

**If the expression looks wrong**, clear the input and start again. A splice appends to the end of the current string, even if the caret was in the middle. Left-clicking a result with a focused, nonempty input can also splice. With an empty input a left click on this command inspects it. Window buttons in the Listener can instead focus a window.

**If the number stops working**, splice again. Each Listener keeps up to 128 objects by default. A new Listener has its own numbering. A lookup that misses can even fall through to the desktop HUD's table. Save the lookup by command name if you need a repeatable expression.

## Under the hood

### Where do the rows come from?

The session owns the collection in {file:generix/lisp/object-shelf.lisp}. A method on `generix.shelf:describe-item` opts a type into pinning. Use a detached value for a small sample and a weak reference for a live object. Returning no description declines the pin. The separate `record-use` method lets a type opt into Recent on inspection. The round trip in {file:generix/tests/test-object-shelf.lisp} exercises a color, forty file previews and a replacement while the menu is open.

### What makes a hover card appear? {#peek}

With the pointer over a presentation, distinguish the hint strip from the little card that can appear after a pause. To try the card with the stock settings, toggle {cmd:toggle-xray-mode} with {key:toggle-xray-mode}. Move back over a command and hold still for half a second. Look for the geometry labels and a description of the object. Toggle again to leave things as you found them.

If the card doesn't appear, read `(setting-value :hover-peek-mode)` in the Listener. In {file:generix/lisp/litho-overlays.lisp}, `hover-peek-enabled-p` combines {setting:hover-peek-mode} with the current theme, the X-Ray switch and a master enable flag. The stock `:xray-only` follows X-Ray. `:off` suppresses the card. Even `:always` requires a Lithograph theme. {cmd:toggle-hover-peek} can change and save the preference. It alternates between `:always` and `:xray-only`, so use Settings to restore `:off`.

### Change the label for one call

Use your number again. Run each expression separately.

```lisp
(let ((*print-case* :downcase)) (nth-value 1 (present-object (%obj 1))))
```

```lisp
(nth-value 1 (present-object (%obj 1)))
```

Expect `"#<COMMAND splice-pathname>"` and then `"#<COMMAND SPLICE-PATHNAME>"` with the default printer settings. The command name is a Lisp symbol. The method prints it with `~A`, so it honors the printer setting in effect during the call. The surrounding letters are literal text. The `let` binding ends on exit. The original button keeps the label it received earlier.

Why `nth-value 1`? In {file:generix/lisp/protocol.lisp}, the generic function {sym:present-object} returns two values. The first names the presentation type, here `DESKTOP-COMMAND`. The second is the label. Common Lisp numbers these values from zero. The Listener ordinarily takes the first result of an expression. Wrap the call in `multiple-value-list` to take both.

In {file:generix/lisp/session.lisp}, {sym:session-eval-listener-input} binds the reader's package to `GENERIX.SESSION` despite that `CL-USER>` prompt. This is why the shorter names in these examples work. It reads one form, evaluates it and asks `%collect-presentation-specs` for objects it can display. Try this.

```lisp
(list 17 (%obj 1))
```

The printed value contains two elements. The history row offers one button. When a list has no presentation of its own, the collector looks at each element and keeps those with both a type and a label. The integer has neither in this example. The history entry stores the actual command descriptor alongside its type and label. Middle-clicking passes that descriptor to {sym:listener-app-splice-object}, which stores it under the number you used.

### What makes a command applicable? {#applicable}

At the root of the type tree is {presentation:presentation-object}. A command willing to accept anything there can be offered much more widely than a file operation. The command descriptor has type `DESKTOP-COMMAND`. The argument that the command expects has type `FS-ENTRY`. To ask which commands accept Lisp source files, start with the **file's** presentation type. Try this as one expression.

```lisp
(find 'generix.file-browser:splice-pathname (find-commands-for-type 'generix.file-browser:fs-lisp-file) :key #'command-name)
```

The same button should appear. Replace `splice-pathname` with `shell-at-directory`. You get `NIL`. Change `fs-lisp-file` to `fs-directory` as well and the shell command appears.

Follow {sym:find-commands-for-type} in the protocol file. For each registered command it reads the type on the first argument. {sym:presentation-subtypep} walks from the supplied type toward its parents. A Lisp file reaches `FS-TEXT-FILE`, then `FS-ENTRY`, then `PRESENTATION-OBJECT`. A directory reaches `FS-ENTRY` by a different route.

Look in {file:generix/apps/file-browser/fs-ops.lisp} for two declarations of `fs-lisp-file`. The class declaration helps Lisp select a method on a real object. The presentation type declaration supplies a parent to the command search. The file presentation method deliberately returns the class name, which makes these two descriptions agree here. For the command you inspected, the class is `COMMAND-DESCRIPTOR` and the presentation type has a different name.

## System design

### Who decides what you can do? {#atlas-actions}

Select a Lisp file in [[files|the Browser]] and press **Inspect**. The Inspector offers **Edit source**. Where did **Splice** go? The registry accepts that file.

In {file:generix/lisp/apps.lisp}, the Inspector gives {sym:inspect-object} a target and a pane. The file method in `fs-ops.lisp` builds rows for the path, kind, byte count and mode. It adds the actions from `entry-commands`. The Lisp file method lists **Edit source**. The directory method lists **Browse directory** and **Open in Shell**. These are choices about the task at hand. The Browser also uses that list for its preview and adds its own buttons. The Workbench uses the registry in `%marg-command-chips-for` in {file:generix/apps/workbench/workbench-marginalia.lisp}. It filters out commands needing extra arguments and takes up to five candidates.

Repeat the command search with `generix.file-browser::open-in-gbc-studio` and `fs-lisp-file`. The double colon reaches an internal symbol in this build. You get a candidate because the command takes an `FS-ENTRY`. Leave it unexecuted. The preview does a further check with `rom-file-entry-p` before offering CHROMA Studio for a cartridge file.

What does **F4** offer on that Lisp file in Meta-Run? In {file:generix/lisp/atlas-actions.lisp}, Atlas asks {sym:presentation-menu-applicable-commands} for commands taking one specific argument. It includes inherited types. It applies the Browser’s cartridge check too. You should see **Splice Pathname** alongside **Edit Lisp File**. Choosing one passes the file object to the command.

The desktop’s {sym:open-presentation-menu} passes the rows to {sym:presentation-menu-open-at} in {file:generix/lisp/presentation-menu.lisp}. The optional `:actions` argument supplies a complete menu, including its header. A row can bind a local key and supply a function of no arguments. The menu closes and checks the target before running the function. Without custom rows, a presentation keeps its usual command and object actions.

{sym:invoke-command} looks up a registered name and calls its current function. It doesn't perform that filename check or run the presentation type search. A caller can also supply too few arguments. When adding an operation, use the type hierarchy to make it discoverable, choose where to show it and put essential checks in the operation itself. Test a direct call as well as the button.

### Why a hint can disagree with a click

A pointer has a separate route through the system. In {file:generix/lisp/session-chrome.lisp} the desktop asks a widget for {sym:ui-mouse-doc}. Another path asks {sym:describe-pointer-actions} about the object. Both can supply a label and hints for three buttons. You can ask the object directly in the Listener.

```lisp
(multiple-value-list (generix.theme:describe-pointer-actions (%obj 1)))
```

For this command the last hint says `Edit Command Source`. A Super right-click took you to inspection. For the actual gesture follow `inspect-at-point` in {file:generix/lisp/session-input.lisp}. It finds the widget under the pointer and asks its host to inspect the attached object. An ordinary middle press gives widgets and their parents a chance to handle it before the host supplies its default. [[files#routing|Follow a file through that choice]] to see a widget use the opportunity to change what you receive.
