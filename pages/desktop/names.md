---
id: names
title: "Why is Activity Monitor called process-inspector?"
label: "A guide to names"
precis: "Follow one window from the launcher to a process, a Lisp symbol and a service."
type: concept
reader: both
status: draft
part: desktop
order: 35
covers:
  - app:process-inspector
  - cmd:open-process-inspector
  - cmd:launch-docs-window
  - cmd:open-workbench-docs
  - sym:native-launch-item
  - sym:find-application
  - sym:find-command
  - sym:launch-application
  - file:generix/apps/process-inspector/process-inspector.lisp
  - file:generix/apps/process-inspector/telemetry.lisp
  - file:generix/lisp/palette.lisp
  - file:generix/lisp/protocol.lisp
  - file:lilac-init/cl-init.asd
  - file:lilac-os/cl-lblm.asd
verified: "2026-12-18 generix@9e4b33b lilac-os@80b7f3f lilac-init@a2d78a9"
---

# Why is Activity Monitor called process-inspector?

You opened Activity Monitor to find out what's keeping the machine busy. You went away to check something else. Now you want the same window back, with the same process selected. Which word should you type into Meta-Run?

## Three ways to find the monitor {#monitor}

Press {key:open-meta-run}. Try each query in turn. Escape closes the list without choosing a row.

- `#Activity Monitor` searches **Wins**. Look for the window title and the Activity in the detail line. Return takes you to that window, even on another Activity. Start here if you want to keep your place.
- `!Activity Monitor` searches **Apps**. Look for the **Generix** entry with `PROCESS-INSPECTOR` in its details. This is the native app. Other results can start external programs.
- `>open-process-inspector` searches **Cmds**. This is the action behind the native app entry. Each invocation opens a fresh monitor. If you have none open yet, run it once and repeat the first search.

An **Activity** is the desktop space where the window lives. Its [[front-panel|rocker]] switches the set of windows you see. The **Processes** table in [[activity-monitor]] samples Linux processes across the machine. Switching Activities won't narrow that table. You can have two monitor windows, each with its own filter, inside a single Generix process.

Click **Live** to pause sampling in a fresh monitor. Choose a process row, note its PID and click **Inspect**. Leave **Freeze** alone. That sends a signal to the process itself. In the {app:object-inspector}, match the PID and find **Started at tick**. That number helps distinguish two processes that got the same PID at different times. Return through `#Activity Monitor`. The **Paused** button is another clue you've found your window. Click it to resume.

## Which box did someone mean? {#surfaces}

**“Open the palette.”** Ask what they want to find. The desktop search above is **Meta-Run**. Its `>` selects commands. Its `!` includes native applications, desktop entries and executables. **Command Palette** and **Run Launcher** also exist as separate windows with their own commands, {cmd:open-palette} and {cmd:open-launcher}. In Workbench, **Quick Jump** has its own [[workbench-tools#open|project and buffer search]]. A useful bug report includes the name of the box and the whole query, prefix included.

**“Inspect the monitor.”** Which object are you interested in? You inspected a sampled process. To learn what opens the monitor, press {key:open-workbench-docs}, choose **Commands** in the [[workbench#examiner|Examiner]], filter for `open-process-inspector` and left-click the row. Read the command description in the Workbench **Inspector** drawer. Look for the words *current Activity*. If you see a PID instead, you're probably still reading the standalone Object Inspector.

**“Open Docs.”** The Examiner in Workbench is one view inside a larger window. {cmd:launch-docs-window} creates a separate {app:document-examiner} that the desktop can tile. The **Docs** category in Meta-Run is a search filter. For this book itself use `>open-handbook`. If you see an old shortcut in a description, [[bindings|check the binding]] for the command you actually want.

**“Try it in the shell.”** A terminal displays output and carries keystrokes. A shell interprets input. Workbench's **+ GLISH** starts a [[glish#prompt|terminal tab]] with a separate interpreter when available. Check for a fallback to `sh`. The standalone {app:lisp-shell} opens through {cmd:open-shell}. For the experiment below use the [[repl#route|Workbench REPL]], whose Lisp evaluator can see this desktop's own registrations.

## Under the hood

### Read the registration without opening anything {#registry}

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

This time you get a command descriptor. The quote passes the symbol as data. The part before the colon names a Lisp **package**, a namespace in which to look up the symbol. The two queries search different tables when you use {sym:find-application} and {sym:find-command}. In {file:generix/lisp/protocol.lisp} both tables use `eq`. A symbol you make yourself with the same spelling can still miss.

### Resolve the puzzle about DEV {#launch}

Find the adjacent `define-application` and `define-command` forms near the end of {file:generix/apps/process-inspector/process-inspector.lisp}. The first registers a title, a default Activity and a way to make an app. The second registers {cmd:open-process-inspector}. Trace its call to {sym:launch-application} in {file:generix/lisp/windows.lisp}. Which Activity wins if you're on WEB?

The command supplies the app name and engine. It omits the optional Activity. The launcher uses the engine's active Activity, so the window opens on WEB. The `:dev` you read is a real field. This caller never consults it. To check, open a fresh monitor on WEB and read its detail line in **Wins**. Close only the extra window when you're done.

Follow **Inspect** in the same app file to `inspect-object-now`. It opens or focuses the Inspector and passes the selected object to {cmd:inspect-anything}. In {file:generix/apps/process-inspector/telemetry.lisp}, the `inspect-object` method for `os-process` supplies the rows, including the start tick. If you want to change what you learn about a process, start there. [[presentations]] shows how the same Inspector accepts a command.

## System design

### Where a rename can break a launch {#rename}

In {file:generix/lisp/palette.lisp}, {sym:native-launch-item} takes the title for display and usually constructs an opener name by putting `OPEN-` before the registered app name. It looks through command names by spelling. That's a different rule from the registry lookup you tried. Two packages can safely register distinct symbols with the same spelling, yet a search by spelling alone can pick the wrong opener.

The exception list is worth reading. `DOCUMENT-EXAMINER` maps to `LAUNCH-DOCS-WINDOW`. Without a matching opener the app candidate can fall back to constructing a window directly, skipping any reuse policy in the command. If you're changing a title, test both the app row and the command with an existing window open. Check which window gets focus and count the windows afterward. A successful first launch tells you little about the second.

The same function preserves historical keys while displaying {app:gbc-studio} and {app:chroma-visual-studio} by title. **CHROMA** is the language. **CHROMA Studio** is the application. A search for the visible title can find the right app even when a search for that phrase in a list of source directories would fail.

### From a process row to a service {#services}

Suppose the process you picked keeps coming back with a new PID. A **service** can outlive several attempts to run it. Check [[services|Service Manager]] for the service name and its state. Check [[lilac-ctl#scope|which supervisor]] you're asking before taking an empty result as evidence. Many processes have no service registration at all.

The names change again when you move from a log to source. A line tagged `cl-init` leads to the supervisor in **lilac-init**. See [[pid1]] for its role at boot. An error loading `cl-lblm` leads to **lilac-os**, which supplies the Lisp model and adapters for the OS. The build definitions are {file:lilac-init/cl-init.asd} and {file:lilac-os/cl-lblm.asd}. An ASDF system tells Lisp what to load. Each project also defines a package with that spelling in its `lisp/package.lisp`. Neither a loaded system nor a known package proves that any supervisor is running.

## See also

- [[first-steps#categories|Read the Meta-Run categories]]
- [[windows#inventory|Ask the engine which windows exist]]
- [[logs|Trace a service event]]
