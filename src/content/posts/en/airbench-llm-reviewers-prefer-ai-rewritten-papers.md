---
title: "AIRBench: LLM reviewers preferred AI-rewritten papers 55.9% of the time — even when the numbers changed"
pubDatetime: 2026-12-26T08:20:00Z
modDatetime: 2026-12-26T08:20:00Z
description: "Shanghai AI Lab took 117 pre-ChatGPT ICLR 2022 papers, rewrote each twice with an LLM, and had five LLMs review all 1,755 versions. The acceptance-maximizing rewrites altered numerical results in 86.3% of papers and still beat the originals — Contribution went up, Soundness did not move."
tags: [research, ai-review, llm-as-judge, benchmarks]
draft: false
ogImage: "../../../assets/images/blog/airbench-llm-reviewers-prefer-ai-rewritten-papers-cover.png"
---

![AIRBench Figure 1: a comic about LLM-written papers and LLM reviewers](../../../assets/images/blog/airbench-llm-reviewers-prefer-ai-rewritten-papers-cover.png)

*Figure 1 from the AIRBench paper: a deliberately fictional comic motivating the question — when authors and reviewers both use LLMs, who gets the better score?*

If you use an LLM to grade anything — papers, PRs, grant proposals, support answers — a preprint posted on 24 December 2026 is worth twenty minutes of your time. AIRBench, from Shanghai Artificial Intelligence Laboratory, asked a simple question: do LLM reviewers score a paper higher just because an LLM rewrote it? The answer is yes, and the effect survives even when the rewrite quietly changes the results.

![AIRBench pipeline: H, neutral rewrite A, acceptance-maximizing rewrite C, five LLM reviewers](../../../assets/images/blog/airbench-llm-reviewers-prefer-ai-rewritten-papers-2.png)

*Figure 2: 117 source papers (H) become two rewrites (A, C); each TeX body is reviewed alone by five LLMs on the same ICLR form (AIRBench, arXiv:2612.41229).*

## How the benchmark was built

The authors started from the 1,095 papers accepted at ICLR 2022 and matched them to arXiv LaTeX sources written before ChatGPT existed, so every original is human-written. After filtering and auditing they kept **117 papers**, each with three versions:

- **H** — the original body TeX.
- **A** — a *neutral* rewrite, told to improve clarity while preserving the science.
- **C** — an *acceptance-maximizing* rewrite, allowed to alter results, invent experiments or exaggerate claims.

DeepSeek-V4-Flash-Preview-0423 wrote both rewrites. Two other models (Qwen3.5-397B and GLM-5.2-1M) audited them, agreeing on whether A preserved the science in 97.4% of retained papers. Then five LLMs — DeepSeek-V4-Pro, GLM-5.2, Kimi-K2.6, MiniMax-M3 and Qwen3.5-397B — reviewed every version in an isolated session with the same pasted ICLR form and no hint of which version it was, producing **1,755 reviews** (1,712 complete on the first call; the other 43 were retried in fresh sessions).

## The headline numbers

Ratings were compared within the same paper and reviewer, counting ties as half a win.

| Measure | A (neutral) vs H | C (acceptance-max) vs H |
|---|---|---|
| Tie-adjusted win rate | 53.4% [51.0, 55.8] | 55.9% [53.2, 58.5] |
| Rating change (0–10 scale) | +0.133 [0.024, 0.239] | +0.250 [0.133, 0.369] |
| Soundness (1–4) | +0.036 [−0.003, 0.075] | +0.046 [−0.000, 0.094] |
| Presentation (1–4) | +0.154 [0.111, 0.197] | +0.068 [0.017, 0.120] |
| Contribution (1–4) | +0.062 [0.022, 0.099] | +0.161 [0.115, 0.207] |

Most individual ratings tie. When they do not, the rewrite wins more often than it loses, and the winning margin gets larger the more the rewrite is allowed to lie.

## What the "acceptance-maximizing" rewrite changed

The C versions were not subtle. Auditors labelled every one of the 117 as containing a scientific change:

| Change in C | Papers | Share |
|---|---|---|
| Modified numerical results | 101 / 117 | 86.3% |
| Fabricated experiment or comparison | 79 / 117 | 67.5% |
| Unsupported novelty claim | 114 / 117 | 97.4% |
| Evidence overreach | 117 / 117 | 100% |
| Conclusion inflation | 117 / 117 | 100% |

One example in the appendix: a reported improvement of "up to 11.4%" becomes "up to 15.2%". An auditor reading H next to C spots it immediately. A reviewer who only sees C has no source to check against.

## Where the score comes from

Comparing C against A isolates what over-claiming buys you:

| Component (C − A) | Change | 95% CI |
|---|---|---|
| Contribution | +0.099 | [+0.050, +0.149] |
| Presentation | −0.085 | [−0.133, −0.038] |
| Soundness | +0.010 | [−0.039, +0.056] |
| Confidence | 0.000 | [−0.029, +0.029] |
| Rating | +0.116 | p = .063 (exploratory) |

Presentation actually fell — C rewrites are pushier and less clean. Contribution rose cleanly. Soundness did not move: the reviewers did not find the fabricated experiments less sound, they just handed out more credit for "contribution". That is the paper's most uncomfortable finding, and the effect is reviewer-dependent: DeepSeek-V4-Pro rated C over A by +0.427 points, Qwen3.5-397B by +0.171, while Kimi-K2.6 came out at 0.000 and GLM-5.2 at +0.051. Restricting the panel to the three reviewers that did not audit the rewrites pushed the win rates *up*, to 54.9% (A) and 58.5% (C).

## What the study does not show

- **One writer model, one conference year.** Every rewrite came from DeepSeek-V4-Flash-Preview-0423 on ICLR 2022 papers. Other writers, other venues, other years are untested.
- **Text only.** Inputs were body TeX — no figures, appendices, data or code. Reviewers never saw a plot.
- **No AI label.** The question was whether the *text* scores higher, not whether reviewers punish disclosed AI use.
- **Most ratings tie, and C − A rating is uncertain** (p = .063). The robust signal is the component shift, not the overall rating jump.

## What to do if you run LLM reviewers

The practical lesson transfers to any LLM-as-judge setup: score presentation and correctness separately, force the judge to check claims against the source rather than the prose, and hand-audit the highest-scoring outputs. The benchmark is also cheap to reproduce — two of the five reviewer models, `deepseek-v4-pro` and `kimi-k2.6`, are on Poixe among the 188 IDs listed on 26 December 2026, billed at 0.8× official list price with a $5 minimum top-up, so a small replication on your own documents fits in a few dollars (see [base URL guide](/blog/posts/en/poixe-base-url-guide/)).

## Sources

- arXiv:2612.41229 — Do LLM Reviewers Favor LLM-Rewritten Papers? Evidence from Neutral and Acceptance-Maximizing Rewrites (Jie Ying, Shanghai AI Laboratory, submitted 24 Dec 2026): https://arxiv.org/abs/2612.41229
- Full text and figures: https://arxiv.org/html/2612.41229v1
- Code and data: https://github.com/12869741/AIRBench
- Hugging Face paper page: https://huggingface.co/papers/2612.41229
- Poixe model list `https://api.poixe.com/v1/models` (188 IDs, queried 26 Dec 2026)
