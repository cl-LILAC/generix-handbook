---
id: rescue
title: "Find a SIDE2 terminal without the desktop"
label: "The SIDE2 console"
precis: "Reach an existing job from a text login, read its history and leave it running."
type: task
reader: both
status: draft
part: agents
order: 44
covers:
  - cli:side2d tui
  - cli:side2d ctl space
  - cli:side2d ctl tab
  - cli:side2d ctl shell
  - cli:side2d ctl term-list
  - file:side2d/rust/crates/side2-cli/src/tui.rs
  - file:side2d/rust/crates/side2-core/src/fs_util.rs
  - file:side2d/rust/crates/side2-cli/src/ctl.rs
  - file:side2d/rust/crates/side2-net/src/server.rs
  - file:side2d/rust/crates/side2-net/src/fleet.rs
  - file:generix/apps/side2/side2-client.lisp
verified: "2026-12-21 generix@83b63cc side2d@ae26cd9"
---

# Find a SIDE2 terminal without the desktop

The desktop is gone. You have a text login on the same machine. In the SIDE2 space **Bench** you left a job in **Proof** and a monitor in **Watch**. You want the first line of Proof's output. The last thing you want to send the job is a stray Return.

The console is another client of the running daemon. You can get there even if Generix won't start. The route below assumes a **local SIDE2 terminal**. For a job started elsewhere, check [[terminals#external|which terminal you launched]].

## Find the number before attaching {#address}

Use the same account, a private screen and the unified `side2d` executable. Replace `PATH` below with the known binary control socket for that daemon. With the stock setup look for `side2/side2d.sock` under `XDG_RUNTIME_DIR`. When both `SIDE2_SOCKET` and `XDG_RUNTIME_DIR` are unset, `default_socket` checks a private, user-owned `/run/user/<uid>/side2/side2d.sock` before falling back to `/tmp/side2/side2d.sock`. An explicit `SIDE2_SOCKET` can point elsewhere. The desktop's `ws.sock` speaks a different protocol.

First take an inventory. These examples use invented numbers. You can [[rescue#practice|rehearse the route privately]] without a running desktop.

```text
side2d ctl --socket PATH tab ls
7   space=2   Proof   nodes=1
8   space=2   Watch   nodes=1

side2d ctl --socket PATH shell ls --tab 7
41  tab=7  index=0  active=1  alive=1  Proof

side2d ctl --socket PATH term-list
41 80x24 running
42 80x24 running
```

1. Find the title with {cli:side2d ctl tab} using `ls`. The first number is the **tab**. If the title repeats, use {cli:side2d ctl space} with `ls` to match the space number to its name and working directory.
2. Give that tab number to {cli:side2d ctl shell} with `ls --tab`. The first number now names a **terminal session**. With several panes, `active=1` marks the selected pane inside that tab. Both tabs can have an active pane.
3. Check the grid and process with {cli:side2d ctl term-list}. A terminal can outlive its tab. If you have the session number for one of those, you can still go straight to it. A living process can be [[terminal-read#evidence|waiting for input]].

**Stop before attaching** if the socket or host is uncertain, the inventory looks unfamiliar or the machine restarted. Check for [[terminal-read#evidence|pending recovery]] first. Opening a missing session can start a replacement process. Even a read-only attach can clear the terminal's unread and attention flags. Keep to the inventory if those signals matter.

## Get in and back out {#keys}

**For a remote job, stop here.** On older consoles a failed `--host` request can attach you to a [[rescue#host|local job with the same number]]. Don't add a peer name to the example below.

For the known local job, use {cli:side2d tui} with **41**. This opens a direct view with the sidebar hidden. Leave off `--session 41` to start from the workspace selection instead. That can open another terminal immediately.

```text
side2d tui --socket PATH --session 41 --readonly --no-resize
```

Check the bottom line for `[SIDE2] local > Bench > Proof (#41)`, `[NO-RESIZE]` and `[RO]`. Wait for notices to clear. Widen the console if the line is cut off. **Local** means the daemon at the socket you chose.

Press `Ctrl+]`, release it, then press the indicated key. The console shows `[PREFIX ^]]` while it waits. Start in the live view.

| Keys | What to look for |
|---|---|
| `Ctrl+] [` | `[SCROLL` and an offset. With no history you stay live. |
| `g` in scrollback | The oldest retained rows. Use `k` for older and `j` for newer. |
| Page Up, Page Down, Home, End and the arrows in scrollback | The same moves by page, to either end, and by line. |
| `q` in scrollback | Back to live output. Reaching the bottom can also return you to live input. |
| `Ctrl+] s` | Focus the sidebar. Move down with `j`, up with `k`. Space folds or opens a space. |
| Return on a terminal row | Attach and return to the grid. Escape leaves the sidebar without choosing. |
| `Ctrl+] b` | Toggle the sidebar. Hiding it gives the grid more room. |
| `Ctrl+] p` or `Ctrl+] n` | Previous or next terminal tab, even across spaces. |
| `Ctrl+] o` | Cycle terminal panes within the current tab. |
| `Ctrl+] l` | Redraw a garbled display. This uses a lowercase L. |
| `Ctrl+] Ctrl+]` | Send one literal prefix byte to a writable live terminal. |
| `Ctrl+] ?` | Help. Press Space once to dismiss it. |
| `Ctrl+] d` | Detach from the live view and return to the outer shell. |

For Proof, enter scrollback, wait for **SCROLL**, press `g` and read the first line. Press `q` once to get back, then detach. In scrollback the console handles `d` itself as half a page down. Leave that mode before trying the detach sequence.

**Where did the prompt go?** The console reserves one row for status. At 80 columns by 24 rows it can show only the top 23 rows of an unchanged 80 by 24 grid, even with the sidebar hidden. Try a taller terminal. Below 56 columns the sidebar can have keyboard focus while its rows are invisible. Check for **SIDEBAR** and use Escape.

**Before taking over**, coordinate with anyone else using the job. Recheck the host and number, then reconnect without `--readonly`, keeping `--no-resize`. A visible sidebar can leave focus in the grid. Look for **SIDEBAR** before using its keys. In a writable live grid plain `q`, Return and `Ctrl+C` go to the terminal.

In the sidebar `q` detaches and `n` creates a shell tab. Avoid `x` even on an indented pane. It asks to close the **whole tab**. Answer `N` to cancel.

## Under the hood

### Who gets the letter q? {#practice}

From a Handbook checkout on Linux, use Python 3 and a built `../side2d/build/side2d` or set `SIDE2D` to its full path. The exercise starts a disposable daemon with private Unix sockets, an empty fleet and two programs that count input lines. It drives the real console through a simulated 100 by 30 terminal. No typing is required.

```sh
python3 tests/rescue.py
```

Predict two results. Which tab will open on the second visit if the first visitor leaves Proof on screen? If the console announces **PTY resize enabled**, which grid dimensions will the daemon report?

- **First visit.** Watch is selected. The fixture uses `Ctrl+] s`, `k` and Return to attach Proof. It finds `start of Proof` with `g` in scrollback and leaves with `q`. A line typed in the live view gets no reply. `Ctrl+] c` requests a shell and gets **read-only mode**. Both programs remain at 80 by 24.
- **Second visit.** Watch opens again. The visitor takes `Ctrl+] p` to Proof and presses `Ctrl+] R` with a capital R. The notice says **PTY resize enabled**. Both grids stay at 80 by 24.
- **Missing peer.** The exercise repeats the read-only attach with an invented host. Expect an error before the [[rescue#host|first terminal frame]].
- **Writable visit.** The visitor goes directly to Proof with `--no-resize`. Plain `q` followed by Return produces `receipt 1 <q>`. The same resize toggle now gives Proof **100 by 29**. After detaching it stays that size. Watch keeps its original grid.

Read `run_tui_inner` in {file:side2d/rust/crates/side2-cli/src/tui.rs}. Scrollback first asks the daemon how many rows it holds, then reads the newest screenful. An earlier console asked for the wrong end of a long history and showed nothing recent. If the console is killed with a signal such as `SIGTERM` or `SIGHUP`, it restores your terminal settings before it exits, with status 128 plus the signal number. The outer shell stays usable. Scrollback and the sidebar get a chance to consume input before the live grid does. The live branch peels out the prefix byte `0x1d` and sends ordinary bytes as `TerminalInputBytes` when writable. Help consumes a single byte to dismiss itself. A pasted string can dismiss help and send the rest straight to the program.

Now check the resize guard in `run_tui_inner`. Either `--readonly` or `--no-resize` blocks a resize. The first visit used only `--readonly`. The second started with both. `Ctrl+] R` flips only the no-resize flag and reports its new value. The read-only check still holds. In a writable console, enabling resize takes effect immediately. Disabling it stops further requests from this client. To restore a size, arrange for the [[terminals#size|client with the intended dimensions]] to claim it again.

### What changed on the daemon? {#attach}

Compare the inventory requests in {file:side2d/rust/crates/side2-cli/src/ctl.rs} with `switch_session` in the console. The latter asks for a frame with `TerminalAttach`. In {file:side2d/rust/crates/side2-net/src/server.rs}, the handler can attempt pending recovery. A separate agent report can still say **blocked**.

The console remembers its own current tab. Moving to Proof with the previous-tab shortcut sends no workspace tab selection. Choosing an indented shell row in a writable sidebar can request a new active pane for that tab. Look for `TabUpdateIfRevision`. The console can attach even if that [[two-writers#calls|shared edit]] fails. A view of the requested shell alone gives you no receipt for the edit.

## System design

### Which host answered? {#host}

Imagine two machines with session 41. You name the second machine with `--host` and see a familiar prompt. How could you still have the first machine's shell?

The missing-peer case in the exercise asks the private daemon for an invented fleet member and the number of Proof. In {file:side2d/rust/crates/side2-net/src/fleet.rs}, `bind_client` looks up the member in memory. With no such peer the bind fails. The console at the reviewed revision could fall back to local and apply the requested number there. You could see **unknown fleet peer** alongside Proof's output and **SPACES @local** in the sidebar.

If the console still shows a grid after a bind error, detach with `Ctrl+] d` before typing into the grid. If you have an authorised text login on the [[fleet#identity|intended machine]], take the inventory there through that machine's own control socket. Confirm the job and use the local procedure from that login. If all you have is the failed fleet route, leave the job alone until you can verify the destination.

The updated console requires an acknowledgement of `FleetBind` before continuing. On failure it exits with an error. The starting session number applies only to the starting host. When you choose another host later, its own active tab determines the initial view. The exercise checks the updated behaviour by asking for an absent peer with a valid local session number. Even a read-only fallback would clear attention on the wrong job.

Finally, if the console works while Generix can't connect, compare the two entrances. The console uses the binary socket selected in {file:side2d/rust/crates/side2-core/src/fs_util.rs}. The desktop's `side2-connect` in {file:generix/apps/side2/side2-client.lisp} requires [[cl-side2#welcome|WebSocket v2]]. A healthy console gives you a way to finish reading while you investigate the desktop connection. Keep the daemon holding the job running.
