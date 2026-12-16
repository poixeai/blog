---
title: "OpenKey.Cloud shuts down December 31, 2026: claim Poixe credits, move your balance, swap the endpoint"
pubDatetime: 2026-12-16T16:32:00Z
modDatetime: 2026-12-16T16:32:00Z
description: "OpenKey.Cloud stops processing API requests on December 31, 2026. What the official notice says: immediate top-up freeze, $1/$5 migration credits for accounts registered before Jan 20, 2026, how remaining balance is converted to Poixe USD, and the endpoint/model checklist for switching."
tags: [openkey, api-gateway, migration]
draft: false
ogImage: "../../../assets/images/blog/openkey-shutdown-poixe-cover.png"
---

![OpenKey.Cloud homepage with the official shutdown notice modal](../../../assets/images/blog/openkey-shutdown-poixe-cover.png)

*OpenKey.Cloud's homepage announcement: operations end December 31, 2026, with a link to the migration guide. Image: openkey.cloud screenshot, 2026-12-16.*

OpenKey.Cloud, the one-api-based LLM gateway that has been running since July 2023, is switching off. The official notice published December 10, 2026 is blunt: OpenKey stops top-ups immediately, **stops handling API requests on December 31, 2026**, and keeps user data for one year afterwards to settle balance transfers and refunds. Everything moves to Poixe AI, built by the same team, which the notice says already handles all of OpenKey's model requests on its backend.

If you still have an OpenKey key in a script or a coding agent, this is the month to move it. Here is the notice condensed, plus what the switch actually looks like.

## Timeline

| Date | What happens |
|---|---|
| December 10, 2026 | Top-ups and maintenance stop; balance migration and refund requests open |
| December 31, 2026 | OpenKey officially stops operating — no API requests processed |
| One year after shutdown | User and order data retained for pending transfers, refunds and support |

## Migration credits: $1 or $5, claim manually

Accounts registered **before January 20, 2026** with a bound email qualify:

| OpenKey account | Poixe credit |
|---|---|
| Regular user | $1 |
| Paid user (any top-up record) | $5 |

Credits are not automatic. Register on [poixe.com](https://poixe.com) using the **same email** as your OpenKey account, then open the [migration claim page](https://poixe.com/programs/migration-openkey) and click claim. Credits only offset API usage on Poixe and cannot be withdrawn. This is separate from any remaining balance you transfer.

## Moving your remaining balance

Balances do not transfer automatically, because the two platforms bill differently. OpenKey prices its tokens at **12x the official rate** and sells credits at roughly **1 RMB = 1 USD of OK credit**, so a dollar of OK credit is not a dollar of official spend. Poixe holds a plain **USD balance** and deducts the official price of a request multiplied by a platform discount (currently **8.0折**, i.e. 20% off official pricing on the price table). Support converts what is left by working backwards to what you actually paid:

1. Work out what share of your purchased credits is still left.
2. Apply that share to the RMB you originally paid.
3. Convert that RMB amount to USD at the current exchange rate and credit your Poixe balance.

The docs walk through it with an example: 500 RMB bought 1,000 USD of OK credit; 600 USD of credit remains (60%), so the corresponding payment is 300 RMB; at about 7 RMB per USD that becomes **$42.86** in Poixe balance. If you would rather not continue on Poixe at all, the notice says you can contact support to request a refund of the remaining paid balance instead, subject to order verification.

One billing change to know: Poixe retired its old user **Level system on December 8, 2026** in favour of the unified official-price-plus-discount model. Remaining balances keep the discount they were topped up under, but the next top-up may be repriced at the current unified rate — check [poixe.com/pricing](https://poixe.com/pricing) before committing.

![Poixe docs page for the OpenKey migration program](../../../assets/images/blog/openkey-shutdown-poixe-docs.png)

*The Poixe docs' Migration Program page, including the December 8 pricing notice. Image: Poixe docs screenshot.*

## The switch checklist

1. **Register on Poixe** with your OpenKey email (needed for credits).
2. **Claim the credits** on the migration page.
3. **Contact support** for balance transfer or refund — have your account emails, the amount you want moved and order screenshots ready.
4. **Create a new API key** in the Poixe dashboard; top-ups start at $5.
5. **Update Base URL, key and model names** in every app and client:
   - OpenAI-compatible / Responses clients (OpenAI SDK, Codex CLI, OpenCode): `https://api.poixe.com/v1`
   - Anthropic Messages clients (Claude Code): `https://api.poixe.com` — without `/v1`
   - Model IDs: check `GET https://api.poixe.com/v1/models` (186 models at the time of writing) or the [docs model list](https://docs.poixe.com/en/docs/models-pricing/models). Provider prefixes like `openai/gpt-5.2` pin a provider; the `:free` suffix selects free-tier models and only works over Chat Completions with default routing.
6. **Test a request**, then retire the old key.

Worth knowing on the new platform: free models exist — 106 of the 186 listed models are callable free per [poixe.com/products/free](https://poixe.com/products/free), split into two daily-refreshed quotas. Four API protocols are supported (Chat Completions, Responses, Anthropic Messages, Gemini Content), so most clients only need a URL and key change. And requests that break at the connection level can be recovered through the [Recoveries API](https://docs.poixe.com/en/api-reference/extension-api/recoveries/overview) instead of being paid for twice.

## Sources

- OpenKey.Cloud shutdown announcement (community.poixe.com): https://community.poixe.com/t/topic/653 (published 2026-12-10, read 2026-12-16)
- OpenKey.Cloud homepage notice: https://openkey.cloud/ (screenshot 2026-12-16)
- Poixe docs — Migration Program (OpenKey users): https://docs.poixe.com/en/programs/migration-openkey
- Poixe docs — Model Pricing: https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe docs — Model Naming: https://docs.poixe.com/en/api-reference/introduction/model-naming
- Poixe docs — Base URL: https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI pricing: https://poixe.com/pricing
- Poixe free models: https://poixe.com/products/free
