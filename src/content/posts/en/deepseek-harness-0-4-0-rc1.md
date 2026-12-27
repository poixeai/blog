---
title: "DeepSeek Harness 0.4.0-rc.1: session-wide search, per-task auxiliary models, and how to point dsh at Poixe (December 2026)"
pubDatetime: 2026-12-27T12:35:00Z
modDatetime: 2026-12-27T12:35:00Z
description: "DeepSeek Harness 0.4.0-rc.1 (published 26 December 2026) adds full-text session search, per-task auxiliary models and multi-directory workspaces. What changed for 0.3.x upgraders, the data-flow catch in the auxiliary-model defaults, and the exact fields to plug dsh into an OpenAI-compatible gateway like Poixe."
tags: [deepseek, ai-agents, agent-harness, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/deepseek-harness-0-4-0-rc1-cover.png"
---

![DeepSeek Harness repository page on GitHub](../../../assets/images/blog/deepseek-harness-0-4-0-rc1-cover.png)

*The deepseek-ai/deepseek-harness repository on 27 December 2026: 301k stars, 37.9k forks, MIT licence. Captured 2026-12-27.*

DeepSeek Harness (`dsh`) shipped its first 0.4.0 release candidate, `dsh-v0.4.0-rc.1`, on **26 December 2026 at 16:14 UTC** — 00:14 on the 27th in Beijing. It is a pre-release, and the README is blunt about that: "THERE WILL BE COMPATIBILITY-BREAKING CHANGES". The repository sat at **300,976 stars** on 27 December 2026, under an MIT licence, with a plugin-first design its own description sums up as "Everything is a Plugin."

Three user-facing features land in this RC, plus a settings change that quietly moves which provider receives your conversation content.

## What 0.4.0-rc.1 actually adds

| Feature | What it does |
|---|---|
| Session-wide search | The sidebar searches session titles, message bodies, thinking blocks and tool calls; the same index backs the model's search tool |
| Auxiliary models per task | Title, translation, timeline report and auto review can each use a model of their own |
| Multi-directory workspaces | One workspace can point at more than one local directory |

Install path is unchanged: `npx @deepseek-ai/dsh web` starts the Web UI on `http://127.0.0.1:3080` and opens your browser unless you add `--no-open`.

## The auxiliary-model default is the part to read twice

Before this release, title generation and the Timeline report had their own overrides. Now there is one shared default: **Settings → Models → Auxiliary models**, which writes `config.model` and `config.reasoningEffort` on the `auxiliary-model` row of your profile's `cordis.patch.yml`.

The default is `automatic`. Read what that means before you upgrade: titles, timeline reports and "selected model" translation prefer **DeepSeek Flash through the signed-in account first, then the API-key Flash, then the primary model**. Only if none of the candidates appear in a provider's catalogue does the task fall back to the primary model.

That is a data-flow change as much as a cost change. DeepSeek's own docs say content may be sent to another provider and billed there, that timeline reports include conversation history, and that auto review still defaults to the primary model. If the auxiliary and primary models sit on different providers, the existing session-log upload setting still applies — set `config.enabled: false` on `session-log-deepseek` to stop the extra upload without changing task input or model choice.

Per-task overrides live in the same file. DeepSeek's upgrade guide gives this migration example (swap in your own provider and model):

```yaml
- id: auxiliary-model-session-title
  config: { model: primary }
- id: auxiliary-model-timeline-report
  config: { model: primary, reasoningEffort: low }
- id: auxiliary-model-translation
  config:
    model: { provider: poixe, model: deepseek-v4-flash }
    reasoningEffort: 'off'
```

Run `dsh web --dump-config` to see explicit overrides — it omits schema defaults, so a missing `config.model` means `automatic` at request time.

## If you are upgrading from 0.3.x

The 0.4.0-rc.1 notes list more changes than the three headlines. The ones most likely to bite:

- **Context compaction was rewritten.** Compaction now triggers later, writes a summary at trigger time, keeps tool results whole, and replaces all answered history with a checkpoint plus recent turns. Custom configs need the upgrade guide.
- **Cordis service keys changed separator** from `.` to `:`. Old spellings still load.
- **`workflow` and `Ralph` tools were removed**, and the subagent structured-output protocol is gone — callers read the final reply instead.
- **PTC runtime is unified on `scoped-repl`**; other execution-mode options are deprecated.
- **TypeScript 7.1 is the default compiler**, with 6 as a legacy fallback.
- Plugin authors: `agents.create` replaces `AgentLoop.create`, startup moved to `AgentFactory.start`, and `agent/request-finish` replaces `agent/request-error`.

## Plugging dsh into Poixe (or any OpenAI-compatible relay)

DeepSeek's provider guide (https://deepseek-harness.github.io/deepseek-harness/guide/providers) documents a **Custom model API** tab that exists exactly for "a relay, a self-hosted server, or any other OpenAI-, Anthropic-, or Gemini-compatible endpoint". Four fields and at least one model:

![Custom model API form in DeepSeek Harness settings](../../../assets/images/blog/deepseek-harness-0-4-0-rc1-2.png)

*The Custom model API form in dsh settings: Provider ID, display name, API protocol, base URL, API key, then models. Source: DeepSeek Harness docs, captured 2026-12-27.*

| Field | Value for Poixe |
|---|---|
| Provider ID | `poixe` (lowercase, starts with a letter) |
| API protocol | OpenAI Chat Completions → stored as `openai-completions` |
| Base URL | `https://api.poixe.com/v1` |
| API key | your Poixe token |
| Model | `deepseek-v4-flash` (or `deepseek-v4-pro`) |

"Fetch available models" probes the gateway with `GET {baseURL}/models` and a Bearer key on both OpenAI protocols. On 27 December 2026, `https://api.poixe.com/v1/models` returned **188 model IDs**. A probe that comes back empty is not fatal — the docs say to add the model ID by hand, with identical results.

One provider speaks one protocol. A gateway that offers both Chat Completions and Anthropic Messages needs two provider entries — Poixe exposes the latter at `https://api.poixe.com/v1/messages` with an `X-Api-Key` header, while its OpenAI-compatible side takes `Authorization: Bearer`.

If you prefer editing the file, the YAML the form writes looks like this (`$DSH_HOME/profiles/web/cordis.patch.yml` for the default `web` profile):

```yaml
- id: llm-pi-ai
  config:
    providers:
      poixe:
        apiKeyEnv: POIXE_API_KEY
        api: openai-completions
        baseURL: https://api.poixe.com/v1
        models:
          - id: deepseek-v4-flash
```

### The one deepseek-specific setting worth knowing

On `openai-completions`, an empty `off` reasoning level sends nothing — which only stops models that think on request. For "thinks unless you say otherwise" models — DeepSeek V4 behind an OpenAI-compatible gateway is the docs' own example — you need `compat.thinkingFormat: deepseek`, which makes `off` send `thinking: {type: disabled}` and every other level send `thinking: {type: enabled}`:

```yaml
        models:
          - id: deepseek-v4-pro
            compat:
              thinkingFormat: deepseek
            reasoningEfforts:
              off:
              high: high
              max: max
```

Second gateway setting from the same page: if a relay rejects `max_completion_tokens`, set `compat.maxTokensField: max_tokens` on the provider.

## What the auxiliary tasks cost on Poixe

Poixe lists DeepSeek's prices before its 0.8× discount; per million tokens, as queried on 27 December 2026:

| Model | Input (list → Poixe) | Cache (list → Poixe) | Output (list → Poixe) |
|---|---|---|---|
| `deepseek-v4-flash` | $0.30 → $0.24 | $0.006 → $0.005 | $1.19 → $0.96 |
| `deepseek-v4-pro` | $1.34 → $1.07 | $0.045 → $0.036 | $4.03 → $3.22 |

Titles and translations default to the lowest reasoning effort the model supports, so an auxiliary model only has to be good at short summaries and classification. On the same key, switching the main conversation model is a `model` field change at `https://api.poixe.com/v1/chat/completions`.

DeepSeek calls Harness a developer preview and says it is iterating quickly, so treat the 0.4.0 line as moving: pin the tag if you are running it on a real workspace, and re-read the upgrade guide before replacing the RC with the final release.

## Sources

- DeepSeek Harness repository, deepseek-ai/deepseek-harness (301k stars, MIT): https://github.com/deepseek-ai/deepseek-harness (queried 2026-12-27)
- Release v0.4.0-rc.1, published 2026-12-26 16:14 UTC: https://github.com/deepseek-ai/deepseek-harness/releases/tag/dsh-v0.4.0-rc.1
- DeepSeek Harness docs, "Configure models" (providers, custom model API, auxiliary models, compat flags): https://deepseek-harness.github.io/deepseek-harness/guide/providers
- DeepSeek Harness upgrade guide, "Move auxiliary requests to `auxiliary-model`": https://github.com/deepseek-ai/deepseek-harness/tree/master/docs/upgrade-guide/v0.4.0-alpha.1/auxiliary-models
- Poixe AI, OpenAI Chat Completions protocol: https://docs.poixe.com/cn/api-reference/text-api/openai-completions/overview
- Poixe AI model list (188 IDs on 2026-12-27) and pricing: https://api.poixe.com/v1/models, https://poixe.com/pricing
