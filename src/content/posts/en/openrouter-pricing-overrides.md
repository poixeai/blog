---
title: "OpenRouter's /models JSON carries 87 price overrides: 84 long-context tiers and 3 hour-by-hour rates (December 30, 2026)"
pubDatetime: 2026-12-30T09:20:00Z
modDatetime: 2026-12-30T09:20:00Z
description: "openrouter.ai/api/v1/models returned 491 models on December 30, 2026 and 87 of them carry a pricing.overrides array. 84 raise the price past a prompt-token threshold — 272,000 tokens doubles GPT-6.3 Astra to $16/$60 — and 3 change by hour of day: DeepSeek V4.1 Flash 1214 is $0.30/$1.20 at peak and $0.15/$0.60 off-peak. What the field looks like, a snippet that applies it, and how Poixe's flat 8 折 price compares."
tags: [openrouter, api-pricing, deepseek, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/openrouter-pricing-overrides-cover.png"
---

![OpenRouter model page for DeepSeek V4.1 Flash 1214 showing the price summary cards and provider routing table](../../../assets/images/blog/openrouter-pricing-overrides-cover.png)

*OpenRouter's DeepSeek V4.1 Flash 1214 page, captured 2026-12-30: the summary card quotes the cheapest endpoint ($0.03 / $0.15 per 1M), not the model's own base price.*

If you build a cost table from `https://openrouter.ai/api/v1/models`, reading `pricing.prompt` and `pricing.completion` is no longer enough. We pulled the file at 09:10 UTC on **December 30, 2026**: **491 models, 87 of them with a `pricing.overrides` array**. 84 of those overrides are long-context tiers, 3 are time-of-day rates.

## What the field looks like

Trimmed from the entry for `deepseek/deepseek-v4.1-flash-1214` (prices are per-token strings):

```json
{
  "pricing": {
    "prompt": "0.0000003",
    "completion": "0.0000012",
    "input_cache_read": "0.000000006",
    "overrides": [
      { "utc_days": ["saturday","sunday"],
        "prompt": "0.00000015", "completion": "0.0000006", "input_cache_read": "0.000000003" },
      { "utc_days": ["monday","tuesday","wednesday","thursday","friday"],
        "utc_start": 100, "utc_end": 400, "prompt": "0.0000003", "completion": "0.0000012" },
      { "utc_days": ["monday","tuesday","wednesday","thursday","friday"],
        "utc_start": 1000, "utc_end": 0, "prompt": "0.00000015", "completion": "0.0000006" }
    ]
  }
}
```

Multiply by 1,000,000 for the per-million price: base $0.30 in / $1.20 out, off-peak override $0.15 / $0.60. The hours are written as `100`, `400`, `1000` — HHMM without the colon, so `100` is 01:00 UTC, and `1000 → 0` wraps to 24:00.

## 84 of the 87 are long-context tiers

These use `min_prompt_tokens` and nothing else. Threshold counts across all 87 entries (batch variants included):

| `min_prompt_tokens` | Entries |
|---|---|
| 272,000 | 58 |
| 200,000 | 13 |
| 256,000 | 7 |
| 100,000 | 3 |
| 128,000 | 3 |
| 32,000 | 2 |

| Model | Threshold | Listed in / out | Over threshold |
|---|---|---|---|
| openai/gpt-6.3-astra | 272,000 | $8 / $40 | $16 / $60 (2x) |
| anthropic/claude-haiku-5.5 | 100,000 | $0.10 / $0.50 | $0.50 / $2.50 (5x) |
| x-ai/grok-4.7 | 200,000 | $2 / $4 | $4 / $8 (2x) |
| qwen/qwen3.7-flash | 32,000 and 256,000 | $0.03 | $0.10 and $0.20 |

Almost every frontier model doubles at 272,000 prompt tokens. That is the part the price card never shows: a 300K-token request on GPT-6.3 Astra bills at $16 / $60, not $8 / $40. Haiku 5.5 is the outlier at 5x, and Qwen's flash steps twice.

## The 3 time-of-day entries

Only three IDs change price with the clock: `deepseek/deepseek-v4.1-flash-1214`, its mirror `~deepseek/deepseek-flash-latest`, and `minimax/minimax-m3.1-flash`.

For DeepSeek V4.1 Flash 1214, the JSON spells out the whole week:

| UTC window | In / 1M | Out / 1M |
|---|---|---|
| Saturday–Sunday, all day | $0.15 | $0.60 |
| Mon–Fri 00:00–01:00 | $0.15 | $0.60 |
| Mon–Fri 01:00–04:00 | $0.30 | $1.20 |
| Mon–Fri 04:00–06:00 | $0.15 | $0.60 |
| Mon–Fri 06:00–10:00 | $0.30 | $1.20 |
| Mon–Fri 10:00–24:00 | $0.15 | $0.60 |

Those windows are the schedule DeepSeek publishes for its own API — peak 01:00–04:00 and 06:00–10:00 UTC, Monday to Friday, everything else at half price — so the base price in OpenRouter's JSON is the peak price and the override halves it. `minimax/minimax-m3.1-flash` runs the other way: base $0.15 / $0.60, with $0.075 / $0.30 from 15:00 UTC to 01:00 UTC, and its overrides carry no day filter at all.

![DeepSeek Models and Pricing page with the peak and off-peak columns for deepseek-flash and deepseek-v4-pro](../../../assets/images/blog/openrouter-pricing-overrides-2.png)

*DeepSeek's own Models & Pricing page, captured 2026-12-30: the same two peak windows, and off-peak at exactly half.*

Two wrinkles. The JSON has no holiday rule, so a Chinese public holiday — which DeepSeek excludes from peak — cannot be expressed with `utc_days`; an estimator built from the JSON will charge peak on those weekdays. And the summary card is a third number again: a routing average of $0.0261 per 1M and a cheapest endpoint at $0.03 / $0.15 sit next to a model whose own base price is $0.30 / $1.20.

## Applying the overrides

```js
const DAYS = ["sunday","monday","tuesday","wednesday","thursday","friday","saturday"];

function modelPrice(model, promptTokens, completionTokens, when = new Date()) {
  const p = model.pricing;
  let rate = { prompt: +p.prompt, completion: +p.completion };
  for (const o of p.overrides ?? []) {
    const dayOk = !o.utc_days || o.utc_days.includes(DAYS[when.getUTCDay()]);
    const hhmm = when.getUTCHours() * 100 + when.getUTCMinutes();
    const timeOk = o.utc_start == null ||
      (o.utc_start <= o.utc_end
        ? hhmm >= o.utc_start && hhmm < o.utc_end
        : hhmm >= o.utc_start || hhmm < o.utc_end);
    const sizeOk = o.min_prompt_tokens == null || promptTokens >= o.min_prompt_tokens;
    if (dayOk && timeOk && sizeOk) rate = { prompt: +o.prompt, completion: +o.completion };
  }
  return promptTokens * rate.prompt + completionTokens * rate.completion; // dollars
}
```

The last matching override wins, which is why the DeepSeek weekday list ends with a catch-all window from `1000` to `0`.

## The flat-price alternative

Poixe AI lists the same model as `deepseek-v4-flash` at $0.2388 input / $0.9552 output per million tokens (list $0.2985 / $1.194 with the 0.8 multiplier, cache hit $0.0048), the same all day — no peak schedule to model (checked 2026-12-30). That is 20% below DeepSeek's peak and 59% above its off-peak.

| Route | In / 1M | Out / 1M |
|---|---|---|
| DeepSeek direct, off-peak | $0.15 | $0.60 |
| DeepSeek direct, peak | $0.30 | $1.20 |
| OpenRouter listing base (= peak) | $0.30 | $1.20 |
| OpenRouter off-peak override | $0.15 | $0.60 |
| Poixe (8 折, flat) | $0.2388 | $0.9552 |

The peak/off-peak arithmetic and the spread across 99 OpenRouter endpoints are covered in [DeepSeek V4.1 Flash API price](/blog/posts/en/deepseek-v4-1-flash-api-price/). For the moderation side of the same API, see [DeepSeek API safety_check](/blog/posts/en/deepseek-api-safety-check/).

## Sources

- OpenRouter — model list: https://openrouter.ai/api/v1/models (491 models, downloaded 2026-12-30 09:10 UTC)
- OpenRouter — DeepSeek V4.1 Flash 1214: https://openrouter.ai/deepseek/deepseek-v4.1-flash-1214
- DeepSeek — Models & Pricing (peak and off-peak rules): https://api-docs.deepseek.com/quick_start/pricing/
- Poixe AI — price data: https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing
