---
title: "Step Code custom model provider: point StepFun's coding agent at Poixe or any OpenAI-compatible API"
pubDatetime: 2026-12-29T05:22:00Z
modDatetime: 2026-12-29T05:22:00Z
description: "StepFun launched Step Code Desktop on December 28, 2026: a macOS/Windows workspace plus a CLI that shares ~/.stepcode with it. It takes Step Plan quota, an Open Platform key, or a custom provider in models.json over four protocols (OpenAI Chat Completions, OpenAI Responses, Anthropic Messages, Google Generative AI). Here is the exact config to run it on Poixe's 188 models at 8 折, the model fields that default wrong, and the gotchas before you point it at a relay."
tags: [stepfun, step-code, api-gateway, coding-agent, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/step-code-custom-model-provider-cover.png"
---

![Step Code desktop app, new task screen](../../../assets/images/blog/step-code-custom-model-provider-cover.png)

*The Step Code desktop app's new-task screen, from StepFun's product page.*

StepFun announced **Step Code Desktop** on December 28, 2026 (14:52 UTC on X, about 22:52 Beijing time). It is not a new model — it is an agent harness: a macOS/Windows desktop workspace plus a `step` CLI that handles long-running tasks, fans file edits out to sub-agents, connects to remote machines over SSH and publishes static sites with one command. The interesting part for anyone already paying for API access is that it accepts **custom model providers**, which means you can run it on a relay instead of StepFun's own billing.

## What ships, and what it costs to try

- **Desktop app**: macOS (Apple Silicon and Intel) and Windows 10+ (x64, NSIS installer), version 0.3.1 released 2026-12-28. The launch post also promised free credits on the day of launch, "no subscription required", one claim per account, limited daily availability.
- **CLI**: `curl -fsSL https://static-openapi.stepfun.com/stepcode/install.sh | bash` on macOS/Linux, or `irm https://static-openapi.stepfun.com/stepcode/install.ps1 | iex` on Windows (beta). Docs were verified against CLI 0.1.9, where the default provider is `step` and the default model is `step-5`.
- Both share `~/.stepcode/config.toml`, `models.json`, sessions and notification settings.
- Three billing paths: Step Plan subscription quota, a pay-as-you-go Open Platform API key, or a custom provider. Switching models bills subsequent requests to the newly selected provider.

## Add Poixe in the desktop app

Settings → Models → **Add provider**, then:

| Field | Value |
|---|---|
| Provider ID | `poixe` (lowercase, unique, names the provider in requests) |
| Display name | `Poixe AI` |
| API address | `https://api.poixe.com/v1` |
| API protocol | `OpenAI Chat Completions` |
| API key | your Poixe token |

Then click **Fetch available models**, pick the models you want, and expand each entry to set **Context window**, **Max output**, **Compaction threshold** and **Input types**. Click **Test connection** before starting a session. New conversations pick up provider and URL changes; an open conversation may keep the old one.

The desktop app's Models page and the CLI read the same file — **Open config file** in the desktop's top-right corner drops you into `~/.stepcode/models.json`.

![Step Code Settings > Models custom provider panel, from StepFun's documentation](../../../assets/images/blog/step-code-custom-model-provider-2.png)

*StepFun's own docs screenshot of the custom provider panel: Provider ID, API address, protocol, key, then the model catalog.*

## The CLI equivalent: ~/.stepcode/models.json

Edit the file, then reopen `/model` in the CLI to reload it:

```json
{
  "providers": {
    "poixe": {
      "baseUrl": "https://api.poixe.com/v1",
      "api": "openai-completions",
      "apiKey": "sk-...",
      "models": [
        { "id": "gpt-6-luna", "name": "GPT-6 Luna" },
        { "id": "claude-sonnet-5-6", "name": "Claude Sonnet 5.6" },
        { "id": "deepseek-v4-flash", "name": "DeepSeek V4 Flash" }
      ]
    }
  }
}
```

Provider fields the docs call out: `baseUrl` (include `/v1` for OpenAI-compatible endpoints; use the `/v1beta` root for `google-generative-ai`), `api`, `apiKey`, `headers`, `models`, `modelOverrides`, `compat`, and `cacheRetention` (`none` / `short` / `long`). Model fields are `id` (required), `name`, `reasoning`, `contextWindow`, `maxTokens`, `cost`, `thinkingLevelMap` and `samplingParams`.

**Two defaults that are wrong for most relays:** `contextWindow` defaults to **128,000** and `maxTokens` to **16,384**. If you route a long-context model through a relay and leave them alone, Step Code will compact and cap well before the model's real limits. Set them per model.

## Four protocols, and which one to pick

The desktop app and `models.json` accept `openai-completions`, `openai-responses`, `anthropic-messages` and `google-generative-ai`.

- **OpenAI Chat Completions** is the default for new providers and the safest choice for a relay: one `baseUrl` of `https://api.poixe.com/v1`, and every Poixe model speaks it.
- **Anthropic Messages** works if you prefer the Claude wire format. On Poixe the Anthropic-compatible base is `https://api.poixe.com` (no `/v1` appended) — the same address Claude Code uses for `ANTHROPIC_BASE_URL`.
- **OpenAI Responses** is the one to test before trusting. On Poixe, Responses only accepts a whitelist: bare model IDs are mostly limited to OpenAI-family models, while `deepseek/deepseek-v4-flash`-style `provider/model` prefixes unlock a few vendors. If Step Code throws a 400 on a model that works under Chat Completions, switch the provider's protocol back.
- **Google Generative AI** is for Gemini-native endpoints (`/v1beta` root), not for the OpenAI-compatible one.

Local backends (Ollama, vLLM, SGLang) often need `compat` flags such as `supportsDeveloperRole = false` and `supportsReasoningEffort = false`; relays that mimic the OpenAI API generally do not.

## Costs on a relay

Poixe's `/v1/models` listed 188 IDs on 2026-12-29, priced at official list × 0.8 (8 折) with a $5 minimum top-up. At that rate the models people actually use for coding agents land here:

| Model on Poixe | List (in/out per 1M) | 8 折 you pay |
|---|---|---|
| `gpt-6-luna` | $0.10 / $0.50 | **$0.08 / $0.40** |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `claude-sonnet-5-6` | $2.00 / $10.00 | **$1.60 / $8.00** |

Free models are included the same way — Poixe's site advertises roughly 106 free models out of the catalogue, and a custom provider sees them alongside the paid ones, so you can run a cheap model for exploration and switch to a stronger one for the diff.

## Gotchas before you point it at a relay

- **Web search changes provider.** With custom models, Step Code "uses a free search service automatically" instead of StepFun's search. You can pin it in `~/.stepcode/config.toml` under `[search] provider = "auto" | "step" | "exa" | "firecrawl" | "parallel" | "tavily" | "tinyfish" | "off"`.
- **Permissions are not a sandbox.** New interactive sessions default to "Approve for Me": routine commands run, dangerous or unanalyzable ones still ask. `/permissions` → Ask gives you per-action approval. The docs say plainly that permission modes are not an OS sandbox — run it in trusted directories.
- **Headless CLI auth differs.** In SSH, server or container terminals use `step login --no-browser`. For API keys, env vars are per-provider (`STEP_API_KEY`, `OPENAI_API_KEY`, `ANTHROPIC_API_KEY`, `DEEPSEEK_API_KEY`, `OPENROUTER_API_KEY`, `KIMI_API_KEY`, …) and `--provider` selects one: `step --provider poixe --model claude-sonnet-5-6`.
- **Keys land on disk.** Credentials saved through Step sign-in live in `~/.stepcode/auth.json`; the custom provider key sits in `models.json`. Neither belongs in a git repo.
- **Remote servers install a background service.** First SSH connection registers a user-level service on the remote host (`systemd`, `launchd` or Task Scheduler), so the second connection does not reinstall it. Disconnecting closes the tunnel but the remote process keeps running.

## So what

Step Code Desktop is a full agent workspace with an escape hatch: if you already have a Poixe key, `models.json` (or Settings → Models) connects it over `openai-completions` in about a minute, and 8 折 pricing on `gpt-6-luna` or `claude-sonnet-5-6` makes long-running sessions affordable to leave on. Set `contextWindow` and `maxTokens` by hand, keep the protocol on Chat Completions unless you have tested Responses, and check the permission preset before letting it run commands.

## Sources

- [StepFun on X, 2026-12-28: Introducing Step Code Desktop (launch promo terms)](https://x.com/StepFun_ai/status/2137562420566806965)
- [Step Code — product page, downloads and CLI install command](https://platform.stepfun.ai/step-code)
- [Step Code overview — desktop vs CLI capabilities](https://platform.stepfun.ai/docs/en/step-code/overview)
- [Authentication and models — connection methods, protocols, models.json fields](https://platform.stepfun.ai/docs/en/step-code/configuration/models)
- [Models (desktop) — Add provider steps and protocol table](https://platform.stepfun.ai/docs/en/step-code/desktop/models)
- [The step command — --provider, --model, -p, --list-models](https://platform.stepfun.ai/docs/en/step-code/reference/cli)
- [Release notes — v0.3.1, 2026-12-28](https://platform.stepfun.ai/docs/en/step-code/release-notes)
- [Remote servers — SSH setup and background service](https://platform.stepfun.ai/docs/en/step-code/desktop/remote-servers)
- [Poixe AI pricing](https://poixe.com/pricing) · `/v1/models` (188 IDs) and `price_v2` checked 2026-12-29
