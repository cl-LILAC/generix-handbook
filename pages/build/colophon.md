---
id: colophon
title: "How wide is a word?"
label: "Fonts and glyphs"
precis: "Measure a label, follow one glyph to the screen and find out who drew a missing letter."
type: task
reader: both
status: draft
part: hacking
order: 100
covers:
  - key:open-listener
  - setting:ui-font-mode
  - setting:ui-font-size
  - cmd:reload-desktop-fonts
  - sym:reload-fonts
  - sym:load-font-library
  - file:generix/tests/test-wave-g1a.lisp
  - sym:active-font-paths
  - sym:ensure-fonts-loaded
  - sym:measure-text
  - sym:font-metrics
  - sym:canvas-measure-text
  - sym:canvas-draw-text
  - sym:ui-measure
  - sym:wrap-passage
  - file:generix-font/private-build-plans.toml
  - file:generix-font/Containerfile
  - file:generix-font/LICENSE
  - file:generix/lisp/canvas.lisp
  - file:generix/lisp/ui-widgets.lisp
  - file:generix/c/font_ft.c
  - file:generix/apps/handbook/article.lisp
requires: []
verified: "2026-12-18 generix@83b63cc generix-font@21017a3"
---

# How wide is a word?

A label reads **iiii**. Change it to **WWWW**. The string still has four letters. How much more room should the window ask for?

In our offscreen test the answer was 24 pixels. Changing a single argument made the answer zero. We'll use those readings to diagnose a clipped label, then meet a font with only one letter that still seems to draw a perfectly legible lambda.

## Measure your own desktop {#measure}

Open the Presentation Listener with {key:open-listener}. Paste each form on one line, click **Eval** and read the **=>** result. These queries leave your settings alone.

```lisp
(list (generix.canvas:measure-text "iiii" :font :ui) (generix.canvas:measure-text "WWWW" :font :ui))
```

```lisp
(list (generix.canvas:measure-text "iiii" :font :mono) (generix.canvas:measure-text "WWWW" :font :mono))
```

Here are readings from the Handbook's offscreen test using the two Generix CADR Regular faces at 13 pixels. The last column is how much width an ordinary toolkit label requests for the four Ws.

```text
Face          iiii   WWWW   label
CADR UI         20     44      56
CADR Mono       28     28      40
```

**Try predicting the first result for a new label.** If the label gets the width it requested for four lowercase i's, that's 20 plus 12, or 32 pixels in the UI face. The four Ws alone need 44. No choice of padding can make that replacement fit in the same space. In the mono face both labels ask for 40.

### If your numbers differ {#face}

Start by finding out which faces the desktop located. This query prints only file names. The full result of {sym:active-font-paths} can include personal directory names.

```lisp
(loop for (role path) on (generix.canvas:active-font-paths) by #'cddr collect (list role (and path (file-namestring path))))
```

Look for `GenerixCADRMono-Regular.ttf` and `GenerixCADRUI-Regular.ttf`. Those are candidate paths. A face can fail to open, and a single character can come from a different file. Now check the active size and whether the UI is using mono.

```lisp
(list generix.canvas:*ui-font-size* generix.canvas:*ui-font-use-mono-p*)
```

If you get `(13 T)`, equal widths are quite plausible even with both files present. {setting:ui-font-mode} can route UI text to the mono face. {setting:ui-font-size} affects UI measurements. Leave both alone while diagnosing one label. [[settings#font|The font exercise]] covers changing them. A Linux application drawing its own Wayland surface makes its own font decisions.

### Check the letter itself {#letter}

If a symbol looks wrong, first establish what reached the window. Replace the sample text in the following query with one short, non-sensitive piece of text. Keep the quotes.

```lisp
(map 'list #'char-code "->→")
```

Expect `(45 62 8594)`. The hyphen and greater-than sign are two characters. The arrow is one. A font can offer an alternate drawing that joins characters into a ligature. The ordinary Generix canvas visits these characters one at a time. If the arrow was already absent from the input, changing fonts won't recover it.

## Under the hood

### From twelve extra pixels to one pixel of ink {#ink}

In {file:generix/lisp/ui-widgets.lisp}, find {sym:ui-measure} for `ui-label`. With the default options it adds 12 to {sym:measure-text}. A shrinkable label can instead ask for its minimum width. Its parent has the final say. During rendering a left-aligned label starts five pixels inside the rectangle. The toolkit clips drawing to that rectangle. This is the reason [[ui-toolkit#invalidation|editing the Paint Meter label]] calls for another layout pass.

What does the string measurement count? Try this in the Listener.

```lisp
(multiple-value-list (generix.canvas:font-metrics :font :ui))
```

Our reading was `(10 16 13)`. The shim normally derives **cell width** from the advance of a capital M. **Cell height** comes from the face's line metrics. The **ascender** locates the baseline below the top coordinate. For a draw at y = 4 the baseline is at 17. Multiplying the first number by four predicts 40 for both UI strings. It misses both.

Follow a W through {file:generix/c/font_ft.c}. FreeType supplies a small image of the letter, offsets from the pen and baseline, and an **advance** telling the pen where the next letter starts. The renderer positions the image at the pen plus the left bearing and the baseline minus the top bearing. It steps by the advance even when clipping hides the entire image. Inside the clip, each glyph pixel's coverage controls how much text color gets blended into the canvas.

The result is a row of pixels in memory. The native window still has to upload its changed content and the compositor has to present it. Follow [[architecture#frame|a frame through the desktop]] for the rest of that journey.

### Cut the label down to twelve pixels {#clip}

In `tests/typography.lisp`, `typography-paint` clears a private canvas to transparent and draws white text. It counts every nonempty pixel, including faint edges. The test draws the same four Ws again, this time allowing ink only inside a strip 12 logical pixels wide. Predict which of the following numbers will change.

```text
Face    scale   advance   ink before   ink after
Mono      1×       28         201          83
Mono      2×       30         648         258
UI        1×       44         276          70
UI        2×       44         808         204
```

The advance stays the same within each pair of drawings. Clipping removes ink. The exact ink counts depend on rasterization, so the test checks that some ink remains and some has gone. If a label has a good advance and the last letters vanish, compare its assigned rectangle and inherited clip with its request before looking for missing glyphs.

**Why did Mono grow by two?** The advance column uses logical pixels. The ink columns count physical pixels. At 2× the canvas opens a face at 26 physical pixels, measures four Ws at 60 physical pixels and converts back to 30 logical pixels. At 1× the advance was seven per letter. Rounding a glyph advance to a physical pixel at one size can give a different result from doubling an earlier measurement.

In {file:generix/lisp/canvas.lisp}, compare {sym:canvas-measure-text} and {sym:canvas-draw-text}. Both take the canvas scale into account. A 2× canvas stores the scale as 131072, twice the fixed-point value for one. In custom drawing code, use the canvas-aware measurement for a caret that needs to follow the painted text. The ordinary label's earlier size request uses a base measurement, which helps explain why a tight fit can fail on one display.

For part of a wrapped line, give measurement and drawing the same `:start` and `:end` character offsets. For example, offsets 1 and 2 select the lambda in `aλb`. The [[ui-toolkit#pixels|range stays in the original string]] even when its UTF-8 encoding uses several bytes per character.

### Who drew that lambda? {#fallback}

A **glyph** is a drawable form of a character. Here are three measurements with CADR Mono alone. The coverage query asks whether the renderer could supply the character without substituting a replacement. The last row uses a Unicode noncharacter chosen for the test.

```text
Character         covered   advance   ink
U+0020 space         1          7       0
U+03BB λ             1          7      36
U+10FFFF             0          7      60
```

A space can take room without leaving ink. A missing character can leave plenty of ink. Even a positive coverage result doesn't name the font that drew the character.

To see why, the fixture writes a tiny bitmap font with exactly one letter, **M**, into a temporary file. It opens that file alone and asks the C helper `generix_font_has_glyph` about **M**, **λ**, **é** and **U+00F1** (n with a tilde). Predict the answers.

The result is **1, 1, 1, 0**. The helper looks in the primary face and any registered fallbacks. It also has a small built-in collection of bitmaps, including lambda and e with an acute accent. For a complete miss, it can draw a replacement and mark the result as a substitute.

Add CADR Mono as a fallback. Now the result is **1, 1, 1, 1**. But **é** changed too. Its advance grew from six pixels to seven. Registering the face clears the cached Unicode lookups. The next lookup finds the letter in CADR Mono before it reaches the built-in copy. Imagine a line that fit the window exactly before that change.

To ask about a suspect character in your own desktop, try this one line in the Listener with the current Generix font shim. It checks the 13-pixel regular mono handle. The double colon reaches a private interface. Change `#\λ` to the single character you want to investigate.

```lisp
(let ((f (generix.canvas:mono-font-handle 13))) (if (and f (sb-sys:find-foreign-symbol-address "generix_font_has_glyph")) (generix.canvas::%ft-has-glyph f (char-code #\λ)) :unavailable))
```

A zero for a printable character points to a coverage problem in that handle. A one means a glyph was available somewhere along its search path. If you still see a box, compare the exact character, size and face used by the failing widget. A sequence of individually supported characters can also need shaping that this renderer doesn't perform.

To reproduce the offscreen readings, use a separate SBCL test process with Generix and the Handbook loaded. The fixture needs Generix's `make font` target already built, FreeType with bitmap BDF support and a sibling `generix-font` checkout. Set `GENERIX_DIR` and `GENERIX_FONT_DIR` before starting the process if the checkouts are elsewhere. From the Handbook root load `tests/typography.lisp` and call `(generix-handbook::run-typography-tests)`. It opens private regular faces without discovering system fallbacks.

### Turn a box into a check mark {#strike}

On a machine with no matching symbol font, how does the desktop draw a to-do item? Find `0x2610` and `0x2611` in {file:generix/c/font_ft.c}. Each picture fits in eight bytes. Read from the top down, one byte per row. The high bit is the left edge.

```text
                  1  2  3  4  5  6  7  8
Empty box    ☐   FF 81 81 81 81 81 81 FF
Checked box  ☑   FF 81 83 85 C9 B1 81 FF
```

What changes in row five? Try this in the Listener.

```lisp
(format nil "~8,'0B" (logxor #x81 #xc9))
```

You get `"01001000"`. Counting from one, the second and fifth pixels changed. Both border pixels stayed on. The {file:generix/tests/test-wave-g1a.lisp|small-font test} draws the symbols from the Lisp sources at eight and sixteen pixels, with a deliberately sparse primary font. It catches a missing symbol even if your workstation has a fallback that hides the problem.

## System design

### Who chose the face? {#origin}

Generix CADR is built from Iosevka. The {file:generix-font/Containerfile} selects version 34.9.2 by default. The family carries the SIL Open Font License 1.1 in {file:generix-font/LICENSE}. Read {file:generix-font/private-build-plans.toml} to see why these letters look related. Both plans specify slab serifs, a dotted zero, large parentheses and a curly-tailed lambda. Mono has fixed spacing and contextual ligatures. UI inherits design choices from Etoile, uses quasi-proportional spacing and disables ligatures.

At startup {sym:ensure-fonts-loaded} looks for the native shim and preferred font files. `GENERIX_FONT_DIR` can point at a directory of TTF files, its parent or the font checkout. The search also includes installed and sibling paths, exact family matches via Fontconfig and other available faces. The fallback list can include DejaVu and Noto Symbols. When no FreeType handle is available, the canvas has its own Lisp bitmap path with eight-pixel steps at the ordinary scale. That's a different fallback from the C helper filling a single missing symbol.

### Which change needs a fresh process? {#rebuild}

Installing another face and editing one of those eight bytes are two different experiments. To pick up new font files, invoke {cmd:reload-desktop-fonts} through [[first-steps#commands|Meta-Run]]. {sym:reload-fonts} closes the cached faces and resolves paths again. If you've saved a font handle from the Listener, discard it and ask for a new one.

The built-in rows live inside `libgenerix_font.so`. Look at the guard in {sym:load-font-library}. Once the library is loaded, resolving the fonts again leaves that machine code in place. From the Generix checkout, `make font test-wave-g1a` builds the library and checks it in fresh processes. Test the changed strike in a new desktop session before concluding that your C edit had no effect.

### Read the page you're holding {#reader}

In the native Handbook, narrow the window until a link wraps. Look at the underline under each piece. In {file:generix/apps/handbook/article.lisp}, {sym:wrap-passage} breaks text into measured spans. A span stores its font, position, width and destination. The renderer uses it to draw the underline. The pointer handler uses that same span to decide what you clicked.

There's a useful clue here if your measurements differ from this page. At the default UI size of 13, an ordinary body passage asks for 15 pixels and inline code asks for 14. A code block uses 13. To reproduce a spacing problem, take the exact characters, face, size, display scale and assigned width from the failing run. You now have enough information to separate a different font, a missing character and a clip that's too narrow.
