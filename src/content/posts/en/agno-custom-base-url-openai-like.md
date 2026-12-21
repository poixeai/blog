---
title: "Agno custom base URL: OpenAILike vs OpenAIChat, the system role mapping and a literal api_key default (2026)"
pubDatetime: 2026-12-21T10:16:00Z
modDatetime: 2026-12-21T10:16:00Z
description: "How to point an Agno agent at an OpenAI-compatible gateway: OpenAILike vs OpenAIChat defaults, the system-to-developer role difference, why OpenAILike's api_key default is the string not-provided, OpenResponses, and Poixe AI pricing for 2026."
tags: [agno, openai-compatible, api-gateway, agents, python]
draft: false
ogImage: "../../../assets/images/blog/agno-custom-base-url-openai-like-cover.png"
---

![agno-agi/agno GitHub social preview: 44k stars, 6k forks](../../../assets/images/blog/agno-custom-base-url-openai-like-cover.png)

*GitHub's social preview for `agno-agi/agno`, downloaded 2026-12-21: 44k stars, 6k forks, Apache-2.0.*

Agno is an open-source agent framework (43,570 stars, latest release **v3.3.5** on 2026-12-18). Every model plugs into the same `model=` slot on `Agent`, and its docs say the way to reach "any provider that exposes an OpenAI-compatible Chat Completions API" is `OpenAILike` plus a new `base_url`.

The class is tiny — 32 lines in `agno/models/openai/like.py` — and almost everything that surprises people comes from the defaults it inherits and overrides. Here they are, straight from v3.3.5.

## The 6-line setup

```python
import os
from agno.agent import Agent
from agno.models.openai.like import OpenAILike

agent = Agent(
    model=OpenAILike(
        id="deepseek-v4-flash",
        api_key=os.environ["POIXE_API_KEY"],
        base_url="https://api.poixe.com/v1",
        timeout=60,
        max_retries=2,
    ),
    markdown=True,
)
agent.print_response("Share a 2 sentence horror story.")
```

`base_url` stops at `/v1`: the OpenAI client appends `/chat/completions`. `id` is sent unchanged, so it must match the gateway's model list exactly.

## OpenAILike vs OpenAIChat

`OpenAILike` is a dataclass subclass of `OpenAIChat`. It changes four things:

| | `OpenAIChat` | `OpenAILike` |
|---|---|---|
| `id` default | `gpt-5.4-mini` | `not-provided` |
| `name` default | `OpenAIChat` | `OpenAILike` |
| `api_key` default | `None` → read `OPENAI_API_KEY`, raise `ModelAuthenticationError` if missing | literal string `"not-provided"` |
| `system` / `developer` role | mapped to `developer` | both mapped to `system` |

Everything else — request fields (`temperature`, `max_tokens`, `max_completion_tokens`, `reasoning_effort`, `seed`, `stop`), client fields (`organization`, `timeout`, `max_retries`, `default_headers`, `default_query`, `http_client`, `client_params`) and the cached `client` / `async_client` — is inherited from `OpenAIChat`.

## The api_key default is a string, not None

![Agno docs: the agent.py example that instantiates OpenAILike with a custom base_url](../../../assets/images/blog/agno-custom-base-url-openai-like-2.png)

*Screenshot of Agno's "OpenAI-compatible models" page, 2026-12-21: the documented `OpenAILike` example with a custom `base_url`.*

This is the one that costs people an afternoon. `OpenAIChat._get_client_params()` begins with:

```python
if not self.api_key:
    self.api_key = getenv("OPENAI_API_KEY")
    if not self.api_key:
        raise ModelAuthenticationError(...)
```

Because `OpenAILike` defaults `api_key` to `"not-provided"` — a truthy string — that branch never runs. Create an `OpenAILike` without a key and you get no local error at all: the request leaves with that placeholder as the bearer token, and the gateway answers 401. The same applies to the default `id`: forget it and you are asking the endpoint for a model literally named `not-provided`. Always pass both, preferably from the environment as in the example above.

## Why OpenAILike remaps the system role

`OpenAIChat.default_role_map` sends system messages as `developer`, which is what newer OpenAI models expect. Third-party Chat Completions servers often only know `system`, so `OpenAILike` ships:

```python
default_role_map = {
    "system": "system",
    "developer": "system",
    "user": "user",
    "assistant": "assistant",
    "tool": "tool",
}
```

If an endpoint rejects a role anyway, pass `role_map` yourself. Agno's docs show a Mistral example that points `OpenAIChat` at `https://api.mistral.ai/v1` with `{"model": "assistant"}` added to the map — `model` is Agno's internal key for assistant messages, and the map translates it to the name the provider expects.

## OpenResponses for the Responses API

If the endpoint implements the Open Responses specification rather than Chat Completions, use `OpenResponses`:

```python
from agno.models.openai import OpenResponses

model = OpenResponses(id="your-model-id", base_url="https://api.poixe.com/v1", api_key="...")
```

The class is stateless by default (`store=False`) and does not chain requests through `previous_response_id`, because, per its docstring, most OpenAI-compatible providers do not support that chaining. It also carries the same `id`/`api_key` `"not-provided"` defaults.

## Dedicated adapters and the provider registry

Agno 3.3.5 ships 57 provider directories and a `_PROVIDERS` registry with more than 70 keys, such as `openai`, `openai-chat`, `openai-responses`, `openrouter`, `deepseek`, `together`, `vllm`, `ollama` and `litellm`. The string form `Agent(model="openai:gpt-5.4")` uses those defaults; note that `openai` maps to `OpenAIResponses`, while `openai-chat` maps to `OpenAIChat`.

There is no registry key for `OpenAILike`, so a custom endpoint always means instantiating the class. Many adapters are themselves `OpenAILike` subclasses — `DeepSeek`, for instance, is declared as `class DeepSeek(OpenAILike)` with `base_url = "https://api.deepseek.com"` and a `DEEPSEEK_API_KEY` lookup. One detail for streaming: set `collect_metrics_on_completion=True` when the provider reports cumulative token counts in its final chunk instead of per-chunk deltas.

## When the call fails

| Symptom | Check |
|---|---|
| 401 on the first request | `api_key` not passed — `OpenAILike` defaults to `"not-provided"` and never reads `OPENAI_API_KEY` |
| "model not found" | `id` must equal a gateway model ID; Poixe uses hyphen IDs such as `claude-sonnet-5-5`, not dotted names |
| 400 about the `developer` role | Use `OpenAILike`, or pass `role_map` |
| 404 | `base_url` missing `/v1`, or already including `/chat/completions` |
| Tool calls or JSON schema rejected | The endpoint may not support native structured outputs; `strict_output` defaults to `True`, and the docs say each endpoint decides which parameters it accepts — test before enabling |

## Poixe AI numbers (checked 2026-12-20)

Poixe AI forwards four protocols separately with no conversion between them; Agno's OpenAI-compatible classes send Chat Completions (or Responses, if you pick `OpenResponses`). Base URL `https://api.poixe.com/v1`; `/v1/models` listed 186 IDs, about 106 free; top-up starts at $5, and the 2000 tier is 20% off list price.

| Model | Official (in / out per 1M) | Poixe 20% off |
|---|---|---|
| deepseek-v4-flash | $0.2985 / $1.194 | $0.24 / $0.96 |
| gpt-6.3-astra | $8 / $40 | $6.40 / $32 |
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8 |
| gemini-helium | $1.50 / $7.50 | $1.20 / $6 |

## Sources

- Agno repository and source, tag v3.3.5 (2026-12-18): https://github.com/agno-agi/agno — `libs/agno/agno/models/openai/chat.py`, `like.py`, `open_responses.py`, `libs/agno/agno/models/utils.py`
- OpenAI-compatible models docs: https://docs.agno.com/models/providers/openai-like
- OpenAILike reference: https://docs.agno.com/reference/models/openai-like
- Custom role map example: https://docs.agno.com/examples/models/openai/chat/custom-role-map
- Poixe AI pricing and docs: https://poixe.com/pricing , https://docs.poixe.com
