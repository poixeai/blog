---
title: "Claude Code: \"Connection lost mid-response. The response above may be incomplete\" — what it means and how to fix it (December 2026)"
pubDatetime: 2026-12-30T02:00:00Z
modDatetime: 2026-12-30T02:00:00Z
description: "That API Error does not mean your prompt failed: Claude Code keeps the text and tool calls it already received and tells you the rest may be missing. The six mid-response variants, the timeouts that fire behind an API relay, and the two things to do before you retype anything."
tags: [claude-code, api-errors, troubleshooting, api-relay]
draft: false
ogImage: "../../../assets/images/blog/claude-code-connection-lost-mid-response-cover.png"
---

![Claude Code error reference, section "The response above may be incomplete"](../../../assets/images/blog/claude-code-connection-lost-mid-response-cover.png)

*Claude Code's official error reference, section "The response above may be incomplete", captured 2026-12-30.*

When a streaming connection dies after Claude has already written half an answer, Claude Code does not throw the turn away. It keeps every text block and tool call it received, appends one line, and waits for you:

```text
API Error: Connection lost mid-response. The response above may be incomplete.
```

That line is a status report, not an instruction to start over. Re-sending the whole request could run the same tool calls twice, so the CLI deliberately does not replay it for you.

## The six "mid-response" variants

Same notice, different cause. The word after `API Error:` tells you which one you got.

| Variant | What happened | What to do |
|---|---|---|
| `Server error mid-response` | Overloaded or 5xx response mid-stream (needs v2.1.199+) | `continue`; repeat visits mean check the provider's status page |
| `Connection lost mid-response` | The connection dropped — **also when a proxy or gateway ends the response body cleanly before the response has finished** | `continue`; if it repeats, inspect the proxy or relay |
| `Your computer went to sleep mid-response` | The laptop slept during streaming | `continue` |
| `The response stopped arriving` | Connection stayed open but stopped delivering data; the streaming idle watchdog aborted it | `continue`; check idle settings below |
| `Part of the response never arrived` | A stream event was dropped, so later events referenced content that never came | `continue` (before v2.1.281 this ended with `Content block not found`) |
| `The response stream was malformed` | An event arrived for a finished block, or the event was damaged | `continue` (before v2.1.284 this surfaced the parser's raw `JSON Parse error`) |

## Step 1: type `continue`

In an interactive session, reply `continue`. Claude Code includes the partial output in the next request, so the model picks up from the last completed block — no need to paste the prompt again.

In headless mode the behaviour is slightly different:

- **`-p` with default text output:** Claude Code prints the last text block it still holds, then the notice. With `--output-format json` or `stream-json`, the notice lands in the `result` field.
- **Continuing a `-p` run:** once the connection is stable, resume the session and send `continue`, the same way as any other headless continuation.
- **Automatic continuations:** since v2.1.246, a cut-off response in a non-interactive session that has text but no tool calls is continued for you, up to three times, before the notice shows. Subagents got the same handling in v2.1.257.

## Why Claude Code does not retry it for you

Automatic retries (up to 10 attempts with exponential backoff) only cover failures that arrive **before** any response has streamed — plus two narrow cases after thinking finishes but before any text or tool call starts. Once a text block or a tool call exists, replaying the request is unsafe, so the CLI stops, saves what it has, and lets you decide.

## Which timeout you hit behind a relay

Behind an API relay (`ANTHROPIC_BASE_URL`), "Connection lost mid-response" is usually a timeout budget expiring. These are the timers from Claude Code's own docs:

| Timer | Default | What it measures | Where it applies |
|---|---|---|---|
| `API_TIMEOUT_MS` | 600000 (10 min) | Time for each attempt to receive response headers. Does not cap streaming after headers. `0` removes the limit (v2.1.305+) | All connections |
| First-byte deadline | 180 s direct, 300 s on custom `ANTHROPIC_BASE_URL` | No response headers at all | Streaming requests; variable is `CLAUDE_STREAM_FIRST_BYTE_TIMEOUT_MS` (10 s–30 min) |
| Event-level watchdog | 300 s | No response events parse. Keep-alive bytes reset it for a limited time | Every provider |
| Byte-level watchdog | 300 s on a custom `ANTHROPIC_BASE_URL` | No bytes at all on the wire, including SSE pings | Direct API and gateways |
| Body idle timeout | 5 min | No bytes, counting the wait for headers | Providers other than the direct Anthropic API — i.e. relays |

The knobs that matter when a relay pauses a long time between chunks: `CLAUDE_STREAM_IDLE_TIMEOUT_MS` (sets both watchdogs; values under 5 minutes are raised to 5 minutes, byte watchdog capped at 30), `CLAUDE_BYTE_STREAM_IDLE_TIMEOUT_MS` (10 s–30 min, overrides the byte watchdog only), and `API_FORCE_IDLE_TIMEOUT=0` to switch the 5-minute body idle timeout off for a slow gateway.

Two neighbouring errors are worth recognising too: `API Error: No response from API (waited 3m, then 10m on the retry)` means nothing came back at all — raise `API_TIMEOUT_MS` if your gateway holds responses until generation completes. And `Streaming response ended before any complete data was received. Retrying without streaming.` means something between you and the provider consumed or rewrote the SSE body.

## If it keeps happening

1. **`claude update`.** Version 2.1.222 fixed spurious `The response stopped arriving` reports on gateway connections routed through `ANTHROPIC_BASE_URL`, where the watchdog counted only parsed events and ignored keep-alive pings.
2. **`/status`, then `claude --debug`.** Confirm which base URL and model the session is actually using before blaming the network.
3. **Look at the relay, not the model.** The official reference is explicit that a proxy or gateway which ends the response body cleanly before the response has finished produces this exact variant.
4. **Check keep-alive.** A relay that sends SSE pings less often than its own idle cutoff will be the thing that kills a long thinking turn.

## What the relay side looks like

Poixe's Claude Code guide uses the Anthropic Messages endpoint, which has no `/v1` in the base URL:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-6
```

![Poixe Docs Claude Code page](../../../assets/images/blog/claude-code-connection-lost-mid-response-2.png)

*Poixe Docs' Claude Code page, captured 2026-12-30. Create a token in the dashboard, then export the three variables.*

Poixe lists Claude, Gemini, GPT, Qwen, Kimi and other families behind the same key — the price page shows each official list price next to an `8.0 折` badge, i.e. 80% of list, and the `/v1/models` endpoint is the fastest way to confirm which model IDs are live on the day you configure it. If a long Claude Code turn dies mid-answer on any relay, the same advice applies: type `continue`, then measure the timeouts before you swap providers.

## Sources

- Claude Code docs — [Error reference: The response above may be incomplete](https://code.claude.com/docs/en/errors#the-response-above-may-be-incomplete)
- Claude Code docs — [Error reference: Automatic retries](https://code.claude.com/docs/en/errors#automatic-retries) and [No response from API](https://code.claude.com/docs/en/errors#no-response-from-api)
- Claude Code docs — [Network configuration: Streaming idle watchdogs](https://code.claude.com/docs/en/network-config#streaming-idle-watchdogs)
- Claude Code docs — [Environment variables](https://code.claude.com/docs/en/env-vars) (`API_TIMEOUT_MS`, `CLAUDE_STREAM_IDLE_TIMEOUT_MS`, `CLAUDE_BYTE_STREAM_IDLE_TIMEOUT_MS`, `API_FORCE_IDLE_TIMEOUT`)
- Poixe Docs — [Claude Code setup](https://docs.poixe.com/en/use-cases/code/claude-code) and [Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url)
- Poixe — [Pricing](https://poixe.com/pricing) (8.0× multiplier badge, checked 2026-12-30)
