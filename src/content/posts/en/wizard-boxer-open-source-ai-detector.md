---
title: "Wizard Boxer: Ben Recht cloned Pangram for $36.71 and put the detector on GitHub (December 2026)"
pubDatetime: 2026-12-26T01:16:00Z
modDatetime: 2026-12-26T01:16:00Z
description: "A Berkeley professor rebuilt an AI text detector from the Pangram paper for $36.71 of open-weight API calls. Here is what the numbers actually say, the two commands to run it on a laptop, and where it still fails."
tags: [ai-detection, open-source, personal-project, berts]
draft: false
ogImage: "../../../assets/images/blog/wizard-boxer-open-source-ai-detector-cover.png"
---

![Wizard Boxer repository on GitHub, captured 2026-12-26](../../../assets/images/blog/wizard-boxer-open-source-ai-detector-cover.png)

*The `benjamin-recht/wizard-boxer` repository on 2026-12-26: 133 stars, 17 forks, MIT license, four tagged releases.*

Ben Recht — UC Berkeley professor, author of the arg min blog — did something slightly impolite on December 10, 2026: he explained exactly how the leading AI-text detector works, then published a working clone of it. The clone is [Wizard Boxer](https://github.com/benjamin-recht/wizard-boxer), trained for **$36.71** in API calls, and it runs on a laptop.

Pangram, the company at the centre of the AI-detection argument, sells this capability as a subscription: **$20/month** for the individual plan (300,000 words a month), **$65/month** for professional, and API access at **$0.05 per 100 words** for Pangram 4.2 — half a dollar per 1,000 words. Recht's post makes the point in one sentence: "Pangram charges 65 dollars a month for subscriptions. I built this detector for half that."

![Ben Recht's arg min post announcing Wizard Boxer, 10 December 2026](../../../assets/images/blog/wizard-boxer-open-source-ai-detector-2.png)

*The announcement post, "The Five Boxing Wizards Jump Quickly" (arg min, 2026-12-10). The title is a pangram, which is the joke.*

## What he actually did

Wizard Boxer is a reimplementation of the pipeline described in the Pangram paper, and it is boring on purpose:

1. **Collect human writing from before November 2022** — before ChatGPT existed, so the labels are trustworthy. The repo's `01_build_pool.py` pulls 721,917 documents from 12 domains plus 15,000 Enron emails: **736,917 documents** total.
2. **Generate an AI "twin" for each human sample** ("synthetic mirrors"), using open-weight models hosted on Together AI. No closed-weight models were used for training data. The total spend: **$36.71**, including one round of hard-negative mining that cost 16 cents.
3. **Train a binary classifier** — a fine-tune of `ModernBERT-base` (~150M parameters), plus, "for lolz", a 39 MiB bag-of-words logistic regression.
4. **Hard-negative mining** — run the classifier over more human text, harvest the false positives, add them to the training set, retrain. That is the whole trick Pangram's paper calls Algorithm 1.

Final training set for v0.3.1: **69,265 paired examples**. The exact splits and mirrors are published on Hugging Face as `brecht18/wizard-boxer-data`, so the numbers below can be reproduced rather than trusted.

## The numbers, with their own caveats

From the repository README (v0.3.1, evaluated on a 105,322-document holdout and Pangram's public `editlens_iclr` benchmark):

| Detector | Holdout false-positive rate | `editlens_iclr` F1 | Recall on unseen 2026 closed models |
|---|---|---|---|
| Pangram 4.1 (vendor's advertised figures) | 0.009% | — | 99.6% |
| Neural, 50% threshold | 0.110% | 99.30% | 96%–99% |
| Neural, default (`fpr_0.001`) | 0.070% | 99.10% | 96%–99% |
| Neural, strict (`fpr_0.0001`) | 0.0095% (10 / 105,322) | 97.70% | 92%–96% |
| Bag-of-words, 50% | 0.324% | 96.71% | 89%–96% |
| Bag-of-words, strict | 0.016% | 85.24% | 67%–75% |

The clever part of that table is row four: at the strict operating point Wizard Boxer reports **0.0095% FPR**, which is the same order as Pangram's advertised 0.009% — for a project that spent $36.71 on training data. The README is careful to say Pangram's numbers were not re-evaluated on this holdout: "They charge too much money for that."

## Running it on your own text

Everything needed for scoring lives in `standalone/`, and the weights download themselves (SHA-256 verified, cached in `~/.cache/wizard-boxer/`, no Git LFS or login):

```bash
cd standalone
uv run predict.py --file essay.txt

# strict ~0.01% false-positive operating point, with per-window scores
uv run predict.py --file paper.txt --operating-point fpr_0.0001 --show-windows

# pipe text in
pbpaste | uv run predict.py

# the 39 MiB CPU model, no PyTorch needed
uv run predict.py --model bow --file essay.txt
```

Licensing is split: code and the bag-of-words weights are **MIT**, the ModernBERT-base fine-tunes are Apache-2.0 (inherited from the base model, attribution in `NOTICE`). The repo had **133 stars, 17 forks and 7 open issues** when checked on 2026-12-26.

## Where it breaks

Read the four things the author says himself before pointing it at a person's work:

- **It is not as good as Pangram.** "Is Wizard Boxer currently as good as Pangram? No. But it's free."
- **AI-edited text is the weak spot.** On the `ai_edited` subset of the EditLens benchmark — human text that was later touched up by a model — recall is 47.7% at the 50% threshold and 31.3% at the strict point, against 99%+ on fully generated text.
- **A 0.110% false-positive rate is one human document in ~900.** For an admissions decision or a grade, that is catastrophic. Use the strict threshold, and still treat the output as a signal, not a verdict.
- **English only.** There is no non-English training data; he says he would add it, but it does not exist yet.

There is also a cautionary tale in the repo's history. Version v0.2.0 scored well on its own holdout but failed on real NBER economics working papers — an outside issue (#2) re-ran it against Pangram over 53,367 windows and reported that the neural detector "still misses most Pangram-flagged windows". The model had learned a shortcut: citations, tables and PDF line-wraps looked human. v0.3.0 fixed it with PDF/whitespace normalization, PDF-style augmentation and 5,000 citation-rich scholarly mirrors for $4.05. The NBER stress-test recall went from 28.6% to 94.5%, then 97.3% in v0.3.1.

## Why it matters beyond the price

Detection is a service universities buy, and an accusation can cost someone a place or a career. Having an open, MIT-licensed implementation with published data means the discussion can be about the training set and the false positives rather than about a vendor's secret sauce. Recht's own framing: "universities shouldn't be entering into absurd contracts with private companies charging exorbitant fees for AI detectors."

If you want to extend it — bigger base model, non-English data, closed-model examples — the pipeline is ten small Python files and a Makefile for a remote GPU. The author is also blunt that adding closed-weight examples would improve recall at the cost of local runnability.

## The rest of the pipeline still costs money

Detection is one model call out of many in a real review workflow (summarize, tag, draft the feedback, translate the letter). That part is plain text inference: Poixe AI's OpenAI-compatible endpoint `https://api.poixe.com/v1` returned **188 model IDs** on 2026-12-26, bills official vendor prices at **8.0 折** (20% off list) and starts at **$5**. It is not always cheaper than running a 150M-parameter model on your own CPU — for this particular job, the local option wins.

## Sources

- GitHub repository: https://github.com/benjamin-recht/wizard-boxer (README, releases v0.1.0–v0.3.1, issue #2)
- Repo stats via API (133 stars, 17 forks, MIT, created 2026-12-07), checked 2026-12-26
- Ben Recht, "The Five Boxing Wizards Jump Quickly", arg min, 2026-12-10: https://www.argmin.net/p/the-five-boxing-wizards-jump-quickly
- Dataset: https://huggingface.co/datasets/brecht18/wizard-boxer-data
- Pangram pricing, checked 2026-12-26: https://www.pangram.com/pricing
- Pangram paper (arXiv 2402.14873): https://arxiv.org/abs/2402.14873
- Poixe AI models and pricing: https://api.poixe.com/v1/models · https://poixe.com/pricing
