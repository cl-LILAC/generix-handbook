---
id: command-lines
title: "Why does the daemon reject a command its own client accepts?"
label: "Reading a command line"
precis: "Predict where the first word goes before you blame the fleet or restart a service."
type: concept
reader: both
status: draft
part: agents
order: 42
covers:
  - file:side2d/rust/crates/side2d/src/main.rs
  - file:side2d/rust/crates/side2-cli/src/ctl.rs
  - file:side2d/rust/crates/side2-cli/src/ctl/nanocoder.rs
  - file:side2d/rust/crates/side2-net/src/server.rs
  - file:glish/lisp/builtins.lisp
  - file:glish/lisp/eval.lisp
  - file:glish/lisp/side2.lisp
  - file:glish/glish.asd
verified: "2026-12-21 generix@83b63cc side2d@ae26cd9 glish@0997500"
---

# Why does the daemon reject a command its own client accepts?

A colleague can list the peers on a machine. Your copy of the same program reports `unknown option fleet`. If you spend the next hour checking whether the remote machine is up, you won't get any closer to the answer. Your request never reached the local daemon.

## Three spellings, one program {#try}

Here are three lines someone might send you. Read them on paper. A real fleet report can contain host names and connection details. The practice exercise uses an empty fleet.

```text
side2ctl fleet list
side2d ctl fleet list
side2d fleet list
```

The first two ask the control client to list peers. The third hands `fleet` to the part of the program that parses daemon startup options. It rejects that word. Now substitute `status` for `fleet list` in all three lines. **All three spellings work** with this build and a reachable daemon. Someone who got used to the shorter form for status could reasonably expect the same trick to work for fleet.

Try the comparison in a Handbook checkout with Python 3 and the unified `side2d/build/side2d` binary built in the neighboring checkout. You can supply the full path in `SIDE2D`. The launcher starts a fresh local daemon, makes a temporary link named `side2ctl` to the same executable, supplies a private socket to both control calls and checks the failure separately.

```sh
make try-routing
```

Both control clients should print `no fleet peers`. That's a successful question with an empty answer. The final line should include `unknown option fleet`. A failure to connect to a socket would be a third result, one step further along than an option error.

Two more commands are worth knowing when the daemon itself is the question. `side2ctl stats` prints how long the daemon's single event loop has been taking: the median, the slowest one in a hundred, the worst, and which kind of work was slowest. A terminal that feels sticky on every client at once usually shows up there. `side2d updater unquarantine --sha256 <digest>` lifts the mark that stops a build from being installed again after a failed upgrade. An upgrade that was merely interrupted no longer earns that mark. Run `side2d updater resume` and it works out from what is installed and running whether to finish, abandon or undo the upgrade.

To look up the next surprise, search the Handbook index for `fleet`. Choose {cli:side2d ctl fleet} and compare {cli:side2d ctl status}. The index names the entry point. Some verbs take more arguments or make changes. Follow the source link before trying an unfamiliar one.

## Preview the two Nanocoder files {#nanocoder}

The first preview shows the status hooks. The second shows the stdio server for SIDE2 tools. Run these in the intended project with a trusted, installed SIDE2 client. Both previews leave your files untouched.

```sh
side2ctl hook-install nanocoder --dry-run
side2ctl mcp-install nanocoder --dry-run
```

Check for `agents.config.json` on the first line of the first preview and `.mcp.json` on the second preview. The directory follows `NANOCODER_CONFIG_DIR` or the `nanocoder` subdirectory of your XDG configuration home. Check any warning about project overrides before changing user settings. If the client rejects the harness, check which version is installed.

To install, back up the two private files, repeat the commands without `--dry-run` and restart Nanocoder. Keep a disabled server disabled unless you intend to enable it. Restore the backups to undo the change. If the installers created a file and you added settings later, remove only the generated entries.

{cli:side2d ctl hook-install} and {cli:side2d ctl mcp-install} share the merge routines in {file:side2d/rust/crates/side2-cli/src/ctl/nanocoder.rs}. A hook reports only when it has a SIDE2 session and socket. Starting Nanocoder outside SIDE2 should still accept a prompt. To distinguish a native wait from a tool call, [[side2#nanocoder|check the terminal and the question panel]].

## Under the hood

### Read the program name too {#binary}

Open {file:side2d/rust/crates/side2d/src/main.rs}. At `main`, `argv[0]` supplies the name the caller used. The program looks at the last component. In the practice exercise the executable behind the temporary link never changed.

1. Called as `side2ctl`, it handles a few special cases, then goes to `run_ctl_main`. Called as `side2`, it heads to the text interface. Those last three letters change what will read your arguments.
2. Called as `side2d`, it checks its own subcommands. `ctl` rebuilds the argument list, removing that one word. The control client now sees `fleet` as its first command.
3. For short forms, find `is_ctl_subcmd`. There's a list of names. `status`, {cli:side2d ctl activity|activity} and {cli:side2d ctl recover-sessions|recover-sessions} are in it. `fleet` and {cli:side2d ctl term-rename|term-rename} are missing. The program still has some special cases of its own, including `tui`. Otherwise it hands the original arguments to `run_daemon_main` in {file:side2d/rust/crates/side2-net/src/server.rs}.

### Find the first operation that can fail {#handshake}

In {file:side2d/rust/crates/side2-cli/src/ctl.rs}, search for `run_ctl_main`. This client parses socket options **before** reading the command. So the practice launcher puts `--socket` and its temporary path after `ctl` and before `fleet`. The control socket carries binary IPC. [[cl-side2#welcome|Generix connects with WebSocket v2]] instead. A successful report from one connection leaves the other to be checked.

Find the two comparisons with `fleet`. The first helps pick a protocol revision for the greeting. The later branch handles the subcommand. `list` sends `FleetPeersList` and waits for a listing. Only there can the client discover an empty fleet. [[fleet#status|A disconnected peer]] would still be an entry.

## System design

### Two copies of the same decision {#duplicates}

The handler knows how to list peers. An earlier dispatch table separately decides which words can reach it without `ctl`. There are good reasons to reserve some words for the daemon. But adding a new client command doesn't force a decision about its short form.

Try reviewing a proposed fix. A patch adds `fleet` to the help string. Which of our three results changes? None. A patch adds it to `is_ctl_subcmd`. Now the third line should agree with the first two. To keep the spellings independent by design, test the rejection as well as the success. The Handbook compares the dispatch lists in `make commands-test`, while `make try-routing` checks an actual binary. Neither tells you which executable a colleague has on their path.

### Before the program even starts {#shell}

Inside [[glish#prompt|glish]], {glish:which} searches the executable path. {glish:type} also checks aliases, functions and builtins. Can it always tell you what will run? Here's a counterexample from the reviewed build. Start a **new glish process** with this one command from a normal shell. The temporary function exists only in that process.

```sh
glish -c 'echo() { printf SHADOW; }; type echo; echo Hello'
```

Our copy prints `echo is a shell function`, followed by **Hello**. The function would have printed **SHADOW**. In {file:glish/lisp/builtins.lisp} the query checks shell functions before builtins. In {file:glish/lisp/eval.lisp} the evaluator checks a `defcmd` entry, then a builtin, then a shell function. Here {glish:echo} wins.

The same split affects discovery of optional commands. {glish:side2-spaces} and {glish:side2-sessions} are defined in {file:glish/lisp/side2.lisp}, part of the optional `glish/side2` system in {file:glish/glish.asd}. The `type` builtin doesn't consult that table. The entry's presence in this book proves where it's declared. Which table does the process in front of you actually use?

If you're changing glish, a promising starting point is a shared resolver that returns both the chosen command and its kind. Keep `which` useful for the narrower question about executable files. The SIDE2 example needed an explicit list of shortcuts. This one needs the explanation to agree with execution.
