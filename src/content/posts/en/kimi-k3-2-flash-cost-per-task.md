---
title: "Kimi K3.2 Flash cost per task: 277,000 output tokens a job means the 8x cheaper token price only buys about 2.4x (December 2026)"
pubDatetime: 2026-12-22T23:10:00Z
modDatetime: 2026-12-22T23:10:00Z
description: "Kimi K3.2 Flash scores the same 43 points on Artificial Analysis' Intelligence Index v5.1 as Kimi K3.1 Pro, but averages 277,000 output tokens per task — 3.4 times its sibling. At $1.20 per million output tokens that is about $0.33 per task versus $0.81 for K3.1 Pro. Here is the arithmetic, Moonshot's own caveats, and where you can run it on 23 December."
tags: [kimi, moonshot, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/kimi-k3-2-flash-cost-per-task-cover.png"
---

![Artificial Analysis Intelligence Index v5.1 bar chart with Kimi K3.2 Flash highlighted at 43 points](../../../assets/images/blog/kimi-k3-2-flash-cost-per-task-cover.png)

*Artificial Analysis Intelligence Index v5.1, the version Moonshot's launch coverage used: Kimi K3.2 Flash is the blue bar at 43, level with Kimi K3.1 Pro and MiniMax M4 (max), five points above DeepSeek V4.1 Flash 1214 and well below Claude Opus 5.6 at 65. Chart: Artificial Analysis, published via The Decoder on 22 December 2026.*

Kimi K3.2 Flash reads like the bargain of the month: $0.30 per million input tokens, $1.20 per million output, cached input at $0.006, a 1M-token context, and **43 points on the Artificial Analysis Intelligence Index v5.1** — the same score as Kimi K3.1 Pro. Moonshot itself says the API and open weights are still "in the coming weeks".

The number that changes the buying decision is not on the price card. It is the output count: **Artificial Analysis measured an average of 277,000 output tokens per task for K3.2 Flash — 3.4 times what K3.1 Pro burns**, and one of the highest averages of any model on the index. Add that to the price list and the "8x cheaper" story gets a lot smaller.

## The price list, and then the bill

List prices per million tokens, from Moonshot's launch post and the Kimi API pricing page (checked 22 December 2026):

| Per 1M tokens (list) | Kimi K3.2 Flash | Kimi K3.1 Pro |
|---|---|---|
| Input (cache miss) | $0.30 | $2.00 |
| Cached input | $0.006 | $0.20 |
| Output | $1.20 | $10.00 |

Now apply the measured token counts to one average task:

| One average task | Output tokens | Output cost at list | Output cost at 8.0 折 |
|---|---|---|---|
| Kimi K3.2 Flash | 277,000 | $0.33 | $0.27 |
| Kimi K3.1 Pro | ~81,500 (277,000 ÷ 3.4) | $0.81 | $0.65 |

The output price ratio is 8.3x. The token-consumption ratio is 3.4x. Divide one by the other and Flash is about **2.4x cheaper per task than K3.1 Pro** — still a good deal, just not the 8x the sticker suggests. Input is a separate line and usually the smaller one: a 50,000-token prompt at $0.30/M adds $0.015, and if it is a cached prefix the rate is $0.006/M, so half a million cached input tokens cost $0.003.

Two things to hold in mind about that arithmetic. The 8.0 折 column assumes Poixe AI's uniform discount (80% of the vendor's official USD list price) applies to K3.2 Flash if and when it is listed — on 23 December, `GET https://api.poixe.com/v1/models` returned 188 IDs and none of them was `kimi-k3.2-flash`. And 277,000 is an average across the index's task set, not a measurement of your workload.

## Why the token count matters more than the price

In an agent loop, output tokens are the budget, not just the answer. Moonshot positions Flash as the parallel executor: K3.1 Pro plans and checks, several Flash instances explore codebases, make edits or run tests. If each subagent writes 3.4x more than its sibling, the parallelism multiplies the token count too. That is the practical reason to track cost per task rather than cost per token — the same reason a "cheap" model can produce an expensive afternoon.

Moonshot is aware of the noise. Its own list of sharp edges says the model "sometimes" answers a one-sentence request with an essay, tends to overthink at the `Max` reasoning setting, and "may occasionally explore files or directories outside the scope of a task." Its advice: specify the length or format you want in the prompt, use `Low` or `High` effort for everyday work, and put directory limits or sandboxing around anything that can edit files.

## What the benchmarks say, and what they do not

Beyond the 43-point index tie, Artificial Analysis reports:

| Measure | Kimi K3.2 Flash |
|---|---|
| AA Intelligence Index v5.1 | 43 (K3.1 Pro 43, MiniMax M4 max 43, DeepSeek V4.1 Flash 1214 max 38) |
| AA-Briefcase Elo (multi-step office and research tasks) | 1,747 (GPT-6.3 Astra 1,750) |
| GDP.pdf | 49% |
| FrontierCode-AA 2.0 | 30% (+5 points over the previous Flash) |
| FrontierPhysics | 10% (doubled) |
| Avg. output tokens per task | 277,000 (3.4x K3.1 Pro) |

The vendor asked for exactly this reading: Flash tied Pro on the index, and Moonshot still recommends K3.1 Pro for demanding work. A benchmark that cannot separate a Flash model from the flagship, while the flagship burns a third of the tokens, says as much about the benchmark as about the models.

## Where to run it on 23 December

Kimi K3.2 Flash is in the Kimi apps (iOS, Android, HarmonyOS), the Kimi Work desktop app, and Kimi Code via `/model`, with Moonshot warning that the rollout can take up to 12 hours. The API is not open: the pricing page still has no entry for it, and the open weights have not been released.

On Poixe AI, the Kimi line today is `kimi-k3` (list $3/$15, billed at 8.0 折 → $2.40/$12.00), `kimi-k2.7-code`, `kimi-k2.7-code-highspeed`, `kimi-k2.6` and `kimi-k2.5`. If K3.2 Flash arrives at the same 8.0 折, its output rate would be $0.96 per million and a 277,000-token task would cost about **$0.27** on the relay vs $0.33 at list. `kimi-k3.1-pro`, the model Flash ties, is not in Poixe's 188-ID list either.

## FAQ

**Is Kimi K3.2 Flash cheaper than K3.1 Pro for agents?** Yes, but by roughly 2.4x per task on the measured averages, not 8x per token. If you can cut output length (prompt limits, `Low` effort, terse summaries) the gap widens; if you let it run at `Max`, it narrows.

**Is there a cheaper model at 43 points?** Artificial Analysis has MiniMax M4 (max) tied at 43 and DeepSeek V4.1 Flash 1214 five points lower at 38. DeepSeek's Flash is priced at the same $0.30/$1.20 at peak hours and half that off-peak, so off-peak it can undercut Kimi per token even at a slightly lower score.

**When can I call the API?** Moonshot says "in the coming weeks" for both the API and the weights, with no date or licence yet. Do not hardcode a model ID until it appears in the model list you actually use.

## TL;DR

- Kimi K3.2 Flash: $0.30/$1.20 per million tokens, $0.006 cached, 43 on AA Intelligence Index v5.1 — tied with K3.1 Pro.
- The catch: 277,000 output tokens per task on average, 3.4x K3.1 Pro.
- Cost per task: about $0.33 for Flash vs $0.81 for K3.1 Pro (≈$0.27 vs $0.65 at 8.0 折) — 2.4x cheaper, not 8.3x.
- API and weights not out yet; Poixe's 188 model IDs on 23 December do not include `kimi-k3.2-flash`.

## Sources

- [The Decoder: Moonshot's Kimi K3.2 Flash matches Pro in benchmarks but burns through far more tokens](https://the-decoder.com/moonshots-kimi-k3-2-flash-matches-pro-in-benchmarks-but-burns-through-far-more-tokens/) (22 December 2026; cites Artificial Analysis on X for the 43-point score and 277,000-token average)
- [Kimi blog: Meet Kimi K3.2 Flash, our first Flash model for everyday work](https://www.kimi.com/en/blog/kimi-k3-2-flash) (22 December 2026)
- [Kimi API Platform: model inference pricing](https://platform.kimi.ai/docs/pricing/chat) (checked 22 December 2026; no `kimi-k3.2-flash` entry; K3.1 Pro $2/$10)
- [Poixe AI model list](https://api.poixe.com/v1/models) (188 IDs, checked 23 December 2026) and [pricing](https://poixe.com/pricing)
- [Poixe blog: Kimi K3.2 Flash price breakdown and where it runs](https://poixeai.github.io/blog/posts/en/kimi-k3-2-flash-pricing/)
