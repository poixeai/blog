---
title: "OpenAI prompt caching in 2026: a 1,024-token minimum, 30m vs 12h TTL, and what a relay actually honors"
pubDatetime: 2026-12-27T19:40:00Z
modDatetime: 2026-12-27T19:40:00Z
description: "GPT-5.6 and later changed OpenAI prompt caching: 1,024 visible input tokens minimum, 1.25x writes for a 30-minute cache or 2.5x for 12 hours in the Responses API, 0.1x reads (0.05x on the Astra and Sol models), explicit breakpoints via prompt_cache_options. What it costs on Poixe AI at 20% off, plus a live test where 2,474 of 2,477 tokens hit, and prompt_cache_options returned 400 on two of eight tries."
tags: [openai, prompt-caching, cache-ttl, api-pricing, api-test]
draft: false
ogImage: "../../../assets/images/blog/openai-prompt-caching-12h-ttl-cover.png"
---

![OpenAI Developers documentation header card for the Prompt caching guide](../../../assets/images/blog/openai-prompt-caching-12h-ttl-cover.png)

*OpenAI's Prompt caching guide, the page that now documents the 12-hour TTL. Screenshot of developers.openai.com, 2026-12-28.*

Prompt caching is the cheapest discount in the API business, and it just got a second dial. OpenAI's Prompt caching guide now separates **GPT-5.6 and later** from everything older, with a new `prompt_cache_options.ttl` that can ask for a **12-hour** cache instead of the default 30 minutes — at double the write price.

If you only read one line: on GPT-5.6 and later you need **at least 1,024 visible input tokens** before anything caches, writes cost **1.25×** (30m) or **2.5×** (12h) the uncached input rate, and reads cost **0.1×** — or **0.05×** on GPT-6.3 Astra, GPT-6.2 Astra, GPT-6.2 Sol, GPT-6.1 Sol and GPT-6.1 Terra.

![OpenAI docs "Summary of model differences" table: minimum cacheable prefix 1,024 visible input tokens, cache read charge 0.1x (0.05x for the Astra and Sol models), cache write charge 1.25x for 30m and 2.5x for 12h in the Responses API, supported retention values 30m/12h vs 24h](../../../assets/images/blog/openai-prompt-caching-12h-ttl-2.png)

*The rules side by side: 1,024-token minimum, read charge, write charge and retention values. Screenshot of developers.openai.com, 2026-12-28.*

## The rules, GPT-5.6 and later

| Setting | `"30m"` (default) | `"12h"` |
|---|---|---|
| Minimum lifetime | 30 minutes | 12 hours |
| Cache-write charge | 1.25× uncached input | 2.5× uncached input |
| Cache-read charge | 0.1× (0.05× on Astra/Sol families) | same |
| Where to set it | `prompt_cache_options.ttl` | Responses API only |
| Max cache writes per request | 4 | 4 |

Two modes: **implicit** (OpenAI picks the breakpoint, usually the end of the latest eligible message) and **explicit** (`prompt_cache_options.mode: "explicit"`, then mark content blocks with `prompt_cache_breakpoint: {"mode": "explicit"}`). In explicit-only mode, a request with no breakpoints writes nothing to the cache — that is how you stop paying for a long changing suffix.

Older models keep the old shape only: implicit caching, and `prompt_cache_retention: "24h"` for extended retention on a list that includes `gpt-5.5`, `gpt-5.4`, `gpt-5.2`, `gpt-5.1` and `gpt-4.1`.

Two gotchas straight from the docs:

- **Top-level `instructions` are not cacheable** on GPT-6.2 and later — they are appended after `input`, billed at the uncached rate on every request. Put reusable developer text in the first `developer` message inside `input`.
- **Caches live on individual machines.** Above roughly 15 requests per minute, routing can send you to a machine without your prefix. `prompt_cache_key` groups requests so they land together.

## The arithmetic

With the 0.1× read rate and 30-minute writes:

- Write once, read once: **1.35×** the input cost, versus 2× for processing the text twice.
- Ten requests, one write and nine full reads: **2.15×**, versus 10× without caching.

The 12-hour option only wins if the gap between uses is longer than 30 minutes. Paying 2.5× to write a prefix you would have re-written anyway at 1.25× doubles that line item. The docs' guidance is blunt: use `"30m"` for conversation and agent steps, `"12h"` for stable reference material reused across longer gaps.

## What it costs on Poixe AI (20% off list, checked 2026-12-28)

Prices per 1M tokens after Poixe's level discount, read from its pricing API:

| Model | Input | Cache read | Write 30m | Write 12h | Output |
|---|---|---|---|---|---|
| gpt-5.6-luna | $0.16 | $0.016 | $0.20 | $0.40 | $0.96 |
| gpt-6.1-terra | $0.80 | $0.04 | $1.00 | $2.00 | $4.00 |
| gpt-6.2-sol | $1.60 | $0.08 | $2.00 | $4.00 | $8.00 |
| gpt-5.6-terra | $1.60 | $0.16 | $2.00 | $4.00 | $9.60 |
| gpt-5.6 | $4.00 | $0.40 | $5.00 | — | $24.00 |
| gpt-6.2-astra | $6.40 | $0.32 | $8.00 | $16.00 | $32.00 |

One asymmetry is worth flagging: the pricing table lists a 12-hour write rate for `gpt-5.6-luna`, `gpt-5.6-terra`, `gpt-5.6-sol`, the 6.1 and 6.2/6.3 families — but **not for base `gpt-5.6`**, which only carries `cache_write`. The docs say 12-hour caching applies to GPT-5.6 and later, so the price list is the more conservative of the two. Check the model you actually call.

## Tested: the cache hits, the 12h switch is half-broken

Through Poixe's Responses endpoint on `gpt-5.6-luna`, `gpt-5.6-terra` and `gpt-6.2-sol`:

| Test | Result |
|---|---|
| 908-token developer prefix, repeated | `cached_tokens: 0` — below the 1,024-token floor, nothing cached |
| 2,477-token prefix, second call | `cached_tokens: 2,474` (99.9%), "write 0" reported on both |
| `prompt_cache_options: {"ttl": "12h"}` × 8 | 6 × 200, **2 × 400** `prompt_cache_options is not supported on this model` |
| Accepted 12h requests | `cache_write_tokens_details.ttl_12h_tokens` stayed **0**; no way to confirm a 12h entry was written |
| `prompt_cache_options` on `/v1/chat/completions` | 200, accepted, even though the docs scope `ttl` to the Responses API |

That 400 is not a typo: the identical request body that returned 400 came back 200 on the very next attempt. Successful calls reported `poixe-balancer-provider: cli2api`; the failures had no provider header, i.e. they were rejected before reaching an upstream. Routing here is per-request, so any parameter that only some routes support will fail intermittently — retry logic, not a config fix.

The `ttl_12h_tokens: 0` isn't proof the relay drops it (the write counters read 0 even for ordinary 30-minute hits, while the read counter clearly works), but it does mean you cannot verify 12-hour retention from the response. To be sure, send a 1,200-token prefix, wait 40 minutes, and send it again: a hit with no `prompt_cache_options` on the second call means the entry outlived the default window.

## What to do with this

- **Count tokens before you optimise.** An 800-token system prompt never caches on GPT-5.6+; pad or merge it past 1,024 visible tokens, not counting hidden system content.
- **Keep the prefix byte-identical.** Same tools, same order, same instructions. `prompt_cache_key` helps routing on earlier models; on 5.6+ put reusable instructions in a `developer` message.
- **Use explicit mode when the tail changes.** Mark the breakpoint at the end of your stable context, and changing content after it is billed at plain input rate with no write.
- **Do not pay 2.5× for 12h by default.** Measure your reuse gap first; chat and agent loops are 30-minute workloads.

Poixe's key still lists 188 model IDs on `https://api.poixe.com/v1/models`, with $5 minimum top-up and around 106 free models on daily quotas, and cached input is discounted the same 20% as everything else.

## Sources

- [OpenAI — Prompt caching](https://developers.openai.com/api/docs/guides/prompt-caching) (minimum 1,024 visible tokens for GPT-5.6+, write 1.25× / 2.5×, read 0.1× and 0.05×, explicit breakpoints, `prompt_cache_options.ttl`, `prompt_cache_retention`, cache location and 15 RPM routing note; checked 2026-12-28)
- Live test against `POST https://api.poixe.com/v1/responses` and `/v1/chat/completions`, 2026-12-28 03:05–03:30 CST: `gpt-5.6-luna`, `gpt-5.6-terra`, `gpt-6.2-sol`, prefixes of 908 and 2,477 tokens, 8 `ttl: "12h"` attempts
- [Poixe AI pricing API](https://backend.poixe.com/api/tool/price_v2) and [pricing page](https://poixe.com/pricing) (`price_config` × 0.8: `gpt-6.2-astra` 8/0.4/10/20/40, `gpt-5.6` 5/0.5/6.25/—/30; checked 2026-12-28)
- [Poixe AI models](https://api.poixe.com/v1/models) and [free models](https://poixe.com/products/free) (188 IDs, ~106 free, $5 minimum; checked 2026-12-28)
- Related on this blog: [prompt cache hit test through a relay](/blog/posts/en/prompt-cache-hit-test-relay/), [Gemini prompt caching on Poixe](/blog/posts/en/gemini-prompt-caching-poixe/), [protocol token overhead](/blog/posts/en/protocol-token-overhead-relay/)
