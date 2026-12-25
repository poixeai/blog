---
title: "Ling-3.3-flash: Ant's MIT 564B open-weights model with a native 1M context, and the 23.9 the card doesn't lead with (December 2026)"
pubDatetime: 2026-12-25T16:10:00Z
modDatetime: 2026-12-25T16:10:00Z
description: "inclusionAI (Ant Group) posted Ling-3.3-flash on December 24, 2026 under MIT: 564B total, 25B active, text/image/video in, 1,048,576-token context, self-reported 41 on the AA Intelligence Index v5.1.1. What shipped, the FrontierCode-AA 2.0 score of 23.9 buried in its own table, the 8x141GB hardware bill, and which 1M-context models you can actually call today."
tags: [open-weights, inclusionai, ling, long-context, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/ling-3-3-flash-open-weights-cover.png"
---

![Hugging Face model card for inclusionAI/Ling-3.3-flash: 115 likes, 564B params, License: mit, and "This model isn't deployed" under Inference Providers](../../../assets/images/blog/ling-3-3-flash-open-weights-cover.png)

Ant Group's lab inclusionAI published **Ling-3.3-flash** on Hugging Face on **December 24, 2026** (the repo was updated through December 25), with a matching ModelScope copy. It is **MIT-licensed and ungated**, 53 safetensors shards of FP8 weights — 566.7 GB of download before you have written a line of inference code. The model card had 115 likes one day after posting and, as the screenshot above shows, Hugging Face's own Inference Providers panel still reads "This model isn't deployed."

The pitch on the card is simple: 560B total parameters (the architecture table says **564B**), **25B active per token**, text/image/video in, and a **native 1,048,576-token context** — on the same parameter scale as Ling-3.2-flash, it claims **41** on the Artificial Analysis Intelligence Index v5.1.1, up 11 points from 30.

## What actually shipped

| Item | Ling-3.3-flash |
|---|---|
| License | MIT, not gated |
| Weights | FP8, 53 safetensors, 566.7 GB |
| Parameters | 564B total / 25B active per token |
| Experts | 8 of 512 routed + 1 shared, 72 layers |
| Attention | 63 KDA linear-attention layers + 9 CSA layers |
| Inputs | text, image, video → text |
| Context | 1,048,576 tokens |
| Thinking | on by default; disable per request with `chat_template_kwargs: {"enable_thinking": false}` |

A useful detail for anyone serving it: the repo ships a sibling draft model, `Ling-3.3-flash-dspark`, for speculative decoding under SGLang.

## The numbers the card leads with

All of these are inclusionAI's own figures, measured against Ling-3.2-flash at the same scale:

| Benchmark | Ling-3.2-flash | Ling-3.3-flash |
|---|---:|---:|
| AA Intelligence Index v5.1.1 | 30 | 41 |
| Terminal-Bench-Science 0.1 | 19.1 | 39.0 |
| HLE Diamond | 18.5 | 37.1 |
| AutomationBench-AA v1.5 | 64.4 | 78.7 |
| GDP.pdf (all requirements met) | 24.8 | 38.0 |
| AA-Omniscience accuracy | 31.8 | 34.0 |
| AA-Omniscience hallucination rate | 34.7 | 20.8 |

![Artificial Analysis Intelligence Index comparison chart from the Ling-3.3-flash model card: Ling 3.3 Flash sits at 41, below Claude Opus 5.6 (65), GPT-6.3 Astra (61) and Kimi K3.1 Portal (43), above DeepSeek V4.1 Flash (40)](../../../assets/images/blog/ling-3-3-flash-open-weights-2.png)

## The catch: the card's own table says 23.9

Scroll down to the full benchmark table in the same model card and the story gets more honest. On **FrontierCode-AA 2.0** — the one coding benchmark on that table the card says **was evaluated by Artificial Analysis**, not the lab — Ling-3.3-flash scores **23.9**, the lowest of the nine models compared:

| FrontierCode-AA 2.0 | Score |
|---|---:|
| Claude Opus 5.5 (max) | 46.9 |
| GPT 6.2 Sol (max) | 44.4 |
| Gemini 4 Neon (xhigh) | 44.4 |
| MiniMax-M4 (max) | 32.9 |
| DeepSeek-V4.1-Flash-1214 (max) | 28.4 |
| GLM-5.4 (max) | 28.2 |
| Qwen4-Max (xhigh) | 26.5 |
| Kimi K3.1 Pro (max) | 25.5 |
| **Ling-3.3-flash** | **23.9** |

Terminal-Bench 4.1 tells the same story at smaller scale: 61.1 for Ling-3.3-flash, against 69.2 for Kimi K3.1 Pro and 65.2 for Gemini 4 Neon. The footnotes on the card also admit that inclusionAI *modified* tasks on two benchmarks — 32 of 87 SkillsBench tasks and 28 of 108 Toolathlon tasks — and that several agentic evaluations were run inside Claude Code, with BrowseComp using the Perplexity Search API. Third-party coverage on December 25 noted the 41 is not yet on Artificial Analysis's public site, where all the other numbers in the chart above are hosted.

None of this makes Ling-3.3-flash bad. It is a very strong *open* model that went from 30 to 41 in three weeks — but the 41 is a lab number, and the one row an independent evaluator ran is its weakest.

## Running it: the hardware is the product

- **Native 1M context**: SGLang's cookbook recipe is `docker pull lmsysorg/sglang:ling-3.3-flash` and `--tp-size 8` on **8×141GB-class GPUs** (H200 or B200).
- **4×GB300** works with `--tp-size 4 --bf16-gemm-backend torch`; vLLM's recipe lists 8× H20-3e/H200 or a 4-GPU Blackwell node (B300/GB300).
- Add the DSpark draft model if you want speculative decoding; `--reasoning-parser ling3 --tool-call-parser ling3` resolve from the chat template.

Self-hosting is a data-centre decision, not a laptop one. That leaves the API question.

## Can you call it from an API yet?

Not really. As of **December 26, 2026**: no price has been published, Hugging Face Inference Providers says not deployed, and OpenRouter's model list carries `inclusionai/ling-3.2-flash` but no 3.3 entry (checked via the OpenRouter models API). Poixe AI's `GET https://api.poixe.com/v1/models` returned 188 ids the same day, and no `ling` ID among them.

If what you actually want is a big context window on one key right now:

| Model | Context | Official price per 1M in/out | Poixe at 8.0 折 |
|---|---|---|---|
| `gemini-3.8-flash` | 1,048,576 in | $0.75 / $3.75 | $0.60 / $3.00 |
| `deepseek-flash` (V4.1 Flash-1214) | 1M | $0.30 / $1.20 | $0.24 / $0.955 |

One deadline worth knowing before you budget: Gemini 3.8 Flash's official price doubles to $1.50/$7.50 on **January 1, 2027**, and DeepSeek V4.1 Flash-1214 is the same open-weights class Ling-3.3-flash is competing in — MIT, big context, a fraction of the price, and already callable.

## Bottom line

Ling-3.3-flash is the strongest evidence yet that 25B-active MoE models can carry a 1M-token window — and the clearest example this month of a headline score outrunning the table it came from. Download it if you have eight H200s. If you just want 1M context in production today, use the API column above and revisit Ling when someone publishes a price.

## Sources

- Hugging Face model card, inclusionAI/Ling-3.3-flash (README + benchmark table; repo created 2026-12-24, updated 2026-12-25): https://huggingface.co/inclusionAI/Ling-3.3-flash
- Hugging Face API, model metadata (likes 115, license mit, gated false, 53 safetensors shards; queried 2026-12-26): https://huggingface.co/api/models/inclusionAI/Ling-3.3-flash
- SGLang cookbook, Ling-3.3-flash deployment matrix: https://docs.sglang.io/cookbook/autoregressive/InclusionAI/Ling-3.3-flash
- Google Gemini API pricing and model limits (gemini-3.8-flash 1,048,576 input tokens; January 1, 2027 prices): https://ai.google.dev/gemini-api/docs/pricing
- DeepSeek API pricing, context length 1M: https://api-docs.deepseek.com/quick_start/pricing
- Poixe AI live model list (188 ids, 2026-12-26) and price table: https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing
- OpenRouter models API (ling-3.2-flash listed, no ling-3.3, 2026-12-26): https://openrouter.ai/api/v1/models
- iamag.it, "Ling-3.3-flash: 564B MIT open weights" (notes the 41 is not yet on Artificial Analysis's public site): https://iamag.it/en/news/ling-3-3-flash-mit-weights-564b-benchmarks-csa
