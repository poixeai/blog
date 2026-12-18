---
title: "Claude Code API Error 400, 401, 429 and 529: what each code means and how to fix it (2026)"
pubDatetime: 2026-12-18T15:10:00Z
modDatetime: 2026-12-18T15:10:00Z
description: "Read the number before you change anything: a field guide to Claude Code API errors (400, 401, 403, 429, 500, 529), what the automatic retries already covered, and the two extra failures you only hit behind a relay."
tags: [claude-code, troubleshooting, api-tips]
draft: false
ogImage: "../../../assets/images/blog/claude-code-api-error-cover.png"
---

![Claude Code official error reference page](../../../assets/images/blog/claude-code-api-error-cover.png)

*Claude Code's official Error reference page (code.claude.com/docs/en/errors), captured 2026-12-18.*

`API Error:` in Claude Code is not one bug. It is five or six different failures that share a prefix, and the only thing that tells them apart is the status number that follows. Change the wrong thing and a five-minute fix turns into an afternoon of `unset` and re-login.

Here is how to read the number first, what Claude Code has already retried for you, and what changes when `ANTHROPIC_BASE_URL` points at a relay instead of Anthropic.

## Step zero: run `/status`

Before touching a config file, run `/status` inside Claude Code. It shows which credential is actually in use.

The trap is precedence: an exported `ANTHROPIC_API_KEY` (from a shell profile, a project `.env`, direnv, or an IDE terminal) overrides a working subscription login. So a `401` or `Credit balance is too low` on a paid plan is often not your plan — it is a forgotten key from another project. `env | grep ANTHROPIC` in the same shell confirms it.

If `ANTHROPIC_BASE_URL` points at a gateway or relay, remember one rule from the official docs: the text after `401` or `429` is the gateway's message, not Anthropic's, and `/login` doesn't change it. You have to fix the credential the gateway expects.

## The map: number first, fix second

| Code | Typical message | What it really means | Fix |
|---|---|---|---|
| 400 | `invalid_request_error` | The request shape is wrong — beta fields the endpoint doesn't know, a model your CLI version is too old for, or corrupted tool/thinking history | Update Claude Code, `/rewind`, disable experimental betas |
| 401 | `Invalid API key` / `Invalid authentication credentials` | Key rejected, revoked, or gateway credential missing | Check `/status`, rotate key, fix the relay's expected header |
| 403 | `Request blocked before it reached Anthropic's API` | Region or proxy block | Check proxy settings / supported countries |
| 429 | `Request rejected (429)` / `Server is temporarily limiting requests` | Rate limit, short throttle, or spend cap — three different things | Check `/status`, reduce parallel subagents, switch model |
| 500 / 529 | `Internal server error` / `Repeated 529 Overloaded errors` | Provider-side failure or capacity, not your prompt | Wait, check status page |
| HTML page | `API Error: 502 Bad Gateway` or a raw HTML body | A proxy, CDN or relay answered instead of the API | Raise or bypass the timeout, check the gateway |

## 400: usually a version or a gateway header problem

Two variants account for most 400s in 2026.

`context_management: Extra inputs are not permitted` (or the same complaint about `defer_loading`): Claude Code sends beta-only fields together with an `anthropic-beta` header. When a gateway forwards the body but drops the header, the API sees fields it doesn't recognize. Update to v2.1.304 or later, which retries without the field; as a fallback, set `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1`. If the field named is `defer_loading`, set `ENABLE_TOOL_SEARCH=false`.

`400 due to tool use concurrency issues`, `orphaned tool_result`, `duplicate tool_use ID`: the `tool_use`, `tool_result` and `thinking` blocks in the conversation history no longer line up. That is a local session problem, not an API problem — run `/rewind` (or press Esc twice) to step back before the corrupted turn. If you are on Opus 4.7/4.8 and running an older build, `claude update` first.

## 401: which credential is failing?

- `Invalid API key · Fix external API key` — the key in `ANTHROPIC_API_KEY` (or `apiKeyHelper`) was rejected or never sent. Confirm it is not revoked, check for typos, and check for a line break or non-ASCII character in the value.
- `401 Invalid authentication credentials` — the format is fine but the account or organization behind it was revoked or disabled. `/status` tells you whether that is your login or an API key.
- Behind a relay: `/login` is irrelevant. If every request still returns `401` once the gateway has the key it expects, check that the gateway and its upstream accept tool search fields (`defer_loading` and `tool_reference` blocks are sent by default with the beta header; before v2.1.304 tool search was off behind a gateway unless `ENABLE_TOOL_SEARCH` was set).

## 429: three messages that look alike

Claude Code distinguishes them by the wording — don't treat them the same.

1. `Request rejected (429)` — your key or gateway is throttling. On a subscription, check `/status` first (a stray key can route you through a low-tier key), then run fewer parallel subagents or switch to a smaller model with `/model`.
2. `Server is temporarily limiting requests (not your usage limit)` — a short-lived throttle. Since v2.1.199 it is retried automatically with backoff before you ever see the message.
3. `You've hit your monthly spend limit` or `Credit balance is too low` — not a throttle at all. The first is a plan/usage-credit cap; the second means a Console organization ran out of prepaid credit, or that a Console key is overriding your subscription.

## 500 and 529: the retries already happened

Claude Code retries transient failures up to 10 times with exponential backoff before printing anything. That covers 5xx, overloaded responses, request timeouts and dropped connections that arrive before any text streams, plus temporary 429 throttles. `CLAUDE_CODE_MAX_RETRIES` sets the budget (default 10, capped at 15).

So when you finally see `Repeated 529 Overloaded errors`, ten attempts are already spent: the API is at capacity across all users. A 529 is not your quota and doesn't count against it. Wait a minute, and check status.claude.com (or the gateway host named in the message). Since v2.1.281 an HTML error page from a proxy shows as `API Error: 502 Bad Gateway` with the page title, instead of a wall of markup.

## Behind a Poixe relay: two failures unique to this setup

If you route Claude Code through Poixe (`ANTHROPIC_BASE_URL=https://api.poixe.com` — no `/v1`, the Anthropic Messages protocol is mounted at the root), two extra errors show up in practice:

- **`400 Conflicting API keys found across multiple auth headers`** — you sent `Authorization: Bearer`, `x-api-key` and/or `x-goog-api-key` with different values. Poixe accepts any one, or several with identical values; different values return 400 before the request is forwarded. Remove the duplicate header the SDK or middleware injected.
- **An HTML page instead of JSON** — the main endpoint passes through Cloudflare and has a 120-second hard timeout. Long outputs, slow tool chains or long streams hit it and the client receives an HTML page, not an error object. Two ways out: switch to a secondary direct endpoint such as `https://api-eu-central-1-dc8.poixe.com` (no CDN, ~600-second ceiling), or use the Recoveries API to fetch the response that finished upstream. Formatted non-200 responses carry `Poixe-Error-Source` and `Poixe-Request-Id` headers — log the request ID before contacting support. Poixe charges list price at 0.8× (official price 20% off) with a $5 minimum top-up.

## The five-minute checklist

1. Run `/status`; confirm the credential is the one you expect.
2. Read the first word after `API Error:` — that number selects the fix.
3. For 400 with beta fields: update Claude Code, or set `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1`.
4. For 401/429 behind a relay: fix the gateway credential/rate, not your subscription.
5. For 5xx after retries: wait, check the status page named in the message.

## Sources

- Claude Code Docs, [Error reference](https://code.claude.com/docs/en/errors) (read 2026-12-18)
- Claude Platform Docs, [API errors](https://platform.claude.com/docs/en/api/errors) (read 2026-12-18)
- Poixe AI Docs, [Error types overview](https://docs.poixe.com/en/api-reference/introduction/errors/overview), [Conflicting API keys](https://docs.poixe.com/en/api-reference/introduction/errors/common/auth-header-conflict), [Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url) (read 2026-12-18)
- Related on this blog: [Poixe API errors decoded](/blog/posts/en/poixe-api-errors-timeout-troubleshooting/), [Claude Code API key env vars](/blog/posts/en/claude-code-api-key-env-var/), [Recoveries API](/blog/posts/en/recoveries-api-recover-timed-out-response/)
