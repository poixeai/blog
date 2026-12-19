---
title: "AnythingLLM API Key Setup: Connect a Custom OpenAI-Compatible Endpoint (Poixe AI, 2026)"
pubDatetime: 2026-12-19T08:35:00Z
modDatetime: 2026-12-19T08:35:00Z
description: "Step-by-step AnythingLLM API key setup with the Generic OpenAI provider: Base URL https://api.poixe.com/v1, model IDs, context window, Max Tokens, Docker env vars, and fixes for the GenericOpenAI base path and 404 errors."
tags: [anythingllm, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/anythingllm-api-key-cover.png"
---

![AnythingLLM homepage (captured 2026-12-19)](../../../assets/images/blog/anythingllm-api-key-cover.png)

*AnythingLLM's homepage, captured 2026-12-19: MIT-licensed, 69.4k stars on GitHub (`Mintplex-Labs/anything-llm`), latest release v1.21.0.*

AnythingLLM is the self-hosted RAG app people install when they want to chat with their own PDFs without shipping them to a SaaS. It ships presets for OpenAI, Anthropic, Gemini and a dozen other vendors — but the option that matters if you use an API relay is one level down: **Generic OpenAI**. It connects AnythingLLM to any OpenAI-compatible `/v1` endpoint with just a Base URL, an API key and a model ID.

This guide uses Poixe AI (`https://api.poixe.com/v1`) as the backend; the same five fields work for any OpenAI-compatible gateway.

## What you need

| Item | Value |
|---|---|
| AnythingLLM | v1.21.0 (GitHub release, 2026-12-11) or newer |
| LLM provider | Generic OpenAI |
| Base URL | `https://api.poixe.com/v1` |
| API key | From the poixe.com dashboard |
| Cost model | Official list price × 0.8, $5 minimum top-up, ~106 free models |

## Why Generic OpenAI and not the OpenAI provider

The `OpenAI` provider is hard-wired to OpenAI's own host: it asks for a key and nothing else. `Generic OpenAI` is the wrapper meant for everything else. AnythingLLM's docs put a red caution box on it — "developer-focused, do not use unless you know what you are doing" — precisely because you supply every field yourself, including the context window and output limit, which the preset providers fill in for you.

![AnythingLLM docs, OpenAI (Generic) LLM page (captured 2026-12-19)](../../../assets/images/blog/anythingllm-api-key-2.png)

*The Generic OpenAI docs page, captured 2026-12-19. It documents the env vars and limits, but not the UI walkthrough.*

## Step by step

1. Open AnythingLLM and click **Settings** in the lower-left corner.
2. Under **AI Providers**, open **LLM**.
3. Set **LLM Provider** to `Generic OpenAI`.
4. Fill the five fields:

| Field | What to enter |
|---|---|
| Base URL | `https://api.poixe.com/v1` — the API root. Not `.../v1/chat/completions`, and no trailing slash |
| API Key | Your Poixe key (`sk-...`) |
| Model context window | The model's real context size. Leave unset and AnythingLLM assumes 4096 |
| Max Tokens | Output budget per request. Default is 1024 |
| Selected Model | Exact model ID, e.g. `deepseek-v4-flash`. If the dropdown doesn't populate, type the ID into the text field |

5. Go back to the home screen, create an empty **workspace**, open its settings and keep **Chat mode** on `Chat` for the first test.
6. Send a short prompt ("What is 17 plus 25?"). If an answer comes back, the connection is good — then upload a document.

Poixe implements `/v1/models` (185 model IDs on 2026-12-19), so the dropdown usually fills itself. A missing list almost always means the Base URL is wrong or the key is empty.

## Context window vs Max Tokens

These two fields are the cause of most "it works but answers are cut off" complaints, and the docs spell out the split:

- **Model context window** (`GENERIC_OPEN_AI_MODEL_TOKEN_LIMIT`) is the budget AnythingLLM uses when assembling the prompt plus chat history. Setting it higher does not enlarge the model — set it to the model's real context size. Unset, it falls back to 4096.
- **Max Tokens** (`GENERIC_OPEN_AI_MAX_TOKENS`) is the output limit sent with every chat and agent request. Default 1024. Setting it to `0` removes the field from the request entirely and lets the provider's own default apply; it does not disable generation or cap cost.

Some newer endpoints reject `max_tokens` and expect `max_completion_tokens`. Rather than editing code, set `GENERIC_OPEN_AI_MODEL_MAX_TOKEN_KEY` in the server environment and restart — it renames the request field, the value still comes from Max Tokens.

## Docker and environment variables

For a Compose or Docker deployment, the UI values map to env vars. AnythingLLM reads them at startup, so restart the container after changing them.

| Variable | Purpose |
|---|---|
| `LLM_PROVIDER` | `generic-openai` |
| `GENERIC_OPEN_AI_BASE_PATH` | Required. Must include `/v1`; the provider throws without it |
| `GENERIC_OPEN_AI_API_KEY` | Credential sent as the bearer token |
| `GENERIC_OPEN_AI_MODEL_PREF` | Exact model ID; the provider throws if none is set |
| `GENERIC_OPEN_AI_MODEL_TOKEN_LIMIT` | Prompt window, default 4096 |
| `GENERIC_OPEN_AI_MAX_TOKENS` | Output limit, default 1024 |
| `GENERIC_OPEN_AI_MODEL_MAX_TOKEN_KEY` | Rename the output-token field (e.g. `max_completion_tokens`) |
| `GENERIC_OPEN_AI_REPORT_USAGE` | `true` adds `stream_options.include_usage` to streaming requests, if the endpoint supports it |
| `GENERIC_OPEN_AI_CUSTOM_HEADERS` | Extra headers, `Name:value,Other:value2` |
| `GENERIC_OPENAI_STREAMING_DISABLED` | `true` turns streaming off for this provider |

## Embeddings: leave the built-in embedder alone

The Generic OpenAI LLM setting only covers chat. RAG ingestion uses a separate embedder: AnythingLLM's default embedder runs locally and requires no key. Poixe's `/v1/models` list (185 IDs, 2026-12-19) contains no embedding model IDs, so don't point the embedder at the same endpoint — keep the local default and only route chat through the relay. Streaming works normally; only disable it if your endpoint can't stream.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `GenericOpenAI must have a valid base path to use for the api` | `GENERIC_OPEN_AI_BASE_PATH` is unset (Docker/env mode) | Set it including `/v1`, restart |
| `GenericOpenAI must have a valid model set` | No model in the UI or `GENERIC_OPEN_AI_MODEL_PREF` | Pick or type a model ID |
| 404 on every chat request | Path is missing `/v1`, doubled (`/v1/v1`), or ends in `/chat/completions/` | Use `https://api.poixe.com/v1` exactly |
| Requests hit a doubled path | Trailing slash after `/v1` | Remove it |
| Replies stop around 1024 tokens | Max Tokens default | Raise Max Tokens |
| Streaming fails, non-streaming works | Endpoint doesn't support SSE | Set `GENERIC_OPENAI_STREAMING_DISABLED=true` |
| 400 complaining about `max_tokens` | Endpoint wants `max_completion_tokens` | Set `GENERIC_OPEN_AI_MODEL_MAX_TOKEN_KEY` |
| UI still shows the previous provider | Env vars are read at startup, or the workspace overrides the system LLM | Restart, check workspace chat settings |

## What it costs on Poixe

Poixe charges 80% of each vendor's list price, with a $5 minimum top-up and about 106 models currently free. Prices per million tokens, checked against Poixe's price feed on 2026-12-19:

| Model ID | List in / out | Poixe (×0.8) |
|---|---|---|
| `deepseek-v4-flash` | $0 / $0 | free |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `gpt-4o-mini` | $0.15 / $0.60 | $0.12 / $0.48 |
| `qwen3-235b-a22b` | $0.27 / $1.10 | $0.22 / $0.88 |
| `gemini-4-hydrogen` | $1.50 / $7.50 | $1.20 / $6.00 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |
| `claude-opus-5-5` | $4.00 / $20.00 | $3.20 / $16.00 |

For a document-QA workload, most of the monthly spend is the chat model re-reading retrieved chunks, not the one-off embedding pass, so pick the chat model accordingly. Related guides: [Open WebUI + OpenAI-compatible API](/blog/posts/en/open-webui-openai-api-setup/), [LobeHub custom provider](/blog/posts/en/lobehub-api-key/), [Poixe base URL reference](/blog/posts/en/poixe-base-url-guide/).

## Sources

- AnythingLLM docs, OpenAI (Generic) LLM: https://docs.useanything.com/setup/llm-configuration/cloud/openai-generic
- AnythingLLM docs, embedder overview: https://docs.useanything.com/setup/embedder-configuration/overview
- AnythingLLM source, `server/utils/AiProviders/genericOpenAi/index.js` (error strings, defaults, env vars): https://github.com/Mintplex-Labs/anything-llm/blob/main/server/utils/AiProviders/genericOpenAi/index.js
- AnythingLLM source, `frontend/src/components/LLMSelection/GenericOpenAiOptions/index.jsx` (field labels): https://github.com/Mintplex-Labs/anything-llm/blob/main/frontend/src/components/LLMSelection/GenericOpenAiOptions/index.jsx
- AnythingLLM GitHub repository, stars and latest release v1.21.0 (queried 2026-12-19): https://github.com/Mintplex-Labs/anything-llm
- Poixe AI docs: https://docs.poixe.com/ · pricing: https://poixe.com/pricing · model list: https://api.poixe.com/v1/models (queried 2026-12-19)
