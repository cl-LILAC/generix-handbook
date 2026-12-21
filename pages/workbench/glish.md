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
  - file:generix/apps/workbench/workbench-terminal.lisp
  - file:generix/lisp/terminal.lisp
  - setting:terminal-typing-juice
  - file:glish/lisp/main.lisp
  - file:glish/Makefile
  - file:glish/lisp/line-editor.lisp
  - file:glish/lisp/eval.lisp
  - file:glish/lisp/builtins.lisp
  - cmd:open-workbench-terminal
verified: "2026-12-21 generix@8c628f2 glish@29dd568"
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

The bridge checks that the active tab started the configured glish executable. A successful write means the pseudo-terminal accepted the bytes. A program running **inside** that shell can still be reading its input. Check the prompt yourself. If you need an execution result with an identity and a lifecycle, study [[cl-side2|the session protocol]] before building an integration around terminal output.

Each new shell starts its own Lisp process. The `build-image` target in {file:glish/Makefile} saves the core uncompressed. This takes more disk space, but a new shell can map the core directly and several shells can share clean pages. To compare their memory use on Linux, add up the `Pss` entries in each process's `/proc/PID/smaps_rollup`. Adding resident sizes counts shared pages more than once.

## See also

[[repl]] · [[workbench-tools]] · [[terminals]] · [[shaders]]
