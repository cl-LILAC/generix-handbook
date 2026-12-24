---
id: login-helpers
title: "The greeter, the account and one approval"
label: "Login helpers"
precis: "Trace lilac-splash, lilac-auth and lilac-approve from the console to hostd."
type: task
reader: both
status: draft
part: system
order: 16
aliases:
  - lilac-runtime-dir.sh
  - lilac-splash
  - lilac-auth
  - lilac-approve
  - VT12
  - greetd
covers:
  - cli:lilac-splash
  - cli:lilac-auth
  - cli:lilac-approve
  - file:lilac-os/splash/console.lisp
  - file:lilac-os/splash/greetd.lisp
  - file:lilac-os/c/lilac_auth.c
  - file:lilac-os/c/lilac_approve.c
  - file:lilac-os/lisp/hostd-session.lisp
  - file:lilac-os/lisp/epoch-approval.lisp
  - file:lilac-os/image/hardware/mkosi.extra/etc/pam.d/lilac-auth
---

# The greeter, the account and one approval

`lilac-splash` presents the console login. Hostd uses `lilac-auth` to check an account and `lilac-approve` to collect consent for a specific privileged operation. If an unexpected approval appears on VT12, press Escape. Compare the request, account and release details with [[epoch]] before considering another attempt.

## Try the display without signing in {#demo}

On a spare terminal run `lilac-splash --demo --ascii`. Press `Ctrl+C` to leave. `--preview` selects the same mode, `--16` limits the palette and `--ascii` changes glyphs. Keep the mode first. A demo tells you about rendering. For a missing native login, check seatd and [[host-tools|hostd]] from the recovery console first.

- Native `--vt1` samples supervisor state and hands login to hostd. Leaving the desktop command unset lets the session provider resolve the user's World. A named public desktop is a one-session choice.
- `--greeter` speaks greetd IPC through `GREETD_SOCK`. `LILAC_SESSION` overrides the desktop executable. A missing socket raises an error. See {file:lilac-os/splash/greetd.lisp}.
- The CLI also offers `lilac-ctl greeter` with seat, VT and one-shot options. Inspect `lilac-ctl session profiles`, `lilac-ctl session list` and `session status ID` after login. `session lock`, `unlock` and `logout` target an existing session. Logout ends work, so save first.

For `lilac-ctl greeter` compare `--once`, `--wait` and `--loop`. The loop also requests a wait. `--seat`, `--vt` and `--session ID` identify the launch site and requested session profile (`:generix`, `:minimal`, `:kms-bridge`, `:kms`, or host-specific entries declared under `:sessions` and `:default-session` in `/etc/lilac/session.sexp`, with `lilac.session=<id>` kernel cmdline override). At the greeter prompt, `Tab`/`F2` (on a TTY) or `/s` and `/session <id>` cycle or select the active session profile before login; `:minimal` launches `generix-desktop --minimal` with the fullscreen `cadrlet` cockpit on Activity 1 (`Super+c` focuses or respawns it, and a 24px Generix strip appears only when foreign windows or Activities are active), `:kms-bridge` launches the experimental bare-metal KMS backend with the out-of-process Wayland/X11 bridge (`generix-desktop --backend kms --with-wl-bridge`), and `:kms` launches pure Wayland-less KMS (`generix-desktop --backend kms`). Arguments after `--` supply the desktop command. A session login can take the same seat, VT, `--session` and command overrides. Use a protected input stream for `--password-stdin` on login or unlock.

If the session is up but a remote login can’t find its socket, check `XDG_RUNTIME_DIR`. On the hardware image, {file:lilac-os/image/hardware/mkosi.extra/etc/profile.d/lilac-runtime-dir.sh} supplies the runtime directory named for the numeric UID under `/run/user` to a login shell only when the directory already exists and the variable is empty. The script neither creates the directory nor starts a session.

## Under the hood

Predict which process knows the requested generation. Follow {file:lilac-os/lisp/hostd-session.lisp} into {file:lilac-os/c/lilac_auth.c}. The non-setuid helper accepts `--service NAME` and two NUL-terminated fields on standard input, username then password, within 4096 bytes. Never pass a password in arguments. The hardware PAM stack is {file:lilac-os/image/hardware/mkosi.extra/etc/pam.d/lilac-auth}. Exit 0 means success, 1 means denial and 2 means a usage, input or initialization problem. Hostd still has to choose the generation and launch the session.

Now follow {file:lilac-os/lisp/epoch-approval.lisp}. The root-owned console helper takes positional service, account, originating VT, request identifier and display lines. It checks the active VT while collecting consent. In {file:lilac-os/c/lilac_approve.c}, cancellation and expiry have distinct exits, 3 and 4. It cannot run a command or grant a reusable ticket.

## System design

Separate the login, temporary authorization and specific transaction. `lilac-ctl auth status` inspects authorization. `auth login` accepts `--password-stdin` and a `--ttl` in seconds. `auth revoke` withdraws it. `lilac-ctl do` takes an explicit command, optional `--working-dir` and repeated `--env` under host policy. An Epoch approval instead binds a displayed operation to daemon state. The target can change while the user reads the screen. Hostd must recheck it before acting. For a confirmed host followed by an unchanged desktop, continue with [[packages]] and [[next-login]].
