---
title: "Which model actually answers: 48 Poixe model IDs mapped to response.model and upstream provider (December 2026)"
pubDatetime: 2026-12-27T05:25:00Z
modDatetime: 2026-12-27T05:25:00Z
description: "102 chat-completions requests against api.poixe.com on 2026-12-27: 48 IDs answered, 47 returned 503 model_overloaded, 7 returned 400. Bare aliases resolve to dated snapshots (gpt-4o → gpt-4o-2024-11-20), gpt-5.6 now answers as gpt-5.6-sol, deepseek-v4-flash is served by deepseek-flash, and 8 GPT-6.x IDs come from a cli2api upstream."
tags: [api-gateway, model-versions, openai, testing, poixe]
draft: false
ogImage: "../../../assets/images/blog/poixe-model-id-version-map-cover.png"
---

![Poixe Docs, Specifying a Model Provider (Routing): provider/base_model prefix examples](../../../assets/images/blog/poixe-model-id-version-map-cover.png)

*Screenshot: docs.poixe.com, Models & Pricing → Specify Provider. A prefix pins the upstream (`openai/gpt-4o`, `azure/gpt-5.2`); no prefix means default routing. Captured 2026-12-27.*

Send `"model": "gpt-4o"` to a relay and the reply does not come back saying `gpt-4o`. It comes back saying `gpt-4o-2024-11-20`, with a `poixe-balancer-provider: azure` header. That is fine for chat, and annoying the moment you log model names for cost attribution, caching or reproducibility.

So on **December 27, 2026 (13:00–13:20 CST)** I sent one tiny request to each of **102 model IDs** on `api.poixe.com` — `"Reply OK."`, `max_tokens: 8` (or `max_completion_tokens: 8` for the GPT-5/6 family) — and recorded three things per call: the HTTP status, the `model` field in the response, and the `poixe-processed-model` / `poixe-balancer-provider` response headers.

Result: **48 answered 200, 47 returned 503 `model_overloaded`, 7 returned 400.**

## What the answers look like

| Requested ID | `response.model` | `poixe-balancer-provider` |
| :--- | :--- | :--- |
| `gpt-4o` | `gpt-4o-2024-11-20` | azure |
| `gpt-4o-mini` | `gpt-4o-mini-2024-07-18` | azure |
| `gpt-4o-2024-08-06` | `gpt-4o-2024-08-06` | openai |
| `gpt-4.1` | `gpt-4.1-2025-04-14` | azure |
| `gpt-4.1-mini` | `gpt-4.1-mini-2025-04-14` | azure |
| `gpt-4.1-nano` | `gpt-4.1-nano-2025-04-14` | azure |
| `gpt-5` | `gpt-5-2025-08-07` | azure |
| `gpt-5.1` | `gpt-5.1-2025-11-13` | azure |
| `gpt-5.2` | `gpt-5.2-2025-12-11` | openai |
| `gpt-5.4` | `gpt-5.4-2026-03-05` | azure |
| `gpt-5.4-mini` | `gpt-5.4-mini-2026-03-17` | azure |
| `gpt-5.5` | `gpt-5.5-2026-04-24` | azure |
| `gpt-5.5-2026-04-23` | `gpt-5.5-2026-04-23` | openai |
| `gpt-5.6` | `gpt-5.6-sol` | openai |
| `gpt-5.6-sol` | `gpt-5.6-sol-2026-07-09` | azure |
| `gpt-5.6-luna` | `gpt-5.6-luna` | cli2api |
| `gpt-6.3-astra` | `gpt-6.3-astra` | cli2api |
| `gpt-oss-120b` | `openai/gpt-oss-120b` | groq |
| `o3-mini` | `o3-mini-2025-01-31` | azure |
| `deepseek-v4-flash` | `deepseek-flash` | deepseek |
| `deepseek-v4-pro` | `deepseek-v4-pro` | deepseek |
| `gemini-4-neon` | `gemini-4-neon` | google |
| `gemini-2.5-flash` | `gemini-2.5-flash` | google |
| `qwen-plus` | `qwen-plus` | aliyun |

Among the 48 successes the provider header split like this: **azure 13, google 13, cli2api 8, openai 6, aliyun 4, deepseek 3, groq 1.** `poixe-processed-model` equalled `response.model` in all 48 — one field is a copy of the other.

## Five things that are easy to get wrong

**1. Bare OpenAI names are aliases to dated snapshots.** 17 of the 48 answers came back with a different name than the one requested, and every single one is an OpenAI or DeepSeek alias: `gpt-4o` → `gpt-4o-2024-11-20`, `gpt-5` → `gpt-5-2025-08-07`, `gpt-5.2` → `gpt-5.2-2025-12-11`, `o3-mini` → `o3-mini-2025-01-31`. If you need the same weights next week, request the dated ID.

**2. `gpt-5.6` does not serve `gpt-5.6-terra`.** Today the bare alias answered as **`gpt-5.6-sol`** (openai), while `gpt-5.6-sol` itself answered as the snapshot `gpt-5.6-sol-2026-07-09` (azure). Both `gpt-5.6-luna` and `gpt-5.6-terra` are separate IDs served by `cli2api`.

**3. An alias and its dated twin can sit on different upstreams — and different snapshots.** `gpt-5.5` returned `gpt-5.5-2026-04-24` via azure. The dated ID in `/v1/models` is `gpt-5.5-2026-04-23`, which answers as itself from openai. Same model family, two build dates, two providers, one prefix apart.

**4. `deepseek-v4-flash` is gone — it is now `deepseek-flash`.** DeepSeek's own pricing page says the legacy names are still accepted but served by DeepSeek-V4.1-Flash-1214 at the Flash price; the relay confirms it, and both IDs come back from upstream `deepseek`. Same for the paid snapshots: if your code branches on `response.model == "deepseek-v4-flash"`, it will never be true again.

**5. `gpt-oss-120b` gets a namespace back from the upstream.** You request `gpt-oss-120b`, the answer is `openai/gpt-oss-120b` from groq. Poixe's Model Naming page publishes the mapping table — under `chutes` and `groq`, `gpt-oss-120b` maps to `openai/gpt-oss-120b`, and under `chutes`, `deepseek-r1` maps to `deepseek-ai/DeepSeek-R1`. The reply shows the upstream's real ID, not the alias you sent.

![Poixe Docs, Model mapping configuration: chutes, aliyun and groq map base_model to the upstream's real ID, e.g. gpt-oss-120b to openai/gpt-oss-120b](../../../assets/images/blog/poixe-model-id-version-map-2.png)

*Screenshot: docs.poixe.com, API Reference → Model Naming → Provider Model Mapping. The `groq` block maps `gpt-oss-120b` to `openai/gpt-oss-120b` — the exact string the API returned in our test. Captured 2026-12-27.*

## The 7 IDs that returned 400

| IDs | Message | Read it as |
| :--- | :--- | :--- |
| `gpt-6` | `The model you requested is unknown. Please choose another model.` | listed in `/v1/models` today, not callable on chat completions |
| `gpt-5-codex`, `gpt-5.1-codex`, `gpt-5.3-codex`, `gpt-5.4-pro`, `gpt-5.4-pro-2026-03-05`, `gpt-5.5-pro` | `Model <id> is not allowed for provider default under relay format openai_completions.` | blocked on the default route in this protocol, not missing |

A separate, friendlier 400 is the `max_tokens` one: sending `max_tokens` to any GPT-5/6 model returns `Unsupported parameter: 'max_tokens' is not supported with this model. Use 'max_completion_tokens' instead.` All ten GPT-5/6 IDs returned 200 as soon as I switched the field.

That `gpt-6` row is the uncomfortable one: it is in the 188-ID `/v1/models` list, it is not a typo, and it fails with an `unknown model` error whose `source` is `system`.

## The 47 IDs that returned 503

Every Claude ID I tried (15), every Grok ID (7), every Kimi ID (4), the o-series (`o1`, `o3`, `o4-mini` and dated variants), `gpt-3.5-turbo`, `gpt-4`, `gpt-4-turbo`, `gpt-4o-2024-05-13`, the Doubao pair, `qwen3-235b-a22b`, `qwen3-coder-480b-a35b-instruct`, `qwen-turbo`, `qwen-max-latest`, `qwq-plus` and `gemini-3.6-flash` all came back **503 `model_overloaded`** — "This model is currently under heavy load. Please switch to another model or try again later."

One asymmetry is worth noting: `gpt-5-2025-08-07` returned 503 while the alias `gpt-5` answered 200 and reported itself as `gpt-5-2025-08-07`, in the same 20-minute window. So a 503 on a dated snapshot does not mean the weights are down — it means the pool behind that exact ID is busy.

## What to put in your logs

- **Log `response.model` and `poixe-balancer-provider`, not the model you sent.** The request side tells you your intent; the response side tells you whose bill and whose snapshot produced the tokens.
- **Pin dated IDs** (`gpt-4o-2024-11-20`, `gpt-5.2-2025-12-11`) when you need stability, and expect them to be the IDs that get shut down first — OpenAI's deprecations page already puts several of them on **January 14, 2027**.
- **Retry 503, do not rewrite the request.** It is a capacity signal, not a schema error.
- **Use the provider prefix** (`azure/gpt-5.2`, `google/gemini-2.5-flash`) when a provider matters; Poixe's docs warn that the price can differ between default routing and a pinned provider.

Everything above is a December 27 snapshot of a list that shuffles: `/v1/models` came back with the same 188 IDs on two calls an hour apart, but order and `created` timestamps change every call. Re-run the probe before you hard-code anything. `https://api.poixe.com/v1` with an API key is all you need — 188 model IDs, 8.0 折 of list price, top-up from $5, plus a free `:free` suffix for smoke tests.

## Sources

- Poixe Docs, Model Naming (structure, provider prefix, Provider Model Mapping): https://docs.poixe.com/en/api-reference/introduction/model-naming
- Poixe Docs, Specifying a Model Provider (Routing): https://docs.poixe.com/en/docs/models-pricing/provider-routing
- DeepSeek API Docs, Models & Pricing (`deepseek-flash` served by V4.1-Flash-1214, legacy names accepted): https://api-docs.deepseek.com/quick_start/pricing
- OpenAI API deprecations (dated snapshot shutdown dates): https://developers.openai.com/api/docs/deprecations
- Probe: 102 `POST /v1/chat/completions` requests, 2026-12-27 13:00–13:20 CST, `https://api.poixe.com`; `max_tokens: 8` (`max_completion_tokens` for GPT-5/6 and o-series), prompt "Reply OK."
- Poixe model list: https://api.poixe.com/v1/models (188 IDs, 2026-12-27 13:00 CST)
