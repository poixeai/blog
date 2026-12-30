---
title: "Copilot Fusion's 30% discount ends December 31: the per-model math for January 1 (and when a relay turns cheaper)"
pubDatetime: 2026-12-30T21:10:00Z
modDatetime: 2026-12-30T21:10:00Z
description: "Through December 31, 2026 paid Copilot plans get 30% off model costs when using Copilot Fusion; from January 1 the same usage costs 42.9% more. Per-model table for Claude, GPT-6, Gemini and Grok, why one Fusion task is not one API call, and how that compares with an 8.0折 relay."
tags: [github-copilot, copilot-fusion, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/copilot-fusion-discount-ends-cover.png"
---

![GitHub Docs: About GitHub Copilot Fusion, with the note that paid Copilot plans receive a 30% discount on model costs through December 31, 2026](../../../assets/images/blog/copilot-fusion-discount-ends-cover.png)

*GitHub Docs, captured 2026-12-31: the discount note at the top of the Copilot Fusion page (the source carries an expiry comment for 2026-12-31).*

Today, **December 31, 2026**, is the last day paid GitHub Copilot plans get **30% off model costs when using Copilot Fusion**. GitHub's docs say it twice — once as a note at the top of the Copilot Fusion page, once in the "Billing for Copilot Fusion" section — and both blocks are wrapped in `expires 2026-12-31` comments. From January 1, Fusion bills every model it calls at that model's standard rate, with no discount.

That is a **+42.9%** change on the same model usage (divide by 0.7: 1 / 0.7 = 1.4286). Here is what it means model by model, why a Fusion task is not the same unit as one API call, and when a relay such as Poixe AI is the cheaper comparison.

## What actually changes on January 1

Copilot Fusion is a router and orchestrator: you pick Fusion in the model picker, choose an effort level (Standard, High, Max, or Fast where available), and it decides per turn whether one model answers (single) or several work together (cascade or critique). Billing follows the models, not the label: "you're billed for each model it uses, at that model's standard rate. There's no separate charge for Copilot Fusion." Copilot usage is denominated in AI credits, where **1 AI credit = $0.01 USD**, and every plan includes an allowance before overage.

The only thing expiring is the 30% multiplier on those model costs. Everything else — seat prices, included allowances, the model rates themselves — stays put.

## The per-model math: Fusion today, Fusion tomorrow, and an 8.0折 relay

Per 1 million tokens, default context tier, from GitHub's own pricing table (read 2026-12-31) and Poixe AI's `price_v2` data. Poixe applies an **8.0折** platform discount to the official price, so its column is list × 0.8.

| Model | List price (in / out) | Fusion through Dec 31 (×0.7) | Fusion from Jan 1 (×1.0) | Poixe 8.0折 (×0.8) |
| :--- | :--- | :--- | :--- | :--- |
| Claude Opus 5.6 | $4.00 / $20.00 | $2.80 / $14.00 | $4.00 / $20.00 | $3.20 / $16.00 |
| Claude Sonnet 5.6 | $2.00 / $10.00 | $1.40 / $7.00 | $2.00 / $10.00 | $1.60 / $8.00 |
| Claude Haiku 5.5 | $0.10 / $0.50 | $0.07 / $0.35 | $0.10 / $0.50 | $0.08 / $0.40 |
| GPT-6.3 Astra | $8.00 / $40.00 | $5.60 / $28.00 | $8.00 / $40.00 | $6.40 / $32.00 |
| GPT-6 Luna | $0.10 / $0.50 | $0.07 / $0.35 | $0.10 / $0.50 | $0.08 / $0.40 |
| Gemini 4 Neon | $3.00 / $15.00 | $2.10 / $10.50 | $3.00 / $15.00 | $2.40 / $12.00 |
| Gemini Helium | $1.50 / $7.50 | $1.05 / $5.25 | $1.50 / $7.50 | $1.20 / $6.00 |
| Grok 4.7 | $2.00 / $6.00 | $1.40 / $4.20 | $2.00 / $6.00 | $1.60 / $4.80 |

Three readings of that table:

- **Today**, Fusion's 0.7× list is **12.5% cheaper** per token than an 8.0折 relay (0.7 vs 0.8).
- **From January 1**, Fusion's 1.0× list is **25% more expensive** than the same relay — or, flipped, the relay is **20% cheaper**.
- The flip happens at midnight for the 0.7 multiplier, not at any change in model prices. GitHub's own model table (Claude Opus 5.6 $4/$20, GPT-6.3 Astra $8/$40, Gemini 4 Neon $3/$15, Grok 4.7 $2/$6) matches the labs' list prices; only the discount goes away.

## Why one Fusion task is not one API call

The per-token table flatters Fusion in one direction and undersells it in another:

- **It can spend more tokens than a single call.** Fusion High and Fusion Max can run cascade or critique patterns, so "a task may consume more AI credits than it would with Fusion Standard." One prompt can be two or three model calls.
- **It can spend fewer.** GitHub says Fusion keeps the main conversation on the same model so cached context is reused; reviewers get only the context they need. On the Artificial Analysis Coding Agent Index (December 4, 2026), GitHub reports Fusion Max at **$4.13 per task, 7.7M tokens, 30 minutes**, versus Claude Code with Claude Opus 5.5 (max) at **$12.61, 15.9M tokens, 66 minutes** — about two-thirds less per task, using roughly half the tokens.
- **Those costs use list API pricing and exclude promotional discounts**, per GitHub's own footnote. So the $4.13 already assumes list prices; removing the 30% discount does not change that comparison.

Translation: if you are on Fusion Max for long coding tasks, the discount expiring raises your bill by 42.9% on model costs, but Fusion may still cost less per completed task than a single frontier model through an agent. If you are on Fusion Standard for normal work, the per-token math above is closer to what you actually pay.

Also unchanged: code completions and next edit suggestions are not billed in AI credits on paid plans, and the 30% off automatic code reviews at Adaptive effort also ends December 31 (per GitHub's Copilot Day follow-up post).

## When a relay is the fair comparison

Copilot Fusion and an API relay are not the same product. Copilot bundles the agent harness, completions, code review, seats, and an AI credit allowance; a relay sells model calls by the token.

The relay comparison is fair when your workload is API-first — scripts, n8n, Claude Code, Codex CLI, a custom agent. That is the case where the January 1 flip matters: the same Claude Opus 5.6 or GPT-6.3 Astra call that costs 80% of list on Poixe costs 100% of list through Fusion (and 100% if you pick the model directly in Copilot, since the discount only applied to Fusion).

Poixe AI facts as of 2026-12-31: `https://api.poixe.com/v1/models` returns **188 model IDs**; the platform discount is **8.0折** on the official price (the docs describe "official price, then platform discount" since the old level system was retired on December 8, 2026); the minimum top-up is **$5**, paid in USD via Stripe (Alipay and WeChat are listed among channels); base URL is `https://api.poixe.com/v1` for OpenAI-compatible clients and `https://api.poixe.com` (no `/v1`) for Anthropic Messages; the main endpoint has a **120-second** timeout, and the secondary endpoints (`api-eu-central-1-dc8.poixe.com`, `api-eu-central-1-dc15.poixe.com`) raise it to roughly 600 seconds.

## Five things to do before midnight

1. Finish Fusion Max runs you were planning to do at the discounted rate; Fusion High/Max are the two levels whose multi-call patterns make the 30% worth the most.
2. Check what your Fusion usage actually costs per task — Fusion's own progress view shows which models each turn used.
3. Set an AI credits budget (docs: set it to $0 and enable "Stop usage when budget limit is reached" to cap overage).
4. If most of your work is one model, compare its list price against an 8.0折 relay before January.
5. If you are considering a relay, test with your own prompts and repo — per-token price is only one line of the bill; cache hits, timeouts and retries are the others.

![GitHub Blog: Copilot Fusion: #1 among coding agents, at one-third the cost, December 7, 2026](../../../assets/images/blog/copilot-fusion-discount-ends-2.png)

*GitHub Blog, captured 2026-12-31: "Copilot Fusion: #1 among coding agents, at one-third the cost" (December 7, 2026). The post's cost figures use list API pricing and exclude promotional discounts.*

## Sources

- [GitHub Docs — About GitHub Copilot Fusion](https://docs.github.com/en/copilot/concepts/models/copilot-fusion) (markdown source read 2026-12-31; discount note "Through December 31, 2026, users on paid Copilot plans receive a 30% discount on model costs when using Copilot Fusion"; billing section: billed per model at standard rate, no separate charge)
- [GitHub Docs — Models and pricing for GitHub Copilot](https://docs.github.com/en/copilot/reference/copilot-billing/models-and-pricing) (per-model table read 2026-12-31; 1 AI credit = $0.01)
- [GitHub Blog — Copilot Fusion: #1 among coding agents, at one-third the cost](https://blog.github.com/ai-and-ml/copilot-fusion-1-among-coding-agents-at-one-third-the-cost) (December 7, 2026; AA Coding Agent Index and Terminal-Bench 4.1 numbers; footnote: costs use list API pricing and exclude promotional discounts)
- [GitHub Blog — How GitHub Copilot Fusion picks a model](https://github.blog/ai-and-ml/how-github-copilot-fusion-picks-a-model-and-other-questions-from-github-copilot-day/) (December 17, 2026; 30% off automatic code reviews at Adaptive effort through December 31, 2026)
- [Poixe Docs — 模型价格 (pricing)](https://docs.poixe.com/cn/docs/models-pricing/pricing.md) and [账单充值](https://docs.poixe.com/cn/docs/dashboard/top-up.md) and [接口地址](https://docs.poixe.com/cn/api-reference/introduction/base-url.md) (read 2026-12-31)
- `https://api.poixe.com/v1/models` (188 IDs) and `https://backend.poixe.com/api/tool/price_v2` (8.0折), read 2026-12-31
- [Poixe AI pricing](https://poixe.com/pricing)
