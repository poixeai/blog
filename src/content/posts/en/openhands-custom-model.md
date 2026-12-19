---
title: "OpenHands custom model setup: connect Poixe AI through an OpenAI-compatible endpoint with one API key (2026)"
pubDatetime: 2026-12-19T17:05:00Z
modDatetime: 2026-12-19T17:05:00Z
description: "OpenHands custom model setup for 2026: the Agent Canvas path is Settings > LLM > Advanced, model openai/<model-id>, Base URL https://api.poixe.com/v1 and one Poixe key. Covers Provider Connections, the openai/ prefix, SDK env vars, real per-turn costs and the errors that trip people up."
tags: [openhands, coding-agents, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/openhands-custom-model-cover.png"
---

![OpenHands on GitHub: 95.9k stars, MIT licence, latest release v1.57.0 on December 18, 2026](../../../assets/images/blog/openhands-custom-model-cover.png)

*OpenHands on GitHub (screenshot, 2026-12-20). The Agent Canvas desktop app and the SDK are one MIT-licensed project.*

OpenHands is an open-source AI software developer: you give it a repository and a task, and it plans, edits files, runs commands and reports back. It is one of the larger projects in this space — about 95.9k stars on GitHub, with v1.57.0 published on 2026-12-18.

The useful detail for anyone paying for tokens: OpenHands delegates all LLM orchestration to its Agent SDK, which calls models through LiteLLM. Anything that speaks the OpenAI Chat Completions API can therefore be the brain. This guide follows the current Agent Canvas docs to point it at Poixe AI with a single key.

## What you need

| Item | Value |
|---|---|
| Client | OpenHands Agent Canvas (desktop) or OpenHands Cloud |
| Settings path | **Settings → LLM → Advanced** tab |
| Model field | `openai/<Poixe model ID>`, e.g. `openai/claude-sonnet-5-5` |
| Base URL | `https://api.poixe.com/v1` |
| API key | Your Poixe key (`sk-...`) |
| Poixe terms (checked 2026-12-20) | 186 models on `/v1/models`, ~106 free, official list price × 0.8, $5 minimum top-up |

## Step 1: save the key once as a Provider Connection

Open **Settings → LLM** and look at **Provider Connections**. A connection stores a provider, an API key and an optional base URL in one place, and any LLM profile linked to it borrows those credentials. That is worth five minutes if you plan to try more than one model.

1. Settings → LLM, then **Add provider connection** under Provider Connections.
2. Name it something readable, such as `Poixe AI`.
3. Pick the provider from the searchable list, paste your Poixe key and, if the field is there, the base URL `https://api.poixe.com/v1`.
4. Save. Rotating the key later is one edit, not five.

One caveat straight from the docs: Provider Connections are available on local agent-server backends, and the panel is hidden when you run an OpenHands Cloud backend.

## Step 2: create the LLM profile in the Advanced tab

1. **Settings → LLM**, then the **Advanced** tab.
2. Enter the model as `openai/claude-sonnet-5-5`. The `openai/` prefix is not decoration: it is LiteLLM's provider prefix, and without it LiteLLM treats the string as an OpenAI model name and calls api.openai.com.
3. Select the Provider Connection from step 1, or type the key and `https://api.poixe.com/v1` directly.
4. Save the profile and start a new conversation. A short message confirms the wiring before you hand it a repository.

OpenHands documents the same pattern for every OpenAI-compatible endpoint: a local server gets `openai/<served-model-id>`, and a LiteLLM proxy gets `litellm_proxy/<model-name>`. Poixe is the OpenAI-compatible case, so `openai/` is the prefix.

![OpenHands docs, Configure a Model: the Advanced tab is the documented route for any OpenAI-compatible endpoint](../../../assets/images/blog/openhands-custom-model-2.png)

*OpenHands' Configure a Model page: a local or OpenAI-compatible endpoint is an **Advanced** profile (screenshot, 2026-12-20).*

Poixe model IDs use hyphens, not dots or slashes: `claude-sonnet-5-5`, `claude-opus-5-5`, `claude-haiku-5-5`, `gpt-6.3-astra`, `gpt-6.1-terra`, `gemini-3.8-flash`, `gemini-helium`, `deepseek-v4-flash`, `kimi-k3`. Take the exact strings from `GET https://api.poixe.com/v1/models` rather than copying examples from docs — OpenHands' own recommendation table uses strings like `openai/gpt-5.5` that may not exist on a relay.

## Step 3: pick a model that can finish agent tasks

The OpenHands docs are blunt about this: it can connect to any LiteLLM model, "however, it requires a powerful model to work." Their current OpenHands Index averages put `claude-opus-4-8` at 71.9, GPT-5.5 at 65.9 and Gemini-3.5-Flash at 62.6, with open-weight options such as GLM-5.1 (58.2), MiniMax-M3 (57.2) and Kimi-K2.6 (57.1) a little behind.

On Poixe the equivalents in the Claude and GPT families are `claude-opus-5-5`, `claude-sonnet-5-5`, `gpt-6.3-astra` and the cheaper `gpt-6.1-terra`, alongside `gemini-helium` and `gemini-3.8-flash`. A practical split: strong model for planning and debugging, cheap model for mechanical edits.

One more line from the docs that saves confusion: ACP agents — Claude Code, Codex, Gemini CLI — are a separate path in Agent Canvas and manage their own model access. Do not build an LLM profile for those; they sign in themselves.

## Step 4: SDK and headless runs

Everything in the UI is serialised into the SDK's `LLM.load_from_env()` schema. SDK environment variables use a fixed rule — prefix `LLM_`, and `LLM_FIELD` maps to the lowercased field name. The docs list `LLM_MODEL`, `LLM_API_KEY`, `LLM_USAGE_ID`, `LLM_TIMEOUT` and `LLM_NUM_RETRIES`; by the same rule `base_url` becomes `LLM_BASE_URL`.

Rate limits are handled for you: OpenHands retries automatically on 429. Defaults are 4 retries, 5-second minimum wait, 30-second maximum wait and a multiplier of 2, all adjustable with `LLM_NUM_RETRIES`, `LLM_RETRY_MIN_WAIT`, `LLM_RETRY_MAX_WAIT` and `LLM_RETRY_MULTIPLIER`. In development mode the docs show the same knobs in `config.toml` under `[llm]`.

## What it costs

Agents are input-heavy: the whole conversation, tool outputs and file contents go back in on every step. On Poixe (official price × 0.8, checked 2026-12-20):

| Model ID | Poixe per 1M (in / out) | 100k in + 10k out |
|---|---|---|
| `claude-haiku-5-5` | $0.08 / $0.40 | $0.012 |
| `gemini-3.8-flash` | $0.60 / $3.00 | $0.090 |
| `gemini-helium` | $1.20 / $6.00 | $0.180 |
| `claude-sonnet-5-5` | $1.60 / $8.00 | $0.240 |
| `claude-opus-5-5` | $3.20 / $16.00 | $0.480 |
| `gpt-6.1-terra` | $0.80 / $4.00 | $0.120 |
| `gpt-6.3-astra` | $6.40 / $32.00 | $0.960 |

Roughly 106 of the 186 models are free, which makes a free model the cheapest way to confirm the endpoint, key and `openai/` prefix before switching to a paid one. Cache reads are discounted as well — `claude-sonnet-5-5` cache reads bill at $0.16 per million against $1.60 for fresh input.

## Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| "Provider is not recognized" | Wrong tab or missing prefix | OpenAI-compatible endpoints belong in **Advanced**, model `openai/<id>` |
| Model ID or format error | Copied a name from docs or another platform | Use the exact ID from `/v1/models` |
| Authentication error | Key not saved on the profile or connection | Re-check the Provider Connection, or paste the key directly |
| Local endpoint cannot be reached | The backend cannot see the host | Base URL must be reachable from the agent server; a Docker backend does not treat 127.0.0.1 as your host |
| Agents loop, return malformed tool JSON or stall | Model too weak for tool use | Switch to a stronger model or raise context |

## Sources

- [OpenHands docs — Configure a Model](https://docs.openhands.dev/openhands/usage/agent-canvas/model-configuration) (configuration paths, Provider Connections, local OpenAI-compatible server, LiteLLM proxy, failure table; checked 2026-12-20)
- [OpenHands docs — LLM Configuration](https://docs.openhands.dev/openhands/usage/llms/llms) (LiteLLM requirement, model recommendations and OpenHands Index averages, retry defaults, 429 handling)
- [OpenHands docs — OpenAI](https://docs.openhands.dev/openhands/usage/llms/openai-llms) and [LiteLLM Proxy](https://docs.openhands.dev/openhands/usage/llms/litellm-proxy) (the `openai/` and `litellm_proxy/` prefixes)
- [OpenHands docs — Agent SDK LLM configuration](https://docs.openhands.dev/sdk/arch/llm) (`LLM_` environment variable rule)
- [OpenHands GitHub repository](https://github.com/OpenHands/OpenHands) (95.9k stars, MIT, v1.57.0 on 2026-12-18; checked 2026-12-20)
- [Poixe AI models](https://api.poixe.com/v1/models) and [Poixe pricing](https://poixe.com/pricing) (186 models, ~106 free, ×0.8, $5 minimum; checked 2026-12-20)
- Related on this blog: [Claude Code in China: install, relay setup, common errors](/blog/posts/en/claude-code-china-usage/), [Poixe Base URL guide](/blog/posts/en/poixe-base-url-guide/), [Cline OpenAI-compatible setup](/blog/posts/en/cline-openai-compatible/)
