---
title: "Poixe AI top-up guide: Alipay, WeChat Pay, cards, invoices and the $5 minimum (December 2026)"
pubDatetime: 2026-12-24T09:15:00Z
modDatetime: 2026-12-24T09:15:00Z
description: "How to add credit to Poixe AI in December 2026: online top-up through Stripe (Link, Visa/Mastercard, ACH, Alipay, WeChat Pay), manual top-up for contracts and invoices, the $5 minimum, the USD balance, the 8.0 折 billing rule, and the invoice threshold that rules out web orders."
tags: [poixe, api-gateway, billing, payment, alipay]
draft: false
ogImage: "../../../assets/images/blog/poixe-ai-top-up-payment-methods-cover.png"
---

![Poixe docs page for billing top-up](../../../assets/images/blog/poixe-ai-top-up-payment-methods-cover.png)

*Poixe's official docs page for billing top-up (docs.poixe.com, English version, captured 24 December 2026).*

Poixe AI runs on a prepaid balance: you add money first, then every API call deducts the discounted cost of the tokens it used. If you are coming from Claude Code, Codex CLI or a single-model vendor account, the awkward part is usually not the API — it is figuring out **how to get money in** from wherever you are paying from. This guide pulls the rules out of Poixe's own docs ([top-up](https://docs.poixe.com/en/docs/dashboard/top-up), [invoicing](https://docs.poixe.com/en/docs/enterprise/invoicing), [pricing](https://docs.poixe.com/en/docs/models-pricing/pricing)) and adds what the pages don't say out loud.

## The numbers first

| Item | Value | Source |
|---|---|---|
| Balance currency | USD (billing and balance are both USD) | Top-up docs |
| Minimum top-up | $5 | Pricing page / account checklist |
| Charge model | Official list price, then platform discount (8.0 折 = 20% off) deducted from balance | Pricing docs |
| Payment processor | Stripe | Top-up docs |
| Channels listed | Link, Visa/Mastercard cards, ACH transfer, Alipay, WeChat Pay — "what the payment page shows is what is available" | Top-up docs |
| Invoice | Manual top-up only, order ≥ ¥500, item "信息技术服务" (IT services) | Invoicing docs |
| Models reachable with the same balance | 188 IDs in `/v1/models`, checked 24 Dec 2026 | api.poixe.com |

## Online top-up, step by step

This is the self-serve path and the one you want as an individual or a small team: order yourself, pay online, balance lands fast.

1. Open the billing page at [poixe.com/billing](https://poixe.com/billing) and pick **Online Top-Up**.
2. Choose the amount, in **USD**.
3. Click **Top Up** to reach the order confirmation screen.
4. Click **Confirm Payment** and finish on the payment page.
5. When the payment succeeds the balance updates on its own. If it lags, refresh once or twice — the docs call out short cache/sync delays.

If the payment fails or times out, don't start over blindly: the billing page keeps an order history. Check the status there, then re-initiate the payment from that record. That keeps a double charge from looking like a lost charge.

One caveat worth repeating: the docs list the payment channels as *typical*, with the payment page as the authority. Stripe's available methods depend on the account, the region and the currency, so do not build a workflow that assumes a specific one will be there every time — check on the first top-up and keep a card fallback.

## Manual top-up: contracts, invoices, wire transfer

Manual top-up is the enterprise lane. Use it when you need:

- an invoice (发票),
- a purchase contract or framework agreement,
- a corporate bank transfer (对公汇款) or other custom settlement,
- a large top-up split across several payments.

You switch to **Manual Top-Up** on the billing page and contact the team through the entry there. The docs also list three support WeChat IDs for this: `echo_20245`, `fd-xiaoguai`, `bitdark`.

The invoice rules are where teams get stuck, so read them before you pay:

| Rule | Detail |
|---|---|
| Threshold | Order amount must be **≥ ¥500** |
| Route | Invoices only through **manual top-up / manual order** |
| Web orders | **Cannot** be invoiced |
| Line item | Only "信息技术服务" (information technology services) |
| Re-issue | Not supported |
| Sample | You can request a sample invoice before ordering |

Wire transfer works like this: tell the team the amount and account details, they confirm the order and hand over the corporate bank account, you send the money and upload the receipt, and they credit the balance after checking it. For a contract, bring the company entity info, the purchase amount and period, and any compliance requirements.

## How the balance is actually spent

Poixe's billing docs describe a three-step deduction on every request: compute the official vendor cost from list prices, apply the platform discount, then deduct the discounted amount. The docs' own example: a model priced at $1 per million tokens with 20% off means a million-token request costs $1 officially and **$0.80** from your balance.

![Poixe docs page explaining the billing calculation](../../../assets/images/blog/poixe-ai-top-up-payment-methods-2.png)

*The billing-logic page: official price → platform discount → balance deduction.*

Two details that change what you pay:

- **Provider routing changes the price.** The same model name can be served by several vendors with different standard pricing and slightly different response shapes. Leaving `default` routing spreads load across vendors; naming a provider pins both price and format.
- **The old Level system is gone.** Poixe retired its user-level discount ladder on 8 December 2026 and unified on "official price + platform discount". Unspent balance from the old system keeps the discount it was bought under.

The same landing spot works for whatever you're calling: OpenAI-compatible clients use `https://api.poixe.com/v1`, Gemini-native calls use `https://api.poixe.com/v1beta/models/<id>:generateContent` with `x-goog-api-key`, and Anthropic-compatible clients use `https://api.poixe.com` without `/v1`.

## Do you need to top up at all?

Not necessarily. Around 106 of the models on the platform sit in the free pool — the [free-models page](https://poixe.com/products/free) sells it as "57%+ of models free" — so you can run small tests and light chat traffic without adding a cent. A balance becomes necessary when you want the paid tier: Claude, GPT, Gemini 4, the coding models, and anything with prompt caching.

## Quick FAQ

**Can I pay with Alipay or WeChat Pay?** They are on the docs' list of typical online channels, processed by Stripe. Confirm on the payment page the first time.

**What currency is my balance in?** USD. Topping up "in dollars" does not mean you pay list price — the discount is applied at deduction time, so effective spend stays below official pricing.

**My payment went through but the balance didn't move.** Wait a minute, refresh, then check the order history. If the order shows paid and the balance is still short, open the billing page entry to support with the order details.

**Is there a refund policy?** The public docs don't describe one. Ask before a large manual top-up; that is also the moment to settle contracts and invoicing.

## Sources

- Poixe docs, billing top-up: https://docs.poixe.com/en/docs/dashboard/top-up (Chinese: https://docs.poixe.com/cn/docs/dashboard/top-up)
- Poixe docs, invoices and contracts: https://docs.poixe.com/en/docs/enterprise/invoicing
- Poixe docs, model pricing and the 8.0 折 billing rule: https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe pricing page: https://poixe.com/pricing
- Poixe model list, 188 IDs checked 2026-12-24: https://api.poixe.com/v1/models
- Poixe free models page: https://poixe.com/products/free
- Screenshots: docs.poixe.com, captured 24 December 2026.
