---
title: "Superintelligence 1: a 72.9M model with a 2,048-token window and 19% on GSM8K — its '2,400x larger' rival is GPT-3 (December 2026)"
pubDatetime: 2026-12-26T18:20:00Z
modDatetime: 2026-12-26T18:20:00Z
description: "A repo called Superintelligence-1 appeared on December 22, 2026: 72.9M parameters, a 2,048-token context and a README that compares itself to GPT-3 175B. We read the config, the weights file and the training table. What the numbers say, what the fine-tuning data includes, and why a 73M model's benchmark scores are not the point."
tags: [open-weights, tiny-models, reasoning, huggingface, benchmarks]
draft: false
ogImage: "../../../assets/images/blog/superintelligence-1-72m-reasoning-model-cover.png"
---

![Hugging Face model card for plasmova/Superintelligence-1: 72.9M params, F32, Apache-2.0, 176 downloads, and a GSM8K bar chart](../../../assets/images/blog/superintelligence-1-72m-reasoning-model-cover.png)

*The model card on Hugging Face, 2026-12-27: 176 downloads, 0 likes, and a GSM8K bar chart where the 72.9M model sits on top. Screenshot: this blog.*

A repository called `CyberTofue/Superintelligence-1` was created on **December 22, 2026**, five days before this post. By the early hours of December 27 it had **125 stars, 75 commits and two releases**, the latest tagged `v1.1.0`. Its one-line description reads: *"72.9M SOTA frontier reasoning language model."*

The name is doing a lot of work, and so is the README. The subtitle claims it outperforms "billion-parameter models up to **2,400x larger**" and "sets the SOTA sub-100M reasoning frontier".

It is worth being precise about what is actually in the box.

![GitHub repository page for CyberTofue/Superintelligence-1: 125 stars, 75 commits, latest release v1.1.0](../../../assets/images/blog/superintelligence-1-72m-reasoning-model-2.png)

*The repository on 2026-12-27 02:20 CST: 125 stars, 75 commits, two releases. Screenshot: this blog.*

## What the files say

The Hugging Face repo (`plasmova/Superintelligence-1`) is Apache-2.0, last modified 2026-12-26, with **176 downloads and 0 likes**. Its `model.safetensors` is **291,646,188 bytes** in F32, which is 72.9M parameters at four bytes each — the headline number checks out.

The config is small enough to read in one screen:

| Field | Value |
| :--- | :--- |
| Parameters | 72.9M (F32) |
| Hidden size / layers | 512 / 20 |
| Attention | 8 heads, 2 KV heads, sliding window 1,024, global every 4th layer |
| Feed-forward | 1,408 |
| Vocabulary | 32,064 — tokenizer borrowed from `microsoft/Phi-3-mini-4k-instruct` |
| Context | **2,048 tokens** (max positions) |
| Architecture | `ReasoningLMForCausalLM`, custom code (`trust_remote_code`) |

2,048 tokens is the number to keep in mind. A 1,500-word English prompt is roughly 2,000 tokens; whatever is left is the answer.

## The scores, as self-reported

| Benchmark | Superintelligence 1 | Its listed comparison |
| :--- | ---: | :--- |
| GSM8K | 18.95% (23.58% with 8-try voting) | MobileLLM-R1 140M 16.3%, GPT-3 175B 15.6%, Qwen1.5 0.5B 12.2%, SmolLM2 360M 7.4%, TinyLlama 1.1B 1.4% |
| MATH-500 | 4.00% (7.20% maj@8) | Llama-2 13B 3.9%, PaLM 8B 1.5% |
| ARC-Challenge | 27.30% | BLOOM 1.7B 26.9%, Pythia 1B 26.5% |
| ARC-Easy | 47.52% | OPT-350M 44.0% |
| SciQ | 79.40% | OPT-125M 75.1% |
| WinoGrande | 50.91% | BLOOM 560M 50.4% |
| HellaSwag | 31.79% | OPT-125M 31.3% |
| PIQA | 58.71% | Pythia 70M 53.2% |

Every row is marked **self-reported** on Hugging Face, and the `model-index` entries carry `"verified": false`. There is no independent reproduction yet.

## The "2,400x larger" line

2,400 × 72.9M is 175B — the comparison is **GPT-3 175B from 2020** on GSM8K (15.6%). That, and LaMDA 137B (14.3%), LLaMA-1 13B (17.8%), Llama-2 7B (14.6%) and Gemma 1 2B (17.7%), is who the headline is measured against. Beating a 2020 model on a benchmark that did not exist in its training data is a low bar in 2026.

The genuinely modern tiny models in its own table are not flattering either: Gemma 3 270M sits at 1.4% on GSM8K here, SmolLM2 135M at 1.4%, SmolLM2 360M at 7.4%. The one serious sub-200M reasoning peer it lists, MobileLLM-R1 140M, is at 16.3% — and Superintelligence 1 beats that by 2.6 points, which is a real, if narrow, claim. Qwen3-0.6B, the obvious 2025-era baseline for anything under a billion parameters, is not in the table.

## What the training pipeline includes

The README's training section is unusually candid, and it changes how the table above should be read:

> **Supervised Fine-Tuning**: concise-CoT and multi-turn chat distillation (OpenMathInstruct-2, MetaMathQA, GSM8K, Hendrycks MATH, SciQ, OpenCodeReasoning, AI2 ARC, plus Llama-Nemotron Chat and SmolTalk2)

GSM8K, Hendrycks MATH, SciQ and AI2 ARC are four of the benchmarks it reports. Train split and test split are technically separate, but a 73M model fine-tuned on 20B training tokens plus explicit SFT on GSM8K/MetaMathQA is being scored on the data family it studied. Treat 18.95% as "it learned the format and can sometimes produce a correct chain", not as a reasoning measurement.

## Why it is still interesting

Strip the name and four things stand out. A 72.9M model at **18.95% GSM8K** is far above the 1.4% of TinyLlama 1.1B and Gemma 3 270M, both several times larger — even discounted for data overlap, that gap is not nothing. The training stack is complete and documented: 20B-token pretraining, SFT, a reasoning RL round (SAPO/Dr. GRPO/DAPO), then a v1.1.0 "polish" round the README says added +1.44% GSM8K pass@1. Reasoning effort is switchable from the system prompt (`none`/`low`/`medium`/`high`) with `<think>` blocks. And there are GGUF builds (F16, Q8_0, Q4_K_M) plus a custom vLLM plugin whose README already mentions "Superintelligence 1 through 4".

It also ships **custom modeling code** — `trust_remote_code` loads a 20KB `modeling_reasoning_lm.py` — so treat it like any other repo you have not audited.

## Calling something small without downloading it

Superintelligence 1 is not on any hosted API; the model card says "This model isn't deployed" under Inference Providers. If you want to poke at tiny models with an OpenAI-compatible key instead of cloning a repo, the relay this blog tests carried **188 model IDs** on December 27, including `qwen3-0.6b`, `qwen3-4b` and `gpt-oss-20b`, at list price with the 0.8 multiplier and a $5 minimum top-up.

But if you plan to run Superintelligence 1, plan for the context. 2,048 tokens is not a system prompt and a question — it is a question.

## Sources

- [Hugging Face — plasmova/Superintelligence-1](https://huggingface.co/plasmova/Superintelligence-1) (config.json, model-index, model card; read 2026-12-27)
- [GitHub — CyberTofue/Superintelligence-1](https://github.com/CyberTofue/Superintelligence-1) (README, releases; 125 stars, 75 commits on 2026-12-27)
- [Superintelligence-1 GGUF](https://huggingface.co/plasmova/Superintelligence-1-GGUF)
- `https://api.poixe.com/v1/models` — 188 model IDs, 2026-12-27
- [poixe.com/pricing](https://poixe.com/pricing) — 8折, $5 minimum top-up
