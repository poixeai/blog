---
title: "Zed OpenAI-compatible provider: base URL, API key and models (2026)"
pubDatetime: 2026-12-18T13:10:00Z
modDatetime: 2026-12-18T13:10:00Z
description: "Zed's OpenAI-compatible provider takes four fields: provider name, API URL, model ID and context window. The settings.json block, where the key goes, and the defaults that break vision or reasoning models."
tags: [zed, openai-compatible, api-gateway, setup]
draft: false
ogImage: "../../../assets/images/blog/zed-openai-compatible-provider-cover.png"
---

![Zed's Use API Access documentation page](../../../assets/images/blog/zed-openai-compatible-provider-cover.png)

*Zed's "Use API Access" page lists both OpenAI-compatible and Anthropic-compatible endpoints as first-class providers. Source: zed.dev/docs/ai/use-api-access, captured 2026-12-18.*

Zed's Agent Panel works with Zed's own hosted models, but the **LLM Providers** page also accepts any OpenAI-compatible endpoint. If you buy tokens from a relay instead of a subscription, the whole integration is four fields and one environment variable. Here is the exact setup with Poixe AI, whose OpenAI-compatible endpoint lives at `https://api.poixe.com/v1`, plus the defaults that quietly break vision and reasoning models.

## What "API access" covers in Zed

Zed's docs list the features that use a configured model provider: the **Zed Agent**, **Inline Assistant**, Git commit generation and thread summaries. External Agents and Terminal Threads (Claude Code, Codex CLI and similar) are separate — they read their own config, not Zed's. So this setup is for Zed's built-in agent, not for driving a CLI from the terminal panel.

## Step 1: add the provider in Agent Settings

1. Run `agent: open settings` from the command palette (it jumps straight to **Settings → AI**).
2. Open **LLM Providers → Add Provider** and fill in provider name, API URL, model ID and context window.
3. Enter the API key on the same page. Zed stores it in the system keychain, not in `settings.json`.

## Step 2: or paste the settings.json block

`zed: open settings file` opens `~/.config/zed/settings.json`. The equivalent JSON for a Poixe provider:

```json
{
  "language_models": {
    "openai_compatible": {
      "poixe": {
        "api_url": "https://api.poixe.com/v1",
        "available_models": [
          {
            "name": "gpt-6.3-astra",
            "display_name": "GPT-6.3 Astra",
            "max_tokens": 1050000
          }
        ]
      }
    }
  }
}
```

`max_tokens` is the model's **context window**, not an output cap: OpenAI lists 1,050,000 tokens for `gpt-6.3-astra` (128,000 max output). Model IDs have to match what `/v1/models` returns — for example `claude-sonnet-5-5`, `gpt-6.3-astra`, `deepseek-v4-flash`. Each key under `openai_compatible` becomes its own provider in the model picker, so you can add `gpt-6.2-sol` or a second gateway as another entry.

### Where the API key goes

The docs are explicit: **do not put API keys in `settings.json`**. Use the provider settings UI (keychain) or the generated environment variable — the provider ID in upper snake case plus `_API_KEY`. Provider ID `poixe` reads `POIXE_API_KEY`:

```bash
export POIXE_API_KEY=sk-...
```

A non-empty env var takes precedence over the keychain value, and if you want to stop using it you have to unset the variable and restart Zed. In SSH or dev-container projects Zed reads keys from the local keychain and the local process environment.

## The seven capability defaults worth checking

OpenAI-compatible models inherit these flags unless you set them:

| Capability | Default | Set it when |
|---|---|---|
| `tools` | `true` | leave on — the agent needs it |
| `images` | `false` | `true` for vision models; GPT-6.3 Astra accepts text and image input |
| `parallel_tool_calls` | `false` | `true` if the endpoint handles parallel calls |
| `prompt_cache_key` | `false` | Poixe does its own cache-affinity routing, so you can leave this off |
| `chat_completions` | `true` | `false` for models that only work on the Responses API — Zed switches endpoints |
| `interleaved_reasoning` | `false` | `true` if the endpoint expects prior thinking back in `reasoning_content` |
| `max_tokens_parameter` | `false` | `true` if the endpoint wants `max_tokens` instead of `max_completion_tokens` |

For reasoning models, add `"reasoning_effort"` — valid values are `none`, `minimal`, `low`, `medium`, `high`, `xhigh` and `max`. GPT-6.3 Astra takes `low` through `max`.

![Zed docs OpenAI-Compatible Endpoints section with the settings.json example](../../../assets/images/blog/zed-openai-compatible-provider-2.png)

*The OpenAI-compatible section of Zed's docs: `api_url`, `available_models`, and the capability list that follows the JSON example. Source: zed.dev/docs/ai/use-api-access, captured 2026-12-18.*

## Claude models: the Anthropic-compatible route

Claude models on Poixe speak Anthropic Messages, so they belong under `anthropic_compatible` — and that base URL carries **no `/v1`**:

```json
{
  "language_models": {
    "anthropic_compatible": {
      "poixe-claude": {
        "api_url": "https://api.poixe.com",
        "available_models": [
          {
            "name": "claude-sonnet-5-5",
            "display_name": "Claude Sonnet 5.5",
            "max_tokens": 1000000,
            "max_output_tokens": 128000,
            "capabilities": { "tools": true, "images": true, "prompt_caching": true }
          }
        ]
      }
    }
  }
}
```

The provider name becomes the variable name (`poixe-claude` → `POIXE_CLAUDE_API_KEY`). `prompt_caching` sends explicit `cache_control` breakpoints; Anthropic prices cache reads at a tenth of input, and Poixe's docs describe cache-affinity routing that pins a user and model to the same upstream channel for 5 minutes or 100 requests. Zed-managed headers such as `X-Api-Key` and `Anthropic-Version` cannot be overridden.

## What it costs, and the 120-second catch

Paid calls on Poixe are billed at official list price × 0.8 (20% off), with a $5 minimum top-up. Prices per million tokens, checked 2026-12-18:

| Model | Official in / out | Poixe 8折 in / out |
|---|---|---|
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `claude-sonnet-5-5` | $2 / $10 | $1.60 / $8.00 |
| `claude-opus-5-5` | $4 / $20 | $3.20 / $16.00 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |

Long-context requests cost more: above 272,000 input tokens `gpt-6.3-astra` moves to $16 / $60 official, and `claude-haiku-5-5` has a >100k-token tier. The model list showed 185 models on 2026-12-18, 106 of them free.

One networking detail matters for agent loops: the primary `api.poixe.com` endpoint sits behind Cloudflare with a **hard 120-second timeout**. If Zed's turns regularly run past two minutes, point `api_url` at a secondary endpoint instead — `https://api-eu-central-1-dc8.poixe.com` or `https://api-eu-central-1-dc15.poixe.com` (still add `/v1` for OpenAI-compatible), bare metal with roughly 600 seconds and no CDN in front.

## Troubleshooting

- **401 after setup** — the env var name doesn't match the provider ID. `poixe` reads `POIXE_API_KEY`, `poixe-claude` reads `POIXE_CLAUDE_API_KEY`.
- **Model missing from the picker** — `name` must be the exact ID from `/v1/models`, not the display name. Restart Zed after editing `settings.json`.
- **Agent compacts too early or answers cut off** — the context window in `max_tokens` is probably too low. Zed auto-compacts at 90% of it by default (`agent.auto_compact.threshold`).
- **Image attachments rejected** — `images` defaults to `false`.
- **"Responses endpoint" errors** — set `capabilities.chat_completions` to `false` for a model that only speaks Responses.

## TL;DR

- Zed → **LLM Providers → Add Provider**, or `language_models.openai_compatible` in `settings.json`: `api_url`, model `name`, `max_tokens` (context window).
- OpenAI-compatible base URL: `https://api.poixe.com/v1`. Anthropic-compatible: `https://api.poixe.com`, no `/v1`.
- Keys live in the keychain or `POIXE_API_KEY`; never in `settings.json`.
- Flip `images: true` for vision, `chat_completions: false` for Responses-only models, add `reasoning_effort` for reasoning models.
- Paid tokens: official price × 0.8, $5 minimum; 185 models, 106 free (2026-12-18). Watch the 120-second timeout on the primary endpoint.

## Sources

- Zed docs, Use API Access (OpenAI-compatible and Anthropic-compatible endpoints, capability defaults, env var naming, custom headers): https://zed.dev/docs/ai/use-api-access
- Zed docs, Agent Settings (`agent: open settings`, `zed: open settings file`, auto-compaction): https://zed.dev/docs/ai/agent-settings
- Zed docs, LLM Providers model-access paths: https://zed.dev/docs/ai/llm-providers
- Poixe AI docs, base URLs and the 120-second timeout: https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI docs, prompt caching and cache-affinity routing: https://docs.poixe.com/en/api-reference/introduction/prompt-caching
- Poixe AI pricing data (list prices and the 0.8 multiplier, checked 2026-12-18): https://poixe.com/pricing
- Poixe AI model list (185 models on 2026-12-18): https://api.poixe.com/v1/models
- Poixe AI free models: https://poixe.com/products/free
- OpenAI, GPT-6.3 Astra model page (1,050,000 context, 128,000 max output, pricing): https://developers.openai.com/api/docs/models/gpt-6.3-astra
- Anthropic, models overview (Claude Sonnet 5.5: 1M context, 128K output): https://platform.claude.com/docs/en/about-claude/models/overview
