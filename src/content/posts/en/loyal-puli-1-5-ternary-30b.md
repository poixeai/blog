---
title: "Loyal Puli 1.5: a 30B ternary model in 6.9 GB — how to run it on a Mac, one CUDA GPU or vLLM, and the license that bans Claude (December 2026)"
pubDatetime: 2026-12-25T23:12:00Z
modDatetime: 2026-12-25T23:12:00Z
description: "Loyal Puli 1.5 is a ternary build of Meta's Muse Glimmer 1.5 30B: 27.85B parameters in a 6.98 GB download, 131K context, 8× smaller than the 55.74 GB 16-bit model, and 90% of its score on Loyal's seven-test suite. Quick start for the MLX runner on Apple silicon, the packed CUDA runner, GGUF via llama.cpp and unpacking for vLLM — plus the No Anthropic License clause 11 that forbids Claude and Claude Code integration."
tags: [open-weights, local-llm, ternary, quantization, gguf, vllm]
draft: false
ogImage: "../../../assets/images/blog/loyal-puli-1-5-ternary-cover.png"
---

![Loyal Puli 1.5 official model card banner: 6.9 GB against 55.7 GB, benchmark table versus Muse Glimmer 1.5 30B and the first Loyal Puli](../../../assets/images/blog/loyal-puli-1-5-ternary-cover.png)

*Loyal's own model card banner for Puli 1.5: the 6.9 GB ternary build against the 55.7 GB 16-bit base model, with its seven-test comparison.*

Loyal AI published **Loyal Puli 1.5** on **24 December 2026** (the Hugging Face repo was created at 12:33 UTC that day). It is a **ternary** conversion of Meta's **Muse Glimmer 1.5 30B**: 27.85 billion parameters, **6.98 GB** on disk instead of 55.74 GB at 16 bits, a 131,072-token context, and 8× smaller without changing the architecture.

The cards here are unusually blunt. Puli 1.5 keeps **90%** of the full model's average across Loyal's seven tests, and the words in its license make it the first model of the week you cannot legally plug into Claude Code.

## What "ternary" means in this release

Almost every weight is stored as **-1, 0 or +1**. The ternary projections cover the query, attention output, attention gate and the three MLP projections in all **52 layers**; key/value projections stay at 4 bits, the output head 4 bits and token embeddings 3 bits.

| Part | Stored as | Puli 1.5 | At 16 bits |
|---|---|---:|---:|
| 312 attention and MLP projections, 24.99B weights | Ternary | 5.59 GB | 49.97 GB |
| Key and value projections | 4-bit | 0.10 GB | 0.35 GB |
| Output head | 4-bit | 0.71 GB | 2.69 GB |
| Token embeddings | 3-bit | 0.55 GB | 2.69 GB |
| Norm weights, tokenizer, loaders | BF16 and text | 0.03 GB | 0.03 GB |
| **Total** | | **6.98 GB** | **55.74 GB** |

Each group of 128 weights carries one logarithmic scale and eight two-bit gains, and every matrix is stored in a rotated basis. That is why the numbers are not a plain int2 quantization: the file format is called `glimmer-ternary-v1`, and only the loaders shipped in the repository read it. The vision parts of the base model were dropped; Puli 1.5 is text only.

## Benchmarks: where 6.9 GB costs you

Loyal ran the 16-bit base and Puli 1.5 through the same harness, same prompts and seeds, letting each answer run to 64K tokens.

| Capability | Benchmark | Muse Glimmer 1.5 30B | Loyal Puli (old) | Loyal Puli 1.5 | Kept |
|---|---|---:|---:|---:|---:|
| Many tool calls at once | Underdog Tool Bench | 92.0 | 64.0 | 91.0 | 99% |
| Tool calling | Underdog Bench | 91.7 | 78.3 | 87.5 | 95% |
| Instruction following | IFEval | 93.7 | 84.3 | 88.2 | 94% |
| Solving user problems | τ²-bench v0.2.0 | 91.0 | 80.6 | 82.4 | 91% |
| Writing code | HumanEval+ | 93.9 | 76.2 | 82.9 | 88% |
| Long-story reasoning | MuSR | 79.4 | 61.8 | 65.5 | 83% |
| Completing tasks | τ³-bench v1.0.1 | 81.8 | 62.0 | 66.3 | 81% |

The pattern is consistent: **tool calling holds up best, reasoning and multi-step tasks take the damage.** Coding drops from 93.9 to 82.9 on HumanEval+ (136 of 164 tasks against 154), and τ³-bench drops 15 points while τ²-bench loses 24 of 278 tasks. If your workload is one assistant calling several tools, this is a good trade; if it is long-horizon planning, the 16-bit model is 8× bigger for a reason.

## How to run it

### On a Mac (Apple silicon)

```bash
hf download LoyalAI/Loyal-Puli-1.5-30B --local-dir Puli1.5
pip install mlx-lm
python Puli1.5/puli_mlx.py 'Answer in one sentence. Why does ice float?'
```

`puli_mlx.py` keeps the ternary weights at 2 bits each in memory. On an M5 Max, Loyal measured **54 tokens/s** after a 0.5-second first token for a 94-token reply to a 163-token prompt, peaking at **9.6 GB** of memory, with greedy output matching the 16-bit model token for token on their two test prompts. `--strength` sets reasoning effort, `--max-tokens` caps the reply, `--file` reads the prompt from a file, and it always takes the top token unless you raise `--temperature`.

### Packed, on one CUDA GPU

```bash
python Puli1.5/chat.py 'Answer in one sentence. Why does ice float?' --strength low --max-tokens 512
```

Needs Python 3.11+, PyTorch, safetensors, Triton and a Transformers release with Muse Glimmer 1.5 support (Loyal built it with PyTorch 2.14, Transformers 5.25.1, Triton 3.8 on an H200, peaking at **7.4 GB** of GPU memory). `--strength` accepts `low`, `medium`, `high` or `xhigh` — default `low`; without `--max-tokens`, a reply can spend the rest of the 131,072-token context. The runner checks every file against `SHA256SUMS` before loading, and if the output falls into a repeat loop it rewinds, bans the token that started it and continues; after five repairs it retries once with a sampled seed. Prompts asking for literal repetition skip that check.

### GGUF and llama.cpp

There is a separate repo, `LoyalAI/Loyal-Puli-1.5-30B-GGUF`. Its ternary **TQ1_G** files keep the packed weights at **7.6 GB** and need the patch shipped in that repo to run under llama.cpp; the standard GGUF files are unrotated numbers and run 7.6–29.6 GB.

### Serve it with vLLM

```bash
pip install torch safetensors
python Puli1.5/unpack.py ./Puli1.5-bf16
vllm serve ./Puli1.5-bf16 \
  --served-model-name puli1.5 \
  --language-model-only \
  --max-model-len 131072 \
  --host 127.0.0.1
```

Unpacking needs **56 GB of free disk** on top of the download, because you are back to a 16-bit model. Then it is an ordinary OpenAI-compatible endpoint on `http://127.0.0.1:8000/v1`; reasoning strength goes in `chat_template_kwargs`:

```bash
curl http://127.0.0.1:8000/v1/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{"model":"puli1.5","messages":[{"role":"user","content":"Why does ice float?"}],
       "chat_template_kwargs":{"reasoning_effort":"low"}}'
```

Defaults in `generation_config.json` are temperature 1.0, top-p 0.95, top-k 64, with reasoning strength at `xhigh` unless you set `reasoning_effort` per request. Lower `--max-model-len` if the KV cache does not fit.

![Hugging Face page for LoyalAI/Loyal-Puli-1.5-30B showing 27.85B parameters, 131K context, ternary weights and 853 downloads last month](../../../assets/images/blog/loyal-puli-1-5-ternary-2.png)

*The Hugging Face model page, checked 2026-12-26: 27.85B parameters, 131K context, ternary weights, text only. 66 likes, 853 downloads in the last month.*

## The license is the other headline

Loyal's changes to the weights are under a custom **No Anthropic License v1.0 (NAL)**; Meta's base model stays Apache 2.0. Section 11 is pointed:

- Anthropic and its subsidiaries **may not** use, reproduce, modify or distribute Puli 1.5, or do so on Anthropic's behalf.
- You may not knowingly integrate Puli 1.5 with Anthropic products in automated workflows, supply weights to Anthropic or its products, or use Puli 1.5 or its outputs to train, evaluate or improve them. The card names **Claude and Claude Code** explicitly.
- Section 10 adds attribution: display "Powered by Loyal Puli 1.5 by Loyal" for the original release, or "Based on Loyal Puli 1.5 by Loyal" plus your changes for modified versions.

So if your plan was "drop this into a coding-agent setup that routes through Claude Code or the Anthropic Messages API", the license says no. Running it behind a local OpenAI-compatible server, as in the vLLM example, is the route the card describes.

If you would rather not run a 30B model at all, a hosted gateway is the other option: [Poixe AI](https://poixe.com/pricing) exposes 188 models behind one key at official price minus 20% with a $5 minimum top-up (count from `api.poixe.com/v1/models`, checked 2026-12-26), and its docs cover the OpenAI-compatible, Responses and Anthropic entry points ([docs.poixe.com](https://docs.poixe.com)).

**Bottom line:** Puli 1.5 is the first ternary build that actually lands: 6.9 GB, 131K context, 99% of the base model's score on multi-tool calls and 81–88% on reasoning-heavy tasks, with a Mac runner and GGUF files on day one. Read clause 11 before you wire it into anything that touches Anthropic.

## Sources

- Loyal AI, Loyal Puli 1.5 model card (Hugging Face, created 2026-12-24 12:33 UTC): https://huggingface.co/LoyalAI/Loyal-Puli-1.5-30B
- GGUF repository: https://huggingface.co/LoyalAI/Loyal-Puli-1.5-30B-GGUF
- Base model, Muse Glimmer 1.5 30B (Apache 2.0): https://huggingface.co/meta-models/Muse-Glimmer-1.5-30B
- Loyal AI, Puli 1.5 模型概览：https://loyal.ai/puli1.5
- XERJ, "Loyal Puli 1.5 2026: 30B ternary model in 6.9 GB" (2026-12-24): https://xerj.org/science/loyal-puli-1-5-ternary
- Poixe AI pricing and docs (188 models, official price minus 20%, $5 minimum top-up; checked 2026-12-26): https://poixe.com/pricing · https://docs.poixe.com
