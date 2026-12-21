---
id: next-login
title: "Which fork made this desktop?"
label: "The missing edit"
precis: "Follow three ways to save a desktop and explain how each can return the same ID."
type: task
reader: both
status: draft
part: system
order: 45
covers:
  - sym:generix.epoch:running
  - sym:fork-info
  - sym:live-review
  - file:generix/tests/test-epoch.lisp
  - app:epoch
  - cmd:save-world
  - sym:save-fork
  - sym:working-root
  - cli:lilac-ctl world status
  - cli:lilac-ctl world list
  - cli:lilac-ctl world epoch
  - cli:lilac-ctl world save
  - file:generix/apps/epoch/model.lisp
  - file:generix/apps/epoch/views.lisp
  - file:generix/apps/epoch/operations.lisp
  - file:generix/lisp/world-session.lisp
  - file:lilac-os/lisp/hostd-session.lisp
  - file:lilac-os/lisp/world-client.lisp
  - file:lilac-os/lisp/world-commands.lisp
  - file:lilac-os/lisp/world-provenance.lisp
  - file:lilac-os/lisp/world-storage.lisp
requires: []
verified: "2026-12-18 generix@83b63cc lilac-os@80b7f3f"
---

# Which fork made this desktop?

You asked someone to package a fix for an older desktop. You saved the [[world#reload|F1 key label]] in the working copy of `gen-009`. They send back a single line from Save World, `gen-012`. Before trusting a login to that build, can you tell whether they picked up your edit?

Keep this investigation on paper. We'll use the [[login#predict|two logins for account 4100]]. A is locked on `gen-010`. You're at B on `gen-011`, which is also the default for future logins. Imagine you have working copies of all three releases. Each one lives in its own directory. Only the oldest contains the fix.

## Find the missing button {#button}

Here's the report from {cli:lilac-ctl world status} in our example.

```text
Running:     gen-010  [clean]
Next login:  gen-011
Known good:  gen-011   Trial: -   Failures: 0
```

At B, {app:epoch} shows **RUNNING DESKTOP** `gen-011` and **Host reports gen-010** underneath. The [[login#report|Listener in front of you]] reports `gen-011` too. The host found A first when it looked through this account's live sessions. A refresh needn't change either answer.

If you already have working copies on a managed desktop, you can follow along with your own IDs. Open [[generations#status|Epoch]] and stay on **Local**. There's no need to create a fork, run Reload or build anything.

1. Under **Working copies** choose `gen-010`. Find **Save World…**. Look for **Reload** next to **Source list**. In our example it's missing. The Inspector says “This fork belongs to a different base.”
2. Choose `gen-011`. Expect **Reload** and **LIVE DEFINITIONS**. Reload changes the Lisp program you're using at B. Only the fork for B's build gets those controls.
3. Choose `gen-009`. Read its path and compare it with the file you edited. **Save World…** opens a review. Look for “Build a new private child of gen-009” and check the directory again. Choose **Cancel**.

This last check gives you something useful to ask for before anyone starts a build. Have them read back the proposed parent and confirm the relative path of the changed file in that tree. If two copies are open, the filename alone can look right in both.

## Inspect the result {#parent}

Select `gen-012` under **Installed desktops** and look for **Parent** in the Inspector. Here's the same investigation using {cli:lilac-ctl world list}. Which login does the star mark?

```text
MARK  ID       SCOPE   STATE                  OVERLAY  ORIGIN    OS AT SAVE  DESCRIPTION
      gen-009  system  available              clean    verified  -           Old release
*     gen-010  system  running                clean    verified  -           First login
>     gen-011  system  next-login,known-good  clean    verified  -           Current default
      gen-012  user    available              clean    local     os-004      Saved from gen-010
```

The star marks the running desktop in the host report. The arrow marks the next login. The description suggests A’s base. Check the recorded parent before relying on it. Given our one edited file, this child missed the fix. Keep the working copy of `gen-009` and leave the login choice alone. Switching to the child to test the key would put the wrong build on trial.

For a longer report, {cli:lilac-ctl world epoch} takes a desktop ID immediately after `epoch`. With `gen-012` the first line reads `Desktop gen-012  Origin local  Parent gen-010`. Giving the ID matters. Without it, this inquiry could describe the parent itself.

Now cover **DESCRIPTION**. Could you reconstruct both logins from **STATE**? The host lists one running desktop for the account. It can’t tell you which terminal issued the save.

## Under the hood

### Three ways to get the same answer {#predict}

Rewind the case to the moment before anyone built `gen-012`. Consider three independent requests. Start each with the same installed IDs. Predict the parent and child for each.

1. Someone in B's terminal uses {cli:lilac-ctl world save} with no options.
2. In B, someone invokes the direct desktop command {cmd:save-world}.
3. In B's Epoch, someone chooses the working copy of `gen-009` and approves its review.

Here's the calculation in the Handbook's `tests/next-login.lisp`. It uses the [[lilac-ctl#parse|argument parser]] inside the LILAC OS package. It stops before dispatch.

```lisp
(defun predict-save (status args)
  (let ((options (parse-ctl-args args)))
    (assert (eq :world (getf options :command)))
    (assert (eq :save (getf options :subcommand)))
    (list (%world-base status (getf options :base))
          (or (getf options :id) (%next-world-id status)))))
```

For the first request, substitute the two arguments below. The first is the relevant part of the report before the build. The second contains only the words after the program name.

```lisp
(predict-save '(:running "gen-010" :active "gen-011"
                :ids ("gen-009" "gen-010" "gen-011"))
              '("world" "save"))
```

The second request passes `"--base" "gen-011"`. The third passes `"--base" "gen-009"`. The test prints the parent on the left and the plain save reply on the right. What input to `%next-world-id` changed between requests?

```text
gen-010  gen-012
gen-011  gen-012
gen-009  gen-012
```

The inventory stayed the same. In {file:lilac-os/lisp/world-client.lisp}, `%world-base` prefers an explicit base. Failing that, the host's running ID wins even over the generation in the terminal's environment. Meanwhile `%next-world-id` looks for the highest generation number in the inventory and adds one. The plain save reply prints only that second column. You can't use it to distinguish these requests. These are alternatives. After the first successful installation a fresh inventory includes `gen-012`.

With SBCL and a trusted sibling checkout of LILAC OS, run this from the Handbook root. Set `LILAC_OS_DIR` if the checkout lives elsewhere.

```sh
sbcl --noinform --no-sysinit --no-userinit --script tests/next-login.lisp
```

The test uses invented records and the real report printer. It also tries giving the first request a child name, `custom`. Predict which column changes. Adding a bare name instead of the `--id` option fails in the parser. No request goes to a host.

### Why the labels disagree {#labels}

Follow `%session-user-world` in {file:lilac-os/lisp/hostd-session.lisp}. A locked desktop can qualify. Hash table traversal decides which match comes first. The order in which you logged in gives no guarantee.

Compare `row-state` in {file:generix/apps/epoch/model.lisp} with `%ctl-print-world` in {file:lilac-os/lisp/world-commands.lisp}. Epoch's installed rows show **Host report** for 010 and **This session** for 011. The CLI combines states. The test moves the running flag from 010 to 011 in a copy of the rows. The running label moves with it. The known good label stays on 011. When that row is also running, the list suppresses the next login label. Check status to confirm the choice.

In {file:generix/apps/epoch/views.lisp} the top tile and the working copy Inspector now agree about which desktop is in front of you. Follow {sym:generix.epoch:running|running} and {sym:fork-info}. Both consult the packaged image. The second uses that ID to decide whether to offer **Reload**.

For a regression check, use only a disposable [[world#review|LIVE review]] of your own in B. Choose **Back to working copy**. You should land on B's fork, 011. The proposal stays open and can still block a save. Reopen **Review LIVE definition…** on 011 and choose **Keep transient** to clear your test proposal without recording it. The evaluation itself remains live. Leave an existing review to its author.

Older builds could show 010 as **Current session** and return you to that fork after recording source in 011. The next save could build a perfectly good child of the wrong desktop. In {file:generix/tests/test-epoch.lisp}, `two-login-test` follows the buttons built by {sym:live-review}, then checks the proposed parent in the Save World review without ever starting a build.

## System design

### Could a wrong choice pass every check? {#proof}

Yes. In {file:generix/lisp/world-session.lisp}, the direct command checks this image's fork and sends its base. In {file:generix/apps/epoch/operations.lisp}, {sym:save-fork} checks the chosen working directory and sends that fork's ID. A separate terminal can ask for a build without going through either editor check.

Suppose the terminal picked 010. The client requests a frozen copy for 010. If its ID and parent digest match, the builder can truthfully record 010. In {file:lilac-os/lisp/world-provenance.lisp}, `world-manifest-metadata` compares the build's ancestry with the delivery record. The offline test changes the parent alone in one record, then the digest alone. Both disagreements fail. Two records agreeing on 010 pass that comparison.

In {file:lilac-os/lisp/world-storage.lisp}, the host also checks a local child's parent digest against the installed parent. The offline exercise stops short of that filesystem check. Even an exact match identifies the starting build. It says nothing about a particular edit in a writable directory.

For a second way to get a correct ID and the wrong contents, [[builder#capture|build three trees from the same plan]]. One reader has no Handbook. The other two disagree about the edition.

If the recorded parent **does** match your intention, check which edits reached disk before the freeze. Compare the editor's path with the reviewed path. At B, {sym:working-root} follows B's own fork, so it won't locate your 009 edit. Look for a later [[world#precedence|journal definition]] too. For the person doing the next build, ask for the parent, child and a check of the changed behavior in that child. Each answers a different question.
