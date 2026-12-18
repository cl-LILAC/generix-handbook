---
id: shell-state
title: "What survives a glish subshell?"
label: "Shell state"
precis: "Change a directory, an export and a Lisp value. Find out what reaches the next tab."
type: concept
reader: both
status: draft
part: workbench
order: 65
covers:
  - glish:cd
  - glish:export
  - glish:pwd
  - glish:unset
  - file:glish/lisp/eval.lisp
  - file:glish/lisp/env.lisp
  - file:glish/lisp/builtins.lisp
  - file:glish/lisp/line-editor.lisp
  - file:generix/apps/workbench/workbench-terminal.lisp
  - file:generix/c/term_emu.c
verified: "2026-12-18 generix@83b63cc glish@0997500"
---

# What survives a glish subshell?

You want to try a different color for the desk lamp. An external program reads the color from its environment. A Lisp preview remembers the last shade you chose. Can you put both changes in a subshell and walk away?

## A trial in parentheses {#trial}

Use a fresh disposable [[glish#prompt|glish tab]] in Workbench. Stay at the ordinary shell prompt. These probes stand in for the lamp. They print words and leave the hardware alone. Enter one line at a time.

```glish
/usr/bin/printenv HB_LAMP || echo absent
```

```glish
,(get 'hb-lamp :shade "empty")
```

Expect `absent` and `empty`. Use a clean tab with the stock setup if either name is already in use. The first probe asks an external program to look up one environment variable. If the lookup fails, `||` runs the fallback that prints `absent`. The second asks Lisp for a property of the symbol `HB-LAMP`. The comma introduces a Lisp expression. The quote passes the symbol itself to `get`.

Use {glish:cd} to move to a known directory. Then use {glish:export} to give child programs a default color.

```glish
cd /usr
```

```glish
export HB_LAMP=amber
```

Now try blue from the root directory. The **outer** parentheses group shell commands in a subshell. Each `&&` continues only if the preceding command succeeded. At the end, `setf` writes the property and returns its new value.

```glish
(cd / && pwd && export HB_LAMP=blue && /usr/bin/printenv HB_LAMP && ,(setf (get 'hb-lamp :shade) "blue"))
```

Expect three lines. The directory is `/`, the child sees `blue` and Lisp reports `blue`. Stop at the next prompt. Which of the two color probes will still say blue?

```glish
/usr/bin/printenv HB_LAMP
```

```glish
,(get 'hb-lamp :shade "empty")
```

**Amber in the child, blue in Lisp.** You can leave this tab open for the next experiment. To undo now, follow [[shell-state#undo|the cleanup steps]].

## Under the hood

### Did the process move back too? {#directory}

Could glish put the old directory back on the prompt while leaving child programs in `/`? Ask {glish:pwd} for the shell's record. Then ask an external program to check the directory it inherited.

```glish
pwd
```

```glish
/usr/bin/pwd
```

Both print `/usr`. Look up `subshell-node-p` in `eval-ast` in {file:glish/lisp/eval.lisp}. It calls `clone-shell-state` and saves the process's working directory. Why do both?

The clone in {file:glish/lisp/env.lisp} has its own variable and export tables. Inside the group, `exported-env-list` builds the environment for `printenv` from that copy. After the group, the next child gets the original tables' amber value.

Changing directories reaches further. In {file:glish/lisp/builtins.lisp}, `cd` changes the process directory before updating the shell record. Dropping the clone alone would leave the external `pwd` in `/`. The cleanup clause of `unwind-protect` tries to restore the saved directory even on an early exit. If restoration fails, the evaluator ignores the error. If the two directory checks disagree, change to a known accessible absolute path and check both again before writing relative files.

Follow `eval-lisp-source` back in the evaluator. It reads the expression in `GLISH-USER` and calls `eval` in the same Lisp image. Each use of `'hb-lamp` names the same symbol. Its property list lives on that symbol. Cloning the shell tables leaves that identity intact.

## System design

### A new tab with a familiar path {#tab}

Wait for the prompt in the first tab. Click **+ GLISH**. In the second tab try `pwd` and the [[shell-state#trial|two initial probes]]. With stock prompt reporting and a successful launch, expect `/usr`, `absent` and `empty`. Switch back to the first tab and repeat. You should find `/usr`, `amber` and `blue`.

The desktop starts both shells independently. The first shell can suggest where to start the second. At the prompt, {file:glish/lisp/line-editor.lisp} sends a terminal escape sequence called **OSC 7** carrying the directory. The emulator in {file:generix/c/term_emu.c} remembers the path. In {file:generix/apps/workbench/workbench-terminal.lisp}, `add-terminal-tab` looks for that report when no explicit directory was given. An empty report sends it back to the desktop process's directory. A failed directory change at launch can also leave the child there.

Before writing a relative filename, check `/usr/bin/pwd` in the new tab. The emulator starts with a copy of the launch path which can go stale. There's also a disagreement about escaping. At this revision glish sends the path verbatim. The emulator decodes percent escapes. A directory named `demo%20run` could suggest a different directory named `demo run`. If the path is wrong, change to the intended absolute path and verify it again.

Suppose you add a **Preview lamp** button beside **+ GLISH**. Opening a new tab in the right directory would still lose the lamp setting. Pass the color explicitly to the job or ask the user to launch it from the shell that exported the value. If a Lisp experiment needs fresh definitions, give it a fresh process. A matching path tells you where a program can look for files. It says little about which values it can see.

Try this distinction with a running program in [[jobs#second|two tabs with one stopped job]]. The second shell can start in the right directory without knowing that the job exists.

### Put the first tab back {#undo}

In the original tab, remove the property, remove the shell variable with {glish:unset} and return to the previous directory. Use `cd -` only if you made no other directory changes after the trial.

```glish
,(progn (remprop 'hb-lamp :shade) (get 'hb-lamp :shade "empty"))
```

```glish
unset HB_LAMP
```

```glish
cd -
```

Look for `empty` and the starting path. Repeat the first probe for `absent`. This leaves `/usr` as the previous directory. The Lisp symbol can still exist. Its shade is gone. Once the disposable tabs are idle, you can close them.
