---
id: fleet
title: "A live hub and a missing host"
label: "Fleet"
precis: "Read both ends of a fleet connection and recover without removing a shared peer."
type: concept
reader: both
status: draft
part: agents
order: 40
covers:
  - file:generix/apps/side2/side2-client.lisp
  - file:generix/apps/side2/side2-cl-backend.lisp
  - file:generix/apps/side2/side2-actions.lisp
  - file:generix/apps/side2/side2-ui.lisp
  - file:generix/apps/side2/side2-ui-ext.lisp
  - file:generix/tests/test-side2.lisp
  - file:side2d/rust/crates/side2-net/src/ws_v2_mesh.rs
  - file:side2d/rust/crates/side2-net/src/server.rs
  - file:side2d/rust/crates/side2-net/src/fleet.rs
  - file:side2d/rust/crates/side2-net/src/transcript_blocks.rs
  - file:side2d/rust/crates/side2-net/src/ws_v2.rs
  - file:cl-side2/src/client.lisp
  - presentation:side2-endpoint
  - presentation:side2-daemon
  - cmd:side2-refresh
  - cmd:side2-reconnect
  - presentation:side2-fleet-endpoint
  - cmd:reconnect-side2-host
  - cmd:disconnect-side2-host
  - presentation:side2-forwarded-endpoint
verified: "2026-12-21 generix@83b63cc cl-side2@227b01d side2d@ae26cd9"
---

# A live hub and a missing host

Suppose you can type in a local shell while the remote terminal beside it looks frozen. Both host buttons seem healthy. Where could the connection be broken?

Draw the route. Generix has a connection to a local `side2d`, the hub. For a mesh peer that hub maintains another link to the daemon on the owning host. Each link can fail independently. A phone connected to the hub would add a third link.

## Read the whole status {#status}

Open {key:open-side2-mission-control}. Find **HOSTS** or open **+HOST** in compact mode. Select an existing host chip. This selects a host for the controls and shows its detail. Check the terminal's own destination before typing.

1. Read the short state. **LIVE** describes a connected, synced endpoint. **MESH** tells you the connection used for this peer is up from Generix to the hub. Read on even if there's a recent round-trip time.
2. In the detail line look for the separate **mesh** state and error. A peer can be reconnecting while the button still reads **MESH**. **NO TUNNEL** points to another route, a client-managed SSH forward.
3. Compare a known local session with the remote one. If the local one responds, avoid resetting every connection. When the peer comes back, look for its current workspace and try a fresh, harmless read in a known shell. If an earlier command may already have run, [[cl-side2#drop|verify its result first]].

**DISCONNECT** on a mesh endpoint can request **removal of the peer from the hub**. Other clients can lose that route. For a break, leave the view. Use **RECONNECT** on a selected mesh host only if you intend to reset the hub's connection to that peer. Even this can interrupt other viewers.

## Look past a short label {#read}

When the detail is clipped, try this in the live Workbench REPL. It reads the already known peers of the primary hub. A missing primary or empty list gives `NIL`.

```lisp
(mapcar #'generix.side2:fleet-peer-state (generix.side2:side2-fleet-peers))
```

Substitute `fleet-peer-id` or `fleet-peer-error` for `fleet-peer-state` to see the corresponding identities or errors. These are local snapshots. If the list changes between queries, inspect a single peer before acting. The same host may be absent from the sidebar if it hasn't connected yet.

**SYNC ACTIVITIES** is unrelated to link recovery. It pairs a daemon's Spaces with desktop Activities. To see a possible naming collision without enabling it, evaluate the following in one line.

```lisp
(mapcar #'generix.side2:side2-space-activity-name '("Lamp test" "lamp-test"))
```

Both become `:LAMP-TEST`. If switching Activities takes you to an unexpected Space, check the paired daemon and the space names. The normal mapping uppercases alphanumerics and collapses gaps. Reverse lookup takes the first match.

## Under the hood

### Follow a host selection {#target}

If you were given a terminal command instead of the application, check [[command-lines#try|the two spellings that reach the fleet client]]. `unknown option fleet` can occur before any machine has answered.

In {file:generix/apps/side2/side2-ui-ext.lisp}, `%host-state-ext` chooses a short label. The connected, synced branch for a mesh child can return **MESH** before considering the peer's state. `%host-detail-ext` formats both. This is a useful place to change the display if a green link has misled you.

`%add-host-ext` checks for a primary fleet endpoint. With one available, **+ ADD HOST** asks it to register or update a peer and connect automatically. A name like `user@lab` yields peer ID `lab`. Changing the user can update the same peer. Without a primary, the fallback asks Generix to manage an SSH tunnel. Adding a host changes connectivity and can change saved configuration.

The shared library can represent many hosts in one client. Generix takes another approach. `side2-connect-fleet-peer` in {file:generix/apps/side2/side2-client.lisp} gives each connected peer its own endpoint using the **parent's socket path**. `%connect-cl-side2-endpoint` supplies `:target-peer` to a dedicated client. Requests carry a `host` field. In {file:cl-side2/src/client.lisp}, `%reduce-welcome` skips the hub's local workspace and sessions for a targeted connection. Follow-up requests fetch the target's state. A filter also keeps ordinary events from other peers out.

`side2-fleet-peers` returns peer records. The earlier `mapcar` extracted a state from each one. To see what you can actually reconnect, read the Inspector for a {presentation:side2-endpoint}. The endpoint describes the route. Follow its {presentation:side2-daemon} link for workspace revision, terminals and open prompt counts. **RESNAPSHOT** requests fresh data through {cmd:side2-refresh}. **RECONNECT NOW** uses {cmd:side2-reconnect} to restart the connection and can start a dead managed tunnel.

Read the extra controls at the bottom before deciding on a repair. A {presentation:side2-fleet-endpoint} adds **RECONNECT PEER** and **REMOVE PEER**. The first uses {cmd:reconnect-side2-host} and can ask the hub to reconnect upstream. The second uses {cmd:disconnect-side2-host} and can affect everyone using that peer. A managed {presentation:side2-forwarded-endpoint} instead shows the SSH host, tunnel state and controls for that forward. Leave these buttons untouched during diagnosis.

### Why an idle peer can wake a busy desktop {#heartbeat}

Suppose a hub has four connected peers. A heartbeat about one peer can reach the hub client and all four child sockets. In {file:generix/apps/side2/side2-cl-backend.lisp}, each child checks its own route. A lost binding disconnects and a new binding starts a refresh. An unchanged binding leaves the view alone.

The hub asks for the current list in {file:generix/apps/side2/side2-actions.lisp}. Compare two replies in `fleet-heartbeat-tests` in {file:generix/tests/test-side2.lisp}. An identical reply still completes the request. A new round-trip time changes the badge once. Reordering the same hosts also changes the view. This keeps a quiet fleet from repainting the terminal on every ping.

### A second route to this machine

If a hub lists its own network address as a connected peer, count daemon IDs before counting terminals. The local flag alone can miss this case. When a peer and its parent share the same nonzero daemon ID, Generix keeps the administrative peer record and skips the extra automatic subscription. A late welcome for that route cannot take ownership of the direct connection's terminals. You can see one set of sessions and still find both routes in the host controls.

For [[side2#markdown|Markdown previews]], check the SSH destination as well. A healthy mesh route can deliver a terminal even when direct SSH from this desktop is unavailable.

### Two hosts both have session 41 {#identity}

At the hub, `ensure_ws_peer_binding` in {file:side2d/rust/crates/side2-net/src/ws_v2_mesh.rs} establishes a per-client peer binding for streaming. Follow `bind_client` and `forward_from_client` through {file:side2d/rust/crates/side2-net/src/server.rs} to {file:side2d/rust/crates/side2-net/src/fleet.rs}. A terminal attach becomes a request on the peer link. A reply must still match the connection and binding before it can update the client.

Now trace the return path. Generix looks up a grid by session number **inside one endpoint**. If you pooled all the sockets and keyed only by session number, output from one 41 could appear under another. [[cadrlet|Cadrlet]] uses a shared connection and needs another way to preserve that address.

Older versions of the [[rescue#host|rescue console]] could fall back to a local terminal with the same number after a failed peer request. The updated console stops before attaching. Check the destination before attaching.

Keep Chat open while the owner retires a [[side2#conversation|stopped Antigravity shell]]. The conversation file can continue to grow. On `terminal.removed` the hub cancels pending requests and releases that session’s watch for this client on this peer. A subscription to the same file from a different shell stays live.

### When a live peer opens slowly {#slow}

While a host is **connecting**, the hub asks which features the owner supports, then fetches the workspace, agents and pending questions. A terminal can change during any of these steps. The hub keeps those updates and advances setup only when it receives the reply for the request it sent. Without the feature reply the hub could show a connected host whose Chat never opened.

Each setup request has 20 seconds to receive its reply. Unrelated activity leaves that deadline in place. If setup stalls, the hub drops the incomplete connection. A host configured to reconnect automatically can then try again. Check the peer state before opening a session.

A heartbeat can be current while a large chat history occupies the connection. Try opening the terminal and wait for its first live frame before typing. If the terminal works but Chat cannot verify the shell, [[side2#conversation|check the conversation owner]]. Reconnecting the entire fleet cannot supply a missing conversation ID.

Compare the hub's deadlines in {file:side2d/rust/crates/side2-net/src/ws_v2.rs} with the sender in {file:side2d/rust/crates/side2-net/src/transcript_blocks.rs}. When both daemons advertise bit 17, the owner can split a large transcript into 64 KiB pieces, compress each piece if it shrinks, and let terminal output pass between pieces. An older peer receives the original single update.

A silent peer has four seconds to attach a terminal and five seconds to open a chat. The first valid history block buys a chat four more seconds. The hub drops the last expired viewer's interest while preserving any other reader. The time limits cover the peer request. Client retries and the connection to the hub can add to the wait.

## System design

### Repair only what broke

When a peer vanishes, `handle_peer_closed` retires the binding, removes its transcript watches and finishes outstanding attach or subscription requests with errors. The WebSocket to the hub can stay open. The daemon's reconnect scheduler backs off for peers it still wants to connect to. The delay starts over only after a link has stayed up for thirty seconds. A peer that connects and drops straight away keeps waiting longer between attempts.

What happened to a request that was on its way? The hub's daemon now says. If the request was still waiting in its send queue, the error reads **disconnected before the request was sent**. Nothing reached the peer and you can send it again. Otherwise the error starts `outcome_unknown`. The peer may have carried it out. Look at the remote terminal before repeating a keystroke or a close. A reply that arrives after its request was given up is dropped. An earlier daemon handed it to every client bound to that peer as though it were news. Find `never_sent` in {file:side2d/rust/crates/side2-net/src/fleet.rs}.

`%sync-fleet-peer-endpoints` updates existing child endpoints from the hub's peer list. On recovery, `side2-connect-fleet-peer` can restart the child to re-establish subscriptions. Removal from the list is a separate transition that can drop the child entirely. This distinction is why the button matters.

For a disconnected phone, ask which machine went away. Losing a viewer leaves the hub and owning host able to continue. Losing the peer cuts observation through the hub for every viewer of that host. Losing the hub interrupts all routes through it. None of those observations alone proves that a remote job ended. [[terminals#recovery|Check the process and its output on the owning host.]]
