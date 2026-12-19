---
title: "goose custom provider: connect Poixe AI as an OpenAI-compatible endpoint with one API key (2026)"
pubDatetime: 2026-12-19T19:10:00Z
modDatetime: 2026-12-19T19:10:00Z
description: "goose custom provider setup for 2026: point the open-source agent at Poixe AI with OPENAI_HOST + OPENAI_BASE_PATH, or drop a custom_poixe JSON into ~/.config/goose/custom_providers. Base URL https://api.poixe.com/v1/chat/completions, one key, 186 models at 8x off list price."
tags: [goose, custom-provider, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/goose-custom-provider-cover.png"
---

![goose on GitHub: an open source, extensible AI agent, Apache-2.0, 57.9k stars, latest release v1.64.0](../../../assets/images/blog/goose-custom-provider-cover.png)

*goose's repository on GitHub (screenshot, 2026-12-20): 57.9k stars, 6.8k forks, latest release v1.64.0 on December 17, 2026.*

goose is Block's open-source AI agent: it runs locally, edits files, executes commands and tests, and plugs into tools through MCP extensions. It is Apache-2.0, written in Rust, and in December 2026 it lives at `github.com/aaif-goose/goose` under the Agentic AI Foundation (part of the Linux Foundation); the old `block.github.io/goose` docs URL now redirects to `goose-docs.ai`. The latest release is v1.64.0 (December 17, 2026), with about 57,900 stars.

Like most agent harnesses, goose is bring-your-own-model: it does not sell tokens. If you already run on a relay such as Poixe AI, there are two documented ways to plug it in — the built-in **OpenAI** provider with custom host variables, or a JSON **custom provider** that shows up in goose's provider list like a native one.

## What goose needs from an endpoint

The docs' "Using Custom OpenAI Endpoints" section is explicit about the fields:

| Field | Value for Poixe AI |
|---|---|
| Host | `https://api.poixe.com` (root only, no `/v1`) |
| Base path | `v1/chat/completions` (this is the default) |
| API key | Your Poixe key |
| Model ID | Copy the exact string from `https://api.poixe.com/v1/models`, e.g. `claude-sonnet-5-5` |

goose relies heavily on tool calling, and its docs point readers at the Berkeley Function-Calling Leaderboard when choosing a model. Poixe's model IDs use hyphens rather than dots or slashes, so paste the ID instead of a vendor name.

## Route 1: the built-in OpenAI provider

This is the shortest path for a single endpoint. Per the docs, `OPENAI_API_KEY` is required, `OPENAI_HOST` is optional (defaults to `api.openai.com`), and `OPENAI_BASE_PATH` is optional with a default of `v1/chat/completions`:

```bash
export OPENAI_API_KEY="sk-your-poixe-key"
export OPENAI_HOST="https://api.poixe.com"
export GOOSE_MODEL="claude-sonnet-5-5"

goose run --provider openai -t "list the files in this repo and summarise the README"
```

Three error messages are worth knowing before you hit them:

| Message | Cause | Fix |
|---|---|---|
| `404` on every request | `OPENAI_BASE_PATH` does not match what the endpoint serves | Leave the default `v1/chat/completions`; do not put the path in `OPENAI_HOST` |
| `401` with "No api key passed in" | The key was never loaded — an API key written into `config.yaml` is ignored | Export `OPENAI_API_KEY`, or store the key through `goose configure` |
| Connection refused or TLS error | `OPENAI_HOST` includes a path or trailing slash | Use the bare host `https://api.poixe.com` |

You can also do the same thing interactively: `goose configure` → **Configure Providers** → **OpenAI**, then enter the API key and Host URL. In goose Desktop the path is **Settings** → **Models** → **Configure providers** → **OpenAI**, which asks for the API key, Host URL, Organization ID and Project.

## Route 2: a custom provider JSON

If you want to switch between relays, keep a readable name like "Poixe AI" in the model picker, or check a config into a repo, use a custom provider. Custom providers must speak an OpenAI, Anthropic or Ollama compatible format — Poixe's OpenAI Chat Completions endpoint qualifies.

Create a file in the `custom_providers` directory:

- macOS/Linux: `~/.config/goose/custom_providers/`
- Windows: `%APPDATA%\Block\goose\config\custom_providers\`

```json
{
  "name": "custom_poixe",
  "engine": "openai",
  "display_name": "Poixe AI",
  "description": "Poixe AI relay",
  "api_key_env": "POIXE_API_KEY",
  "base_url": "https://api.poixe.com/v1/chat/completions",
  "models": [
    {
      "name": "claude-sonnet-5-5",
      "context_limit": 1000000,
      "input_token_cost": 0.0000016,
      "output_token_cost": 0.000008
    },
    {
      "name": "claude-haiku-5-5",
      "context_limit": 1000000,
      "input_token_cost": 0.00000008,
      "output_token_cost": 0.0000004
    }
  ],
  "supports_streaming": true,
  "requires_auth": true
}
```

Note the `base_url` here is the full `/v1/chat/completions` endpoint, unlike the host-only `OPENAI_HOST` above. The price fields are USD **per token**, not per million: $1.60 per million input is `0.0000016`. Both `input_token_cost` and `output_token_cost` must be present for goose to use them; if either is missing it falls back to catalog pricing. Cache-read and cache-write prices are optional. With these fields filled in, goose can estimate spend locally, and `GOOSE_CLI_SHOW_COST: true` in `config.yaml` turns that estimate on in the CLI.

Then load the key and start a session:

```bash
export POIXE_API_KEY="sk-your-poixe-key"
goose session start --provider custom_poixe
```

![goose docs, Configure Custom Provider: benefits, the goose Desktop steps and the Custom Model Prices section](../../../assets/images/blog/goose-custom-provider-2.png)

*goose's official docs for custom providers (screenshot, 2026-12-20). The Desktop route is Settings → Models → Configure providers → Add Custom Provider.*

In goose Desktop the same thing is a form: **Settings** → **Models** → **Configure providers** → **Add Custom Provider**, then pick **OpenAI Compatible**, give it a display name, the API URL `https://api.poixe.com/v1/chat/completions`, your key, a comma-separated list of model names, and turn **Streaming Support** on. Custom headers cannot be set in the Desktop UI; the docs say to edit the JSON file afterwards.

## What the tokens cost on Poixe

Poixe AI serves the OpenAI Chat Completions, Responses and Anthropic Messages formats. The OpenAI-compatible base URL is `https://api.poixe.com/v1`; the Anthropic Messages base is `https://api.poixe.com` (no `/v1`). Checked on 2026-12-20: 186 models on `/v1/models`, roughly 106 of them free, list price × 0.8, $5 minimum top-up.

| Model ID | Poixe per 1M tokens (in / out) | 100K in + 10K out |
|---|---|---|
| `claude-haiku-5-5` | $0.08 / $0.40 | $0.012 |
| `deepseek-v4-flash` | $0.24 / $0.96 | $0.034 |
| `gemini-3.8-flash` | $0.60 / $3.00 | $0.090 |
| `claude-sonnet-5-5` | $1.60 / $8.00 | $0.240 |
| `claude-opus-5-5` | $3.20 / $16.00 | $0.480 |
| `gpt-6.3-astra` | $6.40 / $32.00 | $0.960 |

Two practical notes for goose specifically. First, goose reads and writes in the same MCP loop, so a single chatty turn can carry a lot of context; the relay's 120-second request timeout means very long single calls can be cut, so keep tasks scoped and let goose split them. Second, the official docs list `OPENAI_STORE` for persisting Responses API responses; leave it alone with a relay unless you know the endpoint supports it — the Chat Completions path above is the documented one.

If you want goose to hold multiple backends — a local Ollama model for offline work, Poixe for Claude and GPT — the JSON custom provider is the cleaner setup: one provider per endpoint, separate keys, and a model list you can copy to another machine. goose also recently published its Open Intelligence Kit (oi-kit) on the same docs site for people building their own agents on the same provider plumbing.

## Sources

- [goose — Supported LLM Providers](https://goose-docs.ai/docs/getting-started/providers) (Using Custom OpenAI Endpoints, OPENAI_HOST / OPENAI_BASE_PATH / OPENAI_STORE, 404 and 401 messages, Configure Custom Provider JSON, per-token prices, command-based auth; checked 2026-12-20)
- [goose — Configuration Overview](https://goose-docs.ai/docs/guides/config-files) (config.yaml, active_provider/providers, GOOSE_PROVIDER / GOOSE_MODEL, keys not read from config.yaml, GOOSE_CLI_SHOW_COST; checked 2026-12-20)
- [goose — Install goose](https://goose-docs.ai/docs/getting-started/installation) and [CLI commands](https://goose-docs.ai/docs/guides/goose-cli-commands) (install script, `goose run`, `goose configure`; checked 2026-12-20)
- [aaif-goose/goose on GitHub](https://github.com/aaif-goose/goose) and the [GitHub API](https://api.github.com/repos/aaif-goose/goose) (Apache-2.0, Rust, 57,890 stars, v1.64.0 published 2026-12-17; checked 2026-12-20)
- [Agentic AI Foundation](https://aaif.io/) (Goose listed as an AAIF project; old block.github.io/goose page now redirects to goose-docs.ai)
- [Poixe AI models](https://api.poixe.com/v1/models) and [Poixe pricing](https://poixe.com/pricing) (186 models, ~106 free, ×0.8, $5 minimum; checked 2026-12-20)
- Related on this blog: [Poixe Base URL guide](/blog/posts/en/poixe-base-url-guide/), [OpenHands custom model setup](/blog/posts/en/openhands-custom-model/), [BoltAI custom provider](/blog/posts/en/boltai-custom-provider/)
