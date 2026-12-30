---
title: "Cline API key: where to create it, the api.cline.bot endpoint, and what replaces it after January 15, 2027"
pubDatetime: 2026-12-30T08:15:00Z
modDatetime: 2026-12-30T08:15:00Z
description: "Cline API keys are created at app.cline.bot under Settings → API Keys and call api.cline.bot/api/v1 with a Bearer token. Cline's account wind-down ends them on January 15, 2027 — here is what still works, the errors you will hit, and how to move Cline onto a key that survives."
tags: [cline, api-key, coding-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/cline-api-key-cover.png"
---

![Cline documentation page announcing the Replit move](../../../assets/images/blog/cline-api-key-cover.png)

*Cline docs, "Cline is joining Replit" (captured 2026-12-30). New account sign-ups closed on December 16, 2026; credits and ClinePass run until January 15, 2027.*

If you searched for "Cline API key" this week, you landed on a product in the middle of a wind-down. Every page of `docs.cline.bot` now opens with a black banner: **Cline is joining Replit**, new Cline account sign-ups are closed, and Cline credits and ClinePass work only until **January 15, 2027**. The Cline API itself is one of the things going away with the account system.

That does not mean Cline stops working. The extension, the JetBrains plugin, the CLI and the desktop app are Apache-2.0 open source and run on your machine, against whatever model provider you connect. Here is how the Cline API key works today, and what to put in its place.

## Two different things people call "Cline API key"

Cline's docs separate two credentials that are easy to mix up:

- **Cline API key** — created at [app.cline.bot](https://app.cline.bot) under **Settings → API Keys**. It authenticates calls to Cline's own OpenAI-compatible gateway, `https://api.cline.bot/api/v1`. This is the key that dies with the account.
- **An account auth token** — generated automatically when you sign in to the extension or CLI. You never copy it by hand.
- **Provider (BYOK) keys** — Anthropic, OpenAI, Gemini, OpenRouter, or any OpenAI-compatible endpoint, pasted into Cline's settings. Cline's migration page says plainly that tasks, history, settings **and saved API keys are not affected** by the shutdown.

The distinction matters because the first one is what you would use from a script, and the third is what you should be using from the editor after January 15.

## Creating the Cline API key

![Cline API documentation, Getting Started: create an API key and make your first request](../../../assets/images/blog/cline-api-key-2.png)

*Cline API docs, Getting Started (captured 2026-12-30): sign in, open Settings → API Keys, create a key, then send it as a Bearer token.*

The documented flow is three steps, and it only works for existing accounts now:

1. Sign in at `app.cline.bot`. (Registration is closed, so new users cannot start here.)
2. Open **Settings → API Keys**.
3. Click **Create API Key** and copy it immediately — the key is shown once.

Keys can be revoked on the same page, and the Enterprise API exposes the same operations programmatically: `GET https://api.cline.bot/api/v1/api-keys` to list and `DELETE https://api.cline.bot/api/v1/api-keys/KEY_ID` to revoke.

In the CLI, `cline auth -p cline -k "YOUR_API_KEY" -m anthropic/claude-sonnet-5.5` saves a key and a default model in one command; without `-p` the interactive `cline auth` menu lets you pick **Bring your own provider** instead.

## Calling api.cline.bot

Requests go to a Chat Completions endpoint, with the key in a standard Bearer header:

```bash
curl -X POST https://api.cline.bot/api/v1/chat/completions \
  -H "Authorization: Bearer $CLINE_API_KEY" \
  -H "Content-Type: application/json" \
  -H "X-Response-Format: openai" \
  -d '{"model":"anthropic/claude-sonnet-4-6","messages":[{"role":"user","content":"Hello"}],"stream":false}'
```

Model IDs use the `provider/model-name` convention, the same shape as OpenRouter (`anthropic/claude-sonnet-4-6`, `openai/gpt-4o`, `google/gemini-2.5-pro`, `minimax/minimax-m2.5`). The `X-Response-Format: openai` header is the detail most people miss: without it, a non-streaming response nests the completion under a `data` field, so SDKs and proxies that expect `choices` at the top level fail to parse. Streaming responses are unaffected.

Documented errors are short: `401 Unauthorized` means a wrong or missing key, and `402 Payment Required` means the Cline account is out of credits. And one limit worth knowing before you build on it — **free model promotions are not available through the Cline API**; docs list them as extension and CLI only.

## ClinePass and credits are not keys

Two paid options sit beside the key, and both end on the same date:

| Option | Price | What it was |
|---|---|---|
| Cline (usage-billing) | Prepay credits, pay as you go | 100+ models behind one balance, FREE-tagged models in the selector |
| ClinePass | $9.99/month | 2–5x rate limits on a curated set of open coding models (`cline-pass/deepseek-v4.1-flash`, `cline-pass/kimi-k3`, `cline-pass/qwen3.8-max`, …) |

ClinePass reference rates are worth keeping as a price baseline: Kimi K3 at $3.00 / $15.00 per 1M input / output tokens, Qwen3.8 Max at $2.00 / $6.00, DeepSeek V4.1 Flash at $0.15–$0.30 input depending on off-peak or peak.

## What happens on January 15, 2027

- Cline credits and ClinePass stop working; both disappear from the provider lists, and a running task halts with a prompt to pick another provider.
- Sign-in and the account dashboard stop working, as do Cline Desktop connectors such as Gmail.
- Account data is deleted by February 12, 2027; refunds go through `app.cline.bot/refund-request`.
- **Update the Cline app.** Current builds show the end date and help you switch provider. Older builds do not know about the change and requests fail without an explanation.

## What to connect instead

Cline's own migration page steers people to OpenRouter, Vercel AI Gateway, or local models. A relay is the fourth option, and it keeps one key across providers: set **API Provider** to `OpenAI Compatible`, enter the base URL `https://api.poixe.com/v1`, paste a key from `poixe.com/token`, and type the exact model ID. On 2026-12-30 `GET https://api.poixe.com/v1/models` listed **188 model IDs**, billed at **8.0 折** (20% below official list) on a prepaid balance from **$5**.

| Model ID | Poixe, 8折 per 1M in / out | ClinePass reference rate |
|---|---|---|
| claude-sonnet-5-6 | $1.60 / $8.00 | — |
| claude-opus-5-6 | $3.20 / $16.00 | — |
| kimi-k3 | $2.35 / $11.77 | $3.00 / $15.00 |
| deepseek-v4-flash | $0.24 / $0.96 | $0.15–$0.30 / $0.60–$1.20 (V4.1 Flash, off-peak / peak) |

## The catches

- The Cline API key cannot be converted or refunded into anything; it is tied to the account that stops working.
- Cline's model IDs and a relay's IDs differ: Cline writes `anthropic/claude-sonnet-4-6`, Poixe writes `claude-sonnet-5-6`. Pasting the namespaced form into an OpenAI-compatible provider gives "Model Not Found".
- Anthropic's own protocol uses `https://api.poixe.com` with **no** `/v1`; only the OpenAI-compatible path takes `/v1`. We covered the field-by-field setup in [Cline with any OpenAI-compatible API](/blog/posts/en/cline-openai-compatible/).
- The 8.0 折 is a list-price discount, not a promise about routing: a relay can choose an upstream provider per request, so reconcile against its request log if the bill has to be auditable.

## Sources

- Cline docs, [Cline is joining Replit](https://docs.cline.bot/joining-replit) (timeline, refunds, what happens to data)
- Cline docs, [Cline API — Getting Started](https://docs.cline.bot/api/getting-started) and [Authentication](https://docs.cline.bot/api/authentication) (key creation, `api.cline.bot`, error table)
- Cline docs, [ClinePass](https://docs.cline.bot/getting-started/clinepass) and [Cline Free Models](https://docs.cline.bot/getting-started/free-models)
- Cline docs, [OpenAI Compatible provider](https://docs.cline.bot/provider-config/openai-compatible)
- Poixe AI, [models endpoint](https://api.poixe.com/v1/models), [price list](https://poixe.com/pricing) and [docs](https://docs.poixe.com), checked 2026-12-30
