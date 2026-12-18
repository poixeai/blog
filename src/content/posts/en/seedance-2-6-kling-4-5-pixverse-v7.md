---
title: "Seedance 2.6 vs Kling 4.5 Preview vs PixVerse V7 vs HappyWan: the 45–60 second video model race, priced per second (December 2026)"
pubDatetime: 2026-12-18T07:25:00Z
modDatetime: 2026-12-18T07:25:00Z
description: "In five days Chinese video models stretched a single generation from 30 to 45–60 seconds: Seedance 2.6 (4K flagship, API not open yet), Kling 4.5 Preview (45s, 480p draft mode), PixVerse V7 (60s beta, $0.142/s at 1080p) and HappyWan (45s, 70 references, $0.165/s). Specs, API status and per-minute costs compared."
tags: [video-models, seedance, kling, pixverse, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/seedance-2-6-kling-4-5-pixverse-v7-cover.jpg"
---

![Kling 4.5 Preview announcement cover](../../../assets/images/blog/seedance-2-6-kling-4-5-pixverse-v7-cover.jpg)

*Kling's launch banner for 4.5 Preview, posted December 14, 2026. Image: Kling AI.*

Between December 14 and 16, three Chinese labs and Alibaba's cloud arm all shipped video models that push a single generation past 30 seconds: Kuaishou's **Kling 4.5 Preview** (45s), **PixVerse V7** (60s in beta), ByteDance's **Seedance 2.6** (30s per pass, extendable) and Alibaba Cloud's **HappyWan** (45s). They do not all work the same way, they are not all callable today, and only two publish a per-second API rate. Here is the comparison, built from vendor pages read on December 18, 2026.

## What shipped this week

| Model | Announced | Single pass | Resolutions | Reference inputs | API today |
|---|---|---|---|---|---|
| Kling 4.5 Preview | Dec 14 | up to 45s | 480p draft, 1080p final | start/end frames | Select enterprise and developers; MCP and CLI |
| PixVerse V7 | Dec 15 | up to 60s (beta) | 480p, 720p, 1080p, 2K | 30 images, 5 videos, 5 audio | Live on PixVerse API |
| Seedance 2.6 / 2.6 Flash | Dec 16 | 4–30s, 24fps | Flagship 720p/1080p/4K; Flash 720p/1080p | Flagship 30 images + 10 videos + 10 audio | "Soon" — model cards marked coming soon |
| HappyWan | Dec 8 | 2–45s, 24fps | 480P, 720P, 1080P | up to 70: 50 images, 10 videos, 10 audio | Live on Alibaba Cloud Model Studio |

## Seedance 2.6: 30 seconds and two tiers, not callable yet

ByteDance unveiled Seedance 2.6 at the Volcano Engine FORCE conference in Shanghai on December 16, in a **Flagship** and a **Flash** version. The headline specs from the Dreamina product page: 4–30 seconds per generation at 24 fps, 720p / 1080p / native 4K on Flagship and 720p / 1080p on Flash — which makes Flash the real upgrade, since 2.5 Flash topped out at 720p. 480p is gone from the price list. Flagship accepts up to 50 reference files (30 images, 10 videos, 10 audio), and the model covers five routes: text-to-video, first/last-frame image-to-video, reference-to-video, video edit and video extend, with synchronised native audio.

Two things are still missing on December 18: **the API and the price**. Volcano Engine said the API would open "soon", and both the Volcano Ark and BytePlus ModelArk cards were still marked coming soon at launch. The BytePlus model card carries an *estimate* for a 5-second 16:9 clip: about **$1.22** at 720p on Flagship and **$0.80** on Flash ($3.01 / $1.99 at 1080p, $4.86 at 4K) — an estimate, not a published rate card. Volcano also previewed **Seedance 3.0 for early 2027**.

## Kling 4.5 Preview: 45 seconds, plus a cheap draft mode

Kling's preview went live for subscribers on December 14. A single generation now runs **up to 45 seconds** (Kling 4.0 stopped at 30), prompts can run to **16,000 tokens** describing shot order and pacing, and dialogue gains **18 new languages** on top of Chinese, English, Japanese, Korean, Spanish, German, Portuguese and Hindi.

The workflow feature is **Draft Mode**: try storylines and camera setups at 480p, render only the keeper in 1080p. Enterprise users with a fixed storyboard get a **Precision Mode** via the API. Access is narrower than the other three: subscribers on Kling's apps, plus API access for select enterprise customers and developers, with MCP and CLI support. Kling published **no per-second rate** alongside the preview and says the full 4.5 is still being refined.

![PixVerse V7 launch banner](../../../assets/images/blog/seedance-2-6-kling-4-5-pixverse-v7-2.jpg)

*PixVerse V7 launched December 15 with a 60-second beta mode. Image: PixVerse.*

## PixVerse V7: 60 seconds in beta, with published rates

PixVerse V7 launched on December 15 and is the only one here that both ships a minute-long take and lists its API prices. The 60-second mode is a **beta**: one pass, native audio, up to **40 shots**, output up to **2K**, with timestamp cues at **0.1-second** granularity (`[0.5s]`) for cuts, actions and dialogue. Reference inputs: up to 30 images, 5 video clips and 5 audio clips. PixVerse says V7 ranked first in text-to-video and tied for first in image-to-video on Artificial Analysis as of December 15 — a vendor statement dated the launch day, not an independent test.

API rates (225 credits = $1, billed per second of output; audio on or off costs the same, reference images and audio are free):

| Output | Per second | 10 seconds |
|---|---|---|
| 480p | $0.036 | $0.36 |
| 720p | $0.071 | $0.71 |
| 1080p | $0.142 | $1.42 |
| 2K | $0.267 | $2.67 |

One catch: if you feed a reference **video**, its duration is added to the billable seconds (rounded up once). A 5.3-second reference plus 10 seconds of output at 720p is billed as 16 seconds, about $1.14.

## HappyWan: 45 seconds and 70 references on Alibaba Cloud

Alibaba's HappyWan is an all-in-one reference model on Model Studio (Bailian) supporting text-to-video, image-to-video (first frame, last frame, both), reference-to-video, video edit and video extension. It generates **2–45 seconds** at 24 fps, at 480P / 720P / 1080P (1080P is the default), and accepts up to **70 reference inputs**: 50 images, 10 videos, 10 audio clips. Two IDs exist — `happywan` and the faster `happywan-prime`.

It is the most transparent on money: both input video and output video are billed **per second**, at the output resolution's rate. On the international deployment that is **$0.041256 / $0.082513 / $0.165025** per second for 480P / 720P / 1080P. Turning audio on or off changes nothing.

## What a minute costs

Per 60 seconds of output, at published or estimated rates:

| Model | 480p | 720p | 1080p | Top tier |
|---|---|---|---|---|
| HappyWan (published) | $2.48 | $4.95 | $9.90 | — |
| PixVerse V7 (published) | $2.16 | $4.26 | $8.52 | $16.02 (2K) |
| Seedance 2.6 Flash (BytePlus estimate) | n/a | $9.59 | $23.92 | — |
| Seedance 2.6 Flagship (BytePlus estimate) | n/a | $14.64 | $36.16 | $58.32 (4K) |
| Kling 4.5 Preview | not published | — | — | — |

PixVerse V7 at 1080p is the cheapest verified per-second rate of the four, at roughly **$8.52 a minute**. HappyWan at 1080p is $9.90. Seedance 2.6 is in another bracket on the BytePlus estimate, and you cannot buy it yet anyway.

## What to actually pick

- **Need an API today, at the lowest 1080p price:** PixVerse V7. The 60-second mode is beta, so keep production clips shorter until it settles.
- **Need long outputs with heavy reference material:** HappyWan, the only one advertising 50 image references and a documented async API.
- **Iterate a lot:** Kling 4.5 Preview's 480p draft is designed for that, but API access is selective and there is no public rate.
- **Want 4K or the newest Seedance:** wait for the API to open; the 30-second limit also means longer scenes are chained, not single-pass.

And note what all four share: the input video counts toward the bill on PixVerse and HappyWan, multi-round extension means multi-round billing, and nothing here has been independently benchmarked except PixVerse's own ranking claim.

## If you only need the script

None of these video models is on Poixe AI yet — the model list at `https://api.poixe.com/v1/models` (185 models on December 18) has no Seedance, Kling, PixVerse or HappyWan ID. If the work around generation is the bottleneck — scripting, shot lists, prompt rewrites — that still runs through a text model: one Poixe key at 8.0 折 covers Claude, GPT, Gemini and Qwen, OpenAI-compatible on `https://api.poixe.com/v1` with a $5 minimum top-up.

## Sources

- PixVerse V7 launch post (Dec 15, 2026): https://pixverse.ai/en/blog/pixverse-unveils-v7
- PixVerse API pricing (V7 per-second rates, billing rules): https://docs.platform.pixverse.ai/pixverse-api-pricing-2394995m0
- Kling 4.5 Preview announcement (Dec 14, 2026): https://kling.ai/blog/kling45preview-is-now-live-subscribers-get-early-access
- HappyWan model information and prices (Alibaba Cloud Model Studio): https://www.alibabacloud.com/help/en/model-studio/happywan
- HappyWan video generation API reference (duration, resolutions, 70 references): https://www.alibabacloud.com/help/zh/model-studio/happywan-video-generation-api-reference
- People's Daily / Global Times, Chinese AI video models roll out new releases (Dec 18, 2026): https://en.people.cn/n3/2026/1218/c90000-20530770.html
- Xinhua on the Volcano Engine FORCE launch of Seedance 2.6 (Dec 16, 2026): https://news.cn/tech/20261216/7e9247ce38114fc1bdc0d2569e20eefe/c.html
- Seedance 2.6 product page (Dreamina): https://dreamina.capcut.com/seedance/seedance-2-6
- Poixe AI model list and pricing: https://api.poixe.com/v1/models · https://poixe.com/pricing
