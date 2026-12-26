---
title: "previous_response_id through an API relay: 12 GPT models keep state, 7 do not — and two flipped mid-test (December 2026)"
pubDatetime: 2026-12-26T14:35:00Z
modDatetime: 2026-12-26T14:35:00Z
description: "previous_response_id not working on your relay? I sent a codeword to 19 GPT models through api.poixe.com: 12 stored the response and recalled it on the next call, 7 came back with store:false, an injected image_generation tool and 'Unknown'. Two models switched channels ten minutes apart, store:false then 400s, GET /v1/responses/<id> is 404, and every non-GPT model is rejected up front."
tags: [api-reference, api-relay, responses-api, testing]
draft: false
ogImage: "../../../assets/images/blog/previous-response-id-cover.png"
---

![OpenAI API docs: Passing context from the previous response — previous_response_id lets you chain responses and create a threaded conversation](../../../assets/images/blog/previous-response-id-cover.png)

*OpenAI's Conversation state guide, screenshot 2026-12-26: `store: true` plus `previous_response_id` is the official way to skip resending history.*

The Responses API sells one feature Chat Completions does not have: the server remembers the last turn, so `previous_response_id` is enough to continue a conversation. Through a relay you are trusting someone else's proxy to keep that state. On December 26, 2026 I checked whether it does, using `https://api.poixe.com/v1/responses`.

## The test

For each model: a first call, "Remember this code word: PINE-812. Reply OK only.", with `store: true`; a second call, "What was the code word? Reply with just the word.", with `previous_response_id` set to the first response's id; and a control call without it. Then three follow-ups: a fake id, a cross-model id, and `store: false`. One multi-turn chain on `gpt-5.4-mini`.

## Two groups, same endpoint

| Group | Models (19 probed, 4 calls each) | `store` in the response | `tools` injected | Input tokens for "Say OK." |
|---|---|---|---|---|
| Keeps state | gpt-4o-mini, gpt-4o, gpt-5.1, gpt-5.2, gpt-5.4, gpt-5.4-2026-03-05, gpt-5.4-mini, gpt-5.4-nano, gpt-5.4-pro, gpt-5.6, gpt-5.6-luna, gpt-6.2-astra | `true` | none | 9–10 |
| Ignores state | gpt-5.6-terra, gpt-6-sol, gpt-6.1-sol, gpt-6.1-terra, gpt-6.2-sol, gpt-6.3-astra, gpt-6-luna | `false` | 1 (`image_generation`, model `gpt-image-2-codex`) | 305 |

The second group's follow-up returned HTTP 200, answered **"Unknown"**, and came back with `previous_response_id: null`. No error, no warning. Only one of the 28 calls to that group complained:

```
400 store: true is not supported on this proxy. Each response request is independent
```

You do get an error in the other direction. Passing a stateless model's id to a stateful model returns:

```
400 Previous response with id 'resp_0260853c...' was not persisted and cannot be continued with store=true.
    Retry with `store:false` or start a new stored response.
```

![Poixe AI docs: OpenAI Responses protocol example showing previous_response_id null and store true](../../../assets/images/blog/previous-response-id-2.png)

*Poixe's Responses reference sample, screenshot 2026-12-26: `"store": true` and `"previous_response_id": null` — the shape the stateful group returns. The stateless group returns `store: false` plus one tool you never asked for.*

Poixe's own Responses reference sample shows `"store": true`, which is what the stateful half of the table returns. The stateless half is a different upstream proxy that injects an image-generation tool into every request and drops the state.

## Two models changed sides during the test

At 22:06 CST, `gpt-5.6-luna` was on the stateless channel (`store: false`, 316 input tokens) and `gpt-6.1-terra` was stateful (`store: true`, 20 tokens, remembered the codeword). By 22:18 CST they had swapped: `gpt-5.6-luna` came back `store: true` on 14 of 14 calls, `gpt-6.1-terra` returned `store: false` with the image tool on 14 of 14. The table above is a snapshot of that ten-minute window, not a permanent list — which channel a model lands on is decided per request.

## What else the relay does with state

- **`store: false` then continue:** `gpt-5.4-mini` returns 400 `Previous response with id '...' not found.` The id exists, the stored copy does not.
- **Cross-model chains:** `gpt-5.4-mini`'s id passed to `gpt-6.2-sol` returns 200 and is ignored ("Unknown"). `gpt-4o-mini`'s id passed to `gpt-5.4-mini` returns 400 not found. Stored responses are scoped per model, not per account.
- **Bogus id:** a stateful model rejects it (`not found`), a stateless model returns 200 `OK.` and ignores the field.
- **Real chains work:** `gpt-5.4-mini` understood a third turn after a second codeword. Input grew 20 → 46 → 65 tokens while both codewords stayed in context.
- **No retrieve endpoint:** `GET /v1/responses/<id>` returns `404 page not found`, so you cannot inspect or delete a stored response through the relay.
- **Only GPT models are allowed:** `deepseek-v4-flash`, `deepseek-v4-pro`, `gemini-4-neon`, `claude-sonnet-5-6`, `claude-haiku-5-5`, `qwen3-32b`, `kimi-k3` and `gpt-oss-120b` all return `400 Model <id> is not allowed for provider default under relay format openai_responses.` (`grok-4.7` returned 503. `gpt-6.1-sol` returned one 400 before working on the next call.) Poixe's protocol page says the system does not translate between protocols and that Responses is only available when the upstream supports it.

## The tool you did not ask for

The stateless channel adds an `image_generation` tool to every request — 296 input tokens for a five-word prompt, 79% of the billed input. At Poixe's discounted prices (80% of list):

| Model | Input $/M after discount | Extra cost per call | Per 1,000 calls |
|---|---|---|---|
| gpt-6.3-astra | 6.40 | $0.001894 | $1.89 |
| gpt-6.2-sol / gpt-6.1-sol / gpt-6-sol / gpt-5.6-terra | 1.60 | $0.000474 | $0.47 |
| gpt-6.1-terra | 0.80 | $0.000237 | $0.24 |
| gpt-6-luna | 0.08 | $0.000024 | $0.02 |

On Chat Completions, a 60-word prompt on `gpt-6.3-astra` billed 79 prompt tokens with no tool attached; the same prompt on `/v1/responses` billed 375. The 296-token tool only exists on the Responses path.

## How to survive this

1. **Read `response.store` before trusting the id.** If it is `false`, treat the call as stateless and resend history in `input`.
2. **Keep a fallback path.** Wrapping your own history list costs one array; assuming the relay keeps state costs a silent wrong answer.
3. **Do not chain across models**, and do not expect to retrieve a response by id.
4. **Re-check after a deploy or a busy hour.** Two models flipped channels in ten minutes without notice.
5. **Non-GPT models: use Chat Completions or Messages.** Both are available at the same base URL; Responses is not.

## Where this test ran

`https://api.poixe.com/v1/responses`, 2026-12-26 22:03–22:26 CST, about 250 calls across 19 models. Poixe listed 188 model IDs that evening, bills 80% of list price and tops up from $5. The cost table uses `backend.poixe.com/api/tool/price_v2` read the same day.

## Sources

- OpenAI API docs — Conversation state, "Passing context from the previous response" (checked 2026-12-26): https://developers.openai.com/api/docs/guides/conversation-state
- OpenAI API reference — Create a response, `previous_response_id` and `store` (checked 2026-12-26): https://developers.openai.com/api/reference/resources/responses/methods/create
- Poixe AI docs — Text API protocol compatibility ("no protocol conversion"): https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe AI docs — OpenAI Responses protocol example (`"store": true`): https://docs.poixe.com/en/api-reference/text-api/openai-responses
- Poixe AI pricing and the public price endpoint: https://poixe.com/pricing
