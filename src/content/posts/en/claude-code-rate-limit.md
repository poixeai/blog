---
title: "Claude Code rate limit reached: session limits, weekly limits, 429s and the API-key route (2026)"
pubDatetime: 2026-12-19T01:10:00Z
modDatetime: 2026-12-19T01:10:00Z
description: "Claude Code raises two different limits: a rolling 5-hour session and weekly allowance on a claude.ai plan, and HTTP 429 throttling from an API provider. The exact messages, how to check usage with /usage or a status line, retry settings, and when an API key on a relay skips the wait."
tags: [claude-code, rate-limit, api-tips, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-rate-limit-cover.png"
---

![Claude Code docs, Error reference: the four usage-limit messages](../../../assets/images/blog/claude-code-rate-limit-cover.png)

*Claude Code docs, Error reference (captured 2026-12-19): the four messages a subscription allowance produces, each with its reset time.*

Search "Claude Code rate limit" and half the answers assume you mean a claude.ai plan quota; the other half assume you mean an HTTP 429 from the API. They are different systems with different fixes. One resets on a clock. The other resets when the provider or gateway stops throttling you. Here is how to tell them apart from the error text, where to check what is left, and the settings that change the wait.

## Two limits that get the same name

| | claude.ai plan allowance | API / gateway rate limit |
|---|---|---|
| What runs out | Rolling usage allowance: a 5-hour session window and a weekly window | Requests per minute, input/output tokens per minute, or a spend cap |
| Typical message | `You've hit your session limit · resets 3:45pm` | `API Error: Request rejected (429)` |
| Shared across models? | Session and weekly limits: yes. Opus and Sonnet limits: only that model family | Depends on the provider, key or gateway |
| How it clears | At the reset time shown; `/usage` lists the windows | `retry-after` header, a higher tier, or less concurrency |
| Escape hatch | `/usage-credits`, or `/model` to a model outside a limited family | Another provider or a metered API key |

## Reading the plan-limit messages

Claude Code's error reference lists four forms for a claude.ai subscription:

```text
You've hit your session limit · resets 3:45pm
You've hit your weekly limit · resets Mon 12:00am
You've hit your Opus limit · resets 3:45pm
You've hit your Sonnet limit · resets 3:45pm
```

The docs are precise about scope: the **session** (rolling 5-hour) and **weekly** allowances are shared across all models, so switching from Opus to Sonnet does not restore access. The **Opus** and **Sonnet** limits apply only to requests to that model family — running `/model` and picking a model outside the family keeps you working. Expect the next request to be slow, though: each model has its own prompt cache, so the conversation is re-read without cache hits.

Usage counts against the session and weekly allowances at the same time. A heavy burst, such as a large workflow fan-out, can drain the weekly allowance before the session window resets. On Pro, Max and Ultra, `/usage-credits` buys additional usage; on Team and Enterprise it sends a request to your admin. `/usage` shows your plan windows and when each resets.

Two newer conveniences soften the wait. First, a wrap-up allowance: if the 5-hour limit lands mid-task, Claude can finish reaching a stopping point, and that work counts toward your weekly limit (`Usage limit reached · wrapping up`). Second, in an interactive claude.ai session Claude Code waits in the open session and continues automatically after the reset (on by default since v2.1.234). After three automatic continuations it stops and points you at `/rate-limit-options`. None of this applies to API keys or usage-based billing — those are metered per request.

## Check usage before you hit the wall

Claude Code warns at 85% of a window (`You've used 85% of your session limit · resets 3:45pm`). For a permanent readout, run `/usage` — or put the numbers in your status line. The status-line JSON includes a `rate_limits` object with `five_hour` and `seven_day` windows; each carries `used_percentage` (0–100) and `resets_at` (Unix epoch seconds). The docs are explicit that this object is only present for claude.ai Pro, Max and Ultra subscribers, or behind a Claude apps gateway with spend limits, and only after the first API response. The Desktop app shows the same information as a usage ring.

## When the error is a 429, not your quota

![Claude Code docs, Request rejected (429) and what to do](../../../assets/images/blog/claude-code-rate-limit-2.png)

*Claude Code docs, Error reference (captured 2026-12-19): the 429 section. With a custom base URL, the trailing sentence names your gateway host.*

The 429 message reads:

```text
API Error: Request rejected (429) · this may be a temporary capacity issue. If it persists, check https://status.claude.com.
```

The trailing sentence changes with the provider. Bedrock, Google Cloud's Agent Platform and Microsoft Foundry name their own status pages; a custom `ANTHROPIC_BASE_URL` names the gateway host. If a proxy or gateway returns its own HTML 429 page, Claude Code shows that page's title after the `·` (for example `Too Many Requests`); before v2.1.281 it printed the whole HTML markup.

Two lookalikes are not your plan quota at all:

- `Server is temporarily limiting requests (not your usage limit)` is a short-lived server throttle, told apart from a real limit by the absence of the plan's quota headers. Since v2.1.199 Claude Code retries it automatically with backoff.
- A **529 overloaded** error is capacity, not a limit, and does not count against your quota.

For a real 429, the docs suggest four moves: run `/status` and confirm the active credential (a stray `ANTHROPIC_API_KEY` in your shell can route requests through a low-tier key instead of your subscription); check the provider console for the current limits and ask for a higher tier; on Anthropic API keys, read the rate-limit reference — limits are defined by usage tier (Start, Build and Scale carry monthly spend caps of $500, $1,000 and $200,000), measured in RPM, ITPM and OTPM, and enforced with a token bucket, so short bursts can trip a limit early; and cut concurrency, for example fewer parallel subagents or a smaller model via `/model`. One useful detail for long sessions: cache reads do not count toward ITPM — only uncached input and cache writes do — so prompt caching raises effective throughput.

## Retries and the settings that change them

Claude Code retries transient failures up to **10 times** with exponential backoff before showing an error. The knobs in the docs:

| Setting | Default | What it does |
|---|---|---|
| `CLAUDE_CODE_MAX_RETRIES` | 10 (cap 15) | Retry attempts; lower it in scripts to fail fast |
| `CLAUDE_CODE_RETRY_WATCHDOG` | unset | `1` keeps retrying 429/529 past the retry cap in unattended sessions |
| `CLAUDE_CODE_RETRY_WATCHDOG_MAX_USAGE_LIMIT_WAIT_MS` | no cap | Longest one request waits for a plan limit to reset |
| `CLAUDE_CODE_RETRY_WATCHDOG_USAGE_LIMIT_RECHECK_MS` | unset | How often it checks whether the limit already lifted (60000–10800000) |
| `API_TIMEOUT_MS` | 600000 | Time allowed for response headers before the attempt times out |

The watchdog stops on a spend-limit 429, exhausted usage credits, or any 429/529 carrying `x-should-retry: false`. That last header is how a gateway's spend cap differs from a throttle: behind a Claude apps gateway, `spend limit reached · resets Dec 1` is shown immediately without retrying, because retrying will not help until the cap resets.

## The API-key route through a relay

An API key removes the plan windows entirely: no 5-hour session, no weekly limit, no Opus/Sonnet family quota — every request is priced per token, and the "wait for reset then continue" feature is not offered. Through an Anthropic-Messages-compatible relay such as Poixe AI, the setup is three environment variables (the base URL has no `/v1`):

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-5
```

Prices are the vendor's official USD list price with a platform discount of **8.0 折** (20% off), rounded from the 2026-12-19 price snapshot:

| Model ID | Official in / out per 1M | Billed at 8.0 折 |
|---|---|---|
| claude-haiku-5-5 | $0.10 / $0.50 | $0.08 / $0.40 |
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 |
| claude-opus-5-5 | $4.00 / $20.00 | $3.20 / $16.00 |
| claude-fable-5-2 | $8.00 / $40.00 | $6.40 / $32.00 |

The platform listed 185 models on 2026-12-19, about 106 of them free to call, with a $5 minimum top-up. What replaces the session limit is a different set of limits: the gateway can still throttle or cap you (a gateway spend-cap 429 arrives with `x-should-retry: false`), and Poixe's docs note a CDN 120-second forced timeout that can return an HTML page instead of JSON. Run `/status` to confirm which credential is active, and treat a 429 from the relay the same way as any provider 429 — fewer parallel subagents first.

## The short version

1. `You've hit your ... limit` with a reset time is a plan allowance. Check `/usage`; if it is the Opus or Sonnet limit, switch family with `/model`; if you cannot wait, `/usage-credits` or an API key.
2. `Request rejected (429)` is a throttle. Check `/status`, reduce concurrency, check the provider console and tier.
3. `529` and `Server is temporarily limiting requests` are capacity, not quota — they clear on their own.
4. An API key on a relay has no 5-hour window; you trade the wait for a per-token bill and whatever limits the gateway sets.

## Sources

- Claude Code docs, Error reference: usage limits, 429 and retries — https://code.claude.com/docs/en/errors#youve-hit-your-session-limit
- Claude Code docs, Customize your status line: rate limit usage — https://code.claude.com/docs/en/statusline#rate-limit-usage
- Claude Code docs, Interactive mode: wait for a usage limit to reset — https://code.claude.com/docs/en/interactive-mode#wait-for-a-usage-limit-to-reset
- Claude Code docs, Fast mode: handle rate limits — https://code.claude.com/docs/en/fast-mode#handle-rate-limits
- Claude API docs, Rate limits — https://platform.claude.com/docs/en/api/rate-limits
- Poixe AI docs, Claude Code setup — https://docs.poixe.com/en/use-cases/code/claude-code
- Poixe AI docs, Error handling (120-second CDN timeout) — https://docs.poixe.com/en/api-reference/introduction/errors/overview
- Poixe AI pricing (discount and model list, checked 2026-12-19) — https://poixe.com/pricing
