---
title: "\"Don't pay Claude API rates\" hit 745 points on HN: the math, and what a 20% discount changes (2026)"
pubDatetime: 2026-12-20T09:15:00Z
modDatetime: 2026-12-20T09:15:00Z
description: "A December 15 essay argued Anthropic's API is priced off the cost-intelligence frontier: Claude Fable 5.2 costs 4.3× GPT-6.3 Astra per task for +0.74 index points. The Hacker News thread reached 745 points. Here is what checks out against official price sheets, what the essay leaves out, and what a relay's 20% discount does — and does not — change."
tags: [claude, pricing, api-gateway, llm]
draft: false
ogImage: "../../../assets/images/blog/dont-pay-claude-api-rates-cover.png"
---

![Hacker News thread "Don't pay Claude API rates" with 745 points and a comment listing models by price and index score](../../../assets/images/blog/dont-pay-claude-api-rates-cover.png)

*The Hacker News thread on December 20, 2026: 745 points, 343 comments, and a top comment already sorting models by blended $/M.*

On December 15, 2026, Lukas Schwab published an essay titled [Don't Pay Claude API Rates](https://lukasschwab.me/blog/gen/dont-pay-claude-api-rates.html). Five days later its Hacker News thread had **745 points and 343 comments**. The argument is short: at equal capability, Anthropic's API is so much more expensive per task that paying list price looks like a mistake. That is a direct challenge to anyone who bills Claude tokens — including a relay. So we checked it.

## What the essay argues

- The measuring stick is Artificial Analysis's **Intelligence Index** plotted against the **cost to run** that evaluation — a cost-per-task view, not a price-per-token view.
- Only one Anthropic model sits on the dotted cost-intelligence frontier: **Claude Fable 5.2**, and only because it has the highest index score.
- Fable 5.2 buys **+0.74 index points over GPT-6.3 Astra for 4.3× the cost per task**.
- OpenAI and Anthropic charge the same per-token price for those two flagships right now — **$8 per 1M input, $40 per 1M output**. (The essay's text prints the pair as "$40/M input, $8/M output"; the official sheets read $8 in / $40 out.)
- So the gap comes from **tokens per task**: Claude models spend more tokens to finish the same work. The author says he dropped Claude from his benchmark for that reason.
- The HN discussion does the natural follow-up. One commenter, LeoPanthera, published tables of cheapest models per intelligence point from OpenRouter prices; two replies (pcthrowaway, iancarroll) point out that $/M output does not capture how many tokens a model needs to finish.

![Artificial Analysis Intelligence Index vs cost to run the index, December 2026](../../../assets/images/blog/dont-pay-claude-api-rates-2.png)

*The chart the essay starts from: Artificial Analysis Intelligence Index against the cost to run that index (artificialanalysis.ai, December 15, 2026).*

## What checks out

Anthropic's own pricing page, read on 2026-12-20, matches the essay's per-token numbers, and Poixe's price table lists the same figures as official prices:

| Model | Input / 1M | 5m cache write | Cache hit | Output / 1M |
|---|---|---|---|---|
| Claude Fable 5.2 | $8 | $10 | $0.20 | $40 |
| Claude Opus 5.5 | $4 | $5 | $0.20 | $20 |
| Claude Sonnet 5.5 | $2 | $2.50 | $0.10 | $10 |
| Claude Haiku 5.5, ≤100K prompt | $0.10 | $0.125 | $0.01 | $0.50 |
| Claude Haiku 5.5, >100K prompt | $0.50 | $0.625 | $0.05 | $2.50 |

There is also a footnote in Anthropic's own docs that supports the "tokens per task" point: Claude 4.7 and later models use a **newer tokenizer that produces about 30% more tokens for the same text**. A model can look identical on $/M and still land further right on the cost axis.

A fair caveat: the essay is arguing from one meta-benchmark, and it says so — a different index, it admits, could rank Anthropic differently. It also leans on the benchmark's own cost axis, which is a vendor-published estimate, not an invoice.

## What a relay's 8折 changes — and what it doesn't

Poixe bills the official price first, then applies a platform discount. On 2026-12-20 that discount is **8.0折 (× 0.8)** on paid models, $5 minimum top-up, 186 models on one key. Applied to the table above:

| Model | List in / out (per 1M) | Poixe in / out | Task: 1M in + 200K out (list → Poixe) |
|---|---|---|---|
| Claude Fable 5.2 | $8 / $40 | $6.40 / $32.00 | $16.00 → $12.80 |
| Claude Opus 5.5 | $4 / $20 | $3.20 / $16.00 | $8.00 → $6.40 |
| Claude Sonnet 5.5 | $2 / $10 | $1.60 / $8.00 | $4.00 → $3.20 |
| GPT-6.3 Astra | $8 / $40 | $6.40 / $32.00 | $16.00 → $12.80 |
| GPT-6.1 Terra | $1 / $5 | $0.80 / $4.00 | $2.00 → $1.60 |
| Gemini 4 Neon | $3 / $15 | $2.40 / $12.00 | $6.00 → $4.80 |
| Gemini 4 Carbon | $4 / $20 | $3.20 / $16.00 | $8.00 → $6.40 |
| Gemini Helium | $1.50 / $7.50 | $1.20 / $6.00 | $3.00 → $2.40 |
| DeepSeek V4.1 Flash | $0.2985 / $1.194 | $0.24 / $0.96 | $0.54 → $0.43 |

Two honest conclusions:

1. **A flat 20% does not move the frontier.** If the essay's 4.3× number is right, discounting both models by 20% leaves the ratio at 4.3×. A relay makes Claude cheaper in absolute dollars; it does not make Claude the cheapest model per task.
2. **The bigger lever is routing.** The same task on Gemini Helium costs one-fifth of Fable 5.2 per token ($1.20 vs $6.40 input, $6 vs $32 output); DeepSeek V4.1 Flash is about 1/27 the input price. Because all 186 models sit behind one key, moving a summarisation or extraction subtask off Fable costs nothing operationally — and that is the move the essay is actually recommending.

Disclosure: this blog is published by Poixe AI, a relay. The list prices and the essay's claims above are Anthropic's and the author's own published numbers; the 8折 is the only part that is ours.

## Test it on your own traffic

Don't compare $/M in a spreadsheet — compare tokens per task on your own prompts. Run the same 20 real tasks on two models, log `usage` output tokens for each, and multiply by the discounted price. The model that looks 2× cheaper per token can still cost 4× more per task.

Minimal call to compare on Poixe:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-fable-5-2","messages":[{"role":"user","content":"Refactor this function and explain the diff."}]}'
```

Swap `claude-fable-5-2` for `claude-sonnet-5-5`, `gemini-4-neon` or `gemini-helium` and compare the `usage` block, not just the answer.

## Sources

- [Don't Pay Claude API Rates](https://lukasschwab.me/blog/gen/dont-pay-claude-api-rates.html) — Lukas Schwab, December 15, 2026
- [Hacker News thread 50971112](https://news.ycombinator.com/item?id=50971112) — 745 points, 343 comments as of December 20, 2026
- [Anthropic — Pricing](https://platform.claude.com/docs/en/about-claude/pricing) — checked 2026-12-20
- [Artificial Analysis — Intelligence Index](https://artificialanalysis.ai/evaluations/artificial-analysis-intelligence-index)
- [Poixe Docs — Model Pricing](https://docs.poixe.com/en/docs/models-pricing/pricing)
- Poixe live checks on 2026-12-20: `GET https://api.poixe.com/v1/models` → 186 ids; price API rows for the models above all carry discount 0.8
