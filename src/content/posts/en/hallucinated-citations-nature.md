---
title: "Nature: 128,193 hallucinated citations entered papers in 2025, and peer review let 46% of them through (2026)"
pubDatetime: 2026-12-28T01:15:00Z
modDatetime: 2026-12-28T01:15:00Z
description: "A Nature study of 5.5 million papers from arXiv, bioRxiv, SSRN and PubMed Central puts 128,193 fake references in 2025 papers alone. arXiv rejected submissions ran 1.86% vs 0.30% accepted, 46.3% of bioRxiv fakes survived into journals, and 648 ICLR 2026 submissions were rejected after a post-review audit. All the numbers, the caveats, and how to check a citation in 30 seconds."
tags: [ai-research, hallucination, citations, nature, ai-trends, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/hallucinated-citations-nature-cover.png"
---

![UC Berkeley Haas news, December 23, 2026: "Fake citations are spreading through academic research, and peer review misses nearly half of them"](../../../assets/images/blog/hallucinated-citations-nature-cover.png)

*business-school summary of the study, captured 2026-12-28: 100,000+ fake citations in four databases in 2025, most passing arXiv's screen, nearly half surviving peer review.*

If you have ever pasted an AI-written reference list into a paper, this is the study to read before the next submission. On **December 23, 2026**, *Nature* published "Large language model use distorts the scientific record with hallucinated citations" (Zhao, Wang, Stuart, de Vaan, Ginsparg and Yin — Cornell, UCLA and UC Berkeley). The scope: **5.5 million papers** across arXiv, bioRxiv, SSRN and a random 10% sample of PubMed Central, with every cited title looked up in Semantic Scholar, OpenAlex and Google Scholar and the "unmatched" excess counted after ChatGPT's late-2022 release.

## The numbers worth remembering

| What the study measured | Figure |
|---|---|
| Hallucinated citations in 2025 (four databases) | **128,193** — the peer-review file revised the paper's "more than 100,000" projection down by 13% |
| Excess share of fake references, H2 2025 | SSRN **1.71%**, arXiv **0.39%**, PubMed Central **0.30%**, bioRxiv **0.16%** |
| Papers with at least one hallucinated reference | up **2–12 percentage points** by late 2025, depending on database |
| arXiv, 2025 submissions | **1.86%** of references in rejected submissions vs **0.30%** in accepted ones (6.2x) |
| bioRxiv fakes surviving into journals | **46.3%** (95% CI 38.0–54.7) |
| ICLR 2026 | **648** submissions rejected after a post-review hallucination audit; their average review score was **3.99** vs **4.52** for the other 13,811 |

Two of these matter more than the headline. The 46.3% persistence rate is the peer-review failure quantified: nearly half of the fabricated references in a bioRxiv sample were still there in the published journal version. And the arXiv split is the screening gap — rejected submissions carry six times the rate of accepted ones, which means moderation is doing real work but is not the same thing as reference checking.

![Nature Fig. 3, panel a: hallucinated citations through 2025, rejected vs accepted, with an inset showing ~1.9% versus ~0.3% hallucination rate](../../../assets/images/blog/hallucinated-citations-nature-2.png)

*Nature Fig. 3 (a): hallucinated citations by month in 2025, split into rejected (grey) and accepted (green). The inset is the same gap from the arXiv screen — about 1.9% vs 0.3%.*

## Who writes them, who pays for them

The paper's second finding is about credit, not volume. References to non-existent articles are **diffusely spread across many papers** rather than concentrated in a few bad ones, but the rate rises with fields that adopted AI fast, with manuscripts that carry **linguistic signatures of AI-assisted writing**, in smaller teams, and among authors with fewer past publications. Across 148 arXiv subfields, hallucination rate correlates with estimated LLM use at r = 0.453.

Names in fabricated references are **less likely to map to a real author profile** — and when they do map, they disproportionately credit **established, highly cited, masculine-named scholars**: authors appearing in hallucinated references were 14.1 percentage points (12.4 for citation counts) less likely to be a low-publication author than controls. In other words, the error doesn't punish the people who caused it; it adds phantom credit to the people who already had the most, borrowing the authority that citations are supposed to represent. Some fake titles have already shown up as Google Scholar entries and been cited by later papers.

## What the study does not say

- **"Unmatched" is an inference, not a conviction.** The method measures excess unmatched titles over a pre-LLM baseline. It cannot tell a hallucinated citation from a typo'd one, and the authors are explicit that their count is conservative.
- **No intent.** The analysis cannot distinguish a model inventing a reference from an author mis-copying one.
- **Platform rankings are off-limits.** The authors warn against ranking arXiv, bioRxiv, PMC and SSRN by these rates: the corpora differ in subject mix, screening and the quality of reference metadata.
- **The AI-assisted-writing signal is correlation.** AI-signature papers have higher hallucinated-reference rates, but the paper does not show every AI-assisted paper is sloppy.

Separately from hallucinations, the study checked 100 arXiv preprints from each group: in 2025 Q3, papers with unmatched references had substantive technical mistakes 57.1% of the time, against 35.6% for papers without them. That link did not exist in 2022.

## How to check a citation in 30 seconds

If you use a model to draft anything with references — a paper, a review, a grant, a blog post — the fix is cheap and boring:

1. **Require a DOI.** Prompt for "title, authors, journal, year, DOI" and tell the model to return `N/A` rather than guess. A missing DOI on an otherwise plausible reference is a flag.
2. **Resolve the DOI.** `https://doi.org/<doi>` must resolve, and the Crossref record must match the title and first author. A DOI that resolves to a different paper is the classic failure mode in these studies.
3. **Search the title verbatim** in Semantic Scholar, OpenAlex or Google Scholar — the three databases the study used. Zero hits for a paper that should exist is the second flag.
4. **Batch it.** A cheap model will write the lookup script or triage the list; you only need to eyeball the ones that fail. On Poixe AI, the catalog listed 188 model IDs on 2026-12-28 at the platform's 8.0 折 rate with a $5 minimum top-up — a small model like `gpt-6-luna` is **$0.08 / $0.40** per million tokens in/out at that rate, which makes "extract DOI + author + year for 200 references" a rounding error. Grounded web-search models lower the rate of invented references but do not zero it: the four corpora above are the ones that already had screening, and the errors still got through.

## Why this is a Poixe-relevant problem

If you run document pipelines on an API gateway, the exposure is the same as the study's: the model produces plausible strings, and downstream systems treat them as facts. Whatever model you call — Claude, GPT, Gemini, DeepSeek — the cheap control is a verification step outside the model: resolve identifiers against a source of truth, keep the failing list, and re-run it. The Nature paper's own data and code are public (Zenodo record 24733015), so you can calibrate your own checker on their corpus instead of guessing.

## Sources

- [Nature: Large language model use distorts the scientific record with hallucinated citations (published 2026-12-23)](https://www.nature.com/articles/s41586-026-11457-9) — abstract, figures, extended data
- [UC Berkeley Haas News: Fake citations are spreading through academic research (2026-12-23)](https://newsroom.haas.berkeley.edu/fake-citations-are-spreading-through-academic-research-and-peer-review-misses-nearly-half-of-them/) — 128,193 estimate, database shares, 2–12 pp rise
- [CASRAI: Nature study estimates more than 100,000 hallucinated citations (2026-12-23)](https://casrai.org/news/hallucinated-citations-2025-papers-nature-study-2026) — the peer-review file's revised figure, arXiv rejected/accepted rates, 46.3% persistence
- [The Decoder: AI generated more than 100,000 fake citations in scientific papers last year](https://the-decoder.com/ai-generated-more-than-100000-fake-citations-in-scientific-papers-last-year-and-peer-review-missed-nearly-half/) — coverage and the "can't distinguish intent" caveat
- [Poixe AI model list](https://api.poixe.com/v1/models) and [price table](https://backend.poixe.com/api/tool/price_v2) — 188 IDs, `gpt-6-luna` $0.10 / $0.50 list, queried 2026-12-28; [poixe.com/pricing](https://poixe.com/pricing)
