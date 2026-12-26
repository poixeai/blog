---
title: "temperature 0 is not deterministic: 30 runs, 30 different answers (December 2026)"
pubDatetime: 2026-12-26T13:30:00Z
modDatetime: 2026-12-26T13:30:00Z
description: "temperature 0 not deterministic? I sent one prompt five times to six models through the same API relay: 30 runs, 30 different texts. Short factual questions repeated exactly, seed=42 did not fix the creative ones, Gemini rejected seed with a 400, and the newest GPT models dropped system_fingerprint from the response."
tags: [api-reference, api-relay, testing, temperature, reproducibility]
draft: false
ogImage: "../../../assets/images/blog/temperature-0-determinism-test-cover.png"
---

![Google Cloud Gemini API reference: generationConfig temperature parameter, "A temperature of 0 ... mostly deterministic, but a small amount of variation is still possible"](../../../assets/images/blog/temperature-0-determinism-test-cover.png)

*Google's GenerationConfig reference, screenshot 2026-12-26: even at `0`, "a small amount of variation is still possible" — and for Gemini 3.6 Flash and later, `temperature` is ignored outright.*

Set `temperature: 0` because you want the same answer twice. That is the usual advice, and it is wrong on the two most common APIs.

On December 26, 2026 I sent one prompt to six models through `https://api.poixe.com/v1/chat/completions`, five times per model, with `temperature: 0` and `max_completion_tokens: 500`:

> Write a 3-sentence product description for a stainless steel thermos. No markdown.

Result: **30 runs, 30 different texts.** Not one pair matched. Same API key, same payload, same minute. I then repeated the test with `seed: 42` at `temperature: 0` (three runs) and `seed: 42` at `temperature: 1` (two runs).

## Five runs at temperature 0, per model

| Model | Distinct texts, temp 0 (5 runs) | Distinct, seed 42 + temp 0 (3 runs) | Distinct, seed 42 + temp 1 (2 runs) | Completion tokens (range) |
|---|---|---|---|---|
| gpt-6.3-astra | 5 / 5 | 3 / 3 | 2 / 2 | 60–83 |
| gpt-6.2-sol | 5 / 5 | 3 / 3 | 2 / 2 | 55–86 |
| gpt-5.6-luna | 5 / 5 | 3 / 3 | 2 / 2 | 67–87 |
| deepseek-v4-flash | 5 / 5 | 3 / 3 | 2 / 2 | 119–219 |
| deepseek-v4-pro | 5 / 5 | 3 / 3 | 2 / 2 | 93–179 |
| gemini-4-neon | 5 / 5 | seed rejected (400) | seed rejected (400) | 437–500 |
| qwen3-32b | 3 / 3 (7 × 503) | — | — | 326–357 |
| kimi-k2.6 | 10 / 10 requests 503 | — | — | — |

The outputs differ the way copywriters differ, not randomly garbled: two astra runs scored 0.64 on a character-level similarity ratio — "Keep your drinks hot for hours" versus "Keep drinks hot for hours", same pitch, different words and order.

Two notes on the edges. `kimi-k2.6` never answered (10 × 503 "heavy load"); `qwen3-32b` answered 3 of 10. And `gemini-4-neon` refused `seed` before it even sampled:

```
400 Invalid JSON payload received. Unknown name "seed": Cannot find field.
```

That error comes from Google, not from the relay: the OpenAI-compatible translation does not map `seed` into Gemini's `generationConfig`. Called through the native endpoint (`/v1beta/models/gemini-4-neon:generateContent` with `x-goog-api-key`), the same field is accepted.

## Short answers do repeat — but the bill does not

Before concluding "nothing is reproducible", I ran a second prompt: `What is 17 * 23? Reply with just the number, nothing else.` Three runs per model, `temperature: 0`, no seed.

All 18 answers were `391`. Perfectly stable text.

The token counts were not stable at all: gemini-4-neon spent 47, 171 and 158 completion tokens on the same arithmetic; gpt-6.3-astra 20, 20, 24; deepseek-v4-pro 27, 33, 30. Same answer, 3.6× cost difference between runs. If you are budgeting by measuring one call, you are measuring a random variable.

## What the vendors actually say

Neither vendor promises determinism at 0.

OpenAI's Chat Completions reference describes `temperature` as a dial where lower values "make the output more focused and deterministic" — comparative, not a guarantee — and its `seed` parameter is explicitly "best effort":

> Determinism is not guaranteed, and you should refer to the `system_fingerprint` response parameter to monitor changes in the backend.

Google's Gemini reference is blunter:

> A temperature of `0` means that the highest probability tokens are always selected. In this case, responses for a given prompt are mostly deterministic, but a small amount of variation is still possible.

And for the newest models there is a bigger catch, from the same page:

> For Gemini 3.6 Flash and later models, custom values for sampling parameters (`temperature`, `topP`, and `topK`) aren't supported and are ignored if set.

So on `gemini-4-neon` my `temperature: 0` was probably not applied at all. That matches the data: neon was the most variable model in the test *and* the one whose token count swung hardest.

![Google Cloud Gemini reference: seed parameter — "the model makes a best effort ... Deterministic output isn't guaranteed"](../../../assets/images/blog/temperature-0-determinism-test-2.png)

*The `seed` definition, screenshot 2026-12-26: "best effort", "Deterministic output isn't guaranteed", and changing temperature "can cause variations in the response even when you use the same seed value".*

## seed did not rescue it, and system_fingerprint disappeared

Repeating with `seed: 42` and `temperature: 0` gave three different answers out of three for astra, sol, luna, deepseek-v4-flash and deepseek-v4-pro. On a short factual prompt through Gemini's native endpoint, `seed: 42` did repeat (3 × `2, 3, 5`); on the creative prompt it produced two versions in three runs. Best effort means best effort.

There is a second problem if you wanted to *monitor* drift: OpenAI tells you to watch `system_fingerprint` for backend changes that break determinism. `gpt-4o-mini` still returned one (`fp_12d3b0b987`). The GPT-6.x and GPT-5.6-luna responses did not: the response object's keys were `choices, created, id, model, object, service_tier, usage` — no fingerprint, and the `id` starts with `resp_`, which looks like the relay's upstream call going through the Responses API rather than Chat Completions.

## What to do instead of trusting temperature 0

1. **Test the property you need, not the temperature.** Validate structure (JSON schema, enum, regex), and diff normalised fields rather than whole strings.
2. **Keep "must be identical" answers short.** Where the answer is a single token or number, all six models repeated it. Prose will not.
3. **Gate with numbers, not with hope.** Where `logprobs` is available (4 of 13 models in my companion test through the same relay), reject answers below a logprob threshold instead of assuming `temperature 0` made them reliable.
4. **Do not use `seed` as an idempotency key.** If you need exact replays for tests, pin fixtures (record the response, replay it) or self-host with fixed kernels; a hosted API is a sampled system.
5. **Budget with variance in mind.** Three runs of the same 20-token question varied by 3.6× in completion tokens on gemini-4-neon.

## Where this test ran

All requests went through `https://api.poixe.com/v1/chat/completions` on 2026-12-26 between 21:05 and 21:25 CST; the Gemini-native numbers come from `/v1beta/models/<id>:generateContent`. The temperature table is 88 calls (8 models × 11), plus 18 short-answer calls and 8 native Gemini calls. Poixe AI listed 188 model IDs that evening (Anthropic-style Messages lives on the bare host `https://api.poixe.com`, without `/v1`), bills at 80% of list price and tops up from $5. Nothing here depends on the discount: determinism failures would be identical at full price.

## Sources

- OpenAI Chat Completions reference — `temperature`, `seed` ("best effort"), `system_fingerprint` (checked 2026-12-26): https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create/
- Google Cloud, Generate content with the Gemini API — `temperature` ("mostly deterministic, but a small amount of variation is still possible"), Gemini 3.6+ sampling parameters ignored, `seed` (checked 2026-12-26): https://docs.cloud.google.com/gemini-enterprise-agent-platform/reference/models/inference
- Poixe AI docs (protocols and endpoints): https://docs.poixe.com/en
- Poixe AI pricing (188 models, 8 折, top-up from $5): https://poixe.com/pricing
