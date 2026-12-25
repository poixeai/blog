---
title: "MOBIUS-1: a free decision API that answers yes/no instead of writing tokens (open weights, December 2026)"
pubDatetime: 2026-12-25T12:10:00Z
modDatetime: 2026-12-25T12:10:00Z
description: "vLLM Semantic Router released MOBIUS-1 on December 24, 2026: a 30B decision model with Apache-2.0 weights and a free hosted API. It scores 95.14% on Decision Bench bench-v4, returns 0 output tokens, and answers up to 2,048 questions about one input in a single read. Endpoint, curl, limits and the catches."
tags: [mobius-1, decision-model, api-gateway, open-weights, vllm]
draft: false
ogImage: "../../../assets/images/blog/mobius-1-decision-api-cover.jpg"
---

![MOBIUS-1 official title card: One read. Every decision.](../../../assets/images/blog/mobius-1-decision-api-cover.jpg)

*MOBIUS-1's launch card, vllm-sr.ai blog, 24 December 2026.*

Most "LLM API" calls still pay for a paragraph of text when all the system needed was a yes, a no, or a label. **MOBIUS-1** is the newest attempt to price that work honestly: a 30B decision model published on **December 24, 2026** by the vLLM Semantic Router team, with **Apache-2.0 weights in BF16, FP8 and INT4** and a **free hosted API**. Its API returns typed answers and `output_tokens: 0`.

## What a decision model is (and isn't)

A decision model reads the input once and answers *typed questions* about it, each with a probability. It does not write prose, it does not do multi-turn chat, and it cannot be told "explain your reasoning". Ask it which team should handle a ticket or whether a claim is supported by a source, and you get a structured answer with a confidence score.

MOBIUS-1 answers nine question types in one request: **choice, yes/no (`noul`), score, extract, span, verify, relation (96 types), box and track**. The last four of those are what the launch post calls the six extensions — extract, span, verify, relation, box, track — layered on a frozen core, so adding them does not change the core answers. Inputs can be text, JSON, images, video and PDFs.

The economics work because of the output side. The official example in the launch post reads 490 input tokens and bills **0 output tokens**. Google's paid equal, Gemini Decision 2, is listed at **$0.10 per 1M input tokens with output priced "not applicable (0 output tokens)"**, text/image/video/audio/PDF all at the same rate, with a free tier for prototyping.

## The benchmark and the price

![Decision Bench bench-v4 leaderboard, 24 December 2026](../../../assets/images/blog/mobius-1-decision-api-2.png)

*Decision Bench bench-v4 on 24 December 2026 (vllm-sr.ai). The axis starts at 94%, so the gaps are smaller than the bars look.*

| Model | Decision Bench bench-v4 | Open weights | Price |
|---|---|---|---|
| MOBIUS-1 (30B) | 95.14% (1,019 / 1,071), rank 1 of 62 | yes, Apache-2.0 | free hosted API, or self-host |
| Microsoft-Decision-1.1 | 94.96% | no | not published here |
| Gemini Decision 2 | 94.58% | no | $0.10 / 1M input, 0 output, free tier |
| GPT-6 Luna Decisions API | listed on the board, no core extensions | no | $0.10 / 1M input per third-party comparison |

The catch on that table: Decision Bench is a single benchmark, run through MOBIUS's own public API by its authors, and the axis above 94% exaggerates the spread. Three full runs returned identical answers per the post, which says more about determinism than about general quality.

Through **Poixe AI** you cannot call MOBIUS-1 or Gemini Decision 2 today: `/v1/models` returned **188 model IDs on 2026-12-25** and none of them is a decision model. Chat models there are billed at the vendor's official price minus 20% (8.0 折), for example `claude-opus-5-6` at $3.20 / $16 per 1M tokens — useful if you need generation, not if you need a label.

## How to call the free API

The hosted System One endpoint takes your key, a `state`, and a map of `questions`:

```bash
curl https://app.vllm-sr.ai/v1/systemone \
  -H "Authorization: Bearer $VLLM_SR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model": "vllm-sr/mobius-1",
       "state": "I was charged twice for order A-58213 and need the duplicate refunded today.",
       "questions": {
         "team":  {"type": "choice", "instructions": "Which team should handle this ticket?",
                   "criteria": {"billing": "Payments and refunds", "tech": "Bugs and outages"}},
         "order": {"type": "extract", "instructions": "The order number"}}}'
```

The response carries `answers.team.choice = "billing"` with `confidence` around 0.998, `answers.order.value = "A-58213"` with the character span, and `usage: {input_tokens: 490, output_tokens: 0}`. `POST /v1/decisions` is the same endpoint. A free key comes from `app.vllm-sr.ai/keys`; the interactive Space needs no key at all.

## Limits and the honest catches

From `https://app.vllm-sr.ai/api/info`, checked on 2026-12-25:

- **Per-key budgets:** 20 requests/min, 60,000 input tokens/min, max concurrency 2. Daily quota: 756,000 requests and 648M tokens.
- **Questions per request:** the live API reports `max_questions: 2048` for `vllm-sr/mobius-1`, while the launch post advertises 4,096. Plan for 2,048.
- **Input caps:** 1 video up to 60 seconds and 32 MB, 64 images, 128,000 input characters.
- **Logging is on:** `/api/info` returns `"logging": {"enabled": true}`. Do not send customer PII to the free tier.
- **Extra keys don't buy capacity:** keys created from the same network address share the per-network budgets.
- **It refuses instead of guessing:** refusals return HTTP codes with reasons, and a 504 timeout still consumes estimated tokens.

Latency from the launch post (2,000-token text, FP8, one AMD Instinct MI325X): 107 ms for one question, 132 ms for eight, 542 ms for 128, 2.7 s for 1,024. That is the whole pitch — the input is encoded once and every question is a short block appended to it.

## Where it actually earns its place

Good fits are routing (which model, which tool, or stay quiet), ticket triage, RAG faithfulness checks, and PII masking before a request leaves your network — the same list the vLLM Semantic Router already wires into its guards and selectors. Bad fits are anything that needs a sentence back: summarising, writing, or a chain of explanation. If you already pay Gemini Decision 2 $0.10 per million input tokens, self-hosting a 30B model trades token fees for GPU time; if you just want the free hosted quota, accept the 20 requests/min ceiling and the logging.

## TL;DR

- MOBIUS-1 (Dec 24, 2026): 30B decision model, Apache-2.0 weights, free hosted API at `https://app.vllm-sr.ai/v1/systemone`.
- 95.14% on Decision Bench bench-v4, first of 62; 0 output tokens; 20 req/min and 60k input tokens/min per key.
- Gemini Decision 2 is the paid comparison at $0.10 / 1M input. Neither is on Poixe AI's 188-model list as of 2026-12-25.

## Sources

- [MOBIUS 1.0: one read, every decision](https://vllm-sr.ai/blog/mobius-1-0-one-read-every-decision) (vLLM Semantic Router blog, 24 December 2026): model size, licenses, benchmarks, latency, curl example, response sample
- [vllm-sr/mobius-1 on Hugging Face](https://huggingface.co/vllm-sr/mobius-1) (model card, read 25 December 2026)
- [System One overview](https://vllm-sr.ai/docs/system-one/overview/) (question types, where decisions are used)
- `https://app.vllm-sr.ai/api/info` (rate limits, per-request caps, logging flag, read 25 December 2026)
- [Gemini Developer API pricing — Gemini Decision 2](https://aistudio.google.com/docs/pricing) (read 25 December 2026)
- `https://api.poixe.com/v1/models` (188 IDs, read 25 December 2026) and [Poixe AI docs — Model Pricing](https://docs.poixe.com/en/docs/models-pricing/pricing)
