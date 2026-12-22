---
title: "Claude API Resumable Messages: a resumption token finishes a cut-off response for the next 24 hours (beta)"
pubDatetime: 2026-12-22T22:15:00Z
modDatetime: 2026-12-22T22:15:00Z
description: "Anthropic's Messages API added Resumable Messages in beta on 22 December 2026. When a response stops at max_tokens, the server timeout or pause_turn, the API returns a stop_details.resumption token; send it back with the complete blocks and Claude continues the same turn instead of starting over. Header, fields, token rules, billing and what a gateway does with it."
tags: [claude-api, resumable-messages, anthropic, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-resumable-messages-beta-cover.png"
---

![Anthropic's official sequence diagram: a turn pauses with a resumption token and a second request finishes it](../../../assets/images/blog/claude-resumable-messages-beta-cover.png)

*Anthropic's diagram from the Resumable Messages docs: the API pauses, returns a token, and the same turn finishes in a second request.*

Anthropic put **Resumable Messages** into beta on the Messages API on 22 December 2026. The idea is narrow and useful: one assistant turn can now span several HTTP requests. When a response stops at `max_tokens`, at the server timeout, or with `pause_turn`, the API can hand back a resumption token instead of making you restart, and a follow-up request with that token continues the same turn from where it stopped.

This is not an SDK helper around "continue generating". The API replays the unfinished block itself, and when a block finally completes it arrives whole, with the text from before the pause and after it, in one `content` block.

## What a paused response looks like

You opt in per request with the beta header `anthropic-beta: resumption-2026-10-08` and the body field `"resumption": {"type": "enabled"}`, with no token:

```bash
curl https://api.anthropic.com/v1/messages \
  -H "anthropic-version: 2026-10-21" \
  -H "anthropic-beta: resumption-2026-10-08" \
  -d '{
    "model": "claude-opus-5-6",
    "max_tokens": 32768,
    "stream": true,
    "messages": [{"role": "user", "content": "Write a 30,000-word guide to SQL indexes."}],
    "resumption": {"type": "enabled"}
  }'
```

When it pauses, the JSON looks like this (docs example, non-streamed):

| Field | What it holds |
|---|---|
| `content` | Only the blocks that finished, e.g. a `thinking` block |
| `incomplete_content` | The unfinished block, e.g. `incomplete_text` — for display, don't send it back |
| `stop_reason` | `max_tokens`, `server_timeout` or `pause_turn` |
| `stop_details.resumption` | `{"type": "available", "token": "..."}` or `unavailable` |

Then you send the **same request** again, appending one `assistant` message containing that `content` and setting `"resumption": {"type": "enabled", "token": "<token>"}`. Keep adding blocks to the same assistant message if the turn pauses again. When it finishes, `stop_reason` is `end_turn` and the completed block carries output from every request — no glueing two halves yourself.

## The rules that actually matter

Only a short list of fields may change on a resuming request: `max_tokens`, `stream`, `server_timeout_minutes`, `service_tier`, `thread`, `cache_control` (except the top-level value on a thread continue), `thinking.block_binding`, and `mcp_servers` auth tokens. Everything else — the beta header, the tools, the earlier messages — must stay identical. Anthropic's docs call out one trap that hits JSON libraries and databases: **the key order in `tools` and `output_config` has to stay the same**, or the API returns `resumption_request_changed`.

| Limit | Value |
|---|---|
| Token lifetime | 24 hours from the response that returned it (5 minutes for an `available_on_other_model` token) |
| Scope | Only the organization and workspace that received it |
| Size | Grows with the incomplete block and counts toward the request size limit — don't store it in a bounded column |
| Server timeout | 60 minutes by default; `server_timeout_minutes` accepts 15–60 |
| At the timeout | A 200 response with `stop_reason: "server_timeout"` if a token is available, not an error |

## When you get no token

`max_tokens`, `server_timeout` and `pause_turn` can all end with `stop_details.resumption.type = "unavailable"`. Requests with a strict tool, an output format (structured outputs), some `stop_sequences`, compaction requests, responses whose next request wouldn't fit the size or context limit, and short responses may pause only after a server-tool call or not pause at all. Older models (before Opus 4.8 / Claude 5) accept the request but can only pause directly after a server tool call or result. Resumable Messages also don't work in the Message Batches API.

## What it costs, and why you should cap the turn

Every request the API serves in a resumed turn is billed, retries included. On a resuming request, the earlier output the model can see is billed as **input**, including the replayed incomplete block; output tokens are not counted twice unless a fallback model restarts refused text. Prompt caching follows the same boundary: complete blocks up to a cache breakpoint count as cache writes or reads, and a 5-minute cache can expire during a long response, forcing another write. A growing prompt can also tip into long-context pricing on models that have it.

`max_tokens`, `server_timeout_minutes` and a server tool's `max_uses` each cap **one request**, not the turn. Anthropic's own advice is to sum `usage` across responses and stop at your own limit — or let the SDK do it: the Python and TypeScript SDKs take a `BetaAutoResumeMiddleware` with `max_resumes`, and the other SDKs have equivalent helpers.

![Claude docs page for Resumable Messages requests and limits, captured 23 December 2026](../../../assets/images/blog/claude-resumable-messages-beta-2.png)

*The requests-and-limits page, 23 December 2026: fields that can change, 24-hour tokens, and the 60-minute server timeout.*

## Which models and platforms are in the beta

On the Claude API: Opus 4.8, Opus 5, 5.5 and 5.6, Sonnet 5, 5.5 and 5.6, Haiku 5.5, and the Fable and Mythos 5 lines. It is also in beta on Amazon Bedrock (not GovCloud; on `bedrock-runtime` only through InvokeModel, not Converse), Claude Platform on AWS, Claude Models on Google Cloud in both its Anthropic-managed and Google-managed forms, and Microsoft Foundry (fewer models). Two platform quirks worth noting: on Google-managed Google Cloud every request must stream and `resumption` must come after `messages` in the body to keep the prompt cache; on Anthropic-managed Google Cloud a request can end after 30 minutes, so set `server_timeout_minutes` to 15–29 if you want a token before that.

## If you call Claude through an aggregator

Resumable Messages is a protocol feature, so a relay only helps if it passes both the `anthropic-beta` header and the `resumption` body field through untouched. Poixe AI's Anthropic-compatible endpoint is `https://api.poixe.com` (the SDK appends `/v1/messages`; requests carry `anthropic-version` and `X-Api-Key`), and both 5.6 IDs — `claude-opus-5-6` and `claude-sonnet-5-6` — are in its model list of 188 IDs checked on 22 December 2026, at 8.0 折 ($3.20/$16 and $1.60/$8 per million tokens). Its docs don't mention beta headers, so the honest answer is: test one paused turn on the gateway before you build retry logic on top of it. Token scope is also the account's organization and workspace on Anthropic's side, which is a gateway question once a relay sits in the middle.

The feature is genuinely useful for long agent runs — a 60-minute server timeout used to mean a lost turn — as long as you remember the second and third requests are billed like the first.

## Sources

- Anthropic, Resumable Messages (beta) docs: https://platform.claude.com/docs/en/build-with-claude/resumption
- Anthropic, Resumable Messages pricing: https://platform.claude.com/docs/en/build-with-claude/resumption-pricing
- Anthropic, Resumable Messages requests and limits: https://platform.claude.com/docs/en/build-with-claude/resumption-requests
- Anthropic, Resumable Messages responses and streams: https://platform.claude.com/docs/en/build-with-claude/resumption-responses
- Anthropic, Resumable Messages troubleshooting: https://platform.claude.com/docs/en/build-with-claude/resumption-troubleshooting
- Anthropic, beta headers overview: https://platform.claude.com/docs/en/api/beta-headers
- The Next Web, Anthropic's new API beta lets Claude resume cut-off responses (22 December 2026): https://thenextweb.com/news/anthropic-resumable-messages-beta-claude-api-long-responses
- Unite.AI, Anthropic Launches Resumable Messages Beta for Long API Responses (22 December 2026): https://www.unite.ai/anthropic-launches-resumable-messages-beta-for-long-api-responses/
- Poixe docs, Anthropic Messages protocol: https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview
- Poixe AI model list (188 IDs, 22 December 2026): https://api.poixe.com/v1/models
- Poixe AI pricing: https://poixe.com/pricing
