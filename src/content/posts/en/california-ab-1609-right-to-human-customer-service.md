---
title: "California's right to a human takes effect January 1, 2027: what AB 1609 requires of customer-service chatbots"
pubDatetime: 2026-12-31T13:20:00Z
modDatetime: 2026-12-31T13:20:00Z
description: "AB 1609 (Chapter 733) adds Business and Professions Code §§22625–22629 on January 1, 2027: no chatbot may pose as a human, large companies must let customers ask for an agent and make a good-faith effort to connect them in 15 minutes, and penalties run $5,000 then $10,000. Here is the statutory text, the exemptions, and who actually enforces it."
tags: [regulation, california, chatbots, customer-service, ai-policy]
draft: false
ogImage: "../../../assets/images/blog/california-ab-1609-right-to-human-cover.png"
---

![Governor Newsom's September 28, 2026 press release announcing the signing of AB 1609 among other bills](../../../assets/images/blog/california-ab-1609-right-to-human-cover.png)

*Governor Gavin Newsom's press release of 28 September 2026: "Less time running in circles with customer service chatbots, fewer headaches." The bill list at the bottom names "AB 1609 by Assemblymember Rick Chavez Zbur (D-Hollywood) — Customer service chatbots." Screenshot taken 2026-12-31.*

Starting **January 1, 2027**, businesses with more than **$500 million** in national gross annual revenue that serve California customers have to give them a way out of the chatbot. AB 1609 — Chapter 733 of the 2026 statutes, signed by Governor Newsom on **September 28, 2026** — adds Chapter 22.6.1, sections **22625 through 22629**, to Division 8 of the California Business and Professions Code. Coverage this week called it a first-in-the-nation rule; the Washington Post summed up the legislative analysis behind it as "everybody hates them."

## What the statute actually requires

| Section | Requirement |
|---|---|
| §22626(a) | A large private business "shall not represent that a customer service chatbot is a human." |
| §22626(b)–(c) | If a reasonable person is likely to be misled, it must give a "clear and conspicuous disclosure" that the chatbot is artificially generated — delivered in the same medium the chatbot uses. |
| §22627(a) | During at least regular business hours, a simple feature on **all** customer-service platforms (online chat and phone) letting a customer request an agent — via commonly understood commands, prompts, menu selections or verbal requests. |
| §22627(b) | A "good faith effort" either to **connect within 15 minutes** of the request, or to set a specific appointment **within one business day** for an agent to call or connect. |
| §22627(c) | After reaching an agent: good-faith effort that no single wait exceeds 15 minutes and that cumulative hold or escalation queues stay under **one hour** total. |
| §22627(d) | Online businesses that also run phone service must post that phone number "clearly and conspicuously" on their website. |

Definitions matter. "Large private business" means more than $500M in gross annual revenue **nationally**, not in California. "Customer" means a natural person **residing in California**, with residence defined as the customer's account address. "Regular business hours" is capped at 10 hours a day over a five-day week, or 8 hours a day over seven days, excluding days the business is ordinarily closed and state or federal holidays. "Chatbot" means an AI system with a natural-language interface giving "adaptive, human-like responses." "Services" covers anything for which the customer pays — a subscription, fee or recurring charge — and excludes free tiers that only offer a future upgrade.

## The exemptions, and there are several

- **Email, web forms and voicemail** are excluded from the 15-minute rule. The law says no 15-minute connect is required if the request comes in by those channels.
- **No retroactive channels.** A business is not required to offer customer service on a platform it had not otherwise made available to customers as of January 1, 2027.
- **No phone service, no new phone service.** A business that had no telephonic customer service as of January 1, 2027 need not add it, provided customers can promptly reach an agent another way.
- **Sector carve-outs:** hospitals, when the communication concerns health care services (a long list covering appointment scheduling, intake, prior authorization, discharge planning and billing); consumer reporting agencies under the FCRA; exclusive internal business-to-business lines; and utilities complying with the CPUC's General Orders 133 and 103-A.
- **Force majeure:** unforeseen circumstances beyond the business's control, and emergencies explicitly including IT or telecommunications outages.
- **"Good faith" has a safe-harbor-like test:** using "commercially reasonable and practicable standards that are designed and intended to achieve compliance" satisfies it.

## Who can sue: nobody, directly

This is the part press coverage tends to blur. §22628(d) says the chapter **does not establish a private right of action**. Enforcement belongs to "a public prosecutor" — the Attorney General or a district attorney or city attorney, under **§22628(a)**. Penalties are **$5,000 for an initial violation** and **$10,000 for each subsequent violation** (§22628(b)), not a fixed $10,000 per violation. The statute says the duties are cumulative with other law (§22629).

So a Californian who asks for a human on January 1 gets a right, not a claim: the remedy is a prosecutor deciding to act on a pattern of violations.

![Ars Technica article on California's right to a human, December 5 2026: headline and lead paragraphs, robot face with headset illustration](../../../assets/images/blog/california-ab-1609-right-to-human-2.png)

*Ars Technica, 5 December 2026 — "California to chatbot-weary customers: Starting in 2027, you can demand a human agent." Screenshot taken 2026-12-31.*

## What it means if you run a support bot

For a company under the threshold, nothing changes. For one over it, the compliance checklist is narrower than the hype but harder to fake than a banner:

1. Put a real intake path — a button, a menu item, or a phrase the bot recognizes — on every channel where the chatbot operates.
2. Log the timestamp of the request. The 15-minute clock and the one-business-day appointment clock both start there.
3. If you cannot connect, the schedule-an-appointment branch is the fallback the statute names, not "we'll look into it."
4. Cap hold time after connection, and cap cumulative queue time at one hour, or you fail the good-faith test even if the first 15 minutes worked.
5. Disclose artificial identity in the channel's own medium — a spoken disclosure on phone, visible text in chat, not a footer link in the terms of service.

The statute was one of several consumer bills Newsom signed that day, alongside a ban on louder-than-content podcast ads and an elimination of fees for paid-family-leave paperwork. The Assemblymember behind it, Rick Chavez Zbur, told Ars Technica the reason was blunt: "Because people are not able to get to human beings when they need it!"

## Sources

- California Legislative Information, [AB-1609 Customer service chatbots.](https://leginfo.legislature.ca.gov/faces/billTextClient.xhtml?bill_id=202520260AB1609) (Chapter 733, approved and filed 2026-09-28; full bill text read 2026-12-31)
- California Business & Professions Code, [§22625](https://leginfo.legislature.ca.gov/faces/codes_displaySection.xhtml?lawCode=BPC&sectionNum=22625.), [§22627](https://leginfo.legislature.ca.gov/faces/codes_displaySection.xhtml?lawCode=BPC&sectionNum=22627.), [§22628](https://leginfo.legislature.ca.gov/faces/codes_displaySection.xhtml?lawCode=BPC&sectionNum=22628.) (Effective January 1, 2027)
- Governor Gavin Newsom, [Governor Newsom signs commonsense legislation to make your life easier](https://www.gov.ca.gov/2026/09/28/governor-newsom-signs-commonsense-legislation-to-make-your-life-easier/) (2026-09-28)
- Ars Technica, [California to chatbot-weary customers: Starting in 2027, you can demand a human agent](https://arstechnica.com/tech-policy/2026/12/california-to-chatbot-weary-customers-starting-in-2027-you-can-demand-a-human-agent/) (Cyrus Farivar, 2026-12-05)
- The Washington Post, ['I'd like to speak to a human.' In California, that will soon be a right](https://www.washingtonpost.com/nation/2026/12/30/california-is-giving-customers-right-speak-human/) (2026-12-30)
