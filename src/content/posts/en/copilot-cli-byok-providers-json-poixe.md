---
title: "GitHub Copilot CLI custom model: BYOK with providers.json and a Poixe AI key (2026)"
pubDatetime: 2026-12-27T18:20:00Z
modDatetime: 2026-12-27T18:20:00Z
description: "GitHub Copilot CLI BYOK: add a custom model provider in ~/.copilot/providers.json (providers + models arrays), point baseUrl at https://api.poixe.com/v1, use type anthropic with https://api.poixe.com for Claude, and avoid the wireApi responses trap. Includes tested routes, field reference and fixes for \"model missing\"."
tags: [github-copilot, copilot-cli, byok, api-key, poixe, tutorial]
draft: false
ogImage: "../../../assets/images/blog/copilot-cli-byok-providers-json-poixe-cover.png"
---

![GitHub Docs page "Adding LLM models to GitHub Copilot CLI": supported provider types table and the providers.json example JSON](../../../assets/images/blog/copilot-cli-byok-providers-json-poixe-cover.png)

*GitHub's docs for Copilot CLI BYOK: three provider types and the providers.json example. Screenshot of docs.github.com, 2026-12-28.*

Copilot CLI does not have a `--base-url` flag. If you want it to run on a relay key, the supported path is a **provider registry file**: `~/.copilot/providers.json`, documented under "Adding LLM models to GitHub Copilot CLI". It ships in the same CLI as the GitHub-hosted models, and you pick your entries with `/model` or `copilot --model provider/model-id`.

Here is how to wire Poixe AI into it, which protocol to send each model down, and the three mistakes that produce a silent failure.

## What BYOK in Copilot CLI actually is

The docs list three ways to add models:

- **Ollama auto-discovery.** Copilot CLI checks `http://127.0.0.1:11434`, lists what is there, and adds it to the picker.
- **A manually configured provider (BYOK).** Your credentials, your endpoint, stored in `providers.json`.
- **Installing a local model from the picker.** Windows only in public preview (MAI Code 1.1 Flash, Flint NVFP4), and it needs an NVIDIA GPU.

Only the second one is a relay route. The file has two arrays: `providers` (connections) and `models` (what shows up in the picker). When the file has any entry, it takes precedence over the older `COPILOT_PROVIDER_*` environment variables.

![GitHub Docs "CLI configuration directory": providers.json section, plain-text credential warning and the top-level providers/models table](../../../assets/images/blog/copilot-cli-byok-providers-json-poixe-2.png)

*The config reference: plain-text credentials, `COPILOT_PROVIDERS_CONFIG`, and the `providers`/`models` structure. Screenshot of docs.github.com, 2026-12-28.*

## A working providers.json for Poixe AI

Poixe exposes the same wallet on two different shapes of URL, so this file declares two providers: one OpenAI-compatible, one Anthropic-compatible.

```json
{
  "providers": [
    {
      "name": "poixe",
      "type": "openai",
      "baseUrl": "https://api.poixe.com/v1",
      "apiKeyCommand": "cat ~/.config/poixe/key",
      "wireApi": "completions"
    },
    {
      "name": "poixe-claude",
      "type": "anthropic",
      "baseUrl": "https://api.poixe.com",
      "apiKeyCommand": "cat ~/.config/poixe/key"
    }
  ],
  "models": [
    {
      "id": "gpt-6.3-astra",
      "provider": "poixe",
      "maxPromptTokens": 200000,
      "maxOutputTokens": 32000,
      "capabilities": { "supports": { "toolCalls": true, "streaming": true, "vision": true } }
    },
    {
      "id": "deepseek-v4-flash",
      "provider": "poixe",
      "maxPromptTokens": 110000,
      "maxOutputTokens": 16000,
      "capabilities": { "supports": { "toolCalls": true, "streaming": true } }
    },
    {
      "id": "claude-sonnet-5-6",
      "provider": "poixe-claude",
      "maxPromptTokens": 200000,
      "maxOutputTokens": 64000,
      "capabilities": { "supports": { "toolCalls": true, "streaming": true, "vision": true } }
    }
  ]
}
```

Two details in that file are load-bearing:

- **`baseUrl` includes the API prefix.** For an OpenAI-compatible provider the docs want `https://api.poixe.com/v1`, exactly like the OpenAI example. For Anthropic direct access the example is `https://api.anthropic.com`, so Poixe's Anthropic endpoint is `https://api.poixe.com` — no `/v1`, because Poixe mounts Messages at `/v1/messages` and adds the prefix itself.
- **`apiKeyCommand` instead of `apiKey`.** The reference is explicit that keys and header values in `providers.json` are plain text, and that a value like `$MY_API_KEY` is treated as a literal string, not an environment variable. `apiKeyCommand` runs a shell command before each request and uses its stdout, which keeps the key out of the file. The docs also note the CLI will not ask such a provider for its model list, so declare every model.

## Which Wire API to use (this is where it breaks)

`wireApi` defaults to `"completions"`. Setting `"responses"` switches an OpenAI-type provider to `/v1/responses`. On Poixe that changes what is allowed: the gateway enforces a per-provider whitelist per format, so a Claude ID on the Responses route is rejected before it reaches a model.

We tested the three routes with an ordinary Poixe key on **December 28, 2026, 02:02–02:05 CST** (18:02–18:05 UTC, December 27). Single non-streaming requests, 16 output tokens:

| Route | Model | Result |
|---|---|---|
| `POST /v1/chat/completions` | `gpt-6.3-astra` | 200 in 2.1 s |
| `POST /v1/chat/completions` | `deepseek-v4-flash` | 200 in 1.2 s |
| `POST /v1/chat/completions` | `claude-sonnet-5-6` | 503 `model_overloaded`, 6 of 6 retries |
| `POST /v1/chat/completions` | `claude-opus-5-6`, `claude-haiku-5-5` | 503 `model_overloaded`, 2 of 2 each |
| `POST /v1/responses` | `gpt-6.3-astra` | 200 in 2.2 s |
| `POST /v1/responses` | `gpt-4o-mini` | 200 in 2.9 s |
| `POST /v1/responses` | `claude-sonnet-5-6` | 400 `Model claude-sonnet-5-6 is not allowed for provider default under relay format openai_responses` |
| `POST /v1/messages` | `claude-sonnet-5-6` | 200 in 3.6 s |

So the configuration that works today is the boring one: **OpenAI-family models on `completions`, Claude on the `anthropic` provider type.** The 503s only hit the Claude IDs on Chat Completions, and only inside this snapshot window — treat them as a reason to use the native Messages route for Claude rather than a permanent verdict on that path.

## Fields worth setting on each model

The reference marks only `id` and `provider` as required; everything else is tuning:

| Field | What it does |
|---|---|
| `id` | The name you select in the CLI (`poixe/gpt-6.3-astra`). Must be unique inside its provider |
| `wireModel` | The model name actually sent upstream, when `id` is an alias |
| `modelId` | A model name the CLI recognizes, for its capability defaults |
| `maxPromptTokens` | Input budget; unknown models default to 128000, which can exceed what the model accepts |
| `maxOutputTokens` | Output budget, constrained further by reasoning models |
| `capabilities.supports.toolCalls` | Advertise function calling — Copilot CLI needs it |
| `capabilities.supports.streaming` | Streaming is a requirement for a usable custom model |
| `capabilities.supports.vision` | Image input, defaults to false when nothing is known |

Two smaller rules from the reference: provider `name` must not contain `/`, and a model's `provider` value has to match a provider's `name` exactly. After editing the file, restart the CLI.

## Select it, and fix it when it does not show up

```bash
copilot --model poixe/gpt-6.3-astra     # start on a BYOK model
copilot --model poixe-claude/claude-sonnet-5-6
```

Inside a session, `/model` opens the picker; your entries appear next to the GitHub-hosted ones. Before removing a provider, set another default with `/model --global`.

| Symptom | Cause |
|---|---|
| Model missing from the picker | `provider` does not match a `name`, or the CLI was not restarted |
| Provider ignored, nothing loads | `providers.json` is invalid JSON — the reference allows no comments or trailing commas, unlike `settings.json` |
| Key appears to leak into config | You used `$MY_API_KEY`; the docs say that is literal text. Use `apiKeyCommand` |
| Requests 404 | `baseUrl` for an OpenAI-type provider is missing `/v1`, or has `/v1` where the Anthropic type is expected |
| 400 "is not allowed for provider default under relay format openai_responses" | `wireApi: "responses"` with a Claude model |
| Context-length errors | `maxPromptTokens` left at the 128000 default for a smaller model |

You can also point the file elsewhere with `COPILOT_PROVIDERS_CONFIG`, which the docs describe as an explicit override of both the default file and the environment-variable path. The CLI package itself was at 1.0.129 on npm when we checked, 2026-12-28.

## What a Poixe key costs behind Copilot CLI

Per 1M tokens, Poixe's list price minus 20 percent, read from the pricing API on December 28, 2026:

| Model | Input | Output | 100K in + 10K out |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| deepseek-v4-flash | $0.24 | $0.96 | $0.034 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| claude-sonnet-5-6 | $1.60 | $8.00 | $0.240 |
| gemini-4-neon | $2.40 | $12.00 | $0.360 |
| claude-opus-5-6 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

The same key lists 188 model IDs, roughly 106 of them free with daily quotas, with a $5 minimum top-up — and it is the same key Claude Code uses on `https://api.poixe.com` and Codex CLI on `https://api.poixe.com/v1`, so the CLI, VS Code and your scripts can share one balance.

## Sources

- [GitHub Docs — Adding LLM models to GitHub Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/add-llm-models) (three model sources, provider types, `providers.json` example, plain-text credential warning, restart and `/model` steps, troubleshooting; checked 2026-12-28)
- [GitHub Docs — GitHub Copilot CLI configuration directory](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-config-dir-reference) (`~/.copilot/providers.json`, `COPILOT_PROVIDERS_CONFIG`, precedence over `COPILOT_PROVIDER_*`, `apiKeyCommand`, `wireApi`, `wireModel`, `modelId`, token fields, `capabilities.supports`; checked 2026-12-28)
- [docs.poixe.com — text API protocols](https://docs.poixe.com/en/api-reference/introduction/protocols) and [base URLs](https://docs.poixe.com/en/api-reference/introduction/base-url) (four text protocols, no protocol conversion, `https://api.poixe.com/v1` vs Anthropic `https://api.poixe.com`)
- [Poixe AI models](https://api.poixe.com/v1/models), [pricing](https://poixe.com/pricing) and [free models](https://poixe.com/products/free) (188 IDs, ×0.8, ~106 free, $5 minimum; checked 2026-12-28)
- Related on this blog: [VS Code Copilot custom model](/blog/posts/en/vscode-copilot-custom-endpoint/), [JetBrains AI Assistant API key](/blog/posts/en/jetbrains-ai-assistant-api-key/), [Codex CLI API key setup](/blog/posts/en/codex-cli-api-key-setup/)
