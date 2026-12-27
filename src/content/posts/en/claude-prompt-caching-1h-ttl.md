---
title: "Claude prompt caching 1-hour TTL: the 2x write price, when it beats 5 minutes, and what a relay really honors (tested)"
pubDatetime: 2026-12-27T20:20:00Z
modDatetime: 2026-12-27T20:20:00Z
description: "Anthropic's 1-hour prompt cache costs 2x base input per write (vs 1.25x for 5 minutes) and reads at 0.05x on Opus and Sonnet 5.6. Break-even math, the 512-token minimum and 20-block lookback, plus a 15-request relay test: ttl:\"1h\" returned 200 but every write landed in the 5-minute bucket."
tags: [claude, prompt-caching, cache-ttl, anthropic, api-test]
draft: false
ogImage: "../../../assets/images/blog/claude-prompt-caching-1h-ttl-cover.png"
---

![Claude Platform docs prompt caching pricing table showing base input, 5m writes, 1h writes and cache hits for Opus 5.6 and Sonnet 5.6](../../../assets/images/blog/claude-prompt-caching-1h-ttl-cover.png)

*Claude Platform docs, Prompt caching → Pricing: the 1h writes column is the one you pay 2× input for. Screenshot of platform.claude.com, 2026-12-28.*

Claude's prompt cache has two lifetimes, and the longer one is not a free upgrade. Anthropic's Prompt caching docs now offer a **1-hour cache duration** by adding `"ttl": "1h"` to `cache_control`: writes cost **2× the base input price**, against 1.25× for the default five minutes. On Claude Opus 5.6 and Sonnet 5.6 a hit then reads at **0.05×** input, so the 1-hour cache only pays off when your requests are spaced further apart than five minutes but closer than an hour.

The catch is whether the endpoint you use actually honors it. In a test through Poixe AI on 28 December 2026, **15 requests carrying `ttl: "1h"` all returned 200 — and every write was reported in the 5-minute bucket**, with `ephemeral_1h_input_tokens` at 0 on both routes we hit.

## What the 1-hour cache costs

Official list prices per million tokens, read from the Prompt caching pricing table on 28 December 2026:

| Model | Base input | 5m write | 1h write | Cache hit |
|---|---|---|---|---|
| Claude Opus 5.6 | $4.00 | $5.00 | **$8.00** | $0.20 |
| Claude Sonnet 5.6 | $2.00 | $2.50 | **$4.00** | $0.10 |
| Claude Haiku 5.5 (≤100K prompt) | $0.10 | $0.125 | $0.20 | $0.01 |
| Claude Fable 5.2 | $8.00 | $10.00 | $16.00 | $0.20 |

Two footnotes matter. The 0.05× hit rate is specific to Opus 5.6/5.5 and Sonnet 5.6/5.5; Fable and Mythos get 0.025×, and older models stay at 0.1×. And the multipliers stack with Batch (50% off) and long-context pricing. On Poixe AI's 8.0 折 rate, the price feed lists Opus 5.6 at $4 input / $0.20 cache and Sonnet 5.6 at $2 / $0.10 before the discount — $3.20 / $0.16 and $1.60 / $0.08 after it. Cache writes are not a separate line in that feed; they are the upstream multipliers applied to the input rate.

## When 1 hour beats 5 minutes

Measured on a 1M-token cached prefix, in multiples of the base input price:

| Request pattern | 5-minute TTL | 1-hour TTL | Cheaper |
|---|---|---|---|
| 10 requests, one every 2 minutes | 1.25 + 9×0.05 = **1.70×** | 2 + 9×0.05 = 2.45× | 5m |
| 6 requests, one every 10 minutes | 6×1.25 = 7.50× | 2 + 5×0.05 = **2.25×** | 1h |
| 3 requests, one every 20 minutes | 3×1.25 = 3.75× | 2 + 2×0.05 = **2.10×** | 1h |
| 2 requests, 30 minutes apart | 2×1.25 = 2.50× | 2 + 0.05 = **2.05×** | 1h |

The logic is simple once you see it: a 5-minute hit restarts its own timer at no extra charge, so a tight loop keeps paying the read price. The 1-hour cache is for gaps — an agent that thinks for ten minutes, a user who answers later, a job that runs twice an hour. Anthropic lists exactly those cases, plus rate-limit relief because cache hits don't count against input-token limits.

## The rules that decide whether you get the hit

- **Minimum length.** 512 tokens on Opus 5.6/5.5, Sonnet 5.6/5.5 and Haiku 5.5; 1,024 on Opus 4.8, Sonnet 5 and Sonnet 4.6; 4,096 on Opus 4.6/4.5 and Haiku 4.5. Shorter prompts are processed without caching and without an error.
- **The clock starts when the request starts**, not when the response ends. If a streaming response takes four minutes, the docs note you have roughly one minute left to send the follow-up on the 5-minute cache.
- **A new entry is only readable after the first response starts**, so parallel requests cannot share a write.
- **Longer TTL goes first.** 1-hour breakpoints must appear before 5-minute ones. When you mix them, the API computes three billing positions (A, B, C): reads up to the last hit, 1-hour writes from there to the last 1h breakpoint, 5-minute writes after it.
- **20-block lookback.** Each breakpoint only searches 20 positions back; a run of consecutive `tool_use` blocks counts as one position.

![Anthropic diagram of three requests mixing 1-hour and 5-minute cache breakpoints labeled A, B and C](../../../assets/images/blog/claude-prompt-caching-1h-ttl-2.png)

*Anthropic's own diagram for mixed TTLs: A is the last hit, B the last 1-hour breakpoint, C the last breakpoint. Source: platform.claude.com docs.*

## What the relay actually returns

Test setup: 28 December 2026, 04:00–04:10 CST, `https://api.poixe.com/v1/messages` with `anthropic-version: 2023-06-01`, a fresh ~10,850-token system prefix per case, `claude-sonnet-5-6` and `claude-opus-5-6`.

| Request (fresh prefix each) | Route | Wrote (5m) | Wrote (1h) | On second call |
|---|---|---|---|---|
| Sonnet 5.6, plain `ephemeral` | openrouter | 10,855 | **0** | 10,855 read |
| Sonnet 5.6, `ttl: "1h"` | openrouter | 10,853 | **0** | 10,853 read |
| Opus 5.6, `ttl: "1h"` (2 fresh prefixes) | azure | 10,852 | **0** | not re-sent |
| Sonnet 5.6, top-level auto caching + `ttl: "1h"` | openrouter | 11,269 | **0** | 11,269 read |
| Sonnet 5.6, `ttl: "2h"` (not a valid value) | openrouter | 10,854 | 0 | 200, no error |
| Sonnet 5.6, 5m block placed before 1h block | openrouter | 10,848 | 0 | 200, no error |

The caching itself works: a second call three seconds later read 10,853 of 10,853 tokens. What does not survive the trip is the TTL choice. The relay accepted `ttl: "1h"` — and even `ttl: "2h"` — returned 200, and the upstream wrote an ordinary 5-minute entry. Both routes behaved identically: Sonnet through `openrouter`, Opus through `azure`. Invalid values and the wrong ordering were also accepted without a 400, so nothing in the response warns you.

What that means in practice: do not assume a 1-hour cache is live because your payload says so. Read `usage.cache_creation` from a real response. If `ephemeral_1h_input_tokens` is 0 while you asked for `ttl: "1h"`, you are on a 5-minute cache — keep pre-warm pings under five minutes, or accept paying the 1.25× write again after every pause.

## Check it on your own key

Send one request with `"cache_control": {"type": "ephemeral", "ttl": "1h"}` on a stable prefix of at least 512 tokens, then print two numbers from the response:

```bash
jq '.usage.cache_creation' response.json
# {"ephemeral_5m_input_tokens": 10853, "ephemeral_1h_input_tokens": 0}
```

Non-zero in the 5m field only means the 1-hour TTL was dropped somewhere between you and Anthropic. That single field is the whole test.

## Bottom line

The 1-hour cache is a good deal for sparse agent sessions: two dollars of write instead of repeated 1.25× rewrites. But it only helps where the whole chain passes `ttl` through. On the relay path we measured, it is a 5-minute cache with a 1-hour label.

## Sources

- [Claude Platform docs — Prompt caching](https://platform.claude.com/docs/en/build-with-claude/prompt-caching) (pricing table, 1-hour cache duration, minimum lengths, mixed TTLs, read 28 December 2026)
- [Mixed TTL diagram (SVG)](https://platform.claude.com/docs/images/prompt-cache-mixed-ttl.svg)
- [Claude Platform pricing](https://platform.claude.com/docs/en/about-claude/pricing)
- [Poixe AI price feed](https://backend.poixe.com/api/tool/price_v2) (read 28 December 2026; 0.8 level multiplier)
- [Poixe AI docs](https://docs.poixe.com/) and live `/v1/messages` test, 28 December 2026 04:00–04:10 CST
