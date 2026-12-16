---
title: "Anthropic-Compatible API Endpoint: What a Relay Must Support for Claude Code"
pubDatetime: 2026-12-16T17:05:00Z
modDatetime: 2026-12-16T17:05:00Z
description: "An Anthropic-compatible endpoint is more than a URL: /v1/messages, x-api-key, SSE events, tool rules, prompt caching and timeouts. A checklist for choosing a Claude Code relay."
tags: [api-gateway, claude-code, anthropic, protocols]
draft: false
ogImage: "../../../assets/images/blog/anthropic-compatible-api-endpoint-cover.png"
---

![Poixe Docs protocol compatibility page listing four text API protocols](../../../assets/images/blog/anthropic-compatible-api-endpoint-cover.png)

*Screenshot: Poixe Docs, text API protocol compatibility page (2026-12-16).*

Search for "Anthropic-compatible API gateway" and most results are OpenAI-compatible proxies that translate requests on the fly. That is not the same thing as an Anthropic-compatible endpoint. Claude Code speaks the Anthropic Messages protocol — `POST /v1/messages`, `x-api-key`, `anthropic-version: 2023-06-01`, SSE events like `message_start` and `content_block_delta`. If the relay translates or drops fields, Claude Code fails in ways that look like bugs in the client.

Here is what to verify before pointing Claude Code at any relay, using Poixe AI's documentation as the worked example.

## What "Anthropic-compatible" actually means

The endpoint is `https://api.poixe.com/v1/messages`. Requests carry:

- `X-Api-Key: YOUR_API_KEY` (equivalent to `x-api-key`)
- `anthropic-version: 2023-06-01`
- `Content-Type: application/json`

The body uses Anthropic's own fields — `model`, `messages`, `max_tokens`, optional `system`, `tools`, `tool_choice`, `stream`. Responses come back in Anthropic's shape: `type: "message"`, `stop_reason`, `content` blocks, and a `usage` object with `input_tokens`, `output_tokens`, `cache_creation_input_tokens` and `cache_read_input_tokens`. Streaming follows Anthropic's SSE event names, not OpenAI's `data: {...}` chunks.

Note the base URL split that trips people up: raw HTTP calls go to `https://api.poixe.com/v1/messages`, but Claude Code's `ANTHROPIC_BASE_URL` is `https://api.poixe.com` — **without `/v1`**, because the client appends the versioned path itself.

![Poixe Docs Anthropic Messages protocol reference page with curl example](../../../assets/images/blog/anthropic-compatible-api-endpoint-2.png)

*Screenshot: Poixe Docs, Anthropic Messages reference — `POST https://api.poixe.com/v1/messages`.*

## Four protocols, no translation layer

Poixe AI supports four text protocols on the same host: OpenAI Chat Completions, OpenAI Responses, Anthropic Messages and Google Gemini Content. The docs are explicit that requests are not converted from one protocol to another; each protocol goes to the upstream vendor's native implementation for that protocol. For Claude Code this matters: you are not relying on an OpenAI-to-Anthropic shim that has to guess how to map tool calls or cache tokens.

| Protocol | Typical client | Endpoint convention |
|---|---|---|
| Chat Completions | Most SDKs, chat apps | `https://api.poixe.com/v1` |
| OpenAI Responses | Codex CLI | `https://api.poixe.com/v1` |
| Anthropic Messages | Claude Code | `https://api.poixe.com` (no `/v1`) |
| Gemini Content | Gemini SDKs | Per docs |

Model IDs stay as the vendor writes them (`claude-sonnet-5-5`, `claude-sonnet-4-6`); an optional `provider/` prefix pins routing to Anthropic, Bedrock or another upstream. The `:free` suffix is different — it only works on Chat Completions, not Messages.

## The checklist that breaks Claude Code

**1. Unknown fields rejected with 400.** Claude Code 2.1.22/2.1.23 sent new `context_management` fields that gateways rejected with `Extra inputs are not permitted`. Anthropic fixed this for gateway users in 2.1.27; setting `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1` is the documented workaround. A relay that accepts Claude Code traffic should be tested with current builds, not last quarter's.

**2. Prompt caching pass-through.** Claude Code depends heavily on prompt caching; without it, costs balloon and latency rises. A relay must pass cache-control fields through, report `cache_read_input_tokens` and `cache_creation_input_tokens` in `usage`, and keep requests with the same cache prefix on the same upstream — Poixe documents this as cache affinity routing.

**3. Built-in tools: what is allowed.** User-defined `function` tools are unrestricted. Vendor built-in tools are selectively limited because some are hard to bill: on Anthropic Messages, `code_execution_20250522` and `code_execution_20250825` are disabled, while `web_search` is supported and billed the same as official.

**4. Timeouts and recovery.** Poixe's main endpoint sits behind Cloudflare with a 120-second timeout. Non-streaming requests can hit it, and the failure may arrive as an HTML page rather than JSON. The platform's Recoveries API can fetch a timed-out response afterwards, and direct/backup endpoints are documented for long sessions.

**5. Model naming and protocol match.** Send an Anthropic-format model to Messages. `claude-sonnet-5-5`, `claude-sonnet-5` and `claude-sonnet-4-6` are valid; OpenAI IDs are not.

## Test it in one request

```bash
curl https://api.poixe.com/v1/messages \
  -H "Content-Type: application/json" \
  -H "anthropic-version: 2023-06-01" \
  -H "X-Api-Key: $POIXE_API_KEY" \
  -d '{
    "model": "claude-sonnet-5-5",
    "max_tokens": 256,
    "messages": [{"role": "user", "content": "ping"}]
  }'
```

A compliant response contains `type: "message"` and a `usage` block. Then run `claude` with `ANTHROPIC_BASE_URL=https://api.poixe.com`, `ANTHROPIC_API_KEY` and `ANTHROPIC_MODEL` to confirm the client path end to end.

## What it costs to run this endpoint

| Item | Detail |
|---|---|
| Models | 186 listed at `/v1/models`; 106 callable free with daily quotas |
| Rate | 8.0 折 — 80% of official list price |
| Minimum top-up | $5 (credit card, Alipay, crypto via Stripe) |
| Claude Code free bucket | 200 req/day, 2M tokens/day, 10 rpm |

Prices are a snapshot: check the pricing page for the exact model ID. And if you only need a quick compatibility check, the free CLI2API bucket costs nothing.

## TL;DR

| Question | What to look for |
|---|---|
| Is it Anthropic-compatible? | Native `/v1/messages`, `x-api-key`, `anthropic-version`, Anthropic SSE events |
| Will Claude Code work? | Base URL without `/v1`; current client build accepted; caching passed through |
| Will tools break? | Custom functions allowed; some built-in tools disabled for billing reasons |
| What else? | 120s timeout policy, recovery API, documented endpoints |

## Sources

- Poixe AI protocol compatibility (four protocols, no protocol conversion): https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe AI Anthropic Messages reference (`POST /v1/messages`, headers, streaming): https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview
- Poixe AI tool-call restrictions (code_execution disabled, web_search supported): https://docs.poixe.com/cn/api-reference/introduction/differences/tools
- Poixe AI model naming and `:free` rules: https://docs.poixe.com/cn/api-reference/introduction/model-naming
- Poixe AI Claude Code setup and error fixes: https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI base URLs, 120s timeout and backup endpoints: https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI prompt caching: https://docs.poixe.com/cn/api-reference/introduction/prompt-caching
- Poixe AI pricing: https://poixe.com/pricing
