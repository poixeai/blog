---
title: "Frontier AI is going invite-only: OpenAI and Anthropic pitch nine-figure deals for unreleased models (December 2026)"
pubDatetime: 2026-12-22T12:45:00Z
modDatetime: 2026-12-22T12:45:00Z
description: "Axios reported on 21 December 2026 that OpenAI and Anthropic have floated selling access to unreleased frontier models, with some talks at nine figures. What the report says, what OpenAI answered, and the public models you can still call today at 20% off list."
tags: [openai, anthropic, frontier-models, ai-policy, poixe]
draft: false
ogImage: "../../../assets/images/blog/frontier-access-nine-figure-cover.jpg"
---

![OpenAI CEO Sam Altman speaking at a conference](../../../assets/images/blog/frontier-access-nine-figure-cover.jpg)

*OpenAI CEO Sam Altman. Photo: TechCrunch / James Tamim, CC BY 2.0, via Wikimedia Commons.*

**The most capable models may never get a public price list.** Axios reported on 21 December 2026 that OpenAI and Anthropic have floated selling access to unreleased frontier models to selected partners, with some discussions at nine figures — and that some of the companies pitched read the offers as coercive. Reuters carried the same report the same day.

## What the report actually says

- Axios, citing people familiar with the talks: both labs floated selling access to unreleased models with powerful new capabilities. Some potential partnerships involved nine-figure deals, but structures are bespoke and vary by partner and usage.
- One prospective OpenAI customer said the pitch carried an implicit warning — competitors could pay for the same access. A person quoted in the coverage compared it to "buying ransomware protection from the hackers that developed the ransomware."
- OpenAI's answer to Axios: its "commitment to broadly accessible AI hasn't changed," and Voyager gives partners earlier access to models that historically would have stayed internal.
- Supporters of the arrangements told Axios it is a standard business offer that a partner is free to reject.

## The programme at the centre: Voyager

OpenAI launched [Voyager](https://openai.com/index/voyager/) the same day. It is an invitation-only partner programme giving a vetted group early access to frontier capabilities, starting with GPT-Ada. Partners named at launch: AMD, Shopify, Epic Games, Higgsfield and Diode Computers.

According to India Today's summary of the Axios report, partners are vetted for specific uses including chip design and AI infrastructure; in some cases OpenAI researchers run internal experiments on the partner's behalf, giving access to what the company called "entirely new" capabilities. There is no public API ID, no published price and no general-availability date for GPT-Ada.

Alongside it, OpenAI released GPT-6.2 Cyber to Daybreak Red security customers, also through Amazon Bedrock. LiteLLM's price file lists it at $40 / $200 per million tokens — frontier gating, priced per token.

![Dario Amodei, Anthropic CEO, at TechCrunch Disrupt 2023](../../../assets/images/blog/frontier-access-nine-figure-2.jpg)

*Anthropic CEO Dario Amodei. Photo: UK Prime Minister's Office, CC BY 2.0, via Wikimedia Commons.*

## What is public and callable today

For everyone who is not signing a nine-figure contract, the public tier of this generation is still on sale. On Poixe AI the same IDs sit at 20% off list:

| Model | Poixe model ID | List price in / out (per 1M) | Poixe at 20% off |
|---|---|---|---|
| Claude Opus 5.6 | `claude-opus-5-6` | $4.00 / $20.00 | **$3.20 / $16.00** |
| GPT-6.3 Astra | `gpt-6.3-astra` | $8.00 / $40.00 | **$6.40 / $32.00** |
| Claude Sonnet 5.6 | `claude-sonnet-5-6` | $2.00 / $10.00 | **$1.60 / $8.00** |
| Gemini Helium | `gemini-helium` | $1.50 / $7.50 | **$1.20 / $6.00** |

Poixe's model list returned 188 IDs on 22 December 2026; the four above are all in it. At the other end of the market, SubQ Savant 1.5 is live at $0.10 / $0.50 per million with a 4M-token context, and Moonshot's Kimi K3.2 Flash was announced on 21 December at $0.30 / $1.20 — API access promised "in the coming weeks."

## Three things to watch instead of panicking

1. **Access tiers are replacing price lists at the frontier.** GPT-Ada has no API ID to call. The gate is a contract, not a rate card, which makes procurement the only route in.
2. **Capability gates are moving into public models too.** Claude Opus 5.6 already routes pretraining-research requests to an older model, carries a 30-day data-retention requirement on Anthropic's API, and both 5.6 models reject requests that turn thinking off. What a "public" model will do for you is increasingly policy-shaped.
3. **The cheap end keeps getting cheaper.** Sonnet 5.6 at $1.60 input, Helium at $1.20, Savant at $0.10. Pricing per task is falling fast enough that the frontier invite is rarely the bottleneck for ordinary workloads.

The counter-reading matters: the Axios report rests on anonymous sources, no deal has been announced, the structures are described as bespoke discussions, and OpenAI denies a strategy shift. A nine-figure "discussion" is a negotiating posture until somebody signs.

## The practical bottom line

If your work runs on a 1M-context model costing $1–$16 per million tokens, nothing in this week's news takes it away — the public IDs are one API key away, and the effort level you pick changes the bill more than the tier does. If you need whatever GPT-Ada is, you cannot buy it with a credit card this quarter. The splitting of the market into "public tier" and "negotiated tier" is the trend to watch for 2027, not the price of any single model.

## Sources

- Axios, "SCOOP: OpenAI, Anthropic float multi-million dollar deals for unreleased frontier AI" (21 December 2026): https://www.axios.com/2026/12/21/scoop-openai-anthropic-deals-unreleased-models
- Reuters, "OpenAI, Anthropic float selling access to unreleased models in multi-million-dollar deals" (21 December 2026): https://www.reuters.com/business/openai-anthropic-float-selling-access-unreleased-models-multi-million-dollar-2026-12-21
- India Today, "OpenAI is selling unreleased AI models in multi-million dollar deals, report says" (22 December 2026): https://www.indiatoday.in/technology/news/story/openai-anthropic-unreleased-frontier-ai-models-nine-figure-deals-3066399-2026-12-22
- OpenAI, Voyager programme: https://openai.com/index/voyager/
- Anthropic, Claude Opus 5.6 and Sonnet 5.6 announcement: https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6
- LiteLLM, new models added in December 2026 (GPT-6.2 Cyber $40/$200): https://models.litellm.ai/new-models/2026-12
- Moonshot AI, Kimi K3.2 Flash: https://www.kimi.com/en/blog/kimi-k3-2-flash
- Poixe AI model list, checked 22 December 2026 (188 IDs): https://api.poixe.com/v1/models
- Poixe AI pricing: https://poixe.com/pricing
