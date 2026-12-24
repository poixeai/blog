---
title: "Pangram 4.2: GPT-6.3 Astra detection rises to 97.8%, AI legal opinions still slip through at 23% (December 2026)"
pubDatetime: 2026-12-25T04:15:00Z
modDatetime: 2026-12-25T04:15:00Z
description: "Pangram 4.2 (December 23, 2026) is a retraining, not a new architecture, and the numbers are all vendor-reported: false negatives on GPT-6.3 Astra fall from 7.1% to 2.2%, detection across 12 frontier models averages 98.23%, human-benchmark false positives are 0% — and held-out AI legal opinions still carry a 23% miss rate. Full tables, the scope limits, and the criticism the model card doesn't answer."
tags: [ai-detection, benchmarks, model-card, ai-models]
draft: false
ogImage: "../../../assets/images/blog/pangram-4-2-ai-text-detection-cover.png"
---

![Pangram 4.2 model card, December 23, 2026: the changelog with the 7.1% to 2.2% and 48% to 0.3% numbers](../../../assets/images/blog/pangram-4-2-ai-text-detection-cover.png)

*Screenshot: pangram.com/research/model-card/pangram-4-2, captured 2026-12-25.*

Pangram Labs shipped Pangram 4.2 on December 23, 2026 — a text model card with a date badge, five named authors and a changelog of three bullets. It is worth reading closely, because the headline numbers are simultaneously impressive and much narrower than the headlines they produce: the architecture is unchanged, the evaluation is the company's own, and the one domain where the detector really struggles is written into the card at 23%.

## What actually changed

Same architecture, same prediction output, same decoding — "a retraining of our previous models". The update over 4.1 is bug fixes plus "a large augment to our synthetic training data set with generations from the latest frontier AI models". The three claimed improvements:

- **Frontier models:** on the "most challenging AI benchmark", false negative rate for GPT-6.3 Astra falls from 7.1% (4.1) to 2.2% (4.2).
- **Hard writing types:** on a set of long-form AI-generated creative writing, false negatives fall from 48% to 0.3%, while pooled false positives across 11 human writing domains also fall from 0.014% to 0.009%.
- **Preprocessing:** a bug where rare unicode characters perturbed the AI score and occasionally flipped segment labels in mixed text.

## Headline accuracy, and how the numbers are defined

![Pangram 4.2 evaluations: the methodology paragraph and the Headline Accuracy table](../../../assets/images/blog/pangram-4-2-ai-text-detection-2.png)

*Screenshot: pangram.com/research/model-card/pangram-4-2, evaluations section, captured 2026-12-25.*

A false positive here is "a fully human-written text that the Pangram model predicts as anything other than 100% human" — a strict definition, so any partial AI score counts as a false alarm. A false negative is the mirror image. With that in mind:

| Category | Benchmark | N | Pangram 4.2 |
|---|---|---|---|
| FPR | FineWeb English | 1,000,000 | 0.0107% |
| FPR | FineWeb2 Multilingual (104 languages) | 996,273 | 0.007% |
| FNR | 12 frontier models | 126,846 | 1.77% |

That 1.77% FNR is an average, and the per-model table is where the useful detail lives. Detection rate per model (out of 126,846 synthetic documents, extra-high reasoning, prompts sampled from LMSYS-Chat-1M):

| Company | Model | n | Detection rate |
|---|---|---|---|
| Anthropic | Claude Opus 5.6 | 11,598 | 99.2% |
| Anthropic | Claude Fable 5.2 | 11,497 | 99.1% |
| Moonshot AI | Kimi K3.1 Pro | 10,627 | 98.9% |
| DeepSeek | DeepSeek V4.1 Flash | 9,897 | 98.8% |
| Mistral AI | Mistral Large 4 | 10,217 | 98.8% |
| Google | Gemini 4 Hydrogen | 11,098 | 98.3% |
| Google | Gemini 4 Neon | 10,888 | 97.9% |
| OpenAI | GPT-6.3 Astra | 10,624 | 97.8% |
| OpenAI | GPT-6.2 Sol | 10,328 | 97.7% |
| OpenAI | GPT-6.2 Astra | 10,069 | 97.5% |
| OpenAI | GPT-6.1 Terra | 9,134 | 97.4% |
| Google | Gemini 4 Carbon | 10,869 | 97.1% |

On human benchmarks the reported false positive rate is flat zero: 5,795 pre-2022 ESL essays (SAMuLCAT), 5,593 ICNALE WE essays, 2,850 CELL, 829 MICUSP, 91 TOEFL essays, and 7,968 human control documents in the UChicago set.

## The 23% everyone skips

Under "Domain Recall", three rows: Creative Writing Benchmark (late-2026 frontier) 8,395 documents, 0.3% FNR; Essays & Fiction Frontier Suite 6,000 documents, 0.2%; **Held-Out AI Legal Opinions 2,395 documents, 23% FNR**. A second miss: on the stealthgpt split of the Jabarian & Imas set, 2.7% of AI text gets through.

So the honest summary of Pangram 4.2 is "very good on prose, average on dense domain text", and the company says so in its own table. A detector score on a contract, a memo or a medical summary is a much weaker signal than on a blog post.

## What it will not score

The card is explicit about out-of-scope inputs: code, markup or Markdown; AI or machine translations; AI transcriptions; document front matter and back matter (TOCs, title pages, indexes, reference lists); figure text such as axis labels or tabular data; normalized text without terminal punctuation; mathematical notation; highly formatted text like poetry or recipes. It wants 50+ words of prose and recommends raw text or .docx over PDF, because PDF parsing introduces artifacts. "FP/FN results should always be double checked."

## The output is a document map, not a verdict

Pangram 4.2 returns a non-overlapping sequence of variable-length segments, each labeled Human, AI-Assisted or AI-Generated at token level, with `ai_assistance_score` = P(AI-Generated) + 0.5 × P(AI-Assisted), calibrated confidence, `start_index`/`end_index` offsets, and a `humanizer_score` with an `is_humanized` boolean for segments flagged as machine-rewritten. At document level: `fraction_human`/`fraction_ai_assisted`/`fraction_ai`, plus a short classification — Human at ≥90% human characters, AI at ≥80% AI-generated characters, Mixed otherwise.

## The counter-argument the card doesn't include

SiliconANGLE's write-up of the release adds context the model card avoids: a 2025 paper in the ACL Anthology found an earlier Pangram model matching expert humans at detection but hitting around 2% false positives — roughly one in 50 — against a company claim at the time of one in 10,000. The Journal's James Taranto called the tool a "defamation machine" after three of his writers were flagged (two later said they had used AI for revision). The University of Waterloo dropped Turnitin in September; MIT's position is that detectors don't work and institutions should adapt policy instead. Pangram's own ethics section concedes "our model has a non-zero error rate and its errors may result in such harms".

Context for scale, from the same article: the NBER reports AI-generated writing was absent from STEM PhD writing before 2023 and now touches almost 29% of US STEM dissertations filed. Expect the accusation problem to grow faster than the false positive rate falls.

## If you want to run the experiment yourself

Nine of the twelve models in Pangram's benchmark are on Poixe AI, billed at 0.8x list, which makes rebuilding a small test corpus affordable (per million tokens):

| Model ID | 8折 input | 8折 output |
|---|---|---|
| gpt-6.1-terra | $0.80 | $4.00 |
| gpt-6.2-sol | $1.60 | $8.00 |
| gpt-6.2-astra | $6.40 | $32.00 |
| gpt-6.3-astra | $6.40 | $32.00 |
| gemini-4-hydrogen | $1.20 | $6.00 |
| gemini-4-neon | $2.40 | $12.00 |
| gemini-4-carbon | $3.20 | $16.00 |
| claude-opus-5-6 | $3.20 | $16.00 |
| claude-fable-5-2 | $6.40 | $32.00 |

Not on Poixe: Mistral Large 4, Kimi K3.1 Pro and DeepSeek V4.1 Flash — the closest IDs there are `kimi-k3` and `deepseek-v4-flash`, which are different versions. `GET https://api.poixe.com/v1/models` returned 188 IDs on 2026-12-25; `GET https://api.poixe.com/v1/chat/completions` with `model: "gpt-6.3-astra"` is all it takes to generate a paragraph for a detector to score.

## Sources

- Pangram 4.2 model card (changelog, headline accuracy, per-model detection table, domain recall, scope, outputs, ethics): https://www.pangram.com/research/model-card/pangram-4-2 (2026-12-25)
- SiliconANGLE, "AI-generated text detector Pangram releases improved system to catch newest frontier models", 2026-12-24: https://siliconangle.com/2026/12/24/ai-generated-text-detector-pangram-releases-improved-system (ACL Anthology 2025 paper, Taranto, Waterloo, MIT, NBER figures)
- Poixe AI `GET https://api.poixe.com/v1/models` → 188 IDs, and https://backend.poixe.com/api/tool/price_v2 for list prices; `level_config` 0.8 is the applied discount (2026-12-25)
- Poixe AI docs, pricing: https://docs.poixe.com/cn/docs/models-pricing/pricing.md (2026-12-25)
