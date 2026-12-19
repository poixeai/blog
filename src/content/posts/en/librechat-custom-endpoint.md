---
title: "LibreChat custom endpoint: add Poixe AI or any OpenAI-compatible API in librechat.yaml (2026)"
pubDatetime: 2026-12-19T09:06:00Z
modDatetime: 2026-12-19T09:06:00Z
description: "Add a custom OpenAI-compatible endpoint in LibreChat: the librechat.yaml block, .env key, Docker mount, models.fetch, and fixes for an endpoint that does not show up or returns 401."
tags: [librechat, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/librechat-custom-endpoint-cover.png"
---

![LibreChat GitHub repository page (captured 2026-12-19)](../../../assets/images/blog/librechat-custom-endpoint-cover.png)

*The LibreChat-AI/LibreChat repository on GitHub, captured 2026-12-19: 48.4k stars, MIT licensed, last push the same day.*

LibreChat is a self-hosted chat front end — one web UI in front of OpenAI, Claude, Gemini, DeepSeek and local models, with multi-user login, agents, MCP tools and file search. If you already buy models through a relay like Poixe AI, the useful part is that LibreChat treats any OpenAI-compatible `/v1` endpoint as a **custom endpoint**. One YAML block in `librechat.yaml`, one key in `.env`, and every model on the gateway shows up in the dropdown.

This guide uses Poixe AI (`https://api.poixe.com/v1`) as the backend; the same fields work for OpenRouter, Ollama or your own proxy.

## What you need

| Item | Value |
|---|---|
| LibreChat | Self-hosted, Docker or npm, `librechat.yaml` version `1.3.19` |
| Config file | `librechat.yaml` in the project root (or `CONFIG_PATH`) |
| Secret file | `.env` (referenced from YAML as `${VAR_NAME}`) |
| Base URL | `https://api.poixe.com/v1` — no `/chat/completions`, no trailing slash |
| Poixe terms (2026-12-19) | 186 models on `/v1/models`, ~106 free, official list price × 0.8, $5 minimum top-up |

## How custom endpoints work

Three files each have a job: `librechat.yaml` defines the endpoint (name, `baseURL`, models, display settings), `.env` stores the API key that the YAML references, and `docker-compose.override.yml` mounts the YAML into the API container for Docker installs. There is also an Admin Panel in the official Docker stack that edits the same configuration from a browser, with no restart required — useful once the file-based setup works.

![LibreChat docs: Custom Endpoints page, Step 2 YAML example (captured 2026-12-19)](../../../assets/images/blog/librechat-custom-endpoint-2.png)

*The official Custom Endpoints docs page, captured 2026-12-19, showing the three-file custom endpoint block (OpenRouter, Ollama and an Anthropic-compatible gateway).*

## Step 1: mount the file and set the key

Docker users must mount `librechat.yaml` into the container; local npm installs only need the file in the project root.

```yaml filename="docker-compose.override.yml"
services:
  api:
    volumes:
      - type: bind
        source: ./librechat.yaml
        target: /app/librechat.yaml
```

Add the key to `.env`:

```bash filename=".env"
POIXE_KEY=sk-your-poixe-key
```

## Step 2: the librechat.yaml block

```yaml filename="librechat.yaml"
version: 1.3.19
cache: true
endpoints:
  custom:
    - name: 'Poixe AI'
      apiKey: '${POIXE_KEY}'
      baseURL: 'https://api.poixe.com/v1'
      models:
        default: ['deepseek-v4-flash', 'gemini-3.8-flash', 'claude-sonnet-5-5']
        fetch: true
        fetchTimeoutMs: 10000
      titleConvo: true
      titleModel: 'deepseek-v4-flash'
      modelDisplayLabel: 'Poixe'
```

Key fields:

- **`apiKey`** — `${POIXE_KEY}` reads the key from `.env`; `user_provided` asks each logged-in user for their own key and stores it encrypted; a literal key works but sits in plain text.
- **`baseURL`** — the OpenAI-compatible root. LibreChat appends `/chat/completions` and `/models` itself. If you paste a full completions URL instead, set `directEndpoint: true`.
- **`models.default`** — required and must contain at least one model, even with `fetch: true`. It is the fallback list when fetching fails.
- **`models.fetch`** — `true` pulls the live list from `/v1/models` (Poixe returned 186 IDs on 2026-12-19). Default timeout is 5000 ms; raise `fetchTimeoutMs` up to 300000 if a gateway is slow.
- **`titleConvo` / `titleModel`** — auto-titles use this model; point it at a cheap or free one so titles do not burn your main model.
- **`dropParams`** — remove parameters a provider rejects, e.g. `['stop', 'user', 'frequency_penalty', 'presence_penalty']`.

## Step 3: restart and check

After any edit run `docker compose down && docker compose up -d` (or restart `npm run backend`). Changes are only read at startup. Then open the model selector: "Poixe AI" should be listed with its models. If the server refuses to start, `docker compose logs api` prints the schema error.

## "My custom endpoint is not showing"

This is the most common complaint, and the docs explain why the logs stay silent: LibreChat only keeps an entry if `name`, `baseURL`, `apiKey` and `models` are all present. A block missing any of the four is dropped **with no error and no log line**. Check, in order:

1. All four fields spelled correctly and indented inside `endpoints.custom`.
2. `models.default` has at least one entry — an empty list is a startup error.
3. `name` is unique; a duplicate silently replaces the first.
4. On Docker, the override file actually mounts the YAML.
5. No schema error elsewhere in the file — one bad block stops the whole server.

Also note: a missing env var does not hide the endpoint. It still appears, and fails on the first message with `Missing API Key for <endpoint>` (or `Missing Base URL for <endpoint>`). That is a different bug from "not showing".

## Cost: what the models cost through a relay

Poixe bills the official list price at 0.8×, with $5 minimum top-up. Per-million-token input/output prices on 2026-12-19:

| Model | List price (in / out) | Poixe price (in / out) |
|---|---|---|
| `deepseek-v4-flash` | free | free |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `gemini-3.8-flash` | $0.75 / $3.75 | $0.60 / $3.00 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |
| `kimi-k3` | $2.94 / $14.71 | $2.35 / $11.77 |

## If you want Claude via the native Messages API

Add a second block with `provider: 'anthropic'`, `baseURL: 'https://api.poixe.com'` (no `/v1`), `headers: { anthropic-version: '2023-06-01' }` and `fetch: false`. The docs warn to use `provider: anthropic` only for endpoints that speak the native Anthropic Messages API — an OpenAI-compatible gateway that merely serves Claude models should stay on the plain custom endpoint shape.

## Common errors

| Symptom | Likely cause |
|---|---|
| Endpoint missing from selector | Incomplete block (silently dropped), wrong indentation, duplicate name |
| Endpoint appears, first message fails | `${VAR}` missing in `.env` → `Missing API Key for <endpoint>` |
| 401 / invalid key | Key wrong, expired, or no access to that model |
| 402 | Credits exhausted on the gateway account |
| Only some models listed | `fetch: true` timed out (raise `fetchTimeoutMs`) or fell back to `models.default` |
| 404 from the gateway | `baseURL` includes `/chat/completions` — remove it, or add `directEndpoint: true` |

## Sources

- LibreChat docs: Custom Endpoints quick start — https://www.librechat.ai/docs/quick_start/custom_endpoints
- LibreChat docs: librechat.yaml — https://www.librechat.ai/docs/configuration/librechat_yaml
- LibreChat docs: Custom Endpoint object structure — https://www.librechat.ai/docs/configuration/librechat_yaml/object_structure/custom_endpoint
- LibreChat docs: Your First Chat (API keys, user_provided) — https://www.librechat.ai/docs/quick_start
- GitHub repository metadata — https://api.github.com/repos/LibreChat-AI/LibreChat (queried 2026-12-19)
- Poixe AI model list and pricing — https://api.poixe.com/v1/models and https://poixe.com/pricing (queried 2026-12-19)
