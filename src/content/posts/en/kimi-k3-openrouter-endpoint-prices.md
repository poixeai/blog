---
title: "Kimi K3 API pricing: 28 endpoints on OpenRouter from $0.153 to $4.50 input, and only 8 that match Moonshot's list price (December 2026)"
pubDatetime: 2026-12-30T14:20:00Z
modDatetime: 2026-12-30T14:20:00Z
description: "Moonshot's kimi-k3 lists at $3 input / $15 output per million tokens. On 30 December 2026 OpenRouter's endpoint table for the same model returned 28 endpoints across 17 providers, from $0.153 to $4.50 input and $7.50 to $22.50 output. The cheapest input is a 4-bit host with almost no cache discount; the cheapest 1M-in + 1M-out bill is a spot endpoint at $9.00. Here is the ranking, how OpenRouter's Balanced routing actually picks, and where Poixe's 8 折 price lands."
tags: [api-pricing, kimi, kimi-k3, openrouter, moonshot]
draft: false
ogImage: "../../../assets/images/blog/kimi-k3-openrouter-endpoint-prices-cover.png"
---

![OpenRouter's provider table for MoonshotAI Kimi K3](../../../assets/images/blog/kimi-k3-openrouter-endpoint-prices-cover.png)

*OpenRouter's Providers tab for `moonshotai/kimi-k3`, captured 30 December 2026: Balanced routing, 105 tok/s, and the endpoint table sorted by estimated request share.*

If you searched "Kimi K3 API price" and saw **$0.192 per million input tokens**, that number is real but it is one row out of 28. OpenRouter's endpoint API for `moonshotai/kimi-k3` returned **28 endpoints across 17 providers** on 30 December 2026. The input price on that list runs from **$0.153 to $4.50** (a 29x spread), the output price from **$7.50 to $22.50**, and a straight 1M-input + 1M-output bill from **$9.00 to $27.00**. Only eight endpoints match Moonshot's own list price.

## What Moonshot charges

Kimi K3 is the 1,048,576-token-context model on the Kimi API platform. Prices below are from Moonshot's Model Inference Pricing page, read on 30 December 2026:

| Item | Per million tokens |
|---|---|
| Input | $3.00 |
| Output | $15.00 |
| Cached input (cache hit) | $0.30 |
| Cache write, 5-minute TTL | $3.00 |
| Cache write, 1-hour TTL | $6.00 |
| Batch API (kimi-k3 and kimi-k3.1-pro) | 60% of standard |

![Kimi K3 series pricing table on platform.kimi.ai](../../../assets/images/blog/kimi-k3-openrouter-endpoint-prices-2.png)

*Moonshot's Model Inference Pricing page, 30 December 2026. The K3 table also lists kimi-k3.1-pro at $2/$10 and kimi-k3.2-flash at $0.30/$1.20 — the $3/$15 row is the one this article compares.*

So the official answer to "what does Kimi K3 cost" is $18.00 for 1M input + 1M output, with cache reads at one tenth of input.

## The 28 endpoints, ranked by an honest bill

Sorted by 1M input + 1M output at each endpoint's listed price. Quantization is the label OpenRouter returns in the endpoint payload; "not listed" means the provider didn't declare one.

| Provider / tag | Quantization | Input | Cache read | Output | 1M in + 1M out |
|---|---|---|---|---|---|
| Fireworks `fireworks/spot` | not listed | $1.50 | $0.150 | $7.50 | **$9.00** |
| Wafer `wafer/us` | mxfp4 | $0.517 | $0.243 | $10.66 | $11.17 |
| Inferact vLLM `inferact-vllm/us` | not listed | $1.09 | $0.170 | $11.80 | $12.89 |
| Particle AI `particle-ai/mxfp4` | mxfp4 | $2.28 | $0.230 | $11.39 | $13.67 |
| DigitalOcean `digitalocean` | not listed | $2.55 | $0.255 | $12.95 | $15.50 |
| Wafer `wafer` | mxfp4 | $0.192 | $0.182 | $15.90 | $16.09 |
| Wafer `wafer/fast` (priority) | mxfp4 | **$0.153** | $0.152 | $16.00 | $16.15 |
| Sail Research `sail-research/fp4` | fp4 | $0.345 | $0.173 | $16.58 | $16.93 |
| InferenceNet `inference-net/fp4` | fp4 | $1.18 | $0.118 | $15.75 | $16.93 |
| KT `kt/nvfp4` | nvfp4 | $2.00 | $0.200 | $15.00 | $17.00 |
| DeepInfra `deepinfra/mxfp4` | mxfp4 | $2.85 | $0.285 | $14.25 | $17.10 |
| Moonshot AI `moonshotai` | not listed | $3.00 | $0.300 | $15.00 | $18.00 |

The remaining 16 endpoints go up to $4.50 input and $22.50 output (Parasail `fast`, Fireworks `us` and Fireworks `fast` are the top of the range); exactly eight sit at $3.00 / $15.00 — Moonshot AI, Together, Fireworks, Parasail, Modal, BaseTen, River and Amazon Bedrock `us-east-2`.

## Why the cheapest number is not the cheapest bill

**The cheap input rows are 4-bit hosts.** mxfp4, fp4 and nvfp4 are all 4-bit formats, and they are concentrated at the top of the table. The one row that is not a 4-bit host, Fireworks' `spot` endpoint, is a spot-priced SKU — it is the cheapest on both input and output ($9.00 combined) but it is the one to A/B against the official endpoint before trusting it with long agent runs. Quantized hosting is not automatically worse, but you are no longer comparing like with like.

**Cache reads break the ranking.** Moonshot charges $0.30 cached against $3.00 input — 10%. Wafer's $0.192 input row charges $0.182 for cache reads, 95% of input, so a prompt-cached workload that looks like a 15x input discount ends up cheaper on a $3.00 endpoint with a 10% cache price. If your agent re-sends a long system prompt plus repo context on every turn, sort by cache read price, not by input price.

**Output limits differ.** Most endpoints cap `max_completion_tokens` at 943,718, Amazon Bedrock at 128,000, Alibaba at 900,000, BaseTen at 262,144. OpenRouter only routes to providers that can serve the `max_tokens` you asked for, so a large value quietly narrows the pool to the expensive end.

## Balanced routing does not pick the cheapest endpoint

OpenRouter's default routing is "Balanced", and its docs are explicit that it does not compare list price alone: it weighs effective price (after real cache hit rates and token mix), throughput, time to first token, rate limits, reliability, and whether tool calls come back well formed. On the page captured today, Particle AI held 17.6% of requests at $2.28 / $11.39 and Moonshot AI's own endpoint held about 0.2%.

If you want price to dominate, set `provider.sort = "price"` (the `Floor` view on the page); `latency` and `throughput` give the other two modes, and two shortcuts do the same thing — `:floor` and `:nitro`. `provider.only` and `provider.order` pin specific providers. Follow-up turns stay on the same provider while its prompt cache is warm, which is worth remembering before you force a shuffle mid-conversation.

## Where Poixe AI lands

Poixe AI carries `kimi-k3` at a list price of **$2.94 input / $14.71 output** per million tokens, billed at the standard **8 折** (20% off) for a settled price of **$2.352 input / $0.232 cache hit / $11.768 output**. That is **$14.12** for 1M input + 1M output:

- **21.6% below Moonshot's $18.00** for the same model ID, on a platform that speaks OpenAI Chat Completions, OpenAI Responses and Anthropic Messages with one key.
- **5th cheapest of the 28 OpenRouter endpoints** listed above, behind Fireworks' spot SKU and three 4-bit hosts, and ahead of DigitalOcean.
- Not comparable on one dimension: Poixe is a single endpoint with no per-provider, per-quantization or spot choice. If you specifically want the 4-bit Wafer price or a provider pinned in the EU, that is what OpenRouter's routing controls are for.

Poixe's `/v1/models` returned 188 IDs on 30 December 2026, and top-ups start at $5.

## Before you pick a row

1. Pull `/api/v1/models/moonshotai/kimi-k3/endpoints` yourself and quote the date — prices per endpoint moved that far in a single week.
2. Compare on cache-read price if your workload is prompt-cached, on output price if it is generation-heavy.
3. Run your own eval on one 4-bit endpoint before switching production traffic to it.

## Sources

- OpenRouter, [`/api/v1/models/moonshotai/kimi-k3/endpoints`](https://openrouter.ai/api/v1/models/moonshotai/kimi-k3/endpoints) and [Kimi K3 providers page](https://openrouter.ai/moonshotai/kimi-k3/providers) (pulled 2026-12-30; 28 endpoints, 17 providers, quantization labels, cache and context fields)
- OpenRouter docs, [Provider Routing](https://openrouter.ai/docs/features/provider-routing) (accessed 2026-12-30; default routing inputs, `sort` values, `:floor` / `:nitro`, cache-warm stickiness)
- Moonshot AI, [Model Inference Pricing](https://platform.kimi.ai/docs/pricing/chat) (accessed 2026-12-30; kimi-k3 $3/$15, cached input $0.30, 5m/1h cache writes, batch at 60%)
- Poixe AI, [`/v1/models`](https://api.poixe.com/v1/models), [pricing](https://poixe.com/pricing) and price table `backend.poixe.com/api/tool/price_v2` (pulled 2026-12-30; `kimi-k3` list $2.94/$14.71, 8.0 折, 188 IDs, $5 minimum top-up)
