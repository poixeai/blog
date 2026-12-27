---
title: "The hidden prompt you never wrote: a one-word 'hi' costs 2 to 303 input tokens depending on the model (December 2026)"
pubDatetime: 2026-12-27T06:35:00Z
modDatetime: 2026-12-27T06:35:00Z
description: "Measured on 30 models through api.poixe.com on 2026-12-27: the same one-word message 'hi' reports prompt_tokens = 2 on Gemini 2.5/3.x, 7 on GPT-5.x, 8 on GPT-4o, 31 on DeepSeek V4 Flash, 84 on DeepSeek V4 Pro and 303 on gpt-5.6-terra. Four repeats per model were identical, yet gpt-5.6-terra flipped to 303 for 2 of 40 calls in one batch, and gpt-6.3-astra billed 309 tokens for the same prompt earlier the same day."
tags: [api-tips, api-gateway, pricing, openai, testing, poixe]
draft: false
ogImage: "../../../assets/images/blog/hidden-prompt-tokens-per-request-cover.png"
---

![Poixe Docs, Compatibility and Differences: "Design principle: minimal invasiveness, no protocol conversion"](../../../assets/images/blog/hidden-prompt-tokens-per-request-cover.png)

*Screenshot: docs.poixe.com, API Reference → Differences from official APIs → Introduction. The relay states it forwards requests natively and does not convert protocols. Captured 2026-12-27.*

You send `"hi"`. One word, one token. The API replies with a `usage` block that says `prompt_tokens: 303`.

On **December 27, 2026 (14:05–14:40 CST)** I sent that same one-word message to 30 model IDs on `api.poixe.com` (`max_completion_tokens: 16`, no system message) and read `usage.prompt_tokens` out of each response. The number is not about your message. It is mostly about the system prompt the upstream attaches before your text ever reaches the model — and the size of that prefix is wildly different per model.

## What "hi" reports

| prompt_tokens | Models |
| :--- | :--- |
| 2 | gemini-2.5-flash-lite, gemini-2.5-flash, gemini-3.5-flash, gemini-3.8-flash, gemini-3.1-pro-preview |
| 7 | gpt-5, gpt-5.2, gpt-5.4-mini, gpt-5.5, gpt-5.6-sol, gpt-6-luna, gpt-6.2-sol, gpt-6.2-astra, gpt-6.3-astra, o3-mini |
| 8 | gpt-4o, gpt-4o-mini, gpt-4.1, gpt-4.1-mini, gpt-4.1-nano |
| 9 | qwen-plus, qwen-max, qwen3-8b |
| 31 | deepseek-v4-flash |
| 35 | gemini-4-neon, gemini-helium |
| 72 | gpt-oss-120b |
| 84 | deepseek-v4-pro |
| 303 | gpt-5.6-terra, gpt-6.1-sol |

Part of the 2-vs-8 gap is honest tokenizer math: OpenAI-style chat templates add a handful of structural tokens, Google's endpoint counts the message content almost alone. Part is not. There is no tokenizer on earth that turns the word "hi" into 295 extra tokens — those came from somewhere upstream, as a prefix you never wrote and cannot delete.

The same probe on an 8-word prompt ("Reply with the single word OK.") gives the arithmetic away: gpt-4o 14, gpt-5 13, gemini-2.5-flash 8, gemini-4-neon 41, deepseek-v4-pro 90, gpt-5.6-terra 309, gpt-6.3-astra 13. Subtract the tiny message and the per-model floor stands out: ~6 extra tokens on GPT-5, ~7 on gpt-4o, ~34 on Gemini 4, ~83 on DeepSeek V4 Pro, ~302 on gpt-5.6-terra.

## It is not even stable within a day

Four repeats per model, back to back, returned identical counts — so this looks like a fixed property while you watch it. Then two things happened.

- **The same ID changed rate between rounds.** An earlier probe today (10:00 CST, from our 188-ID max_tokens sweep) recorded **309** input tokens for the 8-word prompt on `gpt-6.3-astra`, three times in a row. At 14:00 the same prompt on the same ID returned **13**. The hidden prefix on that ID shrank by roughly 296 tokens in four hours.
- **It flipped mid-batch.** In a loop of 40 requests to `gpt-5.6-terra`, the summed `prompt_tokens` came to 872, which is exactly 2 × 303 + 38 × 7. Two calls got the 300-token prefix, thirty-eight did not, same payload, one second apart.

The `poixe-balancer-provider` header was `cli2api` on all of those calls. Whatever decides the prefix lives behind that channel, and it is not something you control from your request.

![Poixe Docs, OpenAI Chat Completions response structure: usage with prompt_tokens "Input tokens consumed"](../../../assets/images/blog/hidden-prompt-tokens-per-request-2.png)

*Screenshot: docs.poixe.com, OpenAI Chat Completions → Response structure → `usage` fields. `prompt_tokens` is documented as "Input tokens consumed"; nothing on the page says a provider may add tokens you did not send. Captured 2026-12-27.*

## What 1,000 tiny calls cost

Using the panel prices at 8 折 (the discount Poixe lists for standard top-ups), `prompt_tokens` and `completion_tokens` from the probe:

| Model | prompt_tokens | completion (reasoning) | Est. per 1,000 "hi" calls |
| :--- | ---: | ---: | ---: |
| gemini-2.5-flash-lite | 2 | 10 | $0.003 |
| qwen-plus | 9 | 12 | $0.003 |
| gpt-4.1-nano | 8 | 9 | $0.004 |
| gpt-4o-mini | 8 | 9 | $0.005 |
| gpt-6-luna | 7 | 13 | $0.006 |
| gemini-2.5-flash | 2 | 9 | $0.018 |
| gpt-oss-120b | 72 | 16 (14) | $0.016 |
| deepseek-v4-flash | 31 | 43 (18) | $0.048 |
| gpt-4o | 8 | 10 | $0.096 |
| gemini-3.5-flash | 2 | 13 | $0.096 |
| gpt-5 | 7 | 16 (16) | $0.135 |
| gemini-helium | 35 | 17 | $0.144 |
| deepseek-v4-pro | 84 | 57 (47) | $0.274 |
| gemini-4-neon | 35 | 16 | $0.276 |
| gpt-6.3-astra | 7 | 13 | $0.461 |
| gpt-6.1-sol | 303 | 13 | $0.589 |
| gpt-5.6-terra | 303 | 13 | $0.610 |

That last row is the point. The same model ID costs **$0.11 per 1,000 tiny calls** when it served the 7-token variant in the same batch, and **$0.61** when it served the 303-token one: a 5.6× swing on identical traffic. Between the cheapest model in the table ($0.003) and gpt-5.6-terra at 303 tokens ($0.610) there is a factor of about 180.

Two more line items hide in the table. **Reasoning tokens are billed as output**: gpt-5 and o3-mini spent all 16 completion tokens thinking about "hi", qwen3-8b 17 of 17, deepseek-v4-pro 47 of 57, deepseek-v4-flash 18 of 43. And **the prefix is charged every single time** — a classifier that labels 500,000 items one request at a time pays that floor half a million times.

This dollar column is arithmetic, not a billing statement: tokens from the response, prices from the public panel × 0.8. I did not reconcile these tiny amounts against `/dashboard/billing/usage` — at fractions of a cent per 1,000 calls the account-level counter is too noisy to confirm.

## Why the relay is not the one adding it

Poixe's own docs describe the design as "minimal invasiveness": the gateway forwards, authenticates, schedules, bills and logs; it does not convert one protocol into another, and upstream calls run on the provider's native protocol. That is consistent with what we see. A 300-token prefix on a `cli2api` channel is what that upstream's endpoint sends with every request — likely an agent-style system prompt or tool preamble from the backend that is behind the ID.

Which means the fix is not a header or a parameter. You cannot strip it, and the relay cannot either without breaking the native protocol the docs promise.

## How to check your own bill before you build on it

1. **Probe first.** Send one message with a single character and read `usage.prompt_tokens`. Do that per model and per channel rather than trusting a price table. The hidden prefix is not on any pricing page.
2. **Batch small items.** The per-request floor repeats; 50 short classification inputs in one message turn 50 × 303 token floors into one.
3. **Price the floor, not the content.** If you are generating titles or labels at volume, the arithmetic is `(hidden + your tokens) × input price` per call. On the numbers above, gpt-5.6-terra costs 180× more per blank request than gemini-2.5-flash-lite — for a task where the model choice rarely matters.
4. **Budget for the flapping.** An ID that reports 7 tokens today can report 303 for a handful of calls in a batch, and a 309-token ID can be a 13-token ID by afternoon. Keep headroom, log `prompt_tokens` per request, and alert on the median moving.
5. **Count the thinking.** On reasoning models a one-word prompt still produced 16 output tokens of reasoning; multiply before you assume "hi is free".

Free `:free` models cost nothing per token (they hit per-minute and per-day caps instead), so if you are smoke-testing a pipeline, they are the cheapest way to keep `prompt_tokens` logging in place without a bill.

## Sources

- Poixe Docs, OpenAI Chat Completions → Response structure (`usage` fields): https://docs.poixe.com/en/api-reference/text-api/openai-completions/overview
- Poixe Docs, Compatibility and Differences Between the Poixe API and Official APIs (minimal invasiveness, no protocol conversion): https://docs.poixe.com/en/api-reference/introduction/differences/overview
- Poixe pricing (list prices used for the 8 折 estimate): https://poixe.com/pricing
- Probe: 30 model IDs × `POST /v1/chat/completions`, prompt "hi", `max_completion_tokens: 16`, 2026-12-27 14:05–14:40 CST; 4 repeats per model for stability; 40-call loop on `gpt-5.6-terra` and 100-call loop on `gpt-6.3-astra`; response headers `poixe-balancer-provider`, `poixe-processed-model`
- Poixe model list: https://api.poixe.com/v1/models (188 IDs, 2026-12-27)
