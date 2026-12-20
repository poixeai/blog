---
title: "CrewAI custom LLM: base_url, custom_openai and the model prefixes that route to the wrong provider (2026)"
pubDatetime: 2026-12-20T12:10:00Z
modDatetime: 2026-12-20T12:10:00Z
description: "Point CrewAI 1.15 at an OpenAI-compatible gateway with LLM(model=..., custom_openai=True, base_url=...), see how LLM() picks a native SDK or LiteLLM from the model string, and fix the errors each wrong prefix produces. Poixe AI example: https://api.poixe.com/v1, 186 models, official list price × 0.8."
tags: [crewai, python, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/crewai-custom-llm-base-url-cover.png"
---

![CrewAI docs: Custom OpenAI-Compatible Endpoint with LLM, custom_openai and base_url](../../../assets/images/blog/crewai-custom-llm-base-url-cover.png)

*CrewAI's LLM page, captured 2026-12-20: the "Custom OpenAI-Compatible Endpoint" block passes `custom_openai=True` together with `base_url` and `api_key`.*

CrewAI 1.15.54 landed on PyPI on 2026-12-19 (62.1k stars, MIT), and its `LLM` class no longer sends everything through LiteLLM. OpenAI, Anthropic, Gemini, Azure, Bedrock and Snowflake Cortex now run on their native SDKs, and every other provider falls back to LiteLLM. That is good for reliability and bad for old tutorials: the same `LLM(model=...)` string can now reach three completely different code paths. Here is the setup that works against an OpenAI-compatible gateway such as Poixe AI (186 models, list price × 0.8, $5 minimum top-up), and what each wrong string actually does.

## Install and the shortest working config

```bash
pip install crewai
export POIXE_API_KEY=...
```

The OpenAI SDK ships as a base dependency of `crewai` (`openai>=2.30,<3`); `litellm`, `anthropic` and `google-genai` are optional extras (`crewai[litellm]` and so on).

![crewAIInc/crewAI on GitHub](../../../assets/images/blog/crewai-custom-llm-base-url-2.png)

*The `crewAIInc/crewAI` repository on GitHub, captured 2026-12-20: MIT, 62.1k stars, 9.6k forks.*

```python
import os
from crewai import Agent, LLM

llm = LLM(
    model="deepseek-v4-flash",                   # Poixe model id, no provider prefix
    custom_openai=True,                          # force the native OpenAI SDK
    base_url="https://api.poixe.com/v1",         # stop at /v1
    api_key=os.environ["POIXE_API_KEY"],
)

agent = Agent(
    role="Research analyst",
    goal="Answer with the smallest correct answer",
    backstory="You read API documentation and never guess.",
    llm=llm,
)
```

`custom_openai=True` is the documented switch for "Custom OpenAI-Compatible Endpoint". It forces the native OpenAI provider, requires an endpoint (`base_url`, `api_base`, `OPENAI_BASE_URL` or `OPENAI_API_BASE`), and sends `model` exactly as written — so a bare Poixe ID like `deepseek-v4-flash` stays `deepseek-v4-flash` on the wire.

## How LLM() picks a provider from the model string

Reading `LLM.__new__` in the 1.15.54 source, routing runs in this order: `custom_openai=True` wins; then an explicit `provider=` argument; then a `prefix/model` string; then inference from the bare model name.

| `model=` | What CrewAI builds | Watch out |
|---|---|---|
| `deepseek-v4-flash` | Native OpenAI SDK (unknown bare names default to it) | Without `base_url`/`OPENAI_BASE_URL` it posts to `api.openai.com` and 404s |
| `gpt-6.3-astra` | Native OpenAI SDK (matched by the `gpt-` prefix) | Fine with a custom `base_url` |
| `claude-opus-5-5` | Native Anthropic SDK | Needs `ANTHROPIC_API_KEY` or `api_key=`; not the OpenAI path |
| `gemini-4-neon` | Native Gemini SDK | Not the OpenAI chat path |
| `openai/deepseek-v4-flash` | Native OpenAI SDK **only** if `base_url` or `api_base` is passed to `LLM(...)` | With only `OPENAI_BASE_URL` in the environment this drops to LiteLLM |
| `openai/gpt-6.3-astra` | Native OpenAI SDK; `base_url` may come from the environment | Known `gpt-*` names skip the LiteLLM fallback |
| `anthropic/claude-opus-5-5` | Native Anthropic SDK pointed at `base_url` | Poixe's Anthropic base is `https://api.poixe.com` — no `/v1` |
| `poixe/deepseek-v4-flash` | LiteLLM fallback | LiteLLM has no `poixe` provider; without `crewai[litellm]` you get an `ImportError` |

The `openai/` row is the trap. The source only treats an `openai/...` model as a custom-endpoint call when the prefix is `openai`, the model name is not a known OpenAI model, and `base_url`/`api_base` was passed as a constructor argument — environment variables are not checked there. So this also works without `custom_openai=True`:

```python
llm = LLM(
    model="openai/deepseek-v4-flash",
    base_url="https://api.poixe.com/v1",
    api_key=os.environ["POIXE_API_KEY"],
)
```

Move the URL into `OPENAI_BASE_URL` and the same line falls into LiteLLM instead. If you prefer environment-only configuration, keep `custom_openai=True` and let it read `OPENAI_BASE_URL`.

## Six errors and what causes each

| Symptom | Cause | Fix |
|---|---|---|
| `ValueError: custom_openai=True requires base_url, api_base, OPENAI_BASE_URL, or OPENAI_API_BASE` | The switch was set with no endpoint anywhere | Pass `base_url=` or export `OPENAI_BASE_URL` |
| `ImportError: Unable to initialize LLM with model '...'` | The string matched no native provider and `litellm` is not installed | Fix the prefix, or `pip install 'crewai[litellm]'` |
| `MissingAPIKeyError` naming `OPENAI_API_KEY` | No `api_key=` and no key in the environment; older `crewai create flow` projects leave a `YOUR_API_KEY` placeholder that counts as missing | Set `api_key=` explicitly or export the named variable |
| 404 on every call, in a few seconds | Bare model name plus no `base_url`, so the native OpenAI SDK called `api.openai.com` | Pass `base_url="https://api.poixe.com/v1"` |
| 400 mentioning `reasoning_effort` or "Function tools with reasoning_effort are not supported" | `reasoning_effort` sent to a model or endpoint that rejects it; GPT-6 class models also reject the combination on `/v1/chat/completions` | CrewAI retries once without `reasoning_effort` (or with `none` when the error offers it) and remembers the rejection per endpoint+model for the process; with `custom_openai=True` it never upgrades to Responses — set `api="responses"` yourself where the vendor supports it |
| Warning that the model is unknown, then context-dependent tool output gets truncated | The model is not in CrewAI's built-in context catalogue, so it assumes 8,192 tokens and uses 85% of it | Set `context_window_size` to the model's real window, e.g. `1048576` for `gemini-4-neon` |

Two more behaviours from the same source are worth knowing before you debug a flaky crew. An empty answer is resent once before `EmptyLLMResponseError` is raised (a `ValueError` subclass). And `max_retries` defaults to 2, so a slow upstream plus the OpenAI SDK's own retries can multiply wait time; with Poixe's main endpoint, which has a 120-second Cloudflare timeout, set `timeout` below that so you get a retryable client timeout instead of a gateway cut — or switch to the secondary endpoint from the docs for long streaming.

## What Poixe charges behind that base URL

Vendor list price, then the platform discount, from a USD balance. On 2026-12-20 the discount is 8.0折 (× 0.8):

| Model | List in / out per 1M | Poixe in / out per 1M |
|---|---|---|
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 |
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8.00 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `claude-sonnet-5-5` | $2 / $10 | $1.60 / $8.00 |
| `deepseek-v4-flash` | $0.2985 / $1.194 | $0.24 / $0.96 |

`GET https://api.poixe.com/v1/models` returned 186 ids on 2026-12-20, the site advertises about 106 free models, and top-ups start at $5.

## Sources

- [CrewAI docs — LLMs](https://docs.crewai.com/en/concepts/llms) (native SDK list, custom OpenAI-compatible endpoint, context window, common issues) — checked 2026-12-20
- [CrewAI source — `llm.py`](https://github.com/crewAIInc/crewAI/blob/main/lib/crewai/src/crewai/llm.py) (routing order, `custom_openai` requirement, prefix handling) and [`openai/completion.py`](https://github.com/crewAIInc/crewAI/blob/main/lib/crewai/src/crewai/llms/providers/openai/completion.py) (reasoning retry, `api` default, missing key)
- [`crewai` on PyPI](https://pypi.org/project/crewai/) (1.15.54, 2026-12-19; `openai>=2.30,<3` base dependency) and [crewAIInc/crewAI on GitHub](https://github.com/crewAIInc/crewAI) (MIT, 62.1k stars, queried 2026-12-20)
- [Poixe Docs — Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url) and [Protocol compatibility](https://docs.poixe.com/en/api-reference/introduction/protocols) (no protocol conversion; Chat Completions is the recommended default)
- Poixe live checks on 2026-12-20: `GET https://api.poixe.com/v1/models` → 186 ids; price API (`backend.poixe.com/api/tool/price_v2`) discount 0.8 for the models above
