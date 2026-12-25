---
title: "SenseNova Decision 4B: a 4B open-weights model that answers with probabilities and timestamps, not prose (2026)"
pubDatetime: 2026-12-25T01:10:00Z
modDatetime: 2026-12-25T01:10:00Z
description: "SenseTime's Apache-2.0 SenseNova Decision 4B returns a probability distribution over up to 255 options, a bounding box, or a video start/end time from one forward pass. Vision Public 79.02, median 41 ms for text and 125 ms for vision, and a 3.24 GB 4-bit build that runs on an 8 GB GPU."
tags: [open-weights, multimodal, vision, model-release]
draft: false
ogImage: "../../../assets/images/blog/sensenova-decision-4b-cover.png"
---

![Hugging Face model card for sensenova/SenseNova-Decision-4B, Apache-2.0, 52 likes, 368 downloads](../../../assets/images/blog/sensenova-decision-4b-cover.png)

*The model card on 25 December 2026: Apache-2.0, 52 likes, 368 downloads last month, base `Qwen/Qwen3.5-4B`.*

Most model launches in December 2026 ask you to write a better prompt. SenseTime's SenseNova Decision 4B does the opposite: it refuses to write at all. You hand it a question, a set of candidate answers, and optionally an image or a video, and it returns JSON — the probability of each option, a true/false score, a bounding box, or the start and end time of an event.

That makes it a different kind of component. It is a **decision head**, not a chat model: something an agent calls when it has already narrowed the problem down and just needs a fast, cheap "which of these, and how sure are you".

## What one forward pass gives you

SenseNova Decision 4B extends the Qwen3.5-4B vision-language backbone with task-specific prediction heads. There is no autoregressive decoding: a single forward pass produces the distribution, box or time interval. The README lists five request types:

| Task | Request type | Output |
|---|---|---|
| Multiple choice (text, image or video) | `choice` | selected option + distribution over 1–255 candidates |
| True / false | `noul` | probability the statement is true, in [0,1] |
| Ordinal scoring | `score` | probabilities over 1–10 levels + expected score |
| Object localization | `bbox` | normalized `x1, y1, x2, y2` |
| Temporal grounding | `temporal_grounding` | start/end in seconds, normalized points, quality estimate |

Spatial and temporal quality heads also estimate IoU, so you get a self-reported confidence next to the answer. Inputs can be text, images, or one video per request — images and video cannot be mixed — with a 256K-token context window (262,144 tokens across text and visual input). Video clips up to 3,600 seconds are accepted; clips of 180 seconds or less are sampled at up to 64 frames, each frame capped at 131,072 pixels.

## Benchmarks: first on vision, mid-table on text

![Official Vision Public chart: SenseNova Decision 4B 79.02, Perplexity Decider 27B 76.74, TypeSafe Jev 1.14 73.97, Gemini Decision 1 73.86, GPT-6 Luna 60.34](../../../assets/images/blog/sensenova-decision-4b-2.png)

*Official Vision Public chart from the model card, checked 25 December 2026. SenseTime reports 79.02 and calls it first among comparable-size models.*

SenseTime reports an overall 77.41 on the Decision Index 0.4.1 public suite, with 79.02 on Vision Public (11 benchmarks) and 75.80 on Text Public (37 benchmarks). The vendor frames 79.02 as first among 4B-scale models, ahead of some 27B–31B models — the official chart backs the first half of that, with Perplexity's Decider 27B at 76.74 and Google's Gemini Decision 1 at 73.86.

| Benchmark (vendor-reported) | Score |
|---|---|
| Decision Index 0.4.1 Vision Public (11) | 79.02 |
| Decision Index 0.4.1 Text Public (37) | 75.80 |
| Tools & Automation | 90.15 |
| Language Understanding | 77.60 |
| Retrieval & Classification | 77.28 |
| Knowledge & Reasoning | 65.30 |
| RefCOCO / + / g, deduplicated | Acc@0.5 90.97%, mIoU 82.71% |
| Cross-domain open grounding (4 OOD sets) | Acc@0.5 64.50%, mIoU 58.12% |
| Video-187 closed-set recognition | 84.14% |
| Video-187 temporal grounding | mIoU 65.07%, R1@0.5 69.05% |

The shape of that table is the honest summary: strong at classification and tool-routing style decisions (90.15 in Tools & Automation), noticeably weaker where reasoning is required (65.30 in Knowledge & Reasoning), and middling on open-domain grounding outside its training distribution.

## Latency and the local footprint

SenseTime's own local test on a single data center GPU reports median decision latency of **41 ms for text** and **125 ms for vision**. In its press demo the model played a racing game off live footage, deciding every 0.2 seconds.

The weights are Apache-2.0 (weights, docs and the SenseNova inference code, with the upstream Qwen licence alongside). Three formats ship:

| Build | Size | Notes |
|---|---|---|
| BF16 safetensors | 9.09 GB | 4.55B parameters, Python inference |
| GGUF Q8 | 4.502 GB | ~6.2 GB VRAM; runs on an RTX 3060 8GB or a Mac mini |
| GGUF Q4 | 2.763 GB | ~3.24 GB VRAM |

Both GGUF builds also need the shared F16 vision projector (0.672 GB) — pass both paths even for text-only requests. The quantized repos went up on 24 December 2026, a day after the BF16 release.

## Running it

```bash
hf download sensenova/SenseNova-Decision-4B --local-dir ./SenseNova-Decision-4B
cd SenseNova-Decision-4B
uv sync --locked --python 3.12 && source .venv/bin/activate
HF_HUB_OFFLINE=1 python inference.py --model . --input examples/en/email.json
```

That example classifies a suspicious account email into four categories and should answer `phishing`. There are image, video and structured-JSON examples alongside it, an HTTP service on port 18777 (`serve_sensenova_decision.py`), and a Gradio app. The runtime defaults to the 256K window; set `SENSENOVA_DECISION_MAX_CTX` to shrink it if you are close to running out of memory.

## The counter-case worth reading before you wire it in

- **It cannot answer open-ended questions.** No explanations, no prose — the interface returns probabilities, scores and locations. You still need a normal LLM for everything after the decision.
- **Every number above is vendor-reported.** SenseTime wrote both the Decision Index and the model; there is no third-party reproduction yet. The 75.80 text score is not a first place, and the "first" claim is scoped to 4B-scale vision.
- **A high probability is not a correct answer.** The model card says so directly: missing options, ambiguous instructions and near-identical choices all distort the result, and it recommends adding an explicit "none of the above" option.
- **Small objects and brief events get missed.** Image processing and video sampling can drop blurred details, and one request handles either images or one video, never both.
- **The parameter count is 4.55B**, not 4.0B; HF's file panel rounds that to 5B. "4B" is marketing rounding.

Adoption is early: 52 likes and 368 downloads on Hugging Face, 70 stars on the GitHub repo, both checked on 25 December 2026.

## Where it sits next to a general API

Poixe AI currently lists 188 models and none of them is a SenseNova or Decision-series model — you would run this one locally, or on SenseTime's enterprise API, which the press release prices at **$0.042 per million input tokens**. For comparison, the general-purpose models you can already reach through Poixe at its 0.8× rate:

| Model | Poixe 0.8× in / out (per M tokens) | Returns free-form text? | Returns calibrated option scores? |
|---|---|---|---|
| `qwen3-4b` | $0.032 / $0.128 | yes | no |
| `gpt-6-luna` | $0.08 / $0.40 | yes | no |
| `gemini-4-neon` | $2.40 / $12 | yes | no |

A general model can answer "is this a phishing email" in one line, and for many teams that is enough — but it bills output tokens for the sentence, and it will not give you a probability distribution, a box or a timestamp. The decision model only bills input and returns numbers you can threshold. The reasonable split is: general model for the reasoning, a 4B decision head for the routing, gating and frame-finding around it.

To use Poixe from Claude Code set `ANTHROPIC_BASE_URL=https://api.poixe.com` (no `/v1` there); the OpenAI-compatible base is `https://api.poixe.com/v1`, top-ups start at $5, and all models are billed at 0.8× official list.

## Sources

- Hugging Face model card, `sensenova/SenseNova-Decision-4B` (readme, limits, licence, stats), checked 2026-12-25: https://huggingface.co/sensenova/SenseNova-Decision-4B
- Hugging Face API records for the BF16, Q8 and Q4 repos (dates, downloads, likes): https://huggingface.co/api/models/sensenova/SenseNova-Decision-4B · https://huggingface.co/sensenova/SenseNova-Decision-4B-GGUF-Q8 · https://huggingface.co/sensenova/SenseNova-Decision-4B-GGUF-Q4
- Official benchmark charts (Vision Public, Text Public) from the model card assets: https://huggingface.co/sensenova/SenseNova-Decision-4B/blob/main/assets/benchmarks/vision-public-en.svg
- SenseTime press release, "SenseTime Open-Sources SenseNova Decision 4B" (latency, quantized memory, API price), dated 2026-12-23: https://www.sensetime.com/en/news/sensenova-decision-4b-open-source-20261224-1515
- GitHub repository `OpenSenseNova/SenseNova-Decision` (stars, licence, inference code), checked 2026-12-25: https://github.com/OpenSenseNova/SenseNova-Decision
- Poixe AI model list (188 IDs) and `price_v2` feed, checked 2026-12-25: https://api.poixe.com/v1/models · https://poixe.com/pricing
