---
title: "Strands Agents custom base URL: OpenAIModel client_args, the /v1 rule and the repo move to harness-sdk (2026)"
pubDatetime: 2026-12-21T12:00:00Z
modDatetime: 2026-12-21T12:00:00Z
description: "How to point AWS's Strands Agents SDK at any OpenAI-compatible relay: client_args={'base_url': ...} on OpenAIModel, why the URL ends in /v1, the client= vs client_args= trap, the config keys that silently do nothing, and what the repo rename to strands-agents/harness-sdk changes. Poixe AI example: https://api.poixe.com/v1, 186 models, list price x 0.8."
tags: [strands-agents, openai-compatible, base-url, api-gateway, python]
draft: false
ogImage: "../../../assets/images/blog/strands-agents-custom-base-url-cover.png"
---

![GitHub social preview for strands-agents/harness-sdk, showing the description and 10k stars, 2k forks, 482 contributors](../../../assets/images/blog/strands-agents-custom-base-url-cover.png)

*GitHub's social preview for `strands-agents/harness-sdk`, downloaded 2026-12-21: 10k stars, 2k forks, 482 contributors. Apache-2.0 licensed.*

Strands Agents is AWS's open-source agent SDK: 9,551 stars (queried 2026-12-21), Apache-2.0, PyPI package **strands-agents 1.70.0** published on December 15, 2026. The default model is Bedrock, but the SDK ships an OpenAI provider that works with any OpenAI-compatible endpoint. Most examples still show `api_key` only. Pointing it at a relay — a team gateway, vLLM, or an aggregator such as Poixe AI — is one extra key inside `client_args`, plus two details that decide whether the first call works.

One housekeeping note first: `github.com/strands-agents/sdk-python` now redirects to **strands-agents/harness-sdk**. The README lists SDK code under `strands-py/`, `strands-ts/` (TypeScript) and `strands-rs/` (Rust, developer preview), plus separate `harness-py/ts/rs`, `strands-cli` and `strands-mcp` directories. If you are searching for source files, the old `src/strands/models/openai.py` path is now `strands-py/src/strands/models/openai.py`.

## The seven lines that connect

```python
import os
from strands import Agent
from strands.models.openai import OpenAIModel

model = OpenAIModel(
    client_args={
        "api_key": os.environ["POIXE_API_KEY"],
        "base_url": "https://api.poixe.com/v1",   # must include /v1
    },
    model_id="deepseek-v4-flash",
    params={"max_tokens": 4096, "temperature": 0.7},
)
agent = Agent(model=model)
print(agent("Explain tool calling in one sentence."))
```

Install with the extra: `pip install 'strands-agents[openai]'`. In 1.70.0 that extra pulls `openai>=1.68.0,<4.0.0` plus `aws-bedrock-token-generator`. `client_args` is not translated by Strands — `_get_client` hands the dict straight to `openai.AsyncOpenAI(**client_args)`, so `base_url`, `api_key`, `timeout`, `max_retries`, `default_headers` are whatever the OpenAI Python client accepts. If you leave `client_args` out entirely, the OpenAI SDK falls back to its usual `OPENAI_API_KEY` and `OPENAI_BASE_URL` environment variables.

## Why the URL must end in /v1

The OpenAI Client appends `/chat/completions` to the base URL. Strands does no normalisation, and the official docs' own OpenRouter example passes `https://openrouter.ai/api/v1`. Drop the `/v1` and Strands posts to `https://api.poixe.com/chat/completions` — a 404. The same rule applies to any path prefix: use the URL that, plus `/chat/completions`, resolves to a real endpoint.

Two related gotchas from the project's own troubleshooting thread (discussion #412):

- `api_key` must be a non-empty string. The OpenAI client rejects `""`, so for a local server that ignores auth, pass any placeholder such as `"not-needed"`.
- `model_id` must match what the endpoint exposes. `GET <base_url>/models` lists it.

## client= vs client_args= — pick one

`OpenAIModel.__init__` accepts three ways in: a pre-built `client`, a `client_args` dict (its docstring calls this the "legacy approach"), or nothing (environment variables). Mixing the first two raises `ValueError("Only one of 'client' or 'client_args' should be provided, not both.")`.

Why would you pass your own client? Strands creates **a new `AsyncOpenAI` on every request** — its comment explains this avoids sharing httpx connections across asyncio event loops. That is fine for scripts and agents with a handful of turns, but in a high-throughput worker it is one TCP/TLS handshake per model call. Passing `client=AsyncOpenAI(base_url=..., api_key=...)` reuses the connection pool; you own its lifecycle (Strands will not close it).

A fourth option, `bedrock_mantle_config`, routes through Amazon Bedrock's OpenAI-compatible endpoints and derives `base_url` and `api_key` itself — it refuses to be combined with a pre-built `client`, and `client_args` must not contain those two keys.

## Config keys that silently do nothing

`OpenAIModel(**model_config)` validates against a TypedDict with exactly four fields: `model_id`, `params`, `stream`, `cache_config` (plus a `model_info` override).

```python
OpenAIModel(client_args={...}, base_url="https://api.poixe.com/v1")  # WRONG
```

That call emits a warning — *Invalid configuration parameters: ['base_url']. Valid parameters are: [...]* — and ignores the key. Validation is a warning, not an exception, so the script keeps running and quietly calls OpenAI instead of your relay. `base_url` belongs inside `client_args`; `model_id` and `params` belong at the top level.

![Strands Agents documentation showing the OpenAIModel client_args example with api_key and base_url](../../../assets/images/blog/strands-agents-custom-base-url-2.png)

*The SDK docs page for the OpenAI provider, captured 2026-12-21: `base_url` goes inside `client_args`.*

## Defaults you inherit once you leave api.openai.com

- **Streaming includes usage by default.** Requests are streamed (`stream` defaults to True) and Strands adds `stream_options={"include_usage": True}` unless you set it. If a compatible endpoint rejects that field, pass `params={"stream_options": None}` — Strands strips `None` values before sending, which is how you turn a default off.
- **The tools-with-reasoning workaround is host-gated.** Some OpenAI models only accept tools on Chat Completions with `reasoning_effort` off, and Strands auto-sends `reasoning_effort="none"` with a warning. That logic runs only when the client's host matches `api.openai.com` or `bedrock-mantle.[region].api.aws` (the regex `_TOOL_LIMITS_HOST`). Point at a relay and no warning is emitted and nothing is injected — set `reasoning_effort` yourself, or switch to `OpenAIResponsesModel`, which the warning itself recommends.
- **LiteLLMModel is a separate class.** It wraps litellm and needs its own extra (`strands-agents[litellm]`). If you aim it at a gateway, set `use_litellm_proxy=True` in `client_args`: otherwise litellm treats `base_url` as a direct upstream url. With the flag on, Strands rewrites `model_id` to a `litellm_proxy/<alias>` id.
- **TypeScript and Rust exist.** TypeScript takes `new OpenAIModel({api: 'chat', apiKey, clientConfig: {baseURL}, modelId})`; Rust exposes `OpenAIClientConfig::builder().base_url(...)`.

## Poixe AI numbers (checked 2026-12-20)

Poixe AI serves four protocols without converting between them, so `OpenAIModel` (Chat Completions) only sees models routable that way. Base URL `https://api.poixe.com/v1` for OpenAI-style calls (Anthropic Messages is served without `/v1`); 186 model IDs in `/v1/models`; about 106 free; $5 minimum top-up; the 2,000 tier applies a 0.8 multiplier on list price.

| Model | List price (in / out per 1M) | Poixe at 0.8 |
|---|---|---|
| deepseek-v4-flash | $0.2985 / $1.194 | $0.24 / $0.96 |
| gpt-6.3-astra | $8 / $40 | $6.40 / $32 |
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8 |
| gemini-helium | $1.50 / $7.50 | $1.20 / $6 |

## Sources

- Strands Agents repository and source (main, 2026-12-21): https://github.com/strands-agents/harness-sdk — `strands-py/src/strands/models/openai.py`, `_validation.py`, `litellm.py`, `strands-py/pyproject.toml`, `README.md`
- GitHub discussion #412, "How to connect a custom OpenAI-compatible server": https://github.com/strands-agents/harness-sdk/discussions/412
- OpenAI provider docs: https://strandsagents.com/docs/user-guide/sdk/model-providers/openai/
- PyPI strands-agents 1.70.0 (2026-12-15): https://pypi.org/project/strands-agents/
- Poixe AI pricing and docs: https://poixe.com/pricing , https://docs.poixe.com
