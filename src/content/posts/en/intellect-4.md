---
title: "Prime Intellect INTELLECT-4: an MIT-licensed 284B agent model built on DeepSeek V4 Flash — price per million tokens and how to run it (December 2026)"
pubDatetime: 2026-12-19T15:06:00Z
modDatetime: 2026-12-19T15:06:00Z
description: "Prime Intellect released INTELLECT-4 on December 18, 2026: a 284B MoE (13B active) with 1M context, post-trained from DeepSeek-V4-Flash-Base as a recursive language model. MIT weights, $0.10/$0.40 per 1M tokens on OpenRouter, plus a free variant and self-host notes."
tags: [intellect-4, deepseek, model-release, open-weights]
draft: false
ogImage: "../../../assets/images/blog/intellect-4-cover.jpg"
---

![INTELLECT-4 official cover](../../../assets/images/blog/intellect-4-cover.jpg)

*INTELLECT-4 release cover. Source: Prime Intellect blog, December 18, 2026.*

Prime Intellect released **INTELLECT-4** on December 18, 2026: a 284B-parameter Mixture-of-Experts model with 13B active parameters and a 1M-token context window, post-trained from **DeepSeek-V4-Flash-Base** specifically for long-running agent work. Weights are on Hugging Face under the **MIT licence**, and the full training stack is open too.

That base-model choice is the interesting part for anyone already paying for DeepSeek V4 Flash API calls: this is the same architecture, re-trained by someone else, shipped with a public technical report.

## Specs at a glance

| | |
|---|---|
| Architecture | MoE, DeepSeek-V4-Flash family |
| Parameters | 284B total, 13B active |
| Context | 1M tokens |
| Modality | Text only |
| Reasoning efforts | `low`, `high`, `max` (default) |
| Precision | MXFP8 (plus a BF16 variant) |
| License | MIT |
| Harness | Prime Agent (native RLM) |
| Released | 2026-12-18 |

## What "native RLM" means

RLM here is *recursive language model*. INTELLECT-4 was trained to act by writing Python inside a persistent kernel rather than only emitting chat turns: it calls tools from code, compacts its own context so it can keep working past the window, and hands subtasks to sub-agents. Prime Intellect recommends running it inside **Prime Agent**, the harness it was co-trained with.

You do not have to buy into that harness. The model is served through an OpenAI-compatible API and runs in vLLM, with one important caveat: it has **no Jinja chat template**. Prompts must be rendered with the `renderers` library, and vLLM needs the `intellect4` tokenizer mode, reasoning parser and tool-call parser.

## How it was trained

Prime Intellect describes the full post-training run on its own Model Factory platform:

- **RL:** 1,130 steps over 9.5 days on 456 B200 GPUs, more than 5M rollouts and over 20,000 in flight at peak; one run produced three reasoning efforts.
- **Data:** an in-house multi-agent pipeline generated 5.2M SFT sequences and about 21,400 RL tasks across software engineering, terminal work, enterprise knowledge work and science.
- **Sandboxes:** each agentic rollout ran in its own microVM, with more than 60,000 running at peak; a single rollout can last up to 48 hours.

On DeepSWE, the company says max effort rose from 38.0% to 56.6% during RL, and the low effort setting finished above the starting max score while using 33% fewer tokens.

## Benchmarks — and the harness warning

![INTELLECT-4 mean benchmark score versus theoretical inference cost, three panels: overall, coding, knowledge work](../../../assets/images/blog/intellect-4-2.png)

*INTELLECT-4 (green) on the score-versus-inference-cost frontier against five models. Source: Prime Intellect model card.*

Selected rows from the official model card:

| Benchmark | INTELLECT-4 | DS-V4-Flash-0731 | GLM-5.3 Flash |
|---|---|---|---|
| DeepSWE 1.1 | 58.0 | 54.4 | **63.7** |
| SWE-sweep | **2.35** | 0.47 | 0.76 |
| Terminal-Bench 2.1 | 81.0 | **82.7** | **84.3** |
| AutomationBench | **74.5** | 65.3 | 70.0 |
| APEX-Agents 1.1 | **64.3** | 55.3 | 52.8 |
| HLE-Diamond (text) | **68.3** | 63.9 | 42.9 |

Mean across its own six-model suite: 54.3% overall, 43.2% coding, 62.0% knowledge work — top of that particular table.

Read the footnote before you quote these numbers anywhere. INTELLECT-4 was evaluated in its **native RLM harness**, while the comparison models ran in production harnesses: Claude Code for GLM-5.3 Flash, the DeepSeek harness for V4-Flash-0731, and Pi for Inkling 2 and Beam 1.0. Different harnesses move agent scores substantially, so the honest takeaway is "competitive with models in its size class", not "beats GLM-5.3 Flash".

## Price and how to call it

| Route | Model ID | Price per 1M tokens (in / out) |
|---|---|---|
| Prime Inference (OpenAI-compatible) | `PrimeIntellect/INTELLECT-4` | see [Prime Inference](https://docs.primeintellect.ai/inference/overview) |
| OpenRouter | `prime-intellect/intellect-4` | **$0.10 / $0.40**, cache read $0.01 |
| OpenRouter (free tier) | `prime-intellect/intellect-4:free` | $0 |
| Self-host | `PrimeIntellect/INTELLECT-4` | hardware + power |

Checked 2026-12-19 against the OpenRouter models API, which also lists a 1,048,576-token context. A free variant exists on OpenRouter, which is the cheapest way to test it; rate limits on free variants change, so check the listing before relying on it.

Prime Inference speaks Chat Completions. The model card's example sets `reasoning_effort` (`low`, `high` or `max`) and uses the model ID `PrimeIntellect/INTELLECT-4` against `https://api.pinference.ai/api/v1/chat/completions`.

If you want to serve it yourself, the card's vLLM recipe needs tensor parallelism 4, an FP8 KV cache, and the `intellect4` tokenizer/reasoning/tool-call modes — and it currently expects a nightly vLLM build (support in vLLM 0.37.0 is announced but not yet released). Recommended sampling is temperature 1.0, top-p 0.95.

## How it compares with DeepSeek V4 Flash on Poixe

INTELLECT-4 itself is not on Poixe AI's `/v1/models` as of 2026-12-19 (186 IDs checked). The model it was built from — DeepSeek V4 Flash / V4.1 Flash-1214 — is, under the IDs `deepseek-flash` and `deepseek-v4-flash`:

| Per 1M tokens | Official DeepSeek API | Poixe (×0.8, checked 2026-12-19) |
|---|---|---|
| Off-peak input / output | $0.15 / $0.60 | $0.12 / $0.48 |
| Peak input / output | $0.30 / $1.20 | $0.24 / $0.96 |

Poixe applies a flat 20% discount to the vendor price list, starts at a $5 top-up, and covers 186 models with roughly 106 of them free. So the two options are not quite the same product: INTELLECT-4 is the RLM post-train on OpenRouter at $0.10/$0.40 (or free), while the DeepSeek base family on Poixe runs through one aggregated key with the 8-discount and no separate signup per vendor. If you are already calling other models through one gateway, price out the mix before splitting keys.

## Sources

- [Prime Intellect — INTELLECT-4 blog post](https://www.primeintellect.ai/blog/intellect-4) (release date, training details, benchmark framing; 2026-12-19 checked)
- [Hugging Face model card — PrimeIntellect/INTELLECT-4](https://huggingface.co/PrimeIntellect/INTELLECT-4) (specs, benchmark table, harness footnote, vLLM and renderers instructions, MIT licence)
- [OpenRouter — prime-intellect/intellect-4](https://openrouter.ai/prime-intellect/intellect-4) and [free variant](https://openrouter.ai/prime-intellect/intellect-4:free) (pricing and context via the OpenRouter models API; checked 2026-12-19)
- [Prime Inference docs](https://docs.primeintellect.ai/inference/overview)
- [DeepSeek-V4.1-Flash-1214 API on this blog](/blog/posts/en/deepseek-v4-1-flash-1214-api/) and [Poixe pricing](https://poixe.com/pricing) (official DeepSeek peak/off-peak list, ×0.8 discount; checked 2026-12-19)
