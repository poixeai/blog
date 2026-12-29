---
title: "Free LLM API until January 1: Sybil's 71 open models, AMD's Token Factory and what changes on January 2"
pubDatetime: 2026-12-29T12:30:00Z
modDatetime: 2026-12-29T12:30:00Z
description: "Two free OpenAI-compatible APIs are still open: Sybil serves 71 open-weight models at $0 until January 1, 2027 9:00 AM PT, and AMD's China-side Token Factory lists 18 models on a daily pts allowance. The deadlines, the exact base URLs, the model IDs and the catches."
tags: [free-api, api-gateway, openrouter-alternative, pricing, open-weights]
draft: false
ogImage: "../../../assets/images/blog/free-llm-api-january-2027-cover.png"
---

![Sybil pricing page: usage is free until January 1, 2027 at 9:00 AM Pacific Time, then Starter $20, Pro $100 and Max $200](../../../assets/images/blog/free-llm-api-january-2027-cover.png)

*Sybil's pricing page (captured 2026-12-29): free through January 1, 2027 at 9:00 AM PT, then no free plan at all.*

Two free OpenAI-compatible APIs are still usable this week, and both change or expire within days of New Year. One is Sybil, which hands out an entire catalogue of open-weight models at $0 until January 1. The other is AMD's China-side Token Factory, which serves 18 hosted models from a daily allowance — no GPU instance, no card.

Here is what each one actually gives you, with the deadlines, the exact endpoints, and the catches.

## The two offers, side by side

| | Sybil | AMD Token Factory |
| --- | --- | --- |
| What you get | **71 models live**, 3 more listed as coming soon; every row priced `Free` | 18 model cards on the AMD China console: **17 marked Free**, 1 marked Fast (`Qwen3.8-Flash-Next`) |
| Ends | **January 1, 2027, 9:00 AM PST** — that's January 2, 01:00 Beijing time | No end date printed on AMD's page. Third-party trackers say the new-user promo runs to January 3, 2027 |
| After it ends | No free plan: Starter $20, Pro $100, Max $200 a month, or pay-as-you-go credits from $10 | Free tier keeps its daily allowance; it resets at 00:00 Beijing time (UTC+8) |
| Endpoint | `https://api.hub.sybil.com/v1` (OpenAI-compatible) | `https://developer.amd.com.cn/radeon/api/v1` (OpenAI + Anthropic Messages) |
| Sign-up | Account + API key from `sybil.com/keys`, key shown once | AMD AI developer account on the China site, login required, key starts with `rc-` |

Both are free in the literal sense — you don't need a card — but neither is unlimited, and both attach conditions you should read before moving a workload onto them.

## What's inside Sybil's free pool

![Sybil models catalogue: 71 models · 3 coming soon, every row priced Free, mixed Live and Checkpointed status](../../../assets/images/blog/free-llm-api-january-2027-2.png)

*The Sybil catalogue on 2026-12-29: 71 models, 3 coming soon, price column reads `Free` on every row.*

The catalogue is open-weight models only. The front page sorts them Live first, and the big ones are all live right now:

| Model | Params | Context |
| --- | --- | --- |
| DeepSeek V4.1 Flash 1214 | 763B | 256K |
| GLM 5.3 Flash (Z.ai) | 321B | 256K |
| Nemotron 3.5 Super VL (NVIDIA) | 124B | 1M |
| Qwen3.6 35B A3B | 36B | 256K |
| Qwen3.8 27B | 28B | 256K |
| Gemma 4 26B A4B / 4 31B | 26B / 31B | 256K |
| MiniMax M3.1 Flash | — | 512K |
| Qwen3 8B | 8B | 40K |

The rest of the list mixes smaller instruction models (Mistral Nemo, Phi-4-mini, gpt-oss 20B, Granite 4.2 3B), vision models (Qwen3-VL 2B/4B, MiniCPM-V), OCR (`dots.ocr`) and a handful of uncensored community fine-tunes flagged 18+. Models marked **Checkpointed** are paused to free GPUs; the first request wakes them from a snapshot, usually in seconds, per the site's own legend.

## What's inside AMD's Token Factory

The Token Factory page is behind an AMD China site login (`请登录后继续`, "please log in to continue"), and `GET /v1/models` without a key returns `401 {"detail":"Login required"}` — I checked both on 2026-12-29. What the page does expose is the model cards, with per-token prices in **pts** (a usage unit, not money and not Radeon Cloud credits):

| Model | Free badge | Input /1M | Output /1M | Cache read /1M |
| --- | --- | --- | --- | --- |
| DeepSeek-V4.1-Flash | Free | 0.28 pts | 0.56 pts | 0.0056 |
| DeepSeek-V4-Flash | Free | 0.14 | 0.28 | 0.0028 |
| GLM-5.3-Flash | Free | 0.14 | 0.28 | 0.0028 |
| MiMo-V2.6-Flash | Free | 0.14 | 0.28 | 0.0028 |
| Hy4.1-flash | Free | 0.07 | 0.14 | 0.0014 |
| Qwen4-35B-A3B | Free | 0.035 | 0.07 | 0.0007 |
| Gemma-4-31B-IT | Free | 0.035 | 0.07 | 0.0007 |
| Qwen3.8-27B | Free | 0.035 | 0.07 | 0.0007 |
| Qwen3-Embedding-8B | Free | 0.035 | — | — |
| d3 / d3-flash / Clef | Free | 0.035 | — | — |
| Qwen3.8-Flash-Next | Fast | 0.03666 | 0.07333 | 0.00073 |

Two details matter more than the table. First, `Qwen3.8-Flash-Next` is the only card without a Free badge (it says Fast) — don't batch a production job onto it assuming it's in the free bucket. Second, three classifier cards (`d3`, `d3-flash`, `Clef`) are on a retirement schedule: community trackers put their removal at 2026-12-31 16:00 UTC, i.e. 00:00 on January 1 in Beijing.

To call it, the docs' own snippet:

```bash
curl https://developer.amd.com.cn/radeon/api/v1/chat/completions \
  -H "Authorization: Bearer rc-..." \
  -H "Content-Type: application/json" \
  -d '{"model":"DeepSeek-V4-Flash","messages":[{"role":"user","content":"Hello"}]}'
```

There is also an Anthropic-compatible Messages endpoint at `/radeon/api/v1/messages` (`x-api-key`), which is what you'd point a Claude Code-style client at.

## The catches

**1. Sybil's free tier has a data clause.** Its billing docs are blunt: "Requests that are not paid for may be stored while the free promotion runs." The paid plan cards advertise "Your requests are not stored". If this week's experiments involve anything you wouldn't paste into a public forum, wait or don't use it.

**2. Free-tier 429s are shared, not per server.** Sybil's error reference lists free-account-specific limits: `free_tier_rate_limit`, `free_tier_concurrency`, `free_tier_network_rate_limit` and `free_tier_network_concurrency` (free accounts on one network share a limit), plus `free_tier_new_account_hold`, `free_tier_daily_tokens` and `free_tier_capacity_new_accounts` for fresh accounts. AMD's docs have the equivalent: per-account and per-key RPM and concurrency caps, a daily pts cap, and `429` with `Retry-After` when you cross either. Third-party checklists report the base tier's RPM was cut from 20 to 4 on December 21 for accounts outside the new-user promo, and that the daily base allowance has been measured at 5 pts/day. At 5 pts that's roughly 17.8M input tokens of DeepSeek-V4.1-Flash, or 142M of Qwen4-35B-A3B — AMD doesn't publish a number, so treat it as an order of magnitude, not a promise.

**3. After January 1, Sybil has no free plan at all.** Requests with nothing left return `402` (`insufficient_balance` or `allowance_exhausted`). Plans bundle usage at a multiplier: $20 buys $60 of usage (3×), $100 buys $400 (4×), $200 buys $1,000 (5×), with no more than a third usable in any one week and no roll-over. That's an effective 33% of list price on Starter — better than most relays' discount, but only if you'll actually spend the allowance before the month resets. Pay-as-you-go credits start at $10 and don't expire while the account is open.

**4. AMD's free tier is a trial, by its own terms.** Radeon Cloud's docs say Token Factory is a free trial and development service, not for production, and resale of access is prohibited. It is also China-site only, so latency and account geography are what they are. Your app must handle `429` and back off; there's no SLA to lean on.

## Model IDs don't travel between providers

The same open model shows up under three spellings. `DeepSeek V4.1 Flash 1214` is Sybil's display name (fetch `/v1/models` for the actual id). AMD uses `DeepSeek-V4.1-Flash` — exact case, no build number, so a 1214 build request has to drop the suffix. On Poixe the id is `deepseek-v4-flash`. Copy IDs from each provider's own `/v1/models` instead of pattern-matching from a blog post, including this one.

## If you'd rather not have a deadline

Poixe AI keeps roughly **106 of 188 models free** to try (57%+ on its free-models page), bills the rest at the official list price × 0.8, takes a $5 minimum top-up, and exposes Chat Completions, Responses and Anthropic Messages from one key — `https://api.poixe.com/v1` for the OpenAI-shaped endpoints, `https://api.poixe.com` for Anthropic Messages (no `/v1`).

| | Sybil (free window) | AMD Token Factory | Poixe |
| --- | --- | --- | --- |
| Price model | $0 until Jan 1, then 3–5× bundled plans | free daily pts allowance | list price × 0.8, no subscription |
| Deadline | Jan 1, 2027 9:00 AM PT | promo reportedly to Jan 3; d3 cards retire Jan 1 Beijing | none |
| Data handling | unpaid requests may be stored | AMD trial terms | per its own docs |
| Best for | testing big open models for free this week | Claude Code/OpenAI clients from China, no card | ongoing work after the promos expire |

Free weeks are fine for measuring a model on your own prompts. Just keep the endpoint behind a config flag, so January 2 is an env change and not a rewrite.

## Sources

- Sybil pricing page and `https://sybil.com/models` (71 models · 3 coming soon), checked 2026-12-29
- Sybil documentation: endpoints, error codes and Billing & Credits (`docs.sybil.com/guides/billing`)
- AMD Radeon Cloud Token Factory console, `https://developer.amd.com.cn/radeon/tokenfactory` (18 model cards, pts pricing, Anthropic Messages quickstart), checked 2026-12-29; `GET /v1/models` returned 401 without a key
- Radeon Cloud docs: Token Factory usage limits, rate limits and terms of service
- Third-party: community tracker entries (FreeLLM-API-KeyHub, 2026-12-12), December 21 RPM adjustment and the January 3 promo date reported in user checklists (Lingliaome, 2026-12-29)
- Poixe AI: `GET https://api.poixe.com/v1/models` (188 IDs, 2026-12-29), `price_v2` level 0.8, free-models page
