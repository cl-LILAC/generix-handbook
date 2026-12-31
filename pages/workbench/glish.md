---
id: glish
title: "What crossed the pipe?"
label: "glish"
precis: "Count arguments, then insert cat into a Lisp pipeline to see where numbers become text."
type: concept
reader: both
status: draft
part: workbench
order: 60
covers:
  - key:open-workbench
  - mode:lisp-shell
  - cmd:open-workbench-lisp-shell
  - sym:send-to-lisp-shell
  - sym:terminal-remote-host
  - sym:terminal-remote-accent
  - mcp:wb_eval_lisp
  - file:generix/apps/workbench/workbench-terminal.lisp
  - file:generix/lisp/terminal.lisp
  - sym:desktop-only-settings
  - file:generix/c/term_emu.c
  - setting:terminal-typing-juice
  - file:glish/lisp/main.lisp
  - file:glish/lisp/generix.lisp
  - glish:generix-eval
  - glish:generix-repl
  - file:glish/Makefile
  - file:glish/lisp/line-editor.lisp
  - file:glish/lisp/eval.lisp
  - file:glish/lisp/builtins.lisp
  - cmd:open-workbench-terminal
verified: "2026-12-21 generix@7455f14 glish@6dad837"
---

# What crossed the pipe?

Someone gave you a list of devices. One is called **Desk lamp**. You need to pass each name to a program as one argument. You could quote each name by hand. What if the list came from a Lisp function?

## Establish which prompt has the keyboard {#prompt}

Open Workbench with {key:open-workbench} and press `Ctrl+5`. Choose **+ GLISH** for a new tab. The {mode:lisp-shell} workspace also accepts programs from pins. An existing tab might be busy running one.

The command {cmd:open-workbench-terminal} is an alias for the glish workspace. A client selecting `terminal` through [[workbench#mode|the mode tool]] gets `lisp-shell` back. Selecting `shell` there goes to the [[repl|REPL]]. Check the actual prompt before sending a line, especially on a restored tab.

Check the top of the new terminal. If you see **glish not found** or **sh (no glish)**, you're in the system shell. Stop here until glish is available. On LILAC OS, signed `:format 2` [[packages#build|host releases]] install `/usr/local/bin/glish` and `/usr/local/lib/libglish_spawn.so` together as a matched pair. {file:generix/lisp/terminal.lisp} checks the configured executable, `GENERIX_GLISH_BIN`, the search path, local builds and installation directories. The practice launcher clears the inherited environment, including `GENERIX_GLISH_BIN`. In Workbench press `Ctrl+,`, choose **glish & Logs** and put the absolute executable path in **glish Executable**. Click **APPLY**. Open a fresh **+ GLISH** tab after fixing discovery.

At the normal glish prompt, try `type pwd` and `which pwd`. {glish:type} can report a builtin while {glish:which} finds a file. The first looks inside the shell as well. Try [[command-lines#shell|giving a function the same name as a builtin]] to see a case where the answer is misleading.

Now enter the following lines one by one.

```glish
,(package-name *package*)
,(+ 20 22)
```

Expect `GLISH-USER` and `42`. Compare the package with the [[repl#route|Workbench REPL]]. You have another Lisp process here. A definition in one won't automatically be available in the other. In glish the comma introduces Lisp. A bare parenthesised shell command can start a subshell. If you switched into the `λ>` Lisp input mode with `Alt+M`, press it again to return to shell syntax. The toggle is in {file:glish/lisp/line-editor.lisp}.

## Count the brackets {#arguments}

```glish
/usr/bin/printf '[%s]\n' ,(list "Desk lamp" "Fan")
/usr/bin/printf '[%s]\n' ,@(list "Desk lamp" "Fan")
```

The format prints one bracketed line per argument. Read the output before going on.

```text
[(Desk lamp Fan)]
[Desk lamp]
[Fan]
```

The first command gave `printf` one argument, a printed version of the entire list. Adding `@` in the second command **spliced** the list. Two entries became two arguments. The space inside `Desk lamp` survived. The program never had to guess whether it had two names or three. The leading `/usr/bin/` deliberately chooses an external program for this test.

## Tab completion and typing feedback {#completion}

At a glish prompt, pressing `Tab` (or `Shift-Tab`) inspects commands, `defcmd` flags and choices, variables, filesystem paths, and loaded Lisp symbols or packages. When there is **one** matching candidate, glish inserts it immediately without opening a confirmation menu: directories end with `/`, package prefixes end with `:`, Lisp symbols keep the cursor flush for arguments or `)`, and commands, flags, regular files at end-of-line, and unquoted `$VAR`s append a trailing space. Pressing `Tab` a second time on an already-exact Lisp symbol opens its live signature and docstring panel on demand (`Esc` or `Ctrl-G` dismisses without editing). When **multiple** candidates match, `Tab` opens the browsable live-doc panel (`Tab`/`Shift-Tab` or arrows move, `Enter` inserts, `Esc` cancels). Set `glish.editor:*auto-complete-single-match-p*` to `nil` in `~/.config/glish/init.lisp` to keep a confirmation menu for single matches; both paths live in {file:glish/lisp/line-editor.lisp}.

Inside Workbench's native terminal view ({file:generix/lisp/terminal.lisp}), {setting:terminal-typing-juice} controls optional keypress particle sparks, Tab/lambda shimmers, and `OSC 133;D` command-exit edge pulses (`:off`, `:subtle` default, or `:arcade` with caret comet echo). Toggle it live from `Ctrl+,` → **glish & Logs** → **Typing Juice**; the fixed-size particle pool allocates 0 bytes when idle and decays cleanly back to zero background repaints once bursts finish.

## Check which machine a tab is on {#remote}

In a glish tab, start an interactive `ssh` session to another machine. Call it `buildbox`. Within about a quarter of a second the tab changes in three places.

- A frame in one color surrounds the terminal viewport.
- The tab button reads `@buildbox` and carries a stripe in the same color.
- A **REMOTE buildbox** badge appears at the left of the status bar under the terminal.

Log out of `buildbox`. All three go away and the tab shows its own label again. A tab with no frame is running its foreground program on this machine.

The name is the destination you gave `ssh`. An alias from your SSH configuration shows as the alias, and an address shows as the address. Each name gets one of six colors from the theme's terminal palette. The same name gets the same color in every tab and every session, in any letter case, so two tabs on two machines usually look different from each other as well as from a local tab. Six colors can't separate every machine you own. Read the name before you type something you can't take back. A monochrome theme has one ink, so every remote tab uses it and the frame becomes a double rule that the single focus line can't be mistaken for.

The tab is marked while the program in the foreground of the terminal is `ssh`, `slogin`, `dbclient`, `telnet` or `mosh-client` and that program reads its input from the terminal. It also works when one of those runs under a wrapper, such as a script that ends in `ssh`. These cases stay unmarked.

- `git`, `rsync` and `scp` running over SSH. They give the client a pipe for input, so your keystrokes don't go to the other machine.
- A tunnel or control command such as `ssh -N`, `ssh -W` or `ssh -O`.
- A remote login started in the background, or inside `tmux` or `screen`. The multiplexer is the foreground program and hides its children.
- A shell in a container on this machine.

A remote shell can also mark the tab by reporting its own host. Many shells send their working directory to the terminal as an `OSC 7` URL that includes a host name. If that name isn't this machine's and no login program is in the foreground, the tab uses the reported name. glish sends the URL with no host name, which counts as local.

The standalone terminal window uses the same view and gets the same frame. It has no tab strip or badge.

## Talk to the live desktop {#live-bridge}

A comma form like `,(+ 20 22)` runs inside the child `glish` process (`GLISH-USER`). When you want to query or adjust the running Generix compositor without leaving your terminal, `glish` provides two built-in IPC commands in {file:glish/lisp/generix.lisp}:

- {glish:generix-eval} sends one form to the compositor and prints the result (exit `0` on success, `1` on evaluation or socket error). Pass `--live` (default, package `GENERIX.SESSION`) or `--sandbox` (isolated worker, package `CL-USER`), `--pkg` / `-p PKG`, `--socket` / `-s PATH`, and `--timeout` / `-t MS`. Supply the form as arguments, pass `-` to read from standard input, or pipe text into it.
- {glish:generix-repl} starts an interactive sub-REPL (`generix[GENERIX.SESSION]> `) with multi-line balanced Lisp forms (`... ` continuation prompt). Meta-commands switch context without restarting: `:pkg [PKG]`, `:live`, `:sandbox`, `:socket [PATH]`, `:help` (`:h`, `:?`), and `:quit` (`:q` or `Ctrl-D`) to return to `glish`. Unknown keywords such as `:foo` are evaluated as ordinary Lisp forms.

```glish
generix-eval "(package-name *package*)"
generix-eval --sandbox --pkg CL-USER "(+ 20 22)"
generix-repl --pkg GENERIX.SESSION
```

Both commands speak newline-delimited JSON-RPC 2.0 `tools/call` for {mcp:wb_eval_lisp} over the desktop's local Unix socket (`--socket`, `glish.generix:*generix-mcp-socket-path*`, `$GENERIX_MCP_SOCKET`, `$XDG_RUNTIME_DIR/generix/generix-mcp.sock`, then `/tmp/generix-mcp.sock`). On the [[inside-generix#practice|practice desktop]], point `--socket` or `GENERIX_MCP_SOCKET` at `P/run/generix/generix-mcp.sock` so you do not evaluate in your outer desktop by mistake. Because the client is pure SBCL with no sockets opened at load time, it stays image-dump safe.

## Under the hood

### Send numbers through a pipe {#numbers}

Suppose the devices draw 20 and 22 watts. In the same tab, try this pipeline.

```glish
,(list 20 22) | ,(reduce #'+ *pipe-input*)
```

Expect `42`. Now insert a program that copies its input unchanged. What type reaches the next Lisp stage?

```glish
,(list 20 22) | /usr/bin/cat | ,(mapcar #'stringp (lines))
```

Two lines containing `T`. You can get your total back by making the conversion explicit.

```glish
,(list 20 22) | /usr/bin/cat | ,(reduce #'+ (mapcar #'parse-integer (lines)))
```

In {file:glish/lisp/eval.lisp}, start with `expand-word` for the bracket experiment and `stage-supports-lisp-object-p` for the pipe. Adjacent Lisp stages can hand each other an object through `*pipe-input*`. An external process receives bytes on a file descriptor. `write-for-pipe` walks this list and prints each number on its own line. `lines` in {file:glish/lisp/builtins.lisp} reads strings on the other side. The identity program copied every byte. Putting it there changed which interface the endpoints used.

### Keep the names until the last moment

```glish
,(list (cons "Desk lamp" 20) (cons "Fan" 22)) | ,(mapcar #'cdr *pipe-input*) | ,(reduce #'+ *pipe-input*)
```

Here the middle stage can take `cdr` because it receives pairs. If an external tool needs this information, choose a representation it understands before handing it the data. A printed Lisp object makes a poor interchange format for arbitrary device names. A character such as a newline can be part of a name.

## System design

### What did Send actually do? {#send}

Leave a fresh glish prompt idle in normal shell mode. Return to [[editor#point|Editor]], put the cursor inside `(+ 20 22)` on a line by itself and press `Ctrl+Shift+G`. Expect the workspace to change, the comma to appear before the expression and glish to print `42`. The Editor's evaluation target played no part.

Trace {sym:send-to-lisp-shell} in {file:generix/apps/workbench/workbench-terminal.lisp}. It takes your selection, a form at point or the current line, trims it, adds a comma to a leading opening parenthesis and writes text plus Return to a terminal. The command {cmd:open-workbench-lisp-shell} merely opens the workspace. The child in {file:glish/lisp/main.lisp} owns the language.

The bridge checks that the active tab started the configured glish executable. A successful write means the pseudo-terminal accepted the bytes. A program running **inside** that shell can still be reading its input. Check the prompt yourself. When that program is a [[glish#remote|remote login]], the line still goes, and the status line reads **Sent to the remote shell on** followed by the host. A remote glish is a reasonable place to send a form. A remote `bash` isn't. If you need an execution result with an identity and a lifecycle, study [[cl-side2|the session protocol]] before building an integration around terminal output.

### How a tab learns it is remote {#remote-probe}

The shell can't be trusted to say where it is. A plain `bash` on the far side sends nothing, and whatever the far side does send is output that any program there can write. So {file:generix/c/term_emu.c} asks the kernel on this machine. The terminal already polls its pseudo-terminal every frame. Four times a second that poll also asks which process group holds the terminal's foreground, with `tcgetpgrp` on the controlling side. It reads the leader's name from `/proc/PID/comm`. If the name is one of the five login programs, it checks that `/proc/PID/fd/0` points at this terminal's own device and then parses `/proc/PID/cmdline` for the destination. If the leader is something else, it follows `/proc/PID/task/PID/children` through at most 32 processes and five levels looking for a login program that kept the terminal as its input.

Predict what `ssh buildbox uptime` does to the tab. It is marked for as long as the command runs, because `ssh` inherits the terminal for input even when the remote command never reads it. Now predict `echo hello | ssh buildbox cat`. The input is a pipe, so the tab stays unmarked.

The two sources have a fixed order. A login program the terminal saw for itself decides the answer, and an `OSC 7` host is used only when there is none. Output from the far side can therefore add a mark but can't remove one or change its name. A reported host is forgotten whenever the foreground login program changes, so a name left behind by a closed session doesn't stick to a local prompt.

The result reaches Lisp as ordinary terminal metadata, like a title change. {sym:terminal-remote-host} in {file:generix/lisp/terminal.lisp} returns the cached name or `NIL`, and {sym:terminal-remote-accent} returns the color for the current theme. Both are free to call from a render method. The check itself runs in C on fixed buffers, so an idle terminal still allocates nothing. The view draws the frame. {file:generix/apps/workbench/workbench-terminal.lisp} adds the tab label, the stripe and the badge.

To look at the decision for one command line without starting anything, ask from the [[repl|REPL]].

```lisp
(generix.terminal:terminal-remote-host-from-argv "ssh" '("ssh" "-p" "2222" "me@buildbox"))
(generix.terminal:terminal-remote-host-from-argv "ssh" '("ssh" "-N" "-L" "8080:localhost:80" "buildbox"))
```

Expect `"buildbox"` and `NIL`.

### Sizing the viewport before the shell starts {#viewport}

When Workbench opens a new glish tab in {file:generix/apps/workbench/workbench-terminal.lisp}, it attaches and lays out the terminal widget **before** spawning the child PTY so `glish` inherits the real column and row geometry instead of starting at a default 80×24 and immediately receiving a resize burst. Inside {file:generix/lisp/terminal.lisp}, `%term-interior-physical-bounds`, `%sync-term-metrics`, and `%resize-to-geometry` derive columns and rows from physical pixel cell sizes at the output's HiDPI scale factor so fractional scaling does not clip the right or bottom edge, while {file:generix/c/term_emu.c} preserves cursor visibility cleanly during vertical shrink.

Each new shell starts its own Lisp process. The `build-image` target in {file:glish/Makefile} saves the core uncompressed. This takes more disk space, but a new shell can map the core directly and several shells can share clean pages. To compare their memory use on Linux, add up the `Pss` entries in each process's `/proc/PID/smaps_rollup`. Adding resident sizes counts shared pages more than once.

### What the shell doesn't inherit {#inherit}

An installed desktop runs with settings meant for itself. `SBCL_HOME` names the compiler files it was built with. `LD_LIBRARY_PATH`, `GENERIX_DIR` and `GLISP_DIR` point into its own generation, and `GENERIX_HAL_BACKEND` can name the display hardware. In a new glish tab, look for the first one.

```sh
printenv SBCL_HOME || echo absent
```

Expect `absent`. Now evaluate `(sb-ext:posix-getenv "SBCL_HOME")` in the [[repl|REPL]]. An installed desktop answers with a path inside its generation. The setting stopped at the terminal, and it has to. After a system upgrade, a plain `sbcl` handed the desktop's older files stops with **core was built for runtime** before it reads your program.

Terminals, apps started from the desktop and commands typed in the Lisp Shell all leave out the names returned by {sym:desktop-only-settings} in {file:generix/lisp/async-jobs.lisp}. A path is on that list only while it points into the running generation, so an `SBCL_HOME` you set to your own build is passed on. `LILAC_DESKTOP_GENERATION` is passed on too, because programs use it to tell which desktop they are in. Helpers that the desktop runs for itself still inherit everything.

## See also

[[repl]] · [[workbench-tools]] · [[terminals]] · [[shaders]]
