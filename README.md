# Generix Handbook

**[Read Inside CHROMA Studio on GitHub](examples/CHROMA.md) · [Download the interactive book](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/chroma.html)**

Click one green slime and turn it yellow. All four slimes change color. Export the cartridge and they come back green. Which copy did you edit?

The first book follows a game through [Generix](https://github.com/cl-LILAC/generix), a Common Lisp desktop. **CHROMA Studio** is the application. **CHROMA** is the language you use to build a cartridge. The twelve chapters take you from reading a sprite record to writing a game, adding a desktop tool and reproducing a bug involving two windows and two different games.

## Where to start

**For a first read, try [1](examples/CHROMA.md#chapter-chroma) → [3](examples/CHROMA.md#chapter-studio-anatomy) → [4](examples/CHROMA.md#chapter-studio-frame) → [12](examples/CHROMA.md#chapter-studio-design).** Pick a slime, take the window apart, trace one press of Right and predict which game a palette edit will change.

| I want to… | Read |
| --- | --- |
| Change a shortcut and put it back | [2 · Desktop bindings, Studio keys and game buttons](examples/CHROMA.md#chapter-studio-keys) |
| Know what loading Lisp can change in an open window | [3 · Construct two windows on the same machine](examples/CHROMA.md#chapter-studio-anatomy-experiment) |
| Understand the compiler and make a game | [5 · Follow an instruction into ROM](examples/CHROMA.md#chapter-chroma-cartridge) and [6 · Build Latch](examples/CHROMA.md#chapter-chroma-game) |
| Turn one slime red, or make a live edit stick | [7 · Sprite palettes](examples/CHROMA.md#chapter-studio-palette) and [8 · Patch a running game](examples/CHROMA.md#chapter-studio-live) |
| Catch something invisible between frames | [9 · Debug and rewind](examples/CHROMA.md#chapter-studio-debug) and [10 · Measure it through MCP](examples/CHROMA.md#chapter-studio-automation-timer) |
| Decide where new behavior belongs | [11 · Add a Workbench drawer](examples/CHROMA.md#chapter-studio-extension) and [12 · Trace an edit to the wrong program](examples/CHROMA.md#chapter-studio-design) |

Open the downloaded HTML file in a browser. Press **/** to search the entire book. **User** gives you the steps. **Lisp hacker** adds the implementation. **System designer** shows the full chapter. Select a highlighted name for its definition, default bindings or source. In chapter 3, try both **MAKE** buttons in the picture.

[![The interactive reader identifies the palette editor widget in a real Studio capture.](examples/reader.png)](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/chroma.html)

Both editions are drafts. The figures come from offscreen Generix widgets and SameBoy. The HTML includes the pictures, examples and small interactive demonstrations. It opens offline, never runs Lisp and never connects to your desktop. Source links open GitHub. Review live examples before running them in Generix.

## Run the examples and checks

Start in the Handbook checkout. The command-line reader uses SBCL with ASDF, Git and a shell with `realpath`. It has no Quicklisp dependencies.

```sh
make test lint
bin/lilac-handbook lookup palette
bin/lilac-handbook which defchroma-program
bin/lilac-handbook which generix/apps/gbc-studio/studio-ui.lisp:3478
bin/lilac-handbook show studio-live --reader hacker
```

Without a registry snapshot, lint checks structure and cross-references between chapters. The text reader leaves desktop references visible. To resolve them and run the examples, use trusted sibling checkouts. These are the revisions used for this edition. If you already have the sources, set `GENERIX_DIR` and `CL_SIDE2_DIR` to their directories.

```sh
git clone https://github.com/cl-LILAC/generix.git ../generix
git clone https://github.com/cl-LILAC/cl-side2.git ../cl-side2
git -C ../generix checkout --detach 91d4aed
git -C ../cl-side2 checkout --detach 7bd0aa5
make integration
make preview
```

`make integration` loads the checkouts in private Lisp processes. It checks the bindings, compiler, editor and inspector, and runs [the window tour](examples/window-tour.lisp) and [the two-window experiment](examples/two-windows.lisp). With no emulator library it runs the mock checks and reports the gameplay checks it skipped. The tests compare listings with reviewed fixtures. They never evaluate Markdown as Lisp.

### Exercise the emulator

For the Linux build, install a C toolchain, Make, RGBDS and Python 3.10 or newer. Build the boot images before the Generix shim.

```sh
git clone https://github.com/LIJI32/SameBoy.git ../SameBoy
git -C ../SameBoy checkout --detach ea667ad
make -C ../SameBoy lib bootroms
make -C ../generix gbc SAMEBOY_DIR="$(realpath ../SameBoy)"
make emulator-test
```

This also runs [the private MCP client](examples/studio_probe.py) with A held and tapped, with and without watchpoints. It requires the real emulator. The UI checks exercise offscreen widgets. They leave compositor routing and your desktop’s active bindings to the walkthroughs. See [setup notes](examples/CHROMA.md#chapter-chroma-no-libsameboy) if the game never starts.

### Build a reading copy

- `make check` refreshes the registry from both checkouts and checks chapter references. `make snapshot` refreshes only the local cache.
- `make preview` uses `base64` and writes `build/index.html`, `build/CHROMA.md` and `build/handbook.json`. `make export` writes the JSON alone.
- `make edition-test` checks the browser at six widths, then verifies the Markdown links, selected source lines, screenshots and bundled examples against the checkout. Use a clean Generix revision, Node 18 or newer and Chrome. Set `CHROME` to the browser executable if needed.
- `make edition` runs those checks and updates the reading copies and reader screenshot under [examples/](examples/). Edit the chapter sources in [pages/](pages/). To refresh the underlying figures separately, run `HANDBOOK_CAPTURE=1 make emulator-test` and review `build/captures/` before copying its images and measured widget bounds to [examples/figures/](examples/figures/).

The [parser](src/parser.lisp) keeps source locations and reading layers. The [registry extractor](src/extract.lisp) reads definitions and defaults from the checkout. The [resolver](src/resolver.lisp) connects those names to the chapters. The [GitHub edition](src/book.lisp) and the [offline reader](preview/reader.js) share that checked source.
