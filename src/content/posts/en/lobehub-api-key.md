---
title: "LobeHub API key: add a custom OpenAI-compatible provider and pick the right model (2026)"
pubDatetime: 2026-12-19T05:05:00Z
modDatetime: 2026-12-19T05:05:00Z
description: "How to put your own API key into LobeHub (formerly LobeChat): built-in OpenAI provider vs Add Custom Provider, the /v1 Proxy URL rule, model IDs, and fixes for 401, 404, 429 and empty replies."
tags: [lobehub, openai-compatible, api-gateway, setup]
draft: false
ogImage: "../../../assets/images/blog/lobehub-api-key-cover.png"
---

![LobeHub homepage](../../../assets/images/blog/lobehub-api-key-cover.png)

*LobeHub's homepage on 2026-12-19. The project was renamed from LobeChat and now positions itself as an agent workspace; the client still takes any OpenAI-compatible key.*

LobeHub — the project formerly known as LobeChat — is one of the most installed open-source AI clients: 86.8k stars on GitHub, desktop apps for every platform, and a Docker self-host path with PostgreSQL and S3-compatible storage. Its docs list 90+ model providers, and like every client in this category it also lets you bolt on a provider that is not on the list — as long as that provider speaks the OpenAI Chat Completions API.

There are two ways to do that in LobeHub, and they use different fields. Here is both paths, why the Proxy URL has to end in `/v1`, how to add a model ID correctly, and what each error actually means.

## What you need before you start

- **An API key** from your provider. At Poixe AI, create a token in the console; top-ups start at $5.
- **A base URL ending in `/v1`**. For Poixe that is `https://api.poixe.com/v1`.
- **The exact model ID**. Copy it from `GET /v1/models` — relay IDs are hyphenated (`claude-haiku-5-5`), not dotted (`claude-haiku-5.5`).

## Route 1: use the built-in OpenAI provider

This is the shortest path, because LobeHub already ships the OpenAI provider card.

1. Open **App Settings → AI Providers** (older builds: **Settings → Provider**) and select **OpenAI**.
2. Turn the provider on and paste your key into **API Key**.
3. In **Proxy URL** (API Proxy URL), enter `https://api.poixe.com/v1`. LobeHub's docs describe this field as the place for "a proxy or compatible endpoint".
4. Click **Check** to test the connection.
5. Enable the models you want in the model list (fetch or add models when the option is shown), then pick one in the Agent settings.

The trade-off: you are overwriting the OpenAI card, so you lose the one-click switch back to a real OpenAI key.

## Route 2: add a custom provider

If you want to keep OpenAI separate, add your own provider card instead. The steps below follow LobeHub's own provider guide for adding a custom entry:

1. Open **App Settings → AI Providers** and click **Add Custom Provider**.
2. Fill in:
   - **Provider ID**: lowercase letters, digits, hyphens and underscores. It cannot be changed later.
   - **Provider Name**: for example `Poixe AI`.
   - **Request Format**: `openai`.
   - **Proxy URL**: `https://api.poixe.com/v1`.
   - **API Key**: your Poixe token.
3. Click **Create**.
4. Under **Connectivity Check**, pick a model and click **Check** until it says **Check passed**.
5. Enable the models you want and select one in the Agent settings.

## The Proxy URL rule: it must end in `/v1`

Custom providers are the source of the most common complaint — an empty reply from the model. LobeHub's guide is blunt about the cause: a custom provider's proxy URL must end in `/v1`. The built-in OpenAI provider is more forgiving, but using the same value in both places avoids surprises.

| Field | Value for Poixe | Notes |
|---|---|---|
| Request Format | `openai` | Chat Completions protocol |
| Proxy URL | `https://api.poixe.com/v1` | Must end in `/v1` on a custom provider |
| What not to enter | `https://api.poixe.com/v1/chat/completions` | LobeHub appends the path itself; a full endpoint gives 404 |
| Claude via Anthropic provider | `https://api.poixe.com` | The Anthropic card expects the base without `/v1` |

If you only use Claude models, the second option is worth knowing: LobeHub's **Anthropic** provider talks the Anthropic Messages protocol, and Poixe serves that at `https://api.poixe.com` (no `/v1` in the base). Everything else — GPT, Gemini, DeepSeek, Kimi, Qwen — goes through the OpenAI-compatible route.

## Model IDs and capability flags

LobeHub decides what to send from the flags you set on each model, so a custom model is only as capable as you tell it. Open a model's settings and turn on tool calling, vision and the context window only where the model actually supports them; the guide warns that LobeHub reads these to build the request.

At Poixe the list price is discounted 20% (8 折), and the catalog held 185 models on 2026-12-19, about 106 of them free. These IDs were live that day, with the 8-折 price per 1M tokens:

| Model ID | Best for | Input / output |
|---|---|---|
| `claude-haiku-5-5` | Everyday chat, translation | $0.08 / $0.40 |
| `gemini-3.8-flash` | Cheap long context | $0.60 / $3.00 |
| `gemini-4-hydrogen` | General assistant | $1.20 / $6.00 |
| `claude-sonnet-5-5` | Coding, long documents | $1.60 / $8.00 |
| `gemini-4-neon` | Multimodal, harder tasks | $2.40 / $12.00 |
| `kimi-k3` | Long Chinese context | $2.35 / $11.77 |

Start with a cheap model. If a reply comes back at all, the key, URL and format are correct; then switch to the expensive ones.

## Troubleshooting

| What you see | What to do |
|---|---|
| Empty reply from a custom provider | Proxy URL is missing `/v1`. Use `https://api.poixe.com/v1`. |
| Check passed, but chat fails | The check may have used a different model. Run Check again with the model you actually chat with. |
| Errors only in the browser | Turn off **Use Client Request Mode** on the provider page so LobeHub's server makes the request. |
| `401` invalid API key | Wrong, revoked or expired key, or a stray space from copy-paste. |
| `404` or `403` naming the model | The model ID does not exist on that provider, or your key cannot use it. Compare with `GET /v1/models`. |
| `402` insufficient balance | The account is out of credit. Top up in the console. |
| `429` too many requests | Rate limit or quota. Lower request rate or concurrency. |

You can verify the key outside LobeHub with one request:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-haiku-5-5","messages":[{"role":"user","content":"ping"}]}'
```

If curl works and LobeHub does not, the problem is in the provider panel — recheck the Proxy URL and the model ID before touching the network.

![LobeHub multi-provider banner](../../../assets/images/blog/lobehub-api-key-2.webp)

*LobeHub's official "Multi AI Providers" banner from its docs: OpenAI is just one replaceable provider card — swap the Proxy URL for Poixe and the rest of the client stays the same.*

## Sources

- [LobeHub docs — Using Multiple Model Providers](https://lobehub.com/docs/usage/providers)
- [LobeHub docs — Using OpenAI in LobeHub](https://lobehub.com/docs/usage/providers/openai)
- [LobeHub docs — Model provider environment variables](https://lobehub.com/docs/self-hosting/environment-variables/model-provider)
- [LobeHub docs — Self-hosting](https://lobehub.com/docs/self-hosting/start)
- [LobeHub guide — custom provider setup steps](https://lobebase.com/docs/lobehub)
- [lobehub/lobehub on GitHub](https://github.com/lobehub/lobehub)
- [Poixe AI models endpoint](https://api.poixe.com/v1/models) and [docs.poixe.com](https://docs.poixe.com)
- [Poixe AI pricing](https://poixe.com/pricing)
