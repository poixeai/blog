---
title: "AT&T open-sourced OTel 2.5: four telecom models built on Muse Glimmer and EmbeddingGemma (2026)"
pubDatetime: 2026-12-21T13:22:00Z
modDatetime: 2026-12-21T13:22:00Z
description: "GSMA's Open Telco AI released OTel 2.5 on December 18, 2026: a 30B LLM, a 740M embedding model, a 1B reranker and a 26B-A4B decision model, built on Muse-Glimmer-30B, EmbeddingGemma-2 and Nemotron rerank. What is open, what AT&T claims, and what is not verified."
tags: [open-weights, telecom, gsma, open-models, ai-agents]
draft: false
ogImage: "../../../assets/images/blog/att-otel-2-5-open-telco-models-cover.png"
---

![GSMA newsroom cover art for the OTel 2.5 announcement](../../../assets/images/blog/att-otel-2-5-open-telco-models-cover.png)

*GSMA's article artwork for the OTel 2.5 release, published 18 December 2026. Source: gsma.com.*

AT&T and the GSMA's Open Telco AI initiative released **OTel 2.5** on 18 December 2026: four open-weight models specialized for telecom work, from answer generation to document search. It is the second release in the family (OTel 2.0 shipped in July) and the most concrete example yet of a large enterprise open-sourcing models built on top of other companies' open models rather than shipping a chatbot.

The announcement is modest on benchmarks and specific on architecture. Here is what is actually open.

## The four models

| Model | Task | Base model (per AWS / Databricks) |
|---|---|---|
| OTel-2.5-LLM-30B | Generating answers | `meta-models/Muse-Glimmer-30B` |
| OTel-2.5-Embedding-740M | Searching technical material | `google/embeddinggemma-2` |
| OTel-2.5-Reranker-1B | Identifying the most relevant results | `nvidia/llama-nemotron-rerank-1b-v2` |
| OTel-2.5-Decision-26B-A4B | Classification decisions | `StrandsAgents/strands-decider-26B-A4B-gemma4-v2-261` |

The weights sit under AT&T technical lead Farbod Tavakkoli's Hugging Face account (`farbodtavakkoli`), and the training and inference recipes are in the Apache-2.0 `farbodtavakkoli/OTel` repository on GitHub — **1,871 stars, 949 forks**, pushed 2026-12-17 (queried 2026-12-21).

## What went into it

GSMA says the latest effort processed **more than three trillion tokens** of telecom-specific and operational material, including standards bodies' documents and real network workflows; Databricks' write-up narrows that to "more than 3 trillion tokens of training data... training on about a trillion of them." Coverage includes 3GPP, ETSI, ITU, GSMA, O-RAN, CAMARA, Mplify and TM Forum ODA. The Databricks post adds that data generation used 16 models from 5+ providers, with multi-model scoring and deduplication, then full-parameter SFT followed by GRPO/DPO. Farbod Tavakkoli's quote: they "fine-tuned a 30B model on Databricks without building a GPU cluster for it."

Deployment flexibility is the second selling point: 27 training and 9 inference software options, cloud or on-prem, on hardware from AMD, NVIDIA, AWS, Intel, Apple and Tenstorrent. GSMA cites an NVIDIA study finding 89% of operators now invest in open models.

![Databricks diagram, OTel 2.5 layer by layer: open models, AI compute, unified governance, data generation, open infrastructure](../../../assets/images/blog/att-otel-2-5-open-telco-models-2.png)

*"OTel 2.5, layer by layer" — Databricks' diagram of the training and data stack behind the release. Note that the Databricks services shown are the build pipeline, not part of the open weights.*

## Why a telco builds its own models

OTel is not replacing general models — GSMA is explicit that OTel "complements" them. The argument is simply that frontier labs do not have telecom's standards corpus or operational logs, and generic models tend to answer telecom questions with confident approximations. OTel 1.0 launched at MWC with a paper (arXiv 2610.07766) and the family now has a GSMA leaderboard on Hugging Face; Databricks reports roughly 31M downloads so far.

The same pattern has been repeating through 2026: an operator or large enterprise takes a capable open base model, post-trains it on domain data, and publishes weights instead of an API. The vertical model stays cheap to self-host, and the vendor keeps no lock-in.

## What is not verified

- Every performance claim in this release comes from AT&T, the GSMA or Databricks; no independent third-party evaluation was included in the announcement.
- GSMA's article is dated 18 December, while ET Telecom's coverage ran on 21 December; the four-model list is consistent across GSMA, Databricks and AWS.
- The name collides with OpenTelemetry: "OTel" here means Open Telco, not the observability standard.
- AT&T's next step is serving OTel behind Databricks Unity Gateway for its own business units, then other operators; the announcement describes that as future work.

## Poixe AI numbers

If you just need a mainstream model behind one key while waiting for OTel to show up at a gateway: Poixe AI lists **186 model IDs** at list price × 0.8 (2,000 tier), about 106 free, $5 minimum top-up, base URL `https://api.poixe.com/v1` (Anthropic Messages without `/v1`). The Poixe API was unreachable on 2026-12-21, so these are the previous day's verified figures; whether OTel models are listed could not be checked.

## Sources

- GSMA newsroom — OTel 2.5, four new AT&T models (18 Dec 2026): https://www.gsma.com/newsroom/article/otel-2-5-open-telco-ai-builds-momentum-with-four-new-att-models-for-practical-telco-grade-ai
- Databricks — How AT&T built OTel 2.5 on Databricks: https://www.databricks.com/blog/breaking-telco-ai-glass-ceilings-how-att-built-open-telco-25-databricks
- AWS for Industries — Fine-tuning and serving Open Telco (OTel) models on AWS Trainium: https://aws.amazon.com/blogs/industries/fine-tuning-and-serving-open-telco-otel-models-on-aws-trainium
- OTel repository: https://github.com/farbodtavakkoli/OTel
- OTel models on Hugging Face: https://huggingface.co/farbodtavakkoli/models
- GSMA Open Telco leaderboard: https://huggingface.co/spaces/GSMA/open-telco-leaderboard
- Poixe AI pricing and docs: https://poixe.com/pricing , https://docs.poixe.com
