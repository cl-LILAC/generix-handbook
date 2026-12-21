---
id: session-focus
title: "Which window will the agent focus?"
label: "Finding a window"
precis: "Follow a window across Activities and predict which title match wins."
type: task
reader: both
status: draft
part: agents
order: 67
covers:
  - mcp:sys_status
  - mcp:sys_list_apps
  - mcp:sys_list_windows
  - mcp:sys_focus_window
  - mcp:sys_launch_app
  - mcp:sys_screenshot
  - cmd:switch-activity
  - cmd:focus-window
  - cmd:open-inspector
  - cmd:toggle-shade-window
  - sym:dispatch-bus-mcp-request
  - sym:desktop-call
  - sym:%session-enqueue-eval
  - sym:engine-list-all-active-surfaces
  - sym:window-json
  - sym:mcp-window-id
  - sym:%find-window-by-title
  - sym:focus-target
  - sym:reveal-window
  - sym:%sync-focus-to-backend
  - file:generix/scripts/generix-mcp
  - file:generix/apps/agent-bus/bus.lisp
  - file:generix/lisp/session-workspace.lisp
  - file:generix/lisp/session.lisp
  - file:generix/lisp/session-input.lisp
verified: "2026-12-18 generix@83b63cc"
---

# Which window will the agent focus?

An agent says it found your app. You're still looking at the wrong window. Ask it for the **window ID and workspace**. If it can only give you the app name and title, it may have found the app in the catalogue. It can do that even with every window closed.

## Follow Lamp to another Activity {#receipts}

Here's a paper exercise. Lamp is a made-up tool with a test panel and a separate log viewer. You want the panel. You're on DEV. The agent has the [[agent-tools#route|system connection]]. What could you learn before letting it change anything?

These are three complete requests, one per line. A client sends them in order. The numbers 101 to 103 match each reply to its question.

```json
{"jsonrpc":"2.0","id":101,"method":"tools/call","params":{"name":"sys_status","arguments":{}}}
{"jsonrpc":"2.0","id":102,"method":"tools/call","params":{"name":"sys_list_apps","arguments":{}}}
{"jsonrpc":"2.0","id":103,"method":"tools/call","params":{"name":"sys_list_windows","arguments":{}}}
```

1. {mcp:sys_status} reports `workspace` and `activity` both equal to `"dev"`, one output and `window_count` of 2 in our example. The count includes other Activities. This reply also carries the app catalogue, focused window ID and a merge queue summary.
2. {mcp:sys_list_apps} returns the app list under `apps`. Here it contains one entry with `name` equal to `"lamp"` and `title` equal to `"Lamp"`. You can skip this second request if you already have the first reply.
3. {mcp:sys_list_windows} supplies the missing evidence. Here are selected fields from `result.structuredContent` for request 103.

```json
{
  "windows": [
    {"id":1,"surface_id":"4294967297","title":"Lamp log","base_title":"Lamp log","app":"lamp-log","kind":"foreign","floating":false,"focused":false,"workspace":"dev"},
    {"id":2,"surface_id":"9223372036854775809","title":"Lamp — bench","base_title":"Lamp","app":"lamp","kind":"native","floating":true,"focused":false,"workspace":"web"}
  ]
}
```

The viewer is a Wayland client in our example. The panel is a native Generix window showing the current bench in its title. Both occupy space managed by Generix. Only Lamp has a registered Generix constructor here. The window rows include the implementation kind, geometry, output and parking state. An app name or a changing title alone is a poor way to infer it.

**Choose window 2.** Request 104 changes keyboard focus and can change what you see across displays. Finish typing first. Ask the agent to stop after the focus request.

```json
{"jsonrpc":"2.0","id":104,"method":"tools/call","params":{"name":"sys_focus_window","arguments":{"id":2}}}
```

{mcp:sys_focus_window} follows the panel to WEB. The panel stays there. Expect a single window row back. Compare its `id` and `surface_id` with the listing. A fresh status should say `web`. Look at the focus decoration yourself before typing. Look for `focused` true and compare the returned ID with `focused_window_id` in status. Focus can change again between two requests. To return to the log, check the rows again and focus the viewer on DEV. That restores your place but can change the order of recently used windows.

## Try it with your Inspector {#practice}

First [[agent-tools#practice|verify the practice Agent Bus socket]] and the dedicated client’s explicit path. Skip this exercise if either is uncertain. Window titles from **every** Activity can reach that client, including names of unrelated documents. Stay with the paper example on a private desktop.

Keep the Listener on DEV. In the inner **λ → Meta-Run...** enter `>open-inspector` and press Return. Use the menu button at the left of the Inspector title bar and choose **Move to Activity → Web**. Expect the Listener to expand and lose the Inspector row. Stay on DEV. Use the [[windows#two-windows|inner window menu]] throughout. An outer Generix keeps Super shortcuts and can move the entire practice window.

> Use only system status and the window list. Find exactly one window with app object-inspector on WEB. Tell me its title, workspace and both IDs. Stop there if anything is missing or ambiguous. Wait for me before changing focus.

Compare the report with the window you moved. When ready, have the client list again and focus that same row by its current small integer ID once, provided both IDs and the workspace still match. Check WEB and the Inspector. The instruction to wait is an agreement with the client. The system tool itself has no confirmation prompt.

To restore your layout, use the Inspector title bar menu to choose **Move to Activity → Dev**, then click **DEV** on the inner Front Panel.

If the agent finds no matching window, resist the temptation to substitute {mcp:sys_launch_app}. It takes a registered name or title and asks for a fresh window. {key:open-inspector} uses the session's remembered Inspector when it's still live. See [[ownership]] for how launchers choose.

**Hidden can mean three different things.** A window on another Activity still appears in the list. A window rolled up to its title bar also appears. Focus alone leaves it rolled up. With that title bar selected, {key:toggle-shade-window} unrolls it. A [[workbench#stow|stowed Workbench]] can still hold a buffer while its native window is gone. Bring it back through Workbench and ask for a fresh listing.

## Under the hood

### Predict a wrong turn {#matching}

Reset the paper example to DEV. Suppose the client sends `{"title":"lam"}` as the arguments to focus. Both rows contain that fragment. Which wins? Now try `{"title":"lamp"}`.

{sym:%find-window-by-title} tries successive groups of case-insensitive matches. First comes an exact displayed title, then an exact base title or app ID, then a substring of any of those three. **Within the first group that matches**, it prefers a window in the current Activity. Remaining ties go to the first matching entry in surface table order. There's no ambiguity error.

So `lam` chooses the local log. One extra letter sends you to WEB because the panel's base title matches exactly. Prove it on synthetic data in a scratch Workbench buffer with the LIVE target. This form constructs two temporary records and calls only the matcher. Restore your previous evaluation target afterwards.

```lisp
(let ((entries
        (list (generix.tier1::make-surface-entry
               :active-p t :id 11 :activity :dev :title "Lamp log")
              (generix.tier1::make-surface-entry
               :active-p t :id 12 :activity :web :title "Lamp — bench"
               :app-id "lamp"))))
  (loop for text in '("lam" "lamp" "bench")
        collect (generix.tier1:surface-entry-id
                 (generix.agent-bus::%find-window-by-title text entries :dev))))
```

Expect `(11 12 12)`. Here the second record relies on its app ID for the exact match. Change only `:dev` in the matcher call to `:web`. Predict `(12 12 12)`. The Handbook fixture in `tests/session-focus.lisp` also supplies a native peer with a distinct live title, a closed slot and private commands that record the requested switch and focus. It stops at that command boundary.

### Follow one request {#dispatch}

The `--status` option on `scripts/generix-mcp` asks for the first reading and prints the structured result. Keep the verified `--socket` argument even for this check. The server reads its local merge queue to produce the summary. Use it only on the intended desktop. In ordinary stdio mode {file:generix/scripts/generix-mcp} opens a fresh local socket connection per request. A restart between two calls can put the same client in front of a different session.

In {file:generix/apps/agent-bus/bus.lisp}, {sym:dispatch-bus-mcp-request} routes `tools/call` to the registry. The dispatcher validates the arguments, counts the call and records a tool event **before** invoking the handler. See [[agent-bus#tap|what the tap proves]]. Match the reply to your request ID and check for a tool error. For request 104, verify the focus decoration on the intended desktop as well.

On a live socket worker, {sym:desktop-call} hands a server-built function to {sym:%session-enqueue-eval}. In {file:generix/lisp/session-workspace.lisp} the desktop thread drains this queue. For request 103 the function walks {sym:engine-list-all-active-surfaces}. {sym:window-json} asks a native peer's app for its current title, falling back to the stored title. A foreign window uses the stored title. {sym:mcp-window-id} gives each surface ID a small integer alias so clients can preserve the full identity even when their number representation would round a 64-bit integer. Keep the original `surface_id` string intact.

## System design

### When the target disappears {#failure}

Read the outer JSON-RPC envelope first. If it contains a result, check the tool’s own error flag before using the data.

- **JSON-RPC error `-32602`**. Sending `{"surface_id":"9223372036854775809"}` as focus arguments uses an unknown field. The advertised fields are `id` and `title`. The server also accepts decimal strings in `id`, including a raw surface ID, though the schema advertises an integer. The small integer works with strict clients.
- **`result.isError` true and `No matching window`**. The handler ran. A known small ID whose window has closed stays stale. If you supplied both an ID and a title, the ID wins even on a miss. List again and reconsider the target. Launching a replacement could lose the state you wanted to examine.
- **`Window target changed. List windows again.`**. A callback can close a window and leave another occupant in its table slot. The Activity might have switched already. Check where you are before proceeding. After a transport timeout, likewise assume the action may have run.

Request 104 explains why this matters. {sym:focus-target} passes the original surface ID to {sym:reveal-window} in {file:generix/lisp/session.lisp}. The session can run {cmd:switch-activity} and its hooks. It looks up the original ID again before invoking {cmd:focus-window} on a live entry. It also checks the result after focus callbacks run. The system tool checks identity while preparing its reply. These checks protect one operation. No reservation spans the gap between listing and acting.

The focus command raises a floating target and calls {sym:%sync-focus-to-backend} in {file:generix/lisp/session-input.lisp}. For an eligible foreign client on an unlocked desktop the backend receives its surface handle. For the native panel it receives a null handle, leaving input routing to Lisp. Success identifies the selected window. A modal control can still own input inside it.

A final trap is asking for a picture to prove focus. {mcp:sys_screenshot} with `window_id` crops a compositor frame. An off-Activity target needs an explicit switch or `focus:true`, which can change the state you're trying to verify. Other content can cover the target. Even `include_image:false` still writes a PNG. For the Lamp question, the row, the Activity and your own view are enough.
