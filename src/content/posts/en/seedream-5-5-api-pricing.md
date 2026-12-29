---
title: "Seedream 5.5 API pricing: ¥0.13–0.52 per output image plus ¥0.05 per input — a 2K edit is about ¥0.28 (December 2026)"
pubDatetime: 2026-12-29T18:20:00Z
modDatetime: 2026-12-29T18:20:00Z
description: "ByteDance's Seedream 5.5 API on Volcano Ark is billed per image, not per token: ¥0.05 per reference image and ¥0.13/¥0.23/¥0.52 per output image by pixel tier. The exact table, worked costs for 1K, 2K and 4K, layer-split billing, the 50 IPM limit, and where the 'less than half of 5.0 Pro' claim comes from."
tags: [seedream, bytedance, image-generation, api-pricing, volcano-ark]
draft: false
ogImage: "../../../assets/images/blog/seedream-5-5-api-pricing-cover.png"
---

![ByteDance Seed's official Seedream 5.5 landing page](../../../assets/images/blog/seedream-5-5-api-pricing-cover.png)

*The official Seedream 5.5 page on research.doubao.com, captured 2026-12-30.*

Seedream 5.5 is ByteDance Seed's image model from November 9, 2026, and it is the rare image API that is **not** billed per token. Volcano Ark charges per picture: a fixed price for each input image, and a price for each output image that depends on how many pixels it has. Once you read the pixel tiers, the "¥0.28 a 2K edit" number in the Chinese press makes sense — and so does the case where it's not cheap at all.

## What Seedream 5.5 is

Announced on November 9, 2026, with three upgrades over Seedream 5.0 Pro:

- **Multi-round editing that holds up.** Non-edited regions are preserved pixel-for-pixel across up to 100 consecutive edits; no colour shift, no slow drift in fine detail.
- **Native RGBA output.** Transparent and semi-transparent images with a real alpha channel, so generated elements drop straight into a design file.
- **Better realism and small text.** Less of the plastic look, and denser small text renders far more accurately.

The API model ID on Volcano Ark is `doubao-seedream-5-5-261028`, called at `POST https://ark.cn-beijing.volces.com/api/v3/images/generations`. There is also a **layer decomposition** mode: one image in, up to 1 base image plus 99 layers out.

![The ByteDance Seed blog announcing Seedream 5.5 on 9 November 2026](../../../assets/images/blog/seedream-5-5-api-pricing-2.png)

*ByteDance Seed's launch post (2026-11-09) listing the three upgrades: 100-round editing, native RGBA, and clearer small text.*

## The price list

Volcano Ark's model price page, checked 2026-12-30. All prices are CNY per image, tax aside:

| Model | Input image | Output image |
|---|---|---|
| **Doubao-Seedream-5.5** | ¥0.05 | ≤2.61M px: **¥0.13** · 2.61–4.63M px: **¥0.23** · 4.63–8.30M px: **¥0.52** |
| Doubao-Seedream-5.0-pro | first free, then ¥0.02 | single-image: ≤2.61M ¥0.30 · >2.61M ¥0.60; layer split: ¥0.15 / ¥0.30 |
| Doubao-Seedream-5.0-flash | free | ¥0.12 |
| Doubao-Seedream-4.0 | free | ¥0.20 |

The billing formula on the same page:

```text
cost = Σ(input images × ¥0.05)
     + Σ(output images × tier price by pixel count)
```

Images that fail moderation or otherwise don't come out are not charged.

## What a real request costs

Pixel count decides the tier, so the same model ranges from 13 to 52 fen per image. Worked examples with one reference image:

| Request | Pixels | Output tier | Total |
|---|---|---|---|
| 1K edit (1024×1024) | 1.05M | ¥0.13 | **¥0.18** |
| 2K edit (2048×2048) | 4.19M | ¥0.23 | **¥0.28** |
| 4K 16:9 edit (3840×2160) | 8.29M | ¥0.52 | **¥0.57** |
| Text-to-image, 2K | — | ¥0.23 | **¥0.23** |

At roughly ¥7.2 to the dollar, ¥0.28 is about **$0.039** an image.

## Where the "less than half of 5.0 Pro" claim comes from

At 2K square, Seedream 5.5 costs ¥0.05 + ¥0.23 = **¥0.28**. Seedream 5.0 Pro on the same request costs ¥0.60 (its output price jumps from ¥0.30 to ¥0.60 the moment you cross 2.61M pixels), with the first input image free — **¥0.60 vs ¥0.28**, which is where the "under half" line in Chinese coverage comes from (科技日报 / stdaily.com, ITHome, November 9).

But the gap is not uniform:

- At **1K**, 5.5 is ¥0.18 vs 5.0 Pro's ¥0.30 — a 40% cut, not half.
- **Seedream 5.0 Flash is still cheaper at 1K** (¥0.12, input free) if you don't need 5.5's editing consistency.
- Layer-split on 5.0 Pro is billed at ¥0.15/¥0.30 per layer rather than the single-image rate, and on 5.5 each layer is charged by its own resolution tier — 99 layers is 99 billed outputs.

## What else changes the bill

- **Reference images are charged.** 5.5 accepts up to **10 reference images**, and every one of them costs ¥0.05. A ten-reference edit at 2K is ¥0.50 + ¥0.23 = ¥0.73, more than double the single-reference case.
- **Size options.** You can pick a tier (1K / 1.5K / 2K, default 2K) or explicit width×height, within 921,600 to 8,294,400 total pixels and an aspect ratio of 1/16 to 16; 16:9 tops out at 3840×2160.
- **Rate limit.** Accounts that opened Seedream 5.5 from 21:00 on 2026-11-30 get a default **50 IPM**; older accounts were unified to the same limit on 2026-12-05.
- **A Pro tier is promised.** ByteDance said a Seedream 5.5 Pro is coming, aimed at longer context and harder creative instructions (reported by ITHome).

## Is it on Poixe AI?

No. The `/v1/models` list on 2026-12-30 had 188 IDs and none of them was a Seedream model. Poixe's image models are the Gemini/Nano Banana family, and those bill by **token**, not per picture — `nano-banana-2` is listed at $0.5 input / $3 output per million tokens (8 折 at checkout), with `nano-banana-pro` at $2 / $12. So if you want to compare, convert both to cost per finished image; Ark's per-image tiers are the simpler number to predict.

## Sources

- [ByteDance Seed: Seedream 5.5 launch post (2026-11-09)](https://seed.bytedance.com/zh/blog/more-realistic-images-more-stable-editing-across-100-rounds-introducing-seedream-5-5)
- [Seedream 5.5 product page (research.doubao.com)](https://research.doubao.com/zh/seedream5_5)
- [Volcano Ark model pricing — image generation models (checked 2026-12-30)](https://docs.volcengine.com/docs/ark/model-pricing)
- [Volcano Ark image generation API reference (size tiers, 50 IPM, layer decomposition)](https://console.volcengine.com/ark/region:cn-beijing/docs/image-generation-api)
- [ITHome: Seedream 5.5 launch, ¥0.28 per 2K edit, Pro version planned](https://m.ithome.com/html/1024379.htm)
- [Poixe AI pricing data (`price_v2`) and `/v1/models`, queried 2026-12-30](https://poixe.com/pricing)
