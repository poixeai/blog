---
title: "DSPy custom base URL: dspy.LM api_base, model_type='chat' and the gpt-5 temperature error (2026)"
pubDatetime: 2026-12-20T14:08:00Z
modDatetime: 2026-12-20T14:08:00Z
description: "Point DSPy 3.5 at an OpenAI-compatible relay with dspy.LM(api_base=...), understand why model_type defaults to Responses for openai/ IDs, what engine='auto' vs 'lm15' vs 'litellm' does after the 3.5 lm15 rewrite, and fix the gpt-5 reasoning-model ValueError. Poixe AI example: https://api.poixe.com/v1, 186 models, list price × 0.8."
tags: [dspy, openai-compatible, base-url, python, tutorial]
draft: false
ogImage: "../../../assets/images/blog/dspy-custom-base-url-cover.png"
---

![DSPy docs: dspy.LM signature with model_type and engine parameters](../../../assets/images/blog/dspy-custom-base-url-cover.png)

*The `dspy.LM` API reference, captured 2026-12-20: version 3.5.1, and the two parameters that decide where your request actually goes — `model_type` and `engine`.*

DSPy 3.5.1 landed on PyPI on December 18, 2026, and it changed the plumbing under `dspy.LM`. The LiteLLM layer that used to sit behind every call is gone from the default path: 3.5 bundles the "lm15" engine objects inside DSPy, makes LiteLLM an optional extra, and adds an `engine=` switch. If you follow a pre-3.5 tutorial that just sets `api_base`, one of two things happens — it works via a compatibility fallback, or your openai-prefixed call quietly goes to the Responses API.

Here is the setup against an OpenAI-compatible relay such as Poixe AI (`https://api.poixe.com/v1`, 186 model IDs on 2026-12-20, list price × 0.8, $5 minimum top-up), plus the defaults that will bite.

## The four lines that connect

```python
import os, dspy

lm = dspy.LM(
    "openai/deepseek-v4-flash",
    api_base="https://api.poixe.com/v1",   # stop at /v1
    api_key=os.environ["POIXE_API_KEY"],
    model_type="chat",
)
dspy.configure(lm=lm)
print(lm("Reply with: ok"))
```

This is the pattern DSPy's own installation page gives for "an OpenAI-compatible Chat Completions server using bearer authentication": an `openai/` prefix, `api_base`, `api_key`. The extra `model_type="chat"` is not cosmetic — see the next section.

`dspy.LM` keeps the model string in `provider/model` form. The OpenAI native engine posts chat requests to `{base_url}/chat/completions` and Responses requests to `{base_url}/responses`, so the base URL must include `/v1`; `https://api.poixe.com/v1/chat/completions` would become a 404.

## model_type="auto" sends OpenAI models to Responses

From the 3.5 migration notes: `model_type="auto"` (the default) "follows lm15's native API family: OpenAI/Azure use Responses; other providers keep their native dialects." Explicit values `chat`, `responses` and `text` retain the selection.

That is the trap on a relay. Poixe's docs say the platform performs no protocol conversion, and Responses is "only available when the model provider you want to call supports Responses itself." Chat Completions is the documented default and works across the catalogue. Two safe habits:

- `model_type="chat"` for anything whose vendor may not expose Responses — Claude, Gemini, DeepSeek IDs.
- `model_type="responses"` only for models you know answer `/v1/responses`, such as `gpt-6.3-astra`.

Under the hood the routing is visible in `dspy/clients/engines/lm15_engine.py`: with `model_type="chat"` the router resolves an `openai-chat` provider; `auto` resolves the plain OpenAI provider, which is the Responses implementation.

![stanfordnlp/dspy on GitHub](../../../assets/images/blog/dspy-custom-base-url-2.png)

*The `stanfordnlp/dspy` repository, captured 2026-12-20: MIT, 39.6k stars, latest release 3.5.1.*

## engine: auto, lm15 or litellm

DSPy 3.5's new `engine` parameter decides which backend turns a `Request` into HTTP:

| `engine=` | Behaviour |
|---|---|
| `"auto"` (default) | prefers native lm15; may pick optional LiteLLM **before provider I/O** for unsupported routes, settings or representations |
| `"lm15"` | native only; refuses unsupported mappings instead of substituting a backend |
| `"litellm"` | explicit compatibility backend; requires `pip install "dspy[litellm]"` |

Auth failures, timeouts and provider errors never cause a switch of backend. Without the extra, requesting LiteLLM raises an installation error naming the package. One more constraint: `model_type="text"` (legacy text completions) always goes through the optional LiteLLM engine, not native lm15.

If you install the LiteLLM extra, note what the docs say about versions: DSPy excludes LiteLLM 1.106.0–1.106.7 and 1.108.0–1.108.3 from that extra because those releases import MCP 2 gateway code on ordinary Responses and tool calls, even when no gateway is requested; LiteLLM 1.108.4 fixes it.

## The gpt-5 temperature error

`dspy.LM.__init__` inspects the model id, and anything matching the `gpt-5` family (dotted versions included, plus `o1`/`o3`/`o4`/`o5`, with `-chat` variants exempt) must satisfy two rules. Otherwise you get, before any network call:

```
LMConfigurationError: OpenAI's reasoning models require passing temperature=1.0 or None
and max_tokens >= 16000 or None to `dspy.LM(...)`, e.g.,
dspy.LM('openai/gpt-5', temperature=1.0, max_tokens=16000)
```

Poixe lists `gpt-5.6-luna`, `gpt-5.5`, `gpt-5.4-pro` and more, so this fires in real life as soon as someone copies `temperature=0` from a classification or eval script. Either pass `temperature=1.0` with `max_tokens=16000` (or leave both `None`), or pick a non-gpt-5 family id. `gpt-6.3-astra` and `claude-sonnet-5-5` are not matched by the regex.

## Timeouts, retries, cache

- **Timeout**: the native engine's default is 600 seconds. Poixe's primary endpoint (`https://api.poixe.com`) sits behind Cloudflare with a 120-second forced timeout, so a 600-second client timeout just waits for a gateway cut. Pass `timeout=100` (a number of seconds or an `httpx.Timeout`), or move long runs to the secondary endpoint `https://api-eu-central-1-dc8.poixe.com` (~600s).
- **Retries**: `num_retries=3` by default, with exponential backoff; DSPy owns retries on the native path.
- **Response cache**: `cache=True` by default. Cache entries written by DSPy 3.4's ordinary calls used a different key and are not read in 3.5 — after upgrading, each cached prompt is generated once again. Nothing errors; you just pay for one regeneration.
- **Prompt caching**: `prompt_cache=CacheConfig(...)` is provider-side caching and is separate from the response cache. It needs the native engine or a canonical custom engine and may incur cache-write charges; explicit `Request` calls use only `Request.config.cache`.
- **Embeddings**: `dspy.Embedder` now calls the OpenAI SDK against OpenAI-compatible endpoints. Poixe's `/v1/models` returned 186 IDs on 2026-12-20 with no embedding or rerank entries, so plan on a callable embedder rather than a hosted one.

## What Poixe charges behind that base URL

Vendor list price, then the platform discount. On 2026-12-20 that discount is 8.0折 (× 0.8):

| Model | List in / out per 1M | Poixe in / out per 1M |
|---|---|---|
| `gpt-5.6-luna` | $0.20 / $1.20 | $0.16 / $0.96 |
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8.00 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `claude-sonnet-5-5` | $2 / $10 | $1.60 / $8.00 |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 |
| `deepseek-v4-flash` | $0.2985 / $1.194 | $0.24 / $0.96 |

The site advertises about 106 free models and a $5 minimum top-up. Model IDs on Poixe are hyphenated without a vendor prefix, so the DSPy string becomes `openai/claude-sonnet-5-5` — the prefix is DSPy's routing hint, the part after the slash is the exact ID from `GET /v1/models`.

## Sources

- [DSPy — Setting up DSPy](https://dspy.ai/current/getting-started/installation/) (OpenAI-compatible `dspy.LM` example, LiteLLM extra exclusions, native providers)
- [DSPy — The LM Contract (lm15)](https://dspy.ai/current/community/normalized-lm-api-migration/) (`model_type` defaults, engine selection, cache keys, timeout default, 600s native default)
- [DSPy API reference — `dspy.LM`](https://dspy.ai/current/api/models/LM/) (signature, `engine` parameter, custom-engine rules)
- DSPy source: [`dspy/clients/lm.py`](https://github.com/stanfordnlp/dspy/blob/main/dspy/clients/lm.py) (reasoning-model regex and `LMConfigurationError`), [`dspy/clients/engines/lm15_engine.py`](https://github.com/stanfordnlp/dspy/blob/main/dspy/clients/engines/lm15_engine.py), [`lm15/providers/openai.py`](https://github.com/stanfordnlp/dspy/blob/main/dspy/_vendor/lm15/providers/openai.py) and [`openai_chat.py`](https://github.com/stanfordnlp/dspy/blob/main/dspy/_vendor/lm15/providers/openai_chat.py) (URL paths)
- [`dspy` on PyPI](https://pypi.org/project/dspy/) (3.5.1, 2026-12-18) and [stanfordnlp/dspy on GitHub](https://github.com/stanfordnlp/dspy) (MIT, 39.6k stars, queried 2026-12-20)
- [Poixe Docs — Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url) and [Text API protocol compatibility](https://docs.poixe.com/en/api-reference/introduction/protocols)
- Poixe live checks on 2026-12-20: `GET https://api.poixe.com/v1/models` → 186 ids, no embedding/rerank ids; price API (`backend.poixe.com/api/tool/price_v2`) discount 0.8
