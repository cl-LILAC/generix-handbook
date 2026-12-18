---
id: input
title: "Whose keyboard and pointer are you changing?"
label: "Keyboard and pointer"
precis: "Tune key repeat, choose a layout and trace a pointer setting to the device."
type: task
reader: both
status: draft
part: desktop
order: 63
covers:
  - key:open-settings
  - key:open-listener
  - key:lock-session
  - cmd:lock-session
  - cmd:unlock-session
  - sym:keysym-character
  - setting:lock-passphrase
  - setting:xkb-layout
  - setting:xkb-variant
  - setting:xkb-options
  - setting:keyboard-repeat-delay
  - setting:keyboard-repeat-rate
  - setting:pointer-accel-speed
  - setting:pointer-accel-profile
  - setting:pointer-left-handed
  - setting:touchpad-tap-to-click
  - setting:touchpad-natural-scroll
  - setting:touchpad-dwt
  - setting:swipe-threshold
  - sym:apply-input-settings
  - sym:session-handle-gesture-swipe
  - file:generix/lisp/settings.lisp
  - file:generix/lisp/session.lisp
  - file:generix/lisp/session-input.lisp
  - file:generix/lisp/protocol.lisp
  - file:generix/lisp/ui-widgets.lisp
  - file:generix/lisp/hal-abi.lisp
  - file:generix/c/hal_mock.c
  - file:generix/c/hal_wlroots.c
  - file:generix/c/hal_input.c
verified: "2026-12-18 generix@bb92f7f"
---

# Whose keyboard and pointer are you changing?

You hold a letter a fraction too long and get two. You'd like more time to release it, but the cursor moves at a good speed when you hold an arrow. Change the **delay** and leave the **rate** alone.

## Buy a little time {#repeat}

1. Open Settings with {key:open-settings}, or use **λ → Applications → Settings Studio** inside a [[inside-generix#outer|practice window]]. In **Keybindings**, click the empty **Filter** field. Hold a letter briefly. Notice the pause between the first and second characters. Press Escape to clear the field.
2. Choose **Settings**. In **Input & Power**, write down **Repeat Delay** and **Repeat Rate**. On a fresh setup expect 250 ms and 35 Hz. Click **+50** beside the delay three times. If you started above 1350 ms, use **-50** three times instead to stay within range. At the defaults you should now see **400 ms** and still **35 Hz**.
3. Try the same letter again in **Keybindings**. Release it and press again for each comparison. Clear the field. To undo, return to **Settings** and press the opposite step button three times. Check the original number.

{setting:keyboard-repeat-delay} takes 100 to 1500 milliseconds. {setting:keyboard-repeat-rate} takes 5 to 120 repeats per second. Its buttons move in steps of five. Zero is outside the range. Ordinary changes can [[settings#save|survive the next login]], even from a nested desktop using the same configuration. None of these adjustments requires a reboot. Leave **Session & Power** alone. A confirmed power request can reach the host even from a nested desktop.

## Choose the keys you want {#map}

**KB Layout** sets {setting:xkb-layout}. For a US layout with Colemak, choose **us**, then **colemak** under **KB Variant** ({setting:xkb-variant}). To get back to the base layout click the variant's **Default**. To use system defaults for both, clear both with their respective **Default** buttons. Each button takes effect independently. Keep this window open and your pointer available until you've tested letters and punctuation in an empty field.

For another XKB layout or variant, type its identifier in the corresponding box. Return commits one box. **Apply** beside the layout writes both. Clear an old variant before choosing a different layout family. If a shortcut moved with a letter, check the typed symbol before [[bindings#route|changing its binding]].

**Caps Lock** writes {setting:xkb-options}. **Caps -> Ctrl** and **Swap Caps/Esc** each replace the entire options string. The alphabetical **All Live Settings** list below also offers **Swap Caps/Ctrl** in the options row. Check that row before changing a custom configuration. The preset buttons can't reconstruct a combination of options you supplied yourself.

## Check the lock shortcut before you need it {#lock}

Type `lock-session` in **Keybindings**. Compare the rows with `open-listener`. On a stock desktop {key:open-listener} opens the Listener. Add Ctrl or Shift to invoke {cmd:lock-session}. Look for {key:lock-session}. You may see both upper and lower case spellings of a letter. Read the modifiers in each row. The **Lock Screen** button in **Input & Power** acts immediately. Leave it alone for this exercise.

Before relying on the prompt, check your keyboard layout with ordinary text. A changed layout can move the punctuation you need. The default {setting:lock-passphrase} is empty, so Return alone dismisses the stock prompt. With a passphrase, Escape clears the entry and Backspace removes one character. Return or keypad Enter checks what you've typed. A mismatch clears the entry and leaves the screen locked. Read [[settings#save|what gets saved]] before considering any change to this setting.

## Try one pointing device at a time {#pointer}

In a session driving the hardware, try **+10** on **Pointer Speed** and return with **-10**. Reverse the order if you start above 90. Compare a slow movement and a quick movement over the same distance. {setting:pointer-accel-speed} goes from -100 to 100. {setting:pointer-accel-profile} chooses **Adaptive** or **Flat**. For a fixed response try Flat. **Left-Handed** ({setting:pointer-left-handed}) requests a primary and secondary button swap. Keep in mind which physical button you'll use to undo it.

Under **Touchpad**, {setting:touchpad-tap-to-click} controls taps and {setting:touchpad-dwt} requests **Disable While Typing**. Try typing, then deliberately moving a finger, if the pad seems intermittently unresponsive. **Natural Scroll** ({setting:touchpad-natural-scroll}) can reverse scrolling on a supported mouse too. These choices apply across eligible devices. There's no device selector here.

## Under the hood

### Read the value twice {#readback}

Suppose you clicked **+10** from zero and saw `+10% (0.10)` but the pointer feels identical. What has succeeded? Try this in the Listener with {key:open-listener}. It reads the setting and asks the current session's hardware abstraction layer (HAL) for its stored speed.

```lisp
(list (setting-value :pointer-accel-speed) (generix.hal:backend-get-pointer-accel-speed (session-backend *active-session*)))
```

With a current wlroots backend expect 10 and approximately 0.1. Even the second number can be available when there is no physical mouse.

Follow the **+10** callback in `%build-input-power-panel` in {file:generix/lisp/settings.lisp}. It clamps the new value and calls `write-studio-setting`. The panel redraw reads the registry and calculates the decimal itself. The setter in {file:generix/lisp/protocol.lisp} checks the type, updates the value and writer, then calls observers. A failing observer can leave the new value in place.

In {file:generix/lisp/session.lisp}, the handler for pointer speed divides by 100 and calls the backend. Try following the keyboard handlers too. Changing one repeat parameter sends the **pair**. Changing one XKB field sends **layout, variant and options**. Apply writes layout first and variant second, so even a single click can issue two requests. The first can still contain the old variant.

### Try a letter without typing it {#character}

This Listener form takes four **keysyms**, the numbers XKB uses to identify a key's meaning after applying the layout. It doesn't generate any input events.

```lisp
(mapcar #'generix.hal:keysym-character '(#x61 #xe9 #x010003bb #xff0d))
```

Expect the characters `a`, `é` and `λ`, followed by `NIL`. The first two numbers give the character directly. The third carries a Unicode value under a marker bit. The last means Return. {sym:keysym-character} leaves that one to the receiver.

Now imagine Return arriving with the screen locked. {file:generix/lisp/session-input.lisp} checks the entry and calls {cmd:unlock-session} on success. In a text field the same key can submit a search. The editor might insert a line break. That division lets the session lock, toolkit, editor and [[terminals|terminal]] share character decoding while keeping their own rules for actions and modifiers. A dead key followed by a letter is a sequence. This decoder handles one symbol at a time.

### What can the backend reach? {#backend}

- The C mock in {file:generix/c/hal_mock.c} stores strings and numbers. A successful round trip can test the conversion. It tells you nothing about the availability of an XKB variant.
- A nested Generix usually gets virtual keyboards and pointers from the host compositor. It can assign a keymap to a keyboard it receives. The host still controls which keystrokes and gestures reach it and the physical pointer's libinput configuration. A host shortcut can swallow a chord before Generix sees it.
- A session with direct libinput access can configure physical pointers. In {file:generix/c/hal_input.c}, `listen_for_gestures` attaches swipe listeners to a pointer. It adds that pointer to the device policy list only when it gets a libinput handle. `apply_pointer_policy` checks individual capabilities, including the profiles the device advertises. The Lisp methods in {file:generix/lisp/hal-abi.lisp} also have fallbacks for unsupported backends. A zero speed reading can itself be a fallback.

A different boundary applies to switching virtual terminals. In `on_keyboard_key`, Generix handles Ctrl+Alt with a physical function key for this purpose only when it has a wlroots session controlling the seat. In an ordinary nested window, the host can handle the combination. Using it to test a remap could take you away from the desktop.

To see why letter shortcuts can change with a layout, follow the same handler from physical keycode through XKB to the key symbol. Some combinations get special handling. With Super held, the code restores the physical arrows' directional symbols even if the keymap assigned another meaning. [[bindings#lookup|Inspect the running map]] only after identifying which symbol reached it.

## System design

### Who owns the clock? {#clock}

For an ordinary Wayland client, wlroots publishes repeat information on the keyboard. The client handles repetition. For a native Generix field, the compositor delivers repeat presses. Inspect `%dispatch-native-key-press` and `%tick-key-repeat` in {file:generix/lisp/session-input.lisp}. The initial press must be handled and the original repeat target must still have focus. The text field method in {file:generix/lisp/ui-widgets.lisp} allows printable ASCII and selected editing keys. Holding Return is a different test.

The initial press reads the delay. When scheduling the next repeat, the session reads the rate. Each tick can deliver at most one repeat. A late tick schedules from the current time, so a busy desktop can give you fewer characters than the requested rate suggests. Compare the Filter field with an external client's text field to isolate which clock you're observing.

### When does a new device get the change? {#plug}

{sym:apply-input-settings} seeds the backend before startup. Loading saved values can subsequently trigger the same observers you exercised. In {file:generix/c/hal_wlroots.c} live changes wake the wlroots thread. Some pending updates can combine before that thread runs. In `on_new_input`, a newly connected keyboard gets the current keymap and repeat values. A newly connected libinput pointer gets the current device policy. Replugging can repeat the attempt. It can't give a device a missing feature.

If Settings shows your layout but the wrong letters appear, read `apply_xkb_keymap_to_keyboard`. Empty fields leave choices to XKB. If compiling a requested layout or variant fails, Generix can retry with the options alone and finally with defaults. The strings shown in Settings can still describe the failed request. Return to a known layout and default variant, test the keys, then add one change at a time.

### A gesture changes the desktop {#swipe}

{setting:swipe-threshold} lives under **All Live Settings**. It ranges from 8 to 1024 and starts at 80. Predict the result of four horizontal updates of -20 each. {sym:session-handle-gesture-swipe} accumulates motion and decides at the end. Exactly 80 does nothing. A further unit to the left before the end switches to the next Activity if horizontal movement dominates.

A recognised three-finger swipe right goes to the previous Activity. Up toggles Workbench and down toggles Front Panel reveal. Equal horizontal and vertical magnitudes, cancellation and a locked desktop suppress the action. The threshold belongs to the Lisp gesture handler. If your host intercepts the gesture, lowering it inside Generix won't bring the missing events back.
