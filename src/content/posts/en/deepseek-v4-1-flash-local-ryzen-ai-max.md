---
title: "DeepSeek V4.1 Flash on one desktop PC: AMD's 32 tokens/s Ryzen AI Max demo vs API pricing (2026)"
pubDatetime: 2026-12-20T08:00:00Z
modDatetime: 2026-12-20T08:00:00Z
description: "AMD says a Ryzen AI Max+ PRO 495 with 192GB runs the 763B-parameter DeepSeek V4.1 Flash 1214 at 32 tok/s locally. What it needs (170GB+ memory, 135GB NVMe, IQ2_XXS), what it costs, and the break-even vs API rates."
tags: [deepseek, local-llm, amd, ryzen-ai-max, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/deepseek-v4-1-flash-local-ryzen-ai-max-cover.jpg"
---

![AMD blog diagram: DeepSeek V4.1 Flash prompt processing, Engram lookup, token generation and drafter on Ryzen AI Max PRO 400 (2026-12-18)](../../../assets/images/blog/deepseek-v4-1-flash-local-ryzen-ai-max-cover.jpg)

*AMD's architecture slide for the Dec 18, 2026 post: 552B backbone, 196B Engram table, 14B drafter, 8B active on read and 16B on write.*

AMD published a developer post on December 18, 2026 that reads like a spec sheet for a new GPU class, except it is about a desktop APU. DeepSeek V4.1 Flash 1214 — a 763B-parameter model — runs on a Ryzen AI Max+ PRO 495 system with 192GB of unified memory at **32 tokens per second**. No datacenter, no second GPU.

That is a real milestone and a real narrow claim. Below: the exact configuration, what AMD did not say, and whether it beats paying an API relay per token.

## The 763B model, by the numbers

DeepSeek V4.1 Flash 1214 pairs a 552B mixture-of-experts backbone with a 196B Engram table and a 14B drafter. Only 8B parameters are active while reading, 16B while writing — and the Engram table is deterministic lookups, so it can live outside GPU memory on NVMe.

| Requirement / result | AMD's test setup |
|---|---|
| Chip | Ryzen AI Max+ PRO 495 (16 cores / 32 threads, Radeon 8065S) |
| Memory | 192GB unified, 4GB VGM reserved in BIOS |
| GPU-addressable RAM needed | over 170GB |
| Free high-speed NVMe | 135GB |
| Quantization | Unsloth UD-IQ2_XXS |
| Runtime | Linux, hrx-loom 0.3.0, 256K context, speculative decoding |
| Output speed | 32 tokens/s (mean of 3 runs, rounded down) |

AMD calls the Ryzen AI Max PRO 400 series "the only x86 platforms with the memory capacity available to run this model locally", which is accurate for a 192GB unified pool. The 32 tok/s figure comes from one prompt (two SQL queries, one line of explanation each) and AMD labels it preliminary, with performance expected to improve.

## What the headline number hides

Three caveats matter if you are thinking about buying the machine.

**Quantization.** IQ2_XXS is roughly 2 bits per weight — that is how a 763B model fits in 170GB. AMD publishes no quality comparison against the full-precision checkpoint or against the hosted API. For code generation, small quantization losses show up fastest.

**Context.** The demo ran a 256K context, not the model's native 1M. AMD notes the context you can actually load depends on the model file and the memory left over. DeepSeek's own API exposes 1M context with 384K max output.

**Weight.** 32 tokens/s of local output is fine for an always-on agent, but it is a single-user number on one machine, measured with speculative decoding enabled and the Engram table on NVMe. Do not expect a team to share it.

Three tools can load it today: LM Studio (llama.cpp runtime), Unsloth Desktop (dynamic quants, agent workflows with code execution) and AMD's own Lemonade for developers building their own apps.

![AMD blog hero image for the Dec 18, 2026 DeepSeek V4.1 Flash post: two compact AMD systems on a dark rocky landscape](../../../assets/images/blog/deepseek-v4-1-flash-local-ryzen-ai-max-2.jpg)

*AMD's Dec 18 post: Day 0 support for DeepSeek V4.1 Flash 1214 on Ryzen AI Max PRO 400 systems.*

## The cost comparison

At 32 tok/s, one hour of nonstop output is 115,200 tokens. Here's what that hour costs on the API side (snapshot 2026-12-20):

| Path | Output price / 1M | Cost of 1 hour at 32 tok/s |
|---|---|---|
| DeepSeek official, peak | ¥8 (~$1.19) | ¥0.92 |
| DeepSeek official, off-peak | ¥4 (~$0.60) | ¥0.46 |
| Poixe AI (list × 0.8), `deepseek-v4-flash` | $0.96 | $0.11 |
| Local, Ryzen AI Max+ PRO 495 192GB | $0 after hardware | $0 |

For a realistic heavy day — 2M input tokens (cache miss) plus 200K output — Poixe bills about **$0.67**; DeepSeek's official peak price is ¥5.6 (off-peak ¥2.8). A laptop-only developer will not reach that volume.

The break-even is the uncomfortable part. A Framework Desktop DIY with the same 192GB Ryzen AI Max+ PRO 495 lists at **$6,799** in the US (2026-09-30, still $6,799 on 2026-12-17) or €7,659 in the EU, both before storage. Divide by $0.11 per hour of output: about **61,000 hours** — seven years of generating nonstop — to match the hardware cost at Poixe's 20%-off rate on output tokens alone. Input tokens and a team of users shorten that, but not to months.

## So who should run it locally

- **Compliance and offline work.** Air-gapped environments, data that cannot leave the building, or a demo where the network is not guaranteed.
- **No per-token ceiling.** At 32 tok/s you are limited by the machine, not by DeepSeek's 2500-request concurrency limit on the official API or by a monthly cap.
- **Experiments with quantization and local agents.** Unsloth Desktop runs end-to-end coding loops fully offline.

If the goal is cheaper tokens for Claude Code, Codex CLI or a backend service, an API relay is still the cheaper option by a wide margin — and the 763B model is already there. On Poixe, `deepseek-v4-flash` is the alias of V4.1-Flash-1214 at $0.24 input / $0.96 output per 1M tokens after the 0.8 discount, and the base URL is `https://api.poixe.com/v1` (186 models as of 2026-12-20, $5 minimum top-up; Anthropic-compatible base `https://api.poixe.com` without `/v1`).

The local route makes sense when the constraint is *where* the tokens run. It is not a way to save money yet.

## Sources

- AMD: [Run DeepSeek V4.1 Flash on AMD Ryzen AI Max PRO 400 Series Agentic PCs](https://www.amd.com/en/blogs/2026/run-deepseek-v4-1-flash-ryzen-ai-max-pro-400-agentic-pcs.html) (18 Dec 2026, captured 2026-12-20)
- DeepSeek: [Models & Pricing](https://api-docs.deepseek.com/zh-cn/quick_start/pricing) (checked 2026-12-20), [DeepSeek-V4.1-Flash-1214 release note](https://api-docs.deepseek.com/news/news261214)
- Framework: [Desktop with Ryzen AI Max+ PRO 495](https://frame.work/desktop) — $6,799 US DIY list, €7,659 EU, checked via [The Silicon Index](https://thesiliconindex.com/products/framework-desktop-diy-ryzen-ai-max-plus-pro-495-192gb) (2026-12-17)
- Poixe AI Blog: [DeepSeek-V4.1-Flash-1214 API guide](https://poixeai.github.io/blog/posts/en/deepseek-v4-1-flash-1214-api/), [pricing](https://poixe.com/pricing), price data from `backend.poixe.com/api/tool/price_v2` (2026-12-20)
