---
title: "Continue.dev custom API: config.yaml, apiBase and one key for 186 models (2026)"
pubDatetime: 2026-12-17T05:00:00Z
modDatetime: 2026-12-17T05:00:00Z
description: "Continue's config.yaml takes three fields for any OpenAI-compatible gateway: provider: openai, apiBase and apiKey. The exact YAML for a relay, model IDs with prices, and the three errors people hit."
tags: [continue-dev, coding-agents, api-gateway, setup]
draft: false
ogImage: "../../../assets/images/blog/continue-dev-config-cover.png"
---

![GitHub repository card for continuedev/continue](../../../assets/images/blog/continue-dev-config-cover.png)

*Image: the continuedev/continue repository card on GitHub (captured 2026-12-17), describing the project as an open-source coding agent.*

Continue is the open-source coding agent that lives inside VS Code and JetBrains: 37k stars on GitHub, and a configuration model that is slightly different from Cline, Roo or Aider — instead of a settings pane with text fields, you write a `config.yaml` file. That sounds like more work than it is. For any OpenAI-compatible gateway, it comes down to **three keys on one model entry**: `provider: openai`, `apiBase`, and `apiKey`.

This is how to point Continue at Poixe AI (186 models, one key, 8.0 折 on official list price), which model IDs to put in the file, and what the usual errors mean.

## What you need before you edit anything

| Item | Value for Poixe AI |
|---|---|
| API key | from `poixe.com/token` |
| API base (OpenAI-compatible) | `https://api.poixe.com/v1` |
| Model ID | copy from `GET https://api.poixe.com/v1/models` |
| Minimum top-up | $5 |
| Billing | 8.0 折 — 80% of the official USD list price |

The `/v1` matters. Continue's OpenAI provider appends `/chat/completions` to whatever you put in `apiBase`, so `https://api.poixe.com/v1` resolves to `https://api.poixe.com/v1/chat/completions`. Add `/v1` twice and you get a 404.

## The config.yaml, line by line

Continue's docs show the minimal OpenAI-compatible block as `provider: openai` plus `apiBase`. A working relay setup with a chat model looks like this:

```yaml
name: Poixe Relay
version: 0.0.1
schema: v1

models:
  - name: Claude Sonnet 5.5 (Poixe)
    provider: openai
    model: claude-sonnet-5-5
    apiBase: https://api.poixe.com/v1
    apiKey: YOUR_POIXE_API_KEY
    roles:
      - chat
      - edit
      - apply
    capabilities:
      - tool_use

  - name: GPT-6.3 Astra
    provider: openai
    model: gpt-6.3-astra
    apiBase: https://api.poixe.com/v1
    apiKey: YOUR_POIXE_API_KEY
    roles:
      - chat
```

Two fields do the heavy lifting:

- **`roles`** decides which Continue features may use the model. `chat` is the panel; `edit` and `apply` cover inline edits and applying a diff. Leave `autocomplete` out unless the model you picked is fast and cheap — autocomplete fires on nearly every keystroke.
- **`capabilities`** overrides Continue's auto-detection. Tool calling is what **Agent mode** needs, and Continue's config reference lists `tool_use` (and `image_input`) as capability values. If Agent mode quietly refuses tools on a custom model, this is the line that's missing.

Continue distinguishes `config.yaml` from the older `config.json`; the YAML format is what current docs use, and there is a migration guide for converting an old JSON config. The file lives in the Continue folder of your home directory (`~/.continue/config.yaml` on macOS/Linux, `%USERPROFILE%\.continue\config.yaml` on Windows). After saving, click **Reload config** in the config selector above the chat input, or restart the extension.

## Model IDs worth putting in the file

Prices are per 1M tokens, input / output, from the Poixe AI price table on 2026-12-16; every row already includes the 8.0 折 discount:

| Model ID | Poixe in / out | Use it for |
|---|---|---|
| `claude-sonnet-5-5` | $1.60 / $8.00 | chat + edit, careful multi-file changes |
| `gpt-6.3-astra` | $6.40 / $32.00 | hard refactors and long agent runs |
| `gemini-4-neon` | $2.40 / $12.00 | cheap plan / act loops with big context |
| `deepseek-v4-flash` | $0.3582 / $1.0746 | shortest bill per token in the December table |

Type the ID exactly as the model list returns it. `claude-sonnet-5-5` and `claude-sonnet-5` are different models at different prices. A typo returns a 404 from the gateway, not a hint from Continue.

## Three things that "don't work" and why

**1. Everything returns 404.** Check `apiBase` for a doubled path (`/v1/v1`) or a missing `/v1`. Also check the model ID — Continue sends whatever string you typed, with no list of valid IDs.

**2. The key is rejected with 401/403.** The `apiKey` field takes the raw token: no `Bearer` prefix, no surrounding quotes. If the same key works in curl but not here, that prefix is the usual culprit.

**3. Requests fail with an "organization must be verified" error on GPT models.** Continue's docs note that it defaults to OpenAI's `/responses` endpoint for o-series and gpt-5-class models. If a gateway or account trips a verification error there, force the Chat Completions path on that model entry:

```yaml
    useResponsesApi: false
```

On Poixe AI both paths work — the platform speaks Chat Completions, Responses and Anthropic Messages — but `useResponsesApi: false` is the quickest way to isolate whether a failure belongs to the client or the model.

One more for long agent sessions: requests that run past **120 seconds** through the primary endpoint `https://api.poixe.com` are cut by the CDN. Continue will just report a failed request. For long refactors, switch `apiBase` to the direct endpoint `https://api-eu-central-1-dc8.poixe.com/v1`, which is not behind the CDN and allows roughly 600 seconds.

## Test for free before you top up

Poixe AI lists 186 models, and the platform says 106 of them can be called free, with a `:free` suffix on the model ID. The quotas are tight — 4,000 input tokens per request and a handful of requests per day on the big-cup set — so free models are for confirming that Continue loads your config, authenticates and streams a reply. Once an Agent-mode edit touches a real repository, you want a paid model on the same key.

If you also run Claude Code or Codex CLI, the same token works there: Claude Code takes `ANTHROPIC_BASE_URL=https://api.poixe.com` (no `/v1`), Codex CLI takes `https://api.poixe.com/v1` in its Responses config. The [Cline OpenAI-compatible guide](https://poixeai.github.io/blog/posts/en/cline-openai-compatible/) and the [OpenCode custom provider walkthrough](https://poixeai.github.io/blog/posts/en/opencode-custom-provider-poixe/) follow the same three-field pattern.

## Sources

- Continue docs, OpenAI provider (OpenAI-compatible `apiBase`, `useResponsesApi`, `useLegacyCompletionsEndpoint`): https://docs.continue.dev/customize/model-providers/top-level/openai
- Continue docs, Models and model roles: https://docs.continue.dev/customize/models
- Continue docs, config.yaml reference (`apiBase`, `roles`, `capabilities`): https://docs.continue.dev/reference
- continuedev/continue on GitHub: https://github.com/continuedev/continue
- Poixe AI model list (186 models, checked 2026-12-17): https://api.poixe.com/v1/models
- Poixe AI pricing: https://poixe.com/pricing
- Poixe AI Base URL docs (primary, direct and backup endpoints; 120s CDN timeout): https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI free tier: https://poixe.com/products/free
