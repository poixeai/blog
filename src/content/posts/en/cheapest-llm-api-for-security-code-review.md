---
title: "Cheapest LLM API for security code review: Ramp's $1,000 bug hunt, recalculated at 20% off list (December 2026)"
pubDatetime: 2026-12-31T12:15:00Z
modDatetime: 2026-12-31T12:15:00Z
description: "Ramp gave three models $1,000 of tokens each to scan one critical-infrastructure repository: DeepSeek flagged 34 vulnerabilities, GPT-6.3 Astra 10, Claude Mythos 8 — and both frontier models ran out of budget first. Here is the cost per flagged bug, the per-token prices behind it (DeepSeek is 27x cheaper on input, 33x on output), and what the same $1,000 buys on an 8折 relay."
tags: [llm-api, pricing, security, deepseek, claude]
draft: false
ogImage: "../../../assets/images/blog/cheapest-llm-api-for-security-code-review-cover.png"
---

![Ramp's chart: given a $1,000 token budget, DeepSeek flagged 34 vulnerabilities, GPT Astra 10 and Claude Mythos 8](../../../assets/images/blog/cheapest-llm-api-for-security-code-review-cover.png)

*Ramp Economics Lab, December 21, 2026: "Given $1,000, cheap AI models outperform the frontier on cybersecurity."*

Ramp's economics lab published a note on **December 21, 2026** that turned into a wider story on December 29–30, when Yahoo Finance and others picked it up: give three models the same **$1,000 token budget** and point them at one critical-infrastructure code repository, and the cheap open-weight model finds more than three times as many potential vulnerabilities as the frontier ones — partly because the frontier ones **run out of budget before they finish**.

If you are picking an API for security code review, the useful part is not the headline, it's the price per flagged issue. So here is the arithmetic, the token prices behind it, and what the same money buys on an 8折 (20%-off) relay such as Poixe AI.

## What Ramp actually ran

- Three models, **$1,000 each**, the same internal repository, the same task: scan for vulnerabilities.
- The report names them **DeepSeek**, **OpenAI's ChatGPT Astra** and **Anthropic's Claude Mythos**. It does **not** name version numbers, system prompts, run dates or tool sandboxes.
- Result: **DeepSeek 34**, **Astra 10**, **Mythos 8** potential vulnerabilities. Ramp says DeepSeek also found more high-severity issues, and that both frontier models ran out of budget before completing the task.
- Ramp's own caveat, in the second paragraph: "OpenAI and Anthropic's frontier models are still the best models for cybersecurity. But for companies operating on a fixed budget, open-source models work better." The DeepSeek they used was hosted entirely on US servers with limits on which tools it could call.

![The Ramp Economics Lab note as published on December 21, 2026: three models, $1,000 each, one critical infrastructure repository](../../../assets/images/blog/cheapest-llm-api-for-security-code-review-2.png)

*The note's bylines: Ara Kharazian (Lead Economist) and Eli Block (CISO). Screenshot taken 2026-12-31.*

## The arithmetic: cost per flagged vulnerability

| Model | Potential vulnerabilities flagged | $1,000 ÷ flags (list) | Same budget at Poixe 8折 |
|---|---:|---:|---:|
| DeepSeek | 34 | $29.41 | $23.53 |
| OpenAI Astra | 10 | $100.00 | $80.00 |
| Claude Mythos | 8 | $125.00 | $100.00 |

Those are **upper bounds**: if a model did not spend its whole $1,000, its real cost per flag is lower, and Ramp did not publish the remaining balances. The ratio is what matters: **4.25x** cheaper per flag than Claude Mythos and **3.4x** cheaper than Astra, before any discount.

## Why the gap is that wide: 27x on input, 33x on output

The budget buys tokens, not answers. On Poixe's price table and the vendors' own list prices (checked 2026-12-31), the token gap is bigger than the flag gap:

| Model (Poixe ID) | List price in / cache / out per 1M | 8折: in / cache / out |
|---|---|---|
| `deepseek-flash` (V4.1-Flash-1214), peak | $0.2985 / $0.0060 / $1.194 | $0.2388 / $0.0048 / $0.9552 |
| `deepseek-flash`, off-peak | $0.1493 / $0.0030 / $0.597 | $0.1194 / $0.0024 / $0.4776 |
| `gpt-6.3-astra` (≤272K context) | $8.00 / $0.40 / $40.00 | $6.40 / $0.32 / $32.00 |
| `gpt-6.3-astra` (>272K context) | $16.00 / $0.80 / $60.00 | $12.80 / $0.64 / $48.00 |
| `claude-mythos-5` | $10.00 / $1.00 / $50.00 | $8.00 / $0.80 / $40.00 |
| `claude-mythos-5-1` | $10.00 / $0.25 / $50.00 | $8.00 / $0.20 / $40.00 |
| `claude-fable-5-2` | $8.00 / $0.20 / $40.00 | $6.40 / $0.16 / $32.00 |
| `claude-opus-5-6` | $4.00 / $0.20 / $20.00 | $3.20 / $0.16 / $16.00 |

At list prices, **$1 buys 3.35 million input tokens of `deepseek-flash` or 125,000 of `gpt-6.3-astra`** — 26.8x more. On output it is **33.5x**. DeepSeek's own pricing page confirms `deepseek-flash` is served by V4.1-Flash-1214 at $0.30 / $0.006 cache hit / $1.20 per million, with **off-peak rates at half** (peak is 01:00–04:00 and 06:00–10:00 UTC, Monday to Friday — Beijing 9–12 and 14–18). A scanning agent that runs overnight in Asia gets the cheaper column automatically.

Cache reads matter just as much in an agent loop that re-reads the same files: $0.006 vs $0.40 is a **67x** difference on cached input.

## What an 8折 relay changes

On Poixe, the default channel's `level_config` is `{"2000": 0.8}`, i.e. 20% off the listed price — the same discount applies to cache reads and writes. In practice:

- A **$1,000 budget buys $1,250 of list-priced usage** (25% more tokens at the same model).
- $1,000 of list-priced work costs **$800**.
- The per-flag numbers in the first table drop by 20% (last column), keeping the same 3.4x–4.25x ratio.
- Anthropic-style relayed IDs are not all priced the same: `claude-mythos-5` reads cache at $1.00 while `claude-mythos-5-1` reads it at $0.25 — for an agent that repeats context, the `-5-1` ID is the cheaper pick on the same model family.

## The parts the headline leaves out

- **Counts are "potential" vulnerabilities.** Ramp published no false-positive rate, no confirmed-bug count, and no overlap analysis between what the three models flagged. A model that flags more candidates is not automatically more accurate.
- **One repository.** Its size and language were not disclosed, and the three runs were not described as identical system prompts with identical tools.
- **The DeepSeek number is a US-hosted deployment** with restricted tools. Ramp says that setup "comes with additional costs and technical overhead and may not work for everyone" — the $1,000 sticker is not the full cost of an in-house alternative.
- **The note has a thesis.** Ramp's authors conclude that open models act as "an effective cap on what frontier model companies can charge". That is an argument about AI spending, and it is disclosed in the piece.
- **Version drift.** Ramp did not name its Astra or Mythos build; the closest current IDs on Poixe are `gpt-6.3-astra` and `claude-mythos-5` / `claude-mythos-5-1` (Anthropic's security-focused line).

## If you want to re-run the loop

Poixe exposes 188 model IDs (checked 2026-12-31) on one key: Chat Completions at `https://api.poixe.com/v1/chat/completions`, Responses at `/v1/responses`, and Anthropic Messages at `https://api.poixe.com` (no `/v1`). Minimum top-up is $5, the free-model page advertises more than half the catalogue, and requests time out at 120 seconds — so a single scan turn should be a bounded tool call, not a 30-minute monologue.

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"deepseek-flash","messages":[{"role":"user","content":"Review this diff for vulnerabilities: ..."}]}'
```

Switch `model` to `claude-mythos-5-1` or `gpt-6.3-astra` and re-run the same prompt to get your own per-flag cost, instead of trusting anyone's $1,000.

## Sources

- Ramp Economics Lab, [Cheap, open-source models are a cost-effective option for enterprise cybersecurity](https://ramp.com/data/open-source-models-for-enterprise-cybersecurity) (December 21, 2026; Ara Kharazian and Eli Block)
- Yahoo Finance, [DeepSeek beat OpenAI and Anthropic in a $1,000 test](https://finance.yahoo.com/markets/article/deepseek-beat-openai-and-anthropic-in-a-1000-test-heres-what-one-economist-says-that-means-for-the-ai-trade-190348771.html) (December 29, 2026)
- LLMs Blog, [Ramp Gave Three Models $1,000 to Hunt Bugs and DeepSeek Found the Most](https://www.llms.blog/posts/ramp-gave-three-models-1-000-to-hunt-bugs-and-deepseek-found-the-most) (per-flag arithmetic and caveats)
- DeepSeek, [Models & Pricing](https://api-docs.deepseek.com/quick_start/pricing) (V4.1-Flash-1214 prices, peak windows, checked 2026-12-31)
- Poixe AI, [`/v1/models`](https://api.poixe.com/v1/models) and the price table behind [poixe.com/pricing](https://poixe.com/pricing) (188 IDs and 8折 levels checked 2026-12-31)
- Anthropic and OpenAI list prices as reflected in the Poixe price table on 2026-12-31
