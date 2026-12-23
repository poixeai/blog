---
title: "Is your API relay serving the model you paid for? 5 checks that actually work (2026)"
pubDatetime: 2026-12-23T03:05:00Z
modDatetime: 2026-12-23T03:05:00Z
description: "Asking which model it is proves nothing. These five checks — tokenizer deltas, thinking signatures, processed-model logs, price math and provider pinning — give you objective evidence when a relay may be swapping Claude or GPT for something cheaper."
tags: [api-gateway, api-tips, pricing]
draft: false
ogImage: "../../../assets/images/blog/api-relay-model-verification-cover.png"
---

![Poixe docs: View Logs page](../../../assets/images/blog/api-relay-model-verification-cover.png)

*The View Logs page on docs.poixe.com (2026-12-23): each log keeps the requested and the actually processed model and vendor.*

In Chinese developer circles this is called 掺水 or 换模型: you pay for Claude Opus 5.6 or GPT-6.2 Sol, and somewhere behind the API a cheaper model answers. Outputs are close enough that you often cannot tell from a chat reply, and a bad relay has zero incentive to volunteer the truth.

The good news is that you do not need to guess from vibes. Five checks below give you evidence you can keep, and every one of them can be run with a normal key. Numbers and doc quotes are from a 2026-12-23 check of Poixe AI and the official vendor docs.

## First, two things that prove nothing

**Asking "which model are you?"** Self-identification is prompt-level behaviour. A relay can prepend "You are Claude, made by Anthropic", and plenty of models will repeat it. Model self-knowledge is also unreliable even on official endpoints.

**Reading `/v1/models`.** Listing an ID costs a relay one line of JSON. On 2026-12-23, `GET https://api.poixe.com/v1/models` returned HTTP 200, 15,566 bytes and 188 model IDs, with only `id`, `object`, `created` and `owned_by` fields. It proves a name exists, not that your request reached the right weights.

## 1. Tokenizer delta: the cheapest objective fingerprint

Every response carries `usage.prompt_tokens`. Token counts are produced by the model's tokenizer, and tokenizers differ between families and generations.

Anthropic's own docs give you a usable seam: **"Claude 4.7 and later models and Claude Mythos Preview use a newer tokenizer. The same input text produces approximately 30 percent more tokens than on earlier models."** So a "Claude Sonnet 5.6" that returns token counts matching the old Claude tokenizer is worth questioning.

To cancel out whatever hidden system prompt the relay adds, send the same text twice in two calls: once as `T`, once as `T + T` (the text repeated). The difference in prompt tokens is the token count of `T` alone:

```
tokens(T) ≈ prompt_tokens(T + T) − prompt_tokens(T)
```

Run the same text once against the official endpoint (or the vendor's `count_tokens` endpoint: Anthropic has `POST /v1/messages/count_tokens`) and keep that count as your baseline. Two caveats: add up any cached-token fields in `usage` before subtracting, and note that Poixe itself has no count-tokens route — `POST https://api.poixe.com/v1/messages/count_tokens` returns 404 page not found, so the two-call delta is the way there.

## 2. Protocol-native artifacts a swapped model cannot fake

If a relay advertises reasoning models, ask for the fields only the real protocol returns:

- **Anthropic extended thinking** returns thinking blocks ahead of the answer, and each block carries a **signature** — defined in the docs as "an encrypted copy of the full thinking that Claude can pick up in a later turn".
- **OpenAI Responses** reasoning items are opaque; in stateless mode (`store: false`, or with Zero Data Retention), reasoning items in `output` include an `encrypted_content` property by default, and the API does not return the reasoning text.

A relay that sells you "Claude Opus 5.6 thinking" but returns no `signature`, or a "GPT-6.2 Sol reasoning" response with no `reasoning` items at all, is either not using the official protocol or running a translator that silently drops them. Poixe's docs are explicit about this boundary: it says requests go directly to each provider's official implementation for that protocol — no translating Chat Completions into Messages and back.

## 3. Response fields and the processed-model log

Check that the response body's `model` equals the model you requested; cheap relays sometimes echo a generic name or the wrong version. Stronger is a server-side log that compares **requested** and **processed**:

Per Poixe's View Logs docs, every successfully billed request keeps (for the most recent 3 days) the requested model / processed model, requested vendor / processed vendor, prompt/completion/cache token counts, cost, latency breakdown and a request ID. Fields like these are how you audit a relay without trusting its marketing page. If a relay has no processed-model field anywhere, you cannot verify anything after the fact.

## 4. Price math, context window and caching behaviour

Multiply `usage` by the public unit price and compare with the billed line. On Poixe, list prices are published per model and billed at 0.8× the vendor's official price (price_v2 `level_config` = 0.8 on 2026-12-23); a mismatch between tokens consumed and the model's advertised tokenizer is a signal.

Also test the advertised context window: send a request near the model's claimed limit (grow it in steps). A model swapped for a cheaper, smaller-context one usually fails well before the number on the price page. This test costs real tokens, so run it once per provider or pin, not per request.

## 5. Pin the upstream provider and cross-check once

Default routing picks whichever upstream is healthy, which is fine for uptime but adds moving parts. Poixe lets you pin a vendor with a name prefix in the `provider/<base_model>` format — examples in the docs include `openai/gpt-4o`, `azure/gpt-5.2`, `anthropic/claude-sonnet-4-5-20250929` and `google/gemini-2.5-flash`. The docs warn that the pinned route may cost differently from the default route, so check the price before pinning in production.

Once pinned, run one fixed prompt against both the official endpoint and the relay and compare: token count (step 1), protocol fields (step 2), `model` echo, and the answer's structure. That gives you a baseline to rerun later if something feels off.

![Poixe docs: Specifying a Model Provider (Routing)](../../../assets/images/blog/api-relay-model-verification-2.png)

*Specifying a Model Provider (Routing) on docs.poixe.com, 2026-12-23.*

## Quick checklist

| Signal | Looks healthy | Looks suspicious |
| --- | --- | --- |
| Tokenizer delta | Matches the model's generation tokenizer | Matches an older or different-family tokenizer |
| Thinking / reasoning fields | `signature` or `encrypted_content` present when supported | Fields missing or stripped |
| Processed-model log | Requested = processed, vendor visible | No processed model anywhere |
| Price math | Usage × public price matches bill | Token counts don't fit the model |
| Context limit | Handles near-advertised window | Fails far earlier than advertised |

No single test is proof. Stacking three or four makes a swap expensive to hide, and the bigger tell is usually transparency: a relay that publishes its model list, per-model prices, provider pinning and requested-vs-processed logs is much harder to cheat quietly. On 2026-12-23 Poixe published 188 model IDs, lists prices at 0.8× official, tops up from $5, and serves the same models over OpenAI Chat Completions, Responses, Anthropic Messages and Gemini protocols (`https://api.poixe.com/v1`, or `https://api.poixe.com` for Anthropic Messages without `/v1`).

## Sources

- Poixe docs — View Logs: https://docs.poixe.com/en/docs/dashboard/logs
- Poixe docs — Specifying a Model Provider (Routing): https://docs.poixe.com/en/docs/models-pricing/provider-routing
- Poixe docs — Text API Protocol Compatibility: https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe docs — List Models: https://docs.poixe.com/en/api-reference/extension-api/models/overview
- Anthropic docs — Token counting (tokenizer note for Claude 4.7+): https://platform.claude.com/docs/en/build-with-claude/token-counting
- Anthropic docs — Thinking (thinking blocks and signatures): https://platform.claude.com/docs/en/build-with-claude/thinking
- OpenAI docs — Reasoning guide (reasoning items, `encrypted_content`): https://developers.openai.com/api/docs/guides/reasoning
- Poixe AI pricing: https://poixe.com/pricing
- Live checks on 2026-12-23: `GET https://api.poixe.com/v1/models` (200, 188 IDs) and `POST https://api.poixe.com/v1/messages/count_tokens` (404)
