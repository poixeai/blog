---
title: "Nano Banana API on Poixe AI: three models, $0.039 an image, one Gemini request"
pubDatetime: 2026-12-16T16:25:00Z
modDatetime: 2026-12-16T16:25:00Z
description: "Call Google's Nano Banana image models through Poixe AI: nano-banana vs Pro vs 2 comparison, per-image pricing, a working Gemini generateContent cURL example, aspect ratios, resolutions and limits."
tags: [nano-banana, gemini, image-generation, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/nano-banana-api-cover.jpg"
---

![Cyberpunk orange tabby cat on a windowsill, generated with Nano Banana Pro](../../../assets/images/blog/nano-banana-api-cover.jpg)

*A Nano Banana Pro output from the docs' example prompt — an orange tabby cat on a windowsill in cyberpunk rain. Image: Poixe docs / Google Gemini.*

Nano Banana is Google's family of Gemini image models: generate and edit pictures conversationally from text, images, or both. Through Poixe AI all three current members are available under one key, called over the Google Gemini Content protocol. If you've been putting off image generation because you don't want another API account, this is the cheapest way in.

![Nano Banana long-scroll painting of a modern city in classical Chinese style](../../../assets/images/blog/nano-banana-api-2.jpg)

*Another docs showcase: Nano Banana renders a "Qingming scroll"-style cityscape. Image: Poixe docs / Google Gemini.*

## The three models

| Feature | Nano Banana | Nano Banana Pro | Nano Banana 2 |
|---|---|---|---|
| Model alias | `nano-banana` | `nano-banana-pro` | `nano-banana-2` |
| Official name | `gemini-2.5-flash-image` | `gemini-3-pro-image-preview` | `gemini-3.1-flash-image-preview` |
| Generation speed | ~10 s | ~20 s | ~8 s |
| Max resolution | 1024×1024 (1K) | 4096×4096 (4K) | 4096×4096 (4K) |
| Text rendering | Basic | Excellent | Good |
| Reference images | Up to 3 | Up to 14 | Up to 14 |
| Reasoning | Standard | Advanced | Standard+ |
| Local editing | Basic | Advanced | Intermediate |

Pick by job: `nano-banana` for fast general output, `nano-banana-pro` for sharp detail, accurate text and professional design, `nano-banana-2` for lower cost and higher concurrency.

One naming detail worth knowing: the aliases are internal mappings. Google may replace the underlying preview models, and Poixe may remap the alias accordingly. For long-lived code, the docs recommend calling the official model name directly.

## What it costs

Nano Banana follows Google's official billing structure, with three components: prompt input (text/image), text output, and image output. For `nano-banana` (`gemini-2.5-flash-image`):

| Component | Official price |
|---|---|
| Input (text/image) | $0.30 / 1M tokens |
| Output (text) | $2.50 / 1M tokens |
| Output (image) | $30.00 / 1M tokens |
| Per standard 1024×1024 image | ~1,290 tokens ≈ **$0.039** |

That is the official rate. Poixe applies a discount on top based on your account level, so the final number depends on your tier — check the live table on [poixe.com/pricing](https://poixe.com/pricing). Pro and Nano Banana 2 have their own tabs on the docs pricing section and cost more or differently; look those up before running a batch.

## Quickstart: one POST

Poixe exposes Nano Banana over the Google Gemini Content protocol at `/v1beta`:

```bash
curl "https://api.poixe.com/v1beta/models/gemini-3-pro-image-preview:generateContent" \
  -H "x-goog-api-key: $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -X POST \
  -d '{
    "contents": [{
      "parts": [{
        "text": "An orange tabby cat sitting on a windowsill watching the rain, cyberpunk style"
      }]
    }],
    "generationConfig": {
      "responseModalities": ["Text", "Image"],
      "imageConfig": {
        "aspectRatio": "16:9",
        "imageSize": "2K"
      }
    }
  }'
```

The response is a `candidates` array. Each part is either a `text` string or an `inlineData` object carrying `mimeType` and base64 `data` — decode that and you have a PNG or JPEG. The `usageMetadata` block splits token counts by modality (text vs image), which is how you see what the image actually cost.

## Parameters that matter

- **`responseModalities`** — `["Text", "Image"]` returns both a caption and the picture; `["Image"]` returns the image alone.
- **`aspectRatio`** — `1:1`, `2:3`, `3:2`, `3:4`, `4:3`, `4:5`, `5:4`, `9:16`, `16:9`, `21:9`. Nano Banana 2 adds `1:4`, `4:1`, `1:8`, `8:1`.
- **`imageSize`** — `1K` (1024×1024), `2K` (2048×2048), `4K` (4096×4096). Nano Banana 2 also accepts `0.5K` and defaults to 1K.

## What Pro and 2 add

`nano-banana-pro` gets 4K output, advanced text rendering (infographics, menus, marketing assets), a thinking mode that drafts concepts before the final render, up to 14 reference images (6 object + 5 person), and Google Search grounding.

`nano-banana-2` is the throughput play: lower latency, controllable thinking, enhanced real-time search, new extreme aspect ratios, steadier framing, better multilingual text.

## Limits worth reading before you build

- **Text rendering tip:** have the model write the text first, then ask for an image containing it. Asking for both at once is where garbled lettering comes from.
- **All outputs carry a SynthID watermark.** Not optional.
- **No audio or video input.** Images and text only.
- **Image count is approximate.** The model doesn't always return exactly the number asked for — a known limitation.
- **Image calls are slow.** The docs recommend the secondary endpoint without the Cloudflare CDN and its 120-second timeout — same key, different host (see the [Base URL page](https://docs.poixe.com/en/api-reference/introduction/base-url)).

If you'd rather click than curl, the docs recommend Cherry Studio configured with the Google Gemini native protocol — not OpenAI. A generation interrupted mid-flight can be fetched again through Poixe's recovery endpoint.

$0.039 for a 1024×1024 image, billed from the same balance as your chat and coding models. That is the whole pitch of trying Nano Banana through a gateway.

## Sources

- Poixe docs — Nano Banana: https://docs.poixe.com/en/docs/models-pricing/nano-banana (checked 2026-12-16)
- Poixe docs — Base URL: https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe docs — Google Gemini Content protocol: https://docs.poixe.com/en/api-reference/text-api/google-gemini-content/overview
- Poixe docs — Recovering interrupted responses: https://docs.poixe.com/en/api-reference/extension-api/recoveries/overview
- Google Gemini image generation docs: https://ai.google.dev/gemini-api/docs/image-generation
- Poixe AI pricing: https://poixe.com/pricing
