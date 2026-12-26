---
title: "Perplexity gave paying Mac, Windows and CLI users 100,000 holiday credits (about $1,000): who gets them and how to check before January 2, 2027"
pubDatetime: 2026-12-26T08:30:00Z
modDatetime: 2026-12-26T08:30:00Z
description: "Perplexity CEO Aravind Srinivas announced 100,000 bonus credits on December 24, 2026 for paying users of the Perplexity Mac app and CLI, then added the Windows app half an hour later. At Perplexity's own rate of 100 credits = $1 that is about $1,000 of Computer usage, valid until January 2, 2027 at 11:59 p.m. PT (January 3, 15:59 Beijing). What credits actually pay for, how many tasks 100,000 covers, the spending order, expiry and auto-refill rules."
tags: [perplexity, free-credits, coding-agent, api-pricing, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/perplexity-holiday-credits-100000-cover.png"
---

![Perplexity Help Center page "How credits work on Perplexity" with the Quick version box stating "Today, 100 credits equals $1"](../../../assets/images/blog/perplexity-holiday-credits-100000-cover.png)

*Perplexity's help page for Computer credits, captured 2026-12-26. Source: perplexity.ai/help-center.*

If you searched for **Perplexity holiday credits** or **Perplexity free credits**, the short version: on **December 24, 2026**, Perplexity CEO Aravind Srinivas posted on X that the company has given **100,000 credits to all paying Perplexity Mac App and CLI users**, valid until **January 2, 2027 at 11:59 p.m. PT**. Half an hour later he added one line: **"Available for Windows app users too!"**

At Perplexity's published rate of **100 credits = $1**, the grant is worth about **$1,000** of Computer usage. It lands on a product that only opened to Mac and CLI on **December 17** and to Windows on **December 22**, so most people receiving it installed the app within the past week.

Two things it is not: it is not cash, and it is not API credit.

## Dates and who gets it

| Item | Value |
|---|---|
| Announced | Dec 24, 2026, 8:35 a.m. PT (16:35 UTC), @AravSrinivas on X |
| Amount | 100,000 credits |
| Face value | About $1,000 at Perplexity's rate of 100 credits = $1 |
| Who | Paying users of the Perplexity Mac app, the CLI (macOS/Linux) and, per the follow-up post, the Windows app |
| Deadline | Jan 2, 2027, 11:59 p.m. PT = Jan 3, 2027, 15:59 Beijing time |
| Where to see it | Usage page → Credits, or `/usage` in the CLI |

## What credits actually pay for

Credits are spent only by **Perplexity Computer**, the multi-step assistant. Ask searches are free of credits, and the help page is explicit that a credit prompt appears "only when a request runs through Computer, such as a Computer task or the Comet Assistant in Work mode." Perplexity CLI coding sessions are Computer sessions, which is why the holiday grant is relevant to coding.

Perplexity's own examples, converted to what 100,000 credits covers:

| Task type | Typical range (credits) | Roughly how many 100,000 covers |
|---|---|---|
| Quick fact or definition | 15–70 | 1,400+ |
| Multi-step research report | 350–950 | 105–285 |
| Data dashboard | 2,400–9,800 | 10–41 |
| Entire app or multi-day build | 15,000+ | about 6 |

Those ranges are illustrative, not guarantees — actual usage varies with the task.

![Perplexity help page table "How much a task costs" with four task types and their typical credit ranges](../../../assets/images/blog/perplexity-holiday-credits-100000-2.png)

*"These are examples, not guarantees." The task-cost table from Perplexity's credits help page, captured 2026-12-26.*

## How big is it next to plan allowances

| Plan | Monthly credits | One-time new-subscriber bonus |
|---|---|---|
| Consumer Pro | None — paid Pro gets weekly Computer usage instead (Light effort only) | 4,000 credits, expire in about 30 days |
| Consumer Max | 10,000 / month | 35,000 credits |
| Enterprise Pro | 500 / month | 8,000 credits |
| Enterprise Max | 15,000 / month | 40,000 credits |

The holiday grant equals **ten months of Max's included credits**, delivered in one window.

## The fine print that costs people credits

- **No cash value outside Perplexity.** Credits are personal to the account, cannot be transferred, sold or refunded, and only pay for eligible Perplexity features.
- **Bonus credits expire at a specific time on the expiry date**, not at the end of that day. On a desktop browser the Usage page shows each grant's date under **More details → Expires on**, without a time, so spend them before the date.
- **Spending order:** included weekly usage first (paid Consumer Pro), then **Bonus**, then monthly **Plan**, then **Purchased**. Purchased credits last longer but expire if Computer has not been used for a year.
- **Auto-refill is off by default.** If you turned it on earlier, its trigger is 500 credits on Pro and 2,500 on Max. Turn it off if you do not want a charge after the holiday balance runs out.
- **Eligibility is not published tier by tier.** The announcement covers paying app and CLI users; it says nothing about whether a brand-new subscription triggers the grant. Check your own Usage page before subscribing on that assumption. Enterprise seats have their own allowances.

## Checking the balance in two places

The Usage page (`perplexity.ai/account/usage`) lists current Bonus, Plan and Purchased balances, the expiry column and the auto-refill toggle. In the CLI, `/usage` or `perplexity computer usage` prints the same numbers.

## If you need API access instead

100,000 credits buy nothing outside Perplexity. If what you actually want is per-token access to the frontier models that Perplexity's harness routes between, that is a separate bill: on **Poixe AI**, `GET https://api.poixe.com/v1/models` returned **188 model IDs** on 2026-12-26, billed at **0.8× official list prices** (queried from `price_v2` the same day), with OpenAI-, Anthropic- and Gemini-compatible endpoints under one key — the OpenAI-compatible base URL is `https://api.poixe.com/v1`. The holiday grant never touches that meter, and the 0.8 discount does not expire on January 2.

## Sources

- [Aravind Srinivas on X, December 24, 2026: 100,000 credits for paying Mac app and CLI users](https://x.com/AravSrinivas/status/2136138812992725162)
- [Aravind Srinivas on X: "Available for Windows app users too!"](https://x.com/AravSrinivas/status/2136146558328643686)
- [Perplexity Help Center: How credits work on Perplexity](https://www.perplexity.ai/help-center/en/articles/13838041-how-credits-work-on-perplexity) (checked 2026-12-26)
- [Perplexity: Introducing Perplexity for Engineering (Dec 17, 2026)](https://www.perplexity.ai/hub/blog/introducing-perplexity-for-engineering)
- [Perplexity on LinkedIn: Perplexity for Engineering is now on Windows (Dec 22, 2026)](https://www.linkedin.com/posts/perplexity-ai_perplexity-for-engineering-is-now-on-windows-activity-7541209311478398976-Fgt0)
- [Poixe AI model list](https://api.poixe.com/v1/models) and `https://backend.poixe.com/api/tool/price_v2` (queried 2026-12-26), [Poixe pricing](https://poixe.com/pricing)
