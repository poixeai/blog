---
title: "AI model releases hit a record 228 in Q4 2026 — three a day, and the median model is down to 2B parameters"
pubDatetime: 2026-12-29T19:10:00Z
modDatetime: 2026-12-29T19:10:00Z
description: "SemiAnalysis counted 228 AI model releases in Q4 2026 through December 15, up from 118 in Q3 and 61 in Q2. The Big Four shipped 31 of them, 88 companies shipped the rest, and the median parameter count fell from 12B in 2025 to 2B. Full quarterly numbers from 2023 to 2026, the vendor breakdown, and what it means for API buyers."
tags: [model-releases, ai-industry, open-weights, llm-api]
draft: false
ogImage: "../../../assets/images/blog/q4-2026-ai-model-releases-cover.jpg"
---

![SemiAnalysis bar chart: AI models released per quarter, 18 in 2023 Q1 rising to 228 in Q4 2026](../../../assets/images/blog/q4-2026-ai-model-releases-cover.jpg)

*SemiAnalysis's own chart, posted with the December 28 thread: AI models released per quarter from 2023 Q1 to 2026 Q4, with Q4 2026 counted through December 15.*

Three new AI models a day. That is what **SemiAnalysis** counted for the fourth quarter of 2026: **228 model releases** as of December 15, against 118 in Q3 and 61 in Q2 — the second consecutive quarter where the pace nearly doubled. For scale, that single quarter already covers 82% of every model released in 2025.

The thread went up on December 28 and got picked up by Yahoo Finance, Stocktwits and a pile of aggregators the next morning, mostly for one line: the four biggest labs only shipped 31 of the 228. Here is the full set of numbers, with the parts the headlines left out.

## The quarterly series, 2023 to 2026

The chart SemiAnalysis posted with the thread has every quarter since 2023, which is more useful than the headline:

| Year | Q1 | Q2 | Q3 | Q4 | Total |
|---|---|---|---|---|---|
| 2023 | 18 | 26 | 27 | 45 | 116 |
| 2024 | 38 | 58 | 59 | 59 | 214 |
| 2025 | 69 | 87 | 53 | 70 | 279 |
| 2026 | 66 | 61 | 118 | 228* | 473* |

\*Q4 2026 counted through December 15 only.

Reading it straight: 2024 and 2025 were flat at roughly 55–70 releases a quarter, 2026 started soft (66, then 61), then Q3 doubled to 118 and Q4 jumped another 1.9x. The 2026 total of 473 through mid-December is 70% above all of 2025, and the year is not over.

## Where the 228 came from

OpenAI, Anthropic, Google and xAI together accounted for **31 of 228** (13.6%). The rest came from **88 companies**, including Cloudflare and Canva — firms whose main product is not a model at all. The group breakdown that circulated with the thread:

| Group | Models in Q4 2026 | Companies |
|---|---|---|
| OpenAI, Anthropic, Google, xAI | 31 | 4 |
| US AI startups and labs | 60 | 25 |
| Labs in Europe, Canada, Asia and elsewhere | 48 | 22 |
| Chinese labs and tech companies | 35 | 17 |
| Companies whose main product is not a model | 34 | 16 |
| Big tech and chip companies | 20 | 4 |

Almost every release outside the top four is either a small open-weight model or a specialist (ASR, TTS, image editing, embeddings, OCR). That matters more than the count: a large share of these are not general-purpose chat models you would switch a coding agent onto.

## Models are getting smaller, not bigger

SemiAnalysis looked at the models that put a size in their name (the `9B`, `4B`, `35B-A3B` crowd) and found the **median fell from 12 billion parameters in 2025 to 2 billion in Q4 2026**.

The same thread makes the capability point with an example from open models: in April 2025, the smallest open model that scored at least 80 on a graduate-level science test was Qwen3 235B at 81.1; by March 2026, Qwen3.5 9B scored 81.7 with roughly 26 times fewer parameters. Both numbers are vendor-published model-card scores, benchmark-dependent, and reported second-hand in the thread — treat the trend as solid and the exact pair as illustrative.

## The flagship race did not slow down

The other half of the story: the four big labs released **26 flagship models in 2026** across the year — roughly one every two weeks:

- Anthropic shipped Claude Fable 5 on June 9
- OpenAI shipped GPT-6 on September 3, then GPT-6.3 on December 11 — 99 days apart
- Google shipped Gemini 4 on September 30
- xAI rounds out the four

So the small-model explosion is not a retreat by the frontier labs. It is both at once: fewer, faster flagships at the top, and a long tail of tiny specialists underneath.

![LiteLLM's new models page for December 2026, listing 228 models added to its price file](../../../assets/images/blog/q4-2026-ai-model-releases-2.png)

*LiteLLM's December 2026 "new models" page, updated 2026-12-29, says 228 models were added to its own price file that month. Coincidentally the same number as SemiAnalysis's Q4 count, but a different measure — one month of price-file entries versus a quarter of announced releases.*

## What this means if you pay per token

If you buy API access — through a relay like [Poixe](https://poixe.com/) or anyone else — the practical effect is not "more choices, all good". It is:

1. **Catalogs churn faster than your tests.** The [Poixe `GET /v1/models`](https://docs.poixe.com/) snapshot on December 30, 2026 returned 188 model IDs, about 106 of them free (57%+), and IDs come and go weekly. Anything you pin should be re-checked rather than assumed.
2. **The interesting price points are specialists.** A 2B–9B model that only has to do OCR, transcription or a narrow extraction task undereats a flagship on both cost and latency. Aggregators are where those get reachable without a new account per vendor, and Poixe bills every model at 20% off list (8.0 折) with a $5 minimum top-up.
3. **The flagship tier still sets your ceiling.** Nothing in a 228-model quarter makes GPT-6.3 or Gemini 4 Carbon cheaper. If your workload needs front-end reasoning, it still runs on the top tier — the long tail just removes the "use a 400B model to summarize a receipt" waste.

## The caveat worth knowing

SemiAnalysis does not publish a counting rule in the thread: what counts as a release, whether variants and fine-tunes are included, or whether "Big Four" means the four labs or every model they ship. Media coverage noted the same gap. That is why the LiteLLM coincidence above is worth flagging — two "228s" from two different definitions. Use the direction (a record quarter, a small-model flood, a flat flagship cadence), not the third decimal place.

## Sources

- [SemiAnalysis thread on X, December 28, 2026](https://x.com/SemiAnalysis_/status/2137337925952024709) (parts 1 and 3 read directly; part 2 text via [Threads mirror](https://www.threads.com/@semianalysis))
- [i10x News: AI model releases hit a record in Q4 2026](https://i10x.ai/news/analysis-ai-model-releases-q4-2026-specialized-models) (group breakdown, 26 flagship count)
- [Yahoo Finance / Stocktwits: three new AI models were reportedly released every day in Q4](https://finance.yahoo.com/technology/ai/articles/three-ai-models-were-reportedly-070520663.html)
- [LiteLLM Models: New AI models in December 2026](https://models.litellm.ai/new-models/2026-12) (updated 2026-12-29, 228 entries)
- [Poixe AI pricing](https://poixe.com/pricing) and [`api.poixe.com/v1/models`](https://docs.poixe.com/) snapshot, 2026-12-30
