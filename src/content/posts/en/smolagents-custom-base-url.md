---
title: "smolagents custom base URL: OpenAIModel api_base, the OpenAIServerModel rename and a CLI bug (2026)"
pubDatetime: 2026-12-21T09:20:00Z
modDatetime: 2026-12-21T09:20:00Z
description: "How to point Hugging Face smolagents 1.26 at any OpenAI-compatible relay: OpenAIModel(api_base=...), why old code says OpenAIServerModel, when LiteLLMModel is the better fit, which defaults (tool_choice='required', stop, 3 retries) you inherit, and the CLI model-type bug to avoid. Poixe AI example: https://api.poixe.com/v1, 186 models, list price × 0.8."
tags: [smolagents, openai-compatible, base-url, python, hugging-face]
draft: false
ogImage: "../../../assets/images/blog/smolagents-custom-base-url-cover.png"
---

![GitHub social preview for huggingface/smolagents, showing 31k stars and the tagline "a barebones library for agents that think in code"](../../../assets/images/blog/smolagents-custom-base-url-cover.png)

*GitHub's social preview for `huggingface/smolagents`, downloaded 2026-12-21: 31k stars, 3k forks. The repository is Apache-2.0 licensed.*

smolagents is Hugging Face's "agents that think in code" library: the core agent logic fits in roughly 1,000 lines, `CodeAgent` writes tool calls as Python, and `ToolCallingAgent` writes them as JSON. Release **v1.26.1** shipped on December 16, 2026, and the repo sits at 30,921 stars (queried 2026-12-21).

By default the examples use `InferenceClientModel` and Hugging Face's hosted Inference Providers. If you want a different gateway — a company relay, a self-hosted vLLM box, or an aggregator such as Poixe AI — you swap the model class for `OpenAIModel` and pass `api_base`.

## The four lines that connect

```python
from smolagents import CodeAgent, OpenAIModel

model = OpenAIModel(
    model_id="deepseek-v4-flash",                       # plain id, no vendor prefix
    api_base="https://api.poixe.com/v1",                # stop at /v1
    api_key="sk-...",
)
agent = CodeAgent(tools=[], model=model)
print(agent.run("Explain what a kernel is in two sentences."))
```

`OpenAIModel` is a subclass of `ApiModel` that wraps `openai.OpenAI` and calls `client.chat.completions.create`. The base URL must include `/v1`, because the OpenAI SDK appends `/chat/completions` to whatever you pass. Install the extra first: `pip install "smolagents[openai]"`. Without it you get:

```
ModuleNotFoundError: Please install 'openai' extra to use OpenAIModel: `pip install 'smolagents[openai]'`
```

## OpenAIServerModel was renamed to OpenAIModel

The class is now `OpenAIModel`. In `src/smolagents/models.py` (v1.26.1) the old name is a one-line alias:

```python
OpenAIServerModel = OpenAIModel
```

Both names are in `__all__`, so tutorials written for `OpenAIServerModel(model_id=..., api_base=..., api_key=...)` still work unchanged. The API reference for v1.26.1 documents only `OpenAIModel`, with the signature:

```
OpenAIModel(model_id, api_base=None, api_key=None, organization=None,
            project=None, client_kwargs=None, custom_role_conversions=None,
            flatten_messages_as_text=False, **kwargs)
```

### What `api_base` actually does

Inside `__init__`, the explicit arguments are copied into a `client_kwargs` dict: `api_base` becomes `base_url`, `api_key` stays `api_key`, and `organization` / `project` are passed through. Values that are `None` are not dropped from the dict, so the SDK's own defaults apply — and that means the `openai` package will silently fall back to `OPENAI_BASE_URL` and `OPENAI_API_KEY` from the environment if you leave both arguments empty.

That also gives you an escape hatch for anything else the client accepts:

```python
model = OpenAIModel(
    model_id="gpt-6.2-sol",
    client_kwargs={"base_url": "https://api.poixe.com/v1", "api_key": "sk-...", "max_retries": 2},
)
```

### Three defaults that surprise people

- **`tool_choice` defaults to `"required"`.** When tools are attached, `_prepare_completion_kwargs` sends `tools=[...]` plus `tool_choice="required"` unless you override it. Some gateways and reasoning models reject a forced tool choice, so pass `tool_choice=None` or `"auto"` in the constructor kwargs if you hit a 400.
- **`stop` is stripped for o3/o4, gpt-5 and grok models.** `supports_stop_parameter()` matches `o3*` (except `o3-mini`), `o4*`, `gpt-5*` and `grok-*`; for those ids smolagents does not send `stop` and truncates the text locally instead.
- **Retries are polite but narrow.** `ApiModel` builds `Retrying(max_attempts=3, wait_seconds=60, exponential_base=2, jitter=True)` on top of the client's own retries, and it only fires on rate-limit errors (`429`, `rate limit`, `too many requests`). An `insufficient_quota` error is explicitly not retried.

Constructor kwargs (like `temperature` or `max_tokens`) take precedence over kwargs passed at call time: the documented order is `self.kwargs` → explicit kwargs → built-in parameters.

## LiteLLMModel, if you prefer provider prefixes

```python
from smolagents import LiteLLMModel

model = LiteLLMModel(
    model_id="openai/deepseek-v4-flash",
    api_base="https://api.poixe.com/v1",
    api_key="sk-...",
)
```

`pip install "smolagents[litellm]"` first. LiteLLM routes by the prefix before the slash, so for a generic OpenAI-compatible gateway use `openai/<model-id>`; a bare id makes LiteLLM guess the provider from the name. `flatten_messages_as_text` only defaults to `True` for `ollama`, `groq` and `cerebras` ids. There is also `LiteLLMRouterModel` for load balancing across deployments.

## The CLI has `--api-base`, but don't pick `OpenAIServerModel`

```bash
smolagent "Summarise this URL" \
  --model-type OpenAIModel --model-id deepseek-v4-flash \
  --api-base https://api.poixe.com/v1 --api-key "$POIXE_API_KEY"
```

In the v1.26.1 `cli.py`, the interactive prompt offers `["InferenceClientModel", "OpenAIServerModel", "LiteLLMModel", "TransformersModel"]`, but `load_model()` only checks `model_type == "OpenAIModel"`, so choosing the old name raises `ValueError: Unsupported model type: OpenAIServerModel`. The `OpenAIModel` branch also defaults `api_base` to `https://api.fireworks.ai/inference/v1` and the key to `FIREWORKS_API_KEY` — so pass both `--api-base` and `--api-key` explicitly.

## Poixe AI numbers (checked 2026-12-20)

Poixe AI speaks four protocols without converting between them, and smolagents only uses Chat Completions, so pick a model that supports it. Base URL `https://api.poixe.com/v1`; 186 model IDs in `/v1/models`; about 106 free; $5 minimum top-up; the 2,000 tier applies a 0.8 multiplier (shown below).

| Model | List price (in / out per 1M) | Poixe at 0.8 |
|---|---|---|
| deepseek-v4-flash | $0.2985 / $1.194 | $0.24 / $0.96 |
| gpt-6.2-sol | $2 / $10 | $1.60 / $8 |
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8 |
| gemini-4-neon | $3 / $15 | $2.40 / $12 |

## Sources

- smolagents repository and source, v1.26.1 (Dec 16, 2026): https://github.com/huggingface/smolagents — `src/smolagents/models.py`, `src/smolagents/cli.py`
- smolagents Models reference: https://huggingface.co/docs/smolagents/en/reference/models
- smolagents guided tour: https://huggingface.co/docs/smolagents/en/guided_tour
- Poixe AI pricing and model list: https://poixe.com/pricing , https://docs.poixe.com
