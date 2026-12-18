---
id: inside-generix
title: "What opens when you click the clock?"
label: "Inside Generix"
precis: "Open Calendar twice. Follow a click through a Lisp image and out to the display."
type: concept
reader: both
status: draft
part: start
order: 10
covers:
  - key:open-meta-run
  - key:open-listener
  - setting:hud-height
  - app:calendar
  - cmd:open-calendar
  - cmd:toggle-calendar
  - sym:invoke-clock-action
  - sym:open-session-tool
  - sym:reveal-window
  - sym:launch-application
  - sym:make-workspace-session
  - sym:session-step
  - sym:session-sync-workspace
  - sym:engine-tick
  - file:generix/lisp/bar-widgets.lisp
  - file:generix/lisp/front-panel.lisp
  - file:generix/c/hal.h
requires: []
verified: "2026-12-18 generix@cc259c1"
---

# What opens when you click the clock?

Click the clock and pick a date. Now open Calendar from the keyboard. Will you get a second window? Will it remember your date? The Listener on the left can answer both questions.

## One window, two ways in {#clock}

Start in a Generix workspace with Calendar closed. If you have an unfinished event, finish it before trying this. Open the {app:presentation-listener} with {key:open-listener}. **Super** is often the key with a Windows logo. Keep the Listener in view. It doubles as a list of the windows in your current workspace, called an **Activity**.

If you're reading away from Generix, use the picture. To try the controls with a fresh profile, see [[inside-generix#practice|Open a practice desktop]]. Its Listener starts open.

1. Left-click the clock. Find **Calendar & Agenda** in the Listener's list. Click a day other than today. In the picture the 17th is today and the 18th is selected.
2. Press {key:open-meta-run}. In a practice window click **λ → Meta-Run...** inside the window instead. In the box type `>open-calendar`, including the `>`. Look for **Cmds** and the highlighted `open-calendar` row. Press Return.
3. Check the date and count the Calendar rows. There is still one. It still has your date. Click the clock again. Now the window closes.

The clock is a **toggle**. The keyboard command means **open or focus**. If all you want is to get back to your date, use the command. It follows the window even across Activities. To bring Calendar to the Activity you're using, search for `#Calendar` in [[first-steps#find|Meta-Run]] and press `Shift+Return`.

## Two kinds of neighbor {#neighbors}

**Generix is a desktop written in Common Lisp.** In the Linux setup described here it is also a Wayland compositor. It decides which windows you can see, where to put them and who gets your next keystroke. The panel, Calendar, Listener and the window manager share a running Lisp system, called an **image**. A Calendar window has a Lisp object behind it. The Listener can ask that object a question.

A conventional Linux application can sit in the next tile. Its process supplies a Wayland surface. Generix knows where that surface is and can request that the client close. The client's private document and undo history stay in the client. Look for `NATIVE` or `FOREIGN` in the Listener. That's a useful first clue about where a change belongs.

**LILAC OS** can install this desktop, start it at login and remember which build you chose. You can also run Generix from a checkout inside an existing Wayland desktop. In that case the *entire* Generix workspace looks like one window to the outer desktop. Clicking the Listener changes focus inside Generix. It can't stop the outer desktop from intercepting a shortcut.

Look again at the two window lists in the picture above. We ran Generix inside Generix. The left Listener sees itself and one `FOREIGN` window named **wlroots - WL-1**. Look inside that window. The right Listener sees only itself, marked `NATIVE`. If you open Calendar on the right, which count will change? The right list grows to two. The left stays at two. The inner compositor sends new pixels through the surface the outer desktop already has.

## Open a practice desktop {#practice}

On Linux with Wayland, use a Handbook checkout with Generix and cl-side2 beside it. From the Handbook directory, check the dependencies and build the two libraries once. If a check fails, resolve the missing dependency before continuing.

```sh
make -C ../generix check-wlroots-deps check-font-deps
make -C ../generix wlroots font
make try-desktop
```

The first launch compiles Lisp. The terminal prints a temporary home. In the new window you can change a key, try a font, create a calendar entry or copy the files in **Documents**. Open [[notes#pages|the practice notebook]] to try a link and a task. Workbench starts with automatic SIDE2 connections off. The Switchyard panel starts offline. Its **Refresh** button stays offline too. Workbench’s remote notebook returns an empty list and refuses remote reads and writes. Settings changes inside this window go to the temporary profile. Use the outer window's close button or [[first-steps#recover|quit the inner session]]. On normal exit the temporary home and everything you saved there disappear. Launch again to start fresh.

**Use sample data.** This changes the home directory for the exercise. Lisp, programs and the file browser still run as you and can reach real files, devices and services outside that directory. Use your installed desktop for the [[world|packaged World]] controls.

### Which desktop gets the key? {#outer}

Keep the edge of the practice window in view. If Generix runs both desktops, the outer one keeps Super combinations. Pressing Super with a comma can change which Settings window you are looking at. The host can also act on `Alt+x` while passing it on. Use the **inner λ menu** throughout these exercises.

- For a command, choose **Meta-Run...** and check that its box sits inside the practice window before typing.
- For a setting, choose **Applications → Settings Studio**. An editor outside this window will need the full path starting at the printed temporary home.
- To leave, choose **Quit Generix...**. Confirm only if the question is inside the practice window. If you can't tell, press Escape on its own.

For an example from the book, choose **λ → Applications → Handbook** inside the window. Choose **Inside Generix**. Use **Continue into Lisp** to reach the date example below. Copying from an outer browser can leave the inner [[clipboard#paste|clipboard]] unchanged.

For a tour of the controls, continue to [[first-steps]]. For the experiment below, open Calendar again and pick a date.

## Under the hood

### Ask the window for its date {#query}

New to Lisp? Try [[tour#start|changing 42 to 43 in the Sandbox]] first. Come back to Calendar when you can predict what changing a number in a function call will do.

This expression walks the desktop's native windows, picks out the Calendar applications and asks each one for its selected date. Read it first. The Listener runs Lisp inside the desktop. Despite the `CL-USER>` prompt, it reads short names like `session-native-windows` in the `GENERIX.SESSION` package.

**Copy example** replaces the clipboard contents. Click it in the native Handbook, then click the empty Listener field beside the prompt and press `Ctrl+V`. The field takes one line. Use Home and End to check that the expression starts with `(loop` and ends with `app)))` before clicking **Eval**.

```lisp
(loop for w in (session-native-windows *active-session*) for app = (generix.windows:native-window-app w) when (typep app 'generix.calendar:calendar-app) collect (generix.ui:calendar-date-iso (generix.calendar:calendar-app-selected-date app)))
```

For the picture you'd get `("2026-12-18")`. Select another date and ask again. Close the window with the clock and repeat. With no other Calendar instances, the answer is `NIL`. [[presentations#command|Ask a command for help]] uses the same evaluator to retrieve something you can click.

Reopen Calendar. The form walks all of this session's native windows. `(list-windows)` calls {sym:list-windows}, which asks the engine for surfaces in the **current** Activity, including foreign ones. Move Calendar to another Activity and those two questions give different answers.

### Reconstruct the first click {#trace}

1. The clock widget in {file:generix/lisp/bar-widgets.lisp|bar-widgets.lisp} recognizes button `272`, the left button. It calls {sym:invoke-clock-action}. Calendar installs a hook named {sym:%front-panel-clock-click} if that hook is free. Its entire job is to invoke {cmd:toggle-calendar}.
2. The toggle looks for a remembered live window in this session. With none, it calls {cmd:open-calendar}. Calendar passes its remembered window to {sym:open-session-tool}. On the first call the session uses {sym:launch-application} with the name `calendar`. The application registry supplies a constructor. Running it makes a {sym:calendar-app} with a grid, agenda and local calendar backend.
3. {sym:make-native-lisp-window} wraps the application in a window. The engine registers a {sym:surface-entry} with a link back to the window. The session adds the window to its list, then uses {sym:reveal-window} to follow the entry to its Activity and invoke {cmd:focus-window}. Calendar remembers the window the session returned.
4. On your second open, the session checks {sym:native-window-live-p} and membership in the current session. Both pass. It skips construction, so the grid still holds the selected date. Click the clock again and the toggle takes the other branch, invoking {cmd:close-window}.

The registration, application, window and surface entry are four different things. Only one has a selected day. Only one has the rectangle the compositor needs. That's why inspecting the entry can tell you where Calendar is without telling you what day you're looking at.

### Get the result onto glass {#frame}

`open-calendar` has returned and no pixel has had to change yet. Follow one pass of {sym:session-step} in the workspace created by {sym:make-workspace-session}.

- **Receive.** The session runs pollers, drains requests for evaluation and waits for activity. {sym:engine-drain-events} delivers queued events. The engine's input callback enters {sym:%handle-session-input}. The clock click above happened on this path.
- **Update.** The session drains the evaluation queue again, advances key repeat and motion, and synchronizes the workspace. {sym:session-sync-workspace} handles the panel, window decorations and native contents. A dirty window needs fresh pixels. A change in placement can require a fresh scene even when its contents haven't changed.
- **Commit.** {sym:engine-tick} runs with both forced commit and a second event drain disabled. With a dirty scene and an output ready, it obtains a frame buffer for drawing instructions, calls the layout hook and commits the frame. A quiet iteration can skip that work.

The hardware abstraction layer, **HAL**, is the interface below the engine. Compare the event and draw records in {file:generix/c/hal.h|hal.h} with the Lisp side in {file:generix/lisp/hal-abi.lisp|hal-abi.lisp}. In this installation the C backend uses wlroots for Wayland and output. These calls cross a language boundary inside the compositor process. The Wayland client in the next tile crosses a process boundary.

### Find your session {#session}

The prompt in a terminal, a separate SBCL process and a desktop Listener can all read Lisp. Only one naturally has your open Calendar to hand. In the Listener, try this one line.

```lisp
(list (sb-posix:getpid) (session-display-name *active-session*) (generix.world:packaged-p))
```

Read the result beside **=>**. The first value is the desktop's process ID. The second names the Wayland display that **Generix offers its own clients**. In nested mode that's a different job from the connection to the outer display. The third tells you whether LILAC prepared this image, which changes [[world#loader|how Reload works]]. Display mode and packaging answer different questions. A standalone session launched from a developer checkout still uses that checkout's code.

If you're reading the startup code, follow `make run-nested` in the Generix {file:generix/Makefile|Makefile} to {file:generix/scripts/run-nested.lisp|run-nested.lisp}. The script loads the system and calls {sym:run-nested-session}. Compare {sym:run-standalone-session}. Both create a workspace, try to load your configuration and plugins, enable automatic saves and enter a loop around {sym:session-step-guarded}. Neither asks for a Listener at startup. Our exercise opens one.

That order matters. An empty desktop can have successfully evaluated your startup Lisp. Conversely, {sym:%load-user-config-safe} can print a configuration warning and still leave you with a working panel. Check the launch log if a new shortcut is missing. You can [[bindings#lookup|query the active binding]] even if the optional REPL server failed to start.

Compare `examples/try-desktop.sh` and `examples/try-desktop.lisp`. The shell keeps the outer display's absolute address before changing the runtime directory. Two sessions can both offer a socket named `wayland-0` in different directories. The Lisp calls {sym:make-workspace-session} directly, asks for the Listener and skips user startup files, plugins and the TCP REPL. It enables automatic saves inside the temporary home.

Why does the loop test two things? The inner {cmd:quit-session} can clear the running flag. Closing the window from the **outside** can instead remove the inner desktop's only display. In our first experiment the window was gone but the Lisp process kept running. This example also checks {sym:engine-output-ready-p} and calls {sym:destroy-desktop-session} on either exit. A session managing several monitors would need a different policy.

### Can the list of settings mislead me? {#hud}

Suppose you want a taller Listener. The index offers {setting:hud-height}. Before editing it, look for the code that reads it. Both launchers above call `make-workspace-session`. The Listener and Inspector are windows there. Manage them through the [[windows|layout]].

The older `make-desktop-session` in {file:generix/lisp/session.lisp} does have a bottom overlay. At this revision it takes a `:hud-height` argument defaulting to 236, then caps that height according to the output. The setting has a default of 240. The constructor never reads it. Seeing the new number survive a save and reload would establish that you can store it. Finding the consumer is the next step.

## System design

### Where would you put “open on this date”? {#owner}

Suppose a note has a date in its title and you want one click to reveal that day. The front panel already knows how to find Calendar. Copying its hook would be a bug. On the second click you'd lose the window you wanted to show.

Look at the argument of {cmd:open-calendar}. It accepts a presentation object and recognizes a calendar date. Try this in the Listener with Calendar on your current Activity.

```lisp
(invoke-command 'generix.calendar:open-calendar (generix.ui:make-calendar-date 2028 2 29))
```

You should get leap day. Repeat the form. The same window stays open. The caller supplied a date, the opener decided which instance to use, and {sym:calendar-app-select-date} let the grid notify the agenda. A note reader can use that operation without knowing which widget displays February. [[calendar|Calendar]] follows an event through to disk.

A date belongs to Calendar. Following a window to its Activity is a service the session offers every tool. [[ownership#visibility|Compare three openers]] and predict which one can move that window to you.

## See also

[[first-steps]] · [[windows]] · [[live-lisp]] · [[ownership]]
