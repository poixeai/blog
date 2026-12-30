---
title: "Anthropic refused a $100,000 Claude refund: Taelin's post, Anthropic's refund rules, and what $100,000 buys (December 2026)"
pubDatetime: 2026-12-30T14:50:00Z
modDatetime: 2026-12-30T14:50:00Z
description: "Victor Taelin says Anthropic won't refund the $100,000 he paid for a yearly Claude plan after Opus 5.6 blocked his research prompts. What his posts establish, what they don't, Anthropic's refund rules in its own words, the one-year API credit expiry, and what $100,000 buys at list prices."
tags: [anthropic, claude, refund-policy, news, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-refund-100k-cover.png"
---

![OfficeChai headline on 30 December 2026: Bend creator Victor Taelin says Anthropic won't refund $100,000 he paid for Claude after it blocked his AI research](../../../assets/images/blog/claude-refund-100k-cover.png)

*OfficeChai's 30 December 2026 report, which quotes Taelin's X post directly. Screenshot captured 2026-12-30.*

On **30 December 2026**, Victor Taelin — founder of Higher Order Company and creator of the Bend programming language — posted on X that Anthropic had refused to refund the $100,000 he paid to use Claude for AI research:

> "So, Anthropic just refused to refund the $100k I paid to use Claude for my AI research. They decided to ban AI prompts *after* I subscribed. All my research prompts are refused now. So I paid $100k for a service they simply stopped providing, and they keep the money. WTF?"

The post was not a small complaint. When we pulled it through the fxtwitter API at 22:20 CST (14:20 UTC) on 30 December, it showed **40,250 likes, 2,303 reposts and 2,663,988 views** about 14 hours after publishing. In a follow-up he tagged Anthropic directly — "if you don't want to provide the service, can you please give my money back so I can pay a provider that does?" — then added "(or provide the service, either way is fine!)".

He had mentioned the refund earlier: in a **23 December** reply to @yacineMTB he wrote "I'm asking a refund on my $100k yearly plan". Anthropic has not commented publicly on the post.

## What is established, and what is not

| Claim | Where it stands |
|---|---|
| He paid $100,000 and Anthropic refused a refund | His own posts (30 Dec main post, 23 Dec reply) |
| The $100,000 was a yearly plan | One line in his 23 Dec reply — "my $100k yearly plan" |
| He bought seats for his work; restrictions hit about one month in; Anthropic staff told him his work would not be affected; he paid for the flagship models, not the older fallback | His later replies, as relayed by i10X News. We did not see the replies or the refund email |
| Which product the money went to (subscription seats, API credits, enterprise agreement) | Not public. Digg notes he did not say, and did not answer when asked API key or subscription |
| Anthropic's response | None public as of 30 December 14:20 UTC |

So this is one person's account of a billing dispute. The facts that follow about Anthropic's policy, on the other hand, come straight from Anthropic's own pages.

## What changed on Anthropic's side

| Date | Event |
|---|---|
| 18 Dec 2026 | Sam McCandlish announces that Anthropic's **next Opus model will block LLM pretraining research** — training data, tokenizers, architectures, optimizers, scaling, at every model size |
| 21 Dec 2026 | Claude Opus 5.6 and Sonnet 5.6 launch with the pretraining classifier live. In Anthropic's apps, blocked work shows a notice and falls back to an earlier model (Opus 5.5). API developers have to opt in to fallback. Anthropic estimates **under 0.1% of sessions** are affected; Sonnet 5.6 does not carry the pretraining classifier |
| 30 Dec 2026 | Taelin says the refund was refused; the post passes 2.6M views |

Anthropic has said the blocks are applied to all users by default and that enterprise customers cannot remove them through contract terms, API settings or system prompts.

## Anthropic's refund rules, in its own words

The Claude Help Center article *Request a refund for a paid Claude plan* (last updated 22 December 2026) opens with this:

> "Except as expressly provided in our Consumer Terms of Service, where required by law, or in cases of fraud, **all payments are non-refundable**."

The rest of the page is a list of narrow exceptions:

| Situation | What Anthropic's policy says |
|---|---|
| A normal paid plan payment | Non-refundable unless the Consumer Terms, local law or fraud rules say otherwise |
| Customer in the EEA or UK | May receive a refund within 14 days of purchase, prorated according to use, via Settings |
| Upgrade from Pro/Max/Ultra to Team in place | Individual subscription cancelled automatically, prorated refund for the unused billing period |
| Usage credits | "Usage credit purchases are non-refundable, including when you cancel your subscription or delete your account" — refunded only in some account moves (Team upgrade, account migration, domain claim deadline) |
| Prepaid API credits | Non-refundable, and credits expire one year after purchase |
| Paid through the App Store | Apple only; Anthropic support cannot refund it |
| Asking for a refund | Does not cancel the subscription — those are two separate steps |

The **Consumer Terms of Service** (effective 8 October 2025, still the live version) says the same thing in section 6, and adds one line that matters here: on cancellation "your fees will not be refunded, but your access to the Services will continue through the end of the Initial Term". Residents of Brazil, Mexico, South Korea and Taiwan get a 7-day no-reason cancellation right by law.

![Anthropic Consumer Terms of Service, section 6: Except as expressly provided in these Terms or where required by law, all payments are non-refundable](../../../assets/images/blog/claude-refund-100k-2.png)

*Anthropic's Consumer Terms of Service, page 6, read 2026-12-30: "all payments are non-refundable".*

## The arithmetic of $100,000

Taelin has not said what the $100,000 bought, so this is scale only — not what anyone owes:

| Assumption | Result |
|---|---|
| $100,000 spread evenly over 12 months | $8,333 per month; ~$91,667 for the 11 months left after one month |
| Ultra at $200/month | 500 seat-months — about 41 seats for a year |
| Team Premium seat billed annually at $100/seat/month | 1,000 seat-months — about 83 seats for a year |

Those list prices are from Anthropic's pricing page as captured on 28 December. A $100,000 annual plan is a seat-scale purchase, not a single person's subscription — which is why the refund question is less about $20 and more about what a contract promises.

## What this means if you call Claude through an API

- **Both the blocked model and its fallback are on Poixe.** The model list we pulled on 30 December returned 188 IDs, including `claude-opus-5-6` and the fallback target `claude-opus-5-5`. Both list at Anthropic's $4 / $20 per million input / output tokens; at Poixe's 20% discount that is **$3.20 in, $16 out, $0.16 cache read**. `claude-sonnet-5-6` is $1.60 / $8.
- **A refusal is not a failed request.** On the Anthropic API it comes back HTTP 200 with `stop_reason: "refusal"` — the patterns for handling it were covered in our [Opus 5.6 refusals post](https://poixeai.github.io/blog/posts/en/claude-opus-5-6-refusals-mitnc/). Automatic fallback in Anthropic's apps is not the same switch as server-side fallback on the API, which is a beta opt-in.
- **Prepaid money is the part with no exit.** Anthropic's rules say prepaid credits are non-refundable and expire in a year; the consumer terms say cancellation keeps your money. If a vendor can change what its model will work on, paying month to month (or per token) is the only cushion a buyer has.
- **The dispute is about terms, not a technical failure.** Opus 5.5 still answers pretraining questions; the complaint is that a paid-for flagship plan now hands that work to an older model or refuses it.

## Sources

- Victor Taelin on X, 30 December 2026: https://x.com/VictorTaelin/status/2138069426578805175 (metrics via api.fxtwitter.com, 2026-12-30 14:20 UTC)
- Victor Taelin on X, 23 December 2026: https://x.com/VictorTaelin/status/2135546279501410416
- Anthropic, *Expanding our safeguards on AI research* (18 Dec 2026): https://www.anthropic.com/news/expanding-safeguards-ai-research
- Claude Help Center, *Request a refund for a paid Claude plan* (updated 22 Dec 2026): https://support.claude.com/en/articles/12386328-request-a-refund-for-a-paid-claude-plan
- Claude Help Center, *How do I pay for my Claude API usage?*: https://support.claude.com/en/articles/8977456-how-do-i-pay-for-my-claude-api-usage
- Anthropic, *Consumer Terms of Service* (effective 8 Oct 2025): https://www.anthropic.com/legal/consumer-terms
- OfficeChai, *Bend Creator Victor Taelin Says Anthropic Won't Refund $100,000…* (30 Dec 2026): https://officechai.com/ai/bend-creator-victor-taelin-says-anthropic-wont-refund-100000-he-paid-for-claude-after-it-blocked-his-ai-research/
- i10X News, *Claude Refund Rules After Anthropic Blocks AI Research* (30 Dec 2026): https://i10x.ai/news/claude-refund-rules-anthropic-ai-research-safeguards-taelin
- Poixe AI model list and price endpoint: https://api.poixe.com/v1/models, https://backend.poixe.com/api/tool/price_v2 (queried 2026-12-30)
