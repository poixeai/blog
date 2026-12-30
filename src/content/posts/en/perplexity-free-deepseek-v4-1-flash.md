---
title: "Perplexity free coding: DeepSeek V4.1 Flash and Amazon Ergo 1.0 cost $0 as orchestrator through January 31, 2027"
pubDatetime: 2026-12-30T19:20:00Z
modDatetime: 2026-12-30T19:20:00Z
description: "Perplexity's December 27 post makes DeepSeek V4.1 Flash and Amazon Ergo 1.0 free for paid Pro, Max and Enterprise subscribers in the Mac app, Windows app and CLI until January 31, 2027 — but only for the orchestrator model. Here is the list price of what the waiver covers, what still bills, the January 15 cutoff for the 1017 snapshot, and how it compares with paying $0.2388 per million on Poixe."
tags: [perplexity, deepseek, free-tier, api-pricing, coding-agent]
draft: false
ogImage: "../../../assets/images/blog/perplexity-free-deepseek-v4-1-flash-cover.png"
---

![Perplexity's Orchestrator Models & Pricing page with the DeepSeek tab selected, captured 2026-12-31](../../../assets/images/blog/perplexity-free-deepseek-v4-1-flash-cover.png)

*Perplexity's own price list for the two models it is now giving away in its apps: `perplexity/deepseek-v4.1-flash` and `-1214` at $0.30 in / $1.20 out per million tokens, $0.006 cached. Captured 2026-12-31.*

Perplexity announced on December 27 that paid Pro, Max and Enterprise subscribers can code with **DeepSeek V4.1 Flash** or **Amazon Ergo 1.0** for free in the Mac app, Windows app and the Perplexity CLI through **January 31, 2027**. The post was short: pick either model in the app's model picker, or type `/model` in the CLI. It has since been read 126,000 times, which is a fair sign of how many people want a cheaper coding agent in January.

The details that decide whether you actually save money are in the follow-up and in Perplexity's own documentation, not in the headline.

## What "free" covers: the orchestrator model only

Perplexity runs a multi-model harness. One model is the **orchestrator**: it reads the repo, plans the steps, calls tools and can hand a subtask to another model such as Claude, GPT, Gemini or Grok. Perplexity's follow-up clarified that the waiver applies when DeepSeek V4.1 Flash or Ergo 1.0 is the orchestrator.

So:

- **Free:** tokens consumed by the orchestrator itself.
- **Still billed:** anything delegated to another model. A session that keeps escalating to a frontier model has a zero line on one row and a normal bill on the rest.
- **Not included:** free accounts, the web app, and the Perplexity API. The Orchestrator API price list still shows normal rates for both models.

There is also a separate pot of money expiring first. Perplexity gave paying Mac, Windows and CLI users 100,000 holiday credits (about $1,000 at its 100 credits = $1 rate) on December 24, and those expire **January 2, 2027 at 11:59 p.m. PT**. Spend those before the waiver matters.

## What you are getting, at list price

Both models sit in **Tier 0**, the lowest usage tier, so a new account can call them. Prices below are from `docs.perplexity.ai/docs/orchestrator/models`, read on December 31, 2026.

| Model ID | Input / output / cache read ($ per 1M) | Context / max output | Notes |
| :--- | :--- | :--- | :--- |
| `perplexity/deepseek-v4.1-flash` | 0.30 / 1.20 / 0.006 | 262,144 / 65,536 | serves V4.1-Flash-1017, **sunset January 15, 2027** |
| `perplexity/deepseek-v4.1-flash-1214` | 0.30 / 1.20 / 0.006 | 1,048,576 / 393,216 | the December 14 checkpoint; pick this one |
| `amazon/ergo-1.0` | 1.00 / 3.00 / 0.03 | 1,000,000 / 131,072 | not for strict zero-data-retention orgs; cache writes bill 1.25× |

![Amazon tab of the same Perplexity pricing page, showing amazon/ergo-1.0 at $1.00 input and $3.00 output per million tokens](../../../assets/images/blog/perplexity-free-deepseek-v4-1-flash-2.png)

*The Amazon tab: `amazon/ergo-1.0` lists at $1.00 input, $3.00 output, $0.03 cached read per million. Captured 2026-12-31.*

Ergo 1.0 is Amazon's open-weight model from December 1: a 1.1-trillion-parameter MoE with 55 billion active parameters and a 1M-token context. DeepSeek V4.1 Flash is the coding-and-terminal model, and Perplexity added the 1214 snapshot to its Orchestrator API on December 15.

## What five weeks of "free" is worth

Take a month-shaped workload of 10M uncached input tokens and 2M output tokens:

| Workload | DeepSeek V4.1 Flash | Amazon Ergo 1.0 |
| :--- | ---: | ---: |
| 10M in + 2M out at Perplexity list price | $5.40 | $16.00 |
| As orchestrator through Jan 31 | $0 | $0 |
| 100M in + 20M out at list price | $54.00 | $160.00 |
| 10M in + 2M out on Poixe AI (`deepseek-flash`, 8.0折) | $4.30 | not listed |

The Poixe number is the same V4.1 Flash weights sold through a relay: Poixe lists `deepseek-flash` (and the legacy `deepseek-v4-flash` name) at a list price of $0.2985 input / $1.194 output / $0.00597 cache per million, which at its 8.0折 comes to **$0.2388 / $0.9552 / $0.00478** — checked against `price_v2` on December 31, 2026. With half the input cached, that workload drops to $3.13. Poixe's 188 model IDs do not include `amazon/ergo-1.0` (checked the same day on `api.poixe.com/v1/models`), so Ergo stays a Perplexity-or-Bedrock model for now.

Now the reality check: if your orchestrator delegates 20% of those tokens to Claude Opus 5.6, that slice alone costs $16 at Perplexity's list rates — more than half of the $28.80 the same mix would cost at list. "Free" here means free supervision, not free coding.

## Three things that will bite you

1. **The 1017 ID dies inside the free window.** `perplexity/deepseek-v4.1-flash` is the October 17 checkpoint and sunsets on January 15, 2027 — two weeks before the promotion ends. If your saved default points at it, switch to `perplexity/deepseek-v4.1-flash-1214` now; the two IDs have the same per-token rates.
2. **Enterprise and Ergo disagree between two Perplexity pages.** The announcement lists Enterprise among eligible plans. A Perplexity help page last modified December 25 said Ergo was not available on Enterprise Computer plans. Check your own model picker: whatever appears there is what your account gets.
3. **Ergo's API quirks are still there.** Strict zero-data-retention organisations cannot call it, it has no AI content watermarking, and if a request carries more than 70 strict function tools or 16 union-typed parameters, the API silently turns strict mode off instead of failing.

## How to turn it on

1. Sign in with a paid Pro, Max or Enterprise account on the Mac app, Windows app or the Perplexity CLI.
2. In the app, open the model picker and choose DeepSeek V4.1 Flash or Amazon Ergo 1.0. In the CLI, type `/model`.
3. Start a session and watch the usage page: the orchestrator row should be $0, and any delegated row should not be.

## Why Perplexity is doing this

It has run the play before. Its API changelog records DeepSeek V4.1 Flash and GLM 5.3 Flash being free on the Orchestrator API from December 2 to 16; that giveaway was not renewed, and the current waiver deliberately excludes the API. This round is narrower in surface — desktop apps and CLI, not the API — and much longer, which reads like habit formation: get developers used to an open-weight orchestrator inside Perplexity's harness.

For anyone billing tokens through an API, nothing changed on December 27. DeepSeek still sells `deepseek-flash` at $0.30 / $1.20 per million at peak, half that off-peak, and Poixe's 8.0折 is $0.2388 / $0.9552. If you already pay for Pro, run the free orchestrator for January and keep the credits for work that escalates; if you don't, one month of Pro bought for this offer only pays off if you will code in the desktop app or CLI.

## Sources

- [Perplexity on X, announcement post, 2026-12-27 21:56 UTC](https://x.com/perplexity_ai/status/2137306673471742213) — read via the fxtwitter API on 2026-12-31
- [Perplexity API docs: Orchestrator Models & Pricing](https://docs.perplexity.ai/docs/orchestrator/models) — model IDs, prices, context limits, 1017 sunset, Ergo restrictions, read 2026-12-31
- [AlphaSignal, "Perplexity Drops Fees for DeepSeek V4.1 Flash and Ergo Coding Agents"](https://alphasignal.ai/news/perplexity-drops-fees-for-deepseek-v4-1-flash-and-ergo-coding-agents)
- [i10x.ai, "Perplexity coding gets free DeepSeek and Amazon Ergo until January 31"](https://i10x.ai/news/perplexity-coding-free-deepseek-amazon-ergo-january-2027) — follow-up wording, $28.80 / $16 delegation math, December 2–16 API giveaway
- [dev.to, "Perplexity Makes DeepSeek Flash and Amazon Ergo Free Until January 31"](https://dev.to/paullovelace/perplexity-makes-deepseek-flash-and-amazon-ergo-free-until-january-31-orchestrator-tokens-cost-1ic4) — Enterprise/Ergo conflict and credit expiry
- [Perplexity, 100,000 holiday credits notice](https://poixeai.github.io/blog/posts/en/perplexity-holiday-credits-100000/) — 100 credits = $1, expiry January 2, 2027
- `https://backend.poixe.com/api/tool/price_v2` and `https://api.poixe.com/v1/models`, read 2026-12-31 (188 model IDs, no Ergo)
- [docs.poixe.com pricing](https://docs.poixe.com/cn/docs/models-pricing/pricing) and [poixe.com/pricing](https://poixe.com/pricing)
