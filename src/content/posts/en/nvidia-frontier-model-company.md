---
title: "Nvidia says it is now a frontier AI model company: Nemotron 4, three partners, and the 13-vs-65 gap (December 2026)"
pubDatetime: 2026-12-24T17:10:00Z
modDatetime: 2026-12-24T17:10:00Z
description: "Jensen Huang told No Priors on Dec 22 that Nvidia is 'gonna be a frontier AI model company' — frontier in Cosmos, GR00T, Alpamayo and BioNeMo, 'with the exception of language.' Here is the coalition plan with Mistral, Perplexity and Cognition, where Nemotron actually ranks (13 vs 65 on Artificial Analysis), and where developers can call it today."
tags: [nvidia, nemotron, open-weights, model-release]
draft: false
ogImage: "../../../assets/images/blog/nvidia-frontier-model-company-cover.png"
---

![NVIDIA Newsroom: NVIDIA Open Models Advance Frontier for Enterprises and Industries, December 1, 2026](../../../assets/images/blog/nvidia-frontier-model-company-cover.png)

*Screenshot: nvidianews.nvidia.com, December 1, 2026 — the Nemotron 4 announcement the interview builds on.*

Jensen Huang has spent two months answering questions about chip sales to China and an affair with a woman believed to be a Chinese intelligence asset. This week he answered a different one: what is Nvidia, exactly? His answer, on the No Priors podcast published December 22, was that it is now a model company too — "Nvidia's gonna be a frontier AI model company."

The clip hit Hacker News on December 24 (210 points) and the phrasing got the attention. The details are more interesting than the slogan.

## What he actually claimed

Huang listed five open-model families and claimed leadership in four:

| Family | Domain | Huang's claim |
|---|---|---|
| Nemotron | Language | Behind the frontier — the gap he wants to close |
| Cosmos | Physical AI / world models | Frontier |
| GR00T | Humanoid and articulated robots | Frontier |
| Alpamayo | Driving and navigation | Frontier |
| BioNeMo | Biology | Frontier |

"With the exception of language, we are the frontier," he said. "We define the frontier on every other sector. We are going to be now pushing ourselves to be at the frontier."

The plan for language is a coalition, not a chatbot. Nvidia trains the base model; partners post-train it. He named Perplexity, Mistral and Cognition. "We build the fundamental core. They fine-tune it and they reinforcement learn it into extraordinary levels," he said, predicting that "Nemotron 4 is going to put us very close to the frontier." He does not expect to beat OpenAI, Anthropic, Google or xAI at general-purpose models: "Our goal is to be close, but through that post-training to be super."

## The receipt: Mistral 5

Mistral shipped Mistral 5 Nano and Flash previews on December 17. Nvidia's Bryan Catanzaro said they were "built from Nemotron 4 Lightning and Super base models" through the Nemotron Coalition. Mistral's own launch post never mentions Nemotron 4, and VentureBeat reported both models were pretrained from scratch — iTWire's reading is that the base models the two trained together are what Nvidia will later ship under its own name. Neither company spells it out, so treat "Mistral 5 is Nemotron 4" as plausible rather than official. Mistral's pricing is on its own API: $0.105/$0.30 per million tokens for Nano, $0.21/$0.60 for Flash, with Nano fitting on one H100 or H200.

Nemotron 4 itself was announced December 1 at GTC Washington: Nemotron 4 Super first, early 2027, with Ultra and Lightning planned; plus Nemotron 3.5 Decision, a Model Risk Bench, GR00T 2, Alpamayo 2 Edge and CodonFM 5B. Nvidia says CrowdStrike, Microsoft, Rockwell Automation and Salesforce reported up to 60% accuracy gains and up to 3× faster inference after post-training Nemotron on their own data — the partners' own numbers, not independent results.

## Where Nvidia's models actually rank

Artificial Analysis has benchmarked 23 Nvidia models. The best language score is Nemotron 3.5 Super VL at **13** on the Intelligence Index (v5.1.1), at $0.88 per index task.

| Model | Intelligence Index | Notes |
|---|---|---|
| Claude Opus 5.6 (max) | 65 | Leaderboard No. 1 |
| Kimi K3.1 Pro (Max) | 43 | Best open-weights score |
| DeepSeek V4.1 Flash 1214 (Max) | 40 | Second among open weights |
| Nemotron 3.5 Super VL | 13 | Nvidia's best, 120B total / 12B active, 1M tokens, OpenMDW-1.1 |

Sulat reads the same board as the five top scores (59–65) all belonging to Anthropic, OpenAI and Google. So the honest version of Huang's claim is: Nvidia is at the frontier in its own domain benchmarks — which are largely self-reported — and roughly one generation behind in text.

## Where you can call Nemotron today

Nvidia's own repo is live on Hugging Face (BF16 weights, 75,212 downloads last month at capture), and OpenRouter carries nine `nvidia/*` endpoints, four of them with a `:free` variant: `nemotron-3.5-super-vl`, `nemotron-3.5-lightning`, `nemotron-3-ultra-550b-a55b` and `nemotron-3-nano-omni-30b-a3b-reasoning`.

![OpenRouter: Nvidia Nemotron 3.5 Super VL pricing and routing, December 25, 2026](../../../assets/images/blog/nvidia-frontier-model-company-2.png)

*Screenshot: openrouter.ai/nvidia/nemotron-3.5-super-vl, captured 2026-12-25. The page showed $0.06/$0.35 per million tokens and a 1.0M context window; the free endpoint logs prompts under NVIDIA's trial terms.*

Poixe AI does not carry Nemotron or Mistral — its 188 model IDs are OpenAI, Anthropic, Google, xAI, Qwen, Kimi, DeepSeek and Doubao. The open-weight leaders on that board are there though: `kimi-k3`, `deepseek-v4-flash`, `deepseek-v4-pro` and the Qwen3 line, billed at 0.8× list price with a $5 minimum top-up.

## The other half of the interview

- **Chips:** where there are end-use questions, "we will retain ownership of our technology through the entire supply chain" — renting rather than selling, per Axios.
- **Safety oversight:** Sulat reports Huang said the board will oversee AI safety now that Nvidia is a model company; Vector Wire reports the company hired US intelligence veterans and will name a chief compliance officer reporting to the board (single source).
- **Governance:** Nvidia joined the Frontier Model Forum on December 21, alongside Anthropic, Google, Meta, Microsoft and OpenAI.
- **The skepticism:** a supplier that sells compute to OpenAI, Anthropic and Google while post-training models to compete with them downstream is competing with its own customers, and the near-frontier base model it is promising has no published size, licence or benchmark scores yet.

## Sources

- No Priors podcast, Jensen Huang and Gavin Baker, published 2026-12-22: https://www.youtube.com/watch?v=RW2ExRs1U3o
- Axios, "Huang admits hurting 'the American public' with affairs" (2026-12-22): https://www.axios.com/2026/12/22/nvidia-huang-interview-no-priors
- NVIDIA Newsroom, "NVIDIA Open Models Advance Frontier for Enterprises and Industries" (2026-12-01): https://nvidianews.nvidia.com/news/nvidia-open-models-advance-frontier-for-enterprises-and-industries
- Artificial Analysis, NVIDIA models and Intelligence Index v5.1.1: https://artificialanalysis.ai/models/creators/nvidia (accessed 2026-12-25)
- Hugging Face, `nvidia/NVIDIA-Nemotron-3.5-Super-VL-120B-A12B-BF16`: https://huggingface.co/nvidia/NVIDIA-Nemotron-3.5-Super-VL-120B-A12B-BF16
- OpenRouter models API and `openrouter.ai/nvidia/nemotron-3.5-super-vl` (2026-12-25)
- Frontier Model Forum, NVIDIA and SpaceXSI join (2026-12-21): https://www.frontiermodelforum.org/updates/announcement-nvidia-and-spacexsi-join-the-frontier-model-forum/
- iTWire, Mistral 5 with NVIDIA's fingerprints (2026-12-18); Vector Wire and Sulat AI coverage (2026-12-24)
- Poixe AI `GET https://api.poixe.com/v1/models` → 188 IDs, no Nemotron or Mistral (2026-12-25)
