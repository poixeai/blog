---
title: "Grok 4.8 is now the 1.8T looped model: Musk's Christmas Eve swap and what looping actually means"
pubDatetime: 2026-12-25T10:25:00Z
modDatetime: 2026-12-25T10:25:00Z
description: "Elon Musk said on December 24, 2026 that Grok 4.8 will ship the 1.8T looped model instead of the 1.7T unlooped build he named a week earlier — with no benchmarks, model card, API ID or price. What a looped model does, what xAI has and has not said, and the Grok models you can call on Poixe AI today."
tags: [grok, xai, model-release, looped-model]
draft: false
ogImage: "../../../assets/images/blog/grok-4-8-looped-model-cover.jpg"
---

![Training loss chart posted by Elon Musk comparing an orange xGift - 1p8T curve with a white 1p7T curve and a 1p7T final reference line](../../../assets/images/blog/grok-4-8-looped-model-cover.jpg)

*The chart Musk posted with his December 18 roadmap on X: an orange `xGift - 1p8T` run against the white `1p7T` run and its `1p7T final` reference line, on a "pre-ai-coding 32k" setup. Source: [@elonmusk](https://x.com/elonmusk/status/2133743338071212488), December 18, 2026.*

Grok 4.8 changed bodies six days before it was due. On **December 24, 2026 at 22:08 UTC**, Elon Musk posted on X that xAI is going with the 1.8-trillion-parameter **looped** model for Grok 4.8 instead of the 1.7T unlooped build he had assigned to that name on December 17. By the morning of December 25 (UTC) the post had 5.3 million views and 41,600 likes.

> "We decided to go with the 1.8T looped model for Grok 4.8, as it far outperformed the 1.7T unlooped. The 1.8T is now in RL and climbing. Will release at least a beta version of it shortly after Christmas. The 3.6T looped model has started training and has a lot more unique training data. About 20 days to completion."

This is a swap, not a launch. Here is what changed between the two posts.

| Model | Musk's December 18 UTC post | Musk's December 24 post |
|---|---|---|
| 1.7T unlooped | "releases next week as Grok 4.8" — "a major improvement over Grok 4.7, but not yet a leading model" | Dropped from the 4.8 slot; no new role announced |
| 1.8T looped | "releases in about 3 or 4 weeks as Grok 4.9" | Grok 4.8, now in RL ("climbing"), at least a beta shortly after Christmas |
| 3.6T looped | "starts training on Christmas Eve" | Training started, about 20 days to completion |

Two days before the swap, in a reply on December 22, Musk had already said "the 1.8T looped model finishes training this week. It's legit." He also called the 3.6T looped model "too big to serve efficiently, but it will be a great teacher / RL evaluator".

## What a looped model is

A conventional model pushes every token through a long stack of *different* layers once. A looped model pushes the token through the **same block of layers several times**: the weights do not grow, the compute per token does. That extra compute is a trade-off — more work per answer, so a single pass costs more — which is exactly the trade-off Musk is describing when he says the 3.6T looped build is too big to serve.

There is a published, working example from the same week. NVIDIA's Nemotron Labs released **Dory2.0 4B** on December 22, 2026: 52 unique layers, a 14-layer input block, a 24-layer recurrent block executed between one and four times per request, and a 14-layer output block. The loop count is a request parameter. On the company's own numbers, going from one loop to four takes AIME25 from **74.8 to 94.6** and SWE-bench Verified from **47.1 to 65.5**, while output tokens fall 34–44% compared with one loop. The method comes from the October paper *One Model to Loop Them All: Elastic Latent Recurrence for Language Models* (arXiv 2610.12582).

That is NVIDIA's 4B model, not xAI's. xAI has published no architecture details for its looped Grok builds, so we do not know how many layers are repeated, how many passes it runs, or whether the loop count is adjustable at inference time.

## What is not public yet: almost everything that matters

Musk's "far outperformed" is a comparison from xAI's internal testing. He attached no numbers, and no outside lab has run the 1.8T build. On paper the two candidates are close — 1.8T against 1.7T, a gap of 0.1T parameters, roughly 6% — so a wide win would have to come from the repeated passes and the "much improved data" Musk has been praising since December 18.

Also unpublished as of December 25: exact beta date, benchmarks, model card, API model ID, price, and whether the beta lands in the app, the web or the API first. "Shortly after Christmas" is the only timing.

![xAI docs Models page showing GROK 4.7 marked Latest with 500k tokens context, $2.00 input and $6.00 output per 1M tokens](../../../assets/images/blog/grok-4-8-looped-model-2.png)

*xAI's docs Models page on December 25, 2026: `grok-4.7` still carries the Latest tag — 500k context, $2.00 input / $6.00 output per 1M tokens. There is no Grok 4.8 entry yet.*

## What to use in the meantime on Poixe AI

Poixe AI's model list (`https://api.poixe.com/v1/models`) returned **188 model IDs** on December 25, 2026, and the newest Grok on it is still `grok-4.7` — no `grok-4.8` yet. When xAI ships a beta ID, switching is a one-line change to the `model` field, but check the exact ID in `/v1/models` first.

`grok-4.7` on Poixe AI is the official $2.00 / $0.50 / $6.00 (input / cached input / output per 1M tokens) with the platform's current **8.0 折** applied:

| `grok-4.7` | Official | Poixe AI (8.0 折) |
|---|---|---|
| Input | $2.00 | $1.60 |
| Cached input | $0.50 | $0.40 |
| Output | $6.00 | $4.80 |
| Prompt ≥ 200K tokens (in / cached / out) | $4.00 / $1.00 / $12.00 | $3.20 / $0.80 / $9.60 |

The base URL is `https://api.poixe.com/v1` (OpenAI-compatible), the minimum top-up is $5, and requests time out at 120 seconds. A raw check:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"grok-4.7","messages":[{"role":"user","content":"hi"}]}'
```

One thing to watch if xAI prices a looped 1.8T model the way every vendor prices reasoning compute: the sticker price per token is not the bill, cost per solved task is. Dory2.0's own model card makes the same point — at two loops it lowered cost per solved task on 10 of 13 benchmarks while still charging more compute per token. Lower your assumptions about pricing until xAI publishes something.

## Sources

- Elon Musk on X, December 24, 2026 22:08 UTC: https://x.com/elonmusk/status/2136222634945790377
- Elon Musk on X, December 18, 2026 01:57 UTC (roadmap and chart): https://x.com/elonmusk/status/2133743338071212488
- Elon Musk reply on X, December 22, 2026 05:30 UTC: https://x.com/elonmusk/status/2135246488980639990
- xAI docs, Models (checked 2026-12-25): https://docs.x.ai/developers/models
- xAI docs, Grok API pricing: https://docs.x.ai/developers/pricing
- NVIDIA Nemotron Labs Dory2.0 4B model card: https://huggingface.co/nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-BF16
- *One Model to Loop Them All: Elastic Latent Recurrence for Language Models*: https://arxiv.org/abs/2610.12582
- Poixe AI model list (188 models, checked 2026-12-25): https://api.poixe.com/v1/models
- Poixe AI pricing page: https://poixe.com/pricing
- Poixe AI billing docs (official cost × platform discount): https://docs.poixe.com/en/docs/models-pricing/pricing
