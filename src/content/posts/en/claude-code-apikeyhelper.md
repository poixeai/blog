---
title: "Claude Code apiKeyHelper: how the key helper script works and when to use it instead of ANTHROPIC_API_KEY (December 2026)"
pubDatetime: 2026-12-24T12:25:00Z
modDatetime: 2026-12-24T12:25:00Z
description: "apiKeyHelper is the Claude Code setting that runs your own shell command to fetch the API key. Where it sits in the credential order, how the 5-minute cache and 401 re-runs work, the script rules (one token, under 16,384 chars, exit 0), the relay setup for Poixe AI, and what 'Your apiKeyHelper script is failing' actually means."
tags: [claude-code, api-key, configuration, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-apikeyhelper-cover.png"
---

![Claude Code docs: the apiKeyHelper setting, its settings.json example and the cases where Claude Code re-runs the command](../../../assets/images/blog/claude-code-apikeyhelper-cover.png)

*Claude Code's apiKeyHelper entry in the settings reference, captured 2026-12-24: a shell command whose stdout becomes the credential.*

If your API key is a fixed string you paste once, `ANTHROPIC_API_KEY` is enough. `apiKeyHelper` exists for everything else — a key that rotates, a short-lived token pulled from a vault or SSO command, or a machine where several people run Claude Code and you do not want the key in an environment variable. It is a settings key, not an env var, and its behavior is documented in enough corners of the Claude Code docs that the details are easy to miss.

## What apiKeyHelper does

You give Claude Code a shell command line. It runs that command through the system shell — `/bin/sh` on macOS and Linux, `cmd` on Windows — and sends whatever the command prints to stdout as **both** the `X-Api-Key` header and `Authorization: Bearer <value>`. Sending both is deliberate: it means the same setting works whether your gateway reads `x-api-key` or a bearer token.

The rules from the settings reference:

| Property | Value |
|---|---|
| Scope | Any file (`~/.claude/settings.json`, project, local, managed) |
| Type | String — a shell command line |
| Default | Unset (no helper runs) |
| Output | One printable ASCII token, up to 16,384 characters, exit code 0 |
| Slow-helper warning | Shown in the prompt bar if the command takes over 10 seconds |

## A working setup

The official gateway guide shows the pattern: make a script that prints only the credential, then point `apiKeyHelper` at it.

```bash
#!/bin/bash
# ~/bin/get-gateway-key.sh
vault kv get -field=api_key secret/llm-gateway/claude-code
```

```json
{
  "apiKeyHelper": "~/bin/get-gateway-key.sh"
}
```

On Windows, put a PowerShell invocation in the string: `"powershell -NoProfile -File C:\\scripts\\get-gateway-key.ps1"`. Make the file executable (`chmod +x`) on Unix. No banners, no echo of progress — since Claude Code v2.1.227, anything on stdout besides the key makes the helper fail with `returned output that cannot be used as an API key`.

To change how long the value is cached, set `CLAUDE_CODE_API_KEY_HELPER_TTL_MS` in milliseconds (900000 = 15 minutes; the default is 5 minutes = 300000 ms).

## Where it sits in the credential order

Claude Code picks one credential in a fixed order, and the helper is fourth:

1. Cloud provider credentials (`CLAUDE_CODE_USE_BEDROCK`, `CLAUDE_CODE_USE_VERTEX`, `CLAUDE_CODE_USE_FOUNDRY`)
2. `ANTHROPIC_AUTH_TOKEN`
3. `ANTHROPIC_API_KEY`
4. `apiKeyHelper` script output
5. `CLAUDE_CODE_OAUTH_TOKEN`
6. Anthropic profile and federation credentials
7. The `/login` subscription login

So a helper does nothing while `ANTHROPIC_AUTH_TOKEN` or `ANTHROPIC_API_KEY` is set in the environment or in a settings `env` block. That ordering is also why `/login` never fixes a broken helper: while the setting exists, the helper's output takes precedence over a saved login.

## When Claude Code re-runs the helper

The output is cached, so your script is not called on every request. It runs again when:

- the cache lifetime expires (5 minutes by default, or `CLAUDE_CODE_API_KEY_HELPER_TTL_MS`);
- a request to Anthropic or through an LLM gateway returns `401` or `403`;
- a gateway request returns `401` (not `403`) and one of `CLAUDE_CODE_SKIP_VERTEX_AUTH`, `CLAUDE_CODE_SKIP_ANTHROPIC_AWS_AUTH` or `CLAUDE_CODE_SKIP_MANTLE_AUTH` is set (v2.1.318+);
- the cached output is a JWT that expired after the helper produced it (v2.1.246+).

The last three only apply when the helper's output is the credential in use and `ANTHROPIC_AUTH_TOKEN` is unset. In interactive sessions, a command that comes from project or local settings waits until you accept the workspace trust prompt. Desktop and cloud sessions do not call `apiKeyHelper` at all; they use OAuth, except desktop sessions running a third-party inference configuration.

## Using it with a relay like Poixe AI

Poixe AI's Anthropic-compatible endpoint lives at `https://api.poixe.com` (no `/v1` suffix, same path as Anthropic's Messages API), and its Claude Code page documents `ANTHROPIC_API_KEY` in `~/.bashrc`. If you would rather pull the key from a secret store, a settings file like this works the same way:

```json
{
  "env": { "ANTHROPIC_BASE_URL": "https://api.poixe.com" },
  "apiKeyHelper": "~/bin/poixe-key.sh"
}
```

One nice detail: Poixe accepts `Authorization`, `x-api-key` and `x-goog-api-key`, and returns `400 Conflicting API keys found across multiple auth headers` only when several headers carry **different** values. Since `apiKeyHelper` sends the same value in both headers, it passes — while a setup that sets `ANTHROPIC_AUTH_TOKEN` to one key and injects `x-api-key` with another gets rejected before the request reaches a model.

Poixe bills these models at 8.0 折 (20% off list, cache reads included), $5 minimum top-up, and `/v1/models` returned 188 IDs on 2026-12-24:

| Model | List in / out | Poixe in / out |
|---|---|---|
| Claude Opus 5.6 | $4 / $20 | $3.20 / $16.00 |
| Claude Sonnet 5.6 | $2 / $10 | $1.60 / $8.00 |
| Claude Haiku 5.5 | $0.10 / $0.50 | $0.08 / $0.40 |

## When it fails: "Your apiKeyHelper script is failing"

When the command errors, times out or prints nothing usable, Claude Code has no key — it sends a placeholder credential, the API rejects it with `401`, and after up to three attempts the terminal shows the message. The panel names the reason (exit error or timeout, empty stdout, or extra output), and in non-interactive mode stderr carries the detail prefixed with `apiKeyHelper failed:`. `/status` shows a `Failing` row with the last exit code until a run succeeds.

![Claude Code error reference: the three reasons an apiKeyHelper script fails and the fix steps](../../../assets/images/blog/claude-code-apikeyhelper-2.png)

*Claude Code's error reference for apiKeyHelper failures, captured 2026-12-24.*

The fix path is in the docs: run the configured command in your shell to reproduce it, re-authenticate with the provider if the session expired, then make sure the command prints only the key and exits 0. If your organization sets `forceLoginMethod` or `forceLoginOrgUUID`, helper credentials are refused at startup by design.

## Verdict

Fixed key, one machine: use `ANTHROPIC_API_KEY` (or `ANTHROPIC_AUTH_TOKEN` if your gateway expects a bearer header — Poixe's Claude Code page uses `ANTHROPIC_API_KEY`). Rotating token, vault, shared workstation, or a gateway with short-lived credentials: `apiKeyHelper`. The main thing to remember is that a stray env var outranks it, and the script has to be silent except for the key.

## Sources

- Claude Code Docs, settings reference — apiKeyHelper: https://code.claude.com/docs/en/settings-reference#apikeyhelper
- Claude Code Docs, authentication — credential management, search, precedence: https://code.claude.com/docs/en/authentication
- Claude Code Docs, LLM gateway — rotate credentials with apiKeyHelper: https://code.claude.com/docs/en/llm-gateway-connect#rotate-credentials-with-apikeyhelper
- Claude Code Docs, error reference — Your apiKeyHelper script is failing: https://code.claude.com/docs/en/errors#your-apikeyhelper-script-is-failing
- Claude Code Docs, IAM — credential sources and managed restrictions: https://code.claude.com/docs/en/iam
- Poixe AI Docs, Claude Code setup: https://docs.poixe.com/en/use-cases/code/claude-code
- Poixe AI Docs, conflicting auth headers (400): https://docs.poixe.com/en/api-reference/introduction/errors/common/auth-header-conflict
- Poixe AI pricing (8.0 折, $5 minimum top-up) and `/v1/models` (188 IDs, checked 2026-12-24): https://poixe.com/pricing
