---
title: "Haystack custom OpenAI endpoint: api_base_url, OPENAI_BASE_URL and the 404 traps (2026)"
pubDatetime: 2026-12-21T10:15:00Z
modDatetime: 2026-12-21T10:15:00Z
description: "Point Haystack's OpenAIChatGenerator at any OpenAI-compatible gateway: where api_base_url goes, what OPENAI_BASE_URL does, how Secret serializes, why retries stack, and the 404/401 errors you will hit. Poixe AI base URL and 2026 prices included."
tags: [haystack, openai-compatible, api-gateway, rag, python]
draft: false
ogImage: "../../../assets/images/blog/haystack-custom-openai-base-url-cover.png"
---

![deepset-ai/haystack GitHub social preview: 27k stars, 4k forks](../../../assets/images/blog/haystack-custom-openai-base-url-cover.png)

*GitHub's social preview for `deepset-ai/haystack`, downloaded 2026-12-21: 27k stars, 4k forks, Apache-2.0.*

Haystack is deepset's open-source orchestration framework for RAG pipelines and agents. The repo has 27,292 stars and its newest release is **v3.6.0** (2026-12-10). Its chat component, `OpenAIChatGenerator`, talks to OpenAI by default — but switching it to a gateway, vLLM or a corporate proxy is one parameter.

That parameter is `api_base_url`, and Haystack's docs describe it in five words: "An optional base URL." Everything else you need to know lives in the source. Here is what the 3.6.0 code actually does.

## The constructor, parameter by parameter

```python
from haystack.components.generators.chat import OpenAIChatGenerator
from haystack.dataclasses import ChatMessage
from haystack.utils import Secret

gen = OpenAIChatGenerator(
    api_key=Secret.from_env_var("POIXE_API_KEY"),
    model="deepseek-v4-flash",
    api_base_url="https://api.poixe.com/v1",
    timeout=60,
    max_retries=1,
    generation_kwargs={"max_completion_tokens": 512},
)
print(gen.run([ChatMessage.from_user("One sentence on what a reranker does.")])["replies"][0].text)
```

| Parameter | Default | What it does |
|---|---|---|
| `api_key` | `Secret.from_env_var("OPENAI_API_KEY")` | Resolved when the client is built, not at import |
| `model` | `gpt-5.6-terra` | Sent to the endpoint unchanged |
| `api_base_url` | `None` | Passed to the OpenAI client as `base_url` |
| `timeout` | 30s (`OPENAI_TIMEOUT`, deprecated) | Haystack 3.7 will ignore that env var |
| `max_retries` | 5 (`OPENAI_MAX_RETRIES`, deprecated) | Handed to the OpenAI client |
| `generation_kwargs` | `{}` | Extra request body fields; `stream_options` defaults to `{"include_usage": True}` when streaming |
| `http_client_kwargs` | `None` | Builds the underlying httpx client (proxies, TLS, limits) |
| `include_rate_limit_headers` | `False` | Copies `x-ratelimit-*` headers into `meta.rate_limit_headers` |

## api_base_url vs OPENAI_BASE_URL

`api_base_url` wins whenever you set it. If you leave it as `None`, Haystack passes `base_url=None` to the OpenAI client and lets the SDK decide — and the SDK reads `OPENAI_BASE_URL` from the environment (checked in openai-python v3.74.1, released 2026-12-18). Haystack itself defines no base-URL environment variable.

That distinction matters in practice:

- In a serialized pipeline YAML, an explicit `api_base_url` is visible; an env fallback is invisible.
- An explicit value is also how you avoid the classic "the pipeline is still calling OpenAI" bug when the env var is missing in a worker process.
- The value should end at `/v1` (or whatever your gateway's API root is). The SDK appends `/chat/completions`, so putting the full path in `api_base_url` produces a doubled route and a 404.

## Pipelines keep the key as an env reference

Haystack's `to_dict()` stores `api_base_url` literally, while `api_key` serializes as a `Secret` — just the variable name, never the value:

![Haystack docs: serialized pipeline YAML showing api_base_url null and api_key as an env_var Secret](../../../assets/images/blog/haystack-custom-openai-base-url-2.png)

*Screenshot of the "In YAML" section of the OpenAIChatGenerator docs, 2026-12-21: `api_base_url` is a plain parameter, `api_key` stays an `env_var` reference.*

So the same pipeline can be pointed at a different gateway per environment by overriding `api_base_url`, while the credential stays an environment lookup. A missing variable raises, at client construction: `ValueError: None of the following authentication environment variables are set: ('OPENAI_API_KEY',)`.

## Two things that bite when you self-host or relay

**Retries stack.** Haystack's `max_retries` default is 5, and it is passed straight to the OpenAI client. Your gateway may also retry internally, so a single slow upstream model can turn one failed call into a long chain of retries. Setting `max_retries=1` (or 2) plus `timeout=60` is a saner default against a third-party endpoint.

**Reasoning models and tools over Chat Completions.** The docstring is explicit: for `gpt-5.6`, `gpt-6-sol`, `gpt-6-luna` and `gpt-6.1-terra`, Chat Completions accepts tools only with `reasoning_effort: "none"`. If you pass `tools` and no `reasoning_effort`, the component sends `"none"` for you. To combine reasoning with tools, the component's own advice is to switch to `OpenAIResponsesChatGenerator` — which also accepts `api_base_url`, but speaks the Responses API, not Chat Completions.

## Error table

| Symptom | Likely cause |
|---|---|
| `ValueError: None of the following authentication environment variables are set: ('OPENAI_API_KEY',)` | You passed no `api_key` and the env var is missing in that process |
| 401 from the gateway | `api_key` still defaults to `OPENAI_API_KEY`, so an OpenAI key is being sent to your gateway |
| 404 on the first run | `/v1` missing from or doubled in `api_base_url` |
| "model not found" | The `model` string must match the gateway's `/v1/models` IDs exactly |
| `max_completion_tokens` rejected | Some backends still expect `max_tokens` inside `generation_kwargs` |

## The rest of the family uses the same switch

`api_base_url` is not unique to the chat generator: `OpenAIResponsesChatGenerator`, `OpenAIDocumentEmbedder` (default `text-embedding-3-small`) and `OpenAIImageGenerator` all take it. Note that the old non-chat `OpenAIGenerator` is not in the 3.6.0 `generators` directory any more — it only ships `chat/`, image generation and utils, so older tutorials that import it will not run on current Haystack.

## Poixe AI numbers (checked 2026-12-20)

Poixe AI forwards four protocols separately without converting between them. Haystack sends Chat Completions, so pick a model that supports it. Base URL `https://api.poixe.com/v1`; `/v1/models` listed 186 IDs, about 106 of them free; top-up starts at $5, and the 2000 tier is 20% off official list price (right column).

| Model | Official (in / out per 1M) | Poixe 20% off |
|---|---|---|
| deepseek-v4-flash | $0.2985 / $1.194 | $0.24 / $0.96 |
| gpt-6.3-astra | $8 / $40 | $6.40 / $32 |
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8 |
| gemini-helium | $1.50 / $7.50 | $1.20 / $6 |

## Sources

- Haystack repository and source, tag v3.6.0 (2026-12-10): https://github.com/deepset-ai/haystack — `haystack/components/generators/chat/openai.py`, `openai_responses.py`, `haystack/utils/auth.py`
- OpenAIChatGenerator documentation: https://docs.haystack.deepset.ai/docs/openaichatgenerator
- openai-python v3.74.1 (2026-12-18), `src/openai/lib/_client_auth.py` (`OPENAI_BASE_URL` lookup): https://github.com/openai/openai-python
- Poixe AI pricing and docs: https://poixe.com/pricing , https://docs.poixe.com
