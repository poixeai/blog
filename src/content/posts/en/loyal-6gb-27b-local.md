---
title: "Loyal 6GB: a 27B model in a 6.16 GB file (and the llama.cpp patch it needs)"
pubDatetime: 2026-12-19T10:30:00Z
modDatetime: 2026-12-19T10:30:00Z
description: "Loyal AI put a 27B ternary model on Hugging Face as one 6.16 GB GGUF on Dec 16, 2026: Apache 2.0, built on Qwen3.8-27B, 262K context. It needs a patched llama.cpp build, and the 6.16 GB is weights only. Specs, memory math, benchmarks and a real setup."
tags: [local-llm, llama-cpp, gguf, quantized-models, qwen]
draft: false
ogImage: "../../../assets/images/blog/loyal-6gb-cover.png"
---

![Loyal 6GB model card on Hugging Face](../../../assets/images/blog/loyal-6gb-cover.png)

*The LoyalAI/loyal-6gb model card on Hugging Face, screenshotted 2026-12-19. The repo had 147,378 downloads the previous month and 518 likes at the time of the screenshot.*

**December 16, 2026** — Loyal AI published **Loyal 6GB** (`LoyalAI/loyal-6gb`) on Hugging Face: a **26.90B-parameter** model built on Qwen3.8-27B, shipped as one GGUF file of **6,163,839,520 bytes** (6.16 GB, or 5.74 GiB). Almost every weight is stored as **-1, 0 or +1** — ternary — which the model card says makes it **8.7× smaller** than the same model at 16 bits (53.8 GB). License is Apache 2.0.

It is meant to be a local personal assistant: the card says it "runs on your own computer," keeps **262,144 tokens** of context, thinks before answering, and calls tools.

Two caveats up front: this is the **first checkpoint** ("We are still training it"), and it ships as **GGUF only** — no safetensors, no hosted API.

## What is actually in the 6.16 GB

| Part | Format | Size |
|---|---|---:|
| Decoder weights | ternary (`TQ1_0`) | 5.13 GB |
| Output head | `Q3_K` | 0.55 GB |
| Token embeddings | `Q2_K` | 0.42 GB |
| File | `loyal-6gb.gguf` | 6,163,839,520 bytes |

Architecture is Qwen3.8-27B's layout, described on the card as hybrid linear and full attention. The decoder stack — nearly all the parameters — is ternary; the two tensors that touch the vocabulary get 2–3 bits, which is where you don't want quantization noise. Package includes tokenizer and chat template, so there is just one download.

## The catch: it does not run on mainline llama.cpp

This is the part most "6 GB for a 27B model!" reposts skipped. The card says the ternary weights are stored in a **rotated basis**, so llama.cpp has to apply the matching transform at load time. You need:

- llama.cpp checked out at commit `1f1e6cb26a478c772d8d1c1d456f62ecd1a3be6c` (in `runtime/llama-cpp-base-commit.txt`)
- the **16 KB patch** `runtime/llama-cpp-explicit-post.patch`, which adds `explicit-post` Hadamard sign handling and a `TQ1_0` dequantize path in the CUDA convert code

The official steps:

```bash
hf download LoyalAI/loyal-6gb --local-dir loyal-6gb

git clone https://github.com/ggml-org/llama.cpp && cd llama.cpp
git checkout $(cat ../loyal-6gb/runtime/llama-cpp-base-commit.txt)
git apply ../loyal-6gb/runtime/llama-cpp-explicit-post.patch
cmake -B build -DGGML_CUDA=ON && cmake --build build -j --target llama-server
```

If you already have a fresh llama.cpp build or a Docker image you like, expect it to reject the file or read it wrong — the patch is not optional. Drop `-DGGML_CUDA=ON` for a CPU build and pass `--gpu-layers 0`.

## 6.16 GB is the weights, not the memory you need

The card is blunt about this: "the weights take 6.16 GB on their own." The KV cache for the advertised 262K context comes on top, and the README only says to lower `--ctx-size` if the cache does not fit.

A third-party write-up that inspected the config estimated KV cache at 262K as roughly **16 GiB in f16**, **8.5 GiB at q8_0**, **4.5 GiB at q4_0** (based on Qwen3.8-27B's layer layout; this is a community estimate, not an official figure). So a "6 GB model" can still want 20 GB+ of VRAM if you actually open the full context window. Start smaller.

![Loyal 6GB benchmarks on Hugging Face](../../../assets/images/blog/loyal-6gb-2.png)

*The benchmark table on the Loyal 6GB model card, with Bonsai 2.5 27B and 16-bit Qwen 3.8 27B for comparison (screenshot 2026-12-19).*

## Benchmarks: all from the vendor's own table

| Capability | Benchmark | Qwen 3.8 27B (16-bit) | Bonsai 2.5 27B | Loyal 6GB |
|---|---|---:|---:|---:|
| Instruction following | IFEval | 91.3 | 90.8 | **91.8** |
| Instruction following (new rules) | IFBench | 71.0 | 71.0 | **75.9** |
| Solving user problems | τ²-bench | 80.6 | 82.0 | **82.4** |
| Tool calling | BFCL v3 | 71.2 | 72.6 | **76.2** |
| Tools and memory | BFCL v4 | 70.8 | 67.2 | **75.0** |
| Completing tasks | τ³-bench | 72.8 | 73.9 | **84.2** |

We have not run these ourselves — every number is Loyal's, and a ternary 27B beating its own 16-bit base on tool use is unusual enough that you should test it on your workload. One footnote in the card matters: the τ²-bench run used `presence_penalty 1.5` with the ternary weights **expanded to BF16**. So it is not a pure 1.7-bit measurement across the board.

## How to actually run it

The recommended sampling for conversations with tools: `temperature 1.0`, `top-p 0.95`, `top-k 20`, `min-p 0`, `presence_penalty 1.5`. Lower the penalty toward 0 if the model starts mangling names, IDs or code it has to repeat exactly.

```bash
./build/bin/llama-server \
  --model ../loyal-6gb/loyal-6gb.gguf \
  --alias loyal --ctx-size 262144 --gpu-layers 99 \
  --flash-attn on --jinja --reasoning-format deepseek \
  --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0 \
  --presence-penalty 1.5 --host 127.0.0.1 --port 8080
```

That gives you a chat UI at `http://127.0.0.1:8080` and an **OpenAI-compatible API** at `/v1`. Thinking is on by default; turn it off per request with `"chat_template_kwargs": {"enable_thinking": false}`.

## Who should care (and who shouldn't)

If "the data never leaves my laptop" is the point, a 27B-class model in a 6 GB download that talks OpenAI's protocol locally is a genuinely interesting box to tick — one H100 or a big consumer GPU with a shorter context is the realistic target. If you just want a 27B model however it runs, self-hosting a patched llama.cpp fork is a lot of maintenance for this week's checkpoint.

There is no hosted endpoint for Loyal 6GB yet. For cloud calls to the Qwen family, [Poixe AI](https://poixe.com/pricing) exposes models such as `qwen3-8b`, `qwen3-32b` and `qwen3-235b-a22b` through one OpenAI-compatible key at `/v1` (Poixe lists 186 models, 20% off list pricing, top-up from $5), and you can point either path at the same client code.

## Sources

- Loyal AI, "Loyal 6GB" model card and README (Hugging Face, published 2026-12-16, accessed 2026-12-19): https://huggingface.co/LoyalAI/loyal-6gb
- Loyal AI runtime files (pinned llama.cpp commit and patch): https://huggingface.co/LoyalAI/loyal-6gb/tree/main/runtime
- Hugging Face model API metadata — created 2026-12-16, 147,378 downloads last month, 518 likes (queried 2026-12-19): https://huggingface.co/api/models/LoyalAI/loyal-6gb
- Third-party KV-cache estimate for 262K context (community write-up, not official): https://dev.to/ai_maya_063fc568e157562fd/loyal-6gb-a-27b-ternary-model-in-616-gb-but-the-262k-context-it-advertises-needs-about-22-gib-5e65
- Poixe AI pricing and model list (accessed 2026-12-19): https://poixe.com/pricing · https://api.poixe.com/v1/models
