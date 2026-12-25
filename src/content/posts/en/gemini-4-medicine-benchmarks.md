---
title: "Capabilities of Gemini 4 in Medicine: Neon tops 10 of 12 clinical benchmarks at $0.92 a task, 2.6× cheaper than Claude Opus 5.5 (December 2026)"
pubDatetime: 2026-12-25T02:20:00Z
modDatetime: 2026-12-25T02:20:00Z
description: "Google DeepMind's new preprint (arXiv:2612.38225, submitted 23 Dec 2026) runs four Gemini 4 models against Claude Opus 5.5 and GPT-6 Astra on 12 medical benchmark suites and 11,359 tasks. Neon leads at 67.0% for $0.92 per task vs Opus 5.5's 64.1% for $2.40; Helium matches Opus at $0.39. Also: the six partner case studies, the 23/30 planted prescription errors, and the caveats the abstract leaves out."
tags: [gemini, google-deepmind, benchmarks, medical-ai]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-medicine-benchmarks-cover.png"
---

![Figure 1 from the paper: 12-benchmark peak-effort scores and the cost-accuracy frontier](../../../assets/images/blog/gemini-4-medicine-benchmarks-cover.png)

*Figure 1 of the preprint: peak-effort scores for six models on 12 clinical benchmarks, and mean API cost per task on a log scale. Source: Google DeepMind, arXiv:2612.38225 (CC BY-NC-ND 4.0).*

Google DeepMind put out a 90-plus-author preprint on 23 December titled *Capabilities of Gemini 4 in Medicine* (arXiv:2612.38225v1), and the headline is cost, not accuracy: the Gemini 4 family won 10 of 12 clinical benchmarks at peak reasoning effort, and the top model did it at roughly 2.6× less API spend per task than Claude Opus 5.5.

## What was actually tested

The suite is bigger than a question-answering leaderboard: 12 benchmark suites covering 11,359 tasks, across live clinical software, long scanned charts, medical imaging, audio-visual telehealth visits, emergency cases and multi-turn patient actors. Six families were evaluated at three reasoning-effort levels without task-specific fine-tuning — 18 configurations in total:

| Peak-effort model | 12-benchmark average | Mean API cost / task |
|---|---|---|
| Gemini 4 Neon (xhigh) | **67.0%** | $0.92 |
| Gemini 4 Helium (high, provisional pricing) | 65.1% | $0.39 |
| Gemini 4 Carbon (max) | 64.2% | $0.98 |
| Gemini 4 Hydrogen (high) | 61.5% | $0.25 |
| Claude Opus 5.5 (max) | 64.1% | $2.40 |
| GPT-6 Astra (max) | 60.6% | $1.09 |

Gemini 4 took 10 of the 12 suites at peak effort: Neon led seven, Carbon two, Helium one. GPT-6 Astra kept narrow wins on HealthBench Professional (64.8% vs 63.5%) and AMIE Multimodal (94.7% vs 94.2% for Carbon).

## The cost curve is the real finding

The paper's cost-accuracy frontier has eight points and all of them belong to Gemini 4 — Hydrogen, Helium and Neon together dominate every Carbon, Opus 5.5 and Astra configuration. Three numbers do the work:

- **Neon** reaches the highest average (67.0%) at $0.92 per task, 2.6× cheaper than Opus 5.5 at $2.40.
- **Helium** matches Opus 5.5's accuracy at $0.39, a 6.1× cost gap — but on provisional pricing, which the paper flags.
- **Low-effort Neon** matches peak-effort GPT-6 Astra at 6.3-fold lower cost.

One adjustment softens the headline: the cost model paired a standardised Gemini 4 cache share with provider-logged external caching. When the authors equalised agentic prefix-cache rates at 96%, or at Opus 5.5's observed 85.7%, Neon's advantage dropped from 2.6× to roughly 1.9× (53–54% of Opus 5.5's cost) and Helium's to about 4.3×. The frontier itself did not move.

## Six partner case studies, and the failures they surfaced

The second half of the report is six partner deployments, audited after the run:

- **Stanford**: a proteome-wide Mendelian randomisation audit repaired 20,614 underflowed p-values, a 310-protein subset omission and a 6,570-variant allele-join mismatch, then reproduced 29 benchmark estimates (R² = 0.994).
- **Gamow Labs / NICUnet / Northwell**: in an unsolved neonatal whole-genome case, the model refuted a called 1.72 Mb 17q12 deletion (depth ratio 1.094 vs 0.50 expected) and isolated a novel LHX1 frameshift judged likely diagnostic; an audit also caught narrative number and date slips.
- **Broad Institute**: a prospective three-drug melanoma screen cut a 72-hour ATP signal to 43.26% of control — but overpredicted the effect size (forecast 22.6%).
- **Abridge**: chart review found a documented anticoagulation discrepancy and a contradiction inside one note, while omitting the resume step of a lithium hold-and-resume plan.
- **Practo**: on outpatient care planning the model flagged **23 of 30** planted prescription errors, against 15 of 30 for Gemini 3.1 Pro, using 63% fewer tokens.
- **Johns Hopkins**: personalised cardiovascular coaching messages passed clinician review for being actionable, safe and guideline-aligned.

## What the numbers don't say

![The arXiv listing page for 2612.38225, submitted 23 December 2026](../../../assets/images/blog/gemini-4-medicine-benchmarks-2.png)

*The arXiv listing for 2612.38225v1, submitted 23 December 2026.*

Read the fine print before quoting the frontier as a buying decision.

- **Not statistically settled against Opus 5.5.** Neon won 11 of 12 benchmarks over Opus 5.5, yet the overall margin is not significant (p = 0.10) because one large loss on AMIE Multimodal offsets the gains. On the seven independent external suites, Neon won all of them (p = 0.016).
- **Different graders.** Helium arrived later and was graded with updated December graders on four suites; on Hydrogen those graders scored 0.43–0.93 points stricter. The paper calls comparisons favouring Helium conservative.
- **Effort doesn't scale the same way.** Carbon kept using tools at low effort with little accuracy loss; the other Gemini 4 models and Opus 5.5 stopped exploring early and lost agentic accuracy as cost fell.
- **Strict completion is still low.** DAYJOB: Healthcare pass@1 tops out at 23.3% (Neon). High sub-check accuracy does not mean the job finished.
- **Not ready for patients.** The authors' own disclaimer: these are research models, not consumer Gemini products, and the results "do not prove readiness for direct patient care."
- **Unpublished.** Preprint, not peer reviewed. Three of the six case studies ran on the now-deprecated Gemini 4 Argon variant, and MedGemma supplies 74.7% of all tasks, which is why the headline metric is an unweighted 12-benchmark average.

## What these models cost on Poixe

Poixe lists all four Gemini 4 variants plus the two external baselines, billed at official list price ×0.8 (snapshot 25 December 2026, `GET https://api.poixe.com/v1/models`):

| Model ID on Poixe | List (in / cache / out per 1M) | After 0.8× |
|---|---|---|
| `gemini-4-neon` | $3 / $0.15 / $15 | $2.40 / $0.12 / $12.00 |
| `gemini-4-carbon` | $4 / $0.20 / $20 | $3.20 / $0.16 / $16.00 |
| `gemini-4-hydrogen` | $1.5 / $0.075 / $7.5 | $1.20 / $0.06 / $6.00 |
| `gemini-helium` | $1.5 / $0.075 / $7.5 | $1.20 / $0.06 / $6.00 |
| `claude-opus-5-5` | $4 / $0.20 / $20 | $3.20 / $0.16 / $16.00 |
| `gpt-6-astra` | $10 / $1 / $50 | $8.00 / $0.80 / $40.00 |

Apply the same 0.8× to the paper's per-task estimates and the ordering barely changes: Neon about $0.74, Helium $0.31, Opus 5.5 $1.92, Astra $0.87 per task. That is arithmetic on the paper's token mix, not a new measurement — cache hit rates and retries will move it. The base URL is `https://api.poixe.com/v1` for OpenAI-compatible calls, or `https://api.poixe.com` for Anthropic Messages.

## Sources

- [Capabilities of Gemini 4 in Medicine (arXiv:2612.38225v1)](https://arxiv.org/abs/2612.38225) — submitted 23 Dec 2026; Table 2, Table B.1/B.2, Figure 1 and Sections 3–4 used above
- [PDF full text](https://arxiv.org/pdf/2612.38225v1) — Figure 1 image rendered from page 3
- [Poixe Docs — model pricing](https://docs.poixe.com/en/docs/models-pricing/pricing) and price API `gemini/default/*`, consulted 2026-12-25 (list price ×0.8)
- Live check 2026-12-25: `GET https://api.poixe.com/v1/models` confirms `gemini-4-neon`, `gemini-4-carbon`, `gemini-4-hydrogen`, `gemini-helium`, `claude-opus-5-5`, `gpt-6-astra`
- Related: [Gemini 4 Neon API pricing](https://poixeai.github.io/blog/posts/en/gemini-4-neon-api-pricing/) · [Claude Opus 5.5 API pricing](https://poixeai.github.io/blog/posts/en/claude-opus-5-6-api-pricing/)
