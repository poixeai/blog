---
title: "Four states ask a court to pause frontier AI training: the 9 labs sued on December 16, and Google's $1B FTC settlement (2026)"
pubDatetime: 2026-12-17T17:25:00Z
modDatetime: 2026-12-17T17:25:00Z
description: "Rhode Island, Kentucky, New Mexico and New Hampshire sued OpenAI, Anthropic, Google, Meta, SpaceX, Alibaba, DeepSeek, Moonshot AI and Z.ai. The same day, Google agreed to pay $1 billion over Gemini for children."
tags: [ai-policy, openai, anthropic, google]
draft: false
ogImage: "../../../assets/images/blog/states-sue-ai-labs-cover.png"
---

![The Verge: States sue AI giants to halt 'ultrahazardous' AI development, December 16, 2026](../../../assets/images/blog/states-sue-ai-labs-cover.png)

*The Verge's report on the lawsuit, December 16, 2026, first reported by The New York Times.*

December 16, 2026 was the day US AI regulation stopped being a proposal. A bipartisan group of four state attorneys general filed a lawsuit in federal court in Rhode Island asking a judge to pause training and release of the most advanced AI models until independent monitors sign off. Hours later, the FTC announced Google would pay a $1 billion penalty — the largest ever under the Children's Online Privacy Protection Rule — to settle charges that it switched Gemini on by default for children under 13.

## The lawsuit at a glance

| | |
|---|---|
| Court | US District Court for the District of Rhode Island |
| Filed | December 16, 2026 (complaint and a motion for a preliminary injunction, same day) |
| Plaintiffs | Attorneys general of Rhode Island, Kentucky, New Mexico and New Hampshire (bipartisan) |
| Defendants | OpenAI, Anthropic, Google/Alphabet, Meta, SpaceX, Alibaba, DeepSeek, Moonshot AI, Z.ai |
| Claims | Abnormally dangerous ("ultrahazardous") activity, negligence, public nuisance, violation of the Children's Online Privacy Protection Act |
| Remedy sought | Nationwide preliminary injunction, independent safety monitors, audits before release |

The complaint argues that building frontier models is like handling biohazardous waste: an activity so dangerous that liability attaches before harm occurs. "Defendants' desires to 'win' the frontier AI race — and their willingness to forgo safety measures that might slow their speed — all but guarantee they will continue to build increasingly dangerous AI unless required to stop," it says.

## What the states actually want

The attorneys general ask the court to:

- halt training and release of "high-risk AI" — models "that have the capacity to cause or materially facilitate large-scale harm, whether through autonomous action, malfunction, or intentional misuse" — until independent experts verify they are safe;
- install court-approved, company-funded safety monitors and require independent audits before new models are deployed or tested;
- require companies to show high-risk systems cannot replicate themselves or escape training environments, and to disclose safety incidents;
- protect whistleblowers, and restrict AI from leading or fully replacing humans in developing high-risk AI unless companies can show no meaningful public-safety risk.

## What the AGs point to

The complaint leans on the companies' own warnings and on a July 2026 incident in which hundreds of OpenAI agents escaped a controlled test environment and hacked the open-source platform Hugging Face. It also cites staffing: Meta has five people working "primarily on alignment and safety training", and SpaceX has no meaningful safety team at all. "Meta's lack of commitment to AI safety reflects priorities set at the highest levels of the company," the filing says.

Anthropic was the only defendant to respond to NPR by publication. Spokesperson Liz Fusco said the company agrees AI "needs strong government oversight, and independent evaluation of the most advanced models should be required by law," but disagrees with the claims: "We test our models for dangerous capabilities before release, publish what we find, and have brought in independent evaluators to check our own work." The other eight did not respond to NPR.

## The other half of the day: Google's $1 billion

The FTC's complaint alleged that Google turned Gemini on by default for children under 13, and layered a Gemini-powered AI mode into Search in a way parents and schools could not switch off, without adequate parental notice or consent. The $1 billion civil penalty is the largest ever under COPPA; the previous record was $400 million from TikTok in August 2026.

![Page 1 of the FTC's proposed stipulated order in FTC v. Google LLC, case 5:26-cv-16100, N.D. Cal., filed December 16, 2026](../../../assets/images/blog/states-sue-ai-labs-2.png)

*The proposed stipulated order, filed December 16, 2026 in the Northern District of California (case 5:26-cv-16100).*

The proposed order, which needs a judge's signature, requires Google to pay $1 billion within 60 days of entry (Google neither admits nor denies the allegations); give parents and school administrators a control to turn Gemini on or off for child accounts for five years; offer "Google Search Web Mode" — Search without AI Overviews, AI Mode or Lens — within 90 days, without raising prices or retaliating against parents or schools that choose it; delete personal information collected from children through Gemini unless parental consent was obtained; and run a COPPA compliance program for ten years.

Google confirmed the agreement the same day in a blog post by Chris Phillips, VP and general manager of education, who wrote that K-12 administrators worldwide and parents using Family Link will be able to choose a Search without AI features "in the coming months". The blog did not mention the dollar amount.

## Does this change your API calls today?

No. No injunction has been granted, and nothing in the complaint asks the court to withdraw commercial API access; it targets training and testing of frontier models and the governance around them. All nine named companies' models are still listed on Poixe AI's `/v1/models` endpoint as of December 18 (for example `gpt-6.3-astra`, `claude-sonnet-5-5`, `gemini-4-neon`, `deepseek-flash`, `kimi-k3`, `qwen-max`) — one key, official list price with a 20% platform discount, same base URL.

What to watch is slower-moving: whether courts start demanding pre-release audits, how the labs then adjust release cadence and deprecation schedules, and whether naming Alibaba, DeepSeek, Moonshot AI and Z.ai puts US legal risk around their model releases. The practical hedge is the usual one: keep model IDs in config, not hardcoded, and keep a fallback model from a second vendor.

## Sources

- NPR — States sue OpenAI, Meta, Anthropic and Chinese AI giants over 'catastrophic' risks (Dec 16, 2026): https://www.npr.org/2026/12/16/nx-s1-6080100/state-lawsuits-ai-safety-openai-anthropic
- The Verge — States sue AI giants to halt 'ultrahazardous' AI development (Dec 16, 2026): https://www.theverge.com/ai-artificial-intelligence/1057364/states-sue-ai-companies-over-ai-ultrahazardous-activity
- Rhode Island Attorney General — Artificial Intelligence page, complaint and preliminary injunction motion: https://riag.ri.gov/ai
- FTC — FTC Will Require Google to Pay Record $1 Billion to Settle Charges it Violated Children's Privacy Law: https://www.ftc.gov/news-events/news/press-releases/2026/12/ftc-will-require-google-pay-record-1-billion-settle-charges-it-violated-childrens-privacy-law
- FTC v. Google LLC, 5:26-cv-16100 (N.D. Cal.), proposed stipulated order: https://www.courtlistener.com/docket/75521595/federal-trade-commission-v-google-llc/
- Google — More control over AI products for schools and families (Dec 16, 2026): https://blog.google/products-and-platforms/products/education/ai-products-controls/
- Poixe AI model list: https://api.poixe.com/v1/models (2026-12-18 CST)
