---
title: "Marlin-4B: a 2.6 GB local model that claims to beat Mistral Small 24B — how to run it free with Ollama (December 2026)"
pubDatetime: 2026-12-29T18:15:00Z
modDatetime: 2026-12-29T18:15:00Z
description: "Marlin-4B is a Qwen3.5-4B fine-tune from Simeron Technologies that ships as a 2.6 GB Q4_K_M GGUF, averages 66.0% across six exams and runs at 114.9 tok/s on an Apple M4 Max. The Ollama and llama.cpp commands, the benchmark table, what the claim leaves out, and what a 4B model costs through an API instead."
tags: [local-llm, open-weights, ollama, llama-cpp, model-release]
draft: false
ogImage: "../../../assets/images/blog/marlin-4b-local-model-cover.png"
---

![The simeronAI/marlin GitHub repository, showing 79 stars and the initial release commit](../../../assets/images/blog/marlin-4b-local-model-cover.png)

*The `simeronAI/marlin` repo on GitHub, captured 2026-12-30 (79 stars, one commit, Apache-2.0).*

A 2.6 GB model that out-scores a 24B one is the kind of claim that lands on Hacker News fast. **Marlin-4B**, published by Simeron Technologies (Konstantinos Sarantinos and Gregory Sarantinos) on December 29, 2026, made that claim and hit the front page the same day. The repo is eight days old, the model card went up on Hugging Face on December 29, and the paper is [arXiv:2612.39723](https://arxiv.org/abs/2612.39723).

Short version: it is a real download, it runs on a laptop, the benchmarks are self-reported, and the thing it actually wins is **speed per point of accuracy**, not the top score.

## What Marlin-4B is

Marlin is a family around one idea: *parameter-free recurrent KV memory for looped language models*. Instead of adding layers or a bigger head, it reuses the input embedding table: after the forward pass, intermediate states are projected back onto `E_in` with top-k soft decoding and RMS matching, then written as latent slots right after the BOS token. The result is a model that "thinks" inside a fixed budget (`B=512` slots) and then prints a short answer, with zero new parameters.

Marlin-4B is trained on **Qwen3.5-4B** and ships in three flavours, all Apache-2.0 except the Dory variant:

| Model | Base | 4-bit size | Headline numbers |
|---|---|---|---|
| Marlin-4B | Qwen3.5-4B | 2.6 GB (Q4_K_M) | 66.0% 6-exam avg, 114.9 tok/s on M4 Max |
| Marlin-9B | Qwen3.5-9B | 5.3 GB | 62.1 GPQA Diamond, 90.8 HumanEval, 93.2 GSM8K |
| Marlin-4B-Dory | NVIDIA Dory 2.0-4B | 2.5 GB | 61.1% avg, OpenMDW-1.1 licence |

![The Marlin-4B model card on Hugging Face with Apache-2.0 licence and qwen3_5_text tags](../../../assets/images/blog/marlin-4b-local-model-2.png)

*The Hugging Face page for SimeronAI/Marlin-4B, captured 2026-12-30: Apache-2.0, trained on Qwen/Qwen3.5-4B, GGUF + Safetensors, 3 likes and no reported downloads.*

## The benchmark table, read properly

Six exams, zero-shot greedy, `temperature=0.0`, raw JSON logs committed in `eval_results/`:

| Benchmark | Marlin-4B | Gemma 3 12B | Qwen3.5-9B (stock) |
|---|---|---|---|
| GPQA Diamond | **54.0** | 35.4 | 49.5 |
| MATH-500 | 71.8 | 77.4 | **78.4** |
| HumanEval | 86.6 | 84.2 | **88.4** |
| MBPP | 77.8 | 80.9 | **82.1** |
| IFEval (prompt strict) | 78.4 | 80.6 | **81.9** |
| LiveCodeBench v6 | 27.4 | 25.1 | **32.6** |
| **6-exam average** | 66.0 | 63.9 | **68.8** |
| 4-bit size / est. decode at 100 GB/s | **2.6 GB / 11.2 s** | 7.5 GB / 37.9 s | 5.3 GB / 40.8 s |

Read that last column before repeating the headline. Stock **Qwen3.5-9B still wins the average (68.8 vs 66.0)** and so does Qwen3-14B at 68.1 — Marlin beats them on **decode time** (11.2 s vs 40.8 s, roughly 3.6x) and on **GPQA Diamond**. The "beats 11 open models from 3B to 24B" line refers to the specific set it compared against — Mistral Small 3.2 24B, Phi-4 14B, Gemma 3 12B, Qwen3-8B, base Qwen3.5-4B, Llama 3.1 8B — and to a 6-exam average, not to every benchmark.

It also wins on verbosity: the model card reports **5.0 visible tokens** on GPQA Diamond and 8.4 on MATH-500, against 1,656.5 and 979.9 for stock Qwen3.5-9B. Fewer tokens is where most of the speed advantage comes from.

## Run it locally, free

The one-liner (bundled concise system prompt, `temperature=0.0`):

```bash
ollama run hf.co/SimeronAI/Marlin-4B --hidethinking
```

With `llama.cpp` and the flags the authors stack — Flash Attention, 8-bit KV cache, a 512-slot reasoning budget, n-gram speculative drafting:

```bash
llama-cli -hf SimeronAI/Marlin-4B:Q4_K_M \
  -ngl 99 -c 16384 -fa on -ctk q8_0 -ctv q8_0 \
  --reasoning-format deepseek --reasoning-budget 512 \
  --spec-type ngram-simple --temp 0 \
  -sys "Think concisely and directly inside <think>. Give a clear final answer."
```

Note the requirement: Qwen3.5 GGUF files need **llama.cpp 1.2.0 or newer** (build 13368+) for the fused `ssm_beta_alpha` tensors. There is also a Hugging Face Space demo, a Colab notebook the authors say hits about 60 tok/s on a free T4, and support in LM Studio and PocketPal for the GGUF.

## What the claim doesn't say

- **Self-reported.** Every number comes from the authors' harness, with baselines at `max_tokens=2048` and Marlin on its bounded `B=512` slots. The raw logs are public, which is better than most, but no independent eval exists yet.
- **One contributor, three days of history.** The repo was created 2026-12-24, has a single commit and 79 stars at the time of writing (2026-12-30); the HF card had 3 likes and no reported downloads.
- **Small models are cheap on an API too.** Poixe AI lists `qwen3-4b` at $0.04 input / $0.16 output per million tokens, 8 折 to **$0.032 / $0.128** (checked 2026-12-30, `price_v2`), and `qwen3-8b` at $0.08 / $0.27 list. A 1M-in + 1M-out job is about **$0.16** on `qwen3-4b`; locally it's free but takes ~2.4 hours at 115 tok/s. Marlin's real pitch is privacy, offline use and zero marginal cost — not a price war with a $0.03 model.

Marlin itself is not on Poixe: the `/v1/models` list had 188 IDs on 2026-12-30 and none of them was a Marlin or Qwen3.5 model.

## Sources

- [simeronAI/marlin — GitHub](https://github.com/simeronAI/marlin) (stars, licence, quick start read 2026-12-30)
- [Marlin-4B model card — Hugging Face](https://huggingface.co/SimeronAI/Marlin-4B)
- [Marlin: Recurrent KV Memory for Looped Language Models — arXiv:2612.39723](https://arxiv.org/abs/2612.39723)
- [Poixe AI pricing data (`price_v2`) and `/v1/models`, queried 2026-12-30](https://poixe.com/pricing)
