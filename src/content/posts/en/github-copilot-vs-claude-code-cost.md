---
title: "GitHub Copilot vs Claude Code in 2026: AI credits, subscriptions and the real token math"
pubDatetime: 2026-12-18T10:05:00Z
modDatetime: 2026-12-18T10:05:00Z
description: "GitHub Copilot now bills token by token in AI credits — Pro $10 includes $15 of usage, Max $100 includes $200. Compare that with Claude Code's Pro/Max/Ultra subscriptions and a pay-per-token API key at 8 折: effective price, break-even points and who should pay for which."
tags: [github-copilot, claude-code, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/github-copilot-vs-claude-code-cost-cover.png"
---

![GitHub Copilot plans page showing Free, Pro, Pro+ and Max pricing](../../../assets/images/blog/github-copilot-vs-claude-code-cost-cover.png)

*GitHub Copilot's plans page on December 18, 2026: Free, Pro $10, Pro+ $39 and Max $100, each with a monthly allowance of GitHub AI Credits. Source: github.com/features/copilot/plans.*

GitHub Copilot vs Claude Code is no longer a comparison of two flat subscriptions. Copilot now meters every chat and agent session in **GitHub AI Credits**, at the same per-token rates the model vendors publish. Claude Code is either a flat subscription or a pay-per-token API client. Put the three billing models on one page and "which is cheaper" turns into arithmetic — and the answer flips several times as your monthly volume grows.

## What Copilot charges now

From GitHub's [plans page](https://github.com/features/copilot/plans) and the [usage-based billing docs](https://docs.github.com/en/copilot/concepts/billing-and-usage/individuals/billing), checked December 18, 2026:

| Plan | Price / month | Base credits | Flex allotment | Total credits | List-price value |
|---|---|---|---|---|---|
| Free | $0 | allowance only | — | limited chat / agent | entry models only |
| Pro | $10 | 1,000 | 500 | 1,500 | $15 |
| Pro+ | $39 | 3,900 | 3,100 | 7,000 | $70 |
| Max | $100 | 10,000 | 10,000 | 20,000 | $200 |
| Business | $19 / seat | 1,900 / user (pooled) | — | 1,900 / user | $19 |
| Enterprise | $39 / seat | 3,900 / user (pooled) | — | 3,900 / user | $39 |

One credit is $0.01, and tokens convert to credits at the model's published per-token price. Copilot's [model pricing table](https://docs.github.com/en/copilot/reference/copilot-billing/models-and-pricing) lists Claude Sonnet 5.5 at $2 input / $10 output per 1M tokens, Claude Fable 5.2 at $8 / $40 and GPT-6.3 Astra at $8 / $40 — the same numbers Anthropic and OpenAI publish. Copilot is effectively a prepaid API wallet with a bonus: $1 of subscription buys $1.50 of list-price tokens on Pro, $1.79 on Pro+, $2.00 on Max, and exactly $1.00 on Business, Enterprise or any overage.

Three rules decide whether that bonus is real:

- **The allowance resets monthly.** Unused credits are forfeited at 00:00 UTC on the first of the month; base credits burn first, then the flex allotment.
- **The flex allotment is not contractual.** GitHub calls it variable and says it "may change over time"; the base credit equals the plan price.
- **Overage is billed at list.** Past the allowance it is $0.01 per credit — full list price, 25% more than a pay-per-token API at 8 折.

Code completions and next-edit suggestions don't consume credits and stay unlimited on paid plans. Chat, Copilot CLI, the cloud agent, Spaces, Spark, third-party coding agents and code review do. Code review averages $0.25 (Lite), $1.50 (Balanced) or $10 (Max) per review, plus GitHub Actions minutes. Two discounts nudge the rate: 10% off model costs with auto model selection, and 30% off Copilot Fusion usage through December 31, 2026.

## What Claude Code charges

Claude Code has two checkout lanes:

- **Subscription** — Claude Pro $20/mo, Max $100/mo, Ultra $200/mo (Pro is $17/mo billed annually). The free Claude plan does not include Claude Code. You get usage windows, not a token invoice.
- **API key** — pay per token at Anthropic's list, or through a relay such as Poixe AI at **official list × 0.8 (8.0 折)**, $5 minimum top-up. Claude Code reads `ANTHROPIC_BASE_URL` and `ANTHROPIC_API_KEY` (or `ANTHROPIC_AUTH_TOKEN`); point the base URL at `https://api.poixe.com` and it works with the models below. Before you pay anything, a free CLI2API bucket covers Claude Code at 10 requests/min, 200 requests/day and 2M tokens/day.

| Model | List price (in / out per 1M) | Poixe at 8 折 |
|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |
| `claude-opus-5-5` | $4.00 / $20.00 | $3.20 / $16.00 |
| `claude-fable-5-2` | $8.00 / $40.00 | $6.40 / $32.00 |

## Effective price per token

Taking Claude Sonnet 5.5 ($2 / $10 list) as the yardstick, and assuming you consume the full included allowance:

| Route | Effective in / out per 1M | List-price tokens per $1 |
|---|---|---|
| Anthropic list, pay-as-you-go | $2.00 / $10.00 | $1.00 |
| Copilot Pro | $1.33 / $6.67 | $1.50 |
| Copilot Pro+ | $1.11 / $5.57 | $1.79 |
| Copilot Max | $1.00 / $5.00 | $2.00 |
| Poixe API at 8 折 | $1.60 / $8.00 | $1.25 |

On paper the bigger Copilot plans are the cheapest way to turn dollars into Sonnet tokens — cheaper than the 8 折 relay. The catch is where the credits can be spent, which is a workflow question more than a pricing one.

## Break-even by monthly volume

Let *L* be your monthly usage valued at list price. For the same *L*:

| Monthly usage at list price | Cheapest route | You pay |
|---|---|---|
| under $12.50 | Pay-as-you-go API at 8 折 | 0.8 × L |
| $12.50 – $25 | Copilot Pro | $10 – $20 |
| $25 – $48.75 | Pay-as-you-go API at 8 折 | $20 – $39 |
| $48.75 – $131 | Copilot Pro+ | $39 – $100 |
| $131 – $500 | Copilot Max | $100 – $400 |
| above $500 | Pay-as-you-go API at 8 折 | 0.8 × L |

Two examples. At $100 of list-price usage a month, Copilot Pro+ costs $69 (its $70 allowance just covers it), Max is $100 and the 8 折 API is $80. At $200, Max costs $100, Pro+ $169 and the API $160. Below $12.50 the API wins simply because Copilot's cheapest paid plan starts at $10.

## What the credit math leaves out

Copilot credits are only spendable inside Copilot surfaces: chat and agent mode in VS Code, Visual Studio, JetBrains, Eclipse and Xcode, GitHub.com, Copilot CLI, the cloud agent and third-party coding agents. You cannot point Claude Code CLI, Codex CLI or your own scripts at a Copilot credit balance — those need an API key. Claude Code CLI sessions are therefore not covered by any Copilot plan, however much credit is parked there.

Copilot does run Anthropic's Claude coding agent (Claude Agent SDK, public preview; Sonnet 4.6, Sonnet 5, Opus 4.8, Fable 5.1/5.2) and OpenAI's Codex agent (GPT-5.3-Codex, GPT-5.4 nano) on your Copilot subscription. Both work asynchronously on GitHub, open pull requests and consume AI credits plus Actions minutes — but they are cloud agents, not Claude Code on your laptop.

![GitHub AI Credits allowance by plan table from GitHub Docs](../../../assets/images/blog/github-copilot-vs-claude-code-cost-2.png)

*The credits table in GitHub's usage-based billing docs: Pro $10 → 1,500 credits, Pro+ $39 → 7,000, Max $100 → 20,000. Source: docs.github.com, December 18, 2026.*

## Which one to pay for

- **Mostly VS Code completions and the odd chat** — Copilot Free (2,000 completions/month, entry models), then Pro. Completions are not metered, which is what the credits model charges least for.
- **Claude Code or Codex CLI every day, one key for both** — the relay route. At 8 折, $5 gets you in and the free Claude Code bucket (200 requests/day) covers light days. See [Claude Code without a subscription](https://poixeai.github.io/blog/posts/en/claude-code-without-subscription/) and [one API key for Claude Code and Codex CLI](https://poixeai.github.io/blog/posts/en/using-one-api-key-for-claude-code-and-codex-cli/).
- **A team** — Copilot Business at $19/seat includes 1,900 pooled credits: list value, no bonus, and overage at list too.
- **Heavy agent user inside Copilot, over ~$130 of list-price tokens a month** — Max is the cheapest per-token option on this page. If the same work runs in Claude Code CLI, Max does not apply.

## Sources

- GitHub Copilot plans and pricing (Free / Pro $10 / Pro+ $39 / Max $100): https://github.com/features/copilot/plans
- Usage-based billing for individuals (credits table, 1 credit = $0.01, base/flex, monthly reset): https://docs.github.com/en/copilot/concepts/billing-and-usage/individuals/billing
- Models and pricing for GitHub Copilot (per-token tables, code review estimates, 30% / 10% discounts): https://docs.github.com/en/copilot/reference/copilot-billing/models-and-pricing
- Plans for GitHub Copilot (Business $19, Enterprise $39, pooled credits): https://docs.github.com/en/copilot/get-started/plans-for-github-copilot
- Third-party coding agents (Claude, Codex; public preview): https://docs.github.com/en/copilot/concepts/agent-capabilities/about-agents/about-third-party-coding-agents
- Claude plans and pricing (Pro $20 / $17 annual, Max $100, Ultra $200): https://claude.com/pricing
- Poixe AI pricing and 8.0 折 rule: https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe AI Claude Code setup and free CLI2API quotas: https://docs.poixe.com/cn/use-cases/code/claude-code · https://poixe.com/products/free
- Poixe AI prices checked against price data on 2026-12-18: https://poixe.com/pricing
