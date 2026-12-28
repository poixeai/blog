---
title: "OpenAI API free credits in 2026: no signup credit, a $5 minimum, and the 3 routes that still work"
pubDatetime: 2026-12-28T06:40:00Z
modDatetime: 2026-12-28T06:40:00Z
description: "OpenAI does not give new API accounts free credits in 2026: prepaid billing starts at $5, auto-reload is on by default, and purchased credits expire after a year. What still counts as free is narrower: monthly API credits on ChatGPT Pro ($100/$200/$500) and Business seats, daily tokens for orgs that share API data, and the free moderation endpoint. Plus what $5 buys on OpenAI vs Poixe AI at 8 折."
tags: [openai-api, free-credits, api-pricing, chatgpt-pro, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/openai-api-free-credits-cover.png"
---

![OpenAI's "API credits for ChatGPT subscribers" doc, showing the Credit amounts table, 28 December 2026](../../../assets/images/blog/openai-api-free-credits-cover.png)

*OpenAI's developer doc on subscriber API credits, captured 28 December 2026. The table is the whole benefit: credits scale with the plan, not with your project.*

"Does the OpenAI API give free credits?" is still one of the most-searched API questions, and in December 2026 the answer is short: **no signup credit, and new accounts are prepaid from the first call.** The free things that do exist are narrower than the blog posts suggesting otherwise, and three of them are worth knowing if you are trying to run a hobby project without paying per token. Here is the current state, straight from OpenAI's own billing, rate-limit and credits docs, checked on **28 December 2026**.

## Does OpenAI give free credits to a new API account?

No. OpenAI's prepaid billing help page says new API accounts use prepaid billing: you buy credit before using the API, **the minimum purchase is $5, and the default amount is $10**. Two defaults on that screen cost people money:

- **Use auto-reload is on by default** during setup. If you keep it on, OpenAI buys more credit when your balance drops below the threshold. Turn it off before you confirm the purchase if $5 is all you want to spend.
- **Purchased credits expire after one year** (credits bought in Japan after 13 November 2026 expire after **180 days**), and they are **non-refundable** unless the law, a contract or an approved exception says otherwise. OpenAI also states it cannot extend the expiration date of purchased credits or credit grants.

There is a "Free" row in OpenAI's usage-tier table, which is where a lot of the confusion comes from. It qualifies as a rate-limit tier — user must be in an allowed geography, **$100 / month** usage limit — and the doc is explicit that usage tiers describe rate limits. The Free tier is a ceiling on how much you can spend once you have a balance, not money in the account. The data-sharing help page puts the same condition plainly: "You need a positive account balance to use OpenAI models and the free tokens."

![OpenAI's usage tiers table: Free ($100/month limit), Build ($5 in purchases), Launch ($100), Grow ($500)](../../../assets/images/blog/openai-api-free-credits-2.png)

*OpenAI's usage tiers, captured 28 December 2026. Build starts at $5 in total credit purchases; the tier changes your rate limits, not your balance.*

## The 3 routes that still give you free OpenAI usage

| Route | What you get | Who qualifies |
|---|---|---|
| ChatGPT Pro / Business API credits | $100, $200 or $500 per month on Pro; $20 per paid Standard seat and $100 per paid Premium seat on Business, pooled and capped at $500 per workspace per month | Paid Pro or Business subscription at least 7 days old, same email on both accounts |
| Data-sharing daily tokens | Up to 250,000 + 2.5M tokens a day (Build); 1M + 10M a day (Launch and Grow) | Orgs OpenAI marks eligible that opt in to share API inputs and outputs |
| Moderation endpoint | Free model; Free tier 250 RPM, 5,000 RPD, 10,000 TPM | Any key |

A few conditions that trip people up. For the subscription credits, you must own both the ChatGPT subscription (or Business workspace) and the receiving API organization, and use the **same email** on both accounts. Free trials and complimentary subscriptions do not qualify, and **Plus, Go, Free, Enterprise, Edu and legacy Codex seats are not eligible** either. For the data-sharing tokens, only an organization owner can opt in, accounts with Zero Data Retention enabled cannot, and the complimentary tokens apply only to the traffic you actually share — overage is billed at normal rates.

## What the ChatGPT-credit route is really worth

The arithmetic is 1:1: a $100 Pro tier carries $100 of monthly API credits, $200 carries $200, $500 carries $500, and Business seats pool up to $500 per workspace per month (or $6,000 on annual billing). Three catches:

1. **Unused credits expire at the end of the billing cycle and do not roll over**, and your first grant is prorated for the days left in that cycle.
2. **Codex usage through API keys is not supported by this benefit**, and the credits do not raise your ChatGPT or signed-in Codex limits.
3. If you downgrade to Plus, Go or Free, the API organization link is removed at the end of the billing cycle. Cancelling alone does not revoke credits already issued — you can spend them until they expire.

The credits cover Responses, the Agents API (including OpenAI-hosted sandbox charges), Decisions, GPT-Live and Realtime, Images, and built-in tools such as web search, file search and Code Interpreter. Free credits are used before purchased ones. When the balance reaches zero, requests fail with **HTTP 429 and error code `credit_balance_exhausted`** — which looks like a rate limit in logs and is actually an empty wallet.

## If you do not have a Pro subscription

Poixe AI is the cheapest same-shape alternative we can check first-hand: **$5 minimum top-up** (the same floor as OpenAI), **8 折** on list price, **188 model IDs** in `/v1/models` on 28 December 2026, and a free page that its `free_models` endpoint lists **106** model names under. Base URL is `https://api.poixe.com/v1` (OpenAI-compatible), so the same key works with the OpenAI SDK.

What $5 actually buys, assuming 90% input / 10% output tokens and OpenAI's list prices:

| Model | OpenAI list (in / out per 1M) | Poixe at 8 折 | $5 on OpenAI | $5 on Poixe |
|---|---|---|---|---|
| `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 | 35.7M tokens | **44.6M** |
| `gpt-4o-mini` | $0.15 / $0.60 | $0.12 / $0.48 | 25.6M tokens | **32.1M** |
| `gpt-6.2-sol` | $2.00 / $10.00 | $1.60 / $8.00 | 1.8M tokens | **2.2M** |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 | 0.4M tokens | **0.6M** |

One pricing trap on the cheapest model: OpenAI's `gpt-6-luna` page notes that prompts over **272K input tokens** are priced at 2x input and cache rates and 1.5x output for the full request, so a long-context batch is not the bargain the headline rate suggests. And if a site offers you a "free OpenAI API key", that key belongs to someone else's paid account — OpenAI's terms prohibit sharing keys, and revoked balances are the usual ending.

## Sources

- [API credits for ChatGPT subscribers (OpenAI docs)](https://developers.openai.com/api/docs/guides/chatgpt-api-credits)
- [Setting up and managing prepaid API billing (OpenAI Help)](https://help.openai.com/en/articles/8264644-setting-up-and-managing-prepaid-api-billing)
- [Sharing feedback, evaluation and fine-tuning data with OpenAI — complimentary daily tokens](https://help.openai.com/en/articles/10306912-sharing-feedback-evaluation-and-fine-tuning-data-and-api-inputs-and-outputs-with-openai)
- [API credits benefit for eligible ChatGPT subscriptions (OpenAI Help)](https://help.openai.com/en/articles/20001626-api-credits-benefit-for-eligible-chatgpt-subscriptions)
- [Rate limits and usage tiers (OpenAI docs)](https://developers.openai.com/api/docs/guides/rate-limits)
- [omni-moderation-latest rate limits (OpenAI docs)](https://developers.openai.com/api/docs/models/omni-moderation-latest)
- [gpt-6-luna pricing (OpenAI docs)](https://developers.openai.com/api/docs/models/gpt-6-luna)
- [Poixe AI pricing](https://poixe.com/pricing) · [Poixe AI docs](https://docs.poixe.com)
