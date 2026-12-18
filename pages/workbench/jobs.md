---
id: jobs
title: "Which tab can resume my job?"
label: "Stopped jobs"
precis: "Stop a reader mid-conversation. Find the shell that can give it the keyboard again."
type: task
reader: both
status: draft
part: workbench
order: 67
covers:
  - glish:jobs
  - glish:fg
  - glish:bg
  - glish:wait
  - file:glish/lisp/jobs.lisp
  - file:glish/lisp/builtins.lisp
  - file:glish/lisp/line-editor.lisp
  - file:glish/lisp/prompt.lisp
  - file:glish/lisp/main.lisp
  - file:glish/lisp/eval.lisp
  - file:glish/c/glish_spawn.c
  - file:generix/lisp/terminal.lisp
verified: "2026-12-18 generix@83b63cc glish@0997500"
---

# Which tab can resume my job?

You press `Ctrl+Z` in a terminal. The shell prints `Stopped` and offers another prompt. Is it safe to start the program again? The first copy could still have your half-written message in memory.

**At the original glish prompt, run `jobs -l`.** Match the command and its state. If the row says `[3]` and you want to interact with that program again, use `fg %3` there. When the row is missing, check the tab before trying another number. A different shell can have its own job 3.

## Get a line back {#reader}

Try this in a fresh disposable [[glish#prompt|glish tab]] in Workbench. Press `Ctrl+5` and choose **+ GLISH**. Call this tab A. Use the stock Linux setup with `/usr/bin/cat`. Click in the terminal and enter one line at a time. Start with {glish:jobs}.

```glish
jobs -l
```

Expect no rows. If you see any, leave that shell alone and start fresh. Now run a reader that numbers its input lines. The final `&` lets you keep the prompt.

```glish
/usr/bin/cat -n &
```

```glish
jobs -l
```

If you catch it `Running`, ask again. Look for a line like this one. Your second number will vary.

```text
[1] 4812 Stopped   /usr/bin/cat -n
```

Job 1 tried to read from the terminal in the background. Linux stopped it. Give it the foreground with {glish:fg}.

```glish
fg %1
```

Once glish prints the command and leaves you without a prompt, type `echo amber` and press Enter. Look for a numbered line containing the **whole** phrase, including `echo`. The reader got those words. The shell would have printed only `amber`.

Press `Ctrl+Z`. Expect `[1]+ Stopped` and the prompt again. Check `jobs -l`. Both numbers should be unchanged. Leave A open.

### Can a second tab help? {#second}

Choose **+ GLISH** again. In this fresh tab B, check `jobs -l`. Only if the table is empty, try `fg %1`. Expect `no such job`. Even a [[shell-state#tab|matching directory]] gives B no handle on A's reader.

Return to A, verify the stopped row and try {glish:bg}.

```glish
bg %1
```

Check `jobs -l` again. The shell announced a restart. The reader still needs input and stops again. A calculation reading from a file might finish in the background. This reader needs the terminal.

### One job left. Which one? {#count}

Give A a second reader. This one numbers only nonempty lines.

```glish
/usr/bin/cat -b &
```

Wait until `jobs -l` shows both readers stopped, `[1]` with `-n` and `[2]` with `-b`. Use `fg %1` again. Type `echo blue` and press Enter. Predict the line number before looking.

**Line 2** means the first reader kept its place through both stops. On the empty line immediately after the numbered reply, press `Ctrl+D` once. This gives the reader end of input. At an empty shell prompt the same key can exit glish. If you already see a prompt, skip the keystroke.

Look at the stock prompt. It should show `[1]`. Ask `jobs -l` before deciding what to resume. Its only row begins with `[2]`. The prompt counts jobs. The row identifies one. Confirm that the remaining command ends in `-b`. For a Lisp view, try the next probe before finishing.

## Under the hood

### Ask the shell that owns the table {#table}

To repeat the exercise without a desktop, run `make try-jobs` from the Handbook checkout. Point `GENERIX_GLISH_BIN` at the built `glish` executable beside `libglish_spawn.so`. The test uses two private Linux terminals and checks which process group is in front. It can catch a shell mistake. It can't tell you whether Workbench intercepted a key.

Enter this at A's ordinary glish prompt, including the comma.

```glish
,(mapcar #'glish.jobs:job-id (glish.jobs:list-jobs))
```

Expect `2`. The expression returns a list of job IDs. The shell prints one element per line. The line editor in {file:glish/lisp/line-editor.lisp} takes the length of that same list and passes it to the jobs segment in {file:glish/lisp/prompt.lisp}. That's how the prompt got `1`.

Finish the reader in A.

```glish
fg %2
```

Type `echo green` and press Enter. Expect line 1. Press `Ctrl+D` once on the empty line while the reader still has the terminal. Check `jobs -l` for an empty table. You can now close the disposable tabs or keep A for one more experiment.

### Where did the exit status go? {#wait}

Use A with the empty table. Enter the first command as a single line so glish gets no intervening prompt. It launches a child that immediately exits with status 7 and uses {glish:wait} to collect the result.

```glish
/bin/sh -c 'exit 7' & wait %1
```

```glish
echo $?
```

Expect `7`. Try collecting it again.

```glish
wait %1
```

```glish
echo $?
```

Expect `127`. Job 1 was available for reuse when the table emptied. The first wait consumed the new entry. The second found no such job. There's another way to lose the entry. Before each prompt, {file:glish/lisp/main.lisp} calls `notify-completed-jobs`. A fast background command can earn a `Done (7)` notice and disappear before you type a separate wait.

Avoid `wait %1` on a stopped reader. An explicit wait can block waiting for exit without ever continuing the job. Use `fg` to give a reader input again. After the two status checks you can close A.

## System design

### Who actually gets the keystrokes? {#control}

In {file:generix/lisp/terminal.lisp}, follow `terminal-encode-key`. With ordinary terminal settings, `Ctrl+Z` becomes byte 26. Linux interprets it as a request to suspend the terminal's **foreground process group**, the set of processes currently sharing control of that terminal. The other stop in the exercise comes from a background group trying to read. The two signals are `SIGTSTP` and `SIGTTIN`. The external child starts with normal handling for both in {file:glish/c/glish_spawn.c}.

A **job** is glish's record connecting a short ID and command to a process group, member processes and their state. The second number in the long listing is the group ID. A pipeline of external programs can share one group and one row. The asynchronous branch of `eval-ast` in {file:glish/lisp/eval.lisp} also supports work on a Lisp thread. The thread itself gets no such row. An empty table answers a narrower question than “Is anything running?”

Follow `fg` and `bg` from {file:glish/lisp/builtins.lisp} to {file:glish/lisp/jobs.lisp}. Both ask the group to continue. Only `continue-job-foreground` first hands it the terminal. The foreground wait gives control back to glish on a stop or exit. A stopped foreground command gets a job entry if it needs one. That's why the same recovery works when you started a program without `&`.

If you're looking at a [[terminals#close|SIDE2 pane]], the server can keep a terminal alive across changes to the layout. To resume a glish job there you need the original shell still running in that terminal and a chance to type at its prompt. Opening another shell on the same host repeats the tab B experiment. A [[terminal-read#receipt|SIDE2 wait]] can succeed on an agent report while the shell still has a stopped child. For a decision about that child, look for the job row or its completion status.
