---
title: "DeepSeek V4 Pro API pricing: $1.32 in / $3.96 out, half price off-peak, $1.07/$3.22 on Poixe (December 2026)"
pubDatetime: 2026-12-24T16:10:00Z
modDatetime: 2026-12-24T16:10:00Z
description: "DeepSeek V4 Pro (deepseek-v4-pro) lists at $1.32 per million input and $3.96 output at peak, $0.66/$1.98 off-peak, 1M context and 384K output. Poixe AI bills it at $1.0746/$3.2239 after the 20% discount — cheaper at peak, 63% more expensive during DeepSeek's off-peak hours."
tags: [deepseek, api-pricing, api-gateway, llm-api]
draft: false
ogImage: "../../../assets/images/blog/deepseek-v4-pro-api-pricing-cover.png"
---

![DeepSeek API Docs Models & Pricing page, models 24 December 2026](../../../assets/images/blog/deepseek-v4-pro-api-pricing-cover.png)

*DeepSeek's official Models & Pricing page, screenshotted 24 December 2026: the two-model table with peak and off-peak rates.*

DeepSeek's lineup has two prices that matter for coding work: `deepseek-flash` (now served by V4.1-Flash-1214) and **`deepseek-v4-pro`** (DeepSeek-V4-Pro-0813). The Pro model is the one people under-rate, because its headline looks expensive until you notice the off-peak column and the 1M context window.

Here is the real arithmetic: list price, off-peak price, what it costs through Poixe AI, and the three traps that hit when you switch.

## What DeepSeek V4 Pro actually is

`deepseek-v4-pro` is the API name; DeepSeek's own table lists the version as **DeepSeek-V4-Pro-0813**, the GA release that supersedes the V4 Pro preview. Weights are on Hugging Face under MIT, with a 1.7T-parameter checkpoint and a DSpark speculative-decoding drafter attached.

| Spec (official DeepSeek docs, 24 Dec 2026) | `deepseek-v4-pro` |
|---|---|
| Context length | 1M tokens |
| Max output | 384K tokens |
| Thinking mode | Non-thinking and thinking (default); `reasoning_effort` low / high / max |
| Vision | Not supported (Flash only) |
| Protocols | OpenAI Chat Completions, Responses API, Anthropic Messages |
| Tool calls / JSON output | Yes / Yes |
| Concurrency limit | 500 |
| Weights | MIT, Hugging Face `deepseek-ai/DeepSeek-V4-Pro-0813` |

![deepseek-ai/DeepSeek-V4-Pro-0813 model card on Hugging Face](../../../assets/images/blog/deepseek-v4-pro-api-pricing-2.png)

*The DeepSeek-V4-Pro-0813 model card on Hugging Face: 1.7T parameters, MIT license, benchmark table versus V4 Pro preview, Kimi K3 and Opus 4.8.*

## Price per million tokens, three ways

DeepSeek bills by time of day. Peak is **01:00–04:00 and 06:00–10:00 UTC on weekdays** (09:00–12:00 and 14:00–18:00 Beijing time, Monday to Friday, excluding Chinese public holidays). Everything else, including the full weekend, is off-peak and costs exactly half.

| Per 1M tokens | Direct, peak | Direct, off-peak | Poixe AI (after 20% off) |
|---|---|---|---|
| Input, cache miss | $1.32 | $0.66 | $1.0746 |
| Input, cache hit | $0.044 | $0.022 | $0.0358 |
| Output | $3.96 | $1.98 | $3.2239 |

The Poixe column is not 0.8 × DeepSeek's list price, even though Poixe's documented rule is a flat 20% discount. Poixe's `price_v2` feed stores $1.3433 / $0.0448 / $4.0299 as the baseline for `deepseek-v4-pro`, and 0.8 × those numbers gives $1.0746 / $0.0358 / $3.2239. The baseline sits about 1.8% above DeepSeek's peak rate, which is why the discount lands at **18.6% off list at peak** rather than 20%.

Worked at two request shapes:

| Request | Direct, peak | Direct, off-peak | Poixe |
|---|---|---|---|
| 100K input (uncached) + 20K output | $0.2112 | $0.1056 | $0.1719 |
| 1M input + 1M output | $5.28 | $2.64 | $4.30 |

So the trade is simple. Poixe is **18.6% cheaper than DeepSeek peak** and **62.8% more expensive than DeepSeek off-peak**. Because Poixe publishes a single time-independent unit price, you always pay the "peak-like" number; the discount only beats direct billing during DeepSeek's peak window. If your batch job can sit between 10:00 UTC and 01:00 UTC, going direct with `deepseek-v4-pro` is the cheapest option on this page.

## How to call it

Direct, OpenAI-compatible:

```bash
curl https://api.deepseek.com/chat/completions \
  -H "Authorization: Bearer $DEEPSEEK_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"deepseek-v4-pro","messages":[{"role":"user","content":"hi"}]}'
```

Through Poixe AI, same model ID on the OpenAI-compatible base `https://api.poixe.com/v1`:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"deepseek-v4-pro","messages":[{"role":"user","content":"hi"}]}'
```

Poixe's Anthropic-compatible base is `https://api.poixe.com` **without** `/v1`, which is what Claude Code expects when you point `ANTHROPIC_BASE_URL` at it. DeepSeek's own Anthropic endpoint is `https://api.deepseek.com/anthropic`. Poixe lists `deepseek-v4-pro` in `/v1/models` (188 IDs on 24 December 2026), top-ups start at $5, and the 20% discount is applied to usage, not to the balance.

## Traps before you migrate

- **Two prices share one name.** Tencent Cloud's TokenHub table lists both "DeepSeek-V4-Pro 0813 GA" (`deepseek/deepseek-v4-pro-0813`, $1.32/$3.96 peak) and an older "DeepSeek-V4-Pro" (`deepseek-v4-pro`, $1.74/$3.48, no peak split). If you copy a model ID from a pricing page without checking the version row, you can end up billed 32% more for the older checkpoint.
- **Off-peak definitions differ by provider.** DeepSeek's own rule is UTC-window based; Tencent Cloud's is Beijing time 09:00–12:00 and 14:00–18:00 on weekdays. The two overlap but are not identical, and Chinese public holidays are off-peak in both.
- **Poixe's unit price has no clock.** On Poixe you cannot get the $0.66/$1.98 off-peak rate; you pay $1.0746/$3.2239 around the clock. Plan cost by workload timing, not by the list page screenshot.
- **No vision.** `deepseek-v4-pro` does not accept images. Coding agents that attach screenshots (Claude Code pasting a UI image, computer-use loops) will fail or silently drop the image; use `deepseek-flash` / `deepseek-v4.1-flash-1214` for those.
- **`reasoning_effort` has three levels, and max burns output.** At `high`/`max` DeepSeek recommends allowing up to 384K output tokens. A single runaway thinking turn at `max` can cost more than the input you saved.

## FAQ

**How much is DeepSeek V4 Pro per million tokens?** $1.32 input (cache miss), $0.044 cached input, $3.96 output at peak; exactly half at off-peak: $0.66 / $0.022 / $1.98.

**Is DeepSeek V4 Pro cheaper on Poixe AI?** At peak yes, by 18.6%: $1.0746 input, $0.0358 cached input, $3.2239 output. At DeepSeek's off-peak it is 63% more expensive.

**What is the model ID?** `deepseek-v4-pro` on both DeepSeek and Poixe AI. On Tencent Cloud the GA version is `deepseek/deepseek-v4-pro-0813`.

**Does DeepSeek V4 Pro support images?** No. Vision is Flash-only in DeepSeek's current table.

## Sources

- [DeepSeek API Docs — Models & Pricing](https://api-docs.deepseek.com/quick_start/pricing) (model ID, 1M context, 384K max output, peak/off-peak rates, concurrency, vision support), read 24 December 2026
- [Hugging Face — deepseek-ai/DeepSeek-V4-Pro-0813](https://huggingface.co/deepseek-ai/DeepSeek-V4-Pro-0813) (MIT license, 1.7T parameters, DSpark, benchmark table)
- [Tencent Cloud — LLM Service TokenHub: Model pricing](https://www.tencentcloud.com/document/product/1300/78937) (last updated 24 December 2026; both DeepSeek-V4-Pro rows)
- Poixe AI `price_v2` feed (`https://backend.poixe.com/api/tool/price_v2`) and [`/v1/models`](https://api.poixe.com/v1/models), 188 IDs, snapshot 24 December 2026
- [Poixe Docs — pricing and discount](https://docs.poixe.com/cn/docs/models-pricing/pricing), [Poixe pricing page](https://poixe.com/pricing)
- Related on this blog: [DeepSeek-V4.1-Flash-1214 API](/blog/posts/en/deepseek-v4-1-flash-1214-api/), [Poixe base URL guide](/blog/posts/en/poixe-base-url-guide/)
