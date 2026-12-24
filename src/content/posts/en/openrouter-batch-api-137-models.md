---
title: "OpenRouter Batch API at 137 models: half-price async runs, a 7-minute median, and when batch still isn't the cheapest (December 2026)"
pubDatetime: 2026-12-24T12:30:00Z
modDatetime: 2026-12-24T12:30:00Z
description: "OpenRouter's Batch API now covers 137 models from 13 providers and has processed 984.6M requests at a 7.0-minute median. What changed since the September beta, where the 50% discount does not apply, what batch can't do (ZDR, web search), and a cost table for a 10M-in / 2M-out job on Claude Sonnet 5.6: batch vs sync vs an 8.0 折 relay."
tags: [openrouter, batch-api, api-gateway, pricing, claude]
draft: false
ogImage: "../../../assets/images/blog/openrouter-batch-api-137-models-cover.png"
---

![OpenRouter blog: Scaling Batch API — reliable and half-price inference at scale](../../../assets/images/blog/openrouter-batch-api-137-models-cover.png)

*OpenRouter's Batch API update, published 12/21/2026, captured 2026-12-24.*

OpenRouter published a progress report on its Batch API on December 21: 137 models from 13 providers, more than 500M requests a month, a 7.0-minute median turnaround, and a stack of production features that were missing when the product entered beta in September. If you have an overnight job — evals, classification, document extraction, embeddings — the half-price batched endpoint is now a real option, not a demo. Whether it beats a real-time relay depends on the job.

## The numbers OpenRouter published

- **984.6M requests and 3.10T tokens** processed since the September beta.
- **517.4M requests in the last 30 days** — 53% of all-time volume.
- **8.3× weekly growth**, from 22.5M requests in launch week to 187.1M the week of November 30; peak of 51.96M requests in one day.
- **7.0-minute median turnaround** across 2.31M batches from November 22 to December 20 — 89.7% finished in under an hour, 73.7% under 10 minutes. The promise is a 24-hour window; most jobs come back long before it.
- **46.5% of batch input tokens** over the last 30 days were served from the prompt cache.

## What was added since the September beta

The original batch flow was submit-and-poll with one giant inline response. Since then OpenRouter added:

- **Signed webhooks** (`callback_url`) fired on `completed`, `failed`, `expired` or `cancelled`;
- **Cursor-paginated results** at `GET /api/v1/batches/{id}/results`;
- **Cancellation** (`POST /api/v1/batches/{id}/cancel`, OpenAI and Google Vertex jobs, enabled per organization) and **deletion** of stored batch data;
- **Multimodal inputs**: base64 files and audio, public image and video URLs, YouTube URLs, images for enterprise accounts;
- **Bulk image generation and speech-to-text** batch variants.

![OpenRouter Batch API docs: the Key facts table with price, size, turnaround, results and data retention rules](../../../assets/images/blog/openrouter-batch-api-137-models-2.png)

*OpenRouter's Batch API docs, captured 2026-12-24: 50% pricing, 200 MB inline per batch, 24-hour window (96 hours on some Vertex jobs), results deleted after 30 days.*

The mechanics are worth reading before you build: up to 200 MB inline in the JSON body (no JSONL upload), one model and one endpoint per batch, 24-hour completion window on most providers (Google Vertex can take up to 96 hours), and results matched back by `custom_id`.

## Pricing: 50% off, with exceptions

Batch requests are typically billed at 50% of the model's standard per-token price, and the blog shows how it stacks with prompt caching on a 1,000-ticket classification job on Claude Sonnet 5.6 ($2 / $10 per million):

| Mode | Input / output rate | Total cost | Savings vs uncached sync |
|---|---|---|---|
| Standard sync (uncached) | $2.00/M / $10.00/M | $19.89 | — |
| Batch API | $1.00/M / $5.00/M | $9.94 | 50.0% |
| Batch + prompt caching (97.9% hit) | $0.05/M cached + $1.00/M in / $5.00/M out | $1.21 | 93.9% |

A few components are excluded from the discount: web search calls bill at standard rates, prompt-cache rates vary by model, some image models charge per image, and xAI image generation has no batch discount. One third-party audit of 94 listed batch models (i10X News, December 23) found 17 that do not deliver the full 50% on both input and output, and six open-weight models whose batch input price is higher than their live inference price — so check the model page before assuming half price.

There is also a purchase fee on the money itself: OpenRouter charges 5.5% ($0.80 minimum) on card credit purchases and 5% on crypto, on top of pass-through model pricing.

## What batch still can't do

From the docs' limitations table, the ones most likely to bite:

- **No Zero Data Retention.** Batch keeps data for 30 days, so it cannot run where your privacy settings require ZDR.
- **No OpenRouter web search** (`:online` / the web plugin) — use a provider's own search tool on a supported model.
- **US infrastructure only** — no regional data residency.
- **No audio output on Chat Completions, no image edits**, no inline audio in transcription batches; base64 images and video other than YouTube are sync-only.
- **Cancellation is limited** to OpenAI and Google Vertex jobs, and on providers other than OpenAI a cancelled batch returns no results — finished requests are still charged.
- **Cost is pre-authorized**: if the estimate exceeds your balance, submission returns `402`.

## Batch vs sync vs a relay: a 10M-in / 2M-out job on Claude Sonnet 5.6

The same job on different routes, list prices checked 2026-12-24 (Sonnet 5.6 official $2 input / $10 output per million tokens; Poixe AI sells it at 8.0 折, i.e. $1.60 / $8.00):

| Route | Input | Output | Total |
|---|---|---|---|
| Anthropic, sync (list) | $20 | $20 | **$40** |
| Anthropic Message Batches (50%) | $10 | $10 | **$20** |
| OpenRouter Batch (50%) | $10 | $10 | **$20** (+5.5% card fee ≈ $21.10) |
| OpenRouter sync (pass-through) | $20 | $20 | **$40** (+5.5% fee ≈ $42.20) |
| Poixe AI relay, sync (8.0 折) | $16 | $16 | **$32** |

The conclusion is uncomfortable for relays: on a job that can wait 24 hours and has no cacheable prefix, batch's 50% cut beats an 8.0 折 (20% off) relay on the same model. Batch wins harder when a shared system prompt can be cached — $1.21 versus $19.89 in OpenRouter's example — and it wins on sheer volume, since one call can carry 200 MB of requests.

A relay still wins everywhere batch cannot go: interactive coding agents, anything needing results in seconds, jobs that rely on prompt caching across live sessions, requests paired with web search or ZDR, and workloads where the model is not offered as a batch variant. Poixe AI does not sell a batch endpoint — its docs list synchronous chat, Messages and Responses calls plus a Recoveries API for pulling back timed-out responses — so the real choice for bulk work is "cheap async at half list price" versus "real-time at 8.0 折".

## Who should switch

- **Evals and labelling at night**: batch, with explicit prompt caching marked on the shared prefix.
- **Document extraction over a backlog**: batch; base64 PDFs and audio are supported inline.
- **Coding agents, chat, anything user-facing**: sync. Neither OpenRouter batch (24-hour window) nor a relay's batch-less API changes that.
- **Privacy-sensitive data under ZDR**: sync only on OpenRouter; check whether your relay handles the data the way you need.

## Sources

- OpenRouter Blog, Scaling Batch API: reliable and half-price inference at scale (12/21/2026): https://openrouter.ai/blog/announcements/batch-api-update
- OpenRouter Docs, Batch API — key facts, pricing, limitations: https://openrouter.ai/docs/guides/features/batch-api
- OpenRouter FAQ — credit purchase fees (5.5% card / 5% crypto) and pass-through pricing: https://openrouter.ai/docs/faq
- i10X News, batch pricing audit of 94 models (December 23, 2026): https://i10x.ai/news/ai-batch-api-pricing-openrouter-open-weight-models-cost-more
- Anthropic, Batch processing (50% pricing): https://platform.claude.com/docs/en/build-with-claude/batch-processing
- Poixe AI Docs, Claude Code / Anthropic Messages base URL: https://docs.poixe.com/en/use-cases/code/claude-code
- Poixe AI Docs, Recoveries: https://docs.poixe.com/en/api-reference/extension-api/recoveries/overview
- Poixe AI pricing (8.0 折, $5 minimum top-up): https://poixe.com/pricing
