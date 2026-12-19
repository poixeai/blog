---
title: "Dify OpenAI-API-compatible setup: base URL, model fields and the 300-second timeout fix (2026)"
pubDatetime: 2026-12-19T02:15:00Z
modDatetime: 2026-12-19T02:15:00Z
description: "Dify's OpenAI-API-compatible plugin is how you plug a relay like Poixe AI into Dify. The fields that actually matter (API Base URL, completion mode, function calling, context size), the /v1 rule for embedding and rerank, and where the 300-second read timeout lives on a self-hosted install."
tags: [dify, api-gateway, troubleshooting, llm-api]
draft: false
ogImage: "../../../assets/images/blog/dify-openai-compatible-cover.png"
---

![Dify Add OpenAI-API-compatible model form](../../../assets/images/blog/dify-openai-compatible-cover.png)

*Dify's official OpenAI-API-compatible plugin README (captured 2026-12-19): Model Type, Model Name, API Key, API Base URL, Completion mode and context size are the fields that decide whether a relay works.*

Dify ships connectors for dozens of vendors, but an API relay or any OpenAI-compatible endpoint goes through one plugin: **OpenAI-API-compatible** (`openai_api_compatible`), listed on the Dify Marketplace. It is the generic adapter — nothing is auto-discovered, you declare each model by hand, and a wrong field usually shows up later as a cryptic error rather than at save time. Here is the setup we use with Poixe AI, the fields worth getting right, and the 300-second timeout that catches everyone on self-hosted installs.

## What the plugin covers, and how to add a model

One plugin handles five model types: **LLM**, **Rerank**, **Text Embedding**, **Speech2text** and **TTS**. Install it from the Marketplace (or **Integrations > Model Provider > Install model providers**), then add a custom model on the provider card and fill its credentials. Dify validates the credentials with a live request before making the provider available, so a wrong key or URL fails at the form, not in production. Dify's docs also note that only the workspace owner and admins can manage providers, and that API keys are stored encrypted.

![Dify docs, Environment Variables](../../../assets/images/blog/dify-openai-compatible-2.png)

*Dify docs, Environment Variables (captured 2026-12-19): PLUGIN_DAEMON_TIMEOUT defaults to 600.0. The plugin's own 300-second read timeout lives in a different `.env`, covered below.*

## Fields that decide whether it works

| Field | What to enter | Why it matters |
|---|---|---|
| Model Type | `LLM` | The same plugin also serves Rerank, Text Embedding, Speech2text and TTS; add one custom model per type |
| Model Name | Exact ID from `GET /v1/models`, e.g. `deepseek-flash`, `claude-sonnet-5-5` | Relay IDs are hyphenated, not dotted: `claude-sonnet-5.5` does not exist there |
| API Key | Your Poixe token | Dify sends it as a Bearer token |
| API Base URL | `https://api.poixe.com/v1` | For LLMs; the plugin appends `/chat/completions` or `/responses`. Some releases label the field "API endpoint URL" |
| Completion mode | `Chat` | `Completion` targets the legacy `/completions` endpoint |
| Model context size | The model's real window — `1000000` for `deepseek-flash` | Required field; the default 4096 silently cuts long prompts |
| Upper bound for max tokens | e.g. `8192`, or the model's max output | Caps a single response |
| Function calling | `Tool Call` or `Function Call` | Set to `Not Support` and an Agent will never call tools |
| Vision Support | `Support` for vision models such as `deepseek-flash` | Otherwise image blocks are rejected |
| API Type | `Chat Completions API (/chat/completions)` or `Responses API (/responses)` | Provider-level switch; pick Responses when a model needs native web search |
| Token parameter name | `Auto`, `max_tokens` or `max_completion_tokens` | Auto-detection can guess wrong on newer models |
| Enable request metadata | `Enabled` (optional, off by default) | Adds `x-dify-app-id` and `x-dify-user-id` headers so a gateway can attribute spend per app |

Two rules from the plugin's own README are easy to miss. First, **non-LLM model types append the API version internally**: Text Embedding, Rerank, STT and TTS want the bare host (`https://api.poixe.com`) instead of `/v1`, or the request goes to `/v1/v1`. Second, `Thinking Mode Support` has to be declared for reasoning models — "Both Modes" exposes the thinking toggle.

After saving, go to **Default Models** (top right of the provider page) and set **System Reasoning Model** — plus Embedding, Rerank, STT or TTS where you use them. Apps and nodes that do not pick a model fall back to these, and an empty default breaks the matching feature.

## The 300-second timeout

The error looks like this, in an LLM node's run log:

```text
[models] Connection Error, HTTPConnectionPool(host='...', port=1234): Read timed out. (read timeout=300)
```

or wrapped in a plugin error:

```text
Run failed: [openai_api_compatible] Error: PluginInvokeError: {"args":{},"error_type":"ConnectionError","message":"HTTPConnectionPool(host='...', port=1234): Read timed out."}
```

That `300` is not set in Dify's main `docker/.env`. It comes from the plugin's own `.env`: the repository's `.env.example` ships `MAX_REQUEST_TIMEOUT=300` and `MAX_INVOCATION_TIMEOUT=300`, and several GitHub threads confirm that raising Dify's variables changes nothing. A request passes through several limits, and the smallest one wins:

| Limit | Default | Where it is set |
|---|---|---|
| Plugin read timeout, `MAX_REQUEST_TIMEOUT` | 300 s | The plugin's own `.env` (in the plugin folder), not `docker/.env` |
| `MAX_INVOCATION_TIMEOUT` | 300 s | Same plugin `.env` |
| `PLUGIN_DAEMON_TIMEOUT` | 600.0 s | Dify API service (`docker/.env`) |
| `PLUGIN_MAX_EXECUTION_TIMEOUT` | 600 s | Plugin daemon; keep equal to the value above |
| `GUNICORN_TIMEOUT` | 360 s | Dify API service; long-lived SSE connections need it |
| `APP_MAX_EXECUTION_TIME` | 3600 s | Whole app run |
| `NGINX_PROXY_READ_TIMEOUT` | 3600 s | Dify's bundled Nginx |

On a self-hosted Docker install, the fix reported in Dify discussion #35246 is to open `docker/volumes/plugin_daemon/cwd/langgenius/<openai_api_xxxx folder>/`, copy `.env.example` to `.env`, raise `MAX_REQUEST_TIMEOUT` and `MAX_INVOCATION_TIMEOUT`, and restart with `docker compose down && docker compose up -d`. For workflow or SSE runs cut off later, raise `PLUGIN_DAEMON_TIMEOUT` and `PLUGIN_MAX_EXECUTION_TIMEOUT` together, plus `GUNICORN_TIMEOUT` if needed. On Dify Cloud you cannot change any of these — shorten the prompt or pick a faster model.

## The ceiling that is not Dify's

Raising Dify's limits does not raise your provider's. Poixe's main endpoint sits behind Cloudflare with a **120-second forced timeout**; when it fires you get an HTML page rather than JSON, which in Dify surfaces as a failed run or a stream that ends with no message. Its docs list secondary endpoints on bare metal without the CDN cap (around 600 seconds) for long streaming requests, so put one of those in **API Base URL** for long generations, keep streaming on, and cap **Upper bound for max tokens**. A faster model also helps: at 8 折, `deepseek-flash` costs $0.24 per 1M input tokens at peak.

## Sources

- Dify official plugin repo, OpenAI-API-compatible README — https://github.com/langgenius/dify-official-plugins/tree/main/models/openai_api_compatible
- Dify plugin `.env.example` (MAX_REQUEST_TIMEOUT / MAX_INVOCATION_TIMEOUT) — https://github.com/langgenius/dify-official-plugins/blob/main/models/openai_api_compatible/.env.example
- Dify Docs, Model Providers (self-hosted) — https://docs.dify.ai/en/self-host/use-dify/workspace/model-providers
- Dify Docs, Environment Variables — https://docs.dify.ai/en/self-host/deploy/configuration/environments
- Dify GitHub Discussion #35246, persistent 300 s read timeout — https://github.com/langgenius/dify/discussions/35246
- Dify GitHub Issue #1705, PluginInvokeError read timeout — https://github.com/langgenius/dify-official-plugins/issues/1705
- Dify Marketplace, OpenAI-API-compatible — https://marketplace.dify.ai/plugins/langgenius/openai_api_compatible
- Poixe AI Docs, Base URL (120-second CDN timeout) — https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI model list — https://api.poixe.com/v1/models
- Poixe AI pricing — https://poixe.com/pricing
