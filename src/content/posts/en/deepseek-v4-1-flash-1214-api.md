---
title: "DeepSeek-V4.1-Flash-1214 API: What Changed, Price per Million Tokens and How to Call It (2026)"
pubDatetime: 2026-12-16T23:05:00Z
modDatetime: 2026-12-16T23:05:00Z
description: "DeepSeek-V4.1-Flash-1214 shipped December 14, 2026 with the same model ID deepseek-flash: stronger agent benchmarks, computer use, 1M context, and off-peak pricing from $0.15/M input and $0.60/M output."
tags: [deepseek, model-release, api-gateway, llm-api]
draft: false
ogImage: "../../../assets/images/blog/deepseek-v4-1-flash-1214-cover.png"
---

![DeepSeek-V4.1-Flash-1214 benchmark table](../../../assets/images/blog/deepseek-v4-1-flash-1214-cover.png)

*DeepSeek's official benchmark table for V4.1-Flash-1214. Source: DeepSeek API Docs, 2026-12-14.*

DeepSeek shipped **DeepSeek-V4.1-Flash-1214** on December 14, 2026 across Web, App and the API. The headline from the release note is "more autonomy, less effort": the model now closes long-horizon agent tasks with parallel tool calls, and it is served under the same API model name, `deepseek-flash`. No endpoint change, no migration.

That last part is what matters if you already have code calling DeepSeek: nothing breaks. Here is what actually changed, what it costs per million tokens, and how to call it both directly and through an aggregator.

## What changed in V4.1-Flash-1214

| Area | In this release |
|---|---|
| Agentic tasks | Parallel tool calls, faster end-to-end completion at comparable output length |
| Computer use | Long-horizon screen reading and background operation with an agent framework |
| Context | 1M tokens in, up to 384K tokens out |
| Thinking | Both non-thinking and thinking modes, thinking on by default |
| Multimodal | Vision supported (Flash only; V4-Pro does not) |
| Protocols | OpenAI Chat Completions, OpenAI Responses, Anthropic Messages |
| Concurrency limit | 2,500 on the official DeepSeek API |

The release note also highlights long-horizon computer use, recreating complex dynamic 3D scenes from video, and two internal benchmarks about infrastructure and kernel work aimed at recursive self-improvement. Open weights are on [Hugging Face](https://huggingface.co/deepseek-ai/DeepSeek-V4.1-Flash-1214) and ModelScope, as usual.

One footnote in the benchmark table is worth reading before you trust the code numbers: DeepSeek says the coding-agent scores for V4.1-Flash-1214 were obtained **using the Claude Code harness**, and that the OSWorld figures use the official offline subset (82 tasks without internet access). Harness choice moves agentic scores a lot, so treat cross-lab comparisons loosely.

![Performance versus wall-clock time chart](../../../assets/images/blog/deepseek-v4-1-flash-1214-2.png)

*DeepSeek's performance–wall-clock time Pareto chart: V4.1-Flash-1214 (stars) vs V4.1-Flash-1017 (triangles) on DeepSWE v1.1 and Terminal-Bench 4.1. Source: DeepSeek API Docs.*

Selected official benchmark numbers, 1214 versus the October 1017 checkpoint:

| Benchmark | V4.1-Flash-1214 | V4.1-Flash-1017 |
|---|---|---|
| Terminal-Bench 4.1 | 61.1 | 39.2 |
| SWE-sweep | 13.1 | 4.9 |
| OSWorld V2.1 (offline subset) | 83.3 | 74.9 |
| THU-ResearchMath | 65.7 | 42.7 |

The comparison table in the release note also lists MiniMax M4, K3.1 Pro, GPT 6.2 Sol and Claude Opus 5.5. DeepSeek's own summary is modest: the model "rivals open-source models several times its size" while a gap remains to leading proprietary models. The Claude Opus 5.5 row still leads on OSWorld (87.2) and GPT 6.2 Sol on research math (86.2).

## What it costs

DeepSeek's official price list splits input and output into **off-peak** and **peak** hours. Peak is 01:00–04:00 and 06:00–10:00 UTC, Monday to Friday, excluding Chinese public holidays; everything else is off-peak, and off-peak is exactly half price.

| Per 1M tokens (official DeepSeek API) | Off-peak | Peak |
|---|---|---|
| Input, cache hit | $0.003 | $0.006 |
| Input, cache miss | $0.15 | $0.30 |
| Output | $0.60 | $1.20 |

If that looks cheap, the arithmetic for a typical coding session confirms it. Take 1M cache-miss input tokens and 200K output tokens, off-peak: $0.15 + $0.12 = **$0.27**. At peak: $0.30 + $0.24 = **$0.54**.

Through Poixe AI the rule is different: Poixe computes the official fee first, then applies a flat **20% discount** ([pricing docs](https://docs.poixe.com/cn/docs/models-pricing/pricing)). At the same off-peak rates that turns into $0.12 per 1M cache-miss input and $0.48 per 1M output — the example session above lands at **$0.216** instead of $0.27, and $0.432 at peak. `deepseek-flash` is listed in Poixe's `/v1/models` (186 IDs on 2026-12-17, $5 minimum top-up). Do check the peak/off-peak split on your first invoice, since Poixe's documentation describes the discount rather than how it maps DeepSeek's time-of-day rates.

## How to call it

Direct against DeepSeek, the model name is `deepseek-flash`:

```bash
curl https://api.deepseek.com/chat/completions \
  -H "Authorization: Bearer $DEEPSEEK_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"deepseek-flash","messages":[{"role":"user","content":"hi"}]}'
```

The legacy IDs `deepseek-v4-flash` and `deepseek-v4-flash-vision-exp` are still accepted and are now served by the same V4.1-Flash-1214 model, billed at the Flash price.

Through Poixe, point an OpenAI-compatible client at `https://api.poixe.com/v1` with the same model name, or an Anthropic client at `https://api.poixe.com` **without** `/v1`:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"deepseek-flash","messages":[{"role":"user","content":"hi"}]}'
```

Because DeepSeek also supports the Responses API and the Anthropic API format, `deepseek-flash` is a candidate for Codex CLI and Claude Code too — verify Responses works on the gateway side before swapping it into an agent loop, since Codex will send Responses requests only.

## Sources

- DeepSeek API Docs — DeepSeek-V4.1-Flash-1214 release note (2026-12-14): https://api-docs.deepseek.com/news/news261214/
- DeepSeek API Docs — Models & Pricing (model ID, 1M context, 384K output, peak/off-peak rates, concurrency): https://api-docs.deepseek.com/quick_start/pricing
- DeepSeek-V4.1-Flash-1214 weights: https://huggingface.co/deepseek-ai/DeepSeek-V4.1-Flash-1214
- Poixe Docs — billing logic and 20% discount: https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe model list (186 IDs, `deepseek-flash` present), checked 2026-12-17: https://api.poixe.com/v1/models
- Poixe pricing page: https://poixe.com/pricing
