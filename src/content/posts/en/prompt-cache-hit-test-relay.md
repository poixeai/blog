---
title: "Does prompt caching work through an API relay? Measured cache hits on GPT-6.3 Astra, Claude Sonnet 5.6 and DeepSeek (December 2026)"
pubDatetime: 2026-12-26T07:25:00Z
modDatetime: 2026-12-26T07:25:00Z
description: "Four models, three identical requests each, one relay key: GPT-6.3 Astra cached 3,508 of 3,511 tokens on call two, Claude Sonnet 5.6 cached 5,191 only with cache_control, DeepSeek hit 3,200 of 3,355. Real usage fields, real savings, and the 5-minute binding that can still break the hit."
tags: [prompt-caching, api-gateway, cost, claude-api]
draft: false
ogImage: "../../../assets/images/blog/prompt-cache-hit-test-relay-cover.png"
---

![Poixe docs: cache hit differences from official APIs](../../../assets/images/blog/prompt-cache-hit-test-relay-cover.png)

*Poixe's "Cache Hit Differences" page (screenshot 26 December 2026): the gateway says it does not change the providers' cache billing rules.*

Every relay claims prompt caching works. The only way to know is to send the same prefix twice and read the `usage` object. We did that for four models on one Poixe key — no configuration, no channel IDs, just repeated requests.

## How the test was run

- **When:** 26 December 2026, 15:18–15:25 CST, `https://api.poixe.com/v1` through a local proxy.
- **Prefix:** one 44-word paragraph of project context repeated 60 times (~2,700 words). It tokenises to 3,211–5,611 tokens depending on the model, so compare hit rates, not raw counts.
- **Chat Completions models** (`gpt-6.3-astra`, `gpt-5.6-luna`, `deepseek-v4-flash`): identical `system` + `user` messages, `max_tokens: 12`, 4 s apart, 3–4 calls each. No cache flags — these providers cache automatically.
- **Claude** (`claude-sonnet-5-6`): `/v1/messages`, system block marked `cache_control: {type: "ephemeral"}`, three calls 5 s apart; then two calls with the same prefix and **no** `cache_control`.

## The numbers

| Model | Prompt tokens | Call 1 | Call 2–3 | Cache read price | Cost vs no cache |
|---|---|---|---|---|---|
| gpt-6.3-astra | 3,511 | 0 cached | 3,508 cached | $0.40 vs $8 in (5%) | −94.9% |
| gpt-5.6-luna | 3,215 | 0 cached | 3,212 cached | $0.02 vs $0.20 (10%) | −89.9% |
| deepseek-v4-flash | 3,355 | 0 hit / 3,355 miss | 3,200 hit / 155 miss | $0.0060 vs $0.30 (2%) | −93.5% |
| claude-sonnet-5-6 + `cache_control` | 420 + 5,191 | 5,191 written | 5,191 read | $0.10 vs $2 (5%) | −87.9% |
| claude-sonnet-5-6, no `cache_control` | 5,611 | 0 read, 0 written | 0 read, 0 written | — | 0% |

Prices are Poixe's list prices per 1M tokens (the 8-折 discount multiplies every component by 0.8, so the percentages do not change). Cost column compares one cached request against the same request billed as fresh input.

## Three findings

**1. Automatic caching survives the relay — from the second call.** All three auto-cache models returned `cached_tokens: 0` on the first request and 95–99.9% of the prefix on the second, and stayed there. This is the part that should not be taken for granted on a gateway: caches live on one upstream account, and a load balancer that shuffles requests would wipe them out. Poixe's docs describe why it does not happen here — *cache affinity routing* pins **user + model → channel** after the first success.

![Poixe docs: cache affinity routing binding expiry conditions](../../../assets/images/blog/prompt-cache-hit-test-relay-2.png)

*The binding that keeps a cache alive: 5-minute TTL, 100 requests, released immediately on any channel error (docs, 26 December 2026).*

**2. Claude caches only if you ask.** With `cache_control` on the system block, the first call reports `cache_creation_input_tokens: 5,191` and calls two and three report `cache_read_input_tokens: 5,191` at the 0.05× rate. Remove `cache_control` and every call reports `input_tokens: 5,611`, `cache_read_input_tokens: 0` — full price, forever. Anthropic's [prompt caching docs](https://platform.claude.com/docs/en/build-with-claude/prompt-caching) also set a minimum cacheable length per model (512 to 4,096 tokens depending on model), and a prompt under it is silently not cached.

**3. The first Claude call costs more, and you break even on call two.** Anthropic bills a 5-minute cache write at 1.25× input price — for Sonnet 5.6 that is $2.50/M against $2.00/M. So call one is 23% more expensive than paying full price: $0.0138 against $0.0112 for a 5,191-token prefix. Call two drops to $0.0014, and the pair is already 32% cheaper than two uncached calls.

## What that means for a 20-turn coding session

Assumptions: 5,191-token cached prefix kept for all turns, 420 fresh input tokens and 500 output tokens per turn, Claude Sonnet 5.6 list prices, 8-折 applied at the end.

| | Input | Output | 20 turns (list) | 20 turns (8 折) |
|---|---|---|---|---|
| No `cache_control` | 5,611 × 20 | 500 × 20 | $0.324 | $0.260 |
| With `cache_control` | 1 write + 19 reads | 500 × 20 | $0.140 | $0.112 |

A 57% cut on the same conversation, with nothing but one field in the request body. The same arithmetic on GPT-6.3 Astra matters even more, because $8/M input makes the 3,508-token prefix the dominant line item.

## When the cache still misses

Poixe's docs list the ways the binding dies: the 5-minute TTL expires (it is not renewed), a single binding carries at most 100 requests, **any** channel error releases it instantly, and channels running short on TPM/RPM are refused affinity altogether — request health over cache cost. On top of that, one byte of the prefix changing invalidates everything after it, so timestamps, session ids and reordered tool schemas at the top of your context are expensive.

One measured quirk: DeepSeek never cached the last 155 of 3,355 tokens. The first request reported `prompt_cache_hit_tokens: 0` and `prompt_cache_miss_tokens: 3,355`; every later one reported 3,200 hit and 155 miss. Budget for a tail that stays at full price.

If you only change one thing after reading this: put a `cache_control` breakpoint on the stable part of a Claude system prompt, and keep everything volatile at the end of the message.

## Sources

- Poixe docs — Cache hit differences: https://docs.poixe.com/en/api-reference/introduction/differences/cache
- Poixe docs — Prompt caching (cache affinity routing): https://docs.poixe.com/en/api-reference/introduction/prompt-caching
- Anthropic docs — Prompt caching (pricing, multipliers, minimum lengths): https://platform.claude.com/docs/en/build-with-claude/prompt-caching
- Poixe price feed (`/api/tool/price_v2`, queried 2026-12-26)
- Raw run data: `usage` objects from 4 identical requests per model, 26 December 2026 15:18–15:25 CST
