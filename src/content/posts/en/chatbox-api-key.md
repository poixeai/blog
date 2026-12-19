---
title: "Chatbox API key: add a custom OpenAI-compatible provider (base URL, models, troubleshooting)"
pubDatetime: 2026-12-19T04:20:00Z
modDatetime: 2026-12-19T04:20:00Z
description: "How to connect your own API key in Chatbox: Add Custom Provider, API Host vs API Path, model IDs, and fixes for 401, 404, 429 and failed connection checks."
tags: [chatbox, openai-compatible, api-gateway, setup]
draft: false
ogImage: "../../../assets/images/blog/chatbox-api-key-cover.jpg"
---

![Chatbox AI homepage](../../../assets/images/blog/chatbox-api-key-cover.jpg)

*Chatbox AI's official product card (chatboxai.app, 2026-12-19). The client is free and open source; a paid Chatbox AI plan is optional and separate from your own API key.*

Chatbox is the AI client many people install first: it runs on Windows, macOS, Linux, iOS, Android and the web, keeps chats locally, and ships with 20+ built-in model providers. The Community Edition is free and open source (GPLv3), and the app happily accepts a key from a provider that is not on the list as long as that provider speaks the OpenAI Chat Completions API. That is the part most setup guides skip.

This is the exact setup for a custom OpenAI-compatible provider, the API Host vs API Path mistake that causes most 404s, and what each error code in Chatbox actually means.

## What you need before you start

- **An API key** from your provider. At Poixe AI, create a token in the console; top-ups start at $5.
- **An API host**, i.e. the base URL that ends in `/v1`. For Poixe that is `https://api.poixe.com/v1`.
- **A model ID** the provider actually serves. Copy it from `GET /v1/models` — relay IDs are usually hyphenated (`claude-haiku-5-5`), not dotted (`claude-haiku-5.5`).

You do **not** need a Chatbox AI license for this. A license only unlocks the built-in "Chatbox AI" provider; bring-your-own-key providers work on the free client.

## Step by step: add a custom provider in Chatbox

1. Open **Settings → Model Provider**, then click **Add** at the bottom of the provider list.
2. In the provider picker, scroll to **Custom additions** and choose **Add Custom Provider** ("Configure a custom OpenAI-compatible provider").
3. Give it a name, for example `Poixe AI`, and set **API Mode** to **OpenAI API Compatible**. (The other option is Google Gemini Compatible.)
4. Fill in the connection:
   - **API Key**: paste your key. The eye icon toggles visibility; leave no leading or trailing spaces.
   - **API Host**: `https://api.poixe.com/v1`
   - **API Path**: `/chat/completions`
   - Check the **Preview** line underneath — it should read `https://api.poixe.com/v1/chat/completions`.
5. Scroll down to **Models** and click **New**. Enter the **Model ID** (exact string from `/v1/models`), a nickname, model type `Chat`, and the model's context window and max output tokens from the provider's docs. Tick the capability switches (vision, tools and so on) only if the model supports them; an unticked model is treated as text-only.
6. Click **Check** to test the connection, **Save**, then pick the new model in the model selector and start a chat.

![Chatbox custom provider settings](../../../assets/images/blog/chatbox-api-key-2.jpg)

*Chatbox's custom provider panel as shown in its official setup guide (captured 2026-12-19). The guide uses ZenMux as its example; the field layout is identical for any OpenAI-compatible relay.*

## API Host vs API Path: the `/v1/v1` trap

Chatbox joins the two fields as `API Host + API Path`. Both of these work:

| API Host | API Path | Final request URL |
|---|---|---|
| `https://api.poixe.com/v1` | `/chat/completions` | `https://api.poixe.com/v1/chat/completions` |
| `https://api.poixe.com` | `/v1/chat/completions` (the default) | `https://api.poixe.com/v1/chat/completions` |

The failure case is mixing them: host `https://api.poixe.com/v1` with the default path `/v1/chat/completions` produces `/v1/v1/chat/completions`, and the request dies with a 404 that looks like an auth problem but is just the wrong path. Always read the Preview line before saving. The same logic applies to any relay: if the provider's docs say "base URL includes /v1", put `/v1` in the host and `/chat/completions` in the path.

## Which model to pick, and what it costs

At Poixe AI the list price is discounted 20% (8 折) and the catalog held 185 models on 2026-12-19, about 106 of them free. Per-million-token prices below are the 8-折 rates from Poixe's public price feed on that date:

| Model ID | Best for | Input / output per 1M tokens |
|---|---|---|
| `claude-haiku-5-5` | Everyday chat, translation | $0.08 / $0.40 |
| `gemini-3.8-flash` | Cheap long context | $0.60 / $3.00 |
| `gemini-4-hydrogen` | General assistant | $1.20 / $6.00 |
| `claude-sonnet-5-5` | Coding, long documents | $1.60 / $8.00 |
| `gemini-4-neon` | Multimodal, harder tasks | $2.40 / $12.00 |
| `kimi-k3` | Long Chinese context | $2.35 / $11.77 |

For a first test, a small model is the right choice: if a reply comes back at all, the key, host and path are correct. Switch up to the expensive models once the connection is confirmed.

## Troubleshooting: 401, 404, 429 and a failed Check

Chatbox's error reference splits failures the usual way — 4xx is a client-side problem (syntax, auth, quota), 5xx is the server side. In practice, these are the ones you will hit:

- **Check fails or 401 / 400 "Incorrect API key provided."** A wrong, expired or revoked key, or a stray space from copy-paste. If the error text says it came from the system rather than an upstream provider, the gateway rejected the key itself — regenerate or copy it again.
- **404.** Almost always the path: a doubled `/v1/v1`, a missing `/chat/completions`, or a model ID that does not exist on that provider. Confirm the model ID against `GET /v1/models` (run with the same key).
- **429.** Rate limit or quota. Lower request rate or concurrency; in translation-style workloads Chatbox can fire several calls per click.
- **502 / 503.** The upstream returned an invalid response or is overloaded. Retry, or switch to another model; a relay's gateway may also time out on very long generations.
- **Connection errors in general** (per Chatbox's troubleshooting page): try a new conversation, check proxy/firewall, and on corporate networks ask IT to allow the app. If the model has no vision support, set **Image text recognition (OCR)** under **Settings → Default Models**, otherwise image uploads have nothing to run on.
- **Improve Network Compatibility** is a switch in the provider panel. Enable it only when calls keep failing, because the app warns it may reduce connection speed.

You can test the key outside Chatbox with one request:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-haiku-5-5","messages":[{"role":"user","content":"ping"}]}'
```

If curl works and Chatbox does not, the problem is in the provider panel — recheck the Preview URL and the model ID before touching the network.

## Sources

- [Chatbox docs — Model providers](https://docs.chatboxai.app/guides/providers.md)
- [Chatbox docs — Common error codes](https://docs.chatboxai.app/faq/faq/error-codes.md)
- [Chatbox guide — ZenMux setup (custom provider fields)](https://chatboxai.app/en/guide/byok/zenmux)
- [Chatbox guide — Troubleshooting](https://chatboxai.app/en/guide/faq/troubleshooting)
- [Chatbox Community Edition README](https://github.com/chatboxai/chatbox)
- [Poixe AI models endpoint](https://api.poixe.com/v1/models) and [docs.poixe.com](https://docs.poixe.com)
- [Poixe AI pricing](https://poixe.com/pricing)
