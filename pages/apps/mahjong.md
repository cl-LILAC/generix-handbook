---
id: mahjong
title: "Free a pair in Mahjong Solitaire"
label: "Mahjong Solitaire"
precis: "Find the two birds, reveal five tiles, and follow a blocked tile into the Lisp editor."
type: task
reader: both
status: draft
part: apps
order: 56
covers:
  - app:mahjong
  - cmd:open-mahjong
  - sym:free-tile-p
  - sym:matching-faces-p
  - file:generix/apps/mahjong/bloom.lisp
  - file:generix/apps/mahjong/turtle.lisp
  - file:generix/apps/mahjong/save.lisp
  - file:generix/apps/mahjong/table.lisp
  - file:generix/apps/mahjong/mahjong.lisp
  - file:generix/lisp/games.lisp
  - file:generix/tests/test-mahjong.lisp
requires: []
verified: "2026-12-22 generix@558d5c4"
---

# Free a pair in Mahjong Solitaire

## Follow the two birds {#birds}

Choose **Applications → Mahjong Solitaire** or press {key:open-meta-run} and run {cmd:open-mahjong}. The first time you open {app:mahjong}, a bird with a gold lambda on its wing sits on top of the Turtle. A second bird perches at the far right.

Click the top bird, then the one on the right. The counter drops from 144 tiles to 142. The first bird covered a corner of each of the four tiles below it. The other blocked the end of a row. That one pair frees five tiles.

**Undo** puts both birds back. **Redo** removes them again. To cancel a selection, press Escape. Closing the window keeps the current deal and both directions of its history. **Game** lets you restart the same deal or replace it with a new one. Both choices clear your progress.

A tile needs a clear top and at least one open side, left or right. Choose two free tiles with identical faces. Any two flowers marked F also match, as do any two seasons marked S. The numbers on their own are not enough. Keep going until you clear all 72 pairs.

**Hint** or H shows a legal pair. With a tile selected, it looks for a match for that tile. If the board runs out of pairs, undo a move and try another match. Use **Tiles** to browse the illustrations and their Common Lisp examples. The left and right arrow keys turn the pages.

## Under the hood

### What blocks the white dragon? {#dragon}

In the first deal, right-click the framed purple lambda between EVAL and the seven of atoms in the top row. There is nothing above it. Choose **Show blockers**. Both neighbours turn red. Which one must you remove?

Open the tile again and choose **Rule source** to visit {sym:free-tile-p} in the Lisp editor. **Inspect** sends a description of that tile to the object inspector, including its position number and the numbers of its neighbours. Try the following calls in the Listener.

```lisp
(generix.mahjong:free-tile-p nil '(4) '(6))
(generix.mahjong:free-tile-p nil '(4) nil)
(generix.mahjong:free-tile-p nil nil '(6))
(generix.mahjong:free-tile-p '(143) nil nil)
```

The results are NIL, T, T and NIL. Opening either side works. The last call describes a tile with both sides clear and a single tile over it. Even the partial overlap of the top bird prevents removal.

{sym:matching-faces-p} answers a separate question about face numbers. Try 34 with 37, then 37 with 38. The first pair contains two flowers. The second crosses from flowers into seasons.

## System design

### Why can a solvable deal get stuck? {#solution}

A new deal starts with a plan for removing pairs from an unmarked Turtle. At each step the game chooses two free positions and marks them empty. If the plan stalls, the game retries. After a bounded number of attempts it can reuse the opening plan. It shuffles the matching faces onto the planned pairs. Following the plan from the start always works.

Four copies of each ordinary face give you choices. You can take a matching tile from another planned pair. A hint can still find a legal move, but that choice may leave the final copies stacked on top of each other. Undo lets you explore another branch.

The board stores positions in half-tile units. The painter and the rules share those positions, so resizing changes the picture without changing which pairs are legal. Each accepted pair changes a 144-bit occupancy map. All snapshots of the same deal share the faces and removal plan.

The local save contains those faces, the plan, the moves and the undo cursor. Reopening checks the inventory and replays both the plan and the player's moves through the rules. If the file fails validation, the game reports the problem and opens the original Turtle.

On the CPU renderer, {file:generix/apps/mahjong/table.lisp} pre-scales the tile faces, shadows and silk backdrop once per window size and retains the five-layer board in an off-heap canvas so pointer hover and selection repaint only the affected tile rectangles. When {setting:gpu-ui} is enabled, {sym:paint-sprite} uploads the sprite sheets once to persistent GPU textures and coalesces all 288 shadow and tile quads into batched instanced draw calls.

## See also

[[solitaire|Solitaire]] shares the history and artwork drawing code. Compare the two games' ideas of a single undoable action.
