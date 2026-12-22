---
title: "Hunyuan Hy4 API pricing: $0.834/$2.501 per million, 50% off until December 31, and Hy4 flash at $0.07/$0.281 (December 2026)"
pubDatetime: 2026-12-22T09:15:00Z
modDatetime: 2026-12-22T09:15:00Z
description: "Tencent Cloud prices Hunyuan Hy4 at $0.834 per million input and $2.501 per million output tokens, half price until 23:59:59 on December 31, 2026 Beijing time, after which it doubles. Hy4 flash is $0.07/$0.281 with a 1M context. Hy4.1 flash opened a whitelist beta on December 21 with no API price or model card yet."
tags: [hunyuan, tencent, hy4, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/hunyuan-hy4-api-pricing-cover.png"
---

![tencent/Hy4-Flash model card on Hugging Face, checked 22 December 2026](../../../assets/images/blog/hunyuan-hy4-api-pricing-cover.png)

*The tencent/Hy4-Flash model card on Hugging Face (screenshot 22 December 2026): 220B parameters, Tencent Hy License, 1M context.*

Tencent's Hunyuan team is ending 2026 with three things worth pricing out: the flagship **Hy4** is still at half price until the last minute of the year, the cheaper **Hy4 flash** is live on Tencent Cloud's TokenHub with published rates, and a new **Hy4.1 flash** entered a limited public beta on December 21 with no API price at all.

If you are budgeting API spend for January, the single number to remember is **$0.834 / $2.501 per million tokens** — that is what Hy4 reverts to at 00:00 Beijing time on January 1, 2027.

## What Hy4 and Hy4 flash cost

From Tencent Cloud's model pricing page (page last updated 16 December 2026, read 22 December), per 1M tokens in USD:

| Model | API ID | Input | Output | Cached input |
|---|---|---|---|---|
| Hy4 | `hy4` | $0.834 | $2.501 | $0.042 |
| Hy4 preview (to be discontinued) | `hy4-preview` | $0.834 | $2.501 | $0.042 |
| Hy4 flash | `hy4-flash` | $0.070 | $0.281 | $0.003 |
| Hy3 | `hy3` | $0.132 | $0.528 | $0.033 |

Two notes sit above the table. The first is the discount notice: **from now until 23:59:59 on 31 December 2026 Beijing time (15:59:59 UTC), Hy4 inference is settled at 50% of the list price**. That makes today's effective rate $0.417 input / $1.2505 output / $0.021 cached input. The second is the DeepSeek peak/off-peak rule that applies to the DeepSeek rows on the same page — it does not apply to Hy4, which is flat-rate all day.

Hy4 flash had its own launch discount, but that ended on 30 November 2026. Its $0.070 / $0.281 is the standing price.

## What the December 31 deadline actually costs

Worked at 100K input + 20K output per request:

| Model | Today (22 Dec) | From 1 Jan 2027 |
|---|---|---|
| Hy4 | $0.067 | $0.133 |
| Hy4 flash | $0.013 | $0.013 |
| Hy4, 1M in + 1M out | $1.667 | $3.335 |
| Hy4 flash, 1M in + 1M out | $0.351 | $0.351 |

And at the usual 3:1 input-to-output blend people quote for chat workloads, Hy4 is $0.625 per 1M tokens this month and $1.251 next month, while Hy4 flash is $0.123 either way. Any workload you plan to keep running through January should be budgeted at the list column, not the December one.

## Hy4 vs Hy4 flash: the specs behind the price

![tencent/Hy4 model card on Hugging Face: 774B params, 1M context, Tencent Hy License](../../../assets/images/blog/hunyuan-hy4-api-pricing-2.png)

*The tencent/Hy4 model card on Hugging Face (screenshot 22 December 2026).*

Both are Mixture-of-Experts multimodal models with a 1M-token context, open weights on Hugging Face, and the custom **Tencent Hy License** (not Apache or MIT):

| Spec | Hy4 | Hy4 flash |
|---|---|---|
| Total parameters | 770B (backbone) | 220B (incl. 64B Engram) |
| Active per token | 49B text + 1.23B vision | 11.3B text + 0.43B vision |
| Context | 1M | 1M |
| License | Tencent Hy License | Tencent Hy License |
| Weights | Hugging Face | Hugging Face |

Hy4 flash's model card also claims its KV cache is 1/24 the size of Hy3's and 1/6 of Hy4's. One small discrepancy is worth flagging: Tencent's November 16 launch post described Hy4 flash as **224B** total parameters (including 64B Engram), while the Hugging Face model card says **220B** (155.5B backbone + 63.5B Engram). Neither changes the price; both are vendor numbers.

Tencent's own cost claim on the launch post is that a typical WorkBuddy task on Hy4 flash costs 1/13 of Hy4 Preview, 1/20 of Hy4, and 1/8 of DeepSeek-V4.1-Flash-1017 at Max tier peak pricing. That is an internal WorkIndex benchmark, not an independent test.

## Hy4.1 flash: beta, whitelist, no price

On December 21, Hunyuan's official WeChat account announced **Hy4.1 flash** finished development and opened a public beta **by application only**:

- **How to apply:** fill in the questionnaire and supply a WorkBuddy ID; places are issued in application order. The window closes at noon Beijing time on December 22 (04:00 UTC), per IT之家 and Tencent's notice.
- **Where it runs:** inside WorkBuddy, the model appears as `Hy4 flash dev` and is visible only after approval.
- **What Tencent claims:** "significantly better than Hy4 flash" on everyday office tasks, and "slightly better than Hy4 at 1/12 the cost."
- **What Tencent has not published:** parameter count, context length, benchmark numbers, open weights, or **any API pricing**. It is not in the Tencent Cloud pricing table, and there is no public model ID to call.

So the honest answer to "what does Hy4.1 flash cost" on 22 December is: nobody knows yet, including the API. The claim of 1/12 Hy4's cost is a vendor statement backed by no published table.

## Is Hy4 on Poixe AI?

Not as of 22 December 2026. Poixe's `/v1/models` returned **188 IDs**, and none matched `hy4`, `hy4-flash`, or any Hunyuan model (Tencent's image model is listed as `hy-image-3.5` on Tencent Cloud, but it is not in Poixe's list either).

The closest cheap options on Poixe, with the standard ×0.8 discount applied:

| Poixe model ID | List in / out per 1M | Poixe in / out per 1M | 100K in + 20K out |
|---|---|---|---|
| `doubao-seed-1-6-flash-250615` | $0.020 / $0.200 | $0.016 / $0.160 | $0.005 |
| `deepseek-v4-flash` | $0.299 / $1.194 | $0.239 / $0.955 | $0.043 |
| `qwen3-coder-480b-a35b-instruct` | $0.820 / $3.280 | $0.656 / $2.624 | $0.118 |
| `kimi-k2.7-code` | $0.960 / $3.970 | $0.768 / $3.176 | $0.140 |

Poixe's OpenAI-compatible base is `https://api.poixe.com/v1`, its Anthropic-compatible base is `https://api.poixe.com` (no `/v1`), and top-ups start at $5. If Tencent lists Hy4.1 flash publicly, expect the same 8.0 折 treatment for whatever is onboarded.

## Traps before you migrate

- **The discount is not a price cut.** Hy4 at 50% off ends December 31; a workload that costs $1,667 this month in the 1M + 1M scenario costs $3,335 in January. Model two budgets.
- **Region tables differ.** The Hy4 and Hy4 flash rows appear in the Singapore and Guangzhou tables; the Silicon Valley table on the same page lists only DeepSeek and GLM models. Check the region your TokenHub endpoint uses.
- **Model IDs are lowercase and hyphenated.** The API ID is `hy4-flash`, not the Hugging Face repo name `tencent/Hy4-Flash`. Sending the repo name will fail.
- **License is custom.** "Tencent Hy License" is not an OSI-approved permissive license; read `LICENSE` before shipping weights in a product.
- **"Open weights" ≠ open training.** The cards publish architecture and benchmarks only, all self-reported, with a disclaimer that the base model saw a large amount of synthetic instruction data that can distort few-shot scores.

## FAQ

**How much is Hunyuan Hy4 per million tokens?** List price is $0.834 input and $2.501 output, $0.042 cached input. Until 23:59:59 Beijing time on December 31, 2026 it bills at half: $0.417 / $1.2505.

**Is Hy4 flash cheaper or just smaller?** Cheaper: $0.070 / $0.281, about 9% of Hy4's per-task cost at 100K in + 20K out. It has 12B active parameters against Hy4's 49B, so expect a capability gap, not parity.

**What is the Hy4.1 flash API price?** Not announced. On 22 December it is a whitelist beta inside WorkBuddy with no public API.

**Can I call Hy4 through Poixe AI?** Not on 22 December 2026 — 188 models in `/v1/models`, no Hunyuan Hy4 entry.

## Sources

- [Tencent Cloud: Model pricing (TokenHub)](https://www.tencentcloud.com/document/product/1300/78937) — Hy4/Hy4 flash/Hy3 rates, 50% Hy4 discount notice, page last updated 16 December 2026
- [Hugging Face: tencent/Hy4](https://huggingface.co/tencent/Hy4) and [tencent/Hy4-Flash](https://huggingface.co/tencent/Hy4-flash) — model cards, read 22 December 2026
- [Tencent: Tencent Launches Hy4 flash (16 November 2026)](https://www.tencent.com/tencent-launches-hy4-flash-to-power-high-speed-cost-efficient-ai-deployment-for-everyday-workflows)
- [IT之家: 腾讯混元 Hy4.1 flash 开放公测 (21 December 2026)](https://www.ithome.com/1/045/233.htm)
- [腾讯混元官方公众号: Hy4.1 flash 开放公测 (21 December 2026)](https://mp.weixin.qq.com/s/URURdBeEfEbU5AUZYgT4sw)
- [Poixe AI model list](https://api.poixe.com/v1/models) (188 IDs) and [pricing](https://poixe.com/pricing), checked 22 December 2026
- Related on this blog: [Poixe base URLs explained](/blog/posts/en/poixe-base-url-guide/), [Cheapest LLM API for coding in 2026](/blog/posts/en/cheapest-llm-api-for-coding/)
