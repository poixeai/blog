---
title: "LlamaIndex custom OpenAI base URL: OpenAILike, api_base and the defaults that break it (2026)"
pubDatetime: 2026-12-20T10:40:00Z
modDatetime: 2026-12-20T10:40:00Z
description: "Point LlamaIndex at any OpenAI-compatible gateway with OpenAILike: install llama-index-llms-openai-like, set api_base, is_chat_model=True and a real context_window, wrap it in Settings.llm, and know which 404s come from which default. Poixe AI example: https://api.poixe.com/v1, 186 models, official price × 0.8."
tags: [llamaindex, python, rag, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/llamaindex-openai-compatible-base-url-cover.png"
---

![LlamaIndex OpenAILike API reference page](../../../assets/images/blog/llamaindex-openai-compatible-base-url-cover.png)

*LlamaIndex's OpenAILike API reference, captured 2026-12-20: `api_base` defaults to `https://api.openai.com/v1`, `is_chat_model` defaults to `False`, `context_window` defaults to 3,900.*

LlamaIndex's default `OpenAI` class assumes OpenAI — it checks model names against OpenAI's table and fills in metadata from it. To talk to an OpenAI-compatible gateway instead, LlamaIndex ships a separate wrapper: `OpenAILike` from `llama-index-llms-openai-like`, described in the docs as "compatible with 3rd party tools that provide an openai-compatible api". This is the class to use when your LLM endpoint is Poixe AI (186 models, official price × 0.8, $5 minimum top-up), OpenRouter, vLLM or a local server. Here is the setup that works, the six fields that actually matter, and the errors each default causes.

## Install and the shortest working config

```bash
pip install llama-index-llms-openai-like
```

The adapter package is at version 0.9.0 on PyPI (2026-11-14), alongside `llama-index-core` 0.14.26. The umbrella repo `run-llama/llama_index` is MIT-licensed with 53.3k stars (checked 2026-12-20).

![run-llama/llama_index repository page](../../../assets/images/blog/llamaindex-openai-compatible-base-url-2.png)

*The `run-llama/llama_index` repository on GitHub, captured 2026-12-20: MIT license, 53.3k stars, 8.9k forks.*

```python
import os
from llama_index.core import Settings
from llama_index.llms.openai_like import OpenAILike

llm = OpenAILike(
    model="gemini-4-neon",                      # exact id from GET /v1/models
    api_base="https://api.poixe.com/v1",        # stop at /v1
    api_key=os.environ["POIXE_API_KEY"],
    is_chat_model=True,
    is_function_calling_model=True,
    context_window=1048576,
    max_tokens=4096,
    timeout=120.0,
)
Settings.llm = llm

print(llm.complete("Reply with OK.").text)
```

`Settings.llm` makes this the default model for indexes, query engines and agents; you can also override it per engine with `index.as_query_engine(llm=llm)`.

## The fields that matter (and their defaults)

| Field | Default | What to pass for a gateway |
|---|---|---|
| `model` | `DEFAULT_OPENAI_MODEL` | Exact id from `GET https://api.poixe.com/v1/models` (`gemini-4-neon`, `claude-opus-5-5`, `gpt-6.3-astra`, …) |
| `api_base` | `https://api.openai.com/v1` | `https://api.poixe.com/v1` — path stops at `/v1` |
| `api_key` | read from env | Your gateway key |
| `is_chat_model` | `False` | `True` for every chat model |
| `is_function_calling_model` | `False` | `True` only if the model supports tools |
| `context_window` | `3900` | The model's real window (e.g. `1048576` for `gemini-4-neon`) |
| `timeout` | `60.0` | `120.0` or more |
| `max_retries` | `3` | Leave at default |
| `temperature` | `0.1` | Default |
| `max_tokens` | `None` | Set an explicit output cap |

Two defaults cause most of the trouble: `is_chat_model=False` routes `chat()` through the legacy completions shape, and `context_window=3900` is what LlamaIndex uses for prompt budgeting and token math before it ever calls your model.

## Environment variables: `OPENAI_API_BASE`, not `OPENAI_BASE_URL`

Reading the source, credentials resolve in the order param → env → `openai` module → default, and the env names it checks are `OPENAI_API_KEY`, `OPENAI_API_BASE` and `OPENAI_API_VERSION` (in `openai/utils.py`, `resolve_openai_credentials`). `OPENAI_BASE_URL` is not read. A leftover `OPENAI_API_BASE` from another tool can therefore redirect calls if you leave `api_base` unset — pass both `api_base` and `api_key` explicitly.

## Putting it behind a RAG index

```python
from llama_index.core import VectorStoreIndex, SimpleDirectoryReader

documents = SimpleDirectoryReader("data").load_data()
index = VectorStoreIndex.from_documents(documents)
answer = index.as_query_engine().query("What changed in the pricing doc?")
```

Whichever model you put in `Settings.llm` answers the query. The embedding step is separate: Poixe's public `/v1/models` list (186 ids on 2026-12-20) contains no embedding models, and its API reference has no `/v1/embeddings` page, so pair the gateway LLM with local embeddings (for example `HuggingFaceEmbedding`) or an embeddings provider. `OpenAILikeEmbedding` exists in `llama-index-embeddings-openai-like` for gateways that do serve embeddings — it takes `model_name` and `api_base` rather than `model`.

## Responses protocol and other shapes

Poixe's compatibility page lists four text protocols on one host with no protocol translation: Chat Completions, Responses, Anthropic Messages and Gemini Content. `OpenAILike` speaks Chat Completions. For the Responses API, import `OpenAILikeResponses` from the same package and pass the same `api_base`, `model`, `api_key` and `is_function_calling_model`; its output limit field is `max_output_tokens`.

## Six failures and what they mean

| What you see | Cause | Fix |
|---|---|---|
| 404 `model_not_found` on the first call | `api_base` missing `/v1`, or a model id that is not in the catalogue | `https://api.poixe.com/v1`; copy the id from `/v1/models` |
| 404 or 400 on `/completions` | `is_chat_model` left at `False` | `is_chat_model=True` |
| 401, or JSON with `error.source: "system"` | Key not in env; expired or disabled token | Pass `api_key` explicitly; check token status in the console |
| Prompts cut short, odd `max_tokens` math | `context_window` still 3,900 | Set the model's real window |
| Agent never calls tools | `is_function_calling_model` is `False` | Set `True` for tool-capable models |
| Client timeout at 60 s, or an HTML error page near 120 s | LlamaIndex default is 60 s; Poixe's main endpoint sits behind a CDN with a 120-second hard timeout that returns HTML | Raise `timeout=120.0`; for longer runs switch to a secondary endpoint (`api-eu-central-1-dc8.poixe.com`) |

## What Poixe bills behind that `api_base`

Billing is three steps: compute cost at the vendor's list price, apply the platform discount, deduct from the USD balance. On 2026-12-20 the discount is 8.0折 (× 0.8):

| Model | List in / out per 1M | Poixe in / out per 1M |
|---|---|---|
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 |
| `claude-opus-5-5` | $4 / $20 | $3.20 / $16.00 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `deepseek-v4-flash` | $0.2985 / $1.194 | $0.24 / $0.96 |

That is the list price, not a free quota: the site advertises 57%+ of its catalogue as free (about 106 models), and the same key reaches all 186 ids. Top-ups start at $5.

## Sources

- [LlamaIndex — OpenAILike API reference](https://developers.llamaindex.ai/python/framework-api-reference/llms/openai_like/) and [OpenAILikeResponses](https://developers.llamaindex.ai/python/framework-api-reference/llms/openai_like/) — parameters and defaults, checked 2026-12-20
- [LlamaIndex — Using LLMs](https://developers.llamaindex.ai/python/framework/module_guides/models/llms/) and [Customizing LLMs](https://developers.llamaindex.ai/python/framework/module_guides/models/llms/usage_custom/)
- [llama-index-llms-openai-like on PyPI](https://pypi.org/project/llama-index-llms-openai-like/) (0.9.0) and [run-llama/llama_index on GitHub](https://github.com/run-llama/llama_index) (MIT, 53.3k stars, queried 2026-12-20)
- Source code: `llama_index/llms/openai/utils.py` (`resolve_openai_credentials`: `OPENAI_API_KEY`, `OPENAI_API_BASE`) and `llama_index/llms/openai_like/base.py`
- [Poixe Docs — Model Pricing](https://docs.poixe.com/en/docs/models-pricing/pricing), [Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url), [Protocol compatibility](https://docs.poixe.com/en/api-reference/introduction/protocols), [Errors overview](https://docs.poixe.com/en/api-reference/introduction/errors/overview)
- Poixe live checks on 2026-12-20: `GET https://api.poixe.com/v1/models` → 186 ids, no embedding ids; price API rows `gemini/default/gemini-4-neon`, `claude/default/claude-opus-5-5`, `chatgpt/default/gpt-6.3-astra`, `deepseek/default/deepseek-v4-flash`, all with discount 0.8
