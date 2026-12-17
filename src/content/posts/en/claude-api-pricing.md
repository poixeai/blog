---
title: "Claude API pricing in December 2026: Fable 5.2, Opus 5.5, Sonnet 5.5 and Haiku 5.5 per 1M tokens"
pubDatetime: 2026-12-17T06:19:00Z
modDatetime: 2026-12-17T06:19:00Z
description: "Official Anthropic list prices for Claude Fable 5.2, Opus 5.5, Sonnet 5.5 and Haiku 5.5 — input, output, cache and batch — plus what each costs through Poixe AI at 8.0 折 (20% off), checked December 17, 2026."
tags: [claude-api, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-api-pricing-cover.png"
---

![Anthropic Claude Platform pricing page listing Claude Fable 5.2, Opus 5.5, Sonnet 5.5 and Haiku 5.5 per million tokens](../../../assets/images/blog/claude-api-pricing-cover.png)

*Screenshot: Anthropic's Claude Platform pricing page, captured 2026-12-17.*

Claude API pricing in December 2026 comes down to four current models: **Claude Fable 5.2** at the top, **Opus 5.5** for long-running agentic coding, **Sonnet 5.5** as the workhorse, and **Haiku 5.5** for high-volume jobs. Everything below was read off Anthropic's own pricing page on **December 17, 2026**, then compared with what the same calls cost on Poixe AI, where every listed model carries an **8.0 折** badge (80% of official list price, i.e. 20% off).

## Claude API pricing: official list price per 1M tokens

| Model | Input | 5m cache write | 1h cache write | Cache hit | Output |
|---|---|---|---|---|---|
| Claude Fable 5.2 | $8.00 | $10.00 | $16.00 | $0.20 | $40.00 |
| Claude Opus 5.5 | $4.00 | $5.00 | $8.00 | $0.20 | $20.00 |
| Claude Sonnet 5.5 | $2.00 | $2.50 | $4.00 | $0.10 | $10.00 |
| Claude Sonnet 5 | $2.00 | $2.50 | $4.00 | $0.20 | $10.00 |
| Claude Sonnet 4.6 | $3.00 | $3.75 | $6.00 | $0.30 | $15.00 |
| Claude Haiku 5.5 (prompt ≤100K) | $0.10 | $0.125 | $0.20 | $0.01 | $0.50 |
| Claude Haiku 5.5 (prompt >100K) | $0.50 | $0.625 | $1.00 | $0.05 | $2.50 |
| Claude Haiku 4.5 | $1.00 | $1.25 | $2.00 | $0.10 | $5.00 |

Four things that change the final number:

- **Cache multipliers.** Cache hits cost 0.025× the input price on Fable 5.2 and Fable 5.1, 0.05× on Opus 5.5 and Sonnet 5.5, and the standard 0.1× on older models. Cache writes cost 1.25× (5-minute) or 2× (1-hour).
- **Haiku 5.5 is tiered by prompt length.** Any single request whose prompt exceeds 100,000 input tokens — cache reads and writes included — is billed at the higher row across the whole request.
- **Batch and fast modes.** The Batch API takes 50% off both directions (Fable 5.2 $4/$20, Opus 5.5 $2/$10, Sonnet 5.5 $1/$5, Haiku 5.5 $0.05/$0.25). Fast mode doubles the rate on Fable 5.2 ($16/$80) and Opus 5.5 ($8/$40); US-only inference adds 1.1×; web search bills $10 per 1,000 searches on top of tokens.
- **Tokenizer drift.** Claude 4.7 and newer use a tokenizer that produces roughly 30% more tokens for the same text, so comparing a 5.5 model with a 4.6 model on price alone overstates the savings.

Claude Mythos 5.2 shares Fable 5.2's $8/$40 list price but is limited to organizations verified through Anthropic's program, so treat it as unavailable for most accounts.

## What the same Claude models cost on Poixe AI (8.0 折)

Poixe AI's billing docs describe the arithmetic plainly: compute the official cost from the vendor's per-token prices, apply the platform discount, deduct the result. The discount currently shown on every row of the pricing page is **8.0 折**, so the effective price is `official × 0.8`.

| Model ID | Official in / out | Poixe AI in / out | Poixe cache hit |
|---|---|---|---|
| `claude-fable-5-2` | $8.00 / $40.00 | $6.40 / $32.00 | $0.16 |
| `claude-opus-5-5` | $4.00 / $20.00 | $3.20 / $16.00 | $0.16 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 | $0.08 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |
| `claude-opus-5` | $5.00 / $25.00 | $4.00 / $20.00 | $0.40 |
| `claude-fable-5-1` | $10.00 / $50.00 | $8.00 / $40.00 | $0.20 |
| `claude-sonnet-4-6` | $3.00 / $15.00 | $2.40 / $12.00 | $0.24 |
| `claude-haiku-4-5` | $1.00 / $5.00 | $0.80 / $4.00 | $0.08 |

![Poixe AI documentation page explaining that billing applies the platform discount on top of the official cost](../../../assets/images/blog/claude-api-pricing-2.png)

*Screenshot: Poixe AI docs, "How billing works" — official cost first, platform discount second.*

The same balance covers three protocols: Chat Completions, Responses, and Anthropic Messages. Claude Code points `ANTHROPIC_BASE_URL` at `https://api.poixe.com` (no `/v1`), OpenAI-compatible clients use `https://api.poixe.com/v1`. The model list at `/v1/models` returned **186 models** when checked on December 17, including 26 Claude IDs; the minimum top-up is **$5** and requests time out at 120 seconds.

## Worked example: one Claude Code task

Assume a task with 200,000 input tokens (160,000 served from cache, 40,000 fresh) and 10,000 output tokens:

| Model | Official | Poixe AI | 300 tasks/month (Poixe) |
|---|---|---|---|
| Claude Fable 5.2 | $0.752 | $0.602 | $180.48 |
| Claude Opus 5.5 | $0.392 | $0.314 | $94.08 |
| Claude Sonnet 5.5 | $0.196 | $0.157 | $47.04 |
| Claude Haiku 5.5* | $0.053 | $0.042 | $12.72 |

\* A 200K prompt crosses Haiku 5.5's 100K threshold, so the Haiku row uses the higher $0.50/$2.50 rates and the $0.05 cache-hit rate. Cache writes are not included; the first turn that fills a cache pays 1.25× on the written prefix.

Two takeaways from the table. First, caching is the biggest lever: on Sonnet 5.5 the cached 160K costs $0.016 while the fresh 40K costs $0.08 — five times more for a quarter of the tokens. Keep system prompts, repo context and tool definitions stable so they stay in the cache. Second, the gap between Sonnet 5.5 and Opus 5.5 is exactly 2×, and Fable 5.2 is another 2× above Opus — pick the cheapest model that passes your evals rather than defaulting to the flagship.

## Which Claude model should you pay for?

- **Haiku 5.5** — classification, extraction, routing, high-volume latency-sensitive work. Watch the 100K prompt cliff; a long agent context can quietly 5× the price.
- **Sonnet 5.5** — the default for most coding agents and Claude Code sessions: $2/$10 list, $1.60/$8.00 on Poixe.
- **Opus 5.5** — long-running agentic coding and knowledge work where Sonnet 5.5 stops finishing tasks.
- **Fable 5.2** — hardest reasoning tasks; 4× Sonnet on both input and output.

## Is there a free Claude API tier?

Anthropic's API is pay-as-you-go with no free tier for the current models. On Poixe AI, the free quota covers a separate pool of **106 of 186 models** with daily request caps; none of the four Claude 5.5 IDs above carry a `:free` suffix in the live model list, so budget for the 8.0 折 prices. If you are testing an integration, smoke-test on a free model first, then top up $5 and switch to the Claude ID.

Prices move with vendor releases, so treat this as a December 17, 2026 snapshot and confirm the exact row at [poixe.com/pricing](https://poixe.com/pricing) before you budget.

## Sources

- Anthropic pricing: https://platform.claude.com/docs/en/about-claude/pricing (checked 2026-12-17)
- Poixe AI billing docs: https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe AI pricing page: https://poixe.com/pricing
- Poixe AI model list: https://api.poixe.com/v1/models (186 models, 2026-12-17)
- Poixe AI free models: https://poixe.com/products/free
