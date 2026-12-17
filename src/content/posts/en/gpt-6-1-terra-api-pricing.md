---
title: "GPT-6.1 Terra API pricing: $1/$5 per 1M tokens, 1.05M context, and when Sol or Luna is the better buy (2026)"
pubDatetime: 2026-12-17T11:10:00Z
modDatetime: 2026-12-17T11:10:00Z
description: "GPT-6.1 Terra is $1.00 input / $0.05 cached input / $5.00 output per million tokens — half the price of GPT-6.1 Sol — with a 1,050,000-token context window and a 272K long-context threshold. Official table, 8.0 折 prices on Poixe AI, endpoints and benchmark claims."
tags: [openai, gpt-6-1-terra, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gpt-6-1-terra-api-pricing-cover.png"
---

![OpenAI GPT-6.1 Terra model page showing $1/$5 pricing, a 1,050,000 token context window and 128,000 max output tokens](../../../assets/images/blog/gpt-6-1-terra-api-pricing-cover.png)

*Screenshot: the GPT-6.1 Terra model page on OpenAI's API docs, captured 2026-12-17.*

GPT-6.1 Terra sits in the second tier of OpenAI's four-tier lineup — below Sol and Astra, above Luna — and it is the tier where the price curve dropped hardest. Standard API pricing is **$1.00 per million input tokens, $0.05 per million cached input tokens and $5.00 per million output tokens**. OpenAI says that is **50% cheaper than both GPT-5.6 Terra and GPT-6.1 Sol**.

Here is the full price structure as published on **December 17, 2026**, the multipliers that change the bill, what the same calls cost on Poixe AI at 8.0 折, and the endpoint rules that trip people up.

## GPT-6.1 Terra pricing: official rates per 1M tokens

| Item | Price | Notes |
|---|---|---|
| Input | $1.00 | standard, prompts ≤272K input tokens |
| Cached input | $0.05 | 5% of the uncached rate |
| Cache write (30m retention) | $1.25 | standard cache write |
| Cache write (12h retention) | $2.50 | long-retention cache write |
| Output | $5.00 | includes reasoning tokens |
| Long-context input (prompt >272K) | $2.00 | 2x, applied to the whole request |
| Long-context output (prompt >272K) | $7.50 | 1.5x, applied to the whole request |

And where Terra sits against its siblings (official standard short-context rates):

| Model | Input | Cached input | Output | Long-context input | Long-context output |
|---|---|---|---|---|---|
| `gpt-6.3-astra` | $8.00 | $0.40 | $40.00 | $16.00 | $60.00 |
| `gpt-6.2-sol` / `gpt-6.1-sol` | $2.00 | $0.10 | $10.00 | $4.00 | $15.00 |
| **`gpt-6.1-terra`** | **$1.00** | **$0.05** | **$5.00** | **$2.00** | **$7.50** |
| `gpt-6-luna` | $0.10 | $0.01 | $0.50 | $0.20 | $0.75 |

## The 272K switch and the real limits

Terra's window is large but the discount is not: the model card lists a **1,050,000-token context window**, **922,000 max input tokens** and **128,000 max output tokens**, and any prompt over **272K input tokens** is billed at 2x input and cache rates with 1.5x output for the *entire* request. A 300K-token prompt therefore costs $0.60 of input ($0.30M × $2.00), not $0.30. Keep long documents under 272K if the price matters, and use cached input for the prefix you reuse.

Other multipliers worth knowing:

- **Batch and Flex are 50% lower** than standard: $0.50 input / $2.50 output per million.
- **Background completion windows** are in public beta for GPT-6.1 Terra at 30% below standard for a 2-hour window ($0.70 / $3.50) and 40% below for an 8-hour window ($0.60 / $3.00).
- **Fast mode is 2x** standard ($2.00 / $10.00), and regional processing adds **10%** where available.

## What GPT-6.1 Terra costs on Poixe AI (8.0 折)

Poixe AI computes the official cost from the vendor's token prices and then applies the platform discount, currently **8.0 折** (official × 0.8):

| Row | Official in / out | Poixe AI in / out | Poixe cached input |
|---|---|---|---|
| `gpt-6.1-terra` | $1.00 / $5.00 | $0.80 / $4.00 | $0.04 |
| `gpt-6.1-terra` (prompt >272K) | $2.00 / $7.50 | $1.60 / $6.00 | $0.08 |
| `gpt-6.1-sol` | $2.00 / $10.00 | $1.60 / $8.00 | $0.08 |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 | $0.32 |
| `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 | $0.01 |

Worked examples at the short-context rates:

- **100K input + 10K output**: official $0.10 + $0.05 = **$0.15**; on Poixe **$0.12**.
- **1M input + 200K output**: official $1.00 + $1.00 = **$2.00**; on Poixe **$1.60** — half of what the same volume costs on GPT-6.1 Sol ($3.20) and a twelfth of GPT-6.3 Astra ($12.80).

`https://api.poixe.com/v1/models` returned **186 models** on December 17, 2026 and includes `gpt-6.1-terra`. The base URL is `https://api.poixe.com/v1`, the minimum top-up is **$5**, and requests time out at 120 seconds.

## Endpoints and capabilities

- **Chat Completions and Responses are both supported**, and so is Batch. Tool calling, however, **requires the Responses API** — that is where web search, file search, computer use, code interpreter, MCP and `apply_patch` live.
- `reasoning.effort` accepts `none`, `low`, `medium` (default), `high`, `xhigh` and `max`, and reasoning tokens are billed as output.
- Input is text and image; output is text only (no audio, no video). Knowledge cutoff: **June 1, 2026**.
- Structured outputs, function calling, streaming and prompt caching are supported; fine-tuning and predicted outputs are not.

## What OpenAI claims on benchmarks

These are vendor numbers from the launch post, so treat them as directional:

- **Terminal-Bench 4.0** (command-line coding agents): Terra solves **50.3%** of tasks at maximum reasoning effort, more than double GPT-5.6 Terra's published **21.5%**. OpenAI still says Sol or Astra is the better choice for the hardest coding work.
- **Agents' Last Exam** (professional computer-use tasks): at medium effort Terra scores **15 percentage points higher** than GPT-5.6 Terra at roughly one-third the cost, and performs "on par with GPT-6 Astra at only one-tenth its price per token".
- On OpenAI's internal benchmark of error-inducing prompts, the error rate at low effort fell from **53.6%** with GPT-5.6 Terra to **16.7%** with Terra, and to **4.3%** at maximum effort.

## Terra vs Sol vs Luna: how to pick

| Job | Model | Poixe AI price (in / out) |
|---|---|---|
| High-volume classification, extraction, drafting | `gpt-6-luna` | $0.08 / $0.40 |
| Computer use, visual reasoning, most coding agents | `gpt-6.1-terra` | $0.80 / $4.00 |
| Hard coding, long agent runs where quality matters | `gpt-6.1-sol` | $1.60 / $8.00 |
| Frontier reasoning, last-resort tasks | `gpt-6.3-astra` | $6.40 / $32.00 |

Pricing moves with each release, so this is a snapshot from **December 17, 2026**. Check the current row on [poixe.com/pricing](https://poixe.com/pricing) before you budget.

## Sources

- GPT-6.1 Terra model page (pricing, context, endpoints, features): https://developers.openai.com/api/docs/models/gpt-6.1-terra
- OpenAI API pricing (standard, batch, flex, fast): https://developers.openai.com/api/docs/pricing
- Launch post, "Introducing GPT-6.1 Terra": https://openai.com/index/introducing-gpt-6-1-terra/
- OpenAI model release notes (Terra rollout, Oct 26, 2026): https://help.openai.com/en/articles/9624314-model-release-notes
- Poixe AI billing docs: https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe AI pricing page: https://poixe.com/pricing
- Poixe AI model list: https://api.poixe.com/v1/models (186 models, checked 2026-12-17)
