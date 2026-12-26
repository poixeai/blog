---
title: "Poixe AI models list: the 188 model IDs you can call today (December 2026)"
pubDatetime: 2026-12-26T10:15:00Z
modDatetime: 2026-12-26T10:15:00Z
description: "Poixe AI model list, checked on 2026-12-26: 188 IDs across 8 families — OpenAI 75, Claude 28, Gemini 20, Grok 17, Qwen 25, Doubao 12, Kimi 5, DeepSeek 3 — plus the 8 image models and what is still missing."
tags: [poixe-ai, model-list, api-gateway, pricing]
draft: false
ogImage: "../../../assets/images/blog/poixe-ai-models-list-cover.png"
---

![Poixe AI pricing page listing model rows with 8.0 折 badges](../../../assets/images/blog/poixe-ai-models-list-cover.png)

*Screenshot: poixe.com/pricing, captured 2026-12-26. Every visible row shows the official list price struck through and the discounted price in green.*

If you are about to point an SDK, a coding agent or a script at Poixe AI, the first question is boring and decisive: **does the platform actually have the model I want, under which exact ID?**

On **December 26, 2026 at 18:00 CST**, `GET https://api.poixe.com/v1/models` returned **188 model IDs**. This page is that list, grouped the way the documentation groups it, with the gaps spelled out.

## Which model families does Poixe AI cover?

The docs' [Supported Models](https://docs.poixe.com/en/docs/models-pricing/models) page names eight families: ChatGPT, DeepSeek, Claude, Gemini, Grok, Doubao, Qwen and Kimi. The live endpoint agrees — every ID belongs to one of those eight, and the counts look like this:

| Family | IDs | Flagship IDs |
|---|---|---|
| OpenAI / ChatGPT | 75 | `gpt-6.3-astra`, `gpt-6.2-sol`, `gpt-5.6-luna`, `gpt-5.3-codex` |
| Claude | 28 | `claude-opus-5-6`, `claude-sonnet-5-6`, `claude-haiku-5-5`, `claude-fable-5-2` |
| Gemini | 20 | `gemini-4-neon`, `gemini-4-hydrogen`, `gemini-4-carbon`, `gemini-helium` |
| Grok | 17 | `grok-4.7`, `grok-4.6`, `grok-4.5` |
| Qwen | 25 | `qwen3-32b`, `qwen3-235b-a22b`, `qwen3-coder-480b-a35b-instruct` |
| Doubao | 12 | `doubao-seed-1-6-thinking-250615` |
| Kimi | 5 | `kimi-k3`, `kimi-k2.7-code`, `kimi-k2.7-code-highspeed` |
| DeepSeek | 3 | `deepseek-v4-pro`, `deepseek-v4-flash`, `deepseek-flash` |
| nano-banana (image) | 3 | `nano-banana-pro`, `nano-banana-2`, `nano-banana` |

75 + 28 + 20 + 17 + 25 + 12 + 5 + 3 + 3 = 188.

![Poixe Docs Supported Models page listing the eight model families](../../../assets/images/blog/poixe-ai-models-list-2.png)

*Screenshot: docs.poixe.com/en/docs/models-pricing/models, 2026-12-26.*

## Details that bite once you start coding

### Dated snapshots stay, so pin the ID you want

OpenAI is the clearest example: `gpt-4o`, `gpt-4o-2024-05-13`, `gpt-4o-2024-08-06` and `gpt-4o-2024-11-20` are all separate rows, and the GPT-6 generation ships as `gpt-6-astra`, `gpt-6.2-astra` and `gpt-6.3-astra`. Naming a version explicitly is safer than assuming an alias points at the newest build.

### Coding agents have their own six IDs

`gpt-5.3-codex`, `gpt-5.2-codex`, `gpt-5.1-codex`, `gpt-5.1-codex-max`, `gpt-5.1-codex-mini`, `gpt-5-codex`. Nothing named "codex" exists outside that set, so a `config.toml` pointing at anything else is a typo.

### Eight image models are live, even though the docs say otherwise

The docs page still says image, video and speech models "are being integrated and will be released gradually". The endpoint is ahead of the text: it already exposes **8 image IDs** — `nano-banana`, `nano-banana-2`, `nano-banana-pro`, `gemini-2.5-flash-image`, `gemini-3-pro-image`, `gemini-3-pro-image-preview`, `gemini-3.1-flash-image`, `gemini-3.1-flash-image-preview`. There are **zero** video, speech, TTS, whisper or embedding IDs in the same response.

### Two IDs answered under a different model name

While testing prices the same afternoon, the API returned `"model": "deepseek-flash"` for a request sent to `deepseek-v4-flash`, and `"model": "Qwen/Qwen3-32B"` for `qwen3-32b`. If you log model names for billing reconciliation, store both the requested and the returned field.

### The list carries no timestamps

Every row has `owned_by: "poixe"` and the same `created` value, so you cannot sort by release date. The pricing page is the only in-product source for "which version is current".

## What is not on the list yet (2026-12-26)

A lot of the press this week has not reached the endpoint: **Kimi K3.2 Flash**, **DeepSeek V4.1 Flash 1214** (parallel tool calls), **Tencent Hy4.1 Flash**, **Ant Group's Ling-3.3 Flash**, **Meta Muse Glimmer 1.5**, Tencent's **HY 3D 3.6** image-to-mesh model and **GPT-Ada** all return nothing when you grep the list. Kimi tops out at `kimi-k3`; DeepSeek has only three IDs; there is no 3D generation, no video and no speech endpoint at all. Do not plan a launch around a model until `/v1/models` says it exists.

## How to pull the list yourself

```bash
curl -s https://api.poixe.com/v1/models | jq -r '.data[].id' | sort
```

Then filter what you care about:

```bash
# Claude and GPT-6 only
curl -s https://api.poixe.com/v1/models | jq -r '.data[].id' | grep -E '^claude|^gpt-6'
# image models
curl -s https://api.poixe.com/v1/models | jq -r '.data[].id' | grep -E 'image|nano-banana'
```

The same key reaches the models over three protocols: OpenAI-compatible Chat Completions at `https://api.poixe.com/v1/chat/completions`, OpenAI Responses at `https://api.poixe.com/v1/responses` (what Codex CLI uses) and Anthropic Messages at `https://api.poixe.com` — note the Anthropic base URL has no `/v1`.

## Price and free rows

Price is not in the model list; it lives on [poixe.com/pricing](https://poixe.com/pricing), where almost every row shows **8.0 折** — official list × 0.8. Three examples from the same day: `gpt-6.3-astra` $8.00 → $6.40 input and $40.00 → $32.00 output per 1M tokens; `gpt-6.2-sol` $2.00 → $1.60 / $10.00 → $8.00; `claude-sonnet-5-6` $2.00 → $1.60 / $10.00 → $8.00. Billing applies the discount after the official fee, so cached tokens get the same 0.8 multiplier. Minimum top-up is $5 in USD.

The pricing table also carries `free` badges on some rows — the captured first screen shows them on `gpt-3.5-turbo`, `gpt-4.1`, `gpt-4.1-mini`, `gpt-4.1-nano` and `gpt-4o`, among others. Which rows are free changes; read them off the page rather than hard-coding a list.

## TL;DR

| Question | Answer (2026-12-26) |
|---|---|
| How many model IDs | 188 |
| Families | 8, matching the docs |
| Largest family | OpenAI / ChatGPT, 75 IDs |
| Image models | 8 (3 nano-banana + 5 Gemini `*-image`) |
| Video / speech / embeddings | 0 |
| Newest flagships present | `gpt-6.3-astra`, `claude-opus-5-6`, `claude-sonnet-5-6`, `gemini-4-neon`, `gemini-helium`, `kimi-k3`, `deepseek-v4-pro` |
| Missing from this week's releases | Kimi K3.2 Flash, DeepSeek V4.1 Flash, Hy4.1 Flash, Ling-3.3 Flash |
| Pricing | 8.0 折 on official list, $5 minimum top-up |

## Full list: all 188 IDs

**OpenAI / ChatGPT (75)**
```
gpt-3.5-turbo, gpt-3.5-turbo-0125, gpt-3.5-turbo-1106, gpt-4, gpt-4-0125-preview, gpt-4-0613, gpt-4-1106-preview, gpt-4-turbo, gpt-4-turbo-2024-04-09, gpt-4.1, gpt-4.1-2025-04-14, gpt-4.1-mini, gpt-4.1-mini-2025-04-14, gpt-4.1-nano, gpt-4.1-nano-2025-04-14, gpt-4o, gpt-4o-2024-05-13, gpt-4o-2024-08-06, gpt-4o-2024-11-20, gpt-4o-mini, gpt-4o-mini-2024-07-18, gpt-5, gpt-5-2025-08-07, gpt-5-chat-latest, gpt-5-codex, gpt-5-mini, gpt-5-mini-2025-08-07, gpt-5-nano, gpt-5-nano-2025-08-07, gpt-5.1, gpt-5.1-2025-11-13, gpt-5.1-codex, gpt-5.1-codex-max, gpt-5.1-codex-mini, gpt-5.2, gpt-5.2-2025-12-11, gpt-5.2-codex, gpt-5.3-chat-latest, gpt-5.3-codex, gpt-5.4, gpt-5.4-2026-03-05, gpt-5.4-mini, gpt-5.4-mini-2026-03-17, gpt-5.4-nano, gpt-5.4-nano-2026-03-17, gpt-5.4-pro, gpt-5.4-pro-2026-03-05, gpt-5.5, gpt-5.5-2026-04-23, gpt-5.5-pro, gpt-5.5-pro-2026-04-23, gpt-5.6, gpt-5.6-luna, gpt-5.6-sol, gpt-5.6-terra, gpt-6-astra, gpt-6-luna, gpt-6-sol, gpt-6.1-sol, gpt-6.1-terra, gpt-6.2-astra, gpt-6.2-sol, gpt-6.3-astra, gpt-oss-120b, gpt-oss-20b, o1, o1-2024-12-17, o1-mini, o1-mini-2024-09-12, o3, o3-2025-04-16, o3-mini, o3-mini-2025-01-31, o4-mini, o4-mini-2025-04-16
```

**Claude (28)**
```
claude-fable-5, claude-fable-5-1, claude-fable-5-2, claude-haiku-4-5, claude-haiku-4-5-20251001, claude-haiku-5-5, claude-mythos-5, claude-mythos-5-1, claude-opus-4-0, claude-opus-4-1, claude-opus-4-1-20250805, claude-opus-4-20250514, claude-opus-4-5, claude-opus-4-5-20251101, claude-opus-4-6, claude-opus-4-7, claude-opus-4-8, claude-opus-5, claude-opus-5-5, claude-opus-5-6, claude-sonnet-4-0, claude-sonnet-4-20250514, claude-sonnet-4-5, claude-sonnet-4-5-20250929, claude-sonnet-4-6, claude-sonnet-5, claude-sonnet-5-5, claude-sonnet-5-6
```

**Gemini (20)**
```
gemini-2.5-flash, gemini-2.5-flash-image, gemini-2.5-flash-lite, gemini-2.5-pro, gemini-3-flash-preview, gemini-3-pro-image, gemini-3-pro-image-preview, gemini-3.1-flash-image, gemini-3.1-flash-image-preview, gemini-3.1-flash-lite, gemini-3.1-pro-preview, gemini-3.5-flash, gemini-3.5-flash-lite, gemini-3.6-flash, gemini-3.7-flash, gemini-3.8-flash, gemini-4-carbon, gemini-4-hydrogen, gemini-4-neon, gemini-helium
```

**nano-banana + Doubao (15)**
```
doubao-1-5-lite-32k-250115, doubao-1-5-pro-256k-250115, doubao-1-5-pro-32k-250115, doubao-1-5-pro-32k-character-250228, doubao-1-5-thinking-pro-250415, doubao-1-5-thinking-vision-pro-250428, doubao-1-5-vision-pro-32k-250115, doubao-1.5-vision-lite-250315, doubao-1.5-vision-pro-250328, doubao-seed-1-6-250615, doubao-seed-1-6-flash-250615, doubao-seed-1-6-thinking-250615, nano-banana, nano-banana-2, nano-banana-pro
```

**Grok (17)**
```
grok-2-1212, grok-2-vision-1212, grok-3, grok-3-beta, grok-3-fast, grok-3-fast-beta, grok-3-mini, grok-3-mini-beta, grok-3-mini-fast, grok-3-mini-fast-beta, grok-4, grok-4-0709, grok-4-latest, grok-4.3, grok-4.5, grok-4.6, grok-4.7
```

**Qwen (25)**
```
qwen-long, qwen-long-2025-01-25, qwen-long-latest, qwen-max, qwen-max-2025-01-25, qwen-max-latest, qwen-plus, qwen-plus-2025-04-28, qwen-plus-latest, qwen-turbo, qwen-turbo-2025-04-28, qwen-turbo-latest, qwen3-0.6b, qwen3-1.7b, qwen3-14b, qwen3-235b-a22b, qwen3-235b-a22b-instruct-2507, qwen3-30b-a3b, qwen3-32b, qwen3-4b, qwen3-8b, qwen3-coder-480b-a35b-instruct, qwq-plus, qwq-plus-2025-03-05, qwq-plus-latest
```

**Kimi (5)**
```
kimi-k2.5, kimi-k2.6, kimi-k2.7-code, kimi-k2.7-code-highspeed, kimi-k3
```

**DeepSeek (3)**
```
deepseek-flash, deepseek-v4-flash, deepseek-v4-pro
```

## Sources

- Poixe AI live model list (`GET https://api.poixe.com/v1/models`, 188 IDs, fetched 2026-12-26 18:00 CST): https://api.poixe.com/v1/models
- Poixe Docs — Supported Models (eight families, protocol list, image/video/speech note): https://docs.poixe.com/en/docs/models-pricing/models
- Poixe Docs — Model Pricing (three-step billing, 8.0 折 example): https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe Docs — Models API reference: https://docs.poixe.com/en/api-reference/extension-api/models/overview
- Poixe AI pricing page (8.0 折 rows and free badges, snapshot 2026-12-26): https://poixe.com/pricing
- Poixe AI base URLs and protocols (Anthropic base without `/v1`): https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI blog — the 106 free-model post referenced above: https://poixeai.github.io/blog/posts/en/106-of-186-models-are-free-what-poixe-free-tier-covers/
