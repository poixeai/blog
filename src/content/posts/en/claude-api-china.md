---
title: "Claude API in China: Access, Payment and Claude Code Setup (2026)"
pubDatetime: 2026-12-16T18:05:00Z
modDatetime: 2026-12-16T18:05:00Z
description: "Anthropic's Supported Regions Policy leaves China and Hong Kong off the list, and it covers the API and Claude Code. Here is how developers there connect in practice: relay base URL, Stripe top-up with Alipay and WeChat listed, 20% off list, and a three-line Claude Code config."
tags: [claude-code, claude-api, api-gateway, china]
draft: false
ogImage: "../../../assets/images/blog/claude-api-china-cover.png"
---

![Anthropic Supported Regions Policy page, effective Nov 12, 2026](../../../assets/images/blog/claude-api-china-cover.png)

*Screenshot: Anthropic Supported Regions Policy (captured 2026-12-17). The page lists supported countries alphabetically; China and Hong Kong are not on it.*

If you are a developer in mainland China and you try to sign up for the Claude API, the blocker is not a network error. It is a policy document. Anthropic's **Supported Regions Policy** is explicit that both the API and Claude Code are covered by the country list, and that anything not listed is unsupported:

> "Anthropic's products and services — including our apps (such as Claude.ai, Claude Code, and Cowork), our API and developer platform, and Claude models offered through cloud platforms and authorized resellers — are available only in the countries and regions listed below."
>
> "Any country or region not listed is unsupported."

The policy is effective **November 12, 2026**. As of December 17, 2026, the published list includes Taiwan and Singapore but does not include China or Hong Kong. That leaves two practical questions: how do developers there call Claude models at all, and how do they pay for it?

## What developers in China actually use

An **Anthropic-compatible API relay** — a provider that exposes the same Messages API and bills you in USD. Poixe AI is one: its Anthropic endpoint is `https://api.poixe.com`, and the same key also works for OpenAI Chat Completions (`https://api.poixe.com/v1`) and OpenAI Responses (Codex CLI). The catalog returns **186 models**; the Claude ones use hyphenated IDs:

| Model ID | Official in / out | Poixe AI (8.0 折) in / out |
|---|---|---|
| claude-haiku-5-5 | $0.10 / $0.50 | $0.08 / $0.40 |
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 |
| claude-sonnet-4-6 | $3.00 / $15.00 | $2.40 / $12.00 |
| claude-opus-5 | $5.00 / $25.00 | $4.00 / $20.00 |

Every listed model is billed at 80% of the vendor's official USD price (the "8.0 折" badge on the pricing page), computed per request and deducted from a prepaid balance. Verify the exact ID with `GET https://api.poixe.com/v1/models` — `claude-sonnet-5-5` and `claude-sonnet-5` are different models at different prices.

## Paying for it from China

Top-ups are denominated in **USD**, with a **$5 minimum**. Poixe's billing docs describe two paths:

- **Online top-up** — self-service on the billing page, processed by **Stripe**. The docs say the payment page "usually includes" Link, bank cards (Visa / Mastercard), ACH transfer, **Alipay** and **WeChat Pay**, and that the exact options shown at checkout are authoritative.
- **Manual top-up** — for invoices, contracts, corporate purchase or large amounts; you contact the team to arrange it.

![Poixe AI docs Billing Top-Up page showing payment channels](../../../assets/images/blog/claude-api-china-2.png)

*Screenshot: Poixe AI docs, Billing Top-Up — Payment channels (2026-12-17).*

## Claude Code in three lines

Install Claude Code with the official installer (`curl -fsSL https://claude.ai/install.sh | bash`, or the PowerShell/CMD equivalent from Anthropic's docs), then point it at the endpoint with three environment variables:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-5
claude
```

The base URL has **no `/v1`** for Anthropic-protocol clients — that is the single most common setup mistake. Clients that speak OpenAI protocols use `https://api.poixe.com/v1` instead. On Windows the same values go in with `setx`. If you have never used Claude Code without a claude.ai login, the flow is covered step by step in [Claude Code without a subscription](https://poixeai.github.io/blog/posts/en/claude-code-without-subscription/).

## Free quota before you spend anything

Poixe runs a separate free resource for coding agents called **CLI2API**. Its Claude Code bucket is the same for free and paid accounts:

| Limit | Claude Code (CLI2API) |
|---|---|
| Requests per day | 200 |
| Requests per minute | 10 |
| Tokens per day | 2,000,000 |
| Tokens per minute | 100,000 |
| Models | claude-sonnet-4-6, claude-haiku-4-5-20251001 |

On top of that, **106 of the 186 models** are on the free list with daily quotas (5 requests/day for the large-cup bucket on free accounts, 50 for the small cup). That is enough to run a few real coding sessions before you decide to top up.

## Errors you will actually hit

- **Timeout at 120 seconds.** The main endpoint sits behind Cloudflare, which enforces a hard 120-second limit. Long agent runs should switch to the direct secondary endpoints `https://api-eu-central-1-dc8.poixe.com` or `https://api-eu-central-1-dc15.poixe.com`, which skip the CDN and allow roughly 600 seconds. A response that was already billed but cut off by a timeout can be retrieved with the [Recoveries API](https://poixeai.github.io/blog/posts/en/recoveries-api-recover-timed-out-response/).
- **400 "Conflicting API keys found across multiple auth headers".** Poixe accepts `Authorization`, `x-api-key` and `x-goog-api-key`, but if two of them carry different values the request is rejected before it reaches the model provider. Keep one header, or make the values identical. It does not mean the key is invalid.
- **403 "Token locked due to a potential leak".** The platform locks a key defensively if it appears in a public place. The account and balance are untouched; create a new token and delete the old one.
- **404 from Claude Code.** Check that `ANTHROPIC_BASE_URL` has no `/v1` suffix, and that `ANTHROPIC_MODEL` is an ID that exists in `/v1/models`.

The full list of status codes and response bodies is in [Poixe API errors and timeouts](https://poixeai.github.io/blog/posts/en/poixe-api-errors-timeout-troubleshooting/).

## Sources

- Anthropic Supported Regions Policy (effective Nov 12, 2026): https://www.anthropic.com/supported-countries
- Anthropic Claude Code setup docs: https://code.claude.com/docs/en/setup
- Poixe AI docs — Claude Code, Base URL, Billing Top-Up, Pricing: https://docs.poixe.com
- Poixe AI error reference — auth header conflict, token locked: https://docs.poixe.com/en/api-reference/introduction/errors/common/auth-header-conflict
- Poixe AI pricing page and model list (snapshot 2026-12-17): https://poixe.com/pricing and https://api.poixe.com/v1/models
- CLI2API free quotas: https://backend.poixe.com/api/tool/cli2api_free_model_summaries
