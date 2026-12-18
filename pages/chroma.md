---
id: chroma
title: "CHROMA: change a Game Boy game while it runs"
label: "CHROMA"
precis: "Play, rewind and look inside Game Boy Color games, then recolor them as they run."
type: task
reader: both
status: draft
part: apps
order: 10
covers:
  - app:gbc-studio
  - app:chroma-visual-studio
  - cmd:open-gbc-studio
  - cmd:open-chroma
  - cmd:open-chroma-visual-studio
  - cmd:chroma-build-and-run
  - cmd:open-in-gbc-studio
  - sym:defchroma-program
  - sym:chroma-workbench-eval-and-patch
  - sym:gbc-machine-protocol
  - mcp:chroma_eval
  - mcp:chroma_hot_patch
  - mcp:gbc_screenshot
  - file:generix/apps/chroma/**
  - file:generix/apps/gbc-studio/**
requires: [libsameboy]
verified: "2026-12-17 generix@3c43739"
---

# CHROMA: change a Game Boy game while it runs

Change one green slime and watch its three companions change with it. All four draw their colors from the same palette. You can try the same trick on the arena floor with five lines of Lisp.

## Try it

1. Press {key:open-meta-run}, type `CHROMA` and choose {app:gbc-studio}. The separate {app:chroma-visual-studio} window is for editing assets.
2. Click **OPEN**, then **CHROMA**. Select **Slime Arena**, click **LOAD** and press **RUN** if paused.
3. Click a green slime. Look for **SPR** in the strip below the screen. If you caught the floor, pause and try again. Click **EDIT PAL**. In **MAKE** → **PAL**, select swatch **2** (third from the left). Click near the right end of **R5** to add red. Resume if paused. All four slimes turn yellowish as they move. The knight keeps its gold.

## Tips & tricks

- Cycle the **DEBUG** button through **PLAY** to **BLINK**. Watch the registers and memory light up as they change.
- Click **REW** to step back one snapshot. A full buffer holds about 12 seconds of play.
- Double-click a sprite to open its tile in **MAKE** → **SPR**. Paint a pixel and watch for every copy of that tile on screen.

## Sharp edges

- **Moving squares instead of a game?** The mock emulator can draw a test pattern. To run the game you need libsameboy. For a source build, run `make lib` in SameBoy, then `make gbc SAMEBOY_DIR=<path-to-SameBoy>` in Generix and restart Generix. {#no-libsameboy}
- **Live colors last until the game writes its palettes again.** **RST** resets Slime Arena. **EXPORT** writes the compiled ROM, symbols and a single-file Lisp cart under `build/` in Generix’s working directory. To keep the new color, edit `#38E068` in `ArenaObjPalettes` in the game source, rebuild and export.
- **Save your code before using EMIT->CODE.** The command replaces the **HACK** → **CODE** buffer with Lisp for the selection.
- **Opening a ROM file?** On close, Studio saves patch history and bookmarks beside it in `<rom>.chroma-session.sexp`. For read-only folders, look under `generix/chroma-sessions/` in your XDG data directory.

## Under the hood

Open {file:generix/apps/chroma/goal-game.lisp} and find `ArenaBgPalettes`. The first four colors belong to background palette 0. The floor alternates between palettes 0 and 1. Give just the first one a lava glow.

With Slime Arena running in the active Studio, paste only this form into an empty Super-Workbench code buffer. Review it, switch **SANDBOX** to **LIVE** and click **EVAL BUFFER**. This runs in your desktop process. The sandbox has no access to the running game. The Handbook CLI and static preview do not execute live examples.

```lisp try id=lava-floor live scope=snippet
(generix.workbench-eval:queue-desktop-command
 (lambda ()
   (chroma:chroma-workbench-eval-and-patch
    '(defpalette "lava-floor" :bg 0
      '("#401808" "#F08A30" "#5A6C8E" "#161B28")))))
```

Orange lines appear on half the floor tiles. For a second pass without resetting the game, replace the first two colors with `#283044` and `#38445E` and run it again. Switch back to **SANDBOX** when done.

{sym:queue-desktop-command} schedules the change on the UI thread. Inside Studio you can instead put just the inner `(defpalette ...)` form, without its leading quote, in **HACK** → **CODE** and click **EVAL FORM** with the cursor inside it. Both routes call {sym:chroma-workbench-eval-and-patch}. The dispatcher recognizes the form before ordinary Lisp evaluation and uses the palette kind and index to choose the destination.

## System design

**Which change survives a restart?** Follow the colors from source to screen.

1. **The compiler builds the cartridge.** Inside {sym:defchroma-program}, {sym:defpalette} defines color data and {sym:deftile} turns pixel rows into tile data. {sym:chroma-compile-and-load} in {file:generix/apps/chroma/studio-bridge.lisp} loads ROM bytes and symbols into the emulator. Slime Arena’s startup code copies `ArenaObjPalettes` into palette RAM. Search for `emit-entity-oam-sync` to see why all four slimes use sprite palette 1.
2. **Studio and MCP share the palette writer.** Follow the slider in {file:generix/apps/chroma/visual-editors.lisp} or {mcp:chroma_hot_patch} in {file:generix/apps/chroma/semantic-debug.lisp}. Both reach {sym:chroma-hot-patch-palette}. It updates matching in-memory palette assets and writes four RGB555 colors as eight bytes. Sprite palette 1 starts at byte 8 of `:obp`. The lava patch starts at byte 0 of `:bgp`. The compiled ROM stays intact.
3. **The emulator owns the live bytes.** Find {sym:gbc-write-region} in {sym:gbc-machine-protocol} in {file:generix/apps/gbc-studio/protocol.lisp}. The SameBoy implementation in {file:generix/apps/gbc-studio/sameboy-backend.lisp} calls `gx_gbc_write_region` in {file:generix/c/gbc_sameboy_shim.c}. If the bytes changed but the next frame still looks wrong, check the palette cache refresh there. Capture the frame with {mcp:gbc_screenshot}.

**Where do the editors and MCP diverge?** {mcp:chroma_eval} calls {sym:chroma-eval-form} directly. It shares the palette writer, but the editor dispatcher adds live tile and scene patches. Try tracing a {sym:defproc} that outgrows its ROM slot. {sym:try-patch-section} in {file:generix/apps/chroma/linker.lisp} checks the fit. MCP can report `reload_required`. The editor can reload the registered game and lose the oversized change. To include it, evaluate the whole updated game definition.
