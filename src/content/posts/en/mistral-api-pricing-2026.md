---
title: "Mistral API pricing in 2026: no free API tier, Mistral 5 Nano at $0.105, and the $3 Erdős story behind it"
pubDatetime: 2026-12-23T02:20:00Z
modDatetime: 2026-12-23T02:20:00Z
description: "Mistral API pricing checked December 23, 2026: Mistral 5 Nano $0.105/$0.3 and Mistral 5 Flash $0.21/$0.6 per million tokens, Mistral Discovery's four Erdős problems solved for under $3, and why Free mode API calls fail with HTTP 402 code 2314."
tags: [mistral, api-pricing, ai-api-gateway, model-launch]
draft: false
ogImage: "../../../assets/images/blog/mistral-api-pricing-cover.png"
---

![Mistral Discovery: AI for Science & Science for AI. Open to all.](../../../assets/images/blog/mistral-api-pricing-cover.png)

*Mistral's announcement card for Mistral Discovery, published December 22, 2026.*

On December 22, 2026, Mistral announced [Mistral Discovery](https://mistral.ai/news/mistral-discovery/), a research team of about a dozen scientists built "in the spirit of Bell Labs" — with CNRS, INRIA, CERN, ASML and Samsung as partners. The blog post came with numbers designed to travel: Mistral 5 Nano solved four Erdős problems on a student laptop for under $3, Mistral 5 Flash scored a perfect 42/42 at this year's International Mathematical Olympiad for under $1, against $51 for Claude Fable 5.

Those numbers are worth reading, but they do not answer the questions developers actually type into Google: what does the Mistral API cost, is there a free tier, and does it beat what you already use? Here are the answers, checked against Mistral's docs on December 23, 2026.

## What Mistral's API costs today

Mistral publishes two tables that matter: the [inference pricing page](https://docs.mistral.ai/inference/pricing) (USD or EUR, per million tokens, Standard / Batch / Priority tiers) and a [model comparison page](https://docs.mistral.ai/inference/model-selection) with context size and licence. Standard tier, global endpoint, USD:

| Model | Input | Cached input | Output | Context | Status |
| --- | --- | --- | --- | --- | --- |
| Mistral 5 Nano | $0.105 | $0.0125 | $0.30 | 1M | Public Preview |
| Mistral 5 Flash | $0.21 | $0.025 | $0.60 | 1M | Public Preview |
| Mistral Small 4 | $0.15 | – | $0.60 | – | GA |
| Mistral Large 4 | $0.70 | $0.07 | $2.10 | 1M | GA |
| Ministral 3 (3B / 8B / 14B) | $0.10 / $0.15 / $0.20 | – | $0.10 / $0.15 / $0.20 | – | GA |
| Magistral Small / Medium | $0.50 / $2.00 | – | $1.50 / $5.00 | – | GA |

Two details are easy to miss. A "Regional inference (+10%)" switch on the pricing page adds ten percent for EU-only data processing. And the same table now sells other labs' models: DeepSeek V4.1 Flash 1017 at $0.30 input / $0.007 cached / $1.20 output, GLM 5.3 Flash at $0.15 / $0.03 / $0.50, GLM 5.3 and GLM-5.4 at $1.40 / $4.40. La Plateforme is no longer Mistral-only.

![Mistral docs pricing table, December 23, 2026](../../../assets/images/blog/mistral-api-pricing-2.png)

*The Generalist models table on docs.mistral.ai, 2026-12-23: Mistral 5 Nano and Flash are the first two rows.*

## Is there a free Mistral API tier? No — you get a 402

This is the part that still gets quoted from 2024. The docs are explicit in [Usage and rate limits](https://docs.mistral.ai/admin/billing-usage/usage-limits): Free mode includes a monthly allowance for trying Vibe and Studio, **but no API usage**. You can create an API key in Studio, and then every chat completion fails with HTTP status `402` and code `2314` until you either turn on pay-as-you-go with prepaid credits or move to Pro, Max or Team.

The rest of the billing model, from [Subscription](https://docs.mistral.ai/admin/billing-usage/subscriptions):

- Pro, Max and Team include API usage; Max includes 5x Pro's monthly API usage (rate limits stay the same as Pro's).
- Included monthly usage renews each month. When it runs out, extra usage only continues if pay-as-you-go is enabled and your prepaid credit balance covers it.
- Usage from third-party coding tools and harnesses counts against the API allowance, not Vibe.
- Rate limits (tokens per minute, requests per second) are per model and shown in Admin Panel › API › Rate limits.

So "Mistral API free tier limits" has a one-line answer: there is no free API tier; there is a paid plan with an included monthly allowance, or prepaid credits.

## What the Discovery numbers do and don't prove

From the announcement, on Mistral's own evaluations:

- **Four Erdős problems, four solutions, under $3** — produced by Mistral 5 Nano on a student laptop.
- **IMO: 42/42** for both Mistral 5 Flash and Claude Fable 5, at under $1 for Flash versus $51 for Claude. Nano cleared the gold-medal threshold of 29 points for about $2.
- **Putnam (December 5, 2026):** both Nano and Flash solved 11 of 12 problems (small errors on C2 for Nano, D3 for Flash).
- **Benchmarks:** Mistral 5 Flash and Nano lead open-weight models on CritPt, RiemannBench, BrokenArXiv and the MathArena leaderboard — ahead of Claude Fable 5.1 on CritPt and RiemannBench, at about one-seventh the size of Kimi K3.1.
- **Team and partners:** about 12 scientists, two physics preprints with École Polytechnique (arXiv:2612.08449, arXiv:2612.15105), a CERN letter of intent on a model trained on simulated LHC collisions, plus ASML and Samsung work.

The caveat: every one of those results is company-run — sandboxed, no web access, no tools, judged by an independent frontier model, with contamination checks Mistral describes but outside researchers have not audited. Both Mistral 5 models are still labelled Public Preview, and the earlier Mistral 5 launch post noted the "modified MIT" licence rather than plain MIT.

## If you just want cheap tokens this week

Poixe AI does not list Mistral models — the `/v1/models` snapshot on 2026-12-23 10:00 CST returned 188 IDs, none from Mistral. So if you need `mistral-5-flash` specifically, you buy it on La Plateforme at the prices above. If you need a cheap model for coding or bulk text work and the vendor does not matter, here is what the same job costs on Poixe at its standing 8.0折 (list price × 0.8), checked the same morning:

| Model on Poixe | List input / output | After 8.0折 (input / output) | Cached input |
| --- | --- | --- | --- |
| DeepSeek V4 Flash | $0.2985 / $1.1940 | $0.2388 / $0.9552 | $0.0048 |
| Kimi K2.7 Code | $0.96 / $3.97 | $0.768 / $3.176 | $0.152 |
| Qwen3 Coder 480B | $0.82 / $3.28 | $0.656 / $2.624 | – |
| Doubao Seed 1.6 | $0.11 / $1.10 | $0.088 / $0.880 | – |
| Claude Haiku 5.5 | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |
| GPT-6 Luna | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |
| Gemini 3.5 Flash Lite | $0.30 / $2.50 | $0.24 / $2.00 | $0.024 |

Numbers are per million tokens. Base URL is `https://api.poixe.com/v1`, the balance starts at $5, and Claude/Gemini also have native endpoints (Anthropic Messages at `https://api.poixe.com`, no `/v1`). DeepSeek V4 Flash at $0.2388 input is roughly the same price band as Mistral 5 Flash, while Claude Haiku 5.5 and GPT-6 Luna at $0.08 are closer to Mistral 5 Nano's $0.105 — so the Discovery story is less about a price breakthrough and more about what a very small model can now solve.

That is probably the more useful takeaway from December 22: not that Mistral undercut everyone, but that a $0.105-per-million model is being asked to do mathematics that used to be a headline. Whether you run it on Mistral's cloud, on a laptop as open weights, or on a gateway that serves something else, check the price table and the preview label before you migrate a pipeline.

## Sources

- [Mistral Discovery: Frontier AI in the hands of scientists (Dec 22, 2026)](https://mistral.ai/news/mistral-discovery/)
- [Mistral Docs: Pricing](https://docs.mistral.ai/inference/pricing)
- [Mistral Docs: Compare models](https://docs.mistral.ai/inference/model-selection)
- [Mistral Docs: Usage and rate limits](https://docs.mistral.ai/admin/billing-usage/usage-limits)
- [Mistral Docs: Subscription](https://docs.mistral.ai/admin/billing-usage/subscriptions)
- [Poixe AI pricing](https://poixe.com/pricing)
