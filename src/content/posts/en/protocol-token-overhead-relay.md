---
title: "Same prompt, three protocols: 79, 375 or 527 input tokens — where the extra ones come from (December 2026)"
pubDatetime: 2026-12-26T14:45:00Z
modDatetime: 2026-12-26T14:45:00Z
description: "Why is input_tokens higher than your prompt? One 60-word question sent through Chat Completions, Responses, Anthropic Messages and Gemini Content on api.poixe.com billed 79 tokens on Chat Completions, 375 on Responses for three GPT models, and 527 on Claude Sonnet/Opus 5.x against 123 on Haiku 5.5. Measured overhead, where it comes from, and what it costs."
tags: [api-reference, api-relay, token-counting, testing]
draft: false
ogImage: "../../../assets/images/blog/protocol-token-overhead-cover.png"
---

![Poixe AI docs: Text API protocol compatibility — no protocol conversion, four protocols at a glance](../../../assets/images/blog/protocol-token-overhead-cover.png)

*Poixe's protocol page, screenshot 2026-12-26: four protocols, one base URL, and no translation between them — which is exactly why the same text gets counted differently.*

You can estimate a call's cost from the text you write. On a relay, that estimate can be off by 6× before the model reads a word. On December 26, 2026 I sent one 60-word prompt, ending in "Reply with one word only: yes or no", through four protocols on `https://api.poixe.com` and read the token fields each protocol reported.

## What each protocol billed

| Model | Chat Completions | Responses | Anthropic Messages | Gemini Content (native) |
|---|---|---|---|---|
| gpt-6.3-astra | 79 | 375 | — | — |
| gpt-6.2-sol | 79 | 375 | — | — |
| gpt-5.6-luna | 79 | 375 | — | — |
| gpt-5.4-mini | 79 | 79 | — | — |
| gpt-6.1-terra | 79 | 79 | — | — |
| claude-haiku-5-5 | 503 | — | 123 | — |
| claude-sonnet-5-6 | 503 | — | 527 | — |
| claude-opus-5-6 | — | — | 527 | — |
| gemini-4-neon | 109 | — | — | 109 |
| gemini-3.8-flash | 76 | — | — | 76 |

Every number is the prompt/input token field the response itself returned (`prompt_tokens`, `input_tokens`, or `usageMetadata.promptTokenCount`). All ten answers were correct ("no").

## Chat Completions is the flat baseline

All five GPT models billed exactly 79 prompt tokens and 4–5 completion tokens, with `reasoning_tokens: 0`. No hidden system prompt, no injected tools, and thinking effectively off. If you only need short answers, this is the cheapest path and the easiest to predict.

## Responses adds 296 tokens on three of five GPT models

`gpt-6.3-astra`, `gpt-6.2-sol` and `gpt-5.6-luna` billed 375 input tokens on the same text; `gpt-5.4-mini` and `gpt-6.1-terra` billed 79. The difference is visible in the response body: the 375 group carried a `tools` array the request never asked for, one entry of `image_generation` pinned to `gpt-image-2-codex`. That definition is the 296 tokens — 79% of what you were billed. In a companion test the same tool injection came with `store: false`, so those calls also silently lost conversation state.

## Claude 5.x on /v1/messages carries about 405 extra tokens

The same question cost 123 input tokens on `claude-haiku-5-5` and 527 on `claude-sonnet-5-6` and `claude-opus-5-6`. To isolate it I sent a one-word message, `hi`, to ten Claude models:

| Message | claude-4.x | claude-haiku-5-5 | claude-sonnet-5-5 / opus-5-5 | claude-sonnet-5-6 / opus-5-6 | claude-sonnet-5 / opus-5 |
|---|---|---|---|---|---|
| `hi` | 8 | 10 | 415 | 415 | 413 |
| `hi` + system prompt | — | 27 | — | 431 | — |

The 4.x models bill 8 tokens for "hi"; every 5.x Sonnet and Opus bills 415. Adding a system prompt moved Haiku from 10 to 27 (+17) and Sonnet 5.6 from 415 to 431 (+16) — the hidden amount does not change, so it is a fixed block added on top of your request, not a replacement for your system field. Around 405 tokens on every call, on every prompt. The response only shows the `usage` fields, so the text itself is invisible from the client; a constant offset like this is what an injected system prompt looks like. Haiku 5.5 and the 4.x models do not get it.

![Poixe AI Anthropic Messages example: usage with input_tokens, cache_creation_input_tokens, cache_read_input_tokens and output_tokens](../../../assets/images/blog/protocol-token-overhead-2.png)

*Poixe's Anthropic Messages reference, screenshot 2026-12-26: a plain "Hello!" bills `input_tokens: 9`. Nothing in the response tells you about extra input tokens added upstream.*

Prompt caching does not report any of this: every Claude call returned `cache_creation_input_tokens: 0` and `cache_read_input_tokens: 0`, even on a second identical request.

## Claude through the OpenAI-compatible endpoint was 503

I also sent the prompt to `claude-sonnet-5-6` and `claude-haiku-5-5` via `/v1/chat/completions`. Both returned:

```
503 This model is currently under heavy load. Please switch to another model or try again later.
```

Twice, back to back. Anthropic models answered normally on `/v1/messages` (the bare host `https://api.poixe.com`, no `/v1`). Use the Messages path for Claude.

## Gemini bills the same on both protocols

`gemini-4-neon` reported 109 prompt tokens and `gemini-3.8-flash` 76 through Chat Completions and through native `:generateContent` — identical. No extra block there. The difference is where thinking tokens are reported: native returned `promptTokenCount: 109`, `candidatesTokenCount: 2`, `thoughtsTokenCount: 174`; through Chat Completions the same model returned `completion_tokens: 235` in a run where thinking ran long, folding the thinking into the completion count. Same prompt, but do not compare completion counts across protocols on Gemini.

## What the invisible tokens cost

At Poixe's discounted prices (80% of list), per call and per 1,000 calls:

| Model | Discounted input $/M | Extra tokens | Extra per call | Per 1,000 calls | Share of input billed |
|---|---|---|---|---|---|
| gpt-6.3-astra (Responses) | 6.40 | 296 | $0.001894 | $1.89 | 78.9% |
| gpt-6.2-sol (Responses) | 1.60 | 296 | $0.000474 | $0.47 | 78.9% |
| gpt-5.6-luna (Responses) | 0.16 | 296 | $0.000047 | $0.05 | 78.9% |
| claude-sonnet-5-6 (Messages) | 1.60 | 405 | $0.000648 | $0.65 | 76.8% |
| claude-opus-5-6 (Messages) | 3.20 | 405 | $0.001296 | $1.30 | 76.8% |

For a one-line prompt that overhead dominates the bill. For a 3,000-token prompt it is noise. The problem is you cannot see which regime you are in without reading the usage fields.

## What to do

1. **Budget from the returned `usage`, not from a local tokenizer.** Your tokenizer cannot know what a relay adds.
2. **Log `tools` alongside `usage`.** One extra entry in `tools` explains 296 tokens — and it is silently "on" in every Responses call on the affected models.
3. **Short prompts: prefer Chat Completions.** 79 tokens against 375 for the same text and the same answer.
4. **Claude 5.x: add ~405 tokens per call to your math**, or use Haiku 5.5 / a 4.x model where the block is absent.
5. **Claude: use `/v1/messages`**, not the OpenAI-compatible endpoint.

## Where this ran

`https://api.poixe.com/v1/chat/completions`, `/v1/responses`, `/v1/messages`, and `/v1beta/models/<id>:generateContent`, 2026-12-26 22:08–22:14 CST. 36 calls: 5 GPT models on two protocols, 3 Claude models on Messages, 10 Claude models on a "hi" probe, 2 Claude models on Chat Completions, 2 Gemini models on two protocols, plus repeats. Poixe listed 188 model IDs that evening, bills 80% of list price and tops up from $5.

## Sources

- Poixe AI docs — Text API protocol compatibility, "no protocol conversion": https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe AI docs — Anthropic Messages protocol reference (`usage` example): https://docs.poixe.com/en/api-reference/text-api/anthropic-messages
- Poixe AI docs — OpenAI Responses protocol reference: https://docs.poixe.com/en/api-reference/text-api/openai-responses
- OpenAI API docs — Conversation state: https://developers.openai.com/api/docs/guides/conversation-state
- Anthropic docs — Messages API usage fields: https://platform.claude.com/docs/en/api/messages
- Poixe AI pricing and the public price endpoint: https://poixe.com/pricing
