---
title: "Google ADK custom endpoint: LiteLlm api_base, native OpenAILlm and why a bare claude-* asks for Vertex (2026)"
pubDatetime: 2026-12-20T13:15:00Z
modDatetime: 2026-12-20T13:15:00Z
description: "Point Google ADK 2.17 at an OpenAI-compatible gateway: LiteLlm(model=..., api_base=...), native OpenAILlm(base_url=...), AnthropicLlm with an AsyncAnthropic client, and the exact errors each wrong model string produces. Poixe AI: https://api.poixe.com/v1, 186 models, list price × 0.8."
tags: [google-adk, python, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/google-adk-custom-endpoint-cover.png"
---

![Google ADK docs: LiteLLM model connector for ADK agents](../../../assets/images/blog/google-adk-custom-endpoint-cover.png)

*ADK's LiteLLM connector page, captured 2026-12-20: the connector advertises "over 100+ LLMs", and the docs still lead with `LiteLlm(model="openai/gpt-4o")`.*

Google ADK (Agent Development Kit) Python hit 2.17.1 on PyPI on 2026-12-17 (22.7k stars on GitHub, Apache-2.0). It is Google's agent framework, so the happy path is Gemini — but the model registry now resolves model strings to a handful of provider classes, and a gateway like Poixe AI (186 models, list price × 0.8, $5 minimum top-up) only works with two of them out of the box. A bare `claude-opus-5-5` string asks for a Google Cloud project. A bare `gpt-6.3-astra` string posts to `api.openai.com` and cannot take a `base_url`. Here is what each string does and the three configurations that actually reach a third-party endpoint.

## The four routes ADK picks from a model string

ADK's `google/adk/models/__init__.py` registers regexes per class, and `LLMRegistry.resolve()` walks them in order:

| `model=` | ADK class | Wire protocol | Where it goes |
|---|---|---|---|
| `gemini-4-neon`, `gemma-4-*` | `Gemini` | Gemini Content | Google AI Studio (`GOOGLE_API_KEY`) or Vertex |
| `claude-opus-5-5` (bare `claude-*`) | `Claude` | Anthropic Messages via Vertex | `AsyncAnthropicVertex`; needs `GOOGLE_CLOUD_PROJECT` + `GOOGLE_CLOUD_LOCATION` |
| `gpt-6.3-astra`, `o3-*` | `OpenAILlm` (extra `google-adk[openai]`) | Chat Completions | OpenAI default; the string cannot carry a `base_url` |
| `openai/gpt-6.3-astra`, `anthropic/claude-opus-5-5`, `deepseek/...` | `LiteLlm` (extra `google-adk[extensions]`) | provider handler | LiteLLM; `api_base` passed as a kwarg |
| any other bare name | — | — | `ValueError: Model deepseek-v4-flash not found.` |

The docs say this out loud for Claude: in Python "a bare `claude-*` model string routes to the Google Cloud backend and requires Google Cloud project settings. To use the Anthropic API from Python, pass an `AnthropicLlm` instance instead of a string." ADK Python 2.9.0 and later send every `claude-*` string to the `Claude` class. If `GOOGLE_CLOUD_PROJECT` is unset, the error you get is generated in `anthropic_llm.py`:

> `Model 'claude-opus-5-5' resolves to Claude served from Vertex AI, so GOOGLE_CLOUD_PROJECT and GOOGLE_CLOUD_LOCATION must be set ... To call the Anthropic API directly with an ANTHROPIC_API_KEY instead, pass a model instance configured for the Anthropic API rather than a bare model name.`

Bare `gpt-*` names resolve to the native `OpenAILlm` only when the `openai` package is installed (`pip install "google-adk[openai]"`). Without it the registry drops the pattern and you get the `Model gpt-6.3-astra not found.` message that tells you to install `google-adk[openai]`.

![google/adk-python on GitHub](../../../assets/images/blog/google-adk-custom-endpoint-2.png)

*`google/adk-python` on GitHub, captured 2026-12-20: Apache-2.0, 22.7k stars, 4.6k forks, latest commit "docs: fix README steps that fail on..."*

## Option 1: LiteLlm with api_base (works for every Poixe model)

```bash
pip install "google-adk[extensions]"   # pulls litellm>=1.84,<1.106.3, anthropic>=0.78
export POIXE_API_KEY=...
```

```python
from google.adk.agents import LlmAgent
from google.adk.models.lite_llm import LiteLlm

agent = LlmAgent(
    name="poixe_agent",
    model=LiteLlm(
        model="openai/gpt-6.3-astra",              # provider prefix tells LiteLLM which handler to use
        api_base="https://api.poixe.com/v1",       # openai/ needs /v1
        api_key=os.environ["POIXE_API_KEY"],
    ),
    instruction="Answer in one short paragraph.",
)
```

`LiteLlm.__init__(model, **kwargs)` stores every extra keyword in `_additional_args` and forwards it to `litellm.completion()`, so `api_base`, `api_key`, `timeout`, `num_retries` and `drop_params` behave exactly as they do in LiteLLM. Trailing slashes on `api_base` are stripped. Two protocol details matter with Poixe:

- For `openai/<id>` use `https://api.poixe.com/v1` (Chat Completions lives at `/v1/chat/completions`). This is the recommended protocol on Poixe and covers GPT, Gemini, DeepSeek and Claude model IDs.
- For `anthropic/<id>` pointing at Poixe's Messages endpoint (`/v1/messages`), use `https://api.poixe.com` without `/v1`, the same base its Claude Code guide exports.

If you prefer environment variables over the constructor, LiteLLM reads `OPENAI_API_KEY` and `OPENAI_BASE_URL` for the `openai/` handler. The docs also flag a Windows issue: LiteLLM can raise `UnicodeDecodeError` reading cached files under cp1252, fixed by setting `PYTHONUTF8=1`. And read the security notice on the connector page — LiteLLM 1.82.7/1.82.8 were compromised on PyPI on 2026-03-24, which is why ADK now requires `litellm>=1.84`.

## Option 2: native OpenAILlm with base_url

```python
from google.adk.integrations.openai import OpenAILlm

model = OpenAILlm(
    model="gpt-6.3-astra",
    base_url="https://api.poixe.com/v1",
    api_key=os.environ["POIXE_API_KEY"],
)
```

`OpenAILlm` constructs `AsyncOpenAI(api_key=..., base_url=...)` and calls `chat.completions.create`, streaming included (`stream_options: {"include_usage": true}`). If you leave `api_key`/`base_url` empty, the OpenAI SDK falls back to `OPENAI_API_KEY` and `OPENAI_BASE_URL`. Two limits: only function declarations become tools — a warning is logged for anything else ("Skipping a tool with no function declarations; only function tools are supported on the Chat Completions API") — and the Responses API is a separate class, `OpenAIResponsesLlm`, imported from the same package.

## Option 3: AnthropicLlm with an AsyncAnthropic client

```python
from anthropic import AsyncAnthropic
from google.adk.models.anthropic_llm import AnthropicLlm

client = AsyncAnthropic(api_key=os.environ["POIXE_API_KEY"],
                        base_url="https://api.poixe.com")   # no /v1; SDK appends /v1/messages
model = AnthropicLlm(model="claude-opus-5-5", client=client)
```

`AnthropicLlm` (ADK Python 1.20.0+) reads `ANTHROPIC_API_KEY` when no client is passed, defaults `max_tokens` to 8192, and supports Anthropic's five thinking effort levels through `AnthropicGenerateContentConfig`. The base class is the Anthropic API client; the `Claude` subclass expects `AsyncAnthropicVertex` and raises `Claude requires an AsyncAnthropicVertex client.` if handed a plain `AsyncAnthropic`.

## Errors, causes, fixes

| Symptom | Cause | Fix |
|---|---|---|
| `Model deepseek-v4-flash not found.` | Bare name matches no registered regex | Use `openai/deepseek-v4-flash` via `LiteLlm`, or pass a model instance |
| `... requires the openai package ... google-adk[openai]` | `gpt-*` string without the extra | `pip install "google-adk[openai]"` |
| `... GOOGLE_CLOUD_PROJECT and GOOGLE_CLOUD_LOCATION must be set` | Bare `claude-*` string | Pass `AnthropicLlm(model=..., client=AsyncAnthropic(...))` |
| Requests show up at `api.openai.com` | Bare `gpt-*` string, no `base_url` | Pass `OpenAILlm(base_url=...)` or use `LiteLlm` |
| `Claude requires an AsyncAnthropicVertex client.` | `Claude(model=..., client=AsyncAnthropic(...))` | Use `AnthropicLlm` for the Anthropic API backend |
| 401 from the gateway | Key in the wrong env var | `api_key=` on `LiteLlm`/`OpenAILlm`; `ANTHROPIC_API_KEY` for `AnthropicLlm` |

## What it costs on Poixe (2026-12-20)

Poixe's `price_v2` feed lists a per-model discount level of `0.8` for the 2000 tier, and the docs quote the list price before that multiplier:

| Model ID | List $/M in · out | Poixe ×0.8 |
|---|---|---|
| `claude-haiku-5-5` | 0.10 · 0.50 | 0.08 · 0.40 |
| `claude-sonnet-5-5` | 2 · 10 | 1.60 · 8 |
| `claude-opus-5-5` | 4 · 20 | 3.20 · 16 |
| `claude-fable-5-2` | 8 · 40 | 6.40 · 32 |
| `gpt-6.2-sol` | 2 · 10 | 1.60 · 8 |
| `gpt-6.3-astra` | 8 · 40 | 6.40 · 32 |
| `gemini-4-neon` | 3 · 15 | 2.40 · 12 |

The `/v1/models` endpoint returned 186 IDs on 2026-12-20 and about 106 models are listed as free. Top-ups start at $5. Every request shares one base URL, but only for the protocol it speaks — Poixe explicitly does not translate between Chat Completions, Responses, Anthropic Messages and Gemini Content. ADK agents that run longer than the primary endpoint's 120-second Cloudflare timeout should switch `api_base` to a secondary host (`api-eu-central-1-dc8.poixe.com`, ~600s limit).

## Sources

- Google ADK docs: [LiteLLM connector](https://adk.dev/agents/models/litellm/), [Anthropic Claude models](https://adk.dev/agents/models/anthropic/), [OpenAI models](https://adk.dev/agents/models/openai/), [AI models overview](https://adk.dev/agents/models/)
- Source: [adk-python `models/__init__.py`](https://github.com/google/adk-python/blob/main/src/google/adk/models/__init__.py), [`registry.py`](https://github.com/google/adk-python/blob/main/src/google/adk/models/registry.py), [`lite_llm.py`](https://github.com/google/adk-python/blob/main/src/google/adk/models/lite_llm.py), [`anthropic_llm.py`](https://github.com/google/adk-python/blob/main/src/google/adk/models/anthropic_llm.py), [`integrations/openai`](https://github.com/google/adk-python/tree/main/src/google/adk/integrations/openai)
- [google-adk on PyPI](https://pypi.org/project/google-adk/) and [github.com/google/adk-python](https://github.com/google/adk-python) (queried 2026-12-20)
- Poixe AI: [Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url), [Protocol compatibility](https://docs.poixe.com/en/api-reference/introduction/protocols), [Claude Code guide](https://docs.poixe.com/en/use-cases/code/claude-code), [pricing](https://poixe.com/pricing)
