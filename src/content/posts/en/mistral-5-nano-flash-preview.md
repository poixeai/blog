---
title: "Mistral 5 Nano and Flash arrive as open-weight previews: 95B and 422B, $0.105 and $0.21 per million input tokens"
pubDatetime: 2026-12-17T19:20:00Z
modDatetime: 2026-12-17T19:20:00Z
description: "Mistral released the Mistral 5 family on December 17, 2026 as preview models nicknamed NemoChonks: Nano (95.2B total, 6.7B active) and Flash (422.1B total, 24.1B active), both with a 1M-token context, text-and-image input and a modified MIT license. Here are the specs, the preview pricing and the benchmark table."
tags: [mistral, open-weights, model-release, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/mistral-5-nano-flash-cover.png"
---

![Hugging Face: Mistral 5 Flash Preview model card](../../../assets/images/blog/mistral-5-nano-flash-cover.png)

*The Hugging Face model card for `mistralai/NemoChonk-Flash-422B-A24B-Preview` (captured 2026-12-18).*

Mistral's December 17 announcement is titled, with the period left in, "Mistral 5. Nano and Flash". The company is calling the family the **NemoChonks** — Nano and Flash, two mixture-of-experts open-weight models built with NVIDIA as part of the Nemotron Coalition. Both are **preview** releases, both are on Hugging Face, and both are already callable through Mistral's API.

The pitch is efficiency: Flash is meant to match the latest DeepSeek, GLM and Qwen open models at 422B total parameters, and Nano is meant to run on one GPU.

## Specs, from the model cards

| | Mistral 5 Nano | Mistral 5 Flash |
|---|---|---|
| Total parameters | 95.2B (Mistral's post rounds to 95B) | 422.1B (422B) |
| Active parameters | 6.7B (post: 7B) | 24.1B |
| Context window | 1M tokens | 1M tokens |
| Input / output | Text + image in, text out | Text + image in, text out |
| Reasoning effort | Low / High / Max (default High) | Low / High / Max (default High) |
| Precision | MXFP4 | not listed on the card |
| Minimum hardware | 1x H100 or 1x H200 (FP8) | 8x H100, 4x H200, 2x B200 or 2x B300 |
| Tokenizer | n4-v6 (~262k vocabulary) | n4-v6 (~262k vocabulary) |
| License | Mistral 5 Ecosystem Open-Weight License | same |

Mistral describes the license as a modified MIT one, and the weights are on Hugging Face under `mistralai/NemoChonk-Nano-95B-A7B-Preview` and `mistralai/NemoChonk-Flash-422B-A24B-Preview`. Both cards list 49 languages. The Flash card also lays out the architecture: 92 sublayers, 512 routed experts with top-10 routing plus a shared expert, shortcut MoE, multi-token prediction trained from scratch, and a "GDP linear-attention hybrid"; it was trained with the Muon optimizer at MXFP8 precision. Recommended sampling is `temperature=1.0`, `top_p=1.0`, `min_p=0.005`, and the recommended inference path is a Mistral-maintained vLLM fork.

![Hugging Face: Mistral 5 Nano Preview model card](../../../assets/images/blog/mistral-5-nano-flash-nano.png)

*The Nano card (captured 2026-12-18): 95.2B total, 6.7B active, 1M-token context, one H100 or H200.*

## Preview pricing

Prices are per million tokens, from Mistral's announcement:

| Model | Input | Cached input | Output |
|---|---|---|---|
| Mistral 5 Flash | $0.21 | $0.025 | $0.60 |
| Mistral 5 Nano | $0.105 | $0.0125 | $0.30 |

That puts Flash in the same bracket as DeepSeek's V4.1 Flash (off-peak $0.15 input / $0.60 output, list price) — slightly more on input, the same on output — while being roughly 422B parameters instead of 552B. Nano at $0.105 / $0.30 undercuts it outright, if the quality claims hold up.

## Benchmarks: close to DeepSeek, ahead on cyber

Mistral's own post cites a score of **40.4 on Artificial Analysis' Intelligence Index v5.0.2** for Flash at max reasoning effort. The model card's benchmark table shows what that means next to the obvious comparison:

| Index (v5.0.2, Max effort) | Mistral 5 Flash | DeepSeek V4.1 Flash 1214 | GLM-5.3 | Amazon Ergo |
|---|---|---|---|---|
| Intelligence Index total | 40.4 | 40.6 | 31.3 | 38.0 |
| Coding Agent Index v2.1 | 43.1 | 49.0 | 40.1 | — |
| Cyber Index v1 (preliminary) | 65.0 | 56.8* | 36.4 | — |

\*Mistral's table uses the DeepSeek 1017 checkpoint for the Cyber Index, because 1214 has no Cyber Index score yet.

Read that as: essentially tied on the general intelligence index, behind DeepSeek on agentic coding, and clearly ahead on the defensive-security index (CWE-Bench-AA 67.5, DeepsecBench-AA 45.2, CyberGym-E2E-AA 82.4). Mistral also claims preliminary refusal rates of 97.7% to 100% on several cyber benchmarks, "at or above Kimi K3.1 Pro and DeepSeek V4.1 Flash 1214" — that is a vendor claim, not an independent result.

## Can you call it today?

- **Mistral's own platform** and **OpenRouter** are the two API routes Mistral names; weights are on Hugging Face under the same license.
- **Poixe AI does not list either model yet.** We checked `https://api.poixe.com/v1/models` on December 18, 2026 (185 models) and the price page: no `mistral` entries. If you need a cheap open-weight model on Poixe today, `deepseek-flash` is billed at $0.24 input / $0.96 output and `kimi-k3` at $2.35 / $11.77 per million tokens at 8.0 折 (80% of list).
- Mistral says "these are preview releases; more improvement coming soon", so expect model IDs, prices and benchmarks to move.

## Sources

- Mistral — Mistral 5. Nano and Flash: https://mistral.ai/news/mistral-5/
- Hugging Face — `mistralai/NemoChonk-Flash-422B-A24B-Preview`: https://huggingface.co/mistralai/NemoChonk-Flash-422B-A24B-Preview
- Hugging Face — `mistralai/NemoChonk-Nano-95B-A7B-Preview`: https://huggingface.co/mistralai/NemoChonk-Nano-95B-A7B-Preview
- Poixe AI — Model list: https://api.poixe.com/v1/models and price page https://poixe.com/pricing (checked 2026-12-18 CST)
- Poixe AI — Pricing docs: https://docs.poixe.com/en/docs/models-pricing/pricing
