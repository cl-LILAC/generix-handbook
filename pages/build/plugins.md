---
id: plugins
title: "Give the desktop a new menu action"
label: "Build a plugin"
precis: "Load a plugin twice, open two windows and see what survives when you remove the menu."
type: task
reader: both
status: draft
part: hacking
order: 20
covers:
  - cmd:reload-plugins
  - sym:define-generix-plugin
  - sym:load-generix-plugin-file
  - sym:unload-generix-plugin
  - sym:reload-generix-plugins
  - sym:discover-generix-plugins
  - sym:ensure-desktop-menu-item
  - sym:desktop-menu-item-invoke
  - sym:make-native-lisp-window
  - sym:reveal-window
  - setting:plugin-search-paths
  - file:generix/lisp/plugins.lisp
  - file:generix/lisp/desktop-menu.lisp
requires: []
verified: "2026-12-18 generix@bb92f7f"
---

# Give the desktop a new menu action

You have a tool worth keeping within reach. Where should you plug it in? Paint Meter needs a way to open a window. It doesn't need to watch the clock, run a background process or own a global shortcut. A menu action will do.

Start in the [[architecture#practice|practice desktop]] with the Handbook's `examples/paint-meter.lisp` loaded. Keep the file open in a text editor. The experiment below changes the running desktop and leaves the file alone.

## How many menu rows? {#two}

Choose **λ → Paint Meter** twice, starting with no meters open. Click **Sample** twice in the first window. You should see **Sample 2** there and **No sample yet** in the second. Even their content sizes can differ. The desktop tiles each arrival into the space available at the time.

Use the Listener that opened with the practice session. If you closed it, use **λ → Meta-Run...** and `>open-listener`. Paste one line and click **Eval**. Look beside `=>` for the number of menu rows with our ID.

```lisp
(count :handbook-paint-meter generix.desktop-menu:*desktop-menu* :key #'generix.desktop-menu:desktop-menu-item-id)
```

Expect **1**. Load the same file again from the practice checkout. This assumes the [[architecture#practice|practice launch]] with `GENERIX_HANDBOOK_DIR` set to the checkout root. In a preview run, replace the `merge-pathnames` expression with the absolute filename of `examples/paint-meter.lisp` in double quotes.

```lisp
(generix.plugins:plugin-status (generix.plugins:load-generix-plugin-file (merge-pathnames "examples/paint-meter.lisp" (uiop:getenv-absolute-directory "GENERIX_HANDBOOK_DIR"))))
```

Check for `:LOADED`. Count again. Still one. Both old windows should be there, with their readings intact. Their buttons still work.

## Remove the entrance {#unload}

Dismiss any open menu. In the Listener evaluate the following.

```lisp
(generix.plugins:unload-generix-plugin :handbook-paint-meter)
```

Open **λ** again. **Paint Meter** is gone. Count the rows again if you like. The answer should be zero. Now click **Sample** in the first meter. You can still get **Sample 3**. Unloading removed a way to open windows. The windows you created belong to the session.

Close each meter you no longer need using its own title bar. The [[inside-generix#outer|outer desktop]] can intercept {key:close-window} and close the entire practice session. To continue into [[ui-toolkit]], load the file again and keep exactly one meter open. For a completely clean image, close the outer practice desktop and start again.

## Under the hood

### Read the plugin from the bottom {#source}

Find `define-generix-plugin` at the end of `examples/paint-meter.lisp`. Start there and follow each function name upward. Predict which calls will run during loading, which will wait for a menu choice and which won't run until a button is activated.

1. **Load.** {sym:define-generix-plugin} gives the plugin registry a name and a function to call on installation. The `#'` in `#'install-meter` passes a function. The loader calls it without arguments. At this point the buttons and their labels don't exist.
2. **Install.** `install-meter` checks that its menu ID is free. {sym:ensure-desktop-menu-item} places a new item immediately before the stock `:applications` row. It stores `#'open-meter` for later. Passing `(open-meter)` here would call the function too early and without the engine it expects.
3. **Choose.** Selecting a leaf closes the popup. {sym:desktop-menu-item-invoke} calls the stored action with the desktop engine. During input dispatch the session is available through `*active-session*`. We check that this session owns the supplied engine before making anything.
4. **Construct.** `make-meter` returns a new application object on each call. Its local button functions share that particular window's variables. {sym:make-native-lisp-window} registers a surface with the engine. We add the native window to the session's list and call {sym:reveal-window} to focus it.

The menu entry and plugin both use the keyword `:handbook-paint-meter`. Try changing only the **label** in your mind. Which lookups would fail? Neither registry looks up the display text. In fact these are separate registries. The plugin loader uses a case-normalized name. The menu searches its tree for an ID. Our example uses matching names to help you find the two ends.

### Why two registrations matter {#surface}

It's tempting to stop at the call that creates a surface. Read {sym:session-sync-workspace} next. It walks `session-native-windows` to find native windows that might have pixels to send. The engine knows where a surface fits in the scene. The session knows which Lisp objects to ask for fresh content. Omit the push and you have given the engine a neighbor to arrange while leaving the window outside that normal painting loop.

To compare a built-in application, follow {cmd:open-settings} into {sym:open-session-tool}. That path can reuse a live window and calls {sym:launch-application} for a new one. It looks up a registered application descriptor for the title and constructor. Our small tool takes the shorter path directly to a native window. Searching Meta-Run for an `open-paint-meter` command won't find one. Registering a menu action creates no such command.

### Find a failed load {#failure}

A load can return a plugin descriptor marked `:FAILED`. Read the error with the following query. It prints the names and errors of failed plugins in this practice image. If reading stopped before a declaration, look for a name based on the file.

```lisp
(loop for p in (generix.plugins:list-generix-plugins) when (eq :failed (generix.plugins:plugin-status p)) collect (list (generix.plugins:plugin-name p) (generix.plugins:plugin-error p)))
```

Two likely causes are a missing file and a menu ID already in use. Check the path first. If this is a modified menu, check that `:applications` still exists and that nobody owns the new ID. An existing item with that ID would be edited in place by the menu API. Our installation check refuses that edit. The Handbook test deliberately occupies the ID and verifies that the original row survives.

## System design

### What does a plugin own? {#ownership}

Read `registrations`, `register-plugin` and `deactivate` together in {file:generix/lisp/plugins.lisp}. The loader takes an inventory before installation and compares it with the inventory afterward. This includes static menu entries, Workbench modes and drawers, note sources and panel widgets. On cleanup it checks whether the same object still occupies the registration. An entry replaced by a different object deserves to survive.

This explains two limits. An in-place edit to somebody else's menu item can escape the comparison. And the loader has no record of our native windows, Lisp package or functions. If a future version starts a timer or opens a stream, it will need to retain that resource and release it explicitly in an `:on-unload` function. A file load can fail partway through. Make cleanup safe even if installation never finished.

When reloading an existing source, the loader deactivates the old contributions **before reading the new definitions**. A broken replacement can therefore leave you with working windows and no menu action. Repair the file, load it again and open a new window to check a changed constructor. Rebuilding a menu doesn't walk back through the old closures.

### What comes back at login? {#discovery}

The narrower {cmd:reload-plugins} command runs the external plugin loader. Use it only after checking the source files it can load. A manually loaded file can also come back during {cmd:reload-generix}. With no explicit search paths, {sym:reload-generix-plugins} combines discovered files with the recorded paths of loaded plugins. That includes a file you loaded once from the Handbook checkout. Unload it before that reload if you want the experiment to end.

A normal new desktop session discovers trusted files using {setting:plugin-search-paths}. Inspect the actual value before putting anything there. A default search directory is `~/.config/generix/plugins/`. {sym:discover-generix-plugins} looks for Lisp files at the top level and `plugin.lisp` one directory down. An ASDF system definition takes precedence over those files in its directory. Unloading a discovered plugin leaves its source in place, so a later discovery can install it again.

The practice launcher skips startup configuration and plugin discovery. Keep this exercise manual. If you later choose to install a trusted plugin permanently, remember that a desktop generation rollback preserves your home files. A broken personal plugin can follow you into the previous generation.
