---
title: "Doubao-Seed-2.2-turbo: ¥3/¥15 per million tokens, 1M context and audio input (2026)"
pubDatetime: 2026-12-17T08:20:00Z
modDatetime: 2026-12-17T08:20:00Z
description: "ByteDance's Doubao-Seed-2.2-turbo (doubao-seed-2-2-turbo-261215) is live on Volcano Ark at ¥3.00 input / ¥15.00 output per million tokens, with 1,024K context, audio input at ¥45/M, cache hits cut to ¥0.15 and a Coze-2.2-turbo sibling. Prices, comparison with 2.1-pro and where it is listed."
tags: [doubao, bytedance, model-release, pricing]
draft: false
ogImage: "../../../assets/images/blog/doubao-seed-2-2-turbo-cover.png"
---

![Volcano Ark model pricing page with Doubao-Seed-2.2-turbo row](../../../assets/images/blog/doubao-seed-2-2-turbo-cover.png)

*Volcano Ark's 模型价格 page, 2026-12-17: Doubao-Seed-2.2-turbo sits in the second row of the standard online-inference table, next to Coze-2.2-turbo.*

ByteDance put **Doubao-Seed-2.2-turbo** on Volcano Ark this week: the model ID is `doubao-seed-2-2-turbo-261215`, it is listed in the December 2026 model release notes alongside a sister model, `coze-2-2-turbo-261215`, and the interesting part is not a price cut — the base price is identical to 2.1-turbo. It is that a 1M-token context and audio input now come at the same ¥3/¥15 rate, and cache hits got much cheaper.

## What actually shipped

From [Volcano Ark's model release announcement](https://www.volcengine.com/docs/82379/1159178) (December 2026 section, page last updated 2026-12-16):

| Model ID | Type | What it is |
|---|---|---|
| `doubao-seed-2-2-turbo-261215` | Deep-thinking LLM | Next-generation Seed model; upgrades in general agents, office and knowledge work, multimodal understanding |
| `coze-2-2-turbo-261215` | Deep-thinking LLM | The first model in the Coze series, tuned for enterprise production: coding and agent work |
| `doubao-seed-evolving` | Update | Adds audio input; understands text, images, video and audio in one model |
| `doubao-seed-world-1-0-preview-261215` | World model | Invite-only preview |
| `deepseek-v4-1-flash-261214` | Third-party | DeepSeek's Dec 14 checkpoint, plus an `economy` variant with the same weights at a lower price |

ByteDance's own release-note description for 2.2-turbo is about agent work: stable task planning and tool calling, end-to-end research, data analysis and long-document delivery, with work on inference efficiency and cost per task. It does not publish third-party benchmark scores in the announcement. The extra features that matter for developers are the 1,024K-token input band and audio as a billable input modality.

## Doubao-Seed-2.2-turbo price per million tokens

RMB per 1M tokens, standard online inference on Volcano Ark, from the [official pricing page](https://www.volcengine.com/docs/82379/1544106) checked 2026-12-17:

| Model | Non-audio input | Audio input | Cache hit (non-audio) | Cache hit (audio) | Output |
|---|---|---|---|---|---|
| Doubao-Seed-2.2-turbo | ¥3.00 | ¥45.00 | ¥0.15 | ¥2.25 | ¥15.00 |
| Coze-2.2-turbo | ¥3.00 | ¥45.00 | ¥0.15 | ¥2.25 | ¥15.00 |
| Doubao-Seed-2.1-pro | ¥6.00 | — | ¥1.20 | — | ¥30.00 |
| Doubao-Seed-2.1-turbo | ¥3.00 | — | ¥0.60 | — | ¥15.00 |
| Doubao-Seed-2.1-lite | ¥0.80 | ¥12.00 | ¥0.16 | ¥2.40 | ¥2.70 |

A few details that the table hides:

- **Cache storage is billed separately** at ¥0.017 per million tokens per hour, for all of these models.
- **Lower-priority / batch inference is half price**: ¥1.50 input, ¥22.50 audio input, ¥7.50 output (cache hits stay at ¥0.15 / ¥2.25).
- **The context band is printed as `[0, 1024]`K** for 2.2-turbo — up from `[0, 256]`K on 2.1-turbo. That is the difference between 256K and 1M tokens of input at flat rates.

## What it changes against 2.1-pro and 2.1-turbo

Compared with **2.1-pro**, text input and output are both halved (¥6/¥30 → ¥3/¥15) and the non-audio cache-hit rate drops from ¥1.20 to ¥0.15 — a 87.5% cut on cached input. Compared with **2.1-turbo**, the headline price is the same but the context window quadruples to 1,024K and the cache-hit price drops from ¥0.60 to ¥0.15 (75% cheaper). There is no audio line item for either 2.1 model, so audio input is a new capability, not a discount.

Two worked examples at standard online rates:

| Request | Calculation | Cost |
|---|---|---|
| 1M fresh input + 200K output | ¥3.00 + 0.2 × ¥15.00 | ¥6.00 |
| 10M input with 90% cache hits + 500K output | 1M × ¥3.00 + 9M × ¥0.15 + 0.5M × ¥15.00 | ¥11.85 |

The second row is the case ByteDance is pricing for: long, repetitive prompts — a codebase, a document, a system prompt with tools — where most tokens are cache reads.

## Where to call it, and what is on the relay

2.2-turbo is invoked through Volcano Ark (OpenAI-compatible endpoint, RMB billing). It is not universally mirrored yet: a check of `GET https://api.poixe.com/v1/models` — 186 models on 2026-12-17 — returned twelve Doubao entries — nine from the `doubao-1-5`/`doubao-1.5` generations and three from `doubao-seed-1-6` — and no `doubao-seed-2-2-turbo-261215`. The same list does carry DeepSeek's Dec 14 checkpoint as `deepseek-flash`.

So if you need 2.2-turbo today, that is an Ark account. If what you want is one USD-balance key for Claude, GPT, Kimi, DeepSeek and the Doubao models that are already mirrored, that is a relay — see the [Poixe AI base URL guide](https://poixeai.github.io/blog/posts/en/poixe-base-url-guide/) for the endpoint layout and the [model naming doc](https://docs.poixe.com/en/api-reference/introduction/model-naming) for why IDs differ between platforms. You can always check availability yourself:

```bash
curl -sS https://api.poixe.com/v1/models | grep -o '"id":"doubao[^"]*"'
```

One thing worth copying from this release regardless of vendor: a flat price with a cheaper cache rate and a 4× context bump is a better deal for agent workloads than a headline price cut. If your prompts are mostly cached prefixes, the ¥0.15 cache line is the number to model, not ¥3.

## Sources

- Volcano Ark — Model release announcement, December 2026 (updated 2026-12-16): https://www.volcengine.com/docs/82379/1159178
- Volcano Ark — Model pricing (checked 2026-12-17): https://www.volcengine.com/docs/82379/1544106
- Poixe AI — model list, 186 models (2026-12-17): https://api.poixe.com/v1/models
- Poixe AI docs — Base URL and endpoints: https://docs.poixe.com/en/api-reference/introduction/base-url

*Prices are in RMB per 1M tokens, exclude tax, and were read from Volcano Ark's documentation on 2026-12-17. Model availability on the relay is a snapshot of `/v1/models` on that date.*
