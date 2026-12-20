---
title: "Raycast AI custom providers: add Poixe AI in providers.yaml (Pro only, 2026)"
pubDatetime: 2026-12-20T01:30:00Z
modDatetime: 2026-12-20T01:30:00Z
description: "Raycast AI Custom Providers connect any OpenAI-compatible endpoint through ~/.config/raycast/ai/providers.yaml. Pro-only, keys stay on your device, no Raycast AI credits used. Full providers.yaml for Poixe AI (186 models, 20% off list) plus the abilities flags and troubleshooting steps (checked 2026-12-20)."
tags: [raycast, custom-provider, openai-compatible, api-key, providers-yaml, tutorial]
draft: false
ogImage: "../../../assets/images/blog/raycast-custom-providers-cover.png"
---

![Raycast Quick AI with the model picker open, showing models from a custom provider](../../../assets/images/blog/raycast-custom-providers-cover.png)

*Raycast's own screenshot for Custom Providers: a custom provider's models sit in the same picker as Raycast AI models. Source: manual.raycast.com, 2026-12-20.*

Raycast AI ships two ways to bring outside models: **Bring Your Own Key** (paste an Anthropic, OpenAI, Google or OpenRouter key and keep using Raycast's own model list) and **Custom Providers** (describe any OpenAI-compatible endpoint yourself in a YAML file). Custom Providers is the one you need for an aggregator like Poixe AI, and there are three facts worth knowing before you start:

- It is **Pro-only**. The manual labels the page "Tier: Pro Exclusive", and the troubleshooting checklist ends with "Confirm your Raycast Pro subscription is active, since custom models are Pro-only."
- Requests go **from your device straight to the provider** — keys stay on your device, and the requests do not use Raycast AI credits.
- The config is a file on disk, not a UI form: `~/.config/raycast/ai/providers.yaml` on both macOS and Windows. It is not synced by Cloud Sync.

Poixe AI is a useful test target: OpenAI Chat Completions at `https://api.poixe.com/v1`, 186 model IDs on `/v1/models` (December 20, 2026), official list price × 0.8, $5 minimum top-up.

## Step by step

1. Open **Settings → AI → Models & Providers** and scroll to **Custom Providers**.
2. Click **Reveal Providers Config**. Raycast opens the config folder and writes `providers.template.yaml`, an annotated copy of the current schema.
3. Copy it to `providers.yaml` in the same folder and edit.
4. Save. Raycast watches the file; providers and model counts appear without a restart.

If the file does not parse, an **Invalid providers.yaml** badge shows up next to Providers Config — hover it for the exact error, and your previously loaded models keep working.

![Raycast settings: Custom Providers section with Add API Key buttons](../../../assets/images/blog/raycast-custom-providers-2.png)

*The Custom Providers section: Reveal Providers Config, the provider list, and Add API Key. Source: manual.raycast.com, 2026-12-20.*

## A providers.yaml for Poixe AI

```yaml
providers:
  - id: poixe
    name: Poixe AI
    base_url: https://api.poixe.com/v1
    api_keys:
      poixe: YOUR_POIXE_API_KEY
    models:
      - id: claude-sonnet-5-5
        name: Claude Sonnet 5.5
        provider: poixe
        description: Balanced Claude model
        abilities:
          temperature:
            supported: true
          system_message:
            supported: true
          tools:
            supported: true
      - id: claude-haiku-5-5
        name: Claude Haiku 5.5
        provider: poixe
        description: Fast and cheap
        abilities:
          temperature:
            supported: true
          system_message:
            supported: true
          tools:
            supported: true
      - id: gpt-6.3-astra
        name: GPT-6.3 Astra
        provider: poixe
        description: Frontier OpenAI model
        abilities:
          temperature:
            supported: true
          system_message:
            supported: true
          tools:
            supported: true
      - id: gemini-3.8-flash
        name: Gemini 3.8 Flash
        provider: poixe
        description: Low-cost Gemini
        abilities:
          temperature:
            supported: true
          system_message:
            supported: true
          tools:
            supported: true
      - id: kimi-k3
        name: Kimi K3
        provider: poixe
        description: Moonshot model
        abilities:
          temperature:
            supported: true
          system_message:
            supported: true
          tools:
            supported: true
```

Four things about that file:

- `base_url` is the OpenAI-compatible endpoint **without** `/chat/completions`, so `https://api.poixe.com/v1` is right.
- `id` under each model must match the provider's model ID exactly — Poixe uses hyphenated IDs (`claude-sonnet-5-5`, not `claude-sonnet-5.5`).
- `provider: poixe` selects the key alias from `api_keys`. With one key you can leave it out; with several aliases it decides which key each model uses.
- `context` is optional. The manual's examples set it from the provider's docs; if you skip it, the schema still accepts the entry.

## Abilities: the part that breaks requests

Every ability is optional and takes `supported: true` or `supported: false`. When you omit the block entirely, Raycast assumes **system messages and temperature are supported, and tool use and vision are not**. Declaring an ability the model lacks is the most common cause of failed requests, so declare only what the model actually does.

| Ability | What it switches on |
|---|---|
| `temperature` | sending a temperature value |
| `vision` | image attachments in prompts |
| `system_message` | sending a system message |
| `tools` | tool use, required for AI Extensions and the `tools` block |
| `reasoning_effort` | reasoning effort control for reasoning models |

## Keys: file or Settings

You can leave an alias' value empty (`poixe:` with nothing after it) and add the key in **Settings → Add API Key**. Raycast keeps it in encrypted storage on the device, never writes it to the file, and does not sync it. A key written in `providers.yaml` wins over one added in Settings for the same alias. Choose one place and stick to it.

## Tools are opt-in and separate

Custom models get no tools unless your `providers.yaml` has a top-level `tools` block, and each model also needs `abilities.tools.supported: true`. The block applies to every model in the file — there are no per-provider overrides.

```yaml
tools:
  web_search: raycast
  read_page: raycast
```

- `raycast` tools (`web_search`, `read_page`, `search_images`, `chart`) run on Raycast's servers and require Raycast Pro.
- Vendor tools (`tavily`, `exa`, `firecrawl`, `brave`, `perplexity`, `jina`) are called from your device with your own key, and a failure never falls back to another provider.
- Image generation is not available for custom provider models at all.

## What you give up and what you keep

Custom models show up under the provider's name in the model picker across Quick AI, AI Chat and AI Commands. Raycast has no benchmark data for them, so they show no speed or intelligence scores. Custom requests do not consume Raycast AI credits; the limits are whatever the provider sets for your key. Enterprise organisations can also push a managed configuration, which replaces your local `providers.yaml` including its `tools` block — if Settings says "Managed by your organization", the local file is not being read.

## Troubleshooting

| Symptom | Check |
|---|---|
| Models don't appear after saving | `Invalid providers.yaml` badge; file named exactly `providers.yaml` (not the template); every provider needs at least one model with both `id` and `name`; Pro subscription active; not managed by an organization |
| Chat says the provider needs an API key | Add it with Add API Key, then click Resume in the chat |
| Requests fail on one model | Test the same `base_url` and model ID with `curl`; if that works, the `abilities` block is the usual culprit |
| A tool doesn't run | `abilities.tools.supported: true` plus a top-level `tools` entry; read the log line `Local providers.yaml has invalid tools entries` |

## What it costs

Poixe's published rates are official list × 0.8 (pricing endpoint, December 20, 2026):

| Model ID | Input / 1M | Output / 1M | 100K in + 10K out |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

Add Raycast Pro on top if you do not already have it, and remember the split: your Poixe key pays for model tokens, Raycast Pro pays for the app and any `raycast`-run tools.

## Sources

- [Raycast Manual — Custom Providers](https://manual.raycast.com/ai/custom-providers): Pro Exclusive tier, config path, provider and model fields, abilities, API key storage, tools, custom gateway, FAQ, troubleshooting (checked 2026-12-20)
- [Raycast Manual — Custom Provider Configuration (Enterprise)](https://manual.raycast.com/enterprise/custom-provider) (managed config replaces the local file; checked 2026-12-20)
- [Raycast Manual — Bring Your Own Key](https://manual.raycast.com/ai/bring-your-own-key) (when BYOK is the better fit; checked 2026-12-20)
- [Poixe AI models](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing): 186 model IDs, ×0.8, $5 minimum (checked 2026-12-20); [free models](https://poixe.com/products/free) (~106 models)
- Related on this blog: [Poixe base URLs explained](/blog/posts/en/poixe-base-url-guide/), [Amp model routing with a Custom URL connection](/blog/posts/en/amp-model-routing-custom-url/), [OpenRouter alternatives 2026](/blog/posts/en/openrouter-alternatives-2026/)
