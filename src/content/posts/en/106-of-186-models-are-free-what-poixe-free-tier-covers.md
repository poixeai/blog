---
title: "106 of 186 models are free: what Poixe AI's free tier actually covers"
pubDatetime: 2026-12-16T14:00:00Z
modDatetime: 2026-12-16T14:00:00Z
description: "A verified breakdown of Poixe AI's free tier: big-cup and small-cup chat quotas, Claude Code and Codex CLI free resources, token ceilings, and when paying is the better call."
tags: [free-models, api-gateway, claude-code, codex]
draft: false
---

Poixe AI currently returns **186 models** through its API, and **106 of them can be called for free** — the platform's free page puts coverage at "over 57%". That sounds generous, and it is, but "free" here has a specific shape: daily request caps, per-request token ceilings, and separate buckets for chat models versus coding agents.

Below is what the free tier actually includes, as checked on December 16, 2026 against the platform's free-models page and live model list.

## The four free buckets

| Bucket | Requests/min | Requests/day (no top-up → paid) | Token limits |
|---|---|---|---|
| Big-cup models | 2 rpm | 5 → 20 | 4,000 in / 2,000 out per request |
| Small-cup models | 20 rpm | 50 → 1,000 | 4,000 in / 4,000 out per request |
| CLI2API — Claude Code (Anthropic Messages) | 10 rpm | 200 | 100k tpm / 2M tpd |
| CLI2API — Codex (OpenAI Responses) | 20 rpm | 1,000 | 200k tpm / 10M tpd |

"Paid" means any account with a top-up (Levels 1–3); it raises the daily request count on the big-cup and small-cup buckets. The two CLI2API resources are the same for everyone. All buckets have independent quotas that refresh daily.

## How to call a free chat model

Free chat models take a `:free` suffix in the `model` field:

```python
from openai import OpenAI

client = OpenAI(api_key="POIXE_API_KEY", base_url="https://api.poixe.com/v1")

r = client.chat.completions.create(
    model="claude-3-5-haiku-20241022:free",
    messages=[{"role": "user", "content": "Hello!"}],
)
print(r.choices[0].message.content)
```

For coding agents, point Claude Code's `ANTHROPIC_BASE_URL` or Codex CLI's `base_url` at `https://api.poixe.com`, pick a model from the CLI2API free list, and the CLI quotas apply instead of the chat buckets. Anthropic-protocol clients take the base URL **without** `/v1`; OpenAI-compatible clients (including Codex) include `/v1`.

## What the free tier is genuinely good for

- Verifying auth, streaming and protocol wiring (Anthropic Messages vs OpenAI Responses) before spending a cent.
- Smoke-testing a Claude Code / Codex CLI setup against a small repo.
- Light personal use within the small-cup limits: classification, summarization, occasional chat.

## Where it stops being enough

The platform states plainly that free models are for testing and integration verification, not a paid service with a guarantee. In practice:

- Big-cup models allow only 5 requests/day before your first top-up — enough for a smoke test, not a workflow.
- Per-request input is capped at 4,000 tokens in both chat buckets, so long files or long agent sessions will be truncated or rejected.
- Quotas and rules can change; the platform reserves the right to adjust free offerings.

When you hit those limits, paid models sit on the same key and the same endpoints, billed at 8.0 折 (20% off official list price) with a $5 minimum top-up via Alipay, credit card or crypto.

## TL;DR

| If you want to… | Use |
|---|---|
| Confirm a key/SDK works | `:free` small-cup model, 50 req/day (no top-up) |
| Run Claude Code or Codex CLI cheaply | CLI2API free resources (200 or 1,000 req/day) |
| Process long documents or production traffic | Paid models — 4k input cap and daily quotas make free unsuitable |

## Sources

- Poixe AI free models and quotas: https://poixe.com/products/free
- Poixe AI pricing (list price and 8.0 折 platform rate): https://poixe.com/pricing
- Model list endpoint (`/v1/models`, 186 models on 2026-12-16): https://api.poixe.com/v1/models
- Claude Code setup: https://docs.poixe.com/cn/use-cases/code/claude-code
- Codex CLI setup: https://docs.poixe.com/cn/use-cases/code/codex
