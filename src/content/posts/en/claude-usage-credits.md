---
title: "Claude usage credits explained: cost, spend caps, expiry and why Claude Code fast mode only bills to them (December 2026)"
pubDatetime: 2026-12-24T11:15:00Z
modDatetime: 2026-12-24T11:15:00Z
description: "Usage credits are the pay-as-you-go top-up on Claude Pro, Max and Ultra: billed at standard API rates, capped by a monthly limit you set, and expiring 12 months after purchase for anything bought from December 7, 2026. How they work in Claude Code, what /fast costs, and when an API key is the cheaper route."
tags: [claude, usage-credits, claude-code, pricing, anthropic]
draft: false
ogImage: "../../../assets/images/blog/claude-usage-credits-cover.png"
---

![Claude Help Center article "Manage usage credits for paid Claude plans"](../../../assets/images/blog/claude-usage-credits-cover.png)

Claude's paid plans all have a hard stop: a session limit that resets every five hours, plus a weekly limit, plus a separate weekly limit for Fable on Max and Ultra. Usage credits are the escape hatch — an optional pay-as-you-go balance that takes over once you hit one of those limits, billed at standard API rates.

They are also the part of the subscription most people misread, because two things carry similar names and do not overlap.

## What usage credits are — and what they are not

Usage credits are only for individual **Pro, Max and Ultra** plans (Team and Enterprise have their own version). When you hit your included limit and usage credits are on, Anthropic keeps serving your requests at API list prices instead of cutting you off.

What they are *not*: the "monthly API credits" included with Max and Ultra. Those are for the Claude Platform. Anthropic's help center is explicit — those monthly API credits don't apply to usage credits in Claude, Claude Code, or Claude Cowork. They also aren't part of your subscription charge: usage credits show up as separate charges on your bill.

## The limits underneath

| Item | How it works |
|---|---|
| Session limit | Resets every five hours (most paid plans) |
| Weekly limit | Resets once a week |
| Ultra | Weekly limit only — verified Ultra accounts have no five-hour limit |
| Fable on Max / Ultra | A separate weekly limit; on Pro, Fable is paid with usage credits |

When you run into a limit with credits enabled, your next request simply goes through on credits. You may still see the old "approaching your limit" notice for a second; once a request lands on credits it changes to **"Now using credits"**. Your normal limits keep resetting on schedule, and usage continues until you hit your monthly spend cap or the balance runs out.

## Turning them on

1. **Settings → Usage** on claude.ai.
2. Flip the **Usage credits** toggle, add a payment method.
3. Set a monthly spend limit with **Adjust limit**, or pick "Set to unlimited".
4. **Buy usage credits** — the expiry date is shown before you confirm.
5. Optionally enable **auto-reload** (web only; the mobile apps let you buy credits and set a cap where in-app purchases exist).

In Claude Code the shortcut is `/usage-credits`, which opens that same Settings page. It only works when you signed in with a claude.ai subscription through `/login` — the command is unavailable with API key authentication. `/usage` adds a usage-credits row showing this month's spend against your cap, or `Unlimited` when you never set one. If you hit the cap with credits still on the balance, run `/rate-limit-options` in the terminal to raise or remove it.

## What they cost

Usage credits bill at Anthropic's standard list rates. Here is the current table next to Poixe AI, which sells the same models at 8.0 折 (20% off list, cache reads included) for API-key users. Prices checked 2026-12-24.

| Model | List in / out | Cache read | Poixe AI in / out |
|---|---|---|---|
| Claude Opus 5.6 | $4 / $20 | $0.20 | $3.20 / $16.00 |
| Claude Sonnet 5.6 | $2 / $10 | $0.10 | $1.60 / $8.00 |
| Claude Haiku 5.5 | $0.10 / $0.50 | $0.01 | $0.08 / $0.40 |
| Claude Fable 5.2 | $8 / $40 | $0.20 | $6.40 / $32.00 |

All per million tokens. The last column is not a discount Anthropic gives you — it is a separate endpoint.

![Claude pricing page for individual plans: Free, Pro at $22 a month, Max at $110 and Ultra at $220, with "Fable, paid with usage credits" on the Pro card](../../../assets/images/blog/claude-usage-credits-2.png)

*claude.com/pricing, captured 2026-12-24: Pro $22/month ($18.34 with annual billing), Max $110, Ultra $220. Only the Pro card mentions usage credits; the $100/$200 of monthly API credits on Max and Ultra can't be spent on them.*

## Why Claude Code fast mode bills only to them

Fast mode (`/fast`) doubles the per-token rate and is supposed to make responses up to 2.5x faster. On a subscription plan the docs say fast mode bills to **usage credits only**, even if you still have plan usage left: opening `/fast` draws directly from the credit balance. Without usage credits enabled, `/fast` answers "Fast mode requires usage credits".

There is a second trap in the docs: new terminal, VS Code and Agent SDK sessions start on Opus 5.5 at fast-mode pricing until you select Opus 5.6 — and once you pick Opus 5.6, it runs at standard speed even though `/fast` still shows **ON**. If fast mode matters to you, check your model before assuming the switch is doing anything. (We covered the full fast-mode pricing and the separate-cache trap in [Fast mode API pricing in 2026](https://poixeai.github.io/blog/posts/en/fast-mode-api-pricing-2026/).)

## Expiry and refunds

- **Expiry:** credits purchased on or after **December 7, 2026** expire 12 months after purchase — one-time purchases, bundles and auto-reload alike. Anything bought before that date doesn't expire.
- **Refunds:** purchases are non-refundable, including if you cancel or delete your account. The exception: credits bought directly from Anthropic are refunded when you upgrade to Team in place, move to an organization, or close with Start fresh, or when an account closes at a domain claim deadline.
- **Cancel:** your balance stays on the account, but usage credits only work with an active paid plan.
- **Delete account:** remaining credits are forfeited.

## When an API key is cheaper

Claude Code works on an API key with no subscription and therefore no usage credits, no five-hour cadence and no expiry. On a relay like Poixe AI you pay per token at 8.0 折 with a $5 minimum top-up:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
```

The break-even is quick to estimate. On Sonnet 5.6, a month of 30M input and 5M output tokens is $110 at list rates (exactly one Max plan) and **$88** at Poixe AI's 8.0 折. If you are paying for Max *and* topping up usage credits most months, that overflow is cheaper as API tokens. If you barely touch the limit and use Claude chats, Projects or Cowork as well, the subscription is the better deal — just set a spend cap so an overflow never surprises you.

## Sources

- Claude Help Center, Manage usage credits for paid Claude plans: https://support.claude.com/en/articles/12429409-extra-usage-for-paid-claude-plans
- Claude Code Docs, Manage costs effectively (/usage, /usage-credits, /rate-limit-options): https://code.claude.com/docs/en/costs
- Claude Code Docs, Speed up responses with fast mode: https://code.claude.com/docs/en/fast-mode
- Claude pricing, checked 2026-12-24: https://claude.com/pricing
- Anthropic, Claude pricing reference: https://platform.claude.com/docs/en/about-claude/pricing
- Poixe AI, Claude Code setup: https://docs.poixe.com/en/use-cases/code/claude-code
- Poixe AI pricing (8.0 折, $5 minimum top-up): https://poixe.com/pricing
