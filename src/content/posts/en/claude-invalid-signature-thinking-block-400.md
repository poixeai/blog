---
title: "400 Invalid signature in thinking block: why Claude 5.6 rejects your thinking blocks, and 6 fixes (December 2026)"
pubDatetime: 2026-12-25T20:15:00Z
modDatetime: 2026-12-25T20:15:00Z
description: "The 400 error Invalid signature in thinking block means the thinking block went back to the API cut short, edited or empty. Anthropic lists the exact error strings and fixes, LiteLLM shipped patches on 25 December 2026 (v1.114.3 and v1.115.1) for the tool-loop version of the bug, and here is how to keep signatures intact in your own streaming client or gateway."
tags: [claude, api-errors, thinking, litellm, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-invalid-signature-thinking-block-400-cover.png"
---

![Anthropic's Thinking troubleshooting page: the Invalid signature and Missing signature 400 error blocks](../../../assets/images/blog/claude-invalid-signature-thinking-block-400-cover.png)

*Anthropic's Thinking troubleshooting page, captured 26 December 2026: the two signature errors and what each one means.*

Your Claude request fails with a 400 and the message is one line:

```text
messages.2.content.0: Invalid `signature` in `thinking` block
```

It is a 400 `invalid_request_error`, it only appears when a conversation includes thinking blocks, and it almost never comes from the model refusing something. The block you sent back does not match the block Claude produced. Anthropic's troubleshooting page is blunt about the three causes: the signature "was cut short, changed, or sent empty".

## What the signature actually is

Since adaptive thinking on Claude 5 and later models, a `thinking` block in the response is usually just an encrypted signature with no readable text:

```json
{ "type": "thinking", "thinking": "", "signature": "EosnCkYICxIMMb3LzNrMu..." }
```

The docs describe the signature as "the full thinking, encrypted", used to verify Claude wrote the block and to restore the reasoning on the next request. Three properties matter in practice: it is opaque (don't parse it or depend on its length), it is identical for every `display` setting, and it works across platforms — except on models with preserved thinking, where a block may only be valid in the account that produced it.

When you return a tool result, sending that block back unchanged is required, together with `redacted_thinking` blocks, which are encrypted data with no text field at all. Code that keeps only `type == "thinking"` drops the redacted ones silently and breaks the turn.

## The six thinking-block 400s Anthropic lists

| Error text | What happened | Fix |
|---|---|---|
| `Invalid signature in thinking block` | Signature truncated, modified or empty | Store and resend the whole signature; keep `signature_delta` when streaming |
| `thinking.signature: Field required` | Block rebuilt without a signature | Resend the block from the response; it can't be hand-written |
| `thinking` or `redacted_thinking` blocks cannot be modified | Blocks edited, reordered or dropped | Send the assistant turn back exactly as received |
| thinking blocks may only be in `assistant` messages | Block moved into a user message | Put it back in the assistant turn it came from |
| `thinking.cache_control: Extra inputs are not permitted` | Cache breakpoint on a thinking block | Move `cache_control` to a later block |
| The final block in an assistant message cannot be `thinking` | Request ends on a truncated assistant turn | Add a user message, or resend with a higher `max_tokens` |

## Why Claude 5.6 users hit this in December

The bug that spread this error had nothing to do with bad client code. LiteLLM's releases on 25 December 2026 — v1.114.3 and v1.115.1 — list three fixes for exactly this 400: on the Anthropic provider and on Bedrock Converse "when Claude thinks again after text, then calls a tool" (#60994, #61090, #61320 and #61118, #61365), and on `/v1/responses` "in multi-step tool calls on `/v1/responses` with Claude 5.6 models" (#60872).

That pattern is specific to adaptive thinking: Claude writes a text block, thinks again, then calls a tool. A proxy that reassembles that turn — merging blocks, rebuilding content arrays, mapping Anthropic to OpenAI shapes and back — can produce a thinking block whose signature no longer matches. The API is strict, and the fix lives in the intermediary, not in your prompt.

![LiteLLM v1.115.1 release notes listing the Invalid signature in thinking block fixes](../../../assets/images/blog/claude-invalid-signature-thinking-block-400-2.png)

*LiteLLM v1.115.1, published 25 December 2026: the Anthropic, Bedrock and Responses API fixes all point at the same error.*

## Six fixes that hold

1. **Resend the assistant turn untouched.** Append `response.content` to `messages` as one assistant message. Do not rebuild blocks field by field, do not filter by type, do not strip empty ones — an empty `thinking` block with a signature is valid and must go back.
2. **Stream through the SDK helper.** A thinking block opens empty, streams `thinking_delta` events, sends one `signature_delta`, then closes. If you assemble the final message yourself and ignore `signature_delta`, the signature is empty and the next turn is a 400. The SDKs' "get the final message" helpers do this for you.
3. **Keep the thinking setting fixed inside a turn.** Changing `thinking` between a tool call and its result returns no error: the API just serves that request with thinking off and may strip blocks, and the prompt cache misses too. Change effort between turns, or use per-message effort.
4. **Watch the three structural rules.** No thinking block in a user message, no `cache_control` on a thinking block, and never end a request on an assistant turn whose last block is thinking.
5. **Upgrade LiteLLM if you use one.** v1.114.3 or v1.115.1 (both 25 December 2026) carry the patches. If you run thinking through a proxy and streams time out, Anthropic's own docs recommend `sse_keepalive_ping_interval_seconds: 15` under `litellm_settings`.
6. **Log block types once behind a relay.** One line — count `content` blocks by `type` and check that any `thinking` block has a non-empty `signature` — tells you whether your gateway passes blocks through or rewrites them. Test that before a long agent session.

A quick check on a response you already have stored:

```bash
curl -s https://api.poixe.com/v1/messages \
  -H "x-api-key: $KEY" -H "anthropic-version: 2026-10-21" \
  -H "content-type: application/json" \
  -d '{"model":"claude-sonnet-5-6","max_tokens":2048,"thinking":{"type":"adaptive"},"messages":[{"role":"user","content":"What is 27*13?"}]}' \
  | jq '[.content[] | select(.type=="thinking") | (.signature | length)]'
```

If that prints a non-zero length, the block is intact; if it prints `0`, anything you send back will be rejected.

## On Poixe

Anthropic Messages on Poixe uses `https://api.poixe.com` without `/v1`; the OpenAI-compatible endpoint is `https://api.poixe.com/v1`. `claude-opus-5-6` and `claude-sonnet-5-6` are both in `/v1/models` (188 ids on 26 December 2026), pricing is 0.8× list and top-up starts at $5. Thinking tokens are billed as output, so `usage.output_tokens_details.thinking_tokens` is the field to watch when you switch a pipeline from Claude 5.5 to 5.6. If your client is one of the gateways above, test one tool loop with thinking on before you re-point production at it.

## Sources

- Anthropic, "Thinking troubleshooting", fetched 2026-12-26: https://platform.claude.com/docs/en/build-with-claude/thinking-troubleshooting
- Anthropic, "Thinking blocks" (signatures, send-thinking-blocks-back rules, streaming, timeouts): https://platform.claude.com/docs/en/build-with-claude/thinking/reference/blocks
- Anthropic, "Thinking with tool use": https://platform.claude.com/docs/en/build-with-claude/thinking/reference/tool-use
- LiteLLM v1.115.1 release notes, 2026-12-25: https://github.com/BerriAI/litellm/releases/tag/v1.115.1
- LiteLLM v1.114.3 release notes, 2026-12-25: https://github.com/BerriAI/litellm/releases/tag/v1.114.3
- Poixe AI models list: https://api.poixe.com/v1/models
- Poixe AI pricing: https://poixe.com/pricing
