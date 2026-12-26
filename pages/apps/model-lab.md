---
id: model-lab
title: "Experiment with local models in Model Lab"
label: "Model Lab"
precis: "Inspect token probabilities, sweep diffusion settings, and switch local fleet models."
type: task
reader: both
status: draft
part: apps
order: 58
covers:
  - app:model-lab
  - cmd:open-model-lab
  - cmd:open-model-lab-text
  - cmd:open-model-lab-image
  - cmd:open-model-lab-director
  - sym:ml-app-set-mode
  - sym:ml-app-set-param-tier
  - sym:ml-app-set-llm-route
  - sym:ml-app-set-llm-model
  - sym:ml-app-set-reasoning-effort
  - sym:ml-app-reset-session
  - sym:diffusion-family-guardrail
  - sym:compile-prompt-chips
  - sym:model-lab-package-self-check
  - file:generix/apps/model-lab/generix-pkg-model-lab.asd
  - file:generix/apps/model-lab/package.lisp
  - file:generix/apps/model-lab/params.lisp
  - file:generix/apps/model-lab/fleet.lisp
  - file:generix/apps/model-lab/views.lisp
  - file:generix/apps/model-lab/model-lab.lisp
  - file:generix/tests/test-model-lab.lisp
requires: []
verified: "2026-12-26 generix@3ccf7c3"
---

# Experiment with local models in Model Lab

## Open Model Lab and inspect the fleet {#fleet}

Choose **Applications → Model Lab** or open {key:open-meta-run} and run {cmd:open-model-lab}. Direct mode openers ({cmd:open-model-lab-text}, {cmd:open-model-lab-image}, {cmd:open-model-lab-director}) jump straight into a focused tab, and **New Window** spawns a second window for side-by-side tiling.

The top bar polls the configured fleet model-control service (`*model-ctl-url*`) for router health, GPU VRAM gauges, temperatures, active runtimes, and sibling speech services. When a multi-node session-sticky router is active, the leading router badge shows available versus total nodes (flagging drained nodes when a host switches out of compute mode). Click **Switch Models** (or either VRAM meter) to open the Fleet Model Switcher strip, cycle an LLM runtime target (such as Caldera, Avalon profiles, or Ollama), diffusion checkpoint, or ComfyUI workflow, and send an asynchronous switch request. If a host is mid-generation or mid-render, the control service returns HTTP 409 and refuses the switch until you either wait for idle or toggle **Force**.

## Learn parameters with Simple, Lab and JSON {#params}

The right-hand **Parameter Lab** drawer adapts to the active mode and offers three progressive disclosure tiers:

1. **Simple** shows everyday essentials (`temperature`, `max_tokens`, `reasoning_effort`, `enable_thinking`, `logprobs` in Text Lab; `steps`, `cfg_scale`, `width`, `height` in Image Lab).
2. **Lab** adds local-inference samplers (`min_p`, `top_p`, `top_k`, `dry_multiplier`, `xtc_probability`, `repeat_penalty`, `sampler`, `scheduler`, `denoising_strength`, `lock_seed`).
3. **JSON** shows the active target URL, sticky `X-Session-Id` header, and live indented wire payload built by {file:generix/apps/model-lab/params.lisp} as you adjust controls.

Click or move any knob to update the **Field Guide** card below it with a practical explanation and sweet-spot range.

## Inspect token choices in Text Lab {#text}

In **Text Lab**, the top routing strip lets you pick the inference **Route** (the session-sticky multi-node router, a direct primary or secondary compute host, or Ollama), the target **Model**, and the per-turn **Effort** (`auto`, `none`, `low`, `medium`, `high`, `xhigh`, `max` for Caldera/Basalt runtimes). Each window carries an `X-Session-Id` affinity key so repeated turns stay pinned to the same backend's KV cache; click **New Sticky** (or call {sym:ml-app-reset-session}) to open a fresh lane. When requests pass through the router, the timings readout shows which backend node served the turn and whether sticky affinity hit.

Switch between **Token X-Ray**, **A/B Compare**, and **Context**:

- **Token X-Ray** shades each generated token by its sampling probability when `logprobs` is enabled. Click any token to inspect its top-5 candidate distribution and click `[Branch]` on a runner-up to prefill the reply from that exact word.
- **A/B Compare** runs the same prompt under two sampler presets side by side (`temperature 0.25 / min_p 0.08` versus `temperature 1.05 / dry_multiplier 0.80`).
- **Context** shows prompt/KV-cache telemetry and an **Assistant Prefill** field for steering exact opening tokens.

Use **+ Buffer** to attach the active Super-Workbench buffer, **Keep on Shelf** to pin the reply on the Object Shelf, **Send -> Image** to pipe text straight into Image Lab, or **Clip Lab Card** to save a reproducible Markdown note.

## Sweep diffusion settings in Image Lab {#image}

**Image Lab** opens with a model-family guardrail banner powered by {sym:diffusion-family-guardrail} and an **Apply Defaults** button so distilled turbo models (low CFG, few steps) and full SDXL checkpoints (higher CFG, more steps, negative prompts) start in their working range.

- Toggle **Prompt Anatomy** chips (`Subject`, `Lighting`, `Style`, `Camera`, `LoRA`) on a locked seed to isolate how one fragment changes the picture.
- Switch the viewport between **Single Canvas**, **X/Y Sweep Grid** (**Run 3x3 Sweep** across `CFG` and `steps`; click any cell to load its exact parameters), and **Wipe Compare** (drag horizontally across the canvas to compare the active render against the previous render).
- Use the bottom **Pipelines** bar to inject a pinned Object Shelf color swatch, pin a finished render back to the Shelf, or jump straight into **Director** for a vision critique.

## Run a text-to-image loop in Director {#director}

Switch to **Director** to run a three-step multimodal loop without leaving the window: enter a rough idea, click **1. Expand (LLM)** to tailor a prompt for the active diffusion model family, click **2. Render** to generate an image, and click **3. Critique (Vision)** to send the rendered PNG to a vision-capable local LLM for concrete prompt or parameter refinements. **Voice Lab** provides a Kokoro voice-blend slider and audition trigger in the same shell.

## Under the hood

### Exercise Model Lab offline in the Listener {#offline}

{file:generix/apps/model-lab/fleet.lisp} separates live HTTP execution from `mock-model-lab-backend`. You can test parameter guardrails, chip compilation, and the Tier 2 self-check without touching any network host:

```lisp
(generix.model-lab:diffusion-family-guardrail "z_image_turbo-Q4_K")
(generix.model-lab:compile-prompt-chips (generix.model-lab:default-prompt-chips))
(generix.model-lab:model-lab-package-self-check)
```

Live mode switching, tier changes, route selection, and reasoning effort can also be scripted directly on an open `model-lab-app` via {sym:ml-app-set-mode}, {sym:ml-app-set-param-tier}, {sym:ml-app-set-llm-route}, {sym:ml-app-set-llm-model}, and {sym:ml-app-set-reasoning-effort}.

## System design

### Zero-allocation rendering and Tier 2 hot-loading {#design}

Custom views in {file:generix/apps/model-lab/views.lisp} (`ml-vram-gauge`, `ml-token-xray-view`, `ml-image-canvas-view`) cache layout rectangles, integer percentages, and resolved theme colors on state or theme changes, and blit RGBA images directly through `canvas-sap` using `canvas-scale-fp`. Background network requests post completion events to an `async-channel` drained by `poll-model-lab`, keeping steady-state idle polling and 64-frame rendering at 0 bytes (verified in {file:generix/tests/test-model-lab.lisp}).

{file:generix/apps/model-lab/generix-pkg-model-lab.asd} packages the app as a pure Common Lisp Tier 2 system depending only on `generix/base`, `generix/agentic`, and `generix/image-studio`, so updates precompile and verify via {sym:model-lab-package-self-check} in an isolated worker before hot-loading into a running desktop.

[[llm-studio]] · [[diffusion-studio]]
