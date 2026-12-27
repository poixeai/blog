---
title: "Qwen4-Max API pricing: $1.50/$4.50 per 1M tokens, 1M context, and the cheaper routes (2026)"
pubDatetime: 2026-12-27T21:05:00Z
modDatetime: 2026-12-27T21:05:00Z
description: "Alibaba lists qwen4-max at $1.50 in / $4.50 out per 1M tokens on International, $1.413/$4.24 on Global, with cached input at $0.075 and a 1M context. Cache math, free quota, the call code, and the Poixe Qwen prices next to it."
tags: [qwen, api-pricing, alibaba, model-pricing, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/qwen4-max-api-pricing-cover.png"
---

![Qwen4 launch poster from the Alibaba Cloud blog](../../../assets/images/blog/qwen4-max-api-pricing-cover.png)

*The Qwen4 launch graphic on Alibaba Cloud's announcement post, November 16, 2026.*

Qwen4-Max went live on November 16, 2026 as Alibaba's flagship: 2.4 trillion total parameters, 71 billion active per token, native image and video input, and a 1,000,000-token context. If you are the person holding the API bill, four numbers matter more than any benchmark: the model ID is `qwen4-max`, input is **$1.50 per million tokens**, output is **$4.50**, and thinking is on by default. Everything below comes from Alibaba Cloud Model Studio's `qwen4-max` docs (page updated 2026-12-11), the Qwen4 explicit-cache page, Alibaba's launch post, and the OpenRouter and DeepInfra model APIs checked on 2026-12-28.

## qwen4-max in one table

| Item | qwen4-max |
| :--- | :--- |
| Model ID | `qwen4-max` (`qwen4-max-preview` is retired and now routes here at the standard rate) |
| Parameters | 2.4T total / 71B active, sparse MoE |
| Context | 1,000,000 tokens; max input 991,808 (983,616 in thinking mode) |
| Max output | 131,072 (non-thinking) / 262,144 (thinking) |
| Input | Text, image, video |
| Thinking | On by default (`enable_thinking: true`), `reasoning_effort` low/high/xhigh, default high, `thinking_budget` 131,072 |
| Protocols | OpenAI Chat Completions, OpenAI Responses, Anthropic Messages, DashScope |
| Cache | Explicit breakpoints (5m/1h TTL) and implicit |
| Weights | Closed |

## Price by deployment scope

| Scope | Input / 1M | Output / 1M | Notes |
| :--- | ---: | ---: | :--- |
| International (Singapore tab) | $1.50 | $4.50 | 1M free tokens, valid 90 days |
| Global | $1.413 | $4.24 | ~6% below International list |
| Batch File | $0.707 | $2.12 | half price, file API only |

![Qwen4-Max vs Qwen3.8-Max on Alibaba's Work360 benchmark](../../../assets/images/blog/qwen4-max-api-pricing-2.webp)

*Alibaba's Work360 chart: overall 52.69 for Qwen4-Max against 47.74 for Qwen3.8-Max, vendor-reported.*

Two details that surprise people. First, this is a **single tier for the whole 0–1M input range** — no long-prompt surcharge. Second, thinking tokens are billed as output tokens, so a "thinking: high" answer at $4.50/M can cost more than the question. Against its predecessor Qwen3.8-Max ($2.00/$6.00 International, $1.65/$4.951 Global) that is a 25% cut at list price; Alibaba also claims Work360 tasks run 35% fewer tokens and about 60% cheaper per task.

## Cache math worth doing

Alibaba's explicit-cache page gives Qwen4-series ratios, not dollar figures: cache **write at 5m is ~125% of the input price** (about $1.875/M at list) and **1h is ~200%** (about $3.00/M); cached input reads are billed at the context-cache rate, which Alibaba's launch post lists as **$0.075 per million** for implicit cache hits. A prefix must be at least 1,024 tokens to cache, a request keeps at most 4 breakpoints, each breakpoint looks back 20 content blocks, and TTL only applies to explicit caching.

So one reuse pays off: write $1.875 + hit $0.075 = $1.95, versus $3.00 for sending the same 1M-token prefix twice. If a prefix is only used once, the write costs you $0.375 more than not caching.

## Calling it

```bash
curl https://<workspace>.ap-southeast-1.maas.aliyuncs.com/compatible-mode/v1/chat/completions \
  -H "Authorization: Bearer $DASHSCOPE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"qwen4-max","messages":[{"role":"user","content":"Explain MoE routing in two sentences."}],
       "enable_thinking":false,"max_completion_tokens":512}'
```

Anthropic Messages is supported too; there, effort is set as `output_config.effort` (low/high/xhigh) and `medium`/`max` are mapped upward to `high`/`xhigh`.

## Where the same model costs less

| Route | Input / 1M | Output / 1M | Checked |
| :--- | ---: | ---: | :--- |
| Alibaba list, International | $1.50 | $4.50 | 2026-12-28 |
| Alibaba, Global scope | $1.413 | $4.24 | 2026-12-28 |
| OpenRouter `qwen/qwen4-max` | $1.425 | $4.275 | 2026-12-28 |
| DeepInfra | $1.413 | $4.24 (cached $0.071) | 2026-12-28 |

OpenRouter's `qwen/qwen4-max` entry lists 1,000,000 context and caps output at 131,072; cache read is $0.07125/M and 5m cache write $1.78125/M.

One honest gap: **`qwen4-max` is not on Poixe**. Pulling `/v1/models` on 2026-12-28 returned 188 IDs and zero containing `qwen4`. What Poixe does carry is the older Qwen line at 80% of list with a $5 minimum top-up, and those numbers are in another league:

| Model ID | List in/out | Poixe at 8折 (20% off) |
| :--- | ---: | ---: |
| `qwen-max` | $0.33 / $1.32 | $0.264 / $1.056 |
| `qwen-plus` | $0.11 / $0.27 | $0.088 / $0.216 |
| `qwen-turbo` | $0.04 / $0.08 | $0.032 / $0.064 |
| `qwen3-coder-480b-a35b-instruct` | $0.82 / $3.28 | $0.656 / $2.624 |

If you only need "good enough" text at low cost, `qwen-max` through `https://api.poixe.com/v1` is a tenth of Qwen4-Max's output price. If you need the 1M-context multimodal flagship, you pay Alibaba's list.

## The catches

- **Preview is gone.** `qwen4-max-preview` no longer gets the preview discount; the ID silently resolves to `qwen4-max` at full price.
- **Thinking is on by default.** Leave `max_completion_tokens` unset in thinking mode and the default is 262,144 tokens of headroom at $4.50/M. Set `enable_thinking: false` or cap output when you don't need it.
- **"1M context" is three numbers.** Context 1,000,000, max input 991,808 (983,616 thinking), max output 131,072 or 262,144.
- **Rate limits differ by scope.** Global allows 30,000 RPM / 5M TPM; the Virginia scope is 15,000 / 3M.
- **Weights stay closed.** Qwen says open-weight Qwen4 models are coming; as of today only the API version exists.

## Sources

- Alibaba Cloud Model Studio, qwen4-max (pricing, limits, defaults, updated 2026-12-11): https://www.alibabacloud.com/help/en/model-studio/qwen4-max
- Explicit cache for Qwen4 series (billing ratios, 1,024-token minimum): https://www.alibabacloud.com/help/en/model-studio/explicit-cache-qwen4
- Alibaba Cloud Model Studio, qwen3.8-max pricing: https://www.alibabacloud.com/help/en/model-studio/qwen3-8-max
- Alibaba Cloud blog, "Alibaba Unveils Qwen4-Max" (2026-11-16, $0.075 cache hit, Work360 claims): https://www.alibabacloud.com/blog/alibaba-unveils-qwen4-max-new-ai-teammate-for-work-creativity-and-discovery_603783
- OpenRouter model list (price, context, max output): https://openrouter.ai/api/v1/models
- DeepInfra Qwen4-Max: https://deepinfra.com/Qwen/Qwen4-Max
- Poixe: https://poixe.com/pricing · https://docs.poixe.com · `GET https://api.poixe.com/v1/models` (188 IDs, 2026-12-28)
