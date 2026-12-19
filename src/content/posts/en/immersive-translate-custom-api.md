---
title: "Immersive Translate custom API: OpenAI-compatible setup, the 429 fix and which model to pick (2026)"
pubDatetime: 2026-12-19T03:20:00Z
modDatetime: 2026-12-19T03:20:00Z
description: "How to use your own OpenAI-compatible API key in Immersive Translate: the OpenAI (Azure OpenAI) service, the custom URL field, the 10 requests/s default behind 429 errors, Pro vs Max pricing and which model is cheapest per page."
tags: [immersive-translate, openai-compatible, api-gateway, translation]
draft: false
ogImage: "../../../assets/images/blog/immersive-translate-custom-api-cover.png"
---

![Immersive Translate homepage (English)](../../../assets/images/blog/immersive-translate-custom-api-cover.png)

*Immersive Translate's homepage (captured 2026-12-19). The extension claims 30 million users and ships built-in OpenAI, Claude, Gemini, DeepSeek and DeepL engines — but it also accepts your own OpenAI-compatible key.*

Immersive Translate is the bilingual reading extension most people install once and never think about again: it translates web pages paragraph by paragraph, keeps the original text, and also handles PDFs, subtitles and ebooks. Its Pro and Max plans bundle access to OpenAI, Claude, Gemini and DeepSeek models, so the obvious question is whether you can plug in your own API key instead. You can — the "OpenAI (Azure OpenAI)" translation service accepts any OpenAI-compatible endpoint, including an API relay. Here is the exact setup, the errors you will hit, and the math on when buying tokens is cheaper than a subscription.

## What you need before you start

Three things, all from one place:

- **An API key** from an OpenAI-compatible provider or relay.
- **The full chat-completions URL**. Immersive Translate does not ask for a "base URL"; its custom address field expects the complete endpoint, e.g. `https://api.poixe.com/v1/chat/completions`.
- **A model ID** the provider actually serves. Copy it from `GET /v1/models`; relay IDs are usually hyphenated (`claude-haiku-5-5`), not dotted (`claude-haiku-5.5`).

## Step by step: point Immersive Translate at your own API

1. Open the settings dashboard at `dash.immersivetranslate.com` (the extension's **Options** page).
2. Under translation service, choose **OpenAI (Azure OpenAI)**.
3. Paste your API key. The docs note the field accepts **multiple keys separated by a comma** for load balancing.
4. Expand **More Settings** and fill in the custom model name and the custom API address (`https://api.poixe.com/v1/chat/completions`).
5. Save, then translate any page and hover the floating button to confirm the service is selected. If a paragraph shows a red exclamation mark, hover it — the tooltip is the actual error text from the provider.

The docs also cover a second, more advanced path: **Custom API** (ImmersiveL). That is not an OpenAI proxy but a small protocol you implement yourself — the extension POSTs `{source_lang, target_lang, text_list}` as JSON and expects `{translations: [{detected_source_lang, text}], ...}` plus placeholder separators to keep emoji and inline tags in place. It is meant for people building their own translation backend. For a relay key, use the OpenAI service above.

## Why the URL field trips people up

Every OpenAI-compatible SDK and gateway splits the address in two: a base (`https://api.poixe.com/v1`) and a path the client appends (`/chat/completions`). Immersive Translate's OpenAI service skips the appending step — its **custom API address** field is the endpoint itself. Paste the bare base URL and the extension posts to `/v1` instead of `/v1/chat/completions`; the provider answers 404 or 405, and the page shows a generic failure with an exclamation mark. Adding the path is the whole fix.

![Immersive Translate pricing page (English)](../../../assets/images/blog/immersive-translate-custom-api-2.png)

*Immersive Translate's pricing page (captured 2026-12-19, annual toggle on): Pro $9.99/month billed $119.88/year, Max $19.99/month billed $239.88/year, both with a 3-day free trial.*

## 429 errors: the request-rate default

The most common complaint in the docs' FAQ is a **429**: too many requests in a short time. Webpage translation sends many paragraphs as separate segments, and the extension's default ceiling since version 0.5.0 is **10 requests per second**. The official advice is to lower it — **5 requests per second** is called out as more stable, especially for ebooks. A 429 with Google's engine usually means the exit IP is rate-limited, not the key. If Google Translate fails from mainland China, the FAQ's fix is to add `translate.googleapis.com` to your proxy rules.

## Pro subscription vs your own key

The built-in plans are generous but capped, and the caps are token-based:

| Plan (2026-12-19) | Price (annual billing) | What you get |
|---|---|---|
| Free | $0 | General engines (Google, Microsoft, GLM-4 Flash and others), daily request limit on AI models, webpage/PDF translation unlimited under fair-use rules |
| Pro | $9.99/mo, $119.88/yr | 20 million tokens/month of "advanced" models (DeepSeek V4.1 Flash, Qwen3.8-Flash, Gemini 3 Flash, GPT-6 Luna, GLM-4.7, DeepL Pro) |
| Max | $19.99/mo, $239.88/yr | 2 million tokens/month of top-tier models (GPT-6.2 Sol, Gemini 4 Neon, Kimi K2.6, Claude Sonnet 5.5, GLM-5.4, Qwen4-Max) plus 50 million tokens/month advanced |

On the Chinese pricing page the same tiers read ¥49/month (¥588/year) for Pro and ¥133.25/month (¥1,599/year) for Max. Both paid plans include a 3-day free trial, and both are token-metered — a long PDF or a batch of ebooks eats the quota quickly, which is exactly when a per-token relay key starts to make sense.

At Poixe AI the official price is discounted 20% (8 折) and top-ups start at $5. Per-million-token list prices below are the 8-折 rates from the provider's public price feed on 2026-12-19:

| Model | Input (8 折) | Output (8 折) | Best for |
|---|---|---|---|
| `qwen-turbo` | $0.032 | $0.064 | High-volume web browsing, short pages |
| `claude-haiku-5-5` | $0.08 | $0.40 | Fast, natural-sounding translation |
| `deepseek-flash` | $0.24 | $0.96 | Chinese-English technical pages | 
| `gemini-3.8-flash` | $0.60 | $3.00 | Long PDFs with mixed content |
| `gemini-4-hydrogen` | $1.20 | $6.00 | 1M-token context for whole books |
| `claude-sonnet-5-5` | $1.60 | $8.00 | Nuanced literary or legal text |

The provider lists 185 models, about 106 of them free to call, all behind the same OpenAI-compatible endpoint `https://api.poixe.com/v1`. A rough sanity check from the docs' own measurement — $1 of `gpt-3.5-turbo` per ~660,000 English characters, which works out to roughly 500,000 tokens — puts the same volume on `qwen-turbo` at well under five cents, assuming a similar input/output split.

## What to watch after setup

- **Model IDs matter more than the key.** An unknown ID returns a 4xx at request time; the tooltip shows the provider's message, not a friendly one.
- **Translations are many small requests.** If you see occasional 429s, drop the max requests per second to 5 before blaming the key.
- **Free models are fine for reading.** For casual browsing, a free model on the relay is the cheapest way to test the setup; switch to a paid model when terminology or tone matters.
- **The 3-day trial is the easy A/B test.** Run a few pages on Pro, then on your own key with `claude-haiku-5-5`, and compare.

## Sources

- Immersive Translate Docs, OpenAI (Azure OpenAI) — https://immersivetranslate.com/en/docs/services/openai/
- Immersive Translate Docs, Custom Interface Translation (ImmersiveL / Custom API) — https://immersivetranslate.com/en/docs/services/custom/
- Immersive Translate Docs, FAQ (429 errors, Google Translate in China) — https://immersivetranslate.com/en/docs/faq/
- Immersive Translate pricing — https://immersivetranslate.com/en/pricing/
- Immersive Translate homepage — https://immersivetranslate.com/en/
- Poixe AI model list — https://api.poixe.com/v1/models
- Poixe AI docs, base URL — https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI pricing — https://poixe.com/pricing
