---
title: "OpenRouter vs Poixe AI: same models, two pricing models compared (December 2026)"
pubDatetime: 2026-12-16T14:15:21Z
modDatetime: 2026-12-16T14:15:21Z
description: "OpenRouter passes through provider list prices and charges 5.5% on card credit purchases; Poixe AI sells every listed model at 20% off official list. Side-by-side prices for GPT-6, Claude Sonnet 5.5, Gemini 4 and DeepSeek V4."
tags: [openrouter, pricing, api-gateway, comparison]
draft: false
---

Both OpenRouter and Poixe AI give you one API key for models from OpenAI, Anthropic, Google and others. The way they price those tokens is completely different, and the difference is easy to compute if you look at both price pages side by side.

Data below was pulled on **December 16, 2026**: OpenRouter's public `/api/v1/models` endpoint and FAQ, plus Poixe AI's pricing page and `/v1/models`.

## Two pricing models

| | OpenRouter | Poixe AI |
|---|---|---|
| Catalog size | 473 model IDs returned by `/api/v1/models` (includes `:batch` variants) | 186 models returned by `/v1/models` |
| Inference pricing | Pass-through: provider list price, no markup on inference | 8.0 折 — 20% off official USD list price on every listed model |
| Purchase fee | 5.5% ($0.80 min) on card credit purchases; 5% on crypto (no minimum) | $5 minimum top-up; Alipay, credit card, crypto |
| Free tier | No standing free quota for paid models | ~106 models callable free with daily quotas |
| Protocols | OpenAI-compatible API | OpenAI-compatible, Anthropic Messages (Claude Code), OpenAI Responses (Codex CLI) |

## Price comparison: per 1M tokens, USD (input / output)

| Model | Official list | OpenRouter | Poixe AI (8.0 折) |
|---|---|---|---|
| GPT-6 Astra (`openai/gpt-6-astra`) | $10 / $50 | $10 / $50 | **$8 / $40** |
| GPT-6 Sol (`openai/gpt-6-sol`) | $2 / $10 | $2 / $10 | **$1.60 / $8** |
| GPT-6 Luna (`openai/gpt-6-luna`) | $0.10 / $0.50 | $0.10 / $0.50 | **$0.08 / $0.40** |
| Claude Sonnet 5.5 (`anthropic/claude-sonnet-5.5`) | $2 / $10 | $2 / $10 | **$1.60 / $8** |
| Gemini 4 Argon (`google/gemini-4-argon`) | $4 / $20 | $4 / $20 | **$3.20 / $16** |
| Gemini 4 Neon (`google/gemini-4-neon`) | $3 / $15 | $3 / $15 | **$2.40 / $12** |
| DeepSeek V4 Pro (`deepseek/deepseek-v4-pro`) | $1.3433 / $4.0299 | **$0.888 / $1.508** | $1.0746 / $3.2239 |

OpenRouter prices are read from the `pricing` object returned by its models API (per-token numbers × 1M). Poixe prices come from its pricing page's official → platform columns.

## What the table means

**On OpenAI, Anthropic and Google models, Poixe's 8.0 折 is a straight 20% cut** below both the official list price and OpenRouter's pass-through price. On $100 of GPT-6 Astra usage, that is a $20 difference before any fees.

**On OpenRouter, add the credit-purchase fee to compare properly.** The FAQ states a 5.5% fee ($0.80 minimum) on card credit purchases and 5% on crypto. Buying $100 of credits by card costs $105.50 — so the effective cost is the model price plus ~5.5% on the money you load.

**DeepSeek is the exception in this snapshot.** OpenRouter listed `deepseek/deepseek-v4-pro` at $0.888 / $1.508 per 1M tokens, below both Poixe's 8.0 折 price ($1.0746 / $3.2239) and Poixe's displayed official list ($1.3433 / $4.0299). Third-party gateways don't all get the same upstream price, so compare the specific model you actually use instead of assuming one platform wins everywhere.

**Model IDs differ between platforms.** OpenRouter namespaces everything (`anthropic/claude-sonnet-5.5`, dots), while Poixe uses bare IDs (`claude-sonnet-5-5`, hyphens). If you switch or mirror configs, map the names first.

## Which one to pick

- **Model breadth, provider routing, batch variants** → OpenRouter's 473-model catalog is bigger.
- **Lower price on GPT / Claude / Gemini, a free tier for testing, and Alipay top-ups** → Poixe AI's 8.0 折 plus ~106 free models and $5 minimum.
- **Coding agents** → both work as OpenAI-compatible; Poixe additionally documents Anthropic Messages (Claude Code) and Responses (Codex CLI) endpoints on the same key.

Either way: top up the minimum, run a smoke test with the exact model ID you need, and compare the numbers you are actually billed.

## Sources

- OpenRouter FAQ — pricing and fees (5.5% / 5% credit fee; pass-through inference pricing): https://openrouter.ai/docs/faq
- OpenRouter models API (473 models, pricing per token, snapshot 2026-12-16): https://openrouter.ai/api/v1/models
- Poixe AI pricing (official vs 8.0 折, snapshot 2026-12-16): https://poixe.com/pricing
- Poixe AI model list: https://api.poixe.com/v1/models
- Poixe AI free models: https://poixe.com/products/free
