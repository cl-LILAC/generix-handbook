# Working on the Handbook

A passing check can tell you that a shortcut still exists. A reader can tell you whether they could get back to work after losing it. Aim for both. The [reading copies](README.md) are generated. Edit the drafts under [pages](pages/).

| Volume | Chapter sources | Make target prefix |
| --- | --- | --- |
| Desktop | [desktop](pages/desktop/) | `desktop` |
| Workbench | [workbench](pages/workbench/) | `workbench` |
| Applications | [apps](pages/apps/) | `apps` |
| Sessions | [agents](pages/agents/) | `sessions` |
| LILAC OS | [system](pages/system/) | `system` |
| Building Generix | [build](pages/build/) | `build` |
| CHROMA Studio | [chroma.md](pages/chroma.md) and its neighbors | `chroma` |

For a complete example, [follow a changed focus request into three chapters](examples/BUILD.md#chapter-maintaining). It includes editing a lesson in a pipe and deliberately breaking a link.

## Start during a refactor

You can start even if the new desktop won't compile. The command-line tools use SBCL with ASDF, Git and a shell with `realpath`. These examples run from the Handbook root.

```sh
make test lint
bin/lilac-handbook lookup 'Window target changed'
bin/lilac-handbook which lisp/world.lisp:157
bin/lilac-handbook which cmd:open-calendar
bin/lilac-handbook lint pages/workbench/notes.md
bin/lilac-handbook show bindings --reader user
```

Without a local snapshot, lint checks structure and chapter links. The text reader leaves unresolved references visible. File lookup can use [evidence.sexp](evidence.sexp) for the published line numbers. With a snapshot, lookup uses its declarations. Whole-file citations can match any line. Bare symbols and typed references also work. Try `which plan-reload` or `which lilac-os/lisp/world-client.lisp`.

With a local copy of the relevant repository and both commits in its history, compare the edition to a candidate. `GENERIX_DIR` defaults to `../generix` and `LILAC_OS_DIR` to `../lilac-os`.

```sh
make drift
make drift REV=origin/main
make drift-os
make drift-repo REPO=side2d
make drift-all
```

These commands read Git data. They don't fetch, check out, build or evaluate the candidate. With no `REV` the endpoint is the local repository's HEAD. `drift-all` uses each repository's own HEAD and returns a failure if a comparison is unavailable. Uncommitted changes are excluded. If your checkout is shallow, fetch the edition commit and the target first.

A preview loads the Generix and cl-side2 checkouts. Git reports tracked changes and untracked files, including extensionless launchers. A dirty checkout no longer matches a reviewed revision. Normal ignored build products don't affect this check. The eight other projects have explicit pins in [snapshot.lisp](src/snapshot.lisp). The [release check](tests/edition.mjs) requires all ten clean checkouts and matching public links.

1. Start with **definition**. The diff touched lines inside a cited declaration, including its body. The report uses the old coordinates, so deletion still works. A key contributes its command and the global map. A renamed file counts as losing the old path.
2. Check **file**. A chapter cites the whole file or a more precise location was unavailable. A C backend, a method implementing a protocol, or an OS handoff often needs this review.
3. Scan **nearby**. The file changed elsewhere. The report groups these chapters so a large shared file doesn't bury direct evidence.
4. Check **outside** for new machinery and missing coverage. A new caller, method or default can change behavior without touching a cited definition. A clean report alone says little about those paths. A changed cl-side2 checkout gets a separate warning. Use `make drift-repo REPO=cl-side2` to check its files.

### A worked comparison

Run `make drift REV=91d4aed` against Generix history. This compares the published desktop **back** to the earlier single-file configuration. Follow `load-user-config` and `export-user-config` in Settings. Workbench World and the source loader are absent at the older endpoint. Now read the [migration case](examples/DESKTOP.md#chapter-bindings-defaults) and [the startup order](examples/DESKTOP.md#chapter-settings-save).

An earlier comparison flagged `buffer-save`. Its new protections for World source left an open question about ordinary documents. On the previous desktop, the [bounded preview test](tests/desk-objects.lisp) reproduced a lost suffix. The current test checks the original bytes after two attempts at writing. Use the report to locate the question, then run the experiment.

## Build a preview

Use trusted sources. Snapshot, integration and preview load Lisp from the checkouts. For a fresh installation, these commands put the source trees beside this repository. If you already have them, set `GENERIX_DIR` and `CL_SIDE2_DIR` to absolute paths. A detached worktree lets you hold an edition still while development continues.

```sh
git clone https://github.com/cl-LILAC/generix.git ../generix
git clone https://github.com/cl-LILAC/cl-side2.git ../cl-side2
git -C ../generix checkout --detach 83b63cc
git -C ../cl-side2 checkout --detach 227b01d
make desktop-test
make preview
```

Open `build/index.html`. A full preview also writes seven Markdown books, `build/REFERENCE.md`, the Studio download `build/chroma.html`, `build/handbook.json`, figures and `build/evidence.sexp`. Your preview leaves the published evidence in place. `make export` writes the interchange data, `make check` checks references against a fresh snapshot and `make snapshot` refreshes the cache alone.

With only Generix and cl-side2, the preview uses previously reviewed file names from [the evidence](evidence.sexp) and the [command index](command-lines.sexp) for missing sources at matching pins. It can't inspect new files in absent projects. For that, provide the sources as described under [Source revisions](#source-revisions).

Use `make workbench-preview` or another volume prefix for a smaller reader. Links outside it carry the destination book's name. Use `make preview` again for cross-volume navigation. The text reader accepts `--reader user`, `--reader hacker` or `--reader designer`. The search in the HTML reader spans all included chapters, examples and depths.

With the registry cache available, try these lookups.

```sh
bin/lilac-handbook catalog
bin/lilac-handbook catalog setting repeat
bin/lilac-handbook catalog sym reveal-window
bin/lilac-handbook which cli:'side2d ctl fleet'
```

## Reading copies

These targets use the published data in `examples/`. They don't load Generix. For a local draft, run `make preview` first and pass `EDITION=build` to the targets below. Use Python 3.10 or newer. The PDF and reflow checks also need Node 18 or newer, Chrome and the Poppler tools `pdftotext` and `pdfinfo`. Set `CHROME` to your executable if it differs from `google-chrome-stable`.

```sh
make epub
make pdf
make reading-test
```

Look in `build/` for `Generix-Handbook.epub` and `Generix-Handbook.pdf`. The first PDF pass reads the page behind each internal link, including links to headings partway through a chapter. The second inserts the numbers and checks that none of those destinations moved. [The checks](tests/reading.py) rebuild the EPUB to compare bytes, resolve internal links, compare the figures and listings, and reflow each reading document in a narrow browser with no online requests. PDF timestamps can change. Only the EPUB goes into Git. The readings include the outcomes of the interactive examples. To change their inputs, open the HTML reader.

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
make check-staged
```

The first command tests the preview. The second installs `examples/handbook.json` and its figures in the ignored `handbook/edition/` tree in Generix. The third compares the staged files with the book. If you build from another checkout, set `GENERIX_DIR` to the same tree for the check.

**Review the whole directory before building.** The desktop builder takes all of `generix/handbook/`, including files left from an older edition or a personal note placed beside it. `stage-handbook` overwrites the files it needs and leaves the rest alone. [The staging check](src/staged.py) reports unexpected files, links, missing images and changed bytes. It never removes anything. Inspect the reported paths or stage in a clean worktree.

Packaged readers use their own generation's edition. The independent [reader tests](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/tests/test-handbook.lisp) also exercise a tiny fixture when a full edition is absent.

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

`make integration` checks the seven volumes, including a sandbox worker, live evaluations, private keymaps, temporary files, the [window tour](examples/window-tour.lisp) and [two-window experiment](examples/two-windows.lisp). `make desktop-test` and `make chroma-test` select the chapter tests for one volume. Use `make system-test` with the LILAC OS and lilac-init sources to run the offline system checks too. Studio reports which emulator checks it skips when SameBoy is absent.

| When the report points to | Check these experiments first |
| --- | --- |
| Startup, settings, bindings | [Loading two files and saving after failure](tests/desk-config.lisp) · [Temporary and saved shortcuts](tests/desk-settings.lisp) |
| Windows, screenshots, Front Panel | [Surface reuse, layout and refused copies](tests/desk-windows.lisp) · [Panel state](tests/desk-panel.lisp) |
| Presentations, File Browser, Calendar | [Objects and preview writes](tests/desk-objects.lisp) · [Events, notes and deletion](tests/desk-calendar.lisp) |
| Running and rebuilding Lisp | [Worker identity and late binding](tests/desk-lisp.lisp) · [Journal, reload and replay](tests/desk-world.lisp) |
| Workbench, identity and writes | [Buffers, local and remote pages](tests/bench-book.lisp) · [Notes over MCP](tests/notes-mcp.lisp) · [Close and Stow](tests/lifetimes.lisp) |
| A gesture, an opener or the nested window | [Headless input](tests/workspace.lisp) · [Application scenes](tests/scenes.lisp) · [Compositor](tests/compositor.lisp) |
| Network applications | [Delayed replies and destinations](tests/network-apps.lisp) · [Quota](tests/quota.lisp) |
| The session and its agents | [Terminal operations](tests/agents-book.lisp) · [Agent requests](tests/attention.lisp) · [Window identity](tests/session-focus.lisp) |
| Startup, services and distribution | [Offline clients](tests/system-offline.lisp) · [Login](tests/login.lisp) · [Service definitions](tests/definitions.lisp) · [Transfer](tests/transfer.lisp) |

**Desktop input.** With the two libraries built, these tests run without a physical display.

```sh
make scenes-test
GENERIX_HANDBOOK_DIR="$PWD/build" make desktop-smoke
make world-test
```

[The workspace test](tests/workspace.lisp) uses a private home and a headless wlroots output. It drives the clock, Meta-Run, object gestures, window placement, key capture, the panel and an agenda edit. It launches the practice desktop as a Wayland client, closes the foreign window and checks that the child exits. It then opens Handbook from Meta-Run, follows a shortcut to Settings, jumps to a Lisp heading from the Listener and checks Back and Forward. [The launcher test](tests/status.py) asks the actual system and Workbench clients for status on private sockets and checks that both report the same desktop process. [World tests in Generix](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/tests/test-world-workbench.lisp) use disposable source trees and a CLI stand-in. Ordinary checks don't install a desktop or request a trial.

For a deeper cross-repository check, use a separate LILAC OS build directory or checkout. Its `make test-world-runtime` builds and replaces its local `build/gen-001`. Supply absolute `GENERIX_DIR` and `CL_SIDE2_DIR`. With the appropriate shims already built, `REBUILD_SHIMS=0` reuses them. See [the runtime exercise](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/tests/test-world-runtime.lisp), [client checks](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/tests/test-world-client.lisp) and [selection and recovery checks](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/tests/test-world-storage.lisp). These tests exercise isolated builds, workers and service state. They don't verify a physical login.

After staging the edition and building that disposable generation, run `make packaged-test` here with `LILAC_OS_DIR` set to the same checkout. [The packaged reader test](tests/packaged.lisp) starts its `build/gen-001/generix-desktop` as a worker with the book overrides removed. It checks that the command exists, the installed data matches this release, the deep links, command index and reading paths resolve and every figure decodes in place. To check a generation built from the preview JSON and figures, use `make packaged-test EDITION=build`. The normal staging command above always uses `examples/`.

**Login and session exercises.** With the relevant sources, these checks need no running desktop or production daemon.

```sh
make trace-login
make system-offline
make try-train
make try-routing
make try-writers
make try-read
make try-rescue
```

[The login trace](examples/login-trace.lisp) substitutes a recorder at the point where the LILAC OS provider would launch a process. The offline checks use lilac-init too. [The mock merge train](examples/try-train.sh) creates and removes a Git repository. [The two SIDE2 experiments](examples/try-writers.py) launch a private daemon with empty fleet information, a fresh state directory and private sockets. Build the sibling `side2d/build/side2d` first or set `SIDE2D` to an absolute path. Neither exercise needs a live terminal.

[The builder check](tests/builder.lisp) in `system-offline` uses GNU `cp`, `sha256sum`, a placeholder executable and disposable input trees. It checks planning, assembly and the slot decision in memory. The packaged reader check above exercises the real compiled image.

[The rescue console](tests/rescue.py) runs in a private Linux terminal. It checks the effect of attaching, detaching, sending a key, changing the grid and trying a missing peer. It uses an isolated SIDE2 with no fleet. Set `SIDE2D` to the unified executable if necessary.

The [terminal experiment](tests/terminal-read.py) starts its own local SIDE2 and runs a child on a private terminal. It blocks the child on input, checks what a successful wait means, then recovers 91 missing rows. The [glish subshell test](tests/shell-state.lisp) looks inside the Lisp process. The [parent selection test](tests/next-login.lisp) parses three save requests against the same sample inventory without starting a build. [The pictures](tests/scenes.lisp) show how to check a proposed parent and cancel.

**Shell and shaders.** In trusted sibling glish and glisp checkouts with their build dependencies installed, build the shell and the EGL library.

```sh
make -C ../glish -j1 all
make -C ../glisp -j1 egl
make companion-test
make try-jobs
```

[The jobs exercise](tests/jobs.py) uses two private Linux terminals. Build `libglish_spawn.so` beside `glish`. Both come from `make all`.

[The companion check](tests/companions.lisp) compares actual glish pipelines with the chapter and exercises the shader compiler and a software EGL render. Set `GENERIX_GLISH_BIN`, `GLISP_DIR` and `GLISP_EGL_LIB` for nonstandard builds.

**Studio.** Install a C toolchain, Make, RGBDS and Python 3.10 or newer. Build the boot images before the Generix shim.

```sh
git clone https://github.com/LIJI32/SameBoy.git ../SameBoy
git -C ../SameBoy checkout --detach ea667ad
make -C ../SameBoy lib bootroms
make -C ../generix gbc SAMEBOY_DIR="$(realpath ../SameBoy)"
make emulator-test
```

This requires the emulator. It runs [the local MCP client](examples/studio_probe.py) with A held and tapped, with and without watchpoints. See [setup notes](examples/CHROMA.md#chapter-chroma-no-libsameboy) if the game never starts.

## Source revisions

The [edition data](examples/handbook.json) lists the exact commits in `repos`. The default layout has one sibling per project. To use a separate checkout, set the uppercased name with hyphens converted to underscores and a suffix of `_DIR`. For example, export `LILAC_OS_DIR` for lilac-os and `GENERIX_FONT_DIR` for generix-font. Use absolute paths.

Try `make verify-published` to compare your working trees with the reading copies. To see whether a recent change explains a discrepancy, repeat the check at the published commits. Run the following from a trusted Handbook checkout with Python 3.10 or newer, Git and local copies of all ten repositories. The second command loads Lisp.

```sh
make verify-published
bin/with-edition-roots make verify-published check
```

[The helper](bin/with-edition-roots) checks for the commits locally and creates detached Git worktrees in a private directory under `build/`. Each source repository gains temporary worktree metadata. The command runs here with ten directory overrides. The Handbook itself stays on your current branch. For historical work, use the Handbook revision that goes with the edition.

The helper asks Git to remove its worktrees when the command exits, including on failure. It reports the path if you edit a tracked file, leave an ordinary untracked file, switch branches or move a revision. Save your work there before removing the tree with `git worktree remove`. Ignored build products are disposable. To keep them, use your own worktrees. Native dependencies that live under a project's `build/` directory need rebuilding inside the new tree.

`make verify-published` expects the exact ten revisions recorded with the edition. `make verify-roots` is for developing a new edition. It accepts clean local Generix and cl-side2 commits and requires the other eight checkouts to match the pins in [snapshot.lisp](src/snapshot.lisp). Neither command fetches or builds anything.

## Write and release

Start with a concrete task. Give the reader an expected result and a way to undo edits. In **Under the hood**, ask them to predict something before showing the measurement. In **System design**, follow the state across a boundary. Identify who could fix the failure and what else would change. Connect a consequential open question to [the investigation notes](INVESTIGATIONS.md).

- Follow [a chapter](pages/desktop/inside-generix.md) for the header, heading levels and anchors. Page IDs are shared by all books. Link across volumes when the next step belongs to another book. Test the combined reader and the individual volume. Use `[[world#reload|Reload]]` for a chapter link.
- Use typed references such as `{cmd:open-calendar}`, `{key:open-meta-run}`, `{setting:window-gap}` and `{sym:plan-reload}`. Add important supporting files and declarations to `covers`. The [resolver](src/resolver.lisp) includes inline references in reverse lookup. The [extractor](src/extract.lisp) records where a definition starts and ends.
- Add an executable check for an important claim. Use known, reviewed code in the test and compare it with the listing. Never send arbitrary Markdown to an evaluator. Keep I/O in disposable fixtures. The [layout diagram](src/tiles.lisp) records the rectangles produced by the engine itself.
- Keep `verified` tied to the revision you actually reviewed. A changed or dirty Generix preview displays a notice. Updating a reference or rebuilding won't silently advance the chapter's verification. When a companion changes, review the relevant drift report before updating [the pins](src/snapshot.lisp). For a dispatch change inspect [commands.py](src/commands.py), run `make refresh-commands` and review [the generated index](command-lines.sexp) against the source. The index also includes targeted notes on command behavior.
- To refresh figures, run `HANDBOOK_CAPTURE=1 GENERIX_HANDBOOK_DIR="$PWD/build" make desktop-smoke`, `HANDBOOK_CAPTURE=1 make scenes-test` or `HANDBOOK_CAPTURE=1 make emulator-test`. Review the results under `build/captures/` for legibility and private data before copying the intended files into [examples/figures/](examples/figures/). Check the date in the text, the clock overlay bounds and the Studio widget measurements. The World review image is a separate Generix test capture from a throwaway home.

For a release, provide clean sources, `base64` and the [reading copy dependencies](#reading-copies). Run the relevant behavioral checks above before changing the recorded `verified` lines. Keep the reviewed commits in the README in sync with the edition.

```sh
make verify-roots
make check integration
make edition
make verify-published
git diff --check
```

`make edition-test` runs the publication checks without changing tracked reading copies. `make edition` runs the same checks, then copies the seven books, reference, both HTML readers, machine-readable data, EPUB and evidence. The [browser test](tests/browser.mjs) exercises the books offline at six widths. The [edition test](tests/edition.mjs) checks source coordinates and revisions, chapter depths, links, examples, shortcut labels, image contents and the embedded data. Inspect both the prose and the pictures. A change in the semantics of a command can leave every link intact.

Review the two browser pictures separately. Compare `build/desktop.png` with [the clock](examples/desktop.png) and `build/anatomy.png` with [the Studio diagram](examples/reader.png). Chrome can render a corner one shade lighter on a second run. The checks compare the dimensions. When the interface or example changes, copy the reviewed picture over its counterpart in `examples/`.
