---
title: "Cheapest LLM API for coding in 2026: 10 models ranked at 20% off list price"
pubDatetime: 2026-12-17T09:10:00Z
modDatetime: 2026-12-17T09:10:00Z
description: "Cheapest LLM API for coding in December 2026: gpt-5-nano at $0.04/$0.32 and claude-haiku-5-5 at $0.08/$0.40 per 1M tokens on Poixe AI's 8.0 折 rate, plus one 50M-input coding month costed for 10 model IDs."
tags: [pricing, coding-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/cheapest-llm-api-coding-cover.png"
---

![OpenAI API pricing page showing the flagship model table](../../../assets/images/blog/cheapest-llm-api-coding-cover.png)

*OpenAI's API pricing page (Standard, short context), checked 2026-12-17: gpt-6.3-astra $8.00 / $40.00, gpt-6.2-sol $2.00 / $10.00, gpt-6.1-terra $1.00 / $5.00, gpt-6-luna $0.10 / $0.50 per 1M tokens. Source: developers.openai.com.*

"Cheapest LLM API for coding" is not one number — it is a price table plus a workload. Below is the cheap end of the market as billed by Poixe AI on December 17, 2026: official USD list price, the platform's **8.0 折** (20% off) rate, and what one month of ordinary coding-agent traffic costs on each row.

## The rule behind every number

Poixe AI charges **official list price × 0.8** on every paid model — 8.0 折 — from a prepaid balance with a **$5** minimum top-up. The catalog at `GET https://api.poixe.com/v1/models` returned **186 model IDs** on 2026-12-17. One key speaks Chat Completions, Responses and Anthropic Messages (the Anthropic base is `https://api.poixe.com/`, without `/v1`). Requests time out at 120 seconds.

That makes the arithmetic simple: take the vendor's own price page, multiply by 0.8, compare. Every price below was read from the vendor's page and cross-checked against the Poixe pricing page the same day.

## The cheap tier, ranked

| Model ID | Official in / out | Poixe in / out | Month: 50M in + 5M out |
|---|---|---:|---:|
| `gpt-5-nano` | $0.05 / $0.40 | $0.04 / $0.32 | $3.60 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 | $6.00 |
| `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 | $6.00 |
| `gpt-5.4-nano` | $0.20 / $1.25 | $0.16 / $1.00 | $13.00 |
| `gpt-5.1-codex-mini` | $0.25 / $2.00 | $0.20 / $1.60 | $18.00 |
| `gpt-5.4-mini` | $0.75 / $4.50 | $0.60 / $3.60 | $48.00 |
| `kimi-k2.7-code` | $0.95 / $4.00 | $0.76 / $3.20 | $54.00 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 | $120.00 |
| `gpt-5.3-codex` | $1.75 / $14.00 | $1.40 / $11.20 | $126.00 |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 | $480.00 |

Prices are USD per 1M tokens, input / output. Every ID is in the 186-model list. The month column is 50M input + 5M output tokens with no cache hits — a solo developer running an agent in short bursts, a few hundred turns a week with a mid-sized repo in context.

## What a coding month costs

At that volume the cheap tier is not a rounding error, it is the bill: **$3.60** on `gpt-5-nano` (official $4.50), **$6.00** on `claude-haiku-5-5` or `gpt-6-luna` (official $7.50), **$18.00** on `gpt-5.1-codex-mini` (official $22.50), **$120.00** on `claude-sonnet-5-5` (official $150.00), **$480.00** on `gpt-6.3-astra` (official $600.00).

The 20% discount is identical on every row. The 30–130× spread between rows is model tier, not platform choice. A heavy month on a frontier model buys several years of a nano-class one.

## Three things that change the total

1. **Haiku 5.5 is priced by prompt length.** Under 100,000 input tokens it is $0.10 / $0.50; above that it jumps to $0.50 / $2.50 official, i.e. $0.40 / $2.00 on Poixe. A 120K-token agent prompt moves that $6.00 month to $30.00.
2. **Cache hits can beat a lower headline price.** DeepSeek's `deepseek-flash` is $0.30 / $1.20 at peak and half that off-peak ($0.15 / $0.60); cache hits are $0.003–$0.006 per 1M. Peak hours are 01:00–04:00 and 06:00–10:00 UTC, Monday to Friday. Both `deepseek-flash` and `deepseek-v4-pro` are in the 186-model list; because DeepSeek prices by time of day, confirm the DeepSeek row on poixe.com/pricing for the live figure.
3. **The Codex rows are not one family price.** `gpt-5.1-codex-mini` is $0.20 / $1.60 while `gpt-5.3-codex` is $1.40 / $11.20 — 7× on both sides. Spend the bigger row on refactors, not on test loops.

## Which cheap model for which job

- **Bulk edits, file summaries, scaffolding:** `gpt-5-nano` or `gpt-5.4-nano`. In an agent loop the output price bites hardest, and these are $0.32 and $1.00.
- **Tool-call loops:** `gpt-5.1-codex-mini` at $0.20 / $1.60, or `claude-haiku-5-5` for careful single-file work that stays under the 100K prompt threshold.
- **Multi-file refactors:** `claude-sonnet-5-5` or `gpt-6.2-sol`, both $1.60 / $8.00; `gpt-5.3-codex` if your client is Codex CLI.
- **Hard debugging:** `gpt-6.3-astra` at $6.40 / $32.00. Use it as an escalation, not a default.

## Switch in three lines

Point any OpenAI-compatible client at `https://api.poixe.com/v1`, paste a token from `poixe.com/token`, and type the model ID from the table (`gpt-5-nano`, `claude-haiku-5-5`, `kimi-k2.7-code`). Claude Code takes the Anthropic base `https://api.poixe.com` with no `/v1`. Check the ID against `/v1/models` before blaming the model — a typo returns "model not found", never a fallback.

![DeepSeek API docs Models & Pricing table with peak and off-peak columns](../../../assets/images/blog/cheapest-llm-api-coding-2.png)

*DeepSeek's official price table, checked 2026-12-17: deepseek-flash $0.15 / $0.60 off-peak and $0.30 / $1.20 peak per 1M tokens, cache hits from $0.003. Source: api-docs.deepseek.com.*

## Sources

- OpenAI API pricing: https://developers.openai.com/api/docs/pricing
- Anthropic Claude pricing: https://platform.claude.com/docs/en/about-claude/pricing
- Kimi model inference pricing: https://platform.kimi.ai/docs/pricing/chat
- DeepSeek Models & Pricing: https://api-docs.deepseek.com/quick_start/pricing
- Poixe AI pricing (8.0 折 rows): https://poixe.com/pricing
- Poixe AI docs — pricing and billing: https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe AI docs — Base URL: https://docs.poixe.com/en/api-reference/introduction/base-url
- Model list: https://api.poixe.com/v1/models (186 models, checked 2026-12-17)
