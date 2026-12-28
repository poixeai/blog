---
title: "Grok 4.8's 1.8T checkpoint scores 56.8 on Artificial Analysis — 6th on Musk's own chart, with no release date or API price"
pubDatetime: 2026-12-28T14:35:00Z
modDatetime: 2026-12-28T14:35:00Z
description: "Musk posted an Artificial Analysis Intelligence Index v5.1.1 chart on 27 December 2026 with five xAI internal checkpoints: 1.8T frontrunner 56.8 (#6 of 47 published models), 500B front runner 46.7, 1.8T SFT base 38.1, 1.7T SFT base 32.6. Grok 4.7 shipped at 34.4. A day later, AA's public list and xAI's docs still have no Grok 4.8 entry, API ID or price."
tags: [grok, xai, artificial-analysis, benchmarks, model-release]
draft: false
ogImage: "../../../assets/images/blog/grok-4-8-aa-checkpoint-chart-cover.jpg"
---

![Artificial Analysis Intelligence Index v5.1.1 chart posted by Elon Musk, with five purple-striped xAI internal checkpoints at 56.8, 46.7, 43.1, 38.1 and 32.6](../../../assets/images/blog/grok-4-8-aa-checkpoint-chart-cover.jpg)

*Musk uploaded this chart to X on 27 December 2026 at 05:07 UTC. The purple striped bars are xAI internal checkpoints, the rest are published models. Top bar: Claude Opus 5.6 at 65.2. Outlined bar near the bottom: Grok 4.7 at 34.4.*

Since Christmas Eve, every public number for Grok 4.8 has come from Elon Musk's X account, one screenshot at a time. The latest is this Artificial Analysis Intelligence Index v5.1.1 chart, posted on 27 December as a reply to Epic Games founder Tim Sweeney, with five internal xAI checkpoints drawn in among the 47 published models and one line of text: "These are the last AA benchmarks, but we've made many improvements since then."

It is the same model family Musk named a week earlier: Grok 4.8 is the 1.8T looped build, and a larger 3.6T looped run started training around 24 December. The earlier post on the architecture is [here](https://poixeai.github.io/blog/posts/en/grok-4-8-looped-model/).

## What is on the chart

| Bar on Musk's chart | Score | Rank shown |
| --- | --- | --- |
| 1.8T frontrunner (xAI internal) | 56.8 | #6 |
| d47-500B front runner (xAI internal) | 46.7 | #13 |
| d47-1224-soup (-a) (xAI internal) | 43.1 | #17 |
| 1.8T SFT base (xAI internal) | 38.1 | #20 |
| 1.7T SFT base (xAI internal) | 32.6 | #29 |
| Grok 4.7 (xhigh), shipping today | 34.4 | #26 |

The published models on either side of the 56.8 bar, as drawn on the chart:

| Model | Score | Rank |
| --- | --- | --- |
| Claude Opus 5.6 | 65.2 | #1 |
| Claude Fable 5.2 | 61.9 | #2 |
| GPT-6.3 Astra (max) | 61.5 | #3 |
| Gemini 4 Neon (xhigh) | 59.4 | #4 |
| Claude Sonnet 5.6 (max) | 59.3 | #5 |
| **1.8T frontrunner** | **56.8** | **#6** |
| Gemini 4 Carbon (high) | 55.3 | #6 |
| Gemini Helium (xhigh) | 55.3 | #7 |
| Claude Opus 5.5 (max) | 55.1 | #8 |
| GPT-6.2 Sol (max) | 53.8 | #9 |

Two footnotes on the chart itself are worth reading before quoting any of it. The rank is described as the "true placement against AA's 47 published headline model releases", with variants not pushing published entries down — which is why #6, #13, #17, #20 and #29 each appear twice. And the score is the "midpoint of pending-task range", meaning some benchmark tasks had not finished; the exact min and max sit in a black whisker (visible on the 1.7T bar).

## What the spread actually says

- **Same 1.8T base, SFT to RL: 38.1 → 56.8, +18.7 points.** Musk says the frontrunner is not the final model — "we've made many improvements since then" — and that the 1.8T build was still in reinforcement learning when he posted.
- **1.7T SFT 32.6 vs 1.8T SFT 38.1:** scale alone is +5.5 before any post-training, which is his stated reason for dropping the 1.7T unlooped build.
- **The 500B candidate (d47-500B front runner) at 46.7** lands #13, between GPT-6.1 Terra (47.1) and Muse Wonder Full (46.5), above Kimi K3.2 Flash (43.7), MiniMax-M4 (43.4) and Kimi K3.1 Pro (43.2). Musk's comment on it: "The lil 500B Baby Grok is actually quite awesome. It's insanely fast!"
- **Against the shipped model:** Grok 4.7 sits at 34.4 (#26) on the same chart, so the 1.8T frontrunner is +22.4 points above what xAI actually sells today. I checked Artificial Analysis' public models page at 22:30 CST on 28 December and Grok 4.7 (xhigh) reads 34.39 there — the chart's public numbers hold up.

## Two self-reported claims, neither with a task set

On 27 December at 18:24 UTC Musk added, without numbers or attachments: "Latest results this morning show that the Grok 1.8T is meeting or exceeding all frontier models (that are accessible to the public) at real-world chip design." No task set, comparison list, metric or raw output came with it, and xAI has published no technical material for the 1.8T build.

Earlier, replying to Tim Sweeney, he said Grok 4.8 was beating Neon on several benchmarks but that if the leaked Neon 2 numbers were right, "we probably need the 3.6T to match Neon 2". That Neon 2 table was itself a re-creation; its footnote marked the Neon 2 numbers as predicted.

## What is still missing on 28 December

- **Artificial Analysis' own leaderboard:** no Grok 4.8 or 1.8T row. The Grok entry is still Grok 4.7 (xhigh) at 34.39. AA ranks its published releases, so a chart rendered by xAI cannot appear there.
- **xAI's own docs:** `docs.grok.com/developers/models` (where docs.x.ai now redirects) still carries the **Latest** badge on Grok 4.7 — 500k context, $2.00 input, $0.50 cached input, $6.00 output per 1M tokens, with prompts at 200k tokens or more billed at $4 / $1 / $12. No `grok-4.8` ID, price or model card at 22:30 CST on 28 December.
- **Rumors:** on 28 December testingcatalog asked "Are we getting a hint that Grok 4.8 is about to be finally released tomorrow?" — a guess with 535 likes, not a statement from xAI.
- **What is on the record:** Musk's 24 December note that a beta would land shortly after Christmas, the 27 December chart and chip-design post, and the 3.6T run that began around 24 December. Nothing else.

![docs.grok.com Models page on 28 December 2026: Grok 4.7 flagged Latest, 500k context, $2.00 input and $6.00 output per 1M tokens](../../../assets/images/blog/grok-4-8-aa-checkpoint-chart-2.png)

*The Models page on docs.grok.com, 28 December 2026. The sidebar "Latest" badge is still on Grok 4.7 with 500k context and $2.00 / $6.00 per 1M tokens — no Grok 4.8 card, ID or price.*

## If you want to try Grok today

The model that actually answers requests is still Grok 4.7. It is in Poixe's model list (`grok-4.7`, one of 188 IDs returned by `GET https://api.poixe.com/v1/models` on 28 December), and Poixe bills at 8 折 against xAI's list price with a $5 minimum top-up:

| Per 1M tokens | xAI list | Poixe (8 折) |
| --- | --- | --- |
| Input (<200k prompt) | $2.00 | $1.60 |
| Cached input | $0.50 | $0.40 |
| Output | $6.00 | $4.80 |
| Input / cached / output (≥200k prompt) | $4.00 / $1.00 / $12.00 | $3.20 / $0.80 / $9.60 |

Until an API ID exists, there is nothing to benchmark on 4.8 yourself — whatever score you see next will probably arrive the same way this one did, as a screenshot with no model card attached.

## Sources

- Chart post (2026-12-27 05:07 UTC): https://x.com/elonmusk/status/2137052839180681674
- Reply to Tim Sweeney on Neon and the 3.6T model: https://x.com/elonmusk/status/2137043760143814680
- Comment on the 500B build: https://x.com/elonmusk/status/2137056991436538192
- Chip-design claim (2026-12-27 18:24 UTC): https://x.com/elonmusk/status/2137253348294434837
- Artificial Analysis public models page (checked 2026-12-28): https://artificialanalysis.ai/models
- xAI models documentation: https://docs.grok.com/developers/models
- testingcatalog on release speculation: https://x.com/testingcatalog/status/2137318526696460621
- Poixe model list and price: `GET https://api.poixe.com/v1/models`, `https://backend.poixe.com/api/tool/price_v2`
