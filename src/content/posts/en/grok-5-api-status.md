---
title: "Grok 5 API isn't live: Musk's invite-only beta and the 17 Grok model IDs you can call today (December 31, 2026)"
pubDatetime: 2026-12-31T03:10:00Z
modDatetime: 2026-12-31T03:10:00Z
description: "Musk posted at 01:01 UTC on December 31 that Grok 5 beta is open to a select number of users. The xAI docs still list grok-4.7 first, the December release note is only about 429 ramp limits, and /v1/models on Poixe AI returns 17 grok IDs with no grok-5. Here is what the Grok API actually sells today, at 8.0 折."
tags: [grok, xai, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/grok-5-api-status-cover.png"
---

![Poixe AI pricing page, Grok tab: 17 grok rows at 8.0 折, ending with grok-4.7 at $2.00 → $1.60 input and $6.00 → $4.80 output per 1M tokens](../../../assets/images/blog/grok-5-api-status-cover.png)

*Poixe AI's pricing page, Grok tab, checked on December 31, 2026. Seventeen rows; `grok-4.7` is the last one, and five older IDs carry a pink `free` badge.*

"Grok 5" is trending, and every "how to get Grok 5 API access" page written today is guessing. Here is what can actually be verified on December 31: Musk said a beta exists for a small group, and the developer API has not changed.

## What Musk posted, and when

At 01:01 UTC on December 31 (8:01 p.m. ET on December 30), Elon Musk wrote on X:

> "The new Grok model is now exceeding all publicly released frontier models on some real-world Tesla/SpaceX engineering benchmarks and keeps getting better. Makes sense to call it Grok 5. We have opened up usage of Grok 5 beta to a select number of users for feedback on what rough edges still need to be addressed."

When we checked at 11:00 CST on December 31, the post showed 29,488 likes, 2,278 reposts and about 1.53 million views.

What the post does **not** contain: the names of the benchmarks, any scores, which public models were compared, a price, a context window, an API date, a waitlist, or a definition of "select number of users". The benchmarks are Tesla/SpaceX internal work, so outside researchers cannot reproduce them.

## Why the name jumped from 4.8 to 5

On December 24 Musk wrote that xAI had "decided to go with the 1.8T looped model for Grok 4.8". On December 29, according to press coverage, he described the 4.8 beta as testing inside SpaceX, Tesla and trusted partners. Three days later the same project is being called Grok 5. Teslanorth and Crypto Briefing both note that xAI has not said whether Grok 5 is the 4.8 model renamed or a different checkpoint.

That matters if you are planning around a launch date: a rename is not a product release.

## What the API serves right now

| Checked December 31, 2026 | Result |
|---|---|
| Pricing table on `docs.grok.com/developers/models.md` | First row is `grok-4.7` (< 200k prompt tokens), 500k context, $2.00 input / $0.50 cached / $6.00 output |
| Occurrences of the string `grok-5` in that markdown | 0 |
| Newest entry in the release notes | December: "Ramp limits" — a 429 with code `slow_down` |
| Poixe AI `/v1/models` | 188 IDs total, 17 grok IDs, newest `grok-4.7`, no `grok-5` |

The docs say the production model to use for code and chat is Grok 4.7. Nothing in the API has moved yet.

![xAI Models documentation page showing the Grok 4.7 flagship card: 500k context, $2.00 input and $6.00 output per million tokens](../../../assets/images/blog/grok-5-api-status-2.png)

*`docs.grok.com/developers/models` on December 31, 2026: the flagship card is still Grok 4.7, sidebar badge "Latest". No Grok 5 card.*

## Grok API pricing: official vs Poixe

Prices per million tokens, short-context tier. Poixe AI lists the platform discount as **8.0 折** on every Grok row, so the right-hand column is list price × 0.8.

| Model | Context | Official (in / cached / out) | Poixe 8.0 折 |
|---|---|---|---|
| `grok-4.7` | 500k | $2.00 / $0.50 / $6.00 | $1.60 / $0.40 / $4.80 |
| `grok-4.6` | 500k | $2.00 / $0.50 / $6.00 | $1.60 / $0.40 / $4.80 |
| `grok-4.5` | 500k | $2.00 / $0.30 / $6.00 | $1.60 / $0.24 / $4.80 |
| `grok-4.3` | 1M | $1.25 / $0.20 / $2.50 | $1.00 / $0.16 / $2.00 |

Long prompts are billed differently on xAI's side: once a request reaches the threshold (200k tokens for 4.7), **every** token in that request is charged at the higher rate — $4.00 / $1.00 / $12.00 for `grok-4.7`, $2.50 / $0.40 / $5.00 for `grok-4.3`. Poixe's table shows one row per model, so test a long prompt's actual billing yourself before you budget the 8 折 price against 200k-token inputs.

## A free way to warm up

On the same pricing page, `grok-3`, `grok-3-beta`, `grok-3-mini`, `grok-3-mini-beta` and `grok-4` all carry a `free` badge. If all you need is to see whether a prompt format works, run it against a free Grok ID first and move to `grok-4.7` when you are ready to pay.

## Three pitfalls the docs mention but nobody quotes

1. **`logprobs` is ignored on newer models.** The models page says `logprobs` and `top_logprobs` are not supported by `grok-4.20` and newer and "will be silently ignored if set". If your eval harness reads token probabilities, Grok 4.x is the wrong tool.
2. **Encrypted reasoning is always returned.** On the Responses API, Grok reasoning models always return `reasoning.encrypted_content`, even when `include` does not list it. Store responses with that in mind.
3. **Ramp limits look like quota errors.** The December release note says sudden sharp increases in usage return a `429` with code `slow_down`. Retry with backoff instead of assuming your key is out of quota.

## How to check Grok 5 availability yourself

Both checks take one line and are worth re-running before you believe any "Grok 5 is out" post:

```bash
curl -s https://docs.grok.com/developers/models.md | head -12
curl -s https://api.poixe.com/v1/models | grep -o '"id":"[^"]*grok[^"]*"' | sort
```

When a Grok 5 card appears it will be the first row of the pricing table, and a new ID will show up in `/v1/models`. Until then, calling `grok-4.7` through Poixe is the same request you would send to xAI, one model field away from whatever lands:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"grok-4.7","messages":[{"role":"user","content":"hello"}]}'
```

Base URL is `https://api.poixe.com/v1` for OpenAI-compatible calls (Anthropic Messages goes to `https://api.poixe.com` with no `/v1`), the minimum top-up is $5, and every listed model carries the 8.0 折 price. Grok 5 is a name and an invite list today; the migration, when it comes, should be one line.

## Sources

- [@elonmusk on X, December 31, 2026 01:01 UTC: "Makes sense to call it Grok 5…"](https://x.com/elonmusk/status/2138440381725319215) (text and engagement checked via the fxtwitter API, 2026-12-31)
- [xAI developer docs: Models and pricing (markdown, checked 2026-12-31)](https://docs.grok.com/developers/models.md)
- [xAI developer docs: Release notes (checked 2026-12-31)](https://docs.grok.com/developers/release-notes.md)
- [@elonmusk on X, December 24, 2026: "We decided to go with the 1.8T looped model for Grok 4.8…"](https://x.com/elonmusk/status/2136222634945790377)
- [Teslanorth: Grok 5 Beta Is Here, but Only a Few People Can Try It (December 30, 2026)](https://teslanorth.com/2026/12/30/grok-5-beta-select-users-musk)
- [Crypto Briefing: Musk says Grok 5 beta beats public frontier models on some benchmarks](https://cryptobriefing.com/musk-grok-5-beta-select-users)
- [Poixe AI model list](https://api.poixe.com/v1/models) and [pricing page](https://poixe.com/pricing), both checked 2026-12-31
