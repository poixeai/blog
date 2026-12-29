---
title: "MOBIUS-1 Flash: a 9B decision model that fits on a 12 GB GPU (Apache-2.0, free hosted API)"
pubDatetime: 2026-12-29T04:30:00Z
modDatetime: 2026-12-29T04:30:00Z
description: "vLLM Semantic Router released MOBIUS-1 Flash on December 28, 2026: a 9B loop-transformer decision model, Apache-2.0. BF16 15.7 GiB, FP8 9.2 GiB, INT4 6.4 GiB; 93.1% on Decision Bench in the team's own run, 70 ms median for one question. Model ID, hosted API limits, quick start code, and the catches."
tags: [mobius-1-flash, decision-model, open-weights, vllm, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/mobius-1-flash-decision-model-cover.png"
---

![MOBIUS-1 Flash official title card](../../../assets/images/blog/mobius-1-flash-decision-model-cover.png)

*MOBIUS-1 Flash launch card (vllm-sr.ai, 28 December 2026).*

Four days after shipping MOBIUS-1 (30B), the vLLM Semantic Router team released **MOBIUS-1 Flash** on **December 28, 2026**: the same decision-model idea at **9B**, with **Apache-2.0** weights in BF16, FP8 and INT4 and a **free hosted API**. The pitch is a single sentence — model storage is 32 layers, but the middle twelve layers run twice with the same weights, so the question goes through 44 layers of depth.

## What changed versus MOBIUS-1 (30B)

If you read our earlier piece on MOBIUS-1 (December 24, 30B, 95.14% on Decision Bench bench-v4), Flash is the small member of the family, not a cheaper rerun:

| | MOBIUS-1 | MOBIUS-1 Flash |
| :- | :- | :- |
| Size | 30B | 9B (docs: 8.39B loaded) |
| Weights | BF16 / FP8 / INT4, Apache-2.0 | BF16 / FP8 / INT4, Apache-2.0 |
| Memory | — | BF16 15.7 GiB → 24 GB card; FP8 9.2 GiB → 16 GB; INT4 6.4 GiB → 12 GB |
| Backbone | — | Qwen3.5 text (per docs) |

The team's own reason for Flash: "MOBIUS-1 stays the largest and strongest of the family. Flash is the one you put in front of everything." So Flash is positioned as a router/triage component that sits on every request, and the 30B is for the last points of accuracy.

## Eight extra layers you don't download

The loop is the whole design. A 32-layer network: a prelude of 4 layers, three loops of 4 layers each, each loop run **twice with identical weights**, then a coda of 16 layers. Twelve layers read twice gives 44 layers of depth in the same memory footprint, and the kernel team then adds nine question types — choice, yes/no (`noul`), score, extract, span, verify, relation (96 relation labels), box and track. One read of the input, then each question is a short branch appended to the same encoded state. That is why asking more questions barely costs more:

- Latency on one AMD Instinct MI325X, FP8, a 2,000-token text (official blog): 1 question **70 ms**, 8 questions 92 ms, 64 questions 222 ms, 256 questions 556 ms, 1,024 questions 2.1 s.
- Up to 256 questions share a single read on that card; **4,096 questions in one request take 8.3 s**. Asking the same 64 questions one at a time takes 4.5 s.

## Benchmarks, and who ran them

![MOBIUS-1 Flash memory sizes: BF16 15.7 GiB, FP8 9.2 GiB, INT4 6.4 GiB](../../../assets/images/blog/mobius-1-flash-decision-model-2.png)

*Official size chart from the model card: 15.7 GiB BF16, 9.2 GiB FP8, 6.4 GiB INT4.*

- **Decision Bench: 93.1%** (997 of 1,071), BF16. FP8 gets 92.8%, INT4 92.3%.
- **Jev Decision Index: 71.5**, against 64.6 for Jev 1.16, the closed model the index is named after.
- Calibration: on Decision Bench it says 92% on average and is right 93% of the time, expected calibration error **0.02**.

Same caveat as last time, now with a little more weight: these are **the authors' own runs**, on the boards' tools, and the Jev Decision Index is one number rolled up from 37 benchmarks the team ran themselves (the per-benchmark tables are in `EVALUATION.md` in the repo). We have not seen a third party reproduce Figure 1, and "above Claude Sonnet 5, GPT-5.6 Luna, GLM-5.3 Flash 320B and DeepSeek V4.1 Flash 552B" is a claim from their bar chart, not a controlled head-to-head.

## How to call it

Weights: `vllm-sr/mobius-1-flash` on Hugging Face (repo created 28 December 2026, 78 likes and 97 downloads at the time of writing), with FP8 and INT4 variants in separate repos.

```python
from transformers import AutoModel

model = AutoModel.from_pretrained(
    "vllm-sr/mobius-1-flash", trust_remote_code=True, device_map="cuda")

print(model.decide("My order came broken. I want my money back.", {
    "team": {"type": "choice", "instructions": "Which team should answer?",
             "criteria": {"returns": "Damaged or wrong goods",
                          "billing": "Invoices and payments"}},
    "upset": {"type": "noul", "instructions": "Is the customer upset?"},
}))
# {'answers': {'team': {'choice': 'returns', 'confidence': 0.9856, 'probabilities': {...}},
#              'upset': {'type': 'noul', 'noul': 0.983}},
#  'usage': {'input_tokens': 173, 'output_tokens': 0}}
```

Hosted API: `https://app.vllm-sr.ai`, model ID **`vllm-sr/mobius-1-flash`**, a free key from `app.vllm-sr.ai/keys`, and the same `/v1/decisions` (alias `/v1/systemone`) JSON body the 30B uses. The interactive Space takes no key at all.

**Live limits**, read from `https://app.vllm-sr.ai/api/info` on 2026-12-29:

| Limit | Value |
| :- | :- |
| Status | `ready: true`, size 9B, served build is the FP8 repo |
| Questions per request | 4,096 |
| Request tokens / state chars | 2,097,152 / 128,000 |
| Images / video | 64 images, 1 video up to 600 s, 16 MB per image |
| Per-key rate | 20 req/min, 60,000 tokens/min, 756,000 req/day, 648M tokens/day |
| Keys | `shared_after_keys: 3` — beyond three keys the budget is shared |
| Logging | `enabled: true` |

That logging flag is the one to read twice: this free tier is not a place for customer text unless you self-host.

## The catches that show up in the docs

- **Span is listed in the model card but not in the Router's table for Flash.** The docs page for `mobius-1-flash` marks `span` as "No" and warns that PII and hallucination rules must be bound to a span-capable model (e.g. Vela 3); bind them to Flash and the config fails with `span_required`. The model card advertises Span as one of the nine question types. In the Router at least, plan for a second model for span work.
- **No calibrated thresholds.** Docs: a built-in question without a predicate uses 0.5, and the config load warns with `uncalibrated_preset`. Ship your own thresholds before trusting a guardrail.
- **Self-check is only recorded on AMD.** Reference answers exist for MI300X/MI325X (ROCm gfx942); on NVIDIA or CPU the model serves with self-check reported as `unverified`.
- **Native support is still an epic.** The "run MOBIUS-1 and MOBIUS-1 Flash on vLLM, SGLang, Ollama, llama.cpp and Transformers" issue (#10366) was opened on 28 December and is open. Today you get the reference transformers path or the vLLM-SR engine.
- **It cannot write output tokens by design.** `output_tokens: 0`. Good for routing, triage, guardrails, RAG faithfulness and PII masking; useless as a chat or summary model.

## Is it on Poixe?

No. `https://api.poixe.com/v1/models` returned **188 model IDs on 2026-12-29** and none of them is a decision model. Poixe bills at the vendor's official price minus the platform discount (8 折 in its own docs) and covers the generation side — if you want MOBIUS-1 Flash in a stack, call it through `app.vllm-sr.ai` (or self-host) and keep the rest of the pipeline on Poixe.

## Sources

- [MOBIUS-1 Flash: the Loop Transformer that decides](https://vllm-sr.ai/blog/mobius-1-flash/) (vLLM Semantic Router blog, 28 December 2026): sizes, latency table, Decision Bench and Jev numbers, quick start, caveats
- [vllm-sr/mobius-1-flash model card](https://huggingface.co/vllm-sr/mobius-1-flash) (Hugging Face, read 29 December 2026): Apache-2.0 license, 15.7/9.2/6.4 GiB builds, question types, calibration
- [MOBIUS-1 Flash docs — Model Runtime](https://vllm-sr.ai/docs/model-runtime/supported-models/mobius/mobius-1-flash) (8.39B loaded, Qwen3.5 backbone, span note, uncalibrated thresholds, ROCm reference answers)
- `https://app.vllm-sr.ai/api/info` and `/v1/models` (rate limits, 4,096 questions, FP8 build, logging flag; read 29 December 2026)
- [Issue #10366 — Run MOBIUS-1 and MOBIUS-1 Flash on vLLM, SGLang, Ollama, llama.cpp and Transformers](https://github.com/vllm-project/semantic-router/issues/10366) (opened 28 December 2026, open)
- [Our earlier MOBIUS-1 (30B) piece](/blog/posts/en/mobius-1-decision-api/) and `https://api.poixe.com/v1/models` (188 IDs, read 29 December 2026)
