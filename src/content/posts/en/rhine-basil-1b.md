---
title: "Rhine AI's Basil 1B: a diffusion language model trained on 89B tokens that decodes 1,185 tokens/s on one H200"
pubDatetime: 2026-12-29T11:10:00Z
modDatetime: 2026-12-29T11:10:00Z
description: "Basil 1B is a 1B-parameter block-diffusion reasoning model from the University of Basel, trained from scratch on 89B tokens and 1,500 H200 hours. It ties Gemma-3-1B on GSM8K/MATH-500/MBPP/HumanEval at up to 1,459 tok/s — and it fails hard on fresh coding problems."
tags: [open-weights, diffusion-lm, small-models, benchmarks, huggingface]
draft: false
ogImage: "../../../assets/images/blog/rhine-basil-1b-cover.png"
---

![Basil 1B homepage: Reasoning first. Most data-efficient. Rhine AI Lab, University of Basel](../../../assets/images/blog/rhine-basil-1b-cover.png)

*Basil 1B's release page: 89B training tokens, 51% average across four benchmarks, 1,185 tok/s on one H200 (captured 2026-12-29).*

Another small open model landed this month, but this one isn't a fine-tune. **Basil 1B** is a 1-billion-parameter *diffusion* language model trained from scratch at the University of Basel's Rhine AI Lab, and media coverage picked it up again on December 29. It's worth a look because it attacks the part of diffusion LMs that has kept them out of production — slow, unstable reasoning — with an extremely small training budget.

## What it is

- **Architecture:** looped block uniform-state diffusion LM, `block_size=32`, 14 physical DiT layers with 4× recurrent looping over layers 2–6. A forward pass runs 29 blocks: a 2-block prelude, a 5-block core reused up to 4 times, and a 7-block coda.
- **Parameters:** 1.00B total (1,000,251,680 in BF16, ~2 GB file); 731.8M excluding untied embeddings and the output head.
- **Training:** from scratch, no pretrained weights anywhere in its lineage — **89B tokens**, about **1,500 H200 GPU-hours** for pretraining and fine-tuning (roughly 1,900 total including ~400 for RL), about 2.0–2.1 × 10²¹ FLOPs.
- **License:** Apache 2.0. Two checkpoints on Hugging Face (`Rhine-AI/basil-1b` and `basil-1b-tsd`), inference code on GitHub (`Rhine-AI-Lab/basil`).

The claim: level with Gemma-3-1B and LLaDA-8B on the same four tasks, after training on **at least 22× fewer tokens**. Lead author Ilija Bogunovic told the university press team they "built Basil from scratch instead of adapting an existing model" — the point was to see how far a tiny compute budget goes when the data is chosen instead of hoarded.

## The numbers

![Basil 1B benchmark cards: GSM8K 71.6%, MATH-500 47.6%, MBPP 37.0%, HumanEval 42.7%, plus a training-tokens vs accuracy scatter plot](../../../assets/images/blog/rhine-basil-1b-2.png)

*The recommended FP8 setting scores 49.71% averaged over all 2,483 questions; the scatter plot puts Basil at 89B training tokens versus 1.7T+ for Gemma-3-1B and LLaDA-8B (captured 2026-12-29).*

| Setting | 4-task average | Speed (1× H200, bs=1) |
| --- | --- | --- |
| Recommended (FP8, gated_of) | 49.71% | 1,185 tok/s |
| Speculative (BF16) | 49.97% | 749 tok/s |
| Peak accuracy (BF16 prefix_eb) | 50.93% | 903 tok/s |
| Fastest (FP8 TSD, self_of) | 47.10% | 1,459 tok/s |

Per-benchmark at the recommended setting: **GSM8K 71.6%** (1,319 questions), **MATH-500 47.6%**, **MBPP 37.0%**, **HumanEval 42.7%**. With continuous batching at batch size 64, throughput reaches **13,460 tok/s** on a single H200 — that's 48.5M tokens an hour, versus 4.27M without batching.

Speed claims in the marketing deserve context. The page says Basil is faster than every other diffusion model it measured (DiffusionGemma-26B 1,171, LLaDA-2.1-mini 840, Uno-0.9B 519, Dream-7B 96 tok/s) and faster than autoregressive models run *without a separate draft model* (Qwen3-1.7B 422–505, Llama-3.2-1B 888). Add a draft model and Llama-3.2-1B with EAGLE-3 hits 1,924 tok/s at 36.5% — Basil wins on accuracy at that speed, but "fastest" depends on what you compare against.

## How you'd run it

`--precision bf16` works on any modern CUDA GPU; `--precision fp8` (float8_e4m3fn static per-tensor, `lm_head` kept in BF16) needs Hopper or Blackwell (SM90+). It supports think mode (reasoning wrapped in a `<think>` block, stripped by the chat template) and no-think mode (the assistant turn is pre-filled with an empty block), plus ChatML-format tool calls.

## The catch: fresh code is still weak

On 175 LiveCodeBench v6 problems with a 2,048-token budget, Basil solved **8.0%** without reasoning and **7.4%** in think mode (Chip Dispatch, 2026-12-29). That's a 1B model trained on 89B tokens: on textbook math it punches at Gemma-3-1B's weight, on problems written last week it doesn't. Also remember every "22× less data" and "level with 8B" framing comes from the lab's own eval run — the weights let you re-check the first, not the second.

Still, 1,185 tok/s on one GPU at Apache 2.0 and $0-ish to self-host is a real research artifact: the first Swiss diffusion reasoning model, and a clean ablation of how much looped depth buys you when tokens are scarce.

## Where Poixe fits

Poixe has no diffusion models: the **188 model IDs** at `https://api.poixe.com/v1/models` on 2026-12-29 contain nothing from Rhine AI Lab, and Poixe only routes hosted chat models, so Basil stays a self-host story. If what you actually want is a cheap small model for math and code through an API, these sit on the same bill at 8折 (list × 0.8):

| Model | List input /1M | List output /1M | After 8折 |
| --- | --- | --- | --- |
| qwen3-8b | $0.08 | $0.27 | $0.064 / $0.216 |
| gpt-oss-20b | $0.10 | $0.50 | $0.08 / $0.40 |
| qwen3-30b-a3b | $0.10 | $0.41 | $0.08 / $0.328 |
| claude-haiku-5-5 | $0.10 | $0.50 | $0.08 / $0.40 |

For comparison: a single H200 running Basil at 1,185 tok/s produces 4.27M tokens an hour. Unless you already own the card, a hosted small model at $0.216 per million output tokens (qwen3-8b after 8折) is going to be cheaper than renting a GPU for a 1B model — so use APIs for bulk traffic and treat Basil as a research artifact to reproduce.

## Sources

- Basil 1B release page — basil.rhinelab.ai (checked 2026-12-29)
- arXiv:2612.37545 — "Basil 1B: Building a Reasoning Diffusion Language Model with Resource-Efficient Training"
- Hugging Face: Rhine-AI/basil-1b (license apache-2.0, created 2026-12-08, 3,720 downloads, 76 likes, checked 2026-12-29)
- GitHub: Rhine-AI-Lab/basil
- University of Basel news, 2026-12-10
- Chip Dispatch, "Basil 1B: Block Diffusion Model Matches 8B Reasoning at 1,419 tok/s", 2026-12-29
- Poixe AI: `/v1/models` (188 IDs, 2026-12-29) and `price_v2` price levels
