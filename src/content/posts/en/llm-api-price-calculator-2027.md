---
title: "LLM API price calculator: monthly bills for 13 models at 20% off list (January 2027)"
pubDatetime: 2026-12-29T13:20:00Z
modDatetime: 2026-12-29T13:20:00Z
description: "A working LLM API price calculator: 13 models' list and Poixe prices per million tokens, three real workloads (chatbot, coding agent, batch summariser), and the monthly bill each one produces. Plus a 30-line script you can run against your own token counts."
tags: [llm-api-pricing, api-gateway, cost, claude, deepseek]
draft: false
ogImage: "../../../assets/images/blog/llm-api-price-calculator-2027-cover.png"
---

![Poixe docs: how each request is billed in three steps, with the $1 to $0.8 example](../../../assets/images/blog/llm-api-price-calculator-2027-cover.png)

*Poixe's billing docs: official cost first, then the platform discount, then the deduction. Screenshot by the author, 2026-12-29.*

Price lists answer the wrong question. "$0.30 in / $1.20 out" does not tell you whether your side project costs $5 a month or $400 a month. So here is a calculator: the real prices of 13 models, three named workloads with concrete token counts, and the monthly bill that falls out — all at Poixe's 20% discount, checked against `price_v2` on December 29, 2026.

## The formula

For every model in this table:

```
monthly cost = (fresh_in × input_price
              + cached_in × cache_price
              + out × output_price) / 1,000,000
              × 0.8   (Poixe platform discount)
```

Poixe takes the vendor's official per-token price, multiplies by the platform discount, and deducts that from the balance — that is the order its [pricing docs](https://docs.poixe.com/en/docs/models-pricing/pricing) describe. So the "Poixe" column below is list × 0.8, and the "list" column is what the same traffic costs at official rates.

## Prices per million tokens

![Poixe pricing page showing 8.0 discount badges and struck-through list prices](../../../assets/images/blog/llm-api-price-calculator-2027-2.png)

*The source of the 0.8 figure: the Claude tab of Poixe's pricing page, with the list price struck through next to the discounted price and an 8.0 discount badge. Screenshot by the author, 2026-12-29.*

| Model | List in / out | Poixe in / out | Poixe cached in |
| :--- | ---: | ---: | ---: |
| `claude-opus-5-6` | $4.00 / $20.00 | $3.20 / $16.00 | $0.16 |
| `claude-sonnet-5-6` | $2.00 / $10.00 | $1.60 / $8.00 | $0.08 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 | $0.32 |
| `gpt-6-sol` | $2.00 / $10.00 | $1.60 / $8.00 | $0.16 |
| `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |
| `gemini-4-neon` | $3.00 / $15.00 | $2.40 / $12.00 | $0.12 |
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 | $0.06 |
| `gemini-3.8-flash` | $0.75 / $3.75 | $0.60 / $3.00 | $0.06 |
| `deepseek-v4-flash` | $0.2985 / $1.1940 | $0.2388 / $0.9552 | $0.0048 |
| `kimi-k3` | $2.94 / $14.71 | $2.352 / $11.768 | $0.232 |
| `grok-4.7` | $2.00 / $6.00 | $1.60 / $4.80 | $0.40 |
| `kimi-k2.7-code` | $0.96 / $3.97 | $0.768 / $3.176 | $0.152 |

## The three workloads

| Workload | Volume per month | Input | Cached part | Output |
| :--- | :--- | ---: | ---: | ---: |
| Support chatbot | 25,000 requests (1,200 in, 320 out) | 30M | 3M (10%) | 8M |
| One coding agent | 6,000 requests (26.7K in, 1K out) | 160M | 120M (75%) | 6M |
| Batch summariser | 1,600 documents (12.5K in, 1.25K out) | 20M | — | 2M |

The coding-agent row is the one people underestimate: 200 requests a day at 75% cache hits still bills 40M fresh input tokens a month, because every tool call resends the system prompt and the file context.

## The monthly bill

Poixe prices, after the 0.8 discount:

| Model | Chatbot | Coding agent | Batch |
| :--- | ---: | ---: | ---: |
| `claude-opus-5-6` | $214.88 | $243.20 | $96.00 |
| `claude-sonnet-5-6` | $107.44 | $121.60 | $48.00 |
| `claude-haiku-5-5` | $5.38 | $6.56 | $2.40 |
| `gpt-6.3-astra` | $429.76 | $486.40 | $192.00 |
| `gpt-6-sol` | $107.68 | $131.20 | $48.00 |
| `gpt-6-luna` | $5.38 | $6.56 | $2.40 |
| `gemini-4-neon` | $161.16 | $182.40 | $72.00 |
| `gemini-helium` | $80.58 | $91.20 | $36.00 |
| `gemini-3.8-flash` | $40.38 | $49.20 | $18.00 |
| `deepseek-v4-flash` | $14.10 | $15.86 | $6.69 |
| `kimi-k3` | $158.34 | $192.53 | $70.58 |
| `grok-4.7` | $82.80 | $140.80 | $41.60 |
| `kimi-k2.7-code` | $46.60 | $68.02 | $21.71 |

At list price the same workloads cost 25% more across the board — $537.20 instead of $429.76 for the chatbot on Astra, $304 instead of $243.20 for the coding agent on Opus 5.6.

## What the numbers say

- **The coding agent is not the nightmare, the model is.** The same 6,000 requests cost $486.40 on `gpt-6.3-astra`, $121.60 on `claude-sonnet-5-6`, and $15.86 on `deepseek-v4-flash` — a 30× spread for identical token counts.
- **The cheap tier really is cheap.** `gpt-6-luna` and `claude-haiku-5-5` land at $5.38 for a 25,000-request chatbot and $6.56 for the coding agent. The per-request number is the one to remember: $0.0011 against $0.0203 for Sonnet and $0.0811 for Astra.
- **Cache hits earn their keep on a coding agent.** On `claude-sonnet-5-6`, the 120M cached tokens cost $9.60 and the 40M fresh tokens cost $64.00. Turn caching off and the same month is $304 instead of $121.60 — the cache line is 2.5× of that bill.
- **Batch work is linear and boring** — $2.40 to $192 depending on the model. Nobody should be running batch summaries on a $8/$40 model.

## The script

Save this as `cost.py` and feed it your own `usage` objects:

```python
PRICES = {  # per million tokens: input, cached_input, output (Poixe, after 0.8)
  "claude-sonnet-5-6": (1.60, 0.08, 8.00),
  "gpt-6.3-astra":     (6.40, 0.32, 32.00),
  "deepseek-v4-flash": (0.2388, 0.0048, 0.9552),
  "gemini-3.8-flash":  (0.60, 0.06, 3.00),
}

def cost(model, usage):
    pin, pcache, pout = PRICES[model]
    fresh = usage["prompt_tokens"] - usage.get("cached_tokens", 0)
    return (fresh * pin
            + usage.get("cached_tokens", 0) * pcache
            + usage["completion_tokens"] * pout) / 1_000_000

# usage comes straight from the response:
# r = resp.json()["usage"]
# cost("claude-sonnet-5-6", {"prompt_tokens": r["prompt_tokens"],
#      "completion_tokens": r["completion_tokens"],
#      "cached_tokens": r.get("prompt_tokens_details", {}).get("cached_tokens", 0)})
```

Log every response's `usage` and sum it; the estimate in the table above stops being an estimate the moment real traffic replaces the assumptions.

## Three ways this table will be wrong next month

**Gemini 3.8 Flash doubles on January 1.** Google's paid list for `gemini-3.8-flash` goes from $0.75/$3.75 to $1.50/$7.50 across Standard, Batch, Flex and Priority. Poixe's `price_v2` still showed the old $0.75/$3.75 on December 29, so the $40.38 / $49.20 in this table is a December number; if the 0.8 discount follows the new list, the same traffic is $80.76 on the chatbot workload. Re-check the row before you budget January on it.

**DeepSeek's off-peak hours beat a flat discount.** Official DeepSeek pricing is $0.15/$0.60 off-peak and $0.30/$1.20 at peak, and Poixe's list for `deepseek-v4-flash` sits at the peak rate ($0.2985/$1.1940). Off-peak direct is therefore cheaper than Poixe's $0.2388/$0.9552 — the 20% discount wins at peak, loses outside it.

**Cache price is not always a cache price.** Cached tokens only bill at the cache rate when the prefix is byte-identical and long enough for the vendor to cache it; a rotating system prompt or a timestamp in the first line turns every "cached" token into fresh input. Some models in the catalog have no cache price at all (Qwen), where we billed cached tokens at the input rate.

## Sources

- Poixe docs, Model Pricing — https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe pricing page (8.0 discount badges) — https://poixe.com/pricing
- `GET https://backend.poixe.com/api/tool/price_v2` (per-model `price_config` and `level_config`), checked 2026-12-29
- `GET https://api.poixe.com/v1/models` (188 IDs), checked 2026-12-29
- Google Gemini API pricing (Gemini 3.8 Flash doubling on 2027-01-01) — https://ai.google.dev/gemini-api/docs/pricing
- DeepSeek models & pricing (off-peak half price) — https://api-docs.deepseek.com/quick_start/pricing
