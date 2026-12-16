---
title: "Cheapest LLM API for Coding in 2026: 12 Models at 20% Off Official List"
pubDatetime: 2026-12-16T18:05:00Z
modDatetime: 2026-12-16T18:05:00Z
description: "What a coding agent actually costs per day: GPT-5.3 Codex, Claude Sonnet 5.5, Gemini 3.7 Flash and nine more models, priced per 1M tokens at 20% off official list, plus the free quota that covers small jobs."
tags: [pricing, coding-agents, api-gateway, free-models]
draft: false
ogImage: "../../../assets/images/blog/cheapest-llm-api-for-coding-cover.png"
---

![Poixe AI pricing page with the 8.0 折 platform discount column](../../../assets/images/blog/cheapest-llm-api-for-coding-cover.png)

*Screenshot: Poixe AI pricing page, captured 2026-12-17. Every row shows the official price and the discounted price.*

Search "cheapest LLM API" and most results compare list prices only. For a coding agent that is the wrong number, because the agent sends the same repository context on every turn and pays for it again unless the provider supports prompt caching. So here are two things side by side: the per-token price you actually pay, and what a normal day of agent work costs.

All figures below were pulled on **December 17, 2026** from the Poixe AI pricing page and its public price feed (`backend.poixe.com/api/tool/price_v2`). Every model on the platform carries the same **8.0 折** badge: 80% of the vendor's official USD list price, i.e. 20% off.

## What coding models cost per 1M tokens

Prices are USD per 1M tokens, input / output, official list first and the discounted figure second:

| Model ID | Official in / out | Poixe AI (8.0 折) in / out |
|---|---|---|
| gpt-5-nano | $0.05 / $0.40 | $0.04 / $0.32 |
| claude-haiku-5-5 | $0.10 / $0.50 | $0.08 / $0.40 |
| gpt-5.1-codex-mini | $0.25 / $2.00 | $0.20 / $1.60 |
| gemini-3.5-flash-lite | $0.30 / $2.50 | $0.24 / $2.00 |
| gpt-4.1-mini | $0.40 / $1.60 | $0.32 / $1.28 |
| gemini-3.7-flash | $0.75 / $3.75 | $0.60 / $3.00 |
| gpt-5.4-mini | $0.75 / $4.50 | $0.60 / $3.60 |
| qwen3-coder-480b-a35b-instruct | $0.82 / $3.28 | $0.66 / $2.62 |
| gpt-5.1-codex | $1.25 / $10.00 | $1.00 / $8.00 |
| gpt-5.3-codex | $1.75 / $14.00 | $1.40 / $11.20 |
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 |
| grok-4.7 | $2.00 / $6.00 | $1.60 / $4.80 |

Use the exact ID on the left — model naming is not uniform. The Claude family uses hyphens (`claude-sonnet-5-5`), the Qwen coder is the full Hugging Face-style name, and `gpt-5.2-codex` is a separate row from `gpt-5.3-codex` at the same $1.75 / $14 price. Check the live list with `GET https://api.poixe.com/v1/models` before you hardcode anything.

A caveat on the table: models served by more than one upstream vendor (DeepSeek, Kimi) can show different standard prices depending on routing, so their rows are not in this snapshot. The pricing page shows the exact number per provider.

## What a working day costs

Assume a moderate day: **2M input tokens and 200K output tokens**, no cache hits. That is roughly a few hundred agent turns with a medium-sized repo context.

| Model | Per day | 30 days |
|---|---|---|
| gpt-5-nano | $0.14 | $4.32 |
| claude-haiku-5-5 | $0.24 | $7.20 |
| gpt-5.1-codex-mini | $0.72 | $21.60 |
| gemini-3.7-flash | $1.80 | $54.00 |
| claude-sonnet-5-5 | $4.80 | $144.00 |
| gpt-5.3-codex | $5.04 | $151.20 |

The spread between the bottom and the middle of that table is about 20x for the same volume. Small models are not automatically the right choice — an agent that loops twice because it picked the wrong file can burn more than a stronger model that solves it in one pass. But if your workload is mostly search, summary and small edits, `gpt-5.1-codex-mini` or `gemini-3.7-flash` keeps a month under $60.

## Cache reads are where the discount compounds

Prompt caching makes repeated input cheap: cache reads are billed at 10% of the input rate on the OpenAI and Anthropic rows. The discounted cache price for the three main coding models:

| Model | Cache read (8.0 折) | Day cost with 80% cache hits |
|---|---|---|
| claude-sonnet-5-5 | $0.16 | $2.50 (from $4.80) |
| gpt-5.3-codex | $0.14 | $3.02 (from $5.04) |
| gemini-3.7-flash | $0.06 | $0.94 (from $1.80) |

If your agent re-sends a stable system prompt and repo map on every turn, an 80% hit rate is realistic. How the cache is routed is covered in [Prompt caching and affinity routing](https://poixeai.github.io/blog/posts/en/prompt-caching-affinity-routing-explained/).

## The free lane: 106 models and CLI2API quotas

The same catalog lists **186 models**, and **106** of them are callable on the platform's free list with daily quotas. Quotas come in buckets rather than one flat limit:

| Bucket | Free accounts | Paid accounts |
|---|---|---|
| Large cup (rpd / rpm) | 5 / 2 | 20 / 2 |
| Small cup (rpd / rpm) | 50 / 20 | 1,000 / 20 |
| Claude Code via CLI2API (rpd / tpd / rpm) | 200 / 2M / 10 | same |
| Codex CLI via CLI2API (rpd / tpd / rpm) | 1,000 / 10M / 20 | same |

The Claude Code bucket serves `claude-sonnet-4-6` and `claude-haiku-4-5-20251001`; the Codex bucket serves `gpt-5.4` and `gpt-5.4-mini`. The free model list includes older Claude, Gemini and DeepSeek IDs as well as `qwen3-coder-480b-a35b-instruct`. Full breakdown: [106 of 186 models are free](https://poixeai.github.io/blog/posts/en/106-of-186-models-are-free-what-poixe-free-tier-covers/).

## One key, three protocols, $5 to start

![Poixe AI docs page explaining how billing works](../../../assets/images/blog/cheapest-llm-api-for-coding-2.png)

*Screenshot: Poixe AI docs, Model Pricing (2026-12-17).*

- **Billing** — Poixe computes the official cost, applies the 8.0 折 platform discount, then deducts the result from your USD balance. Minimum top-up is $5.
- **Base URLs** — OpenAI-compatible clients use `https://api.poixe.com/v1`; Anthropic-protocol clients (Claude Code) use `https://api.poixe.com` with no `/v1`; Codex CLI uses the Responses protocol through the same key.
- **Timeouts** — the main endpoint goes through Cloudflare and has a hard 120-second timeout. Long agent runs should use the direct secondary endpoints `api-eu-central-1-dc8.poixe.com` or `api-eu-central-1-dc15.poixe.com`, and a response that timed out after being billed can be fetched with the [Recoveries API](https://poixeai.github.io/blog/posts/en/recoveries-api-recover-timed-out-response/).

## Before you call it the cheapest

"This is the cheapest" only means the cheapest of the models listed above, on one key, at the prices shown on December 17, 2026. Prices move with vendor releases, so open [poixe.com/pricing](https://poixe.com/pricing) and check the row for the exact ID you plan to use. Also budget for retries: a coding agent that hits the 120-second timeout and retries pays for both attempts.

## Sources

- Poixe AI pricing page (snapshot 2026-12-17): https://poixe.com/pricing
- Poixe AI public price feed: https://backend.poixe.com/api/tool/price_v2
- Poixe AI model list (`/v1/models`, 186 models): https://api.poixe.com/v1/models
- Poixe AI free models and quotas: https://poixe.com/products/free and https://backend.poixe.com/api/tool/free_model_summaries
- CLI2API free quotas: https://backend.poixe.com/api/tool/cli2api_free_model_summaries
- Poixe AI docs — pricing, base URL, prompt caching: https://docs.poixe.com
