---
id: maintaining
title: "Does the Handbook still describe my desktop?"
label: "Checking a claim"
precis: "Trace a focus request through a real refactor, challenge a test and improve the lesson."
type: task
reader: both
status: draft
part: hacking
order: 110
covers:
  - mcp:sys_focus_window
  - sym:focus-target
  - sym:reveal-window
  - sym:%check-window-target
  - sym:window-json
  - file:generix/apps/agent-bus/bus.lisp
  - file:generix/lisp/session.lisp
  - file:generix/tests/test-agent-bus.lisp
verified: "2026-12-18 generix@2f70796"
---

# Does the Handbook still describe my desktop?

An agent has changed how the desktop brings a window forward. Its report says “All the links still work.” Your question is more specific. **If my original window closes during an Activity switch, could the request land on its replacement?**

Open [[session-focus#failure|the failure cases for request 104]]. Picture the desktop keeping a table of windows. A row for the Lamp panel becomes free. Another window takes the same row. Code holding a reference to the row can now be looking at a different window. A good test needs to change the occupant while the operation is underway.

## Commission a check {#claim}

Try giving your agent the following assignment. You can also follow it yourself. Everything in this exercise can be answered from local files.

> Work read-only. Compare Generix commit 86eb689 with its parent. Show what identifies the window before and after a switch. Find a test that changes the occupant. Tell me how many times it expects focus to run and which user-visible effect might already have happened. Quote the chapter and name the exact source revision you checked. Leave the desktop and agent services alone.

Expect two counts, **zero** and **one**. If the agent gives you only one, ask when the replacement happened. If it reports that nothing changed because the tool returned an error, ask which Activity you're looking at now.

## Find the affected lessons {#which}

Use a Handbook checkout with SBCL installed. Run these from the Handbook root. They don't start Generix.

```sh
bin/lilac-handbook lookup 'Window target changed'
bin/lilac-handbook which mcp:sys_focus_window
bin/lilac-handbook which sym:reveal-window
```

Look for `session-focus` in all three results. The first searches chapter text, including examples. The second finds citations of the {mcp:sys_focus_window} tool. The third also finds [[plugins#source|a plugin lesson]]. A desktop launcher can depend on the same window operation as a remote request. That's a reason to review both callers even when the change arrived under the heading “MCP”.

Here MCP means Model Context Protocol, the interface used by the agent. The tool name is a public address. The Lisp function that handles a call can change while that address stays the same.

## Under the hood

### Compare two implementations {#diff}

Use a sibling Generix checkout with the history of `86eb689`. Substitute its location for `../generix` if necessary. The caret selects the parent commit. Git can compare them while leaving your working files alone.

```sh
git -C ../generix diff 86eb689^ 86eb689 -- apps/agent-bus/bus.lisp
git -C ../generix show 86eb689:tests/test-agent-bus.lisp | grep -A 52 '^(defun focus-identity-tests'
```

Find {sym:focus-target} in {file:generix/apps/agent-bus/bus.lisp}. The link takes you to the edition's source. The Git comparison shows the historical change. On the old side, the handler switches workspaces and hands the original table entry to the focus command. Read the new side looking for `sid`. That's the saved surface ID, a number the handler can look up again.

Follow the call to {sym:reveal-window} in {file:generix/lisp/session.lisp}. Switching Activities runs callbacks. When those return, the session looks up the saved ID again and checks the active Activity before requesting focus. Focus can run callbacks too. Even {sym:window-json} can ask an application to compute its title while assembling the answer. The handler checks the target after these calls.

In {file:generix/tests/test-agent-bus.lisp}, `focus-identity-tests` replaces two commands in a private table. Read the assignments to `surface-entry-id` and `focus-count`.

1. Starting on DEV, the switch to WEB changes the ID in the row. Focus runs **zero** times. The Activity has already changed.
2. Starting on WEB, the switch is unnecessary. Focus runs **once** and its callback changes the ID. The tool refuses to return a successful window report.

These are test expectations. To claim a pass, ask for the result from that revision. To claim coverage of a change during title lookup, ask for a third case that replaces the occupant from the title method. The first two callbacks alone can't settle that case.

### Give the sentence a source {#edit}

The private helper {sym:%check-window-target} compares the engine, the entry found by ID and the active Activity. Try adding that link to the failure discussion in Sessions. This version sends an edited copy through a pipe. Closing the pipe leaves the chapter unchanged.

```sh
awk '
  { print }
  /^covers:$/ { print "  - sym:%check-window-target" }
  /^Request 104 explains/ {
    print ""
    print "After reading the title, {sym:%check-window-target} checks that the original surface still occupies the entry on the active Activity."
  }
' pages/agents/session-focus.md | bin/lilac-handbook lint -
```

Expect a report on **one page**. Its links to other volumes should resolve. Try changing only `[[windows]]` to `[[windows#invented-stop]]` in a scratch copy. Expect an unknown link. A paragraph can cite a name repeatedly. Put it once in `covers` at the top so the chapter declares what it teaches.

Read the messages above the count. Without `build/registry.sexp`, lint can still check chapter links but can't confirm a Lisp name. A stale snapshot can turn an unknown name into a warning. For a real contribution, edit `pages/agents/session-focus.md`, review the diff and ask the integrator to run `bin/lilac-handbook check sessions` on trusted matching sources. That loads Generix and refreshes the registry. It checks references. Ask separately for the behavior test.

## System design

### What changed since publication? {#drift}

Once the book cites a definition, how does a future maintainer discover the connection? In the Handbook, `src/extract.lisp` locates Lisp declarations and `src/drift.lisp` records their line ranges by chapter in the edition's `evidence.sexp`. Whole-file citations cast a wider net. The ranges belong to the published revisions. Looking up the same line number in today's checkout could send you to an unrelated function.

With the published Generix commit and your candidate commit available locally, compare them from the Handbook directory.

```sh
GENERIX_DIR=../generix bin/lilac-handbook drift HEAD
```

`HEAD` here belongs to the Generix checkout. The comparison excludes uncommitted edits. If the two printed hashes agree, expect no changes. A **definition** hit means an edit intersects a recorded range. A **file** hit can come from a broader citation. **Nearby** means another part of a shared file changed. Check the changed paths outside the edition too. A new callback in another file can change what happens between those two identity checks.

### Am I running the code I read? {#checkout}

Imagine you check out a new `lilac-init` and see a green Handbook link check. Next you run the offline service test. Did the test cover the implementation at the link?

The answer depends on which tree each command used. The registry process loads Generix and cl-side2 from the two local checkouts. It can find a companion file by asking Git about the pinned commit, even when another commit is on disk. The offline test loads the Lisp files on disk.

From a Handbook checkout with the sibling projects available, try the following.

```sh
make verify-published
bin/lilac-handbook drift-repo lilac-init
```

The first compares each checkout with the published book. Look for `!!` by the repository name, a different hash, a `+dirty` suffix or an unavailable checkout. The second compares the book to committed changes only. An unsaved edit in Workbench can be absent from **both** reports. Check the buffer and the file before trying to explain an unexpected result.

With all ten projects and the published commits available locally, try the same test against the edition you're reading. Use trusted checkouts. This loads Lisp from them.

```sh
bin/with-edition-roots make verify-published system-offline
```

The helper creates temporary detached Git worktrees for the ten source projects. It passes the directory settings to the whole command, including the test. Your Handbook files stay on the current branch. If the two test runs disagree, you have a narrower question. Which project's revision changed the answer? Compare one directory override at a time. Git removes the temporary worktrees on a clean exit and can discard ignored build products there. The helper reports any changed tree it couldn't remove.

For a new edition, `make verify-roots` accepts new clean Generix and cl-side2 revisions and checks the companion checkouts against `src/snapshot.lisp`. Use the directory overrides it prints to point at separate worktrees. For example, `LILAC_INIT_DIR` should point to the root of the reviewed lilac-init tree. Repeat that override for the test itself. Rebuild any required native library too. Git can confirm the source revision without saying which version of a shared library your running image has already loaded.

Give the agent one last question. Suppose it changes only the title method of a single app. Would the tool declaration move? Would the old test fail? Both answers could be no. The durable part of this lesson is the question about the replacement window. Keep that question, add the missing case and let the implementation links change as the desktop evolves.
