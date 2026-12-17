---
title: "Vision API 2026: send an image to GPT, Claude and Gemini — limits, token math and 400 errors"
pubDatetime: 2026-12-17T20:10:00Z
modDatetime: 2026-12-17T20:10:00Z
description: "How to send images to OpenAI, Claude and Gemini APIs: the request shapes, the per-request limits, the token formulas each vendor uses, what one 1024px image costs on Poixe AI, and the 400 errors to expect."
tags: [vision, api-guide, claude, openai, gemini]
draft: false
ogImage: "../../../assets/images/blog/vision-api-image-input-cover.png"
---

![Claude's Vision docs: request limits and the resolution and token cost tables](../../../assets/images/blog/vision-api-image-input-cover.png)

*Claude's Vision docs, checked December 18, 2026: 100 images per request for 200k-context models, 8,000×8,000 px, and 28×28 pixel patches.*

Text is the easy part of an API call. The moment you add an image, every provider has its own field names, its own size ceiling and its own way of turning pixels into billable tokens. This is a side-by-side of the rules as they stand on December 18, 2026 — taken from OpenAI, Anthropic and Google's own docs — plus what one image actually costs when you route the same call through Poixe AI.

## Same picture, three request shapes

| | OpenAI | Claude | Gemini |
|---|---|---|---|
| Where the image goes | `input_image` item with `image_url` (Responses) or `image_url` (Chat Completions) | `image` content block with a `source` | `inline_data` part, or a Files API `uri` |
| How the bytes arrive | An `https://` URL, or a `data:image/jpeg;base64,…` data URL | `source.type`: `base64` + `media_type` + `data`, `url`, or a Files API `file_id` | `inline_data: {mime_type, data}` |
| Knob that changes the token bill | `detail`: `low`, `high`, `original` or `auto` (default `auto`) | Model tier only — no detail flag | `media_resolution` (Gemini 3 and later) |

A minimal Claude image block looks like `{"type":"image","source":{"type":"base64","media_type":"image/jpeg","data":"…"}}`, and the same picture on OpenAI is `{"type":"input_image","image_url":"https://…","detail":"auto"}`. The two are not interchangeable — more on that in the last section.

## Limits that actually bite

| | OpenAI | Claude | Gemini |
|---|---|---|---|
| Formats | PNG, JPEG, WEBP, non-animated GIF | JPEG, PNG, GIF, WebP (animations: first frame only) | PNG, JPEG, WEBP, HEIC, HEIF |
| Images per request | 1,500 | 100 for 200k-context models, 600 for all others | 3,600 files |
| Per-image ceiling | 30,000 patches after resizing — over that the request is rejected, not shrunk | 10 MB base64 (5 MB on Bedrock); 8,000×8,000 px | 20 MB total for inlined requests |
| Request ceiling | 512 MB payload | 128 MB on the first-party API | 20 MB inline; upload with the Files API above that |

One trap is buried in the Claude table: once an API request holds **more than 20 images**, a stricter per-image dimension limit applies to every image in the request, including images from earlier turns and images nested inside `tool_result` blocks. The doc's rule of thumb is to keep neither side above **3,000 px**, or stay at 20 or fewer image and document blocks.

## How each vendor counts image tokens

**Claude** slices the image into 28×28 pixel patches. Each patch is a visual token, so the cost is `⌈width / 28⌉ × ⌈height / 28⌉`. There are two resolution tiers: Claude 4.7 and later models allow a 2,576 px long edge and up to 4,784 visual tokens; everything older is capped at 1,568 px and 1,568 tokens. Larger images are downscaled, not rejected.

![OpenAI's Images and vision docs: patch-based tokenization and the model multiplier table](../../../assets/images/blog/vision-api-image-input-2.png)

*OpenAI's docs explain the 32×32 patch formula and the per-model multiplier. Screenshot December 18, 2026.*

**OpenAI** uses 32×32 patches for current models: `ceil(width/32) × ceil(height/32)`, multiplied by a per-model factor (1.2 for `gpt-6-astra`) and rounded up. With `detail: high`, `gpt-6-astra` gets a 2,500-patch budget and a 65,535 px dimension cap, and `auto` behaves like `original`. Older tile-based models (such as `gpt-4o` and `gpt-4.1`) add a base count to 512 px tiles — 85 base plus 170 per tile — while `detail: low` charges only the base.

**Gemini** is the simplest: an image is 258 tokens if both sides are ≤384 px, otherwise it is tiled into 768×768 blocks at 258 tokens each, with a crop unit of roughly `floor(min(width, height) / 1.5)`. Google's own example: 960×540 gives a 360 px crop unit, so 3×2 = 6 tiles, or 1,548 tokens.

| Image | Claude standard | Claude 4.7+ | OpenAI `gpt-6-astra` high | Gemini |
|---|---|---|---|---|
| 960×540 | 700 | 700 | 612 | 1,548 (6 tiles) |
| 1024×1024 | 1,369 | 1,369 | 1,229 | ≈1,032 (4 tiles) |
| 1920×1080 | 1,560 (downscaled to 1456×819) | 2,691 | 2,448 | — |
| 3840×2160 | 1,560 (downscaled to 1456×819) | 4,784 (downscaled to 2576×1449) | — | — |

Claude's 1920×1080 and 3840×2160 rows are copied from Anthropic's table; the two smaller rows apply its 28 px patch formula. On the OpenAI side, 1024×1024 (1,229) and 2048×2048 (3,000 tokens, table below) are documented examples; 960×540 and 1920×1080 follow its patch formula. The Gemini 1024×1024 figure is its doc's rough tile rule.

## What one image costs on Poixe

Poixe bills the model's official token price and then applies the platform discount (80% of official, i.e. 20% off) to the balance. Using the image-token counts above and the official input prices published on Poixe's price endpoint:

| Poixe model id | Official input | Image | Image tokens | Per 1,000 images, after 8折 |
|---|---|---|---|---|
| `claude-haiku-5-5` | $0.10 / 1M | 1000×1000 | 1,296 | $0.10 |
| `claude-sonnet-5-5` | $2 / 1M | 1000×1000 | 1,296 | $2.07 |
| `claude-opus-5-5` | $4 / 1M | 1000×1000 | 1,296 | $4.15 |
| `claude-opus-5-5` | $4 / 1M | 3840×2160 | 4,784 | $15.31 |
| `gpt-6.3-astra` | $8 / 1M | 1024×1024 | 1,229 | $7.87 |
| `gpt-6.3-astra` | $8 / 1M | 2048×2048 | 3,000 | $19.20 |
| `gemini-3.7-flash` | $0.75 / 1M | 960×540 | 1,548 | $0.93 |
| `gemini-4-neon` | $3 / 1M | 960×540 | 1,548 | $3.72 |

These are image-input tokens only; the text part of the prompt and the output are billed separately. Per-image cost is `tokens ÷ 1,000,000 × official price × 0.8`, cross-checked against `backend.poixe.com/api/tool/price_v2` and `api.poixe.com/v1/models` on December 18, 2026.

## The 400s this causes

- **Claude, more than 20 images in a request.** Break the stricter many-image dimension limit and you get an `invalid_request_error` whose message mentions "many-image requests" and the pixel limit. Resize to ≤3,000 px per side, or split the request.
- **Claude, `url` or `file_id` on Bedrock or Google-managed Claude.** Those platforms only accept base64 sources.
- **Claude, computer-use screenshots.** Images returned to the computer-use and browser-use toolsets are rejected rather than downscaled if they exceed the model's limit — resize them in your app first.
- **OpenAI, patch overflow.** Over 30,000 patches after the detail-level resizing rules, the request is rejected, not resized. Drop the dimensions and retry.
- **Gemini, inline size.** The 20 MB cap covers the whole request (prompt plus base64 bytes). Move to the Files API.

## Rules that save real money

1. **Resize before you upload.** Past a 1,568 px long edge on Claude's standard tier you are paying for pixels the model discards; on `gpt-6-astra`, 1024×1024 is 1,229 tokens against 3,000 for 2048×2048 — 2.4× the cost for 4× the pixels.
2. **High resolution is automatic on Claude 4.7+.** A 4K image costs 4,784 tokens against 1,560 on the standard tier. Downsample unless you need fine print or computer-use precision.
3. **Prompt order is not the same everywhere.** Claude works best with images before text; Gemini's guide says to put text before the image when sending one image with a prompt.
4. **Choose `detail` on OpenAI deliberately** — the default is `auto`, `low` on the tile-based models costs only base tokens, and on `gpt-6-astra` it squeezes the image into 512×512.
5. **Know where the gateway stops.** Poixe's docs say the four text protocols are forwarded natively with no conversion, so the image block must match the protocol you call: OpenAI-compatible `https://api.poixe.com/v1`, Anthropic Messages `https://api.poixe.com` (no `/v1`), Gemini Content `https://api.poixe.com/v1beta/models/{model}:generateContent` with `x-goog-api-key`.

## Sources

- [Claude Vision docs](https://platform.claude.com/docs/en/build-with-claude/vision)
- [OpenAI Images and vision guide](https://developers.openai.com/api/docs/guides/images-vision)
- [Gemini image understanding](https://ai.google.dev/gemini-api/docs/image-understanding)
- [Poixe docs: Base URL](https://docs.poixe.com/cn/api-reference/introduction/base-url), [protocol compatibility](https://docs.poixe.com/cn/api-reference/introduction/protocols), [pricing](https://docs.poixe.com/cn/docs/models-pricing/pricing)
- Poixe price endpoint `backend.poixe.com/api/tool/price_v2` and `api.poixe.com/v1/models` (checked 2026-12-18)
- [poixe.com/pricing](https://poixe.com/pricing)
