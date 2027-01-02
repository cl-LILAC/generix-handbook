<!-- Generated from pages/ by make preview. Edit the chapter sources. -->

# Building Generix

Generix Handbook · Draft · Generix `8c7c4da`

<details>
<summary>Source revisions for this edition</summary>

- [generix](https://github.com/cl-LILAC/generix/tree/8c7c4da033c59f135f5f9838015082679b639c4c) `8c7c4da033c59f135f5f9838015082679b639c4c`
- [cl-side2](https://github.com/cl-LILAC/cl-side2/tree/1300f90ed3c12ebefa04834bf53da224e8736342) `1300f90ed3c12ebefa04834bf53da224e8736342`
- [lilac-os](https://github.com/cl-LILAC/lilac-os/tree/b8a273beae47664e6ddb2f0274cd9609a047e819) `b8a273beae47664e6ddb2f0274cd9609a047e819`
- [lilac-init](https://github.com/cl-LILAC/lilac-init/tree/af98561cc56ff5f113f008540e6e9e007e4e7d63) `af98561cc56ff5f113f008540e6e9e007e4e7d63`
- [herbarium](https://github.com/cl-LILAC/herbarium/tree/4a34e9c7dd7c252f9142d91fdabf60dca55fb669) `4a34e9c7dd7c252f9142d91fdabf60dca55fb669`
- [side2d](https://github.com/cl-LILAC/side2d/tree/bef6c9c3ac523afe46c2fffa07aec3a39f7abd75) `bef6c9c3ac523afe46c2fffa07aec3a39f7abd75`
- [cadrlet](https://github.com/cl-LILAC/cadrlet/tree/10a881925e4e775bb998bba387c33c6bc137988a) `10a881925e4e775bb998bba387c33c6bc137988a`
- [glish](https://github.com/cl-LILAC/glish/tree/6dad837cdf32c4cdf31387de5654387da28d6661) `6dad837cdf32c4cdf31387de5654387da28d6661`
- [glisp](https://github.com/cl-LILAC/glisp/tree/0008bf7b886c82a28cbb965fa9c01ac993a9b3bf) `0008bf7b886c82a28cbb965fa9c01ac993a9b3bf`
- [generix-font](https://github.com/cl-LILAC/generix-font/tree/21017a38765e1bda5b551de32589a9eb17b606c6) `21017a38765e1bda5b551de32589a9eb17b606c6`

</details>

Make a window that measures its own work. Use it to see what happens between a button press and the moment a new picture reaches the display. Each chapter begins at the controls. **Under the hood** follows the Lisp. **System design** asks where the behavior belongs.

[Download the searchable offline edition](https://github.com/cl-LILAC/generix-handbook/raw/refs/heads/main/examples/handbook.html) · [Setup and verification](../CONTRIBUTING.md)

## Contents

1. [Follow a click through Generix](#chapter-architecture) — Run a tiny instrument, cancel a click and find out which parts of the desktop did work.
2. [Give the desktop a new menu action](#chapter-plugins) — Load a plugin twice, open two windows and see what survives when you remove the menu.
3. [Change a window while it's open](#chapter-ui-toolkit) — Add a label to a running tool and find out why setting text can cost more than drawing.
4. [What survives the close button?](#chapter-lifetimes) — Stow a suspended calculation, resume it and test what a saved workspace remembers.
5. [Can this player seek?](#chapter-protocols) — Build a deck that passes a protocol check and still fails to seek. Then repair it.
6. [Who resizes the other half?](#chapter-compositor) — Fit two windows into one screen and catch the moment a request leaves Lisp.
7. [Stream a window across two Generix hosts](#chapter-remote-streaming) — Forward a foreign Linux app or native Generix window over QUIC without proxying Wayland.
8. [How wide is a word?](#chapter-colophon) — Measure a label, follow one glyph to the screen and find out who drew a missing letter.
9. [Does the Handbook still describe my desktop?](#chapter-maintaining) — Trace a focus request through a real refactor, challenge a test and improve the lesson.

---

<a id="chapter-architecture"></a>

## 01 · Follow a click through Generix

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

[`paint-meter.lisp`](../examples/paint-meter.lisp)

Press a button, hold it down for a second, slide away and let go. You saw the button sink and rise. Its action never ran. Who did all that drawing?

We're going to add a measuring instrument to the desktop, follow one click through the compositor and then change the instrument while it's running. By the end you'll know where to look if a window accepts input but shows old pixels, or keeps repainting when you leave it alone.

<a id="chapter-architecture-practice"></a>

### Open a workshop

Use a checkout of the Handbook with the matching Generix and cl-side2 sources beside it. On Linux with Wayland, follow the Handbook's `CONTRIBUTING.md` instructions for building the wlroots and font libraries. From the Handbook directory start the practice desktop.

```sh
GENERIX_HANDBOOK_DIR="$PWD" make try-desktop
```

Here `GENERIX_HANDBOOK_DIR` points to the **checkout root**. If you launched the preview with the `build` directory, save any practice work you want to keep and start a new session with the command above. The example below looks for `examples/paint-meter.lisp` under that variable.

The terminal prints a temporary home. The new window contains a whole second desktop with its own Listener. Use that Listener for every experiment in this book. Closing the outer window ends the experiment and removes the temporary home on ordinary exit.

Open `examples/paint-meter.lisp` in a text editor first. It adds one menu item. Each time you choose it, it builds two buttons and a few labels in a native window. The [next chapter](#chapter-plugins) walks through the source. A plugin runs as trusted Lisp with your file permissions, even in this temporary profile. Review the file before loading it.

Open this chapter in the [Handbook inside the practice desktop](DESKTOP.md#chapter-first-steps-handbook). Use **Copy example** below. It replaces the inner clipboard contents. Click the empty Listener field beside `CL-USER>` and press `Ctrl+V`. Check the path in the pasted expression and the closing parentheses before clicking **Eval**. If the field is empty or incomplete, check [which desktop received the copy](DESKTOP.md#chapter-clipboard-paste). The field stops at the first line break.

```lisp
(generix.plugins:plugin-status (generix.plugins:load-generix-plugin-file (merge-pathnames "examples/paint-meter.lisp" (uiop:getenv-absolute-directory "GENERIX_HANDBOOK_DIR"))))
```

Look for `:LOADED` beside `=>`. If you get `:FAILED`, [check the loader's report](#chapter-plugins-failure) before continuing. Open the **λ** menu on the Front Panel and choose **Paint Meter**, immediately above **Applications**. Give it enough room to see both buttons. The well below them should say **No sample yet**.

<a id="chapter-architecture-cancel"></a>

### Cancel one click

![The Listener reports a 702 × 776 surface. Paint Meter sees 690 × 739 inside the frame. One layout, three paints and three uploads have occurred since the baseline.](../examples/figures/paint-meter.png)

*Paint Meter. The Listener reports a 702 × 776 surface. Paint Meter sees 690 × 739 inside the frame. One layout, three paints and three uploads have occurred since the baseline.*

1. Hold down the left button over **Sample**. Watch the button's edge. Keep holding while you slide onto the text below. Release there. You should still see **No sample yet**.
2. Press and release inside **Sample**. You should see **Sample 1**, the size of the content area and three counts. Moving around can change the appearance of the buttons while those numbers stay still. They record the last reading.
3. Click **Set baseline**. Wait a moment, then click **Sample** again. Expect **Sample 1** and some work since the baseline, even if you changed nothing else. Drawing **Baseline set** was itself work.

In our headless wlroots run, with a 1440 × 900 output and the Listener beside the meter, the result after **Set baseline** and **Sample** was **Layouts 1, Paints 3, Uploads 3**. The three counts depend on when events arrive. The two extra paints show that a button can change appearance while every control stays where it was.

Compare the Listener's **702 × 776** with the meter's **690 × 739**. Both describe the same window. The Listener sees the full surface. The meter sees the content rectangle left after the frame took 12 units of width and 37 of height. A different theme can change the subtraction.

**Layouts** counts passes that measured and positioned this window's controls. **Paints** counts times the window drew its contents. **Uploads** counts notifications that the native window completed its upload step. The numbers belong to this one meter. They tell you nothing directly about how many frames reached your monitor.

For the [plugin exercise](#chapter-plugins-two), close each meter using the close control on its title bar. Leave the practice desktop running and the plugin loaded. If you skip ahead to the [toolkit exercise](#chapter-ui-toolkit), keep exactly one meter open. To remove the menu entry too, use [Unload](#chapter-plugins-unload). You can always close the outer practice window and start over.

### Under the hood

<a id="chapter-architecture-counters"></a>

#### Predict what's missing

Read **Sample 1**. Does its paint count include the paint that put those words on screen? With exactly one meter open, ask the Listener for the current counters.

```lisp
(let ((r (generix.ui:ui-root-of (handbook.paint-meter::meter-body)))) (list (generix.ui:ui-layout-count r) (generix.ui:ui-paint-count r) (generix.ui:ui-upload-count r)))
```

These are lifetime totals. For a direct comparison, **open a fresh meter, close any other meters and take one sample without setting a baseline**. The live paint count should already be higher than the printed one. The button callback reads the totals and changes text. Only afterward can Generix paint the new text. Moving to the Listener can add more work, so a difference of exactly one would be a poor test.

<a id="chapter-architecture-hal"></a>

#### What the hardware layer knows

Start at `on_cursor_button` in [`generix/c/hal_input.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_input.c). The wlroots backend receives a button transition. It writes the button code, pressed or released state, and modifiers into a record and pushes it into an event ring. Inspect the `pointer_button` member of `hal_event_t` in [`generix/c/hal.h`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal.h). Where are the coordinates?

Look one member up. Motion has its own record. Generix's hardware abstraction layer, or **HAL**, lets the desktop consume the same kind of records from different backends. On the Lisp side, [`engine-drain-events`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2800) feeds them to [`%handle-hal-event`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2639). Motion updates the engine's stored pointer position. When the left button arrives as code `272`, the engine passes that stored position to the input callback along with the button and state.

That detail matters when writing a test. Sending a click to a newly opened window takes two kinds of input. Move to a known point first. Otherwise the test clicks wherever the previous event left the pointer.

<a id="chapter-architecture-capture"></a>

#### Who gets the release?

[`make-workspace-session`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L3002) installs the callback. Follow the workspace branch into [`%dispatch-workspace-input`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp#L888). A visible menu can consume the event before it reaches a window. That's how the first click could launch the meter. For the next click, with the menu closed, the engine can find the native surface under the pointer.

Compare the five operations of [`application-protocol`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L32) with the gesture you're performing. An app can answer `app-handle-click`. How do we cancel a click when the release is outside the button? We need a press and a release, and one widget must see both.

The window hands the event to the application. The toolkit subtracts the surface position and the frame's content inset, then searches the widget tree at that local point. The **Sample** button answers the press with two values. It handled the event, and it wants to own the gesture. The session records the window, button code and widget. This arrangement is called **pointer capture**.

Now move onto the text and release. The session routes the matching release back to the original button. The widget checks where you ended up. It clears its pressed appearance and runs the callback only if the release is inside. That's why moving away and back again before releasing should still sample. Try it.

### System design

<a id="chapter-architecture-frame"></a>

#### How many frames make a click?

Read [`session-step`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L3381) as the schedule for one turn of the desktop. It polls, waits for events, drains them, advances work such as key repeat and animations, then synchronizes the desktop. In workspace mode [`session-sync-workspace`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-chrome.lisp#L2463) visits live, unshaded native windows on the current Activity. Each window can decide whether it needs a paint.

A **dirty** window has work pending. A press can dirty the button's rectangle. Replacing text can change its width and require fresh layout. [`repaint-native-region`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L811) paints into a CPU canvas and uploads a region of the window texture. Finally [`engine-tick`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2814) can submit the scene if an output is ready and the scene is dirty. The session asks it to skip a second event drain and allows it to skip the commit altogether.

Imagine a quick press and release already waiting in the ring. Both can run in one drain. The button can reach its released state before drawing starts. Hold the button across several turns and the intermediate state gets a chance to appear. A test that demands two pictures for every click would confuse event order with presentation timing.

Now try the [Workbench terminal timing experiment](SESSIONS.md#chapter-terminals-timing). A switch can produce an attachment, a live snapshot and a resize in quick succession. The session can leave that Workbench window dirty briefly while the next frame arrives. The normal wait still watches the terminal socket and has a deadline even if the reply never comes. Compare the time to paint the first live grid with the time to confirm its size.

<a id="chapter-architecture-diagnose"></a>

#### Locate the next fault

- **The wrong control responds.** Check the last motion, the window's position and the content inset. A repeatable offset equal to the titlebar height is a useful clue.
- **The button moves but the action seems lost.** Check capture and the release hit test. Give the button focus by clicking it, then try Return. Keyboard activation reaches the callback without a pointer release.
- **The application state changed but the pixels stayed old.** Check widget invalidation and the window's paint count. If the count moved, inspect the upload region and the scene commit next. An upload count alone can't prove that a particular pixel arrived.

<a id="chapter-architecture-fault"></a>

#### If a callback fails

Fault isolation works in three layers so one broken native app cannot wedge the event loop or freeze other windows:

1. **HAL ring safety.** In [`generix/lisp/hal-abi.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/hal-abi.lisp), [`backend-drain-events`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/hal-abi.lisp#L107) advances its local consumer index before calling the event handler and commits the ring's `read_idx` inside `unwind-protect`. Even an unexpected non-local exit consumes the failing record instead of replaying it on the next cycle.
2. **Per-event and per-window input isolation.** Native-window pointer, scroll, key, hover, and `:cancel` callbacks are guarded inside [`generix/lisp/session-input.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp) and [`generix/lisp/session-chrome.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-chrome.lisp), backed by an outer per-event guard in [`%handle-session-input`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-input.lisp#L1461). Capture, drag, and key repeat reset cleanly on fault; repeated pointer-motion faults enter a short per-window backoff so moving across a broken window cannot flood the log or starve sibling windows. Frame clicks outside content bounds route straight to the window frame so the titlebar close control still works even when layout or hit-testing fails.
3. **Render quarantine and outer turn guard.** In [`session-sync-workspace`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-chrome.lisp#L2463), a native window whose render callback signals an error is quarantined (`native-window-render-faulted-p`), painted with a safe fallback frame that keeps titlebar controls live, and skipped on later idle frames so healthy siblings keep painting. Fixing the broken code and running [`reload-generix`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1748) (or calling [`reset-native-window-faults`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L175)) clears the quarantine and restores painting. [`session-step-guarded`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L3559) remains as the outer safety net for each turn, and repeated faults are rate-limited (`session-fault-suppressed-count`) to keep logs and notifications bounded.

Continue with [Build a plugin](#chapter-plugins) to see how the menu action creates a window. In [The UI toolkit](#chapter-ui-toolkit) you'll change its contents and watch the cost of the change.

[Back to contents](#contents)

---

<a id="chapter-plugins"></a>

## 02 · Give the desktop a new menu action

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

[`paint-meter.lisp`](../examples/paint-meter.lisp)

You have a tool worth keeping within reach. Where should you plug it in? Paint Meter needs a way to open a window. It doesn't need to watch the clock, run a background process or own a global shortcut. A menu action will do.

Start in the [practice desktop](#chapter-architecture-practice) with the Handbook's `examples/paint-meter.lisp` loaded. Keep the file open in a text editor. The experiment below changes the running desktop and leaves the file alone.

<a id="chapter-plugins-two"></a>

### How many menu rows?

Choose **λ → Paint Meter** twice, starting with no meters open. Click **Sample** twice in the first window. You should see **Sample 2** there and **No sample yet** in the second. Even their content sizes can differ. The desktop tiles each arrival into the space available at the time.

Use the Listener that opened with the practice session. If you closed it, use **λ → Meta-Run...** and `>open-listener`. Paste one line and click **Eval**. Look beside `=>` for the number of menu rows with our ID.

```lisp
(count :handbook-paint-meter generix.desktop-menu:*desktop-menu* :key #'generix.desktop-menu:desktop-menu-item-id)
```

Expect **1**. Load the same file again from the practice checkout. This assumes the [practice launch](#chapter-architecture-practice) with `GENERIX_HANDBOOK_DIR` set to the checkout root. In a preview run, replace the `merge-pathnames` expression with the absolute filename of `examples/paint-meter.lisp` in double quotes.

```lisp
(generix.plugins:plugin-status (generix.plugins:load-generix-plugin-file (merge-pathnames "examples/paint-meter.lisp" (uiop:getenv-absolute-directory "GENERIX_HANDBOOK_DIR"))))
```

Check for `:LOADED`. Count again. Still one. Both old windows should be there, with their readings intact. Their buttons still work.

<a id="chapter-plugins-unload"></a>

### Remove the entrance

Dismiss any open menu. In the Listener evaluate the following.

```lisp
(generix.plugins:unload-generix-plugin :handbook-paint-meter)
```

Open **λ** again. **Paint Meter** is gone. Count the rows again if you like. The answer should be zero. Now click **Sample** in the first meter. You can still get **Sample 3**. Unloading removed a way to open windows. The windows you created belong to the session.

Close each meter you no longer need using its own title bar. The [outer desktop](DESKTOP.md#chapter-inside-generix-outer) can intercept [`Super+q`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L783) and close the entire practice session. To continue into [The UI toolkit](#chapter-ui-toolkit), load the file again and keep exactly one meter open. For a completely clean image, close the outer practice desktop and start again.

### Under the hood

<a id="chapter-plugins-source"></a>

#### Read the plugin from the bottom

Find `define-generix-plugin` at the end of `examples/paint-meter.lisp`. Start there and follow each function name upward. Predict which calls will run during loading, which will wait for a menu choice and which won't run until a button is activated.

1. **Load.** [`define-generix-plugin`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/plugins.lisp#L302) gives the plugin registry a name and a function to call on installation. The `#'` in `#'install-meter` passes a function. The loader calls it without arguments. At this point the buttons and their labels don't exist.
2. **Install.** `install-meter` checks that its menu ID is free. [`ensure-desktop-menu-item`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/desktop-menu.lisp#L466) places a new item immediately before the stock `:applications` row. It stores `#'open-meter` for later. Passing `(open-meter)` here would call the function too early and without the engine it expects.
3. **Choose.** Selecting a leaf closes the popup. [`desktop-menu-item-invoke`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/desktop-menu.lisp#L523) calls the stored action with the desktop engine. During input dispatch the session is available through `*active-session*`. We check that this session owns the supplied engine before making anything.
4. **Construct.** `make-meter` returns a new application object on each call. Its local button functions share that particular window's variables. [`make-native-lisp-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L239) registers a surface with the engine. We add the native window to the session's list and call [`reveal-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1334) to focus it.

The menu entry and plugin both use the keyword `:handbook-paint-meter`. Try changing only the **label** in your mind. Which lookups would fail? Neither registry looks up the display text. In fact these are separate registries. The plugin loader uses a case-normalized name. The menu searches its tree for an ID. Our example uses matching names to help you find the two ends.

<a id="chapter-plugins-surface"></a>

#### Why two registrations matter

It's tempting to stop at the call that creates a surface. Read [`session-sync-workspace`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-chrome.lisp#L2463) next. It walks `session-native-windows` to find native windows that might have pixels to send. The engine knows where a surface fits in the scene. The session knows which Lisp objects to ask for fresh content. Omit the push and you have given the engine a neighbor to arrange while leaving the window outside that normal painting loop.

To compare a built-in application, follow [`open-settings`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1656) into [`open-session-tool`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1387). That path can reuse a live window and calls [`launch-application`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L1001) for a new one. It looks up a registered application descriptor for the title and constructor. Our small tool takes the shorter path directly to a native window. Searching Meta-Run for an `open-paint-meter` command won't find one. Registering a menu action creates no such command.

<a id="chapter-plugins-failure"></a>

#### Find a failed load

A load can return a plugin descriptor marked `:FAILED`. Read the error with the following query. It prints the names and errors of failed plugins in this practice image. If reading stopped before a declaration, look for a name based on the file.

```lisp
(loop for p in (generix.plugins:list-generix-plugins) when (eq :failed (generix.plugins:plugin-status p)) collect (list (generix.plugins:plugin-name p) (generix.plugins:plugin-error p)))
```

Two likely causes are a missing file and a menu ID already in use. Check the path first. If this is a modified menu, check that `:applications` still exists and that nobody owns the new ID. An existing item with that ID would be edited in place by the menu API. Our installation check refuses that edit. The Handbook test deliberately occupies the ID and verifies that the original row survives.

### System design

<a id="chapter-plugins-ownership"></a>

#### What does a plugin own?

Read `registrations`, `register-plugin` and `deactivate` together in [`generix/lisp/plugins.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/plugins.lisp). The loader takes an inventory before installation and compares it with the inventory afterward. This includes static menu entries, Workbench modes and drawers, note sources and panel widgets. On cleanup it checks whether the same object still occupies the registration. An entry replaced by a different object deserves to survive.

This explains two limits. An in-place edit to somebody else's menu item can escape the comparison. And the loader has no record of our native windows, Lisp package or functions. If a future version starts a timer or opens a stream, it will need to retain that resource and release it explicitly in an `:on-unload` function. A file load can fail partway through. Make cleanup safe even if installation never finished.

When reloading an existing source, the loader deactivates the old contributions **before reading the new definitions**. A broken replacement can therefore leave you with working windows and no menu action. Repair the file, load it again and open a new window to check a changed constructor. Rebuilding a menu doesn't walk back through the old closures.

<a id="chapter-plugins-discovery"></a>

#### What comes back at login?

The narrower [`reload-plugins`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L3710) command runs the external plugin loader. Use it only after checking the source files it can load. A manually loaded file can also come back during [`reload-generix`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1748). With no explicit search paths, [`reload-generix-plugins`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/plugins.lisp#L400) combines discovered files with the recorded paths of loaded plugins. That includes a file you loaded once from the Handbook checkout. Unload it before that reload if you want the experiment to end.

A normal new desktop session discovers trusted files using [`plugin-search-paths`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/plugins.lisp#L13). Inspect the actual value before putting anything there. A default search directory is `~/.config/generix/plugins/`. [`discover-generix-plugins`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/plugins.lisp#L317) looks for Lisp files at the top level and `plugin.lisp` one directory down. An ASDF system definition takes precedence over those files in its directory. Unloading a discovered plugin leaves its source in place, so a later discovery can install it again.

The practice launcher skips startup configuration and plugin discovery. Keep this exercise manual. If you later choose to install a trusted plugin permanently, remember that a desktop generation rollback preserves your home files. A broken personal plugin can follow you into the previous generation.

[Back to contents](#contents)

---

<a id="chapter-ui-toolkit"></a>

## 03 · Change a window while it's open

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

[`paint-meter.lisp`](../examples/paint-meter.lisp)

You want to compare two screenshots of the meter under different conditions. A label inside each picture would save you from guessing which trial it shows. Can you add that label without closing the window and losing its readings?

<a id="chapter-ui-toolkit-baseline"></a>

### Take a baseline

Start with the [practice desktop](#chapter-architecture-practice) and exactly one **Paint Meter**. Close any extra meters, including ones in another Activity. Keep the Listener beside it.

1. Click **Set baseline**, then **Sample**. Note **Sample 1** and the content size.
2. Click **Sample** again. The heading should advance and the counts should rise. Look for a layout even if both headings fit the space already available.
3. Make the outer window narrower if your Wayland desktop allows it. Watch the meter. It can rearrange its controls and show scrollbars while it still reports the old size. Click **Sample** to get the new dimensions. Restore the original width.

Try labeling the open window now. In the practice Listener, paste the following as one line and click **Eval**. The expression adds a widget only if the ID is free.

```lisp
(let ((body (handbook.paint-meter::meter-body))) (unless (generix.ui:ui-find-node body :trial-note) (generix.ui:ui-attach body (generix.ui:ui-lbl "Trial A" :id :trial-note))) :done)
```

Look below the line **Counts at the start of each sample.** Scroll down inside the meter if needed. You should see **Trial A**. The sample number survives. Run the same form twice and you still have one label.

Change the text in place.

```lisp
(setf (generix.ui:ui-label-text (generix.ui:ui-find-node (handbook.paint-meter::meter-body) :trial-note)) "Trial B")
```

To undo, remove the widget.

```lisp
(let ((note (generix.ui:ui-find-node (handbook.paint-meter::meter-body) :trial-note))) (when note (generix.ui:ui-detach note) :removed))
```

The first removal returns `:REMOVED`. Repeating it returns `NIL`. Closing and reopening the window also drops the label. The constructor in `examples/paint-meter.lisp` still builds the original tree. If the Listener says **Open exactly one Paint Meter**, the helper couldn't choose a unique target. Check the session's other windows before trying again.

### Under the hood

<a id="chapter-ui-toolkit-tree"></a>

#### A tree you can change

Read `make-meter` in `examples/paint-meter.lisp`. In the offline HTML reader, press `/` and search for `defun make-meter`. Choose the result in **Example files**. When you picked the [menu entry](#chapter-plugins-source), its action, `open-meter`, called this constructor. Start at `ui-attach` and use the indentation to sketch the parent of each widget.

```text
root
  scroll view
    column   :paint-meter
      row
        button   :sample
        button   :mark
      well
        label    :heading
        label    :size
        label    :events
      label      Counts at the start of each sample.
      label      :trial-note   (while attached)
```

The root belongs to the application. A scroll view can expose a larger child through a smaller viewport. The column stacks children down the page and the row places its buttons side by side. The well groups the results on an inset surface. The toolkit chooses label colors for that surface. You don't have to predict which background color the user's theme will supply.

The helper `meter-body` finds the column by ID. The double colon means we are reaching into the example's private package. The rest of the exercise uses public toolkit operations. [`ui-find-node`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-core.lisp#L397) searches from the node you give it and stops at the first matching ID. IDs can repeat across windows. We keep them distinct within a meter so a query starting at its column has an unambiguous answer.

**Predict the new size.** Attach the label again, leave the tile unchanged and take a reading. Does the content height grow by one line? The session still assigns the window the same rectangle. Its child column has a larger preferred height. The extra row can consume free space or require scrolling. The root still reports the same height.

<a id="chapter-ui-toolkit-invalidation"></a>

#### One text edit

Follow that change from the Listener into [`generix/lisp/ui-core.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-core.lisp). The setter for `ui-label-text` has an **after method**. That means the toolkit runs extra code after storing the string. The method calls [`ui-invalidate`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-core.lisp#L120) with `:layout t`. The root remembers that its layout is stale and asks the native window for a full repaint. The caller doesn't calculate the coordinates of the new text.

When [`ensure-layout`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-core.lisp#L507) next sees a stale root, a changed theme generation or different bounds, it measures and arranges the tree. Measurement asks what each child would like. Layout assigns rectangles. The distinction matters on a narrow tile. A label can measure wider than the available viewport.

Try setting **Trial B** twice in separate Listener submissions. This setter invalidates layout on both writes, even with identical text. Three setters in a single `sample` callback can share one subsequent layout because the root remembers a dirty flag. The flag is cleared at the start of a layout pass. The toolkit can also ensure layout before a pointer hit test, so the pass needn't wait for a paint.

Suppose only one line changed and the widget kept its size. `(ui-invalidate node :top 20 :bottom 40)` asks for logical rows 20 through 39 measured from the widget's top. The host clips and combines the requests. A pending layout still takes precedence. [Watch an echoed character](SESSIONS.md#chapter-terminals-timing) to see how a terminal maps physical rows back to logical coordinates at fractional scale.

<a id="chapter-ui-toolkit-detach"></a>

#### Why use attach and detach?

[`ui-attach`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-core.lisp#L175) links both sides of the parent relationship. It refuses a cycle, detaches the node from any old parent and asks for layout. [`ui-detach`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-core.lisp#L158) clears the parent and repairs the old root. The repair matters even more for a button than for our label. The window could still be routing keystrokes or a captured drag to a control you removed. Editing the children list behind the toolkit's back would leave those relationships inconsistent.

When you finish, detach the note and use [the cleanup steps](#chapter-plugins-unload). Keep `make-meter` nearby as a pattern for a tool of your own.

### System design

<a id="chapter-ui-toolkit-cost"></a>

#### Why measure the meter?

A tempting design would rebuild the strings every time the window paints. Think through one turn. The paint method writes a label. That marks the layout dirty and asks for another paint. The native window already detached the current batch of damage before calling the app, so the new request can survive into the next turn. A diagnostic window intended to detect wasted work could be the source of it.

Paint Meter formats its strings on demand. A click can allocate new strings. A quiet window can reuse the ones it already has. Hovering a button can invalidate a small rectangle without altering its preferred size. During a partial repaint, [`repaint-native-region`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L811) clips the canvas and the upload uses the full canvas stride to find each source row. Painting a small region still counts as one paint. A count alone can't tell you how much data crossed that boundary.

<a id="chapter-ui-toolkit-pixels"></a>

#### How many times did you paint that pixel?

Trace [`repaint-native-region`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L811) in [`generix/lisp/windows.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp). By default [`pane-begin`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L425) clears the clip. Workbench can pass `:clear-p nil` because [`pane-header`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L468) calls a built-in window painter that covers that whole area. A custom frame class keeps the clear. In [`generix/lisp/theme.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/theme.lisp), the Motif painter passes `nil` as the fill color to [`canvas-fill-bevel-rect`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/canvas.lisp#L841) to draw only the edges. Change the initial canvas color and compare the resulting pixels, as `frame-coverage-tests` does in [`generix/tests/test-perf-hidpi-canvas.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-perf-hidpi-canvas.lisp).

Text has a similar cost. In [`generix/lisp/canvas.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/canvas.lisp), [`measure-text`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/canvas.lisp#L1306), [`measure-text-at-scale`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/canvas.lisp#L1316), [`canvas-measure-text`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/canvas.lisp#L1325) and [`canvas-draw-text`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/canvas.lisp#L1367) accept `:start` and `:end` character offsets into the original string. The end is exclusive. Pass the same range for measurement and drawing to avoid copying every visible part of a [wrapped line](WORKBENCH.md#chapter-editor-views).

<a id="chapter-ui-toolkit-zero"></a>

#### What does zero mean?

Look for **GC/ARENA** on the Front Panel. It can say **0 B GC** while a click is creating strings. Follow `engine-last-gc-bytes` from [`generix/lisp/front-panel.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/front-panel.lisp) to [`engine-tick`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2814). The counter measures the change in SBCL's bytes consed during that call. The normal session has already drained input and synchronized native windows by then. Even a perfect reading of that interval misses the allocations in our callback.

An **arena** is temporary storage the engine can reclaim in one operation. [`engine-drain-events`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2800) rewinds its arena when the drain ends. The pointer branch of [`%handle-hal-event`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2639) calls out to the session inside `sb-vm:without-arena`. Think of the new string you stored on a label. It has to live long enough for a later paint, past that rewind. Temporary frame storage would give it the wrong lifetime.

There are two separate costs worth testing.

- **Idle cost.** In [`generix/tests/test-ui-toolkit.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-ui-toolkit.lisp), look for `allocation-gate`. After warming up and collecting garbage, the test measures 4,096 calls with SBCL's byte counter. For a settled mock session with notifications dismissed it requires zero bytes consed and checks that the layout, paint, upload and engine frame counts stay put. This catches work that shouldn't have run at all.
- **Drawing cost.** [`generix/tests/test-ui-primitives.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-ui-primitives.lisp) deliberately renders a warmed widget tree repeatedly and checks the allocation delta. Even when drawing is necessary, a recurring allocation in the renderer can create garbage collection pressure. This is a different test from leaving the desktop idle.

Try the two measurements on Meta-Run. A quiet session can skip every candidate row. Forcing a repaint still enters a clip for the label, another for the detail and one for the input caret. In the updated toolkit, `chooser-allocation-tests` exercises both widgets directly. Each clip uses `with-widget-clip` from [`generix/lisp/ui-core.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-core.lisp) so its bounds need only live for the duration of the paint call.

The Handbook's `tests/lisp-machine.lisp` runs a smaller experiment. It arranges the meter on a 540 × 360 canvas and calls `ui-render` directly. Its first sample reads **Layouts 1, Paints 0, Uploads 0**. How can that be? The toolkit laid out the tree, but the test drew straight into memory. The native application's `app-render` method increments the paint count. Its upload notification increments the upload count. The test bypassed both.

<a id="chapter-ui-toolkit-idle"></a>

#### Who spent the bytes?

You leave Meta-Run open. Over 4,096 steps its layout stays put. There are no paints or uploads. SBCL reports 32,768 bytes allocated. Should you start by optimizing the dialog?

Ask who else can spend those bytes. `session-step` runs the desktop's pollers. In [`generix/lisp/session-workspace.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-workspace.lisp), find `poll-session-widgets`. Even if your hand never touches a key, the clock can require a new label. And SBCL's byte counter includes work by **other threads**, including finalizers that can still be finishing after collection.

We saw that 32 KiB reading once. We couldn't identify its source from the number. We could make the allocation count change without touching the dialog by making the clock due for an update. In [`generix/tests/test-wave-g2.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-wave-g2.lisp), `check-meta-run-idle` now saves the next bar deadline, moves it past both samples and restores it afterwards. This asks a narrower question about steady state. It says nothing about the cost of updating the clock. Compare [the quota test](APPS.md#chapter-quota-cache), which deliberately makes its poll due 128 times. There the cost of the poll is exactly what we want to measure.

Check the instrument, too. Look up `settled-heap-bytes` in [`generix/tests/test-helpers.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-helpers.lisp). It closes the calling thread's unfinished allocation region at each end. Otherwise a small allocation can slip past the second reading or work you did during setup can appear in your sample.

In a disposable checkout, add `(defvar *saved-pair* nil)` above `check-meta-run-idle`. Insert the following lines in the body of the measured `dotimes` immediately before the call to `session-step`.

```lisp
(when (and dialog (zerop i))
  (setf *saved-pair* (cons :a :b)))
```

Run `make test-wave-g2` in your test environment. Predict the result for the second sample before you scroll. In our 64-bit build, the open dialog failed with **16 bytes**. Paints and uploads still passed. After Escape there was no dialog, so the second sample passed with zero. Remove both changes and check that both samples are back at zero.

If you build another tool, choose a measurement that crosses the boundary you care about. A widget test can establish that a canceled press leaves the value alone. To prove the session actually sends the release to the right widget, inject motion and button events into a disposable compositor. To prove that a user can read the label, look at the resulting picture.

[Back to contents](#contents)

---

<a id="chapter-lifetimes"></a>

## 04 · What survives the close button?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

You need room on the screen. Workbench has a calculation waiting for your answer and an unsaved page of Lisp that produced it. The command palette offers **Save Workbench State**. Can you use it, close the window and pick up the calculation later?

**For work you care about, save the document and check the file.** To make room while keeping the calculation, [stow Workbench](WORKBENCH.md#chapter-workbench-stow) and stay logged in. Stowing can leave a job running. Before leaving the desktop, finish the work or arrange for the program doing it to save its progress.

<a id="chapter-lifetimes-rows"></a>

### Leave a question open

Use a fresh [practice desktop](DESKTOP.md#chapter-inside-generix-practice) for this experiment. We'll deliberately discard one scratch buffer and a suspended job. The sandbox runs with your file permissions. The example only does arithmetic and asks a question.

1. Click **Workbench** on the inner Front Panel, below its drawer arrow. On a standalone desktop the shortcut for [Generix Super-Workbench](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L3718) is [`UNBOUND`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1411). Press `Ctrl+1` for Editor, then `Ctrl+Shift+P`. Keep the `>` prefix and choose **New Scratch Buffer**. Note the buffer name. Check for **SANDBOX**. If the target reads **LIVE**, click it once and check again.
2. Click in the empty editor and enter this one line. If the mode says **NORMAL**, press `i` before typing. You can also [copy the example inside Generix](DESKTOP.md#chapter-clipboard-paste).

```lisp
(* 6 (restart-case (error "How many rows?") (use-value (n) :report "Supply the row count" n)))
```

3. Press `Ctrl+Shift+P` again. Choose **Save Workbench State**. Look for **Saved state** and `workbench-state.sexp`. The scratch buffer still has no file. Leave it that way.
4. Click **EVAL BUFFER**. Wait for **SANDBOX stopped** and the Debugger. Look for **How many rows?** and **USE-VALUE**. Leave the answer blank.

Each row holds six seats. Lisp has reached the missing row count. The call to `error` stopped the calculation there. The surrounding `restart-case` offers a way to supply the number and continue inside the multiplication. If no question appears, check the target and [the worker](DESKTOP.md#chapter-live-lisp-recovery) before continuing.

<a id="chapter-lifetimes-stow"></a>

### Take the window away

With Workbench focused, click the same **Workbench** face once. On a standalone desktop use [`` Super+` ``](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2951). The window should disappear. If it came forward instead, you had focus elsewhere. Check the title before pressing again.

Look in the Listener's window list. The Workbench row should be gone. Click **Workbench** again to bring it back. Find the same scratch text. Where did the question go?

The Front Panel opens Workbench as a floating console. When you bring that console back, its drawer closes. Click **DRAWER** to reopen it. Look under **Debugger** (**Debug** or **Dbg** at narrower widths) for the same question. If you started in a tiled Workbench, the drawer can already be open.

Type `7` in **USE-VALUE argument** and click **USE-VALUE / Supply the row count**. Look for **42** below the expression. You never pressed Eval a second time.

<a id="chapter-lifetimes-close"></a>

### Take the calculation away

Click **EVAL BUFFER** again. Wait for the same question. Check you're in the disposable Workbench with no other work to keep. This time click the close control on **Workbench’s own title bar**. Keep the outer window open. An outer Generix can take [`Super+q`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L783) and close the whole practice desktop. In the Listener the row disappears again.

Click **Workbench** on the inner panel. If the drawer is hidden, click **DRAWER**. Choose **Buffers** and look for your scratch text. Check **Debugger** for the waiting question. In a narrow window look for **Buf** and **Dbg**. Both are gone. Choosing **New Scratch Buffer** can even give you the old name again. Compare the contents. A familiar name, font or drawer position is poor evidence that your job survived.

To recover this exercise, enter the line again and rerun it. For a real document, use [Save As](WORKBENCH.md#chapter-editor-save-as) before closing and verify the contents in a separate reader. A saved program lets you start a new calculation. Repeating a program that has already written a file or sent a request can repeat that action too.

### Under the hood

<a id="chapter-lifetimes-probe"></a>

#### Watch from a second window

Repeat the experiment with the Listener alongside Workbench. For this pass start with Workbench closed and choose **λ → Meta-Run...** inside the practice desktop. Enter `>open-workbench` for a tiled window. Keep the Listener visible. If you need to open it, use `>open-listener` in the same launcher, or [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638) on a standalone desktop.

Ask the Listener this question before stowing, while stowed and after bringing the window back. It evaluates Lisp inside the running desktop. Read the single line below before using **Eval**. Click back inside Workbench before trying to stow it. Use the **Workbench** face on the panel to stow and restore it.

```lisp
(let ((w (session-workbench-win *active-session*))) (when w (list (generix.windows:native-window-live-p w) (generix.workbench::observed-state (generix.windows:native-window-app w)))))
```

Read the whole result beside **=>**. A single **NIL** button in the history can stand for one item in a longer list. The first item tests whether the window still has a live surface. The second asks the application for the last evaluation state it observed. The double colon reaches an internal Workbench accessor.

- Before stowing, expect `(T :STOPPED)`.
- While stowed, expect `(NIL :STOPPED)`. There is still a window object to ask.
- Bring it back and expect `(T :STOPPED)`. Supply the answer, wait for the result and ask again for `(T :OK)`.
- Close normally and repeat the probe before reopening. The answer is now a single `NIL`. The session has dropped its Workbench reference. The Listener is still running.

<a id="chapter-lifetimes-owner"></a>

#### Follow the two exits

Read [`toggle-super-workbench`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2951) in [`generix/apps/workbench/workbench.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp). During a stow, the dynamic binding of `*stowing*` changes what two callbacks do. The Workbench close method skips its cleanup. The session's destruction hook keeps the window reference. Both callbacks run through [`destroy-native-lisp-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L264) in [`generix/lisp/windows.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp).

The old wrapper gets a detached surface entry. The engine is free to give the original slot to another window. That explains the checks inside [`native-window-live-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L251). An active entry must still point back at this wrapper. Once stowed, the wrapper fails that check, yet [`session-sync-workspace`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-chrome.lisp#L2463) still calls [`workbench-sync`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L3623) through the session reference. A job can finish while the window is away.

On [`open-workbench`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1411), follow the `lisp-workbench` constructor. It removes the old wrapper from the session list and gives the new window the **same application**. The application still holds the buffer, evaluator and job.

Look for `set-docking` in the toggle command. When it restores the floating console it passes `:drawer nil`. The stop that originally opened the Debugger has already been observed. Until the job changes state or reaches a new stop, `workbench-sync` has no reason to call `show-stop` again. That's why you can have a waiting restart behind a closed drawer.

To distinguish reuse from reconstruction in a test, keep both wrappers and compare them with `eq`. Expect false for the wrappers and true for their applications.

Through [`close-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L783), the same cleanup callbacks run with stowing off. The app asks [`save-workbench-state`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L141) to write preferences, closes its tools and calls [`close-evaluator`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-eval.lisp#L237). The next constructor starts a new application. Compare the fields that [`restore-workbench-state`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L144) reads in [`generix/apps/workbench/workbench-jump.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-jump.lisp) with the ones you would need to resume. A recent pathname and a mode can bring back [familiar landmarks](WORKBENCH.md#chapter-workbench-tools-state). There is no scratch text, suspended stack or restart to read back.

### System design

<a id="chapter-lifetimes-answer"></a>

#### Who can accept the answer?

Follow [`workbench-evaluate`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench.lisp#L2408) into [`submit-evaluation`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-eval.lisp#L155) in [`generix/apps/workbench/workbench-eval.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-eval.lisp). The sandbox worker has the suspended call. Workbench holds a job ID and a count of stops within that job. While a question is open, the running-time budget pauses. Stowing alone doesn't pause that clock for a calculation that's still running.

Imagine keeping a copy of the first **USE-VALUE** button and clicking it after the second run reaches the same question. The label still fits. The first job has already finished. [`resume-job`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/workbench/workbench-eval.lisp#L196) requires a stopped job with the matching ID, stop number and restart index. Even a second stop inside the same job needs a fresh button. Normal close invalidates a waiting job and retires its worker. A request to stop [live Lisp](DESKTOP.md#chapter-live-lisp-processes) can take time to unwind and leaves earlier effects in place.

<a id="chapter-lifetimes-login"></a>

#### Does a new login change the answer?

Imagine the seating planner now takes ten minutes to rebuild a stadium map. You turn it into a command line program. Can you close Workbench and check the result after lunch?

Find the prompt where you started it. A shell command in the [Workbench REPL](WORKBENCH.md#chapter-repl) has a local job that `close-shell` tries to kill during normal close. In an attached [SIDE2 shell](SESSIONS.md#chapter-terminals-marker), the terminal is managed on the daemon's host. Closing a view can leave that shell running. Check the host and session, then ask the program for fresh evidence. An old log line can survive the process that wrote it.

A **desktop session** owns the Listener, the Workbench reference and the local workers. Even a stowed wrapper remains on the list that [`destroy-desktop-session`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L3142) walks in [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp). A new login starts a new desktop. [Save World](DESKTOP.md#chapter-world-generation) can preserve code for another login. It doesn't freeze your suspended calculation. A SIDE2 session might still be there if its daemon and process survived. Check them independently.

To design a planner you could resume tomorrow, save the seats per row, the question still unanswered and the work already committed. On reopen you could reconstruct the question and validate your answer against the current plan. That is a different promise from keeping a Lisp call alive until you bring a window back.

[Back to contents](#contents)

---

<a id="chapter-protocols"></a>

## 05 · Can this player seek?

> **Needs review.** Last checked against 2026-12-22 generix@d8c12ad. This preview uses different or uncommitted sources.

A friend has written a new player for LispAmp. The title displays correctly. The clock says **02:47**. You drag the slider back to the halfway mark and the clock stays put. Your friend says the player passed every operation in the audio deck protocol. Can you both be right?

<a id="chapter-protocols-target"></a>

### Set a target

Start a fresh [practice desktop](#chapter-architecture-practice). Use its Listener for each one-line expression in this chapter. The experiment adds a class and two methods to that Lisp image. Closing the practice desktop at the end discards them.

Open the [silent demonstration](APPS.md#chapter-lispamp-demo) by entering this line and clicking **Eval**. Leave other players closed. Even a demo can receive your media keys.

```lisp
(generix.lispamp:open-lispamp :backend (make-instance 'generix.lispamp:mock-audio-deck-backend :playing-p nil))
```

1. Check for **Demo / LispAmp**, **PAUSED** and a duration of **04:00**. Keep the large clock showing elapsed time. If it's negative, click the digits once.
2. Click halfway along the long slider. Expect about **02:00**. Click a quarter of the way along. Expect about **01:00**. The title should stay the same.
3. Leave the player paused. Watch for a few seconds. A handle that follows your finger for as long as you drag can hide a player that ignores every request. Does the clock keep your new position after you let go?

Close the demo. You now have a test another player could repeat without knowing how the demo works. For a four-minute track the requests are for 120 and 60 seconds from the beginning. Treating the second number as a relative jump would put you at **03:00**.

<a id="chapter-protocols-report"></a>

### Ask the desktop what it knows

A protocol names the operations a caller can ask for and describes the agreement about their use. LispAmp's [`audio-deck-protocol`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/lispamp/protocol.lisp#L34) says that seeking uses absolute seconds. Ask Generix to check the demonstration class.

```lisp
(multiple-value-list (generix.protocol:protocol-compliance-report 'generix.lispamp:audio-deck-protocol 'generix.lispamp:mock-audio-deck-backend))
```

Read the full answer beside **=>** at the bottom of the Listener. Expect `(T NIL)`. You may also see a single **NIL** button in the history. When the Listener can present individual items in a list, it shows those buttons in place of the printed list. Here only the second item gets a button.

The first value means the checker found a method for every operation by its matching rule. The second is the list of missing operations, empty here. The checker needed only two names. You closed the window and it still worked. It never played a track or moved a slider.

### Under the hood

<a id="chapter-protocols-missing"></a>

#### Make a deck with one missing operation

Give your practice class the same parent as the demo. Leave this deck disconnected from LispAmp's window. We'll test it from the Listener.

```lisp
(defclass practice-deck (generix.lispamp:audio-source) () (:default-initargs :name "CLOCK"))
```

```lisp
(multiple-value-list (generix.protocol:protocol-compliance-report 'generix.lispamp:audio-deck-protocol 'practice-deck))
```

Check **=>** again. Expect `(NIL (GENERIX.LISPAMP:DECK-POLL-STATE))`. The same **NIL** button now goes with a failed check. You wrote zero methods and got credit for fourteen. Open [`generix/apps/lispamp/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/lispamp/protocol.lisp) and count the fifteen `:generic` clauses. Each names a Common Lisp generic function. The arguments to a call determine which methods get to run. In [`generix/apps/lispamp/backends.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/lispamp/backends.lisp), look for the methods whose first argument is specialized on `audio-source`. These apply to instances of its subclasses too.

Supply the missing operation. A poll will return a four-minute track, creating it once per deck. Keeping the same object lets a later poll observe a position change.

```lisp
(defmethod generix.lispamp:deck-poll-state ((d practice-deck)) (or (generix.lispamp:deck-track d) (setf (generix.lispamp:deck-track d) (generix.lispamp:make-audio-track :title "Practice" :duration-sec 240))))
```

Repeat the report for `practice-deck`. It now gives the same `(T NIL)` as the demo. Try presenting your deck as well.

```lisp
(multiple-value-list (generix.protocol:present-object (make-instance 'practice-deck)))
```

Expect the presentation type [`audio-source`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/lispamp/protocol.lisp#L151) and the label `"CLOCK"`. That method was inherited too. A [command search](DESKTOP.md#chapter-presentations-applicable) can use this type to offer actions. That search asks which commands accept this kind of object. It can succeed even if none of the transport controls work.

<a id="chapter-protocols-dispatch"></a>

#### Find the missing link

Follow [`deck-seek`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/lispamp/protocol.lisp#L44) in the backends file. Its inherited method normalizes the time and calls another generic function, `send-control`, with the deck, the keyword `:seek` and the number of seconds. Check the two calls without running either.

```lisp
(let ((d (make-instance 'practice-deck))) (list (length (compute-applicable-methods #'generix.lispamp:deck-seek (list d 120))) (length (compute-applicable-methods #'generix.lispamp::send-control (list d :seek 120)))))
```

Expect `(1 0)`. The first call has a method. The call inside it has none. The double colon accesses a private implementation detail of LispAmp. Search the fifteen clauses for `send-control` and you'll see why the report could say `T`.

Try the call. Catch the error and print its message so the exercise can continue.

```lisp
(handler-case (generix.lispamp:deck-seek (make-instance 'practice-deck) 120) (error (c) (princ-to-string c)))
```

Look for **no applicable method** and `SEND-CONTROL`. The name in the error is a clue. Lisp got far enough to enter the inherited seek method.

<a id="chapter-protocols-repair"></a>

#### Repair one behavior

Specialize the public seek operation on your own class. Poll to get the track, then constrain the requested position to the track's duration. The parent method remains in place for the other players.

```lisp
(defmethod generix.lispamp:deck-seek ((d practice-deck) seconds) (let ((track (generix.lispamp:deck-poll-state d))) (setf (generix.lispamp:track-position-sec track) (max 0 (min seconds (generix.lispamp:track-duration-sec track))))))
```

Repeat the call that failed. It should return `120`. Repeat the method count. Expect `(2 0)`. Lisp chooses the more specific primary method. We never call the inherited one. Now send the two requests from the slider exercise, then two beyond the ends.

```lisp
(let ((d (make-instance 'practice-deck))) (loop for seconds in '(120 60 -5 300) do (generix.lispamp:deck-seek d seconds) collect (generix.lispamp:track-position-sec (generix.lispamp:deck-poll-state d))))
```

Expect `(120 60 0 240)`. Replace `'practice-deck` in that last line with `'generix.lispamp:mock-audio-deck-backend :playing-p nil`. The same numbers should come back. Keeping playback paused lets us check the endpoint at 240 without the player advancing to the next track.

Your repair covers seeking on this track. **Play** would still need the missing transport. Close the practice desktop when finished.

### System design

<a id="chapter-protocols-limits"></a>

#### What did the checker prove?

Read [`define-protocol`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L98) and [`protocol-compliance-report`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp#L125) together in [`generix/lisp/protocol.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/protocol.lisp). The macro emits generic functions and records operation names, argument lists and documentation. Lisp checks that a method has a compatible argument list when you define it. The report walks the recorded operations and asks SBCL for each function's methods. It accepts a method if its first specializer is a class that includes the class under test.

That rule explains several surprises. An inherited method on a broad parent counts. A method specialized on one particular object using `eql` cannot by itself satisfy the class check. The checker ignores method qualifiers and later arguments. For example, `deck-jump` has a method accepting an audio source and a track of type [`audio-track`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/lispamp/protocol.lisp#L149). Passing the printed track title as the second argument would fail dispatch even for the demo.

The adapter for [MPRIS players](APPS.md#chapter-lispamp-player) shows another limit. The `mpris-cockpit-backend` class passes the report. Its `deck-toggle-like` method returns `NIL`. In [`generix/apps/lispamp/faceplate.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/lispamp/faceplate.lisp), `sync-face` hides the heart on that class. Even two instances of the same class can differ. A browser can report `CanSeek` as false for a live stream and true for a recording. The slider follows the current report. A report on the whole class cannot tell you what a connected player can do right now.

<a id="chapter-protocols-boundary"></a>

#### What does the common interface buy us?

Follow the slider through `build-face`. It converts a value from 0 through 1000 into seconds by multiplying the fraction by the current track duration. In [`generix/apps/lispamp/lispamp.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/lispamp/lispamp.lisp), [`request-deck`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/lispamp/lispamp.lisp#L738) runs the demonstration directly. For a busy real player it discards older unsent seeks before queueing the new one, so releasing the slider needn't trigger a replay of the entire drag.

For a [Firefox player](APPS.md#chapter-lispamp-firefox) discovered through `busctl`, look for `SetPosition` in [`generix/apps/lispamp/backends.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/lispamp/backends.lisp). The adapter multiplies seconds by one million and sends that integer with the current track's object path. If the player omitted the path, the adapter skips the request. The method still exists in both cases.

Both routes reach `run-operation`. It calls the seek operation and then [`deck-poll-state`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/lispamp/protocol.lisp#L37). That last poll is why the exercise checked the position returned by a fresh poll each time. A method can return success while the next reading still shows the old position.

Use the report when adding an operation to catch classes with no matching method. Use the same sequence of requests on every new player to check units and state. If both pass but the clock jumps back after a drag, record the requested seconds and the result of the next poll before changing the slider. That pair tells you which side of the interface to investigate first.

[Back to contents](#contents)

---

<a id="chapter-compositor"></a>

## 06 · Who resizes the other half?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

Your Listener and a terminal share a screen. Turn the vertical split into a horizontal one. The Listener says the terminal got wider. The terminal still has the old number of columns. Could both reports be right?

Generix has two jobs here. As window manager it decides how much space each window gets. As **compositor** it assembles the picture you see from the images available now. The terminal runs in another process. It gets a say in when a new picture becomes available.

<a id="chapter-compositor-readings"></a>

### Take two readings

Use the [practice desktop](#chapter-architecture-practice) with only the Listener open. For a second opinion you'll need a standalone Wayland terminal. This example assumes the `foot` executable and `stty` are installed. If they're unavailable, skip to the measured example below.

In the practice Listener paste the following line and click **Eval**. It asks the Generix launcher to start a fresh terminal running `/bin/sh` on the inner display. Like any program you launch here it runs with your permissions.

```lisp
(let ((d (session-display-name *active-session*))) (when (plusp (length d)) (generix.palette::%spawn-raw-command "foot /bin/sh" d nil)))
```

1. Look for a **FOREIGN** row in **Active windows**. The launcher can return the command string even if the program failed to start. If the row never appears, stop here. A window on the outer desktop would be talking to a different compositor.
2. In the new terminal run `stty size`. Copy down the **rows then columns**. Compare with the Listener's **width then height** for that window. The Listener counts logical screen units across the entire tile. The terminal counts whole cells that fit inside its own margins and decorations.
3. With the two windows tiled in BSP, choose **λ → Meta-Run...** in the inner desktop and enter `>bsp-toggle-split-axis`. On a desktop that gets Super keys directly, use [`Super+v`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L921). Read the Listener again. Run `stty size` again too. The old numbers in the terminal scrollback are a record of the previous measurement. On a landscape screen split left and right to start with, expect more columns and fewer rows.
4. Repeat the command to put the split back. In the disposable shell type `exit`. Watch the row disappear and the Listener take the space back. Close the outer practice window when finished.

A small size change can disappear in the rounding to whole cells. A large change that leaves the terminal stuck at the old size is worth investigating. Check whether its frame moved, whether its text reflowed and whether a fresh command runs. Each observation tells you something different. If neither frame moved, first check that the desktop received the shortcut and that you're in BSP mode.

<a id="chapter-compositor-budget"></a>

### Account for 37 missing units

Take away the panels and gaps. Give Generix a 1280 × 720 screen, two equal tiles and visible titlebars. Put a native Lisp window on the left. On the right put a Wayland client that lets Generix draw its frame.

```text
                           Left   Top   Width   Height
Native tile                   0     0     640      720
Foreign frame               640     0     640      720
Space offered to client     646    31     628      683
```

The frame takes 6 on each side, 31 at the top and 6 at the bottom. The last row describes a **request** for 628 × 683 and a **placement** at (646, 31). You can check the arithmetic before the client even answers. The right edge of the content is 1274. There's room for exactly one more border.

Now suppose the client draws its own titlebar. Predict how much space it will get and which part of the drawing Generix can skip. We'll change that one fact in a running window manager below.

### Under the hood

<a id="chapter-compositor-measure"></a>

#### Build the pair in memory

Open `tests/compositor.lisp` in the Handbook checkout. Complete the [build prerequisites](#chapter-architecture-practice). This target also runs the [typography measurements](#chapter-colophon-fallback). Build Generix’s `font` target, use FreeType with BDF support and put `generix-font` next to the two checkouts or set `GENERIX_FONT_DIR` to the font checkout root. Then run the book’s checks from the Handbook directory.

```sh
make build-test
```

Look for the line beginning `Configure`. The experiment uses a private Lisp framebuffer. It never connects to a Wayland server. The subclass `compositor-recorder` keeps the latest requests at the front of two lists. Its most important method fits on two lines.

```lisp
(defmethod generix.hal:backend-configure-surface ((b compositor-recorder) id w h flags)
  (push (list id w h flags) (compositor-configures b)))
```

This method gives the engine no new pixels. That's intentional. We can pause between a request and any response without a race against another process.

Before reading the packet, predict how many textures Generix needs to paint for the pair. Follow `check-compositor-session`. The software backend supplies one output. [`make-native-lisp-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L239) gives the left tile a Lisp object called its **peer**. For the other tile we inject a `SURFACE_MAP` event advertising 320 × 240. [`%handle-hal-event`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2639) calls [`%register-surface`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L2584). Both windows now have entries in the same layout. The second entry has a handle and a null peer. Its starting dimensions have already lost to the split.

The latest configure should contain `(4294967303 628 683 1)`. The final 1 marks activation. The large number is `#x100000007`, deliberately too big for 32 bits. In [`generix/c/hal_wlroots_priv.h`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_wlroots_priv.h), `make_handle` packs a generation above a one-based slot number. Our synthetic handle names slot index 6 at generation 1. In the real backend `hal_priv_find_surface` checks that the slot is in use and the generation still matches. A late command for a previous occupant should die there.

<a id="chapter-compositor-packet"></a>

#### Read what the compositor would draw

The experiment supplies two tiny textures as stand-ins for finished paintings. [`emit-desktop-layout`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L1024) writes a frame. `compositor-placements` reads two kinds of records out of that frame before it could reach a display. Each row gives kind, handle, x, y, width and height.

```text
5           1     0   0   640   720
5           2   640   0   640   720
7  4294967303   646  31   628   683
```

Kind 5 draws a texture. On a desktop the first texture comes from painting the native application into a canvas in [`generix/lisp/windows.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp). The second comes from `%sync-foreign-ssd-frames` in [`generix/lisp/session-chrome.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session-chrome.lisp). SSD means server-side decoration. Generix painted the terminal's **frame**. Where is the texture containing the letters?

Kind 7 names a whole foreign surface. Look up `HAL_OP_FOREIGN_SURFACE` in [`generix/c/hal_scene.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_scene.c). For a mapped Wayland toplevel, wlroots already has a tree of scene nodes for the client. The compositor places that tree at the requested origin and enables it. The width and height on this operation don't stretch the client's buffer to fit. Compare the texture path, which calls `wlr_scene_buffer_set_dest_size`. This is why a correct frame can surround old content.

For the second reading, the test injects a `SURFACE_META` event with flags 6. Bit value 4 says the decoration information is valid and 2 says the client draws its own. Find the two assertions after that injection. The new configure ends in `640 720 1`. The middle texture disappears from the packet and the last row starts at (640, 0). The old decoration texture is still available in the fixture. The choice to skip it happens in `%emit-one-window`.

For a small experiment in a scratch checkout, change the test's top inset from 31 to 32. Predict the two assertions that need updating. The first configure height should fall to 682. In the first packet the foreign origin moves down to 32 and its height falls to 682, leaving the bottom edge fixed. The client-decorated assertions should still pass untouched. Restore the fixture when finished.

<a id="chapter-compositor-configure"></a>

#### Find the other half of resize

Start at [`configure-entry`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp#L513) in [`generix/lisp/tier1.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/tier1.lisp). For an ordinary framed window it subtracts the insets set by `%sync-foreign-frame-insets` in [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp). Client decoration and fullscreen both bypass that subtraction. With titlebars hidden the theme matters. Don't hard-code our 37 into a new layout.

Follow [`display-backend`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/hal-abi.lisp#L98) through [`generix/lisp/hal-abi.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/hal-abi.lisp). On the wlroots backend the request reaches `hal_surface_configure` in [`generix/c/hal_wlroots.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_wlroots.c). It queues a control message. On the Wayland side `hal_priv_surface_command` handles it in [`generix/c/hal_xwayland.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_xwayland.c). Despite the filename, the branch for an initialized Wayland xdg toplevel calls `wlr_xdg_toplevel_set_size` and sets states including activation, fullscreen and tiled edges.

Look in that same file for `on_surface_commit`. An initial commit schedules configuration. Once mapped, the client can submit new pictures over and over. The C code emits `HAL_EV_SURFACE_COMMIT` (34) only when the stored width or height changes. And the Lisp event dispatcher at this revision has **no branch for 34**. Counting those events would miss same-size repaints. Reading the Lisp entry gives you the assigned rectangle even if no matching picture ever arrives.

### System design

<a id="chapter-compositor-close"></a>

#### Close tests the ownership rule

Read [`close-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L783) with [`window-protocol`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/windows.lisp#L7) open beside it. A native peer receives `window-close-request`. The native method destroys the window and unregisters its entry. There's also a class named `foreign-wayland-window`. If you put a breakpoint only on its close method, you'll miss the path taken by the mapped guest in this exercise. The command checks the entry kind and calls `backend-close-surface` directly.

On wlroots, the Wayland branch sends `wlr_xdg_toplevel_send_close`. The client may need to ask about unsaved work. The last assertions in the test deliberately separate two moments.

1. Request Close on the guest. The recorder sees one handle. Both entries still occupy their halves.
2. Inject `SURFACE_UNMAP` (33), the event produced by `on_surface_unmap`. Only now does the native entry grow to width 1280. Closing it empties the list with no second backend close.

An unmap ends this mapped window's participation in the layout. The process can still own other windows. Conversely a window can be absent from one frame merely because a different tab is visible. Keep the distinction if you add an animation or a window switcher. Freeing every unplaced entry would turn hiding a window into losing it.

<a id="chapter-compositor-diagnosis"></a>

#### Decide where to investigate

- **Wrong outer rectangle.** Inspect the shared layout and the work area. Check panel reservations and gaps before investigating either renderer.
- **Correct outer rectangle, wrong inset.** Compare the outgoing configure and the kind 7 origin with the same decoration flags. Repairing only the painting can leave the client laying out text for a different width.
- **Correct requests, wrong content.** The fixture ends at the Lisp boundary. On a real backend check which handle reached the Wayland handler and what the client committed. For an X11 application follow the separate XWayland branch, which converts positions and dimensions for X. [`xwayland-scaling`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2684) affects that route. The Wayland terminal above doesn't exercise it.
- **Close appears to do nothing.** Check for a client dialog and for an unmap. A return from the command alone proves neither delivery nor refusal.

There is one more possibility worth testing **if** a resize or Close goes missing under load. In `hal_priv_push_ctrl` the control ring has 2048 slots with one left empty to distinguish full from empty. Frame and texture notifications have separate flags. If the ring is full when a configure or close arrives, the producer skips the write, signals the consumer and returns `false`.

Find the callers in `hal_wlroots.c`. Both `hal_surface_configure` and `hal_surface_close` ignore that return value. A client could keep displaying its previous size or never see Close. Now look at `stage_clip_locked`. It checks the same result before replacing the [previous clipboard selection](DESKTOP.md#chapter-clipboard-seat). If the queue refuses a copy, the old selection survives and the caller can report failure.

This is a reading of the full-ring branch. The private experiment never enters that C queue and supplies no evidence that it filled on a desktop. Count skipped writes by message kind and correlate the target handle before attributing a symptom to saturation.

If you change the record format itself, compare [`generix/c/hal.h`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal.h) with the Lisp writer and the fixture reader. The draw records are 64 bytes each. The kind is at byte 0, the 64-bit handle at 8 and four single floats begin at 16. A size check alone can't detect swapping two fields. Keeping a nonzero origin, unequal dimensions and a handle above 32 bits in the test makes those mistakes visible.

<a id="chapter-compositor-kms"></a>

#### Direct bare-metal KMS backend (zero Wayland)

Because the Lisp side talks only through [`generix/c/hal.h`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal.h) ABI v1, `build/libhal_wlroots.so` is not the only real Tier 0 display backend. `make kms` builds a drop-in sibling library, `build/libhal_kms.so` ([`generix/c/hal_kms.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_kms.c), [`generix/c/hal_kms_gl.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_kms_gl.c), [`generix/c/hal_kms_input.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_kms_input.c)), with zero `libwayland` or `libwlroots` linkage:

- **Bare-metal mode:** Talks directly to `libseat` (hardware `Ctrl+Alt+F1..F12` VT switching and pause/resume), `libdrm` (connector/CRTC/mode discovery, 128-byte EDID `make`/`model`/`serial` decoding for automatic `displays.sexp` profile matching, multi-output `hal_probe_output`/`hal_apply_output_config` with live mode-switching, enable/disable, 90°/180°/270° rotation, integer & fractional HiDPI scaling, VRR activation, hardware DPMS power blanking/waking via [`backend-set-output-power`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/hal-abi.lisp#L1289)/[`backend-get-output-power`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/hal-abi.lisp#L1292) and [`blank-displays`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2406)/[`wake-displays`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2411), page flips, scale-aware 64×64 hardware DRM cursor plane with automatic GLES software cursor fallback on rotated displays or ARM/embedded DRM drivers without HW cursors, and live `udev` connector hotplug rescanning), `libgbm` + `libEGL`/`libGLESv2` (one shared GLES context matching `EGL_NATIVE_VISUAL_ID` for scanout and Tier 0 shaders / GPU-UI), and `libinput` + `libxkbcommon` (keyboards with Caps/Num/Scroll Lock LED sync, pointers, touchscreens, touchpad policies, 3/4-finger swipe/pinch gestures, laptop lid-switch DPMS blank/wake, and emergency chord).
- **Headless surfaceless EGL mode:** When started with `headless_p` set, runs the same GLES scene compositor, HiDPI scaling, output rotation, live FBO resize, Tier 0 `hal_shader_*` + `:gpu-ui` instanced batcher, event ring, clipboard, synthetic input injection, and `glReadPixels` capture into an offscreen FBO without touching a VT.
- **Selecting a backend:** [`default-hal-library`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2935) defaults to `build/libhal_wlroots.so` for daily sessions that host Wayland and X11 apps. Pass `--backend kms` to `scripts/generix-session.sh` or set `GENERIX_HAL_BACKEND=kms` (or `:backend :kms` to `make-workspace-session` / `run-standalone-session`) to boot pure native Generix on `build/libhal_kms.so`. Verify zero Wayland linkage, GPU-UI rendering, HiDPI scaling, rotation, live mode resize, and the 0 B idle gate with `make test-hal-kms` ([`generix/tests/test-hal-kms.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-hal-kms.lisp)).

<a id="chapter-compositor-wl-bridge"></a>

#### Out-of-process rootless Wayland & X11 compatibility bridge

To run Linux Wayland and X11 apps on `build/libhal_kms.so` without pulling Wayland or `wlroots` back into SBCL or the KMS backend, `make wl-bridge` builds an optional, fault-isolated helper daemon, `build/generix-wl-bridge` ([`generix/c/generix_wl_bridge.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/generix_wl_bridge.c)):

- **Wayland-agnostic IPC boundary:** `build/libhal_kms.so` ([`generix/c/hal_kms_bridge.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_kms_bridge.c)) exposes only a local `AF_UNIX` `SOCK_SEQPACKET` + `SCM_RIGHTS` server ([`generix/c/hal_kms_bridge_proto.h`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_kms_bridge_proto.h), queryable via [`backend-bridge-socket`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/hal-abi.lisp#L880)) and keeps zero `libwayland` or `libwlroots` linkage. In `GXBR` v2 the bridge supports up to 16 simultaneous peers (namespaced per peer with optional `[host]` title prefixes and per-peer fault isolation) plus relative pointer (`KMS_K2B_INPUT_POINTER_REL`) and pointer-lock (`KMS_B2K_POINTER_LOCK`) events, which also powers [remote QUIC window streaming](#chapter-remote-streaming).
- **Zero-copy DMA-BUF + subsurface compositing & daily-driver protocols:** `build/generix-wl-bridge` auto-discovers an accessible DRM GPU render node (`/dev/dri/renderD*` via `WLR_RENDER_DRM_DEVICE`, falling back cleanly to software rendering when unavailable) and speaks `xdg-shell` (toplevels and `xdg_popup` context menus/dropdowns), `xdg-decoration`, `wl_subcompositor`, `wl_shm`, `zwp_linux_dmabuf_v1`, `zxdg_output_manager_v1` (backed by `wlr_output_layout`), `wp_fractional_scale_v1`, `wp_cursor_shape_v1`, `xdg-activation-v1`, `wl_seat`, `wl_data_device`, `zwp_primary_selection_v1`, and optional lazy XWayland (announcing its allocated `DISPLAY` immediately on startup so X11/CEF apps connect on demand, including `override_redirect` popups) in its own OS process. Simple single-buffer GPU clients forward Linux DMA-BUF fds zero-copy directly into `libhal_kms.so`'s GLES compositor (`HAL_OP_FOREIGN_SURFACE`); surfaces with child `wl_subsurface` trees or client-side decoration shadow margins (`xdg_surface.geometry`) composite through an offscreen render pass that strips CSD shadows, dispatches child `frame_done` callbacks, and forwards the composited buffer zero-copy via DMA-BUF (or persistent per-surface `memfd` SHM fallback), while pointer events route through `wlr_surface_surface_at` with the exact CSD geometry offset. Popups composite above all tiled windows (honoring `HAL_HIDE_POPUPS`) with priority pointer hit-testing; live XKB/repeat settings, XWayland scale, client cursor shapes, and non-blocking bidirectional UTF-8 + binary MIME clipboard payloads (`memfd` via `SCM_RIGHTS`, including external clipboard history via `hal_clipboard_watch_external` / `hal_clipboard_take_external`) flow across the bridge.
- **Fault isolation & on-demand lifecycle:** When the bridge is not running, Wayland/XWayland consumes 0 MB RAM. Start or stop it live with [`start-wl-bridge`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2871), [`stop-wl-bridge`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2828), [`toggle-wl-bridge`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L2913), or `--backend kms --with-wl-bridge` (`GENERIX_WL_BRIDGE=1`). If `generix-wl-bridge` crashes or is killed (`SIGKILL`), `libhal_kms.so` cleanly emits `HAL_EV_SURFACE_UNMAP` for all bridged surfaces, keeps Generix and its native apps alive with zero faults, and accepts a fresh reconnect immediately. Verify end-to-end with `make test-phase-c-bridge` ([`generix/tests/test-phase-c-bridge.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-phase-c-bridge.lisp)).

### See also

- [Follow a click through Generix](#chapter-architecture)
- [What protocol checks can establish](#chapter-protocols)
- [Painting a native application](#chapter-ui-toolkit)

[Back to contents](#contents)

---

<a id="chapter-remote-streaming"></a>

## 07 · Stream a window across two Generix hosts

> **Needs review.** Last checked against 2026-12-26 generix@fa5b66b. This preview uses different or uncommitted sources.

You want to run a heavy browser, compiler UI, or 3D game on a fast workstation while interacting with its window as a normal tiled or floating surface on a thin laptop. Instead of proxying raw Wayland wire traffic over TCP, `generix-stream` extends the local [GXBR bridge](#chapter-compositor-wl-bridge) across a pinned TLS 1.3 QUIC session.

<a id="chapter-remote-streaming-run"></a>

### Run a remote application

Build the streaming toolchain in Generix with `make check-stream-deps && make quic gxbr-client stream` (`make check-stream-deps` checks headers and libraries and prints exact Arch/Debian package commands if anything is missing). Both hosts only need `ssh` reachability and UDP connectivity on the ephemeral QUIC port chosen during bootstrap.

From a terminal on your local laptop, stream a foreign Linux application or a native Generix app from `workstation.example`:

```sh
# Crisp damage-rect LZ4 frames (best for browsers, editors, UI tools)
generix-stream workstation.example:firefox --lz4

# Hardware VA-API H.264 / HEVC with Opus audio and gamepad forwarding
generix-stream workstation.example:/path/to/game.sh --hardware --audio --gamepad
generix-stream workstation.example:/path/to/game.sh --hevc --bitrate 12000

# Adaptive switching: crisp LZ4 when text is calm, hardware H.264 during sustained motion
generix-stream workstation.example:firefox --auto

# Native Generix / GLisp application with zero double-compositing
generix-stream workstation.example:presentation-listener --native --lz4
```

What to expect:

1. `generix-stream` (bundled in `<gen>/bin/generix-stream` on desktop generations so it is on your session `$PATH`) runs a short Mosh-style SSH bootstrap on `workstation.example`. When `--remote-bin` is omitted, the bootstrap automatically resolves `generix-stream` from `$PATH` or the remote host's active LILAC desktop generation (`bin/` or `build/`, compatible with both POSIX shells and `glish`). The remote daemon binds an ephemeral UDP port, generates an ephemeral Ed25519 TLS 1.3 certificate, prints `GXQUIC <port> <64-hex-sha256>` on stdout, and exits SSH.
2. The local client verifies the pinned certificate fingerprint over QUIC (`libngtcp2` + GnuTLS), opens a local window titled `[workstation.example] <title>`, and begins forwarding keyboard, pointer (including relative pointer and pointer lock), scroll, clipboard, and optional gamepad events.
3. Closing the local window (or pressing `Ctrl+C` in the terminal) tears down the QUIC session and stops the remote sender cleanly. If the remote host drops off the network, the local desktop unmaps the remote surface after the 15-second reconnect grace window without faulting any local windows.

<a id="chapter-remote-streaming-handoff"></a>

### Hand off a live native window

You can also move an already-running native Generix window off your workstation screen without disturbing your local layout, or pull a remote window into your current desktop from Lisp or Meta-Run:

- **Meta-Run:** Focus a native Generix window and run [`send-window-to-host-cmd`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/stream-export.lisp#L651) with the destination host name. Run [`stop-all-streams-cmd`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/stream-export.lisp#L656) to end all active streams and restore parked native windows back to your local Activity.
- **Lisp REPL:**
  - Call [`send-window-to-host`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/stream-export.lisp#L496) to park a live native window in Shadow Realm (hidden from the sender's visible Activity) and stream its offscreen BGRA surface directly to a destination host.
  - Call [`pull-window-from-host`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/stream-export.lisp#L558) to pull a native Generix app from a remote host, or [`stream-remote-app`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/stream-export.lisp#L584) to launch a foreign Linux app remotely.
  - Call [`list-active-streams`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/stream-export.lisp#L609) to inspect both `:outbound` native streams and `:inbound` remote surfaces (matched by [`remote-stream-surface-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/stream-export.lisp#L439)).
  - Call [`stop-all-streams`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/stream-export.lisp#L638) to terminate active streams and unpark every locally owned window back into its original Activity.

<a id="chapter-remote-streaming-under-the-hood"></a>

### Under the hood

<a id="chapter-remote-streaming-measure"></a>

#### Check transport, codecs, and the 0 B idle gate

Before opening a live cross-host stream, verify the local C transport/codec stack and the headless end-to-end Lisp suites in Generix:

```sh
make test-quic
make test-generix-stream
```

Predict what the steady-state memory meter should read while a streamed window sits open with no pixel changes and no user input.

- [`generix/tests/test_generix_quic.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test_generix_quic.c) tests Ed25519 certificate pinning, fingerprint mismatch rejection, multi-stream framing, RFC 9221 unreliable datagrams, and peer disconnect handling in `build/libgenerix_quic.so` ([`generix/c/generix_quic.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/generix_quic.c)).
- [`generix/tests/test_generix_video.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test_generix_video.c) exercises the encoder/decoder ladder in [`generix/c/generix_stream_video.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/generix_stream_video.c) (`h264_vaapi` / `hevc_vaapi` with `async_depth=1` for zero-frame lag, `v4l2m2m` hardware decode, and low-delay software fallback).
- [`generix/tests/test_generix_audio.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test_generix_audio.c) tests 48 kHz stereo `OPUS_APPLICATION_RESTRICTED_LOWDELAY` framing, silence gating, and packet-loss concealment in [`generix/c/generix_stream_audio.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/generix_stream_audio.c).
- [`generix/tests/test-generix-stream.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-generix-stream.lisp), [`generix/tests/test-generix-stream-m2.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-generix-stream-m2.lisp), [`generix/tests/test-generix-stream-m3.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-generix-stream-m3.lisp), and [`generix/tests/test-generix-stream-wl-sink.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-generix-stream-wl-sink.lisp) run full sender-to-receiver loopback pipelines across KMS, native Shadow-Realm export, Wayland fallback, VA-API H.264/HEVC, `--auto` switching, and bidirectional clipboard while asserting **0 bytes consed** and **0 redundant commits** across 4,096 idle ticks.

<a id="chapter-remote-streaming-shadow-realm"></a>

#### Follow a native window into Shadow Realm

Open [`generix/lisp/stream-export.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/stream-export.lisp) and trace [`start-native-window-stream`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/stream-export.lisp#L372) and [`stop-native-window-stream`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/stream-export.lisp#L418):

- [`generix-quic-available-p`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/stream-export.lisp#L60) verifies `build/libgenerix_quic.so` matches `GX_QUIC_ABI_VERSION`.
- When attaching to an existing native window, `start-native-window-stream` parks the window via `engine-park-window` (setting its activity to `NIL`), allocates a padded offscreen BGRA canvas, and crops out the local Motif border using `frame-content-geometry` before calling `gxbr_client_commit_bgra` ([`generix/c/gxbr_client.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/gxbr_client.c)). Incoming pointer coordinates are shifted by the same chrome inset so the receiver draws a single `[host]` frame while widget hit-testing stays pixel-accurate.
- In steady-state idle ticks, the exporter reuses a single preallocated `gxbr-client-event` alien struct and skips redraws whenever the window's dirty bit is clear, keeping idle allocation at 0 bytes.
- [`active-native-streams`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/stream-export.lisp#L164) returns the currently active outbound stream records, and binding [`*stream-remote-launcher*`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/stream-export.lisp#L435) lets automated tests inspect the exact CLI arguments assembled by [`pull-window-from-host`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/stream-export.lisp#L558) and [`stream-remote-app`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/stream-export.lisp#L584) without spawning SSH.

<a id="chapter-remote-streaming-system-design"></a>

### System design

<a id="chapter-remote-streaming-architecture"></a>

#### Two senders, two sinks, one wire protocol

`generix-stream` ([`generix/c/generix_stream.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/generix_stream.c), wire format in [`generix/c/generix_stream_wire.h`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/generix_stream_wire.h)) deliberately avoids Wayland protocol proxying across the network. Every frame and input event crosses the same compact `GXBR` v2 boundary:

- **Foreign Linux sender:** Launches a headless `build/generix-wl-bridge --shm-only` process on the remote host to host Wayland/X11 clients (`xdg-shell`, `wl_shm`, `wlr_relative_pointer_v1`, clipboard) and feed clean damage rectangles into `generix-stream`.
- **Native Generix sender:** Streams directly from a live Generix session's Shadow Realm ([`generix/lisp/stream-export.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/stream-export.lisp)) or falls back to a standalone headless runner ([`generix/scripts/generix-stream-native.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/scripts/generix-stream-native.lisp)) with zero double-compositing.
- **Native KMS sink (zero Wayland):** `build/libhal_kms.so` ([`generix/c/hal_kms_bridge.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_kms_bridge.c), [`generix/c/hal_kms_bridge_proto.h`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/hal_kms_bridge_proto.h)) accepts up to 16 simultaneous `GXBR` v2 peers on its `AF_UNIX` `SOCK_SEQPACKET` socket, namespaces each peer's surface IDs, prefixes remote window titles with `[host]`, isolates peer disconnects, and keeps zero `libwayland` or `libwlroots` linkage. Live KMS sessions export `GENERIX_KMS_BRIDGE_SOCK` to child processes and D-Bus, and in the default `--sink auto` mode `generix-stream` also auto-discovers the newest live `generix-kms-bridge-*.sock` in `$XDG_RUNTIME_DIR` or `/run/user/<uid>` (skipping dead PIDs) so one-shot commands work without `--sink` or `--kms-socket` even from SIDE2 terminals or SSH shells.
- **Wayland desktop fallback sink:** When the local desktop runs on `build/libhal_wlroots.so` (which has no `GXBR` socket), `generix-stream` automatically opens a native `xdg-shell` + `wl_shm` client window via [`generix/c/generix_stream_wl_sink.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/generix_stream_wl_sink.c), preserving the same `[host]` title, resize negotiation, and close teardown.

<a id="chapter-remote-streaming-transport"></a>

#### Multiplexing channels over one QUIC connection

A single pinned QUIC session carries independent streams and unreliable datagrams without TCP head-of-line blocking:

- **Control & input stream:** Ordered low-latency keyboard, absolute/relative pointer, pointer lock, resize configure, close, gamepad, and clipboard packets.
- **Video stream:** Carries `--raw`, `--lz4` damage rects, `--hardware` (`--h264`), `--hevc`, or `--auto` frames. In `--auto` mode, five consecutive rapid full-area commits promote the surface to hardware H.264, and 1.5 seconds of calm return it to lossless LZ4.
- **Audio datagrams:** When `--audio` is enabled, [`generix/c/generix_stream_audio.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/generix_stream_audio.c) isolates the remote app on a PulseAudio/PipeWire null sink (`libpulse-simple` loaded via `dlopen`) and sends 10 ms Opus packets over QUIC RFC 9221 unreliable datagrams so a dropped audio packet never stalls video or cursor input.
- **Gamepad forwarding:** When `--gamepad` is enabled, [`generix/c/generix_stream_gamepad.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/generix_stream_gamepad.c) reads local Linux `evdev` controllers with zero idle allocation and injects events remotely via `/dev/uinput` or the `GXBR` client channel.

### See also

- [Who resizes the other half?](#chapter-compositor)
- [Where did my window go?](DESKTOP.md#chapter-windows)
- [Follow a click through Generix](#chapter-architecture)

[Back to contents](#contents)

---

<a id="chapter-colophon"></a>

## 08 · How wide is a word?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc generix-font@21017a3. This preview uses different or uncommitted sources.

A label reads **iiii**. Change it to **WWWW**. The string still has four letters. How much more room should the window ask for?

In our offscreen test the answer was 24 pixels. Changing a single argument made the answer zero. We'll use those readings to diagnose a clipped label, then meet a font with only one letter that still seems to draw a perfectly legible lambda.

<a id="chapter-colophon-measure"></a>

### Measure your own desktop

Open the Presentation Listener with [`Super+l`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1638). Paste each form on one line, click **Eval** and read the **=>** result. These queries leave your settings alone.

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

<a id="chapter-colophon-face"></a>

#### If your numbers differ

Start by finding out which faces the desktop located. This query prints only file names. The full result of [`active-font-paths`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/canvas.lisp#L354) can include personal directory names.

```lisp
(loop for (role path) on (generix.canvas:active-font-paths) by #'cddr collect (list role (and path (file-namestring path))))
```

Look for `GenerixCADRMono-Regular.ttf` and `GenerixCADRUI-Regular.ttf`. Those are candidate paths. A face can fail to open, and a single character can come from a different file. Now check the active size and whether the UI is using mono.

```lisp
(list generix.canvas:*ui-font-size* generix.canvas:*ui-font-use-mono-p*)
```

If you get `(13 T)`, equal widths are quite plausible even with both files present. [`ui-font-mode`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/theme.lisp#L1826) can route UI text to the mono face. [`ui-font-size`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/theme.lisp#L1831) affects UI measurements. Leave both alone while diagnosing one label. [The font exercise](DESKTOP.md#chapter-settings-font) covers changing them. A Linux application drawing its own Wayland surface makes its own font decisions.

<a id="chapter-colophon-letter"></a>

#### Check the letter itself

If a symbol looks wrong, first establish what reached the window. Replace the sample text in the following query with one short, non-sensitive piece of text. Keep the quotes.

```lisp
(map 'list #'char-code "->→")
```

Expect `(45 62 8594)`. The hyphen and greater-than sign are two characters. The arrow is one. A font can offer an alternate drawing that joins characters into a ligature. The ordinary Generix canvas visits these characters one at a time. If the arrow was already absent from the input, changing fonts won't recover it.

### Under the hood

<a id="chapter-colophon-ink"></a>

#### From twelve extra pixels to one pixel of ink

In [`generix/lisp/ui-widgets.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-widgets.lisp), find [`ui-measure`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-core.lisp#L9) for `ui-label`. With the default options it adds 12 to [`measure-text`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/canvas.lisp#L1306). A shrinkable label can instead ask for its minimum width. Its parent has the final say. During rendering a left-aligned label starts five pixels inside the rectangle. The toolkit clips drawing to that rectangle. This is the reason [editing the Paint Meter label](#chapter-ui-toolkit-invalidation) calls for another layout pass.

What does the string measurement count? Try this in the Listener.

```lisp
(multiple-value-list (generix.canvas:font-metrics :font :ui))
```

Our reading was `(10 16 13)`. The shim normally derives **cell width** from the advance of a capital M. **Cell height** comes from the face's line metrics. The **ascender** locates the baseline below the top coordinate. For a draw at y = 4 the baseline is at 17. Multiplying the first number by four predicts 40 for both UI strings. It misses both.

Follow a W through [`generix/c/font_ft.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/font_ft.c). FreeType supplies a small image of the letter, offsets from the pen and baseline, and an **advance** telling the pen where the next letter starts. The renderer positions the image at the pen plus the left bearing and the baseline minus the top bearing. It steps by the advance even when clipping hides the entire image. Inside the clip, each glyph pixel's coverage controls how much text color gets blended into the canvas.

The result is a row of pixels in memory. The native window still has to upload its changed content and the compositor has to present it. Follow [a frame through the desktop](#chapter-architecture-frame) for the rest of that journey.

<a id="chapter-colophon-clip"></a>

#### Cut the label down to twelve pixels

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

In [`generix/lisp/canvas.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/canvas.lisp), compare [`canvas-measure-text`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/canvas.lisp#L1325) and [`canvas-draw-text`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/canvas.lisp#L1367). Both take the canvas scale into account. A 2× canvas stores the scale as 131072, twice the fixed-point value for one. In custom drawing code, use the canvas-aware measurement for a caret that needs to follow the painted text. The ordinary label's earlier size request uses a base measurement, which helps explain why a tight fit can fail on one display.

For part of a wrapped line, give measurement and drawing the same `:start` and `:end` character offsets. For example, offsets 1 and 2 select the lambda in `aλb`. The [range stays in the original string](#chapter-ui-toolkit-pixels) even when its UTF-8 encoding uses several bytes per character.

<a id="chapter-colophon-fallback"></a>

#### Who drew that lambda?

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

<a id="chapter-colophon-strike"></a>

#### Turn a box into a check mark

On a machine with no matching symbol font, how does the desktop draw a to-do item? Find `0x2610` and `0x2611` in [`generix/c/font_ft.c`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/c/font_ft.c). Each picture fits in eight bytes. Read from the top down, one byte per row. The high bit is the left edge.

```text
                  1  2  3  4  5  6  7  8
Empty box    ☐   FF 81 81 81 81 81 81 FF
Checked box  ☑   FF 81 83 85 C9 B1 81 FF
```

What changes in row five? Try this in the Listener.

```lisp
(format nil "~8,'0B" (logxor #x81 #xc9))
```

You get `"01001000"`. Counting from one, the second and fifth pixels changed. Both border pixels stayed on. The [small-font test](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-wave-g1a.lisp) draws the symbols from the Lisp sources at eight and sixteen pixels, with a deliberately sparse primary font. It catches a missing symbol even if your workstation has a fallback that hides the problem.

### System design

<a id="chapter-colophon-origin"></a>

#### Who chose the face?

Generix CADR is built from Iosevka. The [`generix-font/Containerfile`](https://github.com/cl-LILAC/generix-font/blob/21017a38765e1bda5b551de32589a9eb17b606c6/Containerfile) selects version 34.9.2 by default. The family carries the SIL Open Font License 1.1 in [`generix-font/LICENSE`](https://github.com/cl-LILAC/generix-font/blob/21017a38765e1bda5b551de32589a9eb17b606c6/LICENSE). Read [`generix-font/private-build-plans.toml`](https://github.com/cl-LILAC/generix-font/blob/21017a38765e1bda5b551de32589a9eb17b606c6/private-build-plans.toml) to see why these letters look related. Both plans specify slab serifs, a dotted zero, large parentheses and a curly-tailed lambda. Mono has fixed spacing and contextual ligatures. UI inherits design choices from Etoile, uses quasi-proportional spacing and disables ligatures.

At startup [`ensure-fonts-loaded`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/canvas.lisp#L287) looks for the native shim and preferred font files. `GENERIX_FONT_DIR` can point at a directory of TTF files, its parent or the font checkout. The search also includes installed and sibling paths, exact family matches via Fontconfig and other available faces. The fallback list can include DejaVu and Noto Symbols. When no FreeType handle is available, the canvas has its own Lisp bitmap path with eight-pixel steps at the ordinary scale. That's a different fallback from the C helper filling a single missing symbol.

<a id="chapter-colophon-rebuild"></a>

#### Which change needs a fresh process?

Installing another face and editing one of those eight bytes are two different experiments. To pick up new font files, invoke [`reload-desktop-fonts`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L3722) through [Meta-Run](DESKTOP.md#chapter-first-steps-commands). [`reload-fonts`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/canvas.lisp#L361) closes the cached faces and resolves paths again. If you've saved a font handle from the Listener, discard it and ask for a new one.

The built-in rows live inside `libgenerix_font.so`. Look at the guard in [`load-font-library`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/canvas.lisp#L275). Once the library is loaded, resolving the fonts again leaves that machine code in place. From the Generix checkout, `make font test-wave-g1a` builds the library and checks it in fresh processes. Test the changed strike in a new desktop session before concluding that your C edit had no effect.

<a id="chapter-colophon-reader"></a>

#### Read the page you're holding

In the native Handbook, narrow the window until a link wraps. Look at the underline under each piece. In [`generix/apps/handbook/article.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/handbook/article.lisp), [`wrap-passage`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/ui-rich-text.lisp#L30) breaks text into measured spans. A span stores its font, position, width and destination. The renderer uses it to draw the underline. The pointer handler uses that same span to decide what you clicked.

There's a useful clue here if your measurements differ from this page. At the default UI size of 13, an ordinary body passage asks for 15 pixels and inline code asks for 14. A code block uses 13. To reproduce a spacing problem, take the exact characters, face, size, display scale and assigned width from the failing run. You now have enough information to separate a different font, a missing character and a clip that's too narrow.

[Back to contents](#contents)

---

<a id="chapter-maintaining"></a>

## 09 · Does the Handbook still describe my desktop?

> **Needs review.** Last checked against 2026-12-18 generix@83b63cc. This preview uses different or uncommitted sources.

An agent has changed how the desktop brings a window forward. Its report says “All the links still work.” Your question is more specific. **If my original window closes during an Activity switch, could the request land on its replacement?**

Open [the failure cases for request 104](SESSIONS.md#chapter-session-focus-failure). Picture the desktop keeping a table of windows. A row for the Lamp panel becomes free. Another window takes the same row. Code holding a reference to the row can now be looking at a different window. A good test needs to change the occupant while the operation is underway.

<a id="chapter-maintaining-claim"></a>

### Commission a check

Try giving your agent the following assignment. You can also follow it yourself. Everything in this exercise can be answered from local files.

> Work read-only. Compare Generix commit 86eb689 with its parent. Show what identifies the window before and after a switch. Find a test that changes the occupant. Tell me how many times it expects focus to run and which user-visible effect might already have happened. Quote the chapter and name the exact source revision you checked. Leave the desktop and agent services alone.

Expect two counts, **zero** and **one**. If the agent gives you only one, ask when the replacement happened. If it reports that nothing changed because the tool returned an error, ask which Activity you're looking at now.

<a id="chapter-maintaining-which"></a>

### Find the affected lessons

Use a Handbook checkout with SBCL installed. Run these from the Handbook root. They don't start Generix.

```sh
bin/lilac-handbook lookup 'Window target changed'
bin/lilac-handbook which mcp:sys_focus_window
bin/lilac-handbook which sym:reveal-window
```

Look for `session-focus` in all three results. The first searches chapter text, including examples. The second finds citations of the [`sys_focus_window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L1003) tool. The third also finds [a plugin lesson](#chapter-plugins-source). A desktop launcher can depend on the same window operation as a remote request. That's a reason to review both callers even when the change arrived under the heading “MCP”.

Here MCP means Model Context Protocol, the interface used by the agent. The tool name is a public address. The Lisp function that handles a call can change while that address stays the same.

### Under the hood

<a id="chapter-maintaining-diff"></a>

#### Compare two implementations

Use a sibling Generix checkout with the history of `86eb689`. Substitute its location for `../generix` if necessary. The caret selects the parent commit. Git can compare them while leaving your working files alone.

```sh
git -C ../generix diff 86eb689^ 86eb689 -- apps/agent-bus/bus.lisp
git -C ../generix show 86eb689:tests/test-agent-bus.lisp | grep -A 52 '^(defun focus-identity-tests'
```

Find [`focus-target`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L566) in [`generix/apps/agent-bus/bus.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp). The link takes you to the edition's source. The Git comparison shows the historical change. On the old side, the handler switches workspaces and hands the original table entry to the focus command. Read the new side looking for `sid`. That's the saved surface ID, a number the handler can look up again.

Follow the call to [`reveal-window`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp#L1334) in [`generix/lisp/session.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/lisp/session.lisp). Switching Activities runs callbacks. When those return, the session looks up the saved ID again and checks the active Activity before requesting focus. Focus can run callbacks too. Even [`window-json`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L498) can ask an application to compute its title while assembling the answer. The handler checks the target after these calls.

In [`generix/tests/test-agent-bus.lisp`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/tests/test-agent-bus.lisp), `focus-identity-tests` replaces two commands in a private table. Read the assignments to `surface-entry-id` and `focus-count`.

1. Starting on DEV, the switch to WEB changes the ID in the row. Focus runs **zero** times. The Activity has already changed.
2. Starting on WEB, the switch is unnecessary. Focus runs **once** and its callback changes the ID. The tool refuses to return a successful window report.

These are test expectations. To claim a pass, ask for the result from that revision. To claim coverage of a change during title lookup, ask for a third case that replaces the occupant from the title method. The first two callbacks alone can't settle that case.

<a id="chapter-maintaining-edit"></a>

#### Give the sentence a source

The private helper [`%check-window-target`](https://github.com/cl-LILAC/generix/blob/8c7c4da033c59f135f5f9838015082679b639c4c/apps/agent-bus/bus.lisp#L477) compares the engine, the entry found by ID and the active Activity. Try adding that link to the failure discussion in Sessions. This version sends an edited copy through a pipe. Closing the pipe leaves the chapter unchanged.

```sh
awk '
  { print }
  /^covers:$/ { print "  - sym:%check-window-target" }
  /^Request 104 explains/ {
    print ""
    print "After reading the title, {sym:%check-window-target} checks that the original surface still occupies the entry on the active Activity."
  }
' pages/agents/session-focus.md | bin/lilac-handbook lint -
```

Expect a report on **one page**. Its links to other volumes should resolve. Try changing only `[[windows]]` to `[[windows#invented-stop]]` in a scratch copy. Expect an unknown link. A paragraph can cite a name repeatedly. Put it once in `covers` at the top so the chapter declares what it teaches.

Read the messages above the count. Without `build/registry.sexp`, lint can still check chapter links but can't confirm a Lisp name. A stale snapshot can turn an unknown name into a warning. For a real contribution, edit `pages/agents/session-focus.md`, review the diff and ask the integrator to run `bin/lilac-handbook check sessions` on trusted matching sources. That loads Generix and refreshes the registry. It checks references. Ask separately for the behavior test.

### System design

<a id="chapter-maintaining-drift"></a>

#### What changed since publication?

Once the book cites a definition, how does a future maintainer discover the connection? In the Handbook, `src/extract.lisp` locates Lisp declarations and `src/drift.lisp` records their line ranges by chapter in the edition's `evidence.sexp`. Whole-file citations cast a wider net. The ranges belong to the published revisions. Looking up the same line number in today's checkout could send you to an unrelated function.

With the published Generix commit and your candidate commit available locally, compare them from the Handbook directory.

```sh
GENERIX_DIR=../generix bin/lilac-handbook drift HEAD
```

`HEAD` here belongs to the Generix checkout. The comparison excludes uncommitted edits. If the two printed hashes agree, expect no changes. A **definition** hit means an edit intersects a recorded range. A **file** hit can come from a broader citation. **Nearby** means another part of a shared file changed. Check the changed paths outside the edition too. A new callback in another file can change what happens between those two identity checks.

<a id="chapter-maintaining-checkout"></a>

#### Am I running the code I read?

Imagine you check out a new `lilac-init` and see a green Handbook link check. Next you run the offline service test. Did the test cover the implementation at the link?

The answer depends on which tree each command used. The registry process loads Generix and cl-side2 from the two local checkouts. It can find a companion file by asking Git about the pinned commit, even when another commit is on disk. The offline test loads the Lisp files on disk.

From a Handbook checkout with the sibling projects available, try the following.

```sh
make verify-published
bin/lilac-handbook drift-repo lilac-init
```

The first compares each checkout with the published book. Look for `!!` by the repository name, a different hash, a `+dirty` suffix or an unavailable checkout. The second compares the book to committed changes only. An unsaved edit in Workbench can be absent from **both** reports. Check the buffer and the file before trying to explain an unexpected result.

With all ten projects and the published commits available locally, try the same test against the edition you're reading. Use trusted checkouts. This loads Lisp from them.

```sh
bin/with-edition-roots make verify-published system-offline
```

The helper creates temporary detached Git worktrees for the ten source projects. It passes the directory settings to the whole command, including the test. Your Handbook files stay on the current branch. If the two test runs disagree, you have a narrower question. Which project's revision changed the answer? Compare one directory override at a time. Git removes the temporary worktrees on a clean exit and can discard ignored build products there. The helper reports any changed tree it couldn't remove.

For a new edition, `make verify-roots` accepts new clean Generix and cl-side2 revisions and checks the companion checkouts against `src/snapshot.lisp`. Use the directory overrides it prints to point at separate worktrees. For example, `LILAC_INIT_DIR` should point to the root of the reviewed lilac-init tree. Repeat that override for the test itself. Rebuild any required native library too. Git can confirm the source revision without saying which version of a shared library your running image has already loaded.

Give the agent one last question. Suppose it changes only the title method of a single app. Would the tool declaration move? Would the old test fail? Both answers could be no. The durable part of this lesson is the question about the replacement window. Keep that question, add the missing case and let the implementation links change as the desktop evolves.

[Back to contents](#contents)
