---
title: "Claude's 2x holiday usage ends January 3: the December 24 reset deadline, who qualifies, and why the API doesn't count (December 2026)"
pubDatetime: 2026-12-21T21:10:00Z
modDatetime: 2026-12-21T21:10:00Z
description: "Claude Pro, Max, Ultra, Team and seat-based Enterprise plans get up to 2x usage from December 21, 2026 to January 3, 2027: usage counts half toward the 5-hour and weekly limits. The free limit reset expires December 24 at 11:59pm PT, the offer does not apply to the API, usage credits, Bedrock, Google Cloud or Microsoft Foundry, and Fable is only half-covered on the top seats. Here are the dates, the eligibility table and the API price to compare."
tags: [claude, claude-code, claude-usage-limit, anthropic, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-holiday-2x-usage-2026-cover.png"
---

![Claude Support help page for the Holiday 2026 usage promotion, with the December 21 to January 3 dates and the eligibility rules](../../../assets/images/blog/claude-holiday-2x-usage-2026-cover.png)

*Claude's official help article for the Holiday 2026 usage promotion, captured 2026-12-22. [Source: support.claude.com](https://support.claude.com/en/articles/19096155-holiday-2026-usage-promotion).*

If you searched for **Claude usage limits** or a **Claude limit reset**, the short version: from **December 21, 2026 at 11:00 a.m. PT to January 3, 2027 at 4:00 p.m. PT**, eligible paid plans get "up to 2x" usage because what you send counts **half** toward your five-hour and weekly limits. Most existing subscribers also get **one free limit reset**, but it expires **December 24 at 11:59 p.m. PT** — that is the deadline people will miss over the holidays. The API is explicitly excluded.

## The deadlines, in Pacific and Beijing time

| Time (Pacific) | Beijing time (CST) | What happens |
|---|---|---|
| Dec 21, 10:00 a.m. | Dec 22, 02:00 | Cutoff: accounts and organizations created before this qualify |
| Dec 21, 11:00 a.m. | Dec 22, 03:00 | 2x counting starts (automatic, no enrollment) |
| Dec 24, 11:59 p.m. | Dec 25, 15:59 | Free limit reset expires if unused |
| Jan 3, 2027, 4:00 p.m. | Jan 4, 2027, 08:00 | Usage counts at its usual rate again |

## How "2x usage" actually works

Anthropic's help page is precise about the mechanics, and they are easy to misread:

- During the offer, **what you use counts half as much** toward your five-hour and weekly limits. So the same limits simply take twice as long to fill.
- **Your limits do not reset automatically** when the promotion starts. What you already used stays on the usage bar; from there it fills at half speed. If you are already at a limit, it resets as usual.
- **Verified Ultra accounts** have no five-hour limit, so for them the offer applies to the weekly limit only.
- If you have **usage credits turned on**, you may not be offered the reset when you hit a limit. You can still open **Settings > Usage** on web, desktop or mobile to look for it.

## Who qualifies — and who is left out

| Plan | 2x until Jan 3 | Free reset (by Dec 24) | Notes |
|---|---|---|---|
| Pro | Yes | Yes | Fable still runs on usage credits |
| Max | Yes | Yes | Fable counts half too; 1 extra guest pass |
| Ultra | Yes | Yes | Weekly limit for verified Ultra; 2 extra guest passes |
| Team | Yes | Yes, for seats added before the cutoff | Fable half on premium seats |
| Seat-based Enterprise | Yes | Yes, except HIPAA organizations | Premium seats: Fable half |
| Free, usage-based Enterprise, HIPAA Enterprise, Enterprise for government / public schools / public universities | No | No | Offer does not apply |

The eligibility hook is an **account or organization creation date**: your personal account (for Pro, Max, Ultra) or your Team / Enterprise organization must have existed **before December 21, 2026 at 10:00 a.m. PT**. If it did, you qualify even if you subscribe or join during the offer. App Store and Google Play subscriptions are included.

Two small print items are worth knowing: switching among Pro, Max and Ultra keeps the offer, but moving to a Team plan after the cutoff may lose it; and Anthropic may close the offer to new subscribers early or exclude accounts flagged for possible abuse.

## The December 24 reset: what it clears

The free **limit reset** only applies to plans that started — and seats that were added — **before December 21 at 10:00 a.m. PT**. It must be used by **December 24, 11:59 p.m. PT**, and it lives in **Settings > Usage** on web, desktop and mobile.

Using it clears both your five-hour and weekly usage (Fable's included), and it does not change your usual reset times. Once triggered it expires if unused, it is not available to HIPAA-enabled organizations, it cannot be used after moving to a smaller plan, and if you move to or from a Team plan, or your plan ends and you buy it again, you may lose it.

## Where the 2x applies: Claude Code yes, the API no

The promotion follows your **plan's limits**, which means Claude on web, desktop and mobile, **and Claude Code**. That is the part most people care about: running Claude Code on a subscription during the holidays stretches the same weekly bar.

It does **not** apply to:

- the **API** (or usage credits and other credits),
- Claude or Claude Code used through **Amazon Bedrock, Claude Platform on AWS, Google Cloud or Microsoft Foundry**.

## Fable on Pro is still billed in credits

If you use the Fable model (`claude-fable-5-2`, $8/$40 list), the promo splits by seat type: on **Max, Ultra and premium seats** of Team and seat-based Enterprise, Fable usage also counts half. On **Pro and standard seats**, Fable still runs on usage credits — and the offer does not cover those credits.

## Guest passes and stickers

Max subscribers with **31+ days** of subscription, paying on the web and not billed in the EU, UK, Switzerland, Norway, Iceland, Liechtenstein, South Korea, Brazil, Israel, India or Indonesia get **1 extra guest pass**; Ultra gets **2**. Each pass gives a new-to-paid friend 7 days of Pro, and if they convert you get $10 in usage credits that expire after a year. Separately, the Claude Code holiday letter offers a free sticker pack to Pro, Max, Ultra and Team subscribers, ordered through Brilliant by January 3, 2027, while supplies last.

## If the holiday boost is still not enough: the API route

The obvious gap: when the weekly bar fills up during a deadline week, the 2x offer does nothing. The API is not part of the promo at all, because API usage is metered per token rather than against a plan limit. On Poixe AI, every listed model is billed at the official price **times 0.8**, you can top up from **$5**, and `GET https://api.poixe.com/v1/models` returned **186 model IDs** on 2026-12-22 (including **about 106 free models** per the site's free page).

| Model on Poixe | Official list (in / out, per MTok) | Poixe at 0.8 | Cache read |
|---|---|---|---|
| `claude-sonnet-5-5` | $2 / $10 | **$1.60 / $8.00** | $0.16 |
| `claude-opus-5-5` | $4 / $20 | **$3.20 / $16.00** | $0.16 |
| `claude-haiku-5-5` | $0.10 / $0.50 | **$0.08 / $0.40** | $0.008 |
| `claude-fable-5-2` | $8 / $40 | **$6.40 / $32.00** | $0.16 |

Claude Sonnet 5.6 and Opus 5.6 are not in the Poixe model list as of that date; the 5.5 generation is what you can call today.

For Claude Code, the Anthropic-compatible base URL is `https://api.poixe.com` (**without** `/v1`):

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model claude-sonnet-5-5
```

If your plan hits its limit mid-week and you already used the reset, that is the fallback: same Claude models, per-token billing, no five-hour or weekly cap. The 2x offer and the reset both end in early January, but the 8.0 discount does not.

![The "How does it work?" and "Where does it apply?" sections of the Claude help page, which state that the offer does not apply to the API, usage credits, Bedrock, Google Cloud or Microsoft Foundry](../../../assets/images/blog/claude-holiday-2x-usage-2026-2.png)

*The help page's "Where does it apply?" section: "It doesn't apply to the API, usage credits or other credits."*

## Sources

- [Claude Support: Holiday 2026 usage promotion](https://support.claude.com/en/articles/19096155-holiday-2026-usage-promotion) (the eligibility, reset, guest pass and Fable rules quoted above)
- [Anthropic announcement: Claude Opus 5.6 and Claude Sonnet 5.6](https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6)
- [Claude limit reset help article](https://support.claude.com/en/articles/17007452-what-is-a-limit-reset)
- [Poixe AI model list](https://api.poixe.com/v1/models) and `https://backend.poixe.com/api/tool/price_v2` (queried 2026-12-22), [Poixe pricing](https://poixe.com/pricing)
