---
id: quota
title: "Why did my quota go up while I was offline?"
label: "AI Quota"
precis: "Read the three rings, find the limiting window and catch a reset inferred from the clock."
type: task
reader: both
status: draft
part: apps
order: 95
covers:
  - file:generix/tests/test-wave-b-apps.lisp
  - file:generix/tests/test-perf-apps.lisp
  - presentation:ai-quota-bucket
  - presentation:ai-quota-provider
  - app:ai-quota
  - cmd:open-ai-quota
  - sym:render-quota-bar-rings
  - sym:quota-details
  - sym:quota-providers
  - sym:raw-percent
  - sym:update-provider
  - sym:poll-quota
  - sym:refresh-quota
  - sym:install-snapshot
  - file:generix/apps/ai-quota/ai-quota.lisp
  - file:generix/lisp/session-workspace.lisp
  - file:generix/lisp/json.lisp
  - file:generix/apps/llm-chat/backends.lisp
requires: []
verified: "2026-12-18 generix@83b63cc"
---

# Why did my quota go up while I was offline?

The middle ring on the Front Panel was almost empty. A minute later it’s two thirds full. Your machine has been offline the entire time. Did you get more requests?

**The desktop can redraw a ring from an old reading and a clock.** To decide what changed, find the window that supplied the percentage and look at its reset time.

## Read from the outside in {#rings}

Look for three small dials. From left to right they represent **Claude** (six rays), **Codex** (a `>_` prompt) and **Agy** (the four-point Antigravity star). Each arc runs clockwise from the top and shows a percentage **remaining**. A short arc on a current reading turns the theme’s error colour below 15%.

Left-click anywhere on the three dials to open {app:ai-quota}. They share one click target. If the instrument is hidden or clipped, open {key:open-meta-run}, type `>open-ai-quota` and press Return. That invokes {cmd:open-ai-quota} without rearranging the [[front-panel#customize|Front Panel]].

1. Read the line above the providers. **Collector snapshot** means the desktop accepted a file. **Awaiting status.json** means it couldn’t find or access one at the last check. Earlier readings can still be visible under an error.
2. Find the provider. Beside its meter are the percentage, any model, plan and source host details the collector supplied, and a freshness cue. **Current** describes the age of the capture. It can appear beside a dash.
3. Look down its rows. A **bucket** is one allowance, such as a short usage window, a weekly limit or a credit balance. Click the provider name to inspect the {presentation:ai-quota-provider}. Follow a row in that group or click the bucket name in the window to inspect one {presentation:ai-quota-bucket}. Check the provider name, value, countdown and any note together. Treat these details as private if you share a screen.

Two empty rings can be identical down to the pixel. In the provider row, **0%** means a numeric result rounded to zero. **—** means there is no usable percentage. In a bucket row, look for the horizontal meter too. A numeric zero gets an empty meter. A bucket without a percentage skips the meter and can still carry text such as **8 units**.

## Predict the jump {#reset}

Here is an invented Codex reading. Follow it on paper. The collector measured quota at second 1000. We first look at second 8199, one second short of two hours later. No new data arrives during the exercise.

```text
Codex      12%     Demo / Test / oak    Current
Short      12%     Resets in 0h 02m
Long       67%     Resets in 0h 14m
Reserve     0%
Other       —
Credits    8 units
```

Short and Long count towards the main reading. Reserve was marked secondary, Other was unavailable, and the credits have no percentage. The ring shows the smaller of 12 and 67. The main number alone won’t tell you whether Reserve can do a particular job.

Short resets at second 8260. Long resets at 9000. Predict the header and the Short row at each step.

- **8199** leaves 61 seconds on Short. The countdown rounds up to two minutes.
- **8200** leaves 60 seconds. The countdown says one minute. The header goes **Stale** at exactly 7200 seconds of age. The ring still shows 12%, now muted.
- **8260** puts Short at **100%** with **Reset passed**. Long now limits the provider to **67%**. The header says **Stale · reset passed** and the affected arc can blink between muted and warning colours.

That last number is a prediction. The desktop substituted 100 for the expired window and took the minimum again. It still holds the original 12. Even a fresh provider can show **Current** while a bucket says **Reset passed**. For evidence of replenishment, look for a new measurement of that allowance.

## Under the hood

### Which percentage reached the ring? {#minimum}

Start near the bottom of {file:generix/apps/ai-quota/ai-quota.lisp}. The instrument hands {sym:render-quota-bar-rings} one canvas. It divides the space between the three providers. The detail window uses {sym:quota-details} on those same objects. Ring lengths use tenths of a percent, while text rounds to whole numbers. A label of 15% can therefore accompany a low warning colour.

Trace Short back to its source. Here’s the complete item inside the sample provider’s `items` array.

```json
{"key":"short","label":"Short","kind":"percent","available":true,
 "remaining_pct":55,"raw_remaining_pct":12,"resets_at":8260}
```

Why didn’t the label say 55? {sym:raw-percent} requires a percent item with `available` set to JSON true. It prefers `raw_remaining_pct`, falls back to `remaining_pct` and clamps to 0 through 100. Zero counts. For Other, an unavailable zero never entered the calculation.

Try the calculation without touching the collector. In the Presentation Listener, paste this single line and choose **Eval**. It passes three invented JSON fragments through the same adapter and labels missing values explicitly.

```lisp
(mapcar (lambda (item) (or (generix.ai-quota::raw-percent (generix.ai-quota:parse-json item)) :unknown)) '("{\"kind\":\"percent\",\"available\":true,\"remaining_pct\":55,\"raw_remaining_pct\":12}" "{\"kind\":\"percent\",\"available\":true,\"remaining_pct\":0}" "{\"kind\":\"percent\",\"available\":false,\"remaining_pct\":0}"))
```

Expect `(12 0 :UNKNOWN)`. In Common Lisp, zero is true. The fallback in `or` only runs for the third result.

{sym:update-provider} treats an omitted `primary` as true. With at least one usable primary percentage it ignores secondary percentages in the summary. Remove both Short and Long from this example and Reserve becomes eligible. The provider drops to **0%**. Remove Reserve too and it shows **—**, even if the collector supplied a perfectly recent timestamp.

For age, the same function takes the provider’s `quota_captured_at` in Unix seconds ahead of `captured_at`. In the example the general capture is 8199. Using that would make the measurement seem nearly two hours younger. With neither time the provider says **Awaiting data**. An item can still have a numeric value in that case.

### Where did the reading come from? {#cache}

The adapter reads an external collector’s `status.json`. At load time it takes the directory from `AI_QUOTA_STATE_DIR` if supplied, otherwise from `ai-quota/` under `XDG_STATE_HOME`, normally `~/.local/state/ai-quota/`. The window has no provider sign-in or collection step. A new installation without a collector can stay empty indefinitely.

Follow {sym:poll-quota} from the panel pollers in {file:generix/lisp/session-workspace.lisp}. In ordinary operation the desktop checks about every five seconds, including while the detail window is closed. Opening the window displays the model already in memory. These are three different kinds of change.

- **File change.** The reader compares path, inode, modification time and size. If all match the last successful read, it can skip parsing. Replacing a complete file with a new inode helps distinguish same-size updates within a timestamp tick. Files above 8 MiB are rejected. Background polls hand parsing above 64 KiB to a worker. If the worker opens a replacement with different metadata, it discards the earlier lookup and lets the desktop check again.
- **Model change.** The parser in {file:generix/lisp/json.lisp} reads JSON. {sym:install-snapshot} checks schema version 1 and validates the records before matching provider IDs `claude`, `codex` and `agy`. It can reuse a bucket object by key. A valid snapshot omitting a provider clears its rows. A rejected schema leaves the previous rows available.
- **Clock change.** {sym:refresh-quota} advances the model even when it reuses the file. Countdown labels, stale cues and reset estimates can all change on this path. A moving countdown is poor evidence that the collector is still running.

What if two readings, **12%** and **67%**, share the same `key`? In older readers the second could change the object already in the first row. Both rows could then show **67%** and the summary could miss the tighter limit. The collector needs distinct provider IDs and distinct keys within each provider. Different providers can reuse a key. The current reader rejects the whole update on a duplicate and keeps the last accepted readings. The clock keeps moving. {file:generix/tests/test-wave-b-apps.lisp} tries a bad update and a correction.

There's a cost even to looking for a file that hasn't arrived yet. An earlier poll built a Lisp error object when the collector was absent. That showed up as an intermittent allocation in [[ui-toolkit#idle|another window's idle test]]. The five-second deadline belonged to the panel. The current reader asks for the file's metadata as multiple values, handles a missing file on the normal return path and formats the countdown only when the visible minute changes. In {file:generix/tests/test-perf-apps.lisp}, look for `poll-bytes`. It advances the deadline 128 times with the window closed, adds a collector file and checks again. Skipping the poll while the file is missing would pass the first measurement and fail to notice the new collector.

The Handbook’s `tests/quota.lisp` supplies a completed parse in memory, advances the timestamps above and checks the real labels. It then renders the same provider twice, first with a current zero and then with a current empty list. The two ring images match. The provider labels differ.

## System design

### Can I send the next prompt? {#studio}

Suppose **Codex** reads **67%** and [[llm-studio#host|LLM Studio]] reports an error. Check Studio’s selected **Host** and **Model** and read its error first. The quota subtitle’s `oak` names the source of a sample. It doesn’t route a prompt or establish which account Studio will use.

In {file:generix/apps/llm-chat/backends.lisp}, the OpenAI-compatible backend can extract prompt and completion token counts from a response. The Ollama backend can report model residency and memory use. Those observations belong to the chosen backend. The quota window reads its own provider list from {sym:quota-providers}. It has no mapping from a conversation to a bucket or from the next reply’s length to a cost.

Use the ring to decide **which allowance to inspect**. Use the collector’s capture and reset evidence to decide **how much confidence to give the estimate**. A request can fail with a full ring, and a local model can answer while every ring is empty.
