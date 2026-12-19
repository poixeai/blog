---
title: "NVIDIA Nemotron-Labs Cascade-3: a 30B MoE coding-agent model with 3B active parameters (December 2026)"
pubDatetime: 2026-12-19T08:45:00Z
modDatetime: 2026-12-19T08:45:00Z
description: "NVIDIA's open Nemotron-Labs Cascade-3 is a 30B MoE with 3B active parameters, 1M context and OpenMDW 1.1 weights: benchmark table vs Qwen4 35B-A3B, architecture, and the vLLM command to run it."
tags: [nvidia, nemotron, open-weights, coding-agent]
draft: false
ogImage: "../../../assets/images/blog/nemotron-cascade-3-cover.png"
---

![Nemotron-Labs Cascade-3 benchmark results published on its Hugging Face model card](../../../assets/images/blog/nemotron-cascade-3-cover.png)

*The benchmark figure from NVIDIA's model card (2026-12-18): Cascade-3 in teal against Qwen3.6 35B-A3B, Qwen3.8 27B, Qwen4 35B-A3B, Inkling 2 Mini and Muse Glimmer-30B.*

NVIDIA's Nemotron Labs shipped another open-weights coding model on December 18, 2026: **Nemotron-Labs Cascade-3-30B-A3B**. It is a 30-billion-parameter mixture-of-experts model that activates about 3B parameters per token, post-trained from the same base as Cascade-2, and released under the OpenMDW 1.1 license with weights on Hugging Face.

The pitch is narrow and specific: agentic coding. NVIDIA says it built nearly one million environments and tasks across software engineering, terminal use, front-end coding, cybersecurity and 3D creation, then trained with Cascade RL and multi-domain on-policy distillation (MOPD). A technical report is still promised "soon", so for now everything below comes from the model card and research page.

![Nemotron-Labs Cascade-3-30B-A3B on Hugging Face (captured 2026-12-19)](../../../assets/images/blog/nemotron-cascade-3-2.png)

*The model page on Hugging Face (captured 2026-12-19): OpenMDW 1.1 license, 32B params in Safetensors, eight quantized variants, 111 likes.*

## Benchmark table: where it wins and where it doesn't

All numbers are NVIDIA's own, taken from the model card published 2026-12-18.

| Benchmark | Cascade-3 30B-A3B | Qwen3.6 35B-A3B | Qwen4 35B-A3B | Muse Glimmer-30B |
|---|---|---|---|---|
| SWE Verified | 75.7 | 73.4 | — | 76.0 |
| SWE Pro V1 | 59.4 | 49.5 | — | 51.2 |
| SWE Multilingual | 73.1 | 67.2 | — | 66.9 |
| DeepSWE v1.1 | 55.4 | — | 61.8 | — |
| Terminal Bench 2.1 | 85.3 | 44.9 | 85.7 | 51.7 |
| Terminal Bench 4.0 | 19.1 | 0 | 19.9 | — |
| Terminal Bench 4.1 | 18.5 | 0 | 21.2 | — |
| NL2Repo | 55.6 | 29.4 | 51.7 | — |
| CyberGym | 74.5 | 38.5 | — | — |
| GPQA-Diamond | 84.8 | 86.0 | — | 83.5 |
| HLE (no tool) | 15.4 | 21.4 | — | 22.0 |

Read it carefully rather than trusting the headline. Cascade-3 is essentially tied with Qwen4 35B-A3B on Terminal Bench 2.1 (85.3 vs 85.7) and clearly ahead of the same-size Qwen3.6 35B-A3B on most rows. But it **loses** to Qwen4 on DeepSWE v1.1 (55.4 vs 61.8), Terminal Bench 4.0 (19.1 vs 19.9) and 4.1 (18.5 vs 21.2), and trails both Qwen and Muse Glimmer on HLE without tools (15.4 vs 21.4 and 22.0). It also sits below Muse Glimmer-30B on SWE Verified and Qwen3.8 27B on GPQA-Diamond (89.2). "Best-in-class" in NVIDIA's wording applies to the 3B-active weight class, not to every column.

Missing scores are not failures — the card marks them with a dash when the competing model's vendor didn't report that benchmark.

## How those numbers were produced

The evaluation setup is disclosed on the card, which is worth checking before comparing across vendors:

- For SWE benchmarks: `mini-swe-agent 2.1.0`, temperature 1.0, top_p 0.95.
- For terminal benchmarks: `mini-swe-agent 2.4.6` and Claude Code 2.1.332, same sampling settings.
- The card says Cascade-3 is supported in mini-swe-agent, Claude Code, OpenCode and OpenHands.

These are self-reported results with no third-party reproduction yet, and the card itself notes that different models were run with different harnesses (Meta's SWE-Bench Pro figures used the original 731-task set, Qwen used a corrected set). Treat cross-vendor rows as directional.

## Architecture

| Property | Value |
|---|---|
| Architecture | `NemotronHForCausalLM` (`nemotron_h`) |
| Total parameters | 31,577,937,344 (~30B) |
| Activated parameters | ~3B |
| Layers | 52: 23 Mamba, 23 MoE, 6 attention |
| Hidden size | 2,688 |
| Routed experts | 128, 6 selected per token |
| Shared experts | 1 |
| Attention / KV heads | 32 / 2 |
| Vocabulary | 131,072 |
| Context limit (config) | 1,048,576 tokens |

The hybrid stack — mostly Mamba and MoE layers with only six full-attention layers — is what keeps the KV cache small at long context. Note that 1,048,576 is the configured limit, not a claim that quality holds at a million tokens; NVIDIA reports nothing about long-context degradation.

## How to run it

The card's quick start targets vLLM 0.25.1 or newer on a single GPU, served with `--max-model-len 1048576` and the `nano_v3` reasoning parser downloaded from the repo. The essentials:

```shell
MODEL_ID=nvidia/Nemotron-Labs-Cascade-3-30B-A3B
PARSER_PATH=$(hf download "$MODEL_ID" scripts/nano_v3_reasoning_parser.py)
vllm serve "$MODEL_ID" \
  --served-model-name nemotron-cascade-3 \
  --port 8000 --tensor-parallel-size 1 --dtype bfloat16 \
  --max-model-len 1048576 \
  --reasoning-parser nano_v3 --reasoning-parser-plugin "$PARSER_PATH" \
  --enable-auto-tool-choice --tool-call-parser qwen3_coder \
  --trust-remote-code
```

That exposes an OpenAI-compatible endpoint at `http://localhost:8000/v1`, so any agent that takes a custom base URL — Codex CLI, Claude Code via a compatible gateway, OpenCode — can point at it. The chat template defaults to thinking mode; `enable_thinking=False` gives an instruct prompt with an empty reasoning block.

Hardware reality: NVIDIA lists Hopper (1–8× H100 or H200) and Blackwell (GB200) as tested. In BF16 the weights alone are about 63 GB (31.6B × 2 bytes) before KV cache, so this is not a laptop model — the card lists quantized checkpoints separately, and HF's model tree shows eight quantizations, but NVIDIA's own tested configuration is data-center GPUs. The API also isn't on Poixe: `/v1/models` on 2026-12-19 (185 IDs) had no nemotron entry, so if you want to try it without an H100, a hosted inference provider is the only path for now.

## Why it matters

At 3B active parameters, Cascade-3 hits terminal and SWE numbers that require a much larger model to beat just weeks ago, and the gap between "open 30B" and "closed frontier" on agentic coding keeps narrowing. The catch is the same as always: harness-dependent scores, self-reported, with a technical report not yet published. For a team already running vLLM on H100s, it is a cheap model to benchmark against its own workloads — and the eval harnesses NVIDIA used are named, so the test is reproducible.

## Sources

- NVIDIA Nemotron Labs, Nemotron-Labs Cascade-3 (published 2026-12-18): https://research.nvidia.com/labs/nemotron/nemotron-cascade-3/
- Hugging Face model card, including benchmark table, architecture and vLLM quick start: https://huggingface.co/nvidia/Nemotron-Labs-Cascade-3-30B-A3B
- OpenMDW License Agreement 1.1: https://openmdw.ai/license/1-1/
- Poixe AI model list (185 IDs, queried 2026-12-19): https://api.poixe.com/v1/models · docs: https://docs.poixe.com/
