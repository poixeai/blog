---
title: "logprobs through an API relay: 13 models tested, 4 returned probabilities, Gemini answered 400 (December 2026)"
pubDatetime: 2026-12-26T13:30:00Z
modDatetime: 2026-12-26T13:30:00Z
description: "logprobs not working? I sent the same logprobs: true request to 13 models through one API relay. Only gpt-4o-mini, gpt-5.4-mini, deepseek-v4-flash and deepseek-v4-pro returned token probabilities. GPT-6.3 Astra and GPT-6.2 Sol returned 200 with no logprobs field, GPT-5.4-mini caps top_logprobs at 5, and Gemini rejects the parameter on both endpoints with a 400."
tags: [api-reference, api-relay, testing, logprobs, structured-output]
draft: false
ogImage: "../../../assets/images/blog/logprobs-api-test-cover.png"
---

![Google Cloud Gemini reference: logprobs parameter, range 1-20, "You must enable responseLogprobs", deprecated for Gemini 3.x models](../../../assets/images/blog/logprobs-api-test-cover.png)

*Google's GenerationConfig reference, screenshot 2026-12-26: Gemini wants `responseLogprobs` plus `logprobs` (1–20), and both are marked deprecated for Gemini 3.x models.*

`logprobs` is the only honest way to ask a model "how sure are you?" — the API returns the probability it assigned to each emitted token. In practice the answer depends entirely on which model you call, and on whether the relay in the middle bothers to pass the field through.

On 2026-12-26, between 21:10 and 21:25 CST, I sent the same four requests to 13 models on `https://api.poixe.com/v1/chat/completions`:

> Reply with exactly one word: the color of a ripe banana.

with `max_completion_tokens: 30` and four parameter shapes: `logprobs: true` + `top_logprobs: 3`; `logprobs: true` alone; `top_logprobs: 3` alone; and `logprobs: true` + `top_logprobs: 25` as an out-of-range probe.

## Which models actually return logprobs

| Model | `logprobs: true` | Tokens in `logprobs.content` | `top_logprobs` ceiling | Notes |
|---|---|---|---|---|
| gpt-4o-mini | returns | 2 (`Yellow`, `.`) | 20 | keys: `content`, `refusal` |
| gpt-5.4-mini | returns | 1 (`Yellow`) | **5** | logprob −0.201 |
| deepseek-v4-flash | returns | 1 | 20 | keys: `content`, `reasoning_content` |
| deepseek-v4-pro | returns | 1 | 20 | logprob −0.001 |
| gpt-6.3-astra | **no field** | — | not enforced | 200, no `logprobs` in choice |
| gpt-6.2-sol | **no field** | — | not enforced | 200, no `logprobs` in choice |
| gpt-5.6-luna | **no field** | — | not enforced | 200, no `logprobs` in choice |
| gemini-4-neon | 400 | — | — | Google: Unknown name `logprobs` |
| gemini-3.8-flash | 400 | — | — | same |
| qwen3-32b | unavailable | — | — | 3 × 503, 1 empty 200 |
| kimi-k2.6, claude-haiku-5-5, claude-sonnet-5-6 | unavailable | — | — | 4 × 503 each ("heavy load") |

Four of thirteen returned data. That is the whole test in one line, but the failure modes behind it are worth knowing, because each one looks like a different bug when it hits you at 2 a.m.

## The silent failure: 200 OK, no logprobs

The three newest GPT models — `gpt-6.3-astra`, `gpt-6.2-sol`, `gpt-5.6-luna` — accepted `logprobs` and `top_logprobs`, returned HTTP 200 and a normal answer, and simply left the `logprobs` key out of the choice. The choice had `finish_reason`, `index`, `message`, `native_finish_reason`; the message carried `reasoning_content: null` and `tool_calls: null`. The response `id` starts with `resp_`, which looks like the relay's upstream call is a Responses-API request, where Chat Completions' `logprobs` does not exist — so the parameter is dropped rather than rejected.

If you only check `response.status_code == 200`, you will never notice. Code that assumes `choices[0]["logprobs"]["content"][0]["logprob"]` will throw a `TypeError` instead, and the bug report will say "logprobs is None" — not "the model does not support it".

It is also intermittent. `gpt-5.6-luna` returned `400 Unsupported parameter: 'logprobs' is not supported with this model.` once when I sent `logprobs` without a temperature, then returned 200 (with no field) on the next identical call. `gpt-6.2-sol` returned a 400 once that mentioned reasoning effort and told me to keep the default `temperature: 1`. Same payload, one minute apart. When a relay pools several upstream channels, capability depends on which channel answers.

## The loud failure: Gemini rejects the field on both endpoints

`gemini-4-neon` and `gemini-3.8-flash` fail differently — Google's own validation rejects the request before generation:

```
400 Invalid JSON payload received. Unknown name "logprobs": Cannot find field.
400 Invalid JSON payload received. Unknown name "top_logprobs": Cannot find field.
```

That happens on the OpenAI-compatible endpoint, where the relay forwards the fields as-is. Gemini does have logprobs in its own API (`generationConfig.responseLogprobs: true` plus `generationConfig.logprobs: 1..20`, returned as `candidate.logprobsResult`), so I tried the native route on `https://api.poixe.com/v1beta/models/gemini-4-neon:generateContent`:

```
400 "Logprobs is not enabled for this model", status INVALID_ARGUMENT
```

So on this relay, Gemini gives you no token probabilities by either path. Google's own documentation adds that both fields are deprecated for Gemini 3.x models and "will soon be completely deprecated".

![Google Cloud Gemini reference: responseLogprobs parameter, "You must enable responseLogprobs to use this parameter", deprecated for Gemini 3.x](../../../assets/images/blog/logprobs-api-test-2.png)

*`responseLogprobs` is the switch Gemini wants before `logprobs` works — and both carry a deprecation warning for Gemini 3.x.*

## The error strings, which differ per vendor

Useful if you are writing a fallback:

- **OpenAI (gpt-4o-mini, gpt-5.4-mini)** — `top_logprobs` without `logprobs`: `The 'top_logprobs' parameter is only allowed when 'logprobs' is enabled.` Above the ceiling: `Invalid value for 'top_logprobs': must be less than or equal to 20.` — but on `gpt-5.4-mini` the same request says `must be less than or equal to 5.` So the documented "0 to 20" is model-dependent in practice.
- **DeepSeek (v4-flash, v4-pro)** — `top_logprobs` without `logprobs`: `logprobs must be set to true if top_logprobs is used.` Above the ceiling: `Invalid top_logprobs value, the valid range of top_logprobs is [0, 20].`
- **Gemini** — the JSON payload errors quoted above; they come from Google's API, not from the relay.

One more shape difference: OpenAI puts `content` and `refusal` arrays inside `logprobs`; DeepSeek uses `content` and `reasoning_content`. If you care about the probability of the visible answer, read `content`; DeepSeek's reasoning tokens have their own array, which OpenAI-style parsers will not look for.

## Anthropic and the rest

`claude-haiku-5-5`, `claude-sonnet-5-6` and `kimi-k2.6` returned 503 "This model is currently under heavy load" on all four requests during the test window, so I have no measurement for them. Separately, Anthropic's Messages API create reference lists no `logprobs` parameter at all (checked 2026-12-26) — Claude's confidence numbers are not something you can request there. `qwen3-32b` returned one empty 200 and three 503s; nothing usable.

## How to use it when it works

```python
choice = resp["choices"][0]
lp = choice.get("logprobs")
if not lp or not lp.get("content"):
    # model or route does not support logprobs — fall back
    ...
tokens = lp["content"]
avg = sum(t["logprob"] for t in tokens) / len(tokens)   # <= 0
p_avg = math.exp(avg)                                    # 0..1
```

Three practical uses: reject an answer when the mean logprob is below a threshold you calibrated on labelled samples; route by confidence (answer directly vs escalate to a larger model); and compare two prompts or two models without a human grader. Two caveats from this test: logprob values are not comparable across vendors (`gpt-5.4-mini` gave −0.201 for `Yellow`, DeepSeek gave −0.001), and for the models that return no field there is no way to get the number short of asking the model to self-report — which is not the same measurement.

## Where this test ran

52 requests on `https://api.poixe.com/v1/chat/completions` plus two Gemini-native calls, on 2026-12-26, 21:10–21:25 CST. Poixe AI listed 188 model IDs that evening, bills 8 折 on list price, and tops up from $5. The logprobs field itself is free — what it costs you is the extra tokens in the response body.

## Sources

- OpenAI Chat Completions reference — `logprobs` ("whether to return log probabilities of the output tokens"), `top_logprobs` (0–20, `logprobs` must be true), response shape `{content, refusal}` (checked 2026-12-26): https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create/
- Google Cloud, Generate content with the Gemini API — `responseLogprobs`, `logprobs` (1–20), deprecation on Gemini 3.x (checked 2026-12-26): https://docs.cloud.google.com/gemini-enterprise-agent-platform/reference/models/inference
- DeepSeek API reference, Chat Completions — `logprobs`, `top_logprobs` (0–20) (checked 2026-12-26): https://api-docs.deepseek.com/api/create-chat-completion
- Anthropic Messages API reference (no `logprobs` parameter, checked 2026-12-26): https://platform.claude.com/docs/en/api/messages/create
- Poixe AI docs (protocols and endpoints): https://docs.poixe.com/en
- Poixe AI pricing (188 models, 8 折, top-up from $5): https://poixe.com/pricing
