---
title: "NVIDIA Dory2.0 4B: a 4B model that runs 24 of its 52 layers up to four times per token — AIME25 74.8 to 94.6 (December 2026)"
pubDatetime: 2026-12-25T03:10:00Z
modDatetime: 2026-12-25T03:10:00Z
description: "NVIDIA Nemotron Labs released Dory2.0 4B on 22 December 2026 under OpenMDW-1.1: a looped hybrid GDP model that reuses one 24-layer block 1 to 4 times per request. AIME25 moves from 74.8 to 94.6, SWE-bench Verified 47.1 to 65.5, output tokens drop 34-44%. What the numbers say, what vLLM still needs, and why the GGUF is the most-downloaded build."
tags: [open-weights, model-release, nvidia, reasoning]
draft: false
ogImage: "../../../assets/images/blog/nvidia-dory-2-0-4b-looped-cover.png"
---

![Hugging Face model card for nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-BF16 with the Dory logo and the 4B summary table](../../../assets/images/blog/nvidia-dory-2-0-4b-looped-cover.png)

*The model card on 25 December 2026: 210 likes, 1,970 downloads last month, 4B parameters, OpenMDW-1.1.*

A 4B model that improves by thinking longer in the same weights is the pitch of every "small but mighty" release this year. NVIDIA's Nemotron Labs shipped one on **22 December 2026** that does it mechanically: Dory2.0 4B has **52 unique layers** — a 14-layer input block, a 24-layer recurrent block, a 14-layer output block — and the middle block is executed **between one and four times per request**. Parameters stay at 4B. Compute per token goes up by 24 layer visits for each extra loop.

The weights are on Hugging Face in BF16, NVFP4 and GGUF, under the OpenMDW-1.1 license. The method comes from a paper posted in October, *One Model to Loop Them All: Elastic Latent Recurrence for Language Models* (arXiv 2610.12582).

![Dory2.0 architecture: token embedding, 14-layer input block, a 24-layer shared block looped k times, 14-layer output block, LM head](../../../assets/images/blog/nvidia-dory-2-0-4b-looped-2.png)

*The official architecture diagram (model card, 2026-12-25): 52 unique layers, the 24-layer block reuses the same weights on every loop, loop conditioning `c_i` and the input block's output `h_in` are added at each pass.*

## What actually changes between loops

The recurrent block does not just repeat — each loop is told which pass it is on through a conditioning vector `c_i` and re-adds the input block's output `h_in` to the state. At four loops a token sees 14 + 96 + 14 = 124 layer evaluations without loading a single extra weight. The loop count is a request parameter (`n_recurrent_loops`), so one checkpoint serves the whole accuracy/compute curve.

The cost side matters as much as the score. NVIDIA reports that compared with one loop, Dory2.0 generates **34%, 42% and 44% fewer output tokens** at two, three and four loops (averaged over its benchmarks, about 50% on math and agentic tasks). Combined cost per solved task fell against one loop on **10 of 13 benchmarks at two loops**, and by more than half on SciCode, GDPval and Terminal-Bench 2.1. At four loops it is still cheaper on six.

Two serving tricks make the memory part work: **last-loop KV caching** (one cache per recurrent attention layer, overwritten each loop, so KV memory stays at the one-loop footprint instead of 2.5× at four loops) and **self-speculative decoding** (the same checkpoint drafts at one loop and verifies at the requested count).

## Benchmark table: vendor numbers, one run each

All figures below are NVIDIA's, measured in one harness (NeMo Gym / NeMo Evaluator SDK), single run per setting. Comparisons are the models NVIDIA chose: Qwen3.5 4B, Qwen3.5 9B, Gemma4 12B, Gemma4 26B-A4B and Qwen3.6 35B-A3B.

| Benchmark | K=1 | K=2 | K=3 | K=4 | Qwen3.5 4B | Gemma4 26B-A4B | Qwen3.6 35B-A3B |
|---|---:|---:|---:|---:|---:|---:|---:|
| AIME25 | 74.8 | 91.4 | 93.2 | **94.6** | 78.3 | 88.5 | 92.0 |
| AIME26 | 72.8 | 89.6 | 91.4 | **93.4** | 80.9 | 87.0 | 92.1 |
| IMO-AnswerBench | 59.2 | 76.6 | 81.4 | **82.8** | 65.5 | 76.0 | 80.4 |
| GPQA | 65.7 | 72.5 | 74.6 | 75.6 | 77.7 | 80.4 | 85.4 |
| τ³-Banking | 10.7 | 18.4 | 20.0 | **19.7** | 5.0 | 13.7 | 9.5 |
| AA-LCR (long context) | 57.0 | 69.2 | 72.2 | **73.0** | 64.7 | 64.6 | 68.5 |
| SWE-bench Verified | 47.1 | 61.5 | 64.1 | 65.5 | 54.7 | 57.5 | 69.9 |
| LiveCodeBench v6 | 57.8 | 72.8 | 76.0 | 77.4 | 56.7 | 79.9 | 79.3 |
| Terminal-Bench 2.1 | 14.5 | 25.8 | 30.8 | 30.1 | 14.9 | 35.1 | 43.4 |
| SciCode | 20.3 | 32.4 | 35.2 | 35.2 | 25.8 | 40.3 | 37.2 |
| GDPval (Elo) | 651 | 878 | 941 | 943 | 424 | 752 | 987 |
| HLE | 8.5 | 13.7 | 15.7 | 15.8 | 11.3 | 17.8 | 19.2 |

Read it as: at four loops Dory2.0-4B is the highest of the six on exactly the five benchmarks NVIDIA's card names — τ³-Banking, AIME25, AIME26, IMO-AnswerBench and AA-LCR — and loses on coding, terminal agent work, GPQA and HLE to models with several times its total parameter count. Against the other small open models the picture is cleaner: at K=4 it beats Qwen3.5 4B on 11 of the 12 rows (GPQA is the exception) and Gemma4 12B on 11 of 12 (SciCode). The delta from one loop to two is by far the biggest single step in the table.

## Running it: vLLM is still a branch

The model card is candid about tooling: **Dory2.0 support in vLLM is still under review** (vllm-project/vllm#69214), so the install path today is a fork branch, not a release:

```bash
VLLM_USE_PRECOMPILED=1 VLLM_PRECOMPILED_WHEEL_COMMIT=0b5a44fe08c86883a71223ec2920865ca5c1a227 \
  pip install "git+https://github.com/fladhak/vllm.git@dory2-rebase-20261103"
```

Then start the server with the loop count in `--hf-overrides` and 256K validated context:

```bash
vllm serve nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-BF16 --dtype bfloat16 \
  --max-model-len 262144 \
  --hf-overrides '{"n_recurrent_loops": 4, "recurrent_kv_cache_mode": "per_loop"}' \
  --speculative-config '{"method": "loop_draft", "num_speculative_tokens": 3, "draft_loops": 1}' \
  --enable-prefix-caching --reasoning-parser nemotron_v3 --tool-call-parser qwen3_coder
```

There is a `llama.cpp-dory` build for the GGUF (Apple Silicon and CUDA), with `--override-kv "dory2.num_loops=int:2"`. That is where the downloads are: as of 25 December the BF16 repo had 210 likes and 1,970 downloads last month, the NVFP4 repo 46 likes and 951 downloads, and the GGUF repo **283 likes and 26,381 downloads** — the laptop build is what people actually pulled.

NVIDIA's own recommendation is **two loops as the default**, one loop when compute per token is the constraint, four when agentic accuracy matters. That matches the table: the second loop buys almost everything, the third and fourth buy the last two AIME points and fewer output tokens.

## The case against the headline number

- **Every score is vendor-run, once.** The card says single run, NVIDIA's harness, NVIDIA's benchmarks. Nobody has reproduced 94.6 independently, and Dory2.0's "quiet" release — weights and a research page, no launch post or hosted endpoint — means fewer third parties have looked.
- **Loops make each token slower, not just shorter.** A 4-loop token is up to 124 layer visits. NVIDIA's cheaper-per-solved-task math assumes you were token-bound; interactive latency can go the other way.
- **Two loops is not four.** The 94.6 on AIME25 is the K=4 column. Whatever you were quoted from a leaderboard may be the best column, not the default.
- **English only**, 256K context, and **OpenMDW-1.1** rather than Apache 2.0 — read the license before shipping it in a product.
- **No hosted API and no price.** For now this is a weights release: you rent the GPUs yourself.

Poixe AI lists 188 models (checked 25 December 2026) and none is a Dory or Nemotron-Labs model, so the comparison that matters is what a hosted small model costs today at Poixe's 0.8× rate, per million tokens:

| Model | Poixe 0.8× in / out | Notes |
|---|---|---|
| `qwen3-4b` | $0.032 / $0.128 | nearest hosted size class |
| `qwen3-8b` | $0.064 / $0.216 | |
| `qwen3-30b-a3b` | $0.08 / $0.328 | 30B MoE, 3B active |

At those prices a hosted 4B call is cheap enough that Dory2.0 is more interesting as a research artifact — a clean demonstration that depth can be a per-request dial — than as a cheaper way to get a 4B answer.

## Sources

- Hugging Face model card, `nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-BF16` (architecture, release date, benchmark table, licence, serving notes), checked 2026-12-25: https://huggingface.co/nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-BF16
- Hugging Face API records for the BF16, GGUF and NVFP4 repos (likes, downloads, creation dates), checked 2026-12-25: https://huggingface.co/api/models/nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-BF16 · https://huggingface.co/api/models/nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-GGUF · https://huggingface.co/api/models/nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-NVFP4
- Official model-card assets used above (architecture diagram, benchmark table): https://huggingface.co/nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-BF16/blob/main/dory_arch_overview.png
- NVIDIA Nemotron Labs research page, "Dory2.0 4B: A Looped Language Model That Teaches Itself": https://research.nvidia.com/labs/nemotron/dory2.0/
- Paper, "One Model to Loop Them All: Elastic Latent Recurrence for Language Models" (arXiv:2610.12582, 8 October 2026): https://arxiv.org/abs/2610.12582
- vLLM support pull request (still under review on 2026-12-25): https://github.com/vllm-project/vllm/pull/69214
- Poixe AI model list (188 IDs) and `price_v2` feed (0.8× pricing), checked 2026-12-25: https://api.poixe.com/v1/models · https://poixe.com/pricing
