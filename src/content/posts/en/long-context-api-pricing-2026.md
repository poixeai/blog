---
title: "Long context API pricing 2026: OpenAI's 272K cliff, Gemini's 200K tier and Claude Haiku's 100K rule"
pubDatetime: 2026-12-18T01:10:00Z
modDatetime: 2026-12-18T01:10:00Z
description: "A 1M-token context window does not mean 1M tokens at the same price. OpenAI re-prices the whole request above 272K input tokens, Gemini 3.1 Pro doubles above 200K, and Claude Haiku 5.5 charges 5x above 100K. Real numbers for every cliff, plus what they cost at 8 折 on Poixe AI."
tags: [api-pricing, long-context, openai, claude, gemini]
draft: false
ogImage: "../../../assets/images/blog/long-context-api-pricing-2026-cover.jpg"
---

![GPT-6.2 Sol model page showing $2/$10 pricing and the 272K long-context rule](../../../assets/images/blog/long-context-api-pricing-2026-cover.jpg)

*OpenAI's model page for gpt-6.2-sol, captured 2026-12-18: $2 input / $10 output per 1M tokens, plus the note that requests over 272K input tokens are re-priced for the full request.*

Every flagship model now advertises a 1M-token context window, and most "LLM API pricing comparison" posts still quote a single input/output pair. That pair is only true below a hidden threshold. Cross it and the vendor does not charge a premium on the extra tokens — it re-prices **the entire request** at higher rates.

The three thresholds in December 2026 are 272K input tokens at OpenAI, 200K at Google (only on Gemini 3.1 Pro Preview), and 100K prompt tokens on Claude Haiku 5.5. The rest of Claude's line, and the new Gemini 4 models, are flat.

## The thresholds at a glance

| Vendor | Model | Cliff | Rate below → above (per 1M input / output) |
|---|---|---|---|
| OpenAI | gpt-6.2-sol | 272,000 input tokens | $2 / $10 → $4 / $15 |
| OpenAI | gpt-6.3-astra | 272,000 input tokens | $8 / $40 → $16 / $60 |
| OpenAI | gpt-6.1-terra | 272,000 input tokens | $1 / $5 → $2 / $7.50 |
| OpenAI | gpt-6-luna | 272,000 input tokens | $0.10 / $0.50 → $0.20 / $0.75 |
| Claude | Sonnet 5.5 | none | $2 / $10 flat across 1M |
| Claude | Opus 5.5 | none | $4 / $20 flat across 1M |
| Claude | Haiku 5.5 | 100,000 prompt tokens | $0.10 / $0.50 → $0.50 / $2.50 |
| Gemini | 3.1 Pro Preview | 200,000 tokens | $2 / $12 → $4 / $18 |
| Gemini | 4 Neon | none | $3 / $15 flat |
| Gemini | 4 Hydrogen | none | $1.50 / $7.50 flat |

## OpenAI: one token over 272K re-prices the whole request

OpenAI publishes separate "Short context" and "Long context" columns, with one rule: short rates apply for requests with up to **272,000 input tokens, including cached input**; above that, long rates apply to all input and output tokens in that request. Input and cache rates double; output costs 1.5x.

The cliff is literal. A 272K-input request on gpt-6.2-sol costs $0.544; a 273K-input request costs $1.092 — double for one extra thousand tokens, because the earlier 272K gets re-priced too. Add 4K output and a 300K-token call that "should" cost $0.64 at list rates is billed **$1.26**.

Two practical consequences:

- **Cached prompts still count.** The threshold is measured on total input including cache reads, so a 90%-cached 280K prompt still lands in the long tier.
- **Above the cliff, the cheaper tier can beat the flagship.** At 300K input + 4K output, gpt-6.2-sol bills $1.26, while gpt-6.1-terra at its long rates ($2 / $7.50) bills $0.63. Terra's long input rate equals Sol's short input rate, so switching models halves the bill instead of paying 2x.

## Claude: 1M tokens is flat, except Haiku 5.5

Anthropic's docs are the most generous here: Claude 4.6 and later models (except Haiku 5.5) include the full 1M-token context window at standard pricing — a 900K-token request is billed at the same per-token rate as a 9K one, and prompt-caching and batch discounts apply across the window. A 900K-input + 4K-output call on Sonnet 5.5 costs $1.84, with no premium.

![Claude API pricing docs: Long context pricing section](../../../assets/images/blog/long-context-api-pricing-2026-2.jpg)

*Claude docs, "Long context pricing" (captured 2026-12-18): 1M tokens at standard pricing for 4.6 and later, with Haiku 5.5 priced by prompt length above 100,000 tokens.*

Haiku 5.5 is the exception: prompts **over 100,000 tokens** pay 5x the base price ($0.10 / $0.50 becomes $0.50 / $2.50). Prompt length counts all input tokens including cache reads and cache writes, and each request is priced on its own — a request above the line pays the higher price even when part of the prompt is a cache hit.

That sounds dramatic, but the absolute numbers stay small. A 120K-token prompt with 2K output is $0.065 on Haiku 5.5 (versus $0.013 if the short rate applied), still about 4x cheaper than the same call on Sonnet 5.5 at $0.26.

## Gemini: the 200K tier now lives on one model

Google's current pricing pages list per-length tiers for **Gemini 3.1 Pro Preview** only: $2 / $12 up to 200K tokens, $4 / $18 above. A 250K-input + 4K-output request is billed $1.072 rather than the $0.548 the short rates imply.

The Gemini 4 models are flat: 4 Carbon at $4 / $20, 4 Neon at $3 / $15, 4 Hydrogen at $1.50 / $7.50 per 1M tokens, with no prompt-length row. That changes the maths for long prompts: at 900K input + 4K output, Gemini 3.1 Pro Preview costs $3.67 while the newer, "mid-tier" Gemini 4 Neon costs $2.76. At long context, the flat-priced model can be the cheaper one even when its headline price is higher.

## The same requests through Poixe AI

Poixe AI calculates the official fee at the vendor's own rates, then applies a platform discount — currently 8 折, i.e. 80% of official USD list. The price list carries the same condition rows the vendors use: gpt-6.2-sol shows `标准` and `上下文 > 272k tokens`, claude-haiku-5-5 shows `上下文 > 100000 tokens`, gemini-3.1-pro-preview shows `上下文 > 200000 tokens` (price snapshot 2026-12-18), so the discount stacks on whichever tier the request lands in.

| Request | Official | Poixe at 8 折 |
|---|---|---|
| gpt-6.2-sol, 300K in + 4K out (long tier) | $1.26 | $1.01 |
| gpt-6.1-terra, 300K in + 4K out (long tier) | $0.63 | $0.50 |
| claude-sonnet-5-5, 900K in + 4K out (flat) | $1.84 | $1.47 |
| claude-haiku-5-5, 120K in + 2K out (over 100K) | $0.065 | $0.052 |
| gemini-3.1-pro-preview, 250K in + 4K out (long tier) | $1.07 | $0.86 |
| gemini-4-neon, 900K in + 4K out (flat) | $2.76 | $2.21 |

One key covers 185 models on 2026-12-18 across four protocols (Chat Completions, Responses, Anthropic Messages, Gemini Content) at `https://api.poixe.com/v1`; the Anthropic Messages SDK base is `https://api.poixe.com` without `/v1`. Paid models start from $5 and the free tier is listed separately.

## Five rules of thumb

1. **Compute the cliff, not the list price.** If a prompt is near 272K (OpenAI), 200K (Gemini 3.1 Pro) or 100K (Haiku 5.5), trim or summarise below the line instead of crossing it by a few thousand tokens.
2. **Remember cached tokens are input tokens.** On OpenAI and Haiku 5.5 they push a request over the threshold even when the cache hit is cheap.
3. **At long prompts, compare tiers, not flagships.** gpt-6.1-terra, Gemini 4 Neon and Claude Sonnet 5.5 can all undercut a flagship's long rate.
4. **Don't buy a 1M window for a 50K task.** 1M context at flat pricing is useful only when you actually fill it.
5. **Check the price list for condition rows.** A table with one price per model cannot show whether a model has a long-context tier.

## Sources

- OpenAI API pricing — Short/Long context columns and the 272K rule: https://developers.openai.com/api/docs/pricing
- OpenAI model pages — gpt-6.2-sol pricing notes: https://developers.openai.com/api/docs/models/gpt-6.2-sol
- Anthropic (Claude) API pricing — Model pricing and Long context pricing: https://platform.claude.com/docs/en/about-claude/pricing
- Google Gemini Developer API pricing — Gemini 4 Carbon/Neon/Hydrogen and Gemini 3.1 Pro Preview: https://ai.google.dev/gemini-api/docs/pricing
- Poixe docs — billing logic, official fee then platform discount: https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe model price data (official prices per condition row, snapshot 2026-12-18): https://backend.poixe.com/api/tool/price_v2
- Poixe AI pricing: https://poixe.com/pricing · Model list: https://api.poixe.com/v1/models (185 models, checked 2026-12-18)
