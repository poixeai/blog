---
title: "Prompt caching through an API relay: how Poixe keeps Claude Code's cache hits"
pubDatetime: 2026-12-16T14:24:00Z
modDatetime: 2026-12-16T14:24:00Z
description: "Caches are bound to one upstream channel, so load balancing kills them. Poixe pins user + model to a channel for 5 minutes or 100 requests — a real Claude Code request drops from $0.1335 to $0.0185."
tags: [prompt-caching, api-tips, claude-code]
draft: false
ogImage: "../../../assets/images/blog/prompt-caching-poixe-docs.png"
---

![Poixe docs: prompt caching / cache affinity routing](../../../assets/images/blog/prompt-caching-poixe-docs.png)

*The Poixe docs page on prompt caching (cache affinity routing), screenshot 2026-12-16.*

If you use Claude Code or Codex through an API gateway, most of what you send every turn is the same text: system prompt, project context, conversation history. Providers charge a fraction of the input price when that prefix is already cached. But there is a catch that only shows up with aggregators — and a relay has to engineer around it.

This is how Poixe AI does it, from their docs (checked 2026-12-16).

## The problem: a cache belongs to one channel

Prompt caching works when consecutive requests share the same prefix. The constraint: **the cache lives on a specific upstream channel (API key / account) and is not shared across channels.**

An aggregator sits on top of many upstream channels and normally spreads requests with weighted load balancing. So your request #1 lands on channel A and warms the cache, request #2 goes to channel B where nothing is cached, and you pay full input price on 25K tokens again. The cache hit rate collapses — not because you did anything wrong.

## What Poixe does: cache affinity routing

1. **First request.** You ask for a model such as `claude-opus-4-6`; the system picks a channel by normal weighting and, after a successful response, records the binding: **user + model → channel**.
2. **Next requests.** While the binding is valid, your requests for that same model go back to the same channel, so the upstream cache is reused.
3. **Binding expires.** The system falls back to weighted load balancing and picks a new channel.

No configuration on your side. It is on by default.

## When the binding dies

| Condition | What happens |
|---|---|
| TTL expiry | Binding is invalidated **5 minutes** after creation, no renewal |
| Request cap | One binding carries at most **100** requests, then releases |
| Channel error | Any error from the bound channel — even caused by your own request body — unbinds it immediately |
| Channel rate too low | If TPM/RPM is tight after a request, the system refuses to establish affinity at all |

Expiry never fails a request: it silently falls back to normal load balancing. The rate-based refusal is deliberate — pinning traffic to a channel that is already throttled would push the next request into retries, and the docs are explicit that request health outranks cache savings.

## Which models get it

| Protocol | Provider | Enabled models |
|---|---|---|
| OpenAI Chat Completions | OpenAI | `gpt-4o`, `gpt-4o-mini`, ... |
| OpenAI Responses | OpenAI | `gpt-4o`, `gpt-4o-mini`, ... |
| Anthropic Messages | Anthropic | `claude-opus-4-6`, `claude-sonnet-4-6`, ... |

Models outside the list keep default load balancing and are unaffected. The list moves as upstream caching policies change.

## The actual saving on one request

A documented example with **Claude Code + claude-opus-4-6**, typing `hi` over several turns:

| Item | Tokens |
|---|---|
| Input | 1 |
| Output | 146 |
| Cache write (5 min) | 321 |
| **Cache hit** | **25,648** |

claude-opus-4-6 official pricing per MTok: input $5, output $25, cache write (5 min) $6.25, cache hit $0.50.

| Scenario | Calculation | Cost |
|---|---|---|
| No caching | 25,970 × $5/1M + 146 × $25/1M | **$0.13350** |
| With caching | 1 × $5 + 321 × $6.25 + 25,648 × $0.50 + 146 × $25, per 1M | **$0.01849** |

That is an **86% saving** on a single turn, and the cache-hit token price is 1/10 of the input price ($5.00 → $0.50/MTok). In continuous Claude Code sessions — where every turn carries 20K to 100K tokens of near-identical prompt — the docs put the hit rate at roughly **90%+**.

## What you can do (and what you can't)

| Action | Effect |
|---|---|
| Change nothing | Affinity routing is automatic |
| Stay on one model for a while | Bindings are per user + model; switching model starts a fresh one |
| Keep gaps under 5 minutes | The binding is hard-expired at 5 minutes |
| Keep the same prefix | System prompt and project context must stay byte-identical to hit the cache |
| Expect it to survive an error | It won't — one channel error resets the binding |

For anyone running channels (including resellers): the docs recommend accounts with generous rate limits. A channel that is close to its TPM/RPM cap refuses affinity, wasting the caching opportunity for up to the next 100 requests.

## Sources

- [Poixe Docs — Prompt Caching (Cache Affinity Routing)](https://docs.poixe.com/en/api-reference/introduction/prompt-caching) (checked 2026-12-16)
- [Poixe Docs — Claude Code](https://docs.poixe.com/en/use-cases/code/claude-code)
- [Anthropic — Prompt caching pricing](https://docs.anthropic.com/en/docs/build-with-claude/prompt-caching)
