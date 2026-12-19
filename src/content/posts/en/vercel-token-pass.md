---
title: "Vercel Token Pass: $5/month for up to $100 of open-weight model tokens — and the 5-hour catch (December 2026)"
pubDatetime: 2026-12-19T14:05:00Z
modDatetime: 2026-12-19T14:05:00Z
description: "Vercel Token Pass now starts at $5/month for up to $100 in list-price usage across 8 open-weight models through AI Gateway, with a 20% per 5-hour window cap, ZDR, and a $20 Plus tier. Full pricing table, featured model IDs, fallback behavior and Poixe comparison."
tags: [vercel, ai-gateway, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/vercel-token-pass-cover.png"
---

![Vercel Token Pass now starts at $5 for up to $100 in tokens](../../../assets/images/blog/vercel-token-pass-cover.png)

*Vercel's Token Pass announcement card, December 18, 2026 (Vercel changelog).*

On December 18, 2026, Vercel restructured **Token Pass** into two monthly tiers on Hobby and Pro teams: **$5/month for up to $100 in list-price usage** and **$20/month (Token Pass Plus) for up to $200 with no time-window cap**. The old plan is no longer sold to new customers.

At face value it is a 20× deal: $5 for $100 of tokens. The details matter more than the headline, because only eight open-weight models qualify, the usage multiplier varies by model, and the $5 tier paces spending through a fixed 5-hour window.

## What Token Pass actually is

Token Pass is a monthly per-team subscription for "featured open-weight models" routed through Vercel AI Gateway, served by a provider Vercel calls Wafer. You use it with any coding agent or app connected to AI Gateway — Vercel names fx, Pi, Cline, Command Code and any AI SDK app, and the docs also list Claude Code, Codex and OpenCode setup steps.

| Item | Token Pass ($5/month) | Token Pass Plus ($20/month) |
|---|---|---|
| Monthly usage value | Up to $100 in list-price usage (varies by model) | Up to $200 in list-price usage |
| 5-hour window | Fixed window capped at 20% of monthly allowance, starts on first request | No 5-hour window |
| Allowance expiry | End of billing period, no rollover | End of billing period, no rollover |
| Data handling | Zero data retention | Zero data retention |
| Eligibility | Hobby and Pro teams | Hobby and Pro teams |

![Vercel Token Pass documentation "At a glance" table with tiers, 5-hour limit and featured models](../../../assets/images/blog/vercel-token-pass-2.png)

*The official "At a glance" table on vercel.com/docs/ai-gateway/token-pass (screenshot, 2026-12-19).*

First charges are prorated for the days left in the billing period, and Enterprise teams cannot subscribe. Cancel at the end of the period, no refunds.

## The eight featured models and what $5 buys for each

Token Pass bills each request against the model's list price, then applies a tier multiplier. That is why "up to $100" is really a different number per model.

| Featured model (ID) | List price in / cached / out per 1M | $5 tier covers | Per 5-hour window |
|---|---|---|---|
| GLM 5.3 (`zai/glm-5.3`) | $1.40 / $0.26 / $4.40 | $100 | $20 |
| DeepSeek V4.1 Flash (`deepseek/deepseek-v4.1-flash`, 1017, 1214) | $0.15 / $0.003 / $0.60 | $50 | $10 |
| Kimi K3.1 Pro (`moonshotai/kimi-k3.1-pro`) | $2.00 / $0.20 / $10.00 | $25 | $5 |
| Kimi K3 (`moonshotai/kimi-k3`) | $3.00 / $0.30 / $15.00 | $25 | $5 |
| Amazon Ergo 1.0 (`amazon/ergo-1.0`) | $1.00 / $0.03 / $3.00 | $25 | $5 |
| GLM 5.3 Flash (`zai/glm-5.3-flash`) | $0.15 / $0.03 / $0.50 | $25 | $5 |

The allowance is one shared pool: if you split it across GLM 5.3 and Kimi, you are spending the same budget at different multipliers. Token Pass Plus doubles each figure to $200 list-price and drops the 5-hour window.

## Catch 1: the 5-hour window on the $5 tier

The $5 tier does not let you burn $100 in an afternoon. A fixed 5-hour window — starting on your first featured-model request when no window is active — allows at most **20% of the monthly allowance** to be withdrawn. For GLM 5.3 that is $20 of list-price usage per window; for DeepSeek V4.1 Flash, $10.

Heavy coding-agent afternoons will hit this. The reset is time-based (UTC reset time is shown in the Token Pass tab), and `Retry-After` tells you how long. The $20 Plus tier is the version without the window.

## Catch 2: fallback can bill your regular credits

What happens at the limit depends on the key type:

- **Standard AI Gateway key, OIDC token or Vercel sign-in:** requests keep working by falling back to the normal provider chain and billing your team's AI Gateway credits at the serving provider's rates. If you do not want surprise charges, this is the key type to avoid for the pass.
- **Token Pass-scoped key:** strictly limited. It returns `429` at the 5-hour limit, `403` when the monthly allowance is used up, and `403` for any non-featured model — no fallback, no extra charges. Create one with **Restrict to Token Pass only** in Advanced Configuration, or `vercel ai-gateway api-keys create --token-pass`.

The scoped key is the safe choice if the point is a hard cap. It also locks you out of everything else: non-featured models, image, video, audio and embedding models, and "fast variants" of featured models are all excluded from Token Pass.

Also worth knowing: zero data retention is included with Token Pass, and Vercel waives the $0.10 per 1,000-request team-wide ZDR fee for featured-model requests while credit remains. Failover providers are not guaranteed ZDR unless team-wide ZDR is enforced.

## The holiday bundle

A separate December 18 changelog pairs Pro with Token Pass for **$10 for the first month**: up to $100 in Token Pass tokens, $20 of monthly infrastructure credit on Pro, and one eligible domain free for the first year. The offer runs from 1:30pm PST on December 18, 2026 through 11:59pm PST on January 3, 2027, for teams new to both products, and renews at $25/month unless canceled. Token credits apply only to eligible Token Pass models.

## Token Pass vs pay-as-you-go relays like Poixe AI

Token Pass is a subscription with expiring credit and a fixed model list. Poixe AI is the opposite model: a $5 minimum top-up, pay-as-you-go across all major vendors, billed at 80% of official list price. Checked 2026-12-19:

| | Vercel Token Pass | Poixe AI |
|---|---|---|
| Billing | $5 or $20 per team per month, resets monthly | Pay-as-you-go, $5 minimum top-up |
| Credit expiry | Unused allowance expires each billing period | Balance-based top-up |
| Models | 8 featured open-weight models | 186 models (2026-12-19), incl. Claude, GPT, Gemini, Grok, Qwen, DeepSeek, Kimi |
| Free models | None | ~106 free models |
| Frontier models (Claude / GPT / Gemini) | Not covered | Covered at official price × 0.8 |
| Hard cap | Only with a Token Pass-scoped key | Spend what you topped up |
| Data | Zero data retention | Standard gateway forwarding |

If you mostly use GLM 5.3, DeepSeek V4.1 Flash or Kimi K3.1 Pro and want a predictable monthly bill, $5 for up to $100 of list-price usage is hard to beat — as long as you stay under 20% per 5-hour window or pay $20. If you want one key for Claude, GPT, Gemini and everything else, or you hate expiring credits, Token Pass is not a replacement for a pay-as-you-go relay.

## Sources

- [Vercel Changelog — Token Pass now starts at $5 for up to $100 in tokens](https://vercel.com/changelog/token-pass-now-starts-at-5-for-up-to-100-in-tokens) (December 18, 2026)
- [Vercel Changelog — Holiday bundle: $10 for Pro and Token Pass](https://vercel.com/changelog/holiday-bundle-10-for-pro-and-token-pass) (offer window, renewal price)
- [Vercel Docs — Vercel Token Pass](https://vercel.com/docs/ai-gateway/token-pass) (tiers, 5-hour window, per-model allowance, list prices, ZDR, FAQ; last updated December 17, 2026, checked 2026-12-19)
- [Vercel Docs — Token Pass Models and Routing](https://vercel.com/docs/ai-gateway/token-pass/models-and-routing) (routing, fallback, scoped keys, 403/429 errors)
- [Poixe AI models](https://api.poixe.com/v1/models) and [Poixe pricing](https://poixe.com/pricing) (186 models, ~106 free, ×0.8, $5 minimum; checked 2026-12-19)
- Related on this blog: [Gemini Helium cost per task](/blog/posts/en/gemini-helium-cost-per-task/), [Cheapest LLM API for coding](/blog/posts/en/cheapest-llm-api-for-coding/), [OpenRouter vs Poixe AI](/blog/posts/en/openrouter-vs-poixe-ai-2026/)
