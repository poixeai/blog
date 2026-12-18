---
title: "Google's EmbeddingGemma for Biomedicine runs offline: a 440M embedding model for X-rays, clinical notes and single-cell data"
pubDatetime: 2026-12-18T09:20:00Z
modDatetime: 2026-12-18T09:20:00Z
description: "Google DeepMind's EmbeddingGemma for Biomedicine (December 2026) puts medical images, clinical text and single-cell profiles in one 768-dimension vector space, at 270M–440M active parameters and under 200 MB on-device. What it does, the benchmarks Google published, how to run it locally, and the limits."
tags: [google, gemma, embedding-models, product-update]
draft: false
ogImage: "../../../assets/images/blog/embeddinggemma-biomedicine-cover.png"
---

![EmbeddingGemma for Biomedicine key art](../../../assets/images/blog/embeddinggemma-biomedicine-cover.png)

*Google's EmbeddingGemma for Biomedicine key art. Image: blog.google, Dec 16, 2026.*

On December 16, 2026, Google DeepMind released EmbeddingGemma for Biomedicine, an open embedding model built for health AI developers. It is not a chat model — it outputs vectors, no text — and that is the point: it maps medical images, clinical notes and single-cell gene expression profiles into one 768-dimension space, small enough to run inside a hospital network, on a workstation, or offline on a phone.

## Why a general embedding model is not enough

Hospital data has two problems at once. It is multimodal — chest X-rays, mammograms, pathology slides, lab reports, clinical notes — and it usually cannot leave the building. General-purpose embedders are trained mostly on web text and everyday photos, so they miss clinical abbreviations and imaging details, while cloud embedding APIs require sending patient records out. Google's pitch is that this model solves both: biomedical-specific retrieval with the weights sitting on your own hardware.

A second detail makes it usable rather than just demo-able: the model reads 8,192 tokens at once, enough for a full radiology report, a multi-resource FHIR patient summary or a four-view screening mammogram in a single pass, with native aspect ratios across resolutions.

## The specs in one table

| Spec | Value |
|---|---|
| Built on | EmbeddingGemma 2, Gemma 4 architecture |
| Active parameters | ~270M text only; ~440M text + images |
| Checkpoint | ~740M unified — also retains EmbeddingGemma 2's 300M audio encoder for tooling compatibility |
| Embedding size | 768 dims, truncatable to 512 or 256 (Matryoshka); index storage up to 3x smaller |
| Context window | 8,192 tokens |
| Weight memory | ~550 MB text only, ~880 MB with images |
| On-device | LiteRT-LM builds starting under 200 MB |
| Inputs | 2D medical images (radiology, mammography, histopathology, ophthalmology, dermatology), clinical text, serialized single-cell RNA profiles |
| Licence | HAI-DEF Terms of Use (gated download on Hugging Face) |

## The benchmark table Google published

Google says the model outperforms baselines on 32 of 33 primary biomedical benchmarks in its model card, beats MedSigLIP — a baseline nearly twice its active image-and-text size — on 26 of 27 imaging and clinical text tasks, and leads all six single-cell linear-probe benchmarks over specialised models such as scFoundation and Geneformer.

![EmbeddingGemma for Biomedicine evaluation table](../../../assets/images/blog/embeddinggemma-biomedicine-2.png)

*The evaluation table from Google's announcement post. Image: blog.google.*

| Task (metric) | EmbeddingGemma Biomedicine | EmbeddingGemma 2 | MedSigLIP |
|---|---|---|---|
| CheXpert, linear probe (AUROC) | 91.0 | 75.1 | 89.7 |
| MIMIC-CXR, image-to-report (Recall@5) | 50.0 | 0.6 | 13.7 |
| VinDr-Mammo, zero-shot (AUROC) | 87.0 | 66.4 | 68.8 |
| SCIN dermatology (AUROC) | 83.6 | 77.0 | 81.2 |
| EyePACS (AUROC) | 86.8 | 75.2 | 85.7 |
| NCT-CRC-HE-100K pathology (bal. acc.) | 96.1 | 86.8 | 93.7 |
| PubMed QA retrieval (Recall@1) | 88.0 | 79.3 | — |
| Longitudinal FHIR EHRQA (Recall@5) | 98.5 | 87.6 | — |
| CZ CELLxGENE single-cell (AUPR) | 89.8 | 46.5 | — |
| Tahoe-100M drug perturbation (AUPR) | 30.3 | 1.6 | — |

These are Google's own numbers on benchmarks it chose, and two rows (PubMed QA, Longitudinal FHIR EHRQA) are marked as internal benchmarks where baselines were evaluated in-house. Treat them as vendor data, not an independent ranking.

## Pairing it with MedGemma 2 for local RAG

The more practical claim is retrieval-augmented generation on-premise. Google says retrieving with EmbeddingGemma for Biomedicine improved MedGemma 2 26B A4B on all 10 clinical and multimodal RAG benchmarks in the model card compared with no retrieval. On a synthetic longitudinal health-record question-answering test, MedGemma 2 hit **95.0 %** accuracy using only the top five records the embedder returned, against a **97.4 %** ceiling when every relevant record was handed over directly. Every retrieved chart entry or guideline stays traceable to its source document, which is what an audit wants.

Google also names Crane AI Labs in Uganda as a builder using the model for offline, on-device search of national clinical guidelines and imagery by frontline health workers without internet.

## How to try it

The weights are on Hugging Face, Kaggle and Google Cloud's Gemini platform under the HAI-DEF Terms of Use; you have to accept the terms before the Hugging Face repo opens. Out of the box it is supported in Transformers, Sentence Transformers, LiteRT-LM, vLLM, SGLang, MLX, llama.cpp (GGUF) and Ollama, where the library entry is `embeddinggemma-biomed` (`ollama pull embeddinggemma-biomed`). Four interactive Hugging Face Spaces demos cover chest X-ray classification, similar-case search, clinical guideline search and digital pathology, and an offline demo pairing it with MedGemma 2 E4B ships in Google AI Edge Gallery on Android and iOS.

## What it is not

- It is an embedding model: it returns vectors for search, classification, clustering and retrieval, not answers.
- The licence is HAI-DEF, not Apache. It is gated and comes with a prohibited-use policy.
- Google's own disclaimer says outputs are not intended to directly inform diagnosis, patient management or treatment, and that benchmarks show baseline capabilities only.
- The retained audio encoder is there so existing EmbeddingGemma 2 tooling keeps working; the announcement does not present audio as a biomedical capability.

One note for API users: embedding models live behind their own endpoint, and as of December 18, 2026 Poixe AI's `/v1/models` lists 185 chat and generation models with no embedding model in the catalogue — so this one is a self-hosted story, which is exactly how it is designed (550 MB and offline). If you are calling chat models through an API instead, the base URL is `https://api.poixe.com/v1` at 8.0 折 of official list price with a $5 minimum top-up.

## Sources

- Google blog — Introducing EmbeddingGemma for Biomedicine (Dec 16, 2026): https://blog.google/innovation-and-ai/technology/health/embeddinggemma-biomed/
- Google DeepMind — EmbeddingGemma for Biomedicine model page: https://deepmind.google/models/gemma/embeddinggemma-biomed/
- Google for Developers — HAI-DEF docs and model card: https://developers.google.com/health-ai-developer-foundations/embeddinggemma-biomed
- Hugging Face — google/embeddinggemma-biomed (gated): https://huggingface.co/google/embeddinggemma-biomed
- Ollama library — embeddinggemma-biomed: https://ollama.com/library/embeddinggemma-biomed
- Poixe AI model list (`/v1/models`, 185 models on 2026-12-18): https://api.poixe.com/v1/models
- Poixe AI pricing: https://poixe.com/pricing
