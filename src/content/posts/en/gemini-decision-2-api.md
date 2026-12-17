---
title: "Gemini Decision 2: a model that returns probabilities, not text, at $0.10 per 1M input"
pubDatetime: 2026-12-17T05:45:00Z
modDatetime: 2026-12-17T05:45:00Z
description: "Google's Gemini Decision 2 (Dec 15, 2026) scores yes/no, multiple-choice and rubric questions in one call with 0 output tokens: $0.10 per 1M input, 262K context, 120-170 ms latency, 79 on the Decision Index."
tags: [gemini, model-release, decisions-api, ai-trends]
draft: false
ogImage: "../../../assets/images/blog/gemini-decision-2-cover.png"
---

![Gemini Decision 2 official key art](../../../assets/images/blog/gemini-decision-2-cover.png)

*Google's launch art for Gemini Decision 2. Source: blog.google, 2026-12-15.*

Most model launches brag about writing longer, better prose. Gemini Decision 2, released **December 15, 2026**, does the opposite: it **generates zero text tokens** and bills at **$0.10 per 1M input tokens** with **$0 output**. You give it any input — text, image, audio, video or PDF — plus a set of typed questions, and it returns a probability for each answer.

Google says the Decisions API has already scored **more than 30 billion decisions** in the month since launch, and that YouTube and Google Shopping use it to score content-quality signals and pick offers. Whether or not you plan to call it, the design is worth understanding: it is a bet that a lot of "LLM work" is really classification wearing a chat costume.

## What it actually returns

One request carries one shared input plus up to **1,000 independent questions**. Questions do not attend to each other, and the shared input is billed once per request:

| Question type | What it answers | What comes back |
|---|---|---|
| `noul` | Yes/no: does a statement hold? | `noul` probability from 0 to 1, plus `confidence` |
| `choice` | Pick one from 2 to 255 options | `choice`, `probabilities`, `confidence` |
| `score` | Rate input against ordered rubric levels | `score`, `probabilities`, `legend`, `confidence` |

Context is **262,144 tokens** and Google quotes end-to-end API latency of **120–170 ms**. The model card is blunt about what it cannot do: no text generation, no function calling, no structured outputs, no thinking, no batch, no caching, no search grounding. It runs on Google-hosted infrastructure only.

![Google's benchmark comparison table for Gemini Decision 2](../../../assets/images/blog/gemini-decision-2-table.webp)

*Google's published comparison table for Gemini Decision 2 (accuracy unless noted). Source: blog.google, 2026-12-15.*

## Benchmarks and price

On Artificial Analysis' Decision Index, Gemini Decision 2 scores **79**, up 13 points from Decision 1 and tied for the top spot; the median is 68. Google's own table leads 9 of 12 rows, including MMMU-Pro (70.9%), LongBench v2 (64.0%) and Video-MME (84.0%), while losing three narrow ones: RewardBench 2 (84.0 vs Liquid's 85.5), When2Call (91.8 vs 92.9) and Amazon ESCI (61.6 vs Perplexity's 62.8).

Price per 1M input tokens, as compiled in MarkTechPost's comparison from the vendors' docs and Artificial Analysis:

| Model | Input / 1M | Output / 1M | Access | AA Decision Index |
|---|---|---|---|---|
| Gemini Decision 2 | $0.10 | $0 | Hosted API | 79 |
| GLiDE v1.3 | $0.04 | — | Hosted API | 79 |
| Liquid d1.3-ultra | $0.042 | — | Hosted API | 76 |
| Perplexity Decider v1.3 | $0.02 | — | API + open weights | 70 |
| TypeSafe Jev 1.14 | $0.042 | — | Hosted API | 66 |

The catch is volume economics. Artificial Analysis pegs Gemini Decision 2 at about **$341 per 1M benchmark tasks**, against a $137 median, because each task sends more input tokens. Vendors like Perplexity and Liquid advertise $0.02–$0.042 per 1M input tokens. If your payload is large and repeated, the cheapest input price is not automatically the cheapest bill.

## How to call it

The Decisions API is live in Google AI Studio through the `v1beta` SDK and in public preview through Gemini for business:

```python
from google import genai

client = genai.Client(http_options={"api_version": "v1beta"})
result = client.decisions.create(
    model="gemini-decision-2",
    input="The blue mug I ordered on Monday arrived cracked on Wednesday.",
    questions={
        "is_damaged": {
            "type": "noul",
            "instructions": "Did the item arrive damaged?",
        },
    },
)
answer = result.answers["is_damaged"]
print(f"P(yes)={answer.noul:.2f} confidence={answer.confidence:.2f}")
```

A free tier covers prototyping, but Google states that free-tier data may be used to improve its products. If you are migrating, MarkTechPost's coverage flags one migration detail worth repeating: Decision 2 widens `noul` probabilities across the full 0-to-1 range and uses spread-aware confidence for rubric scoring, so Decision 1 thresholds often need retuning rather than copying.

## Is it available on aggregators?

Google lists launch integrations across OpenRouter, LangChain, Vercel, LiteLLM, Pydantic AI, Pipecat, LiveKit and OpenCode. On **December 17** the Poixe AI catalog (`/v1/models`, 186 models) did not include any decision-series model, so calling Gemini Decision 2 means going through Google's own API for now.

If what you need is text generation — writing code, chatting, translating — that is still what the 186-model aggregator catalog is built for, and the same catalog's 106 free models cover most smoke tests before a $5 top-up at the 8.0 折 rate.

## TL;DR

- **Gemini Decision 2** shipped **December 15, 2026**: a multimodal decision model that returns probabilities for typed questions instead of generating text.
- Pricing is **$0.10 per 1M input tokens, $0 output**, with a 262,144-token shared context and up to 1,000 questions per request.
- **79 on the Decision Index** (tied for first, median 68), with 120–170 ms end-to-end latency.
- It cannot generate text or call tools, and at about $341 per 1M benchmark tasks it is not the cheapest decision model per task — cheap input tokens, larger payloads.
- Not in Poixe AI's 186-model list as of December 17; reach it through Google AI Studio / the Decisions API.

## Sources

- Google: Gemini Decision 2, a frontier decision model (2026-12-15): https://blog.google/innovation-and-ai/models-and-research/gemini-models/gemini-decision-2/
- Gemini Decision 2 model page (context, capabilities, pricing): https://aistudio.google.com/docs/models/gemini-decision-2
- Gemini Decisions API docs (question types, code sample): https://aistudio.google.com/docs/decisions-api
- Artificial Analysis Decision Index (cost per 1M tasks): https://artificialanalysis.ai/decision-models/gemini-decision-2
- MarkTechPost coverage (benchmarks, competitor table, migration note): https://www.marktechpost.com/2026/12/16/google-gemini-decision-2-multimodal-decision-model/
- Poixe AI model list (`/v1/models`, 186 models, checked 2026-12-17): https://api.poixe.com/v1/models
- Poixe AI pricing and free models: https://poixe.com/pricing · https://poixe.com/products/free
