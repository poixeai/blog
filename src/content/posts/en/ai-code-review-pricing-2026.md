---
title: "AI code review pricing in 2026: CodeRabbit vs Greptile vs GitHub Copilot vs your own API key"
pubDatetime: 2026-12-22T16:20:00Z
modDatetime: 2026-12-22T16:20:00Z
description: "Anthropic says 96.4% of its merged changes now come from agents, so review is the line item that grows. Here are the published prices for CodeRabbit (1 Carrot = $1 per review), Greptile ($1 per credit, Base review 1 credit), GitHub Copilot code review (Lite $0.25, Balanced $1.50, Max $10 average) and running Claude Code's /security-review on your own API key, checked on 23 December 2026 — plus what 20 pull requests per developer per month costs on each."
tags: [ai-code-review, coderabbit, greptile, github-copilot, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/ai-code-review-pricing-2026-cover.png"
---

![CodeRabbit: You scaled code gen. We scale code trust.](../../../assets/images/blog/ai-code-review-pricing-2026-cover.png)

*CodeRabbit's own banner for the problem this post prices: code generation scaled, review did not (coderabbit.ai).*

AI writes the code now; someone still has to read it. Anthropic put a number on that on 21 December 2026 — **96.4% of merged changes in its main codebase were authored by internal agents on 30 November** — and the review bill is the part that scales with it. Four options dominate the search results, and they bill in three different ways. Every price below was read on **23 December 2026** from the vendor's own pricing page or documentation.

## The four models, as published today

| Option | How it bills | Published price | Free tier |
|---|---|---|---|
| **GitHub Copilot code review** | AI credits per review, plus GitHub Actions minutes | 1 AI credit = $0.01. Average per review: **Lite $0.25** (range $0.05–$1), **Balanced $1.50** ($0.25–$5, the current default), **Max $10** ($1.50–$25). Ranges and averages are GitHub's estimates | Credits included in Copilot plan allowances |
| **Greptile** | Credits, $1 each, no seat fee on Pro | Pro: **Lite 0.25, Base 1, Plus 3, Apex 10, Auto ≈1.5** credits per review. Core: **$100/month** for one developer with unlimited Lite reviews | 100 free credits (2 weeks); free for qualified OSS; pre-Series A startups 500 credits/month for 6 months |
| **CodeRabbit** | Carrots per review, 1 Carrot = $1 | **Essentials 1 Carrot/review, Advanced 3 Carrots/review.** Essentials counts up to 25 files as one review (26 files = 2 Carrots); Advanced 50 files. Unused Carrots do not roll over | Free reviews on public repos (OSS); 14-day trial; limited free CLI reviews |
| **Claude Code, your own key** | Tokens on an API key | No per-review fee: `/security-review` plus the official GitHub Action, billed at model token rates (below) | Whatever free models your gateway offers |

![Greptile's official pricing page card](../../../assets/images/blog/ai-code-review-pricing-2026-2.png)

*Greptile's pricing page card, captured 23 December 2026: Pro bills $1 per credit with no seat fee, Core is a $100/month plan for one developer.*

Two vendor-side details matter more than they look:

- **Greptile's credit table is the whole bill.** Apex at 10 credits is a $10 review. A team that routes every large PR to Apex spends 10× what a team on Base does, and signing in with ChatGPT on Pro or Core discounts eligible credit costs by 80%.
- **CodeRabbit's public page has moved to per-review Carrots.** Third-party comparisons published in October and November 2026 still list seat prices of **$24 / $48 / $72 per developer per month** (annual billing, Essentials / Team / Advanced). If you need seat pricing, confirm it in writing before signing — the page now quotes Carrot credits and per-review consumption instead.

## Same team, same volume: 20 PRs per developer per month

Assuming one review per pull request and the vendor's average unit price, here is the arithmetic for 20 pull requests per developer per month (our own math from the published numbers above):

| Plan | Per review | 20 PRs / 1 dev | 20 devs |
|---|---|---|---|
| Copilot Lite | $0.25 | $5 | $100 |
| Greptile Base (Pro) | $1.00 | $20 | $400 |
| CodeRabbit Essentials | $1.00 | $20 | $400 |
| Copilot Balanced (default) | $1.50 | $30 | $600 |
| Greptile Auto | ≈$1.50 | $30 | $600 |
| CodeRabbit Advanced | $3.00 | $60 | $1,200 |
| Copilot Max | $10.00 | $200 | $4,000 |

Three break-even facts fall out of the same numbers. Greptile's $1 Base review undercuts CodeRabbit Essentials at $24 per seat only when a developer opens fewer than 24 PRs a month. Greptile Core's $100/month for unlimited Lite reviews is a solo-developer plan, not a team plan. And Copilot at Balanced is the most expensive of the mid-tier defaults — Lite is 6× cheaper per review, Max is 6.7× more.

## Do it yourself: what a review costs in tokens

Claude Code ships `/security-review` for on-demand checks and a GitHub Action (`anthropics/claude-code-security-review`) that reviews every pull request automatically. Both are included for individual paid plans and for pay-as-you-go API Console accounts. With your own API key, the cost is just the tokens:

| Style | Assumed usage per review | Claude Sonnet 5.6 at list | Sonnet 5.6 on Poixe (20% off) |
|---|---|---|---|
| Single pass over the diff | 100k input, 70% cache hit, 4k output | $0.11 | $0.09 |
| Agentic review with repo exploration | 1M input, 70% cache hit, 8k output | $0.75 | $0.60 |

Those token counts are our assumptions, not vendor figures — the second row is roughly what happens when the agent opens files, runs tests and iterates. At the single-pass end, 20 review runs a month cost about $1.70 per developer, roughly 12× cheaper than a $1-per-review plan. At the heavy end the gap closes to about 2.5× against Copilot Balanced, and you own the harness: prompts, the Action wiring, false positives, and the time someone spends tuning both.

## The fine print that changed this quarter

- **Copilot's default effort changes on 14 January 2027**, from Balanced to Adaptive, and Adaptive can pick Max on a hard pull request. To stay on Balanced, pick it explicitly in your review-effort settings.
- **Copilot estimates exclude GitHub Actions minutes**, which agentic review consumes for context gathering and tool use. Private repositories pay for those separately.
- **Automatic Copilot reviews at Adaptive effort are 30% off through 31 December 2026** (GitHub changelog, 15 December 2026). Manual reviews and reviews at Lite, Balanced or Max are not eligible.
- **CodeRabbit pauses automatic re-reviews after five reviewed commits** by default. Each re-review on a new commit is a new charge, and the team can raise that limit — which raises the bill.
- **Reviewers price the same work differently.** GitHub bills per review plus Actions minutes, Greptile and CodeRabbit bill per review with a tier multiplier, Copilot Lite is a flat estimate. A tool that looks flat-price can still cost more than a credit-based rival the month an agent opens 60 PRs.

## Picking one, briefly

- **Solo developer or small team, fewer than 20 PRs a month each:** Greptile Pro credits (100 free credits first, Base 1 credit) or the DIY route — a $0.09 single-pass review is hard to beat.
- **Team on GitHub already paying for Copilot:** set the effort level explicitly (Lite at $0.25 average is the cheap lane) and watch Actions minutes.
- **Heavy PR traffic across many developers:** seat pricing still exists in CodeRabbit's quotes and in older comparisons; per-review Carrots reward you only if PRs stay under 25 files.
- **Self-hosted or enterprise controls:** Greptile Enterprise is the only one of the three whose pricing page lists self-hosting, SSO and GitHub Enterprise Server.

If you take the DIY route, one key covers both protocols: the Anthropic Messages endpoint is `https://api.poixe.com` (no `/v1`) and the OpenAI-compatible one is `https://api.poixe.com/v1`. At the 22 December 2026 [Poixe AI](https://poixe.com/pricing) price list that is Sonnet 5.6 at $1.60 per million input tokens and $8 output, Opus 5.6 at $3.20 / $16, with a $5 minimum top-up.

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=sk-...      # your Poixe API key
claude                                   # then run: /security-review
```

## Sources

- GitHub Docs, "Agentic code review" (estimated AI credits per review, effort levels): https://docs.github.com/copilot/concepts/agents/code-review
- GitHub Docs, "Models and pricing for GitHub Copilot" (1 AI credit = $0.01): https://docs.github.com/copilot/reference/copilot-billing/models-and-pricing
- GitHub Changelog, "Copilot code review: Max, Adaptive, security scans generally available, new 30% off discount" (15 Dec 2026): https://blog.github.com/changelog/2026-12-15-copilot-code-review-max-adaptive-security-scans-and-holiday-discount
- Greptile pricing (credits by product, Core plan, startup and OSS terms), read 23 Dec 2026: https://www.greptile.com/pricing
- CodeRabbit pricing (Carrot credits, files per increment, FAQ), read 23 Dec 2026: https://www.coderabbit.ai/pricing · https://docs.coderabbit.ai/management/plans
- Claude Help Center, "Automated security reviews in Claude Code" (`/security-review`, GitHub Action, availability): https://support.claude.com/en/articles/11932705-automated-security-reviews-in-claude-code
- Anthropic, "How AI is changing AI research" (96.4% of merged changes, 21 Dec 2026): https://www.anthropic.com/research/ai-changing-ai-research
- Sulat, "Boris Cherny on the software singularity, checked against the data" (22 Dec 2026): https://news.sulat.com/2026/12/22/cherny-software-singularity/
- Poixe AI pricing and docs (price snapshot 22 Dec 2026): https://poixe.com/pricing · https://docs.poixe.com
