---
title: "Qwen-Image-3.5 goes live: 10 reference images, native RGBA and API pricing from $0.012 per image (December 2026)"
pubDatetime: 2026-12-30T08:30:00Z
modDatetime: 2026-12-30T08:30:00Z
description: "Alibaba ATH released Qwen-Image-3.5 on December 30, 2026: consistent editing across 100+ rounds, up to 10 reference images per request, native RGBA transparency and text rendering in dozens of languages. The API is live on QwenCloud / Model Studio at $0.008 per input image and $0.012 (1K) or $0.024 (2K) per output image."
tags: [qwen, image-generation, api-pricing, alibaba]
draft: false
ogImage: "../../../assets/images/blog/qwen-image-3-5-cover.png"
---

![Qwen-Image-3.5 combining ten reference images: five dog photos and five party hats into one group shot](../../../assets/images/blog/qwen-image-3-5-cover.png)

*Official Qwen-Image-3.5 demo: ten reference images on top (five dogs, five accessories), the combined result below. Source: Qwen blog, 2026-12-30.*

Alibaba ATH released **Qwen-Image-3.5** on December 30, 2026 — a single model for text-to-image, image-to-image and multi-turn editing. It is the successor to the Qwen-Image line, and the pitch is less about prettier single images than about what survives the tenth (or hundredth) edit: faces, handwriting, lettering and background details that image models usually mangle after three or four passes.

It is available now on QwenCloud and Alibaba Cloud Model Studio. The model ID is plain `qwen-image-3.5`, sitting next to the older `qwen-image-3.0-pro`, `qwen-image-3.0`, `qwen-image-2.1-pro` and `qwen-image-2.1-turbo`.

| Official price (QwenCloud) | Per image |
|---|---|
| Input image, 1K or 2K | $0.008 |
| Output image, 1K | $0.012 |
| Output image, 2K | $0.024 |

A text-to-image call produces only an output image, so a 1K generation is $0.012. An edit with one reference image adds the $0.008 input charge. Rate limits on the QwenCloud page list 60 requests per minute, 10 concurrent requests and an async queue of 200 tasks.

## What actually changed

**Edits that hold for hundreds of rounds.** Qwen says the model confines changes to the requested region and keeps pixel-level consistency everywhere else. The blog shows it off with edit chains, not single pictures: a Mona Lisa wardrobe sequence of 500 edits, a handwritten letter built one character at a time over 158 edits, a terrarium that changes day by day for 365 edits, a Sokoban game where each arrow key must respect the box positions from the previous frame. Those are vendor-selected demos, but they map to a real workflow: magazine covers, storyboards, game sprites and packaging comps.

**Ten reference images in one request.** You can feed up to 10 images — a person, a coat, sunglasses, a staircase — and ask for one composition. The official examples tile the references on top and the result below. The API reference is more specific: Qwen-Image 3.5 and the 2.1 series accept 1 to 10 reference images, while the 3.0 series accepts only 1 to 3.

**Native RGBA output.** The model emits four-channel PNGs with an alpha channel, so icons, logos, serum bottles and sprite sheets come out without a background-removal pass. It can also lift a subject out of a photo or edit an asset while keeping its transparency.

**Text in dozens of languages, with an agentic twist.** Qwen lists Chinese, English, Japanese, Korean, Spanish, Portuguese, German, French, Arabic and Hindi among the scripts it renders natively, and shows a single design adapted across markets. The new part is an agentic architecture: with prompt extension enabled, the default mode for 3.5 is `agent`, which can search the web for context about a scene before writing the prompt.

![A white cat before and after an edit: glasses and a bow tie added, transparent background kept](../../../assets/images/blog/qwen-image-3-5-2.png)

*Official demo of editing with a transparent background: the cat gains glasses and a bow tie, the alpha channel stays intact. Source: Qwen blog, 2026-12-30.*

## How to call it

The quickest path is the OpenAI-compatible endpoint on Model Studio, which takes the usual `model` / `prompt` / `image` body:

```bash
curl --location 'https://{WorkspaceId}.ap-southeast-1.maas.aliyuncs.com/compatible-mode/v1/images/generations' \
--header 'Content-Type: application/json' \
--header "Authorization: Bearer $DASHSCOPE_API_KEY" \
--data '{
    "model": "qwen-image-3.5",
    "prompt": "A glass serum bottle with golden droplets, product shot",
    "force_rgba": true
}'
```

Endpoints exist in `ap-southeast-1`, `us-east-1`, `cn-beijing`, `cn-hongkong`, `eu-central-1` and `ap-northeast-1`, with your workspace ID in the hostname. The QwenCloud console also shows the DashScope-style endpoint (`.../api/v1/services/aigc/multimodal-generation/generation`), which is the one to use if you need masks, async tasks or the full parameter set — Qwen-Image 3.5, 3.0 and 2.1 share it.

## Five gotchas before you ship

1. **`consistent_edit` and `force_rgba` are mutually exclusive.** Both are 3.5-only flags, and setting both returns an error. For iterative editing, Qwen says to feed RGB reference images, avoid asking for a transparent background in the prompt, and pass the previous output back as the next reference. With multiple images, the first one after prompt rewriting is treated as the base.
2. **Defaults spend your latency budget.** `prompt_extend` defaults to `true`, 3.5 defaults `prompt_extend_mode` to `agent`, and `enable_thinking` defaults to `true`. That means an extra rewriting-and-thinking pass before any pixels appear. Set `prompt_extend: false` when you want your prompt used verbatim, and set the client timeout to 600 seconds as the docs recommend — the OpenAI-compatible mode is synchronous only.
3. **`negative_prompt` is documented for the 3.0 series only.** The QwenCloud product page lists Negative Prompt as a feature, but the API reference parameter table says "Only the Qwen-Image 3.0 series supports this parameter". Verify with a real call before depending on it on 3.5.
4. **Size separators differ between protocols.** OpenAI-compatible mode wants `1024x1024`; DashScope wants `1024*1024`. Output area runs from 512x512 to 2048x2048 with an aspect ratio between 1:8 and 8:1. Input images must be 1–8000 px per side, under 10 MB, and no more than 10:1. Passing `null` or an empty array for `image` returns a 400.
5. **The OpenAI-compatible route is a subset.** No `/images/edits`, no multipart upload, no mask, no streaming or partial images. `n` is 1–6, but `b64_json` requires `n=1`, and sending `"1"` as a string returns 400.

## Where it runs, and what it costs next to alternatives

For comparison, Poixe AI's `/v1/models` returned **188 model IDs on 2026-12-30** and none of them are Qwen-Image-3.5 — image generation on Poixe runs through the Gemini Content protocol with the Nano Banana family. Per-image list prices from Poixe's own docs (official rates converted from tokens, before the platform discount):

| Model | Price per image | Max resolution |
|---|---|---|
| Qwen-Image-3.5 (QwenCloud) | $0.012 (1K) / $0.024 (2K), + $0.008 per input image | 2K output |
| Nano Banana (`gemini-2.5-flash-image`) | ~$0.039 | 1K |
| Nano Banana 2 (`gemini-3.1-flash-image-preview`) | ~$0.067 (1K) / ~$0.101 (2K) | 4K |
| Nano Banana Pro (`gemini-3-pro-image-preview`) | ~$0.134 (1K/2K) / ~$0.240 (4K) | 4K |

The comparison is not apples to apples on features — Nano Banana 2 and Pro accept up to 14 reference images and output 4K, while Qwen-Image-3.5 tops out at 2K but costs about a fifth of Nano Banana 2 at 1K for text-to-image. If you are already routing through an OpenAI-compatible gateway, the `qwen-image-3.5` request shape is the same `images/generations` call you would use elsewhere; if you want an image model on one key with a discount, Poixe's Gemini image models start at ~$0.039 per image list (8.0 折 on top-up, $5 minimum).

## Sources

- Qwen Team, [Qwen-Image-3.5: From Generation to the 100th Edit](https://qwen.ai/blog?id=qwen-image-3.5) (2026-12-30)
- Qwen on X, [release thread](https://x.com/Alibaba_Qwen/status/2138184689110405281) (2026-12-30)
- QwenCloud, [Qwen-Image-3.5 model page and pricing](http://www.qwencloud.com/models/qwen-image-3.5) (accessed 2026-12-30)
- Alibaba Cloud Model Studio, [Qwen-Image Generation and Editing API Reference](https://docs.modelstudio.console.alibabacloud.com/en/model-studio/qwen-image-generation-and-editing-api-reference) (accessed 2026-12-30)
- Poixe AI, [Nano Banana image generation docs](https://docs.poixe.com/cn/docs/models-pricing/nano-banana), [`/v1/models`](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (pulled 2026-12-30; 188 IDs, 8.0 折, $5 minimum top-up)
