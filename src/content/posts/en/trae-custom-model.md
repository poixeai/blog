---
title: "Trae custom model setup: add Poixe AI or any OpenAI-compatible API (2026)"
pubDatetime: 2026-12-19T10:15:00Z
modDatetime: 2026-12-19T10:15:00Z
description: "Add a custom OpenAI-compatible or Anthropic Messages model in Trae: Settings > Models > Add Model > Custom Model, base URL vs full URL, model ID, API key, and fixes for 401/404 errors."
tags: [trae, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/trae-custom-model-cover.png"
---

![TRAE homepage, captured 2026-12-19](../../../assets/images/blog/trae-custom-model-cover.png)

*Trae's homepage (trae.ai), captured 2026-12-19.*

Trae is ByteDance's AI coding IDE and agent window. Out of the box it ships with a list of built-in models, but you can also plug in your own API key and point it at any service that speaks the OpenAI Chat Completions or Anthropic Messages format. That includes a relay like Poixe AI, where one key covers Claude, GPT, Gemini, DeepSeek and Qwen.

This guide walks through the exact fields in Trae's custom model dialog and the values to enter for Poixe AI (`https://api.poixe.com/v1`). The same steps work for OpenRouter, DeepSeek's own API, or any OpenAI-compatible gateway.

## What you need

| Item | Value |
|---|---|
| Trae | IDE or Agent window, Settings > Models |
| API format | OpenAI Chat Completions or Anthropic Messages |
| Base URL (OpenAI) | `https://api.poixe.com/v1` |
| Base URL (Anthropic) | `https://api.poixe.com` (no `/v1`) |
| API key | Poixe AI dashboard key |
| Model ID | Copy from `https://api.poixe.com/v1/models` |
| Poixe terms (2026-12-19) | 186 models, ~106 free, official price × 0.8, $5 minimum top-up |

## Step 1: open the model manager

In the IDE or Agent window, go to **Settings > Models** and click **Add Model**. Trae opens a dialog where you first choose between a preset provider (OpenAI, Anthropic, DeepSeek, OpenRouter, Ollama, SiliconFlow and so on) or **Custom Model**.

Pick **Custom Model** when your provider is not on the preset list. Poixe AI is not a preset, so that is the option to use here.

![Trae docs: the Add Model dialog with the Custom Model option, captured 2026-12-19](../../../assets/images/blog/trae-custom-model-2.png)

*Trae's official docs show the Add Model dialog, with Custom Model at the top above the preset providers.*

## Step 2: fill in the Custom Model fields

The custom model form has five basics:

| Field | What to enter for Poixe AI |
|---|---|
| API Format | `OpenAI Chat Completions` for GPT/DeepSeek/Qwen/Gemini; `Anthropic Messages` for Claude |
| Custom Request URL | Base URL with **Full URL** off, or the complete endpoint with it on |
| Model ID | Exact ID from `/v1/models`, e.g. `claude-sonnet-5-5` or `deepseek-v4-flash` |
| Display Name | Anything you like; defaults to the model ID |
| API Key | Your Poixe AI key |

The **Full URL** switch is the part people get wrong. The two modes are alternatives, not a combination:

- **Full URL off** — enter just the base URL. Trae appends the path for the selected format:
  - OpenAI: `https://api.poixe.com/v1`
  - Anthropic: `https://api.poixe.com` (Trae appends `/v1/messages`)
- **Full URL on** — enter the complete endpoint:
  - OpenAI: `https://api.poixe.com/v1/chat/completions`
  - Anthropic: `https://api.poixe.com/v1/messages`

Do not enter `https://api.poixe.com/v1` with Anthropic Messages and Full URL off. Trae would append `/v1/messages` and request `/v1/v1/messages`, which returns a 404.

Some model IDs verified on `/v1/models` on 2026-12-19: `claude-sonnet-5-5`, `claude-haiku-5-5`, `claude-opus-5-5`, `gpt-6.2-sol`, `gpt-6.3-astra`, `gemini-3.8-flash`, `deepseek-v4-flash`, `deepseek-v4-pro`, `qwen3-coder-480b-a35b-instruct`. `deepseek-v4-flash` is free on Poixe, and about 106 of the 186 listed models are free today.

When you click **Add Model**, Trae calls the provider to check the API key. If the connection succeeds, the model is added; if not, the dialog shows the error message and the provider's response log. Note that this check only validates the key — it does not prove that the Model ID or protocol is correct.

## Step 3: optional advanced settings

Expand **Advanced Settings** to tune behavior. Everything here is optional and falls back to Trae defaults when left empty.

| Setting | Meaning |
|---|---|
| Model Series | Preset optimizations for GPT-5, Gemini-3 or Deepseek-4 families |
| Context Window (Token) | Input and output token limits |
| Tool Call Rounds | Max consecutive tool rounds in one task |
| Image Input Support | Enable only if the model understands images |
| Thinking Mode | Force reasoning on/off or follow model default |
| Hyperparameters | Temperature 0–2, Top P 0–1, Top K 1–100 |

The Model Series presets are worth knowing about. The GPT-5 preset converts `max_tokens` to `max_completion_tokens` and fixes temperature at 1. The Gemini-3 preset parses `thought_signature` for reasoning output. The Deepseek-4 preset defaults to thinking mode and raises the context allowance, and the docs warn that this preset does not support multimodal input. If you are unsure, leave Model Series on Default.

## Cost check

Poixe bills the official list price at 0.8× with a $5 minimum top-up. Per-million-token input/output on 2026-12-19:

| Model | List (in / out) | Poixe (in / out) |
|---|---|---|
| `deepseek-v4-flash` | free | free |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `gemini-3.8-flash` | $0.75 / $3.75 | $0.60 / $3.00 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |

## Common errors

| Symptom | Likely cause |
|---|---|
| 404 from the provider | Base URL and protocol mismatch, or `/v1` duplicated |
| 401 | API key wrong, or key from another platform pasted into the Poixe URL |
| 402 | Poixe account balance is empty |
| 429 | Rate limit or model quota reached |
| "model not found" | Model ID typed by hand with a typo — copy it from `/v1/models` |
| Add Model fails with a key error | Key expired or lacks access; check the provider log shown in the dialog |

One more thing to watch: Poixe's main endpoint goes through Cloudflare and has a 120-second timeout. Very long agent tasks can hit it; the Poixe base URL docs list direct secondary endpoints (for example `https://api-eu-central-1-dc8.poixe.com`) without the 120-second cap.

## Managing models

After a model is added, the Models panel lets you edit it, delete it, or enable and disable it. A disabled model stays in the panel but disappears from the chat model picker, which is handy when you want to keep a configuration around without showing it to everyone using the IDE.

## Sources

- Trae docs: Built-in models & custom models — https://docs.trae.ai/ide/models
- Trae docs: Models (preset providers) — https://docs.trae.ai/docs/models?_lang=en
- Poixe AI models and pricing — https://api.poixe.com/v1/models and https://poixe.com/pricing (queried 2026-12-19)
- Poixe AI docs: Base URL — https://docs.poixe.com/cn/api-reference/introduction/base-url.md
- Poixe AI docs: Anthropic Messages — https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview.md
