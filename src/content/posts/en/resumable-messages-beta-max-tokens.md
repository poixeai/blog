---
title: "Claude stops at max_tokens: Anthropic's Resumable Messages beta, and what a relay returns (tested)"
pubDatetime: 2026-12-27T19:25:00Z
modDatetime: 2026-12-27T19:25:00Z
description: "Anthropic opened Resumable Messages in beta on 22 December 2026: a response that stops at max_tokens, a server timeout or pause_turn can pause and return a resumption token, so the next request continues the same assistant turn. Here is the official flow, the fields on the wire, the billing rules, and a test of 16 requests through a relay where stop_details stayed null every time."
tags: [claude, anthropic, max-tokens, resumable-messages, api-test]
draft: false
ogImage: "../../../assets/images/blog/resumable-messages-beta-max-tokens-cover.png"
---

![Claude Platform Docs page "Resumable Messages": the four-step flow diagram showing anthropic-beta resumption-2026-10-08, incomplete_content, stop_reason max_tokens and stop_details.resumption with a token](../../../assets/images/blog/resumable-messages-beta-max-tokens-cover.png)

*Anthropic's docs for Resumable Messages: the pause-and-resume flow keep walking through a long answer. Screenshot of platform.claude.com, 2026-12-28.*

A Claude answer that hits `max_tokens` used to leave you with two bad options: send "continue" as a new user message and accept a slightly different answer, or raise the limit and hope. On **22 December 2026** Anthropic shipped a beta that fixes the root of that: **Resumable Messages**, behind the `resumption-2026-10-08` beta header.

The idea is simple. When a response stops at `max_tokens`, at the server timeout, or with `pause_turn`, the API can pause the turn and hand back a **resumption token**. Send the same request with that token and the completed blocks, and Claude picks up mid-sentence. One assistant turn, several requests.

We described the protocol when it shipped ([Claude API Resumable Messages](/blog/posts/en/claude-resumable-messages-beta/)); this post is the follow-up test the earlier one said was missing: 16 requests through a relay, 0 tokens back. The parameter is accepted. The token never comes back. Here is the official behaviour, the fields, the money part, and what the wire actually looked like.

## The official flow

1. Send `anthropic-beta: resumption-2026-10-08` and `"resumption": {"type": "enabled"}` in the body, with no token.
2. The API pauses and returns `content` (complete blocks only), `incomplete_content` (an item such as `incomplete_text`, for information), `stop_reason: "max_tokens"`, and `stop_details.resumption: {"type": "available", "token": "..."}`.
3. Send the same request again: the completed blocks as one `assistant` message, plus `"resumption": {"type": "enabled", "token": "..."}`. Do not send `incomplete_content` back — the API replays it.
4. Claude finishes the block. `stop_reason: "end_turn"` means the turn is done. A resuming request can pause again, so loop while `stop_details.resumption.type` is `available`.

Details worth knowing before you build on it:

| Item | Rule |
|---|---|
| Token lifetime | 24 hours from the response that returned it |
| Scope | the organisation and workspace that got it |
| Size | grows with the incomplete block; counts toward the request size limit |
| Fallback token | `available_on_other_model` (refusal handover) expires after 5 minutes |
| Server timeout | 60 minutes default; `server_timeout_minutes` takes 15–60 |
| Models | Claude Opus 4.8 and Claude 5 and later; older models can only pause after a server tool call |
| Platforms | Claude API (beta), Bedrock via InvokeModel, Google Cloud (both managed flavours), Microsoft Foundry |

SDKs can loop for you: `BetaAutoResumeMiddleware` (Python, TypeScript, PHP, Ruby), `BetaAutoResumeHandler`, `betaresumption.WithResumes()`, `BetaAutoResumeInterceptor`, `beta_max_resumes()`. Under the hood those still send the same header, and the docs note that each request in the turn is billed.

![Anthropic's official Resumable Messages title card from the Claude Platform docs](../../../assets/images/blog/resumable-messages-beta-max-tokens-2.png)

*The feature's official page card, for anyone searching the docs by name. Screenshot of platform.claude.com, 2026-12-28.*

## How billing works

- **Every request is billed**, retries included.
- **Output is not double-counted**: text from before the pause is not charged as output again.
- **Input grows**: on a resuming request, the earlier output the model sees counts as input, and the incomplete block counts toward `input_tokens`.
- **Prompt caching may expire** mid-turn. A 5-minute cache can die during a long answer, so the resuming request re-writes the prompt to the cache. Earlier output can also push some models into long-context pricing.

Budget rule from the docs: add up `usage` and stop at your own cap. `max_tokens` and `server_timeout_minutes` only limit one request.

## Tested: 16 requests through a relay, zero tokens

I sent the same pattern through Poixe's Anthropic-compatible endpoint (`https://api.poixe.com/v1/messages`, `x-api-key`) on `claude-sonnet-5-6` and `claude-opus-5-6`, hitting `max_tokens` on purpose with a prompt asking for a 6,000-word guide:

| Test | Variant | Result |
|---|---|---|
| No beta header, `max_tokens` 300 | baseline | 200, `stop_reason: max_tokens`, `stop_details: null` |
| Header only | `anthropic-beta: resumption-2026-10-08` | 200, `stop_details: null` |
| Body field only | `"resumption": {"type":"enabled"}` | 200, `stop_details: null` |
| Header + field, 300 / 1200 / 1500 `max_tokens` | 9 requests, non-stream | 200, `stop_reason: max_tokens`, `stop_details: null`, no `incomplete_content` |
| Streaming, 1200 `max_tokens` | SSE | 277 deltas, no `incomplete` on `content_block_stop`, no `replayed` delta, `stop_details: null` |
| Bogus token | `{"type":"enabled","token":"Er0BCkYIBxgCbogus…"}` | **200**, normal answer |

The last row is the tell. On the real API a malformed token is a 400 `invalid_request_error` with `error.details.error_code: "resumption_token_invalid"`. Getting a cheerful `end_turn` back means the field was dropped somewhere between the gateway and the upstream — no resumption state exists to validate.

Out of 16 requests that carried the beta header, the field, or both, 15 returned 200 and one returned 400 `"Azure Provider native Anthropic HTTP error."` for the same body that worked a minute later. Routing on this path is not sticky, and the responses that did succeed came back with `provider` in the body and a model name like `anthropic/claude-sonnet-5.6` — an OpenAI-style router fanning out to Anthropic, which explains why an Anthropic-only beta rides along without effect.

One practical gotcha from the same session: this endpoint rejects newer version strings. Sending `anthropic-version: 2026-10-21` (as in Anthropic's own curl example) returns `"Invalid anthropic-version. Supported values: 2023-06-01 (or omit the header)."` Send `2023-06-01`.

## What works today if you need more output

Until the token shows up on your route, the old options are still the options:

1. **Raise `max_tokens`.** `claude-sonnet-5-6` and `claude-opus-5-6` on this platform accept large limits; thinking is always on and eats into the same budget, so check `usage.output_tokens_details.thinking_tokens` before blaming the model.
2. **Split the work.** Ask for chapters, not a 30,000-word guide. Each call gets a clean budget.
3. **Continue with a user message.** Send the partial text as an `assistant` message plus "continue from exactly here". It works, but it is a new turn — expect small stylistic drift.
4. **Batch** long generation instead of streaming a single huge answer.
5. **Test the route with the bogus-token trick** before writing retry logic. A 200 on a fake token tells you the feature is not enforced, without spending 1,500 output tokens to find out.

## Notes for Poixe AI users

The same key still gives you 188 model IDs on `https://api.poixe.com/v1/models` (checked 2026-12-28), list price at 20% off via the level discount, $5 minimum top-up, about 106 free models with daily quotas. Anthropic-format traffic goes to `https://api.poixe.com` (no `/v1` on the base), OpenAI-format traffic to `https://api.poixe.com/v1`.

For long-output work, the practical setup is the same as before: `max_tokens` set deliberately, a streaming client so you can cut off at a budget you like, and a manual "continue" fallback in code. If Resumable Messages gets passed through later, the switch is two fields and a header — keep the request body builder ready for it.

## Sources

- [Anthropic — Resumable Messages](https://platform.claude.com/docs/en/build-with-claude/resumption) (beta header `resumption-2026-10-08`, flow, supported models and platforms; checked 2026-12-28)
- [Anthropic — Resumable Messages requests and limits](https://platform.claude.com/docs/en/build-with-claude/resumption-requests) (token lifetime, scope, size, `server_timeout_minutes` 15–60, fields that can change)
- [Anthropic — Resumable Messages responses and streams](https://platform.claude.com/docs/en/build-with-claude/resumption-responses) (`incomplete_content`, `stop_details.resumption`, `incomplete` / `replayed` stream fields)
- [Anthropic — Resumable Messages pricing](https://platform.claude.com/docs/en/build-with-claude/resumption-pricing) and [troubleshooting](https://platform.claude.com/docs/en/build-with-claude/resumption-troubleshooting) (`resumption_token_invalid` and friends)
- [Anthropic — API release notes](https://docs.anthropic.com/en/release-notes/api) (launch date, 22 December 2026)
- Live test against `POST https://api.poixe.com/v1/messages`, 2026-12-28 03:00–03:35 CST: 16 resumption-carrying requests on `claude-sonnet-5-6` and `claude-opus-5-6`, `stop_details` null in all 200 responses
- [Poixe AI models](https://api.poixe.com/v1/models), [pricing](https://poixe.com/pricing) (188 IDs, ×0.8, ~106 free, $5 minimum; checked 2026-12-28)
- Related on this blog: [Claude Code API error fixes](/blog/posts/en/claude-code-api-error-fix/), [Claude Code prompt is too long](/blog/posts/en/claude-code-prompt-is-too-long/), [anthropic-messages relay test](/blog/posts/en/anthropic-messages-relay-test/)
