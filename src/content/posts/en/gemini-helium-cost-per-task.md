---
title: "Gemini Helium pricing explained: same $1.50/$7.50, 40% fewer output tokens — and what it really costs per task"
pubDatetime: 2026-12-19T08:20:00Z
modDatetime: 2026-12-19T08:20:00Z
description: "Google released Gemini Helium on December 18, 2026 at exactly Gemini 4 Hydrogen's price: $1.50 per million input and $7.50 per million output tokens, thinking included. The pitch is 40% fewer output tokens at default thinking. Here is the full price table, the migration traps (thinking_budget returns 400, implicit-only cache, no EU), and an independent test that found 39% MORE tokens at default."
tags: [gemini, gemini-helium, api-pricing, google, thinking-levels]
draft: false
ogImage: "../../../assets/images/blog/gemini-helium-cost-cover.jpg"
---

![Gemini Helium launch key art](../../../assets/images/blog/gemini-helium-cost-cover.jpg)

*Gemini Helium launched December 18, 2026, replacing Gemini 4 Hydrogen 36 days after Hydrogen shipped (image via 9to5Google).*

On **December 18, 2026**, Google released **Gemini Helium** (`gemini-helium`), the successor to Gemini 4 Hydrogen — a model that launched on November 12 and lasted all of 36 days. The per-token price did not move: **$1.50 per million input tokens, $7.50 per million output tokens, thinking tokens billed as output, $0.075 per million cached input tokens.**

So how is it cheaper? Google's pitch is that it writes less.

## What Google claims

- At the **default thinking level (HIGH)**, Helium matches Hydrogen's top intelligence score while using **over 40% fewer output tokens**.
- In Google's internal live coding tests, estimated cost at **MEDIUM** drops **20–30%**, and at **XHIGH** coding turns finish up to **2x faster**.
- On the **Artificial Analysis Intelligence Index v5.1**, Helium scores **55** at XHIGH vs Hydrogen's **50**.
- Other Google-reported numbers: 54% fewer repeat file reads, 40% fewer cancelled or reverted edits, SWE-sweep 9.1% vs 5.3% (mini-SWE harness) and 18.9% vs 13.5% (Antigravity CLI with parallel subagents), HLE-Diamond 64.7% vs 58.8%, Agents' Last Exam 74.3% vs 67.3%, GraphWalks 86.8% vs 58.5%, AutomationBench 52% vs 44%, AA-Briefcase #4 (1,753 Elo, +190).

![Gemini Helium benchmark chart from Google's launch material](../../../assets/images/blog/gemini-helium-cost-2.jpg)

*Google's benchmark slide for Helium (via 9to5Google, December 18, 2026).*

## The math: when does "40% fewer tokens" save you money?

Output tokens cost 5x input tokens, so the saving scales with how much the model writes — and how much it thinks. A worked example: a request with 20,000 input tokens and 8,000 output tokens (thinking included) costs 20,000 × $1.50/1M + 8,000 × $7.50/1M = **$0.03 + $0.06 = $0.09**. Cut output by 40% (to 4,800 tokens) and it becomes **$0.066** — a 27% drop, not 40%, because the input side did not change. At 1,000 calls a day for 30 days that is $2,700 → $1,980.

If your workload is long input and short output (classification, labels, extraction), Helium's "writes less" advantage barely applies; your bill lives on the input side. There, the lever is **implicit caching**: 95% discount on cached input from 4,096 tokens, so keep static prefixes (system prompts, repo context) first and stable.

## Migration checklist

From Google's developer guide for Helium:

| Change | What to do |
|---|---|
| `thinking_budget` rejected | Returns **HTTP 400**; switch to `thinking_level` |
| Thinking levels | `MINIMAL` (API only, not in Antigravity), `LOW`, `MEDIUM`, `HIGH` (default), `XHIGH` |
| Caching | **Implicit only** (min 4,096 tokens, 95% read discount); explicit caching unsupported |
| Context / output | 1,048,576-token combined context; 65,536 max output per request, up to 1M with long decodes |
| SDK | `google-genai` **≥ 2.34.0** for outputs over 65,536 tokens |
| Regions | `global` and `us` only — **no `eu`**; use `gemini-4-hydrogen` or `gemini-4-neon` for EU |
| Sampling | `temperature` and similar parameters are ignored |
| Video | `AUTO` processing by default (`STATIC` for short clips, `AGENTIC` for long ones) |

One more change surfaced by independent testing: for PDFs, Helium sends page images only by default and no longer extracts the embedded text layer unless you request it (`content_layers` / `page_text`, which is then billed).

## The counter-test: 39% more tokens at default

Google's 40% claim compares Helium at its default level against **Hydrogen's top intelligence score**. If you run Hydrogen at its default level today, that comparison is not about you.

On December 19, independent blog TadadakCode ran six script-checkable tasks (a cron parser, a bug fix, email→JSON, log search, SQL, combinatorics) on both models at both `high` (default) and `low`. All 24 answers were correct. Output tokens:

| Setting | Hydrogen | Helium | Difference |
|---|---|---|---|
| high (default) | 26,256 | 36,578 | Helium **+39%** (more tokens on 4 of 6 tasks) |
| low | 12,651 | 11,106 | Helium **−12%** |

That's one run per task — too small to be a verdict, but it makes the real point: the thinking level decides the bill, not the model name. Change the model ID and the thinking level together, and measure per-task cost on your own traffic.

## One timing note: Gemini 3.8 Flash doubles on January 1

If you are choosing a cheap workhorse for the next few weeks: Gemini 3.8 Flash is on introductory pricing of **$0.75 / $3.75** per million input/output tokens through **December 31, 2026**, then rises to **$1.50 / $7.50** on January 1, 2027 — the same as Helium. Run any backlog you have before the new year.

There is no public per-token price for Helium on relay gateways yet; if you access Gemini through an OpenAI-compatible gateway such as [Poixe AI](https://poixe.com/pricing) (one key, 185 models, list prices at 20% off), check the model list before migrating and re-measure cost per task after switching.

## Sources

- Google Cloud, "Developer's guide to Gemini Helium" (accessed 2026-12-19): https://docs.cloud.google.com/gemini/platform/models/guides/gemini-helium
- 9to5Google, "Google announces 'Gemini Helium' to replace one-month-old Hydrogen" (December 18, 2026): https://9to5google.com/2026/12/18/gemini-helium/
- TadadakCode, "Gemini Helium vs Hydrogen: same price, 39% more tokens in my test" (December 19, 2026): https://tadadakcode.com/posts/gemini-helium-vs-hydrogen/
- Google AI Studio, Gemini 3.8 Flash model page and promotional pricing (checked 2026-12-19): https://ai.google.dev/gemini-api/docs/models/gemini-3.8-flash
