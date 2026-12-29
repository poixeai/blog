---
title: "Export Controls Modernization Act becomes law January 1 without Trump's signature: Blackwell stays banned for China"
pubDatetime: 2026-12-29T14:15:00Z
modDatetime: 2026-12-29T14:15:00Z
description: "Trump said on December 27 that he will not sign S.6088, the Export Controls Modernization Act of 2026, but will let it through. The bill arrived on his desk December 21, so it becomes law on January 1, 2027 without a signature. What the law requires, what it does not touch, and the dates that matter."
tags: [export-controls, ai-chips, nvidia, policy]
draft: false
ogImage: "../../../assets/images/blog/export-controls-act-jan-1-cover.jpg"
---

![Jensen Huang on stage in front of a slide titled RTX Blackwell at CES 2025](../../../assets/images/blog/export-controls-act-jan-1-cover.jpg)

*Jensen Huang unveiling the Blackwell architecture at CES 2025. Photo: Wikimedia Commons, CC0. (The CES slide is the consumer RTX line; the law bans the data-center Blackwell parts from going to China.)*

On **Sunday, December 27, 2026**, Donald Trump posted on Truth Social that he will not sign the Export Controls Modernization Act of 2026 — the bill Congress passed unanimously a week earlier — but he will not veto it either. Ten days after a bill reaches the White House, an unsigned bill becomes law. So the chip law takes effect **January 1, 2027, without a signature.**

> "I am not going to sign the Export Controls Modernization Act of 2026 because it is not necessary, and does serious damage to our relationship with China… I will allow this misguided legislation to move forward, but will not sign it." — Truth Social, December 27, 2026

This is a follow-up to [our December 23 piece](/blog/posts/en/ai-chip-export-controls-kimi-ascend/) when the House passed the bill 331-0. The news since then is the calendar, not the text.

## The dates that decide it

| Date | What happened |
|---|---|
| Dec 20, 2026 | Senate passes the bill unanimously |
| Dec 21, 2026 | House passes it 331-0; bill transmitted to the President (per congress.gov) |
| Dec 24, 2026 | Trump tells NBC he will sign it ("it can cause lots of problems, but I'm going to sign it") |
| Dec 27, 2026 | Trump reverses on Truth Social; chooses neither to sign nor veto |
| Jan 1, 2027 | Deadline for signature under the 10-day rule (Sundays excepted) — becomes law automatically |

Congress had split the export language out of a wider defense bill after bipartisan fury over the Nvidia scandal and Commerce Secretary Howard Lutnick's handling of it, according to AP.

## What the law actually requires

- **No Blackwell to China.** It bans the sale of Nvidia's more advanced Blackwell chips to China.
- **Report before you approve.** The administration must notify Congress whenever certain chips are approved for sale to China — an approval becomes a disclosure.
- **Location checks on exports.** Exported chips have to carry location verification technology or another way to prevent diversion, per AP's reading of the text.
- **Higher penalties** for export-control violations.
- **Allies pulled in.** Federal agencies must work more closely with allies to keep semiconductor manufacturing equipment from reaching certain countries.
- **Less discretion.** CNBC reports the bill limits the administration's authority to approve advanced AI chip sales to China.

Beijing protested the bill early and warned of retaliation, AP notes. Nothing in the measure is retroactive, and it leaves rulemaking to Commerce — which is where the real definitions of "certain chips" and "location verification" will land.

## What it does not do

- **Nothing about API access.** The law regulates hardware exports. It does not touch model weights, hosted API access, or an OpenAI/Anthropic/Google API key — whoever is billing you. Poixe AI's pricing page read the same on December 29 as on December 22.
- **No named model list.** The bill text does not enumerate GPU SKUs; expect the Commerce rules to define the scope.
- **No immediate token price move.** Export controls change how much frontier compute ends up where, over quarters. If you are budgeting API costs for Q1, this law does not change any per-million-token price today.
- **No veto.** A veto would have sent it back to Congress; Trump chose the pocket route, so the bill's supporters got their law without defending an override vote.

## If you are actually buying Chinese-market compute

The practical question for a team inside China is not this federal law but three things that come after it: which rules Commerce writes, how strictly resale channels are policed, and whether domestic alternatives (Ascend 950DT, T-Head Zhenwu M890 — the chips Kimi said K3.2 Flash was tuned for) keep closing the gap. A chip sale ban does not ban an API call, but it can change which models are cheap to serve. We already wrote up that chain in the [December 23 analysis](/blog/posts/en/ai-chip-export-controls-kimi-ascend/).

What to watch from here: the text once it is law, the Commerce rule-draft timeline, and whether Beijing's threatened retaliation lands on anything measurable (rare-earth arrangements, customs friction, procurement rules).

## Sources

- [AP: Trump says he won't sign chips export control bill but it can become law without him (2026-12-27)](https://apnews.com/article/trump-china-chips-nvidia-controls-c71d4ef00d5decd2a4ab04734edd265d)
- [NBC News: Trump won't sign AI chip export bill unanimously passed by Congress (2026-12-27)](https://www.nbcnews.com/politics/white-house/trump-wont-sign-ai-chip-export-bill-unanimously-passed-cong-rcna616142)
- [CNBC: Trump to let export-control bill become law without his signature (2026-12-27)](https://www.cnbc.com/2026/12/27/trump-chip-export-control-bill.html)
- [BBC: Trump says he will not sign bill that puts tight limits on AI chip exports (2026-12-27)](https://www.bbc.co.uk/news/articles/cr4ggw79p2qvo)
- [SiliconANGLE: Trump flip-flops on chip export bill, will allow it to become law (2026-12-27)](https://siliconangle.com/2026/12/27/trump-flip-flops-on-chip-export-bill-says-he-wont-sign-it-after-all-but-will-allow-it-to-become-law)
- [Congress.gov: S.6088, Export Controls Modernization Act of 2026](https://www.congress.gov/bill/119th-congress/senate-bill/6088)
- [Poixe AI pricing](https://poixe.com/pricing)
