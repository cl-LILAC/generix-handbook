# Generix Handbook

**[Read The Generix desktop](examples/DESKTOP.md) · [Download both books as one searchable HTML file](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/handbook.html) · [Read Inside CHROMA Studio](examples/CHROMA.md)**

Click the clock in [Generix](https://github.com/cl-LILAC/generix). Pick a date. Open Calendar again from the keyboard. How many windows do you have? Which Lisp object remembers the date? What happens if you repeat the command on another workspace?

[Start at the clock](examples/DESKTOP.md#chapter-inside-generix). By the end of the first chapter you can ask the running desktop those questions. In [the last chapter](examples/DESKTOP.md#chapter-ownership) you'll see why three ways of finding the same window can give you three different results.

[![The Handbook's desktop reader with the clock selected in a real Generix workspace.](examples/desktop.png)](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/handbook.html)

**Want to try it?** On a Linux Wayland desktop, [build the two native libraries](CONTRIBUTING.md#try-the-desktop) and run `make try-desktop` here. It opens Generix in a window with a temporary home and a Listener. Try a shortcut, change a font, then close the window. The next run starts fresh. Use sample data because programs can still reach files outside that home.

## Read for a purpose

For a first tour, try [the clock](examples/DESKTOP.md#chapter-inside-generix), [the launcher](examples/DESKTOP.md#chapter-first-steps), then [the object behind a button](examples/DESKTOP.md#chapter-presentations). Stop there and try predicting what a middle click in [File Browser](examples/DESKTOP.md#chapter-files-splice) will send and where it will go.

| Question | Where to go |
| --- | --- |
| How do I change this binding again? | [Look up a default](examples/DESKTOP.md#chapter-bindings-stock) · [Move a spare and undo it](examples/DESKTOP.md#chapter-bindings-move) · [Restore a missing key](examples/DESKTOP.md#chapter-bindings-restore) |
| What does the red lamp mean? | [Read the Front Panel](examples/DESKTOP.md#chapter-front-panel-lamps) |
| Where did my window go? | [Find it by name](examples/DESKTOP.md#chapter-first-steps-find) · [Ask the window manager](examples/DESKTOP.md#chapter-windows-inventory) |
| Why did this setting change back? | [Check both startup files](examples/DESKTOP.md#chapter-settings-save) · [Recover from a load error](examples/DESKTOP.md#chapter-settings-partial) |
| Can I reload this? | [Compare SANDBOX and LIVE](examples/DESKTOP.md#chapter-live-lisp) · [Follow a reload](examples/DESKTOP.md#chapter-world-reload) · [Check what survives login](examples/DESKTOP.md#chapter-world-precedence) |
| Which component should own a change? | [Trace client and daemon responsibilities](examples/DESKTOP.md#chapter-world-handoff) · [Compare three openers](examples/DESKTOP.md#chapter-ownership-routes) · [See the investigations](INVESTIGATIONS.md) |
| How do I use the everyday apps? | [Calendar and daily notes](examples/DESKTOP.md#chapter-calendar) · [File Browser](examples/DESKTOP.md#chapter-files) · [Screenshots](examples/DESKTOP.md#chapter-screenshots) |

**Before trying edits on this revision**, keep File Browser's [bounded text preview](examples/DESKTOP.md#chapter-files-save) read-only. If startup reported a configuration error, [back up the settings files](examples/DESKTOP.md#chapter-settings-partial) before making any changes. Check the [scope of Calendar deletion](examples/DESKTOP.md#chapter-ownership-identity) before removing a repeating event.

## One reader, three depths

Open the downloaded file locally. **User** gives the steps and expected results. **Lisp hacker** adds experiments and implementation. **System designer** shows the whole chapter, including what can go wrong and where a change belongs. The GitHub books include all three in reading order.

Press **/** to search both books, including deeper sections and the stock global keymap. Try `Super+r`. Select a highlighted name for its definition, bindings or source. Explore the clock in the first picture, then try **Where will C go?** in the window chapter. Generix computes the example layouts when the book is built.

The offline reader contains the pictures, examples and diagrams. It can’t execute Lisp or connect to your desktop. Following a source link opens GitHub. Read live examples before running them yourself.

## Inside CHROMA Studio

Click one green slime and turn it yellow. All four change color. Export the cartridge and they come back green. Which copy did you edit?

[CHROMA Studio](examples/CHROMA.md) is the application. CHROMA is the language. In this second book, [pick a sprite](examples/CHROMA.md#chapter-chroma), [take the window apart](examples/CHROMA.md#chapter-studio-anatomy), [trace one press of Right](examples/CHROMA.md#chapter-studio-frame) and [build a game](examples/CHROMA.md#chapter-chroma-game). Then [add a Workbench tool](examples/CHROMA.md#chapter-studio-extension) and [follow an edit to the wrong program](examples/CHROMA.md#chapter-studio-design).

[Download the standalone Studio reader](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/chroma.html) · [See the interactive Studio window](examples/reader.png)

## Using a different revision?

These are draft books. This edition uses [Generix 12362c3](https://github.com/cl-LILAC/generix/tree/12362c3a4d644205f8545a792a157167ae9a9d1d), [cl-side2 7bd0aa5](https://github.com/cl-LILAC/cl-side2/tree/7bd0aa5175b1dfc2a360802c11b00df9cdf21ad2) and [LILAC OS 04f60be](https://github.com/cl-LILAC/lilac-os/tree/04f60bedc3e0a605d3c4e4b399b5fb74b8a3169b). The instructions describe those sources and stock bindings. Your running image can differ.

From a Handbook checkout with SBCL, Git and sibling sources, use `make drift` for Generix or `make drift-os` for LILAC OS. The report compares commits with the [published source ranges](evidence.sexp) without loading the new code. For a reverse lookup even without the sources, try `bin/lilac-handbook which lisp/world.lisp:157`.

[Build, test or update a book](CONTRIBUTING.md) · [Review the evidence and proposed fixes](INVESTIGATIONS.md)
