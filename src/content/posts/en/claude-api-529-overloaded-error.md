---
title: "Claude API 529 overloaded_error: what it means, how many times Claude Code already retried, and the env vars that change it (2026)"
pubDatetime: 2026-12-25T02:20:00Z
modDatetime: 2026-12-25T02:20:00Z
description: "A 529 overloaded_error means the Claude API is out of capacity across all users — it is not your rate limit and does not count against your quota. What the response looks like, how Claude Code's 10 automatic retries and five retry env vars work, when to switch models or set a fallback chain, and what a relay returns instead."
tags: [claude-api, claude-code, api-errors, troubleshooting]
draft: false
ogImage: "../../../assets/images/blog/claude-api-529-overloaded-error-cover.png"
---

![Claude Code docs: API Error: Repeated 529 Overloaded errors — what to do](../../../assets/images/blog/claude-api-529-overloaded-error-cover.png)

*Claude Code's error reference (checked 25 December 2026): a 529 is capacity, not your quota — and the client has already retried before you see this screen.*

You are mid-task, the spinner dies, and the terminal prints `API Error: Repeated 529 Overloaded errors`. The first instinct is to swap the key or blame the relay. Don't: a 529 is the Claude API saying it is out of capacity for that model, across every customer, and the word "Repeated" means Claude Code has already burned through its retry budget getting there.

## What 529 overloaded_error actually means

Anthropic's API error reference defines 529 as `overloaded_error`: "The API is temporarily overloaded." The body keeps the same shape as every other Claude API error:

```json
{"type":"error","error":{"type":"overloaded_error","message":"Overloaded"}}
```

The docs add two details people miss. First, a 529 "can occur when the API experiences high traffic across all users" — your key, prompt and plan are not the problem. Second, a 529 can also mean the API cannot compile your JSON output schema *right now*, in which case you retry later rather than rewriting the schema.

## 529 vs 429 vs 503 vs 500: read the number first

| Status | `error.type` | Whose problem | What to do |
|---|---|---|---|
| `529` | `overloaded_error` | Anthropic capacity, all customers | Back off and retry, then switch model |
| `503` | `overloaded_error` | A 503 with overloaded body counts as 5xx, not 529 | Retry; follow `x-should-retry` |
| `429` | `rate_limit_error` | Your organization's RPM/TPM or spend cap | Wait `retry-after`; a spend-cap 429 never clears by retrying |
| `500` | `api_error` | Internal failure | Retry, report with the request ID |
| `504` | `timeout_error` | Long request | Stream it or use the Batches API |

Claude Code's docs are explicit: "A 529 is not your usage limit and doesn't count against your quota." Switching to a cheaper model to "save quota" after a 529 solves nothing.

## Claude Code retried ten times before showing you the error

Claude Code retries transient failures up to **10 times** with exponential backoff before printing an error. While it tries, the spinner shows `retrying in Ns · attempt x/y`. Since v2.1.198, the line under the countdown names where to check service health: `status.claude.com` on the Anthropic API, or the gateway host named in the message when you point `ANTHROPIC_BASE_URL` elsewhere.

Two more details matter when you read logs. A server error, overloaded response or timeout that arrives **after** Claude has finished thinking but before any text or tool call gets retried twice; before v2.1.284 that case ended the turn. An overloaded error mid-stream shows up as `API Error: Server error mid-response. The response above may be incomplete.` (v2.1.199+) instead of throwing away what already streamed.

## The five env vars that change 529 behaviour

| Variable | Default | What it does |
|---|---|---|
| `CLAUDE_CODE_MAX_RETRIES` | `10` (capped at 15) | Total retry attempts. Lower it in scripts to fail fast; with the watchdog set on v2.1.199+, the cap stops applying |
| `CLAUDE_CODE_RETRY_WATCHDOG` | unset | Set to `1` for unattended runs: keeps retrying 429 and 529 capacity errors past the retry cap |
| `CLAUDE_CODE_RETRY_WATCHDOG_MAX_WAIT_MS` | unset (no limit) | Caps how long one request waits out capacity errors under the watchdog (v2.1.295+) |
| `CLAUDE_CODE_OVERLOADED_RETRY_BASE_DELAY_MS` | `500` | First backoff delay for 529s; raise up to 32000 to spread retries (v2.1.292+). Ignored under the watchdog or in fast mode |
| `CLAUDE_CODE_OVERLOADED_RETRY_MAX_DELAY_MS` | `32000` | Ceiling on that backoff; raise up to 300000, values above 64000 need v2.1.323+ (v2.1.296+) |

A realistic setup for a long unattended job:

```bash
export CLAUDE_CODE_RETRY_WATCHDOG=1
export CLAUDE_CODE_RETRY_WATCHDOG_MAX_WAIT_MS=600000
```

The watchdog is not blind. It still stops on a spend-limit 429, an out-of-credits 429, and any 429/529 carrying `x-should-retry: false` (v2.1.311+) — those are decisions, not congestion.

## The fastest fix: switch model or set a fallback chain

Capacity is tracked per model, so `/model` to a different Claude model is quicker than waiting. You can automate it: `claude --fallback-model sonnet,haiku`, or in settings:

```json
{ "fallbackModel": ["claude-sonnet-5", "claude-haiku-5-5"] }
```

Chains hold at most three entries after de-duplication, apply for the current turn only, and do not trigger on rate-limit or transport errors. Claude Code does not show the chain in `/status`; the switch notice is your first sign it exists.

## Behind a relay: what you get instead of a 529

A relay decides what to pass through. On Poixe (Anthropic protocol at `https://api.poixe.com`, no `/v1` suffix; list price ×0.8, $5 minimum top-up), a model with no free channel returns its own **503** rather than an Anthropic 529:

```json
{"error":{"message":"This model is currently under heavy load. Please switch to another model or try again later.","type":"model_overloaded","source":"system"}}
```

When the 529 does come from upstream, the body keeps the upstream shape and the response carries `Poixe-Error-Source: upstream` plus `Poixe-Request-Id`. Poixe's docs suggest four moves: retry with backoff, switch model, drop the pinned vendor and use the `default` route so the system can pick a less busy channel, or try another protocol — capacity is not evenly spread across OpenAI-compatible, Responses and Anthropic Messages. Capacity per model is also visible at `poixe.com/model`.

## If you write your own retry loop

SDKs retry twice by default (three attempts), honour `retry-after`, follow `x-should-retry`, and otherwise back off exponentially from 0.5 to 8 seconds.

![Anthropic's API error reference, Retries section](../../../assets/images/blog/claude-api-529-overloaded-error-2.png)

*The official retry contract, from Anthropic's Claude API errors page (checked 25 December 2026).*

If you call the API by hand, do the same: retry 408, 409, 429 and 5xx, treat a spend-cap 429 with no `retry-after` as terminal, and log `request_id` — it is the only thing support can look up.

```python
for attempt in range(5):
    r = post(...)
    if r.status_code not in (408, 429, 500, 502, 503, 504, 529):
        break
    if r.headers.get("x-should-retry") == "false":
        break
    wait = int(r.headers.get("retry-after", 0)) or min(2 ** attempt, 30)
    time.sleep(wait + random.random())
```

The one-line summary: a 529 is nobody's fault in your config, ten retries already happened, and the useful lever is a different model or a fallback chain — not a new key.

## Sources

- [Claude API errors — status codes, 529, retries](https://platform.claude.com/docs/en/api/errors) — Anthropic, checked 2026-12-25
- [Claude Code error reference — Repeated 529 Overloaded errors, retries, env vars](https://code.claude.com/docs/en/errors) and [LLM gateway protocol headers](https://code.claude.com/docs/en/llm-gateway-protocol) — checked 2026-12-25
- [Claude Code model configuration — fallback model chains](https://code.claude.com/docs/en/model-config) — checked 2026-12-25
- [Poixe Docs — Model Overloaded (503 model_overloaded)](https://docs.poixe.com/en/api-reference/introduction/errors/common/model-overloaded), [Upstream errors](https://docs.poixe.com/en/api-reference/introduction/errors/upstream), [Rate limits](https://docs.poixe.com/en/docs/models-pricing/rate-limits) — checked 2026-12-25
- [Poixe pricing](https://poixe.com/pricing) — official list price ×0.8, $5 minimum top-up
