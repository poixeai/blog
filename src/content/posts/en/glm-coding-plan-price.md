---
title: "GLM Coding Plan price: Lite $18, Pro $80, Max $168 — what the credits actually buy (December 2026)"
pubDatetime: 2026-12-25T09:25:00Z
modDatetime: 2026-12-25T09:25:00Z
description: "Z.ai's GLM Coding Plan is $18, $80 or $168 a month, but you are buying credits, not tokens. The December 2026 rate card, the multipliers that set the effective cost per million tokens, and three traps — quota fallback, key type and supported tools — that decide whether it beats pay-as-you-go."
tags: [glm-5-4, z-ai, api-pricing, coding-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/glm-coding-plan-price-cover.png"
---

![Z.ai GLM Coding Plan usage credit allowance table: Lite 2,000/10,000, Pro 12,000/60,000, Max 28,000/140,000 credits, plus the per-model multipliers](../../../assets/images/blog/glm-coding-plan-price-cover.png)

*Z.ai's official GLM Coding Plan allowance table and credit multipliers, from docs.z.ai/devpack/overview (screenshot 25 December 2026).*

**GLM-5.4** has been open-weight since 23 December, but most people will still meet it through Z.ai's subscription rather than a pay-as-you-go key. The GLM Coding Plan lists at **$18 (Lite), $80 (Pro) and $168 (Max) per month**, or **$12.60 / $56 / $117.60** effective per month on annual billing. What the pricing page does not spell out is that all three tiers meter the same thing — **credits** — and a credit converts to tokens at a different rate for each model. Here is the arithmetic for December 2026, plus the three rules that decide whether the plan is cheaper than the API.

## GLM Coding Plan price and quotas

| Plan | Monthly | Billed yearly (per month) | 5-hour credits | Weekly credits |
|---|---|---|---|---|
| Lite | $18 | $12.60 | 2,000 | 10,000 |
| Pro | $80 | $56.00 | 12,000 | 60,000 |
| Max | $168 | $117.60 | 28,000 | 140,000 |

Prices are the ones listed at z.ai/subscribe (checked 25 December 2026); the credit caps match the docs' "Usage Credit Allowance" table. Every tier gets the same three models — **GLM-5.4, GLM-5.3 and GLM-5.3-Flash** — plus the Vision, Web Search, Web Reader and Zread MCP servers. The 5-hour bucket refreshes five hours after consumption; the weekly bucket resets every seven days from the day you subscribed.

## What one credit is worth

Z.ai publishes the formula: model credit usage = (input tokens × input multiplier + cached input tokens × cached multiplier + output tokens × output multiplier) / 10,000. The multipliers are where the price hides:

| Model | Input | Cached input | Output |
|---|---|---|---|
| GLM-5.4 | 4.6 | 1.1 | 16 |
| GLM-5.3 | 6.9 | 1.7 | 24 |
| GLM-5.3-Flash | 1.15 (was 2.3) | 0.28 (was 0.56) | 4 (was 8) |

MCP tool calls cost a flat 1.2 credits per call. Do the conversion and **1M GLM-5.4 input tokens = 460 credits, cached input = 110 credits, output = 1,600 credits**. Two promos stack on top: off-peak usage is billed at 50% of the standard credit rate (peak is only Monday–Friday, 14:00–18:00 UTC+8), and GLM-5.3-Flash carries a 50% discount from 24 November 2026 to 31 January 2027.

## What a million tokens costs at full quota

Divide each plan's price by the credits it actually gives you in a month (a weekly cap × 4.29 weeks), then multiply by the credits per million tokens:

| Plan | $ per 1,000 credits | Effective input / 1M | Cached / 1M | Output / 1M |
|---|---|---|---|---|
| Lite | $0.420 | $0.193 | $0.046 | $0.672 |
| Pro | $0.311 | $0.143 | $0.034 | $0.498 |
| Max | $0.280 | $0.129 | $0.031 | $0.448 |

Z.ai's list API price for the same model is **$1.40 input / $0.26 cached / $4.40 output** — so a plan you exhaust every week costs roughly **6.5× to 10× less per token** than the API, and half that again outside peak hours (Lite output drops to about $0.336 per million). Z.ai's own estimate, at a 95% cache-hit rate, is that Lite covers **72–146M GLM-5.4 tokens per week** — that is 310–625M a month, or roughly **3–6 cents per million tokens blended**.

## The catch: partial usage, no fallback

That per-token number is only real if you spend the whole quota. Use 25% of Lite and your $18 has bought $4.50 of list-price tokens — the same as paying **$72 per equivalent month**. Nothing rolls over.

Worse, the plan does not degrade gracefully. Z.ai's FAQ is explicit: when quota runs out you wait for the next 5-hour window, the system will **not** deduct from your account balance, and **"API calls outside the plan are not available"** — a Coding Plan key cannot quietly become pay-as-you-go. Subscriptions are also non-refundable, and a same-tier upgrade (monthly → annual) only starts when the current period ends.

## Three traps before you subscribe

1. **Supported tools only, with a specific base URL.** The plan is licensed for its official tool list (Claude Code, Codex, Cline, OpenCode, ZCode, Roo Code, Kilo Code, Crush, Goose, Cursor, OpenClaw and others). Anthropic-protocol tools such as Claude Code and Goose use `https://api.z.ai/api/anthropic`; other OpenAI-style clients use `https://api.z.ai/api/coding/paas/v4`, and the Responses API is `https://api.z.ai/api/v1`. Point the key at anything else and you get "1113 Insufficient Balance" or an account-balance charge.
2. **Coding Plan keys and standard API keys are separate since 16 October 2026.** Dropping your ordinary Z.ai key into Claude Code does not consume plan quota — it bills pay-as-you-go. Create the key from the Coding Plan page.
3. **Three models, nothing else.** GLM-5.4, GLM-5.3 and GLM-5.3-Flash. Open weights published on 23 December do not override the plan's tool and model limits.

![Z.ai GLM Coding Plan quick start: the three base URLs for Anthropic Messages, OpenAI Chat Completions and OpenAI Responses](../../../assets/images/blog/glm-coding-plan-price-2.png)

*The endpoint table from docs.z.ai/devpack/quick-start (screenshot 25 December 2026).*

## Coding Plan, pay-as-you-go, or an aggregator?

- **Coding Plan** wins when you code inside one of the supported tools most weekdays and genuinely burn the 5-hour and weekly credits. Max's $0.28 per 1,000 credits only beats Pro by 10%, so Pro is the better step up unless peak-time capacity is the bottleneck.
- **Pay-as-you-go** wins for bursts, big one-off refactors, or non-coding traffic (batch jobs, vision, document pipelines) that the plan's tool gate does not cover — and it is the only option when you need GLM-5.4's 1M context from your own code.
- **Aggregators do not carry GLM today.** A `GET https://api.poixe.com/v1/models` check on 25 December 2026 returned **188 model IDs and no GLM model at all**, so Poixe's 20%-off list price and free tier do not apply to Z.ai's models. If your stack mixes Claude, GPT, Gemini and DeepSeek, that is one key at a discount; GLM stays a second, separate key. We compared the GLM API price routes in [GLM 5.4 API pricing](/blog/posts/en/glm-5-4-api-pricing/) and the weight release in [GLM-5.4 open weights](/blog/posts/en/glm-5-4-open-weights/).

The short version: at list prices the GLM Coding Plan is a good deal for a daily driver inside Claude Code or Codex, and an expensive one if you only use it in bursts. Pick Lite to test your real weekly burn, track it in the Z.ai console for two weeks, and only then decide between Pro and a plain API key — remembering that if you later switch to an aggregator, [choosing a relay is a separate checklist](/blog/posts/en/claude-code-china-relay-guide/).

## Sources

- Z.ai — GLM Coding Plan overview, quotas, multipliers, off-peak rule (fetched 2026-12-25): https://docs.z.ai/devpack/overview
- Z.ai — Quick Start, endpoint table (fetched 2026-12-25): https://docs.z.ai/devpack/quick-start
- Z.ai — Coding Plan FAQ, quota exhaustion, 1113 Insufficient Balance, refunds (fetched 2026-12-25): https://docs.z.ai/devpack/faq
- Z.ai — API Key Management Guide, separate keys since 16 October 2026 (fetched 2026-12-25): https://docs.z.ai/devpack/notice/api-key-management
- Z.ai — GLM Coding Plan subscription page (prices, December 2026): https://z.ai/subscribe
- Z.ai — GLM-5.4 API pricing guide, list price $1.40/$4.40: https://docs.z.ai/guides/overview/pricing
- Poixe AI — model list `GET https://api.poixe.com/v1/models` (188 IDs, no GLM, checked 2026-12-25): https://poixe.com/pricing
