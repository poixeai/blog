---
title: "SpaceX used Claude to train Grok for more than a year, and Anthropic cut off its access (December 2026)"
pubDatetime: 2026-12-30T17:10:00Z
modDatetime: 2026-12-30T17:10:00Z
description: "The New York Times reported on December 30, 2026 that SpaceX engineers used Anthropic's Claude to train Grok for more than a year, that Anthropic complained in November and access was 'disabled effective immediately.' What the report says, the timeline, and the Claude Commercial Terms clause behind it."
tags: [claude, anthropic, xai, news]
draft: false
ogImage: "../../../assets/images/blog/spacex-claude-grok-distillation-cover.jpg"
---

![SpaceX Starbase in Boca Chica, Texas](../../../assets/images/blog/spacex-claude-grok-distillation-cover.jpg)

*SpaceX's Starbase in Boca Chica, Texas. Photo: Alexander Hatley, CC BY 2.0, via Wikimedia Commons.*

On December 30, 2026, The New York Times reported that engineers at SpaceX had been using Anthropic's Claude models to improve Grok for more than a year, and that Anthropic's leadership complained in November. SpaceX then cut off its own engineers, and Tesla's engineers lost their Claude access for a few days because of it.

Neither side confirmed anything. SpaceX and Tesla did not answer the Times' questions and Anthropic declined to comment, per The Next Web's summary. The details below are what the reporting says, not independently confirmed court findings.

## What the report says

| Item | Per The New York Times (Dec 30, 2026) |
|---|---|
| What happened | SpaceX engineers used Claude (and other Anthropic models) to train Grok, i.e. distillation |
| How long | More than a year |
| How | Comparing Grok's answers with Claude's; at times uploading Claude's answers directly into Grok |
| One project | Collect a million step-by-step examples of Claude solving coding tasks — stopped at 100,000 |
| Escalation | Anthropic cut access in January; personal accounts and third-party services followed |
| Cutoff | November 2026, internal memo: access "disabled effective immediately" |
| Who paid | Tesla's engineers lost Claude too, regaining it a few days later |

The Times spoke to more than a dozen current and former SpaceX employees. The claim is a distillation story, and distillation is not a trick specific to one company: the article notes in passing that Musk said in court in April that his AI company had "partly" used distillation on OpenAI's models.

## Timeline

| When | What |
|---|---|
| Jan 2026 | Anthropic cuts off SpaceX's AI access |
| Feb 2026 | Musk calls Anthropic "misanthropic and evil" on X |
| Apr 2026 | A compute rental deal is agreed; many SpaceX engineers get Claude back |
| Oct 2026 | Musk says Grok Bot will hand some tasks to Claude; Anthropic worries each task is a step-by-step record |
| Nov 2026 | Anthropic complains, SpaceX disables access; Grok trainers cut off for good; Anthropic gets audit rights |
| Dec 2026 | SpaceX bars most staff from OpenAI models too, warning of discipline; OpenAI agrees to keep its models in Grok Build under tighter limits |

The two companies are also deeply connected commercially. Electrek, summarizing the Times, says Anthropic expects to pay SpaceX about $3 billion a month to rent computing power. That is the awkward part of this story: the customer accused of distilling Claude is also the landlord of the GPUs that serve Claude.

## The clause Anthropic is enforcing

Anthropic's Commercial Terms of Service, section D.4 "Use Restrictions", say a customer may not:

> "(a) access the Services to build a competing product or service, including to train competing AI models or resell the Services except as expressly approved by Anthropic; (b) reverse engineer or duplicate the Services; or (c) support any third party's attempt at any of the conduct restricted in this sentence."

![Anthropic Commercial Terms of Service, section D.4 Use Restrictions](../../../assets/images/blog/spacex-claude-grok-distillation-2.png)

*Anthropic Commercial Terms of Service, D.4 Use Restrictions, captured 2026-12-30 (anthropic.com).*

Three things about that clause matter more than the headline. It is not limited to "no scraping" — it is a prohibition on building a competing product. Part (c) extends it to helping someone else do it, which is the language that catches a contractor, a subsidiary or an intermediary. And "resell the Services" sits in the same sentence, so reselling access is a separate permission question.

SpaceX has written the same kind of rule for its own customers: its enterprise terms forbid training any AI system on Grok's answers without permission, per TNW.

## What it means if you call Claude through an API

- **Using Claude for your product is fine.** Building an app, a coding assistant, an eval suite on your own data is normal use. Building a model on its outputs is the line.
- **Going through a relay or aggregator does not change the contract.** The terms follow the account. Anthropic has also been enforcing at scale: its own transparency numbers put H1 2026 bans at 11.4 million accounts, and it publishes a distillation defense page describing detection of exactly this pattern — large volumes of similar prompts.
- **Those "$0.5× frontier model" relays deserve a second question.** If a reseller is far below list on a frontier model, the discount has to come from somewhere: a subscription-backed channel, resold access, or stolen keys. If it is the second or the third, the account doing the enforcement work may be yours.
- **Keep bulk work on batch APIs.** Anthropic's Message Batches, OpenAI's Batch API and Gemini's Batch API all bill at 50% of list, which is cheaper than most relay discounts, and it is the sanctioned way to run large volumes.

## What is not in the report

No suit has been filed over this and no numbers were published. The Times itself is suing SpaceX's AI unit over the articles used to train Grok, and discloses that in the story — which is worth remembering when weighing unnamed sources. SpaceX, Tesla and Anthropic all declined to comment.

## Sources

- [The New York Times: How Elon Musk Copied Anthropic's A.I. and Got Caught](https://www.nytimes.com/2026/12/30/technology/ai-elon-musk-spacex-anthropic-openai.html) — December 30, 2026
- [The Next Web: SpaceX reportedly used Claude to improve Grok for more than a year](https://thenextweb.com/news/spacex-grok-training-claude-anthropic-distillation) — December 30, 2026
- [Electrek: Tesla lost access to Claude after SpaceX used it to train Grok](https://electrek.co/2026/12/30/tesla-claude-access-spacex-grok-training) — December 30, 2026
- [Bloomberg: SpaceX, Tesla Lose Anthropic AI Access After Reported Covert Model Use](https://www.bloomberg.com/news/articles/2026-12-30/spacex-and-tesla-lose-anthropic-access-after-covertly-lifting-models-nyt) — December 30, 2026
- [Anthropic: Commercial Terms of Service](https://www.anthropic.com/legal/commercial-terms) — section D.4, checked 2026-12-30
- [Anthropic: Distillation defenses](https://www.anthropic.com/news/distillation-defenses)
- [Poixe AI: pricing](https://poixe.com/pricing)
