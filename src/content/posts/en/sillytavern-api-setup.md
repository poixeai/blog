---
title: "SillyTavern Custom API Setup: Poixe AI Base URL, Models and Common Fixes (2026)"
pubDatetime: 2026-12-19T07:05:00Z
modDatetime: 2026-12-19T07:05:00Z
description: "Step-by-step SillyTavern custom API setup: connect Chat Completion to any OpenAI-compatible endpoint, use https://api.poixe.com/v1, pick models from /v1/models, and fix CHAT COMPLETION API NOT FOUND and status check errors."
tags: [sillytavern, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/sillytavern-api-setup-cover.png"
---

![SillyTavern on GitHub — 36.9k stars, latest release 1.19.1](../../../assets/images/blog/sillytavern-api-setup-cover.png)

*SillyTavern's GitHub repository (captured 2026-12-19): 36,911 stars, AGPL-3.0, latest release 1.19.1.*

SillyTavern is the most popular frontend for chatting with LLMs — 36.9k stars on GitHub, and it started as a power-user layer over local text generators. The part people miss: SillyTavern's **Custom (OpenAI-compatible)** connection works with any OpenAI-schema endpoint, so you are not limited to OpenRouter, OpenAI or a GPU in your basement. A relay like Poixe AI plugs straight in with one base URL and one key.

This guide walks through the exact fields, the model IDs that actually show up in the dropdown, and the errors that trip people up.

## What you need

| Item | Value |
|---|---|
| SillyTavern | Latest release (1.19.1 on GitHub as of 2026-12-19) |
| API type | Chat Completion |
| Chat Completion Source | Custom (OpenAI-compatible) |
| Endpoint URL | `https://api.poixe.com/v1` |
| API key | From poixe.com dashboard |
| Cost model | Official list price × 0.8, $5 minimum top-up, ~106 free models |

## Step-by-step: connect SillyTavern to Poixe AI

1. Open SillyTavern and click the **API Connections** icon (the plug in the top bar).
2. Set **API** to `Chat Completion`.
3. Set **Chat Completion Source** to `Custom (OpenAI-compatible)`.
4. Paste the endpoint URL: `https://api.poixe.com/v1`. Do **not** append `/chat/completions` — SillyTavern adds the path itself, and the SillyTavern docs explicitly warn against it.
5. Paste your Poixe API key into the API Key field.
6. Open the **Available Models** dropdown. Because Poixe implements `/v1/models`, the list is populated automatically (185 models on 2026-12-19 — check `/v1/models` for the current list).
7. Tick **Bypass API status check** if SillyTavern shows a warning even though requests work, then click **Test Message** to send a one-line prompt.

That is the whole setup. If the test message comes back, you are done.

## Which models to pick

Poixe carries 180+ models across OpenAI, Anthropic, Google, DeepSeek, Moonshot and Qwen, and charges 80% of official list prices. For SillyTavern sessions — long chats, character cards, group chats — the practical choices:

| Model ID | Good for | Notes |
|---|---|---|
| `deepseek-v4-flash` | Everyday roleplay, long context | Cheap, fast, strong at following character cards |
| `kimi-k3` | Long sessions, Chinese and English | Long context, steady tone |
| `gemini-3.5-flash` | Fast replies, image-aware prompts | Handles vision input |
| `qwen3-235b-a22b` | Chinese-first chats | Strong general Chinese writing |
| `gpt-4o-mini` | Cheap baseline | Stable classic option |
| `claude-haiku-4-5` | Natural prose | Cheapest Claude tier |

Model IDs change; the dropdown reads `/v1/models` live, and you can always type an ID manually if it is missing. Around 106 of the models on the platform are free to try, which makes it easy to test a character card before topping up.

## Common errors and fixes

### "CHAT COMPLETION API NOT FOUND"

Almost always the endpoint URL. This is the exact failure a Reddit user hit after following an LLM's advice to paste `.../v4/chat/completions/` into SillyTavern. Use the base URL ending in `/v1` only: `https://api.poixe.com/v1`.

It also happens if you pick the wrong **Chat Completion Source** — for a generic relay it must be `Custom (OpenAI-compatible)`, not the OpenAI, OpenRouter or Claude preset, which each apply their own path and auth rules.

### Connection turns green but no models appear

If `/v1/models` cannot be read, the dropdown stays empty. Type the model ID into the manual field instead. Poixe's `/v1/models` is public, so an empty list usually means a typo in the URL or a network block between you and `api.poixe.com`.

### Status check warning on a working endpoint

The docs cover this one: check **Bypass API status check** to silence the warning while keeping the connection. Use **Test Message** to confirm the endpoint actually answers.

### Role-alternation / prompt format errors

Some models refuse prompts with two consecutive user messages or multiple system messages. SillyTavern's **Prompt Post-Processing** setting fixes it: `Merge consecutive messages from the same role` first, then `Semi-strict` or `Strict` if the provider still complains. The docs list five levels, from no processing to strict alternation.

### Requests time out at 120 seconds

The Poixe gateway enforces a 120-second request timeout and can return an HTML error page instead of JSON when it hits. In SillyTavern, lower the maximum response length, trim the number of messages sent as context, and avoid giant summarize-then-continue tricks mid-reply. If you see the HTML page, SillyTavern will report a JSON parse error — the real cause is the timeout, not your settings.

### Key rejected (401)

Check that you copied the full key and used the Poixe key, not a key from another platform. Keys are tied to the account balance; a key on a zero-balance account gets rejected even if it looks valid.

## Is a relay the right backend for SillyTavern?

SillyTavern itself only speaks the OpenAI schema here, so the quality of your backend decides how good the RP feels. A relay like Poixe makes sense when you want one key across Gemini, DeepSeek, Kimi, Qwen and Claude tiers, don't want to manage credit cards for five vendors, and want to A/B test character cards across models without reconfiguring the frontend. If you already pay for a specific vendor's subscription, the Custom connection works against their OpenAI-compatible endpoint too — the switches above are the same.

Related guides: [Poixe base URL reference](/blog/posts/en/poixe-base-url-guide/), [OpenRouter vs Poixe 2026](/blog/posts/en/openrouter-vs-poixe-ai-2026/), [free models on Poixe](/blog/posts/en/106-of-186-models-are-free-what-poixe-free-tier-covers/).

## Sources

- SillyTavern docs, Chat Completions / Custom OpenAI-compatible endpoint: https://docs.sillytavern.app/usage/api-connections/openai/
- SillyTavern GitHub repository (stars and release, queried 2026-12-19): https://github.com/SillyTavern/SillyTavern
- SillyTavern docs source, `Usage/API_Connections/openai.md`: https://github.com/SillyTavern/SillyTavern-Docs/blob/main/Usage/API_Connections/openai.md
- Reddit r/SillyTavernAI, "GLM direct API not working" thread (endpoint suffix error): https://www.reddit.com/r/SillyTavernAI/comments/1qcep9h/feeling_dumb_glm_direct_api_not_working/
- Poixe AI docs: https://docs.poixe.com/ · pricing: https://poixe.com/pricing · model list: https://api.poixe.com/v1/models (queried 2026-12-19)
