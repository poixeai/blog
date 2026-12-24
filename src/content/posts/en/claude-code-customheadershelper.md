---
title: "Claude Code customHeadersHelper: sending a short-lived gateway token in an extra header (December 2026)"
pubDatetime: 2026-12-24T13:20:00Z
modDatetime: 2026-12-24T13:20:00Z
description: "customHeadersHelper is the Claude Code setting that runs your own command and adds its JSON output as HTTP headers to model requests — for gateways that want a tenant ID or a short-lived token. How the 5-minute cache works, when it re-runs, the five header names that make the command fail, and how it differs from ANTHROPIC_CUSTOM_HEADERS and apiKeyHelper."
tags: [claude-code, configuration, api-gateway, headers]
draft: false
ogImage: "../../../assets/images/blog/claude-code-customheadershelper-cover.png"
---

![Claude Code docs: the customHeadersHelper setting, its settings.json example, and the rerun and failure rules](../../../assets/images/blog/claude-code-customheadershelper-cover.png)

*Claude Code's `customHeadersHelper` entry in the settings reference, captured 2026-12-24: a command whose stdout becomes a JSON object of HTTP headers.*

Most gateways only want a base URL and a token, and `ANTHROPIC_BASE_URL` plus `ANTHROPIC_API_KEY` is the whole setup. The next tier of gateways — corporate proxies with tenant routing, an STS that hands out 15-minute tokens — wants something extra in the request headers that cannot be a fixed string. That is what `customHeadersHelper` is for: a settings key you point at a command, and whatever JSON object that command prints becomes headers on your model requests.

It arrived in Claude Code v2.1.341 (released December 10, 2026), and the docs spell out more edge cases than the release note suggests.

## What customHeadersHelper does

| Property | Value |
|---|---|
| Scope | User (`~/.claude/settings.json`) or managed settings only |
| Type | String — an absolute executable path or a shell command line |
| Output | A JSON object of string values, e.g. `{"X-Workspace-Token": "abc123"}` |
| Default | Unset |
| Minimum version | v2.1.341 |

The command's stdout is parsed as JSON and each key/value pair becomes an HTTP header. Bad JSON, non-string values, a nonzero exit code, or a run longer than 30 seconds all count as failures.

## A working setup

```bash
#!/bin/sh
# ~/bin/gateway-headers.sh — prints a JSON object of headers on stdout
set -eu
token=$(curl -sf --max-time 10 \
  -d grant_type=client_credentials \
  -d client_id=claude-code \
  --data-urlencode "client_secret=${GATEWAY_CLIENT_SECRET}" \
  https://sts.internal.example.com/oauth2/token | jq -r '.access_token')
[ -n "$token" ] && [ "$token" != "null" ] || { echo "no token" >&2; exit 1; }
jq -cn --arg t "$token" '{ "X-Gateway-Token": $t }'
```

```json
{
  "customHeadersHelper": "/usr/local/bin/gateway-headers.sh"
}
```

Keep the credential out of the settings file — the script is where rotation lives, and the settings file only carries its path.

![Claude Code gateway guide: the Send additional headers section with ANTHROPIC_CUSTOM_HEADERS examples](../../../assets/images/blog/claude-code-customheadershelper-2.png)

*The gateway guide's "Send additional headers" section, captured 2026-12-24: static header pairs go in `ANTHROPIC_CUSTOM_HEADERS`, a short-lived token goes in `customHeadersHelper`.*

## ANTHROPIC_CUSTOM_HEADERS vs apiKeyHelper vs customHeadersHelper

Three mechanisms add headers, and they are not interchangeable:

| | `ANTHROPIC_CUSTOM_HEADERS` | `apiKeyHelper` | `customHeadersHelper` |
|---|---|---|---|
| Value | Static `Name: Value` lines | Command output | Command output |
| Output format | Header lines | The credential, nothing else | JSON object of strings |
| Headers it sets | Any | `Authorization` and `X-Api-Key` | Anything except the blocked names below |
| Refreshes | Never | On TTL, 401/403, expired token | 5-minute TTL, JWT about to expire, 401/403 |
| Settings scope | Env or any settings file | Any settings file | User or managed only |
| Minimum version | v2.1.227 | Earlier | v2.1.341 |

The official gateway guide states the split plainly: a credential in `Authorization` or `x-api-key` belongs in `apiKeyHelper`; a short-lived token in an extra header belongs in `customHeadersHelper`. If you are only rotating the key itself, see our [apiKeyHelper walkthrough](/blog/posts/en/claude-code-apikeyhelper/) instead.

## Which requests carry the headers

- Every model request, including requests that do not go to your gateway.
- If you set the key in a managed settings file or MDM policy, they also go on Claude apps gateway requests such as sign-in.
- They are **not** added to MCP, WebFetch, plugin marketplace or telemetry traffic.
- Requests that carry the headers **do not follow redirects**.
- Sessions whose provider comes from Claude Desktop's configuration or the Enterprise Admin Console ignore the key entirely.

That last point is the one that wastes an afternoon: if your team signs in through Desktop or the Admin Console, the helper never runs, and nothing in the UI says why.

## When the command re-runs

Headers are cached. Claude Code runs the command again:

1. when the headers are older than five minutes, or longer than `CLAUDE_CODE_CUSTOM_HEADERS_HELPER_TTL_MS` (milliseconds, default `300000`);
2. when a JWT in the headers expires within 30 seconds — provided it still had more than 30 seconds left when the command printed it;
3. when a request fails with `401` or `403`. If the new headers differ, Claude Code resends the request once.

## When the command fails — and what happens next

The command fails if it exits nonzero, takes more than 30 seconds, or tries to set `Authorization`, `Host`, `x-api-key`, `If-*` or `anthropic-*`.

What reaches the model depends on why the command ran:

| Why it ran | Previous headers |
|---|---|
| Rerun after five minutes (or your TTL) | Requests keep using the previous headers |
| First run, or rerun for an expiring JWT / 401 / 403 | Requests go out **without** the helper's headers, and `/status` shows the error |

So a broken helper during a routine refresh is survivable; a broken helper on the first run or after a 401 is not — you get unauthenticated-looking requests and a red mark in `/status` rather than a clear failure.

## Managed settings precedence

If a managed settings file or MDM policy sets `ANTHROPIC_CUSTOM_HEADERS`, Claude Code ignores `customHeadersHelper` outside managed settings. `customHeadersHelper` is also on the "read from the highest-priority source only" list with `apiKeyHelper` and the other helper keys — a lower-priority file's helper is ignored rather than merged. One exception: a command set in the same managed settings file as `forceLoginGatewayUrl` takes precedence over server-managed settings.

## If you are pointing Claude Code at Poixe AI

You do not need any of this. Poixe AI's Anthropic-compatible endpoint takes a base URL and a token and charges list price at 8.0 折 with a $5 minimum top-up:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
```

`customHeadersHelper` only earns its keep when a gateway explicitly asks for a tenant, routing or short-lived token header — and then the docs above are what will break first.

## Sources

- Claude Code Docs, All settings — `customHeadersHelper`: https://code.claude.com/docs/en/settings-reference#customheadershelper
- Claude Code Docs, Connect Claude Code to an LLM gateway — Send additional headers: https://code.claude.com/docs/en/llm-gateway-connect#send-additional-headers
- Claude Code Docs, Environment variables — `ANTHROPIC_CUSTOM_HEADERS`, `CLAUDE_CODE_CUSTOM_HEADERS_HELPER_TTL_MS`: https://code.claude.com/docs/en/env-vars
- Claude Code changelog v2.1.341 (December 10, 2026): https://github.com/anthropics/claude-code/releases/tag/v2.1.341
- Poixe AI, Claude Code setup: https://docs.poixe.com/en/use-cases/code/claude-code
- Poixe AI pricing (8.0 折, $5 minimum top-up): https://poixe.com/pricing
