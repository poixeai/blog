---
title: "Big-AGI custom endpoint setup: connect Poixe AI as an OpenAI-compatible service (2026)"
pubDatetime: 2026-12-19T15:05:00Z
modDatetime: 2026-12-19T15:05:00Z
description: "Big-AGI custom endpoint setup in 2026: add an OpenAI-compatible service with API Endpoint https://api.poixe.com/v1, scan 186 models, turn on Direct Connection, set context and price overrides for models Big-AGI does not recognise."
tags: [big-agi, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/big-agi-custom-endpoint-cover.png"
---

![Big-AGI homepage: Multi-Model, Zero Latency, Maximum Control](../../../assets/images/blog/big-agi-custom-endpoint-cover.png)

*Big-AGI's homepage (screenshot, 2026-12-19). The app is bring-your-own-key: one key per AI service, billed by the provider.*

Big-AGI is an open-source, multi-model chat workspace that runs on API keys you own. You add a provider, paste a key, and its models join the picker; several models can answer one question side by side, and Big-AGI itself takes no cut of token usage.

That makes it a natural front end for an aggregated key. Here is the exact path through the 2026 docs to plug in Poixe AI as a custom OpenAI-compatible endpoint, plus the two settings that trip people up: **Direct Connection** and model metadata.

## What you need

| Item | Value |
|---|---|
| Client | [app.big-agi.com](https://app.big-agi.com/) (hosted Free / Pro) or self-hosted Open (MIT) |
| Service type | **OpenAI** (reused as a custom OpenAI-compatible service) |
| API Endpoint | `https://api.poixe.com/v1` |
| API key | Your Poixe key (`sk-...`) |
| Model IDs | Exact strings from `https://api.poixe.com/v1/models` |
| Poixe terms (checked 2026-12-19) | 186 models, ~106 free, official price × 0.8, $5 minimum top-up |

## Step 1: create an extra OpenAI service

In the add-service menu, **OpenAI** creates the first OpenAI service. To point that slot at a gateway, Big-AGI reuses the same entry rather than adding a "custom provider" type.

Once one OpenAI service exists, the entry shows a small **Add** button (tooltip: *Add another OpenAI-compatible service*). Press it and a copy appears as **OpenAI #2**, **#3**, and so on — click the label to rename it, up to 32 characters. Up to ten copies can exist side by side, each with its own endpoint, key, name and route. That means you can keep the real OpenAI key in one slot and a gateway in another without them overwriting each other.

## Step 2: fill the endpoint and key

Open the new service and turn on the **Advanced** toggle; **API Endpoint** is the required field behind it.

| Field | What to enter |
|---|---|
| API Endpoint | `https://api.poixe.com/v1` |
| API Key | Your Poixe key (`sk-...`) |
| Name / label | `Poixe AI` |
| Direct Connection | On, if you want the browser to call Poixe directly (see Step 4) |

A key is optional for OpenAI-compatible endpoints in general — Big-AGI only requires one when the host is OpenAI's own — but Poixe needs its key, so paste it. Unlike some clients, Big-AGI is forgiving about the URL shape: a trailing `/v1/` is kept as typed, another version like `/api/v2` is used as is, and a pasted `.../v1/chat/completions` is trimmed back to the `/v1` base. It then appends `/chat/completions`, `/responses`, `/models`, `/images/generations`, `/audio/speech` itself. Still, enter the plain base URL and skip the guesswork.

![Big-AGI docs page: Connect any OpenAI-compatible endpoint, with the API Endpoint rules table](../../../assets/images/blog/big-agi-custom-endpoint-2.png)

*Big-AGI's official docs for custom endpoints: how the API Endpoint field is normalised (screenshot, 2026-12-19).*

## Step 3: scan the models

Press **Models**. Big-AGI calls `GET https://api.poixe.com/v1/models` with your key and whatever the endpoint returns joins the model list — 186 IDs on 2026-12-19, spanning Claude, GPT, Gemini, Grok, Qwen, DeepSeek and Kimi. No strict validation is applied, so fields from other dialects do not break the scan.

One quirk worth knowing: a custom endpoint rarely publishes context windows, prices or capability flags. Models Big-AGI does not recognise arrive as `? [<id>]` with an assumed context window and maximum output, and no price. That does not stop them working — you just correct the numbers yourself. Open the gear on the model, go to **More... → Show Overrides**, and set context window, max output and price (each with a Reset). For example, `gemini-helium` is 1M-context material on Google's side, so an assumed default is probably too small for long documents.

## Step 4: decide how requests are routed

**Direct Connection** is the setting that matters for Chinese and gateway setups.

- **Off (default):** the request goes from the Big-AGI edge server to your endpoint. Your key is still the only credential used — the deployment's own key is never substituted — but the Big-AGI server must be able to reach the host.
- **On:** the request leaves your browser straight to the endpoint, with the key stored in the browser. The endpoint must allow CORS from the web app.

Poixe answers the browser preflight: a 2026-12-19 `OPTIONS https://api.poixe.com/v1/models` with `Origin: https://big-agi.com` returned `204` with `access-control-allow-origin` echoing the origin and `access-control-allow-methods: POST, OPTIONS, GET, PUT, DELETE`. So Direct Connection is a valid option on the hosted app. If you self-host Big-AGI Open behind a firewall or inside a company network, Direct Connection is effectively required, because the hosted servers obviously cannot reach an office-only host.

## What it costs

Big-AGI is explicit that there are two bills and only one is theirs ([tiers](https://big-agi.com/docs/choose-version), checked 2026-12-19):

| Tier | Price | What you get |
|---|---|---|
| Open | Free, MIT licence, you host it | Full core, new models first, no account or sync |
| Free | $0 on big-agi.com | Hosted app on your keys, account only |
| Pro | $10.99/month | Cloud backup, sync across devices (1 GB), 90-day deleted chat recovery, email support |
| Business | Contact sales | Teams |

Big-AGI never meters, caps or takes a cut of model usage. The token bill comes from whoever issued the API key — in this setup, Poixe.

Poixe bills at 80% of the vendor's official list price (checked 2026-12-19). A sample of models reachable through the same key:

| Model ID | Official list (in / out per 1M) | Poixe (×0.8) |
|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `gemini-3.8-flash` | $0.75 / $3.75 | $0.60 / $3.00 |
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 |

About 106 of the 186 IDs are free, which is useful for `? [id]` testing: try a free model first to confirm the endpoint and key before switching to paid ones.

## Troubleshooting

**Model list is empty or the scan fails.** Re-check the API Endpoint. Use `https://api.poixe.com/v1` — no `/chat/completions` suffix, no trailing slash. Then confirm the key is the Poixe key and not an OpenAI one; each OpenAI copy keeps its own key.

**"Key and access" error.** Per the docs, the key must come from each provider's developer console rather than a consumer chat subscription. A Poixe key looks like `sk-...` and is created in the dashboard.

**Direct Connection works in one place and not another.** With it on, the browser makes the call and the endpoint's CORS policy decides. With it off, Big-AGI's servers make the call and the endpoint's reachability decides. Pick the route that matches where the endpoint lives.

**Models answer but context feels short, or no cost is shown.** That is the unrecognised-model default. Set context window, max output and price overrides on the model gear.

**Need more than one gateway.** You get up to ten OpenAI-compatible copies; rename them so the model picker stays readable.

## Sources

- [Big-AGI docs — Connect any OpenAI-compatible endpoint](https://big-agi.com/docs/connect-custom-endpoints) (add-service flow, up-to-ten copies, API Endpoint rules, model overrides, Direct Connection, gateway notes; checked 2026-12-19)
- [Big-AGI docs — Connect Models](https://big-agi.com/docs/connect-models) and [Direct Connection](https://big-agi.com/docs/feature-direct-connection)
- [Big-AGI docs — Free, Pro, or your own instance](https://big-agi.com/docs/choose-version) (tiers, Pro $10.99/mo, billing model)
- [Big-AGI homepage](https://big-agi.com/) and [GitHub repo](https://github.com/enricoros/big-AGI)
- [Poixe AI models](https://api.poixe.com/v1/models) and [Poixe pricing](https://poixe.com/pricing) (186 models, ~106 free, ×0.8, $5 minimum; checked 2026-12-19)
- Related on this blog: [Msty Studio custom model setup](/blog/posts/en/msty-custom-model/), [TypingMind custom model setup](/blog/posts/en/typingmind-custom-model/), [Poixe Base URL guide](/blog/posts/en/poixe-base-url-guide/)
