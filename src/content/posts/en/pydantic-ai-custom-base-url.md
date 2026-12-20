---
title: "Pydantic AI custom OpenAI base URL: OpenAICompatibleProvider, base_url and the defaults that break it (2026)"
pubDatetime: 2026-12-20T11:15:00Z
modDatetime: 2026-12-20T11:15:00Z
description: "Point Pydantic AI at an OpenAI-compatible gateway with OpenAICompatibleProvider and OpenAIChatModel, keep /v1 on the base URL, pick the right model class for Responses, and fix the 401, 404, profile and tool-calling errors that follow. Poixe AI example: https://api.poixe.com/v1, 186 models, official price × 0.8."
tags: [pydantic-ai, python, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/pydantic-ai-custom-base-url-cover.png"
---

![Pydantic AI docs: Other endpoints, OpenAICompatibleProvider with base_url and api_key](../../../assets/images/blog/pydantic-ai-custom-base-url-cover.png)

*Pydantic AI's "Other endpoints" section, captured 2026-12-20: `OpenAICompatibleProvider` takes a service name, `base_url` and `api_key`; `OpenAIChatModel` is for Chat Completions endpoints.*

Pydantic AI (2.83.0 on PyPI, released 2026-12-19) has two OpenAI routes: one for OpenAI itself and one for everything that imitates it. The docs are explicit that `OpenAIProvider` also accepts a `base_url`, but it is meant for OpenAI or a transparent proxy — it assumes OpenAI's models and features, and will send OpenAI's encrypted reasoning and compaction items to whatever endpoint you name. For a gateway such as Poixe AI (186 models, official list price × 0.8, $5 minimum top-up), the supported path is `OpenAICompatibleProvider`. Here is a working setup, the choices that actually matter, and the errors each wrong default produces.

## Install and the shortest working config

```bash
pip install "pydantic-ai-slim[openai]"
```

The repo `pydantic/pydantic-ai` is MIT-licensed with 21.8k stars and 3.5k forks (checked 2026-12-20); the full `pydantic-ai` package requires Python 3.11+, the slim package 3.9+.

![pydantic/pydantic-ai on GitHub](../../../assets/images/blog/pydantic-ai-custom-base-url-2.png)

*The `pydantic/pydantic-ai` repository on GitHub, captured 2026-12-20: MIT, 21.8k stars, 3.5k forks.*

```python
import os
from pydantic_ai import Agent
from pydantic_ai.models.openai import OpenAIChatModel
from pydantic_ai.providers.openai_compatible import OpenAICompatibleProvider

provider = OpenAICompatibleProvider(
    "poixe",                                 # stable name, see below
    base_url="https://api.poixe.com/v1",     # stop at /v1
    api_key=os.environ["POIXE_API_KEY"],
)
model = OpenAIChatModel("gemini-4-neon", provider=provider)
agent = Agent(model, instructions="Answer in one short sentence.")

print(agent.run_sync("Reply with the single word OK.").output)
```

The first argument is the provider name. Per the docs it is recorded as `provider_name` on every response and decides which earlier response data is sent back: response and item IDs only go to a provider with the same name, and encrypted reasoning only to one with the same canonical system. Pick a name and keep it.

## Provider, model class and string prefix are three separate choices

| Choice | Pick this | Why |
|---|---|---|
| Provider class | `OpenAICompatibleProvider` | Built for endpoints Pydantic AI has no dedicated provider for; reads the Chat Completions or Responses shape you choose |
| Provider class | `OpenAIProvider` | Only for OpenAI itself or a transparent proxy to it; assumes OpenAI-only features and replays encrypted reasoning items |
| Model class | `OpenAIChatModel` | Chat Completions — the shape Poixe recommends as its default and the most widely supported |
| Model class | `OpenAIResponsesModel` | Only when the vendor behind the gateway really supports Responses; Poixe does not translate one protocol into another |
| String prefix | `openai:`, `openai-chat:`, `openai-responses:` | Shorthand that resolves the default provider; it does not configure a custom `base_url` |

That last row surprises people: `Agent("openai:gpt-6.1-sol")` resolves to `OpenAIResponsesModel` with the default `OpenAIProvider` pointed at `https://api.openai.com/v1`. On a gateway, instantiate the model and provider explicitly as above.

## Model names and profiles

`OpenAICompatibleProvider` picks a model profile from the model name. Names of the form `vendor/model` — common on gateways and Hugging Face — get that vendor's family profile; any other name gets the shared OpenAI-compatible profile, without features only OpenAI's own API supports. Poixe's IDs (`gemini-4-neon`, `gpt-6.3-astra`, `claude-sonnet-5-5`) have no vendor prefix, so you land on the shared profile. If something like `thinking` or a strict schema is ignored or rejected, say so with a profile instead of guessing:

```python
from pydantic_ai.profiles.openai import OpenAIModelProfile

model = OpenAIChatModel(
    "gpt-6.2-sol",
    provider=provider,
    profile=OpenAIModelProfile(openai_supports_strict_tool_definition=False),
)
```

The same page lists gateway-specific flags: `openai_chat_supports_max_completion_tokens=False` for servers that only accept `max_tokens`, and `openai_chat_supports_multiple_system_messages=False` for servers that insist on one leading system message.

## Claude through the Anthropic route

Poixe serves Anthropic Messages at `https://api.poixe.com/v1/messages`, so the Anthropic SDK's base URL is `https://api.poixe.com` — without `/v1`, because the client appends the versioned path itself:

```python
from anthropic import AsyncAnthropic
from pydantic_ai.models.anthropic import AnthropicModel
from pydantic_ai.providers.anthropic import AnthropicProvider

client = AsyncAnthropic(api_key=os.environ["POIXE_API_KEY"], base_url="https://api.poixe.com")
model = AnthropicModel("claude-sonnet-5-5", provider=AnthropicProvider(anthropic_client=client))
```

## Six errors and what causes each

| Symptom | Cause | Fix |
|---|---|---|
| `ModelAuthenticationError` (401/403) | Key never reached the provider, or a leftover `OPENAI_API_KEY` was used by `OpenAIProvider` | Pass `api_key=` explicitly; check which env var the default provider reads |
| `ModelNotFoundError` (404) | Typo in the model id, or a base URL missing or doubling `/v1` | The docs note a 404 can also mean the base URL is wrong; test `GET <base_url>/models` |
| `ModelRequestRejectedError` raised before the request | GPT-6 family with tools on Chat Completions while reasoning is on; `gpt-6.3-astra` and `gpt-6.2-sol` don't accept reasoning `'none'` | Use the Responses model class where the vendor supports it, or turn reasoning off on models that allow `thinking=False` |
| Encrypted reasoning or mid-conversation system prompts behave oddly | `OpenAIProvider(base_url=...)` used for a third-party gateway | Switch to `OpenAICompatibleProvider` |
| Batch submissions land on the gateway | `OpenAIProvider` sets `openai_supports_batch_api` even with a custom `base_url` | Clear the flag in the profile if the endpoint has no `/v1/files` and `/v1/batches` |
| HEIC/AVIF images or Office documents rejected | `OpenAIProvider` has fixed media-type lists (JPEG, PNG, GIF, WebP; PDF only) | Use `OpenAICompatibleProvider`, or extend `supported_image_media_types` / `supported_document_media_types` |

One more behavior worth knowing: the OpenAI client inside the provider retries failed requests by default (`max_retries=2`, so up to three network attempts per request, on 408, 409, 429, 5xx and timeouts — not on 400 or 401). That stacks with Pydantic AI's own retries; set `ModelSettings(max_retries=...)` or `AsyncOpenAI(max_retries=0)` if you want one retry layer only.

## What Poixe charges behind that base URL

Billing is the vendor's list price, then the platform discount, deducted from a USD balance. On 2026-12-20 the discount is 8.0折 (× 0.8):

| Model | List in / out per 1M | Poixe in / out per 1M |
|---|---|---|
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 |
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8.00 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `deepseek-v4-flash` | $0.2985 / $1.194 | $0.24 / $0.96 |

The catalogue lists 186 model ids on 2026-12-20, one key reaches all of them, the site advertises about 106 free models, and top-ups start at $5.

## Sources

- [Pydantic AI — OpenAI models](https://pydantic.dev/docs/ai/models/openai/) and [Other compatible APIs / Other endpoints](https://pydantic.dev/docs/ai/models/compatible-apis/#other-endpoints) — checked 2026-12-20
- [Pydantic AI — Models overview](https://pydantic.dev/docs/ai/models/overview/) (provider directory, string prefixes) and [Anthropic models](https://pydantic.dev/docs/ai/models/anthropic/) (custom `AsyncAnthropic` base URL)
- [Pydantic AI — Exceptions](https://pydantic.dev/docs/ai/api/pydantic-ai/exceptions/) (`ModelAuthenticationError`, `ModelNotFoundError`, `ModelRequestRejectedError`)
- [`pydantic-ai` on PyPI](https://pypi.org/project/pydantic-ai/) (2.83.0, 2026-12-19) and [pydantic/pydantic-ai on GitHub](https://github.com/pydantic/pydantic-ai) (MIT, 21.8k stars, queried 2026-12-20)
- [Poixe Docs — Protocol compatibility](https://docs.poixe.com/en/api-reference/introduction/protocols), [OpenAI Responses](https://docs.poixe.com/en/api-reference/text-api/openai-responses/overview), [Anthropic Messages](https://docs.poixe.com/en/api-reference/text-api/anthropic-messages/overview)
- Poixe live checks on 2026-12-20: `GET https://api.poixe.com/v1/models` → 186 ids; price API (`backend.poixe.com/api/tool/price_v2`) discount 0.8 for the models above
