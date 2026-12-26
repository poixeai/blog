---
title: "Chinese token count, measured: the same 108 characters cost 67–146 tokens on 11 models (December 2026)"
pubDatetime: 2026-12-26T18:10:00Z
modDatetime: 2026-12-26T18:10:00Z
description: "One 108-character Chinese paragraph, its English and Japanese translations, sent to 11 models on api.poixe.com on 2026-12-27. The text itself is 61–75 tokens, but the per-request chat-template overhead runs from 1 to 83 tokens — more than the message on deepseek-v4-pro. Full table with tokens, effective input price and dollars per 1,000 Chinese characters."
tags: [token-count, api-pricing, chinese, poixe, testing]
draft: false
---

Every API price list is quoted in tokens, and almost every comparison of "which model is cheaper" stops at the dollar-per-million column. But your bill is not per token — it is per token times whatever your text and your provider's chat template happen to produce.

So we measured it, in three languages, on eleven models.

## What we sent

A single user message, the same story in Chinese, English and Japanese: an expense system migration, thirty-two invoices, a rounding bug. No system prompt, no tools, no history.

| Text | Characters | Bytes (UTF-8) |
| :--- | ---: | ---: |
| Chinese | 108 | 324 |
| English | 390 | 390 |
| Japanese | 148 | 444 |

Each text went to each model as one `POST https://api.poixe.com/v1/chat/completions`, `max_tokens: 16`, `temperature: 0`, and we read back `usage.prompt_tokens`. To separate the message from the wrapper, we also sent a one-character message (`a`) to every model and subtracted one token — that difference is the **chat-template overhead**: the role markers and, on some models, a system line the gateway injects for you.

Test window: **01:50–02:20 CST, December 27, 2026**, one paid account, 188 model IDs on the gateway that morning. Eleven models answered; the whole Claude family returned `503 This model is currently under heavy load` for the entire window and is therefore not in this table.

## The numbers

| Model | Template overhead | 中文 108 字 | English 390 字符 | 日本語 148 字 | Input $/M (×0.8) | $ per 1,000 汉字 |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| qwen-plus | 8 | 77 | 77 | 111 | 0.088 | $0.00006 |
| gpt-4o-mini | 7 | 82 | 75 | 124 | 0.12 | $0.00009 |
| gpt-oss-120b | 71 | 146 | 139 | 188 | 0.12 | $0.00016 |
| qwen-max | 8 | 77 | 77 | 111 | 0.26 | $0.00019 |
| deepseek-v4-flash | 30 | 91 | 99 | 125 | 0.24 | $0.00020 |
| gemini-3.8-flash | 1 | 67 | 72 | 82 | 0.60 | $0.00037 |
| gpt-5.4-mini | 6 | 81 | 74 | 123 | 0.60 | $0.00045 |
| gemini-helium | 34 | 97 | 104 | 110 | 1.20 | $0.0011 |
| deepseek-v4-pro | 83 | 144 | 152 | 178 | 1.08 | $0.0014 |
| gemini-4-neon | 34 | 97 | 104 | 110 | 2.40 | $0.0022 |
| gpt-6.3-astra | 6 | 81 | 74 | 123 | 6.40 | $0.0048 |

Columns 3–5 are total `prompt_tokens` as returned. Prices are the gateway's list price with its 0.8 multiplier applied; the last column is column 3 scaled to 1,000 characters.

## Finding 1: the template can be bigger than your message

**Overhead ranges from 1 token to 83.** `gemini-3.8-flash` wraps your message almost naked (1 token). GPT models add 6–7, Qwen adds 8, `deepseek-v4-flash` adds 30, Gemini Helium and Neon add 34, `gpt-oss-120b` adds 71, and `deepseek-v4-pro` adds **83**.

On the 108-character Chinese message, 83 of `deepseek-v4-pro`'s 144 tokens are template — 58% of what you pay is the wrapper, not the story. V4 Pro and V4 Flash send the *same* 61 content tokens; the entire gap between them on short prompts is the template.

For a chat session with a long system prompt this is noise. For classification, extraction or routing — thousands of one-line requests — it is the bill. A thousand such requests a day on `deepseek-v4-pro` is 83,000 tokens of nothing before a single word of your data is counted.

## Finding 2: the Chinese text itself is 0.56–0.69 tokens per character

Subtract the template and the eleven models agree far more than the totals suggest:

| Content tokens for … | Range across 11 models | Per character |
| :--- | ---: | ---: |
| 108 Chinese characters | 61 – 75 | 0.56 – 0.69 |
| 390 English characters | 68 – 71 | 0.174 – 0.182 |
| 148 Japanese characters | 76 – 117 | 0.51 – 0.79 |

So "one Chinese character ≈ one token" is wrong for every model here — and "Chinese is always cheaper" is wrong too: the same 108 characters are 75 tokens on the GPT family and 61 on DeepSeek V4, a 23% difference before any price enters the picture.

## Finding 3: the cheapest language depends on the vendor

| Vendor | 中文 | English | Verdict |
| :--- | ---: | ---: | :--- |
| GPT (`gpt-6.3-astra`, `gpt-5.4-mini`, `gpt-4o-mini`) | 75 | 68 | English is 10% cheaper |
| Gemini (`helium`, `4-neon`, `3.8-flash`) | 63–66 | 70–71 | Chinese is 7–10% cheaper |
| DeepSeek (`v4-flash`, `v4-pro`) | 61 | 69 | Chinese is 12% cheaper |
| Qwen (`plus`, `max`) | 69 | 69 | Tie |

Japanese is the most expensive of the three nearly everywhere — 117 tokens for 148 characters on GPT, 103 on Qwen, 95 on DeepSeek — except on Gemini, where it is only 76, close to its English count. Japanese clients running GPT-family models are paying roughly 70% more input tokens than an English client for the same paragraph.

## Finding 4: identical price per token, 1.8× the real cost

`gpt-4o-mini` and `gpt-5.4-mini`'s cousin `gpt-oss-120b` share the same input price on this gateway: **$0.12 per million tokens**. But 1,000 Chinese characters are 759 tokens on `gpt-4o-mini` and 1,352 on `gpt-oss-120b` — the same text costs **$0.00009** versus **$0.00016**. A per-token price table cannot see that; a per-character one can.

The full spread across these eleven models is 80×, from $0.00006 (`qwen-plus`) to $0.0048 (`gpt-6.3-astra`) per 1,000 Chinese characters. That ordering is short-lived — prices and channels move weekly — but the method isn't.

## Measure your own text in three requests

```python
import requests
txt = open("sample.txt").read()
H = {"Authorization": "Bearer " + key}
def toks(t):
    r = requests.post("https://api.poixe.com/v1/chat/completions", headers=H,
        json={"model": m, "messages": [{"role": "user", "content": t}], "max_tokens": 8, "temperature": 0})
    return r.json()["usage"]["prompt_tokens"]
overhead = toks("a") - 1
content  = toks(txt) - overhead          # what your text actually costs per request
per_char = content / len(txt)
cost_1000 = per_char * 1000 / 1e6 * price_in   # price_in = effective $/M input
print(m, overhead, content, round(per_char, 3), round(cost_1000, 5))
```

Run that once per candidate model on a real sample of your own data. Newer GPT models need `max_completion_tokens` instead of `max_tokens`, and Claude's own count endpoint is a separate story.

## Limits of this test

One paragraph, one language triple, one request per cell, `max_tokens: 16` so the completion side stays tiny and out of the comparison. English length is fixed by content, not by word count, and a different register would shift every ratio a little. Chat-template overheads are measured per model on this gateway on this date; a provider swap on the same model ID can change them. What is not an artifact: the 1–83 range, the 23% Chinese gap between vendors, and the fact that two models at the same $/M price can differ by 78% in what they charge you for the same page of text.

## Sources

- Own measurements, 11 models × 4 requests (zh, en, ja, `a`) to `https://api.poixe.com/v1/chat/completions`, 2026-12-27 01:50–02:20 CST
- `https://api.poixe.com/v1/models` — 188 model IDs, 2026-12-27
- `https://backend.poixe.com/api/tool/price_v2` — input prices with the 0.8 multiplier, 2026-12-27
- [Poixe Docs — Pricing](https://docs.poixe.com/en/docs/models-pricing/pricing)
- [poixe.com/pricing](https://poixe.com/pricing) — 8折, $5 minimum top-up
