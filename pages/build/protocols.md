---
id: protocols
title: "Can this player seek?"
label: "Protocols"
precis: "Build a deck that passes a protocol check and still fails to seek. Then repair it."
type: task
reader: both
status: draft
part: hacking
order: 40
covers:
  - protocol:audio-deck-protocol
  - presentation:audio-source
  - presentation:audio-track
  - sym:define-protocol
  - sym:protocol-compliance-report
  - sym:deck-poll-state
  - sym:deck-seek
  - sym:request-deck
  - file:generix/lisp/protocol.lisp
  - file:generix/apps/lispamp/protocol.lisp
  - file:generix/apps/lispamp/backends.lisp
  - file:generix/apps/lispamp/lispamp.lisp
  - file:generix/apps/lispamp/faceplate.lisp
requires: []
verified: "2026-12-22 generix@d8c12ad"
---

# Can this player seek?

A friend has written a new player for LispAmp. The title displays correctly. The clock says **02:47**. You drag the slider back to the halfway mark and the clock stays put. Your friend says the player passed every operation in the audio deck protocol. Can you both be right?

## Set a target {#target}

Start a fresh [[architecture#practice|practice desktop]]. Use its Listener for each one-line expression in this chapter. The experiment adds a class and two methods to that Lisp image. Closing the practice desktop at the end discards them.

Open the [[lispamp#demo|silent demonstration]] by entering this line and clicking **Eval**. Leave other players closed. Even a demo can receive your media keys.

```lisp
(generix.lispamp:open-lispamp :backend (make-instance 'generix.lispamp:mock-audio-deck-backend :playing-p nil))
```

1. Check for **Demo / LispAmp**, **PAUSED** and a duration of **04:00**. Keep the large clock showing elapsed time. If it's negative, click the digits once.
2. Click halfway along the long slider. Expect about **02:00**. Click a quarter of the way along. Expect about **01:00**. The title should stay the same.
3. Leave the player paused. Watch for a few seconds. A handle that follows your finger for as long as you drag can hide a player that ignores every request. Does the clock keep your new position after you let go?

Close the demo. You now have a test another player could repeat without knowing how the demo works. For a four-minute track the requests are for 120 and 60 seconds from the beginning. Treating the second number as a relative jump would put you at **03:00**.

## Ask the desktop what it knows {#report}

A protocol names the operations a caller can ask for and describes the agreement about their use. LispAmp's {protocol:audio-deck-protocol} says that seeking uses absolute seconds. Ask Generix to check the demonstration class.

```lisp
(multiple-value-list (generix.protocol:protocol-compliance-report 'generix.lispamp:audio-deck-protocol 'generix.lispamp:mock-audio-deck-backend))
```

Read the full answer beside **=>** at the bottom of the Listener. Expect `(T NIL)`. You may also see a single **NIL** button in the history. When the Listener can present individual items in a list, it shows those buttons in place of the printed list. Here only the second item gets a button.

The first value means the checker found a method for every operation by its matching rule. The second is the list of missing operations, empty here. The checker needed only two names. You closed the window and it still worked. It never played a track or moved a slider.

## Under the hood

### Make a deck with one missing operation {#missing}

Give your practice class the same parent as the demo. Leave this deck disconnected from LispAmp's window. We'll test it from the Listener.

```lisp
(defclass practice-deck (generix.lispamp:audio-source) () (:default-initargs :name "CLOCK"))
```

```lisp
(multiple-value-list (generix.protocol:protocol-compliance-report 'generix.lispamp:audio-deck-protocol 'practice-deck))
```

Check **=>** again. Expect `(NIL (GENERIX.LISPAMP:DECK-POLL-STATE))`. The same **NIL** button now goes with a failed check. You wrote zero methods and got credit for fourteen. Open {file:generix/apps/lispamp/protocol.lisp} and count the fifteen `:generic` clauses. Each names a Common Lisp generic function. The arguments to a call determine which methods get to run. In {file:generix/apps/lispamp/backends.lisp}, look for the methods whose first argument is specialized on `audio-source`. These apply to instances of its subclasses too.

Supply the missing operation. A poll will return a four-minute track, creating it once per deck. Keeping the same object lets a later poll observe a position change.

```lisp
(defmethod generix.lispamp:deck-poll-state ((d practice-deck)) (or (generix.lispamp:deck-track d) (setf (generix.lispamp:deck-track d) (generix.lispamp:make-audio-track :title "Practice" :duration-sec 240))))
```

Repeat the report for `practice-deck`. It now gives the same `(T NIL)` as the demo. Try presenting your deck as well.

```lisp
(multiple-value-list (generix.protocol:present-object (make-instance 'practice-deck)))
```

Expect the presentation type {presentation:audio-source} and the label `"CLOCK"`. That method was inherited too. A [[presentations#applicable|command search]] can use this type to offer actions. That search asks which commands accept this kind of object. It can succeed even if none of the transport controls work.

### Find the missing link {#dispatch}

Follow {sym:deck-seek} in the backends file. Its inherited method normalizes the time and calls another generic function, `send-control`, with the deck, the keyword `:seek` and the number of seconds. Check the two calls without running either.

```lisp
(let ((d (make-instance 'practice-deck))) (list (length (compute-applicable-methods #'generix.lispamp:deck-seek (list d 120))) (length (compute-applicable-methods #'generix.lispamp::send-control (list d :seek 120)))))
```

Expect `(1 0)`. The first call has a method. The call inside it has none. The double colon accesses a private implementation detail of LispAmp. Search the fifteen clauses for `send-control` and you'll see why the report could say `T`.

Try the call. Catch the error and print its message so the exercise can continue.

```lisp
(handler-case (generix.lispamp:deck-seek (make-instance 'practice-deck) 120) (error (c) (princ-to-string c)))
```

Look for **no applicable method** and `SEND-CONTROL`. The name in the error is a clue. Lisp got far enough to enter the inherited seek method.

### Repair one behavior {#repair}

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

## System design

### What did the checker prove? {#limits}

Read {sym:define-protocol} and {sym:protocol-compliance-report} together in {file:generix/lisp/protocol.lisp}. The macro emits generic functions and records operation names, argument lists and documentation. Lisp checks that a method has a compatible argument list when you define it. The report walks the recorded operations and asks SBCL for each function's methods. It accepts a method if its first specializer is a class that includes the class under test.

That rule explains several surprises. An inherited method on a broad parent counts. A method specialized on one particular object using `eql` cannot by itself satisfy the class check. The checker ignores method qualifiers and later arguments. For example, `deck-jump` has a method accepting an audio source and a track of type {presentation:audio-track}. Passing the printed track title as the second argument would fail dispatch even for the demo.

The adapter for [[lispamp#player|MPRIS players]] shows another limit. The `mpris-cockpit-backend` class passes the report. Its `deck-toggle-like` method returns `NIL`. In {file:generix/apps/lispamp/faceplate.lisp}, `sync-face` hides the heart on that class. Even two instances of the same class can differ. A browser can report `CanSeek` as false for a live stream and true for a recording. The slider follows the current report. A report on the whole class cannot tell you what a connected player can do right now.

### What does the common interface buy us? {#boundary}

Follow the slider through `build-face`. It converts a value from 0 through 1000 into seconds by multiplying the fraction by the current track duration. In {file:generix/apps/lispamp/lispamp.lisp}, {sym:request-deck} runs the demonstration directly. For a busy real player it discards older unsent seeks before queueing the new one, so releasing the slider needn't trigger a replay of the entire drag.

For a [[lispamp#firefox|Firefox player]] discovered through `busctl`, look for `SetPosition` in {file:generix/apps/lispamp/backends.lisp}. The adapter multiplies seconds by one million and sends that integer with the current track's object path. If the player omitted the path, the adapter skips the request. The method still exists in both cases.

Both routes reach `run-operation`. It calls the seek operation and then {sym:deck-poll-state}. That last poll is why the exercise checked the position returned by a fresh poll each time. A method can return success while the next reading still shows the old position.

Use the report when adding an operation to catch classes with no matching method. Use the same sequence of requests on every new player to check units and state. If both pass but the clock jumps back after a drag, record the requested seconds and the result of the next poll before changing the slider. That pair tells you which side of the interface to investigate first.
