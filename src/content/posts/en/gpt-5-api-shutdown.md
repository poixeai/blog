---
title: "GPT-5 API shutdown: what broke on December 11, the replacement map and the GPT-4o deadline (2026)"
pubDatetime: 2026-12-17T16:15:00Z
modDatetime: 2026-12-17T16:15:00Z
description: "OpenAI shut down gpt-5, gpt-5-mini, gpt-5-nano, gpt-5-pro, o3 and o3-pro in the API on 11 December 2026. Here is the replacement map, the GPT-4o/4.1 deadline on 14 January 2027, and why relays still list the old IDs."
tags: [openai, gpt-5, api-migration, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gpt-5-api-shutdown-cover.png"
---

![OpenAI Developers deprecations page — Upcoming deprecations table showing the Jan 14, 2027 shutdown of gpt-4o and gpt-4.1](../../../assets/images/blog/gpt-5-api-shutdown-cover.png)

*OpenAI Developers, Deprecations page, captured 2026-12-18 (CST). The same page now lists the GPT-5 and o3 rows under Past deprecations.*

If your code still sends `gpt-5`, `gpt-5-mini`, `gpt-5-nano`, `gpt-5-pro`, `o3` or `o3-pro`, that call has been answered with a 404 since **11 December 2026**. OpenAI announced the retirement on 11 June 2026 and moved the six rows from "Upcoming deprecations" to "Past deprecations" on the docs page. Below is the migration map, the next two deadlines, and one detail that trips people up when they call through a relay.

## What shut down on 11 December 2026

| Retired model ID | Recommended replacement |
|---|---|
| `gpt-5`, `gpt-5-2025-08-07` | `gpt-6.2-sol` |
| `gpt-5-mini`, `gpt-5-mini-2025-08-07` | `gpt-6.1-terra` |
| `gpt-5-nano`, `gpt-5-nano-2025-08-07` | `gpt-6-luna` |
| `gpt-5-pro`, `gpt-5-pro-2025-10-06` | `gpt-6.2-sol` with `reasoning.mode: pro` (Responses API) |
| `o3`, `o3-2025-04-16` | `gpt-6.2-sol` |
| `o3-pro`, `o3-pro-2025-06-10` | `gpt-6.2-sol` with `reasoning.mode: pro` (Responses API) |

Fine-tuned versions follow the same shutdown date as their base model. OpenAI's page also says a retirement that only covers ChatGPT or Codex does not set an API shutdown date — this is an API change only.

Two of the six are not a one-line find-and-replace. Both Pro models map to `gpt-6.2-sol`, but only with `reasoning.mode` set to `pro` in the **Responses API**. Swapping the model name in a Chat Completions call is not the same move.

## The next deadlines: GPT-4o and GPT-4.1 on 14 January 2027

The same deprecations page lists four more families up for shutdown on **14 January 2027**, all mapping to `gpt-6-luna`:

| Shutdown date | Affected models | Replacement |
|---|---|---|
| 14 Jan 2027 | `gpt-4o`, `gpt-4o-2024-08-06`, `gpt-4o-2024-11-20` | `gpt-6-luna` |
| 14 Jan 2027 | `gpt-4o-mini`, `gpt-4o-mini-2024-07-18` | `gpt-6-luna` |
| 14 Jan 2027 | `gpt-4.1`, `gpt-4.1-2025-04-14` | `gpt-6-luna` |
| 14 Jan 2027 | `gpt-4.1-mini`, `gpt-4.1-mini-2025-04-14` | `gpt-6-luna` |

Two other dates sit close by: `tts-1`, `tts-1-hd` and `gpt-4o-mini-tts` go on **6 January 2027** (replacement `gpt-realtime-2.1-mini`), and the realtime/audio models go on **20 January 2027**. If your product has been sitting on GPT-4o since 2025, January is the month to move.

## The self-serve fine-tuning API is gone too

OpenAI's page confirms the self-serve fine-tuning API and the Fine-tuning tab in the dashboard shut down on **15 December 2026**, ahead of the original 6 January 2027 cutoff for new jobs. Endpoints under `/v1/fine_tuning` now return **HTTP 410**, including `/jobs` and its subpaths, checkpoint permission routes, `/alpha/graders/run`, `/alpha/graders/validate`, and `/model_limits`. Job history is no longer available. Fine-tuned models you already have can still be listed and used for inference until their base model shuts down.

![OpenAI deprecations page — Update to OpenAI's self-serve fine-tuning section with the HTTP 410 endpoint table and the Dec 15, 2026 date](../../../assets/images/blog/gpt-5-api-shutdown-2.png)

*The fine-tuning section of the same page, captured 2026-12-18 (CST).*

## How to find every affected model ID before it breaks

OpenAI's own guidance is short and practical:

- Call `GET /v1/models` (or retrieve a single model) and read the `shutdown_date` field. `null` means no shutdown has been announced. A date means you have a deadline.
- Search your code, CI scripts, eval assertions and prompt configs for the exact model IDs — nested references included. Searching for "gpt-5" also matches newer names like `gpt-5.6`, so check exact strings.
- Before moving production traffic, run representative tasks on the old and new model and compare quality, latency and cost per successful task. If the old model is already gone, use saved outputs and timings as the baseline.

## What this looks like through an aggregator

A practical detail if you call OpenAI models through a gateway: the model list a relay returns does not update the moment OpenAI switches something off. On **18 December 2026 (CST)** the Poixe AI `/v1/models` endpoint returned 185 models and still contained legacy IDs such as `gpt-5`, `gpt-5-mini`, `gpt-5-nano`, `o3`, `o3-mini`, `gpt-4o` and `gpt-4.1` — next to the replacements `gpt-6.2-sol`, `gpt-6.1-terra` and `gpt-6-luna`.

Being on the list is not the same as being served by OpenAI's own API any more. For anything new, pick the current GPT-6 IDs and keep the legacy ones out of fresh code. On Poixe, model billing is the vendor's list price multiplied by the platform discount — the docs use 8.0 折 (20% off) as their example — top-ups start at $5, the OpenAI-compatible base URL is `https://api.poixe.com/v1`, and the Anthropic Messages base URL is `https://api.poixe.com` without `/v1`. One key covers Claude, GPT, Gemini and DeepSeek models, so a migration is a model-ID change, not a new account.

## Sources

- OpenAI Developers, Deprecations: https://developers.openai.com/api/docs/deprecations (read 2026-12-18 CST)
- OpenAI API reference, Models (list / retrieve, `shutdown_date`): https://developers.openai.com/api/reference/resources/models/methods/list
- Poixe AI model list: https://api.poixe.com/v1/models (read 2026-12-18 CST, 185 models)
- Poixe AI docs, pricing: https://docs.poixe.com
- Poixe AI pricing page: https://poixe.com/pricing
