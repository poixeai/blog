---
title: "Fireworks Flex and Spot: the cheapest LLM API for background coding agents (50–75% off, free cached input on DeepSeek V4.1 Flash 1214)"
pubDatetime: 2026-12-25T11:07:00Z
modDatetime: 2026-12-25T11:07:00Z
description: "Fireworks made Flex and Spot generally available on 22 December 2026: 50% off Standard on most models, up to 75% off as Flex Spot, and cached input completely free on DeepSeek V4.1 Flash 1214 Flex. Here are the real per-token rates, the Tier 3 gate on Spot, and where a single 80%-of-list key is still cheaper."
tags: [fireworks, llm-api-pricing, deepseek, coding-agents, cost]
draft: false
ogImage: "../../../assets/images/blog/fireworks-flex-spot-cover.png"
---

![Fireworks Flex and Spot launch banner: up to 75% lower cost, free cached input on DeepSeek V4.1 Flash 1214 Flex](../../../assets/images/blog/fireworks-flex-spot-cover.png)

*Fireworks' launch card for Flex and Spot (22 December 2026).*

If you run agents that grind overnight — tests, refactors, research loops, evals — most of the bill is not intelligence, it is tokens an agent re-reads every turn. Fireworks' answer went generally available on 22 December 2026: two new serverless tiers, **Flex** and **Spot**, each 50% off Standard on most models, stackable to **Flex Spot** at 25% of Standard, plus **free cached input** on DeepSeek V4.1 Flash 1214 Flex.

This is the price sheet, the worked math for one agent turn, and the catches that aren't on the banner.

## What Flex and Spot actually are

| Mode | Discount vs Standard | Tradeoff | Best for | How to call it |
|---|---|---|---|---|
| Standard | 0% | — | interactive work where someone waits | normal model ID |
| Flex | 50% off (most models) | slower generation (~100 tok/s on 1214), running request is never preempted | long-running background agents | Flex model ID |
| Spot | 50% off | availability: spare capacity, best effort, new sessions wait or get 429/503 | evals, synthetic data, backfills | `service_tier: "spot"` or Spot model ID |
| Flex Spot | 75% off | both | retryable jobs | Flex Spot model ID |

All four go through the same Fireworks serverless API. Switching mode is a model-ID or `service_tier` change in your code, not a new integration.

## The numbers, per 1M tokens

DeepSeek V4.1 Flash 1214 is the model Fireworks is pushing, and the only one where cached input hits zero:

| DeepSeek V4.1 Flash 1214 (USD / 1M) | Uncached input | Cached input | Output |
|---|---|---|---|
| Standard | $0.15 | $0.003 | $0.60 |
| Flex | $0.075 | **$0** | $0.60 |
| Spot | $0.075 | $0.0015 | $0.30 |
| Flex Spot | $0.0375 | **$0** | $0.30 |

Model IDs from the Fireworks docs and blog: `accounts/fireworks/routers/deepseek-v4p1-flash-1214-flex` and `accounts/fireworks/routers/deepseek-v4p1-flash-1214-flex-spot`.

Other models on the Flex/Spot tables, so you can see the pattern beyond DeepSeek:

| Model | Standard (in / cached / out) | Flex (in / cached / out) |
|---|---|---|
| GLM 5.3 | $1.40 / $0.26 / $4.40 | $0.70 / $0.13 / $2.20 |
| GLM 5.3 Flash | $0.15 / $0.03 / $0.50 | $0.075 / $0.015 / $0.25 |
| Kimi K3 | $3.00 / $0.30 / $15.00 (Spot $1.50 / $0.15 / $7.50) | — |
| Kimi K3.1 Pro | $2.00 / $0.20 / $10.00 (Spot $1.00 / $0.10 / $5.00) | — |
| Qwen 4 Max | $1.50 / $0.075 / $4.50 (Spot $0.75 / $0.0375 / $2.25) | — |

![Fireworks pricing slide comparing Standard and Flex per 1M tokens for DeepSeek V4.1 Flash 1214, 1017, GLM 5.3 and GLM 5.3 Flash](../../../assets/images/blog/fireworks-flex-spot-2.png)

*Fireworks' own Standard → Flex slide (December 2026): the 1214 row is the one where cached input turns Free.*

## Worked example: one background agent turn

Take a 100K-token context with 94% cache hit rate (Fireworks says 94% of DeepSeek tokens on its platform are cache hits) and 2K output tokens. Cost per turn, USD:

| Where | Cost per turn | vs Flex |
|---|---|---|
| Fireworks 1214 Standard | $0.00238 | +44% |
| Fireworks 1214 Flex | $0.00165 | — |
| Fireworks 1214 Spot | $0.00119 | −28% |
| Fireworks 1214 Flex Spot | $0.00082 | −50% |
| Poixe `deepseek-v4-flash` (list × 0.8) | $0.00379 | +130% |

Poixe prices used above: `deepseek-v4-flash` lists $0.2985 input / $0.00597 cached / $1.194 output, billed at 80% of list → **$0.239 / $0.005 / $0.955** per 1M (Poixe `price_v2`, 25 December 2026). Fireworks claims a long-context turn on Flex Spot comes out 84% below DeepSeek's peak direct pricing; with the cache-heavy profile above that holds roughly, because the cached half is literally free.

That table is honest about the conclusion: **for this one model, in a cache-heavy loop, Fireworks is 56–78% cheaper than buying the same family through an 8折 aggregator.** If your workload looks like that, move it.

## The catches

- **Spot needs Tier 3.** Fees aside, Spot is gated: accounts reach Tier 3 after spending or adding $500 in credits; lower tiers get `403` on Spot requests. Flex has no such gate.
- **Spot is US-only for serverless**, per the Fireworks pricing page ("Spot rates — US-only").
- **There is no automatic fallback.** If a Spot request returns 429 or 503, Fireworks does not silently retry on Standard. You must honour `Retry-After`, retry Spot, or explicitly route to Flex/Standard. Build the router yourself.
- **Flex trades speed, not reliability.** On 1214 it runs around 100 tokens per second and a running request is never preempted. If a human is watching, use Standard or Ultra-fast.
- **Free cached input is one model, one tier.** Only DeepSeek V4.1 Flash 1214 Flex/Flex Spot get $0 cached input. GLM 5.3 Flex cached input is $0.13 — still half of Standard, but not free. Don't assume "Flex = free cache" for everything.
- **Vendor benchmark, not independent.** The "2.2–2.6× cheaper per finished task" claim rests on Fireworks' own DeepSWE score (80.0% at $0.16 per task for 1214 vs the 1017 release) and its WorkIndex chart. The token counts say more than the leaderboard.

## When a single key still wins

Price per token is not the whole bill. A key that covers Claude, Gemini, GPT and DeepSeek in one place saves you the second invoice, the second dashboard, and the top-up friction — which is why the table above cuts both ways:

| Need | Cheaper option |
|---|---|
| Overnight/background DeepSeek runs with huge cache reuse | Fireworks 1214 Flex or Flex Spot |
| Retryable evals and synthetic data on GLM 5.3, Kimi K3, Qwen 4 Max | Fireworks Spot (Tier 3+) |
| Interactive coding on Claude 5.6 / Opus, Gemini 4, GPT-6.x, plus DeepSeek, from one key | [Poixe AI](https://poixe.com/pricing) — 188 models on `/v1/models` (25 December 2026), OpenAI-compatible `https://api.poixe.com/v1`, Anthropic Messages at `https://api.poixe.com` without `/v1`, top-ups from $5, 80% of list |

Nothing stops you from doing both: background jobs on a Fireworks Flex Spot router, the interactive half of the same product on a Poixe key.

## FAQ

**How much is DeepSeek V4.1 Flash 1214 on Fireworks Flex?** $0.075 per 1M uncached input, $0 cached input, $0.60 output. On Spot: $0.075 / $0.0015 / $0.30. On Flex Spot: $0.0375 / $0 / $0.30.

**Do I need a new endpoint for Flex or Spot?** No. Same serverless API; you switch by model ID (`...-1214-flex`, `...-1214-flex-spot`) or `service_tier: "spot"`.

**Why do my Spot calls return 429 or 403?** 403 means your account is below Tier 3. 429 means spare capacity is tight; Spot has no availability guarantee, so retry after `Retry-After` or fall back to Flex yourself.

**Is Flex slower?** Yes — around 100 tokens per second on 1214 — but a running request is never preempted, which is why Fireworks pitches it for long-horizon agents rather than interactive latency.

**Does Poixe AI have DeepSeek V4.1 Flash?** Poixe lists `deepseek-v4-flash` at $0.239 / $0.005 / $0.955 per 1M after its 80% billing rate, but it does not have a zero-cost cache tier or a spot tier. For cached-everything agent loops, Fireworks is cheaper; for one-key access across Claude, Gemini and GPT, Poixe is the simpler bill.

## Sources

- [Fireworks — Cost-efficient inference for background agents with Flex and Spot (22 December 2026)](https://fireworks.ai/blog/flex-spot-generally-available) (GA date, 50%/75% discounts, free cached input on 1214 Flex, model IDs, per-turn percentages, 94% cache-hit share, DeepSWE numbers)
- [Fireworks — Pricing](https://fireworks.ai/pricing) (Flex, Spot and Flex Spot rate tables, US-only Spot note, Tier 3 access note), read 25 December 2026
- [Fireworks Docs — Spot Serverless](https://docs.fireworks.ai/guides/spot-serverless) (Tier 3 / $500 threshold, 403 for lower tiers, no automatic fallback, model ID list)
- Poixe AI `price_v2` API (`https://backend.poixe.com/api/tool/price_v2`, `deepseek/default/deepseek-v4-flash`, `level_config 2000 = 0.8`) and [`/v1/models`](https://api.poixe.com/v1/models) (188 IDs), read 25 December 2026
- [Poixe AI pricing](https://poixe.com/pricing) and [docs](https://docs.poixe.com)
- Related on this blog: [Cheapest LLM API for coding](/blog/posts/en/cheapest-llm-api-for-coding/), [API relay pricing ratios](/blog/posts/en/api-relay-pricing-ratios-2026/)
