---
title: "Kimi K3 API pricing: $3/$15 per million tokens, 20% off, and the K2 shutdown deadline (2026)"
pubDatetime: 2026-12-17T08:15:00Z
modDatetime: 2026-12-17T08:15:00Z
description: "Kimi K3 API costs $3.00 per 1M input tokens and $15.00 output on Moonshot's platform, with cached input at $0.30 and a 1,048,576-token context. K3.1 Pro is $2/$10. Here is what each Kimi model costs on Poixe AI at 8.0 折, how to call kimi-k3 with curl, and why all K2 models retire at the end of December 2026."
tags: [kimi, api-pricing, api-gateway, china]
draft: false
ogImage: "../../../assets/images/blog/kimi-k3-api-pricing-cover.png"
---

![Kimi API Platform model inference pricing page](../../../assets/images/blog/kimi-k3-api-pricing-cover.png)

*The Kimi API Platform pricing page, captured 2026-12-17: three K3-series models on top, the K2 table below, and the blue notice about K2 retirement at the end of December.*

Kimi's API price list has two things worth knowing this week: what K3 actually costs per million tokens, and that the whole K2 line is being switched off at the end of December 2026. If you have `kimi-k2.7-code` or `kimi-k2.6` in a config file somewhere, that is a deadline, not a rumour — it is printed on Moonshot's own pricing page.

This is the price sheet, the K2 migration answer, and the one-line change to call `kimi-k3` through Poixe AI at 20% below list.

## Kimi K3 API pricing (official, checked 2026-12-17)

All K3-series models carry a **1,048,576-token context window** and flat per-token pricing — no long-context surcharge. Prices below are per million tokens (MTok), from Moonshot's [Model Inference Pricing](https://platform.kimi.ai/docs/pricing/chat) page:

| Model | Input | Output | Cached input | Cache write 5m | Cache write 1h |
|---|---|---|---|---|---|
| `kimi-k3.1-pro` | $2.00 | $10.00 | $0.20 | $2.00 | $4.00 |
| `kimi-k3.1-pro-highspeed` | $4.00 | $20.00 | $0.20 | $4.00 | $8.00 |
| `kimi-k3` | $3.00 | $15.00 | $0.30 | $3.00 | $6.00 |

`kimi-k3.1-pro` and `kimi-k3` also support the Batch API at 60% of the standard rate. Caching is automatic: repeated prefixes hit the cached-input rate and each write is billed once, with a 5-minute TTL by default or a 1-hour TTL if you pass it in the request.

K3 itself is Kimi's previous-generation flagship: 2.8 trillion parameters, an open-weight release, native visual understanding, and the same 1M-token context. K3.1 Pro is the newer flagship and — unusually — the cheaper one: $2/$10 versus $3/$15.

## Why every K2 model retires at the end of December 2026

The pricing page carries this notice:

> Starting October 31, 2026, K2 series models will no longer be available to newly registered users; existing users are not affected. We plan to retire all K2 series models by the end of December 2026, please prepare your migration in advance.

The K2 table is still there, all with a 262,144-token context window:

| Model | Input | Output | Cached input |
|---|---|---|---|
| `kimi-k2.7-code` | $0.95 | $4.00 | $0.19 |
| `kimi-k2.7-code-highspeed` | $1.90 | $8.00 | $0.38 |
| `kimi-k2.6` | $0.95 | $4.00 | $0.16 |

So the cheap coding tier that made K2 attractive ($0.95 in) disappears with the series. Migration means one of two things: move to `kimi-k3` at $3/$15 (three times the input price), or move to `kimi-k3.1-pro` at $2/$10 (roughly double the input price, and about 5× the context). For high-volume coding with caching, the K3 cached-input rates ($0.20–$0.30) matter more than the sticker price.

## What Kimi K3 costs on Poixe AI (8.0 折)

Poixe AI charges 80% of each vendor's official USD list price. Moonshot's model IDs map straight through — these are the Kimi entries in `GET https://api.poixe.com/v1/models` on 2026-12-17 (186 models total):

| Model ID | Official input / output | Poixe AI input / output | Cached input (Poixe) |
|---|---|---|---|
| `kimi-k3` | $3.00 / $15.00 | $2.40 / $12.00 | $0.24 |
| `kimi-k2.7-code` | $0.95 / $4.00 | $0.76 / $3.20 | $0.152 |
| `kimi-k2.7-code-highspeed` | $1.90 / $8.00 | $1.52 / $6.40 | $0.304 |
| `kimi-k2.6` | $0.95 / $4.00 | $0.76 / $3.20 | $0.128 |

Two caveats. First, `kimi-k3.1-pro` was **not** in Poixe's model list at the time of writing — only `kimi-k3` and the K2 line — so if you need K3.1 Pro today, that is a direct Moonshot account. Second, the K2 entries still appear in the relay's list, but Kimi's retirement notice is about the upstream models; plan your config so nothing depends on them after December.

## Calling kimi-k3: one key, either protocol

Poixe accepts the same token over OpenAI Chat Completions (`https://api.poixe.com/v1`) and Anthropic Messages (`https://api.poixe.com`, no `/v1`). The model ID is the literal string `kimi-k3`:

```bash
curl -sS https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "kimi-k3",
    "messages": [{"role": "user", "content": "Explain prefix caching in one sentence."}]
  }'
```

To use it from Claude Code or any Anthropic-SDK tool, point the base URL at the bare host and keep the same key:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=kimi-k3
```

One token works across OpenAI-compatible clients, Anthropic clients and Responses-protocol tools like Codex CLI. Poixe tops up from $5 and bills in USD, so a Kimi-only workload sits on the same balance as Claude or GPT models.

## A worked cost example

A single request with 1M uncached input tokens and 200K output tokens (a long coding-agent run, say):

| | K3 input | K3 output | Total |
|---|---|---|---|
| Moonshot list | $3.00 | $3.00 | $6.00 |
| Poixe AI (8.0 折) | $2.40 | $2.40 | $4.80 |

If most of that input is a repeated prefix, the cached rate drops the input line from $2.40 to $0.24 per million on Poixe.

## Which Kimi model to pick

- **`kimi-k3`** — the default choice for long-context work and agent loops. 1M context, flat pricing, open weights, available on the relay at $2.40/$12.00.
- **`kimi-k2.7-code`** — the cheap coding option while it lasts, at $0.76/$3.20 on Poixe, with a 262K context. Don't build anything new on it after December.
- **`kimi-k3.1-pro`** — the newest flagship and the cheapest of the three K3 models, at official $2/$10 with a 1M context and native vision. Currently direct from Moonshot only.

For the wider price picture, see our [December 2026 LLM API price list](https://poixeai.github.io/blog/posts/en/llm-api-price-list-december-2026/) and the [Poixe AI base URL guide](https://poixeai.github.io/blog/posts/en/poixe-base-url-guide/).

## Sources

- Kimi API Platform — Model Inference Pricing (checked 2026-12-17): https://platform.kimi.ai/docs/pricing/chat
- Kimi API Platform — Kimi K3 quickstart (specs, 1M context, cache TTL): https://platform.kimi.ai/docs/guide/kimi-k3-quickstart
- Kimi API Platform — Kimi K3.1 Pro quickstart: https://platform.kimi.ai/docs/guide/kimi-k3-1-pro-quickstart
- Kimi API Platform — Batch inference pricing (60% of standard): https://platform.kimi.ai/docs/pricing/batch
- Poixe AI — model list, 186 models (2026-12-17): https://api.poixe.com/v1/models
- Poixe AI — pricing (official price × 8.0 折): https://poixe.com/pricing
- Poixe AI docs — Base URL and endpoints: https://docs.poixe.com/en/api-reference/introduction/base-url

*Prices are per 1M tokens in USD and were read from the pages above on 2026-12-17. Model availability on the relay is a snapshot of `/v1/models` on that date.*
