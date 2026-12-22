---
title: "TBC mischief 2: a neuron-derived video model built on MiniMax H3, 14x faster at $0.02 per second (December 2026)"
pubDatetime: 2026-12-22T05:05:00Z
modDatetime: 2026-12-22T05:05:00Z
description: "The Biological Computing Co. launched mischief 2 on 21 December 2026: a 768p video model built on MiniMax H3 with an 'oscillatory adapter' designed from experiments on living rat neurons. It costs $0.02 per second on fal and OpenRouter — $0.10 for a five-second clip — and TBC claims a five-second clip in 4.0 s on eight H100s, 14x faster than MiniMax's reference pipeline. Specs, price table, and what the benchmark does not show."
tags: [video-models, tbc, minimax, api-pricing, model-launch]
draft: false
ogImage: "../../../assets/images/blog/tbc-mischief-2-video-model-cover.png"
---

![TBC mischief 2 product page: 'Made with neurons. Made for more.' over a generated snowy-forest flower clip](../../../assets/images/blog/tbc-mischief-2-video-model-cover.png)

*TBC's mischief 2 product page, captured 2026-12-22. The top banner reads "Generate AI video 14x faster. Five seconds for a dime." The background is a generated clip and the box below it is the prompt that produced it.*

The Biological Computing Co. (TBC), a San Francisco startup that runs experiments on living neurons and turns the findings into AI software, launched **mischief 2** on **December 21, 2026**. It is the company's second "neuron-derived" video model in under two months — mischief 1, built on Wan 2.2, arrived at the end of October — and this time the base model is **MiniMax H3**.

The headline numbers are unusually concrete for a bio-flavored AI launch: **$0.02 per second** of 768p video with audio, and a claimed **14x speedup** over MiniMax's released H3 pipeline. Here is what was actually published, and which parts are TBC's own benchmarks.

## What "neuron-derived" means

TBC grows rat cortical neurons — about **150,000 cells per network** — on a 4,096-electrode high-density microelectrode array. In the work behind mischief 2, it stimulated two groups of cells ("hubs") with a 7 Hz rhythm and a 2 Hz rhythm, and measured the network answering with extra oscillations that neither input contained. That non-linear mixing is the cue it copied.

The product is not brain-in-a-box. TBC's own FAQ says the neurons stay in the lab; the finding became an **"oscillatory adapter"**, a lattice of coupled oscillators wrapped around each diffusion-transformer block. TBC says the layer adds **less than 0.1%** to the underlying model's parameters and is trained as a few-step distillation of the H3 teacher, replacing the usual LoRA student. The paper-style write-up, "Resonance over rank", was posted with the launch (dated 20 December 2026).

## The speed claim and its conditions

Per the press release and research post: a **five-second 768p clip with synchronized audio** generates in **4.0 seconds on eight NVIDIA H100 GPUs** — which TBC says is **14x faster** and **93% less GPU time per video** than the MiniMax H3 reference pipeline running on identical hardware. On eight B300 GPUs the same clip takes 2.2 seconds.

Read the fine print:

- The baseline is **TBC's run of MiniMax's reference pipeline** on the same hardware, not an independent benchmark or MiniMax's tuned production service.
- TBC reports its adapter "beats the standard LoRA approach on most measures of video quality" — that is a comparison against its own distillation baseline, not against H3 at full step count.
- It is still a few-step distilled model. Distillation trades diversity for per-sample quality; the post itself frames the adapter as recovering "most" of the quality that few-step distillation loses.

![Figure from TBC's research post: hubs in living cortex mapped to tokens in a video diffusion transformer](../../../assets/images/blog/tbc-mischief-2-video-model-2.webp)

*Figure from TBC's research post (20 December 2026): two neuron hubs in vitro map onto coupled tokens in a video diffusion transformer — the "oscillatory adapter" that mischief 2 runs.*

## mischief 2 specs and price

Everything below is from TBC's product page, the fal API page and OpenRouter's model page, checked 2026-12-22.

| Item | Detail |
|---|---|
| Base model | MiniMax H3 + TBC oscillatory adapter |
| Output | 768p, 24 fps, landscape or portrait |
| Clip length | 5, 10 or 15 seconds |
| Audio | Synchronized audio included |
| Modes | Text-to-video; image-to-video with a first frame and optional last frame |
| Price | **$0.02 per generated second** (768p, with or without audio) |
| Where | fal, OpenRouter, app.tbc.co |

| Clip | Cost |
|---|---|
| 5 s | $0.10 |
| 10 s | $0.20 |
| 15 s | $0.30 |
| 60 s (four 15 s clips) | $1.20 |
| 1,000 × 5 s clips | $100 |

TBC's app also offers the **first 25 clips free**. On OpenRouter the model is listed at $0.02/second, and its docs note that `tbc/mischief-2` is not available through EU in-region routing.

## The catch: 768p and 15 seconds

$0.02 a second is cheap for video with audio — a dollar buys about 50 seconds of footage — but mischief 2 is a short-form specialist. It tops out at **768p** and **15 seconds**, while the Chinese video models that shipped in mid-December pushed a single generation to 30–60 seconds at up to 1080p or 4K (Kling 4.5 Preview, PixVerse V7, Seedance 2.6). If you need one continuous 45-second shot or 4K masters, this is not that model. If you need a lot of 5–15 second social clips for as little as possible, the arithmetic is hard to argue with.

One more practical note: as of 2026-12-22, Poixe AI's public `GET https://api.poixe.com/v1/models` list (186 model IDs, billed at official price × 0.8 with a $5 minimum top-up) contains **no video model IDs** — checking for kling, seedance, veo, sora, pixverse and hailuo returns nothing — so if your text or image pipeline already runs on one Poixe key, video generation is still a separate fal or OpenRouter bill.

## Is it worth trying?

If you make short ads, social clips or storyboards at volume, $0.10 per five-second generation and 25 free clips in the TBC app is a low-cost experiment; the interesting question is whether the oscillatory adapter holds up on the shots you care about, not whether the brand's neuron story is real. The technical post is public, the benchmark is reproducible in principle, and the model is one API call away on two providers. For longer or higher-resolution work, stay with the 30–60 second models that launched in the past week.

## Sources

- [TBC press release: The Biological Computing Co. Launches mischief 2 (21 December 2026)](https://www.tbc.co/press-releases/the-biological-computing-co-launches-mischief-2-delivering-14x-faster-ai-video-generation-through-discoveries-from-living-neurons)
- [TBC research post: Resonance over rank (20 December 2026)](https://www.tbc.co/post/biological-oscillatory-dynamics-maintain-quality-in-few-step-video-generation)
- [TBC mischief 2 product page](https://www.tbc.co/product/mischief-2) and [TBC homepage FAQ](https://www.tbc.co/)
- [fal API page for tbc/mischief-2 (pricing and specs)](https://fal.ai/models/tbc/mischief/mischief-2/image-to-video/api)
- [OpenRouter model page for tbc/mischief-2](https://openrouter.ai/tbc/mischief-2) and [llms.txt](https://openrouter.ai/tbc/mischief-2/llms.txt)
- [Poixe AI model list](https://api.poixe.com/v1/models), [Poixe pricing](https://poixe.com/pricing)
