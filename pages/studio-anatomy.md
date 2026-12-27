---
id: studio-anatomy
title: "How Generix builds the Studio window"
label: "Inside the window"
precis: "Construct two windows on one machine. Find out why only one gets a palette editor."
type: concept
reader: both
status: draft
part: apps
order: 20
covers:
  - app:gbc-studio
  - cmd:open-chroma
  - sym:gbc-studio-app
  - sym:gbc-studio-select-deck
  - sym:gbc-studio-select-make-tab
  - sym:make-gbc-machine
  - sym:launch-application
  - file:generix/apps/gbc-studio/studio-ui.lisp
  - file:generix/lisp/windows.lisp
  - file:generix/generix.asd
verified: "2026-12-18 generix@83b63cc"
---

# How Generix builds the Studio window

At the top of Studio are two buttons marked **MAKE**. The one in the toolbar can send you back to **LAB**. The one above the tabs keeps you in **MAKE**. Try it. The difference is two small functions that were created when you opened the window. We can find them, inspect the objects they act on and even build a Studio in which the buttons are present but the editors are missing.

## Walk around a paused game

Start with the [[chroma#first-run|paused arena]]. Take note of the frame number **FR** below the game. Click the right-hand **MAKE** above the tabs, choose **PAL**, then switch to **HACK** and select **CODE**. Leave the sample buffer alone. Click **LAB**, then **MAKE** above the tabs again. You should arrive back at **PAL**. Check **FR**. You visited three work areas on one machine. {#decks}

Try a second trip. With **MAKE** visible, press the toolbar **MAKE** beside **L0**. You're back in **LAB**. Press it once more. That button toggles between making and inspecting. If you've lost the right pane altogether, it can also bring back the **DEBUG** layout. When you want a specific deck, use the row immediately above the tabs.

There are three choices here that are easy to confuse.

- **LAB** looks at the Game Boy. Use **OAM** to ask which sprites are on screen or **Memory** to see the bytes the game has written.
- **MAKE** works on a drawing, map, palette, sound or other asset. Some of these tools can change the machine as you edit.
- **HACK** gives you a text editor and tools for working with code and patches. Seeing a program run on the left tells you nothing about whether the text on the right built it. Look at the initial buffer after opening Slime Arena. The game has four enemies. The buffer offers a few example definitions.

**The useful test is what stays put.** The game, its selected object and the step button survive the deck change. A partially edited buffer can survive it too. Switching tools is cheap because the three groups of tools already exist. Studio makes one visible at a time.

## Under the hood

### From a name to an object {#launch}

Start in {file:generix/lisp/palette.lisp|palette.lisp} with {sym:native-launch-item}. Meta-Run needs a label, an object to attach to the row and a function to call if you choose it. A registered application supplies the title “CHROMA Studio” and a constructor. Its stable Lisp name is `gbc-studio`. The launcher uses the name to find {cmd:open-gbc-studio}. The command {cmd:open-chroma} forwards to it too. You can change the title without making someone's saved shortcut point at a missing command.

Open {file:generix/apps/gbc-studio/studio-ui.lisp|studio-ui.lisp} **at the bottom**. The registration is short enough to read whole.

```lisp
(define-application gbc-studio (:title "CHROMA Studio" :default-activity :dev)
  "Create, play and debug Game Boy Color games in CHROMA Studio."
  (make-instance 'gbc-studio-app))
```

The form installs the recipe. Running the command in a desktop session calls {sym:launch-application} in {file:generix/lisp/windows.lisp|windows.lisp}. That looks up the descriptor, calls its constructor and wraps the result in a native Lisp window. The opener adds the window to the session and requests focus. In the usual launch path it lands in your current activity. When there is no desktop session, the opener can hand back the app object alone.

That last detail lets us study a window without a display server. A native window takes care of matters such as size, focus and sending pointer events to an app. The app owns the controls and decides what those events mean. A third object, the machine, can outlive a window. We'll try it.

### Read the constructor like a floor plan

Search for `(defmethod initialize-instance :after ((app gbc-studio-app)`. Common Lisp runs this method after the ordinary slot initialization that `make-instance` performs. The method can therefore use a machine supplied by its caller. When none was supplied it makes one, prepares a rewind buffer and looks for the CHROMA patch ledger constructor.

The big `let*` in this method builds children before their parents. Here is a shortened view of the result. The names with leading colons are actual widget IDs. There are more widgets between these levels.

```text
gbc-studio-app
  root
    toolbar                   OPEN, RUN, +1F, STEP, RST, …
    ROM picker                normally hidden
    :main-split
      :left-pane
        :screen               draws the machine's display
        :selection-chip       holds the object you picked
        :selection-bar        offers actions for that object
        :cpu-strip-1, :cpu-strip-2
      right pane
        :deck-bar             LAB, MAKE, HACK
        :inspector-tabs       LAB has nine tabs, including LINK
        :maker-tabs           MAKE has seven tabs
          :tab-make-pal
            :make-pal-view    the editor
            :pal-commit-bar   actions on the editor's changes
        :hack-tabs            HACK has four tabs
          … :hack-code-view
```

The helper `reg` gives a node two ways to be found. Its parent can walk to it while laying out the tree. A callback can ask the app for a widget by ID via {sym:ui-widget}. Drag the divider or put the editor in a different container and the callback can still find `:make-pal-view`. {#controls}

Now find `:btn-deck-make`. Its callback is a closure. The `app` in the body refers to the instance under construction. Ten windows could use this line of source and each button would have its own target.

```lisp
(btn :btn-deck-make "MAKE"
     (lambda () (gbc-studio-select-deck app :make)))
```

The toolbar button has the older ID `:btn-editors`. Its callback ensures debug mode and chooses `:lab` or `:make` by looking at the current deck. Both reach {sym:gbc-studio-select-deck}. That function changes the app slot, flips the visibility of the three tab views in debug mode and invalidates the layout. Each tab view keeps its own selection. The more specific {sym:gbc-studio-select-make-tab} maps a name such as `:pal` to a position and reveals the deck if necessary.

### Build it twice {#experiment}

In a source checkout, run this from the Handbook directory with SBCL, Generix in `../generix` and cl-side2 in `../cl-side2`. For other locations set `GENERIX_DIR` and `CL_SIDE2_DIR`. The script creates an isolated Lisp image and supplies a mock machine. It never connects to a running desktop.

```sh
sbcl --script examples/window-tour.lisp
```

Before looking at the result, make a prediction. We will load the debugger, create an app, then load CHROMA and create another app on the same machine. Which app will have a palette editor? Does it matter whether we opened the **MAKE** deck yet?

Here is the heart of the experiment. The example defines `g` as a local nickname for `generix.gbc-studio` and `ui` for `generix.ui`. Run the file in a fresh process. A desktop with CHROMA already loaded has missed the first step.

```lisp
(let* ((machine (g:make-gbc-machine :backend :mock))
       (first (make-instance 'g:gbc-studio-app :machine machine)))
  (asdf:load-system "generix/chroma")
  (let ((second (make-instance 'g:gbc-studio-app :machine machine)))
    (list (ui:ui-widget first :make-pal-view)
          (ui:ui-widget second :make-pal-view))))
```

The first result is `NIL`. The second is a palette editor. The complete script also checks the tab containers, changes decks and closes both apps. Here is the difference between the two object trees.

```text
Widget             First, before load   First, after load   Second
:screen            UI-GBC-SCREEN        UI-GBC-SCREEN       UI-GBC-SCREEN
:maker-tabs        UI-TAB-VIEW          UI-TAB-VIEW         UI-TAB-VIEW
:make-pal-view     absent               absent              UI-CHROMA-PALETTE-EDITOR
:pal-commit-bar    absent               absent              UI-CHROMA-COMMIT-BAR
:hack-code-view    absent               absent              UI-CHROMA-CODE-EDITOR
```

Find the local function `chroma-tab` in the constructor. It asks for a class by name, using `%chroma-sym` and `find-class`. If the class exists it constructs and registers the editor. Otherwise it inserts a label explaining which system is missing. Loading the class later doesn't re-run that decision. A change to a method on an existing editor can affect the next call. A change to this constructor needs a new tree. **When asking whether something can reload live, find the moment when the running object captured the old answer.**

## System design

### How can the debugger run without the compiler? {#backend}

The load order in {file:generix/generix.asd} explains our experiment. The system `generix/gbc-studio` depends on the base desktop code and agent support. It defines the machine interface, backends, screen, debugger and automation server. The system `generix/chroma` depends on that debugger. It adds the language, linker, game definitions, editor classes and handlers. The normal Generix desktop loads both. A debugger-only process can load a binary cartridge with no CHROMA compiler at all.

There is a separate choice in {sym:make-gbc-machine}. With `:auto` it picks SameBoy when the backend is available and otherwise falls back to the mock. With `:sameboy` an unavailable backend is an error. The choice of machine is independent of the presence of editors. You can have a fully populated **MAKE** deck attached to a mock. You can also have a real CPU running with no **MAKE** editors. The tests in this book use both arrangements.

### Who closes a shared machine?

Look at the end of `examples/window-tour.lisp`. Each constructor pushes its app onto `*gbc-studios*` and makes that app the current one. Closing the second app removes it from the list. The first app still names the machine, so the close method leaves the machine open. Closing the first one releases the machine in this experiment.

Read `%machine-retained-externally-p` before trusting the slot called `owns-machine-p`. The close path actually looks for another open Studio or a running MCP server using the same machine. It can stop audio and pause the machine even when another consumer retains it. Holding a Lisp reference in your own tool doesn't put the tool on that list. This distinction matters if you plan to embed a viewer in another application.

### Where would you add a tool?

Suppose you want a list of the four enemies. A new **LAB** tab can follow the existing OAM table. You'd have to align its keyword, title, child, selection behavior and refresh work. Look for the eight children of `:inspector-tabs` before estimating the change. There is no call to register a new ninth tab in that constructor. For a first experiment, [[studio-extension|build a Workbench drawer]] that reads the four rows on demand. Once you know what you want it to show, decide whether it needs to be in the window, available to an agent or both.

## See also

- [[studio-frame|Follow one key through the frame loop]] to see why the widgets need a refresh after the machine changes.
- [[studio-design|Open two different games]] to find a piece of state that the constructor doesn't keep per app.
