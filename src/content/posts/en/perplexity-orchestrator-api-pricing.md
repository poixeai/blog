---
title: "Perplexity API pricing: Orchestrator rates, usage tiers and the new 128 MiB limit (December 2026)"
pubDatetime: 2026-12-30T03:30:00Z
modDatetime: 2026-12-30T03:30:00Z
description: "Perplexity's Orchestrator API bills every model at list price, locks Claude Opus 5.6 behind a $250 usage tier, and just raised the request body limit from 32 MiB to 128 MiB. The December rate table for the models people actually call, what each tier unlocks, the ZDR exclusions, and what the same tokens cost at the 8.0× discount on Poixe."
tags: [perplexity, api-pricing, orchestrator, api-relay, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/perplexity-orchestrator-api-pricing-cover.png"
---

![Perplexity Orchestrator Models & Pricing page, Anthropic tab, captured 2026-12-30](../../../assets/images/blog/perplexity-orchestrator-api-pricing-cover.png)

*Perplexity's Orchestrator Models & Pricing page, Anthropic tab — USD per million tokens, captured 2026-12-30.*

"Perplexity API pricing" used to mean one thing: $5 per 1,000 Sonar searches. Since the Orchestrator API came out of private preview, the same key also serves Claude, GPT, Gemini, Grok, Ergo and open-weight models — per token, at each model's list rate, with no per-request fee. That makes it a direct comparison with any API relay, so here is the actual bill, the rules attached to it, and where a relay comes out cheaper.

## One key, four request formats

The Orchestrator API is stateless: send the whole conversation every time. `previous_response_id` and other server-side state fields return HTTP 400. Web search is *not* included — for grounded answers you use the Agent API, and for ranked results the Search API ($5 per 1,000 requests, $1 for Fast Search).

| Format | SDK base URL |
|---|---|
| OpenAI Chat Completions | `https://api.perplexity.ai/orchestrator/v1` |
| OpenAI Responses | `https://api.perplexity.ai/orchestrator/v1` |
| Anthropic Messages | `https://api.perplexity.ai/orchestrator` (no `/v1`) |
| Gemini `generateContent` | `https://api.perplexity.ai/orchestrator` (Gemini models only) |

Model IDs carry a vendor prefix: `anthropic/claude-opus-5-6`, `openai/gpt-6.3-astra`, `google/gemini-4-carbon`, `perplexity/deepseek-v4.1-flash-1214`. `perplexity/auto` picks a model per request and bills at the rate of whichever model served it.

## The December changelog: 32 MiB → 128 MiB

![Perplexity API changelog entry: Orchestrator API request size limit is 128 MiB](../../../assets/images/blog/perplexity-orchestrator-api-pricing-2.png)

*The changelog entry, captured 2026-12-30. The limit applies to the whole body, including inline base64 images.*

- **Request body limit is now 128 MiB** (134,217,728 bytes), up from 32 MiB, on `/chat/completions`, `/messages` and `/responses`. A bigger body returns HTTP 413 — and the response may be an HTML page instead of a JSON error object, so check the status code first. Individual models can still accept less: `anthropic/claude-haiku-4-5` returns 400 `Input is too long.` at roughly 32 MB.
- **Anthropic prompt caching has only a 5-minute TTL.** `prompt_cache_options.ttl` accepts `"5m"`; `"30m"` is deprecated on Anthropic models and applied as five minutes. `/responses` now reports `"ttl": "5m"` rather than `"30m"`.
- **DeepSeek V4.1 Flash 1017 sunsets on January 15, 2027.** Move `perplexity/deepseek-v4.1-flash` to `perplexity/deepseek-v4.1-flash-1214`, which has a 1,048,576-token context window and can generate up to 393,216 tokens including reasoning.

## The rate table, with a relay next to it

Perplexity bills list price. Poixe's price sheet carries the official list price plus a `0.8` multiplier (`8.0 折` on its pricing page), and it discounts cache reads the same way. Prices are USD per million tokens, both sides checked on 2026-12-30.

| Model | Perplexity Orchestrator (in / cache / out) | Tier | Poixe 8.0× (in / cache / out) |
|---|---|---|---|
| Claude Opus 5.6 | 4.00 / 0.20 / 20.00 | Tier 2 | 3.20 / 0.16 / 16.00 |
| Claude Sonnet 5.6 | 2.00 / 0.10 / 10.00 | Tier 1 | 1.60 / 0.08 / 8.00 |
| GPT-6.3 Astra | 8.00 / 0.40 / 40.00 | Tier 1 | 6.40 / 0.32 / 32.00 |
| Gemini 4 Carbon | 4.00 / 0.20 / 20.00 | Tier 1 | 3.20 / 0.16 / 16.00 |
| Gemini 4 Neon | 3.00 / 0.15 / 15.00 | Tier 1 | 2.40 / 0.12 / 12.00 |
| Gemini 4 Hydrogen | 1.50 / 0.075 / 7.50 | Tier 1 | 1.20 / 0.06 / 6.00 |
| Kimi K3 | 3.00 / 0.30 / 15.00 | Tier 0 | 2.352 / 0.232 / 11.768 |
| DeepSeek V4.1 Flash 1214 | 0.30 / 0.006 / 1.20 | Tier 0 | 0.2388 / 0.0048 / 0.9552 |

Poixe uses bare IDs (`claude-opus-5-6`, `gpt-6.3-astra`, `gemini-4-carbon`, `deepseek-v4-flash`) instead of the vendor prefix, so migrating a script is a string edit. Its `/v1/models` listed 188 IDs on 2026-12-30, and the free page advertises 57%+ of the catalog at $0; top-ups start at $5. Note which entry is Anthropic: on Poixe the base URL has no `/v1` (`https://api.poixe.com`), while the OpenAI-compatible endpoints live under `https://api.poixe.com/v1`. Requests time out at 120 seconds.

## What a usage tier locks

Usage tiers are based on **cumulative credit purchases** over the account's lifetime, not on current balance: Tier 0 is $0, Tier 1 is $50+, Tier 2 is $250+, then $500, $1,000 and $5,000. A model's minimum tier sits in its row, and the gap bites immediately:

- `anthropic/claude-opus-5-6`, `claude-opus-5-5`, `claude-fable-5-2` require **Tier 2** ($250 of lifetime purchases).
- `google/gemini-4-carbon`, `gemini-4-neon`, `gemini-helium` and `gemini-4-hydrogen` require Tier 1.
- `perplexity/deepseek-v4.1-flash*`, `kimi-k3`, `glm-5.3-flash` and `hydra-1-flash` work from Tier 0.

Below the threshold you get HTTP 402 with a message naming the model, e.g. `The model 'anthropic/claude-opus-5-5' requires usage tier 2 or higher, and your organization is on tier 1.` Organisations with **strict zero data retention** can't call `claude-fable-5`, `-5-1`, `-5-2`, `claude-opus-5-6`, `gpt-6.3-astra`, `gpt-6.2-astra` or `amazon/ergo-1.0` at all (HTTP 403). Rate-limited requests (429) are not billed; the `Retry-After` header tells you how long to wait.

Poixe has no tier ladder — top-ups start at $5, and every model on the price sheet is callable.

## A worked example

Take one Claude Opus 5.6 turn: 100,000 input tokens, 80,000 of them cache hits, and 20,000 output tokens.

| | Perplexity | Poixe (8.0×) |
|---|---|---|
| Fresh input (20k) | $0.080 | $0.064 |
| Cache read (80k) | $0.016 | $0.0128 |
| Output (20k) | $0.400 | $0.320 |
| **Total** | **$0.496** | **$0.3968** |

The same arithmetic holds on every row of the table above: 20% is what the multiplier is for.

## Which bill makes sense

Pick Orchestrator if you want one key across Anthropic, OpenAI, Google, xAI, Amazon and open-weight models, per-request routing with `perplexity/auto`, and failover that you don't build yourself — and if your account has already crossed the tier needed for the model you want. Check your tier on the API Console pricing page before debugging a 402.

Pick a relay like Poixe if the bill is the point: list price minus 20%, cache reads discounted too, a $5 minimum, no usage tier, and ~106 free models to test with before you pay. One thing not to mix up: Perplexity's consumer credits (its help center's "100 credits equals $1" rate) are a separate purse from API billing — the holiday credit drops don't show up as API balance.

## Sources

- Perplexity Docs — [Orchestrator API quickstart](https://docs.perplexity.ai/docs/orchestrator/quickstart) (base URLs, formats, tier access)
- Perplexity Docs — [Orchestrator Models & Pricing](https://docs.perplexity.ai/docs/orchestrator/models) (rates, context, tiers, ZDR notes; checked 2026-12-30)
- Perplexity Docs — [Rate Limits & Usage Tiers](https://docs.perplexity.ai/docs/admin/rate-limits-usage-tiers) and [Orchestrator FAQ](https://docs.perplexity.ai/docs/orchestrator/faq)
- Perplexity Docs — [Changelog](https://docs.perplexity.ai/docs/resources/changelog) (128 MiB body limit, Anthropic cache TTL, DeepSeek V4.1 Flash sunset)
- Perplexity Docs — [API pricing](https://docs.perplexity.ai/docs/getting-started/pricing) (no per-request fee; Search API $5/1K)
- Poixe AI — [Pricing](https://poixe.com/pricing) and `https://backend.poixe.com/api/tool/price_v2` (list prices + 0.8 multiplier, checked 2026-12-30); [Docs quickstart](https://docs.poixe.com/cn/docs/get-started/quickstart)
- Poixe AI — `/v1/models` (188 IDs on 2026-12-30) and [free models page](https://poixe.com/products/free) (57%+ free)
