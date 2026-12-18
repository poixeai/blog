---
title: "OpenAI's first Public Benefit Impact Report: 1.2B weekly users, 90%+ free, and two training pauses (December 2026)"
pubDatetime: 2026-12-18T13:20:00Z
modDatetime: 2026-12-18T13:20:00Z
description: "OpenAI published its first Public Benefit Impact Report on December 17, 2026: 1.2B weekly active users, more than 9 in 10 using products for free, two pauses of frontier training this year, and a GPT-6.1 Astra release it held back."
tags: [openai, news, report, governance]
draft: false
ogImage: "../../../assets/images/blog/openai-public-benefit-impact-report-2026-cover.png"
---

![OpenAI Public Benefit Impact Report 2026 title card](../../../assets/images/blog/openai-public-benefit-impact-report-2026-cover.png)

*OpenAI's official social card for the report, published December 2026. Source: openai.com/index/pbc-impact-report-2026.*

OpenAI published its first **Public Benefit Impact Report** on December 17, 2026 — a 34-page annual document that reports progress against four objectives: advance the AI frontier, broadly distribute AI's benefits, protect people and preserve human control, and grow responsibly. It is the first edition since the October 2025 recapitalization turned the for-profit into a public benefit corporation. Here is what is actually in it, and why API users should care about three of the numbers.

## The numbers OpenAI puts on page 5

| Figure | What it counts | As of |
|---|---|---|
| **1.2 billion** | weekly active users | October 2026 |
| **90%+** | weekly active users who access the products for free | September 2026 |
| **180** | countries and territories where people use ChatGPT | September 2026 |
| **300M+** | people who ask health-related questions each week | July 2026 |
| **200M+** | people who seek finance-related help each month | May 2026 |
| **140M** | people who use ChatGPT for math and science concepts each week | March 2026 |
| **4M+** | people in the U.S. using ChatGPT to plan or run a business | March 2026 |
| **$1B** | commitment to equip frontline cyber defenders | September 2026 |

The report also states products are used in nearly 150 languages, that OpenAI for Countries had partnerships in 25 countries as of November 2026, and that more than half of active adult users on individual ChatGPT plans primarily use a language other than English.

**The 90%+ free figure is the headline for anyone building on an API.** Free access is the product's default state, not a trial. That does not make API calls free — but it explains why the paid tier is priced per token instead of per seat. On Poixe AI, whose `/v1/models` list showed 185 models on December 18, 106 of them were free-tier.

## Governance: the foundation can replace the board

After the October 2025 recapitalization, **OpenAI Group PBC** operates as a public benefit corporation controlled by the **OpenAI Foundation**, a nonprofit public charity. The report spells out the mechanics: the Foundation appoints and can replace the PBC's directors, has approval rights over certain major corporate decisions, and holds a substantial ownership stake. For safety and security decisions, the PBC board is legally required to consider only the mission. The Foundation's Safety and Security Committee provides oversight across both organizations and has authority to require mitigation — up to halting the release of a model.

That structure matters to developers because it means model releases can be slowed by a body that is not the engineering team.

## Safety: two pauses and one held release

The report is unusually specific about this year's caution: *"we paused frontier model training twice this year, held back the release of GPT-6.1 Astra, and raised the safety and alignment standards that our most capable models must meet."* It does not say what triggered the pauses; it says monitoring tools to stop training runs were improved, and names a "Control Room" for tracking and stopping research workloads.

Other first-party claims: four independent assessors run embedded evaluations of frontier models and safeguards, more than 25 reports documenting misalignment examples were published, and safety and alignment work is described in four layers (model alignment, security and workload isolation, blocking safeguards, monitoring and response).

One detail worth checking: as of 2026-12-18, OpenAI's own model list has `gpt-6.1-sol` and `gpt-6.1-terra` — no `gpt-6.1-astra`. That is consistent with the report's wording about a held-back release, and it means your gateway model list is the reality check for the roadmap.

## Compute: efficiency is the section to read

Two numbers in the "Grow responsibly" section look like pricing signals:

- **Jalapeño**, OpenAI's first custom inference chip, delivered **1.5 to 1.9 times the AI work per watt** at peak throughput across three public models compared with the tested systems, as of August 2026.
- Software changes to how **GPT-5.6** generates responses improved **token-generation efficiency by more than 15%**.

Efficiency is where price cuts come from, and it is the metric to track if you are budgeting API spend. For now, list prices at the API level are unchanged — the report contains no pricing, rate limit or terms changes, so a relay at 20% off official list (Poixe's 8.0 折, $5 minimum top-up) still computes the same way.

## What the report adds on community and energy

OpenAI says it will pay the full cost of powering every compute campus it owns and operates, and that before major spending it will provide financial assurances protecting other customers. Launched in November 2026, its Grid Protectors Program lets campuses cut electricity demand when grids are strained; the Effingham County, Georgia campus agreement includes up to 1,000 megawatts of flexible demand response. New owned campuses will prioritize closed-loop or low-water cooling, and site-level water and electricity use will be published for future campuses. At the Abilene, Texas site, cooling water recirculates in sealed pipes rather than evaporative towers.

On jobs: the planned Effingham County campus is expected to support at least 400 ongoing operating jobs with average annual salaries of $80,000, separate from more than 1,000 construction jobs. OpenAI reports more than $175 million committed in community benefits for data-center host communities in North America, including a $4.8 million grant for free school meals for all 14,000 students in Effingham County and a $6 million childcare commitment with SB Energy in Pike County, Ohio.

## What this means if you build on the API

- **No API change.** The report is governance and impact, not a product announcement — nothing in it changes API pricing, models, rate limits or terms.
- **Expect the cost curve to keep bending.** If a >15% token-efficiency gain and a 1.5–1.9x work-per-watt chip both ship, list prices have room to move; routing through a gateway at a fixed discount keeps that pass-through automatic.
- **Treat releases as policy variables.** "Held back" is now in an official report. Pin exact model IDs, keep one fallback in your config, and check `/v1/models` instead of trusting roadmaps.

## TL;DR

- OpenAI's first Public Benefit Impact Report (December 17, 2026) reports **1.2B weekly active users**, **90%+ of them free**, in 180 countries, in nearly 150 languages.
- Governance: OpenAI Group PBC controlled by the OpenAI Foundation, which appoints the board and can require mitigation including halting a release.
- Safety: frontier training paused twice this year, GPT-6.1 Astra held back; 4 independent assessors, 25+ misalignment reports.
- Compute: Jalapeño chip 1.5–1.9x AI work per watt (Aug 2026); GPT-5.6 token efficiency +15%.
- For API users: no pricing or terms change in the report; 185 Poixe models with 106 free on 2026-12-18; pin model IDs and keep a fallback.

## Sources

- OpenAI, Public Benefit Impact Report 2026 (landing page, December 2026): https://openai.com/index/pbc-impact-report-2026/
- OpenAI, 2026 PBC Impact Report (PDF, 34 pages; figures on p.5, p.28–29): https://cdn.openai.com/pdf/c233b87f-8936-438a-b7c9-62cabb0e02f5/openai-public-benefit-corporation-impact-report.pdf
- Poixe AI model list (185 models, 106 free, checked 2026-12-18): https://api.poixe.com/v1/models
- Poixe AI free models: https://poixe.com/products/free
- Poixe AI pricing (official list price × 0.8, $5 minimum top-up): https://poixe.com/pricing
- OpenAI, GPT-6.3 Astra model page: https://developers.openai.com/api/docs/models/gpt-6.3-astra
- OpenAI, model catalog (lists GPT-6.1 Sol and GPT-6.1 Terra, no GPT-6.1 Astra): https://developers.openai.com/api/docs/models
