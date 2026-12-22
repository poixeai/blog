---
title: "SubQ Savant 1.5 API pricing: 4M context at $0.05/$0.25 per million (50% off), model ID subq-savant-1.5 (December 2026)"
pubDatetime: 2026-12-22T10:25:00Z
modDatetime: 2026-12-22T10:25:00Z
description: "Subquadratic shipped SubQ Savant 1.5 on 21 December 2026: the same 4M-token window, stronger coding and tool calling, and 50% off until 27 December 11:59 PM PST — $0.05 input / $0.005 cached / $0.25 output per million tokens. Model ID subq-savant-1.5, rate limits, forced-reasoning defaults, Artificial Analysis scores, and what to use on Poixe AI instead."
tags: [subq, subquadratic, long-context, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/subq-savant-1-5-api-pricing-cover.png"
---

![Subquadratic's official card for SubQ Savant 1.5, 21 December 2026](../../../assets/images/blog/subq-savant-1-5-api-pricing-cover.png)

*Subquadratic's launch card for SubQ Savant 1.5 (21 December 2026). Image: Subquadratic.*

Subquadratic released **SubQ Savant 1.5** on December 21, 2026 — a new checkpoint on the same 4-million-token context model that launched on December 2 and, by the company's count, served **100 trillion tokens to more than 250,000 users in its first 19 days**. The window and the price stay the same; coding, tool calling and latency are what changed. And for seven days the token price is halved across every distribution channel, including the first-party API and gateways.

On the API, that means **$0.05 input / $0.005 cached input / $0.25 output per million tokens** until **December 27, 11:59 PM PST** (December 28, 15:59 Beijing time), against list rates of $0.10 / $0.01 / $0.50.

## Savant 1.5 pricing per million tokens

| Item | List | 50% off (until Dec 27, 11:59 PM PST) |
|---|---|---|
| Input | $0.10 | **$0.05** |
| Cached input | $0.01 | **$0.005** |
| Output | $0.50 | **$0.25** |

Subquadratic's docs add three rules that matter for budgeting: rates are **the same at any prompt length** (no long-context surcharge), **reasoning bills as output** and shows up in `completion_tokens`, and image input is listed at $0.10 per million tokens. The 50% discount is described in the announcement as applying "across all distribution, including our first-party API and third-party gateways."

![Subquadratic's Savant 1.5 pricing section: list prices struck through, 50% off prices shown](../../../assets/images/blog/subq-savant-1-5-api-pricing-2.png)

*The "Available now, 50% off for the next 7 days" section of Subquadratic's announcement (screenshot 22 December 2026): input $0.10 → $0.05, cached $0.01 → $0.005, output $0.50 → $0.25.*

Worked at the rates above:

| Workload | 50% off | List |
|---|---|---|
| 4M input tokens, uncached (a full window) | $0.20 | $0.40 |
| 4M input tokens, all cached | $0.02 | $0.04 |
| 1M input + 200K output | $0.10 | $0.20 |
| 100K input + 20K output | $0.01 | $0.02 |

## How to call subq-savant-1.5

The API is OpenAI-compatible at `https://api.subq.ai/v1`, with both **Chat Completions** and **Responses** endpoints. Keys are created at console.subq.ai.

```bash
curl https://api.subq.ai/v1/chat/completions \
  -H "Authorization: Bearer $SUBQ_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model": "subq-savant-1.5", "messages": [{"role": "user", "content": "..."}]}'
```

The docs list the model as `subq-savant-1.5` with status **Early access**, a 4M-token context window, image input (text output), file input, function calling, structured outputs and reasoning. It is also on OpenRouter as `subquadratic/subq-savant-1.5`, and the launch post names OpenCode, Vercel, Baseten, Command Code, TrueFoundry and Hopscotch as other gateways.

Three defaults will bite you if you migrate code from another model: **reasoning cannot be turned off** (send `low`, `high` or `max`; `none` returns a 400), **temperature must be omitted or set to 1** (any other value returns a 400 on Chat Completions), and default reasoning effort is `high`. For cache hits across turns, keep sending the same `prompt_cache_key` (or `x-session-id` header).

## Benchmarks: a long-context specialist, not a frontier model

Artificial Analysis ran the numbers for all models in the table below (data as of December 20, 2026), with each model at its top published configuration:

| Benchmark | Savant 1.5 | Sonnet 5.5 | Opus 5.5 | Haiku 5.5 | GPT-6.3 Astra | DeepSeek 4.1 Flash 1214 |
|---|---|---|---|---|---|---|
| AA Coding Agent Index | 51.3 | 56.3 | 58.2 | 29.6 | 55.3 | 49.0 |
| SWE-Atlas-QnA-AA | **73.7%** | 64.2% | 65.9% | 33.9% | 55.1% | 63.4% |
| Terminal-Bench 4.1 | 49.0% | 65.7% | 64.6% | 31.8% | 66.2% | 54.0% |
| AA Intelligence Index | 37 | 52 | 55 | 34 | 61 | 38 |
| Context window | 4M | 1M | 1M | 1M | 1M | 1M |

The pattern is clear: it wins on answering questions about a whole codebase (73.7% on SWE-Atlas-QnA, the highest in the table), and trails Sonnet, Opus and Astra on agentic coding and general intelligence. Subquadratic also claims **90.8% on RULER at 4M tokens**. The comparison that matters most for cost is the long-context price: SubQ's footnote says Haiku 5.5 charges 5x list above 100K tokens and OpenAI models 2x above 272K, while Savant charges the same rate at any length.

## Rate limits and plans

Rate limits now scale automatically with cumulative credit purchases:

| Tier | Lifetime credit purchases | Requests / input / output per minute (Savant) |
|---|---|---|
| Start | $0 | 250 / 5M / 500K |
| Build | $100 | 500 / 10M / 1M |
| Scale | $500 | 1K / 20M / 2M |

Enterprises can ask for custom limits. For heavy daily users there are monthly subscriptions: **Explorer $50/mo** (Build limits) and **Adventurer $100/mo** (Scale limits), both without 5-hour caps.

## Is SubQ Savant 1.5 on Poixe AI?

Not as of December 22, 2026. Poixe's `/v1/models` returned **188 IDs**, and none matched `subq` or `savant`. If you want one key for everything else, the closest models on Poixe at the standard ×0.8 discount:

| Poixe model ID | Poixe in / out per 1M | 100K in + 20K out |
|---|---|---|
| `claude-haiku-5-5` | $0.08 / $0.40 | $0.016 |
| `gpt-6-luna` | $0.08 / $0.40 | $0.016 |
| `deepseek-v4-flash` | $0.239 / $0.955 | $0.043 |
| `claude-sonnet-5-5` | $1.60 / $8.00 | $0.32 |

So the 100K + 20K example costs **$0.01** on Savant 1.5 during the promo — 32 times cheaper than Sonnet 5.5 through Poixe at 8.0 折 ($0.32), or 40 times against Sonnet's $2 / $10 list ($0.40). Even at Savant's list rates the same request is $0.02, still 20 times under Sonnet list. The catch, of course, is capability: Sonnet, Opus and Astra remain stronger coding agents.

## Traps before you build on it

- **The 50% is a launch window, not a price.** It ends December 27, 11:59 PM PST (December 28, 15:59 Beijing time). Budget January at $0.10 / $0.50.
- **Default rate limits are one full window at a time.** Start tier gives 5M input tokens per minute, so a single 4M-token request eats 80% of it; trying to raise limits means buying credits ($100, then $500), not just asking.
- **Restricted parameters.** Reasoning is always on at `high` effort and temperature is fixed at 1. Migrating from a model that lets you disable reasoning will produce 400s until you strip those fields.
- **Benchmarks are vendor-curated.** Even though Artificial Analysis ran them, Subquadratic picked the set, and "frontier-level tool calling" and lower latency are claims from the launch post, not independent findings. There is no public third-party replication of 1.5 yet.
- **It is not a Sonnet replacement for hard coding.** AA Coding Agent Index 51.3 sits between DeepSeek 4.1 Flash (49.0) and Gemini 4 Hydrogen (52.3), below Sonnet 5.5 (56.3). Its edge is reading millions of tokens without RAG, not topping a coding leaderboard.
- **Docs still call it early access**, and the model page mixes 1.4 and 1.5 entries — check the Models API for what your key can call.

## FAQ

**How much does SubQ Savant 1.5 cost?** $0.05 input and $0.25 output per million tokens until December 27, 11:59 PM PST; $0.10 / $0.50 list after that. Cached input is $0.005 during the promo, $0.01 list.

**What is the model ID?** `subq-savant-1.5`, or `subquadratic/subq-savant-1.5` on OpenRouter. The base URL is `https://api.subq.ai/v1`.

**How big is the context window?** 4 million tokens, at the same price per token as short prompts.

**Can I call it through Poixe AI?** No — checked December 22, 2026, 188 model IDs, no SubQ entry. Use `https://api.subq.ai/v1` with a separate key, or Poixe for the rest of your stack.

## Sources

- [Subquadratic: SubQ Savant 1.5 — Improved Coding and Long-Horizon Agentic Tasks (21 December 2026)](https://subq.ai/subq-savant-1-5)
- [Subquadratic docs: Models & pricing](https://docs.subq.ai/using-the-api/models/) — model ID, status, endpoints, defaults and pricing, checked 22 December 2026
- [Subquadratic: Rate Limit Tiers (17 December 2026)](https://subq.ai/rate-limit-tiers)
- [Subquadratic homepage](https://subq.ai/) — "50% off until 11:59 PM PT Sun Dec 27"
- [Poixe AI model list](https://api.poixe.com/v1/models) (188 IDs) and [price_v2](https://backend.poixe.com/api/tool/price_v2) — ×0.8 discount, checked 22 December 2026
- Related on this blog: [Long-context API pricing 2026](/blog/posts/en/long-context-api-pricing-2026/), [Cheapest LLM API for coding](/blog/posts/en/cheapest-llm-api-for-coding/), [Poixe base URLs explained](/blog/posts/en/poixe-base-url-guide/)
