---
title: "Qwen API pricing 2026: what qwen3-coder, qwen-max and qwen-turbo cost per 1M tokens"
pubDatetime: 2026-12-18T06:05:00Z
modDatetime: 2026-12-18T06:05:00Z
description: "Alibaba's Qwen prices converted to USD and every model at 8.0 折 on Poixe AI: qwen3-coder-480b, qwen-max, qwen3-235b, qwen-turbo and qwen-long per 1M input/output tokens, plus a working curl call and the free routes."
tags: [qwen, api-pricing, api-gateway, open-weights]
draft: false
ogImage: "../../../assets/images/blog/qwen-api-pricing-2026-cover.png"
---

![Hugging Face model card banner for Qwen3-Coder-480B-A35B-Instruct](../../../assets/images/blog/qwen-api-pricing-2026-cover.png)

*Qwen3-Coder-480B-A35B-Instruct on Hugging Face — the 480B MoE coding model, Apache 2.0. Image: Qwen / Hugging Face.*

Qwen is Alibaba's open-weight model line, and `qwen3-coder-480b-a35b-instruct` is the one people actually put in a coding agent: 480B parameters, 256K native context (extendable to 1M with YaRN), Apache 2.0 weights. This page is the price list: what each Qwen model costs per million tokens on Poixe AI, where the numbers come from, and how to call them with an OpenAI-compatible SDK.

One unit note first. Alibaba bills in CNY on the Bailian platform. Poixe's pricing tab converts those list prices to USD, so the "list" column below is Qwen's official CNY price at the Beijing region divided by roughly 7.3 — and then the platform's **8.0 折** (20% off) comes off that.

## Qwen price list (snapshot 2026-12-18)

USD per 1M tokens, input / output. List = Poixe's pre-discount row, which mirrors Alibaba's Beijing list; Poixe = what you pay with the 8.0 折 discount.

| Model ID | List in / out | Poixe 8.0 折 in / out |
|---|---|---|
| `qwen3-coder-480b-a35b-instruct` | $0.82 / $3.28 | **$0.656 / $2.624** |
| `qwen3-235b-a22b` | $0.27 / $1.10 | $0.216 / $0.88 |
| `qwq-plus` (reasoning) | $0.22 / $0.55 | $0.176 / $0.44 |
| `qwen-max` | $0.33 / $1.32 | $0.264 / $1.056 |
| `qwen3-30b-a3b` | $0.10 / $0.41 | $0.08 / $0.328 |
| `qwen3-8b` | $0.08 / $0.27 | $0.064 / $0.216 |
| `qwen-long` | $0.068 / $0.27 | $0.0544 / $0.216 |
| `qwen-turbo` | $0.04 / $0.08 | $0.032 / $0.064 |

`qwen-max`, `qwen-plus`, `qwen-turbo` and `qwen-long` are the closed, API-only line; `qwen3-*` and `qwq-plus` are the open weights. Every row on the Qwen tab carries the same 8.0 折 badge — there is no per-model multiplier to compare.

## qwen3-coder: the tiered-pricing detail

Alibaba prices Qwen3-Coder in context-length tiers (Beijing, CNY per 1M tokens, input / output):

| Request size | Official price (CNY) |
|---|---|
| ≤ 32K tokens | 6 / 24 |
| 32K–128K tokens | 9 / 36 |
| 128K–200K tokens | 15 / 60 |

Poixe's price page lists one flat row for `qwen3-coder-480b-a35b-instruct` — $0.82 / $3.28, i.e. the ≤32K tier. If you regularly stuff 100K-token contexts into it, check the billing after a session rather than trusting the flat number; long prompts are where tiers bite. Also worth knowing: the open model card says 256K native context and 1M with YaRN, while Bailian's price table stops at 200K, so the upstream serving limit is the one that matters.

![Hugging Face model card for Qwen3-Coder-480B-A35B-Instruct](../../../assets/images/blog/qwen-api-pricing-2026-2.png)

*The Qwen3-Coder model card: 480B params, BF16, `qwen3_moe`, Apache 2.0, 49k downloads last month. Screenshot 2026-12-18.*

## How to call it

Poixe is OpenAI-compatible on the Chat Completions protocol, so the model ID is the only Qwen-specific part:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "qwen3-coder-480b-a35b-instruct",
    "messages": [{"role": "user", "content": "Write a Python script that flattens nested dicts."}]
  }'
```

The same balance also works on the Anthropic Messages and OpenAI Responses endpoints, so one key covers Claude Code, Codex CLI and any OpenAI SDK without swapping accounts. Minimum top-up is $5, and the model list is at `https://api.poixe.com/v1/models`.

## What a session costs

Rough math at the 8.0 折 price. A coding agent run that pushes 2M input tokens (the model reads files, tool output, diffs) and writes 200K output tokens:

- input: 2 × $0.656 = $1.31
- output: 0.2 × $2.624 = $0.52
- total: **about $1.84**

That is the reason Qwen3-Coder keeps showing up in cheap-coding-agent comparisons: a $5 top-up covers roughly two and a half runs of that size. The catch is the same as with every cheap model — context and output tokens are how agents burn budget, not the headline per-token price.

## Free routes

Two different kinds of free worth separating:

- **Alibaba's new-user quota.** The Bailian pricing page lists a free allowance of 1 million tokens for `qwen3-coder-480b-a35b-instruct`, valid for 90 days from activation (Beijing region). It is one-time and region-bound, and the international/Singapore deployment has no free quota.
- **Poixe's free models.** The platform says more than 57% of its catalog can be called free, with per-day request caps; the list and quotas are on `poixe.com/products/free`. That is for validating a client before you top up, not for running an agent all day.

## Before you budget

Prices move with vendor releases and exchange rates, so treat the table as a snapshot: it was read from Poixe's pricing feed on **December 18, 2026**. Confirm the row for your exact model ID on `poixe.com/pricing` before committing a budget, and remember that `qwen3-coder-480b-a35b-instruct` is a different product from `qwen3-coder-plus` (Alibaba's hosted-only tier: 4 元 / 16 元 at ≤32K, rising to 20 元 / 200 元 at 256K–1M), which Poixe does not list.

## Sources

- Poixe AI pricing feed (Qwen tab, snapshot 2026-12-18): https://poixe.com/pricing and https://backend.poixe.com/api/tool/price_v2
- Poixe AI model list: https://api.poixe.com/v1/models
- Poixe AI free models: https://poixe.com/products/free
- Alibaba Cloud Model Studio pricing (qwen3-coder tiers, free quota): https://help.aliyun.com/zh/model-studio/model-pricing
- qwen3-coder-480b-a35b-instruct model page: https://help.aliyun.com/zh/model-studio/qwen3-coder-480b-a35b-instruct
- Qwen3-Coder-480B-A35B-Instruct on Hugging Face (specs, license): https://huggingface.co/Qwen/Qwen3-Coder-480B-A35B-Instruct
- Poixe AI docs (protocols, base URL): https://docs.poixe.com
