---
id: windows
title: "Where did my window go?"
label: "Windows and Activities"
precis: "Move an Inspector out of a split, find it again and trace who owns each rectangle."
type: task
reader: both
status: draft
part: desktop
order: 50
covers:
  - cmd:pull-window-here
  - cmd:focus-next-output
  - file:generix/lisp/palette.lisp
  - file:generix/lisp/overview.lisp
  - file:generix/tests/test-display-profiles.lisp
  - presentation:desktop-activity
  - presentation:desktop-window
  - cmd:move-window-to-activity
  - cmd:send-window-to-display
  - key:send-window-to-display 2
  - file:generix/lisp/session.lisp
  - cmd:rename-current-activity
  - cmd:switch-activity
  - cmd:move-focused-to-activity
  - cmd:focus-next-window
  - cmd:switch-layout-mode
  - cmd:bsp-toggle-split-axis
  - cmd:toggle-floating
  - cmd:close-window
  - sym:engine-set-activity
  - sym:engine-register-native-window
  - sym:engine-reconfigure-surfaces
  - file:generix/lisp/tier1.lisp
  - file:generix/lisp/windows.lisp
  - file:generix/lisp/session-input.lisp
  - file:generix/c/hal_xwayland.c
  - file:generix/c/hal_input.c
verified: "2026-12-18 generix@83b63cc"
---

# Where did my window go?

Put the Object Inspector beside the Presentation Listener. Send the Inspector to another workspace. Now use the shortcut that opened it. Will you get a second Inspector, bring the first one back, or go to it?

You can answer that question from the desktop. You can also ask the running window manager which windows it knows about, including the ones you can't see.

## Read the desktop {#two-windows}

Generix calls a workspace an **Activity**. Look for the group of Activity buttons on the Front Panel. The initial order is **DEV**, **WEB**, **KERNEL**, **DOCS**. Pick a button by name or use {key:switch-activity 1} for the first position and {key:switch-activity 2} for the second. The number follows the position even after a rename. An **output** is a display. Switching Activity changes the workspace across displays.

Try this in a fresh Generix session with one landscape output and the default **BSP** layout. Start with only the Listener or with both Activities empty. The instructions use DEV and WEB. If you already have these tools open, locate them first in Mission Control with {key:toggle-mission-control}. Escape dismisses the overview. Use a spare session if you'd like to keep a carefully arranged layout.

**Inside a practice window, use the mouse route in each step.** An outer Generix keeps Super combinations. Pressing `Super+Shift+2` can send the entire practice desktop to another Activity on the host. Check that the Front Panel and title bars you use are inside the window.

1. Click **DEV** on the Front Panel. The practice desktop already has a Listener. On a standalone desktop press {key:open-listener} for the {app:presentation-listener}. Look below the input field for **Active windows**. The header tells you the Activity. Each row gives a title, a kind such as `NATIVE`, and dimensions.
2. In **λ → Meta-Run...** enter `>open-inspector` and press Return for the {app:object-inspector}. The standalone shortcut is {key:open-inspector}. The Listener should get narrower and gain a second row. The dimensions describe the window frame, including space occupied by its decorations.
3. Click the middle of the Listener title bar or use {key:focus-next-window} once on a standalone desktop. Leave the input field empty and click the Inspector row. You've pointed at a window in one application to give another application keyboard focus. See [[presentations]] for what changes when the field contains an unfinished form.
4. Click the menu button at the far left of the Inspector title bar. Choose **Move to Activity → Web**. On a standalone desktop with the Inspector focused, {key:move-focused-to-activity 2} also sends it to the second Activity. The Listener expands. Its list loses the Inspector. You're still in DEV.

Run `>open-inspector` again in Meta-Run. **You go to WEB.** This command remembers its live Inspector, switches to the Activity containing it and focuses it. Run `>open-listener` and you go back to DEV. These two commands give you a quick way to travel between the tools. Other launchers can create a fresh window on every invocation.

To undo the move, click **WEB**, then use the Inspector title bar menu again. Choose **Move to Activity → Dev** and click **DEV** on the Front Panel. You should see both rows again. On a standalone desktop you can also focus the Inspector and press {key:move-focused-to-activity 1}. Use the number-row key for position one if your keyboard shows a shifted symbol.

**Give the Activity a name you recognize.** In the practice desktop, right-click its button on the Front Panel. Type a new name for this workspace and press Return. Generix converts it to upper case. If you see **Name already in use**, try a different name. Escape cancels the edit before you commit it. {cmd:rename-current-activity} opens the same editing control for the current Activity. Use the button's position to find it after a rename. Your windows stay together.

## Change one split {#split}

The following shortcuts assume you're on a standalone desktop. In a practice window try the first two commands through the inner **λ → Meta-Run...** with `>bsp-toggle-split-axis` and `>bsp-flip-split`.

BSP stands for **binary space partitioning**. Think of the gap between these windows as a cut through a sheet of paper. Each piece can be cut again independently.

1. Focus either tile. Press {key:bsp-toggle-split-axis}. Side by side becomes top and bottom. Compare the two dimensions in the Listener. Press again to restore the original direction.
2. Press {key:bsp-flip-split}. The two sides exchange places. Press again to exchange them back. With more tiles this moves both branches of the outermost split, possibly several windows at once. Use {key:bsp-flip-parent-split} for the split immediately enclosing the focused tile.
3. Try {key:switch-layout-mode :toggle-monocle}. In **TABBED** the selected tile occupies the shared space below a tab bar. Use {key:focus-next-window} and {key:focus-prev-window} to change selection. Repeat {key:switch-layout-mode :toggle-monocle} to return to the previous layout.

Use {key:switch-layout-mode :bsp} to select BSP directly if you lose track of the layout. Flipping a split twice restores its appearance but marks the tree as edited. Selecting BSP again preserves edited trees and can repack automatic ones.

**Floating** has two scopes. Use {key:toggle-floating} to take one window out of the split and put it above the tiles. Its row gains **FLOAT**. Repeat to tile it again. The window rejoins the current tree and its old slot may have disappeared. The layout cycle {key:switch-layout-mode :cycle} goes from BSP through TABBED to FLOAT and back to BSP. Entering FLOAT floats the Activity's tiles. Leaving it returns ordinary floating windows to tiling, including ones you floated individually. Use the tabbed toggle for a temporary larger view.

## Send a window to another display {#displays}

Focus a window and press {key:send-window-to-display 2} to send it to display 2. The digit selects a connected display from 1 through 9. For the full list, open Meta-Run, type `>send window to display` and choose the row with the right number and geometry. Escape cancels. The window stays in its Activity and keyboard focus follows it. To move it back, choose the original display.

To fetch a window without seeing the other screen, start Meta-Run on the receiving display. If the screen is empty, {cmd:focus-next-output} can select it for new windows. Type `#` followed by a title, check the display number, then hold Shift and press Return. Return alone takes you to the window where it is. A parked window has no display and returns here either way.

You can also run {cmd:pull-window-here}. In that picker, **Return** pulls the selected window. The window joins your current Activity. A shaded window opens up. A floating window stays floating and fits inside the destination work area. To keep the picture clear on one screen, see [[settings#display-lab|display presets]].

## Find a missing window {#find}

- **Same Activity** — Try {key:focus-next-window}. It visits the Activity's windows in table order, including windows on other outputs. A floating window can still cover the tile you selected. Selecting a floating window through its Listener row also raises it.
- **Another Activity** — Hold Alt and tap Tab to step through a switcher spanning Activities, starting with recently focused windows. Release Alt to go there or press Escape while still holding Alt to cancel. In a nested session the host may take this shortcut first. The overview offers a visual alternative.
- **Only a title bar** — Select the window and use {key:toggle-shade-window} to unroll it. For an edge-to-edge fullscreen window use {key:toggle-fullscreen} again.

Close only tools you opened for this experiment. In a practice window use the inner title bar close button. On a standalone desktop check focus before using {key:close-window}. Sending a window away and closing it have different consequences for the application that owns its contents.

## Under the hood

### Ask the running engine {#inventory}

Repeat the trip to WEB, stopping after you send the Inspector away. In the Listener on DEV, enter each form separately and click **Eval**. The prompt says `CL-USER>`, but {sym:session-eval-listener-input} binds the package to `GENERIX.SESSION` while reading and evaluating the form. These short names work there.

```lisp
(list-windows)
```

You get window presentations for this Activity. Now request a small report across Activities. This only reads the table.

```lisp
(let* ((e (session-engine *active-session*)) (w (find "Object Inspector" (engine-list-all-active-surfaces e) :key #'surface-entry-title :test #'equal))) (when w (list (surface-entry-title w) (surface-entry-activity w) (surface-entry-kind w) (surface-entry-output-id w) (= (surface-entry-id w) (engine-focused-surface-id e)))))
```

This input accepts one line. The form finds the first exact title match. Read the `=>` line below the history. Look for a result beginning `("Object Inspector" :WEB :NATIVE`. The final value is false. The Listener has focus because you're typing in it. Compare the Activity and output columns with the result after you send the Inspector back to DEV. The Activity changes. On this one-display setup the output ID stays the same.

The word *active* has two uses here. {sym:engine-list-all-active-surfaces} returns occupied entries across Activities. {sym:engine-list-active-surfaces} filters those entries by current Activity. Even the shorter list can include several tabs with identical geometry. Counting rectangles drawn on screen answers a third question.

An item in the surface list presents as a {presentation:desktop-window}. An Activity descriptor presents as a {presentation:desktop-activity}. The command {cmd:move-window-to-activity} takes one of each. Follow `window-menu-input` in {file:generix/lisp/session-input.lisp}. The title bar menu remembers the window you clicked and lets you pick a destination by name. The numbered shortcut takes the window that has focus and uses a position to find the destination.

Why can the shortcut move an entire practice desktop? In {file:generix/c/hal_input.c} the outer Generix checks for Super before forwarding a key press to a Wayland client. To that compositor, the nested desktop is one client window. Only the inner menu knows which Inspector you clicked.

### Check display order

In the Listener, evaluate `(mapcar (function output-entry-id) (engine-list-outputs (session-engine *active-session*)))`. The first ID is display 1 for {cmd:send-window-to-display}. Recheck after disconnecting a monitor. The number is the position in the current list.

When a display is empty, {file:generix/lisp/session-input.lisp} preserves that choice while the command opens its second picker. A hidden Meta-Run window keeps its backing texture for the next invocation. {file:generix/lisp/overview.lisp} leaves it out of the Mission Control previews.

### Predict the third tile {#third}

Take a 1000 by 700 work area with zero gap, equal splits, no panels and no shaded windows. Open A, then B. Focus A and open C. Before you try it, predict which existing rectangle will stay put.

```text
                 x     y    width   height
A                0     0      500      350
B              500     0      500      700
C                0   350      500      350
```

{sym:engine-reconfigure-surfaces} groups current windows by output. {sym:reconfigure-output} separates floating entries, takes the work area and allows for gaps. {sym:reconcile-bsp} finds the tree belonging to this Activity and output. In an established tree {sym:insert-bsp} splits the focused leaf when it can find it. A was 500 wide by 700 high. The longer dimension was height, so C gets the lower half. B keeps its entire rectangle. A startup batch before focus exists can take a separate path through `seed-bsp`.

Focus C and toggle its split axis. C should now occupy `(250 0 250 700)` in the right half of A's original column. {sym:partition-bsp} computes the child rectangles from the split ratio and available span after subtracting the internal gap. When the division is uneven the second child gets the remainder. This explains a one-pixel difference even with the ratio at one half.

Registering C with the engine left the focus on A. The next-focus order here is still A, B, C. An application opener can explicitly focus C afterward. A split changes placement. The focus cycle walks the surface table. Send C to WEB while it has focus and {sym:engine-move-surface-to-activity} selects the first remaining entry, A. Switch to WEB and {sym:engine-set-activity} looks first for that Activity's last focused resident, then its first resident. Moving into a busy Activity gives you no guarantee that the arrival will be selected.

### Follow a frame across the process boundary {#owners}

Both kinds of window have a `surface-entry` in {file:generix/lisp/tier1.lisp}. Follow the two ways one gets there.

- **Native Lisp window** — {sym:launch-application} calls a registered constructor. {sym:make-native-lisp-window} wraps the application and passes the wrapper as the peer to {sym:engine-register-native-window}. The wrapper points back to the entry. In {file:generix/lisp/windows.lisp}, follow the native method of `window-render-content`. A dirty window draws through its application into a canvas and uploads pixels to a texture. The Lisp image owns the widgets and can inspect their objects.
- **Foreign Wayland window** — In {file:generix/c/hal_xwayland.c}, search for `on_surface_map`. Despite the filename, this handles a Wayland xdg toplevel. The C side puts a handle, dimensions, flags and references to the title and app ID into a map event. {sym:%handle-hal-event} decodes it. {sym:%register-surface} creates a foreign entry with a null peer. The client supplies the contents. Generix can arrange its surface and draw a frame around it.

Now change the split. For an ordinary foreign tile, {sym:configure-entry} subtracts the compositor's frame insets when appropriate and asks the backend for the client size. Follow `CTRL_SURFACE_CONFIGURE` in the C file to `wlr_xdg_toplevel_set_size`. The request crosses a process boundary. The client still has to respond with new content. If the frame resizes correctly but the contents lag, you have a place to look beyond the partition calculation.

Closing a window exposes the same division of responsibility. {cmd:close-window} requests that a foreign client close. The engine removes the entry when it receives the unmap event. For a native window, {sym:destroy-native-lisp-window} calls the application's closing hook, unregisters the window and releases its canvas. A successful return from the command alone tells you little about whether a foreign application has finished.

## System design

### Who gets the next key? {#seat}

Keyboard focus in the engine is one surface ID. A Wayland seat also needs to know which client should receive input. Giving both kinds of window an entry lets a focus command make one selection. {sym:%sync-focus-to-backend} then sends a foreign handle for an eligible, unshaded foreign window on an unlocked desktop. For the Listener it sends a null handle. The C focus handler clears Wayland keyboard focus. The Lisp session can dispatch ordinary keys to the Listener without leaving the previous client as the keyboard recipient.

This explains a useful debugging order. First check the focused ID. Then check for an input owner such as a menu, keybinding recorder or the capture overlay in [[screenshots]]. In {file:generix/lisp/session-input.lisp} these can consume events before the usual global commands and focused native widget. Changing the split or raising a window won't fix an input grab.

### What should a delayed action remember? {#identity}

Imagine an agent that offers to move C after you approve a suggestion. You close C, then open D. The allocator can put D in the exact Lisp structure that represented C. Even testing that the saved structure is active can now give the wrong answer.

Save C's **ID** when proposing the action. At execution time look it up again among live entries, check the expected Activity and abandon the move if the target has gone away or changed context. {sym:cycle-switcher} and {sym:finish-switcher} illustrate the ID and lookup part. A native owner can additionally check {sym:native-window-live-p}, which checks the peer relationship.

The numbered commands in {file:generix/lisp/session.lisp} save both the window ID and the selected output ID. A stale row cannot move the next window into a disconnected display's place. The engine updates the layout on both displays and the session restores focus.

The split tree uses the same distinction. Its leaves store IDs, and reconfiguration prunes departed residents. The frame renderer can consume the resulting geometry without walking a tree for every frame. Across a restart even the ID is the wrong lifetime. {file:generix/lisp/session-workspace.lisp} records descriptions for selected native applications, including file paths and floating geometry where applicable. Restoring a description reopens a tool. Save edited contents separately.

The reverse trip through {file:generix/lisp/palette.lisp} has two targets, the selected window and the display carrying the picker. Closing the dialog can change focus. Save both handles before dismissal and check them again before moving the window. {file:generix/tests/test-display-profiles.lisp} exercises that sequence on two headless KMS displays.

## See also

[[bindings]] · [[presentations]] · [[settings]] · [[ownership]]
