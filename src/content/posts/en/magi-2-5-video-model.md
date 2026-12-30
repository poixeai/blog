---
title: "Sand.ai's MAGI-2.5 takes 70 reference inputs and keeps the ¥0.5/second price (December 2026)"
pubDatetime: 2026-12-30T08:15:00Z
modDatetime: 2026-12-30T08:15:00Z
description: "Sand.ai released MAGI-2.5 on December 30, 2026: reference material jumps from 20 to 70 inputs, clips run to 30 seconds at 1080p with audio, and the API price is unchanged at ¥0.5 per second — with a 6-折 batch tier. What the numbers look like per clip."
tags: [magi, sand-ai, video-generation, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/magi-2-5-video-model-cover.png"
---

![MAGI-2.5 official key visual](../../../assets/images/blog/magi-2-5-video-model-cover.png)

*Sand.ai's MAGI-2.5 launch visual, published with the December 30, 2026 announcement.*

Sand.ai (三呆科技) shipped **MAGI-2.5** on December 30, 2026, an upgrade to the MAGI-2 video model it open-weighted earlier this month. The headline change is input capacity — a single generation now accepts **70 reference items instead of 20** — and the company kept the price exactly where MAGI-2 was.

## What changed from MAGI-2

Sand.ai's own framing, as relayed by Chinese tech press at launch, is that MAGI-2.5 produces steadier frames in high-speed motion, more natural skin detail on faces, and audio with clearer layering and texture. It also claims better following of complex instructions, which is explicitly aimed at **agent callers**: a planning agent writes a shot list, calls the model per shot, and expects the model not to invent extra camera moves or change the framing it was told to use. The reported goal is consistency of a character's face, wardrobe and visual style across cuts.

The capacity numbers are the concrete part:

| Reference type | Limit per generation | Length rule |
|---|---|---|
| Images | Up to 50 | — |
| Video clips | Up to 10 | 2–30s each, 30s combined |
| Audio clips | Up to 10 | 2–30s each, 30s combined |
| Total | 70 items | mixed in one request |

Clips run up to **30 seconds at 1080p with synchronised audio** (Momenta Media's launch write-up), and creators can edit existing footage or extend a scene by describing the change in natural language.

## Pricing: identical to MAGI-2

| Tier | Price | Notes |
|---|---|---|
| 1080p real-time API, output | ¥0.5/second | unchanged from MAGI-2 |
| Reference image input | Free, limited time | — |
| Reference video input | ¥0.3/second of input duration | up to 30s of reference video |
| Batch API, input | ¥0.18/second | 6折 of real-time |
| Batch API, output | ¥0.3/second | 6折 of real-time |

![IT之家 report showing the reference-material limits and the price paragraph](../../../assets/images/blog/magi-2-5-video-model-2.png)

*IT之家's December 30 report, showing the reference-input limits and the unchanged price paragraph (screenshot).*

In practice that makes a 30-second real-time clip **¥15** in output, or **¥24** if you also feed it a full 30 seconds of reference video at ¥9. The same 30 seconds through the batch API costs **¥14.40** (`(0.18 + 0.3) × 30`) and is the cheaper path for anything that does not need to come back immediately.

## Where you can actually run it

- **VidMuse** (`vidmuse.cn`, `vidmuse.ai`) — the consumer-facing route Sand.ai names for individual creators; VidMuse's page advertises "70 references in one shot" and claims generation about 34% faster, which is the partner's marketing figure, not an independent benchmark.
- **JD Cloud Lingjing AIGC** — JD Cloud said it added MAGI-2.5 to its Lingjing platform on day one with API access and domestic compute.
- **Higgsfield** — the international route reported at launch alongside VidMuse.
- **Sand.ai's own platform** — the company says domestic API platforms carry the model; enterprise and developer access is handled through its open platform.

## Don't confuse MAGI-2.5 with the open weights

The open-weights story is about **MAGI-2**, not 2.5. Sand.ai released the full MAGI-2 weights — a 482B model, with a transformer around 965 GB and a reference setup of eight GPUs at roughly 240 GB each — under a community licence that requires **written permission for commercial use, even for internal evaluation**. That release does not include MAGI-2.5. We looked at the licence terms in more detail in [MAGI-2 open weights and licence](/blog/posts/en/magi-2-open-weights-license/).

## The catches

- **No independent benchmarks.** Published quality claims at launch are Sand.ai's, and the MAGI-2 open-weights card carried no quality benchmark either. "More stable" has to be tested on your own footage.
- **70 references is not 70 usable references.** Videos and audio are capped at 30 seconds *combined* per media type, so a long clip cannot be used as a style reference.
- **Batch is roughly 40% cheaper only if you can queue.** Nothing at launch suggested the batch tier is interactive.
- **Pricing came through press, not a public price page.** The number is consistent across IT之家, 36Kr and Sina's syndication of the same announcement, but we could not load a Sand.ai pricing page to cross-check it directly.
- **No relay route.** `GET https://api.poixe.com/v1/models` returned 188 IDs on 2026-12-30, and none of them is a video model — the only image IDs are the Gemini image models. If your whole setup is one API key to a relay, MAGI-2.5 is not available through it; it needs its own account and billing.

## Sources

- IT之家, [Sand.ai 发布视频模型 MAGI-2.5：参考素材从 20 增至 70 个，价格不变](https://www.ithome.com/0/104/9695.htm) (2026-12-30)
- 36Kr, [Sand.ai 发布 MAGI-2.5，价格与 MAGI-2 一致](https://www.36kr.com/p/4134330493494793) (2026-12-30)
- Momenta Media, [Sand.ai launches MAGI-2.5 video model on Higgsfield and JD Cloud](https://momenta.media/article/headline-sand-ai-launches-magi-2-5-video-model-on-higgsfield-and-jd-cloud)
- Sand.ai, [sand.ai](https://sand.ai/) (MAGI-2.5 model description)
- Hugging Face, [sand-ai/MAGI-2](https://huggingface.co/sand-ai/MAGI-2) (weights, size, licence)
- Poixe AI, [models endpoint](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing), checked 2026-12-30
