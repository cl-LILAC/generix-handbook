---
id: relay
title: "Connect an Android phone with Generix Relay"
label: "Relay"
precis: "Pair a phone over KDE Connect v8, sync two-way alerts and stay connected in the bar."
type: task
reader: both
status: draft
part: apps
order: 75
covers:
  - app:relay
  - cmd:open-relay
  - cmd:send-to-phone
  - sym:relay-package-version
  - sym:relay-package-self-check
  - file:generix/apps/relay/policy.lisp
  - file:generix/apps/relay/backend.lisp
  - file:generix/apps/relay/model.lisp
  - file:generix/apps/relay/relay.lisp
  - file:generix/apps/relay/worker.lisp
  - file:generix/c/relay_tls.c
  - file:generix/tests/test-relay.lisp
requires: []
verified: "2026-12-21 generix@8bab311"
---

# Connect an Android phone with Generix Relay

## Pair a phone {#pair}

Open **Applications -> Generix Relay** or run {cmd:open-relay} in Meta-Run. Choose **Try demo** to inspect the inbox, notification actions, permissions and confirmation flow without opening any network sockets.

To connect a phone on a trusted network, open KDE Connect on Android, enter the phone's private Wi-Fi or Tailscale IPv4 address (for example `192.168.1.20` or `100.64.0.5`) and choose **Connect**. Select **Generix Relay** on the phone, request pairing and compare the eight-character code on both screens before clicking **Codes match**.

Closing the Relay window while connected keeps the link parked in the **Relay** bar widget (showing battery percentage and inbox count). Click the bar widget or run {cmd:open-relay} to reopen the live desk. Clicking **Disconnect** or locking the desktop with {cmd:lock-session} stops the worker immediately and clears private inbox items and grants.

## Manage notifications {#notifications}

All optional permissions start off and reset on disconnect. Open the **Permissions** tab to enable only what you want for the current session:

- **Notifications** accepts phone notifications, asks KDE Connect to sync currently active alerts, and surfaces any quick reply, action button (`kdeconnect.notification.action`), mute or phone-dismissal controls the phone provides. Use **Sync alerts** to request active phone alerts again.
- **Rich desktop toasts** replaces the default generic `"New phone item"` toast with the phone app name, title and a short body preview. Clicking a toast still opens Relay directly on that item.
- **Forward desktop alerts** sends new Generix and SIDE2 desktop notifications to the phone (`kdeconnect.notification`; requires Android's Receive Notifications plugin). Relay skips its own toasts and **Passwords** notices so alerts cannot loop or leak vault activity.

Use **Send to phone** or {cmd:send-to-phone} to review a text note, trimmed web link, file or screenshot before transmitting.

## Under the hood

### Run the package self-check {#check}

In the [[repl|Workbench REPL]], confirm the pure policy rules, demo inbox and forwarding filters without touching sockets or disk state:

```lisp
(generix.relay:relay-package-self-check)
```

Expect a plist containing `:OK T` and the current SemVer string from {sym:relay-package-version}. The check verifies private-IPv4 filtering, loop/vault exclusion for desktop forwarding, and clean teardown on reset.

## System design

### Process and TLS boundaries {#worker}

The compositor owns the window, opaque presentation handles and bar widget text, while an isolated SBCL subprocess running {file:generix/apps/relay/worker.lisp} owns all UDP `1716` discovery, TCP `1716-1764` control sockets, TLS 1.2+ handshakes via {file:generix/c/relay_tls.c}, and in-memory file staging. Both control and payload sockets check the peer certificate CN and SHA-256 pin persisted under `~/.local/state/generix/relay/`.

When the window closes while a real backend is live, Relay keeps the active instance attached to the session poller and privacy lock hook so notifications and forwarding continue at 0 B steady-state idle allocation while still guaranteeing full worker termination and state purge on screen lock. Inspect {file:generix/tests/test-relay.lisp} and `tests/test-relay-wire.py` for the headless idle, rich-toast, forwarding, action-button and lock-teardown exercises.

## See also

- [[packages]] for installing and rolling back Tier 2 live packages.
- [[input]] for locking the desktop session.
