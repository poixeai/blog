---
title: "NextChat custom model setup: point ChatGPT Next Web at Poixe AI with a custom endpoint (2026)"
pubDatetime: 2026-12-19T12:05:00Z
modDatetime: 2026-12-19T12:05:00Z
description: "NextChat (ChatGPT Next Web) custom model setup in 2026: turn on Custom Endpoint, set the base URL to https://api.poixe.com (no /v1), add model IDs with CUSTOM_MODELS, plus the 404 and empty-model-list fixes."
tags: [nextchat, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/nextchat-custom-endpoint-cover.png"
---

![The ChatGPTNextWeb/NextChat repository on GitHub, captured 2026-12-19](../../../assets/images/blog/nextchat-custom-endpoint-cover.png)

*NextChat on GitHub: 89k stars, 58.2k forks as of 2026-12-19. MIT licensed.*

NextChat — still better known by its old name, ChatGPT Next Web — is one of the most cloned chat front ends on GitHub: a self-hostable PWA and desktop app (Windows, macOS, Linux) that stores every conversation in your browser and talks to whichever API you point it at. It ships presets for OpenAI, Azure, Anthropic, Google, DeepSeek, Moonshot, xAI and a few Chinese clouds, plus a **Custom Endpoint** switch for everything else.

This guide covers pointing it at Poixe AI: one key for Claude, GPT, Gemini, DeepSeek, Grok and Kimi at 80% of official list price, with about 106 of its 186 models free. The setup takes two minutes, but one path detail goes wrong more often than any other.

## What you need

| Item | Value |
|---|---|
| Client | NextChat v2.16.x (web/PWA, desktop app, or self-hosted) |
| API key | From the Poixe AI dashboard |
| OpenAI endpoint | `https://api.poixe.com` — **without** `/v1` |
| Anthropic endpoint | `https://api.poixe.com` (the app appends `/v1/messages`) |
| Model IDs | Copy exact strings from `https://api.poixe.com/v1/models` |
| Poixe terms (2026-12-19) | 186 models, ~106 free, official price × 0.8, $5 minimum top-up |

## Step 1: turn on the custom endpoint

Open NextChat, click the gear icon, and toggle **Custom Endpoint** (中文界面：使用自定义接口). Two fields appear:

- **Model Provider** — leave it on **OpenAI**. Poixe speaks the OpenAI Chat Completions protocol, which is the exact format this provider uses.
- **OpenAI API Key** — paste your Poixe key.
- **OpenAI Endpoint** — enter `https://api.poixe.com`.

![NextChat's settings screen from the official README](../../../assets/images/blog/nextchat-custom-endpoint-2.png)

*NextChat's settings screen (official README screenshot, v2.16.1). The API key and endpoint fields appear once Custom Endpoint is enabled.*

## Why the endpoint must not end in /v1

NextChat does not send your URL as-is. The source appends the provider's path to whatever base you enter — for the OpenAI provider that's `v1/chat/completions`, for Anthropic it's `v1/messages`. The final request URL is simply `baseUrl + "/" + path`.

| What you type | What NextChat calls | Result |
|---|---|---|
| `https://api.poixe.com` | `https://api.poixe.com/v1/chat/completions` | ✅ works |
| `https://api.poixe.com/v1` | `https://api.poixe.com/v1/v1/chat/completions` | ❌ 404 |
| `https://api.poixe.com/v1/chat/completions` | `.../v1/chat/completions/v1/chat/completions` | ❌ 404 |

This is the same "base URL, not full URL" rule every OpenAI-compatible client follows, and the single most common reason people report NextChat showing a 404 with a working key. Trailing slashes are stripped by the app, but `/v1` is not.

## Step 2: add Poixe model IDs

NextChat doesn't fetch the upstream model list — its dropdown is a built-in list (GPT, Claude, Gemini, DeepSeek presets) and anything else has to be added explicitly. There are two ways to do it.

**In the UI:** scroll to **Custom Models** (自定义模型) in the same settings panel and type a comma-separated list. The syntax, straight from the README:

| Token | Effect |
|---|---|
| `+model-id` | Add a model that isn't in the built-in list |
| `-model-id` | Hide a built-in model |
| `-all` | Hide every built-in model (start clean) |
| `model-id=Display Name` | Rename how it appears in the dropdown |

A compact configuration that only shows Poixe models looks like this:

```
-all,+claude-sonnet-5-5=Claude Sonnet 5.5,+gpt-6.3-astra,+gemini-3.8-flash,+deepseek-v4-flash,+grok-4.7
```

The left side of `=` must be the exact upstream ID — Poixe writes Claude names with hyphens (`claude-sonnet-5-5`, not `claude-sonnet-5.5`) and does not use vendor prefixes. A typo in the ID will look like a model error, not a URL error.

**Via environment variables (self-hosted):** if you deploy on Vercel or Docker, put the same values in the project env so the page ships pre-configured:

```bash
BASE_URL=https://api.poixe.com
OPENAI_API_KEY=sk-your-poixe-key
CODE=your-page-password
CUSTOM_MODELS=-all,+claude-sonnet-5-5,+gpt-6.3-astra,+gemini-3.8-flash,+deepseek-v4-flash
DEFAULT_MODEL=claude-sonnet-5-5
```

`BASE_URL` overrides the default `https://api.openai.com`; `CODE` is NextChat's own page password and is unrelated to the API key.

## Step 3: pick a model and test

Start a new chat, select the model from the dropdown and send something short. If it streams back, the setup is done. A quick sanity check outside the app is worth 10 seconds:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-sonnet-5-5","messages":[{"role":"user","content":"hi"}]}'
```

If the app fails while curl passes, the problem is in the endpoint field or the model ID string, not the key.

## Troubleshooting

| Symptom | Likely cause |
|---|---|
| 404 page not found | Endpoint ends in `/v1` or includes the full path |
| "model not found" / 400 | Model ID typo, or the ID isn't on Poixe (`/v1/models` is the authority) |
| 401 | Wrong key, or a key from another platform pasted into the Poixe endpoint |
| Dropdown has no Poixe models | Custom Models list is empty, or `-all` was used without adding models |
| Long answers cut off around 120 s | Poixe's main gateway has a 120-second Cloudflare limit; switch to a faster model or stream shorter replies |
| Vision/models misbehaving | NextChat decides vision support by name patterns; force it with the `VISION_MODELS` env var |

## Cost check

Same table as everywhere else in this blog: official list price versus what the key actually bills at Poixe (×0.8), per million tokens, checked 2026-12-19.

| Model ID | Official list (in / out) | Poixe (×0.8) |
|---|---|---|
| `deepseek-v4-flash` | free tier | free tier |
| `gemini-3.8-flash` | $0.75 / $3.75 | $0.60 / $3.00 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |
| `grok-4.7` | $2.00 / $6.00 | $1.60 / $4.80 |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 |

NextChat keeps conversations and keys in browser local storage, so the same settings panel has export/import if you want to move a configured client between machines. And since the app is just an OpenAI-compatible client, the exact same endpoint and model list work in anything else you'd tried first.

## Sources

- NextChat repository and README (CUSTOM_MODELS, BASE_URL): https://github.com/ChatGPTNextWeb/NextChat
- NextChat source, OpenAI client path handling: https://github.com/ChatGPTNextWeb/NextChat/blob/main/app/client/platforms/openai.ts
- NextChat provider paths (`v1/chat/completions`, `v1/messages`): https://github.com/ChatGPTNextWeb/NextChat/blob/main/app/constant.ts
- Poixe AI models: https://api.poixe.com/v1/models · pricing: https://poixe.com/pricing · docs: https://docs.poixe.com
