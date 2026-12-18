# Generix Handbook

One person, three questions. **How do I use this? What can I change while it runs? Which component owns the behavior?**

[Download the offline CHROMA reader](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/chroma.html) · [Read the Markdown draft](pages/chroma.md) · [Explore Generix](https://github.com/cl-LILAC/generix)

Open the downloaded HTML in a browser. Move the **R5** slider to see why four sprites change color together. Switch to **Lisp hacker** to inspect the live palette edit. Choose **Designer** and switch between Studio and MCP to trace both paths into the same writer. Select any highlighted reference to see its definition and source revision.

[![The offline Handbook showing the Slime Arena palette illustration and reading controls](examples/reader.png)](examples/chroma.html)

The slider illustrates a shared palette. The reader runs offline and never evaluates Lisp. Source links open the matching Generix revision on GitHub. The walkthrough remains a draft until a human reader promotes it.

## Run the tools

The CLI needs SBCL with ASDF, Git and a POSIX shell with `realpath`. It has no Quicklisp dependencies. Run these commands from this checkout.

```sh
make test
make lint
bin/lilac-handbook lookup palette
bin/lilac-handbook which generix/apps/chroma/goal-game.lisp:42
bin/lilac-handbook show chroma --reader designer
```

With no snapshot, lint checks page structure, links and selected writing rules. The text reader leaves unresolved references visible. With a snapshot it resolves shortcuts, apps, commands, settings, symbols, modes, Tour cards, MCP tools and tracked Generix files. A stale snapshot warns about unresolved registry references. Run a fresh check before relying on it.

### Check against a desktop revision

For a reproducible first run, use these tested sibling repositories. The full check loads code from both checkouts into a fresh SBCL process. Use sources you trust.

```sh
git clone https://github.com/cl-LILAC/generix.git ../generix
git clone https://github.com/cl-LILAC/cl-side2.git ../cl-side2
git -C ../generix checkout --detach 1cf91a4
git -C ../cl-side2 checkout --detach 7bd0aa5
make integration
make preview
```

If you already have the checkouts, set `GENERIX_DIR` and `CL_SIDE2_DIR` to their paths. You can keep your current revisions. Open `build/index.html` to read the resulting edition. The example in [examples/](examples/) is a frozen copy. Generate a fresh preview after changing source or content.

| Command | Result |
| --- | --- |
| `make snapshot` | Extract defaults and source locations from a headless Generix load into the local `build/registry.sexp` cache. |
| `make check` | Refresh the snapshot and verify page references, file coverage and links. |
| `make integration` | Also run standalone tests, registry assertions and the approved Slime Arena patch against a mock Game Boy. |
| `make export` | Write `build/handbook.json` using the local `generix-handbook-preview/1` format. |
| `make preview` | Check, export and build a single HTML file with no external resources. |
| `make browser-test` | Exercise both viewport sizes, all three depths, the palette, trace and reference dialog. Requires Node with global WebSocket support and Chrome. |

The integration test compares the entire example with reviewed Lisp in [tests/chroma.lisp](tests/chroma.lisp) before evaluation. It checks the queue, changes to palette memory, preserved sprite data, frame count and ROM bytes, then restores the colors. It does not start a compositor, connect to your desktop or execute arbitrary Markdown. A real SameBoy session is still needed to verify the rendered game.

## How the pieces fit

- [pages/](pages/) holds the pilot. Each page has one ID, one source and cumulative reading depths. `## Under the hood` opens the Lisp layer and `## System design` opens the design layer.
- [The parser](src/parser.lisp) tracks line and column positions. Inline code and fenced examples keep their literal text. Try blocks need an ID and live examples need an explicit recovery scope.
- [Extraction](src/extract.lisp) reads descriptors and default bindings. [Resolution](src/resolver.lisp) checks references and maps a symbol, typed name or covered file back to its page. Qualify ambiguous symbols with their Lisp package.
- [The reader](preview/) renders the checked page data. The CHROMA diagram uses references from the page to show where the two editing paths meet.

This first edition covers one application. It reads stock defaults from a source checkout. Live Workbench integration, the complete editorial rules, cross-repository drift checks, additional pages and the production website are future work.
