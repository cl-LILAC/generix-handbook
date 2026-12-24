---
id: cl-side2
title: "What happened to the last keystroke?"
label: "The shared client"
precis: "Drop the link in memory and trace the path from a daemon reply to a visible change."
type: concept
reader: both
status: draft
part: agents
order: 30
aliases:
  - cl-side2
  - SIDE2 protocol
covers:
  - file:generix/apps/side2/side2-client.lisp
  - file:generix/apps/side2/side2-cl-backend.lisp
  - file:generix/apps/side2/side2-streams.lisp
  - file:generix/apps/side2/side2-actions.lisp
  - file:generix/apps/side2/side2-ui.lisp
  - file:generix/c/side2_grid_cabi.cpp
  - file:cl-side2/src/mock-transport.lisp
  - file:cl-side2/src/transport.lisp
  - file:cl-side2/src/client.lisp
  - file:cl-side2/src/desktop.lisp
  - file:cl-side2/src/model.lisp
  - file:cl-side2/src/ws-unix.lisp
  - file:cl-side2/src/ws-frame.lisp
  - file:cl-side2/src/frame-binary.lisp
  - file:cl-side2/src/json.lisp
  - file:cl-side2/tests/run-tests.lisp
  - file:side2d/rust/crates/side2-net/src/ws_v2_dispatch.rs
  - file:side2d/rust/crates/side2-net/src/ws_v2.rs
  - file:side2d/rust/crates/side2-proto/src/compact.rs
  - file:side2d/rust/crates/side2-proto/tests/wire_golden.rs
  - file:side2d/rust/crates/side2-vt/src/lib.rs
  - file:side2d/rust/crates/side2-core/src/terminal_timestamps.rs
verified: "2026-12-22 generix@767ec89 cl-side2@95c943c side2d@5a2eaf6"
---

# What happened to the last keystroke?

You press Enter and the connection drops. The last command may still be in the transport's queue. It may have run successfully and only the reply was lost. Trying it again is fine for `pwd`. For a deployment, first look for independent evidence on the host.

## Drop the link without a server {#drop}

Use a new scratch buffer in Workbench Editor. Set **LIVE** for the loaded client library and evaluate this form with `Ctrl+Enter`. Every operation here uses a new in-memory transport. The client never joins Mission Control's endpoint list.

```lisp
(let* ((wire (cl-side2:make-mock-transport))
       (client (cl-side2:make-client :transport wire))
       (outcome :waiting))
  (cl-side2:client-connect client)
  (cl-side2:client-poll client)
  (cl-side2:send-input client 41 "x"
    :on-error (lambda (e)
                (setf outcome (cl-side2:side2-rpc-error-outcome e))))
  (cl-side2:mock-transport-inject-close wire)
  (cl-side2:client-poll client)
  outcome)
```

Expect `:OUTCOME-UNKNOWN`. This example never even delivered the character to a terminal. The result tells you how much **the client** can prove.

Move the two lines starting at `mock-transport-inject-close` immediately before `send-input`. Evaluate again for `:NOT-SENT`. Now the client already knew it was disconnected at the point you tried to send. Restore your usual evaluation target.

A useful live check in the Workbench REPL is this one line. It only reads summaries for existing endpoints.

```lisp
(mapcar #'generix.side2:endpoint-counters (generix.side2:side2-endpoints))
```

Read the lists in endpoint order. Use `endpoint-name` in place of `endpoint-counters` to identify that order. Compare attempts across two samples. Rising counts suggest retries. A zero decode-fault count doesn't rule out a missing event. The shared client can request a fresh snapshot internally without propagating an error up to the counter.

## Under the hood

### First the link, then the tree {#welcome}

1. In {file:generix/apps/side2/side2-client.lisp}, `side2-connect` expects WebSocket v2 and binary terminal frames. `SIDE2_WS_SOCKET` overrides the local path. {file:cl-side2/src/ws-unix.lisp} uses `$XDG_RUNTIME_DIR/side2/ws.sock` by default when the runtime directory is set. `SIDE2_SOCKET` names a different protocol. A working binary IPC client doesn't test this route.
2. The server's `build_welcome_json` in {file:side2d/rust/crates/side2-net/src/ws_v2.rs} assembles a snapshot for the caller. Look for the peer ID, daemon ID, boot ID, epoch, cursor, host list, workspace and terminal summaries. Grants also limit live events and replay. Local summaries and attach replies can include `created_at_ms` and `last_activity_ms` in Unix milliseconds. The daemon saves these across restarts in `terminal_timestamps` ({file:side2d/rust/crates/side2-core/src/terminal_timestamps.rs}).
3. In {file:cl-side2/src/client.lisp}, `client-poll` first learns that the transport opened. `%reduce-welcome` later replaces the live tables, preserves drafts and emits an event. `%apply-session-timestamps` updates `cl-side2:session-created-at-ms` and `cl-side2:session-last-activity-ms` on each `side2-session` ({file:cl-side2/src/model.lisp}) monotonically while leaving absent fields untouched so older daemons remain wire-compatible. The shared library owns the fleet model and matching replies to request IDs. This part can run on the mock transport.
4. In {file:generix/apps/side2/side2-cl-backend.lisp}, `%cl-handle-event` responds to welcome by projecting that model into Generix objects (falling back to `~/.local/share/generix/side2-activity.sexp` when an older peer omits timestamps). It marks the endpoint connected and synced, starts follow-up reads and restores subscriptions. **CONNECTED** can therefore precede an agent list or terminal frame.

Watch the identity fields on two updates for a [[side2#nanocoder|Nanocoder shell]]. An unread flag can arrive without a harness field. The client keeps the current harness. When the foreground program exits back to the shell, an explicit empty harness clears the agent name and its conversation ID. The same shell number can then show a different program.

A desktop connection can edit the workspace even when the daemon has no editor. The Rust daemon advertises `buffer_review` as false. In {file:cl-side2/src/desktop.lisp}, `review-request` still allows an empty buffer listing. It rejects a request to open a file before sending its path. An older desktop can omit the flag and keep its review tools.

In {file:side2d/rust/crates/side2-net/src/ws_v2_dispatch.rs}, follow a peer edit. The request's `id` pairs it with a reply. A separate `peer_id` tells the hub which peer to change. After an interrupted edit, check the fleet list before repeating it.

The header's `rev` deserves a second look. `%cl-ensure-daemon` assigns version 8 for v2. The workspace revision comes separately from `fleet-workspace-rev`. If the header stays at 8 while you add tabs, the display is behaving as implemented.

What if the socket accepts only the first byte of a message? In {file:cl-side2/src/transport.lisp}, `%tr-flush-tx` advances the offset in the first queued buffer. A later message joins at the tail, so it cannot overtake that suffix. The updated queue keeps a pointer to its last entry to avoid walking the backlog on each send. Draining the queue or resetting the connection drops that pointer. Neither event proves that the program handled your keystroke.

### The cost of a workspace update

Look at the text path in {file:cl-side2/src/ws-frame.lisp}. The decoder validates the complete message and counts Unicode characters before allocating the result string. A code point can cross a WebSocket fragment boundary. The same decoder checks cell text in {file:cl-side2/src/frame-binary.lisp}. In {file:cl-side2/src/json.lisp}, an ordinary quoted field needs one substring. An escape takes the longer parsing path.

In {file:cl-side2/tests/run-tests.lisp}, `test-workspace-text-decoding` splits one message at each byte boundary. It also checks the allocation cost of decoding a long message. Watch the request count too. A [[side2#switch|confirmed selection]] can save the cost of a whole second workspace.

### From a tab to a grid {#grid}

The SIDE2 Workbench package opens a terminal observer or chat subscription in {file:generix/apps/side2/side2-streams.lisp}. After a timeout, the same live view can try twice more. Closing the view retires its request. A late error from that request cannot replace the new grid or cancel a newer chat watch. Permission failures stop immediately. The reader can retry an open without replaying a keystroke, paste or answer.

Imagine tab 3 showing shell 41. `%cl-project-workspace` looks up the Generix tab by its ID on that daemon. For each pane it includes the tab, position, kind, session and buffer in the lookup key. Replace shell 41 with 42 in the same position and the tab can survive while the old pane becomes obsolete. That explains [[side2#receipt|the dialog's target check]].

Terminal pictures take a shorter route. `encode_s2f2_frame` writes a 32-byte little-endian header followed by changed cells encoded in runs. `client-poll` gives a binary consumer the first chance to take a frame. In Generix, `%cl-apply-binary-s2f2` finds the session ID at byte offset 16 and looks up the grid on **that endpoint**. A late frame for a detached grid is consumed and discarded. A successful native update in {file:generix/c/side2_grid_cabi.cpp} avoids applying a second copy to the Lisp grid.

A frame generation describes screen contents. An ordinary update can carry one row, even after several generations of changes. Keep untouched rows and replace the whole grid on a snapshot. A resize or a gap beyond the daemon's retained history can trigger a new snapshot. After reconnecting, wait for the new attachment's snapshot before drawing. Binary frames carry a generation and no wall-clock timestamps.

Follow a full frame back to its source. In {file:side2d/rust/crates/side2-vt/src/lib.rs} the capture callback reserves enough cells for a row. The WebSocket encoder can borrow the [[terminal-read|current screen]] for a full snapshot. In {file:side2d/rust/crates/side2-proto/src/compact.rs} a text run reuses one temporary UTF-8 buffer. The byte check in {file:side2d/rust/crates/side2-proto/tests/wire_golden.rs} includes adjacent text and spaces, a combining character, a style change and a stream ID.

This gives you two different checks for a blank terminal. Look for the correct session under its tab, then check attachment, native grid availability and incoming frames. Seeing sessions in the tree proves only the first path worked.

## System design

### Four ways of counting

For a concrete use of the workspace revision, [[two-writers#run|try replacing the title of one tab from two different clients]]. A single change elsewhere in the workspace can invalidate an edit.

A **request ID** pairs one call with a reply. A **workspace revision** describes a layout. An **epoch and cursor** locate events in a stream. A **frame generation** belongs to a terminal picture. Collapsing them into a single "last updated" number would let a successful resize hide a missed edit.

Read `%update-continuity`. An explicit replay gap or an incompatible epoch can request resynchronisation. A jump in a scalar cursor alone is insufficient. The `cursor` object inside a terminal snapshot can even mean screen coordinates. Generix responds to `:resync-required` by asking for fresh state. Refresh is a read, so it can repair missing knowledge without duplicating a keystroke.

On disconnect `client-handle-disconnect` removes pending requests and notifies their owners. Interrupted reads can report `:disconnected`. Input is marked non-idempotent and takes the uncertain path you exercised. Generix marks grids stale and schedules another connection. On welcome it can request another observation of a session. It has no general way to tell whether the last character reached the child. Build verification into the operation you care about, for example by querying a job ID before asking for another run.
