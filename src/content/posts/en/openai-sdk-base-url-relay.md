---
title: "OpenAI SDK base_url: point Python, Node and curl at an API relay (2026)"
pubDatetime: 2026-12-17T17:20:00Z
modDatetime: 2026-12-17T17:20:00Z
description: "Set base_url / OPENAI_BASE_URL in the OpenAI Python and Node SDKs, keep the /v1 suffix, and read the five errors that show up after switching to an OpenAI-compatible relay."
tags: [openai, api-gateway, sdk, tutorial]
draft: false
ogImage: "../../../assets/images/blog/openai-sdk-base-url-cover.png"
---

![Poixe Docs protocol compatibility page: Chat Completions, Responses, Anthropic Messages and Gemini Content through one base URL](../../../assets/images/blog/openai-sdk-base-url-cover.png)

*A gateway such as Poixe AI keeps each protocol's official request format and only changes the address you point the client at. Screenshot: docs.poixe.com, 2026-12-18.*

Switching an existing OpenAI project to a relay is supposed to be a one-line change: set `base_url`, keep the key in an environment variable, keep calling `client.chat.completions.create`. In practice the one line is where most of the confusion lives — two different env-var names, a `/v1` that must stay in the string, and error codes that do not match what the SDK expects. This is the complete switch for Python, Node and curl, against Poixe AI (`https://api.poixe.com/v1`) as the example relay.

## Where the base URL goes in each client

| Client | Set it in code | Environment variable it also reads | Default if neither is set |
|---|---|---|---|
| OpenAI Python | `OpenAI(base_url="...")` | `OPENAI_BASE_URL` | `https://api.openai.com/v1` |
| OpenAI Node | `new OpenAI({ baseURL: "..." })` | `OPENAI_BASE_URL` | `https://api.openai.com/v1` |
| curl / HTTP | prefix the path | — | `https://api.openai.com` |
| Anthropic Python | `Anthropic(base_url="...")` | `ANTHROPIC_BASE_URL` | `https://api.anthropic.com` |

The env var names are read straight from the SDK source: the Python client falls back to `os.environ.get("OPENAI_BASE_URL")` in `src/openai/lib/_client_auth.py`, and the Node client initialises `baseURL` with `readEnv('OPENAI_BASE_URL')` in `src/client.ts`. Both store a default of `https://api.openai.com/v1` when the argument and the variable are both empty.

![OpenAI's developer quickstart: export OPENAI_API_KEY, then the SDK picks it up automatically; a relay adds OPENAI_BASE_URL alongside it](../../../assets/images/blog/openai-sdk-base-url-2.png)

*OpenAI's official quickstart only asks for one environment variable. On a relay you export a second one — `OPENAI_BASE_URL` — or pass `base_url` in code. Screenshot: developers.openai.com, 2026-12-18.*

## Python: one argument, or one export

```python
import os
from openai import OpenAI

client = OpenAI(
    api_key=os.environ["POIXE_API_KEY"],
    base_url="https://api.poixe.com/v1",
)

resp = client.chat.completions.create(
    model="deepseek-flash",
    messages=[{"role": "user", "content": "Reply with ok"}],
)
print(resp.choices[0].message.content)
```

The precedence is fixed: an explicit `base_url` wins, then `OPENAI_BASE_URL`, then the OpenAI default. That order is also a debugging tool — if requests still land on `api.openai.com`, print `client.base_url` and check which of the three is set.

## Node and curl

```js
import OpenAI from "openai";

const client = new OpenAI({
  apiKey: process.env.POIXE_API_KEY,
  baseURL: "https://api.poixe.com/v1",
});
const r = await client.chat.completions.create({
  model: "gpt-6.3-astra",
  messages: [{ role: "user", content: "Reply with ok" }],
});
console.log(r.choices[0].message.content);
```

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"deepseek-flash","messages":[{"role":"user","content":"ok"}]}'
```

Keep the key out of the source file and out of shell history (`export POIXE_API_KEY=...` in a profile, or a secret manager). A relay key is a bearer credential for your balance, same as an OpenAI key.

## Chat Completions or Responses?

Both are accepted at the same address, and Poixe's protocol page is explicit that it does not translate between them: a Chat Completions request is served by the provider's own Chat Completions implementation, and a Responses request needs a provider that supports Responses. For ordinary text and tool calls, `client.chat.completions.create` has the widest model coverage. Use `client.responses.create` when you specifically want the newer shape — Codex CLI and newer OpenAI tooling do.

## Five failures after the switch

**1. `OPENAI_API_BASE` does nothing.** Only `OPENAI_BASE_URL` is read. Search the current Python SDK source and README for `OPENAI_API_BASE` and you get zero hits; projects that still export the older name silently keep talking to `api.openai.com`, then fail with a 401 because a relay key is not an OpenAI key.

**2. A missing `/v1` returns a 404, not a JSON error.** A POST to `https://api.poixe.com/chat/completions` answers `404 page not found` in plain text (checked 2026-12-18). Both SDKs treat `base_url` as the prefix that already includes the version segment, so the value is `https://api.poixe.com/v1`, never the bare domain.

**3. A wrong key is a 400 on Poixe, not a 401.** The response body is `{"error":{"message":"Incorrect API key provided...","type":"invalid_request_error","source":"system"}}` with HTTP 400. In the Python SDK that raises `BadRequestError`, so `except AuthenticationError` will not catch it — catch `APIStatusError` and look at `status_code` and the message.

**4. Two auth headers at once are rejected.** Poixe accepts `Authorization: Bearer <key>`, `x-api-key: <key>` or `x-goog-api-key: <key>`, and any single one is fine. If two headers carry different keys, the gateway returns 400 `Conflicting API keys found across multiple auth headers` so it knows which key to bill. A middleware that injects `x-api-key` while the SDK sends `Authorization` is the usual culprit.

**5. Model names come from `/v1/models`, not from another vendor's catalogue.** Poixe IDs have no vendor prefix and use hyphens: `gpt-6.3-astra`, `claude-sonnet-5-5`, `gemini-4-neon`, `deepseek-flash`, `kimi-k3`. A name like `anthropic/claude-sonnet-5.5` copied from a router list will not resolve.

## Two limits to design around

- **120-second timeout on the main endpoint.** The main `https://api.poixe.com/` endpoint sits behind Cloudflare, which enforces a 120s limit. Long reasoning runs and slow streams should use the secondary endpoints (`api-eu-central-1-dc8.poixe.com`, `api-eu-central-1-dc15.poixe.com`) or backup domains, which are direct and have no such cap.
- **Billing is official price × platform discount.** Poixe calculates the official cost first, then applies the platform discount (8.0 折, i.e. 20% off) and deducts from a USD balance. `GET /v1/models` is unauthenticated, so you can check model IDs before topping up.

## Sources

- OpenAI Python library README and source (`src/openai/lib/_client_auth.py`): https://github.com/openai/openai-python
- OpenAI Node library source (`src/client.ts`): https://github.com/openai/openai-node
- Anthropic Python SDK (`src/anthropic/_client.py`): https://github.com/anthropics/anthropic-sdk-python
- Poixe Docs — Base URL: https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe Docs — Text API protocol compatibility: https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe Docs — Conflicting auth headers: https://docs.poixe.com/en/api-reference/introduction/errors/common/auth-header-conflict
- Poixe Docs — Pricing: https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe model list and live error checks: https://api.poixe.com/v1/models (2026-12-18 CST)
