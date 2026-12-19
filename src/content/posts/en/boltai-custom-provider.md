---
title: "BoltAI custom provider: connect Poixe AI as an OpenAI-compatible endpoint with one API key (2026)"
pubDatetime: 2026-12-19T18:05:00Z
modDatetime: 2026-12-19T18:05:00Z
description: "BoltAI custom provider setup for 2026: Settings > AI Providers > + > Custom, Base URL https://api.poixe.com/v1, one Poixe key, then tick the models you want. Covers the /v1 mistake, the three Thinking Off strategies, and what 186 models cost at 8x off list price."
tags: [boltai, custom-provider, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/boltai-custom-provider-cover.png"
---

![BoltAI homepage: a native AI workspace for Mac and Windows with 300+ models and a 14-day free trial](../../../assets/images/blog/boltai-custom-provider-cover.png)

*BoltAI's homepage (screenshot, 2026-12-20). The app is sold as a one-time license for Mac and Windows, with a 14-day free trial.*

BoltAI is a native desktop AI client: chat, inline AI in other apps, agent skills, MCP connectors, image generation and optional local models, all in one window. The homepage advertises 300+ models, and the current release is BoltAI 3.1.2 (build 306, November 30, 2026).

If you already buy tokens from a relay instead of paying several vendors directly, the feature that matters is the **Custom** provider. It is BoltAI's slot for any OpenAI-compatible endpoint, and the official docs walk through it in nine steps. Here is the same path pointed at Poixe AI, plus the two settings that actually trip people up.

## What BoltAI's Custom provider expects

From the service you want to add, the docs ask for three things:

| Item | Poixe AI value |
|---|---|
| Base URL **including the version path** | `https://api.poixe.com/v1` |
| API key | Your Poixe key (`sk-...`) |
| Model IDs | Only needed if the service does not list its models — Poixe does, so **Next** loads them |

The Base URL rule is the important one. BoltAI's troubleshooting section says it plainly: the address has to include the API path, such as `/v1`. Paste `https://api.poixe.com` and the connection test fails.

## Setup, step by step

![BoltAI help article "How to add an OpenAI-compatible provider to BoltAI": the nine setup steps and the API Configuration form](../../../assets/images/blog/boltai-custom-provider-2.png)

*BoltAI's official guide for the Custom provider (screenshot, 2026-12-20). The form asks for a Friendly Name, an optional API key and a Base URL.*

1. Open **Settings › AI Providers** and click **+**.
2. Under **Other Providers**, click **Custom** (or type `openai compatible` into **Filter providers**).
3. In **Friendly Name**, type something you will recognise in the model picker, such as `Poixe AI`.
4. Paste your key into **API Key (Optional)**.
5. Enter `https://api.poixe.com/v1` in **Base URL**.
6. Click **Next**. BoltAI tests the configuration and pulls the model list.
7. Tick the models you want. Anything missing can be added with **Add Models Manually**, one ID per line.
8. Hover a model and click **Set as Default**.
9. Click **Add Service**.

To switch models inside a chat, click the model name in the message box, press **⇧⌘M**, or type `/model`. Models are grouped under the Friendly Name you chose.

## The three error messages, decoded

| Message | What it means | Fix |
|---|---|---|
| "Custom didn't return the response BoltAI expected" | The Base URL doesn't lead to the API | Check the address and add `/v1` |
| "BoltAI couldn't verify this API key" | Key incomplete or wrong | Re-paste the key in API Key (Optional) |
| Models load, but chats fail | Base URL missing the version path | **⋯ → Edit Configuration**, add `/v1` |

Two buttons solve most of the rest: **⋯ → Test Connection** re-tests at any time, and **Refresh Model List** pulls new models when a provider adds them.

## The setting nobody mentions: Thinking Off Strategy

BoltAI lets you switch reasoning off per provider, but servers disagree on how. Under the provider's settings, **Thinking Off Strategy** offers three options:

- **OpenAI reasoning effort** — the default, for OpenAI-style parameters.
- **Extra body override** — for endpoints that read `enable_thinking`.
- **Chat template override** — for vLLM and Qwen-style servers.

If a reasoning model on a relay keeps thinking after you turn reasoning off, this is the knob to change. BoltAI 3.1 also added an auto-compact policy that summarises older messages, a `/compact` command and a ring next to the microphone that shows how much context your next message will send — handy when you pay per token instead of per month.

## What the relay side looks like

Poixe AI speaks the OpenAI Chat Completions API at `https://api.poixe.com/v1`, so it fits the Custom provider as-is. Checked on 2026-12-20: 186 models on `/v1/models`, roughly 106 of them free, list price × 0.8, and a $5 minimum top-up. Model IDs use hyphens, not dots or slashes, so copy the exact string from the list rather than a vendor name.

| Model ID | Poixe per 1M tokens (in / out) |
|---|---|
| `claude-haiku-5-5` | $0.08 / $0.40 |
| `deepseek-v4-flash` | $0.24 / $0.96 |
| `gemini-3.8-flash` | $0.60 / $3.00 |
| `claude-sonnet-5-5` | $1.60 / $8.00 |
| `claude-opus-5-5` | $3.20 / $16.00 |
| `kimi-k3` | $2.35 / $11.77 |
| `gpt-6.3-astra` | $6.40 / $32.00 |

One honest limitation: BoltAI also ships an **Anthropic** provider, but its guide tells you to leave the Base URL empty. That slot is wired to Anthropic's own endpoint, so a relay key belongs in **Custom**, not in the Anthropic provider. The upside is that one Custom service exposes every model the relay carries — Claude, GPT, Gemini, DeepSeek and Kimi — in one picker.

BoltAI is not free software: Pro is $99 one-time for two desktop devices plus one mobile, Pro+ $199, Lifetime $399, Team $99 per seat with a five-seat minimum, and there is a 14-day trial before any of that. If all you need is a chat window against your own key, a free client will do; if you want the inline workflows, MCP connectors and local model fallback in one app, the Custom provider is how you bring your own gateway into it.

## Sources

- [BoltAI — How to add an OpenAI-compatible provider to BoltAI](https://help.boltai.com/en/articles/4838413-how-to-add-an-openai-compatible-provider-to-boltai) (steps, Base URL rule, error messages, Thinking Off Strategy; checked 2026-12-20)
- [BoltAI — Add an AI provider and API key](https://help.boltai.com/en/articles/8306364-add-an-ai-provider-and-api-key) and [How to use Anthropic in BoltAI](https://help.boltai.com/en/articles/8800138-how-to-use-anthropic-in-boltai) (Base URL left empty for Anthropic; checked 2026-12-20)
- [BoltAI changelog](https://boltai.com/changelog) (BoltAI 3.1.2, build 306, November 30, 2026; 3.1 auto-compact and OCR; 3.0 local models, skills, MCP)
- [BoltAI pricing](https://boltai.com/pricing) (Pro $99, Pro+ $199, Lifetime $399, Team from $99/seat, 14-day trial, 30-day refund; checked 2026-12-20)
- [Poixe AI models](https://api.poixe.com/v1/models) and [Poixe pricing](https://poixe.com/pricing) (186 models, ~106 free, ×0.8, $5 minimum; checked 2026-12-20)
- Related on this blog: [Msty custom model setup](/blog/posts/en/msty-custom-model/), [ChatWise custom provider](/blog/posts/en/chatwise-custom-provider/), [Poixe Base URL guide](/blog/posts/en/poixe-base-url-guide/)
