---
title: "Cherry Studio + Poixe AI: one Base URL, every model in one chat window"
pubDatetime: 2026-12-16T15:30:00Z
modDatetime: 2026-12-16T15:30:00Z
description: "Add Poixe AI as a custom provider in Cherry Studio: pick OpenAI as the provider type, paste the Base URL and key, add model names manually — plus the check button trap and model-naming pitfalls."
tags: [cherry-studio, api-gateway, chat-clients]
draft: false
ogImage: "../../../assets/images/blog/cherry-studio-poixe-config.png"
---

![Cherry Studio model service settings with Poixe AI configured](../../../assets/images/blog/cherry-studio-poixe-config.png)

*The Poixe docs' Cherry Studio demo screenshot: settings → model service → Poixe AI → key, base URL, add models.*

Cherry Studio is a desktop AI client for Windows, macOS and Linux — multi-model chat, a local knowledge base, image generation and translation, all in one window. The one thing it does not bring is a model quota. Point it at an API gateway and a single key covers Claude, GPT, Gemini, Grok, DeepSeek and the rest without installing five vendor plugins or topping up five separate accounts.

The official Poixe docs have a Cherry Studio page with five steps. Here they are, with the parts that actually bite people.

## What you need

| Item | Where to get it |
|---|---|
| API key | Create one in the [dashboard](https://poixe.com/dashboard) |
| Base URL | `https://api.poixe.com/` |
| Model names | Copy exact IDs from the [model list](https://docs.poixe.com/en/docs/models-pricing/models) |
| The client | [cherry-ai.com](https://www.cherry-ai.com/) |

## The five steps

1. **Settings → Model Service.** Click the gear in the left sidebar, then open 模型服务 (Model Service).
2. **Add a custom provider.** Click "+ Add" at the bottom of the provider list and name it something you'll recognise, e.g. Poixe. For **provider type**, choose **OpenAI** — the docs recommend it as the most universal option, and it is what Cherry Studio appends `/v1/chat/completions` to.
3. **Fill in the key and the URL.**

   | Field | Value |
   |---|---|
   | API Key | your `sk-...` Poixe token |
   | API URL | `https://api.poixe.com/` |

   Once the URL is entered, Cherry Studio shows the resolved endpoint underneath — it should read `https://api.poixe.com/v1/chat/completions`. If you see `/v1/v1/...` there, you pasted a URL that already had the version in it. Use the bare origin.
4. **Add models by hand.** Custom providers do not fetch a catalogue; click "+ Add" at the bottom of the provider panel and type the model ID (`gpt-4o`, `gpt-5.2`, `gemini-2.5-pro` are the docs' examples).
5. **Go back to chat, pick the model in the dropdown, and start talking.**

> **Trap:** the "Check" (检测) button next to the API key fails until you have added at least one model. The check is a live call and it needs a model to call — the docs call this out explicitly. Add a model first, then hit Check.

## Model names are not what you remember

Every gateway has its own naming convention, and Poixe uses hyphens where the vendors use dots: `claude-sonnet-5-5`, not `claude-sonnet-5.5`; `gpt-5.2` stays as-is. If a model refuses to answer with an "unknown model" style error, the ID is the first thing to check — copy it from the model list rather than typing it.

## Where it quietly breaks

| Symptom | Likely cause | Fix |
|---|---|---|
| "Connection failed" on send | Wrong key, or the base URL has a path on it | Re-paste `https://api.poixe.com/`, re-copy the token |
| Check button fails immediately | No model added yet | Add one model, then re-check |
| One model works, another 404s | Typo in the manual model ID | Copy the exact string from the model list |
| Long reasoning / long answer dies partway | Primary endpoint sits behind Cloudflare, which enforces a **120-second** timeout | Switch the provider URL to a secondary endpoint (below) |

The [base URL page](https://docs.poixe.com/en/api-reference/introduction/base-url) lists two secondary endpoints that are bare metal with no CDN and no 120-second cap (theoretical limit around 600 seconds): `https://api-eu-central-1-dc8.poixe.com` and `https://api-eu-central-1-dc15.poixe.com`. They are single points, so keep both and switch if one stalls. Same key, same everything else — just a different host.

## Why bother with a gateway in Cherry Studio

- **One key, all families.** A single token covers ChatGPT, Claude, Gemini, Grok, DeepSeek, Doubao, Qwen and Kimi families, over OpenAI Chat Completions, OpenAI Responses, Anthropic Messages and Gemini protocols.
- **Same balance across tools.** The key you use in Cherry Studio also works in Claude Code, Codex CLI, Gemini CLI and OpenCode — there is nothing to re-provision per client.
- **Free models to test the wiring.** Models with the `:free` suffix can be called for free, which is a cheap way to confirm Cherry Studio is configured correctly before spending balance.
- **Price transparency.** Per-model rates and the multiplier table live on [poixe.com/pricing](https://poixe.com/pricing), rather than being buried in a client-specific subscription.

That is the whole setup: one custom provider block, one key, and a manually typed model ID. The rest of Cherry Studio — prompts, assistants, knowledge bases, translation — works the same as it would with any other provider.

## Sources

- Poixe docs — Cherry Studio: https://docs.poixe.com/en/use-cases/chat/cherry-studio (checked 2026-12-16)
- Poixe docs — Base URL (primary, secondary, backup endpoints and the 120-second CDN timeout): https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe docs — Supported models / naming: https://docs.poixe.com/en/docs/models-pricing/models
- Poixe docs — Rate limits: https://docs.poixe.com/en/docs/models-pricing/rate-limits
- Cherry Studio: https://www.cherry-ai.com/
- Poixe AI pricing: https://poixe.com/pricing
