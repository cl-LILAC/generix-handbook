---
id: dividing
title: "Why doesn't moving right undo moving left?"
label: "Dividing a workspace"
precis: "Resize a pane, swap two tiles and predict where a sideways move will take you."
type: task
reader: both
status: draft
part: desktop
order: 52
covers:
  - cmd:move-window-up
  - cmd:move-window-down
  - key:move-window-up
  - key:move-window-down
  - cmd:promote-master
  - key:promote-master
  - sym:engine-promote-to-master
  - cmd:bsp-resize-split-grow
  - cmd:bsp-resize-split-shrink
  - cmd:bsp-equalize
  - cmd:bsp-flip-parent-split
  - cmd:bsp-rotate-tree
  - cmd:bsp-rotate-window
  - cmd:bsp-swap-windows
  - cmd:bsp-move-to-corner
  - cmd:move-window-left
  - cmd:move-window-right
  - setting:window-gap
  - sym:insert-bsp
  - sym:partition-bsp
  - sym:engine-bsp-move-window
  - sym:engine-bsp-rotate-tree
  - sym:engine-bsp-rotate-position
  - sym:engine-bsp-resize-split
  - sym:engine-set-bsp-ratio
  - sym:prune-bsp
  - file:generix/lisp/tier1.lisp
  - file:generix/lisp/session.lisp
  - file:generix/lisp/session-input.lisp
verified: "2026-12-18 generix@cc259c1"
---

# Why doesn't moving right undo moving left?

Investigate the gap between windows. Give Settings the full height for its long list, the Inspector enough room for the setting details and the Listener a small tile for experiments. Then lend the Listener the tall slot. How do you put it back?

## Make the bench {#bench}

Start on an empty BSP Activity with one landscape display and click-to-focus. Use a spare session if these tools are already open. Their shortcuts [[windows#two-windows|follow existing windows]]. A fresh practice desktop already has a Listener. Close that unused Listener first and keep the reader on another Activity or device. The order matters here. If the [[inside-generix#outer|host takes Super]], use the diagrams to predict what will move.

1. Press {key:open-settings} for **Settings** (A), then {key:open-inspector} for the **Inspector** (B). B should have focus on the right.
2. Press {key:open-listener} for the **Listener** (C). Expect A on the left, B above C on the right. On a wide display B and C may sit side by side. With C focused, use {key:bsp-toggle-split-axis} once if you need to stack them.
3. Keep C focused. Tap {key:bsp-resize-split-grow} twice. **B grows.** Each tap adds five percentage points to the first child's share. Here that's the upper tile. Use {key:bsp-resize-split-shrink} twice to undo, or leave B larger for the experiment.

If the left column grew, focus was on A. Its nearest split divides the whole workspace. Use {key:bsp-equalize} to reset **both** cuts. A gets about half the area and B and C a quarter each. Focus C and retry step 3.

In A choose **Settings**. Scroll past **Input & Power** to {setting:window-gap}. Hold Super and right-click its name without dragging. Read the value in B. Leave it unchanged.

## Borrow the tall slot {#exchange}

With B larger than C, focus the Listener using {key:open-listener}. Press {key:move-window-left}. C and A trade places. Press {key:move-window-right}. The Listener goes back across the divider and lands **on top**. The Inspector occupies the left and Settings the bottom right.

To restore the arrangement, hold Super and left-drag the Listener onto the Inspector. Release inside the Inspector. Now Super-drag the Listener from the left onto Settings at bottom right. Focus follows the window you picked up. Next time, use an explicit drag both ways.

To give C the larger right-hand slot, use {key:bsp-flip-parent-split}. Press it twice with C focused. The 60 percent share stays upstairs. If the entire stack travels across the display, you've flipped the root with {key:bsp-flip-split} or focused A.

## Take the shortest route {#promote}

Restore A left, B above C, with C focused. You want the Listener on the left for a minute. This time press {key:promote-master}. The Listener takes the tall slot. Pressing it again leaves the Listener there. **Promote** always asks for first place. To undo it, focus Settings in the lower right and promote that window. Focus the Listener again.

For a shorter trip upstairs, {key:move-window-up} exchanges C with B. Use {key:move-window-down} to get back. Why does that pair reverse cleanly in this arrangement when left and right didn't? Both times there's only one neighbor across the horizontal edge of the smaller window.

## Under the hood

### Measure the cut {#measure}

What heights would the Listener report if the workspace measured 1236 by 836 and the gap were 12? Count the gaps before dividing. The **work area** is what remains after desktop reservations. In {file:generix/lisp/tier1.lisp|Tier 1}, {sym:output-work-area} accounts for the top bar and space reserved at the bottom. Use frame dimensions for this calculation.

- Subtract two outer gaps. The tree gets 1212 by 812.
- Take 12 out of 1212 for the vertical divider. The root gives 600 units to each side.
- On the right, take 12 out of 812 for the horizontal divider. Two taps have taken B's ratio from 0.50 to 0.60. That gives B `round(800 × 0.60) = 480` and leaves C `800 − 480 = 320`.

Submit this single line with **Eval** in the Listener after restoring the three windows. It reads the active Activity across outputs.

```lisp
(mapcar #'surface-entry-height (engine-list-active-surfaces (session-engine *active-session*)))
```

The example workspace returns `(812 480 320)`. Compare your numbers to **Active windows**. The result follows surface table order, which can differ from reading order on screen. Even without knowing the work area, subtract the two short heights from the tall one. The difference should be one gap.

{setting:window-gap} defaults to 12. Lithograph raises gaps from 1 through 9 to 10. Small work areas can cap the gap. {sym:partition-bsp} rounds the first share and gives the remainder to the second, with a minimum size for each. {sym:engine-bsp-resize-split} clamps the ratio to 0.15 through 0.85. Once you hit a limit, counting keystrokes backwards can overshoot.

### Choose a neighbor {#neighbor}

The commands {cmd:move-window-up} and {cmd:move-window-down} ask about neighbors. {cmd:promote-master} asks about order. In BSP, {sym:engine-promote-to-master} exchanges the target with the first leaf on its output. Try predicting where that leaf will be after a rotation before calling it the “left” slot.

Open {sym:engine-bsp-move-window}. The engine considers tiles whose centers lie in the requested direction. It prefers a facing edge with positive overlap. Among those candidates the smaller gap wins, then the wider overlap. If no candidate overlaps, a diagonal neighbor can win on distance.

On the way left C has one candidate. On the way back both candidates are 12 units away. B shares 480 units of the tall edge and A shares 320. B wins. Even a tie is predictable. The first equally ranked leaf in tree order keeps its place.

{cmd:bsp-swap-windows} takes two explicit window entries or surface IDs. The Super-drag path in {file:generix/lisp/session-input.lisp|the input dispatcher} remembers the source ID on press and looks up the window under the pointer on release. Both the command and the drag call {sym:engine-bsp-swap-windows}. Directional moves share its underlying {sym:swap-leaves} operation. A swap exchanges two occupants, leaving the dividers in place.

### Name the destination in Lisp {#corner}

Back at A left, B above C, try the engine operation behind the unbound command {cmd:bsp-move-to-corner}. These forms **move the focused tile**. In the Listener, submit the first one and leave the Listener focused.

```lisp
(and (engine-bsp-move-to-corner (session-engine *active-session*) :top-left) t)
```

The engine returns the moved entry on success. The final `t` in `and` turns that entry into a short answer, `T`. The Listener now occupies the entire tall slot. Repeating the form gives `NIL` because it's already there. Return it to the smaller slot with the second form.

```lisp
(and (engine-bsp-move-to-corner (session-engine *active-session*) :bottom-right) t)
```

{sym:engine-bsp-move-to-corner} chooses the nearest existing tile on this output. The ordinary {key:snap-window :top-left} shortcut takes a window out of the tree and floats it in a corner region. For a two-way exchange, use the BSP operation.

## System design

### Which order changed? {#rotation}

Restore A left and B above C with B larger. There are two commands called rotate. Try each with C focused. Tap deliberately and watch the active frame.

- {key:bsp-rotate-window} swaps the focused window with the next leaf in tree order, wrapping around. Read the slots as left, top right, bottom right. Three taps take `A B C` through `C B A` and `B C A` to `B A C`. C is home. A and B have traded places. Three more taps restore all three.
- {key:bsp-rotate-tree} turns every split clockwise. A spans the top. C sits below on the left and B below on the right. On the example work area their widths are 480 and 720. Three more turns restore the arrangement.

Compare {sym:engine-bsp-rotate-position} with {sym:engine-bsp-rotate-tree}. The former uses the same exchange as a drag. It swaps IDs in the leaves and also exchanges slots in the surface table, so {key:focus-next-window} can have a different successor. A structural rotation changes the tree alone. At an old top/bottom cut, the bottom child becomes the left child. Its ratio becomes `1 − 0.60`. That's why B keeps the larger share during rotation but gives it up during a parent flip.

### Which state survives? {#lifetime}

{sym:reconcile-bsp} finds a tree by Activity and output. When the third tool opens, {sym:insert-bsp} splits the previously focused leaf across its longer dimension. Only afterward does the new tool take focus. A batch of windows arriving before first focus can take the separate {sym:seed-bsp} path. This is why the launch order matters.

{sym:finish-bsp-edit} marks the tree as edited and asks the engine to recompute geometry. Reconfiguring, visiting another Activity and coming back, or switching to tabbed and back preserves the two cuts if the residents stay put. Selecting BSP again can repack an automatic tree. Equalizing an edited tree resets ratios and leaves it edited. [[window-policy#layout|The exported Activity layout]] remembers the mode. It doesn't record these cuts.

For a final prediction, imagine floating A and immediately tiling it again with focus still on A. {sym:prune-bsp} drops the left leaf and promotes the entire right branch. B now spans the top at 60 percent. When A returns, there's no focused leaf in the tree. Insertion falls back to the last deepest leaf, C. Its wide rectangle splits side by side. A ends up **bottom right**. To see this yourself, focus Settings and use {key:toggle-floating} twice. Leave this experiment until you're ready to dismantle the layout.

If you're designing a resize command, choose its scope deliberately. The two bracket shortcuts in {file:generix/lisp/session.lisp|the session commands} change one parent. Equalize visits the splits on the current output of this Activity. {sym:engine-set-bsp-ratio} changes **every existing tree** and the starting ratio for future cuts. In the private test we set that default to three fifths, equalize, then split a tile 600 wide by 400 high with a gap of 12. The new pair gets widths of 353 and 235. The default survived.

Close only the tools you opened, checking focus before each {key:close-window}. The last departure removes the empty tree.
