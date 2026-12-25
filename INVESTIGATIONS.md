# What the Handbook turned up

[Start with the clock](examples/DESKTOP.md#chapter-inside-generix) · [Run the experiments](CONTRIBUTING.md#test-the-claims) · [Look up a definition](examples/REFERENCE.md)

A useful test for a chapter is to put **two** of something in it. Two logins for one person. Two notes called Lamp. Two replies to the same story, delivered in reverse order. If the instructions still get you to the right object, there's usually a good explanation waiting in the code. If they don't, you may have found a bug.

The following cases accompany [Generix 83b63cc](https://github.com/cl-LILAC/generix/tree/83b63cc28ed3df465b24fe0563d4416ba9cd1557). The tests use sample data. The last section keeps the original desktop investigations and their earlier revisions.

**If you're upgrading**, check [old layout exports](#the-layout-that-followed-you-home) and [private settings](#the-font-button-that-saved-a-passphrase). For experiments with delivery or persistence, keep your own work elsewhere. A disposable desktop still runs with your permissions.

## Why could a status hook silently stop a prompt?

An older Nanocoder prompt hook put a shell test before the reporting command. A missing SIDE2 session made that test return failure. Nanocoder treated the exit code as a veto before calling the provider. Error handling inside the skipped command could never help.

The [two installer previews](pages/agents/command-lines.md#nanocoder) show which file owns each setting. The status hook now succeeds outside SIDE2 and bounds the reporting time inside it. The [terminal guide](pages/agents/side2.md#nanocoder) covers another way a question can seem to disappear. A native question or tool approval lives in the terminal and has no SIDE2 card.

## Can a preview change tomorrow's maple?

The shaded bud on branch 16 provides a small experiment. Previewing removal of branch 10 releases it into the light. Releasing Space must leave the original save byte for byte intact. After committing the same cut, advancing a day in one visit must produce the same branches as watching the year unfold. The [Garden chapter](pages/apps/garden.md#clock) follows both paths through one growth function. The automated check also closes the window and reopens the saved tree with an advanced clock.

[Follow a silk moth](pages/apps/garden.md#life) with the hour keys. The same branch number locates the eggs in the drawing and in the Inspector. The tests compare 83 hourly visits with one long absence, including the host branch and the spread of moss across several springs.

[Widen the window](pages/apps/garden.md#frame) and drag a twig into the extra space on the left. Can you still select it there? The test checks the twig against both its painted position and the pointer. It also grabs a moving view partway through a zoom and checks that the branch stays under the pointer. Then it compares the save with the original bytes.

## Why could Firefox play music while LispAmp found no player?

Firefox advertised a playing YouTube Music session on the user bus, complete with title, artist and position. The same desktop lacked `playerctl`. LispAmp treated a missing command like an empty player list. The [Firefox exercise](pages/apps/lispamp.md#firefox) shows how to check the fallback through `busctl`. The package self-check reproduces the missing first result with sample replies. The desktop test opens an empty deck, introduces a player and returns focus to the deck, then repeats with Nyxt selected manually.

A second check used a fresh Firefox profile with a local recording, a private session bus and a silent PipeWire sink. Firefox supplied track, position and control flags, but omitted shuffle and repeat. Both switches used to look available. The deck now distinguishes an omitted switch from an available switch set to off. The [protocol exercise](pages/build/protocols.md#limits) explains why a class check alone misses this distinction.

## Why did the fourth glyph land in the previous row?

The [atlas experiment](pages/workbench/shaders.md#atlas-rows) came from a grid of three columns. A twelve-pixel GPU probe placed indices 3, 6 and 9 in the previous row. Replacing division by a reciprocal exposed an old limit of seven fractional digits in generated GLSL. Keeping the digits needed to recover the single float restored the boundaries. The compiler tests round-trip reciprocals and the EGL test draws the strip with both shader language targets.

## Why did a stationary point change when the GPU read it?

The [shader experiment](pages/workbench/shaders.md#sampler-precision) splits a position across two bytes. Decoding the fine component produced bands on a GLES renderer even with high precision float arithmetic. Giving the sampler the same precision restored the expected constant strip. The GLisp compiler tests inspect both shader language targets, and the EGL test decodes 255 positions on an actual renderer.

## How can a swap file survive a host update while swap goes offline?

An OS clone captures local service definitions when the update is staged. A later edit can enable swap on the outgoing root while the new root still lacks the service. The [boot chapter](pages/system/install-hooks.md#swap) follows the shared choice on the generation volume. The disposable host test enables a small swap area after staging, checks activation on the trial and checks that disabling future activation leaves the live area available. A separate branch of the test boots the fallback with the file still present.

## Why could the shell run but the ARM build still fail?

The [ARM64 recovery chapter](pages/system/arm64-recovery.md) follows a development build of Generix `b631772` with lilac-os `b229eb9`. A capped container could fail before starting its shell because the session had no delegated cgroup. Running a single program through QEMU also left a separate question open. Could that program launch the next one? The [nested command probe](examples/arm64-probe.sh) exercises a private [binfmt_misc](https://docs.kernel.org/admin-guide/binfmt-misc.html) registration. It cannot grant [cgroup delegation](https://docs.kernel.org/admin-guide/cgroup-v2.html#delegation).

With the Debian ARM64 root and a bounded worker, the host build produced eight executables. The desktop build produced ten libraries and a saved Lisp image. All 45 final-cell cases passed on the first run. One link test still failed. The source export had omitted `README.md`, which the test opens from scrollback. Restoring that tracked file brought the offline result to 264 passes. A second worker check exercised a signed older archive. Neither check installs a new generation.

For the package list see [Debian's extract variant](https://manpages.debian.org/unstable/mmdebstrap/mmdebstrap.1.en.html#VARIANTS). The guest started with the [MNT i.MX8MQ image job](https://source.mnt.re/reform/reform-system-image/-/jobs/26117/artifacts/browse). Booting a disposable overlay reached initial password setup. The remaining questions are whether a fresh login can launch a bounded ARM container directly and whether the new generation completes an installation trial.

## Which binding function did the example call?

The [keyboard shortcuts chapter](pages/desktop/bindings.md) uses both `gx:bind-key` and `generix.protocol:bind-key`. Only the first accepts a chord string. The Handbook previously indexed packages starting with `GENERIX.`, which skipped the public scripting package `GENERIX-USER`. The extractor now includes its exported definitions. The chapter qualifies both functions so a reader following either example reaches the matching argument list. [The extraction tests](tests/extract.lisp) check that the remap function and the keyboard macro definition lead back to their declarations.

## Which manual did the search find?

In the source preview, search for `lilac-logd`. An account of a missing greeter mentions a failed log daemon. Its author has a reason to send you to seatd first. That is poor advice for someone looking up the log daemon’s socket. [The daemon manual](pages/system/logs.md) needs to come first, with the greeter as a related result. The preview builds that decision into the edition, including the chapter name and typed declarations. [The offline test](tests/handbook_mcp.py) puts an incidental mention before the manual on purpose.

The published evidence for Generix `83b63cc` flagged 81 of 91 chapters when compared with `957afc9`. Sixty touched definitions, twenty touched files and one had a nearby edit. The separate LILAC OS comparison from `80b7f3f` to `a7ff0af` flagged thirteen chapters. These counts overlap. In particular, a valid source link alone cannot detect a new column order. Compare [the login report](pages/system/next-login.md) with [its executable example](tests/next-login.lisp). The host now distinguishes running and next login in the list. Use the epoch report to read the parent.

A new executable can be completely outside the previous references. [The command inventory](src/commands.py) compares the reviewed set with installation targets and parser dispatch at the selected pins. [The drift tests](tests/commands.py) add new names to those sources in memory. Repository instructions tell maintainers when to run the checks. The checks still need to be invoked and the output reviewed, especially for new paths, renamed tools and changes to report formats.

## Which desktop answered?

### A single account has two running desktops

Picture a locked login A on `gen-010`. You're at B on `gen-011`. The host looks up a running generation by account and finds A first. The Listener in B can read its own generation directly. Both have an answer to “what's running?”

The discrepancy became visible on a round trip through Epoch. B offered **Reload** on 011, but **Back to working copy** could take you to 010. A subsequent Save World could succeed with a perfectly valid parent that lacked your edit. A direct save could also check one directory and let the host choose a different base.

[Try the three possible parents](examples/SYSTEM.md#chapter-next-login). Every route can return `gen-012`. Check **Parent** in the resulting record. Epoch now distinguishes **This session** from **Host report**, and the local save paths name their base. [The UI test](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/tests/test-epoch.lisp) follows the buttons. [The host test](tests/next-login.lisp) predicts the parent and child from the real command parser and a sample inventory. Neither starts a build. A separate [runtime test](https://github.com/cl-LILAC/lilac-os/blob/80b7f3fa86465e16c85b668fec19d2724a3e3be8/tests/test-world-runtime.lisp) exercises the builder.

**Still worth asking.** Which session should a command-line client mean when you omit the parent? [The login trace](examples/SYSTEM.md#chapter-login) shows why a username, a process and a desktop ID answer three different questions. It uses a simulated launch. The shipped greeter targets one seat.

### Two servers at one address

Two sessions for one account can share a runtime directory. The first Agent Bus kept its socket. Workbench in B could remove A's socket name and bind its own. The next agent request could ask A about windows and B about buffers. Closing A could then unlink B's address. The same startup pattern in CHROMA Studio could even remove an ordinary file. The Nyxt event listener also changed permissions on the directory you gave it.

[One listener implementation](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/lisp/local-listener.lisp) now handles these four desktop endpoints. It recovers an abandoned name after a refused connection, refuses a live one and checks the device and inode before unlinking on exit. [The test](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/tests/test-local-listeners.lisp) deliberately gives the name to a successor before stopping the first process's listener. The new peer must still accept a connection.

That protects the existing listener. You can still talk to the wrong one. Choose distinct paths before starting the sessions. [Compare `server_pid` with the Listener](examples/SESSIONS.md#chapter-agent-tools-practice). [Two real clients](tests/status.py) make this check on a private test desktop. The number is a local observation at the time of the request. It can't authenticate the peer or distinguish two windows in one Lisp image.

### Why did the shell have a diamond but no question?

In a detached SIDE2 host window, select a space, then open a shell in a second space. Ask a question in that shell. The old dock still checked the first space, even though the tree correctly marked the second shell as blocked. The hidden question was also missing from the blocked count because the agent still reported work.

A daemon restart can also leave a view showing the first shell on the host while its old selection still points to a surviving agent. [Reconnect the host](pages/agents/side2.md#detach) with another host offering the same shell number. The selection follows the original host and agent thread. If its identity changes, the user chooses a shell before input can resume.

The regression in `tests/test-side2-detach.lisp` exercises the display in Terminal and Chat. It switches away and back, resolves the question, and checks that both windows show current activity. The same file checks that neither window can consume the other window's animation tick.

### The last column in a claimed terminal

A shell can agree with the header about `stty size` while its last few columns are invisible. The SIDE2 client used the full widget size for the claim. The renderer clipped the widget to its parents and rounded the scaled advance of each cell. On a wide pane even a quarter of a pixel per character adds up.

The [last-column experiment](examples/SESSIONS.md#chapter-terminals-size) checks the shell and the painted result together. In Generix, `terminal-fit-tests` in `tests/test-side2.lisp` puts a coloured exclamation mark in the lower-right corner of a binary terminal frame. It checks the last pixel inside that cell after changing the pane width, font size and display scale. The observer case stays separate because a second client can choose a larger grid.

### One chat in two shells

Antigravity can finish shutting down while its process still holds a presence lock. A second terminal can resume the same conversation without acquiring that lock. Two healthy processes can also share a diagnostic filename when they start in the same second. See [which shell has the chat](pages/agents/side2.md#conversation) for the distinction.

In `side2d`, `tests/agent_resume_test.py` opens a chat through a second daemon, keeps a question pending, then checks the handoff. Append one reply after retiring the old shell. Only the new subscription should receive it. The gateway once kept delivering that reply to the retired session as well.

### Why could a connected host refuse to open Chat?

A terminal update could arrive before the owner’s reply listing its features. The hub advanced to the next question, skipped the feature list and lost transcript support for the rest of the connection. Opening the same transcript directly on the owner still worked.

The [fleet chapter](pages/agents/fleet.md#slow) separates setup time from the time to fetch a conversation. The daemon tests in `rust/crates/side2-net/src/fleet/tests.rs` put an update and an unrelated reply before each expected answer. A second test keeps sending activity while a required reply is missing. The peer must reconnect instead of appearing healthy.

### What if the shell was already active?

Pick a shell in Workbench, then pick the active shell of a quiet tab. The tree can update its selection without attaching the new grid. Waiting for a workspace change in that case can leave the old screen visible indefinitely. The navigation tests in `tests/test-side2.lisp` check the observer request before delivering a daemon event. The private daemon test in `tests/side2-integration.lisp` also checks the opposite race. Click away and back before the first reply, then compare the final choice with a fresh workspace snapshot.

For [the timing experiment](examples/SESSIONS.md#chapter-terminals-timing), run the same benchmark on both checkouts with the same daemon binary. Keep the live grid, confirmed size and echoed-character results separate. A change that saves a full texture upload can improve one result while leaving socket latency unchanged.

### Does a fleet heartbeat need a repaint?

Connect one mock hub and four mock peer clients. Deliver one unchanged [route notification](pages/agents/fleet.md#heartbeat) to each client, then deliver the status reply to the hub separately. Count model changes and Workbench uploads before and after. The old path announced six changes and painted twice. The updated path leaves both counters alone. Change the reported round-trip time and look for one change and one paint.

### How many copies of a resized screen does a reconnect need?

Alternate two disposable terminals between 80 by 24 and 145 by 82. A history of 32 frames can retain dozens of entire grids in the daemon and again in the PTY holders. Compare the proportional memory of those processes before and after 128 switches. Then run the replay test in `side2d/rust/crates/side2-vt/src/screen.rs`. It checks the previous frame history against the [current screen and row generations](pages/agents/terminal-read.md) across repeated writes, cursor moves and resizes. A viewer can still ask for a fresh snapshot at any point.

### A remote terminal number finds a local job

[The rescue experiment](examples/SESSIONS.md#chapter-rescue-host) starts a private daemon with no peers. Ask the console for an invented peer and a number that exists locally. In the earlier console you could see **unknown fleet peer** and the output from the local terminal. In the sidebar, look for **SPACES @local**.

The peer lookup failed. The console recovered the local connection and applied the original number there. A writable connection could send input to that local job. **Detach with `Ctrl+] d` on a bind error.** Check the inventory through the intended host's own control socket before attaching. Even a read-only attach can clear attention flags. [The test](tests/rescue.py) uses read-only mode for this case.

The updated console stops when an explicit bind fails. The revised exercise expects the error on standard error, an unsuccessful exit and no terminal frame. After a successful connection the host picker also leaves the startup number behind when switching hosts.

## What did I save?

### One plan, three different books

The [builder exercise](examples/SYSTEM.md#chapter-builder-capture) runs assembly three times. The plan can stay the same with no book, edition A or edition B in the resulting tree. The builder copies the contents of `handbook/` when it stages its inputs. A spare file from another project travels with the desktop too. [Check the staged files](CONTRIBUTING.md#read-a-preview-in-generix) before packaging.

Now compare two decisions with the **same install flags**. An empty system slot makes the first desktop active and known good. An existing slot can leave yesterday's selection in place. A personal install takes a third path. [Walk through the selection records](examples/SYSTEM.md#chapter-builder-install) before interpreting **Known good** as evidence that a desktop has worked.

### The layout that followed you home

Put DEV in a split and WEB in tabs. Change a focus preference on WEB. On the next launch, why is DEV tabbed too? The old export recorded the right layout for each Activity, then ended with a command that applied WEB's layout to whichever Activity was current during startup.

New exports keep the keys with the layouts. [Check your old `settings.lisp` once](examples/DESKTOP.md#chapter-window-policy-layout) for an unqualified `switch-layout-mode` after `apply-activity-config`. Review each Activity, correct the modes and export again. Changing the writer leaves an earlier export intact until you replace it.

### The font button that saved a passphrase

Changing one font can save every registered preference. A lock passphrase could turn up in a generated file, a shared excerpt or an inspection of the settings registry. [The privacy exercise](examples/DESKTOP.md#chapter-settings-private) follows a sample value through the desktop. New temporary and final settings exports are owner-only. Ordinary inspection and agent context hide the value. [Settings tests](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/tests/test-settings.lisp) exercise the writer and [context tests](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/tests/test-agentic.lisp) check the data prepared for an agent.

**The file still contains readable Lisp.** Trusted code running as you can read it. Existing files, backups and copies people already received have their own permissions. Treat the whole file as private.

### A successful note edit can go further than Save

When a remote note is open, an edit can start a sync timer. A tool promising to leave the buffer unsaved could still cause the edit to be published. [Workbench tools](examples/SESSIONS.md#chapter-agent-tools-dispatch) mark remote notes and reject generic buffer edits and saves on them. Resolve a conflict in Notes before publishing.

For local notes try `Bench [1]/Run?.*` as an ID. Listing a result, opening that exact path and editing the right file are three separate tests. [Try the lookups](examples/WORKBENCH.md#chapter-notes-mcp) before reading [the writer tests](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/tests/test-workbench-mcp.lisp). A newly created note and a [Calendar daily note](examples/DESKTOP.md#chapter-calendar-note) are published with a hard link. If another writer wins the name, its file survives. An existing MCP note keeps its owner, group and ordinary mode on replacement or the write fails.

New pages need a filesystem with hard links. Replacement doesn't copy every extended attribute or access control list. Two requests still have no shared revision check. A read followed by an edit is no guarantee that nobody else wrote between them.

## What would count as success?

### The copy that outlived the next copy

A slow Wayland client asks for a large image. Before it finishes, you copy the word `next`. Which bytes should it receive?

The clipboard has one current selection and can have several readers of older selections. [The transfer test](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/tests/test-clipboard-selection.c) fills the pipe, changes the current selection, then compares what the slow client received with the first image. The compositor keeps the requested data with the transfer and yields when the reader falls behind. There are four pending slots and an idle timeout of fifteen seconds. An early disconnect also has to free the transfer.

Try the [text case](examples/DESKTOP.md#chapter-clipboard-line) on paper. Forty thousand copies of `é` take 80,000 UTF-8 bytes. The native clipboard accepts up to 65,535. After **Copy**, a **register only** message means the Editor has the new text locally. `Ctrl+V` can still paste something older. Recover the register with `Ctrl+Y` in Insert mode in that view. A rejected **Cut** leaves selection, text and register alone. [The Editor checks](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/tests/test-clipboard-editor.lisp) exercise both paths.

### Wait returned zero twice

[Run the terminal experiment](examples/SESSIONS.md#chapter-terminal-read-gap). The first wait succeeds while the program is still blocked for input. The second succeeds when it's finished. The child reports `result=7`. A wait can succeed because the condition you requested is true.

Try the [same child exit status in glish](examples/WORKBENCH.md#chapter-jobs-wait). The first `wait` returned 7. The second returned 127 because the job was gone. The shell had consumed the result. SIDE2 had answered two questions about session state. A command name and a terminal number can't tell you which question you're asking.

Now look for part 500 in the transcript. You asked for 500 extra lines. You got parts 008–416 and 508–530. On the reviewed SIDE2 server, one capped read of scrollback was followed by the visible screen. We held the screen still and asked for **91** extra rows. The missing interval came back. [The test](tests/terminal-read.py) starts a private daemon. Don't try to reconstruct a moving transcript by assuming fixed offsets.

The same question came up in the Shell delete dialog. A close acknowledgement can precede process exit. Someone else can rearrange the pane in the meantime. Generix now checks the original connection, workspace revision and pane before changing the layout. [Read the partial outcome](examples/SESSIONS.md#chapter-terminals) before retrying. Check both the process and the tab after **RESNAPSHOT**.

**An open design question for the server.** [Two writers](examples/SESSIONS.md#chapter-two-writers-run) show how a stale layout can be refused while a stale title still wins. The client can prevent an obvious mistake when it knows about the newer title. Only the writer accepting the request can catch a competing rename that hasn't reached the client yet.

### An answer for the right story at the wrong time

Choose story 5, then 8, then 5 again. Release the first request while the final request waits. A check against the selected story ID would admit the old reply. [The Hacker News lesson](examples/APPS.md#chapter-hacker-news-identity) follows Folio’s request identity and the story ID. [The pictures](tests/scenes.lisp) use the Folio window and a controlled mock provider.

**Folio follow-up, 2026-12-20.** Open one story and highlight another in the list. The browser button under **Source** could follow the highlighted row while displaying the first story's address. The button now uses the displayed submission. A second experiment requests a profile, then moves to another reply before delivery. Folio now checks the reply ID before displaying the profile. Run `make test-folio-hn` in Generix to try both with a mock provider and browser.

**Folio follow-up, 2026-12-23.** A Lemmy post counted 40 replies and its discussion came back empty. The request succeeded. It had asked the browsing server for comments without naming a scope, and the server returned only those written by its own members. Folio now sends `type_=All`. A successful empty answer deserves the same suspicion as an error when another number on the screen disagrees. [The Lemmy fixture](https://github.com/cl-LILAC/generix/blob/main/tests/folio-lemmy.lisp) refuses a request that leaves the scope out.

Three variations are worth tracing.

- [Stop a reply](examples/APPS.md#chapter-llm-studio-cancel) with a completion already waiting. The consumer now checks whether that turn is still active. The partial reply stays in memory. Sending a new message can include it and save it later.
- [Change the rendering service](examples/APPS.md#chapter-diffusion-studio-keep). The client clears stale selections and uploaded inputs. A cached image path can still collide when services reuse job IDs. Keep a separate copy of the pixels and their settings.
- [Disconnect an agent](examples/SESSIONS.md#chapter-attention) with a question pending. A missing item used to be recorded as `:answered-elsewhere`. The history now says `:no-longer-listed`. Which side could supply evidence of an actual answer?

## Which code ran?

### Two machines with the same model

Ask a test double to identify itself. Ask the emulator. Both can say `cgb-e`. The [status call](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/apps/gbc-studio/mcp-server.lisp) now reports `backend` from the machine object as well as the requested model. [The Slime Arena experiment](examples/CHROMA.md#chapter-studio-automation-transport) checks the PID and requires `sameboy` before loading the game. Even a live server in the correct process can be attached to a different window. Check the ROM checksum, too.

### The preview that should have turned red

One shader compile can succeed in Lisp and fail in the graphics driver. The previous GPU handle can still be valid. That gave us a plausible picture with the name and revision of a program that didn't draw it.

[The test](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/tests/test-shader-desktop.lisp) registers a red shader, makes the driver reject it and checks the pixels, renderer and revision together. The new preview uses the registered CPU program on that path. A Lisp compile failure keeps the previous revision. [Read the two indicators together](examples/WORKBENCH.md#chapter-shaders-fault) before using the picture as evidence. A shared shader name can also affect the desktop backdrop.

### The eighty bytes that appeared in two idle windows

A quiet Settings test occasionally measured 80 bytes of allocation. Handbook saw the same number. Running either test again could make the problem disappear. What do those windows share?

Both step the desktop session. An allocation trace found a failed file lookup and a read of `WLR_BACKENDS`. Every five seconds the panel checked for a missing quota file, even with AI Quota closed. The missing-file case now uses an ordinary metadata result. The countdown reuses its label while the minute stays unchanged.

[The regression](https://github.com/cl-LILAC/generix/blob/83b63cc28ed3df465b24fe0563d4416ba9cd1557/tests/test-perf-apps.lisp) forces 128 polls with no file, publishes a snapshot, then repeats the measurement and removes the file. Both loops measured zero bytes here. The second half matters. Disabling the poll would make the first result look excellent. [The chapter](examples/APPS.md#chapter-quota-cache) also covers duplicate bucket keys, where the last value could hide the tightest limit.

A different measurement caught 32 KiB with Meta-Run open and zero repaints. The number alone couldn't tell us why. [Put a single cons cell into one sample](examples/BUILD.md#chapter-ui-toolkit-idle) to distinguish the window's work from a timed bar update. On our build this caught 16 bytes and left the second sample at zero.

### The shell function that didn't run

[The glish exercise](examples/SESSIONS.md#chapter-command-lines-shell) defines a function named `echo` in a fresh process. `type echo` finds the function. Executing `echo` invokes the builtin. Search order differs between the query and the evaluator at the reviewed revision. In a separate [subshell experiment](examples/WORKBENCH.md#chapter-shell-state) the directory and environment revert while a Lisp property survives.

The behavior in these two examples belongs to the companion shell. The Handbook records the observation against its revision. When a future checkout changes it, [repeat the experiments at both revisions](examples/BUILD.md#chapter-maintaining) before changing the explanation.

---

## Original desktop investigations

The first five problems below reproduced on [Generix 12362c3](https://github.com/cl-LILAC/generix/tree/12362c3a4d644205f8545a792a157167ae9a9d1d). Testing screenshot delivery exposed a separate error in the pixels being delivered. The first edition checked the repairs on [Generix bb92f7f](https://github.com/cl-LILAC/generix/tree/bb92f7fc5d30ae69130832fee57c619232a9b6e3). To revisit an earlier result, use [the original experiments](https://github.com/cl-LILAC/generix-handbook/tree/1a80ba2c550986ace827eaf4ad8629fea804fa5e/tests) with that earlier desktop. Use throwaway files.

### What is safe to write?

#### Saving the first 64 KiB as the whole document

Write 65,536 ordinary bytes followed by `TAIL`. The old File Browser gave its preview the file's pathname. Enabling writing and invoking Save replaced all 65,540 bytes with the visible prefix. A test that stopped at the read-only indicator missed the loss.

[File Browser](examples/DESKTOP.md#chapter-files-save) now reads one extra byte to distinguish a file exactly at the limit from a longer one. A partial or lossy preview stays read-only. The editor also asks the Browser to check the original before saving, even if someone clears the read-only flag from Lisp. [The chapter test](tests/desk-objects.lisp) forces that route and checks the tail. [The Browser tests](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/tests/test-file-browser-v2.lisp) also exercise decoding, the exact boundary and a change on disk.

**Limit.** A comparison catches changes visible at the time of the check. Another writer can still race the replacement. Treat a refusal as a reason to preserve your edits separately and read the file again.

#### Saving defaults over unread settings

Put an error in `settings.lisp` before the form setting the window gap to 23. Startup leaves 12 live. The old desktop exported that value over the unread 23 when you changed the font. The control that saved the file had no way to know how much of it the loader had seen.

[The settings loader](examples/DESKTOP.md#chapter-settings-partial) remembers which file failed. Edits still take effect. Automatic writes pause and explicit export to that destination is refused. [The two-file experiment](tests/desk-config.lisp) reloads only `config.lisp` first. That leaves the protection in place. Repair and successfully reload the generated file and the gap becomes 23. Then an unrelated font edit can save it. [Settings tests](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/tests/test-settings.lisp) cover rebinding, an alternative spelling of the same file, the warning and export to a separate recovery file.

**Limit.** Successfully evaluated forms can already have changed the desktop before a later form failed. Make a copy before repairing the file. Reloading can reapply earlier forms.

#### Deleting every event with a matching UID

[The calendar experiment](tests/desk-calendar.lisp) puts a repeating meeting on February 29 and March 1, and a copy with the same UID in a second calendar. The old delete operation removed both entries. Selecting one day had provided the program with more information than the write operation kept.

[Skip once](examples/DESKTOP.md#chapter-calendar-skip) carries the source file, UID and original occurrence start to the backend. It adds an exception to the series. **Delete series** requires a separate request. Try deleting the series using the March 1 selection made before the skip. The backend refuses the stale request. Fetch a fresh row and the delete affects just that calendar. [Calendar tests](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/tests/test-calendar.lisp) also check all-day spans, local and UTC times, imported properties and ambiguous identifiers. Rules with unsupported constraints such as `BYMONTHDAY` or ordinal `BYDAY` remain protected from deletion.

**Limit.** This is a local calendar with a subset of recurrence rules. Preserve the original of an unfamiliar import. An existing [daily note](examples/DESKTOP.md#chapter-calendar-note) remains your document even after the agenda changes.

### What did an action actually accomplish?

#### Returning a window that the user cannot see

Open Calendar in DEV, pick a different date, switch to WEB and run `>open-calendar`. On the older desktop the result was the very same Calendar object, with the right date, hidden on DEV. The window chooser knew how to follow it. The command did less.

[Three routes](examples/DESKTOP.md#chapter-ownership-routes) now use a session operation, `reveal-window`. The application decides which object to reuse. The session verifies the live window, follows it to its Activity or brings it here when requested, raises it and focuses it. [The workspace test](tests/workspace.lisp) checks identity, date, visibility and focus together. [Session tests](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/tests/test-wave-k1.lisp) exercise a second output, a floating target and a stale reference.

**Try next.** Open Handbook, switch Activity and invoke its command again. Compare this with **Workbench → Docs → Handbook**. How many independent reading positions should those actions produce?

#### Reporting a clipboard copy that failed

[The rejecting clipboard](tests/desk-windows.lisp) accepts a call with a valid PNG signature and returns −1. The old overlay showed **Copied**. Encoding had succeeded. Delivery had failed.

[The overlay and Image Studio](examples/DESKTOP.md#chapter-screenshots) now keep the encoded bytes and separately check whether the clipboard accepted the full length. A failed transfer leaves the picture available to save or retry. [Overlay tests](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/tests/test-screenshot-overlay.lisp) exercise rejection, a short write and retry. For the positive case a separate Wayland client read a 169,610-byte image with `wl-paste -n --type image/png` in a private headless session. Its bytes matched the encoded PNG.

**Try two saves.** The overlay and Studio used timestamped names precise only to the second. Repeating a save could replace the first image. Both now open a new file exclusively and add a numeric suffix on collision. The [chapter test](tests/desk-windows.lisp) follows a rejected copy with two saves and decodes both files. Explicit Lisp paths still allow replacement.

**Limit.** Acceptance says what the compositor took. It cannot promise which format the next application's Paste command will request.

#### Copying the wrong output successfully

Move a window to an output left of the primary one. Then try a 2× output. In the first experiment the old direct capture showed the primary monitor. In the second, Image Studio produced a one-pixel sliver. A successful clipboard check would have passed both.

[Readback](examples/DESKTOP.md#chapter-screenshots-readback) now starts at the selected physical output, orients its pixels and converts the logical rectangle relative to that output into pixel bounds. [The two-output test](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/tests/test-multimon.lisp) compares actual image content. In a headless run all eight rotations and reflections of the same window produced identical upright captures.

**Limit.** These are software-rendered wlroots outputs. Physical scanout, GPU-specific paths and a window spanning displays with different scales merit separate checks.

### Where else does this distinction matter?

In [Save World](examples/DESKTOP.md#chapter-world-handoff), Workbench can see unsaved documents. The client can check the frozen parent against its expected digest. The service can identify the user and the selected generation. Each knows a different fact about the proposed save.

Take the [two-window CHROMA Studio experiment](examples/CHROMA.md#chapter-studio-design) next. If two editors could write to the same machine, which object could tell you which build it loaded? Which operation has to check that fact again? The extra byte in File Browser is a small example of the same design problem.

## A missing gauge and an idle lid

An empty power-supply directory used to yield a reassuring AC indication. The panel now distinguishes unknown power from a confirmed external source. A system with no power-supply driver can therefore explain both **N/A** and an ignored lid policy. A separate input capability is needed for the lid itself. Compare the three inputs to `power-policy-action` in the offline system exercise.

A second failure involved routing. The supervisor's shutdown latch once accepted suspend. The client and supervisor now reject that route independently. The Service Manager socket tests keep shutdown requests separate from calls to the session sleep bridge.
