---
title: "Neutrino-2: a 26.4B reasoning model squeezed into 4.8 GB, running at 102 tok/s on a fanless MacBook Air"
pubDatetime: 2026-12-24T23:15:00Z
modDatetime: 2026-12-24T23:15:00Z
description: "Fermion Research compressed Thinking Machines' Inkling-2-Mini 10.87x to 4.8 GB and kept 98.8% of its accuracy across nine benchmarks. Where it wins, where it loses, and how to run it locally."
tags: [local-llm, open-weights, reasoning-models, quantization]
draft: false
ogImage: "../../../assets/images/blog/neutrino-2-4-8gb-cover.jpg"
---

![Neutrino-2 cover art showing a large monolith shrinking to a small crystal](../../../assets/images/blog/neutrino-2-4-8gb-cover.jpg)

*A 26.4B model, three sizes down. Image: Fermion Research.*

A 26-billion-parameter reasoning model that fits in 4.8 GB and answers at 102 tokens per second on a fanless MacBook Air sounds like a typo. Fermion Research published **Neutrino-2** on Hugging Face on December 23, 2026, and the numbers come with a full benchmark table, which is more than most compression announcements bother with.

## What Neutrino-2 actually is

Neutrino-2 is a compressed version of **Inkling-2-Mini** from Thinking Machines Lab — a 26.4B-parameter *looped* reasoning model, where middle layers are run repeatedly to get more depth without more weights. Fermion says it shrank the weights **10.87×** from the 52.14 GB 16-bit version, and **4.07×** from the official 19.53 GB release, down to a **4.80 GB** file (4.84 GB for the Apple silicon build).

The head-line claim is retention: across nine benchmarks and 11,689 prompts, Neutrino-2 averages **86.97%** against the original's **88.01%** — **98.8%** retained — and matches or beats the original on four of nine.

| Benchmark | Neutrino-2 (4.80 GB) | Inkling-2-Mini (19.53 GB) | Retained |
|---|---:|---:|---:|
| MATH-500 | 98.40% | 98.40% | 100.0% |
| GSM8K | 96.36% | 96.44% | 99.9% |
| HumanEval+ | 93.29% | 92.68% | 100.7% |
| MGSM (11 languages) | 89.78% | 89.38% | 100.4% |
| IFEval (prompt-strict) | 89.65% | 92.98% | 96.4% |
| MMLU-Pro | 82.20% | 84.05% | 97.8% |
| GPQA-Diamond | 78.79% | 85.61% | 92.0% |
| BFCL (tool use) | 78.06% | 76.13% | 102.5% |
| MBPP+ | 76.19% | 76.46% | 99.6% |
| **Average** | **86.97%** | **88.01%** | **98.8%** |

This is a company-run evaluation, not an independent one, but the table is detailed enough to say something useful: math and code survive compression almost untouched, while **GPQA-Diamond drops 6.8 points** and MMLU-Pro 1.9. If your work is graduate-level science questions, this is where you feel the squeeze.

## Speed and memory on real hardware

The demo numbers are for a fanless 16 GB M5 MacBook Air:

- **102.1 tok/s sustained** with the 131 MB speculative decoding head, bursts up to 150 tok/s, 80.5 tok/s on math prompts
- **17.3 tok/s on CPU alone**, GPU switched off
- **131,072-token context in 6.3 GB of RAM**: Fermion-KV's compact mode needs 0.85 GB for the KV cache, versus 4.48 GB for an FP16 cache, which pushes the same laptop over the cliff
- **2,073 tok/s on one H100** at batch 288

The rival list in the model card is brutal enough to be worth crediting: a 27B model at FP16 cache misses the 16 GB laptop entirely, and a 24B Q4 model runs out of memory. The point of Neutrino-2 is not that it beats a frontier model — it is that it makes a reasoning model *fit*.

![Hugging Face model card for FermionResearch/Neutrino-2](../../../assets/images/blog/neutrino-2-4-8gb-2.png)

*The model card: 4.80 GB, 102.1 tok/s on an M5 Air, nine-benchmark table. Image: huggingface.co/FermionResearch/Neutrino-2 (253 likes, 802 downloads as of 2026-12-25).*

## Running it

```bash
pip install -U fermion-research
fermion doctor
fermion chat neutrino-2
fermion serve neutrino-2      # OpenAI-compatible API at 127.0.0.1:8000/v1
```

Hardware requirements are specific: Apple silicon on macOS 26 or later, or an NVIDIA GPU from Turing onward (T4, RTX 20–50, A100, L4, H100) with 8 GB of VRAM. With Fermion-KV's 4-bit cache, an 8 GB GPU holds a 32K context; 16 GB holds the full 131K.

If it is just a laptop's 50 MB of free disk space, a 4.8 GB download runs from a single `.weights` file, and the CLI verifies SHA-256 on first run. Per-request knobs in the local API are `reasoning_effort` (`none`, `low`, `medium`, `high`), `max_tokens`, `thinking_budget` and `enable_thinking`; the default is `medium` with a 16,384-token reply budget and a 32K context you can raise to 65K or 131K.

## Where it falls short

- **The licence is not Apache.** Weights are under the **Fermion Community License 1.1**: free for research, education and personal use. Organisations under $1M revenue *and* $1M raised get it free after registering; larger ones need a commercial licence. The `fermion` CLI and the Collider agent are Apache-2.0, but that only covers the tooling.
- **It is a compression of a mid-sized model, not a frontier model.** The 19.53 GB original is already a small reasoning model. Matching 98.8% of *that* means you get a machine that fits on a thin laptop, not one that replaces your cloud API.
- **Fermion-KV ships as a compiled binary.** The team says the full source will be open sourced later.
- **The speculative head steps aside above 32,768 tokens of context**, so the 102 tok/s figure is a 32K-context number, not the 131K one.
- **Apple silicon needs macOS 26 or later** — an older Mac is out of luck.

## A local model and an API are not either-or

`fermion serve` exposes an OpenAI-compatible endpoint at `http://127.0.0.1:8000/v1`, which means turning local inference into a drop-in backend for Codex CLI, OpenCode or Cline is a `base_url` change. The sensible split is boring: local for drafts, repo summaries, tests and anything that should never leave the machine; a hosted gateway for the heavy refactors and the models that actually cost money to rent. On Poixe AI every model is billed at 0.8× the official list price from a $5 top-up, with the same OpenAI-compatible endpoint — swap `base_url` between `127.0.0.1:8000/v1` and `https://api.poixe.com/v1` and the rest of your config stays put.

Neutrino-2's real contribution is cheaper than a benchmark win: a 26B reasoning model on a fanless laptop at a readable speed, with the numbers published honestly enough that you can see exactly which capabilities you traded away.

## Sources

- Fermion Research, Neutrino-2 model card: https://huggingface.co/FermionResearch/Neutrino-2
- Fermion Research, Neutrino-2 release post: https://www.fermionresearch.com/research/neutrino-2/
- Base model, Thinking Machines Lab Inkling-2-Mini: https://huggingface.co/thinkingmachines/Inkling-2-Mini
- Fermion Collider agent (Apache-2.0): https://github.com/fermionresearch/collider
- Poixe AI pricing and docs: https://poixe.com/pricing · https://docs.poixe.com
