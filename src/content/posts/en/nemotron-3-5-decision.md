---
title: "Nemotron 3.5 Decision: NVIDIA's open 8B model answers with probabilities, not prose"
pubDatetime: 2026-12-17T12:25:00Z
modDatetime: 2026-12-17T12:25:00Z
description: "NVIDIA's Nemotron 3.5 Decision is an 8.49B open-weight decision model that returns a probability per option in one forward pass — about 18ms on an RTX PRO 6000, free to try on OpenRouter."
tags: [nvidia, open-weights, models, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/nemotron-3-5-decision-cover.png"
---

![Hugging Face model card for NVIDIA-Nemotron-3.5-Decision-8B-BF16](../../../assets/images/blog/nemotron-3-5-decision-cover.png)

*The model card on Hugging Face: 8.49B parameters, 131,072-token input, OpenMDW 1.1 license. Screenshot 2026-12-17.*

Ask a chat model "is this customer ticket urgent?" and it writes you a paragraph. Your code then has to dig a yes or a no out of that paragraph, with no idea how confident the model was. NVIDIA's **Nemotron 3.5 Decision**, published December 15, 2026, skips the paragraph: you hand it evidence, a question and a list of options, and it returns a probability for every option after a single forward pass.

It is NVIDIA's first dedicated decision model, it is open-weight, and it is small enough to sit next to an agent as a classifier rather than a second brain.

## What it actually does

A request has three parts: a **state** (a ticket, a document, a proposed tool call, a chunk of an agent's reasoning trace — plain text or JSON), a **question**, and the **options**. The model supports three question types in the same call: `noul` (probability of yes for a yes/no question), `choice` (a probability per option plus the most likely one, up to 256 on OpenRouter's listing), and `score` (a probability per level of an ordered rubric plus the expected score). Nothing is generated as text, so there is no reply to parse.

It runs in two attention layouts. **Accuracy mode** (the default) reads the state together with each question; **throughput mode** encodes the state once and answers several questions in one pass. NVIDIA warns, and the model card repeats, that predictions can change and accuracy can drop in throughput mode because the state no longer attends to the questions — and the published leaderboard numbers were measured in that packed mode, not in BF16.

## Specs

| Property | Value |
|---|---|
| Parameters | 8.49B |
| Architecture | Ministral 3 dense Transformer, bidirectional attention |
| Max input | 131,072 tokens per read (state + question + options + template) |
| Weights | BF16 (~17 GB) or NVFP4 (recommended) |
| Outputs | JSON decisions, probabilities, scores |
| Release | December 15, 2026 (Hugging Face, NVIDIA API Catalog) |
| License | OpenMDW 1.1; commercial use allowed |

Serving options are broad: the `decision` pipeline in Transformers 5.23.0+, `transformers serve` (HTTP endpoint `POST /v1/systemone`), a vLLM image (`vllm/vllm-openai:nemotron-3.5-decision-8b`), SGLang, llama.cpp, and NVIDIA NIM. Hosted, it is on OpenRouter, BLACKBOX.AI, SageMaker JumpStart, Microsoft Foundry and a list of GPU clouds.

## The numbers NVIDIA is quoting

The headline claim is speed: on the Decision Index, NVIDIA says the model's median latency is **about 18 ms per decision on one RTX PRO 6000**, the fastest of any model in the 5B–10B range; models of similar size that score higher take longer, and the only faster ones are much smaller and score far lower. On EXO Labs' local.ai benchmark it lands on the speed-accuracy frontier on a DGX Spark.

Reported scores, all on the NVFP4 checkpoint:

- **Artificial Analysis Decision Index v2.1: 66** (throughput mode, DeepInfra endpoint).
- **Hugging Face Decision Index 0.4.1: 56.53 full score**, public index 70.61, measured on one RTX PRO 6000.
- Component results: When2Call 91.48 (accuracy), BFCL 98.05 (case exact accuracy), PhishNChips 98.80, MMLU-Pro 66.80, GPQA Diamond 46.43, HLE 13.17.

Those public benchmark rows also show where a small decision model stops: it is excellent at tool-call timing and classification, ordinary on hard reasoning — which is the design intent, since the hard steps are supposed to go to a bigger model.

## What early users measured

NVIDIA's post lists results from design partners, which are worth reading as "post-trained on the task" rather than out-of-the-box numbers:

- **SAP**: invoice-to-pay routing, 98.7% of 4,062 held-out decisions correct with the business rule in the prompt, duplicate invoices caught in nearly 100% of cases.
- **Thoughtworks**: a banking assistant benchmark, 59 of 66 hidden prompt injections and 72 of 72 customers typing sensitive data caught, all checks in 0.48 s per message versus 14.2 s for a reasoning model.
- **CrowdStrike**: fine-tuned for security triage, 15% relative accuracy improvement at roughly one-fifth of the compute.
- **Docusign**: a short LoRA run lifted document classification F1 from about 66% to 82%.
- **Plurai**: 37.6% → 52.3% on its own decision benchmark after post-training; **WRITER** reports a 17-point accuracy gain on lead scoring.

## Why the category is suddenly busy

NVIDIA's blog drops a stat that explains the timing: decision models went from nonexistent to **more than 20% of all requests on OpenRouter** between mid-September and late October 2026 — second only to text models. The argument is blunt economics: if every "which tool do I call now?" step goes to a frontier model, agent cost scales with steps; a model that returns calibrated probabilities in 18 ms lets your code set a threshold and escalate only low-confidence calls.

![OpenRouter model page for NVIDIA: Nemotron 3.5 Decision 8B](../../../assets/images/blog/nemotron-3-5-decision-2.png)

*OpenRouter's listing: 131K context, a free endpoint, and a paid price card of $0.042 input / $0 output per 1M tokens. Screenshot 2026-12-17.*

On OpenRouter there is a **free endpoint variant** alongside the paid listing. NVIDIA's banner on that free endpoint is explicit: do not upload confidential data or personal data, and sessions are logged to improve NVIDIA products. For production routing, pay for the endpoint or self-host.

## Trying it, and where Poixe fits

The quickest path is the free OpenRouter endpoint or the NVIDIA API Catalog. For local testing, install `transformers>=5.23.0` and call the `decision` pipeline with `trust_remote_code=True`; a 17 GB BF16 checkpoint fits on any Ampere-or-newer GPU with room to spare.

One honest note: `https://api.poixe.com/v1/models` still returned **186 models** on 2026-12-17, and none of them is a Nemotron decision model. Poixe is where the *other* half of the loop lives — the text models the decision model hands work off to, at the official rate minus 20% (8.0 折), from a $5 minimum top-up. `gpt-6-luna` sits at $0.08 / $0.40 per 1M tokens and `claude-haiku-5-5` at $0.08 / $0.40, which is the right price class for "escalate when the 18 ms model is unsure".

## Sources

- NVIDIA Technical Blog — Nemotron 3.5 Decision: https://developer.nvidia.com/blog/nvidia-nemotron-3-5-decision-brings-fast-accurate-decisions-to-ai-agents/
- Hugging Face — NVIDIA-Nemotron-3.5-Decision-8B-BF16 model card: https://huggingface.co/nvidia/NVIDIA-Nemotron-3.5-Decision-8B-BF16
- NVIDIA build — model card and hosted endpoint: https://build.nvidia.com/nvidia/nemotron-3.5-decision-8b/modelcard
- OpenRouter — Nemotron 3.5 Decision 8B listing: https://openrouter.ai/nvidia/nemotron-3.5-decision-8b
- Google Cloud — migrate to the Interactions API (generateContent status): https://docs.cloud.google.com/gemini/platform/models/capabilities/interactions/migrate-to-interactions-api
- Poixe AI pricing: https://poixe.com/pricing
- Model list: https://api.poixe.com/v1/models (186 models, checked 2026-12-17)
