---
title: "Kimi K2.7 Code API pricing in 2026: $0.77/$3.18 per million on Poixe, and every K2 model retires at the end of December"
pubDatetime: 2026-12-21T19:20:00Z
modDatetime: 2026-12-21T19:20:00Z
description: "Kimi K2.7 Code lists at $0.95/$4.00 per million tokens ($0.19 cache hits, 256K context) on Moonshot's API and about $0.77/$3.18 on Poixe AI at the standard 20% discount. Moonshot's pricing page says all K2-series models will be retired by the end of December 2026 and are already closed to new accounts, so here is the price table, the model IDs, a curl example, the fixed parameters that break naive requests, and the migration options."
tags: [kimi, kimi-k2-7-code, api-pricing, moonshot, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/kimi-k2-7-code-api-pricing-cover.png"
---

![Kimi API Platform Model Inference Pricing page showing K2 and K3 prices and the K2 retirement notice](../../../assets/images/blog/kimi-k2-7-code-api-pricing-cover.png)

*Moonshot's official Model Inference Pricing page (platform.kimi.ai/docs/pricing/chat), captured 2026-12-22: the K2 table with `kimi-k2.7-code` at $0.95/$4.00 and the blue notice that all K2-series models are being retired.*

If you are searching for **Kimi K2.7 Code API pricing**, you are looking at a model with an expiry date. Moonshot's own pricing page carries a notice: from **October 31, 2026**, K2-series models are no longer available to newly registered users, and the company **plans to retire all K2-series models by the end of December 2026**. That leaves days, not months, on the cheap coding model that Moonshot open-sourced in June.

Here is the real number table as of **December 22, 2026**, what Poixe AI charges for the same IDs, and what to do about the migration.

## Kimi K2.7 Code price, official vs Poixe

Moonshot's list price for `kimi-k2.7-code` is **$0.95 per million input tokens, $4.00 per million output tokens, $0.19 for cached input**, with a **262,144-token** context window. The high-speed variant doubles every line. The older `kimi-k2.6` costs the same on base tokens and a little less on cache.

Poixe AI lists the K2.7 Code IDs in `GET https://api.poixe.com/v1/models` (186 model IDs on 2026-12-22) and bills at the provider's price times the platform discount. Its price table's level entry is `2000: 0.8`, so the base prices are multiplied by 0.8 — cache reads included.

| Model | Official list (input / output) | Official cache hit | Poixe base price | Poixe after 20% off | Context |
|---|---|---|---|---|---|
| `kimi-k2.7-code` | $0.95 / $4.00 | $0.19 | $0.96 / $3.97 | **$0.77 / $3.18**, cache $0.15 | 256K |
| `kimi-k2.7-code-highspeed` | $1.90 / $8.00 | $0.38 | $1.91 / $7.94 | **$1.53 / $6.35**, cache $0.30 | 256K |
| `kimi-k2.6` | $0.95 / $4.00 | $0.16 | $0.96 / $3.97 | $0.77 / $3.18, cache $0.15 | 256K |
| `kimi-k3` (previous flagship) | $3.00 / $15.00 | $0.30 | $2.94 / $14.71 | $2.35 / $11.77, cache $0.23 | 1M |

For comparison, the replacement Moonshot now points everyone to, `kimi-k3.1-pro` (released December 2026, 3T-class, 1M context), is **$2.00 / $10.00** per million with a $0.20 cache hit, plus separate cache-write fees ($2.00 for 5-minute, $4.00 for 1-hour writes). That is **2.1× the input and 2.5× the output** of K2.7 Code at list price. As of 2026-12-22, `kimi-k3.1-pro` is **not yet in Poixe's model list** — only `kimi-k3`, `kimi-k2.7-code`, `kimi-k2.7-code-highspeed`, `kimi-k2.6` and `kimi-k2.5` are.

## What K2.7 Code actually is

Kimi K2.7 Code is the coding-focused agentic model Moonshot released and open-sourced in June 2026, built on K2.6. The Hugging Face card describes it as improving end-to-end task completion on long-horizon coding while cutting thinking-token usage by roughly **30%** versus K2.6. Moonshot's launch post claims +21.8% on Kimi Code Bench v2, +11.0% on Program Bench and +31.5% on MLS Bench Lite over K2.6, and a 6× high-speed mode — which is the `kimi-k2.7-code-highspeed` ID now on sale.

On Hugging Face the repo `moonshotai/Kimi-K2.7-Code` shows **1T parameters** in the Safetensors panel (BF16/F32 weights, mixed text-and-image pipeline) under a modified MIT licence. The pricing page gives it a 262,144-token context and no batch discount; batch inference at 60% of standard price applies only to `kimi-k3.1-pro` and `kimi-k3`.

![Hugging Face model page for moonshotai/Kimi-K2.7-Code showing 1T params, modified MIT licence and the model introduction](../../../assets/images/blog/kimi-k2-7-code-api-pricing-2.png)

*The official Hugging Face repo for `moonshotai/Kimi-K2.7-Code`, captured 2026-12-22: modified MIT licence, 1T parameters, "reducing thinking-token usage by approximately 30% compared with Kimi K2.6".*

## Three parameter rules that break naive requests

Moonshot's parameter reference for K2.7 Code is stricter than a generic OpenAI-compatible client expects, and sending the wrong values returns errors or gets silently overridden:

- **Thinking is always on, including preserved thinking.** The model docs say "Thinking and Preserved Thinking are always on" for K2.7 Code, yet `reasoning_effort` is **not supported** — unlike the K3 series, where it accepts `low` / `high` / `max`. Do not send `reasoning_effort` to K2.7 Code.
- **Sampling is fixed.** `temperature` is fixed at 1.0, `top_p` at 0.95, `n` at 1, and both penalties at 0. Prompts tuned for low-temperature determinism will behave differently.
- **`tool_choice: "required"` returns an error.** Use `auto` or `none`; the API rejects `required` on both K2.7 Code and K2.6.

Moonshot also enforces a **900-second timeout** on non-streaming requests, and timed-out requests are still billed. Streaming (`stream: true`) is the safe default; note that Poixe's own gateway timeout is shorter, 120 seconds, which is a separate limit documented in [Poixe's base URL and timeout guide](https://poixeai.github.io/blog/posts/en/poixe-base-url-guide/).

## How to call it on Poixe AI

OpenAI-compatible endpoint (`https://api.poixe.com/v1/chat/completions`):

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "kimi-k2.7-code",
    "messages": [{"role": "user", "content": "Refactor this Go HTTP handler to use context cancellation."}],
    "stream": true
  }'
```

For Claude Code or any Anthropic-Messages client, set the base URL **without `/v1`** and pass the model name:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model kimi-k2.7-code
```

For Codex CLI or OpenCode use the Responses/OpenAI-compatible endpoint at `https://api.poixe.com/v1` as usual. Poixe tops up from **$5**, discounts list prices by 20% across its 186 models, and publishes about **106 free models** on its free page — though free-tier coverage changes daily, so check the pricing page rather than trusting a static count.

## The margin call before New Year's

The reason to care about K2.7 Code today is the price gap: at **$0.77 / $3.18 per million** on Poixe it costs roughly a third of what `kimi-k3.1-pro` lists for, and it is still one of the cheapest coding-heavy models in the catalog. The reason not to build on it is the notice at the top of Moonshot's pricing page: **all K2 models retire by the end of December 2026**, and new accounts cannot buy them at all.

Two practical consequences:

1. **Prepare the migration now.** Move agent configs from `kimi-k2.7-code` to `kimi-k3.1-pro` (or `kimi-k3` while it lasts) before the cutoff, and re-test prompts: K3.1 Pro supports `reasoning_effort`, has a 1M context and charges for cache writes by TTL, so costs move in different places.
2. **Watch Poixe's list, not just Moonshot's.** Moonshot stopped serving K3 in its own app and Kimi Code Plan on December 18, yet `kimi-k3` is still returned by Poixe's `/v1/models` — relay listings follow their upstream channels, not the vendor's consumer app. Conversely, K3.1 Pro is absent from Poixe today. Check `/v1/models` before you hard-code anything.

If the model is doing a job that depends on the exact K2.7 Code behaviour, a relay like Poixe is the cheapest way to keep running it this month; if you are starting fresh, budget for K3.1 Pro pricing at list price and treat K2.7 Code as a December-only discount.

## Sources

- Moonshot / Kimi API Platform — Model Inference Pricing (K2 retirement notice and rates, fetched 2026-12-22): https://platform.kimi.ai/docs/pricing/chat
- Kimi API Platform — Model Parameter Reference (K3 vs K2.7 Code vs K2.6): https://platform.kimi.ai/docs/api/models-overview
- Kimi API Platform — Model List (K3 series): https://platform.kimi.ai/docs/models
- Hugging Face — `moonshotai/Kimi-K2.7-Code` model card: https://huggingface.co/moonshotai/Kimi-K2.7-Code
- Kimi.ai on X — K2.7 Code launch and benchmark post: https://x.com/Kimi_Moonshot/status/2065377579130142937
- Poixe AI — model list (`GET https://api.poixe.com/v1/models`, 186 IDs) and price table, checked 2026-12-22: https://poixe.com/pricing
- Poixe AI docs — API protocols and endpoints: https://docs.poixe.com/en/
