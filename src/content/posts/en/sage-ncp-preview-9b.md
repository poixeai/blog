---
title: "Sage-NCP-Preview-9B: Shanghai AI Lab's 9B model predicts four-token concepts instead of single tokens — 8.9B dense, 256K context, Apache-2.0, and where it still loses to Qwen3.5-9B (December 2026)"
pubDatetime: 2026-12-25T05:08:00Z
modDatetime: 2026-12-25T05:08:00Z
description: "Sage-NCP-Preview-9B is the first weight release from Shanghai AI Lab's Next Concept Prediction line: 8.9B dense, 262,144-token context, Apache-2.0, four documented checkpoints including a Blender one. It decodes 2.60× faster than Qwen3.5-9B-Base and ties it on code, but loses on math and knowledge — plus the install gotchas (LMDeploy is the happy path, vLLM PR still open, 8K default session)."
tags: [open-weights, shanghai-ai-lab, model-architecture, local-inference]
draft: false
ogImage: "../../../assets/images/blog/sage-ncp-preview-9b-cover.png"
---

![internlm/Sage-NCP-Preview-9B-Instruct on Hugging Face](../../../assets/images/blog/sage-ncp-preview-9b-cover.png)

*`internlm/Sage-NCP-Preview-9B-Instruct` on Hugging Face, screenshot 2026-12-25: Apache-2.0, 9B params in BF16, no hosted inference provider.*

Most language models spend all of their compute predicting the next token. Sage-NCP-Preview-9B predicts the next token **and** a compressed "concept" representation of the next four. Shanghai AI Laboratory's InternLM organisation put the weights on Hugging Face on December 22–23 (Chinese media reported the release on December 24), about three months after the technical report describing the architecture, arXiv 2609.10715.

The download is unusually readable for a new architecture: Apache-2.0 weights and bundled code, a 1480×852 diagram of the whole thing, and a benchmark table that includes the rows where it loses. Here is what it actually is.

## What Next Concept Prediction does

NCP splits a standard decoder into three stacks — and makes the middle one operate on four-token chunks instead of single tokens:

- The **token encoder** (8 layers) turns tokens into hidden states. Every group of four states is averaged into one "concept".
- The **concept predictor** (16 layers) takes that concept and estimates the concept for the *next* four tokens. It does this with 32 codebooks of 128 vectors each (128 dimensions), scoring every vector with a separate head and concatenating the 32 weighted sums into a 4,096-dimensional concept vector.
- The **token decoder** (8 layers) uses the predicted concept to generate those four tokens one at a time.

The savings are in the middle stack. For a 4,096-token prompt, each of the 16 predictor layers processes 1,024 positions — 75% fewer than a token-level layer. The encoder and decoder still see every token. Each four-layer group is three Gated DeltaNet layers followed by one Multi-head Latent Attention layer, with learned residual connections carrying state from the encoder and predictor into the decoder.

![The NCP architecture diagram from the model repository](../../../assets/images/blog/sage-ncp-preview-9b-2.png)

*The official NCP diagram from the Hugging Face repo: 16 token states become 4 concepts, the 16-layer predictor estimates the next concepts from 32 codebooks, the decoder emits 4 tokens per concept.*

The published config is a dense 8.90B-parameter model: 4,096 hidden size, 12,288 feed-forward, 248,320 embedding rows, and a 262,144-token context window reached by YaRN at 32× scaling from 8,192. It ships as a custom architecture (`model_type: sage_ncp`, `SageNCPForCausalLM`), so `trust_remote_code` is required.

## The 2.60× claim, precisely

The README's speed number is worth quoting in full: the **Base** checkpoint decoded **2.60×** as fast as Qwen3.5-9B-Base and used **42.8 GiB** of peak GPU memory in an H200 stress test with 16 concurrent requests of 192K input tokens each. Two caveats are in the same sentence: it is the Base checkpoint, not Instruct, and the team says the test "extended the runtime limits for both base models". No tokens-per-second figure is published for Instruct, so the 2.60× should be read as an architecture datapoint rather than a promise for the checkpoint you would actually chat with.

## Benchmarks: a tie on code, a loss on math

The README reports 21 benchmarks for Instruct against six small models. Instruct was evaluated with thinking enabled, and the comparison against Qwen3.5-9B is the one that matters:

| Benchmark | Sage-NCP-9B Instruct | Qwen3.5-9B |
|---|---:|---:|
| IFEval (strict) | 81.15 | 91.50 |
| IFBench (loose) | 65.33 | 64.50 |
| AIME 2024 (avg@32) | 78.54 | 90.52 |
| AIME 2026 (avg@32) | 76.88 | 86.98 |
| GSM8K (flexible EM) | 95.30 | 91.74 |
| MMLU-Redux | 87.60 | 91.10 |
| C-Eval | 78.68 | 88.20 |
| LiveCodeBench v6 | 66.07 | 65.60 |
| HumanEval+ | 85.98 | 90.24 |
| MBPP+ | 70.90 | 72.75 |
| BFCL v4 (tool use) | 66.29 | 66.10 |
| Code mean (8 benchmarks) | 67.38 | 67.35 |
| Math mean (6 benchmarks) | 81.62 | 86.56 |

Read it honestly: the code mean is a tie to two decimal places, tool calling is a 0.19-point win, GSM8K and IFBench go to Sage, and instruction following, AIME, MATH-500, MMLU-Redux and C-Eval all go to Qwen3.5-9B, some by 10 points. And the Instruct model contains no reinforcement learning at all — it is a weighted merge of four supervised fine-tuning checkpoints derived from Base-Agentic, merged in FP32 and saved in BF16. This is a Preview of an architecture, not a finished 9B model.

## Running it: LMDeploy is the happy path

Three serving routes, three levels of friction:

- **Transformers** (3.12, CUDA, `transformers==5.18.0`, plus `flash-linear-attention`): needs `trust_remote_code=True`, and the reference implementation "recomputes the full prefix at each decoding step" — the README tells you to keep `use_cache=False` and send one unpadded prompt. That is a correctness demo, not a server.
- **LMDeploy** (pinned commit `ac53d180`, PyTorch 2.10.0, one H200, roughly 18 GB of weights): the recommended route. `deploy/serve.sh` starts an OpenAI-compatible server on `127.0.0.1:23333` that handles **one conversation at a time**, defaults to 8,192 tokens per session (raise `SAGE_SESSION_LEN` up to 262,144), and parses reasoning and tool calls. One trap from the README: leave the request-level `stop` field out when using tools, because explicit stop strings can flip `finish_reason` away from `tool_calls`.
- **vLLM** is not in a release yet. Sage-NCP support is under upstream review in vLLM PR #77392, with a `feat/sage-ncp` branch that requires Hopper (H100/H200 or newer hardware), a CUDA 13.0 precompiled wheel and `transformers==5.20.2`.

The four documented checkpoints map to four jobs: Base (8,192 context, plain text), Instruct (chat, math, coding, 262,144 context, thinking off by default), Agent (thinking on by default) and Blender (writes Python scripts for Blender 5.0, thinking disabled). The Hugging Face collection lists 18 checkpoints in total.

## Who it is for

As of 2026-12-25, no hosted API lists Sage-NCP — it is not among the 188 model IDs on Poixe AI's `/v1/models`, and the Hugging Face page shows no inference provider. So trying it means local weights and a Hopper GPU, or CPU-only patience in Transformers.

Worth your time if you care about latent-space architectures or want to read a weight release that documents its losses. Not worth switching for if you want a small model that is good at math this month. For that, Qwen3.5-9B is still the benchmark to beat — and the interesting part of this release is that a 9B model with a third of its layers operating at one-quarter resolution gets close enough on code to make the comparison worth running.

## Sources

- Sage-NCP-Preview-9B-Instruct model card: https://huggingface.co/internlm/Sage-NCP-Preview-9B-Instruct
- Collection (Base, Instruct, Agent, Blender): https://huggingface.co/collections/internlm/sage-ncp-preview-9b-6b2b82c737ef6b5d09c34811
- NCP-ArchPreview Technical Report, arXiv:2609.10715 (2026-09-09): https://arxiv.org/abs/2609.10715
- vLLM support PR: https://github.com/vllm-project/vllm/pull/77392
- Release timing reported by China Securities Journal (2026-12-24): https://jnzstatic.cs.com.cn/zzb/htmlInfo/141636.html
- Poixe AI model list (188 IDs, checked 2026-12-25): https://api.poixe.com/v1/models
- Hugging Face API metadata (createdAt, downloads, likes) for the four repos, queried 2026-12-25
