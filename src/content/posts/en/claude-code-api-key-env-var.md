---
title: "Claude Code API key env vars: ANTHROPIC_API_KEY vs ANTHROPIC_AUTH_TOKEN (and the 3 silent failures)"
pubDatetime: 2026-12-18T11:12:00Z
modDatetime: 2026-12-18T11:12:00Z
description: "Claude Code reads three credential settings — ANTHROPIC_API_KEY, ANTHROPIC_AUTH_TOKEN and apiKeyHelper — in a fixed precedence order. Which env var to set, where to put it, and the three silent failures that leave your subscription paying the bill instead."
tags: [claude-code, api-key, configuration, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-api-key-env-var-cover.png"
---

![Claude Code docs: which credential variable to set for a gateway](../../../assets/images/blog/claude-code-api-key-env-var-cover.png)

*Claude Code's gateway docs split the credential into three choices. Source: code.claude.com/docs/en/llm-gateway-connect, captured 2026-12-18.*

You exported the key, `claude` starts, and the session works — but `/usage` shows your Pro plan being drained, or every request comes back `401`. Claude Code has two environment variables for an API key and one settings key, and it picks between them (and your subscription) in a fixed order. Getting the variable right is half the job; the other half is knowing which of the other six sources is going to win.

## The three credential settings

Anthropic's gateway documentation gives a simple rule: use whichever variable matches what your provider told you.

| Setting | Sent as | Use when |
|---|---|---|
| `ANTHROPIC_API_KEY` | `X-Api-Key` header | Your provider said "API key" or `x-api-key` |
| `ANTHROPIC_AUTH_TOKEN` | `Authorization: Bearer <value>` | Your provider said "bearer token" or `Authorization` header |
| `apiKeyHelper` (settings key, not an env var) | Both `X-Api-Key` and `Authorization: Bearer` | The credential rotates or comes from a vault |

If nobody told you which one, the docs say to start with `ANTHROPIC_AUTH_TOKEN` and switch if the verification request comes back `401`. Poixe AI's Claude Code page, by contrast, documents `ANTHROPIC_API_KEY` for its endpoint — so if you are on a relay, follow the relay's page and use the 401 test as the tie-breaker.

## The precedence list: seven sources, one winner

When several credentials are present, Claude Code chooses in this order (managed company gateway sign-in replaces items 2–7):

1. Cloud provider credentials, when `CLAUDE_CODE_USE_BEDROCK`, `CLAUDE_CODE_USE_VERTEX` or `CLAUDE_CODE_USE_FOUNDRY` is set.
2. `ANTHROPIC_AUTH_TOKEN`.
3. `ANTHROPIC_API_KEY`.
4. `apiKeyHelper` script output.
5. `CLAUDE_CODE_OAUTH_TOKEN` (from `claude setup-token`).
6. Anthropic profile and federation credentials.
7. The `/login` subscription login — the default for Pro, Max, Ultra, Team and Enterprise.

So an `ANTHROPIC_AUTH_TOKEN` in your environment beats an `ANTHROPIC_API_KEY` that is also set, and either one outranks the subscription you logged into last month.

## Where to put it: shell export or settings.json

Both work, and they are not equal. When a shell export and a settings-file `env` block set the same variable, **the settings-file value wins**. Run `/status` inside the session to see what actually loaded: an `Anthropic base URL` line, an `Auth token` or `API key` line, and a `Login method` line. If `Login method` names your claude.ai account, no credential variable made it through.

![Claude Code docs: the env block in a settings file](../../../assets/images/blog/claude-code-api-key-env-var-2.png)

*The `env` block works in `~/.claude/settings.json` or a project's `.claude/settings.local.json`. Source: code.claude.com/docs/en/llm-gateway-connect, captured 2026-12-18.*

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.poixe.com",
    "ANTHROPIC_API_KEY": "sk-...",
    "ANTHROPIC_MODEL": "claude-sonnet-5-5"
  }
}
```

Put personal credentials in `~/.claude/settings.json` or the project's `.claude/settings.local.json` — Claude Code adds the local file to your global gitignore when it saves there. Never in a project's `.claude/settings.json`: the docs warn that file is committed and shared with everyone who clones the repository.

## Silent failure 1: your subscription is still paying

If you have an active Claude subscription and `ANTHROPIC_API_KEY` set, the key wins — once you approve it. In interactive mode Claude Code asks **once** whether to use the key or your subscription and remembers the answer; the "Use custom API key" toggle in `/config` only appears while `ANTHROPIC_API_KEY` is set. In non-interactive mode (`claude -p`) the key is always used when present.

Two consequences: to go back to the subscription, `unset ANTHROPIC_API_KEY`; and if the key belongs to a disabled or expired organisation, requests fail even though your subscription is fine. Cloud sessions are the exception — they always use subscription credentials and ignore these variables.

## Silent failure 2: the value you edited is not the value in use

Three ways this happens:

- A shell export in one terminal does nothing for a `claude` already running in another; settings files reload, shell environments do not.
- With `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB=1`, Claude Code strips `ANTHROPIC_API_KEY` from the environments of Bash commands, hooks and stdio MCP servers. The session itself keeps working; scripts inside it silently lose the key.
- A `claude -p` run inside a hook or Bash command never inherits `CLAUDE_CODE_OAUTH_TOKEN`, even with the scrub off. It fails with "Not logged in" unless you set a credential such as `ANTHROPIC_API_KEY` in that hook.

Also note where the variables apply: the CLI, the VS Code extension, the Agent SDK and GitHub Actions read them. Claude Desktop and cloud sessions do not (Desktop only when it runs a third-party inference configuration).

## Silent failure 3: right key, wrong header

`ANTHROPIC_API_KEY` is sent as `X-Api-Key`; `ANTHROPIC_AUTH_TOKEN` as `Authorization: Bearer`. A relay or proxy that only reads one of the two headers answers `401` for a perfectly valid key. Test the credential outside Claude Code first:

```bash
curl -s https://api.poixe.com/v1/messages \
  -H "x-api-key: $ANTHROPIC_API_KEY" \
  -H "anthropic-version: 2023-06-01" \
  -H "content-type: application/json" \
  -d '{"model":"claude-sonnet-5-5","max_tokens":16,
       "messages":[{"role":"user","content":"hi"}]}'
```

Anthropic's docs point out that even an error naming an unknown model proves the URL and credential worked, because authentication happens before model lookup. A `401` means switch variables and retry. (For Poixe, the base URL is `https://api.poixe.com` with no `/v1`; adding it produces `/v1/v1/messages` and a 404.)

## When the key rotates: apiKeyHelper

If your credential is short-lived, `apiKeyHelper` runs a shell command and sends its output as both headers. Claude Code caches the value and re-runs the command after the cache lifetime (five minutes by default, or `CLAUDE_CODE_API_KEY_HELPER_TTL_MS`), after a `401` or `403` from the API, when a cached JWT has expired, and — with `ANTHROPIC_AUTH_TOKEN` unset — on a gateway `401` for certain cloud-provider setups. A helper slower than 10 seconds shows a warning in the prompt bar; a failing script produces "Your apiKeyHelper script is failing" within three attempts. In interactive sessions, a helper defined in project or local settings does not run until you accept the workspace trust prompt.

## One extra variable worth knowing on a relay

`CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY=1` fills the `/model` picker from your gateway's `/v1/models` endpoint. It is off by default because a shared key would otherwise list every model that key can reach; discovered models are still filtered by an `availableModels` allowlist. Poixe's `/v1/models` returned **185 models** on 2026-12-18, billed at 8.0 折 of official list prices with a $5 minimum top-up.

## TL;DR

- `ANTHROPIC_API_KEY` → `X-Api-Key`; `ANTHROPIC_AUTH_TOKEN` → `Authorization: Bearer`; `apiKeyHelper` → both, and rotates.
- Precedence: cloud provider > `AUTH_TOKEN` > `API_KEY` > `apiKeyHelper` > `CLAUDE_CODE_OAUTH_TOKEN` > profile > subscription.
- Settings-file `env` beats a shell export; `/status` tells you which source is active.
- `ANTHROPIC_API_KEY` overrides your subscription once approved; `unset` it to go back.
- A `401` usually means the wrong variable, not a bad key.

## Sources

- Claude Code docs, Connect to an LLM gateway (credential table, settings file, verification): https://code.claude.com/docs/en/llm-gateway-connect
- Claude Code docs, Authentication (precedence, credential management, apiKeyHelper surfaces): https://code.claude.com/docs/en/authentication
- Claude Code docs, Environment variables (`ANTHROPIC_API_KEY`, `ANTHROPIC_AUTH_TOKEN`, `CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY`, scrub): https://code.claude.com/docs/en/env-vars
- Claude Code docs, Settings reference (`apiKeyHelper` caching and failures): https://code.claude.com/docs/en/settings-reference
- Poixe AI docs, Claude Code setup (base URL without `/v1`, `ANTHROPIC_API_KEY`, `ANTHROPIC_MODEL`): https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI model list (185 models on 2026-12-18): https://api.poixe.com/v1/models
