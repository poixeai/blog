---
title: "Nvidia put at least $70B into AI in 2026 across 148 rounds — and S&P cut it to AA- (December 2026)"
pubDatetime: 2026-12-24T15:20:00Z
modDatetime: 2026-12-24T15:20:00Z
description: "CNBC counts at least $70 billion of Nvidia investments in 2026 and 148 funding rounds, up from 97 in 2025. A table of the big cheques — OpenAI, Anthropic, xAI, Meta, CoreWeave, Nebius, Nscale, Lumentum, Coherent, Marvell — plus the Dec 22 S&P downgrade to AA- and what the financing loop means for API prices."
tags: [nvidia, ai-industry, funding, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/nvidia-70b-investment-2026-cover.jpg"
---

![Nvidia logo on a phone in front of a stock chart](../../../assets/images/blog/nvidia-70b-investment-2026-cover.jpg)

*Image: CNBC social card for the Dec 23, 2026 story (Getty Images).*

On December 23, 2026, CNBC published a count of Nvidia's investment activity this year: **at least $70 billion** committed in 2026, spread across **148 funding rounds** according to Dealroom, up from 97 rounds in 2025. The same week, S&P Global Ratings cut Nvidia's long-term credit rating one notch to **AA- from AA**. Together the two stories describe the thing analysts have started calling Nvidia the "central bank of AI": a chip vendor that also finances the companies buying its chips.

## What the numbers actually are

| Figure | Value | Source |
|---|---|---|
| Nvidia investments in 2026 | at least $70B | CNBC count, Dec 23 |
| Funding rounds participated in, 2026 | 148 (97 in 2025) | Dealroom, via CNBC |
| Equity securities purchased, first 9 months of FY2027 (to Oct 25) | $58.1B | Nvidia filing, Dec 9 |
| Same period a year earlier | just under $5B | Nvidia filing, via CNBC |
| Extra Anthropic share purchase disclosed Nov 20 | $10B | Anthropic disclosure |

Note the two time frames: $58.1B is equity bought in Nvidia's own fiscal 2027 first nine months (the year began in late January), while the $70B is CNBC's wider tally of investments in calendar 2026, including deals announced and not yet closed. They are not the same measure.

## Where the money went

CNBC lists the largest cheques. It does not give Nvidia's own share of the multi-investor rounds.

| Company | Deal | When |
|---|---|---|
| OpenAI | investor in the $122B round | March 2026 |
| Anthropic | $30B Series G | February 2026 |
| Anthropic | separate $10B share purchase, after the IPO | disclosed Nov 20, 2026 |
| xAI | $20B Series E | January 2026 |
| Meta | planned $3B in its equity offering | October 2026 |
| CoreWeave | $2B in stock, closed Jan 23 | January 2026 |
| Nebius | $2B | March 2026 |
| Nscale | roughly $1.5B in preferred shares and convertible notes | 2026 |
| Lumentum, Coherent, Marvell | $2B each | March 2026 |

The pattern is visible in the list: frontier labs at the top, neoclouds next, then the laser and networking suppliers inside the data centre. Lumentum and Coherent make lasers used in digital infrastructure; Marvell builds networking gear.

![Nvidia headquarters sign at 2788 San Tomas Expressway](../../../assets/images/blog/nvidia-70b-investment-2026-2.jpg)

*Image: Nvidia's Santa Clara campus, from Dealroom's write-up of the same CNBC figures.*

## Why a chipmaker writes cheques

"Most of Nvidia's investments return to the company as orders, which is the main reason it does it," Nick Patience, AI lead at The Futurum Group, told CNBC. Money that goes into a frontier lab, a neocloud or an infrastructure financier "tends to return as purchases of Nvidia systems," he said, and keeps those customers on Nvidia hardware while hyperscaler custom chips and AMD are credible alternatives.

That is the uncomfortable part for everyone paying for tokens. The list price of an API call is set by labs whose capital spending is partly financed by their GPU supplier. A relay that sells the same models at a discount is watching that list price from the outside, not setting it.

## The credit rating and the China investigations

S&P Global Ratings lowered Nvidia's long-term rating to AA- from AA on Tuesday, December 22. According to CNBC, S&P said it could cut further if Nvidia adopted "a more aggressive financial policy, including material shareholder returns or credit support for its partners or customers."

Nvidia is also under investigation by the SEC, the Justice Department, the Commerce Department and multiple state authorities over export compliance, CEO Jensen Huang's conduct, and the company's disclosures, following a Washington scandal over its chips reaching China. Nvidia declined to comment to CNBC.

## What analysts expect in 2027

- Deal count and dollar value could fall in 2027 as AI financing comes under pressure in the second half of 2026, Patience said.
- Smaller early-stage cheques are likely to continue: they cost Nvidia "very little and tell it a lot."
- Patience expects Nvidia to be "choosier in 2027" and to push the asset managers and private credit firms it brought in during August to put up more of the money.
- Patrick Wellington of Rothschild & Co said on December 11 that peak "Nvidia fuelled private market sponsorship" may already be past.
- The floor: "It can't walk away, however, because a good number of its customers need that support to pay for the chips," Patience said.

## What it means if you just buy tokens

Three practical points, and one caveat.

- **Discount percents are a snapshot of list price.** Poixe AI sells models at 20% off the official list price (the example on its own pricing page) and showed 188 model IDs in `/v1/models` on 2026-12-24. If a lab's cost of capital changes in 2027, list prices and discounts can move independently.
- **Poixe's docs say a top-up locks your discount.** The pricing page states that the discount you recharge at is anchored to that recharge, while the platform reserves the right to adjust it at your *next* top-up. That makes the size of a top-up a pricing decision, not just a convenience one.
- **Watch the round count, not the headline $70B.** Dealroom's 148 rounds and Nvidia's $58.1B equity line are the numbers that repeat next quarter; the $70B "at least" is a news count.

The caveat: CNBC's tally blends announced-but-unclosed commitments with equity already purchased, and it does not disclose Nvidia's share of rounds like OpenAI's $122B. Treat the tables as a map of exposure, not an audited balance sheet.

## Sources

- CNBC, "Nvidia's $70 billion investment spree in 2026 deepens AI companies' reliance on chipmaker" (Dec 23, 2026): https://www.cnbc.com/2026/12/23/nvidia-investment-spree-2026.html
- Dealroom, "Nvidia poured $70B+ into AI across 148 rounds in 2026": https://dealroom.co/news/184649-nvidia-poured-70b-into-ai-across-148-rounds-in-2026
- The Next Web, summary of the CNBC count and S&P cut: https://thenextweb.com/news/nvidia-investments-70bn-148-deals-credit-rating-central-bank-of-ai
- Poixe AI docs, 模型价格 (20% off example, discount locked at top-up): https://docs.poixe.com/cn/docs/models-pricing/pricing.md (accessed 2026-12-24)
- Poixe AI `GET https://api.poixe.com/v1/models` → 188 IDs (2026-12-24)
