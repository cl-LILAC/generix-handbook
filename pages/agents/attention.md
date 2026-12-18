---
id: attention
title: "Who answered the question?"
label: "Attention"
precis: "Follow one approval through a lost connection. Find out what a resolved item can prove."
type: task
reader: both
status: draft
part: agents
order: 62
covers:
  - mcp:sys_notify
  - cmd:notify-user
  - cmd:open-agentic-desk
  - cmd:approve-attention-item
  - cmd:deny-attention-item
  - presentation:agent-attention-item
  - presentation:side2-prompt
  - presentation:side2-hook
  - sym:list-pending-attention
  - sym:side2-flush-attention
  - sym:agentic-poll
  - sym:sync-side2-agents
  - sym:side2-open-prompts
  - sym:side2-prompt-open-p
  - sym:mirror-side2-prompt
  - sym:resolve-attention-item
  - sym:enqueue-attention-item
  - sym:list-side2-hooks
  - file:generix/apps/agentic/agentic.lisp
  - file:generix/apps/side2/side2-cl-backend.lisp
  - file:generix/lisp/notifications.lisp
verified: "2026-12-18 generix@cc259c1"
---

# Who answered the question?

Lamp is checking a picture. A notification asks “Replace the reference image?” While you compare the old picture with the new one, the terminal connection drops. The question vanishes. Later you find a resolved record. Who chose **Replace**?

**It’s possible nobody chose anything.** You can reproduce that sequence without sending a single answer. First learn where to look while the question is still on screen.

## Find the decision {#decision}

Use this example on paper. Opening Mission Control on a configured machine can connect to real hosts.

1. Look at the source of the notification. An MCP client can send exactly those words through {mcp:sys_notify} on the [[agent-tools#route|system endpoint]]. It gets a notification ID and the toast reads **GENERIX MCP**. The desktop command {cmd:notify-user} uses **GENERIX** and supplies the body **Click to dismiss**. Neither call creates a question or gives its sender a reply channel.
2. A **SIDE2** notification can come from a structured prompt. Click the body of that notification to open Mission Control and check **Prompts**. Read the [[side2#approvals|endpoint, agent and options]] there. Opening the window doesn't select a particular question. Two agents can have the same name. Even the session number can match across hosts.
3. With a missing card, check the [[fleet#status|owning endpoint]] first. Wait for it to reconnect and sync. Recheck the question and the program’s own record of the operation. If you need to know whether the picture changed, compare the reference file with the version you started from. Leave an uncertain request alone until you know what already happened.

The little **x** on a toast closes the notification. **Dismiss question** on the SIDE2 card requests cancellation. Typing `y` in a terminal hands a character to whichever program currently has the input. That can be a shell waiting for its next command.

### Count the right things {#count}

On a desktop with the optional **Agents** attention badge, even **Agents 1** and an empty **Prompts** list can both be right. The badge counts pending items, including completed work awaiting acknowledgement. Clicking it follows the same route as the compatibility command {cmd:open-agentic-desk}. Both open Mission Control. The former Agent Desk's queue tab is gone.

In the Listener you can check the local queue without displaying the text of anyone's question. Evaluate this once before and once after a change you expected to clear it.

```lisp
(mapcar #'generix.agentic:attention-item-kind (generix.agentic:list-pending-attention))
```

Read the kinds oldest first. A lone `(:completed)` accounts for a count of one. For `(:question)`, look for the payload in the next exercise. A bus roster row saying **waiting** is yet another observation. [[agent-bus#roster|Registration]] alone never puts anything in this queue.

## Under the hood

### Make the question disappear {#drop}

Two parts of Generix see the new prompt. {sym:side2-flush-attention} can post a short notification. In {file:generix/lisp/notifications.lisp}, follow the two click handlers. Only the body runs the supplied action. A burst of four newer toasts can push this one out of the stack without either click.

Separately, {sym:agentic-poll} checks the SIDE2 model generation. With the bridge enabled, a change triggers {sym:sync-side2-agents}. This is how a {presentation:side2-prompt} can become the payload of an {presentation:agent-attention-item}. The local mirror requests no additional toast.

Trace the experiment in `check-mirror` in the Handbook’s `tests/attention.lisp`. It uses an endpoint object with no transport. The model starts connected, with question 7 in session 41. Two options read **Replace** and **Keep**.

1. Synchronise. {sym:side2-open-prompts} visits live daemons. {sym:side2-prompt-open-p} includes both `:open` and `:answering`. {sym:mirror-side2-prompt} adds a local `:question` with an action for each option. The first action, `:option-1`, captures index zero.
2. Try that action in the fixture. The send function finds no client. The action raises an error, the resolver returns a reason and the local question stays pending. Next resolve the **local item** with its default `:dismiss`. The count drops. The prompt itself remains open. Synchronising again creates a fresh item for it.
3. Change only the endpoint state to `:disconnected` and synchronise. The prompt falls out of the live set. The synchroniser retires its pending mirror with `:no-longer-listed`. Look at the original prompt object. Its status is still `:open`.

To check the retained history in a private Listener, ask for the ID and resolution of each question. This reads local records, newest items first. A fresh mirror gets a new local ID. There is room for only 32 resolved items by default.

```lisp
(loop for item in (generix.agentic:list-attention-items)
      when (eq :question (generix.agentic:attention-item-kind item))
        collect (list (generix.agentic:attention-item-id item)
                      (generix.agentic:attention-item-resolution item)))
```

The fixture gives `((2 :no-longer-listed) (1 :dismiss))` with a fresh ID counter. Both rows concern question 7. Earlier builds called the second item's resolution `:answered-elsewhere`. The same experiment produced that label without an answer. If you inspect history from an older session, read it as “the mirror lost track of this prompt”.

Why can a real disconnect produce the same resolution? The disconnect handler in {file:generix/apps/side2/side2-cl-backend.lisp} updates the endpoint state and bumps the model generation. The desktop has to observe the absence during a sync. A connection that returns before the next poll can give a different result.

### Read an item before acting {#actions}

For a private session, inspect the first result of {sym:list-pending-attention} if one exists. The Inspector can display a summary and part of the payload. **Payload** leads to the original object when available.

```lisp
(first (generix.agentic:list-pending-attention))
```

An approval with the usual actions offers **APPROVE** and **DENY**. {cmd:approve-attention-item} and {cmd:deny-attention-item} ask {sym:resolve-attention-item} to run the corresponding function. For a mirrored question follow **Payload** to the prompt and read its options. The attention Inspector only builds those two decision buttons for matching action keys. A choice called “Approve” can still be `:option-1`.

## System design

### What should a button promise? {#contract}

Read `default-actions` in {file:generix/apps/agentic/agentic.lisp}. For a local approval, {sym:enqueue-attention-item} fills in missing approval and denial actions with functions that return `NIL`. The resolver records the choice after a normal return. This makes a useful local decision log. It also explains a subtle failure in a custom sender.

Imagine your callback returns two values, `NIL` and `"Offline"`. Predict the queue count. The resolver discards those values and marks the item resolved. The SIDE2 mirror handles an immediate refusal by signalling an error instead. A later rejection is harder. The sender can return success while a question is still `:answering`. The backend can put it back into `:open` on a later error. Keep the remote question and its eventual reply available to anyone who needs proof.

If you added your own alert and it stopped appearing, check {sym:list-side2-hooks} with `:on-prompt-open`. For each {presentation:side2-hook}, compare `side2-hook-runs` with `side2-hook-tripped-p` and `side2-hook-last-error`. The run count advances before the guarded call. After a fault the old definition or a no-op can be running. Repair and re-register the function under the same name. These hooks run on the compositor thread, so keep slow delivery out of them.

If you extend this history, keep the local resolution and record a confirmed remote answer separately. Include the daemon, epoch, question ID and confirmed choice. Now you can explain to Lamp which picture to keep.
