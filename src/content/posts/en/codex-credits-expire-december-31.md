---
title: "Codex credits: what a credit is worth, the per-model rates, and the 62,500 credits expiring December 31 (2026)"
pubDatetime: 2026-12-30T03:30:00Z
modDatetime: 2026-12-30T03:30:00Z
description: "OpenAI prices Codex credits at exactly 25× the API list price, so one credit buys $0.04 of tokens. Here is the Standard rate card for the models people actually run, how Fast and Ultrafast multiply it, how purchased credits expire, and what the one-time 62,500-credit grant from the September Pro 200 notice means before December 31, 2026."
tags: [codex, credits, openai, api-pricing, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/codex-credits-expire-december-31-cover.png"
---

![OpenAI's Pricing page, Token rates table: credits per 1M tokens by model, captured 2026-12-30](../../../assets/images/blog/codex-credits-expire-december-31-cover.png)

*OpenAI's Pricing page for ChatGPT and Codex, "Token rates" section, captured 2026-12-30. Credits per million tokens, Standard speed.*

"Codex credits" is the number that shows up in Settings > Usage when your plan's included allowance runs dry. It is also the thing people are checking this week: the one-time 62,500-credit grant that existing $200 Pro subscribers were told about on September 30 expires on December 31, 2026. Here is what the unit is, what it converts to, and where the meter lives.

## One credit is $0.04 of API tokens

Take the Standard rates and divide the credits by the API list price: GPT-6.3 Astra is 200 credits per million input tokens and $8 per million input tokens → 25. GPT-6.2 Sol: 50 credits, $2 → 25. GPT-6 Luna: 2.5 credits, $0.10 → 25. Same ratio on cached input and output. That gives a clean conversion:

**1 credit = $0.04 of list-price tokens.** 62,500 credits = $2,500, which is exactly the "$2,500 USD value" quoted in the September notice. This is a value benchmark, not a purchase price — the dollar cost of a credit depends on your plan or agreement.

The formula OpenAI prints is simple: multiply each token count by its rate, add them, divide by a million. Its own example on GPT-6.2 Sol: 10,000 uncached input tokens = 0.5 credits, 1,000 output tokens = 0.25 credits, 0.75 credits total. A typical Codex task on that model uses 2–15 credits.

## The Standard rate card

Credits per 1M tokens, Standard speed. Codex credit billing has **no separate cache-write charge**, which is a real difference from the raw API.

| Model | Input | Cached input | Output |
|---|---|---|---|
| GPT-6.3 Astra | 200 | 10 | 1,000 |
| GPT-6.2 Astra | 200 | 10 | 1,000 |
| GPT-6 Astra | 250 | 25 | 1,250 |
| GPT-6.2 Sol | 50 | 2.5 | 250 |
| GPT-6.1 Sol | 50 | 2.5 | 250 |
| GPT-6.1 Terra | 25 | 1.25 | 125 |
| GPT-6 Luna | 2.5 | 0.25 | 12.5 |
| GPT-5.3-Codex | 43.75 | 4.375 | 350 |

For reference, the USD usage-based rates OpenAI lists next to the table: GPT-6.3 Astra and GPT-6.2 Astra at $8 / $0.40 / $40, and GPT-6.2 Sol at $2 / $0.10 / $10 per million input, cached input and output.

## Fast and Ultrafast multiply the same meter

Speed modes are where credits disappear. Multipliers are relative to Standard, and "Credits / PAYG" covers purchased credits and Enterprise pay-as-you-go.

| Mode | Model | Included usage | Credits / PAYG |
|---|---|---|---|
| Fast | GPT-6.3 Astra, GPT-6.2 Astra, GPT-6.2 Sol | 2× | 2× |
| Fast | GPT-6.1 Sol, GPT-6.1 Terra, GPT-6 Astra, GPT-6 Sol, GPT-6 Luna | 2.5× | 2× |
| Ultrafast | GPT-6.2 Astra, GPT-6.2 Sol | 6× | 3× until Feb 28, 2027, then 6× |
| Ultrafast | GPT-6 Astra, GPT-6.1 Sol | 8× | 6× |

One footnote worth knowing: on ChatGPT Business, Fast uses the Standard rate through December 31, 2026.

## Where the meter lives, and what happens when it empties

- **Check it:** Settings > Usage in ChatGPT, Usage & Billing in the Codex app, the [Codex usage dashboard](https://chatgpt.com/codex/settings/usage), or `/status` inside a Codex CLI session.
- **Order of consumption:** your included plan allowance goes first (Plus: 5-hour and weekly; Pro: weekly, no 5-hour limit; Business Standard: both). After that, eligible requests on Plus and Pro can spend credits you already hold, or you can buy more.
- **While you wait:** text chats on Instant stay unlimited on ChatGPT.
- **Expiry:** purchased credits expire 12 months from purchase — 180 days if bought in Japan after November 13, 2026 — and unused credits do not roll over. Promotional credits follow their offer terms, which is why the grant below matters.

## The 62,500 credits that expire December 31, 2026

The grant came from an individual notice to existing $200 "Pro 200" subscribers on September 30, 2026, alongside an announced cut to Pro 200's Work and Codex allowance. The email, quoted by subscribers on Hacker News, says: a one-time grant of 62,500 usage credits (a $2,500 USD value), visible in Settings > Usage, expiring December 31, 2026.

Two things to keep straight. First, OpenAI **cancelled the Pro 200 allowance cut in October**; the grant was compensation for a change that didn't happen, and it has been reported as being consumed only after your included allowance runs out. Second, **OpenAI's public help pages don't list the 62,500 figure** — they point at your notice and the offer terms. So the only reliable check is your own Settings > Usage (or the Codex app's Usage & Billing). If a balance is sitting there, it is a use-it-or-lose-it pool for work that would otherwise hit your weekly limit.

## The other route: an API key, no credits involved

Credits only exist on ChatGPT and Codex plans. A Codex CLI session authenticated with an API key is billed per token at [API pricing](https://developers.openai.com/api/docs/pricing) instead — no allowance, no grant, no expiry, and the same models are on the menu.

On Poixe, the list price minus the 0.8 multiplier (`8.0 折`) reads like this, USD per million input / cached / output, checked 2026-12-30:

| Model | API list | Poixe 8.0× |
|---|---|---|
| GPT-6.3 Astra | 8.00 / 0.40 / 40.00 | 6.40 / 0.32 / 32.00 |
| GPT-6.2 Sol | 2.00 / 0.10 / 10.00 | 1.60 / 0.08 / 8.00 |
| GPT-5.3-Codex | 1.75 / 0.175 / 14.00 | 1.40 / 0.14 / 11.20 |
| GPT-6 Luna | 0.10 / 0.01 / 0.50 | 0.08 / 0.008 / 0.40 |

That 0.75-credit example is $0.03 at API list price and $0.024 on Poixe, and unlike the credits path Poixe's price sheet also lists a cache-write line (GPT-6.3 Astra: $10 per million list, $8.00 at 8.0×). Poixe's `/v1/models` listed 188 IDs on 2026-12-30, top-ups start at $5, and the model IDs are the bare names (`gpt-6.3-astra`, `gpt-6.2-sol`), so a config swap is two lines.

Which makes sense depends on what you have. If you already pay for Pro and the 62,500 credits are still there, spend them before the 31st — they cost nothing extra. If you're topping up out of pocket, credits are metered at list price while the same tokens through an API key are 20% cheaper on a relay, and they don't expire in the same way.

## Sources

- OpenAI Help Center — [ChatGPT rate card for Plus, Pro, and Business](https://help.openai.com/en/articles/12642688-chatgpt-rate-card-for-plus-pro-and-business) (credit rates, no cache-write charge, its example, "Do credits expire or roll over?")
- OpenAI — [Codex pricing / Pricing](https://developers.openai.com/codex/pricing) and [learn.chatgpt.com/docs/pricing](https://learn.chatgpt.com/docs/pricing) (Standard token rates, USD rates, speed multipliers, plans)
- OpenAI — [Fast and Ultrafast modes](https://developers.openai.com/codex/agent-configuration/speed) (availability, Pro tier rules)
- Hacker News — [subscriber quote of the September 30 Pro 200 notice](https://news.ycombinator.com/item?id=49901067) (62,500 credits, $2,500 value, December 31, 2026 expiry)
- LATENT — [One Codex grant of 62,500 credits expires December 31, 2026](https://latent.tokyo/en/articles/2026-09-30-codex-62500-credits) (updated 2026-12-18; consumption after included allowance)
- Poixe AI — [Pricing](https://poixe.com/pricing) and `https://backend.poixe.com/api/tool/price_v2` (list price + 0.8 multiplier, cache-write line; checked 2026-12-30); `/v1/models` (188 IDs)
