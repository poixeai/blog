---
title: "Kimi K3.2 Flash API is live: model ID kimi-k3.2-flash, five reasoning_effort levels, ¥8 per million output tokens"
pubDatetime: 2026-12-28T19:25:00Z
modDatetime: 2026-12-28T19:25:00Z
description: "Moonshot opened kimi-k3.2-flash on the Kimi API platform on December 28, six days after the model launch: 1M context, always-on thinking with low/medium/high/xhigh/max reasoning_effort, ¥2 input / ¥8 output per million tokens, ¥0.04 cached input. Here are the IDs, the curl call, the fixed parameters, and what is still missing."
tags: [kimi, moonshot, kimi-k3-2-flash, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/kimi-k3-2-flash-api-cover.png"
---

![Kimi K3.2 Flash quickstart page on the Kimi API platform, Chinese docs](../../../assets/images/blog/kimi-k3-2-flash-api-cover.png)

*The Kimi K3.2 Flash model page on platform.kimi.com, captured 2026-12-29. The model ID is `kimi-k3.2-flash` and the docs are Chinese-only so far.*

Moonshot launched Kimi K3.2 Flash on December 22; on December 28 it put the model on the Kimi API platform with a real ID. That is the part that matters if you tried to call it last week and got an error — the model existed in Kimi's apps and Kimi Code, but not in the API. Six days later it does.

## Model ID, endpoint, context

- **Model ID:** `kimi-k3.2-flash`
- **Base URL:** `https://api.moonshot.cn/v1` (OpenAI-compatible; the docs' Python example uses the standard `openai` SDK)
- **Context:** 1,048,576 tokens, flat price at any length
- **Output:** `max_completion_tokens` defaults to 131,072, maximum 1,048,576
- **Inputs:** text, images, video (no public image URLs — see below)
- **Minimum top-up:** ¥10 on the Kimi platform; rate limits scale with cumulative top-up

```bash
curl https://api.moonshot.cn/v1/chat/completions \
  --header "Authorization: Bearer $MOONSHOT_API_KEY" \
  --header "Content-Type: application/json" \
  --data '{
    "model": "kimi-k3.2-flash",
    "reasoning_effort": "high",
    "messages": [{"role": "user", "content": "用一句话介绍 Kimi K3.2 Flash。"}]
  }'
```

## Pricing: flat, and the cache price is the headline

| Item | CNY per million tokens | Approx. USD |
| :- | -: | -: |
| Input (cache miss) | ¥2.00 | ~$0.28 |
| Cached input (cache hit) | ¥0.04 | ~$0.006 |
| Cached input (cache write) | billed separately, by TTL | — |
| Output | ¥8.00 | ~$1.13 |

The cache hit price is 2% of input, which the docs frame as 98% savings; cache write is billed separately and depends on the TTL you pick (5 min or 1 h). Caching is **automatic** on repeated request prefixes, and the default TTL is 5 minutes — if your follow-up questions are more than five minutes apart, pass `prompt_cache_options.ttl` to select the 1 h tier or you will pay to write the cache again.

Two things worth noting: the price does not change with context length (no tiered long-context rates — the previous post about K3.2 Flash was written when the model had no API ID at all), and Batch API at 60% of list price is documented for `kimi-k3.1-pro` and `kimi-k3`, not for K3.2 Flash. USD figures above are conversions at roughly ¥7.1 to the dollar; Moonshot bills in CNY.

## reasoning_effort is now a knob you set, not a default you accept

K3.2 Flash **always thinks** — there is no way to switch thinking off, per the official FAQ. What you control is the effort, via a top-level `reasoning_effort` field with five levels: `low`, `medium`, `high`, `xhigh`, `max`.

The default is `max`. Moonshot's own docs warn that `max` over-thinks and recommend explicitly setting `low`, `medium` or `high` for high-volume or latency-sensitive work, reserving `xhigh` and `max` for hard problems. If you port an old K2 code path that never set `reasoning_effort`, you are silently paying for the longest thinking configuration.

Streaming splits into two channels: `reasoning_content` for thinking, `content` for the final answer.

## The fine print that will bite you

- **Sampling parameters are fixed**: `temperature=1.0`, `top_p=0.95`, `n=1`, `presence_penalty=0`, `frequency_penalty=0`. The docs say not to pass them explicitly.
- **Echo the whole assistant message** in multi-turn and tool-calling loops, not just `content`.
- **Vision has no public URLs**: images go in as base64 or `ms://<file-id>` from the files API, and `content` must be an array of objects, not a string.
- **Web search is mid-update**: the official tool integration goes through their Formula tools, and the docs say search should not be used in production right now.
- **Scope creep**: Moonshot itself lists "occasionally accesses files or directories outside the task scope" as a known limitation for coding and agent use — write boundaries into your prompt or `AGENTS.md`.
- **Verbosity**: it can explain far more than asked; state the length or use `json_schema` structured output.

## Benchmarks, and how they were measured

![Official Kimi K3.2 Flash benchmark table comparing it with DeepSeek V4.1 Flash, MiniMax M4, GPT 6.2 Sol and Claude Opus 5.5](../../../assets/images/blog/kimi-k3-2-flash-api-benchmark.jpg)

*The benchmark table from the Kimi K3.2 Flash docs: Coding, Agentic, and Reasoning/Knowledge/Multimodal rows. The footnotes matter — all results use `max` reasoning effort, and Kimi K3.2 Flash's coding scores were collected with the Claude Code harness.*

Moonshot's headline numbers: APEX-Agents 76.2, AutomationBench-AA 76.0, GDP.pdf v1.1 - AA 49.0, SWE-sweep 13.8, and internal Kimi Coding Bench 3.3b 74.0. It also reports GPQA-Diamond 93.2, MMMU-Pro 83.9 and OSWorld v2.1 82.1 as "strong but not top" rows. In the same table the losses are just as visible: Claude Opus 5.5 leads FrontierSWE v2 (62.3 vs 46.2) and SWE-Marathon v1.2 (72.5 vs 48.3), GPT 6.2 Sol leads BenchCAD 2.1 (73.1 vs 42.3) and HLE-Diamond (64.0 vs 39.0). The SWE-sweep footnote says competitor scores came from the MiniMax M4 tech blog and may have used a different harness.

## Can you reach it through a relay yet?

Not through Poixe, at least not on December 29: `GET https://api.poixe.com/v1/models` returns 188 IDs, of which the Kimi entries are `kimi-k3`, `kimi-k2.7-code`, `kimi-k2.7-code-highspeed`, `kimi-k2.5` and `kimi-k2.6` — no `kimi-k3.2-flash` row yet. Also missing: the open weights. As of December 29 there is no K3.2 repository under `moonshotai` on Hugging Face, though Kimi K3.1 Pro and K3 are both there. If you want self-hosted weights, wait; if you want the API, you currently need a Kimi platform key.

## Sources

- Kimi API platform: Kimi K3.2 Flash quickstart (model ID, reasoning_effort, limits) — https://platform.kimi.com/docs/guide/kimi-k3-2-flash-quickstart
- Kimi API platform: pricing — https://platform.kimi.com/docs/pricing/chat · context caching — https://platform.kimi.com/docs/guide/context-caching
- Kimi API launch date (December 28, 2026): IT之家 https://www.ithome.com/1/048/778.htm · 界面新闻 https://jiemian.com/article/15497353.html
- Hugging Face `moonshotai` models (no K3.2 Flash repo, queried 2026-12-29) — https://huggingface.co/moonshotai
- Poixe AI: `GET https://api.poixe.com/v1/models` (188 IDs, queried 2026-12-29) · pricing — https://poixe.com/pricing
