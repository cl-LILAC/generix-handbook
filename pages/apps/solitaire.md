---
id: solitaire
title: "Move a run in Solitaire"
label: "Solitaire"
precis: "Undo a move that revealed a card, then test the rule for placing a queen."
type: task
reader: both
status: draft
part: apps
order: 55
covers:
  - app:solitaire
  - cmd:open-solitaire
  - sym:tableau-fit-p
  - file:generix/apps/solitaire/klondike.lisp
  - file:generix/apps/solitaire/history.lisp
  - file:generix/lisp/games.lisp
  - file:generix/apps/solitaire/table.lisp
  - file:generix/apps/solitaire/deck.lisp
  - file:generix/apps/solitaire/solitaire.lisp
  - file:generix/tests/test-solitaire.lisp
requires: []
verified: "2026-12-22 generix@1d2c824"
---

# Move a run in Solitaire

## Reveal a card and put it back {#run}

Open **Applications → Solitaire** or use {key:open-meta-run} to run {cmd:open-solitaire}. In {app:solitaire}, build the four foundations from ace to king by suit. In the seven columns below, build down in alternating colours. Only a king can fill an empty column.

Click **Hint**. A selected card and its possible destinations light up. If the hint suggests drawing, click the face-down stock at the top left or press Space. Click the empty stock to recycle the waste. Double-click a playable top card to send it to its foundation.

Look for a move that uncovers a face-down card. Drag the first face-up card of a column onto a highlighted pile, or click the card and then its destination. Every card below it travels with it. The newly exposed card turns over.

Click **Undo**. The entire run returns and the revealed card turns face down again. Click **Redo** to redo it. Moving in a new direction after undo clears the redo history.

**Game** offers a new deal drawing one or three cards at a time. **Restart this deal** restores the original shuffle. Both choices replace the saved progress. To keep playing later, close the window. **Finish** sends the remaining cards home once all cards are exposed, the stock is empty and at most one waste card remains.

## Under the hood

### Can a red queen land here? {#queen}

Right-click a face-up card. **Inspect card** shows its number, rank, colour and suit. **Inspect pile** shows card numbers in play order, with the playable end first. **Explain move** highlights legal destinations. **View rule definition** asks the editor to find the corresponding Lisp function.

A queen of hearts has number 37. A king of spades has number 51 and a king of diamonds has number 25. Predict what happens when you switch kings, then try these forms in the Listener.

```lisp
(generix.solitaire:tableau-fit-p 37 51)
(generix.solitaire:tableau-fit-p 37 25)
(generix.solitaire:tableau-fit-p 51 nil)
```

The results are T, NIL and T. Both kings are one rank higher. Only the black king accepts the red queen. The third call asks whether the king can start a column. {sym:tableau-fit-p} checks the boundary between two cards. The game has already checked that the selected run is face up.

## System design

### What does undo own? {#history}

Dragging changes the position of the picture. The deal stays intact until the rules accept the drop. A successful move creates one new state with the transferred run and the change to the hidden card count. History can therefore undo both changes in one step. A rejected drop adds no history.

The saved game contains the original permutation, draw count and accepted actions. Reopening reconstructs the states by applying the rules again. A change to the rules can make an old sequence impossible to replay. A change to the deck illustration leaves the same sequence playable.

On the CPU renderer, {file:generix/apps/solitaire/table.lisp} caches pre-scaled card faces (via {sym:paint-cached-sprite} in {file:generix/lisp/games.lisp}) and retains the stationary felt and piles in an off-heap canvas; dragging invalidates only the union of the old and new lifted-stack bounds. When {setting:gpu-ui} is enabled, {sym:paint-sprite} routes directly to cached GPU textures and coalesced instanced quads in {file:generix/lisp/gpu-ui.lisp} without CPU scaling or per-frame texture uploads.

## See also

[[mahjong|Mahjong Solitaire]] uses the same history to undo a matched pair.

[[lispcalc|LispCalc]] keeps a different kind of history. Compare what the calculator keeps on the tape with the actions Solitaire needs to replay a deal.
