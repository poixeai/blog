---
title: "Jan AI API server: run a local OpenAI-compatible endpoint on port 1337 (and route it to 185 cloud models)"
pubDatetime: 2026-12-18T19:20:00Z
modDatetime: 2026-12-18T19:20:00Z
description: "Jan Desktop ships with a Local API Server on http://127.0.0.1:1337/v1 serving /v1/models, /v1/chat/completions and an Anthropic-compatible /v1/messages. How to start it, the local-model prerequisite, every server setting, and how to add Poixe AI as a custom provider."
tags: [jan, local-api, openai-compatible, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/jan-ai-api-server-cover.png"
---

![Jan Docs: Local API Server page with the Settings UI screenshot](../../../assets/images/blog/jan-ai-api-server-cover.png)

*Jan Docs' Local API Server page (screenshot, 2026-12-19): Settings > Local API Server with Start Server, default model, server status and log.*

Jan is an open-source desktop chat app (janhq/jan, latest release v0.8.8). Somewhere along the way it also grew a **built-in OpenAI-compatible API server** — the same app that hosts local llama.cpp or MLX models can hand them to scripts, SDKs and agents over HTTP at `http://127.0.0.1:1337/v1`. That is what people mean by "Jan AI API server", and it is a much cheaper way to get an OpenAI-style endpoint than standing up vLLM on a GPU box.

Here is how it works according to Jan's docs on December 19, 2026, including the prerequisite that trips people up.

## Start the server

1. Download or import a local model into Jan first — a llama.cpp model, or an MLX model on Apple Silicon.
2. Open **Settings > Local API Server** and pick a model under **Default Model Local API Server**.
3. Click **Start Server**. Jan reuses an already-loaded model if one is running; otherwise it loads the default model before starting.
4. Wait for **Server Status** to show the server running. The default base URL is `http://127.0.0.1:1337/v1`.

The prerequisite is the one people miss: **the server needs a local model Jan can load in order to start.** Once it is running, it can also route requests to configured remote or custom providers — but those providers do not replace the local-model startup requirement, and requests routed to them are not offline or confined to your computer. On macOS both engines need Apple Silicon: the bundled llama.cpp engine does not load models on Intel Macs as of v0.8.5, and MLX requires Apple Silicon too.

## Server settings that matter

Configuration lives behind the **Configuration** button:

| Setting | Default | Notes |
|---|---|---|
| Server host | `127.0.0.1` | Local only. `0.0.0.0` exposes it to your LAN — use with caution |
| Server port | `1337` | Any free port works |
| API prefix | `/v1` | `/` serves endpoints at the root; clearing the field resets it to `/` |
| API key | empty | Any string. If set, every request needs `Authorization: Bearer <key>`. The docs advise against leaving it empty on `0.0.0.0` |
| Trusted hosts | empty | Hostnames allowed to reach the server, an extra layer if exposed |
| Request timeout | not stated | Seconds the server waits for the local model; raise it for large models on slow hardware |

## Endpoints

| Endpoint | What it does |
|---|---|
| `GET /v1/models` | Lists models currently loaded or available in Jan |
| `POST /v1/chat/completions` | OpenAI-style chat; supports streaming, tool calling, multi-turn |
| `POST /v1/messages` | Anthropic-compatible Messages endpoint; Jan translates to its internal format, use the `x-api-key` header |
| `POST /v1/responses` | Coming soon, per the docs |

A quick check with curl:

```bash
curl http://127.0.0.1:1337/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -d '{"model":"YOUR_MODEL_ID","messages":[{"role":"user","content":"Hello"}]}'
```

Point the OpenAI SDK at the same address (`base_url="http://127.0.0.1:1337/v1"`), and it behaves like any OpenAI-compatible endpoint. Jan's docs also show Claude Code wired to the local `/v1/messages` endpoint, so an Anthropic-only client can talk to a local model too.

## Add cloud models to the same server

Jan's local server can front remote providers as well. In **Settings > Model Providers**, click **Add Provider (+)** and pick the **API format** your endpoint speaks:

- **OpenAI-compatible** (default) — vLLM, Ollama, LiteLLM, and most third-party relays.
- **Anthropic-compatible** — endpoints exposing the Anthropic Messages API.

Fill in a provider name, the **Base URL** (it must include the version path — `http://localhost:8000/v1`, not `http://localhost:8000`; trailing slashes are stripped), and an API key (required; for keyless local servers the docs suggest any placeholder such as `sk-no-key`). Jan tries to fetch the model list from `{base_url}/models` when you save; if the endpoint doesn't expose it, add model IDs by hand. Capabilities such as tools or vision are not detected automatically and must be set per model.

![Jan Docs: Custom Endpoints, API format and Add Custom Provider dialog](../../../assets/images/blog/jan-ai-api-server-2.png)

*Jan Docs' Custom Endpoints page (screenshot, 2026-12-19): the OpenAI-compatible vs Anthropic-compatible choice, and the fields for adding a gateway such as Poixe AI.*

For a relay like Poixe AI, that means: API format **OpenAI-compatible**, Base URL `https://api.poixe.com/v1`, your Poixe token. Its `/v1/models` returned 185 models on December 18, 2026 (about 106 free), billing at 8 折 off official list prices with a $5 minimum top-up. Once saved, those models show up in Jan alongside your local ones — and requests to the local API server can be routed to them, so scripts and SDKs keep one base URL while you mix local and cloud models.

## Advanced settings and quick troubleshooting

Three toggles sit under Advanced Settings. **Execute Tools on Server** is off by default: when enabled, MCP tool calls triggered through `/v1/chat/completions` run server-side instead of being returned to the client to dispatch — leave it off if your app handles tool execution itself. **CORS** is on by default for browser apps; turn it off for scripts only. **Verbose Server Logs** is on by default, which is what you want when debugging.

The documented failure modes are short: the server fails to start when no local model is selected; `Connection refused` means it is not running or the host/port is wrong; `401 Unauthorized` means the Bearer key is missing or wrong; `404` usually means the `model` ID in the body does not match any model in Jan, or the URL is missing the API prefix. A CORS error in a browser means the CORS toggle is off.

## When this set-up makes sense

- You have a small script, chatbot or IDE plugin that only speaks OpenAI and you want a local endpoint without extra infrastructure.
- You want a privacy-friendly default (local model) with the option to fall back to cloud models for hard requests.
- You need an Anthropic-compatible `/v1/messages` endpoint for a tool that expects one — Jan serves that from the same port.

Two caveats: remote requests leave your machine (the offline promise only holds for local models), and with the server bound to `0.0.0.0` the API key and trusted hosts become your only protection. Keep it on `127.0.0.1` unless another device genuinely needs it.

## Sources

- [Jan Docs — Local API Server](https://docs.jan.ai/desktop/api-server) (checked 2026-12-19)
- [Jan Docs — API Reference](https://docs.jan.ai/desktop/api-preference) (endpoints, SDK usage, Claude Code)
- [Jan Docs — Custom Endpoints](https://docs.jan.ai/desktop/remote-models/custom-endpoint) (API formats, Base URL rules, model fetch)
- [janhq/jan GitHub releases](https://github.com/janhq/jan/releases) (v0.8.8, 2026-10-28)
- [Poixe AI models](https://api.poixe.com/v1/models), [Poixe pricing](https://poixe.com/pricing), [Poixe free models](https://poixe.com/products/free) (checked 2026-12-18)
- Related on this blog: [Open WebUI OpenAI API setup](/blog/posts/en/open-webui-openai-api-setup/), [Cherry Studio + Poixe AI](/blog/posts/en/cherry-studio-poixe-ai-setup/), [Poixe Base URL guide](/blog/posts/en/poixe-base-url-guide/)
