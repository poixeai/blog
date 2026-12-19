---
title: "Msty Studio custom model setup: connect Poixe AI as an Open AI Compatible provider (2026)"
pubDatetime: 2026-12-19T14:05:00Z
modDatetime: 2026-12-19T14:05:00Z
description: "Msty Studio custom model setup in 2026: add an Open AI Compatible provider with Inference Endpoint https://api.poixe.com/v1, Fetch Models or Add Custom Model, workspaces and the /v1, 401/404 fixes explained."
tags: [msty, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/msty-custom-model-cover.png"
---

![Msty Studio's New Model Provider drawer: Provider, API Key, Add Custom Model and Save](../../../assets/images/blog/msty-custom-model-cover.png)

*Msty Studio 3.x's New Model Provider drawer — Provider, API Key, models and Save (official Msty docs screenshot).*

Msty Studio is a desktop client that runs local models (Ollama, llama.cpp, MLX) and online models side by side, with per-conversation model selection. It is bring-your-own-key: the app is free for personal, non-commercial use, and every hosted model call is billed by whoever issued the API key.

If you already pay for one aggregated API key, the whole setup is one provider entry. Here is the exact path through Msty Studio 3.x for Poixe AI, plus the two things that break most often: the `/v1` rule and the model picker.

## What you need

| Item | Value |
|---|---|
| Client | Msty Studio 3.x (desktop, macOS / Windows / Linux) |
| API key | Create one in the Poixe AI dashboard |
| Provider type | **Open AI Compatible** (not the built-in OpenAI entry) |
| Inference Endpoint | `https://api.poixe.com/v1` |
| Model IDs | Copy exact strings from `https://api.poixe.com/v1/models` |
| Poixe terms (checked 2026-12-19) | 186 models, ~106 free, official price × 0.8, $5 minimum top-up |

## Step 1: open the provider form

In Msty Studio, go to **Settings → Model Providers** and click **Add Provider**.

The provider list has two kinds of OpenAI entries. The plain **OpenAI** provider points at OpenAI's own host. Under the **OpenAI Compatible** heading, choose **Open AI Compatible** — that is the generic provider that accepts any base URL and any API key. Msty's docs describe it as the option for self-hosted gateways, private inference endpoints and "openai-compatible providers" in general.

One caveat from the official docs: "Some provider types and options require Aurum. The app marks restricted choices." Aurum is the paid license (below); if a choice is locked, the picker will tell you before you save.

## Step 2: fill the two required fields

| Field | What to enter |
|---|---|
| Name (optional at the bottom) | `Poixe AI` |
| API Key | Your Poixe key (`sk-...`) |
| Inference Endpoint | `https://api.poixe.com/v1` |

**Include the `/v1`.** Msty's docs say OpenAI-compatible providers want "the inference endpoint required by that service. Many use a base URL ending in `/v1`", and the external-server page repeats "often including `/v1`". Unlike clients that ask for a full `.../chat/completions` URL, Msty wants the base: it appends `/models` when you fetch models and `/chat/completions` when you chat. Enter `https://api.poixe.com`, and both requests hit paths that return 404. Enter `https://api.poixe.com/v1/chat/completions`, and you get doubled paths.

## Step 3: fetch models or add them by hand

Click **Fetch Models**. Msty calls `GET https://api.poixe.com/v1/models` with your key and lists everything Poixe serves — currently 186 IDs across Claude, GPT, Gemini, Grok, Qwen, DeepSeek and Kimi. Tick only the models you actually use; a long list slows down the model picker for no benefit.

If a model does not show up in the fetch result, click **Add Custom Model** and type the exact model ID from the `/v1/models` output, for example `claude-sonnet-5-5`, `gpt-6.3-astra` or `gemini-helium`. Msty's docs call this out as the fallback when model discovery is unavailable.

Give the connection a name, click **Save**, then open a conversation and pick one of the models from the selector.

## Step 4: manage the connection

- **Show in Model Selector** toggles whether a provider appears in the chat model picker.
- **Providers belong to workspaces.** If you use several workspaces, the provider form can copy or sync a connection to the others — otherwise you will only see the models in the workspace where you created it.
- Return to **Model Providers** to rotate the key, change the selected models or refresh the list.

## What it costs

Msty's own pricing page (2026-12-19): **Studio Free** is $0 forever for personal, non-commercial use (local and online models included), **Aurum Annual** is $149/user/year, **Aurum Lifetime** is $349/user, and the newer Go product is free during beta. The docs are explicit that "an Msty license does not supply a provider API key or include its usage charges."

On the Poixe side, the same key covers every model. List price is the vendor's official rate; Poixe bills 80% of it (checked 2026-12-19).

| Model ID | Official list (in / out per 1M) | Poixe (×0.8) |
|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `gemini-3.8-flash` | $0.75 / $3.75 | $0.60 / $3.00 |
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 |

## Troubleshooting

**404 on Fetch Models or chat.** The endpoint is wrong. It must be exactly `https://api.poixe.com/v1` — no `/chat/completions`, no trailing slash, and the `/v1` is mandatory.

**401 / unauthorized.** Paste the key again without quotes or spaces. Msty sends it as the API key header itself; do not add `Bearer` manually.

**Model list is empty but the key works.** Skip the fetch and use **Add Custom Model** with an exact ID from `https://api.poixe.com/v1/models` — a typo in a model ID is the usual cause of "model not found".

**Model is saved but missing in chat.** Check **Show in Model Selector** and make sure you are in the same workspace as the provider.

**A provider type is greyed out with an Aurum label.** That restriction is Msty's, not Poixe's; the generic Open AI Compatible provider is the way in without it.

## Sources

- [Msty Studio 3.x docs — Online Providers](https://docs.msty.ai/studio/v3/managing-models/online-providers) (Add Provider flow, Add Custom Model, `/v1` note, Aurum marking, workspaces; checked 2026-12-19)
- [Msty Studio 3.x docs — External Model Servers](https://docs.msty.ai/studio/v3/managing-models/external-servers) (OpenAI-compatible base URL guidance)
- [Msty Studio 3.x docs — Choose and Connect Models](https://docs.msty.ai/studio/v3/managing-models)
- [Msty Pricing](https://msty.ai/pricing/) (Studio Free / Aurum $149 per year / $349 lifetime, Go free beta; checked 2026-12-19)
- [Poixe AI models](https://api.poixe.com/v1/models) and [Poixe pricing](https://poixe.com/pricing) (186 models, ~106 free, ×0.8, $5 minimum; checked 2026-12-19)
- Related on this blog: [TypingMind custom model setup](/blog/posts/en/typingmind-custom-model/), [Cherry Studio Poixe AI setup](/blog/posts/en/cherry-studio-poixe-ai-setup/), [Poixe Base URL guide](/blog/posts/en/poixe-base-url-guide/)
