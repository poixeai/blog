---
title: "Anthropic says it blocked this week's attacks, and Amodei is putting security first in 2027 (December 31, 2026)"
pubDatetime: 2026-12-31T06:20:00Z
modDatetime: 2026-12-31T06:20:00Z
description: "In a December 30 post, Dario Amodei said Anthropic 'avoided being compromised by this week's attacks' and will make security its top priority in 2027 — even if model development slows. The timeline behind the post: Google's Gemini 4 code theft on December 24-25, a six-week pretraining delay already moved to January, and what it means for Claude API users."
tags: [anthropic, claude, security, news, ai-industry]
draft: false
ogImage: "../../../assets/images/blog/anthropic-security-first-2027-cover.png"
---

![Dario Amodei, We Must Pace the Frontier, Part 2 (November 2026)](../../../assets/images/blog/anthropic-security-first-2027-cover.png)

*Amodei's essay "We Must Pace the Frontier, Part 2" (November 2026), which he cites in the December 30 post.*

Anthropic says it stopped attempts to break into its systems this week, days after Google confirmed that someone had copied code from two of its Gemini 4 models. CEO Dario Amodei wrote on X on Wednesday, December 30 that the company "avoided being compromised by this week's attacks" and that Anthropic is "making security its top priority in the new year", with more prioritization planned in January. The company did not give details to AFP, which reported the post on December 31.

## The week, in order

| Date (2026) | What happened |
|---|---|
| Dec 24–25 | An attacker accessed a standalone cloud testing environment at Google holding Gemini models |
| Dec 29 | Google publishes a notice: code for Gemini 4 Hydrogen and Gemini 4 Carbon was copied; "no signs of model tampering, insider involvement, or unauthorized access to customer, user, or training data" |
| Dec 30 | Reuters reports Anthropic detected and blocked similar attempts, with no indication anything was stolen; Anthropic declined to comment on details |
| Dec 30 | Amodei posts that Anthropic is making security its 2027 priority and will "greatly ramp up" security investment even if it slows model development |

![Google's December 29 notice: unauthorized exfiltration from a testing environment](../../../assets/images/blog/anthropic-security-first-2027-2.png)

*Google's December 29, 2026 notice, captured 2026-12-31. It names Gemini 4 Hydrogen and Gemini 4 Carbon and says the attacker came in through an employee credential.*

Amodei's post is blunt about the industry's incentives: he says he still believes democracies must stay ahead on AI development, "but I agree with critics who say that having a lead is pointless if IP and models can simply be stolen." He calls for a "Race to the Top on security" across labs, and says Anthropic is broadly supportive of legislation that ties available AI R&D compute to security milestones.

## What Anthropic had already put in motion

Most of the specifics come from Amodei's November 30 essay, *We Must Pace the Frontier, Part 2*, which the post refers to. In it he writes that:

- Pretraining of Anthropic's next model was **delayed by at least six weeks, from November to January**, to improve weight security and alignment quality — and the delay would be extended if safety goals weren't met by January.
- As an experiment, the company adopted a **14-day waiting period**: after training a frontier model, it won't use that model for capabilities research during the first two weeks.
- It moved dozens of technical employees from RL, pretraining and inference into alignment, security and safeguards work, and is "now moving over 100 more".
- It set up highly restricted compute clusters that are now required for inference and training of its most sensitive frontier models, to make weights harder to steal.
- It has "found and fixed over 18,000 security issues" in internal systems, and is replacing third-party dependencies with internally built software.
- It paused the general release of new frontier models at one point until misuse classifiers met a higher standard.

That essay reported no incident had prompted any of it — it was proactive, published three weeks before the Gemini code theft.

## What it means if you call Claude through an API

- **Expect model cadence to slip, not to speed up.** Pretraining was already pushed to January. Do not bet a migration deadline on unannounced Claude models.
- **Nothing changed this week for API availability or pricing.** Claude Opus 5.6 is still $4 / $20 per million tokens at list on Anthropic's price list, and $3.20 / $16 (8.0 折) through Poixe AI; Sonnet 5.6 is $2 / $10 list, $1.60 / $8 (8.0 折). The 188 model IDs in `/v1/models` on December 31 include the same Claude line-up as yesterday.
- **Your key is the part you control.** If you use a subscription key on a relay, check that the token is scoped and removable. Poixe's docs cover token scopes, expiry, model limits and rate limits, plus the "Token locked due to a potential leak" 403 that appears when the platform flags a key.
- **Rotate anything you pasted into a chat or a repo.** Neither Google's nor Anthropic's incident involved customer keys, but a week of "attackers are inside AI labs" headlines is a good moment to check.

## Sources

- Dario Amodei, post on X, 2026-12-30: https://x.com/DarioAmodei/status/2138418069097906601
- AFP via Yahoo News, [Anthropic CEO says hack prevented, days after Google code stolen](https://news.yahoo.com/anthropic-ceo-says-hack-prevented-004226523.html) (2026-12-31)
- Reuters, reporting Anthropic's blocked attempts (2026-12-30), via [The Jerusalem Post](https://www.jpost.com/business-and-innovation/article-919888)
- Dario Amodei, [We Must Pace the Frontier, Part 2](https://darioamodei.com/post/we-must-pace-the-frontier-part-2) (November 2026)
- Google, [Unauthorized exfiltration from a testing environment](https://blog.google/innovation-and-ai/technology/safety-security/unauthorized-exfiltration-testing-environment/) (2026-12-29)
- Claude Platform docs, [Pricing](https://platform.claude.com/docs/en/about-claude/pricing); Poixe AI [pricing](https://poixe.com/pricing) and [api.poixe.com/v1/models](https://api.poixe.com/v1/models) (checked 2026-12-31)
- Poixe AI docs, [Create a token](https://docs.poixe.com/en/docs/dashboard/create-tokens) and [Token locked](https://docs.poixe.com/en/api-reference/introduction/errors/common/token-locked)
