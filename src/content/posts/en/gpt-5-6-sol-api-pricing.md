---
title: "GPT-5.6 Sol API pricing: $5/$30 per million, the 272K long-context cliff, and the GPT-6.2 Sol problem (December 2026)"
pubDatetime: 2026-12-21T22:20:00Z
modDatetime: 2026-12-21T22:20:00Z
description: "GPT-5.6 Sol API pricing: $5.00 input / $0.50 cached / $30.00 output per 1M tokens, 1.05M context, $6.25 cache writes. Above 272K input every token is billed 2x input / 1.5x output. Poixe AI's 8.0 折 makes it $4.00/$24.00 — plus the newer GPT-6.2 Sol that costs 2.5x less."
tags: [openai, gpt-5-6-sol, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gpt-5-6-sol-api-pricing-cover.png"
---

![GPT-5.6 Sol model page on OpenAI's API docs showing $5/$30 pricing, a 1,050,000-token context window and 128,000 max output tokens](../../../assets/images/blog/gpt-5-6-sol-api-pricing-cover.png)

*The GPT-5.6 Sol model page on OpenAI's API docs, captured 2026-12-22: $5 input / $30 output per 1M tokens, 1,050,000 context, 128K max output.*

GPT-5.6 Sol is the flagship tier of the GPT-5.6 family, which OpenAI launched on **July 9, 2026**. Model ID `gpt-5.6-sol`; the unsuffixed alias `gpt-5.6` routes straight to it. It is still on the price list in December 2026 at **$5.00 per million input tokens, $0.50 cached input and $30.00 output** — the same headline rate as GPT-5.5, and 2.5x the price of the newer GPT-6.2 Sol.

Below: the official rates, how the 272K long-context rule doubles your bill mid-request, what the same calls cost on Poixe AI at 8.0 折, and why "just use the flagship" is a questionable default now.

## GPT-5.6 Sol pricing: official rates per 1M tokens

| Item | Price | Note |
|---|---:|---|
| Input (≤272K prompt) | $5.00 | standard, includes image input |
| Cached input | $0.50 | 10% of the input rate |
| Cache write, 30-minute retention | $6.25 | 1.25x uncached input |
| Cache write, 12-hour retention | $12.50 | 2.5x uncached input |
| Output | $30.00 | reasoning tokens billed here |
| Long-context input (>272K prompt) | $10.00 | 2x, applied to the whole request |
| Long-context output (>272K prompt) | $45.00 | 1.5x, applied to the whole request |

The threshold is strictly **more than 272,000 input tokens** — and it is not an incremental rate. Once the prompt crosses it, every input and output token in that request is billed at the long rate. OpenAI's pricing page says this explicitly: "Above 272,000 input tokens, Long rates apply to all input and output tokens in that request."

## The 272K cliff, in dollars

Take one turn with a 300K-token prompt and 20K tokens of output:

| | Short rates | Long rates |
|---|---:|---:|
| Input | 300K × $5/M = $1.50 | 300K × $10/M = $3.00 |
| Output | 20K × $30/M = $0.60 | 20K × $45/M = $0.90 |
| Request total | **$2.10** | **$3.90** |

A prompt 28K tokens past the line costs you 86% more on that turn. If you feed large files, this is the number to watch — trimming 30K tokens can be worth more than any discount.

## What the same tokens cost on Poixe AI (8.0 折)

Poixe AI resells the GPT-5.6 family at 8.0 折 of official list price (you pay 80%), from the same single key and OpenAI-compatible endpoint. Prices from Poixe's public `price_v2` feed and `/v1/models` on 2026-12-22:

| Model | Official input / output | Poixe 8.0 折 input / output | Poixe cached input | Official context |
|---|---|---|---|---:|
| `gpt-5.6-sol` (and `gpt-5.6`) | $5.00 / $30.00 | **$4.00 / $24.00** | $0.40 | 1,050,000 |
| `gpt-5.6-terra` | $2.00 / $12.00 | $1.60 / $9.60 | $0.16 | 1,050,000 |
| `gpt-5.6-luna` | $0.20 / $1.20 | $0.16 / $0.96 | $0.016 | 1,050,000 |

Cache writes follow the same 0.8x: $5.00 for the 30-minute write, $10.00 for 12-hour. The Poixe feed carries official list rates before the multiplier, so if you verify it yourself, remember to multiply by the 0.8 level factor — that is where most "the gateway overcharges" claims come from. Poixe lists 186 models as of 2026-12-22, with a $5 minimum top-up. The 272K long-context multipliers in the previous section are OpenAI's own pricing rule; Poixe's feed does not publish a separate long-context line.

## Other service tiers

| Tier | Input | Cached input | Output | When |
|---|---:|---:|---:|---|
| Standard | $5.00 | $0.50 | $30.00 | default |
| Fast (was Priority) | $10.00 | $1.00 | $60.00 | 2x rate, lower latency |
| Batch | $2.50 | $0.25 | $15.00 | async, half rate |
| Flex | $2.50 | $0.25 | $15.00 | slower, cheaper |

Regional processing (data residency) adds 10% for models released on or after March 5, 2026, and FedRAMP adds 10%. Private Inference (alpha) adds 40%.

## Specs and endpoints

- **Context:** 1,050,000 tokens total, up to 922,000 input tokens, 128,000 max output tokens.
- **Knowledge cutoff:** February 16, 2026. Reasoning is billed as output; `reasoning.effort` accepts `none`, `low`, `medium` (default), `high`, `xhigh`, `max`.
- **Modalities:** text and image in, text out.
- **Endpoints:** Chat Completions (`/v1/chat/completions`) and Responses (`/v1/responses`) are supported, plus Batch. Not supported: Realtime, audio, speech, embeddings, image generation, fine-tuning, legacy Completions.

![OpenAI's GPT-5.6 launch hero image](../../../assets/images/blog/gpt-5-6-sol-api-pricing-2.png)

*OpenAI's GPT-5.6 launch art (openai.com/index/gpt-5-6). The family launched 2026-07-09 with Sol, Terra and Luna tiers.*

## The catch: GPT-6.2 Sol is cheaper

This is the part a price table alone won't tell you. On the same December 2026 pricing page:

| Model | Input | Output | Cached input |
|---|---:|---:|---:|
| GPT-5.6 Sol | $5.00 | $30.00 | $0.50 |
| GPT-6.1 Sol | $2.00 | $10.00 | $0.10 |
| GPT-6.2 Sol | $2.00 | $10.00 | $0.10 |
| GPT-6.1 Terra | $1.00 | $5.00 | $0.05 |
| GPT-6.1 Luna | $0.10 | $0.50 | $0.01 |

GPT-6.2 Sol matches GPT-6.1 Sol at $2/$10, with a $0.10 cached input rate. So GPT-5.6 Sol is the July flagship selling at 2.5x the input price and 3x the output price of the current Sol tier. It is worth paying only if you specifically need GPT-5.6 behavior, or you're locked to a benchmark that used it.

Two more traps:

- **The `gpt-5.6` alias is Sol, not the cheap tier.** Code that says `model: "gpt-5.6"` gets billed at $5/$30. If you meant the budget model, say `gpt-5.6-luna`.
- **Don't confuse it with `gpt-5.6-cyber`.** The Cyber variant on OpenAI's price list is $12.50/$75 and limited to Daybreak trusted-access customers; it is not the same model and is not in Poixe's catalog.

And the promo history: OpenAI's launch post carries an editor's note dated **August 21, 2026** saying it "dropped the API and credit pricing of GPT-5.6 Sol by over 20% for the next 3 months." On the pricing page checked 2026-12-22 the Standard rate is $5/$30 again, so don't build a budget on a discount that has rolled off — verify before committing.

## TL;DR

- GPT-5.6 Sol: $5 input / $0.50 cached / $6.25 write / $30 output per 1M tokens, 1.05M context, Feb 16 2026 cutoff.
- Prompt over 272K input tokens → 2x input, 1.5x output on the whole request.
- Poixe AI at 8.0 折: $4.00 / $0.40 / $5.00 / $24.00; Terra $1.60/$9.60; Luna $0.16/$0.96.
- GPT-6.2 Sol is $2/$10 — 2.5–3x cheaper on paper; check it before defaulting to 5.6 Sol.
- `gpt-5.6` alias = Sol. `gpt-5.6-cyber` ($12.50/$75) is a separate trusted-access model.

## Sources

- GPT-5.6 Sol model page — specs, pricing notes, endpoints, reasoning effort: https://developers.openai.com/api/docs/models/gpt-5.6-sol
- OpenAI API pricing — Standard/Fast/Ultrafast/Batch/Flex tables, 272K rule, regional and FedRAMP uplifts, `gpt-5.6-cyber` row: https://developers.openai.com/api/docs/pricing
- GPT-5.6 launch post (July 9, 2026; August 21, 2026 pricing update note): https://openai.com/index/gpt-5-6/
- Poixe AI model list, 186 IDs, checked 2026-12-22: https://api.poixe.com/v1/models
- Poixe AI public price feed (`price_config` + `level_config` 0.8), checked 2026-12-22: https://backend.poixe.com/api/tool/price_v2
- Poixe AI pricing page (8.0 折, $5 minimum top-up): https://poixe.com/pricing
- Poixe AI docs: https://docs.poixe.com/en
