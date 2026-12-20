---
title: "OpenClaw custom provider: connect the agent to an OpenAI-compatible relay with models.providers (2026)"
pubDatetime: 2026-12-20T06:20:00Z
modDatetime: 2026-12-20T06:20:00Z
description: "OpenClaw has no Poixe plugin, so you add it as a custom provider: the JSON5 block for ~/.openclaw/openclaw.json, baseUrl with /v1, where the API key goes, the CLI to test the model, and the 401/404/model_not_found errors you will hit."
tags: [openclaw, openai-compatible, custom-provider, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/openclaw-custom-provider-poixe-cover.png"
---

![OpenClaw GitHub repository (openclaw/openclaw), 396.5k stars, MIT license](../../../assets/images/blog/openclaw-custom-provider-poixe-cover.png)

*OpenClaw on GitHub (captured 2026-12-20): 396.5k stars, MIT license, releases tagged 2026.12.16. Any OpenAI-compatible endpoint plugs in through `models.providers`.*

OpenClaw is the lobster that actually does things: an open-source personal agent that runs on macOS, Linux, WSL2 or Windows, talks to you through Telegram, Slack, Discord, iMessage and more, and calls whichever LLM you point it at. Bundled provider plugins cover Anthropic, Google, DeepSeek, Moonshot, Groq and dozens more. A smaller API relay is not on that list — and that is fine, because OpenClaw lets you register any OpenAI-compatible endpoint as a custom provider in about fifteen lines of JSON5.

This guide uses Poixe AI as the example relay (OpenAI-compatible at `https://api.poixe.com/v1`, 186 model IDs, official list price × 0.8, $5 minimum top-up, 120-second timeout on the primary endpoint). Everything about the OpenClaw side is checked against the official docs on 2026-12-20.

## Where custom providers live

OpenClaw reads an optional JSON5 config from `~/.openclaw/openclaw.json` (comments and trailing commas are allowed). Custom providers go under `models.providers`, keyed by a provider ID you invent:

- In the main config: `models.providers.<id>`
- Or per agent: `~/.openclaw/agents/<agentId>/agent/models.json`

The `api` field picks the request adapter. For anything that speaks `/v1/chat/completions`, use `openai-completions` — it is also the default when you set a `baseUrl` and omit `api`. Setting a custom `baseUrl` is how you grant that exact `scheme://host:port` origin network trust; there is no separate allow-list to update.

## The config block

```json5
// ~/.openclaw/openclaw.json
{
  models: {
    mode: "merge", // merge (default) | replace
    providers: {
      poixe: {
        name: "Poixe AI",
        baseUrl: "https://api.poixe.com/v1", // keep /v1, the client appends chat/completions
        api: "openai-completions",
        apiKey: "${POIXE_API_KEY}", // or store it in the auth store, see below
        models: [
          { id: "claude-sonnet-5-5", name: "Claude Sonnet 5.5", input: ["text"] },
          { id: "gemini-helium", name: "Gemini Helium", input: ["text"] },
          { id: "gpt-6.3-astra", name: "GPT-6.3 Astra", input: ["text"], reasoning: true },
          { id: "deepseek-v4-flash", name: "DeepSeek V4 Flash", input: ["text"] },
        ],
      },
    },
  },
}
```

Three details that trip people up:

- **`baseUrl` must end in `/v1`.** OpenClaw appends `chat/completions`. Drop the suffix and every call returns 404 / `model_not_found`, even though the same key works with curl.
- **`id` is the provider-local model ID**, exactly as `/v1/models` returns it (`claude-sonnet-5-5`, hyphens not dots). You then select it as `poixe/claude-sonnet-5-5`, with the provider prefix added once.
- **Cost metadata is optional.** `cost` only feeds OpenClaw's local cost display; billing happens at the relay. `contextWindow` and `maxTokens` are optional but useful — OpenClaw uses the context window to decide when to compact, and it only reads them from your `models[]` rows for custom providers.

![OpenClaw docs, Configuration — custom providers and base URLs, with the JSON5 models.providers example](../../../assets/images/blog/openclaw-custom-provider-poixe-2.png)

*OpenClaw docs, "Configuration — custom providers and base URLs" (captured 2026-12-20): the field reference behind the block above.*

## Install, then store the key

If OpenClaw is not installed yet, the installer script provisions Node when needed and starts onboarding:

```bash
# macOS / Linux / WSL2
curl -fsSL https://openclaw.ai/install.sh | bash
```

OpenClaw requires Node 24.16.0+ on 24.x or 26.1.0+; Windows users get a native Hub app, a PowerShell installer, or a WSL2 gateway. For the relay key, you can either export `POIXE_API_KEY` in the Gateway environment (the `${VAR}` reference above picks it up) or write it once into the shared credential store:

```bash
printf '%s\n' "$POIXE_API_KEY" | openclaw models auth paste-api-key --provider poixe --agent main
```

The same store is behind **Settings → Models → Add account** in the Control UI, where **Test access** runs a live check. If the Gateway reports it has not applied the settings, restart it with `openclaw gateway restart`.

## Select the model and prove it works

```bash
openclaw models list --provider poixe --refresh   # discover and refresh the catalog
openclaw models set poixe/claude-sonnet-5-5       # make it the primary model
openclaw agent exec --cwd . --model poixe/claude-sonnet-5-5 "Reply with the word ready"
```

`--refresh` re-reads `/v1/models` and adds parameter counts where a row provides them; your configured context window is left untouched. After switching weights under the same model ID, refresh again.

## What it costs on Poixe

Billed price per 1M tokens (official list × 0.8, snapshot 2026-12-20):

| Model ID | Input | Output |
|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 |
| deepseek-v4-flash | $0.24 | $0.96 |
| gemini-3.8-flash | $0.60 | $3.00 |
| gemini-helium | $1.20 | $6.00 |
| claude-sonnet-5-5 | $1.60 | $8.00 |
| claude-opus-5-5 | $3.20 | $16.00 |
| gpt-6.3-astra | $6.40 | $32.00 |

Roughly 106 of the 186 IDs are free to call, which makes a good sandbox for testing the Gateway loop before spending anything. An agent turn fans out into many requests, so a cheap model as the default plus a frontier model as a fallback is the usual split.

## Errors and what they mean

| Symptom | Check |
|---|---|
| `401` | Key not resolved: variable unset, or a stale saved profile for `poixe` |
| `404` / `model_not_found` | `baseUrl` missing `/v1`; or model `id` does not match `/v1/models` exactly |
| `messages[...].content: invalid type: sequence, expected a string` | Endpoint rejects structured content parts → set `compat.requiresStringContent: true` on the model row |
| `validation.keys` / allowed keys `["role","content"]` | Replay metadata rejected → `compat.strictMessageKeys: true` |
| Model works with curl but not here | You forgot the provider prefix: it is `poixe/<id>`, not `<id>` |
| Request cut off around two minutes | Primary Poixe endpoint has a 120s hard timeout; switch `baseUrl` to the secondary `https://api-eu-central-1-dc8.poixe.com/v1` (no CDN limit) and raise `models.providers.poixe.timeoutSeconds` |

Newer OpenClaw builds send `reasoning_effort` for custom `openai-completions` models marked `reasoning: true`; if the upstream rejects the field, the error names the fix — `compat.supportsReasoningEffort: false`. Normal model failover applies to `402` and rate limits, and a fallback on another provider will bill you there, so keep fallbacks inside `poixe/*` if you want one bill.

## Sources

- [OpenClaw docs — Configuration: custom providers and base URLs](https://docs.openclaw.ai/gateway/config-tools/custom-providers): `models.providers`, `api` adapters, `baseUrl` trust, field reference (checked 2026-12-20)
- [OpenClaw docs — Custom providers and local runtimes](https://docs.openclaw.ai/concepts/model-providers/custom-providers): `openai-completions` default, model refs, `openclaw models list --refresh` (checked 2026-12-20)
- [OpenClaw docs — Control UI and API keys](https://docs.openclaw.ai/concepts/model-providers/control-ui-and-keys): Settings → Models, `openclaw models auth paste-api-key`, Test access (checked 2026-12-20)
- [OpenClaw docs — Install](https://docs.openclaw.ai/install): installer script, Node requirements (checked 2026-12-20)
- [OpenClaw docs — Install and configure a custom OpenAI-compatible provider (Architect Inference example)](https://docs.openclaw.ai/providers/architect-inference): the setup and test commands reused above
- [OpenClaw docs — Config reference](https://docs.openclaw.ai/gateway/configuration): `~/.openclaw/openclaw.json` is JSON5
- [github.com/openclaw/openclaw](https://github.com/openclaw/openclaw): 396,473 stars, MIT license (checked 2026-12-20 via GitHub API)
- [Poixe AI docs — Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url) · [models](https://api.poixe.com/v1/models) (186 IDs) · [pricing](https://poixe.com/pricing) (×0.8, $5 minimum) · [free models](https://poixe.com/products/free) (~106) (checked 2026-12-20)
- Related on this blog: [AI API gateway vs relay](/blog/posts/en/ai-api-gateway-vs-relay/), [Vercel AI SDK OpenAI-compatible provider](/blog/posts/en/vercel-ai-sdk-openai-compatible-provider/), [Poixe API errors and timeouts](/blog/posts/en/poixe-api-errors-timeout-troubleshooting/)
