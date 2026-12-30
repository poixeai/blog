---
title: "Ant's LLaDA3.0-Air-Preview is a 125B vision-language model that drafts with block diffusion and verifies in one AR pass (3.27× end-to-end)"
pubDatetime: 2026-12-30T19:25:00Z
modDatetime: 2026-12-30T19:25:00Z
description: "inclusionAI published LLaDA3.0-Air-Preview on Hugging Face on December 30, 2026 under MIT: a 125B MoE vision-language model built on Ling-3.2-Air that uses self-speculative decoding — block diffusion drafts tokens in parallel, one autoregressive pass verifies them, no separate draft model. Vendor numbers: 3.27× end-to-end on general tasks, 73.03 on Terminal-Bench 2.1, 93.33 on AIME 2026; it needs 4 GPUs and about 233 GiB, and there is no hosted API yet."
tags: [open-source, multimodal, diffusion, llm-inference, ant-group]
draft: false
ogImage: "../../../assets/images/blog/llada-3-0-air-preview-cover.png"
---

![inclusionAI's official LLaDA3.0 page: title, the Chinese subtitle for block-diffusion drafting plus autoregressive verification, and the chip heat-source demo card](../../../assets/images/blog/llada-3-0-air-preview-cover.png)

*inclusionAI's official model page, captured 2026-12-31: "千亿参数级视觉语言模型 · 块扩散并行起草，自回归整段验证" — a 100B-class vision-language model that drafts in parallel with block diffusion and verifies the whole block autoregressively.*

Ant Group's inclusionAI published **LLaDA3.0-Air-Preview** on Hugging Face at 08:16 UTC on December 30, 2026 under the MIT licence. It is a vision-language model with over 100 billion parameters — the safetensors index counts 125B — built on Ling-3.2-Air, a 124B-A5.5B mixture-of-experts model with hybrid attention (KDA plus Gated MLA). About 5.5 billion parameters are active per token.

What makes it different from the other open-weight VLMs this month is how it decodes. There is no separate draft model. The same weights draft and verify.

## Self-Spec: draft with block diffusion, verify with one AR pass

LLaDA3.0-Air-Preview is trained with two objectives at once: next-token prediction and masked block reconstruction. That is what lets one checkpoint generate either one token at a time or a whole block in parallel.

- **Block diffusion (BD)** proposes several tokens in parallel.
- **A single autoregressive (AR) pass** checks the draft. Drafter and verifier share the backbone and the output head, so there is nothing extra to load, train or keep in sync.
- **BiKDA** lets tokens attend both ways inside a block while keeping causal order between blocks.
- **SOLDIFF** learns which masked tokens to reveal first during training.
- A **correction head** rescores later draft candidates using earlier draft tokens, without another pass through the backbone.

The model card's diagram shows top-1 verification while the recommended sampling preset uses rejection sampling. The correction head is only used when `temperature > 0` and `top_k = 20`; greedy decoding, plain AR and standalone BD all bypass it.

![LLaDA3.0-Air-Preview model card: introduction paragraph and the three headline metrics, captured from Hugging Face on 2026-12-31](../../../assets/images/blog/llada-3-0-air-preview-2.png)

*The model card's own summary, captured 2026-12-31: end-to-end speedups of 3.27× general, 2.44× agentic, 2.58× vision-language.*

## The speed numbers, and what they are measured against

inclusionAI's speedups are against **autoregressive decoding of the same BF16 model**, not against a smaller baseline:

| Workload | Benchmarks | Decoding | End to end |
| :--- | ---: | ---: | ---: |
| General | 6 | 3.38× | 3.27× |
| Agentic | 6 | 3.35× | 2.44× |
| Vision-language | 4 | 2.65× | 2.58× |

Per-benchmark rows range from 2.18× end-to-end (BFCL v4) to 3.86× (OlympiadBench). A separate single-request test on six math and coding benchmarks gave 2.29× (LiveCodeBench v6) to 4.05× (MATH-500). The gap between the two agentic columns is the honest part: model steps get 3.35× faster, but tool latency does not, so an end-to-end agent run improves by 2.44×.

## What it claims on benchmarks

Nineteen benchmarks: 8 general, 6 agentic, 5 vision-language. Highlights from the card:

| Benchmark | Score |
| :--- | ---: |
| AIME 2026 | 93.33 |
| GPQA Diamond | 86.11 |
| OlympiadBench | 87.41 |
| LiveCodeBench v6 | 79.52 |
| HLE (text only) | 27.34 |
| Terminal-Bench 2.1 | 73.03 |
| SWE-bench Pro | 51.98 |
| BrowseComp | 82.57 |
| BFCL v4 | 71.81 |
| MMMU-Pro Vision | 75.66 |
| OmniDocBench 1.5 | 90.82 |
| GDPval-AA v2.1 | 1496.90 |

These are vendor numbers with settings that vary across models. The card notes step-level scoring for SciCode, the Claude Code harness for SWE-bench Pro and AA-partial scoring for AutomationBench v1.0.6.

## What it takes to run

This is not a laptop model. The snapshot is about **233 GiB**, and the quick start needs **four GPUs** with BF16 and FlashAttention-3, on Linux, using the `asahi/llada3_moe` branch of SGLang. The documented launch command is four-way tensor parallel with `--max-running-requests 1` and `--llada3-fast self-spec`, so the preset serves **one active request at a time** — per-request speed and throughput are different questions here.

- **Context:** 262,144 tokens natively; the default command serves up to 73,728 with YaRN off. A 4× YaRN override reaches 1,048,576 combined input and output, but the card says multimodal accuracy near 1M tokens is unverified.
- **Defaults:** thinking is on in the chat template; the recommended thinking preset is `temperature=1.0`, `top_p=0.95`, `top_k=20`. Greedy or `top_k=1` disables the correction head.
- **Telemetry:** `usage.tpf` reports generated tokens per forward pass, counting drafting and verification.
- **Modalities:** image-text-to-text, Chinese and English. Vision text-only mode is available with `--disable-llada3-vision`.

## The catch

- **It is a preview.** The Hugging Face repository was still being edited at 14:20 UTC, six hours after upload, per OrcaRouter's write-up. Other lab previews have changed weights before a stable release.
- **No hosted API.** As of December 31, 2026, `api.poixe.com/v1/models` lists 188 model IDs and none of them is a LLaDA model, so you cannot call this through a relay today; you self-host or wait.
- **Speed and quality were measured separately.** The card's own limitations section says speedups vary with workload, hardware and serving settings, and warns to double-check small labels, units and calculations in visual tasks.
- **Four GPUs, one request at a time** is the documented configuration. Any throughput claim needs a different serving setup, and the card does not give one.
- **Block diffusion is not new** — this is the same LLaDA family that shipped the LLaDA3.0-Live full-duplex voice model two days earlier. Air-Preview is the vision-language branch of that line.

## Sources

- [Hugging Face: inclusionAI/LLaDA3.0-Air-Preview](https://huggingface.co/inclusionAI/LLaDA3.0-Air-Preview) — model card, README and config, read 2026-12-31 (repo created 2026-12-30 08:16 UTC, MIT)
- [inclusionAI official LLaDA3.0 page](https://www.inclusion-ai.org/LLaDA3.0) — architecture and self-speculative decoding explainer
- [SGLang LLaDA3 preset (asahi/llada3_moe branch)](https://github.com/AsaHIXx/sglang/blob/d3506c46fcf6362205f06a840058de0072a613b7/examples/llada3/README.md)
- [OrcaRouter, "LLaDA3.0-Air-Preview: Ant's Open VLM With 3.27x Speedup"](https://www.orcarouter.ai/blog/llada-3-0-air-preview-release) — repo metadata, parameter count, edit timestamps
- [alfw.ai, "LLaDA3.0-Air: 3.27× Speedup, Four-GPU Serving Setup"](https://alfw.ai/article/llada30-air-preview-124b-self-spec-233gib) — speedup caveats and single-request preset
- `https://api.poixe.com/v1/models`, read 2026-12-31 (188 IDs, no LLaDA model)
- [poixe.com/pricing](https://poixe.com/pricing)
