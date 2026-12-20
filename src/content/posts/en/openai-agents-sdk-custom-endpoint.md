---
title: "OpenAI Agents SDK custom base URL: set_default_openai_client, OpenAIChatCompletionsModel and the 401 tracing error (2026)"
pubDatetime: 2026-12-20T11:15:00Z
modDatetime: 2026-12-20T11:15:00Z
description: "Point the OpenAI Agents SDK at any OpenAI-compatible gateway: AsyncOpenAI(base_url=...) plus OpenAIChatCompletionsModel for one agent, set_default_openai_client and set_default_openai_api for everything, and the two errors that appear first — tracing 401 and Responses 404. Poixe AI example: https://api.poixe.com/v1, 186 models, official price × 0.8."
tags: [openai-agents-sdk, python, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/openai-agents-sdk-custom-endpoint-cover.png"
---

![OpenAI Agents SDK docs: Non-OpenAI models — set_default_openai_client, ModelProvider, Agent.model](../../../assets/images/blog/openai-agents-sdk-custom-endpoint-cover.png)

*The Agents SDK's "Non-OpenAI models" table, captured 2026-12-20: `set_default_openai_client` is the global default, a `ModelProvider` applies per run, `Agent.model` applies per agent.*

The OpenAI Agents SDK (`openai-agents` 0.28.0) assumes three things about your endpoint: it speaks the Responses API, it authenticates with an OpenAI key, and traces go back to OpenAI. Point it at a relay such as Poixe AI (186 models, official list price × 0.8, $5 minimum top-up) and all three assumptions show up as separate issues — a client you need to swap, a model shape you may need to change, and a tracing exporter that will 401. The SDK documents all three; this is the working order to fix them.

## Install

```bash
pip install openai-agents
```

The package is 0.28.0 (latest on PyPI, checked 2026-12-20) and needs Python 3.10+. The repo `openai/openai-agents-python` is MIT-licensed, with 31.4k stars and 5.3k forks (checked 2026-12-20).

![openai/openai-agents-python on GitHub](../../../assets/images/blog/openai-agents-sdk-custom-endpoint-2.png)

*The `openai/openai-agents-python` repository, captured 2026-12-20: MIT license, 31.4k stars, latest release v0.28.0.*

## One agent on one gateway: the shortest working config

```python
import asyncio, os
from agents import (
    Agent,
    AsyncOpenAI,
    OpenAIChatCompletionsModel,
    Runner,
    set_tracing_disabled,
)

set_tracing_disabled(True)   # no platform.openai.com key in this project

client = AsyncOpenAI(
    base_url="https://api.poixe.com/v1",
    api_key=os.environ["POIXE_API_KEY"],
)
model = OpenAIChatCompletionsModel(model="deepseek-v4-flash", openai_client=client)
agent = Agent(name="Helper", instructions="Be concise.", model=model)

async def main():
    result = await Runner.run(agent, "What is 2 + 2?")
    print(result.final_output)

asyncio.run(main())
```

That snippet is close to the SDK's own `custom_example_agent.py`, with Poixe's base URL and a model id from `GET https://api.poixe.com/v1/models`. `set_tracing_disabled(True)` is the one line the docs add because the example has no OpenAI platform key.

## Three levels: global, per run, per agent

| Scope | Mechanism | Use it when |
|---|---|---|
| Global default | `set_default_openai_client(client, use_for_tracing=False)` + `set_default_openai_api("chat_completions")` | Most or all agents should hit one gateway |
| Per run | A `ModelProvider` passed as `RunConfig(model_provider=...)` | One run should use a different provider from the rest of the process |
| Per agent | `Agent(model=OpenAIChatCompletionsModel(...))` | Agents need different models or providers in the same workflow |

For the global path, the docs say `set_default_openai_api("chat_completions")` "works if you are setting `OPENAI_API_KEY` and `OPENAI_BASE_URL` via environment vars" — the default client is built from the environment, so exporting both is enough. Note `use_for_tracing` defaults to `True`: the client's API key is then also used to upload traces, which on a relay points the trace uploader at the wrong host. Pass `False` and either disable tracing or call `set_tracing_export_api_key()` with a real OpenAI key.

For a gateway that expects literal namespaced ids (`openai/...` or `vendor/...`), the docs point to `MultiProvider(openai_base_url=..., openai_api_key=..., openai_prefix_mode="model_id", unknown_prefix_mode="model_id")`; by default unknown prefixes raise `UserError` instead of being passed through. Poixe ids have no prefix, so the plain client is simpler.

## Error 1: tracing 401

Tracing is on by default and uploads to OpenAI's servers. Without a key from platform.openai.com you get 401s that have nothing to do with your model calls. The docs list three fixes:

1. Disable tracing: `set_tracing_disabled(True)`, the env var `OPENAI_AGENTS_DISABLE_TRACING=1`, or `RunConfig(tracing_disabled=True)` for a single run.
2. Keep tracing but supply a separate OpenAI key with `set_tracing_export_api_key(...)`.
3. Replace the exporter with a non-OpenAI trace processor (Langfuse, Logfire, MLflow, Braintrust and others are listed).

One caveat from the tracing page: disabling tracing stops new traces, but data already buffered by the default batch processor can still be sent — `flush_traces()` after an exit will flush it.

## Error 2: Responses 404

The SDK defaults to the Responses API, and providers that only implement Chat Completions answer 404. Either call `set_default_openai_api("chat_completions")` or wrap the client in `OpenAIChatCompletionsModel` as above. Poixe implements four protocols without translating between them (Chat Completions, Responses, Anthropic Messages, Gemini Content), and documents Chat Completions as its recommended default, so the Chat Completions model is the safe choice even though `/v1/responses` exists.

## Chat Completions quirks the docs call out

- Omit `conversation_id` and `previous_response_id` and keep `auto_previous_response_id=False`. Otherwise the runner can send a tool result without the matching call.
- A response that ends `finish_reason="length"` before any text, tool call or refusal raises `ModelBehaviorError` and is treated as budget exhaustion, not a refusal — model-refusal handlers do not run.
- Audio output on Chat Completions raises `AgentsException("Audio is not currently supported")`; use the voice or Realtime paths for audio.
- `OpenAIProvider(use_responses=False, strict_feature_validation=True)` turns silently ignored features (conversation ids, legacy prompt config) into errors.
- Keep history across runs with a session or `result.to_input_list()`; that is the documented alternative to server-side state.

## Defaults worth overriding

If an `Agent` sets no model, the SDK uses `gpt-5.6-luna` with `reasoning.effort="none"` and `verbosity="low"`. That id does exist on Poixe ($0.20 / $1.20 list, $0.16 / $0.96 after the discount), so an unset model will not fail loudly — it will just run with OpenAI's default shape. Set the model explicitly, globally with `OPENAI_DEFAULT_MODEL` or `RunConfig(model=...)`, and pass `ModelSettings(reasoning=Reasoning(effort=...))` when you want a specific effort level on GPT-5/6 models.

## What Poixe charges behind that base URL

| Model | List in / out per 1M | Poixe in / out per 1M |
|---|---|---|
| `gpt-5.6-luna` | $0.20 / $1.20 | $0.16 / $0.96 |
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8.00 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 |
| `deepseek-v4-flash` | $0.2985 / $1.194 | $0.24 / $0.96 |

Prices are the vendor's list rate times the platform discount (8.0折, × 0.8, on 2026-12-20), deducted from a USD balance. The catalogue had 186 ids that day, the site advertises about 106 free models, and top-ups start at $5.

## Sources

- [OpenAI Agents SDK — Models](https://openai.github.io/openai-agents-python/models/) (Non-OpenAI models, Chat Completions compatibility, troubleshooting, `MultiProvider`) — checked 2026-12-20
- [OpenAI Agents SDK — Tracing](https://openai.github.io/openai-agents-python/tracing/) (on by default, disable options, buffered span caveat)
- [OpenAI Agents SDK — API reference](https://openai.github.io/openai-agents-python/ref/) (`set_default_openai_client(client, use_for_tracing=True)`, `set_default_openai_api`, `set_tracing_disabled`)
- [`openai-agents` on PyPI](https://pypi.org/project/openai-agents/) (0.28.0) and [openai/openai-agents-python on GitHub](https://github.com/openai/openai-agents-python) (MIT, 31.4k stars, queried 2026-12-20)
- [Poixe Docs — Protocol compatibility](https://docs.poixe.com/en/api-reference/introduction/protocols) and [OpenAI Responses](https://docs.poixe.com/en/api-reference/text-api/openai-responses/overview)
- Poixe live checks on 2026-12-20: `GET https://api.poixe.com/v1/models` → 186 ids including `gpt-5.6-luna`, `gpt-6.2-sol`, `gpt-6.3-astra`, `gemini-4-neon`, `deepseek-v4-flash`; price API discount 0.8
