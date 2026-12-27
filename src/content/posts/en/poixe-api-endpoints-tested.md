---
title: "Poixe AI API endpoints tested: three text protocols answer 200, embeddings, audio, images and batch return 404 (December 28, 2026)"
pubDatetime: 2026-12-27T16:20:00Z
modDatetime: 2026-12-27T16:20:00Z
description: "One plain sk- key, 16 requests to api.poixe.com on 2026-12-28: /v1/models lists 188 IDs, chat/completions, responses, messages and the Gemini generateContent route return 200, while /v1/models/<id>, embeddings, audio/speech, images/generations, moderations, rerank, batches, files, count_tokens and input_tokens all return 404 page not found. What to use instead for each gap."
tags: [poixe, api-gateway, openai-compatible, endpoints, troubleshooting]
draft: false
ogImage: "../../../assets/images/blog/poixe-api-endpoints-tested-cover.png"
---

![Poixe AI docs page "Text API Protocol Compatibility" listing four text protocols: Chat Completions, Responses, Anthropic Messages, Google Gemini Content](../../../assets/images/blog/poixe-api-endpoints-tested-cover.png)

*Poixe's API reference lists four text protocols on one base URL and says it does not convert between them. Screenshot of docs.poixe.com, 2026-12-28.*

A relay is easy to evaluate on price and hard to evaluate on surface area. Before you port an app, the question is which of the OpenAI endpoints actually exist behind the key: chat works obviously, but does `embeddings`? `audio/speech`? `batches`?

We sent 16 requests to `https://api.poixe.com` with an ordinary `sk-` token between **00:05 and 00:12 CST on December 28, 2026** (16:05–16:12 UTC, December 27). Every call was a single non-streaming request with tiny output. Here is what came back.

## The results

| Request | Result |
|---|---|
| `GET /v1/models` | 200, 188 model IDs |
| `GET /v1/models/<id>` (e.g. `/v1/models/gpt-4o-mini`) | 404 page not found |
| `POST /v1/chat/completions` (`gpt-4o-mini`) | 200 in 1.4 s |
| `POST /v1/responses` (`gpt-4o-mini`) | 200 in 2.5 s |
| `POST /v1/messages` (`claude-sonnet-5-5`, `x-api-key`) | 200 in ~1 s |
| `POST /v1beta/models/gemini-3.8-flash:generateContent` | 200 in 3.1 s |
| `GET /v1beta/models` | 404 page not found |
| `POST /v1/embeddings` | 404 page not found |
| `POST /v1/moderations` | 404 page not found |
| `POST /v1/audio/speech` | 404 page not found |
| `POST /v1/images/generations` (`nano-banana`) | 404 page not found |
| `POST /v1/rerank` | 404 page not found |
| `POST /v1/batches` | 404 page not found |
| `GET /v1/files` | 404 page not found |
| `POST /v1/messages/count_tokens` | 404 page not found |
| `POST /v1/responses/input_tokens` | 404 page not found |
| `POST /v1/tokenize` | 404 page not found |

So the working surface is: the model list plus four text routes. Everything else is a plain Go-style `404 page not found` body, not a JSON error object, which tells you the route itself is not registered rather than a model or parameter being rejected.

## Why: the catalogue has no non-text models

`/v1/models` on December 28 returned 188 IDs. The only non-chat entries are eight image models: `gemini-3-pro-image`, `gemini-3-pro-image-preview`, `gemini-3.1-flash-image`, `gemini-3.1-flash-image-preview`, `gemini-2.5-flash-image`, `nano-banana`, `nano-banana-2` and `nano-banana-pro`. There is no embedding, rerank, moderation, speech or video ID in the list, so a missing endpoint is consistent with the catalogue rather than an oversight in routing.

That also explains the image case. `/v1/images/generations` is 404, and sending `nano-banana` to `/v1/chat/completions` returns 400 with a system-generated message: `nano-banana is not allowed for provider default under relay format openai_completions`. Image models on Poixe are reached through the Gemini Content route (`/v1beta/models/<id>:generateContent` with an `x-goog-api-key` header), which is also the route that answered our text call to `gemini-3.8-flash` in 3.1 seconds. Note that `GET /v1beta/models` is 404 as well — the Gemini list endpoint is not exposed, so use `/v1/models` for the catalogue.

## Small differences between the text routes

- **`model` in the response is not always what you sent.** Chat Completions returned `"model": "gpt-4o-mini-2024-07-18"` — the resolved snapshot — while Responses echoed `"gpt-4o-mini"`. Anthropic Messages returned `"model": "anthropic/claude-sonnet-5.5"`, a provider-prefixed name that is not the ID you called. Do not match on that field.
- **Some Claude models were overloaded, not broken.** At 00:05 CST, `claude-haiku-5-5` and `claude-haiku-4-5` returned 503 `This model is currently under heavy load. Please switch to another model or try again later.` while `claude-sonnet-5-5` answered normally. That 503 is documented; retry or switch the ID before assuming your key or base URL is wrong.
- **No token-counting route on either protocol.** Both `/v1/messages/count_tokens` and `/v1/responses/input_tokens` are 404, so count locally (tiktoken or the Provider's tokenizer) and read `usage` from the actual response.
- **Account APIs reject a normal key.** `GET https://sys.poixe.com/api/account` with the same `sk-` token returned 401: `Unauthorized: service key (sk-) detected. Access to system APIs requires a system key (sys-).` Account, token and channel endpoints live in a separate system API surface with a different token type.

## What to use instead

| If you need | Options |
|---|---|
| Embeddings / rerank | Another provider or a local model — the Poixe catalogue has no embedding IDs |
| Audio (TTS, transcription) | Another provider; there is no speech endpoint or audio model ID |
| Images | Gemini Content route with the image model ID and `x-goog-api-key` |
| Batch | Loop requests yourself (the 50% batch discount is a provider feature, not a Poixe route) |
| Moderation | Do it client-side or on the provider's own API |
| Token counts | Local tokenizer, then confirm against `usage` |

## The base URLs you can point those routes at

Poixe documents three tiers of base URL, all sharing the same tokens and protocols:

| Endpoint | URL | Features / limit |
|---|---|---|
| Primary | `https://api.poixe.com/` | Cloudflare CDN, high availability, **120-second forced timeout** |
| Secondary (2 nodes) | `api-eu-central-1-dc8.poixe.com`, `api-eu-central-1-dc15.poixe.com` | Bare metal, no CDN, ~600-second theoretical limit, single point each |
| Backup (2 nodes) | `de-fsn-std.api-px.com`, `nl-ams-cn.api-px.com` | For mainland-carrier blocks; DE for throughput, NL for routing |

If a long reasoning request or slow tool chain dies at around 120 seconds, that is the CDN limit, not a model limit — move that workload to a secondary or backup host.

![Poixe AI docs "Base URL" page showing the primary endpoint https://api.poixe.com/ and its 120-second forced timeout](../../../assets/images/blog/poixe-api-endpoints-tested-2.png)

*The Base URL page: three tiers of host, same tokens, different timeout and availability. Screenshot of docs.poixe.com, 2026-12-28.*

One caveat on all of the above: this is a single test window. A 404 on December 28 tells you what the key answers today, not what Poixe will never ship. The retest cost is four curl calls, so check before you rebuild an architecture around it.

## Sources

- Poixe AI docs, Text API Protocol Compatibility: https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe AI docs, Base URL (primary, secondary, backup endpoints and the 120-second timeout): https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI docs, differences from official APIs: https://docs.poixe.com/en/api-reference/introduction/differences/overview
- Poixe AI docs, model overload error: https://docs.poixe.com/en/api-reference/introduction/errors/common/model-overloaded
- Live requests to `https://api.poixe.com`, 2026-12-28 00:05–00:12 CST (16:05–16:12 UTC, Dec 27): `GET /v1/models` (188 IDs), `/v1/chat/completions`, `/v1/responses`, `/v1/messages`, `/v1beta/models/gemini-3.8-flash:generateContent`, plus the 404 routes listed above
- Poixe pricing (8.0 折, top-ups from $5): https://poixe.com/pricing
