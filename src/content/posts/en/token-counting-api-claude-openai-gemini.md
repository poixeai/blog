---
title: "Token counting API 2026: Claude count_tokens, OpenAI input_tokens and Gemini countTokens"
pubDatetime: 2026-12-17T19:15:00Z
modDatetime: 2026-12-17T19:15:00Z
description: "How to count prompt tokens before sending a request: Claude's /v1/messages/count_tokens (free), OpenAI's /v1/responses/input_tokens and Gemini's :countTokens — plus the 400 \"prompt is too long\" error and the 404 you get when a relay does not expose the count endpoints."
tags: [api-tips, token-counting, api-gateway, troubleshooting]
draft: false
ogImage: "../../../assets/images/blog/token-counting-api-cover.png"
---

![Claude Platform Docs: Token counting](../../../assets/images/blog/token-counting-api-cover.png)

*Claude Platform Docs, Token counting (captured 2026-12-18): the endpoint takes the same input as Messages and returns `input_tokens`.*

The most expensive 400 error is the one that fires after you have already built the whole prompt. All three major vendors now ship a dedicated count endpoint, and two of them are free. But the three look nothing alike — different paths, different headers, different response fields — and a relay may not forward them at all.

Here is what each one accepts and returns, checked against the official docs on December 18, 2026.

## The three count endpoints side by side

| Vendor | Endpoint | Response | Cost |
|---|---|---|---|
| Claude | `POST /v1/messages/count_tokens` | `input_tokens` | Free, rate-limited by tier |
| OpenAI | `POST /v1/responses/input_tokens` | `input_tokens` (object `response.input_tokens`) | No separate charge |
| Gemini | `POST /v1beta/models/{model}:countTokens` | `total_tokens` | Free |

All three take the same payload shape you would send to the real generation endpoint, so the count includes system prompts, tools, images and files — not just the text you can see.

## Claude: count_tokens

```bash
curl https://api.anthropic.com/v1/messages/count_tokens \
  -H "x-api-key: $ANTHROPIC_API_KEY" \
  -H "content-type: application/json" \
  -H "anthropic-version: 2026-10-21" \
  -d '{
    "model": "claude-opus-5-5",
    "system": "You are a scientist",
    "messages": [{"role": "user", "content": "Hello, Claude"}]
  }'
```

Things worth knowing before you wire it in:

- **It is free.** Anthropic documents token counting as free to use, with per-minute limits based on your usage tier: 5,000 RPM on Start, 10,000 on Build, 20,000 on Scale. It has its own quota, so counting does not eat the rate limit of your real messages.
- **It rejects a few inputs the Messages API accepts.** Server tools such as web search, web fetch, code execution and tool search, the MCP connector, and `image` or `document` blocks with a `url` or `file` source all return `invalid_request_error`. Send base64 instead.
- **The number is an estimate.** The actual input count can differ by a small amount, and tokens Anthropic adds automatically for system optimizations are not billed.
- **Recount after switching models.** Claude 4.7 and later use a newer tokenizer: the same text produces roughly 30 percent more tokens than on earlier models.

On overflow, the behaviour also differs by model. If the input alone exceeds the context window, the API returns `400 invalid_request_error` with "prompt is too long". On Claude 4.5 and newer, if input plus `max_tokens` exceeds the window, the request is accepted and generation stops with `stop_reason: "model_context_window_exceeded"`; older models return a validation error unless you opt in with the `model-context-window-exceeded-2025-08-26` beta header.

## OpenAI: input_tokens

```bash
curl https://api.openai.com/v1/responses/input_tokens \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model": "gpt-6.3-astra", "input": "Tell me a joke."}'
```

The Python SDK exposes it as `client.responses.input_tokens.count(model=..., input=...)`. It mirrors the Responses API input format, so text, messages, images, files, tools and conversations all count.

Why not just run `tiktoken` locally and skip the call? OpenAI's own guide lists the gaps: local tokenizers do not handle images or files (so `characters / 4` is wrong), tool schemas add tokens that are hard to count locally, and model-specific behaviour such as reasoning or caching changes the number. The server count also includes formatting tokens for roles and message boundaries that never appear in your text.

Two rules from the guide: pass `max_output_tokens` only to `responses.create` (the count endpoint rejects it), and remember output can cost more tokens than you see — formatting tokens for channels and tool calls are invisible in the content, so leave headroom.

![OpenAI Developers: Counting tokens](../../../assets/images/blog/token-counting-api-openai.png)

*OpenAI Developers, Counting tokens (captured 2026-12-18).*

## Gemini: countTokens

```bash
curl -X POST "https://generativelanguage.googleapis.com/v1beta/models/gemini-4-hydrogen:countTokens" \
  -H "x-goog-api-key: $GEMINI_API_KEY" \
  -H "Content-Type: application/json" \
  -H "Api-Revision: 2026-05-20" \
  -d '{"contents": [{"parts": [{"text": "The quick brown fox."}]}]}'
```

Google's rule of thumb is still useful for sanity checks: one token is about four characters, and 100 tokens is about 60–80 English words. After the request, the interaction response's `usage` block is the authoritative version, and it is more detailed than the other two: `total_input_tokens`, `total_output_tokens`, `total_thought_tokens`, `total_cached_tokens`, `total_tool_use_tokens` and `total_tokens`.

## What we got from a relay: 404

Poixe AI forwards requests to providers natively and does not convert between protocols, so an endpoint that only exists on the vendor's side may simply not be routed. We checked on December 18, 2026:

```text
POST https://api.poixe.com/v1/messages/count_tokens   -> 404 page not found
POST https://api.poixe.com/v1/responses/input_tokens  -> 404 page not found
```

So on a gateway like this, count before you send the expensive request with local tools (tiktoken works for text-only OpenAI-format prompts), send the request, and read the `usage` object on the response — that is the number you were billed for anyway. If you want a pre-flight estimate without calling the model, use the official price list and apply the platform discount: Poixe bills every listed model at 8.0 折, i.e. 80 percent of the vendor's USD list price.

A 50,000-token input with 2,000 tokens of output, at 8.0 折:

| Model | Official | Billed on Poixe |
|---|---|---|
| `claude-haiku-5-5` | $0.006 | $0.0048 |
| `claude-sonnet-5-5` | $0.120 | $0.096 |
| `gpt-6.3-astra` | $0.480 | $0.384 |
| `gemini-3.7-flash` | $0.045 | $0.036 |

## Checklist before you send

1. Try the vendor count endpoint if your gateway routes it; otherwise count locally for text and trust `usage` after the call.
2. Budget input plus output against the window — on Claude 4.5+ the overflow turns into `model_context_window_exceeded` instead of a 400.
3. Recount whenever you switch model families; tokenizers change.
4. Keep a margin for hidden formatting tokens, especially with tools.

## Sources

- Anthropic — Token counting: https://platform.claude.com/docs/en/build-with-claude/token-counting
- Anthropic — Context windows: https://platform.claude.com/docs/en/build-with-claude/context-windows
- OpenAI — Counting tokens: https://developers.openai.com/api/docs/guides/token-counting
- OpenAI — Count input tokens API reference: https://developers.openai.com/api/reference/resources/responses/subresources/input_tokens/methods/count
- Google — Understand and count tokens: https://ai.google.dev/gemini-api/docs/tokens (redirects to https://aistudio.google.com/docs/tokens)
- Poixe — Differences from official APIs: https://docs.poixe.com/en/api-reference/introduction/differences/overview
- Poixe — Pricing docs: https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe — Model list and price snapshot: https://api.poixe.com/v1/models, https://poixe.com/pricing (both checked 2026-12-18 CST)
