---
title: "ChatGPT ads are supposed to pay for every free user in 2027 — the numbers behind OpenAI's $3 billion run rate"
pubDatetime: 2026-12-29T08:20:00Z
modDatetime: 2026-12-29T08:20:00Z
description: "The Financial Times reported OpenAI wants ad revenue to cover the full cost of serving all free ChatGPT users in 2027. Here is what OpenAI has published ($1B run rate in 200 days, 89 markets, 100,000 advertisers), how the $3B Cyber Monday figure was computed, and why 78% of tracked advertisers quit by month four."
tags: [openai, chatgpt, advertising, business]
draft: false
ogImage: "../../../assets/images/blog/chatgpt-ads-cover-free-users-2027-cover.webp"
---

![An ad card in a ChatGPT conversation on a phone, illustration published on OpenAI's ads page](../../../assets/images/blog/chatgpt-ads-cover-free-users-2027-cover.webp)

*OpenAI's own illustration from its ads page: the merchant and product are placeholders, not a live ad.*

On December 28 the Financial Times reported that OpenAI expects its advertising business to cover the full cost of serving every free ChatGPT user worldwide in 2027 — an internal target, sourced to one person familiar with the plans. OpenAI has not published what it costs to serve a free query, nor how many of its users are eligible to see ads. So the claim is worth reading next to the numbers the company *has* published.

## The timeline, with sources

| Date | Number | Where it comes from |
|---|---|---|
| Feb 9, 2026 | US ad tests start on the Free and $8/month Go plans | OpenAI / FT |
| Aug 31, 2026 | ChatGPT Ads hits a $1B annualized revenue run rate, in under 200 days; ads live in 40+ countries | OpenAI blog |
| Oct 21, 2026 | 89 markets and 100,000+ advertisers have run campaigns | OpenAI, per AdClarity and FT |
| Nov 2026 | ~$50B annualized total revenue, ~20% below the internal Q4 target | WSJ |
| Dec 3, 2026 | $3B annualized ad run rate, measured on Cyber Monday; 90 countries | CFO Sarah Friar, Axios AI+ Summit |
| Q4 2026 | $13.5B cash burn in the quarter | FT |
| 2027 | Ads to cover the cost of serving all free users | FT, December 28 |
| Forecasts | $2.5B ad revenue in 2026, $11B in 2027, $100B by 2030 | Axios, April (investor projections) |

The context for the 2027 goal: OpenAI's own August post describes an "advertising-supported free tier that helps keep ChatGPT available to more than 1 billion weekly active users." By October reporting put that at more than 1.2 billion weekly users, and FT describes most of them as non-paying.

## The $3B run rate is one shopping day, annualized

CFO Sarah Friar gave the $3B figure at the Axios AI+ Summit on December 3 and put the caveat in the same breath: it was calculated from a single day of Cyber Monday sales, "I don't want to oversell it," and it would take a while for that spike to become a steady run rate. Business Insider built a story around the viral clip of exactly this calculation.

Third-party tracking is smaller. AdClarity (BIScience) estimated **US advertisers spent $70.7 million on ChatGPT ads in October 2026**, up 127% from $31.1M in April; across the 24 countries it measured, October spend was $110.6M, with the US at roughly 64%. Annualized, US October spend is a little over $0.8 billion. Programming and developer software was the largest category at $27.9M, about a quarter of measured spend — a reminder that the advertisers buying these placements are often AI and dev-tool companies.

## The advertiser side does not look like a business yet

- **Converly** analysed 9 million leads from about 2,500 mostly small and midsize businesses between May and October. By month four, **78% of the roughly 100 ChatGPT advertisers it tracked recorded zero leads** from the platform; only 22% were still getting leads at month four, against 67% for Google Ads and 55% for Meta Ads.
- A Search Engine Land analysis of AdClarity data found about one in three US advertisers tracked between April 13 and August 31 were not observed running ChatGPT ads in August, with estimated average monthly spend per active advertiser down about 85% from May to August, while total spend stayed roughly flat.
- Podia's COO told Business Insider he stopped after finding CPMs nearly twice Google and Meta, and cost per acquisition three times higher: "the concept is appealing, but we haven't been able to make the numbers work for us."

OpenAI's response to those studies: ChatGPT Ads is the "fastest-growing ad platform in history" and the third-party analyses "draw broad conclusions from a limited sample size". Both can be true at once — the platform is growing fast from a small base and still churning most first-time advertisers.

## What changes for you, as a user or a developer

For now, nothing in the paid tiers. Ads appear on the Free and $8/month Go plans only; Plus, Pro, Business, Enterprise and Edu accounts stay ad-free, and accounts identified as under-18 are excluded. Free and Go users can turn off ad personalisation under Settings → Ad Controls (contextual ads tied to the current conversation remain), and personalised ads are not initially enabled in the EEA or Switzerland.

For developers, an ad-supported consumer tier is a separate business from the API. API calls are billed per token, and a cheaper free chat tier does not change that price list. If you are watching per-token costs instead of ad CPMs, Poixe lists 188 models behind one OpenAI-compatible key (checked December 29, 2026) with a 20% top-up discount and a $5 minimum — the same `model` field switches vendor.

## What to watch in 2027

1. **A Q1 run rate reported on ordinary weeks**, not a Cyber Monday. That is the number that tests the 2027 target.
2. **Whether small advertisers come back.** OpenAI's own framing is converting 100,000+ trial advertisers into repeat buyers.
3. **Whether the free tier keeps tightening.** If ads have to carry the full cost, free-tier limits, ad load, and opt-out terms are where the trade-off will show up.

![Ads Manager interface illustration from OpenAI's ads page](../../../assets/images/blog/chatgpt-ads-cover-free-users-2027-2.webp)

*OpenAI's illustration of the Ads Manager structure (Campaigns → Ad groups → Ads) from its ads page. Not a screenshot of a live console.*

## Sources

- Financial Times, December 28, 2026: OpenAI expects ads to cover the cost of serving all free users in 2027 (paywalled; details as reported by [The Deep Dive](https://thedeepdive.ca/openai-reportedly-bets-on-ads-in-2027-to-cover-free-chatgpt-costs) and [The Specialty News](https://thespecialtynews.com/article/openai-targets-chatgpt-ads-cover-free-users-2027))
- [OpenAI, "A milestone in expanding access to AI," August 31, 2026](https://openai.com/index/expanding-access-to-ai-with-chatgpt-ads/) — $1B annualized run rate in under 200 days, 40+ countries, 1B+ weekly active users
- [Business Insider, "The big question mark surrounding OpenAI's '$3 billion' ad revenue milestone," December 2026](https://www.businessinsider.com/openai-3-billion-ad-revenue-run-rate-calculation-raises-questions-2026-12) — Friar's Cyber Monday calculation, Converly's 78%, Podia quote, OpenAI's response
- [Converly Research, "78% of businesses that try ChatGPT Ads stop within four months"](https://converly.io/research/which-ad-platforms-work)
- [AdClarity / BIScience, November 17, 2026](https://adclarity.com/news/adclarity-expands-chatgpt-ads-intelligence-to-51-markets-as-us-spend-more-than-doubles/) — US October spend $70.7M, 24-market total $110.6M, category breakdown
- [OpenAI Ads page](https://openai.com/ads/) — the two illustrations used above
