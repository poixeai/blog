---
title: "Gemini 4 Carbon API pricing: $4/$20 after the December 1 doubling, $3.20/$16 on Poixe"
pubDatetime: 2026-12-28T21:15:00Z
modDatetime: 2026-12-28T21:15:00Z
description: "Gemini 4 Carbon (gemini-4-carbon) doubled from the $2/$10 introductory rate to $4/$20 on December 1, 2026. Full tier table, before-and-after, worked cost examples, a live Poixe check ($3.20/$16 at 8折), and the traps: thinking tokens, no free tier, cache writes from January 12."
tags: [gemini, google, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-carbon-pricing-cover.jpg"
---

![Google's launch art for Gemini 4 Carbon](../../../assets/images/blog/gemini-4-carbon-pricing-cover.jpg)

*Google's launch art for Gemini 4 Carbon, published with the November 10 general-availability post (blog.google).*

Gemini 4 Carbon (`gemini-4-carbon`) was Google's first frontier model sold at a 50% introductory discount: $2 per million input tokens and $10 per million output when it opened to all paying developers on November 10, 2026. That discount ended on **November 30**, and since **December 1** the list price is **$4 per million input and $20 per million output**, cached input $0.20. Google's own changelog entry calls it "standard pricing"; a Google spokesperson told The Register it was "the scheduled end of temporary 50 percent introductory discounts."

If your bill jumped overnight, this is the whole reason. Below: the tier table, what changed, what the same model ID costs on Poixe, worked examples, and the traps that never appeared in the launch post.

## Gemini 4 Carbon price on Google's list

Standard paid tier, per 1M tokens, USD, as listed on the Gemini API pricing page on 2026-12-29:

| Tier | Input / 1M | Cached input / 1M | Output / 1M |
|---|---|---|---|
| Standard | $4.00 | $0.20 | $20.00 |
| Batch | $2.00 | $0.10 | $10.00 |
| Flex | $2.00 | $0.10 | $10.00 |
| Priority | $7.20 | $0.36 | $36.00 |
| Contributor (invite-only) | $2.00 | $0.10 | $10.00 |

![Google AI Studio pricing page, Gemini Carbon section](../../../assets/images/blog/gemini-4-carbon-pricing-2.png)

*Google AI Studio's pricing page, Gemini Carbon section, captured 2026-12-29: $4.00 input, $20.00 output including thinking tokens, $0.20 cached input, implicit caching only.*

Three things are priced in before the headline number:

- **Output includes thinking tokens.** Carbon supports `low`, `medium` and `high` thinking, and every reasoning token is billed at the output rate. A $0.02 answer is often a $0.06 answer.
- **No free tier.** Every free-tier cell reads "Not available." Google also counts internal tool system instructions and function declarations when grounding is on.
- **Implicit caching only.** Cache hits are $0.20 per 1M (95% off), but explicit `cachedContents` is not supported, so there is no cache storage line to budget. From **January 12, 2027**, cache *writes* on all Gemini 4 models cost 1.25× the base input rate, with a default 5-minute TTL.

## What changed on December 1

| Item | Until Nov 30, 2026 | From Dec 1, 2026 |
|---|---|---|
| Input / 1M | $2.00 | **$4.00** |
| Cached input / 1M | $0.10 | **$0.20** |
| Output / 1M | $10.00 | **$20.00** |
| Batch and Flex | $1.00 / $0.05 / $5.00 | $2.00 / $0.10 / $10.00 |
| Priority | $3.60 / $0.18 / $18.00 | $7.20 / $0.36 / $36.00 |

The same entry covered Gemini 4 Argon. Argon then hit its own deadline: Google deprecated it on **December 15**, and existing projects calling `gemini-4-argon` are routed to `gemini-4-carbon` automatically — at Carbon's doubled rates. If you hard-coded Argon to save money, you are now paying Carbon's December price for it.

## What Gemini 4 Carbon costs on Poixe: $3.20 in, $16.00 out

Poixe's billing doc describes a three-step charge: compute the provider's list cost, apply the platform discount, then deduct from your USD balance. On 2026-12-29 the discount for paid models is **8.0折 (× 0.8)**, and Poixe's price API row `gemini/default/gemini-4-carbon` lists 4 / 0.2 / 20 with that 0.8 level:

| Item | Google list | Poixe (× 0.8) |
|---|---|---|
| Input / 1M | $4.00 | **$3.20** |
| Cached input / 1M | $0.20 | **$0.16** |
| Output / 1M | $20.00 | **$16.00** |

Poixe exposes the Standard row only — Batch, Flex and Priority are Google-direct options. Top-ups start at $5, and the `/v1/models` snapshot on 2026-12-29 returned 188 model IDs on one key (Poixe's free page still advertises "57%+" of models as free; Carbon is not among them).

## What a task actually costs

Prices per token are easy; bills are not. Four realistic calls, all at Standard tier, no cache hits:

| Workload | Google list | Poixe (× 0.8) | Google Batch |
|---|---|---|---|
| Tiny call: 39 in / 67 out (live test below) | $0.001496 | $0.001197 | $0.000748 |
| One agent turn: 20K in / 3K out | $0.14 | $0.112 | $0.07 |
| Repo review: 200K in / 15K out | $1.10 | $0.88 | $0.55 |
| Long decode: 100K in / 200K out | $4.40 | $3.52 | $2.20 |

The last row is where Carbon gets expensive: 200K of output includes the reasoning trace, and on Google's side long-context requests keep the same per-token rate here (Carbon has no separate >272K long-context multiplier like OpenAI's GPT-6 tables).

## Live check on Poixe, 2026-12-29

One request through `https://api.poixe.com/v1/chat/completions` with `model: gemini-4-carbon`:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H 'Content-Type: application/json' \
  -d '{"model":"gemini-4-carbon","messages":[{"role":"user","content":"Reply with exactly: ok"}],"max_tokens":2000}'
```

Result: HTTP 200 in 4.7 s, `"model":"google/gemini-4-carbon"`, `prompt_tokens: 39`, `completion_tokens: 67` (more than the visible "ok" — that is thinking), `usage.cost: 0.001496`. That `cost` field is list price: 39 × $4 + 67 × $20 per million = $0.001496 exactly. With the 8折 discount the request bills at about **$0.001197**. The native Gemini route works too: `POST https://api.poixe.com/v1beta/models/gemini-4-carbon:generateContent` with an `x-goog-api-key` header.

## Carbon vs its neighbours

| Model | Google list in / out | Poixe in / out | Free tier | Thinking levels |
|---|---|---|---|---|
| Gemini 4 Carbon | $4 / $20 | $3.20 / $16.00 | No | low / medium / high |
| Gemini 4 Neon | $3 / $15 | $2.40 / $12.00 | No | low / medium / high / xhigh |
| Gemini Helium | $1.50 / $7.50 | $1.20 / $6.00 | Yes (free of charge) | five levels |
| Gemini 4 Hydrogen | $1.50 / $7.50 | $1.20 / $6.00 | Yes (free of charge) | low / medium / high / xhigh |

Neon is 25% cheaper per token than Carbon; Helium and Hydrogen are half of Neon. Google's own positioning is that Carbon is for hard multi-step work, so the question is whether a cheaper model needs more turns to get there — and that shows up as more output tokens, not a lower price.

## Traps worth checking before you switch

- **Context and output.** One unified 1,048,576-token window; synchronous output caps at 65,536 tokens, with "long decode" up to 1,048,576 if you need it.
- **Jan 12, 2027 caching change.** Cache writes become 1.25× input; the 95% read discount gets a default 5-minute TTL. If you were relying on free cache writes, your effective input cost moves up.
- **Latency is not uniform on relays.** A single request here took 4.7 s; Gemini 4 routing on a relay can vary provider-side (Vertex vs Google) and previous snapshots showed wide spread. Benchmark your own prompts before moving production traffic.
- **Thinking is billed as output.** If a $4/$20 model looks 2× Neon's price, remember a verbose reasoning trace on Neon can erase the difference.

## Sources

- [Gemini API pricing — Gemini Carbon](https://ai.google.dev/gemini-api/docs/pricing#gemini-4-carbon) — checked 2026-12-29
- [Gemini 4 Carbon model page](https://ai.google.dev/gemini-api/docs/models/gemini-4-carbon) — checked 2026-12-29
- [Gemini 4 Carbon is now available](https://blog.google/innovation-and-ai/models-and-research/gemini-models/gemini-4-carbon-now-available) — Google, November 10, 2026
- [Gemini API changelog: Gemini 4 Carbon and Gemini 4 Argon standard pricing](https://ai.google.dev/gemini-api/docs/changelog) — December 1, 2026
- [Google doubles Gemini 4 Carbon and Argon API prices as launch discounts end](https://thenextweb.com/news/gemini-api-prices-double-carbon-argon-flash) — The Next Web, December 7, 2026
- [Poixe Docs — Model Pricing](https://docs.poixe.com/en/docs/models-pricing/pricing) and [Google Gemini Content protocol](https://docs.poixe.com/en/api-reference/text-api/google-gemini-content/overview)
- Poixe live checks on 2026-12-29: `GET https://api.poixe.com/v1/models` → 188 ids; price API row `gemini/default/gemini-4-carbon` = 4 / 0.2 / 20, discount 0.8; `chat/completions` test above returned 200
