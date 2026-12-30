---
title: "Qwen Code 0.34.0: the 1,000 tool-call cap, MCP auto-reconnect, and how to point it at your own API key (December 2026)"
pubDatetime: 2026-12-30T01:15:00Z
modDatetime: 2026-12-30T01:15:00Z
description: "Qwen Code 0.34.0 shipped on December 29 with a per-turn 1,000 tool-call limit, automatic MCP reconnect and a desktop tray task center. What changed, and the settings.json to run it on an OpenAI-compatible API key."
tags: [qwen-code, api-key, coding-agent, cli]
draft: false
ogImage: "../../../assets/images/blog/qwen-code-0-34-0-cover.png"
---

![Qwen Code v0.34.0 release page on GitHub](../../../assets/images/blog/qwen-code-0-34-0-cover.png)

Qwen Code v0.34.0 went out at 01:00 UTC on December 29, 2026. The release note counts 55 features, 37 bug fixes, 5 performance changes and 2 documentation changes, with "No known breaking changes" on the label. The repo (Apache-2.0) was at 31,679 stars when we checked on December 30.

Most of the list is desktop and daemon plumbing. One item matters to anyone paying per token: a turn now stops after 1,000 tool calls by default.

## The 1,000 tool-call cap

Two settings control the budget, and they are not the same thing.

| Setting | Default | What it does |
|---|---|---|
| `model.maxToolCallsPerTurn` | `1000` | Hard cap for one turn (a model turn plus its tool-result continuations). The turn stops at the first tool call past the cap. `0` or a negative value removes the cap. Subagent runs get their own count. Daemon and ACP sessions check once per batch, before execution, so a batch that would cross the cap is skipped whole. |
| `model.maxToolCalls` | `-1` (unlimited) | Cumulative budget for a run, counting every executed tool, success or failure. Runs that exceed it abort with exit code 55. Overridable with `--max-tool-calls`. |

The intent is a backstop for a runaway turn — the release PR is literally titled "Cap a turn at 1000 tool calls by default". The settings docs are blunt about the limit of that idea: Qwen Code does not judge whether the model is looping; if you want to catch a model that repeats itself, use a tool hook. The older `model.loopProtection` and `model.skipLoopDetection` settings have been removed and are ignored with a warning, so the per-turn cap is the replacement.

For a long unattended job that legitimately runs past 1,000 calls in one turn, raise the number or set it to `0`; for a job that burns an API key on a repeating tool call, the default now catches it.

## The rest of 0.34.0, briefly

- **MCP auto-reconnect (#22461).** Lost MCP servers now reconnect in `qwen serve` and ACP sessions, restoring tools and resuming event subscriptions.
- **Shell parsing fix (#22821).** Commands where the parser and bash disagree now need approval in Ask Permissions and Plan mode, and Auto mode scans the full text for destructive commands — the newline, backslash and heredoc shapes that used to be read as read-only.
- **Desktop tray task center (#22529).** Shows daemon status, active tasks and recent sessions, and checks for active work before quitting, stopping or updating.
- **Managed Git engine (#22789).** A standalone Git engine for branch and remote changes in `qwen serve`, plus preview, stage and commit of reviewed changes (#22787).
- **ACP extras (#22746, #22558).** Session rewind, goal control, side questions, session recaps, background fork subagents, and `create_sub_session` can now take a reasoning effort.
- **Daemon visibility (#22814).** Local access history, live connections and remote access alerts.
- **CI-friendly exits (#22827).** One-shot runs end with a result and an exit code.

## Pointing Qwen Code at your own API key

The `/auth` menu has five top-level options: Qwen Account with Subscription (OAuth, which needs a paid chat.qwen.ai Plus or Pro plan), QwenCloud, Alibaba ModelStudio, Third-party Providers (DeepSeek, Grok, MiniMax, Z.AI, Kimi, Idealab, ModelScope, OpenRouter, Requesty), and Custom Provider for anything OpenAI-, Anthropic- or Gemini-compatible.

Configuration lives in `~/.qwen/settings.json`. A minimal OpenAI-compatible relay entry looks like this:

```json
{
  "env": { "POIXE_API_KEY": "sk-..." },
  "modelProviders": {
    "openai": [
      {
        "id": "claude-opus-5-6",
        "name": "Claude Opus 5.6 (relay)",
        "envKey": "POIXE_API_KEY",
        "baseUrl": "https://api.poixe.com/v1"
      }
    ]
  },
  "security": { "auth": { "selectedType": "openai" } },
  "model": { "name": "claude-opus-5-6" }
}
```

Four details from the docs that save an hour:

1. `baseUrl` is the `/v1` root, not the `/chat/completions` path. The OpenAI SDK appends the rest.
2. `wireApi` picks Chat Completions (the default for `openai`) or `responses`. Only set `responses` if the endpoint really serves `/v1/responses`.
3. In `/auth` → Custom Provider, Qwen Code fetches the model list once after you type the base URL and key, with a five-second timeout, so you tick IDs instead of typing them. If the endpoint cannot list models, enter IDs by hand.
4. Context window and input modalities are looked up by normalized model ID; unknown IDs get generic defaults, so pin `generationConfig.contextWindowSize` when it matters.

On the relay side, `GET https://api.poixe.com/v1/models` returned 188 IDs on December 30, so the picker has plenty of room. A few that pair well with a coding CLI:

| Model ID | Notes |
|---|---|
| `claude-opus-5-6`, `claude-sonnet-5-6` | Long agentic coding sessions |
| `gpt-6.3-astra`, `gpt-6-luna` | OpenAI's current flagships |
| `gemini-helium`, `gemini-4-carbon` | Gemini family |
| `kimi-k3`, `deepseek-v4-flash` | Cheaper per-token options |
| `qwen3-coder-480b-a35b-instruct` | Qwen's own coding model |

If you would rather use Anthropic format, pick the `anthropic` auth type and point it at the Anthropic-compatible endpoint `https://api.poixe.com` (no `/v1`). Poixe's price API lists a `level_config` of 0.8 on 1,261 model entries (checked 2026-12-30), which is 80% of the official list price, and the site's free tier page claims roughly 106 free models. Nothing in 0.34.0 forces a migration: if your setup works, the only behaviour change you are likely to feel is the tool-call cap.

## Sources

- [Qwen Code v0.34.0 release](https://github.com/QwenLM/qwen-code/releases/tag/v0.34.0)
- [Qwen Code model providers docs](https://github.com/QwenLM/qwen-code/blob/main/docs/users/configuration/model-providers.md)
- [Qwen Code settings reference](https://github.com/QwenLM/qwen-code/blob/main/docs/users/configuration/settings.md)
- [Qwen Code authentication docs](https://github.com/QwenLM/qwen-code/blob/main/docs/users/configuration/auth.md)
- [QwenLM/qwen-code repository](https://github.com/QwenLM/qwen-code)
- [Poixe AI models endpoint](https://api.poixe.com/v1/models)
- [Poixe AI pricing](https://poixe.com/pricing)
