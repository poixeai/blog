---
title: "Nano Banana 3 API pricing: $0.0336 a 1K image, no free tier, model ID gemini-nano-banana-3 (2026)"
pubDatetime: 2026-12-21T14:20:00Z
modDatetime: 2026-12-21T14:20:00Z
description: "Nano Banana 3 (gemini-nano-banana-3) is paid-tier only: $1.50 input, $7.50 text output and $30 per 1M image tokens — $0.0336 for a 1K image, $0.3402 for 8K, batch at half. The exact REST call, the maxOutputTokens 400 trap, and what the Banana lineup costs on Poixe AI at 20% off list."
tags: [nano-banana, gemini, image-generation, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/nano-banana-3-api-pricing-cover.png"
---

![Six transparent-background sticker examples generated with Nano Banana 3](../../../assets/images/blog/nano-banana-3-api-pricing-cover.png)

*Nano Banana 3 transparent-background examples from Google's December 8 launch post. The checkerboard is the alpha channel, not a design choice. Image: Google blog.*

Google released **Nano Banana 3** on **December 8, 2026** as a paid-only Gemini API model, and four days later it was already the most-asked image API question of the month: what does it cost per picture, what is the model ID, and is there a free tier. The short answers: **$0.0336 for a 1K image**, the ID is **`gemini-nano-banana-3`**, and **no**.

![Google Cloud developer guide hero for Nano Banana 3 showing the Interactions API call](../../../assets/images/blog/nano-banana-3-api-pricing-2.png)

*Google Cloud's developer guide art: one `client.interactions.create` call with `image_size`, SVG layering, a transparent cutout and a mask-based edit. Image: Google Cloud blog.*

## Nano Banana 3 API pricing (Gemini Developer API, USD per 1M tokens)

| Item | Standard | Batch (50% off) |
|---|---|---|
| Input (text / image / video) | $1.50 | $0.75 |
| Output (text and thinking) | $7.50 | $3.75 |
| Output (images) | $30.00 | $15.00 |
| 1K image, 1024×1024 (1,120 tokens) | **$0.0336** | $0.0168 |
| 2K image, 2048×2048 (1,680 tokens) | $0.0504 | $0.0252 |
| 4K image, 4096×4096 (3,780 tokens) | $0.113 | $0.0567 |
| 8K image, 8192×8192 (11,340 tokens) | $0.3402 | $0.1701 |

Layered SVG output is not a separate SKU: it is billed at the same text ($7.50) and image ($30) output rates. Search grounding is shared across all Gemini 3-and-newer models: 5,000 free image-search queries a month, then $14 per 1,000, with a 1,500-request daily cap. **There is no free tier for the API** — Gemini app users get Nano Banana 3, the developer API does not.

## What the money buys

Nano Banana 3 is the "precision" release: native alpha transparency (real RGBA PNGs), layer decomposition (split a flat image into 3 to 6 full-canvas PNG layers in one call, with the hidden background filled in), object segmentation, pixel-aligned depth and normal maps, direct upsampling to 2K/4K/8K, hard mask edits where white pixels are the only area the model may touch, and editable layered SVG with live `<text>` nodes. Resolution is 1K by default, and thinking is configurable at `minimal`, `medium` (default) or `high`.

Per 100 images at standard rates: **$3.36** at 1K, **$5.04** at 2K, **$11.30** at 4K, **$34.02** at 8K. Thinking tokens land on the text-output line, so `high` thinking adds cost on top of the picture. Batch halves the bill if you can wait.

## The call, as documented

Nano Banana 3 is documented on both the Interactions API and `generateContent`. The Interactions request is a plain POST:

```bash
curl -s -X POST "https://generativelanguage.googleapis.com/v1beta/interactions" \
  -H "x-goog-api-key: $GEMINI_API_KEY" \
  -H "Content-Type: application/json" \
  -H "Api-Revision: 2026-05-20" \
  -d '{
    "model": "gemini-nano-banana-3",
    "input": [{"type": "text", "text": "A die-cut sticker of a retro rocket, transparent background"}],
    "generation_config": {"thinking_level": "medium"},
    "response_format": {"type": "image", "mime_type": "image/png", "aspect_ratio": "1:1", "image_size": "1K"}
  }'
```

The response carries the image as base64 inside the `steps[]` blocks of type `model_output`; for a layer decomposition you loop those blocks and write each one out in z-order, layer 0 being the opaque background with the others on transparent PNG.

## The traps, in order of how much they cost you

- **The model ID is not the obvious one.** Google now ships brand IDs for this family (`gemini-nano-banana-3`, `gemini-nano-banana-2.1`) alongside older code IDs (`gemini-3.1-flash-image`, `gemini-3-pro-image`, `gemini-3.1-flash-lite-image`). Hard-coding `gemini-3-pro-image` gets you Nano Banana Pro at $0.134 a 1K image, four times the price of Nano Banana 3 for a different model.
- **Don't send `maxOutputTokens`.** The image-generation docs state plainly that Nano Banana models do not support `generation_config.max_output_tokens` — it does not cap image tokens or billed output, and setting it can produce incomplete or failed requests. Use `thinking_level` and `image_size` instead. A Google staff reply on the developer forum says on `gemini-nano-banana-3` it returns `400 INVALID_ARGUMENT`.
- **The old cheap banana is on a clock.** `gemini-2.5-flash-image` is deprecated and shuts down March 15, 2027; Google points migrations at Gemini 3.1 Flash Lite Image. If your code still calls the original Nano Banana, that bill and that ID are both temporary.
- **Watch the per-image table when comparing.** Per 1K image, Google's list is $0.039 for Nano Banana (2.5 Flash Image), $0.067 for Nano Banana 2, $0.134 for Nano Banana Pro — and $0.0336 for Nano Banana 3, Nano Banana 2.1 and Nano Banana 2 Lite. The newest model is also the cheapest one at 1K.

## What this costs on Poixe AI today

Poixe AI keeps the official price structure and applies an 8/10 discount on top, so the last column below is what a top-up actually pays for a 1K image (1,120 tokens; 1,290 for the older banana). Numbers are the `price_v2` snapshot from **2026-12-21**:

| Poixe alias | Official model | Input $/1M | Image output $/1M | 1K image at 20% off |
|---|---|---|---|---|
| `nano-banana` | Gemini 2.5 Flash Image | 0.30 → 0.24 | 30 → 24 | ~$0.031 |
| `nano-banana-2` | Gemini 3.1 Flash Image | 0.50 → 0.40 | 60 → 48 | ~$0.054 |
| `nano-banana-pro` | Gemini 3 Pro Image | 2.00 → 1.60 | 120 → 96 | ~$0.108 |
| — | `gemini-nano-banana-3` | 1.50 | 30 | not listed yet |

**Nano Banana 3 itself is not on Poixe as of 2026-12-21.** `/v1/models` returned 186 IDs that day (about 106 of them free, top-ups from $5) and the only banana entries were `nano-banana`, `nano-banana-2`, `nano-banana-pro`, plus the raw `gemini-3-pro-image` and `gemini-3.1-flash-image` IDs. The Gemini Content endpoint on Poixe is `https://api.poixe.com/v1beta/models/<model>:generateContent` with `x-goog-api-key`, the same request shape the docs use for the older bananas, so if Nano Banana 3 is added the alias will show up in `/v1/models` before it shows up in any blog post.

For now the practical split: use the Gemini API directly (or AI Studio) if you need Nano Banana 3's transparency and layer output, and use Poixe's `nano-banana-pro` or `nano-banana-2` if you want one key for text and images at 20% below list. The two are not interchangeable on quality — 3 is the newest and, at 1K, the cheapest per image.

## Sources

- Google AI — Gemini API changelog, December 8, 2026 (Gemini Nano Banana 3 GA): https://ai.google.dev/gemini-api/docs/changelog
- Google AI — Gemini Developer API pricing (Nano Banana 3, 2.1, 2, Lite, Pro): https://ai.google.dev/gemini-api/docs/pricing
- Google AI — Nano Banana image generation guide (parameters, thinking levels, `max_output_tokens` note): https://ai.google.dev/gemini-api/docs/image-generation
- Google blog — Nano Banana 3 brings precise creative control to your images (December 8, 2026): https://blog.google/innovation-and-ai/models-and-research/gemini-models/nano-banana-3/
- Google Cloud blog — Developer's guide to Nano Banana 3: https://cloud.google.com/blog/topics/developers-practitioners/devs-guide-to-nano-banana-3
- Google AI Developers Forum — reply on `maxOutputTokens` and Nano Banana 3: https://discuss.ai.google.dev/t/does-maxoutputtokens-cap-all-billable-output-for-nano-banana-2-1/208110
- Poixe AI docs — Gemini Content protocol and model naming: https://docs.poixe.com/en/api-reference/text-api/google-gemini-content/overview , https://docs.poixe.com/en/api-reference/introduction/model-naming
- Poixe AI price snapshot and model list queried 2026-12-21: https://api.poixe.com/v1/models , https://backend.poixe.com/api/tool/price_v2 , https://poixe.com/pricing
