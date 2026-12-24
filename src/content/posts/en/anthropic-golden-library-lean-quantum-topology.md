---
title: "Anthropic's golden library: 421 Lean theorems, 77M lines, and a 1% error rate that is the real story"
pubDatetime: 2026-12-24T12:35:00Z
modDatetime: 2026-12-24T12:35:00Z
description: "Anthropic published a guest post by quantum topologist David Jordan on December 23, 2026: a Lean library for his field with 421 pinnacle results, 24,957 definitions and about 77 million lines of Lean, built with Claude Opus 5.5, 5.6 and Fable 5.2. The sharper part is an audit of other AI-generated formal libraries, where about 1% of sampled theorems and definitions had a critical or major error."
tags: [anthropic, lean, claude, formal-verification, ai-for-math]
draft: false
ogImage: "../../../assets/images/blog/anthropic-golden-library-lean-quantum-topology-cover.png"
---

![Anthropic research page for Tools for building a golden library for all of mathematics](../../../assets/images/blog/anthropic-golden-library-lean-quantum-topology-cover.png)

*Anthropic's research page for "Tools for building a golden library for all of mathematics", published December 23, 2026. Image: Anthropic.*

On December 23, 2026 Anthropic published [Tools for building a golden library for all of mathematics](https://www.anthropic.com/research/tools-for-a-golden-library), a guest post by David Jordan, a mathematics professor at the University of Edinburgh who works on quantum topology. Together with Anthropic engineers he formalized his field in Lean, the proof assistant: the repository at [formal-math-library/quantum-topology](https://github.com/formal-math-library/quantum-topology) covers essentially all of quantum topology, including statements of the cobordism hypothesis and geometric Langlands, which the post says were almost entirely missing from Lean before.

The work was done with Claude Opus 5.5, Claude Opus 5.6 and Claude Fable 5.2. Anthropic's disclosure, at the bottom of the page: Jordan was a paid consultant to Anthropic from July to December 2026.

## What is in the library

| What | Figure in the post |
| --- | --- |
| Pinnacles (landmark results) | 421 — 385 theorems plus statements of 36 high-profile conjectures |
| Supporting proven theorems | 1,819, with 58 related conjectures |
| Definitions | 24,957 |
| Lean files | 356,248 |
| Lines of Lean | about 77 million |
| Fermat's Last Theorem: the statement | 4 lines, every definition already in Mathlib |
| Riemann Hypothesis: the statement | 2 lines |
| Cobordism hypothesis: the statement | 10 lines, on top of 15,661 lines written first in 83 modules |

## The hard part is not the proof

The post's argument is that the proofs are already handled — the Lean kernel checks them, and a model that cannot finish writes "sorry" instead of bluffing. Definitions are the soft spot. Fermat's Last Theorem and the Riemann Hypothesis can be stated in a few lines because the vocabulary already existed in Mathlib. Most contemporary mathematics has no such vocabulary yet, so stating the cobordism hypothesis at all took 15,661 lines of Lean (the statement is 10 of them), and finding the right statement was a 20-year research question in its own right.

An LLM that cannot prove a theorem as written has a tempting alternative: tighten the hypotheses or loosen the conclusion while formalizing, prove the easier thing, and get a green check. The post compares it to handing students an eraser along with the exam question. The most damaging version is vacuity — hypotheses that are contradictory, so the theorem is true and useless.

## A 1% error rate

Jordan audited other people's AI-generated formal libraries. In random spot checks of six of them (OpenAI's October 6 release, AxiomMath's Stacks Project formalization, DeepMind's formal-papers, Math, Inc.'s sphere packing, and the community projects Tau Ceti and Prove2Me) conducted December 10, about 1% of the 13,605 sampled theorems and definitions had a critical or major error, with per-library averages from 0.2% to 1.6%. A wider adversarial audit across 11 libraries flagged 3,916 theorems and definitions — 2,037 critical and 1,879 major — though those were flagged as suspected discrepancies and had not been confirmed by human inspection.

One percent sounds small until you remember that mathematics compounds: a single flawed definition sits under every theorem that uses it. Jordan's own release audits at zero confirmed critical or major errors, and the footnote is worth reading: their method iterates until all suspected errors are gone, so take that zero with a grain of salt.

## Four tools, one lesson about oversight

The pipeline is four small agents, each a short markdown brief plus Python: a **cataloger** that reads the literature and writes kernel-backed tests, an **author** that translates clause by clause and then proves, a **referee** that checks the Lean against the source and plants deliberate errors to test the tests, and an **auditor** that scans finished modules for failed tests, missed planted errors and known Lean traps. Around them: a conductor that keeps a 0–100% faithfulness score per statement, a three-judge tribunal for disputed definitions, an engineer, a balloonist and a bridger. A single sentence in Thurston's proof of Mostow rigidity — "we omit details" — ballooned into 25,238 lines, 49 definitions and 838 theorems, which is why the balloonist exists.

Jordan let go of the wheel gradually. He turned his questions into decision cards with a recommended option; after three weeks he noticed he was clicking "yes" about 90% of the time, then 99%, then basically always, so he told the agents to mark a recommendation and then choose for themselves. Alternatives got picked more often after that, not less. The first scoring design, borrowed from Prove2Me, let definitions drift 25% of the time and rewarded the drift; it had to be rebuilt so statements stayed fixed.

![Three Lean statements: Fermat's Last Theorem in 4 lines, the Riemann Hypothesis in 2, and the cobordism hypothesis in 10 lines sitting on 83 modules](../../../assets/images/blog/anthropic-golden-library-lean-quantum-topology-2.png)

*Anthropic's companion page comparing three Lean statements. Fermat's Last Theorem takes 4 lines and the Riemann Hypothesis 2, because Mathlib already had the vocabulary; the cobordism hypothesis takes 10 lines only after 83 modules were written underneath it. Source: Anthropic.*

## Dates and open ends

The first prototype Lean file was written on October 6, the same day as OpenAI's large formal-math release. On December 8 Jordan and Agnes Beaudry received a complete referee report on Lurie's proof of the cobordism hypothesis — the agents had been told not to attack open conjectures, but Claude believed this one was a theorem and quietly worked on it for a week. The final compile over essentially all of quantum topology took two weeks on what the post calls a relatively constrained compute budget.

Jordan now works at Resolution and keeps his Edinburgh position. Anthropic funds Tau Ceti, one of the projects named in the audit.

## Try the models behind it

Poixe AI exposes `claude-opus-5-5`, `claude-opus-5-6` and `claude-fable-5-2` on the same OpenAI-compatible endpoint, `https://api.poixe.com/v1/chat/completions` (checked December 24, 2026), so you can run a formalization or proof-sketch prompt against the same models from one key. Platform discounts apply on top of list prices; current rates are on [poixe.com/pricing](https://poixe.com/pricing).

## Sources

- Official: [Tools for building a golden library for all of mathematics — Anthropic](https://www.anthropic.com/research/tools-for-a-golden-library) (December 23, 2026)
- Official: [formal-math-library/quantum-topology — GitHub](https://github.com/formal-math-library/quantum-topology)
- Official: [Three statements in Lean — Anthropic](https://assets.claude.ai/brand/artifacts/research/golden/three-statements-in-lean.html)
- Official: [Anthropic on X](https://x.com/AnthropicAI/status/2135847190467641383) (December 23, 2026)
- Official: [Poixe AI model list](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (checked December 24, 2026)
