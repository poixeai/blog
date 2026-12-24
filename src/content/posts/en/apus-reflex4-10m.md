---
title: "APUS Reflex4-10M goes open weight: 10M-token memory, a 96 GB GPU minimum and a decision head that skips chain-of-thought (December 2026)"
pubDatetime: 2026-12-25T02:20:00Z
modDatetime: 2026-12-25T02:20:00Z
description: "APUS open-sourced Reflex4-10M under Apache 2.0 on December 21, 2026: a Qwen4-35B-A3B fine-tune with a 64M decision head, a six-slot latent loop and NVMe-offloaded KV memory that stretches a 1M native window to 10M text tokens. Specs, hardware bill, benchmark deltas and the four asterisks behind the 10M claim."
tags: [open-source, long-context, local-llm, decision-model]
draft: false
ogImage: "../../../assets/images/blog/reflex4-10m-cover.png"
---

![APUS Reflex4 10M official banner: Decide Faster. Think Deeper. Remember Longer.](../../../assets/images/blog/reflex4-10m-cover.png)

*Image: official cover from the APUS-Reflex4-10M model card on Hugging Face.*

APUS AI Lab put Reflex4-10M on Hugging Face on 2026-12-21 under Apache 2.0, with the weights and its serving runtime in one download. It is not a new pretrain: it is a surgical fine-tune of Alibaba's Qwen4-35B-A3B (35B total, ~3B active per token), with a 64M-parameter decision head bolted onto layers 28–39, a six-slot latent loop, and a sparse memory selector across the global attention layers. The pitch fits on a banner: decide without writing out chain-of-thought, and remember up to 10 million tokens of text.

The model card is unusually specific about where those claims stop, which is the interesting part.

## Five things the model actually does

| Capability | Mechanism | What you get |
|---|---|---|
| General generation | Shared multimodal backbone | Normal chat, document questions, code |
| Instant decisions | 64M Transformer decision head | Option probabilities in one pass, no CoT tokens |
| Latent reasoning | Six-slot latent loop, depth T1/T2/T3 | Revisits evidence and rescores, still without CoT tokens |
| Multimodal decisions | Shared decision module | Score text, one screenshot, or six ordered video frames |
| Scalable memory | APUS-HASA retrieval + APUS-FlashKV tiers | Evidence retrieval across a 10M-token text context |

The decision path is the genuinely different bit. Instead of generating a rationale and then an answer, the head reads the context and returns calibrated probabilities for each option. Depth 2 and 3 loop back over six request-local memory slots to update the scores — the service defaults to depth 3, while the model card warns that extra passes can turn correct answers into incorrect ones, so `depth=1` exists for immediate scoring.

## The 10M number has four asterisks

1. **Native window is 1M.** The last nine million tokens come from APUS-FlashKV: during prefill the original BF16 KV blocks are written to NVMe; reads check a RAM cache first and fetch missing blocks from SSD. At maximum length that is roughly 200 GiB of KV data that no longer has to fit in GPU memory — and 245 GiB of local NVMe scratch, plus 256 GB+ of host RAM to go with it.
2. **Text only, fresh context per request.** The model card says the 10M capacity applies to document questions and long decisions, each request starts with a fresh context, and retrieval quality depends on the document and the task.
3. **Short generation is capped much lower.** Short generation and native decisions default to 8,192 tokens, configurable up to 65,536.
4. **The OpenAI-compatible serving tops out at 1M.** `vllm` and `sglang` serve `/v1/chat/completions` with APUS-HASA HotSwap, default 131,072 tokens, configurable to 1,048,576 via `APUS_CONTEXT`. The 64M decision head, the latent loop and the 1M→10M NVMe offload only exist in the `unified` runtime. The standalone APUS-FlashKV-Engine (full 1M–10M serving with continuous batching, prefix caching and tool calling) is announced as a roadmap item, not shipped.

## The hardware bill

| Item | Requirement |
|---|---|
| GPU | One NVIDIA card with 96 GB+ VRAM (RTX PRO 6000 96 GB; verified reference: H200 141 GB) |
| Host RAM | 128 GB+ (256 GB+ recommended for 10M contexts) |
| GPU weight footprint | ~65–70 GiB in unified mode; the ~38 GiB PLE table stays in host RAM |
| Disk | ~115 GB for weights, 245 GiB NVMe scratch for maximum-length requests |
| OS / stack | Linux x86-64, Python 3.12, `uv`, Hugging Face CLI |

This is squarely a workstation-and-server model. The model card even tells you to verify ~115 GB of shards with `sha256sum` before trusting the download, which is a fair hint about how this gets deployed.

## Benchmarks: tiny averages, honest losses

![APUS Reflex4-10M official long-context benchmark chart: six suites and the equal-weight average](../../../assets/images/blog/reflex4-10m-2.png)

*Image: long-context benchmark chart from the official model card. Vendor-run, 631 locked questions.*

| Benchmark | Reflex4-10M | Qwen4-35B-A3B | Qwen3.8-27B |
|---|---|---|---|
| AA-LCR (long reasoning) | **81.0** | 77.0 | 80.0 |
| MRCR v2 (1M multi-needle) | **63.6** | 62.1 | 58.9 |
| LongBench-Pro | **67.0** | 66.0 | 65.2 |
| RULER-13 | 82.7 | 83.1 | **87.1** |
| LongMemEval | 81.1 | **83.3** | 73.3 |
| BEAM-1M | 44.2 | **45.4** | 45.0 |
| 6-bench average | **69.9** | 69.5 | 68.3 |

The equal-weight average is +0.43 points over the Qwen4 base it was tuned from — and it loses three of the six suites outright. On the paired agent suites it is more convincing where the training targeted decisions: AutomationBench 1.5 task pass 90.0 vs 80.0, Terminal-Bench 2.0 a straight tie at 87.5, LiveCodeBench v6 74.3 vs 73.7, AA-Briefcase 128K 63.5 vs 60.3. It is worse on HealthBench Pro (63.6 vs 64.7) and DeepSWE v1.1 (60.2 vs 61.8). All of this is the vendor's own harness, 1:1 against the unmodified base under the same `xhigh 128K` protocol, and not independently reproduced.

So the honest read: the value is the decision head and the NVMe memory trick, not a new capability tier. If you need better long-context scores, the base model is basically the same model.

## Trying it

```bash
hf download apus-ailab/APUS-Reflex4-10M --local-dir ./APUS-Reflex4-10M
cd ./APUS-Reflex4-10M
sha256sum -c --quiet SHA256SUMS
bash quickstart.sh doctor
bash quickstart.sh run --install
bash quickstart.sh check unified --wait 900 --depth 1
```

For an OpenAI-compatible server instead of the unified runtime: `bash quickstart.sh run vllm --install`, then hit port 8000. As of 2026-12-25 there is no `apus` or `reflex4` entry in Poixe AI's `/v1/models` list (188 IDs), so you self-host or wait for a hosted endpoint. If you just want a Qwen-family baseline to compare against, Poixe lists models such as `qwen3-235b-a22b` and `qwen3-coder-480b-a35b-instruct` at 0.8× official list price.

The repo had 21 likes and 186 downloads when checked on 2026-12-25 — early days for a model that needs a 96 GB GPU to feel the point of it.

## Sources

- APUS-Reflex4-10M model card (architecture, limits, hardware, benchmark tables): https://huggingface.co/apus-ailab/APUS-Reflex4-10M (accessed 2026-12-25)
- Hugging Face model metadata (`createdAt` 2026-12-21, license apache-2.0, downloads, likes): https://huggingface.co/api/models/apus-ailab/APUS-Reflex4-10M (accessed 2026-12-25)
- AI.info, "APUS releases Reflex4 with up to 10 million tokens of text memory" (2026-12-24): https://ai.info/news/apus-reflex4-10m-open-source-model
- Pandaily, "APUS Releases and Open-Sources Reflex 4 Decision Model With Up to 10 Million Token Context" (2026-12-22): https://pandaily.com/apus-reflex-4-decision-model-open-source-10-million-token-context
- Poixe AI `GET https://api.poixe.com/v1/models` → 188 IDs, no apus/reflex4 entry; Qwen IDs checked 2026-12-25
- Poixe AI docs, pricing and 8折 example: https://docs.poixe.com/cn/docs/models-pricing/pricing.md (accessed 2026-12-25)
