---
title: "Codex CLI API key not working? Every error decoded — config.toml, env_key, 401 and 404 fixes"
pubDatetime: 2026-12-18T09:20:00Z
modDatetime: 2026-12-18T09:20:00Z
description: "Codex CLI fails on the first prompt when a custom provider is misconfigured, and each line it prints names the cause. What Missing environment variable, unexpected status 401, 404 on /responses and wire_api chat actually mean — plus the config.toml that works against a gateway like Poixe AI."
tags: [codex, api-gateway, troubleshooting, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-api-key-not-working-cover.png"
---

![OpenAI Codex CLI documentation page with the terminal demo](../../../assets/images/blog/codex-cli-api-key-not-working-cover.png)

*OpenAI's Codex CLI docs page. Screenshot 2026-12-18.*

Codex CLI does not fail quietly. When the key or the provider block is wrong it prints one line that names the exact problem, and the line tells you whether the request never left your machine or came back rejected. This guide maps the messages people hit most when Codex is pointed at a third-party gateway such as Poixe AI, checked against OpenAI's Codex docs and live requests on December 18, 2026.

## Start from a config that works

`~/.codex/config.toml`:

```toml
model = "gpt-5.2-codex"
model_provider = "codex"
model_reasoning_effort = "high"
disable_response_storage = true

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

```bash
echo 'export K_CODEX="sk-your-poixe-key"' >> ~/.bashrc
source ~/.bashrc
```

Four rules hide in those twelve lines: `model` and `model_provider` sit above the first `[table]` header, `base_url` ends at `/v1`, `wire_api` is `responses`, and `env_key` holds a variable name rather than the key. Break any one of them and you get one of the errors below.

| What Codex prints | Where the problem is | Fix |
|---|---|---|
| ``Missing environment variable: `K_CODEX`.`` | `env_key` names a variable that is unset or empty | export it in the shell that launches Codex |
| `unexpected status 401 Unauthorized ... url: https://api.poixe.com/v1/responses` | the key reached the gateway and was rejected | re-copy the key, check for quotes or a trailing newline |
| `401` with `url: https://api.openai.com/...` or `chatgpt.com/backend-api/codex/responses` | your provider block is not in use | move `model_provider` and the table to `~/.codex/config.toml` |
| `unexpected status 404 Not Found ... url: https://api.poixe.com/responses` | `base_url` is missing `/v1` | set `base_url = "https://api.poixe.com/v1"` |
| `404 ... url: .../v1/responses/responses` | you pasted the full endpoint | end `base_url` at `/v1` |
| `` `wire_api = "chat"` is no longer supported `` | an old config from a 2025 blog post | set `responses`, or delete the line |

## ``Missing environment variable: `K_CODEX`.``

No request is sent. Codex reads the variable named in `env_key` from the environment it was started in; if that variable is missing or blank, it stops. The usual causes are a key pasted into `env_key` instead of a variable name, an `export` added to a shell profile that the current terminal never reloaded, or a variable set in one terminal while Codex runs in another. Check with `printenv K_CODEX` in the same window, then start `codex` from that window.

## `unexpected status 401 Unauthorized` (url is your gateway)

The request left, the gateway answered 401. A live call to `https://api.poixe.com/v1/responses` with no key returns exactly this shape:

```json
{"error":{"message":"Incorrect API key provided. ...","type":"invalid_request_error"}}
```

So a 401 on the gateway URL is a credential problem: the key is truncated, copied with quotes, or has a newline at the end. One more trap: OpenAI's authentication docs state that with `requires_openai_auth = true` Codex uses OpenAI sign-in and **ignores `env_key`** — a provider meant for a gateway key should leave that option off.

## `401` whose url says api.openai.com or chatgpt.com

Read the `url:` at the end of the line. If it points at OpenAI, Codex is still on its built-in provider and your `[model_providers.codex]` block is being ignored. Two documented reasons:

- **Table scope.** In TOML, every key after a `[model_providers.codex]` header belongs to that table until the next header. A `model_provider = "codex"` line written below it is just a field of the provider, and the top-level setting stays `openai`.
- **Wrong file.** OpenAI's config reference lists `model_provider`, `model_providers` and `openai_base_url` among the keys Codex ignores in a project-local `.codex/config.toml`, with a startup warning. Put them in `~/.codex/config.toml` (or `$CODEX_HOME/config.toml`), and do not reuse the reserved IDs `openai`, `ollama`, `lmstudio`.

## `404 Not Found` with `/responses` in the url

Codex appends `/responses` to whatever `base_url` you give it. A gateway root that expects `/v1/responses` therefore needs `base_url = "https://api.poixe.com/v1"`. Two quick checks on December 18, 2026:

| Request | Result |
|---|---|
| `POST https://api.poixe.com/responses` | `404 page not found` |
| `POST https://api.poixe.com/v1/responses` (no key) | `401` JSON, `Incorrect API key provided` |

If the url ends in `/v1/responses/responses`, you put the endpoint in `base_url`. End it at `/v1` and let Codex build the rest.

![Advanced Configuration docs page showing model_providers examples](../../../assets/images/blog/codex-cli-api-key-not-working-2.png)

*OpenAI's Advanced Configuration page: the `model_providers` block and its reserved IDs. Screenshot 2026-12-18.*

## `` `wire_api = "chat"` is no longer supported ``

This is a config-load error: the process exits before any network call, which is why it often gets reported as "auth broke after upgrade". The configuration reference now lists `responses` as the only supported `wire_api` value and the default when the line is omitted. Delete the line or set `responses`. A gateway that only exposes `/v1/chat/completions` cannot be used by current Codex directly.

## Turns that start then die

If the first answer streams and then stops, the config is fine and the connection is not. The Poixe base-URL docs note that the primary `api.poixe.com` endpoint sits behind Cloudflare with a **120-second forced timeout**, which is short for long agent turns. The secondary endpoints `https://api-eu-central-1-dc8.poixe.com` and `https://api-eu-central-1-dc15.poixe.com` skip the CDN and carry a theoretical ~600-second limit. Codex also accepts `stream_idle_timeout_ms` (default 300000) plus `request_max_retries` and `stream_max_retries` in the provider block. One gateway difference is expected, not an error: Poixe strips `reasoning.encrypted_content` from Responses calls because encrypted reasoning fragments do not travel between organizations or keys.

## The 30-second smoke test

Before reopening Codex, test the key against an endpoint that actually runs inference:

```bash
curl -s -o /dev/null -w "%{http_code}\n" -X POST https://api.poixe.com/v1/responses \
  -H "Authorization: Bearer $K_CODEX" -H "Content-Type: application/json" \
  -d '{"model":"gpt-5.2-codex","input":"ping","max_output_tokens":16}'
```

`200` means key, path and model are all good; `401` is the key; `404` is the path. Do not use `GET /v1/models` as a key check on a gateway: on Poixe it returns the full catalogue — 185 model IDs on December 18, 2026 — with no `Authorization` header at all, so a 200 proves nothing about your key. Paid models on Poixe run at 8.0 折 (20 % below official list) with a $5 minimum top-up, on the same key and base URL.

## Sources

- OpenAI Codex — Advanced Configuration (custom model providers, reserved IDs, table scope): https://developers.openai.com/codex/config-file/config-advanced
- OpenAI Codex — Configuration Reference (`env_key`, `wire_api`, retries, project-local keys): https://developers.openai.com/codex/config-file/config-reference
- OpenAI Codex — Authentication (`requires_openai_auth` ignores `env_key`): https://developers.openai.com/codex/auth
- Poixe docs — Codex CLI: https://docs.poixe.com/en/use-cases/code/codex
- Poixe docs — Base URL and the 120-second timeout: https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe docs — Encrypted reasoning content filtering: https://docs.poixe.com/en/api-reference/introduction/differences/reasoning-encrypted_content
- Live requests to `api.poixe.com` and `/v1/models`, checked 2026-12-18
- Poixe AI pricing: https://poixe.com/pricing
