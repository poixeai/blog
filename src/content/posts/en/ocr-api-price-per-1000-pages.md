---
title: "OCR API price in 2026: $1.50 vs $4 per 1,000 pages — Document AI, Textract, Mistral OCR and self-hosting compared"
pubDatetime: 2026-12-29T06:25:00Z
modDatetime: 2026-12-29T06:25:00Z
description: "Document OCR list prices as of December 29, 2026: Google Document AI $1.50 per 1,000 pages, AWS Textract $1.50 for plain text but $15 with tables, Mistral OCR 4.1 a flat $4, and a 0.8B open model that breaks even at a $58.90 GPU-hour. Plus what changes when you pay per token."
tags: [ocr, api-pricing, mistral, google-cloud, aws]
draft: false
ogImage: "../../../assets/images/blog/ocr-api-price-per-1000-pages-cover.png"
---

![Mistral's docs pricing page showing OCR 4.1 at $4 and OCR 3 at $2 per 1,000 pages](../../../assets/images/blog/ocr-api-price-per-1000-pages-cover.png)

*Mistral's pricing page, captured 2026-12-29: OCR is billed per 1,000 pages, not per token.*

OCR is one of the last places where AI APIs are still priced by the page instead of by the token, which makes comparison unusually honest — and unusually easy to get wrong, because the cheapest headline rate is often the one that can't read a table. Here is every serious hosted option at its list price on **December 29, 2026**, plus the break-even math for running an open model yourself.

## Per-page list prices

| Route | Plain text | Tables / forms | Free tier | Unit |
|---|---|---|---|---|
| Google Document AI — Enterprise Document OCR | $1.50 / 1,000 (1,000–5M pages), $0.60 above 5M | "OCR add ons" $6.00 / 1,000 | first 1,000 pages free | per 1,000 pages |
| AWS Textract — DetectDocumentText | $1.50 / 1,000 (first 1M pages), $0.60 after | AnalyzeDocument with tables: **$15 / 1,000** (first 1M), $10 after | not stated on the pricing page | per page |
| Mistral OCR 4.1 | **$4 / 1,000 pages** (flat) | included; $5 / 1,000 annotated pages | none | per 1,000 pages |
| Mistral OCR 3 | $2 / 1,000 pages | included | none | per 1,000 pages |
| Self-host DT-OCR-1.0 (0.8B, Apache-2.0) | your GPU bill | same model | n/a | GPU-hours |
| Poixe vision models (token-priced) | ~$0.62 / 1,000 pages (estimate) | untested | — | per token |

Two footnotes on the table: Google's numbers are the standard on-demand rates (the page also lists $1.35 and $1.20 per 1,000 under 1- and 3-year Flexible Savings Plans), and AWS's figures are the US West (Oregon) rates quoted in its own pricing examples. Mistral prices in USD with EUR equivalents in brackets.

## What a million pages actually costs

| Route, 1,000,000 pages | Bill |
|---|---|
| Mistral OCR 4.1 | $4,000 |
| Mistral OCR 3 | $2,000 |
| AWS Textract, DetectDocumentText | $1,500 |
| AWS Textract, AnalyzeDocument with tables | $15,000 |
| Google Document AI, Enterprise Document OCR | $1,498.50 (first 1,000 free) |
| Self-hosted DT-OCR-1.0, one A800 @ 4.09 pages/s | 68 GPU-hours |

That last row is the whole argument for self-hosting: a million pages is **68 GPU-hours** at the throughput Ant reports for DT-OCR-1.0 (concurrency 160, single A800), or 41 hours at its 6.77 pages/sec HPS figure.

## The table trap

If your documents are invoices, bank statements or scientific papers, the "text" column is the wrong column. On Textract, reading a table costs **10x** what plain text does — $15 vs $1.50 per 1,000 pages — and that is the single biggest price difference in this comparison. Google's separate line item is milder but real: $6.00 per 1,000 for OCR add-ons, which its own footnote restricts to the Enterprise Document OCR processor (v2). Mistral and the open model do tables inside the same per-page (or per-GPU-hour) price.

Mistral's OCR 4.1 model page lists the extras you would normally expect to pay more for as standard features: paragraph-level bounding boxes, structural block labels, block-level confidence scores and batching. Whether its table reconstruction is as good as a specialist pipeline is a separate question — and one where the open benchmark scores (see our DT-OCR-1.0 write-up) suggest the top is crowded.

![Google Cloud Document AI pricing page showing the Enterprise Document OCR row](../../../assets/images/blog/ocr-api-price-per-1000-pages-2.png)

*Google Document AI's pricing page, captured 2026-12-29: the first 1,000 units are free, $1.50 per 1,000 up to 5M, $0.60 above.*

## Self-hosting: the break-even GPU price

Take DT-OCR-1.0's reported throughput — a 0.8B Apache-2.0 model, about 1.7 GiB of BF16 weights, 16 GB+ GPU — and invert the hosted prices:

| Hosted baseline | Break-even GPU cost per hour (4.09 pages/s) | With HPS (6.77 pages/s) |
|---|---|---|
| Mistral OCR 4.1 ($4 / 1,000) | **$58.90** | $97.49 |
| Mistral OCR 3 ($2 / 1,000) | $29.45 | $48.74 |
| Google Document AI ($1.50 / 1,000) | $22.09 | $36.56 |

In other words: if a rented A800-hour or an owned 16 GB card amortised plus electricity comes in below those numbers — and for a small card it usually does — self-hosting wins on unit cost. What you pay instead is everything around the model: queueing, retries (vLLM 0.17.0's async tokenizer occasionally throws HTTP 400 "Already borrowed" under burst), layout detection with PP-DocLayoutV4, and evaluation on your own documents. Do not take throughput claims measured at concurrency 160 as your single-stream speed.

## If you'd rather pay per token

Token-priced vision models are the third option, and it is where a gateway like Poixe fits: `/v1/models` lists 188 models (2026-12-29) and **no dedicated OCR model**, so you would be calling a general vision model. On the current price sheet, with the platform's 20% discount already applied:

| Model (Poixe ID) | List in / out per M tokens | Discounted | Rough cost per 1,000 pages* |
|---|---|---|---|
| `doubao-1.5-vision-lite-250315` | $0.20 / $0.60 | $0.16 / $0.48 | ~$0.62 |
| `doubao-1-5-vision-pro-32k-250115` | $0.40 / $1.20 | $0.32 / $0.96 | ~$1.25 |
| `grok-2-vision-1212` | $2.00 / $10.00 | $1.60 / $8.00 | ~$8.80 |

\*Estimated at 1,500 input image tokens plus 800 output tokens per page — an assumption, not a vendor figure. Minimum top-up on Poixe is $5 and the API base is `https://api.poixe.com/v1` (Anthropic-style clients point at `https://api.poixe.com` without `/v1`).

The catch is quality, not price: general vision models score around 94–95 on OmniDocBench where dedicated OCR models sit at 97+, and the gap shows up on formulas, dense tables and multi-column scans. Fine for sticky-note extraction, risky for accounting.

## Which one to pick

- **Under 1,000 pages a month:** Google Document AI's free tier covers it; no reason to pay.
- **Mostly plain text, at scale:** Textract or Document AI at $1.50 per 1,000 is the floor among hosted APIs.
- **Tables, forms, formulas, flat pricing:** Mistral OCR 4.1 at $4 per 1,000 pages — or OCR 3 at $2 if your documents are simple.
- **Millions of pages and a GPU:** self-host DT-OCR-1.0; 68 GPU-hours per million pages is hard to argue with.
- **Documents already flowing through an LLM pipeline:** a vision model through a gateway, but test tables against a real benchmark before you commit.

## Sources

- Mistral pricing: https://docs.mistral.ai/inference/pricing and https://docs.mistral.ai/models/ocr-4-1 (retrieved 2026-12-29)
- Google Cloud Document AI pricing: https://cloud.google.com/document-ai/pricing (retrieved 2026-12-29)
- AWS Textract pricing examples: https://aws.amazon.com/textract/pricing/ (retrieved 2026-12-29)
- DT-OCR-1.0 throughput and license: https://huggingface.co/inclusionAI/DT-OCR-1.0 (2026-12-29)
- Poixe prices: `https://backend.poixe.com/api/tool/price_v2` and model list `https://api.poixe.com/v1/models` (188 IDs, 2026-12-29)
