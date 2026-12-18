---
id: agent-tools
title: "Which desktop can the agent reach?"
label: "MCP tools"
precis: "Trace a call to a particular buffer, then build a temporary read-only tool."
type: task
reader: both
status: draft
part: agents
order: 65
covers:
  - mcp:sys_status
  - file:generix/lisp/local-listener.lisp
  - file:generix/tests/test-local-listeners.lisp
  - mcp:wb_save_buffer
  - file:generix/apps/workbench/workbench-notes.lisp
  - cmd:open-workbench-settings
  - mcp:wb_status
  - mcp:wb_list_buffers
  - mcp:wb_read_buffer
  - mcp:wb_edit_buffer
  - mcp:wb_eval_lisp
  - mcp:wb_read_terminal
  - mcp:wb_send_to_shell
  - mcp:sys_screenshot
  - mcp:gbc_status
  - sym:register-workbench-mcp-tool
  - file:generix/lisp/session.lisp
  - file:generix/scripts/generix-mcp
  - file:generix/scripts/generix-workbench-mcp
  - file:generix/scripts/generix-gbc-mcp
  - file:generix/apps/agent-bus/bus.lisp
  - file:generix/apps/workbench/workbench-settings.lisp
  - file:generix/apps/workbench/workbench-mcp.lisp
  - file:generix/apps/gbc-studio/mcp-server.lisp
verified: "2026-12-18 generix@9e4b33b"
---

# Which desktop can the agent reach?

The [[agents-at-your-desk#receipt|Lamp packet]] described one failure. Tomorrow you'd like the agent to check the result again. With the Model Context Protocol (MCP) the agent can ask a server for a fresh observation. The question changes from "What did I send?" to "Which operations can this client request, and on what?"

## Find the right connection {#route}

Imagine the agent lists Workbench tools but says it can't see your open test. Before restarting anything, establish which launcher the harness runs. These three can all use local sockets under `$XDG_RUNTIME_DIR/generix/` and have different behaviour when a window is missing.

- {file:generix/scripts/generix-mcp} forwards requests to `generix-mcp.sock` for system and [[agent-bus|Agent Bus]] operations. {mcp:sys_screenshot} can capture the actual desktop and return an image. That can include other windows and notifications.
- {file:generix/scripts/generix-workbench-mcp} looks for `workbench-mcp.sock`. Its default auto mode can supply a built-in tool list when the live server fails to answer. A successful listing is weak evidence. Ask for {mcp:wb_status} to check a real Workbench.
- {file:generix/scripts/generix-gbc-mcp} can use `gbc-mcp.sock` or start a separate headless emulator in auto mode. If you need the running CHROMA Studio, use `--mode attach` and check `studio_attached`, `socket_path` and `mcp_transport` in {mcp:gbc_status} before changing anything. For an emulation experiment check [[studio-automation#transport|which backend answered]] as well.

## Verify the practice desktop {#practice}

On a managed desktop, [[login#identity|two sessions under the same account]] can even share a runtime directory. An agent started in your usual terminal can reach your everyday desktop even while you're looking at [[inside-generix#practice|the practice desktop]]. Keep the agent disconnected for now. Find **Temporary home** in the terminal that started `make try-desktop`. Call that exact directory `P`. The launcher gives the nested desktop its own runtime directory, `P/run`. Both desktops can run servers with the same filenames.

The practice session tries to start two servers. Either can fail. Use the Listener **inside** the fresh practice window to check them locally, one expression at a time. These forms read server state without sending a request. Check **Workbench** first.

```lisp
(and (generix.workbench:workbench-mcp-running-p) (generix.workbench::%wb-active-socket-path))
```

Check **Agent Bus** separately. If you paste both checks into the Listener in one go, the [[clipboard#line|second line never enters the field]].

```lisp
(and (generix.agent-bus:agent-bus-running-p) (generix.agent-bus:agent-bus-socket-path))
```

Now ask that same Listener for the process number of the desktop.

```lisp
(sb-posix:getpid)
```

Keep the number beside the path. For the server you need, require a complete path matching the printed temporary home and the correct suffix below. Stop on a missing, clipped or different result. A path under your usual runtime directory would put other work in reach.

- Workbench uses `P/run/generix/workbench-mcp.sock`. A dedicated practice client must launch `scripts/generix-workbench-mcp` with `--mode attach` and `--socket` followed by that absolute path.
- System tools use `P/run/generix/generix-mcp.sock`. Give `scripts/generix-mcp` the explicit `--socket` argument for that path.

Substitute the printed directory for `P`. Check the actual launcher arguments before connecting. Use only a client you trust with your account and only the one server the exercise needs. The separate runtime directory keeps the names apart. The Lisp image still has your permissions. If you can't isolate the client, use the [[agent-tools#fixture|local Lamp exercise]] instead. Disconnect the client when you finish. A new practice run gets a new path.

## Ask for one read {#read}

After verifying the Workbench path, check [[workbench#examiner|the connection settings]] before opening Workbench. Open Workbench. Have the dedicated client ask for status alone. On this build compare both `socket_path` and `server_pid` with the Listener readings before requesting a buffer list. If you're checking system tools instead, compare `server_pid` in {mcp:sys_status}. A local Studio connection exposes the same field in {mcp:gbc_status}. A headless emulator has its own process. The number identifies the current server on this machine. It doesn't identify a window or authenticate a peer, and a later process can reuse it. Even status can disclose the active file. Stop on an error or mismatch. Open `Documents/lamp.txt` in the practice profile. It contains `expected 2`. Add `actual 1` on the second line. Leave that edit unsaved. Here's a request you can give an agent. It will see some session metadata, including paths. Skip to the local experiment below to keep everything private.

> Use only the Generix Workbench tools. List the open buffers. If there's exactly one lamp.txt, read only lines 1 and 2 of it by full path. Report the path, modified flag and counts. Stop on any ambiguity. Leave the buffer and disk alone.

Expect {mcp:wb_list_buffers} to mark the buffer modified and {mcp:wb_read_buffer} to include the unsaved count. Check it against the editor. Undo the practice edits or discard the disposable buffer. A request like this limits the **task**. The same server may accept tools that change the desktop.

## Under the hood

### Give Lamp a small interface {#fixture}

How much could a tool tell the agent without showing any buffer? Try a thread-local registration in a scratch Workbench Editor buffer. Select **LIVE** and evaluate this one form with `Ctrl+Enter`. Restore your usual target afterwards. The two internal variables make this a test inside the current Lisp thread. No socket, agent or tool installation is needed.

```lisp
(let ((generix.workbench::*workbench-mcp-server* nil)
      (generix.workbench::*%wb-extra-mcp-tools* nil)
      (count 1))
  (generix.workbench:register-workbench-mcp-tool
   "wb_lamp_test" "Return the Lamp count." nil
   (lambda (app args)
     (declare (ignore app args))
     (let ((result (make-hash-table :test 'equal)))
       (setf (gethash "actual" result) count)
       result)))
  (generix.workbench:handle-workbench-mcp-json-line
   "{\"jsonrpc\":\"2.0\",\"id\":7,\"method\":\"tools/call\",\"params\":{\"name\":\"wb_lamp_test\"}}"))
```

Look for request ID 7, `isError` false and `actual` equal to 1 inside `structuredContent`. You'll see the same count encoded again for text clients. Change the binding to 2 and evaluate again. Then change only the **request's** tool name to `wb_lamp_typo`. Expect JSON-RPC error `-32602`. No handler ran on that last call.

In {file:generix/apps/workbench/workbench-mcp.lisp}, {sym:register-workbench-mcp-tool} installs a description and a function. The handler receives an app, which can be absent, and a hash table of arguments. Here the function closes over the count. The response carries only the result. The temporary registration ends when the `let` unwinds. Keep those bindings. Global registration would expose a new handler to callers of this Workbench service. Use a fresh name because built-ins take precedence at dispatch.

### Follow the real call {#dispatch}

The synchronous exercise starts after transport. In the live path a socket worker reads a line. `%wb-call-in-context` serialises dispatch with a lock and can send the work through a running session's compositor mailbox. Keep handlers short. Even a read that takes seconds can hold up the desktop.

To predict the target, start with `%resolve-mcp-workbench`. A request can provide an explicit app. A socket server started from Settings can have its own app. If that app has closed, status reports `no_workbench` even when another Workbench is visible. A [[workbench#stow|stowed Workbench]] is still live. With no explicit target, server association or Lisp override, the resolver looks for the session Workbench, then an entry in the live table. Focus alone doesn't choose.

Try a second `lamp.txt` from another directory. `%wb-find-buffer` tries a full path, then exact name, case-insensitive name and finally the filename. Two matches at the same step give invalid parameters (`-32602`). Omit the name and the tool can fall back to the first document if the Editor has no active buffer. Keep using the full path.

{mcp:wb_edit_buffer} changes a local Editor buffer immediately, either in full or by a one-based inclusive line range. Saving can be requested with the edit or separately through {mcp:wb_save_buffer}. There's no expected revision. A series of calls holds no lock across the conversation. Check the text again if somebody is editing.

What if Lamp is a [[notes#clock|Switchyard note]]? An open note can appear among the documents. Look for `remote_note` in the listing or read result. Both Editor write tools reject remote notes before touching the buffer, even with `save` off or `force` on. In {file:generix/apps/workbench/workbench-notes.lisp}, an ordinary edit can start the journal and sync timer. Skipping the explicit save alone wouldn't prevent publication. Review remote edits in Notes.

The same distinction matters for input. {mcp:wb_read_terminal} reads a Workbench terminal view. {mcp:wb_send_to_shell} can enter a mode to get a view and **appends Return by default**. The default kind is the Lisp shell. Use `"kind":"terminal"` for the other terminal and `"newline":false` to suppress the added Return. Embedded line breaks still matter. Neither kind addresses a [[terminals|SIDE2 session]] by number.

## System design

### Diagnose a missing server {#failure}

1. If status reports `no_workbench`, the tool ran far enough to look for an app. Check which Workbench started the server. If that window has closed, reopen Workbench and restart the server from the intended window's Settings before repeating the read. A JSON-RPC success envelope can carry a tool result with `isError` true.
2. If the launcher reports the server isn't running, compare `GENERIX_WORKBENCH_MCP_SOCKET` and the runtime directory in both processes. Check **glish & Logs** under {cmd:open-workbench-settings}. The **Workbench MCP Server** row has **START** and **STOP**. Use START only when ready to expose the service. It restarts the service in this Lisp image and associates this app. If another process owns the address, expect **MCP start failed** and **STOPPED**. See the callback in {file:generix/apps/workbench/workbench-settings.lisp}. Never remove a socket by hand to get past this message.
3. If a write timed out, inspect the destination before any retry. In the auto launcher, `query_live_socket` can return the same empty result for a missing socket and for a timeout after a successful send. The generic error message cannot settle which happened.

Look at session startup and teardown in {file:generix/lisp/session.lisp}. A normal interactive session attempts to start the Workbench service even before you open the window. Session destruction stops it. Closing the editor and stopping the server are different operations. The system bus has its own lifecycle in {file:generix/apps/agent-bus/bus.lisp}, and CHROMA Studio reports its own attachment in {file:generix/apps/gbc-studio/mcp-server.lisp}.

How can you tell a dead server from a busy one? Trace `clear-stale-socket` in {file:generix/lisp/local-listener.lisp}. A name can survive a crash. Each of these servers and the Nyxt event listener checks that the name is a socket owned by this account. A refused connection lets the new listener reclaim that same socket. A successful connection or an inconclusive error leaves it alone. The empty `.lock` file serializes setup across processes. It can remain even after a clean exit. On shutdown, compare the device and inode before removing the name. In {file:generix/tests/test-local-listeners.lisp}, another listener takes the old name before the first stops. Which connection should still succeed?

Try to predict whether closing every Workbench window prevents Lisp evaluation. Follow {mcp:wb_eval_lisp} to `%tool-wb-eval-lisp`. It ignores the app argument. It defaults to the sandbox, but accepts `live` and can run Lisp in the desktop image even when a status call reports `no_workbench`. A timeout can leave earlier changes in place.

For Lamp, decide how much access the next observation deserves. A reviewed packet gives a recipient one reading. A purpose-built tool could return one count per call. Adding that tool to a server that already offers editor, shell and evaluation operations leaves those other operations available. Enforcing a count-only interface requires restricting what that client can actually call.
