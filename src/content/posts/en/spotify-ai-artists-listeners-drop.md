---
title: "Spotify's AI artist crash: 18 of the biggest AI acts lost 66% of monthly listeners in six months"
pubDatetime: 2026-12-30T23:20:00Z
modDatetime: 2026-12-30T23:20:00Z
description: "Soulless Music re-read Spotify monthly listeners for 20 AI artists on December 30, 2026: the 18 biggest fell from 14.3M to 4.9M in six months (-66%), while mikeeysmind's Stromae cover only lost 20%. The exceptions, the platform filters that moved in the autumn, and what the numbers do and don't prove."
tags: [ai-music, spotify, trend, data]
draft: false
ogImage: "../../../assets/images/blog/spotify-ai-artists-listeners-cover.png"
---

![The AI artist crash: Spotify's biggest AI acts lost 66% of their listeners in six months](../../../assets/images/blog/spotify-ai-artists-listeners-cover.png)

*Image: soullessmusic.com's report (December 30, 2026), showing combined monthly listeners falling from 14.3M on June 29 to 4.9M on December 30.*

The AI music wave on Spotify just got measured twice, six months apart, and the second reading is ugly. Soulless Music, a site that tracks AI-generated acts, recorded the monthly listeners of every artist in its catalogue on **June 29, 2026** and again on **December 30, 2026**. For the 18 biggest AI artists it tracks, combined monthly listeners fell from **14.3 million to 4.9 million — down 66%**.

That headline figure leaves mikeeysmind out (its own 12.7 million listeners come mostly from one cover), so whether you count it changes the headline number. Sum all 20 rows of the report's table and drop mikeeysmind: the other 19 acts go from 17.3 million in June to 5.5 million in December (−68%), which is the 68% you'll also see quoted elsewhere, including the Hacker News headline. Either cut tells the same story.

## The numbers

Spotify counts a "monthly listener" as any user who played the artist in the previous 28 days, so these are active listeners, not playlist impressions. All figures are from the report's table:

| Artist | June 29 | Dec 30 | Change |
|---|---|---|---|
| surelynotsibi42 | 3.0M | 652K | −79% |
| Kelly Boesch | 1.7M | 580K | −67% |
| Breaking Rust | 974K | 615K | −37% |
| Cain Walker | 811K | 448K | −45% |
| Xania Monet | 524K | 348K | −34% |
| ZionRay | 1.3M | 290K | −78% |
| Enlly Blue | 197K | 256K | **+30%** |
| Joy Rhodes | 958K | 247K | −74% |
| Red Village | 1.3M | 243K | −81% |
| Sienna Rose | 690K | 242K | −65% |
| V A E L O R A | 1.6M | 218K | −87% |
| The Naughty Jukebox | 1.1M | 217K | −80% |
| Enlly | 720K | 154K | −79% |
| The Velvet Sundown | 117K | 82K | −30% |
| mikeeysmind | 16.0M | 12.7M | −20% |

For context, the report also checked 24 artists in its catalogue that its detector considers human (all with 10,000+ listeners in June): the typical one fell about **19%**. So yes, some of the drop is the platform, but not 66% of it.

## One cover beat the entire original-artist playbook

mikeeysmind is the outlier and the most useful data point. Its audience comes almost entirely from "Papaoutai (Afro Soul)", an AI cover of Stromae's song made with the creator Chill77. It fell 20% — mild next to the rest of the list. The report's detector scores the account as *uncertain* at 58%, which is fair: this is a rework of a song people already know, not an invented persona with original material.

The pattern across the rest of the table is the opposite: invented artists with original catalogues lost 65–87%. The two "real" acts with chart history held up better than their peers too — Breaking Rust lost 37% and Cain Walker 45%, after Breaking Rust topped Billboard's Country Digital Song Sales chart in November 2025.

## The counter-examples: AI can still chart

Two things did go right for AI music in the same window, and both came from outside the "invented artist" model:

- **MEOMURU** (Korea, producer duo Glorywave): "The Adult I Dreamed Of" hit **No. 1 on Melon's Top 100 on November 13**, the first AI-assisted song to do so, with lyrics written by people and vocals made with Suno. It spent seven days at No. 1 on Spotify's South Korea daily chart and was still No. 4 on December 28 (Kworb). MEOMURU now has about 497,000 monthly listeners.
- **Gospel**: Billboard's 2026 year-end Hot Gospel Songs chart includes seven songs by four AI acts — Aria Blu (No. 6), Xania Monet (No. 11 and 41), Blu Monroe (No. 17) and Solomon Ray (No. 22, 36, 42).

So AI vocals can top a national chart. What's failing is the anonymous original-song factory, not the tool.

## The platforms moved in the autumn

The report is careful: listener numbers alone don't prove why each act fell. But the timing lines up with three platform changes:

- **Spotify** removed more than **50 million spam tracks** from recommendations.
- **Deezer** added a filter for fully AI music. Deezer has said fully AI tracks were 1–3% of all streams in 2026 but more than half of the songs delivered to it on its busiest days, and that up to 85% of streams on fully AI tracks in 2025 were fraudulent.
- **Tidal** banned fully AI music outright.

Meanwhile Spotify's total monthly active users kept growing: 777 million at the end of June to 788 million at the end of September, per its Q3 results. The platform isn't shrinking; the AI acts inside it are.

## What this means if you build with music models

1. **Distribution is the moat now, not generation.** $0.06–$0.10 a song is cheap for everyone. Getting recommended is what changed.
2. **Known songs travel; unknown personas don't.** The cover held 80% of its audience; original AI acts kept a third.
3. **Human involvement shows up in the data.** MEOMURU had human lyrics and a named producer duo; Breaking Rust and the gospel acts have real chart histories. "Fully automated artist" is the segment that got filtered.
4. **The API bill isn't where the money went.** If you're pricing an AI music product right now, the interesting line item is marketing and playlist placement, not the per-song cost.

## Sources

- Soulless Music: The AI artist crash — https://soullessmusic.com/articles/biggest-ai-artists-december-2026 (December 30, 2026)
- TechRadar coverage — https://www.techradar.com/audio/spotify/like-nails-on-a-chalkboard-the-biggest-ai-artists-on-spotify-have-lost-two-thirds-of-their-listeners-in-the-last-6-months
- Spotify Q3 2026 earnings (via the report) — https://investors.spotify.com/
- Korea JoongAng Daily, MEOMURU / Melon chart (November 15, 2026) — cited by the report
- Billboard Hot Gospel Songs, year-end 2026 — cited by the report
