---
id: irc
title: "Return to your IRC channels"
label: "IRC"
precis: "Save a login, control which rooms reopen and check how much of a message will fit."
type: task
reader: both
status: draft
part: apps
order: 65
covers:
  - app:irc
  - cmd:open-irc
  - sym:format-irc-line
  - sym:parse-irc-line
  - sym:poll-irc
  - file:generix/apps/irc/protocol.lisp
  - file:generix/apps/irc/state.lisp
  - file:generix/apps/irc/irc.lisp
  - file:generix/apps/irc/client.lisp
requires: []
verified: "2026-12-20 generix@01184e6"
---

# Return to your IRC channels

Open {app:irc} from Applications or run {cmd:open-irc}. Opening the window and choosing a saved profile leave the network idle. **Connect** starts a real connection.

## Save a login {#login}

Enter the server, port, nickname and username. Keep **Verified TLS** on for passwords. For **SASL PLAIN**, enter your account name as the username. For NickServ, leave SASL off. Click **Password** and paste with `Ctrl+V` or `Shift+Insert`. Check for bullets. `Ctrl+U` clears the field. Your clipboard still contains what you copied.

Choose **Save profile** to keep the connection settings and channels. **Remember password** also turns on profile saving. Use it only if you trust everyone who can read your account and its backups. The password file is unencrypted. Click **Connect**.

When you return, choose the profile. Leave **Password** empty with **Remember password** checked to use the saved login. Changing the server, port, nickname, username or authentication method requires a separate login. To skip the saved password once, uncheck the option. **Forget password** deletes it immediately and keeps your profile.

## Choose the rooms to reopen {#rooms}

List channels separated by commas in **Channels**. After connecting, try `/join #help` on a network that has a public help room. Wait until you see your own join. Choose **Disconnect**, then **Reconnect**. Look for `#help` in **Channels**. You can remove it here before connecting again. Leaving with `/part #help` or being kicked also removes it once the server confirms the change.

## Check a draft {#draft}

Select text by dragging or holding Shift with an arrow key. Use `Ctrl+A` to select the whole draft, `Ctrl+C` to copy, `Ctrl+X` to cut and `Ctrl+V` to paste. Pasted lines become one draft with spaces between them. The field grows to six lines, then scrolls.

The counter warns when 40 bytes remain. If you see **OVER LIMIT**, cut a sentence and send the shorter message with `Enter`. Paste the sentence into the next draft. A failed send leaves the original text in place.

## Under the hood

### Count a line without connecting {#bytes}

How many bytes does an accented character add? In the Listener, evaluate this form. It formats a message locally.

```lisp
(let ((line (generix.irc:format-irc-line "PRIVMSG" :params '("#room") :trailing "café"))) (list (length line) (length (sb-ext:string-to-octets line :external-format :utf-8))))
```

Expect `(19 20)`. Replace `é` with `e` and both counts become 19. {sym:format-irc-line} checks a 510-byte body. The worker adds the two bytes for CRLF. The composer also reserves space for the sender mask the server adds when forwarding. Before seeing your mask it estimates the username and host. Try `/me` to see the nine extra bytes reserved for an action.

## System design

The connection form keeps settings in `generix/irc.tsv` under the XDG configuration directory. Only an opted-in login gets a record in the separate owner-only `irc.credentials` file. IRC checks ownership and mode `0600` before reading. The connection worker handles authentication. A SASL failure ends registration. NickServ identification happens after the welcome and before the desktop requests channels.

The worker parses replies with {sym:parse-irc-line}. On the desktop, {sym:poll-irc} drains each connection independently. A join request can fail, so the desktop waits for your membership event before recording a new room. A disconnect clears live rosters while preserving the list for the next login. Unsaved profiles keep this list only until you close the window.
