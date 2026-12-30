---
id: garden
title: "Look a year ahead in The Garden"
label: "The Garden"
precis: "Try a cut, follow a shaded bud into the sun and return to your sapling."
type: task
reader: both
status: draft
part: apps
order: 57
covers:
  - app:garden
  - cmd:open-garden
  - sym:sapling
  - sym:prune
  - sym:grow-to
  - sym:branch-form
  - sym:branch-life
  - file:generix/apps/garden/maple.lisp
  - file:generix/apps/garden/save.lisp
  - file:generix/apps/garden/canopy.lisp
  - file:generix/apps/garden/drawing.lisp
  - file:generix/apps/garden/wind.lisp
  - file:generix/apps/garden/light.lisp
  - file:generix/apps/garden/print.lisp
  - file:generix/apps/garden/wildlife.lisp
  - file:generix/apps/garden/rustle.lisp
  - file:generix/apps/garden/view.lisp
  - file:generix/apps/garden/garden.lisp
  - file:generix/tests/test-garden.lisp
requires: []
verified: "2026-12-30 generix@27d3ad8"
---

# Look a year ahead in The Garden

## Find the first fork {#fork}

Choose **Applications → The Garden** or open {key:open-meta-run} and run {cmd:open-garden}. Your Japanese maple starts as a sapling. Its first year lasts 24 real hours. You can leave {app:garden} closed for a season or a month.

Move the pointer over the sky and hold Space for six seconds. Watch the little branch on the lower right. Release Space to come back to the present.

Now point at the branch directly above it, where the trunk splits to the right. A mark shows where the cut would go. Hold Space again. Watch the same lower shoot reach into the light.

Release Space. Both branches are still there. Click a branch to keep the mark on it while you move the pointer. Escape clears the mark. **Prune** makes the cut permanent, including all the shoots beyond the mark. You can leave both branches growing for as long as you like.

## Frame the maple {#frame}

Widen the window to look out from the veranda across the hills. Press G to send a breeze through the grasses and swing the wind bell. On a clear day, watch for swallows passing behind the leaves. Pull one edge back in for a small garden in the corner of your desktop. The pot keeps its shape and the sky fills the window.

On a fresh sapling, look under the leaves of the low right branch for a cluster of pearl eggs. Scroll over them to zoom in. The twig stays under the pointer as you approach. Drag to pan, even partway through a zoom. Press F or double-click the pot to ease back until you can see the whole tree. As the maple grows, this view keeps the crown in sight until you move the camera again.

## Watch the maple mature {#age}

Follow one of the low forks from your first autumn. Over the next few weeks its tips can reach out from under the taller branches. Look again in winter to see the wood thicken and roots spread over the moss. The maple carries fuller sprays of leaves as it matures over the following months.

A full crown keeps changing on its own. Occasionally a shaded tip gives way and a bud opens elsewhere. You can leave the tree alone for years. A cut leaves the thickness of the remaining trunk intact.

## Follow a silk moth {#life}

Press Right to explore the coming year an hour at a time. Left goes back an hour. With no selection, you can leave the pointer over the eggs and keep watching. Select a branch first to explore a possible cut. Escape returns to your maple.

Watch the same twig for the caterpillar, then the silk cocoon. When the sky darkens, look for the pale moth in flight. An empty case stays on the branch through winter. If you prune an occupied branch, the moth finds another place to shelter.

After a shower, look for dew on a web and a snail crossing the moss. Moisture and shade help new tufts spread around the roots. Fireflies appear on clear evenings, mushrooms near the stone in damp autumn weather. In the second spring, look for a nest in a fork.

## Change the atmosphere {#light}

Open **Light** and try **Watercolour**. Zoom in on a leaf and watch how the pale pools of colour move with it. Pull back until you see the front of the bench. After rain you may catch a reflection of the pot in the wood.

Try **Moon gate** for a darker sky. Choose **Light → Mix** to change the ink, sunlight, moonlight and paper independently. **Reset** restores the chosen preset. L cycles the four treatments. The tree and its light settings come back together when you reopen the window.

Sound starts off. Choose **Sound** or press M to hear the breeze and the patter of showers. G sends another one. **Light → Still print** stops automatic motion, makes camera changes instant and takes a Space preview straight to next year. **Resume motion** brings the breeze back. The seasons keep passing either way.

## Under the hood

### How many shoots does a cut take? {#expression}

Right-click the upper right fork on a fresh sapling. Branch 10 holds five shoots. In the expression below, a fork holds its own number followed by its children. **Inspect** opens the expression in the object inspector. **Growth rule** visits the Lisp source.

```lisp
(fork 10 (fork 11 (bud 12) (bud 13)) (bud 14))
```

Try the same experiment with a separate sapling in the Listener. {sym:sapling} accepts a planting time. {sym:prune} returns another tree. Neither call touches the maple in the window.

```lisp
(let* ((a (generix.garden:sapling 0))
       (b (generix.garden:prune a 10)))
  (loop for tree in (list a b)
        collect (generix.garden:branch-form
                 (generix.garden:maple-root
                  (generix.garden:grow-to tree 3600)))))
```

Find 16 in each result. After the first hour the shaded shoot is still a bud. In the second tree it has a child. Look at {sym:branch-form} in {file:generix/apps/garden/maple.lisp} to see how each branch becomes an expression.

### Who lives on this branch? {#inhabitants}

Right-click the lower right shoot before the first hatching. In addition to the branch number you can see a nested form for its inhabitant. Try {sym:branch-life} in the Listener to see the occupants of an entire tree.

```lisp
(let ((tree (generix.garden:sapling 0)))
  (generix.garden:branch-life tree (generix.garden:maple-root tree)))
```

Look for `(bud 16 (inhabitants (silk-moth :eggs)))`. The expression and the artwork in {file:generix/apps/garden/wildlife.lisp} use the same branch numbers.

## System design

### Does closing the window change the forecast? {#clock}

The forecast and the saved maple use the same {sym:grow-to} function. Each spring and summer the tree distributes a limited supply of energy among its shoots. A bud samples morning, midday and afternoon light. Its neighbours, inherited direction and exposure help it choose an open path up or out. From the second year onward, on alternate flushes, a shaded tip can also reach for low sunlight on its side of the tree. The advantage fades as the tip clears the branches above it.

The woody structure has room for 156 shoots. Every 28 garden years a full crown can shed one shaded tip at budbreak. The original branches, forks and moth host are protected. The next flush can put the freed space to use. Each surviving limb remembers how much wood it needed before a cut or a natural loss. The test in {file:generix/tests/test-garden.lisp} compares 10,958 daily visits with a single jump to the same age.

The save holds the planting time, the last hour of growth, the branches, the moth’s host branch, moss growth and the atmosphere settings. Weather follows from the planting time and garden hour. Older trees keep their branch numbers when loaded. Opening the window processes the intervening growth in order. A preview has its own clock and never writes the save. The reopening test in {file:generix/tests/test-garden.lisp} compares an entire year of predicted growth with the tree that returns after a day away.

### What moves when the breeze passes? {#wind}

The Lisp drawing supplies wood, buds and engraved leaf shapes. In {file:generix/apps/garden/canopy.lisp}, one stem carries a single leaf or a spray of three or five. The biggest crowns use at most 1,750 moving stems. The fine twigs renew under the winter snow. The sprays share the motion of their stems. Two GLisp passes in {file:generix/apps/garden/wind.lisp} turn the blades about their stems and paint them in depth order. A third pass in {file:generix/apps/garden/light.lisp} moves the branches, changes the light and adds paper grain. Open **Light → Mix → GLisp source** to read it in the editor.

The sky, ridges and tree move by different amounts as you drag. The eaves stay at the edge of the print. Mist, grasses and passing birds share the breeze clock, so the whole scene rests between gusts. The shorter side of the window sets the scale of the tree. Branches, cut marks and inhabitants share its coordinates, so you can pan a twig to the far left of a wide window and still select it. Changing the view keeps the preview at the same instant and leaves the light reaching each bud unchanged.

For small prints the GPU can average up to four samples per pixel before returning the image. Look at the fine gold line on the pot as you narrow the window. {file:generix/apps/garden/print.lisp} keeps the leaf textures through the resize, batches its EGL passes into a single context entry, skips the pose and canopy passes whenever wind, season and crop are unchanged (such as pigment mixing or static glides), and uses double-buffered asynchronous PBO readback during animation so fast GPUs can animate breezes and previews at 60 FPS. {file:generix/apps/garden/drawing.lisp} rasterizes wood geometry with unboxed single-float curves, and hovering a branch invalidates only the mark bounds rather than the full viewport.

The stereo rustle follows the same wind front across the crown. Between breezes the window can repaint from a retained picture. Machines without OpenGL ES 3 use a simpler still print.
