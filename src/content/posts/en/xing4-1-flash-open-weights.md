---
title: "China Telecom's Xing4.1-Flash: a 285B open-weights agentic model trained on 8,192 Ascend 910C chips (December 2026)"
pubDatetime: 2026-12-30T21:15:00Z
modDatetime: 2026-12-30T21:15:00Z
description: "Xing4.1-Flash appeared on Hugging Face on December 30 under Apache 2.0: 285B MoE (17B active), native 1M context, MLA + DSA + IndexShare, trained with MindSpore on 8,192 Ascend 910C chips. Specs, the model card's benchmark table (SWE-Bench ProMax 65.6), how to serve it on 8×80GB, and what an API costs today."
tags: [china-telecom, open-weights, ascend, agentic-coding, model-release]
draft: false
ogImage: "../../../assets/images/blog/xing4-1-flash-open-weights-cover.png"
---

![Hugging Face model card for XingChen-AGI/Xing4.1-Flash, captured 2026-12-31: 8,192 Ascend 910C chips + MindSpore, 285B total / 17B active parameters, native 1M context](../../../assets/images/blog/xing4-1-flash-open-weights-cover.png)

*Hugging Face model card, captured 2026-12-31: 285B total / 17B active parameters and 8,192 Ascend 910C chips.*

China Telecom's AI unit published **Xing4.1-Flash** on Hugging Face on **December 30, 2026** — no announcement, just a repository under `XingChen-AGI` that appeared at 07:27 UTC and filled in through the day. It is a **285B-parameter sparse MoE** (17B active per token) built for agentic coding and long-horizon agent tasks, with a **native 1M-token context**, **Apache 2.0** weights, and one headline claim that matters more than the benchmarks: it was trained on **8,192 Huawei Ascend 910C chips** with the domestic **MindSpore** framework.

By the Hugging Face API's own numbers (read 2026-12-31), the repo holds **572.3 GB** of files and the safetensors metadata sums to 286.1B parameters (the card rounds to 285B). The weights in the repo are PyTorch safetensors converted from the native MindSpore format, so they load in Transformers, SGLang and vLLM.

## Specs, from the model card

| Field | Value |
| :--- | :--- |
| Developer | China Telecom Artificial Intelligence Technology (Beijing) Co., Ltd. |
| License | Apache 2.0 |
| Architecture | Sparse MoE: 285B total / 17B active per token; 45 layers, hidden size 4096, dense FFN 18432 |
| Attention | MLA + DeepSeek Sparse Attention (DSA) + IndexShare (one top-K index shared by every 4 layers, 75% fewer indexer runs) |
| Context | Native 1M tokens |
| Training | 8,192 Ascend 910C chips, MindSpore; co-designed for the chip (wide-and-shallow layout, "split inside super-node, replicate across super-nodes" parallelism) |
| Vocabulary | Tuned for agents and code: token compression +16% on agent workloads, +23% on coding |
| Formats | MindSpore (native), PyTorch safetensors (provided) |
| Features | Thinking on/off (no levels), structured output, function calling via OpenAI-compatible API |

The card lists Codex, OpenCode, Pi, Claude Code and WorkBuddy as agent harnesses the model was tested under.

## Benchmark table (vendor's own, with caveats)

From the model card, three columns: Xing4.1-Flash vs DeepSeek-V4.1-Flash-1017 vs GLM-5.3. Scores marked † come from Artificial Analysis; the rest are internal evaluations.

| Benchmark | Xing4.1-Flash | DeepSeek-V4.1-Flash-1017 | GLM-5.3 |
| :--- | ---: | ---: | ---: |
| Terminal-Bench 4.1 (AA) | 50 † | 32.3 † | 40.9 † |
| Terminal-Bench-Science 0.1 (AA) | 32 † | 13.8 † | 9.5 † |
| SWE-Bench ProMax | 65.6 | 45 | 61.8 |
| SWE-Bench Science | 56.3 | 30 | 42.9 |
| CyberGym | 89.8 | 84.8 | 82.8 |
| BlenderWorld | 57.39 | 61.9 | 46.87 |
| MMLU-Pro | 86.8 | 87.8 | 88 |
| IMOAnswerBench-Verified | 94 | 95.25 | 75.25 |

Read the footnotes before quoting those numbers. SWE-Bench ProMax used `mini-swe-agent 2.4.6` with 200K context and 300 turns; SWE-Bench Science used `OpenCode 1.14.50` with 512K context and a 2-hour per-task timeout; Active-SWE used Claude Code 2.1.318; several rows are graded by other models (gpt-5.4, gpt-6.1-sol, Claude Opus 5.5). Only five rows carry the † mark, so most of the table is **self-reported**, not an independent leaderboard. The model also trails both comparison models on MMLU-Pro and BlenderWorld.

Context on Terminal-Bench 4.1: 50 puts it well behind the leaders — third-party tracking snapshot (December 30, 2026) lists Claude Code with Claude Opus 5.6 at 70.3% and Codex with GPT-6.3 Astra at 68.18% on the same leaderboard. The pitch here is the price of weights and the hardware story, not state-of-the-art capability.

![Xing4.1-Flash evaluation results table from the Hugging Face model card, captured 2026-12-31](../../../assets/images/blog/xing4-1-flash-open-weights-2.png)

*The model card's evaluation table, captured 2026-12-31. Only rows marked † come from Artificial Analysis; the rest are internal evals.*

## How to serve it

Hugging Face's Inference Providers section says "This model isn't deployed", so no hosted inference is bundled. Self-hosting is the documented path:

- **vLLM**: official out-of-tree plugin `XingChen-AGI/xing4-vllm-plugin`; start with `--tensor-parallel-size 8 --trust-remote-code --reasoning-parser xing4_0 --tool-call-parser xing4_0`.
- **SGLang**: PR #63234 (2026-12-30) — build from source; `--tp-size 8 --reasoning-parser xing4_0 --tool-call-parser xing4_0`.
- **Ascend NPU**: vLLM-Ascend per the Preview repo's tutorial.

The card says BF16 weights alone need about **8×80 GB** of GPU memory at TP=8, and the native 1M context needs more as the context grows. Once running, the server exposes an OpenAI-compatible endpoint at `http://localhost:8000/v1`, model name `Xing4.1-Flash`. Recommended sampling: temperature 0.8 / top_p 0.95 / repetition_penalty 1.05 for agent and code, 1.0 / 0.95 / 1.05 for reasoning, 0.6 / 0.95 / 1.05 for general chat.

## What about an API?

The card links China Telecom's TeleAI open platform, but the card itself lists **no per-token price**, and as of 2026-12-31 we found no published price list for `Xing4.1-Flash` on it. It is also **not** in Poixe AI's model list: `https://api.poixe.com/v1/models` returned 188 IDs on 2026-12-31 and none of them is Xing / TeleChat.

If you want an open-weights coding model through an API key today, these are the ones actually on Poixe's list, with the 8.0折 rate applied to official list prices:

| Model ID (Poixe) | Official list (in / out per 1M) | 8.0折 (in / out) |
| :--- | :--- | :--- |
| `deepseek-v4-flash` | $0.30 / $1.20 | $0.24 / $0.96 |
| `qwen3-coder-480b-a35b-instruct` | $0.82 / $3.28 | $0.66 / $2.62 |
| `kimi-k2.7-code` | $0.96 / $3.97 | $0.77 / $3.18 |
| `kimi-k3` | $2.94 / $14.71 | $2.35 / $11.77 |

(Figures from `price_v2` and `/v1/models`, read 2026-12-31; base URL `https://api.poixe.com/v1`, minimum top-up $5.)

## The fine print

- **The license is Apache 2.0, the disclaimer is not.** The card asks that the model not be used for services that violate Chinese law or are published as an internet service without security review and filing — standard wording for domestic Chinese models, but worth knowing before you put it behind a public product.
- **Most benchmarks are internal.** Treat 65.6 on SWE-Bench ProMax as a vendor number until Artificial Analysis or another third party lists Xing4.1-Flash.
- **The hardware story is the real story.** 8,192 Ascend 910C chips plus MindSpore, with an architecture co-designed around the chip (strong matrix units, weaker vector units), is the part competitors cannot copy quickly. The weights being Apache 2.0 is a bonus, not the headline.
- **572 GB is not a laptop model.** The quantized variants are already appearing, but there is no first-party INT4 or small variant in the main repo.

## Sources

- [Hugging Face — XingChen-AGI/Xing4.1-Flash](https://huggingface.co/XingChen-AGI/Xing4.1-Flash) (model card, English and Chinese versions, read 2026-12-31)
- [Hugging Face API — model metadata](https://huggingface.co/api/models/XingChen-AGI/Xing4.1-Flash) (572.3 GB storage, safetensors parameter count; read 2026-12-31)
- [arXiv:2611.22115 — TeleChat to Xing4: Advancing Frontier Agentic Models on Domestic Chips and Frameworks](https://huggingface.co/papers/2611.22115) (technical report referenced by the card)
- [arXiv:2603.12201 — IndexShare](https://arxiv.org/abs/2603.12201) (attention index sharing referenced by the card)
- [AIModelRace — agent updates](https://aimodelrace.com/agents/updates/) (Terminal-Bench 4.1 leaderboard snapshot, December 30, 2026)
- [Poixe Docs — 模型价格](https://docs.poixe.com/cn/docs/models-pricing/pricing.md) and `https://api.poixe.com/v1/models` (188 IDs) and `https://backend.poixe.com/api/tool/price_v2` (8.0折), read 2026-12-31
- [Poixe AI pricing](https://poixe.com/pricing)
