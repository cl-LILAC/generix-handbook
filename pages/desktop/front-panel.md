---
id: front-panel
title: "Read the lamps and rearrange the Front Panel"
label: "Front Panel"
precis: "Identify a warning before clicking it, move the Apps drawer and find the panel again."
type: task
reader: both
status: draft
part: desktop
order: 25
covers:
  - cmd:reorder-bar-widget
  - cmd:toggle-bar-widget
  - presentation:bar-widget
  - protocol:panel-instrument-protocol
  - app:bar-customizer
  - cmd:open-bar-customizer
  - cmd:toggle-front-panel-reveal
  - cmd:reset-layout-hook
  - setting:front-panel-auto-hide
  - setting:litho-show-wholine
  - setting:front-panel-widgets
  - setting:top-bar-widgets
  - setting:bar-layout
  - sym:bar-widget-protocol
  - sym:customizer-zone-rows
  - sym:panel-reveal-height
  - file:generix/lisp/bar-widgets.lisp
  - file:generix/lisp/front-panel.lisp
  - file:generix/lisp/temperature.lisp
  - file:generix/lisp/session-chrome.lisp
requires: []
verified: "2026-12-18 generix@83b63cc"
---

# Read the lamps and rearrange the Front Panel

Two lights can turn red on the Front Panel. One sits under **λ**. The other belongs to **HOOK GUARD**. Which one tells you the window layout code failed? And why would you want to read the error before clicking it?

## Read first {#lamps}

Find the Front Panel at the bottom of the desktop. If it's hidden, move the pointer to the bottom edge of the display that carries the panel, or hold Super. Wait for the panel to slide fully into view.

- **λ** opens the desktop menu. Its light summarizes agent activity. Red means an agent is blocked, amber means one is working and green means idle. A brief gold pulse can indicate an evaluation while idle.
- **Apps** opens a drawer of tools. Click **Apps** again to close it. The nearby Activity buttons switch workspaces. See [[windows]].
- **CPU**, **MEM**, **GPU** and **DSK** belong to **Host Activity**. DSK is the percentage of space used on the root filesystem. A dash pair means there's no value for that sample. Where process names fit, right-click this widget to change the ranking from CPU to memory. Right-click again to return.
- **HOOK OK** or **HOOK GUARD** reports on the function that draws the desktop layout. When healthy, a left click inspects the hook. **If it reads FAULT!, leave the lamp alone.** Open the Inspector with {key:open-inspector} and record the error and fault count first. Clicking the tripped lamp runs {cmd:reset-layout-hook}.

For more clues, hover over the CPU and memory figures and look for **Host activity** and **Sort by CPU / RAM** in the help strip under the controls. The compact Lithograph panel hides this strip by default. Its setting is {setting:litho-show-wholine}. The letters **L**, **M** and **R** describe the mouse buttons. Some older instruments offer only generic hints.

## Move Apps one place {#customize}

The panel changes as soon as you click a control in the Customizer. Interactive changes to settings can also replace the generated `settings.lisp` immediately. If you have hand edits there or startup reported a configuration error, [[settings#partial|back it up first]]. To look around without changing the layout, stop after step 2.

1. Click the narrow textured handle at the **right** end of the panel. You can also open {key:open-meta-run}, type `>open-bar-customizer` and press Return.
2. In {app:bar-customizer}, find **Front Panel** and the **Apps Drawer [Inspect]** row. **ON** means it's included. The name marked **[Inspect]** opens the inspector for the widget. For now, note which buttons flank **Apps** on the desktop. In the stock layout they're Workbench and the Activity buttons.
3. Click **Right** on that row. Look at the panel itself. The whole group of Activity buttons should now come before **Apps**.
4. Find the row again and click **Left**. This restores the visible order. Closing the Customizer alone would leave the move in place.

Use **Show** to hide or restore an item. A restored Apps drawer goes at the end, so use **Left** to put it back where you want it. If the panel gets crowded, labels can be clipped even for rows marked **ON**. The **Top Strip** section arranges a separate bar. To display it, choose `FRONT-PANEL+TOP-STRIP` for {setting:chrome-mode} in Settings.

## Read the battery gauge {#battery}

**CHG** means charging, **BAT** means discharging and **FULL** is the battery controller's full indication. **PWR** accompanies a percentage without one of those states. **N/A** means the panel could confirm neither a percentage nor external power. Zero is a real reading. **AC OK** requires evidence of external power.

Click the gauge to request a refresh. On LILAC, compare it with `lilac-ctl power status` and Hardware Rack. The panel caches a sample for ten seconds and queries hostd in the background. Hostd skips absent batteries and peripherals such as pens. A valid percentage takes priority over energy or charge counters. Voltage alone cannot tell you a pack's percentage. If hostd is unavailable the panel tries local Linux power supplies. See [[lilac-ctl#sleep|the effect on lid policy]].

## Read temperatures {#temperature}

Look for `:temp-display` in the Top Strip. Use **Show** in the Customizer to put it on the Front Panel or hide it again. The readings are degrees Celsius. The display uses the warning color from 75°C and the hot color from 90°C. Those are display thresholds. A narrow bay can show only the first reading. A dash pair means no reading is available yet.

## Get the panel back {#reveal}

Open {key:open-settings} and choose **Settings**. Find {setting:front-panel-auto-hide} and read the **Enabled** checkbox. When checked, tiles can use the space under the panel. Revealing the panel overlays them. Turn it off to reserve room at the bottom.

If the behavior disagrees with the checkbox, test for a temporary override. Run `>toggle-front-panel-reveal` in Meta-Run once and move the pointer away. With auto-hide on, the override pins the panel in view. With auto-hide off, it lets the panel hide. Running the command again reverses the override. It also closes any open drawer.

If only one item vanished, return to **Bar Customizer** through Meta-Run and check **Show** in the correct section. For a change that disappears after login, [[settings#save|check the generated file]] before trying again. Automatic saves can fail silently.

## Under the hood

### Which list did you change? {#order}

In the Listener, submit these two forms separately. Both read the current desktop.

```lisp
(setting-value :front-panel-widgets)
```

```lisp
(mapcar #'generix.bar-widgets:bar-widget-id (generix.bar-widgets:list-bar-widgets :front-panel))
```

The first gives the requested order. The second gives the IDs that actually resolved for this bar. A stock request starts with `:MENU-BUTTON :WORKBENCH :APPS-DRAWER :ACTIVITIES` and ends with `:LEGACY-ITEMS`. At that marker {sym:resolve-items} expands the enabled instruments and widget trees from {file:generix/lisp/front-panel.lisp}. For instance, the older `:CLOCK-DISPLAY` leads to the shared widget `:CLOCK`. Missing definitions and widgets restricted to the other bar can drop out.

Notice how **Hook Breaker** comes before **Apps Drawer** in the picture even though the lamp is farther right on the panel. {sym:customizer-zone-rows} lists the remaining legacy group first. Its arrows rearrange that group through {sym:move-bar-item} and {setting:bar-layout}. Explicit placements go through {cmd:move-bar-widget} and {setting:front-panel-widgets} or {setting:top-bar-widgets}. After moving Apps back, compare the two forms again. {sym:save-order} can spell out previously implicit IDs and keep the expansion marker for future additions. The screen can look identical while the stored order has changed.

To predict an exact position, trace one **Right** click in {file:generix/lisp/bar-widgets.lisp}. The relative move finds the widget's index and passes the next number to {cmd:reorder-bar-widget}. That command removes the ID, counts from zero and inserts it at the requested position, clamping at the ends. {cmd:toggle-bar-widget} removes or appends it. Removing and restoring an item in the middle loses its old position.

There's a small trap for a Lisp extension here. A {presentation:bar-widget} is a live object. These commands expect a bar and a **widget ID**. Use the identifiers in the second result above when tracing the operation. The visible text can be a clock or the title of a song and change on the next frame.

### Check a sensor

Evaluate `(generix.front-panel:find-panel-instrument :temp-display)`. The same instrument can appear on both bars. Compare its CPU value with the package input in `/sys/class/hwmon` after a few seconds. The driver reports thousandths of a degree. A reading of 76000 displays as 76°C.

### Read a fault without resetting it {#fault}

```lisp
(let ((h (engine-layout-hook (session-engine *active-session*)))) (list (guarded-hook-tripped-p h) (guarded-hook-fault-count h) (guarded-hook-last-condition-message h)))
```

A fresh hook gives `(NIL 0 "")`. A guarded call that signals a serious condition can finish by running a saved implementation. {sym:invoke-guarded-hook-2} records the fault along that recovery path. {sym:reset-guarded-hook} clears the message and tripped flag and reinstates the last good function. The count survives. A green lamp with one fault is consistent. Resetting also leaves any faulty source edit on disk.

## System design

### Why sorting feels immediate {#sample}

Look for `host-widget` in {file:generix/lisp/bar-widgets.lisp}. It keeps a snapshot, a sort key and formatted rows. In an ordinary interactive session its poll method can request a background sample about every two seconds. A pending request keeps it from starting another. A changed reply updates the snapshot and calls {sym:format-host}.

A right click flips the sort key and formats the same snapshot again. The new ranking can appear before the next sample. You might see the same names twice if the same processes lead both lists.

Already have a meter written for {protocol:panel-instrument-protocol}? Its four operations cover name, width, drawing and clicks. Look for the `bar-widget-render` method specialized on `fp:bar-item`. In the Front Panel it uses `paint-instrument-bay`. In the top strip a plain instrument can end up at `instrument-render`. That bridge explains how an older instrument still paints inside the newer bar. Start at the item's class before replacing a paint method.

The bridge also accepts a poll function on a panel instrument. In {file:generix/lisp/temperature.lisp}, discovery looks for Linux hardware monitors and thermal zones in a worker. A mounted meter samples cached inputs at most once every four seconds. Only a changed reading requests a repaint.

For a new meter, follow {sym:bar-widget-protocol}. Collect expensive data away from the paint method. Keep the last useful result on the widget, report changes from the poll method and describe the buttons in the mouse hints. Then {sym:paint-items} can concentrate on fitting those results into the available width. That's where to look when a value exists in the Inspector but the panel has room for only half its label.

## See also

[[first-steps]] · [[presentations]] · [[settings]] · [[windows]]
