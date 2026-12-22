---
id: epoch
title: "Which desktop will I get tomorrow?"
label: "Generix Epoch"
precis: "Read four choices on the map. Follow an edit into a saved desktop and plan a trial."
type: task
reader: both
status: draft
part: hacking
order: 73
covers:
  - sym:generix.epoch:running
  - sym:confirmable-trial-p
  - app:epoch
  - cmd:open-epoch
  - cmd:review-world-definition
  - sym:status-row
  - sym:restore-link
  - sym:choose-desktop
  - sym:check-selection
  - sym:poll-epoch
  - sym:report-trial-ready
  - sym:generix.epoch:epoch-package-version
  - sym:generix.epoch:epoch-package-self-check
  - file:generix/apps/epoch/epoch.lisp
  - file:generix/apps/epoch/views.lisp
  - file:generix/apps/epoch/herbarium.lisp
  - file:generix/tests/test-epoch.lisp
  - file:generix/apps/epoch/widgets.lisp
  - file:generix/apps/epoch/graphics.lisp
  - file:generix/apps/epoch/model.lisp
  - file:generix/apps/epoch/operations.lisp
  - file:generix/apps/epoch/generix-pkg-epoch.asd
  - file:generix/lisp/world-session.lisp
  - file:lilac-os/lisp/hostd-session.lisp
requires: []
verified: "2026-12-18 generix@83b63cc lilac-os@80b7f3f"
---

# Which desktop will I get tomorrow?

You have two installed desktops. The newer one has your fixes, the older one is running, and someone has scheduled a different OS root for the next boot. What will happen if you log out and back in without rebooting?

## Read the four answers {#map}

Press {key:open-meta-run}, type `>open-epoch` and choose {cmd:open-epoch}. Wait for **Reading** to finish in {app:epoch}. On the **Epoch map**, read the four tiles across the top before looking at the arrows. Try this example on paper.

- **Running desktop** (`PER-USER`) says `gen-007`. That's the installed build this session started from. Live edits or active Tier 2 package overlays can already have changed its behavior (flagged with an overlay or taint pill on the tile).
- **Next login** (`RE-LOGIN` or `TRIAL`) says `local-008`. This account has selected a different desktop.
- **Running OS** (`SYSTEM`) says `os-001`. That's the system root underneath this session.
- **Next boot** (`REBOOT` or `TRIAL`) says `os-002`. That choice affects the machine at reboot.

Expect `local-008` on `os-001` after a successful fresh login without a reboot. You can check both halves on the map: lane **01 Desktop lineage** (`Per-user · switches at next login`, with a `+N live pkg` shortcut whenever Tier 2 live packages are active) and lane **02 Operating system** (`Machine-wide · switches on reboot`), joined by the clickable OS link bridge between them. Clicking either desktop tile brings that build into view. Clicking either OS tile opens **OS & Btrfs**. Looking at a different build changes the Inspector while the four answers stay put.

Press **2** for **Local**, **4** for **Packages**, or **5** for **OS & Btrfs**. Select a row under **Installed desktops** and choose **View on map**. Press **?** for help and **Escape** to close it. Use **1** for the map and **R** there for a fresh local inventory. Text fields take typing first. If there's no personal desktop provider, follow the paper example. A checkout can have working development tools and no managed login choice.

## Find one app among many releases {#packages}

Open **4 Packages** and press **Refresh**. Each app has one row with a version count. Click its triangle or the app name to open the branch. The map's **+N live pkg** shortcut takes you straight to **Installed**. **Updates** lists apps whose active version is older than the latest compatible signed release. Epoch compares dotted numbers, so 1.10 comes after 1.2. Use **All** to inspect other version labels or packages still on the base generation.

Press `/` or `Ctrl+F` and type an app name, version or part of a description. For example, try `calendar`, then a version you saw under it. A match inside a release opens the branch and shows the matching versions. **Enter** moves from the search box to the results. Use Up and Down to select, Right to expand and Left to return to the parent or close it. Home, End and the page keys move through long lists. Escape clears a search while typing. **Clear** also resets the filter to **All**.

Compare **Active** (the account's selection) with **Session** (what loaded here) and **Latest** (the registry's choice). A **Sealed** version is already on disk. Select one to inspect it or activate an inactive copy. Return to the app row for rollback and **Revert to base**. For a signed update, choose **Review update**, check the version and digest, then **Cancel** to leave everything unchanged. See [[packages#rollback|package recovery]] before removing a copy.

## Draw the change before making it {#fork}

Start one step earlier. Put `gen-007` in both desktop tiles. For this exercise assume it's known good, has sources and there's no trial in progress. Leave both OS tiles as drawn. Keep this a paper exercise unless you want to build a private desktop. A preview with **Cancel** is a good stopping point.

1. Select **Running desktop**. In the Inspector choose **Fork World…** and inspect the proposed base. **Open working copy** creates the private tree. If the copy exists, **Open working copy** takes you straight to it. Write down its path beside `gen-007`. Reopen buffers that referred to the installed tree.
2. In Workbench make [[world#reload|the F1 edit]] and save the file. Now evaluate [[world#review|the function returning 73]] in the Workbench REPL. Choose **EPOCH** there, read the package and complete definition, then **Record**. Inspect **Open journal**. On paper add two files under the fork, `lisp/protocol.lisp` and `.lilac/changes.lisp`.
3. In **Local → Working copies** choose `gen-007`. Check the path in **Save World…**. **Build saved desktop** freezes a copy for the build. After success look for a new installed child, here `local-008`. Draw it beside its parent. **All four tiles still have their starting values.**

Select the child and check **Parent**. Look closely at the **Working copy** tile to its right. The map shows the fork of `gen-007` that could produce this child. That directory may have changed again since the build. Saving it again builds a sibling. To continue from the child, select the child itself and use **Fork World…** in its Inspector. LIVE recording and Reload will follow that new base only when you run it.

## Try it and keep a way back {#trial}

Select the installed `local-008`. Choose **Try at next login…** and check **Running**, **Next login** and **Known good**. Press **Escape** to abandon the plan. To continue on paper, accept **Schedule trial** and change only **Next login**. You now have the opening example.

At a real switch, save your work before logging out. Log back in, check **Running desktop** and repeat the F1 probe. Once ready, the trial can confirm automatically after a stability interval. That checks whether the desktop stayed up. You still need to test your change.

- While the trial is pending, select the trial desktop and choose **Return to gen-007…** then **Select desktop** to restore the fallback choice.
- After confirmation, select the previous good desktop under **Local** and choose **Return at next login…** then **Select desktop**. Check **Next login** and start a fresh session to switch back.

Returning leaves the child and working files available. If you see a pending desktop or OS trial, resolve that first. Epoch refuses to start another desktop trial in that state. For a system boot decision see [[generations]].

## Under the hood

### What can a line on the map prove? {#provenance}

Select an installed desktop. **Provenance** shows its recorded origin, parent and available digests. Read **Origin** even when the left tile says **Herbarium**. A desktop with no recorded parent gets that browsing shortcut even when it came from the installer.

The archive digest identifies the packaged bytes. **Verify files** checks the installed tree against its recorded tree digest. **Untracked** leaves that question open. If you see **Modified**, keep a trusted fallback and investigate before switching. **Compare with parent** requires both builds installed. It runs a bounded recursive file comparison excluding `generation.sexp`. Expect a list of differing files, possibly truncated. Inspect the fork and journal separately for the source you intend to build.

Now imagine importing a desktop from another machine that also has an `os-001`. In {file:generix/apps/epoch/model.lisp|model.lisp}, {sym:restore-link} compares the saved restore identity with the one recorded here. The same name with a different identity yields **Different restore identity**. Look at the lower heading in {file:generix/apps/epoch/views.lisp|the map}. **Recorded OS base** follows a matching restore point. **Operating system** falls back to the running OS.

Even a match can show **Writable!**. Matching metadata leaves open whether bytes have changed. Save World records the reported base and restore identity when available. To decide what should travel to another machine, see [[transfer]].

### Which version did search select? {#package-index}

Imagine one local version, 1.2.0, and two signed releases, 1.2.0 and 1.10.0. Predict how many rows you will see. In {file:generix/apps/epoch/herbarium.lisp}, `index-packages` groups by app ID and pairs the local copy with its matching release. With matching builds you get one app and two children. The channel stays part of a signed release's identity. If the registry goes offline the sealed version remains available.

Follow `visible-packages` in {file:generix/apps/epoch/views.lisp} from a version search to the selected row. Searching for 1.2.0 should inspect that version even if a newer one is available. The table asks for rows by index and reuses widgets as the viewport moves. In {file:generix/tests/test-epoch.lisp}, `package-browser-test` jumps to the last of 5,000 sample apps, then finds one older release. Try changing the sample version and predicting which review action appears.

### When a plan goes stale {#stale}

Suppose you preview a return while the trial is running. Before you accept, the stability timer promotes the child. Your plan still describes the old fallback. In {file:generix/apps/epoch/operations.lisp|operations.lisp}, {sym:choose-desktop} captures the status at preview. On acceptance a worker asks for status again. {sym:check-selection} compares active, trial, running, known good and running OS. If any differ, the worker stops before sending the change.

Expect **The current selection changed**. Refresh the map, inspect the newly confirmed desktop and choose the previous good desktop explicitly if you still want to return. The comparison catches a stale preview. The host still has to validate the request because state can change after that check.

## System design

### Who remembers what? {#history}

Workbench and Epoch are two clients of {file:generix/lisp/world-session.lisp|the running session}. Workbench knows which evaluation finished. {sym:remember-result} hands the latest eligible LIVE definition to the session. **EPOCH** on a packaged Editor or REPL calls {cmd:review-world-definition}. You can also start from **Review LIVE definition…** in the running fork. Both paths reach one pending review. Check its name, especially if you have several Workbenches open. A successful Record puts source on disk in the fork. [[world#precedence|Load order]] decides which definition wins in the child.

Epoch knows which object you're inspecting. Its {sym:status-row} shows the running desktop, active desktop, running OS and active OS snapshot. In a packaged desktop, {sym:generix.epoch:running|running} reads the generation of this image. If the host sees another login for your account, look for **Host reports** under that first ID. A source checkout has no packaged ID and can show the host report instead. The map can center on a fifth ID. A host inventory read populates this view. A session job handles a write. {sym:poll-world-jobs} collects the outcome and {sym:poll-epoch} updates open views. Closing the window during Save leaves the job running. Reopen and refresh **Local** before starting another build, since the closed view can miss the jump to the new child.

Which desktop can you confirm? The host supplies one readiness flag for the login in its report. {sym:confirmable-trial-p} checks that the reported desktop matches the trial before trusting that flag. The review checks again before sending the command. [[next-login#button|The two-login case]] shows how one clean status report can still describe the wrong working copy for a save.

Press **7** for **Activity**. Each of the last 100 events has a time, title and outcome. **Latest update** shows the window's current message even when an older event is selected. Copy useful error detail while it's visible. The history lives in this Lisp session. The installed desktop list and login selection live on the host.

Epoch's icons and badges are rendered directly at native physical pixel resolution in {file:generix/apps/epoch/graphics.lisp|graphics.lisp} (using analytic anti-aliasing over a 48×48 vector artboard with a bounded off-heap sprite cache so steady-state frames allocate 0 bytes across HiDPI scales and all bundled themes). Epoch itself ships as a Tier 2 live-updatable package via {file:generix/apps/epoch/generix-pkg-epoch.asd|generix-pkg-epoch.asd}; {sym:generix.epoch:epoch-package-self-check} runs inside an isolated worker before hot-load, and reloading refreshes open Epoch windows in place.

After a trial’s first committed standalone frame, {sym:report-trial-ready} sends the trial ID and session ID directly from the compositor. In {file:lilac-os/lisp/hostd-session.lisp|hostd-session.lisp}, the host checks the user, process, live session, deadline and trial token before starting the grace interval. Opening Epoch plays no part in starting that timer.
