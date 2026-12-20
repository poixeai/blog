---
title: "Factory Droid custom models: add Poixe AI as a BYOK provider (2026)"
pubDatetime: 2026-12-20T02:10:00Z
modDatetime: 2026-12-20T02:10:00Z
description: "Factory Droid lets you add custom models under customModels in ~/.factory/settings.json, and the Free plan is built for bring-your-own inference. Point Droid at Poixe AI: baseUrl https://api.poixe.com/v1, one key, 186 models at 20% off list (checked 2026-12-20)."
tags: [factory, droid, byok, openai-compatible, api-key, tutorial]
draft: false
ogImage: "../../../assets/images/blog/factory-droid-custom-models-cover.png"
---

![Droid CLI welcome screen, v1.16.0](../../../assets/images/blog/factory-droid-custom-models-cover.png)

*The Droid CLI welcome screen (v1.16.0): model indicator on the right, prompt box in the middle. Source: docs.factory.ai quickstart, captured 2026-12-20.*

Factory's Droid is an agentic coding CLI with a desktop app and its own managed models, billed through "multipliers" and rolling rate limits. But it also has a full BYOK path: **Custom Models (BYOK)** lets you plug any OpenAI- or Anthropic-compatible endpoint into `~/.factory/settings.json`, and the **Free** plan is literally described as "bring your own inference". That makes Droid a good host for a relay like Poixe AI: one key, 186 model IDs, official list price × 0.8, $5 minimum top-up.

This guide is the exact config for Poixe, plus the fields that actually change behavior and the traps you hit when a custom model "does not appear" or silently runs on a different model.

## Three ways to add a custom model

All three write the same file, `~/.factory/settings.json`:

1. **CLI:** run `/settings` and open **Custom models**, or `/model` → **Manage custom models** → **Add model**, pick a provider, fill the fields, save.
2. **Desktop app:** **Settings → Custom Models → Add Model**; use the Form view or switch to **JSON**.
3. **Settings file:** add an entry to the `customModels` array yourself. The docs note that settings changes are picked up via file watching.

The saved entry shows up under **Custom Models** in `/model`, labeled with its `displayName`. Your keys stay local and are not uploaded to Factory servers, and personal custom models are only available in the Droid CLI and desktop app — they do not appear in Factory's hosted web or mobile platforms.

## The Poixe config

Add this to `~/.factory/settings.json` (keep whatever else is already in the file):

```json
{
  "customModels": [
    {
      "model": "claude-sonnet-5-5",
      "displayName": "Sonnet 5.5 [Poixe]",
      "baseUrl": "https://api.poixe.com/v1",
      "apiKey": "${POIXE_API_KEY}",
      "provider": "generic-chat-completion-api",
      "maxOutputTokens": 16384
    },
    {
      "model": "gpt-6.3-astra",
      "displayName": "GPT-6.3 Astra [Poixe]",
      "baseUrl": "https://api.poixe.com/v1",
      "apiKey": "${POIXE_API_KEY}",
      "provider": "generic-chat-completion-api",
      "maxOutputTokens": 32000
    }
  ]
}
```

Then export the key in your shell (`export POIXE_API_KEY=...`). The `${VAR_NAME}` syntax is expanded by Droid from the environment, so the key never lands in the file. `baseUrl` for Poixe is `https://api.poixe.com/v1` — that is the OpenAI-compatible Chat Completions base; Droid appends the path.

![Factory docs — Custom Models (BYOK): three ways to add a model and the customModels config reference](../../../assets/images/blog/factory-droid-custom-models-2.png)

*Factory's Custom Models (BYOK) docs: CLI, desktop app and settings-file paths, plus the `customModels` JSON. Source: docs.factory.ai/model-independence/byok, captured 2026-12-20.*

The provider table in the docs has four types, and the choice determines the wire format:

| `provider` | API format | Use for Poixe when |
|---|---|---|
| `generic-chat-completion-api` | OpenAI Chat Completions | default choice, `baseUrl` = `https://api.poixe.com/v1` |
| `openai` | OpenAI Responses API | you want `https://api.poixe.com/v1/responses` |
| `anthropic` | Anthropic Messages (`/v1/messages`) | Claude-only entries, `baseUrl` = `https://api.poixe.com` (no `/v1`) |
| `bedrock-converse` | AWS Bedrock Converse | Bedrock accounts, not Poixe |

For the Anthropic route, note the base URL does **not** include `/v1` — that matches `ANTHROPIC_BASE_URL` in Claude Code. Droid sends the key as `x-api-key` by default; if a gateway wants `Authorization: Bearer` instead, set `"authMode": "bearer"` (valid only with `provider: "anthropic"`).

## Fields worth knowing beyond the example

- **`id`**: optional. If you set it, start with `custom:`; `droid exec` and `--model` select the model by this ID. Duplicate IDs select the earlier entry.
- **`maxOutputTokens`** and **`maxContextLimit`**: Droid compacts the conversation to fit `maxContextLimit`. Compaction still starts at your compaction token limit (250,000 by default), so raising `maxContextLimit` does not delay compaction. If your provider's window counts output tokens, set `maxContextLimit` to the window minus `maxOutputTokens`. If you omit it and Droid doesn't know the model's window, it assumes 250,000 or your compaction limit, whichever is higher.
- **`noImageSupport`**: defaults to `true` for `generic-chat-completion-api` models, and `false` for `anthropic`, `openai` and `bedrock-converse`. If you want vision on a Chat Completions model, set it to `false` explicitly.
- **`extraHeaders` / `extraArgs`**: extra HTTP headers (for example an `Authorization` header on a keyless endpoint) or provider-specific body params like `temperature` / `top_p`.
- **`apiKeyHelper`**: shell command whose stdout is used as the key, refreshed on a TTL (default 5 minutes) and once after a 401. Honored in personal and org settings, stripped from project and folder settings so a cloned repo can't execute commands.
- **`reasoningEffort` / `enableThinking` / `thinkingMaxTokens`**: only meaningful where the model/provider supports it. The docs state that reasoning effort (`-r` / `--reasoning-effort`) does not apply to custom models in `droid exec`.

## droid exec and the `custom:` prefix

For headless runs, pass the ID that `droid exec --help` prints under **Custom Models**:

```bash
droid exec --model "custom:Sonnet-5.5-[Poixe]-0" "summarize this repo"
```

If you omit `id`, Droid derives it from `displayName` (or `model`), replaces whitespace with dashes, and appends an index. An unknown `custom:` ID can silently fall back to another model — usually the default — with only a warning, so copy the ID from `--help` instead of typing it from the display name.

## Traps to check when it doesn't work

- **One entry per model.** There is no model-discovery step in Droid; the `customModels` array is the whole `/model` picker. Vercel's AI Gateway integration guide for Droid puts it plainly: "Droid does no model discovery, so add one entry per gateway model you want available."
- **Model not in selector:** check JSON syntax, then confirm required fields (`model`, `provider`; `baseUrl` unless Bedrock). Settings changes are detected automatically via file watching.
- **"Invalid provider":** it must be exactly `anthropic`, `openai`, `generic-chat-completion-api` or `bedrock-converse`.
- **Legacy `config.json`:** on startup Droid copies models from `~/.factory/config.json` (snake_case fields like `custom_models`, `base_url`) into `settings.json` and ignores later edits to models it already copied. Make changes in `settings.json`.
- **Small models:** Factory's docs warn that models below 30 billion parameters have shown significantly lower performance on agentic coding tasks.
- **Org settings:** in org-managed settings a custom model cannot use a static `apiKey`; use `${VAR_NAME}`, `apiKeyHelper`, a keyless endpoint or Bedrock. Enterprise controls can also restrict custom models, base URLs and providers.
- **Prompt caching and cost:** Factory attempts prompt caching via the official APIs for `anthropic` / `openai` providers; for `generic-chat-completion-api` support varies by provider. Run `/cost` in the CLI to check cache hits and savings.

## What a Poixe key costs through Droid

Poixe bills official list price × 0.8 (pricing endpoint, December 20, 2026). On the Free plan your custom endpoint is billed by the provider, not by Factory credits:

| Model ID | Input / 1M | Output / 1M | 100K in + 10K out |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| deepseek-v4-flash | $0.24 | $0.96 | $0.034 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| gpt-6.2-sol | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

For comparison, Factory's individual plans are Free ($0, bring your own inference), Pro ($20/month), Plus ($100/month, about 5× Pro usage) and Max ($200/month, about 10× Pro usage); Teams is $60/month per team plus $40/month per individual. Paid tiers are for Factory-managed inference with rolling 5-hour, 7-day and 30-day rate limits, and Extra Usage is prepaid credit with a $10 minimum. If your goal is simply to run Droid on your own key, the Free tier is the one to configure.

## Sources

- [Factory docs — Custom Models (BYOK)](https://docs.factory.ai/model-independence/byok): custom models, fields, providers, apiKeyHelper, Anthropic bearer auth, Bedrock, prompt caching, troubleshooting (checked 2026-12-20)
- [Factory docs — Available Models](https://docs.factory.ai/models) and [Factory Router](https://docs.factory.ai/model-independence/factory-router): managed model multipliers and router BYOK (checked 2026-12-20)
- [Factory docs — Individual Plans](https://docs.factory.ai/pricing) and [factory.com/pricing](https://factory.com/pricing): Free/Pro/Plus/Max/Teams tiers, rate limits, Extra Usage (checked 2026-12-20)
- [Factory docs — Droid Exec overview](https://docs.factory.ai/droid-exec/overview): `custom:` IDs, `--model`, reasoning effort note (checked 2026-12-20)
- [Vercel — Factory Droid with AI Gateway](https://vercel.com/docs/ai-gateway/coding-agents/droid): "Droid does no model discovery" (checked 2026-12-20)
- [Poixe AI models](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing): 186 model IDs, ×0.8, $5 minimum (checked 2026-12-20); [free models](https://poixe.com/products/free) (~106 models)
- Related on this blog: [Amp model routing Custom URL](/blog/posts/en/amp-model-routing-custom-url/), [Poixe base URLs explained](/blog/posts/en/poixe-base-url-guide/), [Claude Code + Poixe setup](/blog/posts/en/using-one-api-key-for-claude-code-and-codex-cli/)
