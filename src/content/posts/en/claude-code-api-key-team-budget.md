---
title: "Claude Code API key for a team: per-token budgets, expiry, rate limits and model allow-lists (2026)"
pubDatetime: 2026-12-29T03:20:00Z
modDatetime: 2026-12-29T03:20:00Z
description: "One Claude Code API key passed around a team chat is how surprise bills and lockouts start. On Poixe AI every token can carry its own USD budget, expiry date, request rate and model allow-list — plus the two-balance rule that decides when a key stops working. Budget math at the 8.0 折 rate, in one table."
tags: [claude-code, api-key, teams, cost-control, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-api-key-team-budget-cover.png"
---

![Poixe Docs — Create a Token: name, expiration, authorized quota, quantity, then optional rate limits and model restrictions](../../../assets/images/blog/claude-code-api-key-team-budget-cover.png)

*Poixe Docs, "Create a Token", captured 2026-12-29. The four creation fields plus the two optional restrictions are the whole access-control model.*

The first thing most teams do after buying LLM credits is paste one API key into a group chat. The second thing they do, three weeks later, is try to work out who spent the money. A relay key can be scoped per person or per job, and on Poixe AI the scoping is done at token creation: a USD budget, an expiry date, an optional request rate and an optional model list. None of it costs anything extra.

## What each token field actually controls

Per [Poixe's token docs](https://docs.poixe.com/en/docs/dashboard/create-tokens), a token (also called an API key in the console) is the unit of budget and restriction:

| Field | What it does | Sensible default for a team |
|---|---|---|
| Name | Label on the token, and the filter key in logs | `team-alice`, `ci-tests`, `prod-backend` |
| Expiration | Token stops working after this date | 30–90 days for people; 7 days for a trial |
| Authorized quota | USD budget cap for this token, or unlimited | One member's monthly share, never unlimited |
| Quantity | Create several tokens in one go | One batch per onboarding round |
| Rate limit | At most M requests every N seconds, per token | Low for scripts, higher for an IDE |
| Model restrictions | Which models the token may call | Text models only for Claude Code users |

The plaintext value is shown in full at creation and not kept on display afterwards, so copy it then. Editing later covers quota, expiry and the restrictions; disabling is reversible, deleting is not.

## The two-balance rule

This is the part people miss. A token's authorized quota is a cap, not a wallet. Poixe's [API key doc](https://docs.poixe.com/en/api-reference/introduction/api-keys) states two rules:

1. **Insufficient account balance** — the request fails even if the token still has budget left.
2. **Insufficient token balance** — when the account is fine but the token's own budget is used up, the token is **automatically disabled** rather than just rejecting the next call.

So the account balance is the real ceiling, and the per-token quota is how you stop one person or one runaway script from eating it. That auto-disable is also a safety feature: a leaked or looping key with a $20 cap can burn $20 and then stops on its own, without anyone watching a dashboard.

## What a budget actually buys

Poixe bills listed models at 8.0 折 of the vendor's list price, minimum top-up $5 (2026-12-29). One task mixes input and output, so the honest unit for planning is a **blended** figure: assume 75% input and 25% output — roughly the split of a coding agent that keeps re-sending context and writes short diffs.

| Model | List in / out (per 1M) | At 8.0 折 | Blended 3:1 | $20 buys | $50 buys | $200 buys |
|---|---|---|---|---|---|---|
| claude-opus-5-6 | $4 / $20 | $3.20 / $16.00 | $6.40 | 3.1M | 7.8M | 31.3M |
| claude-sonnet-5-6 | $2 / $10 | $1.60 / $8.00 | $3.20 | 6.3M | 15.6M | 62.5M |
| claude-haiku-5-5 | $0.10 / $0.50 | $0.08 / $0.40 | $0.16 | 125M | 312M | 1,250M |
| gpt-6-luna | $0.10 / $0.50 | $0.08 / $0.40 | $0.16 | 125M | 312M | 1,250M |
| gemini-4-neon | $3 / $15 | $2.40 / $12.00 | $4.80 | 4.2M | 10.4M | 41.7M |
| qwen3-coder-480b-a35b-instruct | $0.82 / $3.28 | $0.656 / $2.624 | $1.15 | 17.4M | 43.6M | 174.2M |

Read that table before setting caps. A $20 token on Opus 5.6 is about 3.1 million blended tokens — at 100k tokens per coding task, that is roughly 30 tasks. The same $20 on Haiku 5.5 or GPT-6 Luna is 125M, about 1,250 tasks at the same rate. If you hand out Opus budgets without a model restriction, expect the first cap to vanish quickly.

## Splitting keys without annoying everyone

- **One token per person, not per team.** Name it after the person, cap it, expire it. When someone leaves, disable one token instead of rotating the shared one for everybody.
- **Separate the robots.** CI, a cron script and an IDE have different failure modes; give each its own token so the logs tell you which one looped.
- **Use model restrictions to enforce the tier.** The cheapest guard against "I just tried Opus for a rename" is a token that cannot see Opus. Text-only tokens also keep image-generation models, which have their own billing rows, out of reach of a coding key.
- **Rate limits are extra, not instead.** Poixe's [rate-limits doc](https://docs.poixe.com/en/docs/models-pricing/rate-limits) describes a global, account-level limit shared by all your models; a per-token limit is an additional constraint on top of it. A low per-token rate will not raise your account ceiling.
- **Create in batches.** The quantity field makes several tokens in one go, which is handy when onboarding a class or a squad.

## Auditing what happened

Logs live at `poixe.com/log` and, per [the docs](https://docs.poixe.com/en/docs/dashboard/logs), only **successfully billed** requests are recorded, kept for a **rolling 3 days**. Each row carries the token name, requested vs processed model, requested vs processed vendor, prompt/completion/cache token counts, cost with the discount factor, and latency; the detail view adds a request ID, routing and the request origin IP. You can filter by token name, which is the reason to name tokens after people and jobs.

Three days is short. If you need a month of spend by person, export or screenshot the filtered log on a schedule; the documented APIs cover account balance, not a per-token usage report. Account-level queries use a different credential: a **system token** (maximum 5 per account, created under Account Settings → System Tokens) that cannot call models and is not interchangeable with an API token. Note that the documented balance path `GET https://sys.poixe.com/api/account/balance` returned **404** when we checked on 2026-12-29, while `https://sys.poixe.com/api/account` answered 401 without a token — test before you build a monitor on it.

Top-ups run through Stripe: Link, Visa/Mastercard, ACH, Alipay and WeChat Pay. Manual top-up exists for contracts, invoices and corporate payment.

## So what

Sharing a key is fine; sharing an unscoped, non-expiring, unlimited key is how teams end up debugging a bill instead of a bug. The setup that survives contact with a real team is boring: one token per person and per robot, a USD cap tied to the table above, a 30–90 day expiry, a model allow-list that excludes the expensive tier, and a weekly log export because the records only last three days.

## Sources

- [Create a Token — Poixe Docs](https://docs.poixe.com/en/docs/dashboard/create-tokens)
- [API Keys (key balance, account balance, auto-disable) — Poixe Docs](https://docs.poixe.com/en/api-reference/introduction/api-keys)
- [Rate Limits — Poixe Docs](https://docs.poixe.com/en/docs/models-pricing/rate-limits)
- [View Logs (3-day rolling retention, fields) — Poixe Docs](https://docs.poixe.com/en/docs/dashboard/logs)
- [System Tokens (5 per account, not interchangeable) — Poixe Docs](https://docs.poixe.com/en/docs/dashboard/system-tokens)
- [Top Up (Stripe, payment methods, manual top-up) — Poixe Docs](https://docs.poixe.com/en/docs/dashboard/top-up)
- [Protocols — Poixe Docs](https://docs.poixe.com/en/api-reference/introduction/protocols)
- [Poixe AI pricing](https://poixe.com/pricing) · price_v2 checked 2026-12-29
