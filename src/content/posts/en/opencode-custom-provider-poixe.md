---
title: "OpenCode + Poixe AI: one custom provider block for 186 models"
pubDatetime: 2026-12-16T13:55:53Z
modDatetime: 2026-12-16T13:55:53Z
description: "A working opencode.jsonc snippet that adds Poixe AI as a custom provider in OpenCode — base URL, env var, model IDs, and the three mistakes that break it."
tags: [opencode, api-gateway, claude-code]
draft: false
ogImage: "../../../assets/images/blog/opencode-poixe-cover.png"
---

![OpenCode homepage: the open source coding agent](../../../assets/images/blog/opencode-poixe-cover.png)

*Screenshot: opencode.ai homepage, captured 2026-12-16.*

OpenCode's provider catalog comes from [models.dev](https://models.dev), which covers most well-known vendors — but an OpenAI-compatible gateway like Poixe AI is not in that catalog. The official docs have a **Custom** provider section for exactly this case. Here is the config, verified against the docs and the live model list.

## The config

Add this block to `opencode.jsonc` (per the docs' `Custom` example):

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "providers": {
    "poixe": {
      "name": "Poixe AI",
      "env": ["POIXE_API_KEY"],
      "package": "@opencode/ai/providers/openai-compatible",
      "settings": {
        "baseURL": "https://api.poixe.com/v1"
      },
      "models": {
        "gpt-5.2-codex": { "name": "GPT-5.2 Codex" },
        "claude-sonnet-5-5": { "name": "Claude Sonnet 5.5" }
      }
    }
  }
}
```

Then export the key and pick a model:

```bash
export POIXE_API_KEY="sk-..."
# inside OpenCode:
# /models  → select poixe/gpt-5.2-codex
```

## How the block works

| Field | What it does |
|---|---|
| `providers.poixe` | Provider ID; model references become `poixe/<model-id>` |
| `env` | Ordered list of env vars that can hold the credential (`POIXE_API_KEY`) |
| `package` | Runtime package; `@opencode/ai/providers/openai-compatible` speaks the OpenAI Chat Completions protocol |
| `settings.baseURL` | The gateway origin **including `/v1`** |
| `models` | Map of model IDs exactly as the gateway reports them → display name |

![OpenCode providers documentation page](../../../assets/images/blog/opencode-poixe-docs.png)

*Screenshot: opencode.ai/docs/providers, captured 2026-12-16.*

## Three things that break the setup

1. **Missing `/v1` in `baseURL`.** The OpenAI-compatible runtime appends `/chat/completions`, so the base must be `https://api.poixe.com/v1`. Drop the `/v1` and every request 404s.
2. **Model ID typo.** The keys inside `models` must match `api.poixe.com/v1/models` byte for byte (`gpt-5.2-codex`, `claude-sonnet-5-5`, …). Check the list before you edit the config — 186 models are listed there, and model names change with releases.
3. **`POIXE_API_KEY` not exported in the shell that launches OpenCode.** `env` only says where to look; the variable still has to exist in the environment.

## Why point OpenCode at Poixe

- One key covers 186 models — GPT, Claude, Gemini, Grok, DeepSeek, Qwen, Kimi, GLM — through OpenAI-compatible, Anthropic Messages and OpenAI Responses endpoints.
- Pricing is 8.0 折 (20% off the official USD list) on every listed model, with a $5 minimum top-up.
- About 106 models can be called for free first (`:free` suffix / CLI2API quotas), which is enough to smoke-test this config before spending anything.

If you also run Claude Code or Codex CLI, the same key works there — see the gateway docs for the Anthropic Messages (`https://api.poixe.com` without `/v1`) and Responses endpoints.

## Sources

- OpenCode Providers docs (Custom section): https://opencode.ai/docs/providers/
- OpenCode homepage: https://opencode.ai/
- Poixe AI model list: https://api.poixe.com/v1/models
- Poixe AI pricing: https://poixe.com/pricing
- Poixe AI free models and quotas: https://poixe.com/products/free
