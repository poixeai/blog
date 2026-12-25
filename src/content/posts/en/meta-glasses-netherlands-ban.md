---
title: "Meta smart glasses banned from sale in the Netherlands: what the Amsterdam court ruled on December 24, and the €100,000-a-day clock"
pubDatetime: 2026-12-25T08:35:00Z
modDatetime: 2026-12-25T08:35:00Z
description: "An Amsterdam court banned Meta from selling its smart glasses in the Netherlands and from using Dutch recordings to train AI, with a €100,000-per-day penalty from 18 January 2027. What the ruling actually says, why the recording LED was not enough, and who is affected."
tags: [smart-glasses, meta, privacy, regulation]
draft: false
ogImage: "../../../assets/images/blog/meta-glasses-netherlands-ban-cover.jpg"
---

![Ray-Ban Meta smart glasses with charging case](../../../assets/images/blog/meta-glasses-netherlands-ban-cover.jpg)

*Photo: CCadio, CC BY 4.0, via Wikimedia Commons. The Meta glasses this ruling covers are the camera-equipped Ray-Ban and Oakley models.*

On 24 December 2026 the Amsterdam District Court's interim relief judge banned Meta from offering its smart glasses in the Netherlands, effective immediately, and from processing recordings of people living in the country — including using them to train AI models. If Meta does not comply, it owes €100,000 per day starting Monday 18 January 2027, capped at €10 million.

It came out of two *kort geding* (interim injunction) cases heard together on 26 November — one brought by the foundations Offlimits and The Firewall, the other by the consumer association Consumentenbond — against Meta and its eyewear partner Luxottica. Both judgments (ECLI:NL:RBAMS:2026:12601 and 12602) were delivered by the same judge, mr. M.L.S. Kalff.

## The ruling at a glance

| Item | What the court ordered |
|---|---|
| Sale | Meta Platforms Technologies Ireland may no longer offer the glasses in the Netherlands, directly or through third parties |
| Data | Meta may not process recordings of people living in the Netherlands, or use them for AI training |
| Penalty | €100,000 per day from 18 January 2027, max €10 million |
| Status | Preliminary ruling; Meta says it will appeal, and the orders remain in force during appeal |
| Luxottica | All claims against the eyewear manufacturer rejected |
| Already-sold glasses | Owners are not ordered to stop using them |

## Why the sale was banned

The court's reasoning is about bystanders, not buyers. In its own summary, it found it "sufficiently plausible that the glasses are also used to record others unnoticed and that the glasses can thereby lead to large-scale and structural unlawful infringement of personal privacy."

Two design facts did most of the work:

- **A camera at eye level in ordinary-looking glasses.** The court noted the discreet design, and that the blinking LED is not an effective safeguard. It cited Dutch media reports about hundreds of women secretly filmed with camera glasses, with footage shared in a Telegram group of more than 30,000 members.
- **The burden falls on everyone else.** If any normal-looking pair of glasses might be a Meta pair, the court wrote, people have to work out whether they are being filmed, and "people can no longer be themselves without inhibition." A society in which everyone must treat every pair of glasses as a possible camera is not desirable, it added.

Meta's defence was that users, not the manufacturer, are responsible for misuse. The court accepted the premise and rejected the conclusion: individual wearers are liable for unlawful conduct, but "Meta remains responsible for offering the glasses without sufficiently effective safeguards to protect the privacy of others."

## The GDPR half

The second order runs on data-protection law (the AVG, the Dutch GDPR implementation). The court concluded Meta also processed personal data unlawfully: it did not explain how it processes footage, or what it does to minimise it, and it did not name a legal basis. As for consent from the people being filmed, the court found it implausible that every passer-by agrees.

Meta had told the hearing that glasses footage helps train AI models when users post it publicly, and argued that a user's choice to share cannot create duties for Meta toward the stranger in the frame. The judge's answer: posting does not cancel Meta's own obligations.

![Rechtbank Amsterdam, Parnassusweg building](../../../assets/images/blog/meta-glasses-netherlands-ban-2.jpg)

*The Amsterdam District Court's building at Parnassusweg. Photo: Ceescamel, CC BY-SA 4.0, via Wikimedia Commons.*

## What the order does not do

- **It does not recall glasses already sold.** The case was about sale and Meta's processing, not about owners' camera rolls. Dutch coverage summarised it the same way: people who already own a pair may keep using it, and the Dutch data protection authority has separately warned that filming others with them is almost always illegal.
- **It does not bind Luxottica.** The claims against the Ray-Ban maker failed for lack of substantiation.
- **It is not final.** This is an interim ruling; a full trial can still follow, and Meta has four weeks to appeal. Because the judgments are declared enforceable notwithstanding appeal (*uitvoerbaar bij voorraad*), the ban stays in force while the appeal runs.
- **The numbers can stack.** NRC noted the total could reach €300,000 per day and €30 million across the two cases and the different Meta entities named.

Meta said it "fundamentally disagrees" with the ruling, called it "based on an incorrect assessment of how our products and privacy protections work", and confirmed it will appeal. On 24 December the glasses were still orderable on Meta's Dutch site, with several models marked "4 days left", NOS reported.

## Camera glasses were already under pressure in Europe

The December ruling is the sharp end of a year of regulatory warnings:

| Date | Move |
|---|---|
| 13 Oct 2026 | European Data Protection Board adopts Statement 01/2026 on smart glasses: recording indicators should be on by default, hard to disable and easy for bystanders to notice; using footage for AI training is hard to justify |
| 18–19 Nov 2026 | Dutch DPA (AP) tests six AI camera glasses sold in the Netherlands, finds recording lights barely visible and easy to tape over while most kept filming, and advises consumers not to buy one |
| 26 Nov 2026 | The two Dutch cases are heard in Amsterdam |
| 24 Dec 2026 | Sale and data-processing bans issued; Meta says it will appeal |

Outside Europe, Reuters reports South Korean lawmakers have introduced bills requiring recording indicators on wearables, with fines of more than $7,000 for failing to notify people being filmed.

## If you build with camera input

Nothing in this ruling stops you from building an assistant that describes what a camera sees — it constrains a specific product's design and data pipeline. If you are prototyping that kind of app, the vision model does not have to be baked into the hardware: Poixe AI aggregates 188 models behind an OpenAI-compatible endpoint at `https://api.poixe.com/v1/chat/completions`, including vision-capable IDs such as `gemini-helium`, `gpt-5.4`, `claude-sonnet-5-6` and `doubao-1.5-vision-pro-250328`. List prices are billed at 0.8× and top-ups start at $5 (model list checked 2026-12-25).

## Sources

- Rechtspraak (Dutch judiciary), "Verkoop Meta-bril in Nederland verboden", Rechtbank Amsterdam, 24 December 2026: https://www.rechtspraak.nl/organisatie-en-contact/organisatie/rechtbanken/rechtbank-amsterdam/nieuws/2027/12/verkoop-meta-bril-in-nederland-verboden — judgments ECLI:NL:RBAMS:2026:12601 and ECLI:NL:RBAMS:2026:12602
- Reuters, "Meta ordered to halt sales of smart glasses in the Netherlands", 24 December 2026: https://www.reuters.com/world/dutch-court-orders-meta-halt-sales-smart-glasses-netherlands-2026-12-24/
- DW, "Meta ordered to stop selling smart glasses in the Netherlands", 24 December 2026: https://www.dw.com/en/meta-ordered-to-stop-selling-smart-glasses-in-the-netherlands/a-80292881
- The Verge, "Meta ordered to stop selling smart glasses in the Netherlands", 24 December 2026: https://www.theverge.com/tech/1062676/meta-glasses-ban-sales-court-netherlands
- NRC, "Rechter verbiedt de verkoop van Meta-bril in een 'baanbrekende uitspraak'", 24 December 2026: https://nrc.nl/nieuws/2026/12/24/rechter-verbiedt-de-verkoop-van-meta-bril-in-een-baanbrekende-uitspraak-a4944595
- Offlimits, "Rechter verbiedt verkoop 'gluurbril' Meta in Nederland", 24 December 2026: https://offlimits.nl/nieuws/rechter-verbiedt-verkoop-gluurbril-meta-in-nederland
- Autoriteit Persoonsgegevens, "AP raadt aankoop AI-camerabrillen af", 19 November 2026: https://autoriteitpersoonsgegevens.nl/actueel/ap-raadt-aankoop-ai-camerabrillen-af-ernstige-risicos-voor-gebruikers-en-omstanders
- EDPB, Statement 01/2026 on smart glasses, 13 October 2026: https://www.edpb.europa.eu/documents/statement/statement-of-the-edpb-on-smart-glasses_en
- TechBag, "Dutch court bans Meta's smart glasses from sale", 24 December 2026: https://www.thetechbag.com/blog/dutch-court-bans-meta-smart-glasses-100000-euros-a-day
- Poixe AI model list, `GET https://api.poixe.com/v1/models`, 188 IDs on 2026-12-25
