---
title: "Reasoning tokens were 79–98% of the bill: what 7 models charged for one prompt (December 2026)"
pubDatetime: 2026-12-26T10:20:00Z
modDatetime: 2026-12-26T10:20:00Z
description: "One Python puzzle, seven models, one API key: measured reasoning_tokens, billed output tokens and real cost per answer on Poixe AI at 8.0 折 — plus why max_tokens did not cap the thinking, and how to cap it properly."
tags: [reasoning-tokens, api-cost, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/reasoning-tokens-cost-per-answer-cover.png"
---

![Poixe Docs Model Pricing page showing the three billing steps](../../../assets/images/blog/reasoning-tokens-cost-per-answer-cover.png)

*Screenshot: docs.poixe.com/en/docs/models-pricing/pricing, 2026-12-26 — official cost, then discount, then balance.*

The line on your API bill is not the answer you read. It is the whole chain of thought that came before it, billed at the output rate.

To see how big that gap really is, I sent the **same short prompt** to seven models through one Poixe AI key on **December 26, 2026 (18:05–18:15 CST)**, read the `usage` block of every response, and converted the tokens into dollars using Poixe's 8.0 折 prices from the same day. Reasoning tokens accounted for **78.8% to 98.3%** of the billed completion tokens. On one model the ratio was **40×** the cost of the visible answer.

## The test

```
What exact output does this Python 3.12 program print? Answer with the output only, no explanation.

def f(a, b=[]):
    b.append(a)
    return b

print(f(1), f(1, []), f(2))
```

- Endpoint: `POST https://api.poixe.com/v1/chat/completions`, non-streaming, one request per model.
- Cap: `max_completion_tokens: 1500` (except `gpt-5.6-luna`, see below — it rejects `max_tokens` but accepts this one).
- Cost formula: `prompt_tokens × discounted input price + completion_tokens × discounted output price`, prices pulled from Poixe's pricing backend on 2026-12-26.
- Reasoning tokens read from `usage.completion_tokens_details.reasoning_tokens`.

## One prompt, seven bills

| Model | Prompt tok | Completion tok | Reasoning tok | Reasoning share | Cost per answer | Answer right? |
|---|---|---|---|---|---|---|
| gpt-6.3-astra | 59 | 85 | 67 | 78.8% | $0.0031 | no |
| gpt-6.2-sol | 59 | 121 | 100 | 82.6% | $0.0011 | yes |
| gpt-5.6-luna | 59 | 95 | 77 | 81.1% | $0.0001 | no |
| gemini-4-neon | 94 | 582 | not reported | — | $0.0072 | yes |
| deepseek-v4-pro | 137 | 326 | 313 | 96.0% | $0.0012 | no |
| deepseek-v4-flash | 84 | 201 | 185 | 92.0% | $0.0002 | yes |
| qwen3-32b | 62 | 758 | 745 | 98.3% | $0.0017 | no |

If only the answer had been billed, the same requests would have cost $0.00095 on `gpt-6.3-astra` (3.3× less), $0.00026 on `gpt-6.2-sol` (4.1× less), $0.00019 on `deepseek-v4-pro` (6.3× less) and $0.00004 on `qwen3-32b` (**40× less**). Think of the difference as the price of the invisible half of the response.

`qwen3-32b` is the one number to double-check before quoting: Poixe's price table carries a "thinking 模式" row for it at $2.74/M output against a standard row of $1.10/M. The $0.0017 above uses the thinking row at 8.0 折 ($2.192/M); billed on the standard row it would be $0.00068. Either way, 745 of its 758 output tokens were reasoning.

## The correct answer is a trap, and thinking did not help

Run it locally and Python prints:

```
[1, 2] [1] [1, 2]
```

That is not a typo. The first and third calls share the same default list object, so `print` shows `[1, 2]` for both by the time it formats the output; only the middle call passes its own `[]`.

- **Right:** `gpt-6.2-sol`, `gemini-4-neon`, `deepseek-v4-flash`.
- **Wrong** (`[1] [1] [1, 2]` — the intuitive answer): `gpt-6.3-astra`, `gpt-5.6-luna`, `deepseek-v4-pro`, `qwen3-32b`.

So the two models with the largest reasoning share (98.3% and 96.0%) both answered wrong, and the cheapest correct answer came from `deepseek-v4-flash` at $0.0002. Two OpenAI models, same prompt, opposite outcomes: `gpt-6.3-astra` spent 67 reasoning tokens to get it wrong, `gpt-6.2-sol` spent 100 and got it right. More thinking tokens buys more compute, not accuracy.

## Where the think tokens hide — and where they don't show

Five of the seven responses exposed `usage.completion_tokens_details.reasoning_tokens`. `gemini-4-neon` did not return that field at all: 582 output tokens for a 12-token answer, with no breakdown and no `reasoning_content` in the message. The only place you will see that overhead is the completion total.

Poixe's own log page does not break it down either. The [View Logs](https://docs.poixe.com/en/docs/dashboard/logs) docs list **token counts: prompt, completion, cache** — no reasoning line — and logs are only kept for **3 days**, rolling. So if you want per-request thinking cost, capture `usage` in your own client and store it.

![Poixe Docs View Logs page listing the fields kept per request](../../../assets/images/blog/reasoning-tokens-cost-per-answer-2.png)

*Screenshot: docs.poixe.com/en/docs/dashboard/logs, 2026-12-26 — prompt, completion and cache counts; logs kept 3 days.*

## How to actually cap thinking tokens

### `max_tokens` is not `max_completion_tokens`

Sending `max_tokens` to a reasoning model can fail outright. `gpt-5.6-luna` returned HTTP 400 in 0.76s:

```
Unsupported parameter: 'max_tokens' is not supported with this model.
Use 'max_completion_tokens' instead.
```

Switching the field name was the whole fix — the same model then answered normally (95 completion tokens).

### On Qwen, the wrong field was silently ignored

With `max_tokens: 64`, `qwen3-32b` did not cap anything: it returned **2,848 completion tokens** (2,835 of them reasoning) over **49.88 s** and `finish_reason: stop`. The same model with `max_completion_tokens: 64` was cut at exactly 64 tokens with `reasoning_tokens: 0` and an empty answer.

### A too-small cap buys you nothing

| Model | Cap sent | Result | Wall time |
|---|---|---|---|
| qwen3-32b | `max_tokens: 64` | 2,848 tokens, answer returned | 49.88 s |
| qwen3-32b | `max_completion_tokens: 64` | 64 tokens, empty answer | 3.31 s |
| deepseek-v4-flash | `max_tokens: 64` | 64 tokens, all reasoning, `finish=length`, empty answer | 1.23 s |
| gemini-4-neon | `max_tokens: 64` | 64 tokens, empty answer, `finish=length` | 3.58 s |

You pay for the 64 tokens and get no text. Budget at least ~1,000 completion tokens for any prompt that needs thinking, or route short lookups to a non-thinking model.

### `reasoning_effort` barely moves the needle on an easy prompt

| Model | `reasoning_effort: low` | `high` |
|---|---|---|
| gpt-6.3-astra | 63 reasoning tokens, 81 completion, 2.85 s | 80 reasoning, 98 completion, 3.45 s |
| gpt-6.2-sol | 69 reasoning tokens, 87 completion, 2.96 s | 68 reasoning, 86 completion, 2.88 s |

On `gpt-6.2-sol` the two settings were indistinguishable, and both got the answer wrong. Treat effort settings as a soft dial, not a cost cap — the hard cap is `max_completion_tokens`.

## The hole in the table: four 503s

Claude and Kimi could not be measured. Between 18:05 and 18:15 CST, `claude-sonnet-5-6`, `claude-opus-5-6`, `claude-haiku-5-5` and `kimi-k2.7-code` all returned **503 model_overloaded**, and a retry 10 seconds later returned 503 again for all four. That is Poixe's own capacity error, not an upstream one, and the body links to a documentation page that 404s — the working page is [Model Overloaded](https://docs.poixe.com/en/api-reference/introduction/errors/common/model-overloaded) (the link in the error drops the "d"). For reference, discounted Claude prices on the same day: Sonnet 5.6 $1.60/M in and $8.00/M out, Opus 5.6 $3.20/$16.00, Haiku 5.5 $0.08/$0.40 — so a Claude answer can easily cost more per call than everything else on this table.

## Discounted prices used (2026-12-26, 8.0 折)

| Model | Official in / out per 1M | Poixe 8 折 |
|---|---|---|
| gpt-6.3-astra | $8.00 / $40.00 | $6.40 / $32.00 |
| gpt-6.2-sol | $2.00 / $10.00 | $1.60 / $8.00 |
| gpt-5.6-luna | $0.20 / $1.20 | $0.16 / $0.96 |
| gemini-4-neon | $3.00 / $15.00 | $2.40 / $12.00 |
| deepseek-v4-pro | $1.3433 / $4.0299 | $1.0746 / $3.2239 |
| deepseek-v4-flash | $0.2985 / $1.1940 | $0.2388 / $0.9552 |
| qwen3-32b | $0.27 / $1.10 (thinking row $2.74) | $0.216 / $0.88 (thinking $2.192) |

## TL;DR

| Question | Answer |
|---|---|
| How much of the bill is thinking? | 78.8%–98.3% of completion tokens on 6 of 7 models |
| Cost of one short answer | $0.0001 to $0.0072 depending on the model |
| Does more thinking mean better answers? | No — the two highest-share models got the trick question wrong |
| Is `reasoning_effort` a cost control? | No, it moved 63→80 tokens on one model and 69→68 on another |
| Real cost control | `max_completion_tokens` ≥ ~1,000, not `max_tokens` |
| Where to audit it | `usage.completion_tokens_details.reasoning_tokens` — Poixe logs show prompt/completion/cache only, kept 3 days |

## Sources

- Poixe Docs — Model Pricing (official cost → platform discount → balance; 8.0 折 example): https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe Docs — View Logs (fields kept: prompt, completion, cache; 3-day retention): https://docs.poixe.com/en/docs/dashboard/logs
- Poixe Docs — Model Overloaded (503 `model_overloaded`, retry / switch model / default route): https://docs.poixe.com/en/api-reference/introduction/errors/common/model-overloaded
- Poixe AI pricing page (8.0 折 rows, snapshot 2026-12-26): https://poixe.com/pricing
- OpenAI — Reasoning guide (`reasoning_effort`, reasoning token accounting): https://developers.openai.com/api/docs/guides/reasoning
- Anthropic — Extended thinking (thinking tokens billed as output tokens): https://platform.claude.com/docs/en/build-with-claude/extended-thinking
- Anthropic — Pricing (Claude Sonnet 5.6, Opus 5.6, Haiku 5.5 list prices): https://platform.claude.com/docs/en/about-claude/pricing
- Poixe AI live model list (188 IDs, fetched 2026-12-26): https://api.poixe.com/v1/models
