---
title: "OpenRouter rankings, December 2026: DeepSeek V4.1 Flash leads at 110T tokens a week, and State of AI 2026 in numbers"
pubDatetime: 2026-12-21T15:15:00Z
modDatetime: 2026-12-21T15:15:00Z
description: "OpenRouter's live leaderboard (usage through Dec 20, 2026) has DeepSeek V4.1 Flash 1214 at 110.1T tokens a week, ahead of two more DeepSeek models. Its State of AI 2026 report adds the year view: 3.13 quadrillion tokens, 79% from agentic keys, open-weight models at 78% of volume but closed models still take most spend — and what the top models cost on Poixe AI."
tags: [openrouter, llm-api, rankings, deepseek, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/openrouter-rankings-state-of-ai-2026-cover.png"
---

![OpenRouter State of AI 2026 report cover: a study of 3.1 quadrillion tokens](../../../assets/images/blog/openrouter-rankings-state-of-ai-2026-cover.png)

*OpenRouter's State of AI 2026 report cover. The report covers 3.13 quadrillion tokens and 209 billion requests from December 2025 through November 2026. Image: OpenRouter.*

OpenRouter's two public datasets answer different questions. The **rankings page** is a live leaderboard of which models are eating tokens this week; the **State of AI 2026 report** is the year view, built from 3.13 quadrillion tokens. Read together they say something concrete: cheap Chinese open-weight models now carry the volume, but the money is still mostly going to closed models.

## OpenRouter rankings this week

Weekly tokens processed through OpenRouter, snapshot taken **2026-12-21** (usage data through December 20, 2026):

| # | Model | Author | Tokens / week |
|---|---|---|---|
| 1 | DeepSeek V4.1 Flash 1214 | DeepSeek | **110.1T** |
| 2 | DeepSeek V4.1 Flash 1017 | DeepSeek | 50.7T |
| 3 | DeepSeek V4.1 Flash | DeepSeek | 11.6T |
| 4 | Muse Ember 1.1 (free) | Meta | 9.6T |
| 5 | GLM 5.3 Flash | Z.ai | 9.2T |
| 6 | Claude Opus 5.5 | Anthropic | 8.9T |
| 7 | GPT-6 Luna | OpenAI | 8.4T |
| 8 | Hy4 flash | Tencent | 6.3T |
| 9 | Kimi K3.1 Pro | Moonshot AI | 4.8T |
| 10 | Jev 1.13 | Typesafe | 4.2T |

![OpenRouter AI Model Rankings page showing the Top Models chart and the LLM Leaderboard, captured 2026-12-21](../../../assets/images/blog/openrouter-rankings-state-of-ai-2026-2.png)

*OpenRouter's AI Model Rankings page, captured 2026-12-21 (usage through Dec 20, 2026): DeepSeek V4.1 Flash 1214 at 110T tokens, its 1017 predecessor at 50.7T, Claude Opus 5.5 at 8.91T and GPT-6 Luna at 8.42T.*

The three DeepSeek Flash entries add up to **172.4T tokens a week** and the top ten add up to **223.8T**. Two details matter more than the ranking itself: a newer snapshot of the same model (`1214`, shipped December 14) immediately took roughly two-thirds of DeepSeek's Flash traffic from the `1017` build, and a **free** model (Muse Ember 1.1) sits at number four, which tells you how much of the token leaderboard is free-tier traffic.

## State of AI 2026: the year in numbers

| Metric | End of 2025 | November 2026 |
|---|---|---|
| Weekly tokens | 5.4T (week of Dec 1, 2025) | 250T (last full week) |
| Yearly tokens | 127T (prior year) | 3.13 quadrillion (25×) |
| Spend | — | 9× |
| Price per paid token | — | down 84% (Jan → late Nov) |
| Agentic keys' share of tokens | 19% | 79% |
| Agentic keys' share of spend | ~20% | 54% |
| Average request size | agents 11× human | 86,200 vs ~3,500 tokens (24×) |
| Agentic input read from cache | 55% | 91% |
| Open-weight share of tokens | 31% | 78% (week of Nov 23) |
| Inference providers | 78 | 131 |

Three of those rows explain the whole year. **Agents became the main customer**: in the week of February 2, agentic API keys passed human ones in token volume, and by November they were 79% of tokens and 54% of spend while generating only 21% of requests. **Open-weight models took the volume but not the revenue**: 78% of tokens in late November, yet OpenRouter says closed-weight models still take nearly three-quarters of every dollar spent. And **prices collapsed**: paid tokens grew 52× from early January to late November while paid spend grew 8.4×, an 84% drop in average price per token.

The per-request data is where the caching story lives. Agentic requests carry 24× the tokens of human ones, so re-reading context is the dominant cost — by November, 91% of agentic input tokens were served from cache, up from 55% a year earlier. OpenRouter's averages: an uncached input token costs nearly **8×** a cached one, and an output token about **28×** an input token.

## Who is leading on the money side

October 2026 share of tokens by model author: DeepSeek 30.6%, Other 12.8%, Z.ai 10.6%, OpenAI 9.9%, Anthropic 7.3%, Tencent 6.1%, Xiaomi 6.0%, NVIDIA 4.4%, StepFun 3.8%, Google 3.7%, MiniMax 3.1%, Meta 1.7%.

Coding is the one workload where the closed labs held on. Claude led coding spend in **44 of 52 weeks**, but the leader's share kept shrinking: Opus 4.5 took 74% of coding spend in mid-January, while the week of November 23's leader, Gemini 4 Neon, held 17%. Fourteen different models led coding *tokens* for at least one week. In software implementation (the largest task by spend) between October 1 and November 30, DeepSeek V4.1 Flash 1017 took 33% of tokens, while Claude Opus 5.5 took only 3.5% of tokens but **27% of spend** — that ratio is the report in one line.

## What the top models cost on Poixe AI

Poixe AI's price feed on 2026-12-21, default routes, USD per 1M input / output, list → 8.0 折:

| OpenRouter # | Model | Poixe ID | List in / out | Poixe in / out |
|---|---|---|---|---|
| 1 | DeepSeek V4.1 Flash 1214 | `deepseek-flash` | $0.2985 / $1.194 | $0.239 / $0.955 |
| 6 | Claude Opus 5.5 | `claude-opus-5-5` | $4.00 / $20.00 | $3.20 / $16.00 |
| 7 | GPT-6 Luna | `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 |
| 9 | Kimi K3.1 Pro | not listed (Poixe has `kimi-k3`) | — | $2.35 / $11.77 for `kimi-k3` |

The other entries on the list are either the same DeepSeek model at earlier snapshots (#2 and #3) or not on Poixe's list of **186 model IDs** as of that date — Muse Ember 1.1, GLM 5.3 Flash, Hy4 flash, Jev 1.13 and Kimi K3.1 Pro. Poixe's `deepseek-flash` alias tracks the model DeepSeek ships under that name (V4.1 Flash 1214 uses the same ID), so the OpenRouter leader and the Poixe alias are the same model. OpenRouter's June report listed the cheapest V4 Flash endpoint at **$0.09 input / $0.18 output**; Poixe's $0.239 / $0.955 is meaningfully higher, so if V4 Flash is all you call, check the direct DeepSeek price before assuming a relay is cheaper. Everything else on Poixe is billed at official list × 0.8, with roughly 106 of the 186 models in the free pool and a $5 minimum top-up.

## Caveats on the numbers

- OpenRouter's data is one platform's traffic, not the whole market; it is self-reported and not independently audited.
- "Tokens" and "spend" are different rankings. A free model in the top five inflates token volume without adding revenue.
- The agentic/human split is a seven-signal classifier applied at the API-key level; a human supervising an agentic key counts as agentic.
- All prices and rankings above are snapshots from 2026-12-21 and move weekly.

## Sources

- OpenRouter — LLM Rankings (live leaderboard, usage through Dec 20, 2026): https://openrouter.ai/rankings
- OpenRouter — State of AI 2026 (Peter Walker), 3.13 quadrillion tokens: https://openrouter.ai/state-of-ai/2026
- OpenRouter — DeepSeek V4 Is Earning Agentic Token Share (background on the V4 adoption curve): https://openrouter.ai/blog/insights/deepseek-v4-adoption/
- Poixe AI — model list and `price_v2` snapshot queried 2026-12-21: https://api.poixe.com/v1/models , https://backend.poixe.com/api/tool/price_v2
- Poixe AI — pricing and model naming docs: https://poixe.com/pricing , https://docs.poixe.com/en/api-reference/introduction/model-naming
