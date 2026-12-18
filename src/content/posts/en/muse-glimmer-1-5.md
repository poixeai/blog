---
title: "Muse Glimmer 1.5: Meta's 30B open-weights coding model that runs on one consumer GPU (December 2026)"
pubDatetime: 2026-12-18T22:12:00Z
modDatetime: 2026-12-18T22:12:00Z
description: "Meta released Muse Glimmer 1.5 on December 18, 2026: a 30B dense multimodal model under Apache 2.0 that scores 74.1 on DeepSWE v1.1, fits a 1M-token context in 32 GB of RAM with 4-bit KV cache, and ships with muse-inference — a three-command local server with an OpenAI-compatible API."
tags: [meta, muse-glimmer, open-weights, local-llm, coding-agent]
draft: false
ogImage: "../../../assets/images/blog/muse-glimmer-1-5-cover.png"
---

![Official Muse Glimmer 1.5 launch graphic from Meta Research](../../../assets/images/blog/muse-glimmer-1-5-cover.png)

*Meta's official launch graphic for Muse Glimmer 1.5 (research.meta.ai, December 18, 2026).*

Meta's local model line got a serious upgrade on **December 18, 2026**. Muse Glimmer 1.5 is a 30-billion-parameter dense multimodal model, released under Apache 2.0, that Meta says runs agentic coding workloads on a Mac or PC with a single consumer GPU. The headline number is the jump from the previous version: on Meta's own DeepSWE v1.1 table, Glimmer 1.5 (xhigh) scores **74.1**, against **4.4** for Muse Glimmer 1.0 (high) and **63.0** for Qwen4-35B-A3B (xhigh).

That is a big enough leap that it changes what "local coding model" means. Weights are on Hugging Face and dev.meta.ai in BF16 plus two quantized variants, and Meta shipped an open-source runtime, `muse-inference`, that starts an OpenAI-compatible server in three commands.

## What Meta released

| Item | Detail |
|---|---|
| Model | Muse Glimmer 1.5 — 30B dense causal transformer with a perception encoder (~29.6B total parameters per the model card) |
| License | Apache 2.0 |
| Inputs | Text, image and video; reasoning effort `low` to `xhigh` |
| Context | 1M+ tokens per the model card |
| Weights | Full-precision BF16, plus INT4 and NVFP4 checkpoints and DFlash-2 drafters |
| Where | Hugging Face `meta-models/Muse-Glimmer-1.5-30B` and dev.meta.ai |
| Runtimes | `muse-inference`, llama.cpp, ExecuTorch; vLLM and SGLang for serving; TorchTitan for fine-tuning |

Meta describes Muse Glimmer 1.5 as the same architecture as Glimmer 1.0 — still 30B — and says it reasons with shorter traces and makes fewer tool calls, which is where the efficiency claim comes from: fewer output tokens for the same task.

## Benchmarks

Meta's launch table (reasoning at xhigh for Glimmer 1.5, high for 1.0). All figures are Meta's published numbers:

| Benchmark | Glimmer 1.5 (xhigh) | Glimmer 1.0 (high) | Qwen4-35B-A3B (xhigh) |
|---|---|---|---|
| DeepSWE v1.1 | 74.1 | 4.4 | 63.0 |
| FrontierCode-AA 2.0 | 26.2 | 1.3 | 16.1 |
| Agents' Last Exam v1.1 | 39.7 | 13.2 | 28.9 |
| AutomationBench-AA | 65.0 | 6.8 | 57.9 |
| AA-Briefcase v1.1 (Elo) | 1,547 | 480 | 1,485 |
| OSWorld v2.1 | 32.1 | 1.9 | 17.2 |
| VideoMME v2 | 66.0 | 52.3 | 62.8 |
| HLE Diamond-AA | 24.7 | 9.1 | 11.1 |
| AA-Omniscience v1.1 | -5.9 | -32.0 | 2.0 |

Independent testing lines up on the coding/agent story, not on world knowledge. [Artificial Analysis](https://artificialanalysis.ai/articles/meta-muse-glimmer-1-5) scores Muse Glimmer 1.5 at **31 on its Intelligence Index v5.1** — the highest of any open-weights model under 40B parameters, 7 points ahead of Qwen4 35B A3B (24) and comfortably above models 30 times its size such as Mistral Large 4 (24), though still behind Amazon Ergo (35). Its weak spot is recall: AA-Omniscience accuracy dropped from 28% to 21%, and the model now declines to answer 51% of questions (up from 5%), which cut its hallucination rate from 84% to 34%. It is a coder and tool-user, not an encyclopedia.

## Running it locally

Memory is the main constraint for a 30B model, and Meta published numbers for the quantized builds:

| Quantization | Target hardware | Weights + 1M KV cache | Reported degradation |
|---|---|---|---|
| INT4 | Apple Silicon, pre-Blackwell NVIDIA, AMD and Intel GPUs, CPUs | ~22.1 GiB | 2.0% |
| NVFP4 | NVIDIA Blackwell+ (e.g. RTX 50-series) | ~21.8 GiB | 1.3% |

Both figures exclude 2.5–3.5 GiB of runtime buffers. Meta's note: a 24 GiB GPU fits 512K tokens of context, or 1M if the vision encoder is offloaded to the CPU. With 4-bit KV-cache quantization, 32 GB of RAM is enough for a 1M-token context. In the launch post's hardware table, Muse Glimmer 1.5 is one of three models — with Inkling 2 Mini and Qwen4-35B-A3B — that fit the 24 GB tier alongside RTX 4090, RX 7900 XTX and Arc Pro B60.

![Hugging Face model page for meta-models/Muse-Glimmer-1.5-30B showing the Apache 2.0 license and 30B parameter count](../../../assets/images/blog/muse-glimmer-1-5-2.png)

*The Hugging Face model card, captured 2026-12-19: Apache 2.0, 30B params, BF16 weights, with two drafters and six quantizations linked from the sidebar.*

The fastest path to a running server is Meta's own runtime. It installs from PyPI with `uv`, runs on macOS 26.2+ on Apple silicon, Linux with an NVIDIA GPU (CUDA 13.2 driver) or AMD (ROCm 10.0), and needs Python 3.11+:

```bash
uv pip install muse-inference
muse-inference pull glimmer_1_5
muse-inference serve
```

`serve` listens on `http://127.0.0.1:8000` with an OpenAI-compatible API that skips key checks. It supports tool calls, image inputs and `reasoning_effort` of `low` / `medium` / `high` / `xhigh`. You can point any OpenAI client at it, or hand `serve` a client name to launch that client against the local server — the docs list `muse`, `pi`, `omp`, `hermes`, `opencode` and `open-webui`. Useful flags: `--context` (more context, more memory), `--concurrency`, `--port`, and `--kv-storage q4_gs32_zpf16`, which keeps the full-attention KV cache in 4 bits and uses about a third of the memory.

## Availability and pricing

There is no public per-token Meta API price to quote. Artificial Analysis notes that Meta is not serving Muse Glimmer 1.5 on its own API at launch, so pricing depends on third-party providers; Meta's blog points to dev.meta.ai and Hugging Face for downloads. The community GGUF is already up, and the Hugging Face page shows a chat UI Space (`townbox/glimmer-chat-ui`).

If you don't want to run it yourself, the hosted route is unchanged: a relay such as [Poixe AI](https://poixe.com/pricing) sells 185 models on one key (`https://api.poixe.com/v1`, Anthropic-compatible on `https://api.poixe.com`), list prices at 20% off, $5 minimum top-up. As of December 19, 2026, Muse Glimmer is **not** in that model list — the local path is the only way to use it today.

## Who should care

- **Laptop agents and offline coding:** 30B dense at 24 GB with a 1M-token context is now a real local target, and `muse-inference serve opencode` turns it into a drop-in OpenAI endpoint for the tools you already use.
- **Privacy-sensitive repos:** no key, no network, no per-token bill.
- **Knowledge-heavy Q&A:** skip it — AA-Omniscience is its weakest result, and abstenations are frequent by design.
- **If you need frontier reasoning:** cloud models still win; use Glimmer for scoped edits, bug fixes and subagent work while a larger model plans.

## Sources

- Meta Research, "Muse Glimmer 1.5: Pushing the Frontier of Local Agentic Models": https://research.meta.ai/blog/muse-glimmer-1-5 (December 18, 2026, accessed 2026-12-19)
- Meta Model API docs, "Run Muse Glimmer locally with Muse Inference": https://dev.meta.ai/docs/muse-glimmer/muse-inference (accessed 2026-12-19)
- Hugging Face model card, `meta-models/Muse-Glimmer-1.5-30B`: https://huggingface.co/meta-models/Muse-Glimmer-1.5-30B (captured 2026-12-19)
- Artificial Analysis, "Meta's Muse Glimmer 1.5 scores 31 on the Artificial Analysis Intelligence Index v5.1": https://artificialanalysis.ai/articles/meta-muse-glimmer-1-5 (December 18, 2026, accessed 2026-12-19)
- Poixe AI pricing and model list: https://poixe.com/pricing and https://api.poixe.com/v1/models (checked 2026-12-19)
