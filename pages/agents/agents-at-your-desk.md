---
id: agents-at-your-desk
title: "What will the agent see?"
label: "Agents at your desk"
precis: "Stage a failed test, inspect its packet and send it to a local stand-in."
type: task
reader: both
status: draft
part: agents
order: 60
covers:
  - sym:agent-window
  - key:open-listener
  - app:presentation-listener
  - cmd:stage-for-agent
  - cmd:present-to-agent
  - cmd:jump-to-agent
  - cmd:open-agent-desk
  - cmd:accept-hunk
  - cmd:reject-hunk
  - sym:serialize-for-agent
  - file:generix/apps/agentic/agentic.lisp
  - file:generix/apps/side2/side2-client.lisp
  - file:generix/apps/side2/side2-cl-backend.lisp
  - file:generix/apps/side2/side2-ui.lisp
  - file:generix/apps/image-studio/screenshot-studio.lisp
  - file:generix/lisp/session.lisp
  - presentation:agent-context-packet
  - presentation:agent-target
  - presentation:agent-dispatch-record
  - presentation:side2-buffer
  - presentation:side2-proposal
  - presentation:side2-hunk
  - presentation:side2-diagnostic
  - presentation:side2-annotation
  - presentation:sandbox-check
  - cmd:send-to-side2-agent
  - cmd:open-side2-buffer
  - presentation:worker-result
  - file:generix/lisp/worker.lisp
verified: "2026-12-18 generix@83b63cc"
---

# What will the agent see?

A test called Lamp expected two lights and found one. You have its result in Lisp. You want a second opinion on the count. The question is small enough that you can follow every character from a button on the desktop to the agent's input.

## Pack the result {#packet}

Open the {app:presentation-listener} with {key:open-listener}. Each example here is one expression for the input beside `CL-USER>`. This is the live desktop. Use the invented values below. The first expression creates a **packet** ({presentation:agent-context-packet}), a description Generix can send.

```lisp
(generix.agentic:serialize-for-agent (list :test "Lamp" :expected 2 :actual 1 :api-token "dummy"))
```

Look for a button labelled **PLIST packet**. Hold Super and right-click it to inspect the Markdown. Expect the three useful fields and `[redacted]` beside the fourth. Try replacing `:api-token` with `:note`. Now the same value is visible. Go back to the original button for the rest of the exercise.

Check whether anything is already staged.

```lisp
(nth-value 1 (generix.agentic:staged-agent-object))
```

If you see `T`, leave that object alone. You can use the button to splice an object into an empty input and press Return to get the packet back. Skip to the receipt exercise with that number. Otherwise type `(generix.agentic:stage-for-agent` and a space. Middle-click the original packet button. Add the final closing parenthesis at the end. The Listener splices in a lookup for the object. Submit when the line looks like this, allowing for a different number.

```lisp
(generix.agentic:stage-for-agent (%obj 1))
```

Repeat the presence check for `T`. Use your own number to test the stronger claim.

```lisp
(eq (%obj 1) (generix.agentic:staged-agent-object))
```

Expect `T` again. The stage holds the same packet. It has one slot shared across the desktop. Clear it now if you filled it.

```lisp
(generix.agentic:unstage-agent-object)
```

The button still works. Its Listener keeps a separate object table. Splice again if the number expires. Typing the printed label into a terminal would send only letters.

## Under the hood

### A recipient you can inspect {#receipt}

Predict what will happen if you send the packet after emptying the stage. In the same Listener enter this expression with your packet number. The explicit target here is a new {presentation:agent-target}. Its entire transport is the little function in the middle. This adds a local history entry. It uses no provider, terminal or network.

```lisp
(let ((lamp (make-instance 'generix.agentic:agent-target :id :lamp :name "Lamp bench" :harness :local :transport-fn (lambda (target record) (declare (ignore target record)) (values t "Mock accepted"))))) (generix.agentic:present-to-agent (%obj 1) :target lamp :prompt "Explain the mismatch." :notify nil))
```

Keep the explicit target. Omitting it can send the packet to a **real agent**. Super-right-click the returned dispatch button to inspect the {presentation:agent-dispatch-record}. Look for **Mock accepted** and **Message sent**. The question precedes the packet, separated by a blank line. A delivery can succeed without a reply. The mock returned true.

If the button still says pending, inspect the record again after a desktop poll. To find it later evaluate `(generix.agentic:list-dispatch-history)`. Look for Lamp bench. The newest record comes first. The default history limit is 64. Turning off the notification leaves the record in history.

### What gets frozen?

In {file:generix/apps/agentic/agentic.lisp}, {cmd:stage-for-agent} stores a reference. {cmd:present-to-agent} takes its own argument. The caller has to pass the staged value explicitly to use it. Even {cmd:open-agent-desk} is now a route to [[side2|Mission Control]]. There's no separate stage editor behind that command.

Try this in the Listener. Change the test result **after** making the packet and ask for both versions.

```lisp
(let* ((x (list :actual 1)) (p (generix.agentic:serialize-for-agent x))) (setf (getf x :actual) 2) (list (generix.agentic:packet-markdown p) (generix.agentic:agent-context-summary x)))
```

The first string still reports 1. The second reports 2. {sym:serialize-for-agent} dispatches on the object's class. Its around method finalises the result and returns an existing packet unchanged. Staging the raw result leaves the reading until later. Staging the finished packet keeps the prepared text even if a later call requests a different detail level.

The initial Markdown budgets for brief, standard and full are 600, 2400 and 9600 characters. A separate prompt can add up to 4000. Check the text yourself. The key filter in `guarded-value` can't infer the meaning of free text. A packet also retains its original object through `packet-object`. A trusted Lisp transport receiving the whole record can read that object. Redaction protects specific rendered fields.

## System design

### Who gets the message? {#target}

Read `(mapcar #'generix.agentic:agent-target-id (generix.agentic:list-agent-targets))` in the Listener. An empty list is fine. The exercise created a private recipient without registering it. Inspect `(generix.agentic:active-agent-target)` to see the implicit destination. A dynamic selection can override the desktop default. Otherwise an explicit preference wins, followed by recent use and then registration order. Even a transport refusal can update the last-used time.

The SIDE2 bridge mirrors non-exited agents as the model changes. An ID like `side2:7:41` uses Generix's daemon ID and the terminal's session number. Check both against the [[fleet#identity|owning host]]. In {file:generix/apps/side2/side2-cl-backend.lisp}, `%cl-ensure-daemon` can derive a fallback ID. Recheck after reconnecting. {cmd:jump-to-agent} on a mirrored target opens Mission Control. Verify the selected session there.

Try to choose between two entries that both say `codex #41`. `find-agent-target` rejects the ambiguous name and returns a reason as its second value. Pass the verified ID string directly as `:target` to `present-to-agent`. If its target disappeared, the dispatch fails. Avoid chaining `:target (find-agent-target ...)`. A failed lookup gives you `nil` and that means “use my active target”. The exercise in `tests/agent-desk.lisp` uses two private agents so a wrong choice can't type into a live terminal.

A custom target can have a jump function or a window of its own. {sym:agent-window} treats a string as a case-insensitive substring of the title or application ID. The **first** match wins. That is a different search from choosing an agent by name. With a concrete window, the registry keeps its surface ID and declines to follow an entry that has since been reused. If an older image had a stored window without that identity, reassign the verified window. A jump command returning a target object doesn't establish where keyboard input went. Check [[session-focus#failure|the focused window]].

Follow `deliver` to the transport to decide what a receipt means.

- An inbox transport writes a file. Someone still has to read it.
- A harness transport starts a fresh command with the message on standard input. It can consume quota. The worker reports the exit result through `complete-dispatch`.
- A SIDE2 transport queues a paste. It waits for the acknowledgement before marking delivery. Inspect the actual input before submitting. No separate Enter is added, but the message itself contains newlines. Make sure the receiving program is an agent ready for a multiline paste.

Check the original terminal after a [[cl-side2#drop|lost acknowledgement]]. A failed dispatch alone doesn't prove that the input is empty.

### Reviewing a buffer on an older daemon {#review}

The Rust daemon has no built-in editor. Open the file in Workbench Editor and use [[agent-tools|the Workbench tools]] for its unsaved text. The rest of this example requires a desktop daemon with [[cl-side2#welcome|buffer review]] enabled.

First locate the file. {cmd:open-side2-buffer} takes an endpoint and a path. It asks that daemon to open a review buffer. If two machines have a checkout at the same path, check the endpoint before you compare any lines.

Imagine a {presentation:side2-buffer} with a {presentation:side2-proposal} containing two changes. Each change has its own {presentation:side2-hunk}. Select the first in Mission Control's **Reviewer**, then imagine following a note on the second. Which change would **ACCEPT HUNK** apply?

Look at the two tables in {file:generix/apps/side2/side2-ui.lisp}. **Diagnostics and notes** shows a line and column for a {presentation:side2-diagnostic} and a line marked **note** for a {presentation:side2-annotation}. Clicking either asks `reveal-review-object` to scroll. **Pending hunk** sets the selection that `review-act` uses. The first hunk can still be selected. Check that selection and read the old and new lines before acting.

The Inspector's byte range is another way to check the target. On paper, start a UTF-8 file with `λ=1`. To replace the digit, start at byte 3 and stop before byte 4. The lambda takes two bytes. Follow `side2-hunk-preview` in {file:generix/apps/side2/side2-client.lisp} to see how the range becomes a preview.

{cmd:accept-hunk} asks side2d to apply one change and leaves the buffer modified. {cmd:reject-hunk} rejects one hunk. **TEST IN SANDBOX** compiles a patched file in a worker. Only try this with trusted code. A passing {presentation:sandbox-check} in Generix mode can enable a further step. **ACCEPT & RELOAD** requests acceptance first, then checks the resulting buffer against the tested text before evaluating changed forms in your running desktop. A mismatch can leave you with an accepted edit and a skipped reload. Saving to disk is separate.

Why keep a separate check object? Compare the ordinary {presentation:worker-result} from a Lisp evaluation. In {file:generix/lisp/worker.lisp} its printed label includes the worker name, value text and elapsed time. Two results can have identical labels and opposite `worker-eval-result-ok-p` flags. Even a successful evaluation still needs to be tied to the exact edit you plan to reload.

To ask about a hunk first, click **TO** to cycle running agents with a harness across hosts. Read the whole address. In `@right  codex #41  [302]`, right is the endpoint, 41 is the session and 302 is the daemon ID. When **TO** says **unavailable**, choose again. On older builds showing only a harness and session number, leave the comment unsent if you can't verify the destination.

**SEND TO AGENT** invokes {cmd:send-to-side2-agent}. Check what could leave the host. `hunk-message` includes the path, hunk name and comment. It can include up to 40 lines from each side of the preview and a sandbox summary with up to six details. It cuts the whole message at 8000 characters. The comment remains in the field even when the UI reports **Queued**. Check the target terminal before pressing Enter or sending a second copy. The dispatch history from the Lamp experiment can't tell you what happened here.

Now suppose you want the agent to see the failed test **on screen**. The image method in {file:generix/apps/image-studio/screenshot-studio.lisp} describes dimensions, format and available provenance. An agent that can take its own screenshot has a much broader view. [[agent-tools|Follow that request in the other direction.]]
