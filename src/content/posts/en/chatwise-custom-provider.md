---
title: "ChatWise custom provider setup: add Poixe AI as an OpenAI-compatible endpoint with one API key (2026)"
pubDatetime: 2026-12-19T16:15:00Z
modDatetime: 2026-12-19T16:15:00Z
description: "ChatWise custom provider setup in 2026: Settings → Providers → +, API Base URL https://api.poixe.com/v1, fetch 186 models, mark reasoning and image capabilities, plus API key, pricing (free vs $29 one-time) and fixes for 401, 404 and empty model lists."
tags: [chatwise, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/chatwise-custom-provider-cover.png"
---

![ChatWise homepage: Simple, Powerful and Privacy-Friendly AI Chat](../../../assets/images/blog/chatwise-custom-provider-cover.png)

*ChatWise's homepage (screenshot, 2026-12-20). The app takes your own API keys; the v26 line is an Electron rewrite with a "year.month.build" version number.*

ChatWise is a desktop AI chat client for macOS, Windows and Linux that keeps chats and files on your own machine and connects to models with API keys you own. It also supports web search, artifacts, MCP tools and Agent mode, which makes it a comfortable front end for a single aggregated key.

The official docs say a Custom Provider can be "any OpenAI-compatible or Anthropic-compatible AI service" — Poixe AI is both. Here is the 2026 path to wire it up, the fields worth filling properly, and the failures that actually happen.

## What you need

| Item | Value |
|---|---|
| Client | ChatWise desktop (chatwise.app), v26 line |
| Provider type | **OpenAI Compatible** (custom provider) |
| API Base URL | `https://api.poixe.com/v1` |
| API key | Your Poixe key (`sk-...`) |
| Model IDs | Exact strings from `https://api.poixe.com/v1/models` |
| Poixe terms (checked 2026-12-20) | 186 models, ~106 free, official price × 0.8, $5 minimum top-up |

## Add the custom provider

ChatWise ships presets for LM Studio, SiliconFlow, Cerebras "and a lot more", but Poixe is not one of them, so you create a blank one. The official Quick Start has five steps:

1. Open **Settings → Providers** (`Cmd ,` on macOS).
2. Click **"+"** to add a new provider.
3. Choose **OpenAI Compatible** (or a custom configuration) rather than a built-in preset.
4. Configure the **API key** and **endpoint** settings.
5. Add models — manually or by clicking fetch models.

Fill the three fields the form asks for: a provider name (for example `Poixe AI`), the API base URL, and the key. Several 2026 integration guides (302.AI's help centre, Shannon, StarSea) agree the field is called **API Base URL** and expect the `/v1` suffix; older write-ups call it API Host, so if your build shows that label it means the same box.

Use `https://api.poixe.com/v1` — no `/chat/completions`, no trailing slash. Poixe exposes the three common protocol shapes under the same host: `/v1/chat/completions`, `/v1/responses`, and Anthropic-style `/v1/messages`. If you prefer the Anthropic-compatible route inside ChatWise, the base is `https://api.poixe.com` without `/v1`, matching how Anthropic's own SDKs take a base URL — but the OpenAI-compatible route is the one the model picker and fetch flow are built around.

![ChatWise docs — Custom Provider page with the five-step Quick Start](../../../assets/images/blog/chatwise-custom-provider-2.png)

*ChatWise's official Custom Provider docs: add provider, fill key and endpoint, then fetch or add models (screenshot, 2026-12-20).*

## Fetch models or type IDs

The docs note that if the API supports the `/models` endpoint, ChatWise can pull the list for you. Poixe does: `GET https://api.poixe.com/v1/models` returns all 186 IDs and answers without auth headers (it just lists model names), so the fetch button fills the provider with Claude, GPT, Gemini, Grok, Qwen, DeepSeek and Kimi entries.

If you add models by hand, the docs list the exact fields:

| Field | What to put |
|---|---|
| Model ID | API identifier, e.g. `claude-sonnet-5-5` |
| Display Name | Anything readable, e.g. `Claude Sonnet 5.5` |
| Capabilities | Image input/output, video/audio input, reasoning-model flag |
| Specifications | Context length in tokens |
| Image models | Model ID, display name, whether it supports image editing |

The capability toggles are not cosmetic: a vision model without image input enabled will not accept screenshots or PDFs, and a reasoning model without the reasoning flag loses the thinking controls. For `gemini-3.8-flash` and `gpt-6.3-astra`, switch on image input; for `claude-opus-5-5`, `claude-fable-5-1` or `deepseek-v4-flash`, mark the reasoning flag. Set context length to the real window too — a 1M-token model left at a default will start dropping long chats earlier than expected.

## ChatWise v26 notes that matter

- **New desktop base.** Since 26.3.0 the app is Electron, and versions read `year.month.build` (26.3.16 = 2026, month 3, build 16). Existing chats, files and settings survive the v0 → v26 upgrade, but you sign in to your ChatWise account again.
- **Responses API is now fixed for OpenAI and xAI.** ChatWise's upgrade notes say the OpenAI and xAI providers "now always use the Responses API". A gateway that only speaks Chat Completions can break there; Poixe forwards `/v1/responses` as well as Chat Completions, so both paths work.
- **MCP and Agent mode.** MCP still does not work inside Agent mode in v26, even though both are listed as features.
- **Proxy settings.** ChatWise uses your system HTTP proxy by default and does not support PAC files; you can enter an HTTP or SOCKS5 URL manually under Settings → Proxy. The built-in `ai-proxy.chatwise.app` relay only covers official OpenAI/Anthropic/Gemini/Groq/Perplexity endpoints — it is not needed for a custom endpoint like Poixe.

## What it costs

ChatWise's licence and your token bill are separate:

| ChatWise tier | Price (2026-12-20) | Notes |
|---|---|---|
| Free | $0 | Personal, non-commercial use; basic chat features |
| Pro | $29 one-time (listed as $49) | 7-day free trial, chat history search, custom assistants, web search, artifacts, unlimited MCP tools, one year of pro feature updates |

Pro is a one-time payment, not a subscription, and it does not include any API credit. Token usage is billed by Poixe at 80% of each vendor's official list price, with a $5 minimum top-up. A sample of models reachable with the same key:

| Model ID | Official list (in / out per 1M) | Poixe (×0.8) |
|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `gemini-3.8-flash` | $0.75 / $3.75 | $0.60 / $3.00 |
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |
| `claude-opus-5-5` | $4.00 / $20.00 | $3.20 / $16.00 |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 |

About 106 of the 186 models are free, which is the cheapest way to confirm the endpoint before switching the picker to paid models.

## Troubleshooting

**"Incorrect API key" or a 401.** The key must be a Poixe key created in the Poixe dashboard, not an OpenAI key. Each ChatWise provider stores its own key, so a leftover OpenAI key inside the new provider is the usual cause.

**404 or "not found" on the first message.** The base URL is almost always the problem. It should end in `/v1`, with no `/chat/completions` attached, no trailing slash, and no Chinese punctuation copied along with it.

**Model list is empty.** Check the base URL first. If fetch keeps failing, add models manually with exact IDs from `/v1/models` — 186 entries is too many for the picker anyway, so add the handful you use.

**A request fails only on newer models.** ChatWise v26 sends OpenAI and xAI traffic through the Responses API. Poixe supports `/v1/responses`; if you are also testing another gateway, confirm it does too before blaming the client.

**Attachments or reasoning controls are missing.** Turn on the image-input and reasoning capabilities for that model entry, then re-open the chat.

**Requests time out or hang behind a company network.** ChatWise follows the system HTTP proxy and ignores PAC. Set an explicit HTTP or SOCKS5 proxy under Settings → Proxy, or bypass it for `api.poixe.com`.

## Sources

- [ChatWise docs — Custom Provider](https://docs.chatwise.app/custom-provider.html) (Quick Start, presets, fetch models, manual model fields; checked 2026-12-20)
- [ChatWise docs — Migrate to v26](https://docs.chatwise.app/migrate-to-v26.html) (Electron rewrite, version format, Responses API change, MCP in Agent mode)
- [ChatWise docs — Proxy](https://docs.chatwise.app/proxy.html) (system proxy, PAC, built-in `ai-proxy` endpoints)
- [ChatWise homepage](https://chatwise.app/) and [pricing](https://chatwise.app/pricing) (Free vs Pro, $29 one-time, 7-day trial; checked 2026-12-20)
- [302.AI help — Add ChatWise](https://help.302.ai/docs/jie-ru-dao-ChatWise) and [Shannon docs — ChatWise](https://shannon-ai.com/zh/docs/api/integrations/chatwise) (API Base URL field name and `/v1` convention)
- [Poixe AI models](https://api.poixe.com/v1/models) and [Poixe pricing](https://poixe.com/pricing) (186 models, ~106 free, ×0.8, $5 minimum; checked 2026-12-20)
- Related on this blog: [Msty Studio custom model setup](/blog/posts/en/msty-custom-model/), [Big-AGI custom endpoint setup](/blog/posts/en/big-agi-custom-endpoint/), [TypingMind custom model setup](/blog/posts/en/typingmind-custom-model/)
