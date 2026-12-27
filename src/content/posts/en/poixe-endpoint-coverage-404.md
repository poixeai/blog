---
title: "OpenAI-compatible endpoint coverage on one relay: 4 protocols answer, 24 other OpenAI paths are a plain-text 404 (December 2026)"
pubDatetime: 2026-12-27T04:30:00Z
modDatetime: 2026-12-27T04:30:00Z
description: "We sent requests to 24 OpenAI and Anthropic endpoint paths on api.poixe.com: embeddings, moderations, audio, images, files, batches, fine-tuning, rerank, count_tokens, /v1/me and more all return 404 page not found in plain text, before auth. Four text protocols, /v1/models and two billing endpoints are what actually exists."
tags: [api-gateway, openai-api, embeddings, api-design, poixe]
draft: false
ogImage: "../../../assets/images/blog/poixe-endpoint-coverage-404-cover.png"
---

![Poixe Docs, Protocol Compatibility page: Protocols at a glance, four protocol cards](../../../assets/images/blog/poixe-endpoint-coverage-404-cover.png)

*Screenshot: docs.poixe.com, API Reference → Protocol Compatibility. The four cards are the whole surface: Chat Completions, Responses, Anthropic Messages, Gemini Content. Captured 2026-12-27.*

Point an existing OpenAI SDK at a relay and the first thing that breaks is rarely the model. It is the helper endpoint you forgot about — `client.embeddings.create()`, a file upload, a `/v1/me` call in a health check. On `api.poixe.com` those come back as `404 page not found`, plain text, with no JSON and no request ID.

I mapped it on **December 27, 2026 (12:02–12:08 CST)** with 30+ requests: 24 named endpoint paths plus three control paths.

## What exists

| Path | Method | Status | Notes |
| :--- | :--- | :--- | :--- |
| `/v1/chat/completions` | POST | 200 | OpenAI Chat Completions |
| `/v1/responses` | POST | 200 | use `max_output_tokens`, not `max_tokens` |
| `/v1/messages` | POST | route exists | 400 without a key; 503 `model_overloaded` when Claude was busy |
| `/v1beta/models/{id}:generateContent` | POST | 200 | Google Gemini Content, `x-goog-api-key` |
| `/v1/models` | GET | 200 | no API key needed; trailing slash also fine |
| `/dashboard/billing/usage` | GET | 200 | cumulative spend in cents, `/v1` prefix also works |
| `/dashboard/billing/subscription` | GET | 200 | stub object |

## What is a 404

Every path below returned HTTP 404, `content-type: text/plain`, body exactly `404 page not found`:

| Group | Paths tested |
| :--- | :--- |
| Embeddings | `POST /v1/embeddings` |
| Moderation | `POST /v1/moderations` |
| Audio | `POST /v1/audio/speech`, `POST /v1/audio/transcriptions` |
| Images | `POST /v1/images/generations` |
| Files & batches | `GET/POST /v1/files`, `GET/POST /v1/batches`, `POST/GET /v1/fine_tuning/jobs` |
| Rerank | `POST /v1/rerank` |
| Token counting | `POST /v1/messages/count_tokens`, `POST /v1/responses/input_tokens` |
| Single model | `GET /v1/models/gpt-5.2` |
| Account & usage | `GET /v1/me`, `GET /v1/user`, `GET /v1/usage`, `GET /v1/credits`, `GET /v1/credits/balance`, `GET /v1/organization/projects` |
| Billing extras | `GET /dashboard/billing/credit_grants`, `GET /dashboard/billing/credit_balance` |
| Other | `GET /v1/models:deprecations` |

That is 24 named paths, all identical from the outside.

## How to tell a router 404 from a real error

Four checks make the diagnosis quick, and all four point at the router rather than at a model:

- **No auth is demanded.** `POST /v1/embeddings` with no headers and with a valid key returns the same plain-text 404. Compare `POST /v1/chat/completions` without a key: **400** with a JSON body, `poixe-error-source: system` and a `poixe-request-id`.
- **A fake path looks identical.** `POST /v1/foo` returns the same bytes, so does `POST /embeddings` without the version segment. If your error body is the Go default string, the request never reached Poixe's own error handling.
- **No Poixe headers.** Real errors carry `poixe-request-id`; these 404s carry only `content-type: text/plain`.
- **Error bodies never say "unknown model".** A missing model is a 400 (`The model you requested is unknown`); a missing endpoint is a 404. Two different layers.

Poixe's docs already have a page for this class of response — "Unformatted Errors": errors where the body "may not be JSON, but plain text". They describe HTML gateway pages and timeouts; a hard 404 on an unsupported route falls in the same bucket for a client: you must handle non-JSON responses or your SDK will raise a parse error instead of a useful message.

![Poixe Docs, Unformatted Errors page: response body may not be JSON, but plain text or an HTML page](../../../assets/images/blog/poixe-endpoint-coverage-404-2.png)

*Screenshot: docs.poixe.com, API Reference → Error handling → Unformatted Errors. The docs warn about plain-text bodies from the client↔system path; the 404s above are exactly that. Captured 2026-12-27.*

## What to do instead

| You wanted | What the relay gives you |
| :--- | :--- |
| Embeddings for RAG | Nothing. `text-embedding-3-small` with a valid key is a 404. Call a second provider or run a local embedding model. |
| Image generation | Not through `/v1/images/generations`. Gemini image models (`nano-banana`, `nano-banana-pro`, `nano-banana-2`) are called over the Gemini Content protocol. |
| Speech in / out | No `/v1/audio/*` routes at all. |
| PDF or file analysis | No uploads: send the bytes inline (base64) inside the chat request. |
| Token counting | No server-side counter. Use a local tokenizer and trust `usage` in the response. |
| Batch discount | No `/v1/batches`. Concurrency is cheap instead: our rate-limit test fired 2,845 requests in eight minutes with no 429s. |
| Single-model lookup | Fetch `/v1/models` and search it; the list shuffles order and stamps `created` with "now". |

## Small print worth knowing

- `/v1/responses` rejects `max_tokens` with `Unknown parameter: 'max_tokens'` (an upstream 400, flagged `poixe-error-source: upstream`). Use `max_output_tokens`.
- The auth error is a **400**, not a 401 — including for the billing endpoints. Code that branches on 401 for "bad key" will miss it.
- `GET /v1/models/` with a trailing slash is fine; `GET /v1/dashboard/billing/usage/trailing` is a 404.

## Sources

- Poixe Docs, Protocol Compatibility (four text protocols): https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe Docs, Unformatted Errors (plain-text responses): https://docs.poixe.com/en/api-reference/introduction/errors/unformatted
- Poixe Docs, Errors overview and System errors: https://docs.poixe.com/en/api-reference/introduction/errors/overview
- Endpoint probes, 2026-12-27 12:02–12:08 CST on `https://api.poixe.com` (24 named paths + 3 controls, with and without a key)
- Poixe pricing and free tier summary: https://poixe.com/pricing
