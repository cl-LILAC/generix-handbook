---
id: agent-bus
title: "Why can a clean merge break the panel?"
label: "Agent Bus"
precis: "Watch two good branches produce a bad result. Find the check Git could never run for you."
type: concept
reader: both
status: draft
part: agents
order: 70
covers:
  - mode:agent-bus
  - cmd:open-agent-bus
  - mcp:merge_scan_worktrees
  - mcp:merge_overlaps
  - mcp:merge_queue_enqueue
  - mcp:merge_queue_claim
  - mcp:merge_queue_release
  - sym:scan-repo-worktrees
  - sym:merge-queue-claim-next
  - sym:merge-queue-rebase-entry
  - file:generix/apps/agent-bus/bus.lisp
  - file:generix/apps/agent-bus/bus-ui.lisp
  - file:generix/apps/agent-bus/merge-master.lisp
verified: "2026-12-18 generix@bb92f7f"
---

# Why can a clean merge break the panel?

A panel has room for twelve letters. It says **May**. Ada finds a way to make the window narrower. Eight letters will do. Bo changes the caption to **Wednesday**. Both agents check their work. Both are right.

Now show them each other's windows.

## Read the train {#train}

Press `Ctrl+9` in Workbench to enter {mode:agent-bus}. You can also invoke {cmd:open-agent-bus}. Start by looking. The controls on this screen can change real Git checkouts.

- **Agents & Sessions** is a roster. Entries can come from explicit registration or a local process scan. Use **Inspect Object** for details. An agent's description of its progress and Git's view of its branch can disagree.
- **Merge Train** is an ordered queue with worktrees and paths below it. A worktree is a separate checkout of the same repository. Read the repository and branch before interpreting the numbers. Select a row to see its worktree, gate and note. **Inspect Worktree** is useful when a shortened pathname looks ambiguous.
- **MCP Bus & Tap** shows tools and recent events. You can look here without starting a server. The tap is a bounded history in the running image. Clearing it removes evidence for other readers of that image too.

**Refresh** asks for a new process and Git scan. If two branches have edited the same file, look for it among the reported conflicts. A file on this list can have a clean automatic merge. Clicking its name opens a file resolved against the repository checkout, with a fallback to the Generix source tree. Check the full path in Editor before changing it. You may be looking at a third copy.

## Try two edits without a conflict {#lab}

From a Handbook checkout with the Generix and cl-side2 sources available, run the following in a terminal. The first run can spend time compiling Lisp.

```sh
make try-train
```

The example starts a fresh Lisp process and a temporary Git repository. It creates two linked checkouts and a private train file, uses the real queue and Git operations, then removes the practice directory. It doesn't connect to a running Agent Bus. Read the output in three passes.

1. **May in 8 cells** and **Wednesday in 12 cells** both fit. There are three clean checkouts, including `main`. The path `panel.txt` still appears as an overlap because the two branches committed changes to it.
2. **compact merged. caption BLOCKED.** The first branch advanced `main`. The second still starts at the old commit. Main can't move to the second tip without dropping Ada's work. This is a fast-forward refusal. No merge markers were needed.
3. **caption READY.** Git rebased Bo's change onto Ada's branch without complaint. Now run the width check. Nine letters, eight cells. **OVERFLOW**. The example changes the label to **Wed**, checks it again, and advances `main` to the tested commit.

The cells in this example are ASCII characters. A real panel also has to measure its font, padding and scale. The important part is when you measured.

## Under the hood

### Why did a clean file light up? {#overlap}

Start with {sym:scan-repo-worktrees} in {file:generix/apps/agent-bus/merge-master.lisp}. Git identifies the checkouts, including branches with spaces in their paths. For a branch, `measure-tree` combines two sets.

1. Paths committed since the common ancestor with local `main`. Read `main...HEAD` as a comparison starting at that ancestor.
2. Current working changes from Git status, including untracked paths that Git reports.

The dirty count only measures the second set. `compute-worktree-overlaps` groups the union by path and keeps paths with multiple owners. It doesn't parse Lisp, compare line ranges or consult the remote server. A change to a function and a change to its caller can be in separate files and escape this check entirely. In the exercise, move the caption into its own file in both branches. Predict which warning vanishes and which test still fails.

The same records go to the Workbench and to {mcp:merge_scan_worktrees} and {mcp:merge_overlaps}. The UI in {file:generix/apps/agent-bus/bus-ui.lisp} can also construct rows from stored queue information when a fresh overlap list isn't available. A row is a reason to investigate.

### What a claim reserves {#claim}

{mcp:merge_queue_enqueue} adds a checkout to the queue. {mcp:merge_queue_claim} calls {sym:merge-queue-claim-next}. **Claim Next** takes the first eligible queued entry for the repository, regardless of which row you're inspecting. A held or blocked entry waits. The claim can even be for someone else's branch. Check the returned entry before doing work.

The default store lives at `~/.local/share/generix/merge-trains.sexp`. A Lisp mutex orders access inside an image. A companion lock file coordinates the short read, change and rename operation between images sharing that store. Paths through linked checkouts resolve back to the same repository. The example claims from the root checkout and shows a second claim through the other path failing.

`ACTIVE`, `REBASING` and `TESTING` occupy the slot. `READY` does **not**. A successful {sym:merge-queue-rebase-entry} sets the status to ready. {mcp:merge_queue_release} can report status and a note. Neither a status nor an agent name stops someone outside the train from moving a branch.

## System design

### Where should the width check live? {#gate}

Look at `verify-entry`, `rebase-checkout` and `merge-checkout`. They check the selected checkout, branch and dirty paths. The merge path also requires a clean integration checkout on `main` and a fast-forward. **Rebase main** can rewrite the selected feature branch immediately. **Merge -> main** asks for confirmation and can move local `main`. A push is a separate act.

The **Gate** string is recorded metadata. The train doesn't run it. In the exercise `check-width` is a label, and the integration program calls `fits-p` itself. Keep tests for application behaviour with the application. Give the integrator the responsibility of checking the combined result and recording the commit it tested. If either tip moves while you're testing, compare the new pair and repeat the affected checks.

This boundary matters for automation. The bus in {file:generix/apps/agent-bus/bus.lisp} accepts tool arguments from several clients. Executing arbitrary gate text on the desktop would give every contributor of a string a way to run a local command. If you build an automatic gate, map an approved name to a known test in the integration environment and report its result against a commit.

## See also

[[side2]] · [[workbench-tools]] · [[architecture]] · [[ownership]]
