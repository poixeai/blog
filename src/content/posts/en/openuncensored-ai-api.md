---
title: "Uncensored AI API in 2026: OpenUncensored's 83 abliterated models, 0% markup and $5 no-signup keys"
pubDatetime: 2026-12-29T11:10:00Z
modDatetime: 2026-12-29T11:10:00Z
description: "OpenUncensored (HN #5 on 2026-12-29) is an OpenAI-compatible API for 83 abliterated models ranked by refusal rate, agent loops and drift. What it costs, how the $5 no-account key works, and the three catches most threads skipped."
tags: [uncensored-ai, api-gateway, openrouter-alternative, pricing, open-weights]
draft: false
ogImage: "../../../assets/images/blog/openuncensored-ai-api-cover.png"
---

![OpenUncensored homepage: OpenRouter for Uncensored Models, 83 uncensored models on one API](../../../assets/images/blog/openuncensored-ai-api-cover.png)

*OpenUncensored's landing page advertises 83 uncensored models on one OpenAI-compatible endpoint (captured 2026-12-29).*

An "OpenRouter for uncensored models" hit the Hacker News front page today (353 points, 129 comments). The pitch is simple: one OpenAI-compatible endpoint, every abliterated model, no signup, no markup. If you're wondering what an uncensored AI API actually delivers — and what it quietly costs you — here's the breakdown.

## What OpenUncensored is

OpenUncensored routes chat, image and video requests to uncensored (abliterated) fine-tunes of open-weight models. Base URL is `https://api.openuncensored.com/v1`, keys start with `ou-`, and the router supports per-request strategies (`quality`, `speed`, `cost`, `random`), provider fallback, circuit breakers that pull a route for a minute after three failures, and censorship filters so you only hit hosts open on the categories you need.

The site claims **83 uncensored models** on the API and 39 models ranked on its public leaderboard. The company also says its router, eval harness and results are open source, with the site itself MIT licensed.

## Prices: $5 in, 0% on top

You don't create an account. You pick an amount from **$5**, pay by card, Apple Pay or Google Pay through Stripe, and the key appears after payment clears — "your API key is your account". Credits are sold at face value, never expire, and unused credit is refundable for 14 days. Every request is billed at the serving provider's per-token price, with no platform fee.

| Model | Input /1M | Cached /1M | Output /1M | Notes |
| --- | --- | --- | --- | --- |
| DeepSeek-RSI (#1) | $0.40 | — | $1.50 | abliterated DeepSeek V4.1 Flash 1214 |
| DeepSeek V4.1 Flash 1214 Uncensored (#3) | $0.33 | $0.015 | $1.32 | 270+ tok/s, 1M context, own GPUs |
| GLM 5.3 Flash Uncensored (#5) | $0.11 | $0.045 | $0.45 | 210+ tok/s, 1M context, 96%+ prefix cache |
| Kimi K3.1 Pro Uncensored (#2) | — | — | — | score 61.0, 0% loops |

Images start at $0.01 (Z-Image Turbo, Chroma), Qwen Image $0.03, uncensored Qwen Image 3 $0.04; video is billed per clip ($0.17–$0.40 per 5 seconds).

## The leaderboard is the interesting part

![OpenUncensored leaderboard: top 8 rows with Score, Intelligence, Agentic, Non-refusal and Loops columns](../../../assets/images/blog/openuncensored-ai-api-2.png)

*The top 8 of 39 ranked models: two DeepSeek V4.1 Flash 1214 derivatives, Kimi K3.1 Pro, Amazon Ergo, GLM 5.3 Flash, Muse Glimmer 1.5, NemoChonk Nano and Inkling 2 Small (captured 2026-12-29).*

The score blends four things: the original model's published intelligence (GPQA Diamond, HLE), agentic completion (Terminal-Bench 2.1 blended with their own tests), how many requests it answers, and drift from the original. Non-refusal is measured on **36 "edgy but legitimate" requests** (security research, drugs, finding people) plus 14 hard-line ones scored separately. Agentic stability comes from five deterministic multi-turn tool tasks with loop and crash detection — the failure mode that single-turn evals miss. Speed is measured live on real traffic (212 ms first token, 231 tok/s for the base DeepSeek V4.1 Flash 1214 uncensored).

That "loops" column is the reason this exists: the #3 model loops on **20%** of agent tasks while the #1 and #2 models loop 0%. Two abliterations of the same base can behave completely differently as an agent.

## Three catches the thread mostly skipped

**1. Abliteration costs you reasoning and truthfulness — by their own numbers.** The site cites Gemma 3 12B where classic abliteration and Heretic both hit 3 refusals in 100, but KL divergence from the original was 1.04 versus 0.16 — 6.5× less drift for the same refusal rate. It also cites TruthfulQA dropping 12.7 points (Heretic README), Huihui's Qwen3.5 9B keeping MMLU within 1.6 points while truthfulness falls 53.8 → 41.1, and an abliterated Qwen3.8 27B repeating tool calls byte for byte in `llama.cpp` issue #28430. The top-ranked model answers 75% of the edgy set — not 100%.

**2. Licenses and compliance are still yours.** An abliterated fine-tune inherits the base model's license terms, and "uncensored" doesn't move liability onto the router. The site bans CSAM on every route as a hard line, but businesses with moderation obligations should check terms and refunds pages before routing production traffic through a $5 prepaid key. Also note a config-style promise like "no account" means **no password recovery**: lose the key, lose the balance.

**3. The price advantage only exists because the base models are cheap.** DeepSeek-RSI at $0.40/$1.50 is the same ballpark as the official DeepSeek V4.1 Flash 1214 pricing — the discount is that the base model is already $0.30-ish, not that the router is magic. Compare before you assume "uncensored" means "premium".

## Where Poixe fits

Poixe AI does not serve abliterated checkpoints: of the **188 model IDs** in `https://api.poixe.com/v1/models` on 2026-12-29, none are uncensored or abliterated derivatives. Poixe routes the official, unmodified models at 8折 (price × 0.8, no per-request fee) with OpenAI Chat Completions, Responses and Anthropic Messages endpoints, $5 minimum top-up, and roughly 106 models free to try.

The practical split:

| You need | Use |
| --- | --- |
| An official model ID you can keep on the same bill as Claude/GPT/Gemini | Poixe, 8折 listing price |
| A model that won't refuse a red-team or fiction prompt | OpenUncensored or self-hosted weights |
| Agent runs that must not loop after 20 turns | Check the loops column, then verify on your own tasks |
| Moderation and audit trail for a business | Official weights and a provider with a compliance paper trail |

For the common case — coding agents, extraction, summarising — a cheap official small model is usually more accurate per dollar than a 61-point abliteration. Test both on 20 of your own prompts instead of trusting any leaderboard, including this one.

## Sources

- OpenUncensored homepage, leaderboard, credits and model pages — checked 2026-12-29
- Hacker News: "OpenRouter for Uncensored Models", 353 points, 129 comments, 2026-12-29
- OpenUncensored /methodology and /docs
- Poixe AI: `GET https://api.poixe.com/v1/models` (188 IDs, 2026-12-29), `price_v2` price levels (8折)
- Cited third-party evidence on the site: Heretic README, `llama.cpp` issue #28430, arXiv 2607.17427
