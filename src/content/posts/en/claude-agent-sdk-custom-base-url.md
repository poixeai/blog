---
title: "Claude Agent SDK custom base URL: env vars, ANTHROPIC_AUTH_TOKEN and the bundled CLI (2026)"
pubDatetime: 2026-12-20T13:20:00Z
modDatetime: 2026-12-20T13:20:00Z
description: "Point the Claude Agent SDK (Python 0.2.200 / TypeScript 0.3.353) at a third-party Anthropic-compatible gateway: env via ClaudeAgentOptions, ANTHROPIC_API_KEY vs ANTHROPIC_AUTH_TOKEN, model alias vars, and why the bundled CLI can ignore your base URL. Poixe AI: https://api.poixe.com, 186 models, list price × 0.8."
tags: [claude-agent-sdk, claude-code, python, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-agent-sdk-custom-base-url-cover.png"
---

![Claude Agent SDK Quickstart docs](../../../assets/images/blog/claude-agent-sdk-custom-base-url-cover.png)

*The Agent SDK Quickstart page, captured 2026-12-20: Python 3.10+ or Node.js 18.14+, and a key that must exist in the shell's environment.*

`claude-agent-sdk` 0.2.200 landed on PyPI on 2026-12-18 (8.8k GitHub stars, MIT) and the TypeScript package is at 0.3.353. The SDK is Claude Code as a library: you call `query()`, and it spawns the Claude Code CLI — a bundled native binary — as a subprocess. That architecture explains the most common surprise when pointing it at a relay such as Poixe AI (186 models, list price × 0.8, $5 minimum top-up): **neither `query()` nor `ClaudeAgentOptions` has a `base_url` parameter**. Endpoint, key and model all come from environment variables read by that subprocess.

## Which variable does what

| Variable | Effect | Notes |
|---|---|---|
| `ANTHROPIC_BASE_URL` | Overrides the API endpoint | Must point at the API root; the CLI appends `/v1/messages` |
| `ANTHROPIC_API_KEY` | Sent as the `X-Api-Key` header | Wins over a Pro/Max subscription; always used in `-p` mode |
| `ANTHROPIC_AUTH_TOKEN` | Sent as `Authorization: Bearer <value>` | Use when the gateway expects bearer auth, not `x-api-key` |
| `ANTHROPIC_MODEL` | Default model name | A `--model` flag or the SDK's `model` option overrides it |
| `ANTHROPIC_DEFAULT_SONNET_MODEL` / `_OPUS_MODEL` / `_HAIKU_MODEL` / `_FABLE_MODEL` | What the `sonnet` / `opus` / `haiku` / `fable` aliases resolve to | Background tasks use the Haiku alias |
| `ANTHROPIC_DEFAULT_MODEL` | Model new sessions start on | Claude Code v2.1.236+ |
| `ANTHROPIC_SMALL_FAST_MODEL` | Deprecated Haiku-class alias | Prefer `ANTHROPIC_DEFAULT_HAIKU_MODEL` |

Poixe's Anthropic Messages endpoint is `POST https://api.poixe.com/v1/messages` with an `X-Api-Key` header, so its Claude Code guide exports `ANTHROPIC_BASE_URL=https://api.poixe.com` — no `/v1` suffix.

## Python: pass env through ClaudeAgentOptions

```python
import os
from claude_agent_sdk import query, ClaudeAgentOptions

options = ClaudeAgentOptions(
    env={
        "ANTHROPIC_BASE_URL": "https://api.poixe.com",
        "ANTHROPIC_API_KEY": os.environ["POIXE_API_KEY"],
        "ANTHROPIC_MODEL": "claude-sonnet-5-5",
        "ANTHROPIC_DEFAULT_HAIKU_MODEL": "claude-haiku-5-5",
    },
    setting_sources=[],   # keep ~/.claude/settings.json from overriding the env block
)

async for message in query(prompt="List the Python files in this repo.", options=options):
    print(message)
```

The Python `env` option is **merged on top of the inherited process environment**. The TypeScript one is not: `env` **replaces** the subprocess environment, so spread `process.env` first or `PATH` (and your key) disappears.

```ts
import { query } from "@anthropic-ai/claude-agent-sdk";

for await (const message of query({
  prompt: "List the Python files in this repo.",
  options: {
    env: {
      ...process.env,
      ANTHROPIC_BASE_URL: "https://api.poixe.com",
      ANTHROPIC_AUTH_TOKEN: process.env.POIXE_API_KEY,
      ANTHROPIC_MODEL: "claude-sonnet-5-5",
    },
  },
})) {
  // handle message
}
```

One more override to know about: filesystem settings are loaded by default (user, project, local), and a settings file's `env` block "can override your values" per the options table. If `~/.claude/settings.json` has an old `ANTHROPIC_BASE_URL`, your `env` dict may lose. Pass `setting_sources=[]` (Python) / `settingSources: []` (TS) to load nothing, or `["project"]` for just `.claude/settings.json`.

## Why your base URL can be ignored

![Claude Code environment variables table: ANTHROPIC_API_KEY, ANTHROPIC_AUTH_TOKEN, ANTHROPIC_BASE_URL](../../../assets/images/blog/claude-agent-sdk-custom-base-url-2.png)

*The Claude Code environment variable reference, captured 2026-12-20: the three variables that decide where the Agent SDK's subprocess sends requests.*

The Quickstart is explicit that the SDK "doesn't load `.env` files automatically" — load `dotenv` before calling `query()` or export the variables. Otherwise you get `Not logged in` or `Invalid API key`, even though the same key works in `curl`.

The bundled CLI is the second source of surprises. On npm the SDK ships a native binary per platform as an optional dependency (`@anthropic-ai/claude-agent-sdk-<platform>`); the SDK version tracks the Claude Code version (v0.3.191 bundles Claude Code v2.1.191). If optional dependencies were skipped you see `Native CLI binary for <platform>-<arch> not found`; Python's `cli_path` / TS's `pathToClaudeCodeExecutable` point at a separately installed `claude`, and the docs ask for Claude Code v2.1.317+ when you set `cli_path`. Open issue [anthropics/claude-agent-sdk-python#677](https://github.com/anthropics/claude-agent-sdk-python/issues/677) (still open, filed 2026-03-12) reports the bundled binary ignoring `ANTHROPIC_BASE_URL` with LiteLLM + SAP AI Core, bypassing the proxy entirely; the reporter's workaround was `cli_path=shutil.which("claude")` to use the system CLI, which respected the variable.

## Gateway behaviour worth enabling

Claude Code's env reference documents three switches that matter behind a relay:

- `CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY=1` populates the `/model` picker from the gateway's `/v1/models` endpoint.
- `CLAUDE_CODE_ENABLE_FINE_GRAINED_TOOL_STREAMING=1` forces streamed tool-call inputs through a proxy; it is off by default on gateway connections.
- The byte-level streaming watchdog (`CLAUDE_ENABLE_BYTE_WATCHDOG`) is on by default for gateway connections reached through `ANTHROPIC_BASE_URL`.

Protocol scope is the hard limit: Poixe does not convert between Chat Completions, Responses, Anthropic Messages and Gemini Content, and the Agent SDK only speaks Anthropic Messages. So this SDK can only use models that expose Messages on the gateway — on Poixe that is the `claude-*` family (`claude-sonnet-5-5`, `claude-opus-5-5`, `claude-haiku-5-5`, `claude-fable-5-2`), not `gpt-6.3-astra`. Poixe's prose for Claude Code also warns about HTTP 400 `context_management: Extra inputs are not permitted` on older CLI builds; the fix is Claude Code 2.1.27+ or `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1`. If a run can exceed the primary endpoint's 120-second Cloudflare timeout, switch `ANTHROPIC_BASE_URL` to `https://api-eu-central-1-dc8.poixe.com` (~600s limit).

## Costs on Poixe (2026-12-20)

| Model ID | List $/M in · out | Poixe ×0.8 |
|---|---|---|
| `claude-haiku-5-5` | 0.10 · 0.50 | 0.08 · 0.40 |
| `claude-sonnet-5-5` | 2 · 10 | 1.60 · 8 |
| `claude-opus-5-5` | 4 · 20 | 3.20 · 16 |
| `claude-fable-5-2` | 8 · 40 | 6.40 · 32 |

`/v1/models` returned 186 IDs on 2026-12-20, about 106 are free, top-ups start at $5, and the 2000 tier's `level_config` is `0.8`.

## Sources

- Claude Agent SDK docs: [Quickstart](https://platform.claude.com/docs/en/agent-sdk/quickstart), [Python reference](https://platform.claude.com/docs/en/agent-sdk/python), [Hosting the Agent SDK](https://platform.claude.com/docs/en/agent-sdk/hosting), [Secure deployment](https://platform.claude.com/docs/en/agent-sdk/secure-deployment)
- Claude Code docs: [Environment variables](https://code.claude.com/docs/en/env-vars), [LLM gateway](https://code.claude.com/docs/en/llm-gateway)
- [anthropics/claude-agent-sdk-python](https://github.com/anthropics/claude-agent-sdk-python) and issue [#677](https://github.com/anthropics/claude-agent-sdk-python/issues/677); [claude-agent-sdk on PyPI](https://pypi.org/project/claude-agent-sdk/); npm `@anthropic-ai/claude-agent-sdk` (queried 2026-12-20)
- Poixe AI: [Claude Code guide](https://docs.poixe.com/en/use-cases/code/claude-code), [Anthropic Messages](https://docs.poixe.com/en/api-reference/text-api/anthropic-messages/overview), [Protocol compatibility](https://docs.poixe.com/en/api-reference/introduction/protocols), [Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url), [pricing](https://poixe.com/pricing)
