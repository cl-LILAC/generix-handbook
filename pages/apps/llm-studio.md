---
id: llm-studio
title: "Ask twice without losing the first answer"
label: "LLM Studio"
precis: "Compare two branches, inspect the outgoing history and see what Stop can leave behind."
type: task
reader: both
status: draft
part: apps
order: 80
covers:
  - presentation:llm-code-block
  - presentation:llm-message
  - presentation:llm-conversation
  - presentation:llm-endpoint
  - protocol:llm-backend-protocol
  - app:llm-chat
  - cmd:open-llm-chat
  - sym:llm-app-select-conversation
  - sym:llm-app-send-prompt
  - sym:llm-app-cancel-stream
  - sym:fork-conversation
  - sym:llm-eval-code-block-in-sandbox
  - sym:llm-illustrate-turn
  - sym:parse-openai-sse-line
  - file:generix/apps/llm-chat/llm-chat.lisp
  - file:generix/apps/llm-chat/backends.lisp
  - file:generix/apps/llm-chat/state.lisp
requires: []
verified: "2026-12-18 generix@83b63cc"
---

# Ask twice without losing the first answer

> **Deprecated:** {app:llm-chat} has been superseded by [[model-lab|Model Lab]] in the **Applications** menu. It remains reachable via {key:open-meta-run} (`>open-llm-chat`) for existing saved conversations.

You have a design question. A browser desk can keep old rows after the connection fails. Should you dim them or put an age beside each one? Ask for two designs, then explore each with a different follow-up. A fork gives you a shared starting point and two independent transcripts.

The window can probe a configured service and show saved conversations as soon as it opens. Proceed with the window exercise only on a setup where the configured destinations are appropriate. To work offline, [[llm-studio#wire|inspect an invented chat]] in the Listener instead.

## Check the destination {#host}

Open {key:open-meta-run} and enter `>open-llm-chat`. You may return to an existing {app:llm-chat} window. Wait for any current response to finish. Preserve any unsent draft before starting.

- **Host** selects the {presentation:llm-endpoint} that will receive the conversation. Even cycling through choices can probe each endpoint. Check the configuration behind an unfamiliar name before using it. The word “local” in the input hint tells you nothing about where a request goes.
- **Model** cycles through choices for the current host. **Refresh** asks for a new model list and telemetry. Wait for the reply and check the model again.
- **Preset** can change the system prompt, temperature and output length limit. Changing it in an existing chat changes the instructions for the next request, with the earlier conversation still in context.

Click **New Chat**. Check **ATTACHMENTS** for **None** and read the composer. Both can retain unsent material from the last chat. Use **Clear** beside attachments to remove pending ones. Clear the text separately. Opening a saved chat can restore its model and preset while leaving the current host active. Recheck **Host** before sending anything from history.

## Branch at a decision {#branch}

1. In a clean chat with a suitable host, enter `A browser can show stale rows. Give two short designs, one using dimming and one using timestamps.` Click **Send**. Return also sends from the composer. Watch for **Streaming** followed by **Done**. The first line of your prompt supplies up to 44 characters of the sidebar title. Avoid secrets even in the first few words.
2. Click **Fork** beside **CONVERSATIONS**. Look for the branch indicator and **Branched conversation**. The sidebar button copies the whole conversation. The **Fork** on a particular turn copies the history through that message, including it.
3. In the branch send `How would the dimming design distinguish stale from disabled?` Wait for completion. Select the original in the sidebar. The dimming follow-up should be absent. Check the destination again and ask `How would the timestamp design handle a clock adjustment?`
4. Compare the first answer and the two continuations. Use the main **Inspect** on each {presentation:llm-conversation}. Match **Branched From** on the fork to **ID** on the original. Then use **Inspect** on a reply. The {presentation:llm-message} carries its own role, model and endpoint. Check those fields when the host has changed since that turn. If you want to remove the exercise, identify each test chat before using **Del**. Deletion acts immediately on the active chat, and selection can advance to a different conversation. Deleting one branch leaves the other intact.

The store normally lives under `~/.local/share/generix/chats/`. Each chat has a file and the sidebar uses an index. **Clip Notes** creates a separate copy. **Present to Agent** hands off context. **Speak** can send text to a speech service. Deleting a local conversation cannot recall any of those copies or requests.

## Stop a long reply {#cancel}

Use **Stop** while a reply is streaming. Escape can first dismiss a confirmation. Look for **Stopped · turn unsaved**. The reply freezes where the desktop got to. The worker has been asked to stop. The host may have already received the entire prompt and attachments.

**Unsaved doesn't mean forgotten.** The prompt and the part of the answer you've received are still in this conversation in memory. You can even have an empty assistant turn. Stop leaves the previous file alone. A later Send in this conversation can include that partial history. Completion or an error on the new turn can then save the whole chat. To leave that context behind, use New Chat and check the composer and attachments again.

Before using **+ Buffer**, review the entire active Workbench buffer. It can include the URL and [[nyxt#excerpt|the passage Nyxt actually sent]]. The attachment takes the buffer name and text, including unsaved material. **+ Screenshot** can pick an existing screenshot. Check the exact file before sending. Even after **ATTACHMENTS** clears, previous messages can carry those attachments into a later request or a fork.

If a response includes code, choose **Workbench** on the {presentation:llm-code-block} you want to review. Check that block in the editor buffer before using any of it. **Eval...** asks **Trust and run**. Press Escape to cancel. Confirming evaluates Lisp **in the desktop process**. Despite the historical name, {sym:llm-eval-code-block-in-sandbox} disables reader evaluation and then calls the Lisp evaluator in this image. The one-second timeout in {file:generix/lisp/isolation.lisp} limits how long the attempt can run. Side effects can survive an error or timeout.

To carry a short description into [[diffusion-studio]], open one Studio window and save any prompt draft you care about. **Illustrate** takes up to 360 characters after trimming. Review the text before choosing **Replace prompt**. Verify the prompt in Studio. This changes a draft. Rendering still takes a separate submission. If there are zero or several Studio windows, the default handoff refuses to guess.

## Under the hood

### Preview the request in memory {#wire}

Open {key:open-listener}, paste this one line and click **Eval**. The only input is a made-up message with a tiny text attachment. No host is selected.

```lisp
(let* ((m (generix.llm-chat:make-llm-message :role :user :content "Explain." :attachments '((:buffer "example" "(+ 2 3)")))) (rows (generix.llm-chat::%format-openai-messages (list m) "Be brief."))) (list (length rows) (cdr (assoc "content" (aref rows 1) :test #'equal))))
```

Look for two rows and a string with the buffer label and code before **Explain.** The system prompt took row zero. {sym:llm-app-send-prompt} passes the conversation's messages plus the new user message to the backend. The empty assistant message visible during generation belongs to the display and is excluded from this request.

The three calls in {protocol:llm-backend-protocol} list models, probe telemetry and stream a chat. A successful model listing tests only the first of these. To diagnose a rejected conversation, compare the two formatters in {file:generix/apps/llm-chat/backends.lisp}. Both include text attachments in the message body. An image attachment holds a path. When constructing a request, one formatter reads the file into a data URI and the Ollama formatter builds an array of encoded images. A missing file can drop out. A replacement file at the same path can send new pixels in an old conversation.

### From bytes to a partial answer

Try a single simulated streaming event in the Listener.

```lisp
(getf (generix.llm-chat:parse-openai-sse-line "data: {\"choices\":[{\"delta\":{\"content\":\"Dim\"}}]}") :content)
```

Expect `"Dim"`. A later event could supply the rest of the sentence. {sym:parse-openai-sse-line} also recognizes `data: [DONE]`. The Ollama adapter takes newline-delimited JSON instead. The desktop receives chunks through a mailbox. When an OpenAI-compatible server omits token counts, the client can use a chunk count as its estimate. A transport chunk can contain many tokens. Treat such rates cautiously when comparing hosts.

## System design

### Who owns an unfinished turn? {#identity}

Suppose a completion has already reached the desktop's queue while you are pressing Stop. The producer can check a cancellation flag before writing to the queue. Can that prevent the completion from being handled?

Look at {sym:llm-app-cancel-stream} and `%llm-drain-inbox` in {file:generix/apps/llm-chat/llm-chat.lisp}. The consumer checks `%llm-current-turn-p`. A matching sequence alone would admit the completion until the next Send. The desktop also requires a stream in progress, an active assistant message and the same conversation object that started the request. Stop clears that ownership immediately. The first accepted completion releases it before saving, so a second completion can't save twice.

Try predicting which files change in the Generix test `tests/test-llm-chat.lisp`. A mock holds back callbacks while the user switches conversations, forks or deletes. Switching leaves both saved chats alone. Forking explicitly saves the chosen prefix, including any selected partial turn, in the new branch. A late reply can't recreate a deleted chat. Contrast that with the draft and pending attachments, which belong to the app window across selections. A future preview of what the model will receive would have to count attachments in the outgoing history too. A check on **+ Screenshot** alone would miss images inherited through {sym:fork-conversation}.

For a smaller handoff, follow {sym:llm-illustrate-turn} in {file:generix/apps/llm-chat/state.lisp}. A string of 400 letters becomes 360. A working destination must acknowledge the handoff. A successful result means the text reached the editor. It says nothing about whether the renderer is available or any image exists. If you're writing another receiver, return failure when there's nowhere to put the text.

## See also

[[hacker-news]] · [[nyxt]] · [[diffusion-studio]]
