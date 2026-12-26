---
id: diffusion-studio
title: "Make a second print with one change"
label: "Diffusion Studio"
precis: "Compare two prompts at a fixed seed and follow the job from submission to a saved image."
type: task
reader: both
status: draft
part: apps
order: 90
covers:
  - presentation:lora-spec
  - sym:diffusion-append-lora
  - sym:diff-app-apply-lora
  - sym:diff-app-set-source-image
  - cmd:send-generix-image-to-diffusion
  - cmd:send-screenshot-to-diffusion
  - presentation:diffusion-endpoint
  - presentation:diffusion-job
  - presentation:generated-image
  - cmd:send-fs-image-to-diffusion
  - protocol:image-gen-backend-protocol
  - app:diffusion-studio
  - cmd:open-diffusion-studio
  - sym:diff-app-queue-render
  - sym:diff-app-load-settings
  - sym:diff-submit-job
  - sym:diff-cancel-queued
  - sym:poll-diffusion-studio
  - sym:diffusion-append-snippet
  - file:generix/apps/diffusion-studio/diffusion-studio.lisp
  - file:generix/apps/diffusion-studio/backends.lisp
  - file:generix/apps/diffusion-studio/state.lisp
requires: []
verified: "2026-12-18 generix@83b63cc"
---

# Make a second print with one change

> **Deprecated:** {app:diffusion-studio} has been superseded by [[model-lab|Model Lab]] in the **Applications** menu. It remains reachable via {key:open-meta-run} (`>open-diffusion-studio`) and File Browser's **Send to Diffusion** action.

Will changing “dawn” to “midnight” turn a pale print dark, move its shadows or change the whole composition? Make two small prints with the same seed. The seed fixes a starting number for the generator. You can still get different images as the words, model or workflow change.

Opening {app:diffusion-studio} can contact a saved or default endpoint, retrieve history and cache images. Use the window exercise on a renderer you have permission to use, with room for two small jobs. To study queue behavior with no renderer or files, [[diffusion-studio#queue|start with the mock queue]].

## Make the first print {#render}

Open {key:open-meta-run}, enter `>open-diffusion-studio` and press Return. You can land in an existing window. Preserve any draft first. If a gallery item is selected, **Copy** can take that item's prompt in preference to the editor text. Check the actual text you've saved.

1. Verify the endpoint and **MODEL**. Let the refresh finish. Stop on **OFFLINE**. Switching endpoints asks the new service for information and its queue. Make that choice before editing the fields. A mode or endpoint switch can overwrite a freshly typed seed with the last one the application recorded. For ComfyUI, record the **Workflow** too.
2. Choose **txt2img** and **Qty** 1. Set a modest size supported by the model, for example 512 × 512. Note **Stp**, **CFG**, **Samp** and **Sched**. These are steps, guidance scale, sampler and scheduler. Keep them fixed for both runs. Clear **Negative Prompt** with **Clear Neg** or keep its existing text for both.
3. Set **Seed** to `42`. **Rand** sets it to −1, a request for variation. Replace the prompt with `A blue footbridge at dawn, two color woodcut on cream paper`. If transferring text from [[llm-studio]], read the full field. **Return inside Prompt can submit immediately.** Use the mouse to leave the field.
4. Check all the numbers once more. Click **Queue Render** once. Look for **Submitting** on an asynchronous backend and a queue or gallery update. **RENDERING · 0 QUEUED** can mean one job is already running with none waiting.
5. Give the renderer time. Click **Refresh** to ask for current results. Look for a new thumbnail under **GALLERY**. Select it and read the job ID, size and seed under the preview. Check that the prompt belongs to your job. A shared server can show other people's results.

If nothing changes, check the status and refresh before pressing Queue again. A lost response can leave a perfectly good job running. The session poller processes worker replies. It doesn't periodically request new server history.

## Make the comparison {#repeat}

Select the first result and click **Load**. Check for **Loaded settings** and compare the editor with the metadata. This restores the two prompts, dimensions, steps, guidance, sampler, scheduler, seed and denoise. Check the endpoint, model, workflow, mode, source and quantity yourself. **Reuse** or **Seed** alone copies only the selected seed.

Change `dawn` to `midnight`, verify 42 and submit once more. Compare both thumbnails, then use **Viewer** for detail. A useful observation separates what stayed fixed from what moved. Did the bridge keep the same number of spans? Did the background change more than the subject? Keep both files if the difference matters. A seed alone can't reconstruct an old environment.

For a different experiment, **From Selected** in **img2img** uses the selected render as source. Check the source filename before any submission. **From Screenshot** can capture the compositor output immediately, including unrelated windows.

To use a saved PNG, choose **img2img** and click **From File**. Select the file in the [[files#image|Browser]] and choose **Send to Diffusion**. That invokes {cmd:send-fs-image-to-diffusion}. Check for **img2img** and the filename back in Studio. If Studio was already open on another Activity, expect to [[ownership#handoff|follow its window there]]. This sets the source without queuing a render. Keep the file in place and unchanged until the job has read it.

Before submitting, check the destination. An image can leave the machine when you queue. The Playground and A1111 adapters can embed image bytes. The ComfyUI workflow builder adjusts denoise on recognized sampler nodes but doesn't upload the chosen file for you. Check what the workflow actually reads.

## Keep the result {#keep}

Use **Inspect** on a gallery selection. The {presentation:generated-image} gives you the path and settings from its {presentation:diffusion-job}. If you get a {presentation:diffusion-endpoint}, check for a missing selection. Copy the image out of the cache to a durable location and open the copy before cleanup. The normal cache is `~/.cache/generix/diffusion-studio/`. **Notes** writes a Markdown clipping with settings and a link. Moving or removing the cached image can break that link. Clipping the same job again can replace the corresponding note. Keep your annotations separately.

**Changing endpoints clears the gallery and the staged source.** Imagine server A has job 12 and server B has a different job 12. While B loads, an old completion notification from A can no longer select B's job. After a successful refresh the first thumbnail can become selected automatically. Recheck the endpoint, job and prompt before **Delete** or **From Selected**. Choose the source file again if you still intend to upload it. Switching endpoints leaves jobs already sent to A alone.

The local cache has a different idea of identity. ComfyUI filenames use a job ID. Two services can reuse the number. Even an endpoint-prefixed name can recur on the same service. If the picture disagrees with the metadata, stop before sharing it or using it as input. Compare the server's copy. A cache hit alone doesn't establish where the pixels came from.

Submission tries to save parameters locally before the renderer answers. Treat even a rejected prompt as potentially present in `~/.local/share/generix/diffusion-studio.sexp`. The next window can restore some parameters while leaving out the seed. Record it yourself. **Delete** acts on the selected job's history and can send a deletion request to the server. It provides no guarantee about other copies.

## Under the hood

### Trace the source

The Browser passes a path. The object commands {cmd:send-screenshot-to-diffusion} and {cmd:send-generix-image-to-diffusion} can instead take a screenshot or an image from Lisp. All three arrive at {sym:diff-app-set-source-image}. For an image it prefers an existing file at the image's path. With no such file it writes the pixels into a fresh PNG in the Studio cache. Two quick captures can share a timestamp and still have different names. For an annotated shot, save and choose the exact file you checked.

### Cancel two of three without rendering {#queue}

Open the Listener with {key:open-listener} and submit this single line with **Eval**. Keep both flags set to `nil`. They suppress sample images and automatic rendering. The stock mock can otherwise write PNG files.

```lisp
(let* ((b (make-instance 'generix.diffusion-studio:mock-diffusion-backend :seed-demo-p nil :auto-complete-p nil)) (jobs (generix.diffusion-studio:diff-submit-job b '(:prompt "blue bridge" :seed 42) :batch-count 3))) (generix.diffusion-studio:diff-cancel-queued b) (mapcar (lambda (j) (list (generix.diffusion-studio:job-seed j) (generix.diffusion-studio:job-status j))) jobs))
```

Look at the `=>` line. Expect `((42 :RUNNING) (43 :CANCELLED) (44 :CANCELLED))`. The mock marks the first job running and increments the seed for each subsequent one. Cancel removes the waiting jobs from the queue. Your local list still refers to their job objects, so you can see the status change.

Try a second local experiment with the text that goes into a prompt.

```lisp
(generix.diffusion-studio:diffusion-append-snippet "a footbridge at midnight" "night")
```

The prompt stays unchanged. {sym:diffusion-append-snippet} finds the letters of “night” inside “midnight” and suppresses the addition. A style button that appears to do nothing may have met this substring rule before the backend saw any text.

### Did the weight change? {#weight}

A LoRA is an adapter a model can use to change how it renders a prompt. A {presentation:lora-spec} describes the name, weight and text to insert. Before paying for two jobs, try changing the weight in a string.

```lisp
(generix.diffusion-studio:diffusion-append-lora "bridge <lora:ink:0.4>" "ink" :weight 0.9)
```

The old `0.4` survives. In this build {sym:diffusion-append-lora} checks for the name with a colon after it, ignoring case. On a match it keeps the existing text. {sym:diff-app-apply-lora} can still report insertion in the footer. Edit the number in the field and verify the submitted prompt before comparing weights. Whether the chosen renderer even interprets the tag is a separate question.

## System design

### Whose queue would you cancel? {#cancel}

Look up `diff-cancel-queued` and `diff-delete-job` in {protocol:image-gen-backend-protocol}. One asks to change the queue. The other names a job. The two queue controls name the scope of the request. **Clear server queue** and **Interrupt server** both act without a job ID. Avoid them on shared infrastructure unless you intend the full effect. Read the methods for {sym:diff-cancel-queued} in {file:generix/apps/diffusion-studio/backends.lisp}.

- The Playground adapter requests cancellation of queued work.
- The ComfyUI adapter requests a queue clear.
- The A1111 adapter requests an interrupt. That can affect running work. It can also return success to the application after a request error.
- The mock labels the action **Clear queue** and keeps the running job in the experiment above.

Refresh and verify the queue after any intervention. The gallery selection doesn't narrow the cancel request. A future job-specific action would need to carry an ID all the way through the adapter.

### Which record survives a restart?

In {file:generix/apps/diffusion-studio/diffusion-studio.lisp}, {sym:diff-app-queue-render} saves a snapshot before calling {sym:diff-submit-job}. Completion updates history in memory. The next submission may persist that history. Closing the window unregisters the last poller without a final history write. The cache can therefore contain an image newer than the state file. A durable library needs to record completion alongside the saved pixels, with a separate recovery path for failed writes.

## See also

[[llm-studio]] · [[nyxt]]
