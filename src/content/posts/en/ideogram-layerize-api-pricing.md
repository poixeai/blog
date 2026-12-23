---
title: "Ideogram API pricing 2026: 4.6 Layerize costs $0.04 an image + $0.03 a layer, capped at $0.94"
pubDatetime: 2026-12-23T04:15:00Z
modDatetime: 2026-12-23T04:15:00Z
description: "Ideogram's new Layerize endpoint bills per image plus per foreground layer. Here is the real math at 1, 3, 8 and 30 layers, who decides the layer count, what the legacy Layerize endpoints cost, and where a normal image model is cheaper."
tags: [ai-image, api-pricing, ideogram]
draft: false
ogImage: "../../../assets/images/blog/ideogram-layerize-api-pricing-cover.png"
---

![Ideogram 4.6 Layerize API benchmarks section: ~37 s per 2K image, $0.28 for 8 foreground layers, 100% of requests returned layers](../../../assets/images/blog/ideogram-layerize-api-pricing-cover.png)

*Ideogram's own 4.6 Layerize model page, captured 2026-12-23. The comparison numbers against Nano Banana 3 and Seedream 5.5 are Ideogram's, from its own 75-image test.*

Ideogram released **4.6 Layerize** on December 22, 2026, and it is a different kind of product from a text-to-image model. You upload one finished, flat image — a poster, a product ad, a cover — and it returns a background plus separate transparent layers for each object, with positions and stacking order. Turn on editable text and headlines come back as SVG text layers with words, font, size and colour.

Because the output is not one image but N images, the price is not one number either. Here is what the API actually costs, checked against Ideogram's docs and pricing page on December 23, 2026.

## What the Layerize API costs

The public rate is **$0.04 per image, including the background, plus $0.03 for each foreground layer returned**. Billing stops after 30 foreground layers, which fixes the maximum at $0.94 per request. Ideogram's model page states the same rates apply at 1K and 2K.

| Foreground layers | Total per image | Where the number comes from |
| --- | --- | --- |
| 0 (background only) | $0.04 | Base rate |
| 1 | $0.07 | $0.04 + $0.03 |
| 3 | $0.13 | fal's docs example |
| 8 | $0.28 | Ideogram's headline example; 1,000 ads = $280 |
| 30 | $0.94 | Billing cap |
| 31+ | $0.94 | Billing stops at 30 layers |

The endpoint is `POST https://api.ideogram.ai/v2/design/layerize/ideogram-4-6`, multipart form, authenticated with an `Api-Key` header. You send `image` (JPEG, PNG or WebP up to 50 MB) and an optional `prompt`; leave the prompt out and the model picks the layers itself. `editable_text=true` switches text to editable layers.

## Who decides how many layers you pay for

The model does, and that is the part most cost estimates miss. Runware's partner documentation for the same model puts it plainly: Layerize decides how many layers come back, **with a maximum of 130**, and each one is billed **up to 30 per request** — and the count can change between two runs of the same image.

That means a "one ad" budget is not really $0.28 unless you control the layer count. Runware's suggested fix is to name what you want separated in the prompt, so everything else stays in the background. For text, each line becomes its own SVG layer, but a block of several lines is billed as one layer.

One more subtlety: the boxes and layer positions are measured against **the background that comes back**, which can differ in size from your input. If you place layers back onto the original file, you have to scale by the width ratio between the two.

## Other Layerize prices on the same page

Ideogram's API price list (marked "prices as of December 22, 2026") still carries older decomposition routes, and they are cheaper per call because they do less:

| Endpoint | What it does | Price |
| --- | --- | --- |
| `/v2/design/layerize/ideogram-4-6` (new) | Objects + background + optional editable text | $0.04 + $0.03/layer, $0.94 cap |
| Layerize text, `/v2/design/layerize/ideogram-3` | Text-only layer separation | $0.09 per image |
| Legacy v1 Layerize | Older layer separation endpoint | $0.09 per image |
| Generate + Layerize 3.0 Turbo / Default / Quality | Generate then split | $0.12 / $0.15 / $0.18 |
| Regular Ideogram 4.6 generation | Text-to-image | from $0.008 per image |

## API key, limits, and the "free" question

- **Key:** create one in the Ideogram developer console and send it as the `Api-Key` header. No `Authorization: Bearer` prefix.
- **Free tier:** Ideogram's pricing page says pay-as-you-go starts at **$10, at 1 cent a credit**, and credits stay valid 365 days. It also states plainly: "We don't offer free trials for subscription plans." There is no documented free API allowance for Layerize.
- **Rate limit:** 10 in-flight requests by default; ask for volume pricing if you need more.
- **Async:** pass `async=true` or a `webhook_url` and poll `GET /v2/generations/{generation_id}` until `completed`.
- **Price quote without billing:** `dry_run=true` validates and prices a request without generating, storing or billing — the 4.6 API reference documents the response as a `PriceQuote` object.

That last point matters more than it sounds. Ideogram's own API reference for the direct 4.6 route describes the dry-run quote but does not print a fixed list price on the endpoint page; the $0.04 + $0.03 figures are what the model page and partner pages (fal, Runware) state. Before a large batch, run one `dry_run` and keep the quote.

## Honest caveats

- **The background is a reconstruction, not a recovery.** The model has to guess what each object covered. Ideogram's FAQ says to check shadows and fine details before publishing, especially where one object covers most of another.
- **Text it cannot rebuild stays in the image.** Editable text is best-effort; anything Ideogram cannot reconstruct remains rasterised.
- **No guaranteed full-design SVG.** Individual text layers have `svg_url` (a link that expires); the whole design's `svg_url` is not guaranteed.
- **The benchmark table is vendor-reported.** Ideogram tested 75 images at 2K, got layers back for 75 (Nano Banana 3: 72, Seedream 5.5: 70), and the timings come from separate runs; its own footnote says the numbers "do not establish a head-to-head speed ratio".

![Ideogram 4.6 Layerize API reference page showing the POST /v2/design/layerize/ideogram-4-6 endpoint and request example](../../../assets/images/blog/ideogram-layerize-api-pricing-2.png)

*The developer reference for `POST /v2/design/layerize/ideogram-4-6`, captured 2026-12-23: multipart upload, optional prompt, `editable_text`, and the returned layer document.*

## If you need generation, not decomposition

Layerize does not generate an ad; it takes one apart. Poixe AI ([poixe.com](https://poixe.com)) does not carry Ideogram models as of the 2026-12-23 `/v1/models` snapshot (188 IDs), but it does serve Gemini's image models on the same OpenAI- or Anthropic-compatible key, at 20% off official USD list:

| Poixe model ID | Image-output price, official per M tokens | After 20% off |
| --- | --- | --- |
| `gemini-2.5-flash-image` / `nano-banana` | $30 | $24 |
| `gemini-3.1-flash-image` / `nano-banana-2` | $60 | $48 |
| `gemini-3-pro-image` / `nano-banana-pro` | $120 | $96 |

These are token-priced image models, not per-image products: a request is billed in image-output tokens, so per-image cost depends on resolution and how many tokens the response returns. The base URL is `https://api.poixe.com/v1` for OpenAI-compatible clients, the minimum top-up is $5, and about 106 models carry daily free quotas. Check the current numbers in `https://backend.poixe.com/api/tool/price_v2` or on [poixe.com/pricing](https://poixe.com/pricing).

The practical split: generate or edit the flat image on whichever model you already pay for, then run Layerize only on the images that actually need layers, with a prompt that names the layers you want. At $0.03 a layer, a prompt is cheaper than an unbounded decomposition.

## Sources

- Ideogram 4.6 Layerize model page: https://ideogram.ai/models/ideogram-4.6-layerize (captured 2026-12-23)
- Ideogram API reference, Layerize a design with Ideogram 4.6: https://developer.ideogram.ai/api-reference/images/layerize/ideogram-4-6
- Ideogram API pricing: https://ideogram.ai/pricing/api/ ("prices as of December 22, 2026")
- Runware docs, Ideogram 4.6 Layerize: https://runware.ai/docs/models/ideogram-4-6-layerize
- fal.ai, Ideogram V4.6 Layerize API: https://fal.ai/models/ideogram/v4.6/layerize/api
- Poixe AI model list and price snapshot: https://api.poixe.com/v1/models, https://backend.poixe.com/api/tool/price_v2 (2026-12-23)
