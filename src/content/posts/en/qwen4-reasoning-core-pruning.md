---
title: "A Qwen4-35B model cut to 2.96B still does logic puzzles — but scores 0/69 on the project's own coding test (December 2026)"
pubDatetime: 2026-12-26T15:14:00Z
modDatetime: 2026-12-26T15:14:00Z
description: "Cale's developers removed about 97% of Qwen4-35B-A3B's mixture-of-experts neurons with zero retraining, leaving a 2.96B 'reasoning core' that forgets capitals but still solves logic puzzles. The model cards also show what it fails."
tags: [qwen, open-source, local-llm, model-compression]
draft: false
ogImage: "../../../assets/images/blog/qwen4-reasoning-core-pruning-cover.png"
---

![Hugging Face model card for the 2.96B Qwen4-35B-A3B Reasoning Core](../../../assets/images/blog/qwen4-reasoning-core-pruning-cover.png)

*Hugging Face, `parkingsoman/Qwen4-35B-A3B-3B-Reasoning-Core-BF16`, captured 2026-12-26: 2.961B parameters, 5.65 GB, and the `0/69` line under Known Limits.*

On December 21, a developer posting as [shonu on X](https://x.com/shonuudle/status/2135200646123209096) said the team behind Cale, an open-source local AI runtime, had cut about **97% of the mixture-of-experts (MoE) neurons** out of Alibaba's **Qwen4-35B-A3B** model — and adjusted the remaining weights mathematically instead of retraining. The Decoder [wrote it up on December 26](https://the-decoder.com/researchers-strip-97-of-neurons-from-alibabas-qwen-model-and-find-its-reasoning-core-still-intact/): roughly 2.99 billion parameters left, no fine-tuning, and a smaller model that kept some reasoning while losing world trivia such as capital cities.

The claim is easy to headline and hard to interpret. Two model cards on Hugging Face make it concrete.

## What was actually cut

`Qwen4-35B-A3B` is a 35B-parameter MoE: most of its memory sits in routed expert neurons that only a fraction activate per token. The Cale team selected a small subset that "actually help it think", deleted the rest, and refit the surviving weights — the card describes the method as "zero-SGD geometric pruning + additive recovery Hessian OBS". No gradient training was involved.

The Hugging Face card for the first prototype lists:

- **2.961B parameters** in pure BF16, a single 5.65 GB `.safetensors`, 36 layers
- the parent's **20.5B n-gram PLE table removed entirely**
- Apple M5 Metal: **26.2 tok/s** (59.0 tok/s with a 3-agent swarm), 6.04 GB peak RSS

## The two prototypes, side by side

| | 2.96B (BF16) | 5.9B (MLX) |
|---|---|---|
| Size | 2.961B, 36 layers | 5.90B active, packed sparse MoE |
| On disk / RAM | 5.65 GB single file | ~22.7 GB download (12.8 GB PLE mmap'd), ~9.9 GB RAM |
| Speed | 26.2 tok/s on M5 | ~1.1–1.9 s cold load, 52–60 tok/s on M5 Max |
| Project's own tests | `0/69` strict coding/logic battery | `9/12` V1–V12 (11/12 standalone), `3/6` unseen X1–X6, `11/18` 3-axis |
| Trivia leaks | 0/13 | 0/6 |
| Status | Archived early prototype | Current early prototype, "will certainly still be buggy" |

The 2.96B card is unusually blunt about its own weakness: **Known Limits: "0/69 on strict trace_study coding/logic battery"**. The `0/69` is the number that matters most for anyone planning to run this. The newer 5.9B checkpoint clears 9 of 12 of the project's own logic tasks and 3 of 6 on an unseen holdout, while its card warns it "still loops fairly often" on unfamiliar prompts, trivia and long `<think>` chains, and that it is "NOT the final model".

![Hugging Face model card for the 5.9B MLX Reasoning Core](../../../assets/images/blog/qwen4-reasoning-core-pruning-2.png)

*The newer 5.9B MLX card: 9/12 on V1–V12, plus a warning that it is an early prototype that still loops.*

## What still works

In the tests the team shared, the small core could prove logic contradictions, join CSV tables, and use a calculator to check its own arithmetic. It also became more likely to say "I don't know" instead of inventing an answer — a side effect of losing factual memory. The Decoder's one concrete failure example is telling: in a multi-step web search task the model typed **"127 Celsius"** into the calculator instead of **"127 - 68"**. The code in the GitHub repo "could still use some cleanup", the article adds.

## Why people care about a "reasoning core"

If most of a large MoE is an encyclopedia wrapped around a small reasoning engine, you can strip the encyclopedia and keep the engine — and run it on a laptop. That is the bet. Cale's wider repository is a local runtime for Mac, Windows and Linux that also serves smaller versions of Google's Gemma 3n, and the pruning research is published alongside it. The repo had **555 stars and 71 forks on 2026-12-26** (GitHub API); interest is clearly in the local-model angle.

The honest caveat is sample size. The project's tests are its own; the announcement thread carried no standard public benchmark score, and the model cards themselves label both checkpoints early prototypes. Treat "3B model reasons like a 35B" as a direction to test, not a result.

## Can you call it through an API?

No. Both Hugging Face cards say "this model isn't deployed by any Inference Provider", and the cards are research prototypes with Apache 2.0 weights inherited from `Qwen/Qwen4-35B-A3B`. If you want Qwen models through an API today, Poixe AI still lists the Qwen3 family (`qwen3-235b-a22b`, `qwen3-32b`, `qwen3-30b-a3b` and others) among its 188 model IDs on 2026-12-26, at list price × 0.8 with a $5 minimum top-up and base URL `https://api.poixe.com/v1`. The Qwen4-35B-A3B core is a local-research experiment, not a hosted endpoint.

If you have a 16 GB Apple Silicon machine and patience, the 5.9B card suggests the lower end can run. Otherwise, watch this space: a reasoning core that survives 97% neuron removal is a useful data point about how much of a model is knowledge and how much is procedure — and the `0/69` is the reminder that procedure alone is not a product.

## Sources

- Cale developer thread on X, 2026-12-21: https://x.com/shonuudle/status/2135200646123209096
- The Decoder, 2026-12-26: https://the-decoder.com/researchers-strip-97-of-neurons-from-alibabas-qwen-model-and-find-its-reasoning-core-still-intact/
- GitHub, ParkingSoman/Cale_Experimentation: https://github.com/ParkingSoman/Cale_Experimentation (555 stars / 71 forks via GitHub API, queried 2026-12-26)
- Hugging Face, 2.96B Reasoning Core BF16: https://huggingface.co/parkingsoman/Qwen4-35B-A3B-3B-Reasoning-Core-BF16
- Hugging Face, 5.9B Reasoning Core MLX: https://huggingface.co/parkingsoman/Qwen4-35B-A3B-5.9B-Reasoning-Core-MLX
- Poixe model list and pricing: https://api.poixe.com/v1/models · https://poixe.com/pricing
