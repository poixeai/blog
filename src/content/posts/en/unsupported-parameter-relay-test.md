---
title: "Unsupported parameter: what n, stop and frequency_penalty do on 15 models behind one API (December 2026)"
pubDatetime: 2026-12-26T22:25:00Z
modDatetime: 2026-12-26T22:25:00Z
description: "45 requests to api.poixe.com with n=2, stop:[\"END\"] and frequency_penalty/presence_penalty 1.5. n=2 works on six models, 400s on DeepSeek, all four Gemini models and gpt-oss; stop works on eight models, is a 400 on GPT-5.2/5.4/5.5 and is silently ignored by GPT-5.6 Sol and GPT-6.3 Astra; Gemini rejects frequency_penalty with Google's own unknown-field 400."
tags: [api-parameters, chat-completions, api-gateway, openai-api]
draft: false
ogImage: "../../../assets/images/blog/unsupported-parameter-relay-test-cover.png"
---

![Google Cloud docs: generationConfig table with the sampling-parameter warning](../../../assets/images/blog/unsupported-parameter-relay-test-cover.png)

*Google Cloud's GenerationConfig reference, captured 2026-12-27. The red box on the temperature row says Gemini 3.6 Flash and later ignore temperature/topP/topK and return an error for frequencyPenalty/presencePenalty — exactly what we saw on the relay.*

The error message `Unsupported parameter: 'stop' is not supported with this model` has one very specific failure mode: you only see it when the model actually checks. Two of the newest GPT models don't, and that is worse than the 400.

On **December 27, 2026 (06:00–06:20 CST)** we sent three extra parameters to 15 non-Claude models through `https://api.poixe.com/v1/chat/completions`: `n: 2`, `stop: ["END"]`, and `frequency_penalty: 1.5` + `presence_penalty: 1.5`. Four Claude models returned 503 "heavy load" when checked at 06:03 and are excluded. Of the 45 requests, 44 gave a definitive answer; one (`gemini-helium` with `stop`) was a 503.

## The short version

| Parameter | Accepted and applied | Rejected with 400 | Accepted, then ignored |
|---|---|---|---|
| `n: 2` | 6 models (gpt-4o-mini, gpt-4.1-mini, gpt-5.2, gpt-5.4-mini, gpt-5.5, qwen-plus) | DeepSeek v4 Flash/Pro, all 4 Gemini, gpt-oss-120b | **gpt-5.6-sol, gpt-6.3-astra** — 1 choice returned |
| `stop: ["END"]` | 8 models (incl. DeepSeek, Qwen, 3 Gemini) | gpt-5.2, gpt-5.4-mini, gpt-5.5 | **gpt-5.6-sol, gpt-6.3-astra** — "ALPHA END BETA" untouched |
| `frequency_penalty` + `presence_penalty` = 1.5 | 10 models | gpt-5.5, all 4 Gemini | — |

## n = 2

Prompt: "Name one color. Reply with just the word."

- **Two choices (6):** `gpt-4o-mini`, `gpt-4.1-mini`, `gpt-5.2`, `gpt-5.4-mini`, `gpt-5.5`, `qwen-plus`. (`gpt-4o-mini` returned "Azure." and "Azure" — two samples, as expected.)
- **One choice, HTTP 200 (2):** `gpt-5.6-sol` and `gpt-6.3-astra`. No error, no second candidate. If your code loops over `choices[1]`, this is an IndexError in production, not in staging.
- **DeepSeek (2):** 400, `Invalid n value (currently only n = 1 is supported)` with a `request_id`.
- **Gemini (4):** 400, body is a JSON array: `[{"error": {"code": 400, "message": "Multiple candidates is not enabled for this model", "status": "INVALID_ARGUMENT"}}]`.
- **gpt-oss-120b:** 400, `'n' : number must be at most 1`.

Google's docs describe `candidateCount` as a Preview feature on `generateContent` only; the compatibility layer that poixe forwards to reported the feature as disabled for these four IDs. Either way, `n > 1` is not portable.

## stop = ["END"]

Prompt: "Write exactly: ALPHA END BETA"

- **Stop honored (8):** `gpt-4o-mini`, `gpt-4.1-mini`, `deepseek-v4-flash`, `deepseek-v4-pro`, `qwen-plus`, `gemini-3.8-flash`, `gemini-4-neon`, `gemini-3.1-pro-preview` all returned `"ALPHA "` with `finish_reason: "stop"`.
- **400 (3):** `gpt-5.2`, `gpt-5.4-mini`, `gpt-5.5` → `Unsupported parameter: 'stop' is not supported with this model.`, `param: "stop"`, `code: "unsupported_parameter"`.
- **Ignored (2):** `gpt-5.6-sol` and `gpt-6.3-astra` returned 200 with the full `"ALPHA END BETA"`. The stop sequence never fired and never warned.
- **Empty content (1):** `gpt-oss-120b` returned 200 with `content: ""`, `finish_reason: "stop"`, 69 completion tokens including 11 reasoning tokens. The stop string appeared to cut the output during the reasoning phase; a client that only reads `content` gets nothing.
- `gemini-helium`: 503 (heavy load), excluded.

That 5.2, 5.4-mini and 5.5 reject `stop` while 5.6 and 6.3 accept and ignore it is the most misleading split in the table — the check disappeared at the same time.

## frequency_penalty and presence_penalty

Prompt: "Write one short sentence about the sea."

- **200 (10):** every GPT except 5.5, both DeepSeek models, `qwen-plus`, `gpt-oss-120b`, plus the two 5.6/6.3 models (accepted; whether they changed the sampling is not observable from one sample).
- **gpt-5.5 (1):** 400, `param: "presence_penalty"`, `code: "unsupported_parameter"`, message: `With this reasoning effort, omit the listed fields to keep the model's defaults or use {"presence_penalty": 0, "frequency_penalty": 0}.` So 5.5 allows only zeros at its default reasoning effort.
- **All 4 Gemini (4):** 400, JSON array body: `Invalid JSON payload received. Unknown name "frequency_penalty": Cannot find field.` That matches Google's own warning on the GenerationConfig page: for Gemini 3.6 Flash and later, penalization parameters "return an error. Remove these parameters from your requests."

## What this means for client code

1. **Don't infer support from HTTP 200.** GPT-5.6 Sol and GPT-6.3 Astra accept `n`, `stop` and (as we saw in a separate test) `response_format: json_object` without applying any of them. Check `len(choices) == n` and assert your stop token is absent from the content, or test on the exact model ID you deploy.
2. **Stop strings are not a security control.** On 8 of 15 models they work; on three they are a 400; on two they do nothing. If you rely on a sentinel to end structured output, parse and validate instead.
3. **Gemini wants its native field names and no penalties.** Through this endpoint the OpenAI-named `frequency_penalty` is rejected outright; Google's docs say custom sampling values are ignored from 3.6 Flash on and penalties error out.
4. **`gpt-oss-120b` can return an empty string with a 200.** Treat empty content as a failure, not as a valid answer.
5. **Claude was untestable.** Four models returned 503 through the entire 06:00–06:20 window; nothing here says how Anthropic models handle `n`, `stop` or penalties through this path.

Cross-check on the endpoint: `GET https://api.poixe.com/v1/models` returned **188 model IDs** on 2026-12-27; Poixe bills official vendor prices at **8.0 折** (20% off list), top-ups start at **$5**, and the free tier is listed at 57%+ of the catalog. Poixe's docs say the gateway does no protocol conversion, so each 400 above is the upstream provider's own validator replying.

## Sources

- OpenAI Chat Completions API reference (`n`, `stop`, `frequency_penalty`, `presence_penalty`): https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create/
- OpenAI, Reasoning models guide: https://developers.openai.com/api/docs/guides/reasoning
- Google Cloud, Generate content with the Gemini API — GenerationConfig (`candidateCount`, `stopSequences`, penalty warning): https://docs.cloud.google.com/gemini-enterprise-agent-platform/reference/models/inference
- Poixe Docs, compatibility and differences: https://docs.poixe.com/en/api-reference/introduction/differences/overview
- Poixe AI pricing and free tier: https://poixe.com/pricing · https://poixe.com/products/free
- Live tests: 45 requests to `POST https://api.poixe.com/v1/chat/completions` on 2026-12-27 06:00–06:20 CST (15 models × 3 variants; 1 request hit a 503; Claude excluded)
