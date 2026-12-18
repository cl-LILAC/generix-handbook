<!-- Generated from pages/ by make preview. Edit the chapter sources. -->

# The Generix desktop

Generix Handbook · Draft · Generix `bb92f7f` · LILAC OS `04f60be`

Start at the clock. Open a window, change how the keyboard works and follow your edit through the running Lisp image and back to disk. Each chapter begins at the controls. **Under the hood** follows the Lisp. **System design** asks where the behavior belongs.

[Download the searchable offline edition](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/handbook.html) · [Setup and verification](../CONTRIBUTING.md)

## Contents

1. [What opens when you click the clock?](#chapter-inside-generix) — Open Calendar twice. Follow a click through a Lisp image and out to the display.
2. [Find a command, a window or a way out](#chapter-first-steps) — Use Meta-Run without guessing what Return will do. Recover focus and leave safely.
3. [Read the lamps and rearrange the Front Panel](#chapter-front-panel) — Identify a warning before clicking it, move the Apps drawer and find the panel again.
4. [Move a shortcut without losing another one](#chapter-bindings) — Move a spare launcher key, undo it, and trace a keystroke to the code that handles it.
5. [What did I click?](#chapter-presentations) — Take a command off the screen, ask it for help and pass it back to Lisp.
6. [Where did my window go?](#chapter-windows) — Move an Inspector out of a split, find it again and trace who owns each rectangle.
7. [Change the desktop font and decide what sticks](#chapter-settings) — Try monospace controls, trace the last change and check what the next login will use.
8. [Which Lisp am I changing?](#chapter-live-lisp) — Compare two processes, recover a stopped evaluation and see why old code can keep running.
9. [What survives a reload, a build or a login?](#chapter-world) — Give F1 its name. Follow two edits from the running desktop to tomorrow’s login.
10. [An appointment and a daily note](#chapter-calendar) — Read a day, make an appointment and find out why the note can disagree with the agenda.
11. [Which file will the Browser send?](#chapter-files) — Find source, copy a batch and predict what Splice will put in the Listener.
12. [Capture the part that matters](#chapter-screenshots) — Freeze a frame, mark a split and check which version ends up in the PNG.
13. [Who should bring a window back?](#chapter-ownership) — Compare three ways back to Calendar. Trace the contracts that keep a refactor honest.

---

<a id="chapter-inside-generix"></a>

## 01 · What opens when you click the clock?

[`try-desktop.sh`](../examples/try-desktop.sh) · [`try-desktop.lisp`](../examples/try-desktop.lisp)

Click the clock and pick a date. Now open Calendar from the keyboard. Will you get a second window? Will it remember your date? The Listener on the left can answer both questions.

<a id="chapter-inside-generix-clock"></a>

### One window, two ways in

![The Listener at left counts two windows in DEV. Calendar at right has tomorrow selected. The clock at the bottom opened it.](../examples/figures/clock.png)

*Workspace. The Listener at left counts two windows in DEV. Calendar at right has tomorrow selected. The clock at the bottom opened it.*

Start in a Generix workspace with Calendar closed. If you have an unfinished event, finish it before trying this. Open the [Presentation Listener](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/apps.lisp#L244) with [`Super+l`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1336). **Super** is often the key with a Windows logo. Keep the Listener in view. It doubles as a list of the windows in your current workspace, called an **Activity**.

If you're reading away from Generix, use the picture. To try the controls with a fresh profile, see [Open a practice desktop](#chapter-inside-generix-practice). Its Listener starts open.

1. Left-click the clock. Find **Calendar & Agenda** in the Listener's list. Click a day other than today. In the picture the 17th is today and the 18th is selected.
2. Press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/palette.lisp#L1854). In the box type `>open-calendar`, including the `>`. Look for **Cmds** and the highlighted `open-calendar` row. Press Return.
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

On Linux with Wayland, use a Handbook checkout with Generix and cl-side2 beside it. After building the wlroots and font libraries in Generix, run this from the Handbook directory.

```sh
make try-desktop
```

The first launch compiles Lisp. The terminal prints a temporary home. In the new window you can change a key, try a font, create a calendar entry or copy the two sample files in **Documents**. Your regular settings stay put. Use the outer window's close button or [quit the inner session](#chapter-first-steps-recover). On normal exit the temporary home and everything you saved there disappear. Launch again to start fresh.

**Use sample data.** This changes the home directory for the exercise. Lisp, programs and the file browser still run as you and can reach real files outside that directory. Use your installed desktop for the [packaged World](#chapter-world) controls.

For a tour of the controls, continue to [Getting around](#chapter-first-steps). For the experiment below, open Calendar again and pick a date.

### Under the hood

<a id="chapter-inside-generix-session"></a>

#### Find your session

The prompt in a terminal, a separate SBCL process and a desktop Listener can all read Lisp. Only one naturally has your open Calendar to hand. In the Listener, try this one line.

```lisp
(list (sb-posix:getpid) (session-display-name *active-session*) (generix.world:packaged-p))
```

Read the result beside **=>**. The first value is the desktop's process ID. The second names the Wayland display that **Generix offers its own clients**. In nested mode that's a different job from the connection to the outer display. The third tells you whether LILAC prepared this image, which changes [how Reload works](#chapter-world-loader). Display mode and packaging answer different questions. A standalone session launched from a developer checkout still uses that checkout's code.

If you're reading the startup code, follow `make run-nested` in the Generix [Makefile](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/Makefile) to [run-nested.lisp](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/scripts/run-nested.lisp). The script loads the system and calls [`run-nested-session`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L2688). Compare [`run-standalone-session`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L2734). Both create a workspace, try to load your configuration and plugins, enable automatic saves and enter a loop around [`session-step-guarded`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L2593). Neither asks for a Listener at startup. Our exercise opens one.

That order matters. An empty desktop can have successfully evaluated your startup Lisp. Conversely, [`%load-user-config-safe`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L2633) can print a configuration warning and still leave you with a working panel. Check the launch log if a new shortcut is missing. You can [query the active binding](#chapter-bindings-lookup) even if the optional REPL server failed to start.

Compare `examples/try-desktop.sh` and `examples/try-desktop.lisp`. The shell keeps the outer display's absolute address before changing the runtime directory. Two sessions can both offer a socket named `wayland-0` in different directories. The Lisp calls [`make-workspace-session`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L2240) directly, asks for the Listener and skips user startup files, plugins and the TCP REPL. It enables automatic saves inside the temporary home.

Why does the loop test two things? The inner [`quit-session`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1369) can clear the running flag. Closing the window from the **outside** can instead remove the inner desktop's only display. In our first experiment the window was gone but the Lisp process kept running. This example also checks [`engine-output-ready-p`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/tier1.lisp#L838) and calls [`destroy-desktop-session`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L2346) on either exit. A session managing several monitors would need a different policy.

<a id="chapter-inside-generix-query"></a>

#### Ask the window for its date

In the Listener, click the input beside `CL-USER>`. Paste this as one line and click **Eval**. It walks the native windows of the active session, checks each application's class and returns the selected dates as strings. It never asks an external calendar program.

```lisp
(loop for w in (session-native-windows *active-session*) for app = (generix.windows:native-window-app w) when (typep app 'generix.calendar:calendar-app) collect (generix.ui:calendar-date-iso (generix.calendar:calendar-app-selected-date app)))
```

For the picture you'd get `("2026-12-18")`. Select another date and ask again. Close the window with the clock and repeat. With no other Calendar instances, the answer is `NIL`. The Listener reads these short session names in `GENERIX.SESSION` despite the prompt. [Ask a command for help](#chapter-presentations-command) uses the same evaluator to retrieve something you can click.

The form walks all of this session's native windows. `(list-windows)` calls [`list-windows`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1479), which asks the engine for surfaces in the **current** Activity, including foreign ones. Move Calendar to another Activity and those two questions give different answers.

<a id="chapter-inside-generix-trace"></a>

#### Reconstruct the first click

1. The clock widget in [bar-widgets.lisp](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/bar-widgets.lisp) recognizes button `272`, the left button. It calls [`invoke-clock-action`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/front-panel.lisp#L1348). Calendar installs a hook named [`%front-panel-clock-click`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/calendar.lisp#L923) if that hook is free. Its entire job is to invoke [`toggle-calendar`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/calendar.lisp#L909).
2. The toggle looks for a remembered live window in this session. With none, it calls [`open-calendar`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/calendar.lisp#L900). Calendar passes its remembered window to [`open-session-tool`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1123). On the first call the session uses [`launch-application`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/windows.lisp#L773) with the name `calendar`. The application registry supplies a constructor. Running it makes a [`calendar-app`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/calendar.lisp#L399) with a grid, agenda and local calendar backend.
3. [`make-native-lisp-window`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/windows.lisp#L171) wraps the application in a window. The engine registers a [`surface-entry`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/tier1.lisp#L34) with a link back to the window. The session adds the window to its list, then uses [`reveal-window`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1101) to follow the entry to its Activity and invoke [`focus-window`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L407). Calendar remembers the window the session returned.
4. On your second open, the session checks [`native-window-live-p`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/windows.lisp#L183) and membership in the current session. Both pass. It skips construction, so the grid still holds the selected date. Click the clock again and the toggle takes the other branch, invoking [`close-window`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L573).

The registration, application, window and surface entry are four different things. Only one has a selected day. Only one has the rectangle the compositor needs. That's why inspecting the entry can tell you where Calendar is without telling you what day you're looking at.

<a id="chapter-inside-generix-frame"></a>

#### Get the result onto glass

`open-calendar` has returned and no pixel has had to change yet. Follow one pass of [`session-step`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L2548) in the workspace created by [`make-workspace-session`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L2240).

- **Receive.** The session runs pollers, drains requests for evaluation and waits for activity. [`engine-drain-events`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/tier1.lisp#L2164) delivers queued events. The engine's input callback enters [`%handle-session-input`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session-input.lisp#L1176). The clock click above happened on this path.
- **Update.** The session drains the evaluation queue again, advances key repeat and motion, and synchronizes the workspace. [`session-sync-workspace`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session-chrome.lisp#L1855) handles the panel, window decorations and native contents. A dirty window needs fresh pixels. A change in placement can require a fresh scene even when its contents haven't changed.
- **Commit.** [`engine-tick`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/tier1.lisp#L2178) runs with both forced commit and a second event drain disabled. With a dirty scene and an output ready, it obtains a frame buffer for drawing instructions, calls the layout hook and commits the frame. A quiet iteration can skip that work.

The hardware abstraction layer, **HAL**, is the interface below the engine. Compare the event and draw records in [hal.h](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/c/hal.h) with the Lisp side in [hal-abi.lisp](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/hal-abi.lisp). In this installation the C backend uses wlroots for Wayland and output. These calls cross a language boundary inside the compositor process. The Wayland client in the next tile crosses a process boundary.

### System design

<a id="chapter-inside-generix-owner"></a>

#### Where would you put “open on this date”?

Suppose a note has a date in its title and you want one click to reveal that day. The front panel already knows how to find Calendar. Copying its hook would be a bug. On the second click you'd lose the window you wanted to show.

Look at the argument of [`open-calendar`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/calendar.lisp#L900). It accepts a presentation object and recognizes a calendar date. Try this in the Listener with Calendar on your current Activity.

```lisp
(invoke-command 'generix.calendar:open-calendar (generix.ui:make-calendar-date 2028 2 29))
```

You should get leap day. Repeat the form. The same window stays open. The caller supplied a date, the opener decided which instance to use, and [`calendar-app-select-date`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/calendar.lisp#L527) let the grid notify the agenda. A note reader can use that operation without knowing which widget displays February. [Calendar](#chapter-calendar) follows an event through to disk.

A date belongs to Calendar. Following a window to its Activity is a service the session offers every tool. [Compare three openers](#chapter-ownership-visibility) and predict which one can move that window to you.

### See also

[Getting around](#chapter-first-steps) · [Windows and Activities](#chapter-windows) · [Changing live Lisp](#chapter-live-lisp) · [Who owns the fix?](#chapter-ownership)

[Back to contents](#contents)

---

<a id="chapter-first-steps"></a>

## 02 · Find a command, a window or a way out

Remember one shortcut, [`Super+Space`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/palette.lisp#L1854), and two characters, `>` and `#`. The first asks what you can do. The second asks where your work went.

This chapter starts in a running Generix workspace. If you're trying Generix inside another Wayland desktop, click inside its window first. The outer desktop may intercept Super. Try holding Alt and pressing `x` inside Generix. That's another stock binding for the same launcher. The offline book shows default keys. The native reader looks up highlighted shortcuts in your [live keymap](#chapter-bindings). Use **Reload** after a key change.

<a id="chapter-first-steps-commands"></a>

### Run a named command

![The > prefix selected Cmds. Return will run open-calendar. The Listener underneath lists the floating dialog as a third window.](../examples/figures/launcher.png)

*Meta-Run. The > prefix selected Cmds. Return will run open-calendar. The Listener underneath lists the floating dialog as a third window.*

Press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/palette.lisp#L1854). Type `>open-calendar`. You should see the **Cmds** tab light up and a row marked `[CMD]`. Check the name, then press Return. Try once more and press Escape before Return. The dialog goes away without running the row.

**Use Cmds while exploring.** In **All** or **Apps**, Return can run what you typed through a shell if there's no matching row. A program name followed by arguments can do that too. Shift with Return can force it. Don't paste unfamiliar text there to see what it means. With `>` and no matching command, Return leaves the search open. A fuzzy match can still run, so check the highlighted name.

<a id="chapter-first-steps-handbook"></a>

### Find an answer inside Generix

![Handbook lists three keys for the plain command. Settings includes a fourth row, Super+r. Its extra argument selects the Apps tab.](../examples/figures/native.png)

*Handbook and Settings. Handbook lists three keys for the plain command. Settings includes a fourth row, Super+r. Its extra argument selects the Apps tab.*

In Meta-Run type `>open-handbook` and press Return. You can also choose **Applications → Handbook** in the desktop menu. Look for **Desktop** and **CHROMA Studio** in **Contents**. The first chapter should start with the clock. If you see only quick guides, put the `generix-handbook` checkout beside `generix` and choose **Reload**. A packaged desktop can include the edition when it's built.

1. Press `Ctrl+f`. Type `open-meta-run` and choose **Keys**. Select the command without an argument. Compare the live keys with the published default. **Find in Settings** filters the global map without assigning a key. Try [moving the spare](#chapter-bindings-move) in a practice desktop.
2. Back in Handbook, use **Find** to search both volumes, including deeper sections. Follow a result. **User** shows the task. **Lisp hacker** adds implementation and experiments. **System designer** adds the reasoning behind the boundaries. A link can reveal a deeper section automatically.
3. Use `Alt+Left` to go back to your previous position. Try `Alt+Right` to return. A figure opens in Image Viewer. **Copy example** puts the original text on the clipboard. Review a form before running it.

If you're already in Workbench, choose **Docs → Handbook**. It has its own place in the book. **Quick guides** opens the six built-in chapters. **Examiner** browses the registries of the running desktop.

<a id="chapter-first-steps-find"></a>

### Find an existing window

Open Calendar in the first Activity, normally DEV. Switch to the second Activity with [`Super+2`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L883). Press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/palette.lisp#L1854) and type `#Calendar`. Find the `[WIN]` row for **Calendar & Agenda** and check its Activity.

- **Return** takes you to the window, changing Activity if needed. Use this when you want the other windows you left beside it.
- **Shift with Return** brings the window here. That changes its placement. If you moved it by mistake, see [how to send a window back](#chapter-windows-two-windows).

A row marked `[WIN]` can also be a buffer in the Lisp editor. Selecting one both finds the editor and selects that buffer. If you remember the shape of a window better than its name, try [`Super+w`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L745) for an overview. Escape backs out.

<a id="chapter-first-steps-categories"></a>

### Read the tabs

Tab advances through the categories. Hold Shift with Tab to go back. Up and Down walk matches, wrapping at the ends. Page Up and Page Down move eight rows. Each prefix below selects a category even when you open Meta-Run on **All**.

- `!` **Apps** includes native applications, desktop launchers and programs on the executable search path. Try `!calendar` and look at the detail on the row for **Calendar & Agenda**.
- `>` **Cmds** lists named Generix operations. Try `>open-`. Some commands expect an object. [The Listener and Inspector](#chapter-presentations-command) can tell you which kind.
- `#` **Wins** searches windows and editor buffers across Activities.
- `@` **Files** searches a bounded collection of home and project files. A missing match is a reason to look in [File Browser](#chapter-files).
- `%` **Nyxt** uses cached browser information. It can be empty.
- `?` **Docs** includes documentation, protocols, settings and keymaps. Try `?global-wm`. For editing shortcuts go directly to [`Super+,`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1354).

A useful distinction when learning your way around is that `F1` inside the [Workbench editor](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/workbench/workbench-ide.lisp) can show its own editing shortcuts. Meta-Run's **Docs** is a desktop search. This Handbook is a separate book. Opening one doesn't search the others.

<a id="chapter-first-steps-recover"></a>

### Get back to work

- **The keyboard seems to be going nowhere.** Look for a floating Meta-Run box first. Press Escape on its own. Then click the window you want and try [`Super+j`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L931) to see focus move. A nested desktop only gets the keys the host passes through.
- **I want to close this one thing.** Save your work, check the focused title and press [`Super+q`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L573). Generix asks a foreign client to close. A native app can disappear immediately. Don't count on a save dialog.
- **I see an exit confirmation.** Plain Escape cancels it. Return confirms exit. Holding Super with Escape also confirms, even if you've rebound the ordinary quit command. Save your work before using [`Super+Esc`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1369) to leave the entire desktop.

### Under the hood

<a id="chapter-first-steps-rows"></a>

#### Why similar rows behave differently

The prefix is part of the query. [`meta-run-parse-query`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/palette.lisp#L1021) trims leading spaces, looks up the first character and returns the category and remaining text. Submit this one form in the Listener. Wrapping the call in `multiple-value-list` makes the second return value visible too.

```lisp
(multiple-value-list (generix.palette:meta-run-parse-query "  #Calendar "))
```

Expect `(:WINS "Calendar")`. Change `#` to `>` and you get `:CMDS`. Change it to `!` and you get `:APPS`. With no prefix it's `:ALL`.

On opening, [`meta-run-open-with-prefix`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/palette.lisp#L1796) samples context before the chooser becomes the focused window. It prefers a hovered panel object and falls back to a focused surface. [`meta-run-refresh-candidates`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/palette.lisp#L1638) gathers rows from several sources. Two searches can rank a command differently because a different object was under the pointer.

Look at the action on the chosen row in [`meta-run-execute-selected`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/palette.lisp#L1709). A command row captures a command name and invokes it with `NIL`. A window row resolves a target, remembers the receiving Activity before dismissing the dialog, then follows or moves the window. An unmatched runnable query takes a third path to [`%spawn-raw-command`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/palette.lisp#L714), which supplies the text to `/bin/sh -c`. The category and kind of row decide what Return means.

<a id="chapter-first-steps-jump"></a>

#### Jump to a heading from Lisp

Try this in the Listener. The heading lives below the user instructions. Which reading depth opens?

```lisp
(generix.handbook:open-handbook "bindings#lookup")
```

[`open-handbook`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/handbook/handbook.lisp#L565) follows the existing reader, selects **Keyboard shortcuts** and exposes at least the Lisp hacker section. Pass a setting descriptor instead, for instance `(generix.handbook:open-handbook (find-setting :window-gap))`, to search the book for an object. The same operation backs **Find in Handbook** in the Inspector for commands, settings and applications.

The reader asks [`handbook-path`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/handbook/edition.lisp#L16) for its local edition. If you're comparing versions, evaluate `(generix.handbook:handbook-path)` and compare the footer with your checkout. The edition contains a snapshot of command help and default keys. The highlighted shortcuts in native prose use the running global map when the page opens. Leave a shortcut open and choose **Reload** to compare it again after a change. **Needs review** means the preview was built from different sources than the last check or the chapter has no recorded check. A reviewed chapter can still differ from code you redefined in memory.

#### Why my shortcut stopped working

The floating dialog is a native window with special input handling. [`%dispatch-workspace-input`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session-input.lisp#L725) checks for it before ordinary desktop dispatch. Escape dismisses it. A small set of global actions, including the Meta-Run toggle, quit and media controls, can still get through. Most other keys go straight to the chooser. Rebinding a key in the global map won't make it override that decision.

### System design

<a id="chapter-first-steps-launch"></a>

#### Who decides how an application starts?

Compare `!calendar` and `>open-calendar` when a Calendar is already open. Selecting the native app and selecting the command can reach the same code. Trace [`native-launch-item`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/palette.lisp#L426). It constructs an opener name from the application name or consults an exception list. It searches registered commands by symbol name. Only when it fails to find one does the action fall back to constructing a new window itself.

That convention makes the common case pleasant and an extension easy to get wrong. An application named `example` with a separate `show-example` command can acquire a second window from the Apps tab even though the command carefully reuses the first one. A command found by name can also expect an argument the palette won't supply.

For a new tool, exercise the native app row, the command row and a second invocation from another Activity. Compare both the number of live windows and which one you can see. [The same test on the stock desktop](#chapter-ownership-visibility) exposes a difference between Calendar and the Listener.

<a id="chapter-first-steps-reader"></a>

#### Where should Handbook look up a key?

Look at [edition.lisp](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/handbook/edition.lisp) and [handbook.lisp](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/handbook/handbook.lisp). The first reads the same data as the offline reader and knows how to ask the live keymap for bindings. The second builds the panel and links it to the rest of the desktop. The standalone command and [`open-workbench-handbook`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/workbench/workbench.lisp#L1951) each host that panel. They can remember different chapters without implementing search twice.

A command name alone would give you the wrong answer for `open-meta-run`. The row with `"!"` opens the Apps filter. The ordinary row opens All. The lookup groups chords by command **and argument**. Settings owns the actual rebind. This also explains why the offline book can describe the stock shortcut accurately and still disagree with your machine.

### See also

[Keyboard shortcuts](#chapter-bindings) · [Find a missing window](#chapter-windows-find) · [Recover a Lisp edit](#chapter-live-lisp-recovery)

[Back to contents](#contents)

---

<a id="chapter-front-panel"></a>

## 03 · Read the lamps and rearrange the Front Panel

Two lights can turn red on the Front Panel. One sits under **λ**. The other belongs to **HOOK GUARD**. Which one tells you the window layout code failed? And why would you want to read the error before clicking it?

<a id="chapter-front-panel-lamps"></a>

### Read first

Find the Front Panel at the bottom of the desktop. If it's hidden, move the pointer to the bottom edge of the display that carries the panel, or hold Super. Wait for the panel to slide fully into view.

- **λ** opens the desktop menu. Its light summarizes agent activity. Red means an agent is blocked, amber means one is working and green means idle. A brief gold pulse can indicate an evaluation while idle.
- **Apps** opens a drawer of tools. Click **Apps** again to close it. The nearby Activity buttons switch workspaces. See [Windows and Activities](#chapter-windows).
- **CPU**, **MEM**, **GPU** and **DSK** belong to **Host Activity**. DSK is the percentage of space used on the root filesystem. A dash pair means there's no value for that sample. Where process names fit, right-click this widget to change the ranking from CPU to memory. Right-click again to return.
- **HOOK OK** or **HOOK GUARD** reports on the function that draws the desktop layout. When healthy, a left click inspects the hook. **If it reads FAULT!, leave the lamp alone.** Open the Inspector with [`Super+i`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1345) and record the error and fault count first. Clicking the tripped lamp runs [`reset-layout-hook`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1029).

For more clues, hover over the CPU and memory figures and look for **Host activity** and **Sort by CPU / RAM** in the help strip under the controls. The compact Lithograph panel hides this strip by default. Its setting is [`litho-show-wholine`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/settings.lisp#L13). The letters **L**, **M** and **R** describe the mouse buttons. Some older instruments offer only generic hints.

<a id="chapter-front-panel-customize"></a>

### Move Apps one place

![Find Apps Drawer between Workbench and Activities. Compare those rows with the buttons at bottom left.](../examples/figures/panel.png)

*Bar Customizer. Find Apps Drawer between Workbench and Activities. Compare those rows with the buttons at bottom left.*

The panel changes as soon as you click a control in the Customizer. Interactive changes to settings can also replace the generated `settings.lisp` immediately. If you have hand edits there or startup reported a configuration error, [back it up first](#chapter-settings-partial). To look around without changing the layout, stop after step 2.

1. Click the narrow textured handle at the **right** end of the panel. You can also open [`Super+Space`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/palette.lisp#L1854), type `>open-bar-customizer` and press Return.
2. In [Bar Customizer](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/front-panel.lisp#L1051), find **Front Panel** and the **Apps Drawer [Inspect]** row. **ON** means it's included. The name marked **[Inspect]** opens the inspector for the widget. For now, note which buttons flank **Apps** on the desktop. In the stock layout they're Workbench and the Activity buttons.
3. Click **Right** on that row. Look at the panel itself. The whole group of Activity buttons should now come before **Apps**.
4. Find the row again and click **Left**. This restores the visible order. Closing the Customizer alone would leave the move in place.

Use **Show** to hide or restore an item. A restored Apps drawer goes at the end, so use **Left** to put it back where you want it. If the panel gets crowded, labels can be clipped even for rows marked **ON**. The **Top Strip** section arranges a separate bar. To display it, choose `FRONT-PANEL+TOP-STRIP` for [`chrome-mode`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/theme.lisp#L1405) in Settings.

<a id="chapter-front-panel-reveal"></a>

### Get the panel back

Open [`Super+,`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1354) and choose **Settings**. Find [`front-panel-auto-hide`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/settings.lisp#L7) and read the **Enabled** checkbox. When checked, tiles can use the space under the panel. Revealing the panel overlays them. Turn it off to reserve room at the bottom.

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

The first gives the requested order. The second gives the IDs that actually resolved for this bar. A stock request starts with `:MENU-BUTTON :WORKBENCH :APPS-DRAWER :ACTIVITIES` and ends with `:LEGACY-ITEMS`. At that marker [`resolve-items`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/bar-widgets.lisp#L193) expands the enabled instruments and widget trees from [`generix/lisp/front-panel.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/front-panel.lisp). For instance, the older `:CLOCK-DISPLAY` leads to the shared widget `:CLOCK`. Missing definitions and widgets restricted to the other bar can drop out.

Notice how **Hook Breaker** comes before **Apps Drawer** in the picture even though the lamp is farther right on the panel. [`customizer-zone-rows`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session-chrome.lisp#L112) lists the remaining legacy group first. Its arrows rearrange that group through [`move-bar-item`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/front-panel.lisp#L570) and [`bar-layout`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/front-panel.lisp#L550). Explicit placements go through [`move-bar-widget`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/bar-widgets.lisp#L255) and [`front-panel-widgets`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/bar-widgets.lisp#L128) or [`top-bar-widgets`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/bar-widgets.lisp#L130). After moving Apps back, compare the two forms again. [`save-order`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/bar-widgets.lisp#L223) can spell out previously implicit IDs and keep the expansion marker for future additions. The screen can look identical while the stored order has changed.

<a id="chapter-front-panel-fault"></a>

#### Read a fault without resetting it

```lisp
(let ((h (engine-layout-hook (session-engine *active-session*)))) (list (guarded-hook-tripped-p h) (guarded-hook-fault-count h) (guarded-hook-last-condition-message h)))
```

A fresh hook gives `(NIL 0 "")`. A guarded call that signals a serious condition can finish by running a saved implementation. [`invoke-guarded-hook-2`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/isolation.lisp#L104) records the fault along that recovery path. [`reset-guarded-hook`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/isolation.lisp#L49) clears the message and tripped flag and reinstates the last good function. The count survives. A green lamp with one fault is consistent. Resetting also leaves any faulty source edit on disk.

### System design

<a id="chapter-front-panel-sample"></a>

#### Why sorting feels immediate

Look for `host-widget` in [`generix/lisp/bar-widgets.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/bar-widgets.lisp). It keeps a snapshot, a sort key and formatted rows. In an ordinary interactive session its poll method can request a background sample about every two seconds. A pending request keeps it from starting another. A changed reply updates the snapshot and calls [`format-host`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/bar-widgets.lisp#L535).

A right click flips the sort key and formats the same snapshot again. The new ranking can appear before the next sample. You might see the same names twice if the same processes lead both lists.

For a new meter, follow [`bar-widget-protocol`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/bar-widgets.lisp#L17). Collect expensive data away from the paint method. Keep the last useful result on the widget, report changes from the poll method and describe the buttons in the mouse hints. Then [`paint-items`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/bar-widgets.lisp#L1188) can concentrate on fitting those results into the available width. That's where to look when a value exists in the Inspector but the panel has room for only half its label.

### See also

[Getting around](#chapter-first-steps) · [Presentations](#chapter-presentations) · [Settings and saves](#chapter-settings) · [Windows and Activities](#chapter-windows)

[Back to contents](#contents)

---

<a id="chapter-bindings"></a>

## 04 · Move a shortcut without losing another one

<a id="chapter-bindings-find"></a>

### Find the right row

![Four rows for open-meta-run. Only the bottom one passes a prefix.](../examples/figures/shortcuts.png)

*Keybindings. Four rows for open-meta-run. Only the bottom one passes a prefix.*

Press [`Super+,`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1354) for **Settings & Keybinds**. Choose **Keybindings** and **GLOBAL-WM**. Type `open-meta-run` into **Filter**. If you only remember a key, try typing its displayed name instead. The filter searches combinations, command names and help text.

Several keys open Meta-Run. On the stock desktop you can keep [`Super+Space`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/palette.lisp#L1854) handy while moving the spare `Super+p`. Look closely at the row for `Super+r`. Its command is also [`open-meta-run`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/palette.lisp#L1854), but it carries the argument `"!"`. That opens the launcher on Apps. Moving that row would take the argument with it.

A single rebind can rewrite the generated `settings.lisp` alongside your startup `config.lisp`. Back up any hand edits in the generated file before experimenting. If you saw a configuration error, [protect the skipped settings](#chapter-settings-partial) first. See [Settings and saves](#chapter-settings-save) for the location and load order.

<a id="chapter-bindings-move"></a>

### Move the spare and put it back

1. Confirm that `Super+p` opens the ordinary launcher and **Escape** closes it. Return to **Keybindings**. If your map differs, keep your existing assignments and use the inspection steps below.
2. Press **Escape** in the filter to clear it. Search for `Super+Ctrl+p`. **Stop if the destination is occupied.** Rebind replaces the destination immediately, without a conflict dialog. Moving back would leave that other command stranded. For a customized map, also check for catch-all bindings in the Listener below.
3. Clear the filter and search for `open-meta-run` again. Click **Rebind** beside `Super+p`. While the prompt is visible you can cancel with **Escape**. Otherwise hold Super and Ctrl and tap P once, with Caps Lock off. Release all three.
4. Look for `Super+Ctrl+p` in the same filtered list. Press it again to open Meta-Run. The first press taught Settings the key. The second ran the command.
5. To undo, close Meta-Run, check that `Super+p` is still free, then **Rebind** the new row to the old combination. Verify it opens the launcher again. **Unbind** deletes a row. It won't recover an earlier assignment.

If two shortcuts both matter, move one to a known free combination first. To swap A and B, move A to the spare, B to A, then the spare to B. Write down both commands and their arguments before starting. Each move can save independently.

<a id="chapter-bindings-stock"></a>

### Look up a default

<details>
<summary>Show 94 stock combinations, grouped by command and argument</summary>

| Command and argument | Default keys |
| --- | --- |
| [`brightness-down`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L776) | `0x1008FF03` |
| [`brightness-up`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L772) | `0x1008FF02` |
| [`bsp-equalize`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L734) | `Super+=` |
| [`bsp-flip-parent-split`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L688) | `Super+Alt+x` |
| [`bsp-flip-split`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L676) | `Super+x` |
| [`bsp-resize-split-grow`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L716) | `Super+]` |
| [`bsp-resize-split-shrink`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L725) | `Super+[` |
| [`bsp-rotate-tree`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L705) | `Super+Alt+r` |
| [`bsp-rotate-window`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L654) | `Super+Shift+Tab` · `Super+Shift+0xFE20` |
| [`bsp-toggle-split-axis`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L694) | `Super+v` |
| [`close-window`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L573) | `Super+q` |
| [`focus-next-window`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L931) | `Super+j` |
| [`focus-prev-window`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L943) | `Super+k` |
| [`lock-session`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L496) | `Super+Ctrl+L` · `Super+Ctrl+l` · `Super+Shift+L` · `Super+Shift+l` |
| [`media-next`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L484) | `XF86AudioNext` |
| [`media-pause`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L472) | `XF86AudioPause` |
| [`media-play-pause`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L466) | `XF86AudioPlay` |
| [`media-prev`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L490) | `XF86AudioPrev` |
| [`media-stop`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L478) | `XF86AudioStop` |
| [`move-focused-to-activity 1`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L910) | `Super+Shift+!` · `Super+Shift+1` |
| [`move-focused-to-activity 2`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L910) | `Super+Shift+2` · `Super+Shift+@` |
| [`move-focused-to-activity 3`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L910) | `Super+Shift+#` · `Super+Shift+3` |
| [`move-focused-to-activity 4`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L910) | `Super+Shift+$` · `Super+Shift+4` |
| [`move-window-down`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1017) | `Super+Shift+Down` · `Super+Alt+j` |
| [`move-window-left`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1005) | `Super+Shift+Left` · `Super+Alt+h` |
| [`move-window-right`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1009) | `Super+Shift+Right` · `Super+Alt+l` |
| [`move-window-up`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1013) | `Super+Shift+Up` · `Super+Alt+k` |
| [`open-inspector`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1345) | `Super+i` |
| [`open-listener`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1336) | `Super+l` |
| [`open-meta-run`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/palette.lisp#L1854) | `Super+Space` · `Alt+x` · `Super+p` |
| [`open-meta-run "!"`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/palette.lisp#L1854) | `Super+r` |
| [`open-settings`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1354) | `Super+,` |
| [`open-shell`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1241) | `Super+t` |
| [`open-side2-mission-control`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1173) | `Super+a` |
| [`open-workbench`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1147) | `Super+e` |
| [`open-workbench-docs`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/workbench/workbench.lisp#L1990) | `Super+d` |
| [`promote-master`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L955) | `Super+Shift+Return` |
| [`quit-session`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1369) | `Super+Esc` · `Super+Shift+Esc` |
| [`reload-generix`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1441) | `Super+Shift+R` · `Super+Shift+r` |
| [`screenshot-active-window`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1693) | `Super+Print` |
| [`screenshot-full-screen`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1703) | `Shift+Print` |
| [`screenshot-region-overlay`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1668) | `Print` · `Super+Shift+S` · `Super+Shift+s` |
| [`snap-window :bottom-left`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L980) | `Super+Ctrl+Left` · `Super+n` |
| [`snap-window :bottom-right`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L980) | `Super+.` · `Super+Ctrl+Right` |
| [`snap-window :center`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L980) | `Super+Down` |
| [`snap-window :left`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L980) | `Super+Left` |
| [`snap-window :maximize`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L980) | `Super+Up` |
| [`snap-window :right`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L980) | `Super+Right` |
| [`snap-window :top-left`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L980) | `Super+u` |
| [`snap-window :top-right`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L980) | `Super+o` |
| [`spawn-terminal`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1363) | `Super+Return` |
| [`switch-activity 1`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L883) | `Super+1` |
| [`switch-activity 2`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L883) | `Super+2` |
| [`switch-activity 3`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L883) | `Super+3` |
| [`switch-activity 4`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L883) | `Super+4` |
| [`switch-layout-mode :bsp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L608) | `Super+b` |
| [`switch-layout-mode :cycle`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L608) | `Super+Tab` |
| [`switch-layout-mode :toggle-floating-layout`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L608) | `Super+Shift+F` · `Super+Shift+f` |
| [`switch-layout-mode :toggle-monocle`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L608) | `Super+m` |
| [`toggle-floating`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L964) | `Super+Shift+Space` |
| [`toggle-fullscreen`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L421) | `Super+f` |
| [`toggle-inspection-mode`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1053) | `Super+?` · `Super+/` · `Super+Shift+/` · `Super+Shift+?` |
| [`toggle-mission-control`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L745) | `Super+w` |
| [`toggle-shade-window`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1720) | `Super+s` |
| [`toggle-super-workbench`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/workbench/workbench.lisp#L2483) | `` Super+` `` |
| [`toggle-xray-mode`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1066) | `Super+Shift+X` · `Super+Shift+x` |
| [`volume-down`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L442) | `XF86AudioLowerVolume` |
| [`volume-mute`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L457) | `XF86AudioMute` |
| [`volume-up`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L433) | `XF86AudioRaiseVolume` |

</details>

These are the registered commands with stock global bindings in this edition. A row can list several keys for the same command and argument. Some keys have two spellings because pressing Shift can change the key symbol. Search for `open-meta-run` and compare the two rows. Only one passes `"!"`.

To check a customized desktop use the Keybindings panel or the Listener below. An empty search result here leaves local changes, application bindings and catch-all rules to check.

### Under the hood

<a id="chapter-bindings-lookup"></a>

#### Ask the running map

Open the Presentation Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1336). Paste each form as one line and click **Eval**. The input field stops at the first line break. Read the **=>** status line at the bottom. The history can show a clickable `NIL` from inside a result instead of the full list. These queries only read the desktop map. Start with the original shortcut.

```lisp
(multiple-value-list (lookup-key :global-wm #x40 #x70))
```

Expect `(OPEN-META-RUN NIL T)` before the move. The three results are the command symbol, its argument and a flag saying a binding was found. Here the middle `NIL` is a perfectly good argument. The last value tells you whether the key is free.

Check the proposed destination in both letter cases.

```lisp
(loop for k in '(#x70 #x50) collect (multiple-value-list (lookup-key :global-wm #x44 k)))
```

Two `(NIL NIL NIL)` triples mean neither spelling has a match in this map. Super contributes `#x40`, Ctrl adds `#x04`, and `#x70` and `#x50` are the key symbols for lowercase and uppercase P. [`lookup-key`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/protocol.lisp#L477) tries the exact modifiers, then an entry accepting `:any` modifiers. That second kind can be hard to spot in a search for a specific combination. The desktop also retries an unmatched uppercase letter in lowercase.

<a id="chapter-bindings-restore"></a>

#### Restore a missing row

If you unbound the stock spare by mistake, there is no row left to select. This Listener form adds it back if both cases are free. It leaves any other launcher shortcuts in place.

```lisp
(if (some (lambda (k) (nth-value 2 (lookup-key :global-wm #x40 k))) '(#x70 #x50)) :busy (progn (bind-key :global-wm #x40 #x70 'generix.palette:open-meta-run nil) :restored))
```

If you get `:BUSY`, inspect the map again. After `:RESTORED`, verify the key and click **Export config** to persist the repair. Calling [`bind-key`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/protocol.lisp#L394) or [`unbind-key`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/protocol.lisp#L416) directly changes memory. The Settings buttons also request a save. Even a direct edit can reach disk on the next unrelated export.

### System design

<a id="chapter-bindings-route"></a>

#### Who gets the key?

Trace a press in [`generix/lisp/session-input.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session-input.lisp). In an ordinary workspace, the focused Settings capture prompt can take the press before global dispatch. That explains how you can record an already bound shortcut without launching anything. Modal interfaces have their own rules. Meta-Run takes most presses while open and explicitly allows a few global commands, including its own toggle.

Outside capture, `%handle-global-chord` keeps Super, Ctrl, Alt and Shift with the mask `#x4D`, looks up the key and calls [`invoke-command`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/protocol.lisp#L197) with the stored argument. The command registry resolves the symbol's current function. You can redefine what a command does without touching its keys. Conversely, editing a command's shortcut hint won't move a binding. The live map makes that decision.

A missed global lookup gives a focused native window a chance. Try `Ctrl+a` in **Filter** with some text present. On a stock map it selects the text. The `ui-text-input` method in [`generix/lisp/ui-widgets.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/ui-widgets.lisp) handles that combination directly. Searching the desktop keymap won't turn up a select-all command for this field. Assigning that combination globally could prevent the field from receiving it.

<a id="chapter-bindings-defaults"></a>

#### Why a key can stay missing

In [`generix/lisp/settings.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/settings.lisp), the exporter compares **GLOBAL-WM** with its declared defaults. Moving the spare produces two instructions on disk. One removes the default and one installs its replacement. Moving it back cancels both differences. A new desktop release can supply additional defaults, while a saved removal continues to suppress the old key.

There is one catch if you upgraded from the single-file setup. Suppose your old `config.lisp` moves the spare from `Super+p` to `Super+Ctrl+p`. You move it back and export. Now `settings.lisp` contains neither change. On a fresh login the old file still moves the key and the new file says nothing about it. Back up the startup file, remove the obsolete pair of `unbind-key` and `bind-key` forms there, then verify at your next login. Reloading a file with a form deleted doesn't reverse what that form did earlier.

Other maps can appear in **Keybindings**. This exporter saves only global overrides. After a rebind, check for **saved** or **live only** in the status line. If a change vanishes at login, check which map you changed, then [look for a load error](#chapter-settings-partial) and inspect the file.

[Back to contents](#contents)

---

<a id="chapter-presentations"></a>

## 05 · What did I click?

The File Browser has a **Splice** button. Suppose you want to know where it sends a file. You could try the button on a file. You can also pick up the command itself, ask it for its instructions and follow it to its definition.

<a id="chapter-presentations-command"></a>

### Ask a command for help

![The Listener at left holds a command object. The Inspector at right shows its argument type and documentation.](../examples/figures/object.png)

*Object Inspector. The Listener at left holds a command object. The Inspector at right shows its argument type and documentation.*

Press [`Super+l`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1336) to open the [Presentation Listener](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/apps.lisp#L244). Click the input beside `CL-USER>`. Use an empty field and press Return after each complete expression. The Listener evaluates Lisp in the running desktop. The examples here read information from it.

```lisp
(find-command 'generix.file-browser:splice-pathname)
```

Look for a little button reading `#<COMMAND SPLICE-PATHNAME>`. This is a **presentation**. Behind the label is an object, in this case the description of a command registered with Generix. Looking up that description leaves your files alone.

Hold Super and right-click the button without dragging. The [Object Inspector](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/apps.lisp#L549) should show the command name, a keybinding hint, arguments, documentation and **EDIT SOURCE**. Look for `FS-ENTRY` in the arguments. The documentation mentions both Listener and Workbench. Keep that in mind when you try [Splice in the File Browser](#chapter-files-splice).

Choose **FIND IN HANDBOOK**. Which chapters use this command? Try the same route from a setting or an application descriptor. The results depend on the installed edition. Return to the Inspector when you’re done.

If you have the matching source checkout, **EDIT SOURCE** asks the editor to open the recorded file and find the command by name. You can also search for `(define-command splice-pathname` in [`generix/apps/file-browser/file-browser.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/file-browser/file-browser.lisp). Leave the definition alone for now.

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

#### Change the label for one call

Use your number again. Run each expression separately.

```lisp
(let ((*print-case* :downcase)) (nth-value 1 (present-object (%obj 1))))
```

```lisp
(nth-value 1 (present-object (%obj 1)))
```

Expect `"#<COMMAND splice-pathname>"` and then `"#<COMMAND SPLICE-PATHNAME>"` with the default printer settings. The command name is a Lisp symbol. The method prints it with `~A`, so it honors the printer setting in effect during the call. The surrounding letters are literal text. The `let` binding ends on exit. The original button keeps the label it received earlier.

Why `nth-value 1`? In [`generix/lisp/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/protocol.lisp), the generic function [`present-object`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/protocol.lisp#L529) returns two values. The first names the presentation type, here `DESKTOP-COMMAND`. The second is the label. Common Lisp numbers these values from zero. The Listener ordinarily takes the first result of an expression. Wrap the call in `multiple-value-list` to take both.

In [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp), [`session-eval-listener-input`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1500) binds the reader's package to `GENERIX.SESSION` despite that `CL-USER>` prompt. This is why the shorter names in these examples work. It reads one form, evaluates it and asks `%collect-presentation-specs` for objects it can display. Try this.

```lisp
(list 17 (%obj 1))
```

The printed value contains two elements. The history row offers one button. When a list has no presentation of its own, the collector looks at each element and keeps those with both a type and a label. The integer has neither in this example. The history entry stores the actual command descriptor alongside its type and label. Middle-clicking passes that descriptor to [`listener-app-splice-object`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/apps.lisp#L138), which stores it under the number you used.

<a id="chapter-presentations-applicable"></a>

#### What makes a command applicable?

The command descriptor has type `DESKTOP-COMMAND`. The argument that the command expects has type `FS-ENTRY`. To ask which commands accept Lisp source files, start with the **file's** presentation type. Try this as one expression.

```lisp
(find 'generix.file-browser:splice-pathname (find-commands-for-type 'generix.file-browser:fs-lisp-file) :key #'command-name)
```

The same button should appear. Replace `splice-pathname` with `shell-at-directory`. You get `NIL`. Change `fs-lisp-file` to `fs-directory` as well and the shell command appears.

Follow [`find-commands-for-type`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/protocol.lisp#L189) in the protocol file. For each registered command it reads the type on the first argument. [`presentation-subtypep`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/protocol.lisp#L146) walks from the supplied type toward its parents. A Lisp file reaches `FS-TEXT-FILE`, then `FS-ENTRY`, then `PRESENTATION-OBJECT`. A directory reaches `FS-ENTRY` by a different route.

Look in [`generix/apps/file-browser/fs-ops.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/file-browser/fs-ops.lisp) for two declarations of `fs-lisp-file`. The class declaration helps Lisp select a method on a real object. The presentation type declaration supplies a parent to the command search. The file presentation method deliberately returns the class name, which makes these two descriptions agree here. For the command you inspected, the class is `COMMAND-DESCRIPTOR` and the presentation type has a different name.

### System design

#### Who decides what you can do?

Select a Lisp file in [the Browser](#chapter-files) and press **Inspect**. The Inspector offers **Edit source**. Where did **Splice** go? The registry accepts that file.

In [`generix/lisp/apps.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/apps.lisp), the Inspector gives [`inspect-object`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/protocol.lisp#L558) a target and a pane. The file method in `fs-ops.lisp` builds rows for the path, kind, byte count and mode. It adds the actions from `entry-commands`. The Lisp file method lists **Edit source**. The directory method lists **Browse directory** and **Open in Shell**. These are choices about the task at hand. The Browser also uses that list for its preview and adds its own buttons. The Workbench uses the registry in `%marg-command-chips-for` in [`generix/apps/workbench/workbench-marginalia.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/workbench/workbench-marginalia.lisp). It filters out commands needing extra arguments and takes up to five candidates.

Repeat the command search with `generix.file-browser::open-in-gbc-studio` and `fs-lisp-file`. The double colon reaches an internal symbol in this build. You get a candidate because the command takes an `FS-ENTRY`. Leave it unexecuted. The preview does a further check with `rom-file-entry-p` before offering CHROMA Studio for a cartridge file.

[`invoke-command`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/protocol.lisp#L197) looks up a registered name and calls its current function. It doesn't perform that filename check or run the presentation type search. A caller can also supply too few arguments. When adding an operation, use the type hierarchy to make it discoverable, choose where to show it and put essential checks in the operation itself. Test a direct call as well as the button.

#### Why a hint can disagree with a click

A pointer has a separate route through the system. In [`generix/lisp/session-chrome.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session-chrome.lisp) the desktop asks a widget for [`ui-mouse-doc`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/ui-core.lisp#L17). Another path asks [`describe-pointer-actions`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/theme.lisp#L85) about the object. Both can supply a label and hints for three buttons. You can ask the object directly in the Listener.

```lisp
(multiple-value-list (generix.theme:describe-pointer-actions (%obj 1)))
```

For this command the last hint says `Edit Command Source`. A Super right-click took you to inspection. For the actual gesture follow `inspect-at-point` in [`generix/lisp/session-input.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session-input.lisp). It finds the widget under the pointer and asks its host to inspect the attached object. An ordinary middle press gives widgets and their parents a chance to handle it before the host supplies its default. [Follow a file through that choice](#chapter-files-routing) to see a widget use the opportunity to change what you receive.

[Back to contents](#contents)

---

<a id="chapter-windows"></a>

## 06 · Where did my window go?

Put the Object Inspector beside the Presentation Listener. Send the Inspector to another workspace. Now use the shortcut that opened it. Will you get a second Inspector, bring the first one back, or go to it?

You can answer that question from the desktop. You can also ask the running window manager which windows it knows about, including the ones you can't see.

<a id="chapter-windows-two-windows"></a>

### Read the desktop

Generix calls a workspace an **Activity**. Look for the group of Activity buttons on the Front Panel. The initial order is **DEV**, **WEB**, **KERNEL**, **DOCS**. Pick a button by name or use [`Super+1`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L883) for the first position and [`Super+2`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L883) for the second. The number follows the position even after a rename. An **output** is a display. Switching Activity changes the workspace across displays.

Try this in a fresh Generix session with two empty Activities, one landscape output and the default **BSP** layout. The instructions use DEV and WEB. If you already have these tools open, locate them first in Mission Control with [`Super+w`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L745). Escape dismisses the overview. Use a spare session if you'd like to keep a carefully arranged layout.

1. Select DEV. Press [`Super+l`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1336) for the [Presentation Listener](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/apps.lisp#L244). Look below the input field for **Active windows**. The header tells you the Activity. Each row gives a title, a kind such as `NATIVE`, and dimensions.
2. Press [`Super+i`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1345) for the [Object Inspector](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/apps.lisp#L549). The Listener should get narrower and gain a second row. The dimensions describe the window frame, including space occupied by its decorations.
3. Press [`Super+j`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L931) once. With two windows this takes you back to the Listener. Leave the input field empty and click the Inspector row. You've pointed at a window in one application to give another application keyboard focus. See [Presentations](#chapter-presentations) for what changes when the field contains an unfinished form.
4. With the Inspector focused, press [`Super+Shift+2`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L910) to send it to the second Activity. The Listener expands. Its list loses the Inspector. You're still in DEV.

Press [`Super+i`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1345) again. **You go to WEB.** This command remembers its live Inspector, switches to the Activity containing it and focuses it. Press [`Super+l`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1336) and you go back to DEV. These two commands give you a quick way to travel between the tools. Other launchers can create a fresh window on every invocation.

To undo the move, return to the Inspector, verify that it's focused and press [`Super+Shift+!`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L910). If your keyboard shows a shifted symbol in that shortcut, use the number-row key for position one. Return to DEV with [`Super+1`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L883). You should see both rows again.

<a id="chapter-windows-split"></a>

### Change one split

![The same two windows now measure 1416 by 382. The selected command survived the change.](../examples/figures/stacked.png)

*Stacked. The same two windows now measure 1416 by 382. The selected command survived the change.*

BSP stands for **binary space partitioning**. Think of the gap between these windows as a cut through a sheet of paper. Each piece can be cut again independently.

1. Focus either tile. Press [`Super+v`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L694). Side by side becomes top and bottom. Compare the two dimensions in the Listener. Press again to restore the original direction.
2. Press [`Super+x`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L676). The two sides exchange places. Press again to exchange them back. With more tiles this moves both branches of the outermost split, possibly several windows at once. Use [`Super+Alt+x`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L688) for the split immediately enclosing the focused tile.
3. Try [`Super+m`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L608). In **TABBED** the selected tile occupies the shared space below a tab bar. Use [`Super+j`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L931) and [`Super+k`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L943) to change selection. Repeat [`Super+m`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L608) to return to the previous layout.

Use [`Super+b`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L608) to select BSP directly if you lose track of the layout. Flipping a split twice restores its appearance but marks the tree as edited. Selecting BSP again preserves edited trees and can repack automatic ones.

**Floating** has two scopes. Use [`Super+Shift+Space`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L964) to take one window out of the split and put it above the tiles. Its row gains **FLOAT**. Repeat to tile it again. The window rejoins the current tree and its old slot may have disappeared. The layout cycle [`Super+Tab`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L608) goes from BSP through TABBED to FLOAT and back to BSP. Entering FLOAT floats the Activity's tiles. Leaving it returns ordinary floating windows to tiling, including ones you floated individually. Use the tabbed toggle for a temporary larger view.

<a id="chapter-windows-find"></a>

### Find a missing window

- **Same Activity** — Try [`Super+j`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L931). It visits the Activity's windows in table order, including windows on other outputs. A floating window can still cover the tile you selected. Selecting a floating window through its Listener row also raises it.
- **Another Activity** — Hold Alt and tap Tab to step through a switcher spanning Activities, starting with recently focused windows. Release Alt to go there or press Escape while still holding Alt to cancel. In a nested session the host may take this shortcut first. The overview offers a visual alternative.
- **Only a title bar** — Select the window and use [`Super+s`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1720) to unroll it. For an edge-to-edge fullscreen window use [`Super+f`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L421) again.

Close only tools you opened for this experiment. Check focus before using [`Super+q`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L573). Sending a window away and closing it have different consequences for the application that owns its contents.

### Under the hood

<a id="chapter-windows-inventory"></a>

#### Ask the running engine

Repeat the trip to WEB, stopping after you send the Inspector away. In the Listener on DEV, enter each form separately and click **Eval**. The prompt says `CL-USER>`, but [`session-eval-listener-input`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1500) binds the package to `GENERIX.SESSION` while reading and evaluating the form. These short names work there.

```lisp
(list-windows)
```

You get window presentations for this Activity. Now request a small report across Activities. This only reads the table.

```lisp
(let* ((e (session-engine *active-session*)) (w (find "Object Inspector" (engine-list-all-active-surfaces e) :key #'surface-entry-title :test #'equal))) (when w (list (surface-entry-title w) (surface-entry-activity w) (surface-entry-kind w) (surface-entry-output-id w) (= (surface-entry-id w) (engine-focused-surface-id e)))))
```

This input accepts one line. The form finds the first exact title match. Read the `=>` line below the history. Look for a result beginning `("Object Inspector" :WEB :NATIVE`. The final value is false. The Listener has focus because you're typing in it. Compare the Activity and output columns with the result after you send the Inspector back to DEV. The Activity changes. On this one-display setup the output ID stays the same.

The word *active* has two uses here. [`engine-list-all-active-surfaces`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/tier1.lisp#L934) returns occupied entries across Activities. [`engine-list-active-surfaces`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/tier1.lisp#L943) filters those entries by current Activity. Even the shorter list can include several tabs with identical geometry. Counting rectangles drawn on screen answers a third question.

<a id="chapter-windows-third"></a>

#### Predict the third tile

Take a 1000 by 700 work area with zero gap, equal splits, no panels and no shaded windows. Open A, then B. Focus A and open C. Before you try it, predict which existing rectangle will stay put.

```text
                 x     y    width   height
A                0     0      500      350
B              500     0      500      700
C                0   350      500      350
```

[`engine-reconfigure-surfaces`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/tier1.lisp#L1233) groups current windows by output. [`reconfigure-output`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/tier1.lisp#L1170) separates floating entries, takes the work area and allows for gaps. [`reconcile-bsp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/tier1.lisp#L1147) finds the tree belonging to this Activity and output. In an established tree [`insert-bsp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/tier1.lisp#L1122) splits the focused leaf when it can find it. A was 500 wide by 700 high. The longer dimension was height, so C gets the lower half. B keeps its entire rectangle. A startup batch before focus exists can take a separate path through `seed-bsp`.

Focus C and toggle its split axis. C should now occupy `(250 0 250 700)` in the right half of A's original column. [`partition-bsp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/tier1.lisp#L1084) computes the child rectangles from the split ratio and available span after subtracting the internal gap. When the division is uneven the second child gets the remainder. This explains a one-pixel difference even with the ratio at one half.

Registering C with the engine left the focus on A. The next-focus order here is still A, B, C. An application opener can explicitly focus C afterward. A split changes placement. The focus cycle walks the surface table. Send C to WEB while it has focus and [`engine-move-surface-to-activity`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/tier1.lisp#L1645) selects the first remaining entry, A. Switch to WEB and [`engine-set-activity`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/tier1.lisp#L1629) looks first for that Activity's last focused resident, then its first resident. Moving into a busy Activity gives you no guarantee that the arrival will be selected.

<a id="chapter-windows-owners"></a>

#### Follow a frame across the process boundary

Both kinds of window have a `surface-entry` in [`generix/lisp/tier1.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/tier1.lisp). Follow the two ways one gets there.

- **Native Lisp window** — [`launch-application`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/windows.lisp#L773) calls a registered constructor. [`make-native-lisp-window`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/windows.lisp#L171) wraps the application and passes the wrapper as the peer to [`engine-register-native-window`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/tier1.lisp#L1381). The wrapper points back to the entry. In [`generix/lisp/windows.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/windows.lisp), follow the native method of `window-render-content`. A dirty window draws through its application into a canvas and uploads pixels to a texture. The Lisp image owns the widgets and can inspect their objects.
- **Foreign Wayland window** — In [`generix/c/hal_xwayland.c`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/c/hal_xwayland.c), search for `on_surface_map`. Despite the filename, this handles a Wayland xdg toplevel. The C side puts a handle, dimensions, flags and references to the title and app ID into a map event. [`%handle-hal-event`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/tier1.lisp#L2021) decodes it. [`%register-surface`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/tier1.lisp#L1978) creates a foreign entry with a null peer. The client supplies the contents. Generix can arrange its surface and draw a frame around it.

Now change the split. For an ordinary foreign tile, [`configure-entry`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/tier1.lisp#L305) subtracts the compositor's frame insets when appropriate and asks the backend for the client size. Follow `CTRL_SURFACE_CONFIGURE` in the C file to `wlr_xdg_toplevel_set_size`. The request crosses a process boundary. The client still has to respond with new content. If the frame resizes correctly but the contents lag, you have a place to look beyond the partition calculation.

Closing a window exposes the same division of responsibility. [`close-window`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L573) requests that a foreign client close. The engine removes the entry when it receives the unmap event. For a native window, [`destroy-native-lisp-window`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/windows.lisp#L196) calls the application's closing hook, unregisters the window and releases its canvas. A successful return from the command alone tells you little about whether a foreign application has finished.

### System design

<a id="chapter-windows-seat"></a>

#### Who gets the next key?

Keyboard focus in the engine is one surface ID. A Wayland seat also needs to know which client should receive input. Giving both kinds of window an entry lets a focus command make one selection. [`%sync-focus-to-backend`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session-input.lisp#L136) then sends a foreign handle for an eligible, unshaded foreign window on an unlocked desktop. For the Listener it sends a null handle. The C focus handler clears Wayland keyboard focus. The Lisp session can dispatch ordinary keys to the Listener without leaving the previous client as the keyboard recipient.

This explains a useful debugging order. First check the focused ID. Then check for an input owner such as a menu, keybinding recorder or the capture overlay in [Screenshots](#chapter-screenshots). In [`generix/lisp/session-input.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session-input.lisp) these can consume events before the usual global commands and focused native widget. Changing the split or raising a window won't fix an input grab.

<a id="chapter-windows-identity"></a>

#### What should a delayed action remember?

Imagine an agent that offers to move C after you approve a suggestion. You close C, then open D. The allocator can put D in the exact Lisp structure that represented C. Even testing that the saved structure is active can now give the wrong answer.

Save C's **ID** when proposing the action. At execution time look it up again among live entries, check the expected Activity and abandon the move if the target has gone away or changed context. [`cycle-switcher`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session-input.lisp#L100) and [`finish-switcher`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session-input.lisp#L115) illustrate the ID and lookup part. A native owner can additionally check [`native-window-live-p`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/windows.lisp#L183), which checks the peer relationship.

The split tree uses the same distinction. Its leaves store IDs, and reconfiguration prunes departed residents. The frame renderer can consume the resulting geometry without walking a tree for every frame. Across a restart even the ID is the wrong lifetime. [`generix/lisp/session-workspace.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session-workspace.lisp) records descriptions for selected native applications, including file paths and floating geometry where applicable. Restoring a description reopens a tool. Save edited contents separately.

### See also

[Keyboard shortcuts](#chapter-bindings) · [Presentations](#chapter-presentations) · [Settings and saves](#chapter-settings) · [Who owns the fix?](#chapter-ownership)

[Back to contents](#contents)

---

<a id="chapter-settings"></a>

## 07 · Change the desktop font and decide what sticks

<a id="chapter-settings-font"></a>

### Try a different face

Look at a row of buttons, then at a line of Lisp. With the default pairing, a narrow letter like **i** takes less room than **m** on the buttons. In code they each occupy one cell. Let's give the buttons the same spacing as the code.

**Look for “Live changes only.”** If Settings shows that warning after a load error, a font change can be visible now and gone at the next login. [Check which file failed](#chapter-settings-partial) before relying on autosave. To preview without requesting a save, see [Settings and saves](#chapter-settings-preview).

1. Open **Settings & Keybinds** with [`Super+,`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1354). Choose **Settings**. Scroll past **Input & Power** into the alphabetical list. The filter on the other tab searches shortcuts.
2. Find [`ui-font-mode`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/theme.lisp#L1410). Note its current value. The row also shows the default and who last wrote the setting. If you're already using `:MONO`, try **SANS** and reverse the steps below.
3. Click **MONO**. Look at the labels in this window. The text should take up different widths. The selected option gains a `<*>` and the summary should read `:MONO (default :SANS, by :SETTINGS-UI)`. A code buffer may look exactly as before.
4. To undo the change, click the option you wrote down. To keep the change, leave the new option selected. Check the file in either case.

**Reset** means “use the declared default.” Here that's `:SANS`. It can differ from your starting choice. There's also a subtle difference between pressing **Reset** and clicking **SANS**. Both can give you the same buttons today. **Reset** records `:DEFAULT` and skips the automatic save for this write. To make a reset last, click **Export config** afterward.

<a id="chapter-settings-save"></a>

### Check the next login

Look under `$XDG_CONFIG_HOME/generix/`, normally `~/.config/generix/`. Two files share that directory. On startup and desktop reload they run in this order.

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

<a id="chapter-settings-partial"></a>

### After a configuration error

Copy both files that exist to a private backup outside the settings directory. Check the filename in the launch log. In this revision, the loader stops at the error **within that file**. If it was the startup file, the loader still tries the generated file. Earlier changes can already be live.

If the failure was in `settings.lisp`, the warning means that automatic writes to it are paused. **Export config** also refuses to replace it. You can still change the desktop. Write down anything you want to keep before restarting. Repair the file from the backup and start a fresh session, or reload after checking that it is safe to run both files again. Check the previously missing values and make sure the warning has cleared.

If the failure was confined to `config.lisp`, a successful load of `settings.lisp` still permits saving to the latter. Repair the skipped startup forms separately. **Edit config** opens the handwritten startup file.

### Under the hood

<a id="chapter-settings-preview"></a>

#### Preview without requesting a save

Open the Presentation Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1336). Paste each form as a single line, click **Eval** and read the **=>** status at the bottom. Pasting stops at the first line break. First read the current value.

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

<a id="chapter-settings-observer"></a>

#### From a radio button to pixels

Follow the declaration in [`generix/lisp/theme.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/theme.lisp). Its type is `(member :sans :mono)`. The row builder in [`generix/lisp/settings.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/settings.lisp) uses those members as its radio options. The same builder gives a Boolean a toggle and a bounded integer a slider. **Edit source** beside the row leads to the declaration.

Both a click and the Listener write through [`setting-value`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/protocol.lisp#L243). The setter in [`generix/lisp/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/protocol.lisp) checks the type before changing the value and its writer tag. It then calls registered observers and finally decides whether to request a save. You could add a third keyword to the declaration and get a third button. You'd still have to teach the drawing code what it means.

### System design

<a id="chapter-settings-diagnose"></a>

#### Diagnose three different failures

- **The row didn't change.** Read the setting in the Listener. A value outside the declared type is rejected before observers run. Check the setting name and its type first.
- **The row changed but the drawing didn't.** Follow [`register-setting-observer`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/protocol.lisp#L272) into the session handler for `:ui-font-mode` in [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp). With an active session it switches the canvas font flag, invalidates UI layouts and schedules native windows for repaint. Inspect the `:ui` and `:ui-bold` choices in [`generix/lisp/canvas.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/canvas.lisp). Code text can already be monospaced, and a separate Linux application controls its own fonts. An observer error can also leave a changed value in the registry.
- **It looked right until login.** Check the line on disk, then startup warnings. Automatic saves can fail silently. [`export-user-config`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/settings.lisp#L83) takes a snapshot of the current settings. At startup [`load-user-config`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/settings.lisp#L169) evaluates the saved forms with automatic saving suppressed. A failing form can leave earlier changes in place and skip the rest of its file. The loader still tries the second file and reports failures afterward.

One practical consequence of saving every value is that an old file can hold on to yesterday's defaults after an upgrade. Compare the row's **default** with the current value before assuming a new release ignored your preferences. Reset the individual setting and export if you want the new default to stick.

<a id="chapter-settings-gap"></a>

#### Why a font edit can endanger the window gap

In `tests/desk-config.lisp` a disposable `settings.lisp` sets the font to mono, signals an error, then sets [`window-gap`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/protocol.lisp#L594) to 23. After loading, the font is mono and the live gap is 12, the default. Now change the font to sans. Predict what you'll find on disk. The font in the file is **still mono** and the unread **23** is intact. The desktop is deliberately ahead of the file.

Only the loader saw how far it got. It records a failure by destination path. Try spelling that path with an extra `./` in the directory. Both names still designate the same protected file. [`config-write-blocked-p`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/settings.lisp#L57) lets [`auto-save-user-config`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/settings.lisp#L157) and the explicit exporter check that same record. Reloading only the healthy startup file leaves the other path protected. Remove the failing form and reload the generated file. The gap becomes 23, saving resumes, and the next font change writes a snapshot containing 23.

The temporary file and rename solve a different problem. A rename lets readers see one complete file at a time. The load record protects a complete file from an incomplete view of its contents. A warning confined to the font control would miss saves triggered by [a shortcut edit](#chapter-bindings).

<a id="chapter-settings-rollback"></a>

#### What does a rollback restore?

On a LILAC desktop, rolling back a World selects installed desktop code for your next login. Your home files survive. If a saved preference made the interface hard to read, the previous generation can still pick it up. Repair the preference or restore the file separately.

The [`reload-generix`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1441) command also reapplies both files after its source check, then reloads trusted plugins. Even without a source fork, that can undo a temporary font experiment or rerun startup code with side effects. Use a read-only query to check the value. Save a full reload for when you want those effects.

### See also

[Why a shortcut comes back](#chapter-bindings-defaults) · [Reload an edited source file](#chapter-world-reload) · [Who owns the fix?](#chapter-ownership)

[Back to contents](#contents)

---

<a id="chapter-live-lisp"></a>

## 08 · Which Lisp am I changing?

[`late-binding.lisp`](../examples/late-binding.lisp)

A form works in the Listener. The same form in the Workbench editor can't find your definition. You switch the editor to LIVE, and now it works. The difference is something you can measure.

<a id="chapter-live-lisp-processes"></a>

### Find the two processes

Use code you understand. A **SANDBOX** job gets another Lisp process. It can still access files as your user. A **LIVE** job runs in the desktop process. Saving a buffer is a separate action from either kind of evaluation.

1. Press [`Super+l`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1336), click next to the prompt and submit the form below with **Eval**. Read the `=>` line. Write down the number, which is the Linux process ID. The second item is the current Lisp package, the namespace used for reading names.
2. Press [`Super+e`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1147). Choose **Editor** in [Generix Super-Workbench](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/workbench/workbench.lisp#L3165). Open **DRAWER** if needed, choose **Buffers**, then **New buffer**. In the empty buffer enter the same form. If the editor is in normal mode, press `i` to insert text.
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

A worker and the desktop can both describe a command called `OPEN-CALENDAR`. Only the live result is the desktop's actual command descriptor. [`remember-result`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/workbench/workbench.lisp#L2206) wraps the sandbox reply in a worker result with the expression and a printed value. In LIVE it keeps the returned object. A [presentation](#chapter-presentations-command) of one does different work from a presentation of the other.

Here is the path from **EVAL FORM** to that button.

1. [`workbench-evaluate`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/workbench/workbench.lisp#L2161) asks [`buffer-form-at-point`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/editor.lisp#L1964) for source. **EVAL BUFFER** takes the full text. [`%detect-buffer-package`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/editor.lisp#L196) scans the first 30 lines for a package declaration. The submission includes the buffer revision.
2. [`submit-evaluation`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/workbench/workbench-eval.lisp#L155) gives the job to an evaluator. An ordinary editor uses its Workbench evaluator. A Guided Tour lesson can supply another. One owner accepts only one active evaluation at a time. A sandbox worker can keep definitions between submissions to that owner.
3. SANDBOX starts or reuses a worker through [`spawn-worker`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/worker.lisp#L447). LIVE runs [`%run-live`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/workbench/workbench-eval.lisp#L81) on a thread in this image. Both use [`call-evaluation`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/worker.lisp#L239). It reads and evaluates successive forms and reports the primary value of the last form. The Listener's own [`session-eval-listener-input`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1500) reads one form from its input.
4. The Workbench polls for a changed job state. If you edited the buffer while the job ran, the revision test can keep a stale button out of the editor. Check **Output** for the logged result. The revision check doesn't retract effects that already happened.

A live evaluator thread shares objects with the desktop. For short changes that need the UI thread, trusted live code can use [`queue-desktop-command`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/workbench/workbench-eval.lisp#L248). The evaluator queues a function and the Workbench drains that queue while polling. An expired job can lose queued operations. Work already executed has to be undone separately.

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

### System design

<a id="chapter-live-lisp-callers"></a>

#### Which callers will change?

[`invoke-command`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/protocol.lisp#L197) asks for the descriptor, checks whether its name is currently bound as a function, and if so calls that definition. A plain `defun` can change what the next command invocation does while leaving the registered documentation untouched. If the name is unbound, dispatch falls back to the stored function. Removing the function binding alone can bring back the earlier behavior.

A button can instead hold a closure created while building a particular window. Redefining the constructor changes the next window. For an existing button, ask whether that closure calls the command by name or already holds the function you hoped to replace. The two-day example explains both outcomes. The Listener and a worker can add two more copies of the apparent same name in different packages or processes.

For changes you intend to keep, identify the next reader of the change. A config file is read at startup. A source edit has to reach a loader. A reviewed World definition goes to a journal used by a build. A result chip is evidence of a past evaluation. [Follow the edit to the next login](#chapter-world) before counting it as part of the system.

### See also

[Try a temporary setting](#chapter-settings-preview) · [Reload and Save World](#chapter-world) · [Who owns the fix?](#chapter-ownership)

[Back to contents](#contents)

---

<a id="chapter-world"></a>

## 09 · What survives a reload, a build or a login?

Yesterday you taught the desktop to display a key as **F1**. You tested the change and chose **Save World**. This morning the key is called **0xFFBE** again. Before you edit anything, check which desktop started.

<a id="chapter-world-generation"></a>

### Find the running generation

A **generation** is an installed build you can start at login. Ask the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1336) and **Eval**.

```lisp
(generix.world:generation-id)
```

- A string identifies the **running** build. Press [`Super+e`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1147), choose **World**, then **Status** to ask LILAC about the selection. Compare the running ID at the top with the child you saved and the one selected for the next login. All three can differ.
- `NIL` means you're running from a standalone checkout. Use your source tree and [Reload](#chapter-world-reload). World needs a desktop prepared by LILAC. You can still follow the exercise with the two results below.

**Save World** builds from saved files and recorded Lisp definitions. Open windows, unsaved work, the Listener's history of evaluations and running processes stay in this session. Save your documents before logging out. Your home directory, including [your settings](#chapter-settings-save), has its own lifetime.

<a id="chapter-world-reload"></a>

### Give the key a name

This exercise changes a source file. Try it in a clean working copy you control. If you only want to diagnose the symptom, run the first probe and compare the outcomes.

```lisp
(generix.protocol:format-key-chord 0 #xffbe)
```

1. On the stock build, expect `"0xFFBE"`. The first argument means no modifiers. The number is the key symbol for F1. This experiment changes its printed name. It leaves every binding alone.
2. On LILAC choose **World → Fork World**. Check the working tree shown in the header. This creates or resumes a private copy for the running ID. Reopen any source buffers you opened before the fork. In standalone development, work in your checkout.
3. In the Workbench editor put the cursor on `generix.protocol:format-key-chord` and press `M-.`. Check the path to `lisp/protocol.lisp`. Inside the `case` above `(#xFF0D "Return")` add a clause `(#xFFBE "F1")`. Save the buffer with `Ctrl+S`.
4. Finish any evaluations you care about. Press [`Super+Shift+R`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1441) for [`reload-generix`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1441) and wait for the completion message. Run the probe in the Listener again. You should see `"F1"`. A worker you started earlier can still have another version of the code.
5. To undo the exercise, remove the clause you added, save and reload again. The old label should return. If you want to keep it, leave it in the file and read on.

If you're running a packaged desktop **without a fork**, Reload still reads your startup Lisp, settings and trusted plugins. It has no edited source tree to load. If a reload reports a partial failure, correct the named file and retry. Even code earlier in the failing file can be live. A fresh login into a known-good generation drops those in-memory changes. It will read your home configuration again.

<a id="chapter-world-trial"></a>

### Keep the change

1. In **World**, finish any pending review. Save the source buffers in the working tree. Choose **Save World** and wait for a new ID in **Trial ID**. At this point you can leave and the same parent can start tomorrow.
2. To use that child, verify its ID and choose **Trial** twice within 15 seconds. Save your other work, log out and log back in. Check the running ID. Repeat the key probe.
3. Keep a working trial with **Confirm running trial** or let the stability check complete. To go back, choose **Roll back** twice within 15 seconds and log in again. The parent starts from installed code. Its fork can still contain the F1 edit.

The working copy belongs to its base generation. If you see a base or digest mismatch, stop and check **Status** and the working path before editing. The [LILAC recovery guide](https://github.com/cl-LILAC/lilac-os/blob/04f60bedc3e0a605d3c4e4b399b5fb74b8a3169b/docs/save-world.md) describes the corresponding terminal operations.

### Under the hood

<a id="chapter-world-loader"></a>

#### Two implementations of Reload

Start at [`%reload-desktop`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1393). A standalone image asks ASDF, the Lisp system loader, to load `:generix`. It can consult the system definitions and recompile dependencies. A packaged image has a frozen view of ASDF. During the original build [`prepare-image`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/world.lisp#L11) captured the paths and load order for source components under the Generix tree.

On a packaged desktop, [`working-root`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/world.lisp#L93) checks the fork under `$XDG_DATA_HOME/lilac/worlds/<running-id>/`, normally in `~/.local/share`. The interactive command sends [`plan-reload`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/world.lisp#L157) to a worker to read the files. It compares **bytes** against the last successful load, falling back to the installed copy. A same-length edit during one filesystem clock tick still counts. A changed system definition stops this plan.

On the desktop thread [`apply-reload`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/world.lisp#L170) rechecks the root and bytes, then calls `load` in the recorded order. Each file gets a `:partial` marker **before** it runs. Suppose the first form redefines a function and the second signals an error. Restoring the original bytes on disk must still cause another load. The marker makes that happen.

After the source step, Reload expires evaluation jobs, refreshes caches and extensions, reads `config.lisp` followed by `settings.lisp` and reloads trusted plugins. It requests a repaint. A new function can take effect on the next call. Removing its definition from a file leaves the old binding in memory. A changed macro can leave compiled callers using the previous expansion. Use a fresh build and trial for those cases, new dependencies or startup code.

<a id="chapter-world-review"></a>

#### Keep one LIVE definition

![A disposable desktop offers one REPL definition for review. The running generation is gen-001. Record would write the form to the fork.](../examples/figures/review.png)

*World. A disposable desktop offers one REPL definition for review. The running generation is gen-001. Record would write the form to the fork.*

The other route into a build starts in the Workbench **REPL**, or in its **Editor** with **LIVE** selected. Here is the single form evaluated in the pictured test session.

```lisp
(defun world-workbench-result () 73)
```

Choose **World → Review** after the successful evaluation. Check the package and read the full source, including comments, for private data. **Discard review** drops the proposal. The function you evaluated still returns 73. **Record** writes a package form and the definition to `.lilac/changes.lisp` in the fork. Inspect it with **Open journal**.

This is a narrow path. [`definition-candidate`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/world.lisp#L236) checks one `defun` or `defmacro` and retains the function object. A Listener evaluation, a SANDBOX job, multiple forms, a debugger stop or a rejected name can leave you without the proposal you expected. Review one change at a time. [`check-current`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/world.lisp#L280) tests function identity again. If you replaced the function or the journal changed, review the current source afresh.

<a id="chapter-world-precedence"></a>

#### Predict the next value

Assume the journal contains that definition returning 73. Now put a definition of the **same symbol in the same package** returning 74 in an ordinary source file in the load order. Save the file and Reload. A direct call returns **74**. Build a child, start it and call again. Assuming no later startup overrides, you get **73**.

Reload reads the changed source file. A fresh World build loads ordinary sources, then runs the journal once. The later definition wins. Search the journal for the name when a fix disappears after a successful trial. Move permanent changes into ordinary source and remove any obsolete journal override before rebuilding. A compiler that already expanded a macro may need the change earlier still.

### System design

<a id="chapter-world-handoff"></a>

#### Who builds the desktop and who selects it?

1. In [Workbench](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/workbench/workbench-world.lisp), [`save-world`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/workbench/workbench-world.lisp#L131) rejects an open review and [`check-buffers`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/workbench/workbench-world.lisp#L116) checks modified buffers it knows about. A background job invokes `lilac-ctl world save`. [`poll-world-jobs`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/workbench/workbench-world.lisp#L45) processes its answer. An editor outside Generix can still have an unsaved copy.
2. The CLI dispatches in [world-commands.lisp](https://github.com/cl-LILAC/lilac-os/blob/04f60bedc3e0a605d3c4e4b399b5fb74b8a3169b/lisp/world-commands.lisp). In [world-client.lisp](https://github.com/cl-LILAC/lilac-os/blob/04f60bedc3e0a605d3c4e4b399b5fb74b8a3169b/lisp/world-client.lisp), `save-desktop-world` asks the daemon to freeze a copy. It compares the parent ID and digest with the response. This is why the working tree needs an identity beyond its pathname.
3. Running as the signed-in user, `build-world-generation` in [build.lisp](https://github.com/cl-LILAC/lilac-os/blob/04f60bedc3e0a605d3c4e4b399b5fb74b8a3169b/lisp/build.lisp) builds a child archive. Find the journal load in [build-generix-core.lisp](https://github.com/cl-LILAC/lilac-os/blob/04f60bedc3e0a605d3c4e4b399b5fb74b8a3169b/scripts/build-generix-core.lisp) after ASDF loads Generix. The client releases the freeze even if building fails. On success it requests installation with the archive digest and parent information.
4. [lilac-hostd](https://github.com/cl-LILAC/lilac-os/blob/04f60bedc3e0a605d3c4e4b399b5fb74b8a3169b/lisp/hostd.lisp) handles installation and a **separate** selection request. Follow `%world-select` in [world-storage.lisp](https://github.com/cl-LILAC/lilac-os/blob/04f60bedc3e0a605d3c4e4b399b5fb74b8a3169b/lisp/world-storage.lisp) for the per-user selection. When the trial desktop commits its first frame it reports readiness from the running process. LILAC can check the session that reported it before confirming the trial.

That gives you a way to narrow a failure. No child ID points first to the build or its reply. A child ID with the parent still selected points to the trial request. A new ID with the old behavior calls for comparing the fork, journal and startup code. Changing the Workbench button alone cannot repair an incorrect selection by the daemon.

The desktop tests use disposable generations and a private CLI stand-in for Workbench. A separate LILAC test built a parent and a child. The parent's worker printed `"0xFFBE"`, the child's printed `"F1"`, and a failed rebuild left the saved archive intact. The 73 and 74 example uses the actual reload and recording functions and reproduces the builder's load order. Selection and recovery were checked against source and isolated service tests. No trial was booted.

### See also

[Old function objects](#chapter-live-lisp-binding) · [Settings after rollback](#chapter-settings-rollback) · [Who owns the fix?](#chapter-ownership)

[Back to contents](#contents)

---

<a id="chapter-calendar"></a>

## 10 · An appointment and a daily note

Put a meeting on Tuesday. Open Tuesday's daily note, then add a second meeting. The agenda can show two meetings while the note still shows one. Both files have saved correctly.

<a id="chapter-calendar-agenda"></a>

### Read a day

![Leap day with one appointment. The new daily note indicator means the note has yet to be created.](../examples/figures/agenda.png)

*Calendar. Leap day with one appointment. The new daily note indicator means the note has yet to be created.*

Click the clock to open [Calendar & Agenda](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/calendar.lisp#L896) from closed. To return to an existing window use `>open-calendar` in [Meta-Run](#chapter-first-steps-commands). Clicking the clock again can close it even on another Activity. Click a square in the month. Use Left or Right for a day, Up or Down for a week, and `t` for today. Click an event to read its details. **Inspect** shows the selected event, or the date if there is no event selected. The world clocks use configured offsets in minutes. A city label alone doesn't track daylight saving changes.

### Add something to the agenda

**Using imported calendars?** Back them up before editing. The local backend understands a subset of recurrence rules. Editing one event can rewrite that event's fields. For example, the importer can display an approximate date for a meeting on the last Tuesday of every month. The local writer refuses to skip or delete that series because it cannot represent the rule. Use the originating calendar for such edits.

Choose **+ New Event** or press `c` with the grid focused. The composer starts at 09:00–10:00. Type a title. Give both times in 24-hour `HH:MM` on the same day, or clear **Start** for an all-day event. Check the selected day and the end time. The composer uses the selected day at save time and can accept an end before the start. **Cancel** or Escape discards the draft. **Save Event** writes to the local `personal.ics` file. Return in the title or notes field can save immediately. Use **Reload .ics** or `r` after changing a calendar file elsewhere.

<a id="chapter-calendar-skip"></a>

### Skip one meeting

Select a repeating event. Press `d` or Delete, or choose **Skip once**. Before confirming, check the occurrence's start date and the calendar filename. For a meeting that spans midnight, the start can be yesterday. **Delete series** is a separate action for all occurrences of that event in that calendar. For a single event the button says **Delete**.

If the selection or file changes before you confirm, reload and check the row again. An identically named event can belong to another file. Skipping one meeting won't update an existing daily note.

<a id="chapter-calendar-note"></a>

### Open a daily note

For the two-meeting experiment choose a day marked `(new)` and use sample data. Check the note directory first if it might be synced. The note can include times, titles and locations from every calendar shown for the day. Choose **Open Daily Note** or press `n`. The first visit creates a Markdown file named for that date, with a copy of the day's agenda and a place for notes. Later visits open the existing file. New events won't replace your writing. To update an existing note, edit its agenda yourself. Reloading calendar files refreshes the Calendar window only.

### Under the hood

Before hunting through directories, ask the Listener which paths this image uses. Paste this one-line form and read the `=>` status. It computes paths without creating a file.

```lisp
(list (generix.calendar:resolve-calendar-directory) (generix.calendar:daily-note-path (generix.ui:make-calendar-date 2028 2 29)))
```

[`resolve-calendar-directory`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/ics.lisp#L121) checks the directory override, then [`calendar-directory`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/ics.lisp#L118). With neither set it takes `generix/calendars/` under `XDG_DATA_HOME`, falling back to `~/.local/share/generix/calendars/`. Daily notes have a separate override and [`calendar-daily-notes-dir`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/calendar.lisp#L192). The stock default ends in `Documents/SilverBulletAiMemory/Daily/` under your home directory.

Follow [`calendar-app-save-composer-event`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/calendar.lisp#L550). It reads the selected date and the entry fields, builds an event, asks the backend to save it, then rebuilds the agenda. For an all-day event on February 29 the stored end date is March 1, the first day outside the event. A visible row is an occurrence. [`expand-event-occurrences`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/ics.lisp#L704) can produce several of them with one identifier.

### System design

There are three owners here. The window owns the selected day. The local implementation of [`calendar-backend-protocol`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/ics.lisp#L797) owns an event cache and reads and rewrites calendar files. [`ensure-daily-note`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/calendar.lisp#L241) writes a separate document only when the path is missing. The default opener then invokes [`edit-source`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1203). Editing the note has no route back into the event cache.

Try a prediction with two calendars. In `personal.ics` a daily meeting starts at 09:00 on February 29, 2028 and repeats once on March 1. A different calendar has a copy with the same UID. Skip **March 1**. How many copies should you see on February 29? Both. The personal file still contains its repeating event and a line like `EXDATE:20280301T090000`. The other file hasn't changed. The exception excludes a start from the original schedule. It doesn't make the schedule run an extra day.

Trace [`backend-delete-event`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/ics.lisp#L806) in [ics.lisp](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/ics.lisp). It receives a [`calendar-event`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/ics.lisp#L304) with its source file, UID, original file contents and the start of the selected occurrence. Look for `event-occurrence-start` on the class. The backend checks the source before inserting an exception in the selected event. [`backend-delete-series`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/ics.lisp#L808) removes that event block instead. Both preserve the surrounding calendar text. The old shorthand taking a UID alone only works for a unique, nonrepeating event.

In `tests/desk-calendar.lisp` we try to delete the series using the **old** March 1 row. That request fails because the exception changed its source. Fetch a fresh row for February 29 and the explicit series operation succeeds. The copy in the shared file and the original daily note survive.

### See also

[Open a specific date from Lisp](#chapter-inside-generix-owner) · [Identity and scope](#chapter-ownership-identity)

[Back to contents](#contents)

---

<a id="chapter-files"></a>

## 11 · Which file will the Browser send?

You mark one file, then click another to read it. **Copy** takes the marked file. **Splice** takes the one you're reading. Add a second mark and **Splice** changes its mind. Here's how to tell what will happen before you send anything.

### Find a source file

Press [`Super+Space`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/palette.lisp#L1854), type `Browser` and choose [File & Object Browser](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/file-browser/file-browser.lisp#L1057). Pick a folder under **Places & Bookmarks**. Click a directory in the tree to enter it, or select one in the center and press Return. **Up** goes to the parent. **<** retraces your visits. Try the Handbook's `tests` folder if you have the checkout.

Choose **List** and click **Size** to sort. Click the same heading again to reverse the order. **Dots ON** includes hidden names. Press `/` with the list focused and enter part of a filename in **Filter**. Matching ignores case. For nonempty Lisp sources, replace the search text with this expression.

```lisp
(and lisp-p (> size 0))
```

Press Return in **Filter** to transfer focus to a result. Click the row you want. The preview shows its size and permissions. Click **Inspect** to see the full path, UID and GID. For a directory, **Shell** opens the presentation Shell there. With a file selected it uses the Browser's current directory.

**Edit Inline** is available for a complete UTF-8 text preview up to 65,536 bytes. If you see a read-only warning, open the full document instead. For Lisp choose **Edit source**. Return on a selected text file in the listing opens the editor too. Check the encoding before writing a file with invalid UTF-8. If someone changes the file after you open the preview, save your own changes somewhere else and reopen it to compare.

### Copy a pair of files

1. Click the first file and press `m`. Check for `[*]` before its name in List view. Mark a second file the same way. The badge should read **2 marked**. A filter can hide a mark. Clear it and check both names.
2. Choose **Copy**. Enter the destination folder in the same window. The marks clear but the Browser remembers the files.
3. Choose **Paste** and check the resulting names. If `notes.txt` already exists the Browser tries `notes-copy1.txt`, then higher numbers. If a batch fails halfway, check the destination before retrying. A retry can create duplicates.

For the full path as text use **Copy Path** on the selected file. To unmark everything, click a row and press uppercase `U`. Clear marks before **Delete** unless you mean to delete the marked set. Confirmed deletion is permanent and includes the contents of selected directories.

<a id="chapter-files-splice"></a>

### Splice a path into Lisp

Open the Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1336) and leave its input empty. In a fresh Browser window choose two files in one directory, A and B.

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

In [`generix/apps/file-browser/fs-ops.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/file-browser/fs-ops.lisp), [`intern-fs-entry`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/file-browser/fs-ops.lisp#L61) calls `lstat`. A symlink named `plan.lisp` can therefore show up as a link even when its target is Lisp source. The Browser reuses a retained object for the same absolute path and entry class, updating its stat information. That is how a mark can follow an entry through a refresh. Replacing a file with another of the same class at the same path can also leave you looking at the same Lisp object.

[`compile-file-filter`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/file-browser/fs-ops.lisp#L234) turns the query into a function of an entry and its mark. A leading parenthesis selects a small expression language. Try `(and marked-p)` to see marked entries, with **Dots ON** to include hidden ones. Reading disables reader evaluation. The Browser interprets only the fields and operations in `eval-file-expr`. An unfinished expression like `(and lisp-p` admits everything while you type. A complete expression using an unknown operation can exclude everything. Clearing the field resets both cases.

In [`generix/apps/file-browser/file-browser.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/file-browser/file-browser.lisp), `filter-entries` clears a selection that disappears from the results but retains marks. Mark only A, select B and filter B out. With no selection, **Splice** does nothing. **Copy** still has A.

<a id="chapter-files-routing"></a>

#### Follow a middle click

Look for the `:around` method on `file-presentation-view`. The widget under the pointer and its parents get a chance to handle a button in [`generix/lisp/ui-core.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/ui-core.lisp). For a middle press, button 274, the Browser checks the object at the hit position. If it's a filesystem entry, it invokes [`splice-pathname`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/file-browser/file-browser.lisp#L48) on that entry and reports the event handled. That's why the ordinary desktop fallback doesn't splice the whole file object.

The toolbar and `s` take another route. Read [`splice-selected-or-marked`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/file-browser/file-browser.lisp#L420) next to `action-targets`. Copy and Delete use any marks in preference to the selection. Splice tests whether the reversed list of marks has **more than one** member. Only then does it map `entry-path` over that list and pass the result to the Listener in one call. Otherwise it needs a selection and invokes the single pathname command.

That command checks the session's Workbench and Listener windows with [`native-window-live-p`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/windows.lisp#L183). The check in [`generix/lisp/windows.lisp`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/windows.lisp) includes the link from the active surface back to its window. An old window can still exist in Lisp after another window has taken its surface slot. In the Workbench case [`insert-workbench-pathname`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/file-browser/file-browser.lisp#L36) prints the pathname readably, inserts the text and calls `edited`. In the Listener case [`listener-app-splice-object`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/apps.lisp#L138) stores the pathname itself.

### System design

#### Which rule belongs where?

Suppose one mark should take priority for Splice too. Change how the toolbar and `s` choose entries. You could reuse `action-targets`, send a single result through the existing pathname command and keep the list behavior for larger batches. Check what happens with one hidden mark and no selection. Leave middle-click tied to the object under the pointer. These are Browser decisions. A change to the desktop's default splice action would also affect [command buttons](#chapter-presentations-command) while missing the file widget that handled the event first.

The toolbar hint promises the Listener. One option is to request that destination explicitly. Another is to offer two named actions and identify the buffer a text insertion will modify. Test both choices with the Listener and Workbench open together, with each alone and with neither. `tests/desk-objects.lisp` exercises the existing selection rules and catches dispatch to the Workbench at its command boundary.

<a id="chapter-files-save"></a>

#### When can a preview become an editor?

Imagine a file of exactly 65,536 bytes and another with four more letters at the end. Both previews fill the available space. How could a toolbar tell them apart? [`preview-file-text`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/file-browser/fs-ops.lisp#L385) reads one extra byte. It also encodes the decoded text back to UTF-8 and compares the bytes. The second return value distinguishes `:complete`, `:truncated` and `:lossy`. Only the first gets edit controls.

Try a second route. In `tests/desk-objects.lisp` a throwaway file has `TAIL` after 65,536 bytes. The test deliberately clears the read-only flag in [the view](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/editor-view.lisp) and tries `:w`. The editor reports a failed save. All 65,540 bytes survive. Why? The Browser also gave the buffer a function to call before writing. [`buffer-save`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/editor.lisp#L520) runs [`check-preview-save`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/file-browser/file-browser.lisp#L555) for the toolbar, keyboard and Lisp callers alike.

That function can reject an incomplete preview immediately. For a complete one it rereads the destination and compares it with the **last saved text**. A same-size edit by another process is enough to stop the save. The comparison catches changes already present when the check runs. Another writer could still race the subsequent write. Compare [the evidence Calendar needs before a deletion](#chapter-ownership-identity).

### See also

[Presentations](#chapter-presentations) · [Changing live Lisp](#chapter-live-lisp) · [Who owns the fix?](#chapter-ownership)

[Back to contents](#contents)

---

<a id="chapter-screenshots"></a>

## 12 · Capture the part that matters

Suppose the gap between two tiles looks too wide. To show someone what happened, include both edges and a little of the content on either side. You can leave most of the desktop out of the picture.

**A successful capture can replace the clipboard.** Put anything you need to keep somewhere safe first. For practice use two harmless windows like the ones in [Windows and Activities](#chapter-windows). Check for sensitive text, including notifications, before you release the mouse.

<a id="chapter-screenshots-region"></a>

### Take a practice shot

1. Press [`Print`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1668). Look for **SCREENSHOT REGION** and a crosshair over a dimmed, frozen desktop. Start dragging with the left button. While still holding it, press Escape. Release the button. You've cancelled before copying.
2. Open the overlay again. Drag across the gap, watching the dimensions beside the rectangle. Either direction works. Release to commit. If the crosshair returns, try a larger rectangle. Both dimensions must reach four logical pixels.
3. Look for **Copied ✓**. If you see **Copy failed · Retry**, click that message to try again or choose **Save** to keep the image. The default destination is `~/Pictures/Screenshots/`. Look for **Screenshot Saved** and the timestamped filename. If the name is taken, the new file gets a suffix such as `-1.png`.
4. After a successful copy, press Return or Escape to dismiss the controls and paste the PNG into a local image editor to verify the contents. At this point Escape leaves the copy in place.

**Switchyard** requests publication of an artifact. **Agent** saves the capture and presents it to the active agent. Leave both alone for a local capture.

<a id="chapter-screenshots-annotate"></a>

### Put an arrow on it

Make another selection. Choose **Annotate in Studio** to open [Screenshot & Capture Studio](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/image-studio/screenshot-studio.lisp#L406) with the original region. If you want to trim the shot, choose **Crop**, drag a rectangle and choose **Apply**. Then choose **Arrow** and drag on the image. Try **Undo** and redraw it.

Choose **Save PNG**. Check the path in the status line and open that file to verify the arrow. The clipboard still holds the earlier, unmarked capture. **Copy Path** puts the filename on the clipboard as text. Save again after edits before copying the path or sharing a file, since Studio can reuse an existing saved path.

<a id="chapter-screenshots-direct"></a>

### Skip the drag

- [`Super+Print`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1693) runs [`screenshot-active-window`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1693). It crops a picture of the desktop to the focused window's rectangle. Anything covering the window can appear. **With no focused window it captures the whole output.**
- [`Shift+Print`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1703) runs [`screenshot-full-screen`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1703). It captures the focused output. If you have two displays, move focus to a window on the display you want and check the picture before sharing.

Both commands try to copy immediately. Even if you see **Clipboard copy failed**, you can click the notification within five seconds to open the image in Studio and save it. If you miss it, take another shot. Pasting after a failed copy could give you an older picture.

### Under the hood

<a id="chapter-screenshots-pixels"></a>

#### Trace one drag

[`screenshot-overlay-open`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/screenshot-overlay.lisp#L434) takes a copy of a frame through [`capture-compositor-rgba`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/screenshot-overlay.lisp#L198). Motion updates the selection against that frozen array. The crosshair and measurements are drawn later, so they stay out of the result.

For a small example, imagine a logical area 80 by 64 backed by a 160 by 128 image. Drag backwards from `(20,15)` to `(8,9)`. The displayed rectangle starts at `(8,9)` and measures 12 by 6. [`%finalize-region-selection`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/screenshot-overlay.lisp#L802) scales it into the captured image. The first source pixel is `(16,18)` and the PNG is 24 by 12. With four bytes per pixel the first red byte comes from offset `4 × (18 × 160 + 16) = 11584`.

The selection holds both a screenshot object and encoded PNG bytes. [`copy-png-to-clipboard`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/screenshot-overlay.lisp#L247) offers the bytes as `image/png`. [`open-selection-in-studio`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/screenshot-overlay.lisp#L314) passes along the object. [`save-screenshot-png`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/image-studio/screenshot-studio.lisp#L40) bakes annotations into a new encoding. That separation explains why the arrow shows up in the file while a paste can still give you the original.

Try two quick saves, first from the overlay and then from Studio. Both may ask for the same timestamp. [`write-screenshot-png`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/screenshot-overlay.lisp#L281) opens a new file only if the name is free. If it is taken, the writer tries the next suffix using the same encoded bytes. A Lisp caller that supplies an explicit `:path` can still replace that file.

The first result from [`copy-image-png-to-clipboard`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/screenshot-overlay.lisp#L254) is a PNG you can still save. The second tells you whether the backend accepted **all** its bytes. A short count or an error leaves the success flag off. The wlroots implementation in [hal_wlroots.c](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/c/hal_wlroots.c) rejects a PNG larger than 32 MiB. Acceptance means the clipboard has an offer. Only a receiving program can tell you whether it could retrieve it.

### System design

<a id="chapter-screenshots-readback"></a>

#### When is a capture trustworthy?

The window manager knows where a window lives. The capture backend has pixels from an output. Those two pieces of information must refer to the same output at the same scale.

Imagine the second monitor begins at desktop x = −800. A window starts at x = −750 and is 300 logical pixels wide. Its local left edge is 50. At twice the density you want pixels 100 through 699. Applying −750 to the primary monitor, or cropping only 300 physical pixels, would each give you the wrong image.

[`capture-active-window-direct`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/screenshot-overlay.lisp#L997) uses [`capture-window-screenshot`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/screenshot-overlay.lisp#L979) to select the window's own output. [`default-capture-rgba`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/image-studio/screenshot-studio.lisp#L12) reads that requested output. The capture path puts the pixels upright, subtracts the output origin from the window coordinates and uses [`screenshot-pixel-rect`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/screenshot-overlay.lisp#L222) to scale and clip **both edges**. The region overlay, Studio and the desktop agent tools use the same coordinate rules.

In the Generix test `tests/test-multimon.lisp`, two headless wlroots outputs have distinguishable contents. The check looks for pixels from the intended window after rotation and reflection. Checking only the title or PNG dimensions would let a picture of the wrong desktop through.

There's one further trap for automated checks. If neither the capture hook nor backend returns a complete frame, the overlay capture helper can synthesize a grid on a themed background. A valid PNG proves the encoder worked. To verify a rendering fix, check a recognizable feature in the picture, such as the two tile edges and the gap you set out to measure.

### See also

[Windows and Activities](#chapter-windows) · [Presentations](#chapter-presentations) · [File Browser](#chapter-files)

[Back to contents](#contents)

---

<a id="chapter-ownership"></a>

## 13 · Who should bring a window back?

You're on WEB. Your appointment is in a Calendar window back on DEV. Do you want to see it beside the Listener you left there, bring it into WEB beside your browser, or close it? Each request starts with the same window.

<a id="chapter-ownership-visibility"></a>

### Find it without closing it

Try this with a Calendar that has no unfinished event. These steps assume the stock Activity order.

1. On DEV, open Calendar and the Listener. Select a conspicuous date. Count the Calendar rows in the Listener.
2. Go to WEB with [`Super+2`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L883). Use [`Super+Space`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/palette.lisp#L1854) and run `>open-calendar`. **You're back on DEV.** Check your date. There should still be one Calendar row.
3. Return to WEB. In Meta-Run enter `#Calendar` and press Return on the **[WIN] Calendar & Agenda** row. Same result. Now go back to WEB and repeat the window search with `Shift+Return`. **You stay on WEB** and Calendar joins you.
4. With Calendar focused, use [`Super+Shift+!`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L910) to put it back. Try [`Super+l`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1336). This follows the Listener back to DEV. Check your Calendar row again.

The clock has a different job. It toggles the window. Clicking it on WEB while Calendar is on DEV can close your Calendar. If you're unsure where a window went, [look it up by title](#chapter-windows-find).

### Under the hood

<a id="chapter-ownership-routes"></a>

#### Three routes to one surface

A **surface** is the window manager's entry for something it can put on screen. A native window links that entry to a Lisp application. Run [the inventory](#chapter-windows-inventory) before leaving DEV. Keep three questions separate. Does the application still own a live entry? Is that entry among the surfaces on this Activity? Which surface has focus?

An earlier version of this exercise produced a disconcerting answer. From WEB, the Calendar command returned the exact window we'd left in DEV. It even set the focused ID. The current list from [`engine-list-active-surfaces`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/tier1.lisp#L943) still excluded it. The Listener shortcut and a Meta-Run window search each had their own code to switch Activities. The clock would happily close the invisible window.

Follow today's three paths with that failure in mind.

- [`open-calendar`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/calendar.lisp#L900) offers a remembered window to [`open-session-tool`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1123). The session checks [`native-window-live-p`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/windows.lisp#L183) and membership in its list. It launches only if necessary. Calendar can then apply a requested date to the result.
- [`open-listener`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1336), [`open-inspector`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1345) and [`open-settings`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1354) offer their own cached windows to the same function. They get the same policy for crossing Activities. The session has no reason to know what a selected date is.
- A window row already has a target. [`meta-run-execute-selected`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/palette.lisp#L1709) records the receiving Activity before dismissing the popup. It uses a saved surface ID and can request a move. An editor buffer row has one more job after the window becomes visible. It selects the buffer.

All three paths reach [`reveal-window`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L1101). With an explicit `:bring-to` it moves the target first. Otherwise it follows the target to its Activity. It uses the normal Activity command so the other tools see the switch. Then it looks up the ID **again** before calling [`focus-window`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/session.lisp#L407), which can also raise a floating window.

Why repeat a lookup inside one Lisp call? A switch can run other code. That code can close a window. Generix can reuse the same surface entry for a new occupant. A saved ID gives the second lookup something independent to compare against. [Try the inventory](#chapter-windows-inventory) again after the move. The Activity should have changed while the ID and your date survived.

<a id="chapter-ownership-identity"></a>

#### Where a useful distinction disappears

Consider the request “save this file.” In [File Browser](#chapter-files-save) a complete document and the prefix of a larger one can both be exactly 65,536 bytes. [`preview-file-text`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/file-browser/fs-ops.lisp#L385) is in a position to tell them apart. [`buffer-save`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/editor.lisp#L520) is in a position to stop **every** write from that buffer. The Browser connects them by putting a check on the buffer. Removing the Edit button alone would leave a Lisp caller another way in.

Now apply the same test to [a recurring meeting](#chapter-calendar-skip). A day on screen is a poor identifier. An event can span more than one day. A UID is also insufficient. A second calendar can contain a copy. The selected row carries the source file, UID and occurrence start to [`backend-delete-event`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/ics.lisp#L806). A separate operation requests the entire series. The calendar backend can decline both if the file has changed since the selection was made.

### System design

<a id="chapter-ownership-changes"></a>

#### The smallest change with the right owner

Pick a behavior from the previous chapters and ask which layer can actually observe it. Then try to bypass the visible control. Here are five tests you can keep using while the implementation moves.

1. **Save a preview.** In `tests/desk-objects.lisp` we deliberately remove the read-only flag and issue the editor's write command. Check the four trailing bytes on disk. The caller never saw them. That's precisely why we check them.
2. **Save after a partial load.** A window gap of 12 could be a choice or the default left after [failing to read a saved 23](#chapter-settings-gap). Only [`load-user-config`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/settings.lisp#L169) saw which file failed. `tests/desk-config.lisp` changes the font, reads the original text, repairs the file and checks the first successful save through [`export-user-config`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/settings.lisp#L83).
3. **Delete an occurrence.** In `tests/desk-calendar.lisp` two files have a matching UID. Check the next day's agenda, the other file's exact contents and the result of trying the old selection a second time. Each catches a different way to lose information.
4. **Reveal a window.** In `tests/workspace.lisp` we assert object identity, visible membership, focused ID, Activity and selected date. Counting constructors would miss a hidden window. Watching the screen alone would miss an unwanted replacement. [`toggle-calendar`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/calendar/calendar.lisp#L909) still has permission to close it.
5. **Copy a picture.** In `tests/desk-windows.lisp` the fake clipboard recognizes valid PNG bytes and refuses them. [`copy-screenshot-png-to-clipboard`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/apps/image-studio/screenshot-studio.lisp#L48) returns both the encoded data and a separate result for the offer to [`backend-clipboard-set-data`](https://github.com/cl-LILAC/generix/blob/bb92f7fc5d30ae69130832fee57c619232a9b6e3/lisp/hal-abi.lisp#L1032). [Recognizable pixels on a second output](#chapter-screenshots-readback) test a different promise again.

<a id="chapter-ownership-method"></a>

#### Take this method to another application

Pick a verb such as **Open**, **Delete** or **Save**. Reach it through two controls. Stop at the first function they share. List the object, destination and lifetime it receives. Change one thing outside the foreground window, such as the active Activity, a second copy on disk or a redefined function. Predict the result and inspect the next owner directly.

For example, [Save World](#chapter-world-handoff) has a shared client and a daemon. Workbench sees unsaved tabs. The client can check the frozen parent against an expected digest. Only the service responsible for selection can decide which build the next session launches. Each of those checks has a different source of evidence. Compare that with three desktop tools repeating the same sequence to follow a window. That's a distinction worth making before you consolidate code.

### See also

[Trace the clock again](#chapter-inside-generix-owner) · [Find a command](#chapter-bindings-find) · [Which callers change?](#chapter-live-lisp-callers)

[Back to contents](#contents)
