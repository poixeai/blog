---
title: "TypingMind custom model setup: add Poixe AI as a custom endpoint with one API key (2026)"
pubDatetime: 2026-12-19T13:10:00Z
modDatetime: 2026-12-19T13:10:00Z
description: "TypingMind custom model setup in 2026: override the OpenAI endpoint in API keys, or add a custom model with an Endpoint URL, Authorization header and per-token pricing. Exact fields, CORS note and the 401/404 fixes for Poixe AI."
tags: [typingmind, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/typingmind-custom-model-cover.jpg"
---

![TypingMind's Models → API keys tab with OpenAI advanced options expanded: Org ID, Chat Completions Endpoint, Responses API Endpoint and Whisper Endpoint](../../../assets/images/blog/typingmind-custom-model-cover.jpg)

*TypingMind's custom endpoint fields live under Models → API keys → Show advanced options (official docs screenshot).*

TypingMind is a bring-your-own-key chat front end: you pay once for the app, paste in your own API keys, and the keys stay in your browser instead of on someone else's server. That makes it a natural for people who already route everything through one OpenAI-compatible endpoint — you just need to tell TypingMind where that endpoint is.

There are two ways to point it at Poixe AI: override the built-in OpenAI endpoint, or add each model by hand as a custom model. The first is faster; the second gives you control over context length, capability detection and cost estimates.

## What you need

| Item | Value |
|---|---|
| Client | TypingMind (web app, personal license) |
| API key | From the Poixe AI dashboard |
| Chat Completions URL | `https://api.poixe.com/v1/chat/completions` |
| Responses API URL | `https://api.poixe.com/v1/responses` |
| Anthropic-style base (optional) | `https://api.poixe.com` — no `/v1` |
| Model IDs | Copy exact strings from `https://api.poixe.com/v1/models` |
| Poixe terms (2026-12-19) | 186 models, ~106 free, official price × 0.8, $5 minimum top-up |

## Route A: override the built-in endpoint

1. Open **Models** in the left sidebar and switch to the **API keys** tab.
2. Paste your Poixe key into the **OpenAI** row.
3. Click **Show advanced options** under OpenAI. You get four fields: **Org ID** (leave empty), **Chat Completions Endpoint**, **Responses API Endpoint** and **Whisper Endpoint**.
4. Replace the first two with the Poixe URLs above. Leave Whisper alone — Poixe doesn't sell audio transcription, so Whisper still has to go to OpenAI or another provider with its own key.

TypingMind's own warning about this field is worth repeating: a custom endpoint must be *100% compatible* with OpenAI's Chat Completion endpoint, or app features may break. Poixe forwards OpenAI, Anthropic and Gemini payloads without rewriting them, so Chat Completions and Responses calls pass through as-is. The built-in Claude and Google rows also have advanced endpoint fields, and the Claude base URL there is `https://api.poixe.com` (no `/v1`).

The catch with Route A: your model picker still shows OpenAI's built-in list. Models Poixe carries that OpenAI doesn't — or newer IDs — need Route B.

## Route B: add a custom model

Click **Add custom model** (top right of the Models page). Keep **Create Manually** selected (the dialog also offers **Import JSON** and **Import OpenRouter**). Fill in:

| Field | Example |
|---|---|
| Name | `Claude Sonnet 5.5 (Poixe)` |
| Model ID | `claude-sonnet-5-5` |
| Context Length | `1000000` |

Then open the **Authentication** tab:

| Field | Value |
|---|---|
| API Type | `OpenAI Chat Completions API` |
| Endpoint URL | `https://api.poixe.com/v1/chat/completions` |
| Authentication Type | `API Key via HTTP Header` |
| Header Key | `Authorization` |
| Header Value | `Bearer ` + your Poixe key (keep the space) |

![TypingMind's Add Custom Model dialog: Name, Model ID, Context Length, and the Authentication tab with API Type and Endpoint URL](../../../assets/images/blog/typingmind-custom-model-2.jpg)

*The Add Custom Model dialog. The Endpoint URL is a full URL, not a base URL — it must end in the path the provider expects.*

Optional but useful:

- **Pricing tab** — input, output, cache read and cache write price per 1M tokens, so TypingMind can show cost estimates. Reasoning tokens are billed as output.
- **Capabilities tab** — leave **Auto check capabilities on save** on; TypingMind sends a few test requests to detect vision, tools and reasoning support (a small amount of credit).
- **Request Options tab** — **Route requests via TypingMind Cloud** sends calls through TypingMind's server. You don't need it for Poixe: on 2026-12-19 an `OPTIONS` preflight to `https://api.poixe.com/v1/chat/completions` from `https://www.typingmind.com` returned 204 with `access-control-allow-origin` echoing the origin, so the browser can call Poixe directly. Turn it on only if you hit a CORS error on some other network.
- **Test & Save** — runs a real request; the model only appears in the picker after it passes.

## Costs through one key

Checked 2026-12-19. List price is the vendor's official rate; Poixe bills 80% of it.

| Model ID | Official list (in / out per 1M) | Poixe (×0.8) |
|---|---|---|
| `deepseek-v4-flash` | free tier | free tier |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `gemini-3.8-flash` | $0.75 / $3.75 | $0.60 / $3.00 |
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |
| `claude-opus-5-5` | $4.00 / $20.00 | $3.20 / $16.00 |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 |

The TypingMind license itself is a one-time purchase (Standard $39, Extended $79, Premium $198 as listed in its docs), and API usage is billed separately — so the table above is the whole marginal cost.

## Troubleshooting

| Symptom | Fix |
|---|---|
| 401 from Test & Save | Header Value must start with `Bearer` plus one space, then the full key |
| 404 on every request | Endpoint URL is wrong — it's the full path (`.../v1/chat/completions`), not the base |
| "Extra inputs are not permitted" (presence_penalty / frequency_penalty) | Reset the model's parameters to defaults; some models reject those fields |
| "Failed to fetch" in the browser | Turn on Route requests via TypingMind Cloud for that model, then test again |
| Answer stops around two minutes | Poixe's main gateway has a 120-second Cloudflare timeout; stream, shorten the turn, or pick a faster model |
| New model missing from the picker | Add it as a custom model with its exact `/v1/models` ID |

## Sources

- TypingMind docs, API keys and custom models: https://docs.typingmind.com/manage-and-connect-ai-models/set-up-api-keys
- TypingMind docs, Add Custom Model examples (fields, Authentication tab, Pricing, Cloud routing): https://docs.typingmind.com/manage-and-connect-ai-models/subq-savant-custom and https://docs.typingmind.com/manage-and-connect-ai-models/nvidia
- TypingMind feature list (Custom Endpoint & Proxy, endpoint warnings): https://docs.typingmind.com/feature-list
- TypingMind docs, common issues (custom model parameter error): https://docs.typingmind.com/troubleshooting/common-issues
- TypingMind license plans: https://docs.typingmind.com/quickstart/typingmind-license-plans
- Poixe AI models: https://api.poixe.com/v1/models · pricing: https://poixe.com/pricing · docs: https://docs.poixe.com
