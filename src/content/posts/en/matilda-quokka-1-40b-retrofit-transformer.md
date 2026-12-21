---
title: "Matilda Quokka 1: a 40B model spliced from two Qwen 27B models with one new Relay layer (2026)"
pubDatetime: 2026-12-21T12:00:00Z
modDatetime: 2026-12-21T12:00:00Z
description: "Maincode's Matilda Quokka 1 is a 40B open-weights model built from the front layers of one Qwen 27B and the rear layers of another, joined by a single new Relay layer. 8,800 GPU-hours, Apache 2.0, 88.1 average over 24 benchmarks in the lab's own harness. Here is how the retrofit works, the numbers, and the caveats."
tags: [open-weights, model-release, qwen, transformer-architecture, benchmarks]
draft: false
ogImage: "../../../assets/images/blog/matilda-quokka-1-40b-retrofit-transformer-cover.png"
---

![Maincode's research post for Matilda Quokka 1, showing the title and a yellow card with 88.1, the highest of 13 open-weights models](../../../assets/images/blog/matilda-quokka-1-40b-retrofit-transformer-cover.png)

*Maincode's research post, captured 2026-12-21. The model is Apache-2.0 and the weights are on Hugging Face.*

Most open models are pretrained from random weights and then improved with more compute. **Matilda Quokka 1** — released by Maincode, a lab in Melbourne — was built the other way round: it takes the front layers of one pretrained Qwen 27B model, the rear layers of a second, and joins them with one small, newly fitted linear layer the lab calls the **Relay**. Maincode's research post (No. 014, December 2026) calls this a **retrofit transformer**. The result is a 40B dense model with 96 layers, open-weighted on Hugging Face under Apache 2.0.

## Two models in, one model out

A retrofit transformer starts from layers that are already trained, so the bigger network begins near a working model rather than near noise. Quokka's architecture:

| Item | Value |
|---|---|
| Parameters | 39.10B language model + 0.46B image tower |
| Layers | 96, with one Relay layer between front and rear parts |
| Hidden dimension | 5,120 |
| Layer layout | 24 × (3 × (Gated DeltaNet → FFN) → 1 × (Gated Attention → FFN)) |
| Context length | 262,144 tokens |
| Vocab | 248,320 (padded) |
| Weights | bfloat16, 79.2 GB (LM 78.3 GB + tower 0.9 GB) |
| Image tower | 27-layer vision transformer, 16×16 patches, each 2×2 patch group becomes one token |

Maincode does not name the two source models in the post. The card says they are two Qwen open-weights 27B models, and that the image tower is the vision encoder of the model that supplied the front layers.

Training ran in four phases: fit the Relay in closed form (with just that fit, the joined model already scores close to the source model on held-out text), continue pretraining ("midtraining"), supervised fine-tuning on verified reasoning traces, then reinforcement learning on tasks with checkable outcomes, including multi-turn coding in a sandbox. RL was the big step: the 24-benchmark average went from 83.0 after SFT to 88.1 after RL.

## The compute claim

The base model took about **8,800 GPU-hours** on Maincode's own AMD Instinct MI355X cluster — roughly eight days. The lab estimates that pretraining the same 39.1B architecture from random weights would take 2.1 to 5.1 million GPU-hours on the same hardware, so **240 to 580 times more**. At inference, the extra depth costs about **1.48×** the compute per token of a 27B model.

That trade is the interesting part. If gluing together pretrained halves is this cheap, "make a bigger model" stops being only a scale question and becomes an architecture question.

## What the numbers say — and whose numbers they are

Everything below is Maincode's own harness: same prompts for all 13 open-weights models, temperature 1.0, top-p 0.95, top-k 20, thinking on, up to 64,000 output tokens, strict answer extraction, no LLM judge.

![Maincode's benchmark chart: Matilda Quokka 1 ranks first on the 24-benchmark average at 88.1, ahead of Qwen3.8-27B at 87.1](../../../assets/images/blog/matilda-quokka-1-40b-retrofit-transformer-2.png)

*Maincode's ranking card, captured from the research page on 2026-12-21. Scores are the lab's own.*

| Area | Quokka | Leader |
|---|---|---|
| Average, 24 benchmarks | **88.1** (1st) | — |
| Maths (5) | **93.8** (1st) | — |
| Code and tools (5) | **90.7** (1st) | — |
| Reasoning (2) | **86.7** (1st) | — |
| Science and general (5) | 82.1 (2nd) | Qwen3.5-397B 84.2 |
| Instructions & long context (4) | 86.9 (2nd) | Qwen3.5-397B 87.2 |
| Professional (3) | 87.0 (3rd) | Qwen3.8-27B 87.5 |

Agentic results, against three rival models: Terminal-Bench 2.1 **71.2%** at a 300,000 output-token budget (1st of 4, Qwen4-35B-A3B 70.0%), SWE-bench Verified **73.8%** (1st of 4, Qwen4-35B-A3B 72.6%), IFBench 80.3% (1st), SWE-bench Pro 62.9% (2nd, behind Qwen4-35B-A3B's 75.2%). The nearest overall rival is Qwen3.8-27B at 87.1, and Maincode reports Quokka's 1.0-point lead with a 95% bootstrap interval of 0.5 to 1.5.

## The caveats matter here

- **Own harness, own numbers.** A technical report on the method is "coming soon". Until then the 88.1 is a vendor table, and the rival models were re-run rather than quoted from their own cards.
- **It is not a stock architecture.** Loading needs `trust_remote_code=True` in Transformers, or a Maincode plugin for vLLM/SGLang/llama.cpp. Stock builds of those engines will not load it.
- **Where it loses.** The card itself lists HumanEval+, LegalBench, LongBench v2, MATH-500, MedQA and SciBench as below both Qwen3.8-27B and Qwen3.6-27B, and the science, professional and long-context averages as below Qwen3.8-27B.
- **Long context is configured, not proven.** The config accepts 262,144 positions; evaluations stayed within prompt plus 64,000 output tokens.
- **It is verbose and heavy.** Thinking is on by default (turn-off is per request), `reasoning_effort` accepts `low`, `medium`, `xhigh`, and answers in thinking mode are long. 79 GB of bf16 weights and 1.48× per-token compute add up.

Availability: weights on Hugging Face (`Maincode/Matilda-Quokka-1-40B`, Apache 2.0, 2,694 downloads last month as shown on the card on 2026-12-21), 15 community quantizations and 2 finetunes already linked from the model tree. If you want to try a 40B open model locally, this is one to benchmark on your own tasks — just budget the depth.

## Sources

- Maincode research post, "Introducing Matilda Quokka 1" (No. 014, Dec 2026): https://maincode.com/research/matilda-quokka
- Hugging Face model card: https://huggingface.co/Maincode/Matilda-Quokka-1-40B
- Maincode open-weights note: https://maincode.com/news/why-were-getting-right-behind-open-weights
- Poixe AI pricing and docs: https://poixe.com/pricing , https://docs.poixe.com
