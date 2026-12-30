---
title: "Fortytwo Laser Blue API pricing: $0.225 in / $0.90 out, a $0.67 KernelBench task, and 1.5x the price of its own base model (December 2026)"
pubDatetime: 2026-12-30T13:12:00Z
modDatetime: 2026-12-30T13:12:00Z
description: "Fortytwo's Laser Blue (fortytwo/laser-blue) lists at $0.225 input / $0.004 cached / $0.90 output per million tokens, with a half-price promo at $0.113 / $0.002 / $0.45 on the product page. It is a post-trained DeepSeek V4.1 Flash 1214 that sells at 1.5x its base model's price — so the math only works if you actually save a third of the tokens. Cost-per-task numbers from Fortytwo's kernel benchmarks, the billing fine print, and the Poixe AI alternative at 8 折."
tags: [api-pricing, fortytwo, laser-blue, deepseek, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/fortytwo-laser-blue-api-pricing-cover.jpg"
---

![Fortytwo Laser Blue launch key art](../../../assets/images/blog/fortytwo-laser-blue-api-pricing-cover.jpg)

*Fortytwo's official og:image for the Laser Blue launch (product page laser.fortytwo.network, 30 December 2026).*

**Laser Blue** is Fortytwo's first post-trained model: it takes DeepSeek V4.1 Flash 1214 and adds a "swarm inference" adapter that samples several reasoning paths and steers toward the cheapest correct one. It launched on **23 December 2026** at `fortytwo/laser-blue`, on an OpenAI-compatible endpoint at `https://api.fortytwo.network/v1`. If you searched for *Laser Blue API pricing*: here is the rate card, what a solved task costs, and the fine print that decides whether it is actually cheaper than the model it is built on.

## The price table

Prices per million tokens, pulled from Fortytwo's pricing docs and the Laser Blue product page on 30 December 2026:

| Model | Input | Cached input | Output |
|---|---|---|---|
| `fortytwo/laser-blue` — standard | $0.225 | $0.004 | $0.90 |
| `fortytwo/laser-blue` — promo on product page | **$0.113** | **$0.002** | **$0.45** |
| `deepseek/deepseek-v4.1-flash-1214` (its base model, same API) | $0.15 | $0.003 | $0.60 |
| `deepseek-flash` on DeepSeek direct, peak | $0.30 | — | $1.20 |
| `deepseek-flash` on DeepSeek direct, off-peak | $0.15 | — | $0.60 |
| `deepseek-v4-flash` on Poixe AI at 8 折 | $0.2388 | $0.0048 | $0.9552 |

![Fortytwo docs pricing page, prices per model](../../../assets/images/blog/fortytwo-laser-blue-api-pricing-2.png)

*Fortytwo's pricing page, 30 December 2026: three public models, prepaid credits, no subscription. The docs say these are standard prices and promotions are not shown there — the discounted $0.113 / $0.45 comes from the Laser Blue product page.*

Two things stand out. **Laser Blue's list price is exactly 1.5x the model underneath it** ($0.225 vs $0.15 in, $0.90 vs $0.60 out). And the promo shown on the product page is exactly half of that list price, which puts it 25% *below* the base model — but neither the product page nor the docs state an end date for the discount, so budget at standard rates.

Context: DeepSeek's own `deepseek-flash` has been served by V4.1-Flash-1214 since the rename (legacy IDs `deepseek-v4-flash` still work and bill at Flash price). Peak hours are 01:00–04:00 and 06:00–10:00 UTC Monday to Friday, so $0.30 / $1.20 applies weekday 09:00–12:00 and 14:00–18:00 Beijing time; everything else is half price. Fortytwo's $0.15 / $0.60 for the same model matches DeepSeek's off-peak rate.

## What a solved task costs

Fortytwo's launch page publishes estimated **cost per task** from its own KernelBench runs (KernelBench-CUDA, three GPU kernels, graded with the official grader on an RTX PRO 6000 Blackwell; testing completed 21 December 2026). Standard mode, sorted by price:

| Model | Est. cost / task | Normalized score (1.0 = best) |
|---|---|---|
| Claude Haiku 5.5 | $0.44 | 0.31 |
| Laser Blue | **$0.67** | 0.65 |
| GPT-6 Luna | $0.92 | 0.23 |
| DeepSeek V4.1 Flash 1214 (Fortytwo run) | $1.32 | 0.59 |
| GPT-6.1 Sol | $2.14 | 0.35 |
| GPT-6.2 Astra | $5.39 | 0.51 |
| DeepSeek V4 Pro | $6.32 | 0.34 |
| Qwen 4 Max | $8.20 | 0.44 |
| Gemini 4 Neon | $32.18 | 0.67 |
| Claude Opus 5.5 | $42.70 | 0.60 |
| Claude Sonnet 5.5 | $68.18 | 0.69 |

The headline comparison is Laser Blue vs its own base: **$0.67 against $1.32 for the same task**, about half the cost, on a slightly higher score. Against the other cheap rows it is not the cheapest per task — Haiku 5.5 costs $0.44 — but per point of score the $0.67 row is the best value on that table.

There is also a "goal mode" run where the agent keeps working until a 2M-token budget is spent: Laser Blue reaches the top score (1.00) at **$4.61 per task**, 6.9x the standard-mode cost, while Gemini 4 Neon in the same mode costs $120.50 for 0.77.

## The 10x claim, and the break-even

Fortytwo's marketing says "up to 10x token efficiency per solved task". The published side-by-side against DeepSeek V4.1 Flash 1214 is more modest:

| Benchmark | Laser Blue | DeepSeek V4.1 Flash 1214 | Token claim |
|---|---|---|---|
| Terminal-Bench 4.1 (Claude Code) | 56.1% | 54.5% | 54% fewer tokens per solved task (15.1M vs 32.7M), 92 vs 189 model calls |
| ArXivMath Oct 2026 | 58.5% | 53.2% | 64% fewer tokens per attempt (1.90M vs 5.27M) |
| HLE-Diamond (1,000 questions) | 35.3% | 33.7% | 31% fewer output tokens |
| RULER 64K–512K | 96.1% | 94.8% | 1.3x fewer errors |

Accuracy gains are a couple of points; the product is really a token-efficiency play. That matters for the bill: at 1.5x the price per token, **you need at least 33% fewer tokens to break even**. Fortytwo's 54% fewer tokens per solved Terminal-Bench task works out to roughly 31% lower cost per solved task at list price, and about 65% lower at the promo rate. If your workload benefits less than that — and Fortytwo says Laser Blue is tuned for coding, maths and agentic tasks — you pay a premium for nothing.

Two caveats worth saying out loud. All of these numbers come from Fortytwo's own testing on the same DeepSeek checkpoint served with vLLM; the comparisons are not a third-party leaderboard. And the "swarm" overhead is free only in the billing sense: candidate answers and intermediate steps are not billed, but they still cost wall-clock time.

## Billing fine print that bites

- **Reasoning tokens are billed as output.** They show up in `usage.completion_tokens`.
- **Swarm candidates are free** — Fortytwo bills only the input, cached input and final output.
- **A failed request is free only if it failed before starting** (any error except 502 and 504). Disconnect mid-stream, or a 502/504 after start, and you pay input plus whatever was generated. Retries are new requests — there is no idempotency key.
- **Credits are prepaid**, from $5 to $10,000 per purchase, card through Stripe. The service fee (a percentage plus a fixed amount) and tax are added on top of the credits, so $20 of credits costs more than $20. Credits do not expire; zero balance returns `402 insufficient_quota`.
- **Rate limits start at 30 RPM / 750 RPH** and climb six tiers to 600 RPM / 20,000 RPH.
- **No free model right now**: the docs describe `:free` IDs, then state that none is available.
- Specs: 1,048,576-token context, 393,216 max output, text and image input, JSON mode, structured outputs, streaming and tool calling.

## Calling it, and the no-card route

```bash
curl https://api.fortytwo.network/v1/chat/completions \
  -H "Authorization: Bearer $FORTYTWO_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"fortytwo/laser-blue","messages":[{"role":"user","content":"Say hello in one sentence."}]}'
```

The model is also on OpenRouter and Architect Inference; Fortytwo's docs walk through Claude Code and Codex CLI through a local LiteLLM proxy, since it only speaks Chat Completions.

If a foreign card plus a service fee is the blocker — the usual case from mainland China — the same **DeepSeek V4.1 Flash 1214** build is on [Poixe AI](https://poixe.com/pricing) as `deepseek-v4-flash` at **$0.2388 input / $0.0048 cache hit / $0.9552 output** per million tokens, flat all day, topped up from $5. Poixe's `/v1/models` returned **188 IDs on 30 December 2026**; it does not carry `fortytwo/laser-blue` or the `deepseek-v4.1-flash-1214` ID, but it does carry the comparison rows from the table above at 8 折: Claude Haiku 5.5 at $0.08 / $0.40, Sonnet 5.5 at $1.60 / $8.00, Opus 5.5 at $3.20 / $16.00, Gemini 4 Neon at $2.40 / $12.00. One key covers Chat Completions, Responses and Anthropic Messages.

## Sources

- Fortytwo, [Laser Blue product page](https://laser.fortytwo.network/) (accessed 2026-12-30; promo prices, specs, KernelBench cost-per-task tables, benchmark footnotes)
- Fortytwo, [Pricing docs](https://docs.fortytwo.network/docs/pricing) (accessed 2026-12-30; standard prices, billing rules, credits, 402 codes)
- Fortytwo, [Models](https://docs.fortytwo.network/docs/models) and [Quickstart](https://docs.fortytwo.network/docs/quickstart) (accessed 2026-12-30; model IDs, `:free` status, base URL)
- DeepSeek, [Models & Pricing](https://api-docs.deepseek.com/quick_start/pricing) (accessed 2026-12-30; `deepseek-flash` served by V4.1-Flash-1214, peak/off-peak half-price rule)
- Poixe AI, [`/v1/models`](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (pulled 2026-12-30; 188 IDs, 8.0 折, $5 minimum top-up)
