<!-- Generated from pages/ by make preview. Edit the chapter sources. -->

# The Generix desktop

Generix Handbook · Draft · Generix `8c7c4da` · LILAC OS `b8a273b`

<details>
<summary>Source revisions for this edition</summary>

- [generix](https://github.com/cl-LILAC/generix/tree/8c7c4da033c59f135f5f9838015082679b639c4c) `8c7c4da033c59f135f5f9838015082679b639c4c`
- [cl-side2](https://github.com/cl-LILAC/cl-side2/tree/1300f90ed3c12ebefa04834bf53da224e8736342) `1300f90ed3c12ebefa04834bf53da224e8736342`
- [lilac-os](https://github.com/cl-LILAC/lilac-os/tree/b8a273beae47664e6ddb2f0274cd9609a047e819) `b8a273beae47664e6ddb2f0274cd9609a047e819`
- [lilac-init](https://github.com/cl-LILAC/lilac-init/tree/af98561cc56ff5f113f008540e6e9e007e4e7d63) `af98561cc56ff5f113f008540e6e9e007e4e7d63`
- [herbarium](https://github.com/cl-LILAC/herbarium/tree/4a34e9c7dd7c252f9142d91fdabf60dca55fb669) `4a34e9c7dd7c252f9142d91fdabf60dca55fb669`
- [side2d](https://github.com/cl-LILAC/side2d/tree/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75) `bef6c9c3ac523afe46c2fffa07aec3a39f7abd75`
- [cadrlet](https://github.com/cl-LILAC/cadrlet/tree/10a881925e4e775bb998bba387c33c6bc137988a) `10a881925e4e775bb998bba387c33c6bc137988a`
- [glish](https://github.com/cl-LILAC/glish/tree/6dad837cdf32c4cdf31387de5654387da28d6661) `6dad837cdf32c4cdf31387de5654387da28d6661`
- [glisp](https://github.com/cl-LILAC/glisp/tree/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf) `0008bf7b886c82a28cbb965fa9c01ac993a9b3bf`
- [generix-font](https://github.com/cl-LILAC/generix-font/tree/21017a38765e1bda5b551de32589a9eb17b606c6) `21017a38765e1bda5b551de32589a9eb17b606c6`

</details>

Start at the clock. Open a window, change how the keyboard works and follow your edit through the running Lisp image and back to disk. Each chapter begins at the controls. **Under the hood** follows the Lisp. **System design** asks where the behavior belongs.

[Download the searchable offline edition](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/handbook.html) · [Setup and verification](../CONTRIBUTING.md)

## Contents

1. [What opens when you click the clock?](#chapter-inside-generix) — Open Calendar twice. Follow a click through a Lisp image and out to the display.
2. [Find a command, a window or a way out](#chapter-first-steps) — Use Meta-Run without guessing what Return will do. Recover focus and leave safely.
3. [Read the lamps and rearrange the Front Panel](#chapter-front-panel) — Identify a warning before clicking it, move the Apps drawer and find the panel again.
4. [When the desktop seems stuck](#chapter-escape-hatches) — Find out what still responds, recover the keyboard and leave a nested run safely.
5. [Move a shortcut without losing another one](#chapter-bindings) — Page with the arrow keys, remap a shortcut, and play a sequence in a terminal.
6. [Why is Activity Monitor called process-inspector?](#chapter-names) — Follow one window from the launcher to a process, a Lisp symbol and a service.
7. [What did I click?](#chapter-presentations) — Take a command off the screen, ask it for help and pass it back to Lisp.
8. [Where did the second line go?](#chapter-clipboard) — Paste two lines into two windows, then recover an object after replacing its text.
9. [Where did my window go?](#chapter-windows) — Move an Inspector out of a split, find it again and trace who owns each rectangle.
10. [Why doesn't moving right undo moving left?](#chapter-dividing) — Resize a pane, swap two tiles and predict where a sideways move will take you.
11. [Why did that dialog float?](#chapter-window-policy) — Follow one window through placement, focus and frame changes, then replay a saved layout.
12. [Change the desktop font and decide what sticks](#chapter-settings) — Try monospace controls, trace the last change and check what the next login will use.
13. [Whose keyboard and pointer are you changing?](#chapter-input) — Tune key repeat, choose a layout and trace a pointer setting to the device.
14. [Make a quieter desktop and put it back](#chapter-themes) — Try Indigo, flatten the controls and discover which changes follow a theme home.
15. [Which Lisp am I changing?](#chapter-live-lisp) — Compare two processes, recover a stopped evaluation and see why old code can keep running.
16. [Which desktop will I get tomorrow?](#chapter-epoch) — Read four choices on the map. Follow an edit into a saved desktop and plan a trial.
17. [What survives a reload, a build or a login?](#chapter-world) — Give F1 a different name. Follow two edits from the running desktop to tomorrow’s login.
18. [An appointment and a daily note](#chapter-calendar) — Read a day, make an appointment and find out why the note can disagree with the agenda.
19. [Which file will the Browser send?](#chapter-files) — Find source, copy a batch and predict what Splice will put in the Listener.
20. [Capture the part that matters](#chapter-screenshots) — Freeze a frame, mark a split and check which version ends up in the PNG.
21. [Who should bring a window back?](#chapter-ownership) — Compare three ways back to Calendar. Trace the contracts that keep a refactor honest.

---

<a id="chapter-inside-generix"></a>

## 01 · What opens when you click the clock?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

[`try-desktop.sh`](../examples/try-desktop.sh) · [`try-desktop.lisp`](../examples/try-desktop.lisp)

Click the clock and pick a date. Now open Calendar from the keyboard. Will you get a second window? Will it remember your date? The Listener on the left can answer both questions.

<a id="chapter-inside-generix-clock"></a>

### One window, two ways in

![The Listener at left counts two windows in DEV. Calendar at right has tomorrow selected. The clock at the bottom opened it.](../examples/figures/clock.png)

*Workspace. The Listener at left counts two windows in DEV. Calendar at right has tomorrow selected. The clock at the bottom opened it.*

Start in a Generix workspace with Calendar closed. If you have an unfinished event, finish it before trying this. Open the [Presentation Listener](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/apps.lisp#L250) with [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638). **Super** is often the key with a Windows logo. Keep the Listener in view. It doubles as a list of the windows in your current workspace, called an **Activity**.

If you're reading away from Generix, use the picture. To try the controls with a fresh profile, see [Open a practice desktop](#chapter-inside-generix-practice). Its Listener starts open.

1. Left-click the clock. Find **Calendar & Agenda** in the Listener's list. Click a day other than today. In the picture the 17th is today and the 18th is selected.
2. Press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412). In a practice window click **λ → Meta-Run...** inside the window instead. In the box type `>open-calendar`, including the `>`. Look for **Cmds** and the highlighted `open-calendar` row. Press Return.
3. Check the date and count the Calendar rows. There is still one. It still has your date. Click the clock again. Now the window closes.

The clock is a **toggle**. The keyboard command means **open or focus**. If all you want is to get back to your date, use the command. It follows the window even across Activities. To bring Calendar to the Activity you're using, search for `#Calendar` in [Meta-Run](#chapter-first-steps-find) and press `Shift+Return`.

<a id="chapter-inside-generix-neighbors"></a>

### Two kinds of neighbor

![Read the two Listener lists. One counts two windows. The other counts one. Both are right.](../examples/figures/nested.png)

*Two sessions. Read the two Listener lists. One counts two windows. The other counts one. Both are right.*

**Generix is a desktop written in Common Lisp.** In the Linux setup described here it is also a Wayland compositor. It decides which windows you can see, where to put them and who gets your next keystroke. The panel, Calendar, Listener and the window manager share a running Lisp system, called an **image**. A Calendar window has a Lisp object behind it. The Listener can ask that object a question.

A conventional Linux application can sit in the next tile. Its process supplies a Wayland surface. Generix knows where that surface is and can request that the client close. The client's private document and undo history stay in the client. Look for `NATIVE` or `FOREIGN` in the Listener. That's a useful first clue about where a change belongs.

**LILAC OS** can install this desktop, start it at login and remember which build you chose. You can also run Generix from a checkout inside an existing Wayland desktop. In that case the *entire* Generix workspace looks like one window to the outer desktop. Clicking the Listener changes focus inside Generix. It can't stop the outer desktop from intercepting a shortcut.

Look again at the two window lists in the picture above. We ran Generix inside Generix. The left Listener sees itself and one `FOREIGN` window named **wlroots - WL-1**. Look inside that window. The right Listener sees only itself, marked `NATIVE`. If you open Calendar on the right, which count will change? The right list grows to two. The left stays at two. The inner compositor sends new pixels through the surface the outer desktop already has.

<a id="chapter-inside-generix-practice"></a>

### Open a practice desktop

On Linux with Wayland, use a Handbook checkout with Generix and cl-side2 beside it. From the Handbook directory, check the dependencies and build the two libraries once. If a check fails, resolve the missing dependency before continuing.

```sh
make -C ../generix check-wlroots-deps check-font-deps
make -C ../generix wlroots font
make try-desktop
```

The first launch compiles Lisp. The terminal prints a temporary home. In the new window you can change a key, try a font, create a calendar entry or copy the files in **Documents**. Open [the practice notebook](WORKBENCH.md#chapter-notes-pages) to try a link and a task. Workbench starts with automatic SIDE2 connections off. The Switchyard panel starts offline. Its **Refresh** button stays offline too. Workbench’s remote notebook returns an empty list and refuses remote reads and writes. Settings changes inside this window go to the temporary profile. Use the outer window's close button or [quit the inner session](#chapter-first-steps-recover). On normal exit the temporary home and everything you saved there disappear. Launch again to start fresh.

**Use sample data.** This changes the home directory for the exercise. Lisp, programs and the file browser still run as you and can reach real files, devices and services outside that directory. Use your installed desktop for the [packaged World](#chapter-world) controls.

<a id="chapter-inside-generix-outer"></a>

#### Which desktop gets the key?

Keep the edge of the practice window in view. If Generix runs both desktops, the outer one keeps Super combinations. Pressing Super with a comma can change which Settings window you are looking at. The host can also act on `Alt+x` while passing it on. Use the **inner λ menu** throughout these exercises.

- For a command, choose **Meta-Run...** and check that its box sits inside the practice window before typing.
- For a setting, choose **Applications → Settings Studio**. An editor outside this window will need the full path starting at the printed temporary home.
- To leave, choose **Quit Generix...**. Confirm only if the question is inside the practice window. If you can't tell, press Escape on its own.

For an example from the book, choose **λ → Applications → Handbook** inside the window. Choose **Inside Generix**. Use **Continue into Lisp** to reach the date example below. Copying from an outer browser can leave the inner [clipboard](#chapter-clipboard-paste) unchanged.

For a tour of the controls, continue to [Getting around](#chapter-first-steps). For the experiment below, open Calendar again and pick a date.

### Under the hood

<a id="chapter-inside-generix-query"></a>

#### Ask the window for its date

New to Lisp? Try [changing 42 to 43 in the Sandbox](WORKBENCH.md#chapter-tour-start) first. Come back to Calendar when you can predict what changing a number in a function call will do.

This expression walks the desktop's native windows, picks out the Calendar applications and asks each one for its selected date. Read it first. The Listener runs Lisp inside the desktop. Despite the `CL-USER>` prompt, it reads short names like `session-native-windows` in the `GENERIX.SESSION` package.

**Copy example** replaces the clipboard contents. Click it in the native Handbook, then click the empty Listener field beside the prompt and press `Ctrl+V`. The field takes one line. Use Home and End to check that the expression starts with `(loop` and ends with `app)))` before clicking **Eval**.

```lisp
(loop for w in (session-native-windows *active-session*) for app = (generix.windows:native-window-app w) when (typep app 'generix.calendar:calendar-app) collect (generix.ui:calendar-date-iso (generix.calendar:calendar-app-selected-date app)))
```

For the picture you'd get `("2026-12-18")`. Select another date and ask again. Close the window with the clock and repeat. With no other Calendar instances, the answer is `NIL`. [Ask a command for help](#chapter-presentations-command) uses the same evaluator to retrieve something you can click.

Reopen Calendar. The form walks all of this session's native windows. `(list-windows)` calls [`list-windows`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1786), which asks the engine for surfaces in the **current** Activity, including foreign ones. Move Calendar to another Activity and those two questions give different answers.

<a id="chapter-inside-generix-trace"></a>

#### Reconstruct the first click

1. The clock widget in [bar-widgets.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/bar-widgets.lisp) recognizes button `272`, the left button. It calls [`invoke-clock-action`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/front-panel.lisp#L1473). Calendar installs a hook named [`%front-panel-clock-click`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/calendar.lisp#L1002) if that hook is free. Its entire job is to invoke [`toggle-calendar`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/calendar.lisp#L988).
2. The toggle looks for a remembered live window in this session. With none, it calls [`open-calendar`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/calendar.lisp#L979). Calendar passes its remembered window to [`open-session-tool`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1387). On the first call the session uses [`launch-application`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L1001) with the name `calendar`. The application registry supplies a constructor. Running it makes a [`calendar-app`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/calendar.lisp#L404) with a grid, agenda and local calendar backend.
3. [`make-native-lisp-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L239) wraps the application in a window. The engine registers a [`surface-entry`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L58) with a link back to the window. The session adds the window to its list, then uses [`reveal-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1334) to follow the entry to its Activity and invoke [`focus-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L583). Calendar remembers the window the session returned.
4. On your second open, the session checks [`native-window-live-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L251) and membership in the current session. Both pass. It skips construction, so the grid still holds the selected date. Click the clock again and the toggle takes the other branch, invoking [`close-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L783).

The registration, application, window and surface entry are four different things. Only one has a selected day. Only one has the rectangle the compositor needs. That's why inspecting the entry can tell you where Calendar is without telling you what day you're looking at.

<a id="chapter-inside-generix-frame"></a>

#### Get the result onto glass

`open-calendar` has returned and no pixel has had to change yet. Follow one pass of [`session-step`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L3381) in the workspace created by [`make-workspace-session`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L3002).

- **Receive.** The session runs pollers, drains requests for evaluation and waits for activity. [`engine-drain-events`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2800) delivers queued events. The engine's input callback enters [`%handle-session-input`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp#L1461). The clock click above happened on this path.
- **Update.** The session drains the evaluation queue again, advances key repeat and motion, and synchronizes the workspace. [`session-sync-workspace`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-chrome.lisp#L2463) handles the panel, window decorations and native contents. A dirty window needs fresh pixels. A change in placement can require a fresh scene even when its contents haven't changed.
- **Commit.** [`engine-tick`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2814) runs with both forced commit and a second event drain disabled. With a dirty scene and an output ready, it obtains a frame buffer for drawing instructions, calls the layout hook and commits the frame. A quiet iteration can skip that work.

The hardware abstraction layer, **HAL**, is the interface below the engine. Compare the event and draw records in [hal.h](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal.h) with the Lisp side in [hal-abi.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/hal-abi.lisp). In this installation the C backend uses wlroots for Wayland and output. These calls cross a language boundary inside the compositor process. The Wayland client in the next tile crosses a process boundary.

<a id="chapter-inside-generix-session"></a>

#### Find your session

The prompt in a terminal, a separate SBCL process and a desktop Listener can all read Lisp. Only one naturally has your open Calendar to hand. In the Listener, try this one line.

```lisp
(list (sb-posix:getpid) (session-display-name *active-session*) (generix.world:packaged-p))
```

Read the result beside **=>**. The first value is the desktop's process ID. The second names the Wayland display that **Generix offers its own clients**. In nested mode that's a different job from the connection to the outer display. The third tells you whether LILAC prepared this image, which changes [how Reload works](#chapter-world-loader). Display mode and packaging answer different questions. A standalone session launched from a developer checkout still uses that checkout's code.

If you're reading the startup code, follow `make run-nested` in the Generix [Makefile](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/Makefile) to [run-nested.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/scripts/run-nested.lisp). The script loads the system and calls [`run-nested-session`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L3758). Compare [`run-standalone-session`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L3830). Both create a workspace, try to load your configuration and plugins, enable automatic saves and enter a loop around [`session-step-guarded`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L3559). Neither asks for a Listener at startup. Our exercise opens one.

That order matters. An empty desktop can have successfully evaluated your startup Lisp. Conversely, [`%load-user-config-safe`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L3585) can print a configuration warning and still leave you with a working panel. Check the launch log if a new shortcut is missing. You can [query the active binding](#chapter-bindings-lookup) even if the optional REPL server failed to start.

Compare `examples/try-desktop.sh` and `examples/try-desktop.lisp`. The shell keeps the outer display's absolute address before changing the runtime directory. Two sessions can both offer a socket named `wayland-0` in different directories. The Lisp calls [`make-workspace-session`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L3002) directly, asks for the Listener and skips user startup files, plugins and the TCP REPL. It enables automatic saves inside the temporary home.

Why does the loop test two things? The inner [`quit-session`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1671) can clear the running flag. Closing the window from the **outside** can instead remove the inner desktop's only display. In our first experiment the window was gone but the Lisp process kept running. This example also checks [`engine-output-ready-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1167) and calls [`destroy-desktop-session`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L3142) on either exit. A session managing several monitors would need a different policy.

<a id="chapter-inside-generix-hud"></a>

#### Can the list of settings mislead me?

Suppose you want a taller Listener. The index offers [`hud-height`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L779). Before editing it, look for the code that reads it. Both launchers above call `make-workspace-session`. The Listener and Inspector are windows there. Manage them through the [layout](#chapter-windows).

The older `make-desktop-session` in [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp) does have a bottom overlay. At this revision it takes a `:hud-height` argument defaulting to 236, then caps that height according to the output. The setting has a default of 240. The constructor never reads it. Seeing the new number survive a save and reload would establish that you can store it. Finding the consumer is the next step.

### System design

<a id="chapter-inside-generix-owner"></a>

#### Where would you put “open on this date”?

Suppose a note has a date in its title and you want one click to reveal that day. The front panel already knows how to find Calendar. Copying its hook would be a bug. On the second click you'd lose the window you wanted to show.

Look at the argument of [`open-calendar`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/calendar.lisp#L979). It accepts a presentation object and recognizes a calendar date. Try this in the Listener with Calendar on your current Activity.

```lisp
(invoke-command 'generix.calendar:open-calendar (generix.ui:make-calendar-date 2028 2 29))
```

You should get leap day. Repeat the form. The same window stays open. The caller supplied a date, the opener decided which instance to use, and [`calendar-app-select-date`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/calendar.lisp#L568) let the grid notify the agenda. A note reader can use that operation without knowing which widget displays February. [Calendar](#chapter-calendar) follows an event through to disk.

A date belongs to Calendar. Following a window to its Activity is a service the session offers every tool. [Compare three openers](#chapter-ownership-visibility) and predict which one can move that window to you.

### See also

[Getting around](#chapter-first-steps) · [Windows and Activities](#chapter-windows) · [Changing live Lisp](#chapter-live-lisp) · [Who owns the fix?](#chapter-ownership)

[Back to contents](#contents)

---

<a id="chapter-first-steps"></a>

## 02 · Find a command, a window or a way out

> **Needs review.** Last checked against 2026-12-22 generix@1440457. This preview uses different or uncommitted sources.

Remember one shortcut, [`Super+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412), and two characters, `>` and `#`. The first asks what you can do. The second asks where your work went.

This chapter starts in a running Generix workspace. In a [nested desktop](#chapter-inside-generix-outer) the host can act on Super or `Alt+x`. Click **λ → Meta-Run...** in the smaller desktop wherever these steps ask you to open the launcher. Check where the box appears. The offline book shows default keys. The native reader looks up highlighted shortcuts in your [live keymap](#chapter-bindings). Use **Reload** after a key change.

<a id="chapter-first-steps-commands"></a>

### Run a named command

![The > prefix selected Cmds. Return will run open-calendar. The Listener underneath lists the floating dialog as a third window.](../examples/figures/launcher.png)

*Meta-Run. The > prefix selected Cmds. Return will run open-calendar. The Listener underneath lists the floating dialog as a third window.*

Press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412). Type `>open-calendar`. You should see the **Cmds** tab light up and a row marked `[CMD]`. Check the name, then press Return. Try once more and press Escape before Return. The dialog goes away without running the row.

**Use Cmds while exploring.** In compact **All** or **Apps**, Return can run what you typed through a shell after a search with no matching row. A recognized program name followed by arguments can do that even while Atlas is searching. Shift with Return can force it. Don't paste unfamiliar text there to see what it means. With `>` and no matching command, Return leaves the search open. A fuzzy match can still run, so check the highlighted name.

<a id="chapter-first-steps-atlas"></a>

### Compare matches in Atlas

Press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412) and type `>open-`. Move down a few rows. Remember the highlighted name, then press **F2** or click **Expand F2**. The same Meta-Run window grows. Your query, cursor and selected result stay in place.

**Atlas** shows the selected description beside the list. A narrow window puts it below. Drag the divider to give one side more space. Try the arrow keys or click a row to preview it. Page Down skips eight results. When several rows share a title, check the passage on each row before choosing one. Return or the button below the preview runs the selection. The launcher closes.

In Atlas, Return with no selection leaves the query open. If you type a program name with arguments, the program row matches only the name. Check the full command before pressing Shift with Return to run it as typed.

Try again with `>open-calendar`. Press Escape once to return to compact Meta-Run. Press it again to dismiss the launcher. F2 also switches back. In compact view clicking a result still activates it immediately.

You can also match words inside a command description. Atlas hides previews for password entries. The dedicated [Shelf](#chapter-presentations-shelf) search and Workbench pickers keep their own controls.

<a id="chapter-first-steps-atlas-actions"></a>

#### Choose an action

Type `>open-calendar` and press **F4** or click **Actions F4**. Try it in compact Meta-Run and in the expanded view. **Run command** starts selected. Move down to **Inspect result** and press Return to read the command’s help without opening Calendar. You can also choose **Pin to Shelf** to [keep the command](#chapter-presentations-shelf) for this session.

To keep searching, press Escape or F4 while the menu is open. Clicking outside the menu or choosing **Cancel** does the same thing. Your query, cursor and selected row stay in place.

The actions depend on the row. With a passage selected, **Open passage** jumps to the match and **View whole document** starts at the top. On a saved file, **Copy path** puts the full path on the clipboard. On a window, **Pull to this display** brings it to the display showing Meta-Run and joins it to the current Activity. A chat offers **Focus shell** and **Show in Chat**. Inspecting a chat result shows its source and line number without copying the conversation into the Inspector.

The menu acts only on the selected result. It stays unavailable for an empty result list, a password or a program name followed by arguments. If the source changes while the menu is open, check the current row and open the menu again.

<a id="chapter-first-steps-atlas-search"></a>

#### Find a passage you remember

Press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412) and type `?the keyboard`. Wait for **Searching local text...** to clear on the first search. Look for a `[BOOK]` row, press F2 and compare the highlighted phrase with its neighbors. Return opens that line in Handbook and reveals the reading depth it needs. This works with a local edition. See [how to find the book](#chapter-first-steps-handbook) if none is installed.

Atlas looks for three or more consecutive characters on one line, ignoring case. You can keep typing to narrow it down. Two lines in one document give you two results. **All** mixes these passages with ordinary launcher results. Use `?` for Handbook, Notes and chats, `#` for open buffers or `@` for files. The existing search by name still works. Check the badge and highlighted name before you press Return.

<a id="chapter-first-steps-atlas-live"></a>

#### Find an edit before you save

Type `brass bell` into a scratch buffer in Workbench or Lisp Editor. Leave it unsaved. Press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412) and type `#brass bell`. Look for a `[LIVE]` row. An asterisk marks unsaved edits or a buffer without a file. Press F2 to read the surrounding lines. Return selects that same buffer and moves the cursor to the phrase.

While a file is open, Atlas searches the editor's copy in place of the saved lines. Closing the buffer reveals any matches from the saved index again. Open local Notes participate only when you enable Workbench Notes.

<a id="chapter-first-steps-atlas-chat"></a>

#### Find the shell behind a conversation

With a [SIDE2 agent connected](SESSIONS.md#chapter-side2-find), search for a few words from a message you remember. Try `?blue pennant` if the message contains those words. Look for `[CHAT]`, check the host and shell, then press F2.

- **Return** focuses the agent's shell in Workbench. If several shells claim that conversation or the agent has no external session ID, pick a shell explicitly or press Escape. **Message source** marks the shell that supplied the passage.
- **Show in Chat** or `Ctrl+Return` takes you to that message in Workbench. This also works for an assistant's reply. Newer messages can appear below it.

Atlas searches recent user and assistant messages. It skips tool output, system messages and reasoning. When the connection drops, the matches disappear. If an edit or a disconnect invalidates a result before you open it, search again.

<a id="chapter-first-steps-atlas-sources"></a>

#### Choose what Atlas searches

The Handbook, open buffers and connected SIDE2 chats start enabled. Notes and folder contents start off. In Meta-Run, type `>atlas-sources` and press Return. Choose one change at a time.

- **Disable Open buffers** or **Disable SIDE2 chats** removes that source from passage search. Choose **Enable** to restore it. Neither switch closes a document or disconnects a shell.
- **Enable Workbench Notes** includes saved local Markdown pages in your SilverBullet notebook. Try writing a distinctive line in a note, save it and choose **Rebuild local index**. Search for that line with `?`. Return on the `[NOTE]` row takes you to Notes.
- **Include** shows the current Workbench folder. To choose a different folder, use [`atlas-sources`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/atlas.lisp#L246) on a directory in [File Browser](#chapter-files). Check the whole path before including it. Atlas reads eligible text files in its subfolders too. A `[TEXT]` result opens at the match in the Workbench Editor.
- **Remove** or **Disable** drops that source from search. Your files stay in place. Check for overlapping folders if a file still appears. Removing a folder from content search leaves ordinary filename search alone.

Choose folders you trust. A visible source file can contain private information. Atlas skips dotfiles, symbolic links, binary files and files over 512 KiB. It reads common UTF-8 text and source formats including Markdown, plain text, Lisp and C. It leaves out generated directories named `build`, `dist`, `target` and `node_modules`. The saved index excludes unsaved edits, chat messages and Switchyard notes.

The next search after a minute refreshes the saved index in the background. For an immediate refresh, run [`atlas-sources`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/atlas.lisp#L246) and choose **Rebuild local index**. The report lists passages, files and skipped inputs. If you reach a limit, narrow the selected folders. Each scan stops at 1,500 files, 50,000 directory entries, 80,000 passages or 8,388,608 characters. Live search checks up to 1,048,576 characters of editor text and the same amount of chat text, with up to 120 recent entries per connected agent. Up to 48 matching passages join the launcher results.

<a id="chapter-first-steps-handbook"></a>

### Find an answer inside Generix

![Follow Which copy did I change? from File Browser to Notes. Back returns to the question, even after crossing a volume boundary.](../examples/figures/questions.png)

*Read by question. Follow Which copy did I change? from File Browser to Notes. Back returns to the question, even after crossing a volume boundary.*

![Handbook lists three keys for the plain command. Settings includes a fourth row, Super+r. Its extra argument selects the Apps tab.](../examples/figures/native.png)

*Handbook and Settings. Handbook lists three keys for the plain command. Settings includes a fourth row, Super+r. Its extra argument selects the Apps tab.*

In Meta-Run type `>open-handbook` and press Return. You can also choose **Applications → Handbook** in the desktop menu. In a wide window the chapter list sits beside the passage. In a narrow window, use **Contents** to switch between the list and the passage. Choose **All volumes** to switch books. Try opening **Workbench**. Its chapters should replace the list on the left. Select a title to start reading.

For a problem that spans several books choose **All volumes → Read by question**. Pick **Which copy did I change?** and follow the files chapter. Choose **Back** to return to the question. Each chapter can live in a different volume.

Try looking up the same thing three ways.

1. **Which keys work here?** Press `Ctrl+f`, type `open-meta-run` and choose **Keys**. Select the command without an argument. Compare **Live global key** with **Published default**. **Find in Settings** filters the global map without assigning a key. Try [moving the spare](#chapter-bindings-move) in a practice desktop.
2. **Who declared this command?** Try **Find** with the same text. Open a declaration to see its documented purpose and source. Choose **Inspect live object** to examine the command in this session. Use **Index** for the published declarations, including entries without worked examples. **Command lines** and **glish** contain selected [companion commands](SESSIONS.md#chapter-command-lines).
3. **How does it work?** Follow **Read in context** on a declaration, or go back to the search results and choose a passage. **Find** searches across books and depths. **User** shows the task. **Lisp hacker** adds experiments and implementation. **System designer** adds the reasoning behind the boundaries. A link can reveal a deeper section automatically.

Use `Alt+Left` to go back to your previous position. Try `Alt+Right` to return. A figure opens in Image Viewer. **Copy example** replaces the clipboard contents with the original text. Try [one copy and two pastes](#chapter-clipboard-paste) to see what each window receives. Review a form before running it.

If you're already in Workbench, choose **Docs → Handbook**. It has its own place in the book. **Quick guides** opens the built-in chapters. **Examiner** browses the registries in the running desktop.

Reading the HTML edition? Press `/` to search. Try `open-meta-run` there too. Those keys belong to the published map. The file works offline and has no connection to your desktop.

<a id="chapter-first-steps-edition"></a>

#### If only the quick guides appear

The six built-in guides work without a local edition. In the [Listener](#chapter-inside-generix-query), click the empty field beside `CL-USER>`, type `(generix.handbook:handbook-path)` and press Return. A pathname tells you which file the reader found. If it returns `NIL`, check how you started Generix.

- **Explicit directory.** If you launched with `GENERIX_HANDBOOK_DIR`, the reader looks there for `examples/handbook.json`, then `handbook.json`. A checkout can also take `HANDBOOK_DIR` when the first variable is unset. An override limits the search to that directory.
- **Developer checkout.** With no override, put the `generix-handbook` checkout beside `generix`. Look for `examples/handbook.json` in the Handbook checkout. The reader also checks for an edition staged in Generix.
- **Packaged desktop.** With no override, the reader looks for `handbook/edition/handbook.json` under the desktop's own root. A sibling checkout won't supply a missing edition here.

Use **Reload** after restoring a file. If the reader found a file but couldn't load it, check its error message. The offline HTML edition stays usable separately.

<a id="chapter-first-steps-find"></a>

### Find an existing window

Open Calendar in the first Activity, normally DEV. Switch to the second Activity with [`Super+2`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1113). Press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412) and type `#Calendar`. Find the `[WIN]` row for **Calendar & Agenda** and check its Activity.

- **Return** takes you to the window, changing Activity if needed. Use this when you want the other windows you left beside it.
- **Shift with Return** brings the window to the display showing Meta-Run and the Activity you are using. On a tabbed display the arriving tile becomes the selected tab.

For a list where Return always pulls, type `pull window here` in Meta-Run and choose [`pull-window-here`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3404). Type part of a title, check the display number and press Return. Escape cancels. See [how to send a window back](#chapter-windows-displays).

A row marked `[WIN]` can also be a buffer in the Lisp editor. Selecting one both finds the editor and selects that buffer. If you remember the shape of a window better than its name, try [`Super+w`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L972) for an overview. Escape backs out.

<a id="chapter-first-steps-categories"></a>

### Read the tabs

Tab advances through the categories. Hold Shift with Tab to go back. Up and Down walk matches, wrapping at the ends. Page Up and Page Down move eight rows. Each prefix below selects a category even when you open Meta-Run on **All**.

- `!` **Apps** includes native applications, desktop launchers and programs on the executable search path. Try `!calendar` and look at the detail on the row for **Calendar & Agenda**.
- `>` **Cmds** lists named Generix operations. Try `>open-`. Some commands expect an object. [The Listener and Inspector](#chapter-presentations-command) can tell you which kind.
- `#` **Wins** searches windows and editor buffers across Activities, including text in open buffers.
- `@` **Files** searches a bounded collection of home and project files. It also includes text in open files and matches from the folders you chose in [Atlas](#chapter-first-steps-atlas-sources). Try [File Browser](#chapter-files) if a file is missing.
- `%` **Nyxt** uses cached browser information. It can be empty.
- `?` **Docs** includes documentation, protocols, settings, keymaps, Handbook passages, enabled local Notes and connected SIDE2 chats. Try `?global-wm`. For editing shortcuts go directly to [`Super+,`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1656).

For [Object Shelf](#chapter-presentations-shelf), use [`Super+Shift+V`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L458) or run [`open-object-shelf`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L458). This search shows only pins and recent objects. Prefix characters are literal here, and Return opens the object's actions. Ordinary Meta-Run searches leave out Shelf history. Files can still appear independently under **Files**.

A useful distinction when learning your way around is that `F1` inside the [Workbench editor](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-ide.lisp) can show its own editing shortcuts. Meta-Run's **Docs** is a desktop search. This Handbook is a separate book. Opening one doesn't search the others.

<a id="chapter-first-steps-recover"></a>

### Get back to work

- **The keyboard seems to be going nowhere.** Look for a floating Meta-Run box first. Press Escape once if the box is compact or twice if you see the Atlas preview. Then click the window you want and try [`Super+j`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1164) to see focus move. A nested desktop only gets the keys the host passes through.
- **I want to close this one thing.** On your own desktop save your work, check the focused title and press [`Super+q`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L783). In a practice window use the inner title bar controls. The host shortcut can close the whole exercise. Generix asks a foreign client to close. A native app can disappear immediately. Don't count on a save dialog.
- **I see an exit confirmation.** Plain Escape cancels it. Return confirms exit. Holding Super with Escape also confirms, even if you've rebound the ordinary quit command. Save your work before using [`Super+Esc`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1671) to leave the entire desktop. For the practice session [quit by mouse](#chapter-escape-hatches-nested) and check which desktop is asking before you confirm.

### Under the hood

<a id="chapter-first-steps-rows"></a>

#### Why similar rows behave differently

The prefix is part of the query. [`meta-run-parse-query`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L1264) trims leading spaces, looks up the first character and returns the category and remaining text. Submit this one form in the Listener. Wrapping the call in `multiple-value-list` makes the second return value visible too.

```lisp
(multiple-value-list (generix.palette:meta-run-parse-query "  #Calendar "))
```

Expect `(:WINS "Calendar")`. Change `#` to `>` and you get `:CMDS`. Change it to `!` and you get `:APPS`. With no prefix it's `:ALL`.

On opening, [`meta-run-open-with-prefix`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3394) samples context before the chooser becomes the focused window. It prefers a hovered panel object and falls back to a focused surface. [`meta-run-refresh-candidates`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L2881) gathers rows from several sources. Two searches can rank a command differently because a different object was under the pointer.

Look at the action on the chosen row in [`meta-run-execute-selected`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3129). A command row dispatches the chosen command with its declared arguments. A window row saves its target ID. The dialog records its own output and the active Activity before dismissal can restore focus elsewhere. The window manager then checks that the target still exists. In compact Meta-Run an unmatched runnable query takes a third path to [`%spawn-raw-command`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L850), which supplies the text to `/bin/sh -c`. In Atlas, Return acts only on the previewed result. Running typed shell text requires Shift with Return.

<a id="chapter-first-steps-atlas-results"></a>

#### Does expanding repeat the search?

Open Meta-Run and move to the second match. F2 changes the split pane around the retained results. It leaves the ranked list and the original actions in place. In [`generix/tests/test-atlas.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-atlas.lisp) a test source supplies two passages with the same title. Each has a different destination. Check which one opens after expanding, collapsing and expanding again. The source counts how often the launcher asks it for results.

<a id="chapter-first-steps-atlas-index"></a>

#### What changes after the first search?

Try two different queries while the first search is still working. Predict which text you will see when the worker finishes. The worker reads saved lines and builds lists of line numbers for groups of three characters. The launcher uses the shortest relevant list and checks the literal phrase on each candidate line. It always uses the query in the field when the worker finishes. See [`generix/tests/test-atlas-index.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-atlas-index.lisp) for the same experiment with a small edition.

The saved sources use [`atlas-handbook-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/atlas.lisp#L5), [`atlas-notes-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/atlas.lisp#L7) and [`atlas-folders`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/atlas.lisp#L13). The last holds a vector of directory names. The worker reads its own copy of the source choices. Changing them discards the active results and prevents an older scan from putting them back.

The two in-memory switches are [`atlas-buffers-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/atlas.lisp#L9) and [`atlas-side2-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/atlas.lisp#L11). Try changing a buffer with Meta-Run open, then compare the preview with the saved file. The checks in [`generix/tests/test-atlas-live.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-atlas-live.lisp) also simulate two endpoints advertising the same agent with the same shell number. Predict which window will take focus before you choose a host.

<a id="chapter-first-steps-launchers"></a>

#### Why are there three launchers?

Type `>open-palette` in [Meta-Run](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3274), select [`open-palette`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1552) and look at the replacement dialog. Dismiss it with Escape. Repeat with `>open-launcher`. The command [`open-launcher`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1596) brings up a third window. Press Escape again.

Compare [Command Palette](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L806) with [Run Launcher (dmenu)](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L1202). The first includes objects such as buffers and settings. The second can launch an installed program. Both share drawing and input machinery in [`generix/lisp/palette.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp). The commands in [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp) each dismiss the other choosers and keep separate window references. A binding that invokes an older command can still get the older dialog. To start Meta-Run on Apps, look for `open-meta-run` with argument `"!"` in [the global map](#chapter-bindings-find).

<a id="chapter-first-steps-jump"></a>

#### Jump to a heading from Lisp

Try this in the Listener. The heading lives below the user instructions. Which reading depth opens?

```lisp
(generix.handbook:open-handbook "bindings#lookup")
```

[`open-handbook`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/handbook/handbook.lisp#L801) follows the existing reader, selects **Keyboard shortcuts** and exposes at least the Lisp hacker section. Try passing the object itself.

```lisp
(generix.handbook:open-handbook (find-setting :window-gap))
```

The reader opens the matching setting in the index. The same operation backs **Find in Handbook** in the Inspector for commands, settings, apps and protocols. A live definition missing from the edition starts a text search. For a presented object such as a Hacker News story, the reader looks for its presentation type. The story's text stays out of the query.

Try a direct index lookup. What is the declared type and default of the setting below? Follow **Read in context** to the [font experiment](#chapter-settings-font). Now open the setting in the Inspector and compare its current value.

```lisp
(generix.handbook:open-handbook "setting:ui-font-mode")
```

The reader asks [`handbook-path`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/handbook/edition.lisp#L28) for its local edition. If you're comparing versions, evaluate `(generix.handbook:handbook-path)` and compare the footer with your checkout. The edition contains a snapshot of command help and default keys. The highlighted shortcuts in native prose use the running global map when the page opens. Leave a shortcut open and choose **Reload** to compare it again after a change. **Needs review** means the preview was built from different sources than the last check or the chapter has no recorded check. A reviewed chapter can still differ from code you redefined in memory.

#### Why my shortcut stopped working

The floating dialog is a native window with special input handling. [`%dispatch-workspace-input`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp#L888) checks for it before ordinary desktop dispatch. Escape closes an open action menu first. Otherwise it collapses Atlas or dismisses a compact dialog. A small set of global actions, including the Meta-Run toggle, quit and media controls, can still get through. Most other keys go straight to the chooser. Rebinding a key in the global map won't make it override that decision.

<a id="chapter-first-steps-minimal-strip"></a>

#### Warm pooling and the Minimal Command Strip

Dismissing ordinary Meta-Run hides and retains its native window, off-heap canvas, and GPU texture in a warm pool (`*meta-run-pool-enabled-p*`) instead of tearing them down, while excluding the hidden surface from active window lists, focus traversal, hit-testing, and the Shadow Realm. Reopening Meta-Run reuses the same surface with zero window or texture reallocations; Pure KMS Minimal sessions pre-warm the pool at startup via [`warm-meta-run-pool`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L2975).

During `--minimal` sessions, compact Meta-Run anchors as a full-width top **Command Strip** directly beneath the 24px top bar (reusing the cached window from [`meta-run-pooled-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L2923)), hiding the category chip strip and Atlas buttons until you filter by prefix/Tab or expand with **F2**. On an empty `:all` query in `--minimal` mode, heavy filesystem, `$PATH`, discovery, and external bridge providers are deferred and loaded lazily on the first typed character, category switch, or **F2** expansion so opening the launcher stays sub-10ms even on low-power ARM hardware.

### System design

<a id="chapter-first-steps-atlas-cache"></a>

#### What survives a restart?

Atlas keeps numeric lookups in an owner-only file named `generix/atlas/postings-v1.bin` under your XDG cache directory. The lookups can reveal patterns in the text. Treat the file as private. The launcher keeps passage text and actions in memory. On the next start, the first search reads the current sources and checks whether the saved lookups still fit those lines. Atlas rebuilds a missing, damaged or outdated cache locally. If it cannot write the replacement, the status says **memory only** and search still works.

Opening a file uses the Workbench file reader. If you inserted lines above the passage, Atlas can follow a unique exact match. If the line disappeared or moved to several places, search again. An open editor buffer keeps its edits.

When you ask for actions, [`generix/lisp/atlas-actions.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/atlas-actions.lisp) resolves the selection and looks up [commands for that object](#chapter-presentations-atlas-actions). A file can be replaced while you decide. The menu checks the file’s identity again before passing it to a command. The replacement test in [`generix/tests/test-atlas-actions.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-atlas-actions.lisp) keeps the old file under a new name and creates a different file at the original path.

The session thread in [`generix/lisp/atlas-live.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/atlas-live.lisp) reads open buffers and checks their revisions before moving point. For conversation searches it shares transcript subscriptions with SIDE2 Chat. The query stays on the desktop. Each result identifies a connection, a shell and a message. Atlas checks them again before switching, then locates the message card by its identifier after layout. A reused shell number alone cannot restore a result.

<a id="chapter-first-steps-launch"></a>

#### Who decides how an application starts?

Compare `!calendar` and `>open-calendar` when a Calendar is already open. Selecting the native app and selecting the command can reach the same code. Trace [`native-launch-item`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L494). It constructs an opener name from the application name or consults an exception list. It searches registered commands by symbol name. Only when it fails to find one does the action fall back to constructing a new window itself.

That convention makes the common case pleasant and an extension easy to get wrong. An application named `example` with a separate `show-example` command can acquire a second window from the Apps tab even though the command carefully reuses the first one. A command found by name can also expect an argument the palette won't supply.

For a new tool, exercise the native app row, the command row and a second invocation from another Activity. Compare both the number of live windows and which one you can see. Try [the same test on the stock desktop](#chapter-ownership-visibility). The Calendar and Listener commands both follow the existing window to its Activity through `open-session-tool`. The clock has a different job. It toggles Calendar and can close it on another Activity.

<a id="chapter-first-steps-reader"></a>

#### Where should Handbook look up a key?

Look at [edition.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/handbook/edition.lisp) and [handbook.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/handbook/handbook.lisp). The first reads the same data as the offline reader and knows how to ask the live keymap for bindings. The second builds the panel and links it to the rest of the desktop. The standalone command and [`open-workbench-handbook`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2192) each host that panel. They can remember different chapters without implementing search twice.

A command name alone would give you the wrong answer for `open-meta-run`. The row with `"!"` opens the Apps filter. The ordinary row opens All. The lookup groups chords by command **and argument**. Settings owns the actual rebind. This also explains why the offline book can describe the stock shortcut accurately and still disagree with your machine.

### See also

[Keyboard shortcuts](#chapter-bindings) · [Find a missing window](#chapter-windows-find) · [Recover a Lisp edit](#chapter-live-lisp-recovery)

[Back to contents](#contents)

---

<a id="chapter-front-panel"></a>

## 03 · Read the lamps and rearrange the Front Panel

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

Two lights can turn red on the Front Panel. One sits under **λ**. The other belongs to **HOOK GUARD**. Which one tells you the window layout code failed? And why would you want to read the error before clicking it?

<a id="chapter-front-panel-lamps"></a>

### Read first

Find the Front Panel at the bottom of the desktop. If it's hidden, move the pointer to the bottom edge of the display that carries the panel, or hold Super. Wait for the panel to slide fully into view.

- **λ** opens the desktop menu. Its light summarizes agent activity. Red means an agent is blocked, amber means one is working and green means idle. A brief gold pulse can indicate an evaluation while idle.
- **Apps** opens a drawer of tools. Click **Apps** again to close it. The nearby Activity buttons switch workspaces. See [Windows and Activities](#chapter-windows).
- **CPU**, **MEM**, **GPU** and **DSK** belong to **Host Activity**. DSK is the percentage of space used on the root filesystem. A dash pair means there's no value for that sample. Where process names fit, right-click this widget to change the ranking from CPU to memory. Right-click again to return.
- **HOOK OK** or **HOOK GUARD** reports on the function that draws the desktop layout. When healthy, a left click inspects the hook. **If it reads FAULT!, leave the lamp alone.** Open the Inspector with [`Super+i`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1647) and record the error and fault count first. Clicking the tripped lamp runs [`reset-layout-hook`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1262).

For more clues, hover over the CPU and memory figures and look for **Host activity** and **Sort by CPU / RAM** in the help strip under the controls. The compact Lithograph panel hides this strip by default. Its setting is [`litho-show-wholine`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L13). The letters **L**, **M** and **R** describe the mouse buttons. Some older instruments offer only generic hints.

<a id="chapter-front-panel-customize"></a>

### Move Apps one place

![Find Apps Drawer between Workbench and Activities. Compare those rows with the buttons at bottom left.](../examples/figures/panel.png)

*Bar Customizer. Find Apps Drawer between Workbench and Activities. Compare those rows with the buttons at bottom left.*

The panel changes as soon as you click a control in the Customizer. Interactive changes to settings can also replace the generated `settings.lisp` immediately. If you have hand edits there or startup reported a configuration error, [back it up first](#chapter-settings-partial). To look around without changing the layout, stop after step 2.

1. Click the narrow textured handle at the **right** end of the panel. You can also open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412), type `>open-bar-customizer` and press Return.
2. In [Bar Customizer](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/front-panel.lisp#L1176), find **Front Panel** and the **Apps Drawer [Inspect]** row. **ON** means it's included. The name marked **[Inspect]** opens the inspector for the widget. For now, note which buttons flank **Apps** on the desktop. In the stock layout they're Workbench and the Activity buttons.
3. Click **Right** on that row. Look at the panel itself. The whole group of Activity buttons should now come before **Apps**.
4. Find the row again and click **Left**. This restores the visible order. Closing the Customizer alone would leave the move in place.

Use **Show** to hide or restore an item. A restored Apps drawer goes at the end, so use **Left** to put it back where you want it. If the panel gets crowded, labels can be clipped even for rows marked **ON**. The **Top Strip** section arranges a separate bar. To display it, choose `FRONT-PANEL+TOP-STRIP` for [`chrome-mode`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/theme.lisp#L1818) in Settings.

<a id="chapter-front-panel-battery"></a>

### Read the battery gauge

**CHG** means charging, **BAT** means discharging and **FULL** is the battery controller's full indication. **PWR** accompanies a percentage without one of those states. **N/A** means the panel could confirm neither a percentage nor external power. Zero is a real reading. **AC OK** requires evidence of external power.

Click the gauge to request a refresh. On LILAC, compare it with `lilac-ctl power status` and Hardware Rack. The panel caches a sample for ten seconds and queries hostd in the background. Hostd skips absent batteries and peripherals such as pens. A valid percentage takes priority over energy or charge counters. Voltage alone cannot tell you a pack's percentage. If hostd is unavailable the panel tries local Linux power supplies. See [the effect on lid policy](SYSTEM.md#chapter-lilac-ctl-sleep).

<a id="chapter-front-panel-temperature"></a>

### Read temperatures

Look for `:temp-display` in the Top Strip. Use **Show** in the Customizer to put it on the Front Panel or hide it again. The readings are degrees Celsius. The display uses the warning color from 75°C and the hot color from 90°C. Those are display thresholds. A narrow bay can show only the first reading. A dash pair means no reading is available yet.

<a id="chapter-front-panel-reveal"></a>

### Get the panel back

Open [`Super+,`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1656) and choose **Settings**. Find [`front-panel-auto-hide`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L7) and read the **Enabled** checkbox. When checked, tiles can use the space under the panel. Revealing the panel overlays them. Turn it off to reserve room at the bottom.

If the behavior disagrees with the checkbox, test for a temporary override. Run `>toggle-front-panel-reveal` in Meta-Run once and move the pointer away. With auto-hide on, the override pins the panel in view. With auto-hide off, it lets the panel hide. Running the command again reverses the override. It also closes any open drawer.

If only one item vanished, return to **Bar Customizer** through Meta-Run and check **Show** in the correct section. For a change that disappears after login, [check the generated file](#chapter-settings-save) before trying again. Automatic saves can fail silently.

### Under the hood

<a id="chapter-front-panel-order"></a>

#### Which list did you change?

In the Listener, submit these two forms separately. Both read the current desktop.

```lisp
(setting-value :front-panel-widgets)
```

```lisp
(mapcar #'generix.bar-widgets:bar-widget-id (generix.bar-widgets:list-bar-widgets :front-panel))
```

The first gives the requested order. The second gives the IDs that actually resolved for this bar. A stock request starts with `:MENU-BUTTON :WORKBENCH :APPS-DRAWER :ACTIVITIES` and ends with `:LEGACY-ITEMS`. At that marker [`resolve-items`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/bar-widgets.lisp#L211) expands the enabled instruments and widget trees from [`generix/lisp/front-panel.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/front-panel.lisp). For instance, the older `:CLOCK-DISPLAY` leads to the shared widget `:CLOCK`. Missing definitions and widgets restricted to the other bar can drop out.

Notice how **Hook Breaker** comes before **Apps Drawer** in the picture even though the lamp is farther right on the panel. [`customizer-zone-rows`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-chrome.lisp#L127) lists the remaining legacy group first. Its arrows rearrange that group through [`move-bar-item`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/front-panel.lisp#L638) and [`bar-layout`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/front-panel.lisp#L618). Explicit placements go through [`move-bar-widget`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/bar-widgets.lisp#L273) and [`front-panel-widgets`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/bar-widgets.lisp#L146) or [`top-bar-widgets`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/bar-widgets.lisp#L148). After moving Apps back, compare the two forms again. [`save-order`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/bar-widgets.lisp#L241) can spell out previously implicit IDs and keep the expansion marker for future additions. The screen can look identical while the stored order has changed.

To predict an exact position, trace one **Right** click in [`generix/lisp/bar-widgets.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/bar-widgets.lisp). The relative move finds the widget's index and passes the next number to [`reorder-bar-widget`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/bar-widgets.lisp#L264). That command removes the ID, counts from zero and inserts it at the requested position, clamping at the ends. [`toggle-bar-widget`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/bar-widgets.lisp#L279) removes or appends it. Removing and restoring an item in the middle loses its old position.

There's a small trap for a Lisp extension here. A [`bar-widget`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/bar-widgets.lisp#L55) is a live object. These commands expect a bar and a **widget ID**. Use the identifiers in the second result above when tracing the operation. The visible text can be a clock or the title of a song and change on the next frame.

#### Check a sensor

Evaluate `(generix.front-panel:find-panel-instrument :temp-display)`. The same instrument can appear on both bars. Compare its CPU value with the package input in `/sys/class/hwmon` after a few seconds. The driver reports thousandths of a degree. A reading of 76000 displays as 76°C.

<a id="chapter-front-panel-fault"></a>

#### Read a fault without resetting it

```lisp
(let ((h (engine-layout-hook (session-engine *active-session*)))) (list (guarded-hook-tripped-p h) (guarded-hook-fault-count h) (guarded-hook-last-condition-message h)))
```

A fresh hook gives `(NIL 0 "")`. A guarded call that signals a serious condition can finish by running a saved implementation. [`invoke-guarded-hook-2`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/isolation.lisp#L104) records the fault along that recovery path. [`reset-guarded-hook`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/isolation.lisp#L49) clears the message and tripped flag and reinstates the last good function. The count survives. A green lamp with one fault is consistent. Resetting also leaves any faulty source edit on disk.

### System design

<a id="chapter-front-panel-sample"></a>

#### Why sorting feels immediate

Look for `host-widget` in [`generix/lisp/bar-widgets.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/bar-widgets.lisp). It keeps a snapshot, a sort key and formatted rows. In an ordinary interactive session its poll method can request a background sample about every two seconds. A pending request keeps it from starting another. A changed reply updates the snapshot and calls [`format-host`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/bar-widgets.lisp#L553).

A right click flips the sort key and formats the same snapshot again. The new ranking can appear before the next sample. You might see the same names twice if the same processes lead both lists.

Already have a meter written for [`panel-instrument-protocol`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/front-panel.lisp#L7)? Its four operations cover name, width, drawing and clicks. Look for the `bar-widget-render` method specialized on `fp:bar-item`. In the Front Panel it uses `paint-instrument-bay`. In the top strip a plain instrument can end up at `instrument-render`. That bridge explains how an older instrument still paints inside the newer bar. Start at the item's class before replacing a paint method.

The bridge also accepts a poll function on a panel instrument. In [`generix/lisp/temperature.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/temperature.lisp), discovery looks for Linux hardware monitors and thermal zones in a worker. A mounted meter samples cached inputs at most once every four seconds. Only a changed reading requests a repaint.

For a new meter, follow [`bar-widget-protocol`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/bar-widgets.lisp#L18). Collect expensive data away from the paint method. Keep the last useful result on the widget, report changes from the poll method and describe the buttons in the mouse hints. Then [`paint-items`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/bar-widgets.lisp#L1306) can concentrate on fitting those results into the available width. That's where to look when a value exists in the Inspector but the panel has room for only half its label.

### See also

[Getting around](#chapter-first-steps) · [Presentations](#chapter-presentations) · [Settings and saves](#chapter-settings) · [Windows and Activities](#chapter-windows)

[Back to contents](#contents)

---

<a id="chapter-escape-hatches"></a>

## 04 · When the desktop seems stuck

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

**Let go of the modifier keys. Stop typing for a moment.** A busy desktop can catch up and act on several keypresses at once. If you see **Quit Generix session?**, press plain Escape once or click **CANCEL** on the right. Return or another Escape with Super held can end the whole session.

<a id="chapter-escape-hatches-card"></a>

### Keep this page beside you

Start with the first line that fits. Try one thing and watch for a change.

- **Keys go to the wrong place.** Look for Meta-Run, an inspection prompt or Settings waiting for a new binding. Plain Escape cancels each of those. In Settings look for **Rebind cancelled.** If you're dragging a control, release the mouse button that began the drag. Then click the title of the window you want.
- **One window fills the display.** If it's in Generix full screen and has focus, press [`Super+f`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L600) once. Look for the title bar and neighboring tiles. This is a toggle. Repeating it can put you straight back. If only the bottom panel is missing, try the [bottom edge](#chapter-front-panel-lamps) first.
- **An app has stopped answering.** Try [`Super+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412). If the chooser opens and the query changes when you type `?global-wm`, the desktop can still handle keys and draw new text. Press Escape. Save work in the other windows. Closing a native window with [`Super+q`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L783) can immediately discard work in it.
- **Workbench shows a running job.** If the rest of the desktop responds, check the job target and the Debugger. A stopped evaluation may be waiting for your decision. See [Abort and Cancel](#chapter-live-lisp-recovery) before choosing. Closing the desktop is a much bigger intervention.
- **Everything inside one desktop window is still.** Try the surrounding desktop. Can you change focus between two outer windows? If so, keep the host running. Follow the nested instructions below.
- **Nothing on the physical display responds.** A moving pointer alone is weak evidence. Look for a fresh response, such as a menu opening. If this is a standalone Linux seat, see [another console](#chapter-escape-hatches-seat). A frozen image by itself can't tell you whether the OS stopped.

<a id="chapter-escape-hatches-nested"></a>

#### Leave the inner desktop

In a nested run there are two desktops. **On a Generix host the outer desktop takes the Super shortcut.** Save anything you need. Prefer the mouse. Inside the smaller desktop, open **λ → Quit Generix...** and check that the prompt is inside the intended window. Choose **YES, EXIT** only there. If the prompt covers the host or you can't tell which session asked, cancel.

When the inner session is clearly receiving your keys, [`Super+Esc`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1671) requests its prompt. **Don't repeat a missing quit request.** A second press can confirm a delayed first one. See [the exit controls](#chapter-first-steps-recover).

For the Handbook's `make try-desktop` exercise, you can also use the outer window manager's close control on the **practice window**. Check that the terminal which launched the exercise returns to its prompt. The temporary home, including files you saved there, disappears on normal exit. If the terminal stays busy, a vanished window alone doesn't establish that the inner process finished. The ordinary Generix developer launcher has a different exit loop.

<a id="chapter-escape-hatches-seat"></a>

#### Another console

On standalone Generix with a wlroots session, holding Ctrl and Alt together and pressing a physical function key from `F1` through `F12` requests the corresponding Linux virtual terminal. Use this only if you know the number you're on, a suitable destination and how to switch back on that machine. For example, from a known VT1 with a configured VT2 console, the outward request uses `Ctrl+Alt+F2`. The return target is VT1. Release Shift and Super first.

Switching away leaves the graphical session in place. A responsive console gives you an independent sign of life. An unused terminal can be blank, and a switch request can fail. Neither proves the OS is down. In a nested window the host may handle this gesture. Skip it for the practice exercise. If the problem began before login, see [the system recovery guide](SYSTEM.md#chapter-recovery-triage).

<a id="chapter-escape-hatches-help"></a>

#### Find help

If Meta-Run works, search for `>open-handbook` and check the highlighted command. [Handbook's Keys view](#chapter-first-steps-handbook) shows the running map. For a report, write down the time, nested or standalone, the last action and the first *other* thing that responded. Include the exact prompt or fault number. Omit private paths and document contents.

<a id="chapter-escape-hatches-practice"></a>

### Rehearse a grab

Use a fresh [practice desktop](#chapter-inside-generix-practice) with its Listener visible. Keep some of the outer desktop in view. This drill doesn't need a quit request or a real fault.

1. Inside the practice window click **λ → Meta-Run...**. Type `?global-wm` only when you see the inner chooser. The query appears there even with the Listener visible behind it. The chooser has a **grab**, a temporary claim on input.
2. Press Escape. The chooser should vanish. Click inside the Listener. If the host reserves the full screen shortcut, stop here. Otherwise press [`Super+f`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L600). Predict which boundary the Listener will reach.
3. It should fill the inner display. If the whole practice window grew to cover the host instead, the outer manager acted. Undo that change with the host's window controls. If the Listener alone grew, use [`Super+f`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L600) again with the Listener focused. The same window should regain its surrounding desktop.

### Under the hood

<a id="chapter-escape-hatches-routing"></a>

#### Why ordinary shortcuts fail

Read [`generix/lisp/session-input.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp). A quit confirmation gets first refusal on keys. [`quit-confirmation-input`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp#L231) checks the actual modifier bits on Escape. The two buttons are drawn in [`generix/lisp/session-chrome.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-chrome.lisp). This explains the danger of holding Super while trying to dismiss the question.

Meta-Run lets a small set of global commands through, including quit. Full screen isn't on that list. A focused Settings rebind capture gets even the Super chords before the global map. In [`generix/lisp/settings.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp), Escape ends capture without assigning a key. Trying your usual shortcut first could reassign it.

When the toggle does reach [`engine-toggle-fullscreen`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1925), the engine compares a surface ID with the currently full screen ID. In [`generix/lisp/tier1.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp), the renderer draws that surface over the bars. The panel can still exist underneath. The Handbook test uses one in-memory surface, checks both toggles and sends plain and modified Escape to a simulated confirmation. It can't tell you which keys an outer compositor will pass through.

<a id="chapter-escape-hatches-fault"></a>

#### An error and a long wait look different

In [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp), [`session-step-guarded`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L3559) catches uncaught errors at the desktop-turn boundary, while [`%handle-session-input`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp#L1461) in [`generix/lisp/session-input.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp) and [`generix/lisp/session-chrome.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-chrome.lisp) isolate native-window input and render errors per event and per window. A **Live Fault** or **App Fault** notification means that isolation made progress: the failing HAL event was consumed, repeated pointer-motion faults on the broken window are backed off, and a render-faulted window is quarantined (`native-window-render-faulted-p`) with a safe fallback frame so other windows, global chords, and the titlebar close control keep working. Rapid bursts are rate-limited (`session-fault-suppressed-count`) so logs and toasts do not flood. Once the desktop responds, open Workbench with [`UNBOUND`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1411) and look in the Debugger for **Compositor incidents**. [`show-incidents`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2515) in [`generix/apps/workbench/workbench.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp) displays the phase, condition, count and message. Record them before trying **Retry repaint** or reloading with [`reload-generix`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1748) (which also clears per-window fault quarantine via [`reset-native-window-faults`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L175)).

A handler needs an error to handle. A callback that never returns can keep the loop away from the next input event. Even the practice launcher's check of [`engine-output-ready-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1167) has to wait for a step to finish. By comparison [`run-nested-session`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L3758) checks the session running flag alone. This is why an explicit inner exit and an outer close can have different results.

### System design

<a id="chapter-escape-hatches-independent"></a>

#### Which escape route can still run?

The wlroots event loop runs on its own thread in [`generix/c/hal_wlroots.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_wlroots.c). In [`generix/c/hal_input.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_input.c), the physical VT gesture can call `wlr_session_change_vt` directly before the normal key reaches Lisp. This can work during a blocked Lisp step if the native input path and seat still work.

The emergency reset in the same file takes a different path. It queues an event. Lisp has to drain that queue to reset the layout hook. [`reset-layout-hook`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1262) also concerns that particular hook. Its command declaration mentions `Ctrl+Alt+Delete`, but the stock global map has no binding for this command. Avoid trying that combination on a host that may give it another meaning. In [`generix/lisp/isolation.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/isolation.lisp) the reset clears the recorded condition and restores the last good function. It can't interrupt arbitrary Lisp or undo an edit. Don't rely on a reset label as a universal rescue shortcut.

Ask what would have to run to carry out each remedy. If the chooser can dismiss itself, you already have a way back. If the entire inner loop is blocked, the outer desktop may still be available. Keep the working layer intact while you find out what the other one needs.

[Back to contents](#contents)

---

<a id="chapter-bindings"></a>

## 05 · Move a shortcut without losing another one

> **Needs review.** Last checked against 2026-12-20 generix@b631772. This preview uses different or uncommitted sources.

<a id="chapter-bindings-paging"></a>

### Page through a conversation on a compact keyboard

Focus the terminal running your conversation. Try [`Super+Alt+Up`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/key-actions.lisp#L50) to send Page Up and [`Super+Alt+Down`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/key-actions.lisp#L50) to send Page Down. Hold the arrow to keep paging. Release it to stop. [`Super+Alt+Left`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/key-actions.lisp#L50) sends Home and [`Super+Alt+Right`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/key-actions.lisp#L50) sends End. With Super alone the arrows still [snap windows](#chapter-windows).

The foreground program decides what those keys do. If you want the [terminal’s own history](SESSIONS.md#chapter-terminals), use Shift with a physical Page Up or bind a separate shortcut to `Shift+PageUp` in a native terminal. To change or remove a shortcut, search for `send-mapped-key` in **Keybindings**. Look at the destination beside each command. **Rebind** changes the trigger and **Unbind** frees it.

<a id="chapter-bindings-find"></a>

### Find the right row

![Four rows for open-meta-run. Only the bottom one passes a prefix.](../examples/figures/shortcuts.png)

*Keybindings. Four rows for open-meta-run. Only the bottom one passes a prefix.*

Open **Settings & Keybinds** with [`Super+,`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1656). In a practice run choose [the inner λ menu](#chapter-inside-generix-outer) and **Applications → Settings Studio**. Choose **Keybindings** and **GLOBAL-WM**. Type `open-meta-run` into **Filter**. If you only remember a key, try typing its displayed name instead. The filter searches combinations, command names, remap destinations and help text.

Several keys open Meta-Run. On the stock desktop you can keep [`Super+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412) handy while moving the spare `Super+p`. Look closely at the row for `Super+r`. Its command is also [`open-meta-run`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412), but it carries the argument `"!"`. That opens the launcher on Apps. Moving that row would take the argument with it.

A single rebind can rewrite the generated `settings.lisp` alongside your startup `config.lisp`. Back up any hand edits in the generated file before experimenting. If you saw a configuration error, [protect the skipped settings](#chapter-settings-partial) first. See [Settings and saves](#chapter-settings-save) for the location and load order.

<a id="chapter-bindings-move"></a>

### Move the spare and put it back

**Check the host first.** If you're inside another Generix desktop, the outer compositor keeps Super shortcuts. Read the rows and try the Listener queries below. Skip the move. Even a Rebind prompt in the correct window can't learn an event that never reaches it.

1. Confirm that `Super+p` opens the ordinary launcher and **Escape** closes it. Return to **Keybindings**. If your map differs, keep your existing assignments and use the inspection steps below.
2. Press **Escape** in the filter to clear it. Search for `Super+Alt+p`. Leave `Super+Ctrl+p` alone. It opens the Workbench file picker. **Stop if the destination is occupied.** Rebind replaces the destination immediately, without a conflict dialog. Moving back would leave that other command stranded. For a customized map, also check for catch-all bindings in the Listener below.
3. Clear the filter and search for `open-meta-run` again. Click **Rebind** beside `Super+p`. While the prompt is visible you can cancel with **Escape**. Otherwise hold Super and Alt and tap P once, with Caps Lock off. Release all three.
4. Look for `Super+Alt+p` in the same filtered list. Press it again to open Meta-Run. The first press taught Settings the key. The second ran the command.
5. To undo, close Meta-Run, check that `Super+p` is still free, then **Rebind** the new row to the old combination. Verify it opens the launcher again. **Unbind** deletes a row. It won't recover an earlier assignment.

If two shortcuts both matter, move one to a known free combination first. To swap A and B, move A to the spare, B to A, then the spare to B. Write down both commands and their arguments before starting. Each move can save independently.

<a id="chapter-bindings-stock"></a>

### Look up a default

<details>
<summary>Show 115 stock combinations, grouped by command and argument</summary>

| Command and argument | Default keys |
| --- | --- |
| [`brightness-down`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1006) | `XF86MonBrightnessDown` |
| [`brightness-up`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1002) | `XF86MonBrightnessUp` |
| [`bsp-equalize`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L961) | `Super+=` |
| [`bsp-flip-parent-split`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L915) | `Super+Alt+x` |
| [`bsp-flip-split`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L903) | `Super+x` |
| [`bsp-resize-split-grow`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L943) | `Super+]` |
| [`bsp-resize-split-shrink`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L952) | `Super+[` |
| [`bsp-rotate-tree`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L932) | `Super+Alt+r` |
| [`bsp-rotate-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L881) | `Super+Shift+Tab` · `Super+Shift+ISO_Left_Tab` |
| [`bsp-toggle-split-axis`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L921) | `Super+v` |
| [`close-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L783) | `Super+q` |
| [`find-workbench-file`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-meta-run.lisp#L173) | `Super+Ctrl+s` · `Super+Ctrl+p` |
| [`focus-next-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1164) | `Super+j` |
| [`focus-or-spawn-cadrlet`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1953) | `Super+c` |
| [`focus-prev-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1176) | `Super+k` |
| [`lock-session`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L675) | `Super+Ctrl+L` · `Super+Ctrl+l` · `Super+Shift+L` · `Super+Shift+l` |
| [`media-next`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L663) | `XF86AudioNext` |
| [`media-pause`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L651) | `XF86AudioPause` |
| [`media-play-pause`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L645) | `XF86AudioPlay` |
| [`media-prev`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L669) | `XF86AudioPrev` |
| [`media-stop`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L657) | `XF86AudioStop` |
| [`move-focused-to-activity 1`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1143) | `Super+Shift+!` · `Super+Shift+1` |
| [`move-focused-to-activity 2`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1143) | `Super+Shift+2` · `Super+Shift+@` |
| [`move-focused-to-activity 3`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1143) | `Super+Shift+#` · `Super+Shift+3` |
| [`move-focused-to-activity 4`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1143) | `Super+Shift+$` · `Super+Shift+4` |
| [`move-window-down`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1250) | `Super+Shift+Down` · `Super+Alt+j` |
| [`move-window-left`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1238) | `Super+Shift+Left` · `Super+Alt+h` |
| [`move-window-right`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1242) | `Super+Shift+Right` · `Super+Alt+l` |
| [`move-window-up`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1246) | `Super+Shift+Up` · `Super+Alt+k` |
| [`open-inspector`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1647) | `Super+i` |
| [`open-listener`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638) | `Super+l` |
| [`open-meta-run`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412) | `Super+Space` · `Alt+x` · `Super+p` |
| [`open-meta-run "!"`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412) | `Super+r` |
| [`open-object-shelf`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L458) | `Super+Shift+V` · `Super+Shift+v` |
| [`open-settings`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1656) | `Super+,` |
| [`open-shell`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1543) | `Super+t` |
| [`open-side2-mission-control`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1436) | `Super+a` |
| [`open-workbench-docs`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2237) | `Super+d` |
| [`park-in-shadow-realm`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L773) | `Super+Shift+P` · `Super+Shift+p` |
| [`promote-master`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1188) | `Super+Shift+Return` |
| [`quit-session`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1671) | `Super+Esc` · `Super+Shift+Esc` |
| [`reload-generix`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1748) | `Super+Shift+R` · `Super+Shift+r` |
| [`screenshot-active-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2186) | `Super+Print` |
| [`screenshot-full-screen`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2196) | `Shift+Print` |
| [`screenshot-region-overlay`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2161) | `Print` · `Super+Shift+S` · `Super+Shift+s` |
| [`send-mapped-key "End"`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/key-actions.lisp#L50) | `Super+Alt+Right` |
| [`send-mapped-key "Home"`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/key-actions.lisp#L50) | `Super+Alt+Left` |
| [`send-mapped-key "PageDown"`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/key-actions.lisp#L50) | `Super+Alt+Down` |
| [`send-mapped-key "PageUp"`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/key-actions.lisp#L50) | `Super+Alt+Up` |
| [`send-window-to-display 1`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L561) | `Super+Ctrl+1` |
| [`send-window-to-display 2`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L561) | `Super+Ctrl+2` |
| [`send-window-to-display 3`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L561) | `Super+Ctrl+3` |
| [`send-window-to-display 4`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L561) | `Super+Ctrl+4` |
| [`send-window-to-display 5`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L561) | `Super+Ctrl+5` |
| [`send-window-to-display 6`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L561) | `Super+Ctrl+6` |
| [`send-window-to-display 7`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L561) | `Super+Ctrl+7` |
| [`send-window-to-display 8`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L561) | `Super+Ctrl+8` |
| [`send-window-to-display 9`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L561) | `Super+Ctrl+9` |
| [`snap-window :bottom-left`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1213) | `Super+Ctrl+Left` · `Super+n` |
| [`snap-window :bottom-right`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1213) | `Super+.` · `Super+Ctrl+Right` |
| [`snap-window :center`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1213) | `Super+Down` |
| [`snap-window :left`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1213) | `Super+Left` |
| [`snap-window :maximize`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1213) | `Super+Up` |
| [`snap-window :right`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1213) | `Super+Right` |
| [`snap-window :top-left`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1213) | `Super+u` |
| [`snap-window :top-right`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1213) | `Super+o` |
| [`spawn-terminal`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1665) | `Super+Return` |
| [`switch-activity 1`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1113) | `Super+1` |
| [`switch-activity 2`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1113) | `Super+2` |
| [`switch-activity 3`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1113) | `Super+3` |
| [`switch-activity 4`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1113) | `Super+4` |
| [`switch-layout-mode :bsp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L852) | `Super+b` |
| [`switch-layout-mode :cycle`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L852) | `Super+Tab` |
| [`switch-layout-mode :toggle-floating-layout`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L852) | `Super+Shift+F` · `Super+Shift+f` |
| [`switch-layout-mode :toggle-monocle`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L852) | `Super+m` |
| [`switch-workbench-buffer`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-meta-run.lisp#L35) | `Super+Ctrl+b` |
| [`toggle-floating`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1197) | `Super+Shift+Space` |
| [`toggle-fullscreen`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L600) | `Super+f` |
| [`toggle-inspection-mode`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1286) | `Super+?` · `Super+Shift+/` · `Super+Shift+?` |
| [`toggle-keymap-cheatsheet`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2006) | `Super+/` |
| [`toggle-mission-control`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L972) | `Super+w` |
| [`toggle-shade-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2213) | `Super+s` |
| [`toggle-super-workbench`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2951) | `` Super+` `` |
| [`toggle-super-workbench :visibility`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2951) | `Super+e` |
| [`toggle-xray-mode`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1299) | `Super+Shift+X` · `Super+Shift+x` |
| [`volume-down`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L621) | `XF86AudioLowerVolume` |
| [`volume-mute`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L636) | `XF86AudioMute` |
| [`volume-up`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L612) | `XF86AudioRaiseVolume` |

</details>

These are the registered commands with stock global bindings in this edition. A row can list several keys for the same command and argument. Some keys have two spellings because pressing Shift can change the key symbol. Search for `open-meta-run` and compare the two rows. Only one passes `"!"`.

Look up the window rotation key. A shifted Tab can arrive as an ordinary Tab with a Shift modifier or with the distinct name **ISO_Left_Tab**. Both spellings reach the [same window rotation](#chapter-dividing). The long names starting with **XF86** are key symbols too. For instance, the monitor brightness keys can use **XF86MonBrightnessUp** and **XF86MonBrightnessDown**.

To check a customized desktop use the Keybindings panel or the Listener below. An empty search result here leaves local changes, application bindings and catch-all rules to check.

### Under the hood

<a id="chapter-bindings-lookup"></a>

#### Ask the running map

Open the Presentation Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638). Paste each form as one line and click **Eval**. The input field stops at the first line break. Read the **=>** status line at the bottom. The history can show a clickable `NIL` from inside a result instead of the full list. These queries only read the desktop map. Start with the original shortcut.

```lisp
(multiple-value-list (lookup-key :global-wm #x40 #x70))
```

Expect `(OPEN-META-RUN NIL T)` before the move. The three results are the command symbol, its argument and a flag saying a binding was found. Here the middle `NIL` is a perfectly good argument. The last value tells you whether the key is free.

Check the proposed destination in both letter cases.

```lisp
(loop for k in '(#x70 #x50) collect (multiple-value-list (lookup-key :global-wm #x48 k)))
```

Two `(NIL NIL NIL)` triples mean neither spelling has a match in this map. Super contributes `#x40`, Alt adds `#x08`, and `#x70` and `#x50` are the key symbols for lowercase and uppercase P. [`lookup-key`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L651) tries the exact modifiers, then an entry accepting `:any` modifiers. That second kind can be hard to spot in a search for a specific combination. The desktop also retries an unmatched uppercase letter in lowercase.

<a id="chapter-bindings-restore"></a>

#### Restore a missing row

If you unbound the stock spare by mistake, there is no row left to select. This Listener form adds it back if both cases are free. It leaves any other launcher shortcuts in place.

```lisp
(if (some (lambda (k) (nth-value 2 (lookup-key :global-wm #x40 k))) '(#x70 #x50)) :busy (progn (bind-key :global-wm #x40 #x70 'generix.palette:open-meta-run nil) :restored))
```

If you get `:BUSY`, inspect the map again. After `:RESTORED`, verify the key and click **Export config** to persist the repair. Calling [bind-key](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L562) or [`unbind-key`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L584) directly changes memory. The Settings buttons also request a save. Even a direct edit can reach disk on the next unrelated export.

<a id="chapter-bindings-remap"></a>

#### Give a key a second job

In the Listener, inspect the stock Page Up shortcut. Super and Alt add up to `#x48`, and Up is `#xff52`.

```lisp
(multiple-value-list (lookup-key :global-wm #x48 #xff52))
```

Expect `(SEND-MAPPED-KEY "PageUp" T)`. Try changing the destination to scroll terminal history instead. [gx:remap-key](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/key-actions.lisp#L96) replaces an existing binding. Start only if you got the stock answer.

```lisp
(gx:remap-key "Super+Alt+Up" "Shift+PageUp")
```

Switch to a native terminal with some history and try the same keys. Restore the original destination in the Listener.

```lisp
(gx:remap-key "Super+Alt+Up" "PageUp")
```

<a id="chapter-bindings-macro"></a>

#### Send a sequence to a terminal

Suppose a program uses `Ctrl+t` to open its transcript. You want to open it and read two pages back. First check that both `#x69` and `#x49` are free with modifiers `#x48`, as in [Keyboard shortcuts](#chapter-bindings-lookup). In your handwritten `config.lisp`, use [gx:define-keyboard-macro](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/key-actions.lisp#L105) to name the sequence and [gx:bind-key](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/user-facade.lisp#L343) to assign it.

```lisp
(gx:define-keyboard-macro transcript-back
  :when :side2-terminal
  :keys ("Ctrl+t" "PageUp" "PageUp"))
(gx:bind-key "Super+Alt+i" 'transcript-back)
```

After [loading the configuration](#chapter-settings), try `Super+Alt+i` with the transcript closed. This checks for a focused SIDE2 terminal. It cannot tell which program is running or whether the transcript is already open. Every key goes out immediately. Use `:terminal` for either a native terminal widget or SIDE2, or `:native` for any focused native window. The default is `:native`. A macro takes 1 to 64 chord strings.

To undo, remove both forms from your startup file and **Unbind** the row for `transcript-back` in Settings before your next login. Check that the change was saved. The generated file can remember a shortcut but only your startup file defines the macro.

### System design

<a id="chapter-bindings-delivery"></a>

#### Where does the replacement go?

The [`send-mapped-key`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/key-actions.lisp#L50) command and keyboard macros in [`generix/lisp/key-actions.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/key-actions.lisp) deliver directly to the focused native window. A replacement never starts another global shortcut. A remap keeps the physical keycode for release and uses the destination’s symbol and modifiers for repeat. A macro sends individual taps. It stops if a press goes unhandled or the focused window, widget or SIDE2 terminal changes. The lock screen and Settings capture take priority.

For external windows, [`generix/c/hal_input.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_input.c) already withholds Super combinations. A Super shortcut can send an unmodified Page Up, Page Down, Home or End through [`backend-tap-navigation-key`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/hal-abi.lisp#L117). The Wayland thread in [`generix/c/hal_xwayland.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_xwayland.c) checks the surface and keyboard grab again, sends a press and release together, and restores the modifiers. Other translations and sequences are limited to native windows. An external client can still receive the original key if you pick a trigger without Super.

<a id="chapter-bindings-route"></a>

#### Who gets the key?

Trace a press in [`generix/lisp/session-input.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp). In an ordinary workspace, the focused Settings capture prompt can take the press before global dispatch. That explains how you can record an already bound shortcut without launching anything. Modal interfaces have their own rules. Meta-Run takes most presses while open and explicitly allows a few global commands, including its own toggle.

Outside capture, `%handle-global-chord` keeps Super, Ctrl, Alt and Shift with the mask `#x4D`, looks up the key and calls [`invoke-command`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L224) with the stored argument. The command registry resolves the symbol's current function. You can redefine what a command does without touching its keys. Conversely, editing a command's shortcut hint won't move a binding. The live map makes that decision.

A missed global lookup gives a focused native window a chance. Try `Ctrl+a` in **Filter** with some text present. On a stock map it selects the text. The `ui-text-input` method in [`generix/lisp/ui-widgets.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-widgets.lisp) handles that combination directly. Searching the desktop keymap won't turn up a select-all command for this field. Assigning that combination globally could prevent the field from receiving it.

<a id="chapter-bindings-defaults"></a>

#### Why a key can stay missing

In [`generix/lisp/settings.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp), the exporter compares **GLOBAL-WM** with its declared defaults. Moving the spare produces two instructions on disk. One removes the default and one installs its replacement. Moving it back cancels both differences. A new desktop release can supply additional defaults, while a saved removal continues to suppress the old key.

There is one catch if you upgraded from the single-file setup. Suppose your old `config.lisp` moves the spare from `Super+p` to `Super+Alt+p`. You move it back and export. Now `settings.lisp` contains neither change. On a fresh login the old file still moves the key and the new file says nothing about it. Back up the startup file, remove the obsolete pair of `unbind-key` and `bind-key` forms there, then verify at your next login. Reloading a file with a form deleted doesn't reverse what that form did earlier.

Other maps can appear in **Keybindings**. This exporter saves only global overrides. After a rebind, check for **saved** or **live only** in the status line. If a change vanishes at login, check which map you changed, then [look for a load error](#chapter-settings-partial) and inspect the file.

[Back to contents](#contents)

---

<a id="chapter-names"></a>

## 06 · Why is Activity Monitor called process-inspector?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc lilac-os@80b7f3f lilac-init@a2d78a9. This preview uses different or uncommitted sources.

You opened Activity Monitor to find out what's keeping the machine busy. You went away to check something else. Now you want the same window back, with the same process selected. Which word should you type into Meta-Run?

<a id="chapter-names-monitor"></a>

### Three ways to find the monitor

Press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412). Try each query in turn. Escape closes the list without choosing a row.

- `#Activity Monitor` searches **Wins**. Look for the window title and the Activity in the detail line. Return takes you to that window, even on another Activity. Start here if you want to keep your place.
- `!Activity Monitor` searches **Apps**. Look for the **Generix** entry with `PROCESS-INSPECTOR` in its details. This is the native app. Other results can start external programs.
- `>open-process-inspector` searches **Cmds**. This is the action behind the native app entry. Each invocation opens a fresh monitor. If you have none open yet, run it once and repeat the first search.

An **Activity** is the desktop space where the window lives. Its [rocker](#chapter-front-panel) switches the set of windows you see. The **Processes** table in [Activity Monitor](APPS.md#chapter-activity-monitor) samples Linux processes across the machine. Switching Activities won't narrow that table. You can have two monitor windows, each with its own filter, inside a single Generix process.

Click **Live** to pause sampling in a fresh monitor. Choose a process row, note its PID and click **Inspect**. Leave **Freeze** alone. That sends a signal to the process itself. In the [Object Inspector](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/apps.lisp#L776), match the PID and find **Started at tick**. That number helps distinguish two processes that got the same PID at different times. Return through `#Activity Monitor`. The **Paused** button is another clue you've found your window. Click it to resume.

<a id="chapter-names-surfaces"></a>

### Which box did someone mean?

**“Open the palette.”** Ask what they want to find. The desktop search above is **Meta-Run**. Its `>` selects commands. Its `!` includes native applications, desktop entries and executables. **Command Palette** and **Run Launcher** also exist as separate windows with their own commands, [`open-palette`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1552) and [`open-launcher`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1596). In Workbench, **Quick Jump** has its own [project and buffer search](WORKBENCH.md#chapter-workbench-tools-open). A useful bug report includes the name of the box and the whole query, prefix included.

**“Inspect the monitor.”** Which object are you interested in? You inspected a sampled process. To learn what opens the monitor, press [`Super+d`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2237), choose **Commands** in the [Examiner](WORKBENCH.md#chapter-workbench-examiner), filter for `open-process-inspector` and left-click the row. Read the command description in the Workbench **Inspector** drawer. Look for the words *current Activity*. If you see a PID instead, you're probably still reading the standalone Object Inspector.

**“Open Docs.”** The Examiner in Workbench is one view inside a larger window. [`launch-docs-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1401) creates a separate [Document Examiner](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/apps.lisp#L842) that the desktop can tile. The **Docs** category in Meta-Run is a search filter. For this book itself use `>open-handbook`. If you see an old shortcut in a description, [check the binding](#chapter-bindings) for the command you actually want.

**“Try it in the shell.”** A terminal displays output and carries keystrokes. A shell interprets input. Workbench's **+ GLISH** starts a [terminal tab](WORKBENCH.md#chapter-glish-prompt) with a separate interpreter when available. Check for a fallback to `sh`. The standalone [Lisp Shell](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/shell.lisp#L1165) opens through [`open-shell`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1543). For the experiment below use the [Workbench REPL](WORKBENCH.md#chapter-repl-route), whose Lisp evaluator can see this desktop's own registrations.

### Under the hood

<a id="chapter-names-registry"></a>

#### Read the registration without opening anything

In Workbench's REPL, enter one line at a time.

```lisp
(let ((app (generix.protocol:find-application 'generix.process-inspector:process-inspector))) (list (generix.protocol:application-title app) (generix.protocol:application-default-activity app)))
```

Expect `("Activity Monitor" :DEV)`. Keep that second value in mind. Now ask for the command using the same application symbol.

```lisp
(generix.protocol:find-command 'generix.process-inspector:process-inspector)
```

Expect `NIL`. Change the last part of the name.

```lisp
(generix.protocol:find-command 'generix.process-inspector:open-process-inspector)
```

This time you get a command descriptor. The quote passes the symbol as data. The part before the colon names a Lisp **package**, a namespace in which to look up the symbol. The two queries search different tables when you use [`find-application`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L368) and [`find-command`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L210). In [`generix/lisp/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp) both tables use `eq`. A symbol you make yourself with the same spelling can still miss.

<a id="chapter-names-launch"></a>

#### Resolve the puzzle about DEV

Find the adjacent `define-application` and `define-command` forms near the end of [`generix/apps/process-inspector/process-inspector.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/process-inspector/process-inspector.lisp). The first registers a title, a default Activity and a way to make an app. The second registers [`open-process-inspector`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/process-inspector/process-inspector.lisp#L1118). Trace its call to [`launch-application`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L1001) in [`generix/lisp/windows.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp). Which Activity wins if you're on WEB?

The command supplies the app name and engine. It omits the optional Activity. The launcher uses the engine's active Activity, so the window opens on WEB. The `:dev` you read is a real field. This caller never consults it. To check, open a fresh monitor on WEB and read its detail line in **Wins**. Close only the extra window when you're done.

Follow **Inspect** in the same app file to `inspect-object-now`. It opens or focuses the Inspector and passes the selected object to [`inspect-anything`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L816). In [`generix/apps/process-inspector/telemetry.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/process-inspector/telemetry.lisp), the `inspect-object` method for `os-process` supplies the rows, including the start tick. If you want to change what you learn about a process, start there. [Presentations](#chapter-presentations) shows how the same Inspector accepts a command.

### System design

<a id="chapter-names-rename"></a>

#### Where a rename can break a launch

In [`generix/lisp/palette.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp), [`native-launch-item`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L494) takes the title for display and usually constructs an opener name by putting `OPEN-` before the registered app name. It looks through command names by spelling. That's a different rule from the registry lookup you tried. Two packages can safely register distinct symbols with the same spelling, yet a search by spelling alone can pick the wrong opener.

The exception list is worth reading. `DOCUMENT-EXAMINER` maps to `LAUNCH-DOCS-WINDOW`. Without a matching opener the app candidate can fall back to constructing a window directly, skipping any reuse policy in the command. If you're changing a title, test both the app row and the command with an existing window open. Check which window gets focus and count the windows afterward. A successful first launch tells you little about the second.

The same function preserves historical keys while displaying [CHROMA Studio](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/gbc-studio/studio-ui.lisp#L4046) and [CHROMA Asset Editors](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/chroma/visual-editors.lisp#L1138) by title. **CHROMA** is the language. **CHROMA Studio** is the application. A search for the visible title can find the right app even when a search for that phrase in a list of source directories would fail.

<a id="chapter-names-services"></a>

#### From a process row to a service

Suppose the process you picked keeps coming back with a new PID. A **service** can outlive several attempts to run it. Check [Service Manager](SYSTEM.md#chapter-services) for the service name and its state. Check [which supervisor](SYSTEM.md#chapter-lilac-ctl-scope) you're asking before taking an empty result as evidence. Many processes have no service registration at all.

The names change again when you move from a log to source. A line tagged `cl-init` leads to the supervisor in **lilac-init**. See [Inside PID 1](SYSTEM.md#chapter-pid1) for its role at boot. An error loading `cl-lblm` leads to **lilac-os**, which supplies the Lisp model and adapters for the OS. The build definitions are [`lilac-init/cl-init.asd`](https://github.com/cl-LILAC/lilac-init/blob/af98561cc56ff5f113f008540e6e9e007e4e7d63/cl-init.asd) and [`lilac-os/cl-lblm.asd`](https://github.com/cl-LILAC/lilac-os/blob/b8a273beae47664e6ddb2f0274cd9609a047e819/cl-lblm.asd). An ASDF system tells Lisp what to load. Each project also defines a package with that spelling in its `lisp/package.lisp`. Neither a loaded system nor a known package proves that any supervisor is running.

### See also

- [Read the Meta-Run categories](#chapter-first-steps-categories)
- [Ask the engine which windows exist](#chapter-windows-inventory)
- [Trace a service event](SYSTEM.md#chapter-logs)

[Back to contents](#contents)

---

<a id="chapter-presentations"></a>

## 07 · What did I click?

> **Needs review.** Last checked against 2026-12-22 generix@9e3a6c7. This preview uses different or uncommitted sources.

The File Browser has a **Splice** button. Suppose you want to know where it sends a file. You could try the button on a file. You can also pick up the command itself, ask it for its instructions and follow it to its definition.

<a id="chapter-presentations-command"></a>

### Ask a command for help

![The Listener at left holds a command object. The Inspector at right shows its argument type and documentation.](../examples/figures/object.png)

*Object Inspector. The Listener at left holds a command object. The Inspector at right shows its argument type and documentation.*

Press [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638) to open the [Presentation Listener](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/apps.lisp#L250). Click the input beside `CL-USER>`. Use an empty field and press Return after each complete expression. The Listener evaluates Lisp in the running desktop. The examples here read information from it.

```lisp
(find-command 'generix.file-browser:splice-pathname)
```

Look for a little button reading `#<COMMAND SPLICE-PATHNAME>`. This is a **presentation**. Behind the label is an object, in this case the description of a command registered with Generix. Looking up that description leaves your files alone.

Hold Super and right-click the button without dragging. The [Object Inspector](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/apps.lisp#L776) should show the command name, a keybinding hint, arguments, documentation and **EDIT SOURCE**. Look for `FS-ENTRY` in the arguments. The documentation mentions both Listener and Workbench. Keep that in mind when you try [Splice in the File Browser](#chapter-files-splice).

Choose **FIND IN HANDBOOK**. Which chapters use this command? Try the same route from a setting or an application descriptor. The results depend on the installed edition. Return to the Inspector when you’re done.

If you have the matching source checkout, **EDIT SOURCE** asks the editor to open the recorded file and find the command by name. You can also search for `(define-command splice-pathname` in [`generix/apps/file-browser/file-browser.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/file-browser.lisp). Leave the definition alone for now.

You can reach the same command from [Meta-Run](#chapter-first-steps-atlas-actions). Type `>splice-pathname`, highlight the command and press **F4**. Choose **Inspect result**. Check that the Inspector still lists `FS-ENTRY` as the argument.

<a id="chapter-presentations-shelf"></a>

### Keep an object for later

Choose **Pin to Shelf** on the command you inspected. You can also right-click a presentation that supports pinning and choose the same action. Close the Inspector, press [`Super+Shift+V`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L458) and type `splice-pathname`. Press Return to see the actions. Choose **Inspect** to get back to the command. Escape cancels the menu.

Try this with a [color picked in Image Viewer](APPS.md#chapter-pixels-bands). Search for the hex digits, including the leading `#`. Choose **Inspect** and check the alpha and bevel ramp. This route leaves your clipboard alone. The Shelf keeps the sampled color even after you close the image.

Try [playing the swatch in Afterimage](APPS.md#chapter-conductor-live). When a pin changes the order or contents of the board, [`item-pinned`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/object-shelf.lisp#L111) tells an armed Conductor patch. Browsing Recent and pinning the first pin again leave the patch alone.

Press [`Super+i`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1647) and use **Shelf** to show or hide the sidebar. Up and Down move through the list. A row displays its details alongside the list. Return on a group of [file previews](#chapter-files-image) expands or folds it. Return on an object opens its actions. **Remove** or Delete forgets the selected row and leaves the source file alone. **Clear Recent** leaves the pins in place.

Recent holds up to 256 objects, newest first. Native text copies, color picks and file selections can add entries. **Pause** stops automatic additions. See [clipboard history and privacy](#chapter-clipboard-history) before enabling capture from external apps. Locking clears Recent and turns off external capture. Up to 128 pins survive locking. Both lists end with this session.

If a file has gone missing or another file has taken its place, review the path in File Browser and pin the new entry yourself. A live Lisp reference can expire when the last owner lets it go. Remove an unavailable row when you no longer need it.

<a id="chapter-presentations-splice"></a>

### Use the button as an argument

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

### Under the hood

#### Where do the rows come from?

The session owns the collection in [`generix/lisp/object-shelf.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/object-shelf.lisp). A method on `generix.shelf:describe-item` opts a type into pinning. Use a detached value for a small sample and a weak reference for a live object. Returning no description declines the pin. The separate `record-use` method lets a type opt into Recent on inspection. The round trip in [`generix/tests/test-object-shelf.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-object-shelf.lisp) exercises a color, forty file previews and a replacement while the menu is open.

<a id="chapter-presentations-peek"></a>

#### What makes a hover card appear?

With the pointer over a presentation, distinguish the hint strip from the little card that can appear after a pause. To try the card with the stock settings, toggle [`toggle-xray-mode`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1299) with [`Super+Shift+X`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1299). Move back over a command and hold still for half a second. Look for the geometry labels and a description of the object. Toggle again to leave things as you found them.

If the card doesn't appear, read `(setting-value :hover-peek-mode)` in the Listener. In [`generix/lisp/litho-overlays.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/litho-overlays.lisp), `hover-peek-enabled-p` combines [`hover-peek-mode`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L11) with the current theme, the X-Ray switch and a master enable flag. The stock `:xray-only` follows X-Ray. `:off` suppresses the card. Even `:always` requires a Lithograph theme. [`toggle-hover-peek`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1309) can change and save the preference. It alternates between `:always` and `:xray-only`, so use Settings to restore `:off`.

#### Change the label for one call

Use your number again. Run each expression separately.

```lisp
(let ((*print-case* :downcase)) (nth-value 1 (present-object (%obj 1))))
```

```lisp
(nth-value 1 (present-object (%obj 1)))
```

Expect `"#<COMMAND splice-pathname>"` and then `"#<COMMAND SPLICE-PATHNAME>"` with the default printer settings. The command name is a Lisp symbol. The method prints it with `~A`, so it honors the printer setting in effect during the call. The surrounding letters are literal text. The `let` binding ends on exit. The original button keeps the label it received earlier.

Why `nth-value 1`? In [`generix/lisp/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp), the generic function [`present-object`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L703) returns two values. The first names the presentation type, here `DESKTOP-COMMAND`. The second is the label. Common Lisp numbers these values from zero. The Listener ordinarily takes the first result of an expression. Wrap the call in `multiple-value-list` to take both.

In [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp), [`session-eval-listener-input`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1807) binds the reader's package to `GENERIX.SESSION` despite that `CL-USER>` prompt. This is why the shorter names in these examples work. It reads one form, evaluates it and asks `%collect-presentation-specs` for objects it can display. Try this.

```lisp
(list 17 (%obj 1))
```

The printed value contains two elements. The history row offers one button. When a list has no presentation of its own, the collector looks at each element and keeps those with both a type and a label. The integer has neither in this example. The history entry stores the actual command descriptor alongside its type and label. Middle-clicking passes that descriptor to [`listener-app-splice-object`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/apps.lisp#L144), which stores it under the number you used.

<a id="chapter-presentations-applicable"></a>

#### What makes a command applicable?

At the root of the type tree is [`presentation-object`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L742). A command willing to accept anything there can be offered much more widely than a file operation. The command descriptor has type `DESKTOP-COMMAND`. The argument that the command expects has type `FS-ENTRY`. To ask which commands accept Lisp source files, start with the **file's** presentation type. Try this as one expression.

```lisp
(find 'generix.file-browser:splice-pathname (find-commands-for-type 'generix.file-browser:fs-lisp-file) :key #'command-name)
```

The same button should appear. Replace `splice-pathname` with `shell-at-directory`. You get `NIL`. Change `fs-lisp-file` to `fs-directory` as well and the shell command appears.

Follow [`find-commands-for-type`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L216) in the protocol file. For each registered command it reads the type on the first argument. [`presentation-subtypep`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L173) walks from the supplied type toward its parents. A Lisp file reaches `FS-TEXT-FILE`, then `FS-ENTRY`, then `PRESENTATION-OBJECT`. A directory reaches `FS-ENTRY` by a different route.

Look in [`generix/apps/file-browser/fs-ops.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/fs-ops.lisp) for two declarations of `fs-lisp-file`. The class declaration helps Lisp select a method on a real object. The presentation type declaration supplies a parent to the command search. The file presentation method deliberately returns the class name, which makes these two descriptions agree here. For the command you inspected, the class is `COMMAND-DESCRIPTOR` and the presentation type has a different name.

### System design

<a id="chapter-presentations-atlas-actions"></a>

#### Who decides what you can do?

Select a Lisp file in [the Browser](#chapter-files) and press **Inspect**. The Inspector offers **Edit source**. Where did **Splice** go? The registry accepts that file.

In [`generix/lisp/apps.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/apps.lisp), the Inspector gives [`inspect-object`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L737) a target and a pane. The file method in `fs-ops.lisp` builds rows for the path, kind, byte count and mode. It adds the actions from `entry-commands`. The Lisp file method lists **Edit source**. The directory method lists **Browse directory** and **Open in Shell**. These are choices about the task at hand. The Browser also uses that list for its preview and adds its own buttons. The Workbench uses the registry in `%marg-command-chips-for` in [`generix/apps/workbench/workbench-marginalia.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-marginalia.lisp). It filters out commands needing extra arguments and takes up to five candidates.

Repeat the command search with `generix.file-browser::open-in-gbc-studio` and `fs-lisp-file`. The double colon reaches an internal symbol in this build. You get a candidate because the command takes an `FS-ENTRY`. Leave it unexecuted. The preview does a further check with `rom-file-entry-p` before offering CHROMA Studio for a cartridge file.

What does **F4** offer on that Lisp file in Meta-Run? In [`generix/lisp/atlas-actions.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/atlas-actions.lisp), Atlas asks [`presentation-menu-applicable-commands`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/presentation-menu.lisp#L154) for commands taking one specific argument. It includes inherited types. It applies the Browser’s cartridge check too. You should see **Splice Pathname** alongside **Edit Lisp File**. Choosing one passes the file object to the command.

The desktop’s [`open-presentation-menu`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-chrome.lisp#L266) passes the rows to [`presentation-menu-open-at`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/presentation-menu.lisp#L316) in [`generix/lisp/presentation-menu.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/presentation-menu.lisp). The optional `:actions` argument supplies a complete menu, including its header. A row can bind a local key and supply a function of no arguments. The menu closes and checks the target before running the function. Without custom rows, a presentation keeps its usual command and object actions.

[`invoke-command`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L224) looks up a registered name and calls its current function. It doesn't perform that filename check or run the presentation type search. A caller can also supply too few arguments. When adding an operation, use the type hierarchy to make it discoverable, choose where to show it and put essential checks in the operation itself. Test a direct call as well as the button.

#### Why a hint can disagree with a click

A pointer has a separate route through the system. In [`generix/lisp/session-chrome.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-chrome.lisp) the desktop asks a widget for [`ui-mouse-doc`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-core.lisp#L17). Another path asks [`describe-pointer-actions`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/theme.lisp#L85) about the object. Both can supply a label and hints for three buttons. You can ask the object directly in the Listener.

```lisp
(multiple-value-list (generix.theme:describe-pointer-actions (%obj 1)))
```

For this command the last hint says `Edit Command Source`. A Super right-click took you to inspection. For the actual gesture follow `inspect-at-point` in [`generix/lisp/session-input.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp). It finds the widget under the pointer and asks its host to inspect the attached object. An ordinary middle press gives widgets and their parents a chance to handle it before the host supplies its default. [Follow a file through that choice](#chapter-files-routing) to see a widget use the opportunity to change what you receive.

[Back to contents](#contents)

---

<a id="chapter-clipboard"></a>

## 08 · Where did the second line go?

> **Needs review.** Last checked against 2026-12-22 generix@2cc42c5. This preview uses different or uncommitted sources.

You copy a question about Calendar and a reminder for yourself. Both arrive in the Editor. Only the question arrives in the Listener. Middle-click the answer and you get a third piece of text. Which of the three will the next paste bring back?

<a id="chapter-clipboard-paste"></a>

### One copy, two pastes

Use a [practice desktop](#chapter-inside-generix-practice). **Copying replaces the clipboard contents.** Preserve anything important first. Inside the [practice window](#chapter-inside-generix-outer), choose **λ → Applications → Handbook**. This keeps [Handbook](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/handbook/handbook.lisp#L765) in the same desktop as both places you'll paste. In **Contents** look for **Clipboard and splices**.

Click **Copy example** below these two lines in the inner Handbook. Look for **Copied to the clipboard**.

```lisp
(find-command 'generix.calendar:open-calendar)
"Meet at the clock."
```

1. Choose **λ → Meta-Run...** inside that window and enter `>open-workbench`. In [a fresh scratch buffer](WORKBENCH.md#chapter-editor-point), click the text area and press `Ctrl+V`. Look for both lines, including the quotation marks. Leave the text there without running it.
2. Find the [Presentation Listener](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/apps.lisp#L250) already open in the practice desktop. Click the empty field beside `CL-USER>` and press `Ctrl+V`. Check that the input contains exactly the first line. If it contains anything else, stop here.
3. Press Return. Look for a button reading `#<COMMAND OPEN-CALENDAR>`. You asked for the description of [`open-calendar`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/calendar.lisp#L979). Calendar itself can stay closed.

If the field is empty or shows older text, check where you copied. In a nested desktop a program outside the practice window can have a different clipboard. Repeat **Copy example** inside, then click the Listener field again before pasting. A [global shortcut](#chapter-bindings) can also take a key before the field gets it. Never use Return as a test for whether a paste worked. The Listener runs Lisp in your desktop.

<a id="chapter-clipboard-handle"></a>

### Trade the words for a handle

Middle-click the command button. You should see something like `(%obj 1)` in the Listener input. Remember the number. Generix has put the [`desktop-command`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L763) in a table and written a way to retrieve it. This is a [splice](#chapter-presentations-splice).

Click the field. Press `Ctrl+A`, then `Ctrl+V`. What shows up? The line starting with `(find-command` returns. The middle click left the clipboard alone. Now select the field contents again and **type** the short `(%obj 1)` form, using your own number. Press Return. The command button comes back even though you replaced the text of its handle.

Press Escape in the Listener to release the keyboard. Return to the end of your scratch buffer. Start a new line and paste again. Look for **both** original lines. The reminder survived every trip through the Listener. You can discard this scratch buffer.

<a id="chapter-clipboard-history"></a>

### Recover a copy or pause history

Press [`Super+Shift+V`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L458) and search for `find-command`. The [Object Shelf](#chapter-presentations-shelf) keeps successful native text copies in **Recent** by default. Return shows actions. Choose **Inspect** to read the copy without changing what you can paste, or **Copy** to put both lines back on the clipboard. The list shows a short, single-line preview. The stored text keeps its line breaks.

**Pause before you copy something private.** Press [`Super+i`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1647), show **Shelf** and choose **Pause**. You can also run [`toggle-shelf-history`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L482) from Meta-Run. Pause stops automatic additions to Recent, including file previews and color picks. Paste and manual pinning still work. **Resume** starts with the next copy.

**Clear Recent** removes unpinned entries. To forget a pin, select it and use **Remove**. These controls leave the current clipboard contents alone. Replace the clipboard separately if needed. Locking clears Recent and turns off external capture. Pins survive until the session ends.

<a id="chapter-clipboard-external"></a>

#### Include external apps

External clipboard history starts off. Normal Wayland paste works with this setting off. To include text from Wayland clients and clipboard events sent by the Firefox and Nyxt bridges, choose **External...** in the Inspector and read the warning. Choose **Enable until lock** to start, or **Cancel** to leave it off. **External on** turns it off immediately. Existing copies do not enter the list when you enable it.

Generix Passwords bypasses history. Generix also skips Wayland offers carrying recognized privacy markers, including the KDE password manager hint. **Unmarked secrets can still enter Recent**, even when copied from a native editor. Anyone using your unlocked session can see them. Keep external capture off if you are unsure what other apps put on the clipboard.

### Under the hood

<a id="chapter-clipboard-line"></a>

#### Find the cut

In [`generix/apps/handbook/handbook.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/handbook/handbook.lisp), `chapter-widgets` joins the lines of a listing with newlines. The button calls [`copy-clipboard-text`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/hal-abi.lisp#L1091). On the wlroots backend that function compares the accepted byte count with the UTF-8 length of the text. A 40,000-character string of `é` in its single-code-point form needs 80,000 UTF-8 bytes. The native backend declines that copy because its text limit is 65,535 bytes. The old selection stays put. Even a successful copy says nothing about the receiving field.

Find the text input's `ui-handle-key` method in [`generix/lisp/ui-widgets.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-widgets.lisp). With Control held and the keysym for `v`, it reads the clipboard, looks for the first carriage return or newline, then replaces the selection with the prefix. A leading newline can even replace a selection with an empty string. In [`generix/lisp/editor.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/editor.lisp), [`editor-paste`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/editor.lisp#L2898) can insert the whole string. When the clipboard has no text, the editor can also fall back to its own yank register. Try to explain why pasting into the Editor after a [successful screenshot](#chapter-screenshots-region) might insert an earlier line. The screenshot took the clipboard. The editor kept a second copy of the line.

What if a copy fails while the clipboard still has text? The previous text wins on `Ctrl+V`. In the editor, a **register only** message means Copy still saved your selection locally. Move to a blank buffer in the same view, enter Insert mode and use `Ctrl+Y` before another operation replaces the register. A rejected **Cut** leaves both the selection and the previous register alone. Look for the early return in [`editor-cut`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/editor.lisp#L2876). A modal delete has different rules.

[SIDE2](SESSIONS.md#chapter-terminals-size) and the Workbench terminal both use [`copy-text-or-notify`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/notifications.lisp#L68). If you see **Copy failed**, keep your hands off the paste keys in a live terminal. The old text could end in a newline. Try copying a shorter selection. Paste in a scratch buffer first and read the whole result.

This gives you two places to investigate a missing result. If a line is missing **before** Return, look at the field. If two expressions fit on one line but only one runs, read [`session-eval-listener-input`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1807). It reads one form and evaluates it. For a program with several forms, use the [Editor's buffer evaluation](WORKBENCH.md#chapter-editor-point) after checking the whole buffer and its target.

<a id="chapter-clipboard-table"></a>

#### Find the object

In [`generix/lisp/apps.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/apps.lisp), [`listener-app-splice-object`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/apps.lisp#L144) assigns a number, stores the object and appends a lookup to the end of the current input. It can append even when the caret is somewhere in the middle. Pasting uses the caret or selection.

The stock Listener retains the latest 128 splices. Its table and the text you type have separate lifetimes. A new Listener can reuse a number. If you want a lookup you can save and run tomorrow, keep the first line of the example. It asks tomorrow's command registry for the definition then in force.

### System design

<a id="chapter-clipboard-seat"></a>

#### Which clipboard did the client see?

Suppose a Wayland text editor appears as a [foreign window](#chapter-inside-generix-neighbors) in the same Listener list. In an empty document there, use the editor's ordinary Paste action. Check for the reminder. Avoid a terminal for this check. A newline can submit a command. A client running on the outer desktop asks a different compositor for its selection.

In [`generix/c/hal_wlroots.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_wlroots.c), `hal_clipboard_set_text` updates a text buffer in the compositor and queues work. The Listener can already read that buffer. In [`generix/c/hal_input.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_input.c), `publish_clip` checks whether that copy is still current and offers it on the Wayland seat, the group of input devices whose focused client gets the offer.

The reverse trip also takes time. Generix retires the old text when the client takes ownership. The compositor reads the incoming pipe until the end of the text. During that interval a native reader can see no text. An unsupported format or an oversized offer leaves it that way. The foreign client can still own a perfectly good image even though native code imports only text.

If the foreign editor fails to paste, make a fresh copy and check what formats the editor accepts. Generix offers this listing as plain text. Selecting text with the mouse in a Wayland application can set a separate primary selection. Use its explicit Copy action when trying the return trip.

Look at [`generix/tests/test-clipboard-editor.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-clipboard-editor.lisp). The external client creates a small surface, gets keyboard focus and asks for the offer. The test checks the exact line break and the accented letter, then sends two lines the other way. Merely starting a client on the right display can leave it waiting for focus.

A successful paste into scratch establishes what a native widget could read. A successful paste into the foreign window gives you evidence about the Wayland exchange too. Neither one transports the Lisp object behind the command button. Design a cross-application handoff around something both sides can interpret, such as a complete filename. Save the object handle for use in the Listener that issued it.

<a id="chapter-clipboard-privacy"></a>

#### Why does a private copy stay out of history?

Follow [`copy-clipboard-text`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/hal-abi.lisp#L1091) in [`generix/lisp/hal-abi.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/hal-abi.lisp). The Shelf gets a native copy only after the backend accepts the whole string. Pass `:history nil` for a private copy. The raw backend setter used by [`generix/apps/passwords/passwords.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/passwords/passwords.lisp) bypasses that notification. Browser bridges identify incoming text with `:history :external`.

For a Wayland client, `on_request_set_selection` checks eligibility when the offer arrives. Only a complete, current text transfer can reach the external queue. It holds at most eight waiting copies and drops the oldest on overflow. A pause, clear or change in consent discards waiting entries and excludes transfers already in flight. The desktop drains the queue into [`generix/lisp/object-shelf.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/object-shelf.lisp). It skips malformed UTF-8 and embedded NUL bytes. Binary clipboard payloads stay out of Recent.

<a id="chapter-clipboard-slow"></a>

#### Two copies and a slow reader

A client begins pasting a large screenshot. Before it finishes, you copy `next`. What should the client see? What should the Listener see?

In `slow_reader` in [`generix/tests/test-clipboard-selection.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-clipboard-selection.c), a pipe stands in for a client that hasn't started reading. The sender has two MiB of bytes. The pipe fills well before the last byte. Earlier the compositor waited inside `write`. No other display work could run, including the second copy.

Now `hal_clip_source_send` holds the offer the client actually requested. On a full pipe it asks the event loop for another turn when space becomes available. The Listener can then paste `next` while the first client finishes receiving the original bytes. The test compares every byte. It also closes a reader early. A real paste can still fail. The compositor bounds the work to four pending transfers and retires an idle writer after fifteen seconds.

[Back to contents](#contents)

---

<a id="chapter-windows"></a>

## 09 · Where did my window go?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

Put the Object Inspector beside the Presentation Listener. Send the Inspector to another workspace. Now use the shortcut that opened it. Will you get a second Inspector, bring the first one back, or go to it?

You can answer that question from the desktop. You can also ask the running window manager which windows it knows about, including the ones you can't see.

<a id="chapter-windows-two-windows"></a>

### Read the desktop

Generix calls a workspace an **Activity**. Look for the group of Activity buttons on the Front Panel. The initial order is **DEV**, **WEB**, **KERNEL**, **DOCS**. Pick a button by name or use [`Super+1`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1113) for the first position and [`Super+2`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1113) for the second. The number follows the position even after a rename. An **output** is a display. Switching Activity changes the workspace across displays.

Try this in a fresh Generix session with one landscape output and the default **BSP** layout. Start with only the Listener or with both Activities empty. The instructions use DEV and WEB. If you already have these tools open, locate them first in Mission Control with [`Super+w`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L972). Escape dismisses the overview. Use a spare session if you'd like to keep a carefully arranged layout.

**Inside a practice window, use the mouse route in each step.** An outer Generix keeps Super combinations. Pressing `Super+Shift+2` can send the entire practice desktop to another Activity on the host. Check that the Front Panel and title bars you use are inside the window.

1. Click **DEV** on the Front Panel. The practice desktop already has a Listener. On a standalone desktop press [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638) for the [Presentation Listener](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/apps.lisp#L250). Look below the input field for **Active windows**. The header tells you the Activity. Each row gives a title, a kind such as `NATIVE`, and dimensions.
2. In **λ → Meta-Run...** enter `>open-inspector` and press Return for the [Object Inspector](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/apps.lisp#L776). The standalone shortcut is [`Super+i`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1647). The Listener should get narrower and gain a second row. The dimensions describe the window frame, including space occupied by its decorations.
3. Click the middle of the Listener title bar or use [`Super+j`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1164) once on a standalone desktop. Leave the input field empty and click the Inspector row. You've pointed at a window in one application to give another application keyboard focus. See [Presentations](#chapter-presentations) for what changes when the field contains an unfinished form.
4. Click the menu button at the far left of the Inspector title bar. Choose **Move to Activity → Web**. On a standalone desktop with the Inspector focused, [`Super+Shift+2`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1143) also sends it to the second Activity. The Listener expands. Its list loses the Inspector. You're still in DEV.

Run `>open-inspector` again in Meta-Run. **You go to WEB.** This command remembers its live Inspector, switches to the Activity containing it and focuses it. Run `>open-listener` and you go back to DEV. These two commands give you a quick way to travel between the tools. Other launchers can create a fresh window on every invocation.

To undo the move, click **WEB**, then use the Inspector title bar menu again. Choose **Move to Activity → Dev** and click **DEV** on the Front Panel. You should see both rows again. On a standalone desktop you can also focus the Inspector and press [`Super+Shift+!`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1143). Use the number-row key for position one if your keyboard shows a shifted symbol.

**Give the Activity a name you recognize.** In the practice desktop, right-click its button on the Front Panel. Type a new name for this workspace and press Return. Generix converts it to upper case. If you see **Name already in use**, try a different name. Escape cancels the edit before you commit it. [`rename-current-activity`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1027) opens the same editing control for the current Activity. Use the button's position to find it after a rename. Your windows stay together.

<a id="chapter-windows-split"></a>

### Change one split

![The same two windows now measure 1416 by 382. The selected command survived the change.](../examples/figures/stacked.png)

*Stacked. The same two windows now measure 1416 by 382. The selected command survived the change.*

The following shortcuts assume you're on a standalone desktop. In a practice window try the first two commands through the inner **λ → Meta-Run...** with `>bsp-toggle-split-axis` and `>bsp-flip-split`.

BSP stands for **binary space partitioning**. Think of the gap between these windows as a cut through a sheet of paper. Each piece can be cut again independently.

1. Focus either tile. Press [`Super+v`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L921). Side by side becomes top and bottom. Compare the two dimensions in the Listener. Press again to restore the original direction.
2. Press [`Super+x`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L903). The two sides exchange places. Press again to exchange them back. With more tiles this moves both branches of the outermost split, possibly several windows at once. Use [`Super+Alt+x`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L915) for the split immediately enclosing the focused tile.
3. Try [`Super+m`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L852). In **TABBED** the selected tile occupies the shared space below a tab bar. Use [`Super+j`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1164) and [`Super+k`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1176) to change selection. Repeat [`Super+m`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L852) to return to the previous layout.

Use [`Super+b`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L852) to select BSP directly if you lose track of the layout. Flipping a split twice restores its appearance but marks the tree as edited. Selecting BSP again preserves edited trees and can repack automatic ones.

**Floating** has two scopes. Use [`Super+Shift+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1197) to take one window out of the split and put it above the tiles. Its row gains **FLOAT**. Repeat to tile it again. The window rejoins the current tree and its old slot may have disappeared. The layout cycle [`Super+Tab`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L852) goes from BSP through TABBED to FLOAT and back to BSP. Entering FLOAT floats the Activity's tiles. Leaving it returns ordinary floating windows to tiling, including ones you floated individually. Use the tabbed toggle for a temporary larger view.

<a id="chapter-windows-displays"></a>

### Send a window to another display

Focus a window and press [`Super+Ctrl+2`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L561) to send it to display 2. The digit selects a connected display from 1 through 9. For the full list, open Meta-Run, type `>send window to display` and choose the row with the right number and geometry. Escape cancels. The window stays in its Activity and keyboard focus follows it. To move it back, choose the original display.

To fetch a window without seeing the other screen, start Meta-Run on the receiving display. If the screen is empty, [`focus-next-output`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L512) can select it for new windows. Type `#` followed by a title, check the display number, then hold Shift and press Return. Return alone takes you to the window where it is. A parked window has no display and returns here either way.

You can also run [`pull-window-here`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3404). In that picker, **Return** pulls the selected window. The window joins your current Activity. A shaded window opens up. A floating window stays floating and fits inside the destination work area. To keep the picture clear on one screen, see [display presets](#chapter-settings-display-lab).

<a id="chapter-windows-find"></a>

### Find a missing window

- **Same Activity** — Try [`Super+j`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1164). It visits the Activity's windows in table order, including windows on other outputs. A floating window can still cover the tile you selected. Selecting a floating window through its Listener row also raises it.
- **Another Activity** — Hold Alt and tap Tab to step through a switcher spanning Activities, starting with recently focused windows. Release Alt to go there or press Escape while still holding Alt to cancel. In a nested session the host may take this shortcut first. The overview offers a visual alternative.
- **Only a title bar** — Select the window and use [`Super+s`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2213) to unroll it. For an edge-to-edge fullscreen window use [`Super+f`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L600) again.

Close only tools you opened for this experiment. In a practice window use the inner title bar close button. On a standalone desktop check focus before using [`Super+q`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L783). Sending a window away and closing it have different consequences for the application that owns its contents.

### Under the hood

<a id="chapter-windows-inventory"></a>

#### Ask the running engine

Repeat the trip to WEB, stopping after you send the Inspector away. In the Listener on DEV, enter each form separately and click **Eval**. The prompt says `CL-USER>`, but [`session-eval-listener-input`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1807) binds the package to `GENERIX.SESSION` while reading and evaluating the form. These short names work there.

```lisp
(list-windows)
```

You get window presentations for this Activity. Now request a small report across Activities. This only reads the table.

```lisp
(let* ((e (session-engine *active-session*)) (w (find "Object Inspector" (engine-list-all-active-surfaces e) :key #'surface-entry-title :test #'equal))) (when w (list (surface-entry-title w) (surface-entry-activity w) (surface-entry-kind w) (surface-entry-output-id w) (= (surface-entry-id w) (engine-focused-surface-id e)))))
```

This input accepts one line. The form finds the first exact title match. Read the `=>` line below the history. Look for a result beginning `("Object Inspector" :WEB :NATIVE`. The final value is false. The Listener has focus because you're typing in it. Compare the Activity and output columns with the result after you send the Inspector back to DEV. The Activity changes. On this one-display setup the output ID stays the same.

The word *active* has two uses here. [`engine-list-all-active-surfaces`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1278) returns occupied entries across Activities. [`engine-list-active-surfaces`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1289) filters those entries by current Activity. Even the shorter list can include several tabs with identical geometry. Counting rectangles drawn on screen answers a third question.

An item in the surface list presents as a [`desktop-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L745). An Activity descriptor presents as a [`desktop-activity`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L748). The command [`move-window-to-activity`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1133) takes one of each. Follow `window-menu-input` in [`generix/lisp/session-input.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp). The title bar menu remembers the window you clicked and lets you pick a destination by name. The numbered shortcut takes the window that has focus and uses a position to find the destination.

Why can the shortcut move an entire practice desktop? In [`generix/c/hal_input.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_input.c) the outer Generix checks for Super before forwarding a key press to a Wayland client. To that compositor, the nested desktop is one client window. Only the inner menu knows which Inspector you clicked.

#### Check display order

In the Listener, evaluate `(mapcar (function output-entry-id) (engine-list-outputs (session-engine *active-session*)))`. The first ID is display 1 for [`send-window-to-display`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L561). Recheck after disconnecting a monitor. The number is the position in the current list.

When a display is empty, [`generix/lisp/session-input.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp) preserves that choice while the command opens its second picker. A hidden Meta-Run window keeps its backing texture for the next invocation. [`generix/lisp/overview.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/overview.lisp) leaves it out of the Mission Control previews.

<a id="chapter-windows-third"></a>

#### Predict the third tile

Take a 1000 by 700 work area with zero gap, equal splits, no panels and no shaded windows. Open A, then B. Focus A and open C. Before you try it, predict which existing rectangle will stay put.

```text
                 x     y    width   height
A                0     0      500      350
B              500     0      500      700
C                0   350      500      350
```

[`engine-reconfigure-surfaces`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1597) groups current windows by output. [`reconfigure-output`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1525) separates floating entries, takes the work area and allows for gaps. [`reconcile-bsp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1502) finds the tree belonging to this Activity and output. In an established tree [`insert-bsp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1477) splits the focused leaf when it can find it. A was 500 wide by 700 high. The longer dimension was height, so C gets the lower half. B keeps its entire rectangle. A startup batch before focus exists can take a separate path through `seed-bsp`.

Focus C and toggle its split axis. C should now occupy `(250 0 250 700)` in the right half of A's original column. [`partition-bsp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1439) computes the child rectangles from the split ratio and available span after subtracting the internal gap. When the division is uneven the second child gets the remainder. This explains a one-pixel difference even with the ratio at one half.

Registering C with the engine left the focus on A. The next-focus order here is still A, B, C. An application opener can explicitly focus C afterward. A split changes placement. The focus cycle walks the surface table. Send C to WEB while it has focus and [`engine-move-surface-to-activity`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2219) selects the first remaining entry, A. Switch to WEB and [`engine-set-activity`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2171) looks first for that Activity's last focused resident, then its first resident. Moving into a busy Activity gives you no guarantee that the arrival will be selected.

<a id="chapter-windows-owners"></a>

#### Follow a frame across the process boundary

Both kinds of window have a `surface-entry` in [`generix/lisp/tier1.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp). Follow the two ways one gets there.

- **Native Lisp window** — [`launch-application`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L1001) calls a registered constructor. [`make-native-lisp-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L239) wraps the application and passes the wrapper as the peer to [`engine-register-native-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1814). The wrapper points back to the entry. In [`generix/lisp/windows.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp), follow the native method of `window-render-content`. A dirty window draws through its application into a canvas and uploads pixels to a texture. The Lisp image owns the widgets and can inspect their objects.
- **Foreign Wayland window** — In [`generix/c/hal_xwayland.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_xwayland.c), search for `on_surface_map`. Despite the filename, this handles a Wayland xdg toplevel. The C side puts a handle, dimensions, flags and references to the title and app ID into a map event. [`%handle-hal-event`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2639) decodes it. [`%register-surface`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2584) creates a foreign entry with a null peer. The client supplies the contents. Generix can arrange its surface and draw a frame around it.

Now change the split. For an ordinary foreign tile, [`configure-entry`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L513) subtracts the compositor's frame insets when appropriate and asks the backend for the client size. Follow `CTRL_SURFACE_CONFIGURE` in the C file to `wlr_xdg_toplevel_set_size`. The request crosses a process boundary. The client still has to respond with new content. If the frame resizes correctly but the contents lag, you have a place to look beyond the partition calculation.

Closing a window exposes the same division of responsibility. [`close-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L783) requests that a foreign client close. The engine removes the entry when it receives the unmap event. For a native window, [`destroy-native-lisp-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L264) calls the application's closing hook, unregisters the window and releases its canvas. A successful return from the command alone tells you little about whether a foreign application has finished.

### System design

<a id="chapter-windows-seat"></a>

#### Who gets the next key?

Keyboard focus in the engine is one surface ID. A Wayland seat also needs to know which client should receive input. Giving both kinds of window an entry lets a focus command make one selection. [`%sync-focus-to-backend`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp#L172) then sends a foreign handle for an eligible, unshaded foreign window on an unlocked desktop. For the Listener it sends a null handle. The C focus handler clears Wayland keyboard focus. The Lisp session can dispatch ordinary keys to the Listener without leaving the previous client as the keyboard recipient.

This explains a useful debugging order. First check the focused ID. Then check for an input owner such as a menu, keybinding recorder or the capture overlay in [Screenshots](#chapter-screenshots). In [`generix/lisp/session-input.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp) these can consume events before the usual global commands and focused native widget. Changing the split or raising a window won't fix an input grab.

<a id="chapter-windows-identity"></a>

#### What should a delayed action remember?

Imagine an agent that offers to move C after you approve a suggestion. You close C, then open D. The allocator can put D in the exact Lisp structure that represented C. Even testing that the saved structure is active can now give the wrong answer.

Save C's **ID** when proposing the action. At execution time look it up again among live entries, check the expected Activity and abandon the move if the target has gone away or changed context. [`cycle-switcher`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp#L135) and [`finish-switcher`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp#L150) illustrate the ID and lookup part. A native owner can additionally check [`native-window-live-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L251), which checks the peer relationship.

The numbered commands in [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp) save both the window ID and the selected output ID. A stale row cannot move the next window into a disconnected display's place. The engine updates the layout on both displays and the session restores focus.

The split tree uses the same distinction. Its leaves store IDs, and reconfiguration prunes departed residents. The frame renderer can consume the resulting geometry without walking a tree for every frame. Across a restart even the ID is the wrong lifetime. [`generix/lisp/session-workspace.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-workspace.lisp) records descriptions for selected native applications, including file paths and floating geometry where applicable. Restoring a description reopens a tool. Save edited contents separately.

The reverse trip through [`generix/lisp/palette.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp) has two targets, the selected window and the display carrying the picker. Closing the dialog can change focus. Save both handles before dismissal and check them again before moving the window. [`generix/tests/test-display-profiles.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-display-profiles.lisp) exercises that sequence on two headless KMS displays.

### See also

[Keyboard shortcuts](#chapter-bindings) · [Presentations](#chapter-presentations) · [Settings and saves](#chapter-settings) · [Who owns the fix?](#chapter-ownership)

[Back to contents](#contents)

---

<a id="chapter-dividing"></a>

## 10 · Why doesn't moving right undo moving left?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

Investigate the gap between windows. Give Settings the full height for its long list, the Inspector enough room for the setting details and the Listener a small tile for experiments. Then lend the Listener the tall slot. How do you put it back?

<a id="chapter-dividing-bench"></a>

### Make the bench

Start on an empty BSP Activity with one landscape display and click-to-focus. Use a spare session if these tools are already open. Their shortcuts [follow existing windows](#chapter-windows-two-windows). A fresh practice desktop already has a Listener. Close that unused Listener first and keep the reader on another Activity or device. The order matters here. If the [host takes Super](#chapter-inside-generix-outer), use the diagrams to predict what will move.

1. Press [`Super+,`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1656) for **Settings** (A), then [`Super+i`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1647) for the **Inspector** (B). B should have focus on the right.
2. Press [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638) for the **Listener** (C). Expect A on the left, B above C on the right. On a wide display B and C may sit side by side. With C focused, use [`Super+v`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L921) once if you need to stack them.
3. Keep C focused. Tap [`Super+]`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L943) twice. **B grows.** Each tap adds five percentage points to the first child's share. Here that's the upper tile. Use [`Super+[`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L952) twice to undo, or leave B larger for the experiment.

If the left column grew, focus was on A. Its nearest split divides the whole workspace. Use [`Super+=`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L961) to reset **both** cuts. A gets about half the area and B and C a quarter each. Focus C and retry step 3.

In A choose **Settings**. Scroll past **Input & Power** to [`window-gap`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L773). Hold Super and right-click its name without dragging. Read the value in B. Leave it unchanged.

<a id="chapter-dividing-exchange"></a>

### Borrow the tall slot

With B larger than C, focus the Listener using [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638). Press [`Super+Shift+Left`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1238). C and A trade places. Press [`Super+Shift+Right`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1242). The Listener goes back across the divider and lands **on top**. The Inspector occupies the left and Settings the bottom right.

To restore the arrangement, hold Super and left-drag the Listener onto the Inspector. Release inside the Inspector. Now Super-drag the Listener from the left onto Settings at bottom right. Focus follows the window you picked up. Next time, use an explicit drag both ways.

To give C the larger right-hand slot, use [`Super+Alt+x`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L915). Press it twice with C focused. The 60 percent share stays upstairs. If the entire stack travels across the display, you've flipped the root with [`Super+x`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L903) or focused A.

<a id="chapter-dividing-promote"></a>

### Take the shortest route

Restore A left, B above C, with C focused. You want the Listener on the left for a minute. This time press [`Super+Shift+Return`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1188). The Listener takes the tall slot. Pressing it again leaves the Listener there. **Promote** always asks for first place. To undo it, focus Settings in the lower right and promote that window. Focus the Listener again.

For a shorter trip upstairs, [`Super+Shift+Up`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1246) exchanges C with B. Use [`Super+Shift+Down`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1250) to get back. Why does that pair reverse cleanly in this arrangement when left and right didn't? Both times there's only one neighbor across the horizontal edge of the smaller window.

### Under the hood

<a id="chapter-dividing-measure"></a>

#### Measure the cut

What heights would the Listener report if the workspace measured 1236 by 836 and the gap were 12? Count the gaps before dividing. The **work area** is what remains after desktop reservations. In [Tier 1](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp), [`output-work-area`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L628) accounts for the top bar and space reserved at the bottom. Use frame dimensions for this calculation.

- Subtract two outer gaps. The tree gets 1212 by 812.
- Take 12 out of 1212 for the vertical divider. The root gives 600 units to each side.
- On the right, take 12 out of 812 for the horizontal divider. Two taps have taken B's ratio from 0.50 to 0.60. That gives B `round(800 × 0.60) = 480` and leaves C `800 − 480 = 320`.

Submit this single line with **Eval** in the Listener after restoring the three windows. It reads the active Activity across outputs.

```lisp
(mapcar #'surface-entry-height (engine-list-active-surfaces (session-engine *active-session*)))
```

The example workspace returns `(812 480 320)`. Compare your numbers to **Active windows**. The result follows surface table order, which can differ from reading order on screen. Even without knowing the work area, subtract the two short heights from the tall one. The difference should be one gap.

[`window-gap`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L773) defaults to 12. Lithograph raises gaps from 1 through 9 to 10. Small work areas can cap the gap. [`partition-bsp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1439) rounds the first share and gives the remainder to the second, with a minimum size for each. [`engine-bsp-resize-split`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2077) clamps the ratio to 0.15 through 0.85. Once you hit a limit, counting keystrokes backwards can overshoot.

<a id="chapter-dividing-neighbor"></a>

#### Choose a neighbor

The commands [`move-window-up`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1246) and [`move-window-down`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1250) ask about neighbors. [`promote-master`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1188) asks about order. In BSP, [`engine-promote-to-master`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2366) exchanges the target with the first leaf on its output. Try predicting where that leaf will be after a rotation before calling it the “left” slot.

Open [`engine-bsp-move-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2338). The engine considers tiles whose centers lie in the requested direction. It prefers a facing edge with positive overlap. Among those candidates the smaller gap wins, then the wider overlap. If no candidate overlaps, a diagonal neighbor can win on distance.

On the way left C has one candidate. On the way back both candidates are 12 units away. B shares 480 units of the tall edge and A shares 320. B wins. Even a tie is predictable. The first equally ranked leaf in tree order keeps its place.

[`bsp-swap-windows`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L895) takes two explicit window entries or surface IDs. The Super-drag path in [the input dispatcher](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp) remembers the source ID on press and looks up the window under the pointer on release. Both the command and the drag call [`engine-bsp-swap-windows`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2309). Directional moves share its underlying [`swap-leaves`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2296) operation. A swap exchanges two occupants, leaving the dividers in place.

<a id="chapter-dividing-corner"></a>

#### Name the destination in Lisp

Back at A left, B above C, try the engine operation behind the unbound command [`bsp-move-to-corner`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L888). These forms **move the focused tile**. In the Listener, submit the first one and leave the Listener focused.

```lisp
(and (engine-bsp-move-to-corner (session-engine *active-session*) :top-left) t)
```

The engine returns the moved entry on success. The final `t` in `and` turns that entry into a short answer, `T`. The Listener now occupies the entire tall slot. Repeating the form gives `NIL` because it's already there. Return it to the smaller slot with the second form.

```lisp
(and (engine-bsp-move-to-corner (session-engine *active-session*) :bottom-right) t)
```

[`engine-bsp-move-to-corner`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2322) chooses the nearest existing tile on this output. The ordinary [`Super+u`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1213) shortcut takes a window out of the tree and floats it in a corner region. For a two-way exchange, use the BSP operation.

### System design

<a id="chapter-dividing-rotation"></a>

#### Which order changed?

Restore A left and B above C with B larger. There are two commands called rotate. Try each with C focused. Tap deliberately and watch the active frame.

- [`Super+Shift+Tab`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L881) swaps the focused window with the next leaf in tree order, wrapping around. Read the slots as left, top right, bottom right. Three taps take `A B C` through `C B A` and `B C A` to `B A C`. C is home. A and B have traded places. Three more taps restore all three.
- [`Super+Alt+r`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L932) turns every split clockwise. A spans the top. C sits below on the left and B below on the right. On the example work area their widths are 480 and 720. Three more turns restore the arrangement.

Compare [`engine-bsp-rotate-position`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2314) with [`engine-bsp-rotate-tree`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2063). The former uses the same exchange as a drag. It swaps IDs in the leaves and also exchanges slots in the surface table, so [`Super+j`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1164) can have a different successor. A structural rotation changes the tree alone. At an old top/bottom cut, the bottom child becomes the left child. Its ratio becomes `1 − 0.60`. That's why B keeps the larger share during rotation but gives it up during a parent flip.

<a id="chapter-dividing-lifetime"></a>

#### Which state survives?

[`reconcile-bsp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1502) finds a tree by Activity and output. When the third tool opens, [`insert-bsp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1477) splits the previously focused leaf across its longer dimension. Only afterward does the new tool take focus. A batch of windows arriving before first focus can take the separate [`seed-bsp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1493) path. This is why the launch order matters.

[`finish-bsp-edit`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2037) marks the tree as edited and asks the engine to recompute geometry. Reconfiguring, visiting another Activity and coming back, or switching to tabbed and back preserves the two cuts if the residents stay put. Selecting BSP again can repack an automatic tree. Equalizing an edited tree resets ratios and leaves it edited. [The exported Activity layout](#chapter-window-policy-layout) remembers the mode. It doesn't record these cuts.

For a final prediction, imagine floating A and immediately tiling it again with focus still on A. [`prune-bsp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1403) drops the left leaf and promotes the entire right branch. B now spans the top at 60 percent. When A returns, there's no focused leaf in the tree. Insertion falls back to the last deepest leaf, C. Its wide rectangle splits side by side. A ends up **bottom right**. To see this yourself, focus Settings and use [`Super+Shift+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1197) twice. Leave this experiment until you're ready to dismantle the layout.

If you're designing a resize command, choose its scope deliberately. The two bracket shortcuts in [the session commands](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp) change one parent. Equalize visits the splits on the current output of this Activity. [`engine-set-bsp-ratio`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2094) changes **every existing tree** and the starting ratio for future cuts. In the private test we set that default to three fifths, equalize, then split a tile 600 wide by 400 high with a gap of 12. The new pair gets widths of 353 and 235. The default survived.

Close only the tools you opened, checking focus before each [`Super+q`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L783). The last departure removes the empty tree.

[Back to contents](#contents)

---

<a id="chapter-window-policy"></a>

## 11 · Why did that dialog float?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

You're editing a document in a tiled window. Choose **Open** and a file picker lands on top. You turn off automatic floating. The picker stays there. Then you move the pointer across the editor and it gets the keyboard. Why did one window keep its position while the other took focus?

You can explain all three observations by finding **when Generix consults each setting**. Start with the window you have. Leave the document alone. You can do the investigation with the Listener and Settings, even if your application uses an entirely different kind of file picker.

<a id="chapter-window-policy-read"></a>

### Take two readings

Press [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638), click beside the prompt and submit this form with **Eval**. Paste each example as a single line. The Listener reads these names in the `GENERIX.SESSION` package.

```lisp
(let ((e (session-engine *active-session*))) (list (engine-active-activity e) (engine-layout-mode e) (setting-value :default-layout) (setting-value :auto-float-dialogs) (setting-value :focus-policy)))
```

An answer of `(:DEV :BSP :BSP T :CLICK-TO-FOCUS)` means the current Activity is DEV. Its layout and the stored layout setting happen to agree. Automatic dialog floating is on. Crossing a window with the pointer ordinarily leaves keyboard focus alone.

Read **Active windows** below the result. Look for **FLOAT** on the dialog's own row. A window can float in BSP. A picker drawn inside the editor's own content has no separate row for Generix to arrange. If the editor lives on another Activity, remember that opening the Listener can take you back to the Listener's Activity.

Try this with the Listener in an ordinary BSP tile. Press Escape to leave its input field. Use [`Super+m`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L852) to switch to tabbed layout, then submit the probe again. Look for `:TABBED` in the second position and the old value in the third. Leave the field and repeat the shortcut to return to BSP. The separate [`cycle-layout-mode`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L859) command advances from BSP to tabbed to floating and back to BSP. [Changing a split](#chapter-windows-split) explains why a round trip through floating layout can disturb an arrangement.

<a id="chapter-window-policy-focus"></a>

### Move focus without moving the dialog

Use an Activity where you can see both Settings and the Listener. Under [`Super+,`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1656) → **Settings**, scroll past **Input & Power** to **All Live Settings**. Each row shows the current value, default and last writer. Write down the original choices. Ordinary edits can resave your whole [settings file](#chapter-settings-save). If you have a carefully tuned desktop, do the reading steps alone.

1. At [`focus-policy`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L776), select **CLICK-TO-FOCUS**. Move the pointer from Settings into an empty part of the Listener without pressing a button. Watch the active frame. Avoid hovering over a window row, which can highlight that window separately.
2. Return to Settings and select **SLOPPY**. Cross the same boundary again. The active frame should follow the pointer. Move back to Settings. A gap between the two windows has no target, so the old focus can hold until the pointer reaches a surface.
3. Restore the original choice. Check focus before typing. If the test gave no change, dismiss Meta-Run, end any drag and leave inspection mode. The session protects other input owners during ordinary pointer motion.

Now look at [`auto-float-dialogs`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L785). This switch matters when a **new** Wayland window reports a parent. Changing it leaves existing entries in place. To test an application, cancel the picker without choosing a file. With the Activity in BSP, change **Enabled**, request a fresh picker and compare its row. Restore the switch afterward. A client that reuses a mapped window can give you the old answer again.

For the dialog already on screen, [`Super+Shift+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1197) on the focused window changes that individual entry. Doing it twice can give you a different position in the split tree. Keep this separate from testing the automatic rule.

<a id="chapter-window-policy-frame"></a>

### Check the frame

Leave the Settings window in view. Toggle **Enabled** at [`show-window-titlebars`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L15). This one should affect existing frames immediately. Restore the starting value with the same control. In Workbench, `Ctrl+7` → **Theme** → **Window Titlebars** offers **Show** and **Hide** for the same setting. After a change there, look for `:WORKBENCH` as the writer in Settings.

The command [`toggle-window-titlebars`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2375) flips that same setting. Losing the frame can cost you an easy route to [`open-window-menu`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp#L542). With the menu open, Escape dismisses it. If your goal was to uncover a buried window, check the window list first. A floating window has a stacking order. [`raise-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1254) changes that order. [Revealing a window](#chapter-ownership-routes) also handles the case where you are on the wrong Activity.

Which title survived? An application can draw its own header and Open button. Generix can remove the frame it draws around a client. A shaded window deliberately keeps its strip. If a window has rolled up to that strip, [`Super+s`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2213) on the focused window opens it again.

### Under the hood

<a id="chapter-window-policy-map"></a>

#### Replay the map event

Mapping is the moment the compositor learns that a surface has become available for display. In [on_surface_map](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_xwayland.c), a Wayland toplevel with a parent sets bit zero of the event flags. The separate parent handle in this event is empty. The bit is enough to suggest floating. It can't tell Lisp which editor to center the dialog over.

Follow that bit through [`%handle-hal-event`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2639) to [`%register-surface`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2584). The new entry starts on the active Activity. Read the placement branches in order.

1. A transient with automatic floating enabled takes the dialog path. Follow `engine-set-floating` to see the initial centering calculation against the **output**.
2. Otherwise a floating Activity can still float the new entry. Turning off automatic dialog floating in that Activity is a poor test.
3. Otherwise the engine recomputes the layout with the new entry as a tile.

Then comes the mapping hook. In [session.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp), [`apply-mapped-window-rules`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1093) runs matching rules in definition order. For example, a rule matching the app ID could set `:floating-p t`, and a later title match could explicitly set `:floating-p nil`. The dialog ends up tiled even with automatic floating on. Omit the option and the earlier decision stands.

Inspect the matching rules without installing one. In the Listener, substitute the actual application ID and title if you know them. The example uses invented values.

```lisp
(generix.session:match-window-rules "fixture.editor" "Choose")
```

Expect a list, possibly `NIL`. The filters use case-insensitive substring matching. Both must match when both are present. Today's title may differ from the one reported at map time. The same hook also reaches native windows through [`engine-register-native-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1814), which has its own initial placement path.

<a id="chapter-window-policy-consumer"></a>

#### Find the reader of the value

For focus, look in [the input dispatcher](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp). On an eligible pointer motion [`engine-surface-at-point`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1311) tests floating entries in stacking order before the tiles underneath. Sloppy focus changes the engine's focused ID and calls [`%sync-focus-to-backend`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp#L172). [The seat](#chapter-windows-seat) explains the extra step for foreign clients. Whether a window is visible above another and where the next key goes are separate questions.

For the titlebar, start with `define-session-setting-handler` in [session.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp). The handler copies the value into the theme system, updates frame insets, invalidates native layouts and reconfigures surfaces. With titles on, the foreign frame reserves 31 units at the top and 6 below. A 400-unit frame leaves 363 for the client. In [`configure-entry`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L513), a client drawing its own decorations bypasses this subtraction. The local exception for a shaded strip lives in [the frame painter](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-chrome.lisp) and [the theme predicate](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/theme.lisp).

### System design

<a id="chapter-window-policy-layout"></a>

#### What does the word default promise?

Return to the two layout readings. Writing [`default-layout`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L782) in Settings immediately applies that mode to the **current Activity**. [`switch-layout-mode`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L852) also calls [`engine-set-layout-mode`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2152) but leaves the setting alone. Switching Activities restores the destination's layout. Creating a new Activity through `create-activity` without an explicit layout uses the current engine mode. Predict the new Activity from the second value in the probe.

Now imagine DEV in BSP and WEB in TABBED. You're on WEB when you change the focus setting. Autosave exports every Activity's stable key, display name and layout. A fresh login can start on DEV while retaining WEB's tabbed layout for your return. In the private test we repeat this with the stored default set to FLOATING. The same two Activity layouts survive.

Restoring a floating layout can also place windows while you're looking at another Activity. Suppose DEV has a floating clock and you restore WEB on a 1000 by 700 work area. Two WEB windows can start at (210, 119) and (236, 145). The 26-unit offset counts earlier floating windows on **this Activity and this output**. A window on DEV or a second monitor leaves the count alone. At six the pattern repeats. Seeing one window doesn't tell you how many are there. Check [the inventory](#chapter-windows-inventory).

**Check older exports once.** Search the generated `settings.lisp` for `switch-layout-mode` after `apply-activity-config`. Older exports can end the layout section with an unqualified command such as `(invoke-command 'switch-layout-mode :TABBED)`. That command acts on whichever Activity is current when the file loads. Saving on WEB could make DEV tabbed next time. Review each Activity, correct its mode, then use **Export config** in Settings. Check the new file before relying on the next login. Keep handwritten startup commands in `config.lisp`.

<a id="chapter-window-policy-corner"></a>

#### Who should wake up while the pointer rests?

One last pointer experiment shows why timing belongs in the design. With [`hot-corner-mission-control`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/overview.lisp#L91) enabled, move into the top-left five by five units of the desktop and pause. [`hot-corner-dwell-ms`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/overview.lisp#L94) defaults to 120 milliseconds. In Settings its slider ranges from 0 to 2000 and the buttons step by 20. Zero means trigger on the first eligible sample.

Dismiss Mission Control with Escape. Move well away **after** dismissing it, then return. A small wobble near the corner won't trigger it again. Try this in the Listener to rehearse the timing with a private overview object and the current settings.

```lisp
(let ((o (generix.overview:make-overview-state))) (loop for (x ms) in '((4 0) (4 119) (4 120) (32 200) (4 400) (33 500) (4 600) (4 720)) collect (generix.overview:overview-check-hot-corner o x 4 ms)))
```

Each pair gives a horizontal position and an elapsed time in milliseconds. The vertical position stays at 4. At the defaults expect `(NIL NIL :TRIGGER NIL NIL NIL NIL :TRIGGER)`. The first three calls cross the dwell threshold. After a trigger, at least one coordinate must exceed 32 to arm the corner again. Reaching 32 falls short. The last three calls move to 33, enter the corner and wait 120 ms. With the switch off, all eight results are `NIL`.

[`overview-check-hot-corner`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/overview.lisp#L2161) owns that timing state. The session decides when to sample it. It waits for pointer motion after startup, uses desktop coordinates and skips the check during several grabs, including the overview itself. With multiple displays, look for the origin of the combined desktop. A nested compositor may never get the corner if the host takes it first.

The session also needs to wake up while the pointer is still. In [session-step](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp), look for the shorter wait during a dwell. A disabled or already triggered corner can let the session idle again. Checking only whether the pointer is in the right rectangle would keep waking the desktop long after it had made its decision.

[Back to contents](#contents)

---

<a id="chapter-settings"></a>

## 12 · Change the desktop font and decide what sticks

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

<a id="chapter-settings-font"></a>

### Try a different face

Look at a row of buttons, then at a line of Lisp. With the default pairing, a narrow letter like **i** takes less room than **m** on the buttons. In code they each occupy one cell. Let's give the buttons the same spacing as the code.

**A font change can replace the whole generated configuration.** The export can include unrelated settings and a [readable lock passphrase](#chapter-settings-private). Inspect the file in private. For a rehearsal use a [practice desktop](#chapter-inside-generix-practice) or [preview without requesting a save](#chapter-settings-preview).

**Look for “Live changes only.”** If Settings shows that warning after a load error, a font change can be visible now and gone at the next login. [Check which file failed](#chapter-settings-partial) before relying on autosave.

1. Open [Settings & Keybinds](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L984) with [`Super+,`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1656). For practice use **λ → Applications → Settings Studio** on the [inner desktop](#chapter-inside-generix-outer). Choose **Settings**. Scroll past **Input & Power** into the alphabetical list. The filter on the other tab searches shortcuts.
2. Find [`ui-font-mode`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/theme.lisp#L1826). Note its current value. The row also shows the default and who last wrote the setting. If you're already using `:MONO`, try **SANS** and reverse the steps below.
3. Click **MONO**. Look at the labels in this window. The text should take up different widths. The selected option gains a `<*>` and the summary should read `:MONO (default :SANS, by :SETTINGS-UI)`. A code buffer may look exactly as before.
4. To undo the change, click the option you wrote down. To keep the change, leave the new option selected. Check the file in either case.

**Reset** means “use the declared default.” Here that's `:SANS`. It can differ from your starting choice. There's also a subtle difference between pressing **Reset** and clicking **SANS**. Both can give you the same buttons today. **Reset** records `:DEFAULT` and skips the automatic save for this write. To make a reset last, click **Export config** afterward.

<a id="chapter-settings-save"></a>

### Check the next login

Look under `$XDG_CONFIG_HOME/generix/`, normally `~/.config/generix/`. To check a practice run from an outer editor, replace `~` with the full **Temporary home** path printed at launch. Otherwise you'll be looking at your regular profile. Two files share that directory. On startup and desktop reload they run in this order.

1. `config.lisp` holds your own startup Lisp. **Edit config** opens it, creating the file with a package declaration if needed.
2. `settings.lisp` applies saved choices. **Export config** replaces it with the current desktop choices. The interactive desktop also requests this export on ordinary setting changes.

Open `settings.lisp` in a text editor and search for `UI-FONT-MODE`. After selecting **MONO**, expect this form.

```lisp
(setf (setting-value :UI-FONT-MODE :by :config) :MONO)
```

If the file is absent or stale, **Export config** in Settings writes the current desktop state. Confirm the line on disk afterward. Use a fresh read for this check. A buffer opened before the change may still show the old contents.

At the next ordinary login, look for `:MONO` and `by :CONFIG`. That tag names the last writer. It can't tell you whether a button or a Listener command originally selected the value. If you see `:CONFIG` alongside the default value, a saved file can explain that too. It contains even the settings you left alone.

**Upgrading from the single-file desktop?** At `91d4aed`, Settings wrote everything into `~/.config/generix/config.lisp`. That file stays in place and still runs first with the default paths. If you set `XDG_CONFIG_HOME` elsewhere, compare both directories before moving any startup code. A later generated value for the same font wins. Make a private backup before removing obsolete settings or shortcut overrides. See [Keyboard shortcuts](#chapter-bindings-defaults) for a case where an old override can come back.

Both files are executable Lisp. Review replacements before loading them. An export writes a new file and renames it over `settings.lisp`. It includes settings, activity and layout information when available, and global shortcut changes. Keep hand-written startup forms in `config.lisp`.

<a id="chapter-settings-private"></a>

### What else did the save include?

A font edit can also write [`lock-passphrase`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L630). Leave it alone for this exercise. If a helper asks to see your configuration, send only the relevant forms after reviewing them. The desktop masks this row even when the value is empty. **A masked value tells you nothing about whether a passphrase is set.**

The stock session lock accepts Return with the default empty value. A configured passphrase is stored as readable Lisp in the generated settings file. Treat this as a convenience inside the session. Keep your login password out of it. The prompt in [`generix/lisp/session-input.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp) accepts [direct key symbols](#chapter-input-character) for ASCII, Latin-1 and Unicode text. Your active keyboard layout still has to produce them. Don't experiment with a different passphrase in a session you need.

New exports are created with access for the owner alone and then renamed into place. Older files and backups retain their existing permissions until replaced. Save only after you've resolved any load errors. [Check for skipped settings](#chapter-settings-partial) first.

<a id="chapter-settings-partial"></a>

### After a configuration error

Copy both files that exist to a private backup outside the settings directory. Check the filename in the launch log. In this revision, the loader stops at the error **within that file**. If it was the startup file, the loader still tries the generated file. Earlier changes can already be live.

If the failure was in `settings.lisp`, the warning means that automatic writes to it are paused. **Export config** also refuses to replace it. You can still change the desktop. Write down anything you want to keep before restarting. Repair the file from the backup and start a fresh session, or reload after checking that it is safe to run both files again. Check the previously missing values and make sure the warning has cleared.

If the failure was confined to `config.lisp`, a successful load of `settings.lisp` still permits saving to the latter. Repair the skipped startup forms separately. **Edit config** opens the handwritten startup file.

<a id="chapter-settings-display-lab"></a>

### Keep a filter on one display

Suppose you like a CRT effect on your main monitor and want sharp text on a headset. In Meta-Run on the headset, run [`bypass-display-here`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/display-lab.lisp#L338). The KMS compositor sends that display the original picture. To follow the shared setting again, run [`use-default-display-here`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/display-lab.lisp#L343).

Open [Display Lab](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/display-lab.lisp#L297) with [`open-display-lab`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/display-lab.lisp#L301) to see the assignment. The top row selects what you are editing. A monitor starts by following **Default**. Its first edit gives it an independent copy. Changes take effect immediately.

1. Choose **Default** to inspect the shared tuning. To keep it, enter a name such as `Studio CRT` and choose **Save**. Selecting the factory CRT button again would reset the custom tuning.
2. Select the headset by connector and check the model in the status line. Choose **Off (Bypass)**. To reuse this setup on another display, save it as `Headset`.
3. Choose a destination. Click the name beside **Saved** to cycle through presets. A right click cycles backwards. Choose **Apply** to copy the selected settings. Or run [`apply-display-preset-here`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/display-lab.lisp#L320) on that display and search by name.
4. **Use default** removes only the selected monitor's assignment. Changes to **Default** reach all monitors that follow it. To switch the default filter off and back on while preserving your tuning, run [`toggle-display-emulation`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/display-lab.lisp#L347) twice.

Each preset includes the filter, quality, tuning, A/B split and GPU pointer highlight. It leaves the resolution, scale, window layout and theme alone. Saving again under an existing name asks for confirmation. Replacing or deleting a preset leaves copies already applied to displays intact. On a backend without per-display filtering the editor offers the shared default.

<a id="chapter-settings-monochrome"></a>

### Monochrome themes (`:casio-lcd` and `:eink-mono`)

Two monochrome themes built on the shared `mono-theme` class trade gradients, drop shadows, and translucent shaders for crisp 1px ink rules and flat chrome:

- **`:casio-lcd`** — reflective sage-olive LCD ground with deep charcoal-green ink, 8x8 subtle pixel grid, and inverted focus headers. Used as the default theme for Pure KMS Minimal sessions when no explicit `:active-theme` override is saved.
- **`:eink-mono`** — warm archival e-paper ground with deep carbon ink, 1-bit stipple fills, and inverted focus headers.

Both themes force `:flat-motif` chrome, zero floating/tiled shadows, 1px borders, and flat GPU-UI materials (`:gpu-ui-materials :off`). By default [`mono-allow-content-color`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/theme.lisp#L1777) is `NIL`, keeping Terminal ANSI palettes and Workbench/Editor wells strictly monochrome ink. Setting `{setting:mono-allow-content-color}` to `T` enables muted syntax and ANSI hues inside content wells while leaving all desktop chrome strictly monochrome.

### Under the hood

<a id="chapter-settings-preview"></a>

#### Preview without requesting a save

Open the Presentation Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638). Paste each form as a single line, click **Eval** and read the **=>** status at the bottom. Pasting stops at the first line break. First read the current value.

```lisp
(setting-value :ui-font-mode)
```

Starting at `:SANS`, try the following. If you started at `:MONO`, swap the two values in this pair of forms.

```lisp
(let ((generix.settings:*suppress-config-autosave* t)) (setf (setting-value :ui-font-mode :by :listener) :mono))
```

Look at Settings again. Expect the new spacing and `by :LISTENER`. Restore the original value before making any other desktop changes.

```lisp
(let ((generix.settings:*suppress-config-autosave* t)) (setf (setting-value :ui-font-mode :by :listener) :sans))
```

The temporary part is the save suppression. The changed font remains in the live registry after the form returns. Even moving a shortcut in [Keyboard shortcuts](#chapter-bindings) or renaming an activity can then save that font. The second form restores the appearance and leaves `:LISTENER` as the last writer. If you accidentally saved the preview, select your original choice in Settings and check the file again.

<a id="chapter-settings-display-files"></a>

#### Check the two saves

The desktop default uses [`display-emulation`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L35) and the other settings in `settings.lisp`. Named presets and monitor assignments live beside it in `display-lab.sexp`. [`generix/lisp/display-profiles.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/display-profiles.lisp) reads the second file as data. A parse or validation failure leaves it untouched. Repair the file and start a new session before saving again.

[`generix/lisp/display-lab.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/display-lab.lisp) matches the selected monitor to the connected outputs before applying a change. A monitor with a unique serial can change ports. When a serial is missing or shared, keep each monitor on the same connector. Selecting a different target after a disconnect avoids applying the old edit to a replacement screen.

<a id="chapter-settings-observer"></a>

#### From a radio button to pixels

Follow the declaration in [`generix/lisp/theme.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/theme.lisp). Its type is `(member :sans :mono)`. The row builder in [`generix/lisp/settings.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp) uses those members as its radio options. The same builder gives a Boolean a toggle and a bounded integer a slider. **Edit source** beside the row leads to the declaration.

Both a click and the Listener write through [`setting-value`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L270). The setter in [`generix/lisp/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp) checks the type before changing the value and its writer tag. It then calls registered observers and finally decides whether to request a save. You could add a third keyword to the declaration and get a third button. You'd still have to teach the drawing code what it means.

### System design

<a id="chapter-settings-diagnose"></a>

#### Diagnose three different failures

- **The row didn't change.** Read the setting in the Listener. A value outside the declared type is rejected before observers run. Check the setting name and its type first.
- **The row changed but the drawing didn't.** Follow [`register-setting-observer`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L312) into the session handler for `:ui-font-mode` in [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp). With an active session it switches the canvas font flag, invalidates UI layouts and schedules native windows for repaint. Inspect the `:ui` and `:ui-bold` choices in [`generix/lisp/canvas.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/canvas.lisp). Code text can already be monospaced, and a separate Linux application controls its own fonts. An observer error can also leave a changed value in the registry.
- **It looked right until login.** Check the line on disk, then startup warnings. Automatic saves can fail silently. [`export-user-config`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L184) takes a snapshot of the current settings. At startup [`load-user-config`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L251) evaluates the saved forms with automatic saving suppressed. A failing form can leave earlier changes in place and skip the rest of its file. The loader still tries the second file and reports failures afterward.

One practical consequence of saving every value is that an old file can hold on to yesterday's defaults after an upgrade. Compare the row's **default** with the current value before assuming a new release ignored your preferences. Reset the individual setting and export if you want the new default to stick.

<a id="chapter-settings-gap"></a>

#### Why a font edit can endanger the window gap

In `tests/desk-config.lisp` a disposable `settings.lisp` sets the font to mono, signals an error, then sets [`window-gap`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L773) to 23. After loading, the font is mono and the live gap is 12, the default. Now change the font to sans. Predict what you'll find on disk. The font in the file is **still mono** and the unread **23** is intact. The desktop is deliberately ahead of the file.

Only the loader saw how far it got. It records a failure by destination path. Try spelling that path with an extra `./` in the directory. Both names still designate the same protected file. [`config-write-blocked-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L101) lets [`auto-save-user-config`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L239) and the explicit exporter check that same record. Reloading only the healthy startup file leaves the other path protected. Remove the failing form and reload the generated file. The gap becomes 23, saving resumes, and the next font change writes a snapshot containing 23.

The temporary file and rename solve a different problem. A rename lets readers see one complete file at a time. The load record protects a complete file from an incomplete view of its contents. A warning confined to the font control would miss saves triggered by [a shortcut edit](#chapter-bindings).

<a id="chapter-settings-display"></a>

#### Who sees the value?

Trace the masked row back to [`setting-display-value`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L279). The setting descriptor still has a real value and a default. Display code asks for a safe representation. That lets Inspector, the command chooser and the Settings row agree. The lock check and the writer still use `setting-value`. A Lisp form you evaluate can do the same.

To check the boundary without exposing a real value, run `make test-settings` in a disposable Generix checkout. Its test substitutes a made-up string, checks labels and inspection results, writes a temporary file and verifies that the original string loads back correctly. A separate agent test withholds the generated file from automatic excerpts. Review an [agent handoff](SESSIONS.md#chapter-agents-at-your-desk) yourself, especially if you pasted text or included an image.

<a id="chapter-settings-rollback"></a>

#### What does a rollback restore?

On a LILAC desktop, rolling back a World selects installed desktop code for your next login. Your home files survive. If a saved preference made the interface hard to read, the previous generation can still pick it up. Repair the preference or restore the file separately.

The [`reload-generix`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1748) command also reapplies both files after its source check, then reloads trusted plugins. Even without a source fork, that can undo a temporary font experiment or rerun startup code with side effects. Use a read-only query to check the value. Save a full reload for when you want those effects.

### See also

[Why a shortcut comes back](#chapter-bindings-defaults) · [Reload an edited source file](#chapter-world-reload) · [Who owns the fix?](#chapter-ownership)

[Back to contents](#contents)

---

<a id="chapter-input"></a>

## 13 · Whose keyboard and pointer are you changing?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

You hold a letter a fraction too long and get two. You'd like more time to release it, but the cursor moves at a good speed when you hold an arrow. Change the **delay** and leave the **rate** alone.

<a id="chapter-input-repeat"></a>

### Buy a little time

1. Open Settings with [`Super+,`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1656), or use **λ → Applications → Settings Studio** inside a [practice window](#chapter-inside-generix-outer). In **Keybindings**, click the empty **Filter** field. Hold a letter briefly. Notice the pause between the first and second characters. Press Escape to clear the field.
2. Choose **Settings**. In **Input & Power**, write down **Repeat Delay** and **Repeat Rate**. On a fresh setup expect 250 ms and 35 Hz. Click **+50** beside the delay three times. If you started above 1350 ms, use **-50** three times instead to stay within range. At the defaults you should now see **400 ms** and still **35 Hz**.
3. Try the same letter again in **Keybindings**. Release it and press again for each comparison. Clear the field. To undo, return to **Settings** and press the opposite step button three times. Check the original number.

[`keyboard-repeat-delay`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2529) takes 100 to 1500 milliseconds. [`keyboard-repeat-rate`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2527) takes 5 to 120 repeats per second. Its buttons move in steps of five. Zero is outside the range. Ordinary changes can [survive the next login](#chapter-settings-save), even from a nested desktop using the same configuration. None of these adjustments requires a reboot. Leave **Session & Power** alone. A confirmed power request can reach the host even from a nested desktop.

<a id="chapter-input-map"></a>

### Choose the keys you want

**KB Layout** sets [`xkb-layout`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2523). For a US layout with Colemak, choose **us**, then **colemak** under **KB Variant** ([`xkb-variant`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2525)). To get back to the base layout click the variant's **Default**. To use system defaults for both, clear both with their respective **Default** buttons. Each button takes effect independently. Keep this window open and your pointer available until you've tested letters and punctuation in an empty field.

For another XKB layout or variant, type its identifier in the corresponding box. Return commits one box. **Apply** beside the layout writes both. Clear an old variant before choosing a different layout family. If a shortcut moved with a letter, check the typed symbol before [changing its binding](#chapter-bindings-route).

**Caps Lock** writes [`xkb-options`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L633). **Caps -> Ctrl** and **Swap Caps/Esc** each replace the entire options string. The alphabetical **All Live Settings** list below also offers **Swap Caps/Ctrl** in the options row. Check that row before changing a custom configuration. The preset buttons can't reconstruct a combination of options you supplied yourself.

<a id="chapter-input-lock"></a>

### Check the lock shortcut before you need it

Type `lock-session` in **Keybindings**. Compare the rows with `open-listener`. On a stock desktop [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638) opens the Listener. Add Ctrl or Shift to invoke [`lock-session`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L675). Look for [`Super+Ctrl+L`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L675). You may see both upper and lower case spellings of a letter. Read the modifiers in each row. The **Lock Screen** button in **Input & Power** acts immediately. Leave it alone for this exercise.

Before relying on the prompt, check your keyboard layout with ordinary text. A changed layout can move the punctuation you need. The default [`lock-passphrase`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L630) is empty, so Return alone dismisses the stock prompt. With a passphrase, Escape clears the entry and Backspace removes one character. Return or keypad Enter checks what you've typed. A mismatch clears the entry and leaves the screen locked. Read [what gets saved](#chapter-settings-save) before considering any change to this setting.

<a id="chapter-input-pointer"></a>

### Try one pointing device at a time

In a session driving the hardware, try **+10** on **Pointer Speed** and return with **-10**. Reverse the order if you start above 90. Compare a slow movement and a quick movement over the same distance. [`pointer-accel-speed`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2517) goes from -100 to 100. [`pointer-accel-profile`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2519) chooses **Adaptive** or **Flat**. For a fixed response try Flat. **Left-Handed** ([`pointer-left-handed`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2521)) requests a primary and secondary button swap. Keep in mind which physical button you'll use to undo it.

Under **Touchpad**, [`touchpad-tap-to-click`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2512) controls taps and [`touchpad-dwt`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2515) requests **Disable While Typing**. Try typing, then deliberately moving a finger, if the pad seems intermittently unresponsive. **Natural Scroll** ([`touchpad-natural-scroll`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2513)) can reverse scrolling on a supported mouse too. These choices apply across eligible devices. There's no device selector here.

### Under the hood

<a id="chapter-input-readback"></a>

#### Read the value twice

Suppose you clicked **+10** from zero and saw `+10% (0.10)` but the pointer feels identical. What has succeeded? Try this in the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638). It reads the setting and asks the current session's hardware abstraction layer (HAL) for its stored speed.

```lisp
(list (setting-value :pointer-accel-speed) (generix.hal:backend-get-pointer-accel-speed (session-backend *active-session*)))
```

With a current wlroots backend expect 10 and approximately 0.1. Even the second number can be available when there is no physical mouse.

Follow the **+10** callback in `%build-input-power-panel` in [`generix/lisp/settings.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp). It clamps the new value and calls `write-studio-setting`. The panel redraw reads the registry and calculates the decimal itself. The setter in [`generix/lisp/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp) checks the type, updates the value and writer, then calls observers. A failing observer can leave the new value in place.

In [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp), the handler for pointer speed divides by 100 and calls the backend. Try following the keyboard handlers too. Changing one repeat parameter sends the **pair**. Changing one XKB field sends **layout, variant and options**. Apply writes layout first and variant second, so even a single click can issue two requests. The first can still contain the old variant.

<a id="chapter-input-character"></a>

#### Try a letter without typing it

This Listener form takes four **keysyms**, the numbers XKB uses to identify a key's meaning after applying the layout. It doesn't generate any input events.

```lisp
(mapcar #'generix.hal:keysym-character '(#x61 #xe9 #x010003bb #xff0d))
```

Expect the characters `a`, `é` and `λ`, followed by `NIL`. The first two numbers give the character directly. The third carries a Unicode value under a marker bit. The last means Return. [`keysym-character`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/hal-abi.lisp#L610) leaves that one to the receiver.

Now imagine Return arriving with the screen locked. [`generix/lisp/session-input.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp) checks the entry and calls [`unlock-session`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L708) on success. In a text field the same key can submit a search. The editor might insert a line break. That division lets the session lock, toolkit, editor and [terminal](SESSIONS.md#chapter-terminals) share character decoding while keeping their own rules for actions and modifiers. A dead key followed by a letter is a sequence. This decoder handles one symbol at a time.

<a id="chapter-input-backend"></a>

#### What can the backend reach?

- The C mock in [`generix/c/hal_mock.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_mock.c) stores strings and numbers. A successful round trip can test the conversion. It tells you nothing about the availability of an XKB variant.
- A nested Generix usually gets virtual keyboards and pointers from the host compositor. It can assign a keymap to a keyboard it receives. The host still controls which keystrokes and gestures reach it and the physical pointer's libinput configuration. A host shortcut can swallow a chord before Generix sees it.
- A session with direct libinput access can configure physical pointers. In [`generix/c/hal_input.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_input.c), `listen_for_gestures` attaches swipe listeners to a pointer. It adds that pointer to the device policy list only when it gets a libinput handle. `apply_pointer_policy` checks individual capabilities, including the profiles the device advertises. The Lisp methods in [`generix/lisp/hal-abi.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/hal-abi.lisp) also have fallbacks for unsupported backends. A zero speed reading can itself be a fallback.

A different boundary applies to switching virtual terminals. In `on_keyboard_key`, Generix handles Ctrl+Alt with a physical function key for this purpose only when it has a wlroots session controlling the seat. In an ordinary nested window, the host can handle the combination. Using it to test a remap could take you away from the desktop.

To see why letter shortcuts can change with a layout, follow the same handler from physical keycode through XKB to the key symbol. Some combinations get special handling. With Super held, the code restores the physical arrows' directional symbols even if the keymap assigned another meaning. [Inspect the running map](#chapter-bindings-lookup) only after identifying which symbol reached it.

### System design

<a id="chapter-input-clock"></a>

#### Who owns the clock?

For an ordinary Wayland client, wlroots publishes repeat information on the keyboard. The client handles repetition. For a native Generix field, the compositor delivers repeat presses. Inspect `%dispatch-native-key-press` and `%tick-key-repeat` in [`generix/lisp/session-input.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp). The initial press must be handled and the original repeat target must still have focus. The text field method in [`generix/lisp/ui-widgets.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-widgets.lisp) allows printable ASCII and selected editing keys. Holding Return is a different test.

The initial press reads the delay. When scheduling the next repeat, the session reads the rate. Each tick can deliver at most one repeat. A late tick schedules from the current time, so a busy desktop can give you fewer characters than the requested rate suggests. Compare the Filter field with an external client's text field to isolate which clock you're observing.

<a id="chapter-input-plug"></a>

#### When does a new device get the change?

[`apply-input-settings`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2547) seeds the backend before startup. Loading saved values can subsequently trigger the same observers you exercised. In [`generix/c/hal_wlroots.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_wlroots.c) live changes wake the wlroots thread. Some pending updates can combine before that thread runs. In `on_new_input`, a newly connected keyboard gets the current keymap and repeat values. A newly connected libinput pointer gets the current device policy. Replugging can repeat the attempt. It can't give a device a missing feature.

If Settings shows your layout but the wrong letters appear, read `apply_xkb_keymap_to_keyboard`. Empty fields leave choices to XKB. If compiling a requested layout or variant fails, Generix can retry with the options alone and finally with defaults. The strings shown in Settings can still describe the failed request. Return to a known layout and default variant, test the keys, then add one change at a time.

<a id="chapter-input-swipe"></a>

#### A gesture changes the desktop

[`swipe-threshold`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L9) lives under **All Live Settings**. It ranges from 8 to 1024 and starts at 80. Predict the result of four horizontal updates of -20 each. [`session-handle-gesture-swipe`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp#L310) accumulates motion and decides at the end. Exactly 80 does nothing. A further unit to the left before the end switches to the next Activity if horizontal movement dominates.

A recognised three-finger swipe right goes to the previous Activity. Up toggles Workbench and down toggles Front Panel reveal. Equal horizontal and vertical magnitudes, cancellation and a locked desktop suppress the action. The threshold belongs to the Lisp gesture handler. If your host intercepts the gesture, lowering it inside Generix won't bring the missing events back.

[Back to contents](#contents)

---

<a id="chapter-themes"></a>

## 14 · Make a quieter desktop and put it back

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

Suppose you like the blue window frames in Indigo, find its drafting grid distracting and would happily give up the little bounce when Mission Control opens. You can keep the blue, remove the grid and stop the bounce. Now switch to Crimson. Which of those choices will follow you?

<a id="chapter-themes-quiet"></a>

### Try Indigo

Open **Settings & Keybinds** with [`Super+,`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1656) and choose **Settings**. Scroll below **Input & Power**. Leave some desktop visible beside the window. An empty Activity works too if you remember how to [get back](#chapter-windows-two-windows).

Changes here are live and normally saved. Write down the selected values of **ACTIVE-THEME**, **BACKDROP-PATTERN**, **UI-CHROME-FINISH**, **UI-MOTION-PROFILE** and **UI-SOUNDS**. If the window warns **Live changes only**, check [Settings and saves](#chapter-settings-partial) before relying on a save.

1. In [`active-theme`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/theme.lisp#L1769), click **MOTIF-INDIGO**. Look at the focused frame and the pale blue-grey controls. Scroll to [`backdrop-pattern`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/theme.lisp#L1813) and **write down Indigo’s own pattern**. A fresh Indigo says `:GRID`. A previously used Indigo can surprise you.
2. Check [`backdrop-shader`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L19). If it reads `NIL`, look for the fine grid and the tiny crosses at the centres of its squares. Choose **SOLID** in the pattern row. The crosses should disappear while the frame keeps its colour. If you have a shader selected, leave it alone for this exercise. You can follow the pattern in the row even when a shader covers it.
3. Choose **FLAT-MOTIF** for [`ui-chrome-finish`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/theme.lisp#L1845). Compare the light along a button edge with **JEWEL-HYBRID**. Flat keeps a bevel. It loses the machined finish. Leave Flat selected.
4. Turn off **Enabled** for [`ui-sounds`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/sound.lisp#L9). Choose **INSTANT** for [`ui-motion-profile`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/motion.lisp#L31). Open Mission Control with [`Super+w`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L972) and press Escape to return. Expect the cards to arrive directly at their destinations, with no new interface chimes. Audio from a separate music player continues.

Now select **MOTIF-CRIMSON**. Fresh Crimson brings back a woven background. Flat, Instant and the silence stay. Select **MOTIF-INDIGO** again. Its pattern is **still solid**.

To undo the experiment, restore **Indigo’s recorded pattern while Indigo is active**. Then choose your starting theme and check its recorded pattern. Restore your original finish, motion and sound choices. If you started on Indigo, you only have one pattern to restore. **Reset** on the pattern row always selects the setting’s declared default, `:WEAVE`, even on Indigo. See [Settings and saves](#chapter-settings-save) to check what will survive login.

<a id="chapter-themes-workbench"></a>

### The other set of controls

In Workbench press `Ctrl+,` or invoke [`open-workbench-settings`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-settings.lisp#L1033). Choose **Theme** to see **Theme, Motion & Sound**. **Indigo**, **Flat**, **Instant** and **OFF** under **Tactile UI Sounds** address the same desktop choices you tried. A change here can repaint the window next door.

There are two practical differences. **Shader Backdrop** cycles the live shader on click. **Classic (Off)** means the procedural pattern can show through. Keep using the desktop Settings row to choose the actual pattern. For a custom shader, preserve its source before experimenting and read [Shaders](WORKBENCH.md#chapter-shaders-apply).

The Workbench theme buttons also go through [`switch-theme`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/theme.lisp#L1792). With the optional Nyxt bridge loaded, that command can synchronise an already connected browser. The direct theme setting in **Settings & Keybinds** skips that extra command callback. A Linux application can otherwise keep its own colours inside a freshly repainted Generix frame.

### Under the hood

<a id="chapter-themes-inspect"></a>

#### Two names and a live object

Open the Presentation Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638). Paste this as one line and choose **Eval**. It only reads state.

```lisp
(let ((th (generix.theme:active-theme))) (list (setting-value :active-theme) (generix.theme:theme-name th) (generix.theme:theme-backdrop-pattern th) (setting-value :backdrop-pattern) (setting-value :backdrop-shader)))
```

After step two on a classic backdrop, expect `(:MOTIF-INDIGO :MOTIF-INDIGO :SOLID :SOLID NIL)`. Why ask twice?

The first entry names the requested theme. The second names the object currently used to paint. The third reads that object’s pattern. The fourth reads the pattern setting in memory. The last names a possible replacement renderer.

Follow the handler for `:active-theme` in [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp). It looks up the existing theme object, makes it active, then writes **that object’s pattern** into the pattern setting. The nested write uses `:by :config`. Seeing **by :CONFIG** on the pattern row immediately after a mouse click makes sense even if no file was read.

Now trace the opposite direction. Writing the pattern setting calls a second handler that changes the active object itself. The next trip to Indigo finds that same object. Motion and finish have no such round trip through Indigo. Each has one setting shared by the desktop.

<a id="chapter-themes-paint"></a>

#### What decides how a button looks?

In [`generix/lisp/theme.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/theme.lisp), [`theme-protocol`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/theme.lisp#L62) describes what painters can ask a theme to supply. For a Motif button, start with the chrome ramp. It offers a highlight, base, selected shade, shadow and foreground derived from one base colour. Focused decorations can use a different active ramp. The frame drawing method also returns geometry, including the content bounds and rectangles for controls. The input code needs to know where the painter put the close button.

Follow `theme-paint-bevel` to see why finish comparisons depend on the theme. On Motif the Flat branch draws a conventional bevel. SGI and Jewel share the machined drawing path there. Other code uses the Jewel choice for extra accents. Lithograph themes take an earlier branch that fills the surface and draws fine ink lines. A finish change can be real yet barely visible on a particular button.

### System design

<a id="chapter-themes-repaint"></a>

#### What has to be painted again?

The pattern setter increments a theme generation counter. The session marks the bars and native windows dirty and flags foreign decorations for repaint. On the next workspace update a changed generation invalidates UI layouts too. This fairly broad response makes sense for a theme switch that could change frame geometry. A pattern edit pays some of the same cost.

In [`generix/lisp/session-chrome.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-chrome.lisp), `%sync-backdrop` checks each display’s cached image against the theme generation, size, scale, shader identity and revision, and other state including whether the Activity is empty. A registered shader takes the shader path. With no matching program the classic painter can reuse a repeated tile. On the primary display an empty desktop can get a crest on top. Even a solid pattern can therefore have something in the middle.

The Handbook fixture in `tests/themes.lisp` renders a single 24 by 24 Indigo cell in memory and counts distinct pixel values. The grid has **three** colours, including the brighter cross and darker ruling. Solid has **one**. Restoring Grid brings back three. This isolates the theme painter from the shader, crest and display hardware. If the two pattern readings agree but changing them has no visible effect, check the fifth Listener value before debugging the tile.

<a id="chapter-themes-feedback"></a>

#### Who owns the clock and the sound?

Look at `overview-open` and `overview-close` in [`generix/lisp/overview.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/overview.lisp). Opening takes the default motion profile. Closing normally asks for a 150-millisecond Snappy transition, even if you chose Smooth. It explicitly honours Instant. Other callers can specify their own profile. In [`generix/lisp/motion.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/motion.lisp) an Instant start returns the destination immediately. At the same clock reading, a new transition with an explicit Snappy profile returns its starting point. An animated shader has its own clock.

Opening and closing also request sound cues. [`generix/lisp/sound.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/sound.lisp) checks both the user preference and the interactive desktop’s autosave flag. A standalone test can have the preference enabled and remain silent. The player runs on a worker, with room for one pending cue. Requests in quick succession can be dropped. Counting clicks by ear will miss events.

<a id="chapter-themes-reload"></a>

#### What will survive a reload?

The generated file stores **one** active name and **one** pattern. Imagine leaving Indigo solid, switching to Crimson with Weave and saving. A fresh desktop starts with stock Grid on the inactive Indigo. Your live change to Indigo existed only on that object. To start in solid Indigo, save with Indigo active and Solid selected. The exporter in [`generix/lisp/settings.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp) writes settings alphabetically, so replay selects the theme before applying the pattern.

Source reload adds another wrinkle. Repeating `define-theme` can reinitialise the same instance so an Inspector holding it stays connected. After the bundled definitions, the theme file reapplies the live pattern when the active name agrees. A full [`reload-generix`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1748) can then reapply saved choices and load plugins. Use the read-only Listener check above when all you want is a diagnosis.

If you make your own theme, check both registries. In [`generix/apps/workbench/workbench-settings.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-settings.lisp), `%theme-setting-choices` lists registered themes the current `:active-theme` type accepts. Suppose you give an existing palette a new name. `find-theme` can return an object while the name is still absent from **Classic & Custom**. The setting declares a `member` type with a fixed list of permitted names. Workbench checks the name again when you click, since the button can outlive a redefinition. The fixture gives a private preset a new name and shows why registration alone doesn't make it a saved preference.

[Back to contents](#contents)

---

<a id="chapter-live-lisp"></a>

## 15 · Which Lisp am I changing?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

[`late-binding.lisp`](../examples/late-binding.lisp)

A form works in the Listener. The same form in the Workbench editor can't find your definition. You switch the editor to LIVE, and now it works. The difference is something you can measure.

<a id="chapter-live-lisp-processes"></a>

### Find the two processes

Use code you understand. A **SANDBOX** job gets another Lisp process. It can still access files as your user. A **LIVE** job runs in the desktop process. Saving a buffer is a separate action from either kind of evaluation.

1. Press [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638), click next to the prompt and submit the form below with **Eval**. Read the `=>` line. Write down the number, which is the Linux process ID. The second item is the current Lisp package, the namespace used for reading names.
2. Press [`UNBOUND`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1411). Choose **Editor** in [Generix Super-Workbench](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L3718). Open **DRAWER** if needed, choose **Buffers**, then **New buffer**. In the empty buffer enter the same form. If the editor is in normal mode, press `i` to insert text.
3. Check that the target beside **EVAL BUFFER** reads **SANDBOX**. Click the target to switch it if necessary. Press **EVAL BUFFER** twice, waiting for each result. Expect the same worker number both times. It differs from the Listener's number.
4. Switch the editor to **LIVE**. Evaluate the same buffer again. Its number now matches the Listener. Switch back to **SANDBOX** before making another edit.

```lisp
(list (sb-posix:getpid) (package-name *package*))
```

The surprising part is the second item. The Listener uses `"GENERIX.SESSION"`. A new editor buffer without a package declaration normally gives `"COMMON-LISP-USER"`, also called `CL-USER`. **Same process, different package.** If a short function name works in only one place, check the package before reloading anything.

The **REPL** tab has its own rules. A parenthesized Lisp form there runs live in `GENERIX.SESSION`, even if you left the Editor target on SANDBOX. Other input can be a shell command. Use the Editor for the sandbox exercise.

<a id="chapter-live-lisp-recovery"></a>

### Stop and recover

In a spare Editor buffer on **SANDBOX**, try the following as the entire contents. You are deliberately asking Lisp to signal an error.

```lisp
(error "Handbook practice")
```

Open the Debugger in the drawer. Find **ABORT** with the description “Abort this evaluation.” Choose it. Replace the contents with `(+ 20 22)` and run again. You should get `42`. Aborting a stopped evaluation normally leaves the same sandbox available. **CANCEL** on a running sandbox job retires the worker, so the next evaluation starts fresh.

If you see a disconnect instead of a result, first try the arithmetic in a fresh sandbox. If that also fails, check worker startup and the source or generation it loads. Switching to LIVE would perform your experiment inside the desktop itself.

If a LIVE edit already changed something, aborting a later form won't undo it. Re-evaluate a known good definition, restore the previous setting or reopen the affected tool after repairing its constructor. If you no longer trust the state of the image, save your documents, check the startup files and start a fresh session. [Reload](#chapter-world-reload) can leave some definitions from a failed attempt in memory.

### Under the hood

<a id="chapter-live-lisp-identity"></a>

#### What crosses the process boundary?

Evaluate this in the Editor with each target. Look at the result button and try inspecting it.

```lisp
(generix.protocol:find-command 'generix.calendar:open-calendar)
```

A worker and the desktop can both describe a command called `OPEN-CALENDAR`. Only the live result is the desktop's actual command descriptor. [`remember-result`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2457) wraps the sandbox reply in a worker result with the expression and a printed value. In LIVE it keeps the returned object. A [presentation](#chapter-presentations-command) of one does different work from a presentation of the other.

Here is the path from **EVAL FORM** to that button.

1. [`workbench-evaluate`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2408) asks [`buffer-form-at-point`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/editor.lisp#L2038) for source. **EVAL BUFFER** takes the full text. [`%detect-buffer-package`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/editor.lisp#L196) scans the first 30 lines for a package declaration. The submission includes the buffer revision.
2. [`submit-evaluation`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-eval.lisp#L155) gives the job to an evaluator. An ordinary editor uses its Workbench evaluator. A Guided Tour lesson can supply another. One owner accepts only one active evaluation at a time. A sandbox worker can keep definitions between submissions to that owner.
3. SANDBOX starts or reuses a worker through [`spawn-worker`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/worker.lisp#L447). LIVE runs [`%run-live`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-eval.lisp#L81) on a thread in this image. Both use [`call-evaluation`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/worker.lisp#L239). It reads and evaluates successive forms and reports the primary value of the last form. The Listener's own [`session-eval-listener-input`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1807) reads one form from its input.
4. The Workbench polls for a changed job state. If you edited the buffer while the job ran, the revision test can keep a stale button out of the editor. Check **Output** for the logged result. The revision check doesn't retract effects that already happened.

A live evaluator thread shares objects with the desktop. For short changes that need the UI thread, trusted live code can use [`queue-desktop-command`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-eval.lisp#L248). The evaluator queues a function and the Workbench drains that queue while polling. An expired job can lose queued operations. Work already executed has to be undone separately.

<a id="chapter-live-lisp-binding"></a>

#### A live edit that misses one caller

Replace the scratch buffer with `examples/late-binding.lisp`. Guess the two days before you evaluate it. This version creates a private, uninterned symbol. It doesn't replace any desktop command.

```lisp
(let ((name (gensym "DAY-")))
  (setf (symbol-function name) (lambda () :monday))
  (let ((saved (symbol-function name)))
    (setf (symbol-function name) (lambda () :tuesday))
    (list (funcall saved) (funcall name))))
```

The result is `(:MONDAY :TUESDAY)`. The first call holds the original function object. The second looks up the symbol's current function. Redefining a function changes the lookup. It can't go back through the heap and replace every reference to the old object.

<a id="chapter-live-lisp-icon"></a>

#### What a button caches

Suppose you want to change how a button draws its icon. You find a function called `chrome-function` that looks up drawing functions. You replace it in a test. The icon stays the same. Did the reload fail?

Look at the call in `generix.ui:draw-icon`. It uses [`resolve-chrome-fn`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-core.lisp#L353), a macro. In the Listener, expand one call without touching the renderer.

```lisp
(macroexpand-1 '(generix.ui::resolve-chrome-fn :generix.icons "CANVAS-DRAW-ICON"))
```

Find `LOAD-TIME-VALUE` and `SYMBOL-FUNCTION` in the result. Each compiled call has a cell. Once the lookup succeeds the cell holds the **symbol**. Each draw still asks it for the current **function**. Redefining `canvas-draw-icon` can change an existing button on its next repaint. Editing the macro means recompiling the caller. Editing `chrome-function` won't affect this path at all.

That last mistake once hid a working renderer from its own [test](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-wave-j2.lisp). Follow `call-with-fixtures` there. It temporarily installs an icon painter that draws a tiny square of a known color. Pressing a button should move that square one pixel down and right. The bevel follows a different path through [`theme-paint-bevel`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/theme.lisp#L1859). The test restores the original functions before measuring allocations. Run experiments like this in a separate Lisp process. A change to a global function binding affects every thread in the image.

### System design

<a id="chapter-live-lisp-callers"></a>

#### Which callers will change?

[`invoke-command`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L224) asks for the descriptor, checks whether its name is currently bound as a function, and if so calls that definition. A plain `defun` can change what the next command invocation does while leaving the registered documentation untouched. If the name is unbound, dispatch falls back to the stored function. Removing the function binding alone can bring back the earlier behavior.

A button can instead hold a closure created while building a particular window. Redefining the constructor changes the next window. For an existing button, ask whether that closure calls the command by name or already holds the function you hoped to replace. The two-day example explains both outcomes. The Listener and a worker can add two more copies of the apparent same name in different packages or processes.

For changes you intend to keep, identify the next reader of the change. A config file is read at startup. A source edit has to reach a loader. A reviewed World definition goes to a journal used by a build. A result chip is evidence of a past evaluation. [Follow the edit to the next login](#chapter-world) before counting it as part of the system.

### See also

[Try a temporary setting](#chapter-settings-preview) · [Reload and Save World](#chapter-world) · [Who owns the fix?](#chapter-ownership)

[Back to contents](#contents)

---

<a id="chapter-epoch"></a>

## 16 · Which desktop will I get tomorrow?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc lilac-os@80b7f3f. This preview uses different or uncommitted sources.

You have two installed desktops. The newer one has your fixes, the older one is running, and someone has scheduled a different OS root for the next boot. What will happen if you log out and back in without rebooting?

<a id="chapter-epoch-map"></a>

### Read the four answers

![The selected desktop is local-008. The two desktop headings still read gen-007. Which change is actually scheduled?](../examples/figures/epoch-map.png)

*A sample inventory. The selected desktop is local-008. The two desktop headings still read gen-007. Which change is actually scheduled?*

Press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412), type `>open-epoch` and choose [`open-epoch`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/epoch/epoch.lisp#L227). Wait for **Reading** to finish in [Generix Epoch](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/epoch/epoch.lisp#L201). On the **Epoch map**, read the four tiles across the top before looking at the arrows. Try this example on paper.

- **Running desktop** (`PER-USER`) says `gen-007`. That's the installed build this session started from. Live edits or active Tier 2 package overlays can already have changed its behavior (flagged with an overlay or taint pill on the tile).
- **Next login** (`RE-LOGIN` or `TRIAL`) says `local-008`. This account has selected a different desktop.
- **Running OS** (`SYSTEM`) says `os-001`. That's the system root underneath this session.
- **Next boot** (`REBOOT` or `TRIAL`) says `os-002`. That choice affects the machine at reboot.

Expect `local-008` on `os-001` after a successful fresh login without a reboot. You can check both halves on the map: lane **01 Desktop lineage** (`Per-user · switches at next login`, with a `+N live pkg` shortcut whenever Tier 2 live packages are active) and lane **02 Operating system** (`Machine-wide · switches on reboot`), joined by the clickable OS link bridge between them. Clicking either desktop tile brings that build into view. Clicking either OS tile opens **OS & Btrfs**. Looking at a different build changes the Inspector while the four answers stay put.

Press **2** for **Local**, **4** for **Packages**, or **5** for **OS & Btrfs**. Select a row under **Installed desktops** and choose **View on map**. Press **?** for help and **Escape** to close it. Use **1** for the map and **R** there for a fresh local inventory. Text fields take typing first. If there's no personal desktop provider, follow the paper example. A checkout can have working development tools and no managed login choice.

<a id="chapter-epoch-packages"></a>

### Find one app among many releases

Open **4 Packages** and press **Refresh**. Each app has one row with a version count. Click its triangle or the app name to open the branch. The map's **+N live pkg** shortcut takes you straight to **Installed**. **Updates** lists apps whose active version is older than the latest compatible signed release. Epoch compares dotted numbers, so 1.10 comes after 1.2. Use **All** to inspect other version labels or packages still on the base generation.

Press `/` or `Ctrl+F` and type an app name, version or part of a description. For example, try `calendar`, then a version you saw under it. A match inside a release opens the branch and shows the matching versions. **Enter** moves from the search box to the results. Use Up and Down to select, Right to expand and Left to return to the parent or close it. Home, End and the page keys move through long lists. Escape clears a search while typing. **Clear** also resets the filter to **All**.

Compare **Active** (the account's selection) with **Session** (what loaded here) and **Latest** (the registry's choice). A **Sealed** version is already on disk. Select one to inspect it or activate an inactive copy. Return to the app row for rollback and **Revert to base**. For a signed update, choose **Review update**, check the version and digest, then **Cancel** to leave everything unchanged. See [package recovery](SYSTEM.md#chapter-packages-rollback) before removing a copy.

<a id="chapter-epoch-fork"></a>

### Draw the change before making it

Start one step earlier. Put `gen-007` in both desktop tiles. For this exercise assume it's known good, has sources and there's no trial in progress. Leave both OS tiles as drawn. Keep this a paper exercise unless you want to build a private desktop. A preview with **Cancel** is a good stopping point.

1. Select **Running desktop**. In the Inspector choose **Fork World…** and inspect the proposed base. **Open working copy** creates the private tree. If the copy exists, **Open working copy** takes you straight to it. Write down its path beside `gen-007`. Reopen buffers that referred to the installed tree.
2. In Workbench make [the F1 edit](#chapter-world-reload) and save the file. Now evaluate [the function returning 73](#chapter-world-review) in the Workbench REPL. Choose **EPOCH** there, read the package and complete definition, then **Record**. Inspect **Open journal**. On paper add two files under the fork, `lisp/protocol.lisp` and `.lilac/changes.lisp`.
3. In **Local → Working copies** choose `gen-007`. Check the path in **Save World…**. **Build saved desktop** freezes a copy for the build. After success look for a new installed child, here `local-008`. Draw it beside its parent. **All four tiles still have their starting values.**

Select the child and check **Parent**. Look closely at the **Working copy** tile to its right. The map shows the fork of `gen-007` that could produce this child. That directory may have changed again since the build. Saving it again builds a sibling. To continue from the child, select the child itself and use **Fork World…** in its Inspector. LIVE recording and Reload will follow that new base only when you run it.

<a id="chapter-epoch-trial"></a>

### Try it and keep a way back

Select the installed `local-008`. Choose **Try at next login…** and check **Running**, **Next login** and **Known good**. Press **Escape** to abandon the plan. To continue on paper, accept **Schedule trial** and change only **Next login**. You now have the opening example.

At a real switch, save your work before logging out. Log back in, check **Running desktop** and repeat the F1 probe. Once ready, the trial can confirm automatically after a stability interval. That checks whether the desktop stayed up. You still need to test your change.

- While the trial is pending, select the trial desktop and choose **Return to gen-007…** then **Select desktop** to restore the fallback choice.
- After confirmation, select the previous good desktop under **Local** and choose **Return at next login…** then **Select desktop**. Check **Next login** and start a fresh session to switch back.

Returning leaves the child and working files available. If you see a pending desktop or OS trial, resolve that first. Epoch refuses to start another desktop trial in that state. For a system boot decision see [Reading a generation](SYSTEM.md#chapter-generations).

### Under the hood

<a id="chapter-epoch-provenance"></a>

#### What can a line on the map prove?

Select an installed desktop. **Provenance** shows its recorded origin, parent and available digests. Read **Origin** even when the left tile says **Herbarium**. A desktop with no recorded parent gets that browsing shortcut even when it came from the installer.

The archive digest identifies the packaged bytes. **Verify files** checks the installed tree against its recorded tree digest. **Untracked** leaves that question open. If you see **Modified**, keep a trusted fallback and investigate before switching. **Compare with parent** requires both builds installed. It runs a bounded recursive file comparison excluding `generation.sexp`. Expect a list of differing files, possibly truncated. Inspect the fork and journal separately for the source you intend to build.

Now imagine importing a desktop from another machine that also has an `os-001`. In [model.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/epoch/model.lisp), [`restore-link`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/epoch/model.lisp#L116) compares the saved restore identity with the one recorded here. The same name with a different identity yields **Different restore identity**. Look at the lower heading in [the map](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/epoch/views.lisp). **Recorded OS base** follows a matching restore point. **Operating system** falls back to the running OS.

Even a match can show **Writable!**. Matching metadata leaves open whether bytes have changed. Save World records the reported base and restore identity when available. To decide what should travel to another machine, see [Transfer](SYSTEM.md#chapter-transfer).

<a id="chapter-epoch-package-index"></a>

#### Which version did search select?

Imagine one local version, 1.2.0, and two signed releases, 1.2.0 and 1.10.0. Predict how many rows you will see. In [`generix/apps/epoch/herbarium.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/epoch/herbarium.lisp), `index-packages` groups by app ID and pairs the local copy with its matching release. With matching builds you get one app and two children. The channel stays part of a signed release's identity. If the registry goes offline the sealed version remains available.

Follow `visible-packages` in [`generix/apps/epoch/views.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/epoch/views.lisp) from a version search to the selected row. Searching for 1.2.0 should inspect that version even if a newer one is available. The table asks for rows by index and reuses widgets as the viewport moves. In [`generix/tests/test-epoch.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-epoch.lisp), `package-browser-test` jumps to the last of 5,000 sample apps, then finds one older release. Try changing the sample version and predicting which review action appears.

<a id="chapter-epoch-stale"></a>

#### When a plan goes stale

Suppose you preview a return while the trial is running. Before you accept, the stability timer promotes the child. Your plan still describes the old fallback. In [operations.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/epoch/operations.lisp), [`choose-desktop`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/epoch/operations.lisp#L221) captures the status at preview. On acceptance a worker asks for status again. [`check-selection`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/epoch/operations.lisp#L215) compares active, trial, running, known good and running OS. If any differ, the worker stops before sending the change.

Expect **The current selection changed**. Refresh the map, inspect the newly confirmed desktop and choose the previous good desktop explicitly if you still want to return. The comparison catches a stale preview. The host still has to validate the request because state can change after that check.

### System design

<a id="chapter-epoch-history"></a>

#### Who remembers what?

Workbench and Epoch are two clients of [the running session](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/world-session.lisp). Workbench knows which evaluation finished. [`remember-result`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2457) hands the latest eligible LIVE definition to the session. **EPOCH** on a packaged Editor or REPL calls [`review-world-definition`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/world-session.lisp#L190). You can also start from **Review LIVE definition…** in the running fork. Both paths reach one pending review. Check its name, especially if you have several Workbenches open. A successful Record puts source on disk in the fork. [Load order](#chapter-world-precedence) decides which definition wins in the child.

Epoch knows which object you're inspecting. Its [`status-row`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/epoch/views.lisp#L20) shows the running desktop, active desktop, running OS and active OS snapshot. In a packaged desktop, [running](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/epoch/model.lisp#L79) reads the generation of this image. If the host sees another login for your account, look for **Host reports** under that first ID. A source checkout has no packaged ID and can show the host report instead. The map can center on a fifth ID. A host inventory read populates this view. A session job handles a write. [`poll-world-jobs`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/world-session.lisp#L55) collects the outcome and [`poll-epoch`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/epoch/operations.lisp#L180) updates open views. Closing the window during Save leaves the job running. Reopen and refresh **Local** before starting another build, since the closed view can miss the jump to the new child.

Which desktop can you confirm? The host supplies one readiness flag for the login in its report. [`confirmable-trial-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/epoch/model.lisp#L84) checks that the reported desktop matches the trial before trusting that flag. The review checks again before sending the command. [The two-login case](SYSTEM.md#chapter-next-login-button) shows how one clean status report can still describe the wrong working copy for a save.

Press **7** for **Activity**. Each of the last 100 events has a time, title and outcome. **Latest update** shows the window's current message even when an older event is selected. Copy useful error detail while it's visible. The history lives in this Lisp session. The installed desktop list and login selection live on the host.

Epoch's icons and badges are rendered directly at native physical pixel resolution in [graphics.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/epoch/graphics.lisp) (using analytic anti-aliasing over a 48×48 vector artboard with a bounded off-heap sprite cache so steady-state frames allocate 0 bytes across HiDPI scales and all bundled themes). Epoch itself ships as a Tier 2 live-updatable package via [generix-pkg-epoch.asd](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/epoch/generix-pkg-epoch.asd); [`epoch-package-self-check`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/epoch/epoch.lisp#L236) runs inside an isolated worker before hot-load, and reloading refreshes open Epoch windows in place.

After a trial’s first committed standalone frame, [`report-trial-ready`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/world-session.lisp#L73) sends the trial ID and session ID directly from the compositor. In [hostd-session.lisp](https://github.com/cl-LILAC/lilac-os/blob/b8a273beae47664e6ddb2f0274cd9609a047e819/lisp/hostd-session.lisp), the host checks the user, process, live session, deadline and trial token before starting the grace interval. Opening Epoch plays no part in starting that timer.

[Back to contents](#contents)

---

<a id="chapter-world"></a>

## 17 · What survives a reload, a build or a login?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc lilac-os@80b7f3f. This preview uses different or uncommitted sources.

Yesterday you taught the desktop to display a key as **Help**. You tested the change and chose **Save World**. This morning the key is called **F1** again. Before you edit anything, check which desktop started.

<a id="chapter-world-generation"></a>

### Find the running generation

A **generation** is an installed build you can start at login. Ask the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638) and **Eval**.

```lisp
(generix.world:generation-id)
```

- A string identifies the **running** build. Open [Generix Epoch](#chapter-epoch) with [`open-epoch`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/epoch/epoch.lisp#L227). Compare **Running desktop**, the child you saved under **Local** and **Next login**. All three can differ.
- `NIL` means you're running from a standalone checkout. Use your source tree and [Reload](#chapter-world-reload). World needs a desktop prepared by LILAC. You can still follow the exercise with the two results below.

**Save World** builds from saved files and recorded Lisp definitions. Open windows, unsaved work, the Listener's history of evaluations and running processes stay in this session. Save your documents before logging out. Your home directory, including [your settings](#chapter-settings-save), has its own lifetime.

<a id="chapter-world-reload"></a>

### Give the key a name

This exercise changes a source file. Try it in a clean working copy you control. If you only want to diagnose the symptom, run the first probe and compare the outcomes.

```lisp
(generix.protocol:format-key-chord 0 #xffbe)
```

1. On the stock build, expect `"F1"`. The first argument means no modifiers. The number is the key symbol for F1. This experiment changes its printed name. It leaves every binding alone.
2. On LILAC select **Running desktop** in Epoch. In the Inspector choose **Fork World…** then **Open working copy**, or **Open working copy** directly if one exists. Check the ID and path. Reopen any source buffers you opened before the fork. In standalone development, work in your checkout.
3. Press [`UNBOUND`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1411). In the Workbench Editor open **Buffers**, enter the full path to the fork’s `lisp/protocol.lisp` under **File path** and choose **Open file**. Find `(defun format-key-chord`. Inside the `case` change `(#xFFBE "F1")` to `(#xFFBE "Help")`. Save the buffer with `Ctrl+S`.
4. Finish any evaluations you care about. Press [`Super+Shift+R`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1748) for [`reload-generix`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1748) and wait for the completion message. Run the probe in the Listener again. You should see `"Help"`. A worker you started earlier can still have another version of the code.
5. To undo the exercise, restore the original label, save and reload again. The old label should return. If you want to keep it, leave it in the file and read on.

If you're running a packaged desktop **without a fork**, Reload still reads your startup Lisp, settings and trusted plugins. It has no edited source tree to load. If a reload reports a partial failure, correct the named file and retry. Even code earlier in the failing file can be live. A fresh login into a known-good generation drops those in-memory changes. It will read your home configuration again.

<a id="chapter-world-trial"></a>

### Keep the change

1. In Epoch finish any pending LIVE review. Save the source buffers in the working tree. Choose **Local**, the working copy for the running ID, **Save World…** and **Build saved desktop**. Wait for the new child on the map. Check its parent and note both IDs. You can stop here and keep the old login selection.
2. To try the child, select its installed desktop under **Local**. Choose **Try at next login…** and check the fallback before **Schedule trial**. Check **Next login**. Save your other work, log out and log back in. Check the running ID and repeat the key probe.
3. A stable trial confirms automatically. While a ready trial is pending you can also choose **Confirm running trial…** then **Confirm**. To return, follow [the fallback route](#chapter-epoch-trial) and log in again. The parent starts from installed code. Its fork can still contain the F1 edit.

If you use commands directly, [`world-trial`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/world-session.lisp#L175) and [`world-rollback`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/world-session.lisp#L181) ask for the same request twice within 15 seconds. Epoch uses a preview with an explicit action instead. [`open-workbench-world`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/world-session.lisp#L109) also opens Epoch.

The working copy belongs to its base generation. If you see a base or digest mismatch, compare the path in Epoch with the result of `(generix.world:working-root)` before editing. If that probe signals an error, stop and check the base and installed metadata. The [LILAC recovery guide](https://github.com/cl-LILAC/lilac-os/blob/b8a273beae47664e6ddb2f0274cd9609a047e819/docs/save-world.md) describes the corresponding terminal operations.

### Under the hood

<a id="chapter-world-loader"></a>

#### Two implementations of Reload

Start at [`%reload-desktop`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1698). A standalone image asks ASDF, the Lisp system loader, to load `:generix`. It can consult the system definitions and recompile dependencies. A packaged image has a frozen view of ASDF. During the original build [`prepare-image`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/world.lisp#L11) captured the paths and load order for source components under the Generix tree.

On a packaged desktop, [`working-root`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/world.lisp#L93) follows a discovery link at `$XDG_DATA_HOME/lilac/worlds/<running-id>/`, normally in `~/.local/share`. The actual copy can live on another volume. Generix checks ownership and compares `.lilac/base.sexp` with the installed generation and its digest when available. The interactive command sends [`plan-reload`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/world.lisp#L157) to a worker to read the files. It compares **bytes** against the last successful load, falling back to the installed copy. A same-length edit during one filesystem clock tick still counts. A changed system definition stops this plan.

On the desktop thread [`apply-reload`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/world.lisp#L170) rechecks the root and bytes, then calls `load` in the recorded order. Each file gets a `:partial` marker **before** it runs. Suppose the first form redefines a function and the second signals an error. Restoring the original bytes on disk must still cause another load. The marker makes that happen.

After the source step, Reload expires evaluation jobs, refreshes caches and extensions, reads `config.lisp` followed by `settings.lisp` and reloads trusted plugins. It requests a repaint. A new function can take effect on the next call. Removing its definition from a file leaves the old binding in memory. A changed macro can leave compiled callers using the previous expansion. Use a fresh build and trial for those cases, new dependencies or startup code.

<a id="chapter-world-review"></a>

#### Keep one LIVE definition

![A disposable desktop offers one REPL definition for review. The running generation is gen-001. Record would write the form to the fork.](../examples/figures/review.png)

*World. A disposable desktop offers one REPL definition for review. The running generation is gen-001. Record would write the form to the fork.*

The other route into a build starts in the Workbench **REPL**, or in its **Editor** with **LIVE** selected. With a working copy for the running ID, evaluate this single form in the REPL if the name is free.

```lisp
(defun world-workbench-result () 73)
```

Choose **EPOCH** in that Workbench header after the successful evaluation. It opens a review in Generix Epoch. Check the package and read the full source, including comments, for private data. **Keep transient** drops the proposal. The function you evaluated still returns 73. If you want the change in the next build, **Record** appends a package form and the definition to `.lilac/changes.lisp` in the fork. Inspect it with **Open journal**.

This is a narrow path. [`definition-candidate`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/world.lisp#L273) checks one `defun` or `defmacro` and retains the function object. A Listener evaluation, a SANDBOX job, multiple forms, a debugger stop or a rejected name can leave you without the proposal you expected. Review one change at a time. [`check-current`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/world.lisp#L317) tests function identity again. If you replaced the function, evaluate the intended definition again. An unrelated evaluation can leave an earlier proposal available.

Suppose another editor saved even a comment in the journal after you opened the review. Record compares the old text with the current file before the rename. Expect **Source changed on disk**. The other edit survives. Choose **Keep transient**, inspect the new journal and request a fresh review. Navigating away with **Back to working copy** leaves the review pending and can still block Save World.

<a id="chapter-world-precedence"></a>

#### Predict the next value

Assume the journal contains that definition returning 73. Now put a definition of the **same symbol in the same package** returning 74 in an ordinary source file in the load order. Save the file and Reload. A direct call returns **74**. Build a child, start it and call again. Assuming no later startup overrides, you get **73**.

Reload reads the changed source file. A fresh World build loads ordinary sources, then runs the journal once. The later definition wins. Search the journal for the name when a fix disappears after a successful trial. Move permanent changes into ordinary source and remove any obsolete journal override before rebuilding. A compiler that already expanded a macro may need the change earlier still.

### System design

<a id="chapter-world-handoff"></a>

#### Who builds the desktop and who selects it?

1. Epoch’s [`save-fork`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/epoch/operations.lisp#L265) and the [`save-world`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/world-session.lisp#L148) command both reject an open review and call [`check-buffers`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/world-session.lisp#L133) in [world-session.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/world-session.lisp). Both send `world save --base <id>` to `lilac-ctl`. Epoch takes the ID from the fork you selected. The direct command takes it from this Lisp image. This matters if you have [two logins on one account](SYSTEM.md#chapter-generations-route). Earlier direct commands left the choice to the host. [`poll-world-jobs`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/world-session.lisp#L55) processes its answer. An editor outside Generix can still have an unsaved copy.
2. The CLI dispatches in [world-commands.lisp](https://github.com/cl-LILAC/lilac-os/blob/b8a273beae47664e6ddb2f0274cd9609a047e819/lisp/world-commands.lisp). In [world-client.lisp](https://github.com/cl-LILAC/lilac-os/blob/b8a273beae47664e6ddb2f0274cd9609a047e819/lisp/world-client.lisp), `save-desktop-world` asks the daemon to freeze a copy. It compares the parent ID and digest with the response. This is why the working tree needs an identity beyond its pathname.
3. Running as the signed-in user, `build-world-generation` in [build.lisp](https://github.com/cl-LILAC/lilac-os/blob/b8a273beae47664e6ddb2f0274cd9609a047e819/lisp/build.lisp) builds a child archive. Find the journal load in [build-generix-core.lisp](https://github.com/cl-LILAC/lilac-os/blob/b8a273beae47664e6ddb2f0274cd9609a047e819/scripts/build-generix-core.lisp) after ASDF loads Generix. The client releases the freeze even if building fails. On success it requests installation with the archive digest and parent information.
4. [lilac-hostd](https://github.com/cl-LILAC/lilac-os/blob/b8a273beae47664e6ddb2f0274cd9609a047e819/lisp/hostd.lisp) handles installation and a **separate** selection request. Follow `%world-select` in [world-storage.lisp](https://github.com/cl-LILAC/lilac-os/blob/b8a273beae47664e6ddb2f0274cd9609a047e819/lisp/world-storage.lisp) for the per-user selection. When the trial desktop commits its first frame it reports readiness from the running process. LILAC can check the session that reported it before confirming the trial.

That gives you a way to narrow a failure. No child ID points first to the build or its reply. A child ID with the parent still selected points to the trial request. A new ID with the old behavior calls for comparing the fork, journal and startup code. The daemon writes the login choice independently of whether Epoch can display the result.

The desktop exercises use disposable generation files and a synthetic Epoch inventory. An earlier LILAC test, before the stock F1 label was added, built a parent and a child. The parent's worker printed `"0xFFBE"`, the child's printed `"F1"`, and a failed rebuild left the saved archive intact. The 73 and 74 example uses the actual reload and recording functions and reproduces the builder's load order. Selection and recovery were checked against source and isolated service tests. No trial was booted.

### See also

[Old function objects](#chapter-live-lisp-binding) · [Settings after rollback](#chapter-settings-rollback) · [Who owns the fix?](#chapter-ownership)

[Back to contents](#contents)

---

<a id="chapter-calendar"></a>

## 18 · An appointment and a daily note

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

Put a meeting on Tuesday. Open Tuesday's daily note, then add a second meeting. The agenda can show two meetings while the note still shows one. Both files have saved correctly.

<a id="chapter-calendar-agenda"></a>

### Read a day

![Leap day with one appointment. The new daily note indicator means the note has yet to be created.](../examples/figures/agenda.png)

*Calendar. Leap day with one appointment. The new daily note indicator means the note has yet to be created.*

Click the clock to open [Calendar & Agenda](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/calendar.lisp#L975) from closed. To return to an existing window use `>open-calendar` in [Meta-Run](#chapter-first-steps-commands). Clicking the clock again can close it even on another Activity. Click a square in the month. Use Left or Right for a day, Up or Down for a week, and `t` for today. Click an event to read its details. **Inspect** shows the selected [`calendar-event`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/ics.lisp#L448). Compare two occurrences of a repeating meeting. Look for the same UID with different dates. On a day with no event selected, **Inspect** shows a [`calendar-date`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-widgets.lisp#L3540) with the daily note path and whether the file exists. You can check before creating anything.

The world clocks use configured offsets in minutes. A city label alone doesn't track daylight saving changes.

### Add something to the agenda

**Using imported calendars?** Back them up before editing. The local backend understands a subset of recurrence rules. Editing one event can rewrite that event's fields. For example, the importer can display an approximate date for a meeting on the last Tuesday of every month. The local writer refuses to skip or delete that series because it cannot represent the rule. Use the originating calendar for such edits.

Choose **+ New Event** or press `c` with the grid focused. The composer starts at 09:00–10:00. Type a title. Give both times in 24-hour `HH:MM` on the same day, or clear **Start** for an all-day event. Check the selected day and the end time. The composer uses the selected day at save time and can accept an end before the start. **Cancel** or Escape discards the draft. **Save Event** writes to the local `personal.ics` file. Return in the title or notes field can save immediately. Use **Reload .ics** or `r` after changing a calendar file elsewhere.

<a id="chapter-calendar-skip"></a>

### Skip one meeting

Select a repeating event. Press `d` or Delete, or choose **Skip once**. Before confirming, check the occurrence's start date and the calendar filename. For a meeting that spans midnight, the start can be yesterday. **Delete series** is a separate action for all occurrences of that event in that calendar. For a single event the button says **Delete**.

If the selection or file changes before you confirm, reload and check the row again. An identically named event can belong to another file. Skipping one meeting won't update an existing daily note.

<a id="chapter-calendar-mirrors"></a>

### Mirror a remote calendar

You can subscribe to one or more read-only remote `.ics` feeds with [`calendar-mirrors`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/mirrors.lisp#L61). Each entry names a short identifier, an HTTP or HTTPS URL, an optional display name, an optional path to a `0600` bearer-token file, an optional CA certificate path (or [`calendar-mirror-ca-cert`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/mirrors.lisp#L64) globally), and a poll interval in seconds.

Mirrored feeds are fetched asynchronously in the background using conditional `ETag` headers and written atomically into `mirrors/<id>.ics` under your calendar directory. If the host is offline, Calendar keeps showing the last cached snapshot and notes the cached state in the status strip. Press `r` or click **Reload .ics** to reload local files and trigger a fresh mirror sync.

Mirrored events are strictly read-only. Selecting one hides the delete buttons, pressing `d` refuses cleanly, and new events created with **+ New Event** always write to local `personal.ics`. UTC timestamps (`Z`) in mirrored or imported `.ics` files convert automatically to the host's local time zone, including daylight saving offsets and cross-midnight date shifts.

<a id="chapter-calendar-note"></a>

### Open a daily note

For the two-meeting experiment choose a day marked `(new)` and use sample data. Check the note directory first if it might be synced. The note can include times, titles and locations from every calendar shown for the day. Choose **Open Daily Note** or press `n`. The first visit creates a Markdown file named for that date, with a copy of the day's agenda and a place for notes. Later visits open the existing file. New events won't replace your writing. To update an existing note, edit its agenda yourself. Reloading calendar files refreshes the Calendar window only.

### Under the hood

Before hunting through directories, ask the Listener which paths this image uses. Paste this one-line form and read the `=>` status. It computes paths without creating a file.

```lisp
(list (generix.calendar:resolve-calendar-directory) (generix.calendar:daily-note-path (generix.ui:make-calendar-date 2028 2 29)))
```

[`resolve-calendar-directory`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/ics.lisp#L150) checks the directory override, then [`calendar-directory`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/ics.lisp#L147). With neither set it takes `generix/calendars/` under `XDG_DATA_HOME`, falling back to `~/.local/share/generix/calendars/`. Daily notes have a separate override and [`calendar-daily-notes-dir`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/calendar.lisp#L192). The stock default ends in `Documents/SilverBulletAiMemory/Daily/` under your home directory.

Follow [`calendar-app-save-composer-event`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/calendar.lisp#L591). It reads the selected date and the entry fields, builds an event, asks the backend to save it, then rebuilds the agenda. For an all-day event on February 29 the stored end date is March 1, the first day outside the event. A visible row is an occurrence. [`expand-event-occurrences`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/ics.lisp#L789) can produce several of them with one identifier. For UTC timestamps, [`ics-datetime-to-local`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/ics.lisp#L190) converts to local display time while preserving the original UTC fields on the event for lossless `.ics` round-trips and `EXDATE` matching.

Mirror fetching lives in [mirrors.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/mirrors.lisp). [`sync-calendar-mirrors`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/mirrors.lisp#L308) runs bounded `curl` workers via `generix.async` with URLs, bearer tokens and `If-None-Match` headers piped over stdin (`--config -`) so credentials never appear in process arguments or presentations. Results arrive on a lock-free channel drained at 0 B idle cost by the session poller.

<a id="chapter-calendar-clocks"></a>

#### When is it tomorrow?

Compare the local clock with the small clocks in Calendar. Pick a city with a different date. Why does its row have a day marker while your agenda stays on the same day? Try the following in the Listener. The input is February 29, 2028 at 16:00 UTC. The second argument is minutes east of UTC.

```lisp
(multiple-value-list (generix.calendar::%format-time-in-offset (encode-universal-time 0 0 16 29 2 2028 0) 540))
```

At 540 minutes east, Tokyo reads `("01:00" "2028-03-01")`. Try `-480` for `("08:00" "2028-02-29")`. [`world-clocks-refresh`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/calendar.lisp#L102) caches a set of strings for the minute and compares each date with the desktop's local date to add `+1d` or `-1d`.

There is a trap in the name of a clock. [`calendar-world-clocks`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/calendar.lisp#L65) supplies labels and fixed offsets. Each [`world-clock-zone`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/calendar.lisp#L25) pairs a name with an offset. The stock **London** entry uses zero year round and **Pacific** uses −480. Neither label loads a city's daylight saving rules. Check the offset before scheduling a summer call. A change to those rows affects the display. It doesn't move the stored meeting.

### System design

There are three owners here. The window owns the selected day. Inspecting its local backend from Lisp gives a [`calendar-store`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/calendar.lisp#L316) with the calendar directory, loaded event count and read-only flag. The local implementation of [`calendar-backend-protocol`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/ics.lisp#L882) owns an event cache and reads and rewrites calendar files. [`ensure-daily-note`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/calendar.lisp#L260) writes a separate document only when the path is missing. Imagine a sync client delivers today's note as Calendar finishes writing its template. Checking for the file first would leave a gap. Calendar closes its temporary file, then tries to create the daily name as a hard link to it. If that name is already taken by a note, the existing note wins and Calendar removes its temporary name. This needs a directory on a filesystem that supports hard links.

The default opener then invokes [`edit-source`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1505). Editing the note has no route back into the event cache.

Try a prediction with two calendars. In `personal.ics` a daily meeting starts at 09:00 on February 29, 2028 and repeats once on March 1. A different calendar has a copy with the same UID. Skip **March 1**. How many copies should you see on February 29? Both. The personal file still contains its repeating event and a line like `EXDATE:20280301T090000`. The other file hasn't changed. The exception excludes a start from the original schedule. It doesn't make the schedule run an extra day.

Trace [`backend-delete-event`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/ics.lisp#L891) in [ics.lisp](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/ics.lisp). It receives a [`calendar-event`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/ics.lisp#L359) with its source file, UID, original file contents and the start of the selected occurrence. Look for `event-occurrence-start` on the class. The backend checks the source before inserting an exception in the selected event. [`backend-delete-series`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/ics.lisp#L893) removes that event block instead. Both preserve the surrounding calendar text. The old shorthand taking a UID alone only works for a unique, nonrepeating event.

In `tests/desk-calendar.lisp` we try to delete the series using the **old** March 1 row. That request fails because the exception changed its source. Fetch a fresh row for February 29 and the explicit series operation succeeds. The copy in the shared file and the original daily note survive.

### See also

[Open a specific date from Lisp](#chapter-inside-generix-owner) · [Identity and scope](#chapter-ownership-identity)

[Back to contents](#contents)

---

<a id="chapter-files"></a>

## 19 · Which file will the Browser send?

> **Needs review.** Last checked against 2026-12-22 generix@25f803f. This preview uses different or uncommitted sources.

You mark one file, then click another to read it. **Copy** takes the marked file. **Splice** takes the one you're reading. Add a second mark and **Splice** changes its mind. Here's how to tell what will happen before you send anything.

### Find a source file

Press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412), type `Browser` and choose [File & Object Browser](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/file-browser.lisp#L1093). Pick a folder under **Places & Bookmarks**. Click a directory in the tree to enter it, or select one in the center and press Return. **Up** goes to the parent. **<** retraces your visits. Try the Handbook's `tests` folder if you have the checkout.

Choose **List** and click **Size** to sort. Click the same heading again to reverse the order. **Dots ON** includes hidden names. Press `/` with the list focused and enter part of a filename in **Filter**. Matching ignores case. For nonempty Lisp sources, replace the search text with this expression.

```lisp
(and lisp-p (> size 0))
```

Press Return in **Filter** to transfer focus to a result. Click the row you want. The preview shows its size and permissions. Click **Inspect** to see the full path, UID and GID. For a directory, **Shell** opens the presentation Shell there. With a file selected it uses the Browser's current directory.

The row represents an [`fs-entry`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/fs-ops.lisp#L39). Select an [`fs-directory`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/fs-ops.lisp#L40) and try **Browse directory** in the preview. You stay in this window. Go back, select it again and click **Inspect**. The Inspector offers the same label, but its [`browse-directory`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/file-browser.lisp#L1106) opens another Browser. **Open in Shell** runs [`shell-at-directory`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/file-browser.lisp#L24) on the directory itself.

**Edit Inline** is available for a complete UTF-8 text preview up to 65,536 bytes. If you see a read-only warning, open the full document instead. An [`fs-lisp-file`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/fs-ops.lisp#L42) is a kind of [`fs-text-file`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/fs-ops.lisp#L41) with an extra action. Choose **Edit source** and [`edit-lisp-file`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/file-browser.lisp#L19) passes the path to [`edit-source`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1505). Return on a selected text file in the listing opens the editor too. Check the encoding before writing a file with invalid UTF-8. **Stay on that row until you've saved.** Choosing another file can throw away the inline editor without a prompt. If a save fails because the file changed, copy your edits into a separate scratch buffer and [save them under a new name there](WORKBENCH.md#chapter-editor) before you filter or navigate. The inline editor won't let you save to a second path. Reopen the original to compare.

When you select several entries in the same folder, look for a single expandable group in the [Object Shelf](#chapter-presentations-shelf). Open a file, inspect it or use **Copy Path** to give that file its own row. Browsing the Shelf leaves your history in place.

<a id="chapter-files-image"></a>

### Open the same image two ways

Select a PNG you [saved from Screenshot Studio](#chapter-screenshots-annotate). **Inspect** in the preview header shows the [`fs-image-file`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/fs-ops.lisp#L43). Check its path and size. Press Return on the row or choose **Pop Out** in the embedded viewer to open the file in a separate viewer. You can also pass the entry to [`view-fs-image`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/image-studio/image-viewer.lisp#L363). Try [zooming in](APPS.md#chapter-pixels-tip) and **Inspect** in the new viewer. Now you can check the dimensions and decoded pixel storage. A small PNG can occupy far more memory than its size on disk.

For [an img2img source](APPS.md#chapter-diffusion-studio-repeat), use **Send to Diffusion** on the file. Opening Studio can contact the configured renderer. Use an image and endpoint you trust.

<a id="chapter-files-game"></a>

### Check the destination before opening a cartridge

**Save your work in CHROMA Studio first.** Return on a supported game file or **CHROMA Studio** in the preview can replace the current game in an existing Studio window, even on a different Activity. There is no confirmation step. With several windows open, check [which one is active](CHROMA.md#chapter-studio-extension-active). To inspect the file without loading it, stay in the preview.

Try a prediction. You rolled the active Studio window up to its title strip before coming back to the Browser. Will opening a different game replace it behind that strip?

Follow [`open-in-gbc-studio`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/file-browser.lisp#L126) into [`open-rom-entry`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/file-browser.lisp#L97). The desktop route checks the session's native window list. With no live target there it can launch a fresh Studio. With a live but shaded target it leaves the game alone. Unshade that window first. A window that vanishes **during** the switch also cancels the load. The Activity may already have changed. Compare the [image handoff](#chapter-ownership-handoff), where selecting the source still leaves a separate render button.

### Copy a pair of files

1. Click the first file and press `m`. Check for `[*]` before its name in List view. Mark a second file the same way. The badge should read **2 marked**. A filter can hide a mark. Clear it and check both names.
2. Choose **Copy**. Enter the destination folder in the same window. The marks clear but the Browser remembers the files.
3. Choose **Paste** and check the resulting names. If `notes.txt` already exists the Browser tries `notes-copy1.txt`, then higher numbers. If a batch fails halfway, check the destination before retrying. A retry can create duplicates.

For the full path as text use **Copy Path** on the selected file. To unmark everything, click a row and press uppercase `U`. Clear marks before **Delete** unless you mean to delete the marked set. Confirmed deletion is permanent and includes the contents of selected directories.

<a id="chapter-files-splice"></a>

### Splice a path into Lisp

Open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638) and leave its input empty. In a fresh Browser window choose two files in one directory, A and B.

1. Select A and mark it with `m`. Select B without marking it. Press **Splice**. A form such as `(%obj 1)` appears in the Listener. Check the input contains only that form, then press Return in the field. The pathname ends in **B**.
2. Back in the Browser, mark B too. Press **Splice**. Evaluate the new form on its own. This time expect a list of two pathnames in the order you marked them, A then B. Sorting the listing doesn't change that order.
3. Leave both marks in place. Middle-click A's name in the list. Evaluate the new form. You get **A** alone. Finish by clearing the marks.

To reuse the pair, substitute the number from step 2 below. `mapcar` applies `file-namestring` to each pathname. You should get the two filenames without directories. The [Listener's object table](#chapter-presentations-splice) keeps the list available after the Browser's marks have gone.

```lisp
(mapcar #'file-namestring (%obj 2))
```

**Where did my pathname go?** With a live Workbench and no live Listener, a single path goes straight into the Workbench code buffer at its insertion point. Look for a readable pathname literal such as `#P"/tmp/notes.txt"`. This edits the buffer even if you were working in another window. Remove the inserted text before saving or evaluating that buffer. Open the Listener first whenever you want to avoid that edit. A batch of two or more always asks for the Listener, opening it if necessary.

### Under the hood

#### Follow the entries through a filter

In [`generix/apps/file-browser/fs-ops.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/fs-ops.lisp), [`intern-fs-entry`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/fs-ops.lisp#L61) calls `lstat`. A symlink named `plan.lisp` can therefore show up as a link even when its target is Lisp source. The Browser reuses a retained object for the same absolute path and entry class, updating its stat information. That is how a mark can follow an entry through a refresh. Replacing a file with another of the same class at the same path can also leave you looking at the same Lisp object.

[`compile-file-filter`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/fs-ops.lisp#L260) turns the query into a function of an entry and its mark. A leading parenthesis selects a small expression language. Try `(and marked-p)` to see marked entries, with **Dots ON** to include hidden ones. Reading disables reader evaluation. The Browser interprets only the fields and operations in `eval-file-expr`. An unfinished expression like `(and lisp-p` admits everything while you type. A complete expression using an unknown operation can exclude everything. Clearing the field resets both cases.

In [`generix/apps/file-browser/file-browser.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/file-browser.lisp), `filter-entries` clears a selection that disappears from the results but retains marks. Mark only A, select B and filter B out. With no selection, **Splice** does nothing. **Copy** still has A.

<a id="chapter-files-routing"></a>

#### Follow a middle click

Look for the `:around` method on `file-presentation-view`. The widget under the pointer and its parents get a chance to handle a button in [`generix/lisp/ui-core.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-core.lisp). For a middle press, button 274, the Browser checks the object at the hit position. If it's a filesystem entry, it invokes [`splice-pathname`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/file-browser.lisp#L48) on that entry and reports the event handled. That's why the ordinary desktop fallback doesn't splice the whole file object.

The toolbar and `s` take another route. Read [`splice-selected-or-marked`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/file-browser.lisp#L448) next to `action-targets`. Copy and Delete use any marks in preference to the selection. Splice tests whether the reversed list of marks has **more than one** member. Only then does it map `entry-path` over that list and pass the result to the Listener in one call. Otherwise it needs a selection and invokes the single pathname command.

That command checks the session's Workbench and Listener windows with [`native-window-live-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L251). The check in [`generix/lisp/windows.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp) includes the link from the active surface back to its window. An old window can still exist in Lisp after another window has taken its surface slot. In the Workbench case [`insert-workbench-pathname`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/file-browser.lisp#L36) prints the pathname readably, inserts the text and calls `edited`. In the Listener case [`listener-app-splice-object`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/apps.lisp#L144) stores the pathname itself.

### System design

#### Which rule belongs where?

Suppose one mark should take priority for Splice too. Change how the toolbar and `s` choose entries. You could reuse `action-targets`, send a single result through the existing pathname command and keep the list behavior for larger batches. Check what happens with one hidden mark and no selection. Leave middle-click tied to the object under the pointer. These are Browser decisions. A change to the desktop's default splice action would also affect [command buttons](#chapter-presentations-command) while missing the file widget that handled the event first.

The toolbar hint promises the Listener. One option is to request that destination explicitly. Another is to offer two named actions and identify the buffer a text insertion will modify. Test both choices with the Listener and Workbench open together, with each alone and with neither. `tests/desk-objects.lisp` exercises the existing selection rules and catches dispatch to the Workbench at its command boundary.

<a id="chapter-files-save"></a>

#### When can a preview become an editor?

Imagine a file of exactly 65,536 bytes and another with four more letters at the end. Both previews fill the available space. How could a toolbar tell them apart? [`preview-file-text`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/fs-ops.lisp#L411) reads one extra byte. It also encodes the decoded text back to UTF-8 and compares the bytes. The second return value distinguishes `:complete`, `:truncated` and `:lossy`. Only the first gets edit controls.

Try a second route. In `tests/desk-objects.lisp` a throwaway file has `TAIL` after 65,536 bytes. The test deliberately clears the read-only flag in [the view](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/editor-view.lisp) and tries `:w`. The editor reports a failed save. All 65,540 bytes survive. Why? The Browser also gave the buffer a function to call before writing. [`buffer-save`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/editor.lisp#L557) runs [`check-preview-save`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/file-browser.lisp#L586) for the toolbar, keyboard and Lisp callers alike.

Changing the selection discards the preview pane's editor. A save check runs only when something asks to save. It can't protect the text of a discarded pane. The check refuses an alternate filename and can reject an incomplete preview immediately. For a complete one it rereads the destination and compares it with the **last saved text**. A same-size edit by another process is enough to stop the save. The comparison catches changes already present when the check runs. Another writer could still race the subsequent write. Compare [the evidence Calendar needs before a deletion](#chapter-ownership-identity).

### See also

[Presentations](#chapter-presentations) · [Changing live Lisp](#chapter-live-lisp) · [Who owns the fix?](#chapter-ownership)

[Back to contents](#contents)

---

<a id="chapter-screenshots"></a>

## 20 · Capture the part that matters

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

Suppose the gap between two tiles looks too wide. To show someone what happened, include both edges and a little of the content on either side. You can leave most of the desktop out of the picture.

**A successful capture can replace the clipboard.** Put anything you need to keep somewhere safe first. For practice use two harmless windows like the ones in [Windows and Activities](#chapter-windows). Check for sensitive text, including notifications, before you release the mouse.

<a id="chapter-screenshots-region"></a>

### Take a practice shot

1. Press [`Print`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2161). Look for **SCREENSHOT REGION** and a crosshair over a dimmed, frozen desktop. Start dragging with the left button. While still holding it, press Escape. Release the button. You've cancelled before copying.
2. Open the overlay again. Drag across the gap, watching the dimensions beside the rectangle. Either direction works. Release to commit. If the crosshair returns, try a larger rectangle. Both dimensions must reach four logical pixels.
3. Look for **Copied ✓**. If you see **Copy failed · Retry**, click that message to try again or choose **Save** to keep the image. The default destination is `~/Pictures/Screenshots/`. Look for **Screenshot Saved** and the timestamped filename. If the name is taken, the new file gets a suffix such as `-1.png`.
4. After a successful copy, press Return or Escape to dismiss the controls and paste the PNG into a local image editor to verify the contents. At this point Escape leaves the copy in place.

**Switchyard** requests publication of an artifact. **Agent** saves the capture and presents it to the active agent. Leave both alone for a local capture.

<a id="chapter-screenshots-annotate"></a>

### Put an arrow on it

Make another selection. Choose **Annotate in Studio** to open [Screenshot & Capture Studio](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/image-studio/screenshot-studio.lisp#L417) with the original region. If you want to trim the shot, choose **Crop**, drag a rectangle and choose **Apply**. Then choose **Arrow** and drag on the image. Try **Undo** and redraw it.

Choose **Save PNG**. Check the path in the status line and open that file to verify the arrow. The clipboard still holds the earlier, unmarked capture. **Copy Path** puts the filename on the clipboard as text. Save again after edits before copying the path or sharing a file, since Studio can reuse an existing saved path.

In Studio, **Inspect** shows the shot's capture mode and source. **Splice** puts an object reference in the Listener. To check the saved pixels including the arrow, [reopen the PNG in the Browser](#chapter-files-image).

<a id="chapter-screenshots-direct"></a>

### Skip the drag

- [`Super+Print`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2186) runs [`screenshot-active-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2186). It crops a picture of the desktop to the focused window's rectangle. Anything covering the window can appear. **With no focused window it captures the whole output.**
- [`Shift+Print`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2196) runs [`screenshot-full-screen`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2196). It captures the focused output. If you have two displays, move focus to a window on the display you want and check the picture before sharing.

Both commands try to copy immediately. Even if you see **Clipboard copy failed**, you can click the notification within five seconds to open the image in Studio and save it. If you miss it, take another shot. Pasting after a failed copy could give you an older picture.

#### Start inside Studio

If you want to crop before copying, use [`Super+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412) and type `>capture-region`. The command [`capture-region`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/image-studio/screenshot-studio.lisp#L481) takes the whole output into Studio with Crop selected. Drag and apply the crop there. Check the bounds before saving. The Studio commands [`capture-full-screen`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/image-studio/screenshot-studio.lisp#L471) and [`capture-active-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/image-studio/screenshot-studio.lisp#L476) also start with an image on successful capture, with the same whole-output fallback for a missing focused window. To open an empty Studio use [`open-screenshot-studio`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/image-studio/screenshot-studio.lisp#L466).

### Under the hood

<a id="chapter-screenshots-pixels"></a>

#### Trace one drag

[`screenshot-overlay-open`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/screenshot-overlay.lisp#L434) takes a copy of a frame through [`capture-compositor-rgba`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/screenshot-overlay.lisp#L198). Motion updates the selection against that frozen array. The crosshair and measurements are drawn later, so they stay out of the result.

For a small example, imagine a logical area 80 by 64 backed by a 160 by 128 image. Drag backwards from `(20,15)` to `(8,9)`. The displayed rectangle starts at `(8,9)` and measures 12 by 6. [`%finalize-region-selection`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/screenshot-overlay.lisp#L802) scales it into the captured image. The first source pixel is `(16,18)` and the PNG is 24 by 12. With four bytes per pixel the first red byte comes from offset `4 × (18 × 160 + 16) = 11584`.

The [`screenshot-selection`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/screenshot-overlay.lisp#L35) holds both a [`generix-screenshot`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/image-studio/presentations.lisp#L53) and encoded PNG bytes. [`copy-png-to-clipboard`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/screenshot-overlay.lisp#L247) offers the bytes as `image/png`. [`open-selection-in-studio`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/screenshot-overlay.lisp#L314) passes along the object. [`save-screenshot-png`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/image-studio/screenshot-studio.lisp#L40) bakes annotations into a new encoding. That separation explains why the arrow shows up in the file while a paste can still give you the original.

Try two quick saves, first from the overlay and then from Studio. Both may ask for the same timestamp. [`write-screenshot-png`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/screenshot-overlay.lisp#L281) opens a new file only if the name is free. If it is taken, the writer tries the next suffix using the same encoded bytes. A Lisp caller that supplies an explicit `:path` can still replace that file.

The first result from [`copy-image-png-to-clipboard`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/screenshot-overlay.lisp#L254) is a PNG you can still save. The second tells you whether the backend accepted **all** its bytes. A short count or an error leaves the success flag off. The wlroots implementation in [hal_wlroots.c](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_wlroots.c) rejects a PNG larger than 32 MiB. An accepted PNG replaces the earlier text selection. A program that has already started a paste can finish reading the earlier selection. Follow [the slow reader experiment](#chapter-clipboard-slow) to see both results at once.

### System design

<a id="chapter-screenshots-readback"></a>

#### When is a capture trustworthy?

The window manager knows where a window lives. The capture backend has pixels from an output. Those two pieces of information must refer to the same output at the same scale.

Imagine the second monitor begins at desktop x = −800. A window starts at x = −750 and is 300 logical pixels wide. Its local left edge is 50. At twice the density you want pixels 100 through 699. Applying −750 to the primary monitor, or cropping only 300 physical pixels, would each give you the wrong image.

[`capture-active-window-direct`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/screenshot-overlay.lisp#L997) uses [`capture-window-screenshot`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/screenshot-overlay.lisp#L979) to select the window's own output. [`default-capture-rgba`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/image-studio/screenshot-studio.lisp#L12) reads that requested output. The capture path puts the pixels upright, subtracts the output origin from the window coordinates and uses [`screenshot-pixel-rect`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/screenshot-overlay.lisp#L222) to scale and clip **both edges**. The region overlay, Studio and the desktop agent tools use the same coordinate rules.

In the Generix test `tests/test-multimon.lisp`, two headless wlroots outputs have distinguishable contents. The check looks for pixels from the intended window after rotation and reflection. Checking only the title or PNG dimensions would let a picture of the wrong desktop through.

There's one further trap for automated checks. If neither the capture hook nor backend returns a complete frame, the overlay capture helper can synthesize a grid on a themed background. A valid PNG proves the encoder worked. To verify a rendering fix, check a recognizable feature in the picture, such as the two tile edges and the gap you set out to measure.

### See also

[Windows and Activities](#chapter-windows) · [Presentations](#chapter-presentations) · [File Browser](#chapter-files)

[Back to contents](#contents)

---

<a id="chapter-ownership"></a>

## 21 · Who should bring a window back?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

You're on WEB. Your appointment is in a Calendar window back on DEV. Do you want to see it beside the Listener you left there, bring it into WEB beside your browser, or close it? Each request starts with the same window.

<a id="chapter-ownership-visibility"></a>

### Find it without closing it

Try this with a Calendar that has no unfinished event. These steps assume the stock Activity order.

1. On DEV, open Calendar and the Listener. Select a conspicuous date. Count the Calendar rows in the Listener.
2. Go to WEB with [`Super+2`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1113). Use [`Super+Space`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3412) and run `>open-calendar`. **You're back on DEV.** Check your date. There should still be one Calendar row.
3. Return to WEB. In Meta-Run enter `#Calendar` and press Return on the **[WIN] Calendar & Agenda** row. Same result. Now go back to WEB and repeat the window search with `Shift+Return`. **You stay on WEB** and Calendar joins you.
4. With Calendar focused, use [`Super+Shift+!`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1143) to put it back. Try [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638). This follows the Listener back to DEV. Check your Calendar row again.

The clock has a different job. It toggles the window. Clicking it on WEB while Calendar is on DEV can close your Calendar. If you're unsure where a window went, [look it up by title](#chapter-windows-find).

### Under the hood

<a id="chapter-ownership-routes"></a>

#### Three routes to one surface

A **surface** is the window manager's entry for something it can put on screen. A native window links that entry to a Lisp application. Run [the inventory](#chapter-windows-inventory) before leaving DEV. Keep three questions separate. Does the application still own a live entry? Is that entry among the surfaces on this Activity? Which surface has focus?

An earlier version of this exercise produced a disconcerting answer. From WEB, the Calendar command returned the exact window we'd left in DEV. It even set the focused ID. The current list from [`engine-list-active-surfaces`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1289) still excluded it. The Listener shortcut and a Meta-Run window search each had their own code to switch Activities. The clock would happily close the invisible window.

Follow today's three paths with that failure in mind.

- [`open-calendar`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/calendar.lisp#L979) offers a remembered window to [`open-session-tool`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1387). The session checks [`native-window-live-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L251) and membership in its list. It launches only if necessary. Calendar can then apply a requested date to the result.
- [`open-listener`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638), [`open-inspector`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1647) and [`open-settings`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1656) offer their own cached windows to the same function. They get the same policy for crossing Activities. The session has no reason to know what a selected date is.
- A window row already has a target. [`meta-run-execute-selected`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/palette.lisp#L3129) records the receiving Activity and the display showing the popup before dismissing it. A [pull](#chapter-windows-displays) uses those two destinations and the saved surface ID. An editor buffer row has one more job after the window becomes visible. It selects the buffer.

All three paths reach [`reveal-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1334). With an explicit `:bring-to` it moves the target to that Activity and uses `:output-id` to choose the display when supplied. Otherwise it follows a visible window to its Activity. A parked window returns on the receiving display. It uses the normal Activity command so the other tools see the switch. Then it looks up the ID **again** before calling [`focus-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L583), which can also raise a floating window.

Why repeat a lookup inside one Lisp call? A switch can run other code. That code can close a window. Generix can reuse the same surface entry for a new occupant. A saved ID gives the second lookup something independent to compare against. Focus can run callbacks too. The session checks for the same target and its focused ID once more before returning success. That matters when the caller's next move could [replace a game](#chapter-files-game). [Try the inventory](#chapter-windows-inventory) again after the move. The Activity should have changed while the ID and your date survived.

<a id="chapter-ownership-handoff"></a>

#### Predict the next Activity

You left [Diffusion Studio](APPS.md#chapter-diffusion-studio-repeat) in DEV. The File Browser is now on WEB. You choose **Send to Diffusion** on a PNG. Which of those windows should move? Should the renderer start?

Check your prediction against [`generix/tests/test-diffusion-studio.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-diffusion-studio.lisp). The test uses a local mock and activates the actual button from the preview. The desktop follows Studio back to DEV. Its window gets focus. Studio chooses **img2img** and takes the filename. Neither window has to move. The render queue and gallery keep their old lengths. A test that looks only at the filename would miss the original bug. It was possible to set the right image in a hidden window.

That gives you a useful way to review the next application. The session knows how to reveal the single live window. The application knows what **Send** means. In [`generix/tests/test-studio-reveal.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-studio-reveal.lisp) you can see which part we can test in exactly the same way for [LLM Studio](APPS.md#chapter-llm-studio), [Folio via Hacker News](APPS.md#chapter-hacker-news), [Service Manager](SYSTEM.md#chapter-services) and [Epoch](SYSTEM.md#chapter-generations). The test even calls the opener while the session is unavailable. If that clears the application's cached window, the next call can create an unwanted second copy.

<a id="chapter-ownership-identity"></a>

#### Where a useful distinction disappears

Consider the request “save this file.” In [File Browser](#chapter-files-save) a complete document and the prefix of a larger one can both be exactly 65,536 bytes. [`preview-file-text`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/file-browser/fs-ops.lisp#L411) is in a position to tell them apart. [`buffer-save`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/editor.lisp#L557) is in a position to stop **every** write from that buffer. The Browser connects them by putting a check on the buffer. Removing the Edit button alone would leave a Lisp caller another way in.

Now apply the same test to [a recurring meeting](#chapter-calendar-skip). A day on screen is a poor identifier. An event can span more than one day. A UID is also insufficient. A second calendar can contain a copy. The selected row carries the source file, UID and occurrence start to [`backend-delete-event`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/ics.lisp#L891). A separate operation requests the entire series. The calendar backend can decline both if the file has changed since the selection was made.

### System design

<a id="chapter-ownership-changes"></a>

#### The smallest change with the right owner

Pick a behavior from the previous chapters and ask which layer can actually observe it. Then try to bypass the visible control. Here are five tests you can keep using while the implementation moves.

1. **Save a preview.** In `tests/desk-objects.lisp` we deliberately remove the read-only flag and issue the editor's write command. Check the four trailing bytes on disk. The caller never saw them. That's precisely why we check them.
2. **Save after a partial load.** A window gap of 12 could be a choice or the default left after [failing to read a saved 23](#chapter-settings-gap). Only [`load-user-config`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L251) saw which file failed. `tests/desk-config.lisp` changes the font, reads the original text, repairs the file and checks the first successful save through [`export-user-config`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/settings.lisp#L184).
3. **Delete an occurrence.** In `tests/desk-calendar.lisp` two files have a matching UID. Check the next day's agenda, the other file's exact contents and the result of trying the old selection a second time. Each catches a different way to lose information.
4. **Reveal a window.** In `tests/workspace.lisp` we assert object identity, visible membership, focused ID, Activity and selected date. Counting constructors would miss a hidden window. Watching the screen alone would miss an unwanted replacement. [`toggle-calendar`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/calendar/calendar.lisp#L988) still has permission to close it.
5. **Copy a picture.** In `tests/desk-windows.lisp` the fake clipboard recognizes valid PNG bytes and refuses them. [`copy-screenshot-png-to-clipboard`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/image-studio/screenshot-studio.lisp#L48) returns both the encoded data and a separate result for the offer to [`backend-clipboard-set-data`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/hal-abi.lisp#L1142). [Recognizable pixels on a second output](#chapter-screenshots-readback) test a different promise again.

<a id="chapter-ownership-method"></a>

#### Take this method to another application

Pick a verb such as **Open**, **Delete** or **Save**. Reach it through two controls. Stop at the first function they share. List the object, destination and lifetime it receives. Change one thing outside the foreground window, such as the active Activity, a second copy on disk or a redefined function. Predict the result and inspect the next owner directly.

For example, [Save World](#chapter-world-handoff) has a shared client and a daemon. Workbench sees unsaved tabs. The client can check the frozen parent against an expected digest. Only the service responsible for selection can decide which build the next session launches. Each of those checks has a different source of evidence. Compare that with three desktop tools repeating the same sequence to follow a window. That's a distinction worth making before you consolidate code.

### See also

[Trace the clock again](#chapter-inside-generix-owner) · [Find a command](#chapter-bindings-find) · [Which callers change?](#chapter-live-lisp-callers)

[Back to contents](#contents)
