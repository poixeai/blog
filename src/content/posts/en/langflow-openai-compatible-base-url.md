---
title: "Langflow custom OpenAI-compatible endpoint: the OpenAI Compatible provider, the /v1 suffix rule and two host allowlists (2026)"
pubDatetime: 2026-12-21T09:22:00Z
modDatetime: 2026-12-21T09:22:00Z
description: "Point Langflow 1.14 at any OpenAI-compatible gateway: Settings → Model Providers → OpenAI Compatible, OPENAI_COMPATIBLE_BASE_URL, how the manifest appends /v1, why localhost is blocked unless LANGFLOW_SSRF_ALLOWED_HOSTS is set, and the exact validation errors you'll see. Poixe AI example: https://api.poixe.com/v1, 186 models, list price × 0.8."
tags: [langflow, openai-compatible, base-url, self-hosted, tutorial]
draft: false
ogImage: "../../../assets/images/blog/langflow-openai-compatible-base-url-cover.png"
---

![GitHub social preview for langflow-ai/langflow, showing 157k stars and the "building and deploying AI-powered agents and workflows" description](../../../assets/images/blog/langflow-openai-compatible-base-url-cover.png)

*GitHub's social preview for `langflow-ai/langflow`, downloaded 2026-12-21: 157k stars, 11k forks, MIT licensed.*

Langflow's latest release is **v1.14.1** (December 15, 2026; 157,407 stars, MIT). Since the 1.11 line it ships a dedicated **OpenAI Compatible** model provider that takes a Base URL, probes `/v1/models`, and drops the discovered ids straight into the Language Model and Embedding Model pickers. That is the shortest path from a self-hosted flow to a relay such as Poixe AI (`https://api.poixe.com/v1`, 186 model IDs on 2026-12-20, list price × 0.8, $5 minimum top-up).

## Two ways to point Langflow at a gateway

| Path | Where it lives | Scope | Use it when |
|---|---|---|---|
| **OpenAI Compatible** provider | Settings → Model Providers → OpenAI Compatible, or `OPENAI_COMPATIBLE_BASE_URL` | One endpoint per Langflow install, models discovered from `/v1/models` | You want the gateway to look like a built-in provider everywhere |
| **OpenAI** bundle component | The component's advanced **OpenAI API Base** field | Per component instance in a flow | You need a second endpoint, or per-flow settings |

The provider "includes no components": per its `extension.json` it only registers an entry in `providers[]`, which Langflow's provider registry merges into the unified model system.

## Configuring the OpenAI Compatible provider

1. Click your profile icon → **Settings** → **Model Providers** → **OpenAI Compatible**.
2. Fill the two fields, or set the environment variables before starting Langflow:

![Langflow documentation 1.14.x: the OpenAI Compatible provider configuration table listing Base URL (OPENAI_COMPATIBLE_BASE_URL) and API Key (OPENAI_COMPATIBLE_API_KEY)](../../../assets/images/blog/langflow-openai-compatible-base-url-2.png)

*The official config table for the OpenAI Compatible provider, screenshot of docs.langflow.org (version 1.14.x) on 2026-12-21.*

| Field | Environment variable | Required | Notes |
|---|---|---|---|
| Base URL | `OPENAI_COMPATIBLE_BASE_URL` | Yes | e.g. `https://openrouter.ai/api/v1`, `http://localhost:8000/v1` |
| API Key | `OPENAI_COMPATIBLE_API_KEY` | No | Sent as `Authorization: Bearer`; optional for local servers |

3. Click **Save**. Langflow calls the endpoint's `/v1/models` route and lists what comes back under **Language Models** and **Embedding Models**.
4. Enable the models you want, then in a Language Model, Embedding Model or Agent field pick **OpenAI Compatible** plus a discovered id.

```bash
export OPENAI_COMPATIBLE_BASE_URL=https://api.poixe.com/v1
export OPENAI_COMPATIBLE_API_KEY=sk-...
```

Under the hood the provider reuses `langchain_openai.ChatOpenAI` for chat and `OpenAIEmbeddings` for embeddings. One quirk from `discovery.py`: `/v1/models` does not say which ids are chat models and which are embeddings, so **every id is offered in both pickers**. That is harmless with a relay, but with a mixed catalog you will see chat ids under Embedding Models too.

The provider also holds **one endpoint at a time**. For a second concurrent custom endpoint, use the built-in OpenAI component's Base URL override or the vLLM provider (`lfx-vllm`).

## What the Base URL should look like (the /v1 rule)

The manifest declares `base_url_suffix: "/v1"`, so Langflow appends `/v1` when it is missing and keeps it when you already typed it. The discovery helper is equally forgiving:

```python
base_url = base_url.rstrip("/")
return f"{base_url}/models" if base_url.endswith("/v1") else f"{base_url}/v1/models"
```

Both `https://api.poixe.com` and `https://api.poixe.com/v1` therefore probe `https://api.poixe.com/v1/models`. Including `/v1` is still the safe habit, because the **OpenAI** bundle component does *not* normalise: it hands `openai_api_base` straight to `ChatOpenAI`, so a missing `/v1` sends chats to `/chat/completions` instead of `/v1/chat/completions`.

## The two allowlists that block custom endpoints

**1. SSRF protection.** Langflow's connector policy blocks loopback and private addresses by default. To save `http://localhost:8000/v1`, allow the host first:

```bash
export LANGFLOW_SSRF_ALLOWED_HOSTS=localhost     # or 127.0.0.1, 10.0.0.0/8
```

The same policy rejects plaintext endpoints when a provider credential is attached: `Provider endpoint '...' must use https ... Use an https endpoint, or have an operator allowlist the host via LANGFLOW_SSRF_ALLOWED_HOSTS`.

**2. Credential egress for environment-sourced keys.** If the key a component sends resolves to a value held in the server environment (the OpenAI component's key field defaults to the `OPENAI_API_KEY` variable), Langflow refuses to forward it to any host except the provider's own default — unless the host is listed in `LANGFLOW_PROVIDER_CREDENTIAL_ALLOWED_HOSTS`:

```
Refusing to send a server-provisioned API credential to the non-default endpoint 'api.poixe.com'.
... which may only be sent to the provider's default endpoint or to a host the operator has allowlisted
via LANGFLOW_PROVIDER_CREDENTIAL_ALLOWED_HOSTS. Set an explicit API key to use a custom endpoint.
```

In practice there are two clean fixes: paste your gateway key into the field (or store it as a Global Variable), which is not environment-sourced and is allowed to go to any public host the SSRF policy permits; or add the host to the allowlist, which must use `https://` unless you write the entry as `http://host:port` deliberately. `OPENAI_COMPATIBLE_API_KEY` is a separate variable from `OPENAI_API_KEY`, so the OpenAI component's env-sourced key never leaks into the custom provider.

## Errors you will actually see

| Message | Cause |
|---|---|
| `Authentication failed for the OpenAI-compatible endpoint. Check OPENAI_COMPATIBLE_API_KEY.` | The `/v1/models` probe returned 401 or 403 |
| `Could not connect to the OpenAI-compatible endpoint at ...` | DNS, refused connection, wrong host |
| `Connection to the OpenAI-compatible endpoint at ... timed out.` | The probe timeout is **5 seconds**, so a slow gateway fails Save |
| `... returned HTTP 404 for https://.../v1/models. Check that the base URL points to an OpenAI-compatible API.` | Path is not an OpenAI API (or `/v1` is doubled) |
| `Invalid OpenAI-compatible base URL` | Base URL field empty |
| `Provider endpoint '...' must use https` | Plain HTTP without an SSRF allowlist entry |
| `Refusing to send a server-provisioned API credential ...` | Env-sourced key to a non-allowlisted host |

Note that failed discovery is silent by design — `fetch_live_openai_compatible_models` returns an empty list on any transport error, so an unreachable endpoint simply contributes no models until you press Save and see the validation error.

## Poixe AI numbers (checked 2026-12-20)

Base URL `https://api.poixe.com/v1`; 186 model IDs; about 106 free; $5 minimum top-up; the 2,000 tier applies a 0.8 multiplier. Poixe forwards Chat Completions, Responses and Anthropic Messages without converting between protocols, so pick models that support Chat Completions for Langflow.

| Model | List price (in / out per 1M) | Poixe at 0.8 |
|---|---|---|
| deepseek-v4-flash | $0.2985 / $1.194 | $0.24 / $0.96 |
| gpt-6.3-astra | $8 / $40 | $6.40 / $32 |
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8 |
| gemini-helium | $1.5 / $7.5 | $1.20 / $6 |

## Sources

- Langflow repository, v1.14.1 (Dec 15, 2026): https://github.com/langflow-ai/langflow — `src/bundles/openai-compatible/src/lfx_openai_compatible/extension.json`, `discovery.py`; `src/lfx/src/lfx/base/models/provider_ssrf.py`; `src/bundles/openai/src/lfx_openai/components/openai/openai_chat_model.py`
- OpenAI Compatible docs: https://docs.langflow.org/bundles-openai-compatible
- OpenAI bundle docs: https://docs.langflow.org/bundles-openai
- lfx-openai-compatible 0.2.1 on PyPI: https://pypi.org/project/lfx-openai-compatible/
- Poixe AI pricing and docs: https://poixe.com/pricing , https://docs.poixe.com
