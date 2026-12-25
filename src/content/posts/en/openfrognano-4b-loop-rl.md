---
title: "OpenFrogNano-4B: Tiiny AI open-sourced the whole recipe for a 4B coding agent — 61.33% on SWE-bench Verified with pure RL (December 2026)"
pubDatetime: 2026-12-25T07:30:00Z
modDatetime: 2026-12-25T07:30:00Z
description: "Microsoft's FrogNano-4B shipped weights only. Tiiny AI's OpenFrogNano-4B ships the recipe: three RL checkpoints, 794 synthesized SWE tasks, the TaskPilot synthesis pipeline and the RL code, all Apache-2.0. It lifts Qwen3.5-4B from 40.73% to 61.33% on SWE-bench Verified in 5,330 H20 GPU-hours — here are the numbers, the caveats and how to run it."
tags: [openfrognano, open-weights, coding-agent, reinforcement-learning, swe-bench]
draft: false
ogImage: "../../../assets/images/blog/openfrognano-4b-loop-rl-cover.png"
---

![OpenFrogNano-4B benchmark overview, official chart from the model card](../../../assets/images/blog/openfrognano-4b-loop-rl-cover.png)

*OpenFrogNano-4B benchmark overview, from the official model card: SWE-bench Pro V2 (left) and SWE-bench Verified against larger references (right).*

A 4-billion-parameter model is not supposed to be in the same conversation as a 120B one on repository-level coding. Tiiny AI's **OpenFrogNano-4B** makes that argument anyway: starting from `Qwen/Qwen3.5-4B`, it reaches **61.33% avg@3 on SWE-bench Verified** and **51.61% on SWE-bench Pro V2**, up from 40.73% and 31.93% for the base model. The paper (`arXiv:2612.14924`) went up on 9 December; the full stack got its wider write-up on 24 December, and that is the part worth reading.

## What is actually open

Microsoft's [FrogNano](https://github.com/microsoft/FrogNano) released weights. Tiiny released the recipe. Under Apache-2.0, `Tiiny/OpenFrogNano-4B` comes with:

- **three sequential checkpoints** — Round 0, Round 1 and the final Round 2 (`step 70`), so you can watch the RL curve rather than take the last number on faith;
- **794 repository-grounded Python tasks** with hidden test patches and grading metadata (`Tiiny/OpenFrogNano-Tasks`), spanning 412 repositories;
- **TaskPilot**, the task-synthesis pipeline that builds an issue statement, a gold patch and hidden tests for each task;
- **the RL code** (`OpenFrogNano-RL`), an adaptation of NVIDIA's MOLT-RL / OpenRLHF, and **a runtime** (`OpenFrogNano-Hermes`) adapted from Nous Research's Hermes Agent for multi-turn rollouts inside Docker.

The training run is small enough to reason about: 370 optimizer steps across three rounds, 5,330 H20 GPU-hours end to end, no supervised fine-tuning and no distillation from a stronger teacher. Rounds 0 and 1 train at a 64K context with 75-turn limits; Round 2 opens to 96K and 150 turns. DPPO with a GRPO-style advantage, 32 prompts × 8 rollouts per step, constant Adam at lr 1e-6, BF16 compute with FP32 master weights, frozen vision encoder.

## The numbers, and the harness asterisk

On SWE-bench Verified (500 tasks, three unseeded attempts each):

| Checkpoint | RL rounds | Tasks | Steps | avg@3 |
|---|---:|---:|---:|---:|
| `Qwen/Qwen3.5-4B` (base) | 0 | — | — | 40.73% |
| OpenFrogNano-4B Round 0 | 1 | 194 | 120 (step 100) | 51.41% |
| OpenFrogNano-4B Round 1 | 2 | 494 cumulative | 200 (step 200) | 57.61% |
| **OpenFrogNano-4B Round 2** | **3** | **794 cumulative** | **121 (step 70)** | **61.33%** |

![SWE-bench Verified table from the Hugging Face model card, screenshot 25 December 2026](../../../assets/images/blog/openfrognano-4b-loop-rl-2.png)

*The model card's SWE-bench Verified table with reference rows, screenshot 25 December 2026.*

Then the comparison the release leans on. On SWE-bench Pro V2 (642 tasks × 3 = 1,926 rollouts), `microsoft/FrogNano-4B-2609` scores **49.22%** under Tiiny's harness and OpenFrogNano-4B scores **51.61%** — 5 rounds and ~1,500 tasks versus 3 rounds and 794. But Microsoft reports its own model at **61.5%** on Verified under its native Leaf harness, where the same base model scores 39.4%; when Tiiny runs FrogNano under its harness, FrogNano gets **57.98%**. Same model, a 3.5-point swing from the evaluation setup alone. Take every headline number in this space with the harness attached.

For scale: `gpt-oss-120b` reports 62.4%, Qwen3.5-35B-A3B 69.2%, Qwen3.5-27B 72.4% on Verified. A 4B model at 61.33% is a nice result; it is not a 120B killer.

## The caveats worth quoting

- **Vendor-reported evaluations.** Tiiny ran the sweeps, in network-isolated Docker (`--network none`) with Qwen3.5's native tool-calling format at 131,072 context, 8,192 tokens/turn, 150 turns, temperature 0.6, and reused only 5 of 794 training tasks (0.6%) that share two repositories with SWE-bench Verified. No independent blind run yet.
- **Truncation is scored zero.** 3.8% of rollouts on Verified were truncated; strict zero-reward on truncation is also how they pushed the truncation rate down across rounds.
- **It is a vision-language base.** `Qwen3.5-4B` ships with an image encoder; that encoder was frozen and multimodal tasks were not evaluated. The model is a text-and-tools coding agent.
- **The model card is honest about the target.** 61.33% is *verified with a harness tuned for it* — the Qwen3.5 tool-calling template inside a sandbox. Your own repo will not look like SWE-bench.

## Running it, and where a hosted API stops helping

Serving is one command, straight from the card:

```bash
vllm serve Tiiny/OpenFrogNano-4B \
  --dtype bfloat16 \
  --max-model-len 131072
```

Hugging Face lists the repo at 5B parameters in BF16/F32 (vision encoder included), so roughly 10 GB of weights before KV cache — one 24 GB card is the practical floor, and 1,850 downloads in the last month suggest people are trying it. `SGLang` and `Transformers` recipes are in the card too.

And the honest note for anyone who found this through an API gateway: you cannot rent OpenFrogNano-4B from Poixe today. `api.poixe.com/v1/models` listed 188 models on 25 December 2026, with no Qwen3.5 line at all — the nearest 4B entry is the older `qwen3-4b`, and the closest scoreboard match is `gpt-oss-120b` at 62.4% by its own card. If you want to stay on a hosted API, that is the row to compare against:

| Model id on Poixe | List price (in / out per MTok) | Poixe at 8 折 |
|---|---|---:|
| `gpt-oss-120b` | $0.15 / $0.60 | $0.12 / $0.48 |
| `qwen3-coder-480b-a35b-instruct` | $0.82 / $3.28 | $0.656 / $2.624 |
| `qwen3-4b` | $0.04 / $0.16 | $0.032 / $0.128 |
| `qwen3-8b` | $0.08 / $0.27 | $0.064 / $0.216 |

Poixe tops up from $5 and bills at 80% of list (8 折); prices above are the snapshot from `backend.poixe.com/api/tool/price_v2` on 25 December 2026. The 4B weights are free — running them costs an H20-hour equivalent, which is the whole point of the release. If you want the cheap hosted route for a small model it is `qwen3-4b` at a few cents per million tokens; if you want the 61% SWE-bench numbers, you are downloading 10 GB.

## Sources

- [Hugging Face — Tiiny/OpenFrogNano-4B](https://huggingface.co/Tiiny/OpenFrogNano-4B) — model card, benchmark tables, training recipe, vLLM/SGLang/Transformers quick start (1,850 downloads last month, 12 likes, last modified 7 December 2026)
- [Hugging Face — dataset: Tiiny/OpenFrogNano-Tasks](https://huggingface.co/datasets/Tiiny/OpenFrogNano-Tasks) — 794 tasks with hidden test patches and grading metadata
- [arXiv:2612.14924 — OpenFrogNano: Training 4B Coding Agents via Loop RL](https://arxiv.org/abs/2612.14924) — submitted 9 December 2026; protocol, ablations, repo-overlap audit
- GitHub: [OpenFrogNano-RL](https://github.com/Tiiny-AI/OpenFrogNano-RL) · [OpenFrogNano-SDK](https://github.com/Tiiny-AI/OpenFrogNano-SDK) · [OpenFrogNano-TaskPilot](https://github.com/Tiiny-AI/OpenFrogNano-TaskPilot) · [OpenFrogNano-Hermes](https://github.com/Tiiny-AI/OpenFrogNano-Hermes) — Apache-2.0 (Hermes runtime includes MIT and Apache-2.0 upstream code)
- [github.com/microsoft/FrogNano](https://github.com/microsoft/FrogNano) — the reference release whose weights were public but whose training stack was not
- [InfoQ — OpenFrogNano-4B is a tiny coding agent built using Loop RL](https://infoq.com/news/2026/12/openfrognano-4b-coding-agent), 24 December 2026
- Poixe AI: [model list](https://api.poixe.com/v1/models) · [pricing](https://poixe.com/pricing) — 188 models, 8 折 pricing and per-channel quotes checked 25 December 2026
- Related on this blog: [Sage-NCP-Preview-9B, the other open-weights release from the same week](/blog/posts/en/sage-ncp-preview-9b/)
