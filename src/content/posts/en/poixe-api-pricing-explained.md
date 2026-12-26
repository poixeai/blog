---
title: "Poixe API pricing explained: the 0.8 multiplier, cache-write surcharges and a 15-line cost script (December 2026)"
pubDatetime: 2026-12-26T16:12:00Z
modDatetime: 2026-12-26T16:12:00Z
description: "Poixe API pricing is list price × 0.8 — until cache writes (1.25× input), GPT-6.x above 272K tokens (2× input) or Claude Haiku 5.5 above 100K (5×) enter the bill. The public price_v2 JSON has all 188 models; here is how to read it, why usage.cost is not your bill, and a 15-line script that computes a real request."
tags: [api-pricing, api-relay, cache, testing]
draft: false
ogImage: "../../../assets/images/blog/poixe-api-pricing-explained-cover.png"
---

![Poixe Docs: Model Pricing — calculate official cost, apply platform discount, deduct from balance](../../../assets/images/blog/poixe-api-pricing-explained-cover.png)

*Poixe Docs' Model Pricing page (screenshot 2026-12-27): official cost first, platform discount second, balance deduction third.*

"Everything on Poixe AI is official list × 0.8" is the short version, and for the base input and output rates of all 188 models it is accurate. It is also incomplete. On a Claude Code-style turn, the biggest line on the bill is usually the **cache write**, which costs more than fresh input. On a long prompt, GPT-6.x prices double. And the `usage.cost` field returned by the API is the official price, not what gets deducted.

On December 27 I read Poixe's public price feed, checked it against the docs, and called three Claude models through `https://api.poixe.com/v1/messages` to see what the response actually reports.

## What the docs say

Poixe's Model Pricing page describes three steps: calculate the official cost from the provider's price, apply the platform discount, then deduct the discounted amount. Its example: $1 of list usage becomes $0.80. The same page notes that the old "Level" system was abolished on December 8, 2026 and replaced with one platform discount, and that a model name can be served by several upstream providers whose standard prices differ.

What the page does not enumerate is the extra rows — cache writes, long-context tiers, speed tiers — that decide the final number.

## The price feed: 1,389 entries, 188 on the default route

`GET https://backend.poixe.com/api/tool/price_v2` needs no authentication. On 2026-12-27 it returned 394,829 bytes: 8 vendors (chatgpt, claude, deepseek, doubao, gemini, grok, kimi, qwen), 23 channel names and 1,389 model entries. The `default` route holds **188** — the same count as `GET /v1/models` that day (chatgpt 75, claude 28, qwen 25, gemini 23, grok 17, doubao 12, kimi 5, deepseek 3).

Each node carries three fields:

```json
"gpt-6.3-astra": {
  "price_config": {"input":8,"cache":0.4,"cache_write":10,"cache_write_12h":20,"output":40},
  "level_config": {"2000":0.8},
  "billing": {"rows":[{"condition":"标准","components":[{"name":"输入","price":8}, ...]}, ...]}
}
```

All 188 default entries carry exactly `{"2000": 0.8}`. The `2000` key is a leftover from the abolished level system, not a spending threshold — the value is today's multiplier. Two cautions: the feed also includes internal channels (some show 0.6 or 1.0, several backup channels show 0 — none of the default entries is 0), so do not read a 0 as "free model"; and specifying a provider prefix selects a channel with its own pricing.

## After the 0.8: dollars per 1M tokens

| Model (default route) | List in / cache / out | After ×0.8 |
|---|---|---|
| gpt-6.3-astra | 8 / 0.4 / 40 | 6.40 / 0.32 / 32.00 |
| gpt-6.2-sol | 2 / 0.1 / 10 | 1.60 / 0.08 / 8.00 |
| gpt-5.4-mini | 0.75 / 0.075 / 4.5 | 0.60 / 0.06 / 3.60 |
| claude-opus-5-6 | 4 / 0.2 / 20 | 3.20 / 0.16 / 16.00 |
| claude-sonnet-5-6 | 2 / 0.1 / 10 | 1.60 / 0.08 / 8.00 |
| claude-haiku-5-5 | 0.1 / 0.01 / 0.5 | 0.08 / 0.008 / 0.40 |
| gemini-helium | 1.5 / 0.075 / 7.5 | 1.20 / 0.06 / 6.00 |
| grok-4.7 | 2 / 0.5 / 6 | 1.60 / 0.40 / 4.80 |
| deepseek-v4-flash (peak) | 0.2985 / 0.0060 / 1.194 | 0.2388 / 0.0048 / 0.9552 |

DeepSeek's decimals come straight from the feed. It also has a second row: off-peak (including weekends) is half price — today is Sunday, so that row applies. The 0.8 applies to cache prices too, as the docs' cache page says.

![Poixe Docs: Cache Hit Differences — cache works per upstream account, so requests are pinned to one channel](../../../assets/images/blog/poixe-api-pricing-explained-2.png)

*Poixe Docs' Cache Hit Differences page (screenshot 2026-12-27): prompt cache works per upstream account, so the relay pins your requests to one channel; hits are billed at the provider's discounted cache price.*

## The rows that raise the bill

- **Cache writes cost more than input.** Claude: a 5-minute write is 1.25× input (Sonnet 5.6: 2.5), a 1-hour write 2× (4). GPT-6.3 Astra: 30-minute write 10 (1.25×), 12-hour write 20 (2.5×). GPT-6.2 Sol: 2.5 and 5.
- **Long prompts jump tiers.** GPT-6.x above 272,000 tokens: input 8→16, output 40→60; with Fast (×2) that is 32 and 120. Grok-4.7 above 200K: 2→4 and 6→12. Claude Haiku 5.5 above 100,000 tokens: 5× across the board (0.1→0.5, 0.5→2.5).
- **Speed tiers are multipliers on top.** gpt-5.4-mini Fast ×2, Flex ×0.5; gpt-6.2-sol Fast ×2, Ultrafast ×3; gpt-6.3-astra Fast ×2.

## A Claude Code turn, line by line

Assume `claude-sonnet-5-6` with 1,000 fresh input tokens, 20,000 cache-read tokens, 4,000 tokens written to the 5-minute cache, and 700 output tokens.

| Component | List cost | Share |
|---|---|---|
| Fresh input (1,000 × $2/M) | $0.0020 | 9.5% |
| Cache read (20,000 × $0.1/M) | $0.0020 | 9.5% |
| Cache write 5m (4,000 × $2.5/M) | $0.0100 | **47.6%** |
| Output (700 × $10/M) | $0.0070 | 33.3% |
| **Total** | **$0.0210** | after ×0.8: **$0.0168** |

Send the same 25,000 tokens with no caching at all and the list cost is $0.0570, or $0.0456 after the discount — 2.7× more. Re-reading 20,000 tokens from cache costs a fifth of writing them. Cache hits depend on Poixe's affinity routing; the docs say misses can still happen.

## `usage.cost` is not your bill

Calls on 2026-12-27 with `max_tokens: 20`, prompt "Reply with one word: yes":

| Model | Input | Output | `usage.cost` | List math |
|---|---|---|---|---|
| claude-sonnet-5-6 | 17 | 4 | 7.4e-05 | 17×$2 + 4×$10 = 7.4e-05 |
| claude-haiku-5-5 | 17 | 5 | 4.2e-06 | 17×$0.1 + 5×$0.5 = 4.2e-06 |
| claude-opus-5-6 | 17 | 5 | 1.68e-04 | 17×$4 + 5×$20 = 1.68e-04 |

Every returned cost equals list price exactly; discounted it would be 5.92e-05, 3.36e-06 and 1.34e-04. Chat Completions and Responses returned no cost field at all. Treat `usage.cost` as upstream official cost: multiply by 0.8 for an estimate, and reconcile against the billing page.

## A 15-line script

Tested with Node 26 on 2026-12-27 (behind a proxy, set `HTTPS_PROXY` and `NODE_USE_ENV_PROXY=1`):

```js
// node cost.mjs claude-sonnet-5-6 1000 20000 4000 700
const [model, fresh, read, write, out] = process.argv.slice(2).map((v, i) => (i ? Number(v) : v));
const data = await (await fetch('https://backend.poixe.com/api/tool/price_v2')).json();
const node = Object.values(data).map((v) => v.default?.[model]).find(Boolean);
if (!node) throw new Error('unknown model: ' + model);
const k = Object.values(node.level_config)[0]; // 0.8
const c = node.billing.rows[0].components;
const p = (key) => (c.find((x) => x.name.includes(key)) || {}).price || 0;
const usd = ((fresh * p('输入') + read * p('缓存读取') + write * p('缓存写入') + out * p('输出')) / 1e6) * k;
console.log(model, '$' + usd.toFixed(6), '(level x' + k + ')');
```

`node cost.mjs claude-sonnet-5-6 1000 20000 4000 700` prints `claude-sonnet-5-6 $0.016800 (level x0.8)`. It reads the first billing row (standard, 5m/30m cache write); switch to another row when your request uses Fast mode or passes the long-context threshold.

## Sources

- Poixe Docs, Model Pricing: https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe Docs, Cache Hit Differences: https://docs.poixe.com/en/api-reference/introduction/differences/cache
- Price feed: https://backend.poixe.com/api/tool/price_v2 (fetched 2026-12-27, 394,829 bytes)
- Model list: https://api.poixe.com/v1/models (188 IDs on 2026-12-27)
- Pricing page: https://poixe.com/pricing
