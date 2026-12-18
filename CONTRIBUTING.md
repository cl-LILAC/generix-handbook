# Working on the Handbook

Use the [reading copies](README.md) for the published edition. Edit the [Desktop chapters](pages/desktop/) and [Studio chapters](pages/). Both are drafts. A passing test can verify a claim, but the decision that a chapter teaches its subject still needs a reader.

## Start during a refactor

You can start even if the new desktop won't compile. The command-line tools use SBCL with ASDF, Git and a shell with `realpath`. These examples run from the Handbook root.

```sh
make test lint
bin/lilac-handbook lookup "working tree"
bin/lilac-handbook which lisp/world.lisp:157
bin/lilac-handbook which cmd:open-calendar
bin/lilac-handbook show bindings --reader user
```

Without a local snapshot, lint checks structure and chapter links. The text reader leaves unresolved references visible. File lookup can use [evidence.sexp](evidence.sexp) for the published line numbers. With a snapshot, lookup uses its declarations. Whole-file citations can match any line. Bare symbols and typed references also work. Try `which plan-reload` or `which lilac-os/lisp/world-client.lisp`.

With a local copy of the relevant repository and both commits in its history, compare the edition to a candidate. `GENERIX_DIR` defaults to `../generix` and `LILAC_OS_DIR` to `../lilac-os`.

```sh
make drift
make drift REV=origin/main
make drift-os
```

These commands read Git data. They don't fetch, check out, build or evaluate the candidate. With no `REV` the endpoint is the local repository's HEAD. Uncommitted changes are excluded. If your checkout is shallow, fetch the edition commit and the target first.

A preview does load the local sources. Any tracked change or untracked file reported by Git in Generix, including a Makefile or launcher, marks the preview for review. Git ignores the normal build products. Before publication the edition check requires clean Generix and cl-side2 checkouts and matching revision links in the README.

1. Start with **definition**. The diff touched lines inside a cited declaration, including its body. The report uses the old coordinates, so deletion still works. A key contributes its command and the global map. A renamed file counts as losing the old path.
2. Check **file**. A chapter cites the whole file or a more precise location was unavailable. A C backend, a method implementing a protocol, or an OS handoff often needs this review.
3. Scan **nearby**. The file changed elsewhere. The report groups these chapters so a large shared file doesn't bury direct evidence.
4. Check **outside** for new machinery and missing coverage. A new caller, method or default can change behavior without touching a cited definition. A clean report alone says little about those paths. A changed cl-side2 checkout gets a separate warning. This edition doesn't track its individual declarations.

### A worked comparison

Run `make drift REV=91d4aed` against Generix history. This compares the published desktop **back** to the earlier single-file configuration. Follow `load-user-config` and `export-user-config` in Settings. Workbench World and the source loader are absent at the older endpoint. Now read the [migration case](examples/DESKTOP.md#chapter-bindings-defaults) and [the startup order](examples/DESKTOP.md#chapter-settings-save).

An earlier comparison flagged `buffer-save`. Its new protections for World source left an open question about ordinary documents. On the previous desktop, the [bounded preview test](tests/desk-objects.lisp) reproduced a lost suffix. The current test checks the original bytes after two attempts at writing. Use the report to locate the question, then run the experiment.

## Build a preview

Use trusted sources. Snapshot, integration and preview load Lisp from the checkouts. For a fresh installation, these commands put the source trees beside this repository. If you already have them, set `GENERIX_DIR` and `CL_SIDE2_DIR` to absolute paths. A detached worktree lets you hold an edition still while development continues.

```sh
git clone https://github.com/cl-LILAC/generix.git ../generix
git clone https://github.com/cl-LILAC/cl-side2.git ../cl-side2
git -C ../generix checkout --detach bb92f7f
git -C ../cl-side2 checkout --detach 227b01d
make desktop-test
make preview
```

Open `build/index.html`. The preview also writes `build/DESKTOP.md`, `build/CHROMA.md`, the standalone `build/chroma.html`, `build/handbook.json` and a proposed `build/evidence.sexp`. Local previews leave the published evidence in place. `make export` writes the interchange data alone. `make check` resolves references against a fresh snapshot and `make snapshot` refreshes the cache alone.

`make desktop-preview` or `make chroma-preview` limits the reader and checks to one book. They still load the shared Generix system. Use `make preview` to restore both. The text reader accepts `--reader user`, `--reader hacker` or `--reader designer`. The offline HTML search spans all included books and levels.

## Read a preview in Generix

`make preview` also prepares the local figures next to `build/handbook.json`. With the two libraries described below, try the unpublished edition in a fresh desktop. Use **Reload** after each successful rebuild.

```sh
make preview
GENERIX_HANDBOOK_DIR="$PWD/build" make try-desktop
```

Type `>open-handbook` in Meta-Run. Check a deep link, a figure and the exact text copied from a listing. Check that **Needs review** stays visible after following a link into an affected chapter. To exercise the native reader headlessly or stage the **published** edition for the next desktop build, use these commands from this directory.

```sh
GENERIX_HANDBOOK_DIR="$PWD/build" make -C ../generix test-handbook
make -C ../generix stage-handbook HANDBOOK_DIR="$PWD"
```

The first command tests the preview. The second installs `examples/handbook.json` and its figures in the ignored `handbook/edition/` tree in Generix. Run it before building a LILAC OS generation. Packaged readers use their own generation's edition. The independent [reader tests](https://github.com/cl-LILAC/generix/blob/main/tests/test-handbook.lisp) also exercise a tiny fixture when a full edition is absent.

## Try the desktop

For [the practice session](examples/DESKTOP.md#chapter-inside-generix-practice), start in a Linux Wayland terminal with the sibling sources above. Use Generix's dependency checks for wlroots 0.20, Wayland, FreeType and supporting libraries. Build the native shims in the Generix checkout you selected. From the Handbook directory with the default layout, run the following.

```sh
make -C ../generix check-wlroots-deps check-font-deps
make -C ../generix wlroots font
make try-desktop
```

[The shell](examples/try-desktop.sh) uses a fresh home with sample documents and a separate Wayland runtime directory. [The Lisp](examples/try-desktop.lisp) starts the stock workspace and Listener in a window, skips your startup files and TCP REPL, and disables session power actions. It caches compiled Lisp in `build/practice-cache/`. The first launch may take a minute. Click inside the window and try the clock. The Switchyard feeds and remote notebook stay offline and automatic SIDE2 connections start disabled. Use **λ → Quit Generix...** in the inner desktop. Check that the question is inside the practice window before confirming. A host running Generix takes Super shortcuts itself. The host can close the outer practice window directly.

Ordinary exit deletes the temporary home. Keep anything valuable outside it. This is a practice profile with your usual file permissions. An absolute pathname can still reach your work. For the installed desktop, hardware, external applications and World trials, follow the component projects' own setup instructions.

## Test the claims

`make integration` checks both volumes, including a sandbox worker, live evaluations, private keymaps, temporary files, the [window tour](examples/window-tour.lisp) and [two-window experiment](examples/two-windows.lisp). `make desktop-test` and `make chroma-test` select the chapter tests for one volume. Studio reports which emulator checks it skips when SameBoy is absent.

| When the report points to | Check these experiments first |
| --- | --- |
| Startup, settings, bindings | [Loading two files and saving after failure](tests/desk-config.lisp) · [Temporary and saved shortcuts](tests/desk-settings.lisp) |
| Windows, screenshots, Front Panel | [Surface reuse, layout and refused copies](tests/desk-windows.lisp) · [Panel state](tests/desk-panel.lisp) |
| Presentations, File Browser, Calendar | [Objects and preview writes](tests/desk-objects.lisp) · [Events, notes and deletion](tests/desk-calendar.lisp) |
| Running and rebuilding Lisp | [Worker identity and late binding](tests/desk-lisp.lisp) · [Journal, reload and replay](tests/desk-world.lisp) |
| A gesture, an opener or the nested window | [The compositor test](tests/workspace.lisp) |

**Desktop input.** With the two libraries built, these tests run without a physical display.

```sh
make desktop-smoke
make world-test
```

[The workspace test](tests/workspace.lisp) uses a private home and a headless wlroots output. It drives the clock, Meta-Run, object gestures, window placement, key capture, the panel and an agenda edit. It launches the practice desktop as a Wayland client, closes the foreign window and checks that the child exits. It then opens Handbook from Meta-Run, follows a shortcut to Settings, jumps to a Lisp heading from the Listener and checks Back and Forward. [World tests in Generix](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/tests/test-world-workbench.lisp) use disposable source trees and a CLI stand-in. Ordinary checks don't install a desktop or request a trial.

For a deeper cross-repository check, use a separate LILAC OS build directory or checkout. Its `make test-world-runtime` builds and replaces its local `build/gen-001`. Supply absolute `GENERIX_DIR` and `CL_SIDE2_DIR`. With the appropriate shims already built, `REBUILD_SHIMS=0` reuses them. See [the runtime exercise](https://github.com/cl-LILAC/lilac-os/blob/04f60bedc3e0a605d3c4e4b399b5fb74b8a3169b/tests/test-world-runtime.lisp), [client checks](https://github.com/cl-LILAC/lilac-os/blob/04f60bedc3e0a605d3c4e4b399b5fb74b8a3169b/tests/test-world-client.lisp) and [selection and recovery checks](https://github.com/cl-LILAC/lilac-os/blob/04f60bedc3e0a605d3c4e4b399b5fb74b8a3169b/tests/test-world-storage.lisp). These tests exercise isolated builds, workers and service state. They don't verify a physical login.

After staging the edition and building that disposable generation, run `make packaged-test` here with `LILAC_OS_DIR` set to the same checkout. [The packaged reader test](tests/packaged.lisp) starts its `build/gen-001/generix-desktop` as a worker with the book overrides removed. It checks that the command exists, the installed data matches this release, two deep links resolve and every figure decodes in place.

**Studio.** Install a C toolchain, Make, RGBDS and Python 3.10 or newer. Build the boot images before the Generix shim.

```sh
git clone https://github.com/LIJI32/SameBoy.git ../SameBoy
git -C ../SameBoy checkout --detach ea667ad
make -C ../SameBoy lib bootroms
make -C ../generix gbc SAMEBOY_DIR="$(realpath ../SameBoy)"
make emulator-test
```

This requires the emulator. It runs [the local MCP client](examples/studio_probe.py) with A held and tapped, with and without watchpoints. See [setup notes](examples/CHROMA.md#chapter-chroma-no-libsameboy) if the game never starts.

## Write and release

Start with a concrete task. Give the reader an expected result and a way to undo edits. In **Under the hood**, ask them to predict something before showing the measurement. In **System design**, follow the state across a boundary. Identify who could fix the failure and what else would change. Connect a consequential open question to [the investigation notes](INVESTIGATIONS.md).

- Follow [a chapter](pages/desktop/inside-generix.md) for the header, heading levels and anchors. Page IDs are shared by all books. Keep links within a volume so it can build alone. Use `[[world#reload|Reload]]` for a chapter link.
- Use typed references such as `{cmd:open-calendar}`, `{key:open-meta-run}`, `{setting:window-gap}` and `{sym:plan-reload}`. Add important supporting files and declarations to `covers`. The [resolver](src/resolver.lisp) includes inline references in reverse lookup. The [extractor](src/extract.lisp) records where a definition starts and ends.
- Add an executable check for an important claim. Use known, reviewed code in the test and compare it with the listing. Never send arbitrary Markdown to an evaluator. Keep I/O in disposable fixtures. The [layout diagram](src/tiles.lisp) records the rectangles produced by the engine itself.
- Keep `verified` tied to the revision you actually reviewed. A changed or dirty Generix preview displays a notice. Updating a reference or rebuilding won't silently advance the chapter's verification. Update the explicit OS pin and allowlist in [the snapshot code](src/snapshot.lisp) when rechecking the World handoff.
- To refresh figures, run `HANDBOOK_CAPTURE=1 make desktop-smoke` or `HANDBOOK_CAPTURE=1 make emulator-test`. Review the results under `build/captures/` for legibility and private data before copying the intended files into [examples/figures/](examples/figures/). Check the date in the text, the clock overlay bounds and the Studio widget measurements. The World review image is a separate Generix test capture from a throwaway home.

For a release, make the pinned LILAC OS commit available to Git, for example with `git clone https://github.com/cl-LILAC/lilac-os.git ../lilac-os`. The release check reads the cited files at that commit without requiring that checkout to be on its main branch. Use clean Generix and cl-side2 sources, `base64`, Node 18 or newer and Chrome. Set `CHROME` to the executable if needed.

```sh
make edition-test
make edition
git diff --check
```

The [browser test](tests/browser.mjs) exercises both volumes offline at six widths. The [edition test](tests/edition.mjs) compares the generated copies, captures, examples and links with the sources. `make edition` runs these checks before copying the public outputs and evidence. Run the relevant behavioral tests above separately. Review the generated diff and the pictures before publishing.
