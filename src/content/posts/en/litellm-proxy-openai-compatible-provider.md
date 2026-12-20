---
title: "LiteLLM config.yaml: add Poixe AI as an OpenAI-compatible provider (2026)"
pubDatetime: 2026-12-20T04:05:00Z
modDatetime: 2026-12-20T04:05:00Z
description: "Add Poixe AI to LiteLLM proxy with config.yaml: openai/ model prefix, api_base https://api.poixe.com/v1, virtual keys, why /v1/messages hits /responses, the native Anthropic route, and the four errors you actually hit."
tags: [litellm, openai-compatible, base-url, api-gateway, config, tutorial]
draft: false
ogImage: "../../../assets/images/blog/litellm-proxy-openai-compatible-provider-cover.png"
---

![LiteLLM docs: OpenAI-Compatible Endpoints page with the openai/ prefix rule and a litellm.completion example](../../../assets/images/blog/litellm-proxy-openai-compatible-provider-cover.png)

*LiteLLM docs, OpenAI-Compatible Endpoints (captured 2026-12-20): pick the `openai` provider, prefix the model name with `openai/`, point `api_base` at your endpoint.*

LiteLLM's proxy is the open-source LLM gateway most teams already self-host: one OpenAI-shaped endpoint on port 4000, virtual keys, fallbacks and spend tracking in front of a hundred providers. If you want Poixe AI as the upstream behind that gateway, it is a five-line `config.yaml` — plus two URL conventions that decide whether it works or returns 404.

Checked against LiteLLM docs and PyPI on 2026-12-20: LiteLLM 1.114.2 is current, and it needs Python 3.10+ since 1.84.0. Poixe has 186 model IDs, bills official list price × 0.8 and accepts a $5 minimum top-up.

## Install the proxy

```bash
uv tool install 'litellm[proxy]'
litellm --version
```

`uv tool install` provisions a Python 3.10+ interpreter for you; a bare `pip install 'litellm[proxy]'` on an older Python silently resolves to a pre-1.84 release. There is an official Docker image (`docker.litellm.ai/berriai/litellm`) and a Docker quick start if you prefer containers.

## The config.yaml

```yaml
model_list:
  - model_name: poixe-sonnet
    litellm_params:
      model: openai/claude-sonnet-5-5
      api_base: https://api.poixe.com/v1
      api_key: os.environ/POIXE_API_KEY
  - model_name: poixe-haiku
    litellm_params:
      model: openai/claude-haiku-5-5
      api_base: https://api.poixe.com/v1
      api_key: os.environ/POIXE_API_KEY
  - model_name: poixe-gpt
    litellm_params:
      model: openai/gpt-6.1-terra
      api_base: https://api.poixe.com/v1
      api_key: os.environ/POIXE_API_KEY

litellm_settings:
  drop_params: true
  use_chat_completions_url_for_anthropic_messages: true

general_settings:
  master_key: os.environ/LITELLM_MASTER_KEY
```

Five things in that file are not decorative:

- **`openai/` is the provider selector.** It tells LiteLLM to call the OpenAI Python client against your URL, i.e. `api_base` + `/chat/completions`. Without the prefix LiteLLM treats `claude-sonnet-5-5` as a model name it has never heard of.
- **`api_base` must include `/v1`.** Poixe's OpenAI-compatible root is `https://api.poixe.com/v1`. The LiteLLM docs call this out by name: if you see `Not Found Error`, check the `/v1` suffix. Do not append `/chat/completions` yourself — the client adds the path.
- **`os.environ/POIXE_API_KEY`** reads the key at startup, so no secret sits in the YAML. Any `os.environ/NAME` reference works the same way.
- **`model_name` is your alias.** Clients ask for `poixe-sonnet`; the real Poixe ID stays hidden in `litellm_params.model`. Multiple entries with the same `model_name` become load balancing deployments.
- **`master_key`** turns on proxy authentication: every client call needs `Authorization: Bearer <LITELLM_MASTER_KEY>`, separate from your Poixe key.

`drop_params: true` drops parameters the upstream rejects instead of failing the request — handy on a relay that does not accept every OpenAI parameter. `use_chat_completions_url_for_anthropic_messages` is explained below.

![LiteLLM docs: YAML configuration page listing model_list, router_settings, litellm_settings and general_settings](../../../assets/images/blog/litellm-proxy-openai-compatible-provider-2.png)

*LiteLLM docs, YAML configuration (captured 2026-12-20): the top-level keys of config.yaml, with `model_list` holding the per-model blocks.*

## Start it and send a request

```bash
litellm --config config.yaml
# INFO: Proxy running on http://0.0.0.0:4000
```

```python
import openai

client = openai.OpenAI(
    api_key="sk-<your-litellm-master-key>",
    base_url="http://localhost:4000",
)

response = client.chat.completions.create(
    model="poixe-sonnet",
    messages=[{"role": "user", "content": "Say hi in five words."}],
)
print(response.choices[0].message.content)
```

Every SDK, gateway or app that speaks OpenAI now talks to LiteLLM, and LiteLLM talks to Poixe. Swap the model alias to change vendor without touching client code.

## The /v1/messages trap (Claude Code through LiteLLM)

If you point Claude Code at the LiteLLM gateway — `ANTHROPIC_BASE_URL=http://localhost:4000`, `ANTHROPIC_AUTH_TOKEN=sk-<virtual-key>` — the client sends Anthropic `/v1/messages` requests. For a model defined with the `openai/` prefix, LiteLLM (as of the 2026-12-19 docs) forwards `/v1/messages` through the **OpenAI Responses API**, meaning it calls `/responses` on `api_base`.

Poixe uses an `openai/` entry for broad model coverage, but it only serves Responses for models whose upstream vendor implements it. If a model does not, the request fails with the endpoint's 404 or 400 while plain `/chat/completions` calls to the same model keep working.

The fix is the one-line setting already in the config:

```yaml
litellm_settings:
  use_chat_completions_url_for_anthropic_messages: true
```

Or set the environment variable `LITELLM_USE_CHAT_COMPLETIONS_URL_FOR_ANTHROPIC_MESSAGES=true`. It is proxy-wide: once on, `/v1/messages` requests for every `openai/` model go through `/chat/completions`.

## The native Anthropic route

If you want the real Messages protocol and no translation, define the deployment with the `anthropic/` prefix instead:

```yaml
  - model_name: poixe-claude-native
    litellm_params:
      model: anthropic/claude-sonnet-5-5
      api_base: https://api.poixe.com
      api_key: os.environ/POIXE_API_KEY
```

LiteLLM's Anthropic provider automatically appends the right suffix to a custom base URL (`https://your-host` → `https://your-host/v1/messages`). Note the difference from the `openai/` entry: **no `/v1` here**, because the Anthropic client already builds `/v1/messages`. This is the same rule Claude Code follows with `ANTHROPIC_BASE_URL=https://api.poixe.com`.

## What it costs

LiteLLM tracks spend from its model price map. Custom IDs behind `openai/` may not match a built-in price, in which case you can set `input_cost_per_token` and `output_cost_per_token` (USD per token) under `model_info` on the deployment. The numbers you are approximating, billed price per 1M tokens (official list × 0.8, snapshot 2026-12-20):

| Model ID | Input | Output | 100K in + 10K out |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| deepseek-v4-flash | $0.24 | $0.96 | $0.034 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| gemini-helium | $1.20 | $6.00 | $0.180 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

About 106 of the 186 models are free to call, so cheap smoke tests and evals can run on free IDs before you switch aliases to paid ones.

## Four errors and what they mean

- **`Not Found Error` on every call** — `api_base` is missing `/v1`, or the model lacks the `openai/` prefix so LiteLLM never routed it to an OpenAI-compatible URL.
- **401 from the proxy** — the client sent the Poixe key instead of the LiteLLM master key, or `master_key` is set but the header is absent.
- **400 / 404 only when Claude Code or another Anthropic client calls** — you hit the `/v1/messages` → `/responses` behaviour above; enable `use_chat_completions_url_for_anthropic_messages`.
- **404 model not found upstream** — the ID after `openai/` is a typo or uses OpenRouter's namespaced style. Poixe IDs are flat and hyphenated (`claude-sonnet-5-5`, not `claude-sonnet-5.5`); pull the exact list from `GET https://api.poixe.com/v1/models`.

## Sources

- [LiteLLM docs — OpenAI-Compatible Endpoints](https://docs.litellm.ai/docs/providers/openai_compatible): `openai/` prefix, `api_base` with `/v1`, `/v1/messages` routing and `use_chat_completions_url_for_anthropic_messages` (checked 2026-12-20)
- [LiteLLM docs — YAML configuration](https://docs.litellm.ai/docs/proxy/configs) and [config settings](https://docs.litellm.ai/docs/proxy/config_settings): `model_list`, `os.environ/`, `master_key`, `model_info` cost fields (checked 2026-12-20)
- [LiteLLM docs — Quick start (litellm CLI)](https://docs.litellm.ai/docs/proxy/quick_start): install and port 4000 (checked 2026-12-20)
- [LiteLLM docs — Anthropic provider](https://docs.litellm.ai/docs/providers/anthropic): custom `api_base` auto-appends `/v1/messages` (checked 2026-12-20)
- [Poixe docs — Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url) and [protocol compatibility](https://docs.poixe.com/en/api-reference/introduction/protocols) (checked 2026-12-20)
- [Poixe AI models](https://api.poixe.com/v1/models) (186 IDs) · [pricing](https://poixe.com/pricing) (×0.8, $5 minimum) · [free models](https://poixe.com/products/free) (~106) (checked 2026-12-20)
- Related on this blog: [Vercel AI SDK custom base URL](/blog/posts/en/vercel-ai-sdk-openai-compatible-provider/), [Anthropic-compatible API endpoint](/blog/posts/en/anthropic-compatible-api-endpoint/), [Poixe API errors and timeouts](/blog/posts/en/poixe-api-errors-timeout-troubleshooting/)
