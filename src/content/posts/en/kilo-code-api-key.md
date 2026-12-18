---
title: "Kilo Code API key: bring your own key, add a custom OpenAI-compatible provider, and configure the CLI (2026)"
pubDatetime: 2026-12-18T23:12:00Z
modDatetime: 2026-12-18T23:12:00Z
description: "Kilo Code can run on its own gateway or on your own keys. Here is how to add an OpenAI-compatible provider like Poixe AI in VS Code, the kilo.json written for the CLI, which protocol to pick for Chat Completions, Responses or Anthropic Messages, and fixes for \"Invalid API Key\" and \"Model Not Found\"."
tags: [kilo-code, api-key, cli, vs-code, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/kilo-code-api-key-cover.png"
---

![Kilo Code's Custom provider dialog: Provider ID, Display name, Base URL and API key fields](../../../assets/images/blog/kilo-code-api-key-cover.png)

*Kilo Code's custom provider dialog (official docs screenshot, 2026-12-19): Provider ID, display name, base URL and API key.*

Kilo Code is an open-source coding agent for VS Code, JetBrains, the terminal (Kilo CLI 1.0), desktop and the browser. Out of the box it pushes you to sign in with a Kilo account, which bills through Kilo Gateway — 500+ models at provider rates with no markup, plus a Kilo Pass subscription that converts 1:1 into credits. But it also carries **over 30 providers** with bring-your-own-key support, and a **Custom provider** option for anything OpenAI-compatible.

So "Kilo Code API key" means one of two things: a Kilo Gateway token, or your own key from a provider. This guide covers both, and the exact steps for pointing Kilo at a relay such as [Poixe AI](https://poixe.com/pricing) in the extension and the CLI.

![Kilo Code documentation page for OpenAI-compatible providers](../../../assets/images/blog/kilo-code-api-key-2.png)

*The official docs page this guide follows, captured 2026-12-19 — VS Code and CLI tabs describe the same custom provider.*

## Kilo Gateway keys vs provider keys

| Key | Format | When you need it |
|---|---|---|
| Kilo account sign-in | none (browser flow) | Normal use of the extension or CLI; `kilo account login` |
| Personal access token | `kilo_pat_…` | Calling Kilo Gateway outside the extension, e.g. from an OpenAI SDK; 1–365 day expiry, 90-day default |
| Organization bot key | `kilo_bot_…` | Shared organization workloads; inference-only |
| Legacy API key | 30-day JWT | Old clients only; the docs tell you to prefer a PAT |
| Provider API key | `sk-…` (varies) | Bring-your-own-key: Anthropic, OpenAI, OpenRouter, a custom endpoint |

The sign-in and the key are separate ideas. In VS Code you click **Sign In** once and the extension configures itself; in the CLI, `kilo account login` handles the browser flow and `kilo account status` confirms who is signed in. Device-code login (`kilo account login --device`) is used automatically over SSH or headless Linux, and credentials live under `~/.local/share/kilo-uts` on Linux.

## Option A: your own key in VS Code

1. Open **Settings** (the gear icon) and switch to the **Providers** tab.
2. Scroll to the bottom and click **Custom provider**.
3. Fill in the dialog: **Provider ID**, **Display name**, **Provider API**, **Base URL**, **API key** (optional if auth is done through headers), **Models** and optional **Headers**.
4. Press **Submit**. Kilo queries the base URL's `/v1/models` endpoint and shows a searchable model picker; **Fetch models** retries the call later.

The **Provider API** choice matters more than people expect:

| Provider API | Use for |
|---|---|
| OpenAI Compatible | Chat Completions endpoints — most relays and self-hosted servers |
| OpenAI Responses | OpenAI and xAI models that speak the Responses API |
| Anthropic Messages | Anthropic and MiniMax models |

For Poixe AI, pick **OpenAI Compatible** and set the Base URL to `https://api.poixe.com/v1`. The Anthropic Messages base URL there is `https://api.poixe.com` — **without** `/v1`. One caveat from the docs: don't use a generic OpenAI-compatible provider for Azure GPT-5 deployments, because Azure rejects the `max_tokens` parameter such providers send; use Kilo's native `azure` provider instead.

## Option B: your own key in the CLI (kilo.json)

Install with `npm install -g @kilocode/cli` (Kilo CLI 1.0, a fork of OpenCode), then run `kilo` and `/connect` to add credentials interactively. Or define the provider in a config file: `~/.config/kilo/kilo.json` or `kilo.jsonc` globally, or `./kilo.jsonc` in the project — project settings win. Legacy `opencode.json` files are no longer read, so move any old config into `~/.config/kilo/`.

```json
{
  "$schema": "https://app.kilo.ai/config.json",
  "model": "poixe/claude-sonnet-5",
  "provider": {
    "poixe": {
      "npm": "@ai-sdk/openai-compatible",
      "env": ["POIXE_API_KEY"],
      "models": {
        "claude-sonnet-5": {
          "name": "Claude Sonnet 5",
          "limit": { "context": 200000, "output": 16000 }
        },
        "qwen3-coder-480b-a35b-instruct": {
          "name": "Qwen3 Coder 480B",
          "limit": { "context": 256000, "output": 16000 }
        }
      },
      "options": { "baseURL": "https://api.poixe.com/v1" }
    }
  }
}
```

Export `POIXE_API_KEY` before launching, or replace `env` with `"options": {"apiKey": "…", "baseURL": "…"}`. `npm` picks the protocol package: `@ai-sdk/openai-compatible` for Chat Completions, `@ai-sdk/openai` for Responses and `@ai-sdk/anthropic` for Anthropic Messages. The `limit` values only feed Kilo's context management — set them to the real window of the model you pick. The model name is always `provider-id/model-id`, and full endpoint URLs like `https://api.poixe.com/v1/chat/completions` are accepted too.

## What the key costs

Poixe AI prices from its public feed on December 19, 2026, USD per 1M tokens — official list first, the 20% discount (8.0 折) second:

| Model ID | List in / out | Poixe in / out |
|---|---|---|
| claude-sonnet-5 | $3.00 / $15.00 | $2.40 / $12.00 |
| claude-haiku-4-5 | $1.00 / $5.00 | $0.80 / $4.00 |
| qwen3-coder-480b-a35b-instruct | $0.82 / $3.28 | $0.66 / $2.62 |

The platform lists 185 models on `https://api.poixe.com/v1` (checked 2026-12-19), about 106 of them free with a `:free` suffix, $5 minimum top-up and a 120-second request timeout. Kilo Gateway itself passes provider rates through without markup, so the cheaper route depends on the model — the discount is what you are comparing.

## Troubleshooting

| Message | Likely cause | Fix |
|---|---|---|
| "Invalid API Key" | Key pasted with whitespace, or wrong provider selected | Re-paste; in CLI, confirm the env var named in `env` is exported |
| "you must provide a valid api key" | Provider chosen without a key | `/connect` in the CLI, or finish the Providers tab in VS Code |
| "Model Not Found" | Model ID typo, or the model isn't on that endpoint | Fetch models from `/v1/models` and pick from the list |
| Connection errors | Base URL missing `/v1`, or wrong protocol | OpenAI Compatible → `…/v1`; Anthropic Messages → no `/v1` |
| Azure GPT-5 rejects `max_tokens` | Generic OpenAI-compatible provider | Switch to the native `azure` provider and map the deployment via the model `id` |
| Need to see what loaded | Config path, provider and version | `/about` inside the CLI prints paths and provider details |

## Sources

- Kilo Code authentication: https://kilo.ai/docs/getting-started/setup-authentication (accessed 2026-12-19)
- Kilo Code installation: https://kilo.ai/docs/getting-started/installing (accessed 2026-12-19)
- Kilo Code OpenAI-compatible providers: https://kilo.ai/docs/ai-providers/openai-compatible (accessed 2026-12-19)
- Kilo Code CLI reference and config: https://kilo.ai/docs/code-with-ai/platforms/cli (accessed 2026-12-19)
- Kilo pricing and gateway FAQ: https://kilo.ai/pricing (accessed 2026-12-19)
- Poixe AI pricing feed and model list: https://backend.poixe.com/api/tool/price_v2 and https://api.poixe.com/v1/models (checked 2026-12-19)
