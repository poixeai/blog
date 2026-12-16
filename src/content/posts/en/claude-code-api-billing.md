---
title: "Claude Code API billing explained: credits, logs and the 20% discount (2026)"
pubDatetime: 2026-12-16T20:00:00Z
modDatetime: 2026-12-16T20:00:00Z
description: "How a Claude Code API bill is built on a relay: official token price, platform discount, prepaid balance, the log fields that explain each charge, and how to read your balance from a script."
tags: [claude-code, pricing, api-gateway, api-tips]
draft: false
ogImage: "../../../assets/images/blog/claude-code-api-billing-cover.png"
---

![Poixe docs page on viewing call logs](../../../assets/images/blog/claude-code-api-billing-cover.png)

*Poixe docs, View Logs (captured 2026-12-17): every successfully billed request is recorded, kept for three days.*

"Claude Code API billing" is one of the most completed searches around Claude Code — people want to know what credits are, how usage is billed, and why the number in the dashboard does not match their own maths. On a prepaid gateway the answer is mechanical: there is no subscription, no seat, no monthly invoice to decipher. Each request is priced, discounted, and subtracted from a USD balance. Here is the whole chain, with the numbers from 2026-12-17.

## How a single request is priced

Poixe AI's pricing docs describe three steps, in this order:

1. **Official fee** — token counts (input, output, cache) multiplied by the model vendor's official unit price.
2. **Platform discount** — the platform's uniform discount is applied to that official fee.
3. **Deduct** — the discounted amount is taken from your balance.

The discount is **8.0 折**, i.e. 80% of the official USD list price, or 20% off. The docs' own example: a model listed at $1 per 1M tokens, 1M tokens consumed → official fee $1.00, deducted $0.80. That is also why topping up in USD still comes out cheaper than paying the vendor directly.

For the Claude models used with Claude Code (prices per 1M tokens, snapshot 2026-12-17):

| Model ID | Official in / out | Billed at 8.0 折 |
|---|---|---|
| claude-haiku-5-5 | $0.10 / $0.50 | $0.08 / $0.40 |
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 |

A worked day on `claude-sonnet-5-5`: 2M input tokens and 200K output tokens, no cache hits. Official fee = 2 × $2.00 + 0.2 × $10.00 = **$6.00**; what leaves your balance = **$4.80**. Cache reads are billed at a fraction of the input rate and are listed separately in the log.

## Credits, balance and top-ups

There is no separate "credit" product. What you buy is balance, denominated in **USD**: top-ups and accounting are both in dollars. The minimum top-up is **$5**, so a first test costs less than a sandwich.

Online top-up runs through Stripe and the docs list the methods usually offered: Link, bank cards (Visa / Mastercard), ACH transfer, Alipay and WeChat Pay — "as shown on the payment page". Manual top-up exists for invoices, contracts and large or custom settlement. Balance is credited immediately after a successful payment, with occasional short sync delays you can check in billing history.

## Where each charge is visible

The console log at `poixe.com/log` is the receipt. Per the docs, the platform records **every successfully billed request** and keeps only the **most recent 3 days**, rolling. Each row typically shows:

- time, and the **token name** used (so per-app tokens are easy to separate);
- **requested model** vs **processed model** — they can differ when routing picks a variant;
- **requested vendor** vs **processed vendor** — whether the default route was used and who actually served it;
- token counts: prompt, completion, cache;
- cost: theoretical consumption, actual spend, and the discount factor;
- latency split (upstream, system, total) and response type (stream / non-stream).

The detail view adds the request ID, creation time, response status, routing information, a fuller billing breakdown and the request origin. That is enough to reconcile a charge, or to prove a latency complaint is upstream rather than your network. Because of the 3-day window, save the fields you need (request ID, model, cost, time) in your own database if you need monthly accounting.

## Reading the discount column correctly

Two columns confuse people. **Theoretical consumption** is the official fee before the discount; **actual spend** is what was deducted — they should differ by the discount factor. If actual spend equals theoretical consumption, check whether you are looking at a free model (106 of the 186 models on the platform were free to call on 2026-12-17) or at a token that predates a discount change. The docs note that the old "Level" tier system was retired on 2026-12-08 and replaced by the uniform discount; unused balance from earlier top-ups keeps the discount it was bought at.

Also watch **processed model / vendor**. One model name can be served by several upstream providers at different standard prices. Leaving routing to `default` balances load across them; pinning `provider/model` fixes both the price and the response format. If a bill looks higher than expected, the vendor column answers it before anything else.

## Putting a ceiling on spend

Budget controls live on the token, not on the account:

- **Authorized quota** — assign a USD budget per token, or set it to unlimited;
- **Expiry** — a short lifetime for throwaway tests;
- **Rate limit and model restrictions** — cap requests per interval and limit which models the token may call;
- **Disable / delete** — stop a leaked or retired key instantly.

Practical pattern: one token per tool (`claude-code-laptop`, `ci-bot`, `test-script`) with a quota sized to its monthly ceiling. Then the log filter and the token's used/remaining quota answer "what did Claude Code cost me this month" without spreadsheets.

## Reading the balance from a script

Calling models and managing the account use different tokens on different domains — they are not interchangeable. A **system token** (created under Account Settings → System Tokens, up to 5 per account) talks to `sys.poixe.com` and today exposes the balance endpoint:

```bash
curl https://sys.poixe.com/api/account/balance \
  -H "Authorization: Bearer $POIXE_SYSTEM_TOKEN"
```

Keep it in a backend script or a local monitor, never in front-end code or a repository. A balance check before a long agent run is a cheap guard against a half-finished refactor stopping when the balance runs out.

## Four billing surprises worth knowing

| Symptom | Cause | Fix |
|---|---|---|
| Charged twice for one task | Client retried after the CDN's 120s timeout, but upstream finished and billed | Fetch the stored response via Recoveries instead of resending |
| Input cost stays high on repeated context | Cache affinity lost, so cache reads became full-price input | Keep one user + model on one channel; check cache tokens in the log |
| Same model, different price | `default` route hit a different vendor | Pin `provider/model` |
| Can't audit last month | Logs only keep 3 days | Archive request ID, model, cost, time yourself |

None of these are hidden fees; they are the places where a prepaid token bill diverges from a naive tokens × price estimate. Read the log for one real task and the arithmetic lines up.

## Sources

- Poixe docs — Pricing (three-step billing, 8.0 折 example, Level retirement): https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe docs — View Logs (fields, 3-day retention): https://docs.poixe.com/en/docs/dashboard/logs
- Poixe docs — Billing top-up (USD, Stripe methods, manual top-up): https://docs.poixe.com/en/docs/dashboard/top-up
- Poixe docs — Create a Token (quota, expiry, restrictions): https://docs.poixe.com/en/docs/dashboard/create-tokens
- Poixe docs — System Tokens (sys.poixe.com, balance API): https://docs.poixe.com/en/docs/dashboard/system-tokens
- Poixe docs — Rate limits: https://docs.poixe.com/en/docs/models-pricing/rate-limits
- Poixe AI pricing page: https://poixe.com/pricing
- Poixe AI free models: https://poixe.com/products/free
- Model list: https://api.poixe.com/v1/models (186 models, checked 2026-12-17)
