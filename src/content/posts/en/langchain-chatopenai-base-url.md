---
title: "LangChain ChatOpenAI base_url: use a third-party API key in 3 lines (2026)"
pubDatetime: 2026-12-20T00:12:00Z
modDatetime: 2026-12-20T00:12:00Z
description: "Point LangChain's ChatOpenAI at any OpenAI-compatible API: base_url vs OPENAI_API_BASE vs OPENAI_BASE_URL, stream_usage defaults, max_completion_tokens, structured output, and 5 errors with fixes. Example uses Poixe AI (https://api.poixe.com/v1, 186 models, checked 2026-12-20)."
tags: [langchain, openai-compatible, base-url, api-key, tutorial, python]
draft: false
ogImage: "../../../assets/images/blog/langchain-chatopenai-base-url-cover.png"
---

![LangChain documentation: ChatOpenAI integration page](../../../assets/images/blog/langchain-chatopenai-base-url-cover.png)

*LangChain's ChatOpenAI integration docs. The yellow callout ("API scope") is the one to read before pointing it at a relay. Source: docs.langchain.com, captured 2026-12-20.*

Every tutorial that tells you to swap a key in LangChain leaves out the same three things: which of the two environment variables wins, why streaming token counts suddenly come back empty, and which non-standard fields LangChain quietly throws away. Here is the whole setup, with the defaults spelled out.

The target is Poixe AI, which speaks the OpenAI Chat Completions protocol at `https://api.poixe.com/v1` and lists 186 model IDs (`/v1/models`, checked December 20, 2026), priced at 20% off list with a $5 minimum top-up.

## The three lines

```python
import os
from langchain_openai import ChatOpenAI

llm = ChatOpenAI(
    model="claude-sonnet-5-5",
    base_url="https://api.poixe.com/v1",
    api_key=os.environ["POIXE_API_KEY"],
)

print(llm.invoke("Reply with: connection test passed.").content)
```

Install with `pip install -U langchain-openai` (version 1.8.11 on PyPI, checked December 20, 2026). That is the whole change: `base_url`, `api_key`, `model`.

## base_url vs OPENAI_API_BASE vs OPENAI_BASE_URL

LangChain documents a strict order, first match wins:

| Order | Setting | Who reads it |
|---|---|---|
| 1 | `base_url` (or `openai_api_base`) argument | LangChain, at init |
| 2 | `OPENAI_API_BASE` | LangChain, at init |
| 3 | `OPENAI_BASE_URL` | the underlying `openai` SDK client |

Watch order 3, because it has a side effect: LangChain inspects `OPENAI_BASE_URL` to decide whether to default-enable `stream_usage`, and when the variable is set it leaves the default **off** — plenty of non-OpenAI endpoints do not report streaming token usage. So if you configure the endpoint through `OPENAI_BASE_URL` and later wonder why `AIMessage.usage_metadata` is empty, that is not a bug. Pass `stream_usage=True` explicitly:

```python
llm = ChatOpenAI(model="claude-sonnet-5-5", base_url="https://api.poixe.com/v1", api_key=key, stream_usage=True)
```

Two variables for one setting is how "works on my machine" starts. Pick `base_url` in code and set the env var only for the key.

## Model IDs: copy them exactly as the endpoint lists them

Relays and official vendors do not share an ID format. Poixe uses hyphenated names where OpenAI-style docs often show dots: `claude-sonnet-5-5`, `claude-opus-5-5`, `claude-haiku-5-5`, `gpt-6.1-terra`, `gpt-6.3-astra`, `gemini-helium`, `gemini-3.8-flash`, `deepseek-v4-flash`, `kimi-k3`. Pull the live list with `GET https://api.poixe.com/v1/models` and validate the ID before debugging anything else — a wrong ID comes back as a 404 that looks like a wrong endpoint.

The base URL must include `/v1`. `ChatOpenAI` appends `/chat/completions` (or `/responses`) itself, so `https://api.poixe.com/v1` is right and `https://api.poixe.com/v1/chat/completions` turns into a 404.

![LangChain docs: OpenAI-compatible endpoints section with the base_url snippet](../../../assets/images/blog/langchain-chatopenai-base-url-2.png)

*The official "OpenAI-compatible endpoints" snippet, plus the warning that non-standard fields are dropped. Source: docs.langchain.com, captured 2026-12-20.*

## Streaming, token limits and timeouts

- `max_tokens` is deprecated by OpenAI and LangChain converts it to `max_completion_tokens` internally. On reasoning models that cap includes reasoning tokens, so the old habit of setting `max_tokens=512` can return an empty `content`. Leave it `None` or set it generously.
- `timeout` and `max_retries` are constructor arguments passed through to the SDK. Poixe's main endpoint caps requests at 120 seconds, so long generations need streaming rather than a bigger client timeout.
- Streaming usage is a second flag in `invoke()`: `llm.invoke("...", stream_usage=True)`.

## What survives a relay, and what does not

The docs are upfront: `ChatOpenAI` targets the official OpenAI API specification only. Non-standard response fields from third-party providers — `reasoning_content`, `reasoning`, `reasoning_details` — **are not extracted or preserved**. If you need a vendor's thinking output, use that vendor's package (`langchain-deepseek`, `langchain-anthropic`) or a router package instead, and keep plain `ChatOpenAI` for the models that speak standard Chat Completions.

Tool calling and structured output work as usual, with one caveat each: `with_structured_output(Schema)` defaults to function calling, and `method="json_schema"` needs the endpoint to implement OpenAI's `response_format` JSON schema — confirm that before relying on strict mode. And `ChatOpenAI` sends multi-part `SystemMessage` content as an array of text blocks; if a third-party proxy only accepts a plain string for `system.content`, flatten the message first.

## Five errors and what actually caused them

| Symptom | Cause to check |
|---|---|
| 401 `Incorrect API key provided` | Key from the wrong dashboard, or the env var is unset and `None` got passed |
| 404 `model_not_found` | ID copy-pasted in the dot format (`claude-sonnet-5.5`) instead of the endpoint's `claude-sonnet-5-5` |
| 404 on `/chat/completions` | `base_url` missing `/v1`, or already including `/chat/completions` |
| Empty `content`, no error | `max_tokens` too small for a reasoning model, or `max_completion_tokens` reached |
| `usage_metadata` is `None` while streaming | `OPENAI_BASE_URL` is set, so `stream_usage` defaulted off — pass `stream_usage=True` |

## What a Poixe key costs per million tokens

Poixe's published rates are official list price × 0.8 (pricing endpoint, December 20, 2026):

| Model ID | Input / 1M | Output / 1M | 100K in + 10K out |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| gpt-6.1-terra | $0.80 | $4.00 | $0.120 |
| gemini-helium | $1.20 | $6.00 | $0.180 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

One key covers all 186 IDs, roughly 106 of them free with daily quotas. The same key works in Claude Code (`https://api.poixe.com`, no `/v1`, Anthropic Messages) and the OpenAI SDK (`https://api.poixe.com/v1`), so a LangChain script and an agent CLI can share one wallet.

## Sources

- [LangChain docs — ChatOpenAI integration](https://docs.langchain.com/oss/python/integrations/chat/openai): base URL resolution order and `stream_usage` default, `max_tokens` → `max_completion_tokens`, `with_structured_output` methods, "API scope" note on non-standard fields, multi-part system messages (checked 2026-12-20)
- [LangChain docs — Providers and models: OpenAI-compatible endpoints](https://docs.langchain.com/oss/python/concepts/providers-and-models) (`ChatOpenAI(base_url=...)` example; checked 2026-12-20)
- [PyPI — langchain-openai](https://pypi.org/project/langchain-openai/) (1.8.11, checked 2026-12-20)
- [Poixe AI models](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (186 model IDs, ×0.8, $5 minimum; checked 2026-12-20); [free models](https://poixe.com/products/free) (~106 models)
- Related on this blog: [OpenAI SDK base_url guide](/blog/posts/en/openai-sdk-base-url-relay/), [Responses API vs Chat Completions](/blog/posts/en/responses-api-vs-chat-completions/), [Poixe base URLs explained](/blog/posts/en/poixe-base-url-guide/)
