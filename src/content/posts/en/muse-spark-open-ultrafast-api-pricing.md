---
title: "Muse Spark Open API pricing: Fireworks' Ultra-fast preview costs 2.5x Standard for 3-6x output speed (December 2026)"
pubDatetime: 2026-12-30T18:20:00Z
modDatetime: 2026-12-30T18:20:00Z
description: "Fireworks added a Muse Spark Open Ultra-fast (Preview) row to its serverless price sheet on December 30, 2026: $3.125 input / $0.375 cached / $10.625 output per million tokens, 2.5x the Standard rate for a mode that 'aims for 3-6x generation speed, up to 8x for agentic coding'. The full price table, the model ID, a worked bill, and what the preview does not include."
tags: [meta, api-pricing, fireworks, open-weights, llm-api]
draft: false
ogImage: "../../../assets/images/blog/muse-spark-open-ultrafast-api-pricing-cover.png"
---

![Fireworks serverless pricing table showing Muse Spark Open and Muse Spark Open Ultra-fast (Preview) rows](../../../assets/images/blog/muse-spark-open-ultrafast-api-pricing-cover.png)

*Fireworks' serverless pricing page, captured 2026-12-31. Prices are per 1M tokens in input / cached input / output order. The Ultra-fast row has no Priority or Spot price.*

**Muse Spark Open** is Meta's 816B-parameter open-weight model from October, and on **December 30, 2026** Fireworks put a speed tier on top of it: **Muse Spark Open Ultra-fast (Preview)** at **$3.125 input / $0.375 cached input / $10.625 output per million tokens**. That is exactly **2.5x** the Standard row ($1.25 / $0.15 / $4.25) for a mode Fireworks says "aims for 3-6x generation speed (up to 8x for agentic coding tasks)".

The price sheet is public and short; the interesting part is what the multiplier does and does not buy. Here is the table, the model ID, and a worked bill.

## The full Muse Spark Open price table

Fireworks serverless, per 1M tokens, checked **2026-12-31**:

| Mode | Input | Cached input | Output | vs Standard |
|---|---|---|---|---|
| Spot | $0.625 | $0.075 | $2.125 | — (50% of Standard) |
| **Standard** | **$1.25** | **$0.15** | **$4.25** | baseline |
| Priority | $1.875 | $0.225 | $6.375 | 1.5x |
| **Ultra-fast (Preview)** | **$3.125** | **$0.375** | **$10.625** | 2.5x |

Two things the table does not say out loud:

- **Ultra-fast only exists at Standard-tier terms.** Its Priority and Spot cells are em dashes. There is no cheap version of fast.
- **Spot is half of Standard, not a typo.** Fireworks sells Spot as best-effort capacity for evals, data generation and background jobs at 50% of the Standard rate — so Ultra-fast is **5x Spot**, not 2.5x, if your workload could have waited.

## What "Ultra-fast" actually changes

Fireworks' serverless modes page is explicit: Ultra-fast is "not a different model and the quality of the model remains the same". It is a serving mode; the target is 3-6x generation speed, with up to 8x claimed for agentic coding tasks, and it is selected by changing the model ID:

```
accounts/fireworks/routers/muse-spark-open-ultrafast   # Ultra-fast (Preview)
accounts/fireworks/models/muse-spark-open              # Standard
```

The same page lists four other Ultra-fast previews (DeepSeek V4.1 Flash 1017 and 1214, GLM 5.3 Flash, Kimi K3.1 Pro) and warns that preview models "are under active development, may change quickly, and have their own rate limits". There is no published tokens-per-second number on the pricing page, and no uptime or latency SLA attached to the word "aims".

## The model behind the price

Muse Spark Open shipped **October 15, 2026** from Meta Superintelligence Labs under the **Muse Model License** (free for many developers, limited commercial terms). From the Fireworks model page and Meta's release notes:

| Spec | Muse Spark Open |
|---|---|
| Parameters | 816B total, ~42B active per token (MoE, 8 of 256 experts) |
| Context | 1,048,576 tokens (1M) |
| Inputs | Text and images on Fireworks; Meta lists text, image, video, audio |
| Attention | 3 sliding-window layers (2,048 tokens) per full-attention layer |
| Weights | BF16 ~1.6 TB; NVFP4 ~530-537 GB |
| Licence | Muse Model License |

The Hugging Face repo `meta-models/Muse-Spark-Open-816B-A42B` is gated and showed **8,795 downloads in the last 30 days and 790 likes** when queried on 2026-12-31 — decent for a model whose smallest practical deployment is a four-GPU Blackwell node, and a reminder that this is not a laptop checkpoint.

## Where else you can buy it

The OpenRouter models API on 2026-12-31 lists `meta/muse-spark-open` at **$1.25 input / $0.15 cache read / $4.25 output** with a 1,048,576-token context — identical to Fireworks Standard, because that is the same serverless endpoint underneath.

On Poixe AI, `/v1/models` returned 188 IDs on 2026-12-31, and none of them match muse or spark (`meta-muse-*` IDs are Meta's consumer app models, not the Spark Open weights). If you want to run Muse Spark Open through a single-key relay, Fireworks and OpenRouter are the routes today; if you want to compare it with something on Poixe's sheet, `gpt-6.2-sol` and `claude-sonnet-5-6` both list at $2 / $10 per 1M, which is cheaper input than Ultra-fast and cheaper output than $10.625.

![Fireworks Muse Spark Open model page: 816B total / 42B active MoE, Ready status, created 14 October 2026](../../../assets/images/blog/muse-spark-open-ultrafast-api-pricing-2.png)

*The Fireworks model page for Muse Spark Open, captured 2026-12-31: 816B total / 42B active, MoE routing 8 of 256 experts, US-only serverless capacity with no US-only premium.*

## What a workload actually costs

Two samples, arithmetic done at the 2026-12-31 rates. The first is cache-heavy — 1M input tokens with a 50% cached split, plus 200K output:

| Mode | Bill | vs Standard |
|---|---|---|
| Spot | $0.775 | -50% |
| Standard | $1.550 | — |
| Priority | $2.325 | +50% |
| Ultra-fast | **$3.875** | **+150%** |

And a batch-style job, 5M new input plus 500K output: Spot **$4.19**, Standard **$8.38**, Ultra-fast **$20.94**.

That is the whole trade: Ultra-fast only wins if your wall-clock time is worth more than 2.5x the token bill. For an interactive coding agent where a slow 30-second answer blocks a human, it can be; for CI, evals and bulk generation, Spot at half of Standard dominates.

## The catches

- **Preview tier.** No Priority, no Spot, separate rate limits, and terms that can change. Treat the ID as something to pin behind a config flag.
- **Price is per token, not per second.** Fireworks does not charge by latency, so the 2.5x surcharge is paid on every token whether the speedup shows up on your prompt or not.
- **"Aims for 3-6x" is a target.** The doc is careful with the verb. Your 8x case is agentic coding; a short chat completion with a large prefill may see the Token-Per-Output-Token improvement only in the decode phase.
- **Self-hosting is not the cheap escape.** Meta's own deployment docs put the NVFP4 checkpoint at about 537 GB and recommend a 4-GPU Blackwell node; BF16 is 1.6 TB. That is a capex decision, not a weekend project.
- **Speed work continues on the hardware side.** A PyTorch engineering post dated December 30 reports TLX kernels cutting time-per-output-token by 19-61% on 8x AMD MI350X for the MXFP4 checkpoint versus stock SGLang 1.0.0 — if that lands in managed serving, today's Ultra-fast price may not be tomorrow's.

## Sources

- Fireworks AI, Serverless pricing (checked 2026-12-31): https://docs.fireworks.ai/serverless/pricing
- Fireworks AI, Serverless modes — Ultra-fast definition and model ID table (checked 2026-12-31): https://docs.fireworks.ai/serverless/serverless-modes
- Fireworks AI, Muse Spark Open model page (checked 2026-12-31): https://fireworks.ai/models/fireworks/muse-spark-open
- Meta, "Build with Muse Spark Open" (October 2026): https://developer.meta.com/ai/resources/blog/build-with-muse-spark-open
- Meta, Muse Spark Open deployment docs (BF16/NVFP4 footprint): https://dev.meta.ai/docs/muse-spark-open
- Hugging Face, `meta-models/Muse-Spark-Open-816B-A42B` (downloads and likes via HF API, 2026-12-31): https://huggingface.co/meta-models/Muse-Spark-Open-816B-A42B
- OpenRouter models API, `meta/muse-spark-open` pricing and context (checked 2026-12-31): https://openrouter.ai/api/v1/models
- PyTorch blog, "Faster Muse Spark Open decoding on AMD MI350X with TLX kernels" (2026-12-30): https://pytorch.org/blog/faster-muse-spark-open-decoding-on-amd-mi350x-with-tlx-kernels
- Poixe AI `/v1/models` (188 IDs, 2026-12-31) and pricing: https://api.poixe.com/v1/models · https://poixe.com/pricing
