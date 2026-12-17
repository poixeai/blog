---
title: "Tencent's Hy Image 3.5 ships at ¥0.20 per 2K image — alpha PNGs, image sets and point-to-edit"
pubDatetime: 2026-12-17T22:12:00Z
modDatetime: 2026-12-17T22:12:00Z
description: "Tencent Hunyuan's Hy Image 3.5 is out of preview: 2K images at ¥0.20 ($0.032) through Tencent Cloud, up to 5 reference images, alpha-channel PNGs, consistent image sets and visual pointing edits — and how its price lines up with Nano Banana on Poixe AI."
tags: [tencent, hy-image, image-generation, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/hy-image-3-5-cover.png"
---

![Hy Image3.5 official release art from Tencent Hunyuan](../../../assets/images/blog/hy-image-3-5-cover.png)

*Tencent Hunyuan's official Hy Image3.5 release page, December 17, 2026. Image: hunyuan.tencent.com.*

Tencent Hunyuan shipped the production version of **Hy Image 3.5** on December 17, 2026, closing out the preview that launched in September. The headline is the price: **¥0.20 per 2K image** on the Tencent Cloud API — $0.032 on the international rate card — with input free and only the output image billed.

## What the production release adds

Three capabilities are new relative to the September preview, and all three target people who edit images for a living rather than generate one and stop:

- **Visual pointing (视觉指代).** Draw a box, brush over an area, add an arrow or a sketch, and the model edits exactly that region — no paragraph of coordinates in the prompt.
- **Transparent output (透明图).** Direct alpha-channel PNGs, plus high-precision cutouts and layer separation. Tencent says internal tests put its edge handling on hair, smoke and semi-transparent materials like glass and gauze at the top of comparable models — its own claim, not a third-party benchmark.
- **Image sets (组图).** One core idea produces a matched set: the same product in different scenes, one key visual in several colourways, a character in different expressions — or a run of storyboard frames.

The base model also keeps: text-to-image and image-to-image, up to **5 reference images** per request, several aspect ratios, a **2K** ceiling and history-aware multi-turn editing. Prompts can be written in 10-plus languages (English, Japanese, Korean, French among them), with text rendered inside the image.

![Official Hy Image 3.5 text-to-image sample: a portrait with red feather earring, from the prompt published on the release page](../../../assets/images/blog/hy-image-3-5-2.jpg)

*One of the release-page samples: a portrait generated from a long Chinese prompt specifying the framing, hair movement and red feather earring. Image: Tencent Hunyuan.*

## The numbers Tencent published

Hundreds of in-house designers ran a blind comparison against the preview build. Tencent reports **+30% overall**, broken down as +20% on text-to-image, +27% on image-to-image and close to +50% on multi-turn consistency. Its own positioning is candid: top tier domestically, well ahead of Kling Image 4.0, level with Seedream 5.5, and still behind GPT-Image 2.6 on instruction following and aesthetics.

On the agentic side, the model can decompose a finished image into a depth map, a normal map, a solid mask and a transparent layer — the raw material for an agent that turns a flat picture into an editable page or an interactive mock-up.

## Pricing, and how it compares to Nano Banana

| | Hy Image 3.5 | nano-banana | nano-banana-2 | nano-banana-pro |
|---|---|---|---|---|
| Where | Tencent Cloud API | Poixe AI (Gemini Content) | Poixe AI | Poixe AI |
| Official price | ¥0.20 / 2K image; $0.032 international | $30 / 1M image tokens ≈ $0.039 per 1024² | $60 / 1M image tokens | $120 / 1M image tokens |
| Billed on | output image only; input free | input + text + image output tokens | same | same |
| On Poixe at 8折 | not listed (checked Dec 18) | ≈ $0.031 per 1024² | — | — |
| Max output | 2K | 1K | 4K | 4K |
| Reference images | up to 5 | up to 3 | up to 14 | up to 14 |

Put simply: 20 cents buys a 2K image on Tencent's API, while a 1024² Nano Banana image costs about $0.031 after Poixe's 8折 discount — nearly the same money for a quarter of the pixels. The trade-off is reach: Nano Banana is already callable from a Poixe key in the same request as your chat and coding models, and it takes up to 14 reference images. Poixe's `/v1/models` (185 models, checked December 18) has no Tencent entry, so Hy Image 3.5 currently means opening a Tencent Cloud account. The Nano Banana line-up and per-image maths are in [Nano Banana API on Poixe AI](/blog/posts/en/nano-banana-api-guide/).

## Where to call it

The API is live on **Tencent Cloud TokenHub** and Tencent Cloud **WAND** (Media Processing MPS and VOD). The same model is already switched on inside Tencent's own products: Yuanbao, WorkBuddy, Miora, Tencent Miaosi, ima, WorkRally, OnSolo and LAP. The release post does not publish API parameter names for visual pointing or transparent output, so whether every new editing mode is exposed through the API — and how it is priced — needs checking against the Tencent Cloud docs before you build on it.

## Sources

- Tencent Hunyuan, [Hy Image3.5 正式版发布](https://hunyuan.tencent.com/research/hy-image35?langVersion=zh) (December 17, 2026; pricing table and capability list)
- 科创板日报, [腾讯混元发布图像生成模型 Hy Image3.5](https://www.cls.cn/detail/2565434) and 量子位, [腾讯混元发布 Hy Image3.5](https://www.qbitai.com/2026/12/517675.html) (December 17, 2026)
- Poixe AI, [models endpoint](https://api.poixe.com/v1/models), [pricing](https://poixe.com/pricing) and [Nano Banana API guide](/blog/posts/en/nano-banana-api-guide/) (checked December 18, 2026)
