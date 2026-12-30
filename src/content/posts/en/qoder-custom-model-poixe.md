---
title: "Qoder custom model setup: OpenAI Compatible and Anthropic Compatible endpoints on Poixe AI (December 2026)"
pubDatetime: 2026-12-30T20:20:00Z
modDatetime: 2026-12-30T20:20:00Z
description: "Qoder's custom model panel takes an OpenAI Compatible endpoint (Chat Completions or Responses) or an Anthropic Compatible one, and the Free plan includes BYOK. Here are the exact Base URLs for Poixe AI, the model IDs for Claude, GPT, Gemini, DeepSeek, Kimi and Qwen, the 8.0折 prices, the CLI wizard steps, and five limits the docs bury."
tags: [qoder, api-gateway, custom-model, api-key, coding-agent]
draft: false
ogImage: "../../../assets/images/blog/qoder-custom-model-poixe-cover.png"
---

![Qoder pricing page, captured 31 December 2026: the Free plan card lists Bring Your Own API Key (BYOK)](../../../assets/images/blog/qoder-custom-model-poixe-cover.png)

*Qoder's pricing page, captured 31 December 2026: the Free ($0) card lists "Bring Your Own API Key (BYOK)", so custom endpoints are not a paid-plan feature. Source: qoder.com/pricing.*

**Qoder** is Alibaba's agentic coding product — a desktop IDE, a CLI, a JetBrains plugin and more. It ships with preset providers (Alibaba Cloud Model Studio, DeepSeek, Z.ai, Kimi, MiniMax, Xiaomi MiMo, OpenAI, Google, OpenRouter) and, since the BYOK rollout, two **custom** provider types: **OpenAI Compatible** and **Anthropic Compatible**. That is exactly what a relay like Poixe AI exposes, so one key can cover Claude, GPT, Gemini, DeepSeek, Kimi and Qwen inside Qoder.

Two things make this worth setting up: Qoder's preset list does **not** include Anthropic — Claude only arrives through the Anthropic Compatible custom entry — and BYOK usage is billed by your provider, not against Qoder Credits. This is the configuration sheet, checked against Qoder's docs on **31 December 2026**.

## What Qoder accepts, and what to type in each field

Qoder's custom model page (docs.qoder.com/qoder/custom-models) lists two custom providers. After picking OpenAI Compatible you also choose **Chat Completions API** or **Responses API**. The Base URL goes in one field, so the protocol has to match the URL you paste.

| Qoder choice | Protocol | Poixe AI Base URL | Use it for |
| :--- | :--- | :--- | :--- |
| OpenAI Compatible → **Chat Completions API** | `/v1/chat/completions` | `https://api.poixe.com/v1` | GPT, Gemini, DeepSeek, Kimi, Qwen, Grok — start here |
| OpenAI Compatible → Responses API | `/v1/responses` | `https://api.poixe.com/v1` | only the models on Poixe's Responses allowlist (see caveats) |
| Anthropic Compatible | `/v1/messages` | `https://api.poixe.com` | Claude (Sonnet 5.6, Opus 5.6, Haiku 5.5) |

Poixe documents its Anthropic endpoint as `POST https://api.poixe.com/v1/messages`; clients that append `/v1/messages` to the base take `https://api.poixe.com`. Qoder's docs only say "enter the exact Base URL supplied by the model service" and show `https://api.example.com/v1` as an example format. If **Validate** returns a 404 on the Anthropic entry, change the Base URL to `https://api.poixe.com/v1` and validate again; Qoder validates every model ID before saving, so the error tells you which half is wrong.

![Qoder docs: Custom models page, captured 31 December 2026 — preset providers and the two custom providers, OpenAI Compatible and Anthropic Compatible](../../../assets/images/blog/qoder-custom-model-poixe-2.png)

*Qoder's Custom models documentation, captured 31 December 2026: Anthropic is not in the preset list, so Claude needs the Anthropic Compatible entry. Source: docs.qoder.com.*

## Desktop: seven steps

1. Open Qoder **Settings → Models**, click **Add model**.
2. Pick a provider — under **Custom**, choose **OpenAI Compatible** (then Chat Completions API) or **Anthropic Compatible**.
3. Paste the Base URL from the table above and your Poixe API key (starts with the format from your poixe.com dashboard; no `Bearer` prefix).
4. Add at least one **Model ID**; use **Add Model ID** to add more on the same endpoint (for example `gpt-6.1-terra` and `gpt-6-luna`).
5. Fill the capability fields: **Display name**, **Context window** (pick supported values and a default), **Vision** if the model takes images, **Thinking** plus its reasoning-effort levels if it reasons, and **Maximum output tokens**.
6. Click **Validate and add model**. Qoder checks each ID; a model-specific error means the ID or your access to it, an endpoint error means Base URL, key or protocol.
7. Select the model in the chat picker. Helper requests such as conversation-title generation also use the model you picked.

## CLI: the wizard in `/model`

Qoder CLI has the same BYOK path, and the Qoder forum announced that from **v1.1.50** (12 September 2026) custom models are open to **all personal-tier users, free and paid**, in both Global and CN builds. From the CLI docs (docs.qoder.com/cli/custom-models):

1. Type `/model`, switch to the **Custom** tab with Tab or the arrow keys.
2. Choose `Add custom model...`, press Enter.
3. The wizard asks for protocol (OpenAI-compatible or Anthropic-compatible), Base URL, Model ID, display name, API key and model capabilities, then reviews and saves.
4. After validation the model is selectable under the Custom tab in the same session. Press `d` on an entry to delete it.

The CLI docs carry one warning worth repeating: **do not configure BYOK by hand in `settings.json`**. The provider list and credential fields come from the catalog available to your account, and service accounts have BYOK disabled entirely (they always use the organization's Qoder model service).

## Model IDs and what they cost on Poixe AI

Poixe's `/v1/models` listed **188** IDs on 31 December 2026. The prices below come from its public price table (`backend.poixe.com/api/tool/price_v2`, read the same day): list price, then the **8.0折** you are billed. Poixe tops up from $5 and applies the discount to input, cache reads and output.

| Model ID | List (in / out per 1M) | 8.0折 (in / out) | Qoder protocol |
| :--- | ---: | ---: | :--- |
| `claude-sonnet-5-6` | $2.00 / $10.00 | **$1.60 / $8.00** | Anthropic Compatible |
| `claude-haiku-5-5` | $0.10 / $0.50 | **$0.08 / $0.40** | Anthropic Compatible |
| `gpt-6.1-terra` | $1.00 / $5.00 | **$0.80 / $4.00** | OpenAI Compatible |
| `gpt-6-luna` | $0.10 / $0.50 | **$0.08 / $0.40** | OpenAI Compatible |
| `gemini-3.8-flash` | $0.75 / $3.75 | **$0.60 / $3.00** | OpenAI Compatible |
| `deepseek-v4-flash` | $0.2985 / $1.194 | **$0.2388 / $0.9552** | OpenAI Compatible |
| `qwen3-coder-480b-a35b-instruct` | $0.82 / $3.28 | **$0.656 / $2.624** | OpenAI Compatible |
| `kimi-k2.7-code` | $0.96 / $3.97 | **$0.768 / $3.176** | OpenAI Compatible |

`gemini-3.8-flash` leaves its introductory price on 1 January 2027 ($0.75 → $1.50 in, $3.75 → $7.50 out list), so the 8.0折 row becomes roughly $1.20 / $6.00 if Poixe follows Google's list. `grok-4.7` is also in the catalog at $2.00 / $6.00 list, $1.60 / $4.80 at 8.0折.

## Five things the docs bury

1. **Image and video generation do not work over BYOK.** Qoder's own note: "Image and video generation are currently unavailable when using models connected with your own API key (BYOK)." Chat, code and tools are fair game; keep Qoder's own models for media.
2. **Repo Wiki still costs Qoder Credits and uses a fixed Qoder model**, with a warning before it spends them. Custom models do not make the whole app free.
3. **Responses API is a minefield on any relay.** In our December 27 test of `/v1/responses` across all 188 Poixe IDs, 46 answered 200, 98 got a 400 ("not allowed for provider default under relay format openai_responses") and 44 hit 503; a provider prefix like `deepseek/deepseek-v4-flash` unlocked DeepSeek where the bare name failed. Use **Chat Completions API** in Qoder unless you have tested the exact ID.
4. **Enterprise accounts need permission to add custom endpoints** (and to edit them). On a managed workspace, the Custom provider may not appear at all.
5. **Validation spends a request against your balance.** Qoder's troubleshooting list says to check the Base URL, protocol/API type, key, Model ID, account balance and network. A key with no balance fails validation even when the URL is right.

## Why bother with a relay here

Because Qoder's free tier includes BYOK, a $5 Poixe top-up gets you Claude, GPT, Gemini, DeepSeek, Kimi and Qwen inside the IDE and the CLI without a Qoder subscription, at 8.0折 on list prices and with one key to rotate. The trade-offs are the five items above: no image/video generation, Repo Wiki still billing Credits, and a protocol choice that has to be right the first time.

## Sources

- [Qoder docs: Custom models (IDE)](https://docs.qoder.com/qoder/custom-models) — custom providers, steps, capabilities, validation, FAQ, BYOK limits, read 2026-12-31
- [Qoder docs: Custom Models (CLI)](https://docs.qoder.com/cli/custom-models) — `/model` → Custom wizard, Individual plan, settings.json warning, service accounts
- [Qoder docs: Pricing](https://docs.qoder.com/account/pricing) and [qoder.com/pricing](https://qoder.com/pricing) — Free plan includes BYOK; Lite/Pro/Pro+/Ultra list prices, read 2026-12-31
- [Qoder forum: "Qoder CLI Now Supports Custom Models"](https://forum.qoder.com/t/qoder-cli-now-supports-custom-models/12444) — v1.1.50, all personal-tier users, free and paid, 2026-09-12
- [Poixe docs: OpenAI Chat Completions](https://docs.poixe.com/cn/api-reference/text-api/openai-completions/overview), [Anthropic Messages](https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview), [OpenAI Responses](https://docs.poixe.com/cn/api-reference/text-api/openai-responses/overview)
- [Poixe blog: Responses API allowlist test](https://poixeai.github.io/blog/posts/en/responses-api-model-allowlist-test/) — 46/98/44 of 188, provider prefix behaviour
- `https://api.poixe.com/v1/models` (188 IDs) and `https://backend.poixe.com/api/tool/price_v2` (8.0折), read 2026-12-31
- [Poixe AI pricing](https://poixe.com/pricing)
