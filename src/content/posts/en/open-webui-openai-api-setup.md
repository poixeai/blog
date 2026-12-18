---
title: "Open WebUI OpenAI API setup: base URL, Connections and the ConfigVar trap (2026)"
pubDatetime: 2026-12-18T17:05:00Z
modDatetime: 2026-12-18T17:05:00Z
description: "Point Open WebUI at an OpenAI-compatible relay: OPENAI_API_BASE_URL vs the Connections screen, why your env var stops working after first start, and the model-ID rule that silently changes your requests."
tags: [open-webui, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/open-webui-openai-api-cover.png"
---

![Open WebUI homepage, captured 2026-12-18](../../../assets/images/blog/open-webui-openai-api-cover.png)

*Screenshot: openwebui.com homepage, captured 2026-12-18.*

Open WebUI is the self-hosted chat front end most people reach for when they want one browser tab in front of every model. It speaks the OpenAI Chat Completions protocol, so an OpenAI-compatible relay like Poixe AI plugs in with two fields: a base URL and a key. The setup takes a minute; the debugging takes longer, because three quiet behaviors in Open WebUI make a correct config look broken.

Here is the whole path, checked against the Open WebUI docs (current release v0.14.2, published 2026-12-18).

## Option A: the Connections screen (recommended)

1. Open Open WebUI in your browser.
2. Go to **Settings > Connections** (admin section) and click **+**.
3. Choose **OpenAI-Compatible (Chat Completions)**.
4. Fill in:
   - **URL**: `https://api.poixe.com/v1`
   - **API Key**: your Poixe key
5. Click **Save**. The model list refreshes immediately.

That is it. The **URL** field suggests common provider endpoints as you type; the list is just suggestions, you can paste any URL. Each connection has a toggle switch, so you can disable it without deleting it, and you can upload a small image that every model from that connection inherits.

One key point about the protocol: Open WebUI is built mainly around **OpenAI Chat Completions**, and also supports Open Responses. A provider that follows neither needs a middleware proxy or a pipe. Poixe covers Chat Completions at `/v1/chat/completions`, which is the path Open WebUI uses.

## Option B: environment variables (and where they bite)

If you deploy with Docker Compose, you can pre-fill the same connection from the environment:

```yaml
environment:
  - OPENAI_API_BASE_URL=https://api.poixe.com/v1
  - OPENAI_API_KEY=sk-your-poixe-key
```

Both variables default to OpenAI's own endpoint and an empty key. For multiple connections, the plural forms take semicolon-separated lists:

```
OPENAI_API_BASE_URLS=https://api.poixe.com/v1;http://localhost:4000/v1
OPENAI_API_KEYS=sk-poixe;sk-litellm
```

Per-connection extras go in `OPENAI_API_CONFIGS`, a JSON object keyed by the connection's index, with fields like `enable`, `prefix_id`, `model_ids` and `tags`.

### The ConfigVar trap

`OPENAI_API_BASE_URL` and `OPENAI_API_KEY` are marked as **ConfigVar** in the docs. On first start, Open WebUI writes their values into its database. From then on, the saved value wins — whether or not anyone touched Settings. So this is the most common "it worked yesterday" report:

> You edit the `.env` or Compose file, restart, and the old URL is still in the UI.

Three fixes, straight from the env-configuration page:

- Change the setting in **Settings**, where it applies at once.
- Set `ENABLE_PERSISTENT_CONFIG=False` so the environment wins on every start (Settings changes then last only until restart).
- Set `RESET_CONFIG_ON_START=True` for one start to clear saved settings and reload from the environment.

If a bad URL is saved and Settings will no longer open, the docs give the reset path: `RESET_CONFIG_ON_START=true`, or with SQLite, delete the `openai.api_base_urls` row from the `config` table on a stopped instance.

![Open WebUI environment variable docs, ConfigVar explanation](../../../assets/images/blog/open-webui-openai-api-2.png)

*Screenshot: docs.openwebui.com env-configuration page, the ConfigVar section, captured 2026-12-18.*

## "Verify Connection" failed but chat still works

Clicking **Verify Connection** calls `<url>/models` with a standard `Bearer` token. The docs are explicit that some providers do not implement `/models` or use non-standard auth, in which case verification returns 400, 401 or 403 **while chat completions still work** — you just add model IDs to the **Model IDs** allowlist manually. Poixe does expose `/v1/models` (185 models at the time of writing), so verification should pass; if it does not, the URL shape is the usual suspect.

Open WebUI strips one trailing slash and appends fixed paths: it verifies `<url>/models` and chats against `<url>/chat/completions`. That means the URL you paste is the base that sits **before** `/models` — for Poixe, `https://api.poixe.com/v1`:

| You paste | Open WebUI requests | Result |
|---|---|---|
| `https://api.poixe.com` | `/models` | 404 or "OpenAI: Network Problem" |
| `https://api.poixe.com/v1/chat/completions` | `/v1/chat/completions/models` | 404 |
| `https://api.poixe.com/v1` | `/v1/models` | Server connection verified |

A failure message of `OpenAI: Network Problem` means the backend could not reach the host at all, or the provider answered with something that is not JSON.

## Two more behaviors worth knowing

**Duplicate model IDs go to the first connection.** If two OpenAI-compatible connections offer the same model ID, Open WebUI keeps the first when it merges the lists. Set a different **Prefix ID** under **Advanced** on each connection (e.g. `poixe` and `local`), and the model shows as `poixe.gpt-5.4`; the prefix is stripped before the ID is sent upstream.

**Model IDs decide the request format.** Before every chat request, Open WebUI checks the model ID. If it starts with `o` plus a digit or with `gpt-` followed by 5 or higher, it renames `max_tokens` to `max_completion_tokens` and sends a leading `system` message as `developer` — even when the server behind the URL is not OpenAI. For any other ID it renames `max_completion_tokens` back to `max_tokens`. Names like `gpt-5.4` or `gpt-6.3-astra` match that rule; `claude-sonnet-5-5` or `deepseek-v4-flash` do not. If a relay model named like `gpt-5` complains about the `developer` role or ignores your token limit, this is where it comes from: alias the model to an ID that does not trigger the rule, or make sure the gateway accepts the parameter.

## Docker, timeouts and a note on Direct Connections

- **Docker:** inside the container, `localhost` is the container itself. The docs say to replace `localhost` with `host.docker.internal` when the model server runs on the host machine. Poixe is remote, so the public URL works for both.
- **Slow model lists:** Open WebUI waits 10 seconds per enabled URL when fetching models, all in parallel. Raise it with `AIOHTTP_CLIENT_TIMEOUT_MODEL_LIST=30` if a provider with a long list times out; lower it (e.g. `3`) to fail fast on a dead URL.
- **Direct Connections are gone.** The old feature that let each user add their own base URL is removed in v0.13.4; per-user model and tool connections moved to Tether. For a shared Poixe key, the admin Connections screen is the right place anyway. For a team where everyone brings their own key, the docs recommend least-privilege keys rather than a master key on the main connection.

## Why a relay fits this setup

Open WebUI shows a flat model selector; the value of the backend is how many useful models sit behind one connection. Poixe lists 185 models on `/v1/models` at the time of writing (about 106 of them free), bills usage at 80% of official list price (official price × 0.8, a 20% discount) with a $5 minimum top-up, and exposes Chat Completions, Responses and Anthropic Messages on one key. Paste one URL, one key, save, and the selector fills up.

## Sources

- Open WebUI Docs, [OpenAI-Compatible](https://docs.openwebui.com/getting-started/quick-start/connect-a-provider/starting-with-openai-compatible) (read 2026-12-18)
- Open WebUI Docs, [Environment Variable Configuration](https://docs.openwebui.com/reference/env-configuration/) (read 2026-12-18)
- Open WebUI Docs, [Can't Reach My Models](https://docs.openwebui.com/troubleshooting/models-unreachable) (read 2026-12-18)
- Open WebUI GitHub, [v0.14.2 release](https://github.com/open-webui/open-webui/releases/tag/v0.14.2) (published 2026-12-18)
- Poixe AI, [Pricing](https://poixe.com/pricing) and [Free models](https://poixe.com/products/free) (read 2026-12-18)
- Related on this blog: [OpenCode custom provider](/blog/posts/en/opencode-custom-provider-poixe/), [n8n OpenAI Base URL](/blog/posts/en/n8n-openai-base-url/), [Poixe base URL guide](/blog/posts/en/poixe-base-url-guide/)
