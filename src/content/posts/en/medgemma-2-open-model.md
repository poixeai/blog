---
title: "MedGemma 2: Google's open health model on Gemma 4, with a 26B MoE and a 4B build that runs offline on a phone (December 2026)"
pubDatetime: 2026-12-30T01:15:00Z
modDatetime: 2026-12-30T01:15:00Z
description: "MedGemma 2 is Google's open health model on the Gemma 4 architecture, shipped in 26B MoE and E4B sizes with native tool calling for FHIR and SQL. Specs, benchmark numbers, memory requirements and the LiteRT-LM command that runs it offline."
tags: [medgemma, gemma-4, open-weights, health-ai]
draft: false
ogImage: "../../../assets/images/blog/medgemma-2-open-model-cover.png"
---

![MedGemma 2 vs Gemma 4 across four clinical tool-use benchmarks](../../../assets/images/blog/medgemma-2-open-model-cover.png)

Google released MedGemma 2 on December 3, 2026, its second-generation open medical model family. It is built on the Gemma 4 architecture with no changes to the base, and it moves the line from plain medical question answering to tool calling: the model can write FHIR queries, SQL and Python for clinical calculations, and hand the results back to a harness.

Two sizes, one license, and a 4–5 GB download that runs offline on a recent phone. Here is what is actually in the release.

![MedGemma 2 capabilities: 2D imaging, clinical audio, text, agentic tool use](../../../assets/images/blog/medgemma-2-open-model-2.png)

## Two models, one architecture

| | MedGemma 2 4B (E4B) | MedGemma 2 26B MoE (A4B) |
|---|---|---|
| Total parameters | ~8B (includes per-layer embeddings) | 25.2B |
| Effective / active | 4.5B effective | 3.8B active per token |
| Layers | 42 | 30 |
| Experts | dense | 8 active / 128 total + 1 shared |
| Context | validated at 128K | validated at 128K |
| Input | text, vision, audio | text, vision |
| Output | text only | text only |
| Inference memory (bf16) | ~18 GB | ~58 GB |
| Hardware | one 24 GB GPU, or a 24 GB+ MacBook Pro | one 80 GB+ GPU (H100, A100, RTX PRO 6000) |
| 4-bit .litertlm | ~4–5 GB, runs on 12 GB+ phones and desktops | not available |

The line to remember: the E4B build is the one with an audio encoder, and the only one with a LiteRT-LM bundle. Google runs it through its new native Gemma 4 vision encoders instead of the MedSigLIP encoder used by MedGemma 1 and 1.5 — worth knowing if you tuned vision prompts on the old models.

## Where it improves, and where 1.5 still wins

Agentic numbers from the model card, against the Gemma 4 base the model was post-trained from:

| Benchmark | MedGemma 2 4B | Gemma 4 E4B | MedGemma 2 26B MoE | Gemma 4 26B |
|---|---|---|---|---|
| MedAgentBench (FHIR lookups, success rate) | 53.3 | 48.7 | 86.3 | 81.3 |
| AgentEHR common (EHR SQL, F1) | 27.7 | 10.2 | 30.7 | 23.5 |
| ClinSeek-Bench (F1) | 44.0 | 33.5 | 49.1 | 47.2 |
| MedCalc-Bench Verified (accuracy) | 59.1 | 37.9 | 72.8 | 66.2 |
| Grounded Clinical QA (internal, accuracy) | 94.8 | 85.2 | 95.6 | 90.8 |

Text-only, for the 4B model: MedQA (4-option) 82.3 vs 74.0 for Gemma 4 E4B and 69.1 for MedGemma 1.5; PubMedQA 78.6; MMLU Med 81.6. The weak spot is MedCaseReasoning at 23.2 — medical reasoning tasks still have a lot of headroom.

The honest caveat is imaging. On the model card's radiology and pathology benchmarks, MedGemma 1.5 4B still beats MedGemma 2 4B on MIMIC-CXR (89.5 vs 86.3), PathMCQA (70.0 vs 63.3) and US-DermMCQA (73.5 vs 68.5). MedGemma 2 wins the bounding-box task by a lot (53.7 vs 38.0 IoU) and all four agentic benchmarks, but if you are shipping a pure image classifier, Google itself points you at MedGemma 1.5 or MedSigLIP.

## Running it

On a workstation, Transformers 5.15.0 or newer (for prefix-aware parsing with thinking mode and tool calling), vLLM, llama.cpp, Ollama (`ollama.com/library/medgemma2`), Unsloth or MLX all work. On-device, the LiteRT-LM path is one command:

```bash
pip install litert-lm
litert-lm run \
  --from-huggingface-repo=litert-community/medgemma-2-e4b-it-litert-lm \
  medgemma-2-e4b-it.litertlm \
  --backend=gpu \
  --prompt="Your prompt here"
```

`litert-lm serve` exposes an OpenAI-compatible local endpoint, so the same model can sit behind any tool that speaks that format. The weights are gated: accept the Health AI Developer Foundations terms on the Hugging Face page and run `hf auth login` before downloading.

## Before you build on it

- **License is not plain Apache.** The weights are governed by the HAI-DEF Terms of Use; the HAI-DEF Cookbook code on GitHub is Apache 2.0.
- **You own the sandbox.** The model writes SQL, FHIR calls and Python for clinical calculations. Google's own wording: developers are solely responsible for hosting, sandboxing and validating all code execution and database queries.
- **Thinking mode is a token.** Add `<|think|>` at the start of the system prompt to enable reasoning, remove it to disable. Put images before text and audio after text, and don't replay previous turns' thoughts in history.
- **Defaults matter.** Google's evaluations used `temperature=1.0`, `top_p=0.95`, `top_k=64`.
- **Audio does not stream.** The 4B model transcribes supplied audio; there is no microphone capture or ambient listening in the model.

If you only need a hosted model and do not want to rent a GPU, the Gemini family is the same shop: `gemini-helium`, `gemini-4-carbon` and the rest are on Poixe's OpenAI-compatible endpoint at `https://api.poixe.com/v1`, where the catalog listed 188 model IDs on December 30 and pricing runs at 80% of list on 1,261 priced entries. Self-hosted MedGemma 2 and a hosted key are not mutually exclusive either — `litert-lm serve` and a relay both speak OpenAI format.

## Sources

- [Introducing MedGemma 2 (Google Research blog)](https://research.google/blog/introducing-medgemma-2-our-most-capable-open-model-for-health-ai-developers/)
- [MedGemma 2 announcement (blog.google)](https://blog.google/innovation-and-ai/technology/health/medgemma-2)
- [MedGemma 2 model card](https://developers.google.com/health-ai-developer-foundations/medgemma/model-card)
- [Get started with MedGemma 2](https://developers.google.com/health-ai-developer-foundations/medgemma/get-started)
- [MedGemma 2 on LiteRT-LM](https://developers.google.com/edge/litert-lm/models/medgemma-2)
- [HAI-DEF Terms of Use](https://developers.google.com/health-ai-developer-foundations/terms)
- [Poixe AI models endpoint](https://api.poixe.com/v1/models)
