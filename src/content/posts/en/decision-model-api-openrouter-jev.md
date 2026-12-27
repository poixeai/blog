---
title: "Decision model API on OpenRouter: Jev at $0.021/1M, 47 models, and typed answers instead of text (2026)"
pubDatetime: 2026-12-27T23:15:00Z
modDatetime: 2026-12-27T23:15:00Z
description: "A decision model API returns a probability and a label instead of prose, and bills 0 output tokens. OpenRouter's Decisions tab shows 47 models from $0.004 per 1M input; TypeSafe's Jev 1.16 is $0.021/1M with a 50% badge; Google's gemini-decision-2 is $0.10/1M. Endpoints, request shape, free ones, and what Poixe actually serves."
tags: [decision-model, api-gateway, openrouter, gemini, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/decision-model-api-openrouter-cover.png"
---

![OpenRouter's Models directory filtered to Decisions: 47 models, with Jev 1.16 at $0.021/M input, SubQ Snap 1.3 at $0.02/M, LangChain raven-1 free, and Levanto Sage2 as the one model with a $1/M output price](../../../assets/images/blog/decision-model-api-openrouter-cover.png)

*A screenshot of openrouter.ai/models?output_modalities=decisions, taken 2026-12-28.*

Most of what you pay an LLM for ends in parsing. You ask "is this ticket billing or technical?", the model writes a friendly paragraph, and your code runs a regex. A decision model API deletes that step: you send state plus typed questions, and you get back labels and calibrated probabilities with **zero output tokens**, so output billing is literally $0.

There are now two places to call that shape: Google's Decisions API (`gemini-decision-1` / `gemini-decision-2`) and OpenRouter's Decisions API, which fronts 47 decision models from 20 makers on one endpoint. Here is what each costs, how the request looks, and what a relay like Poixe does (and does not) support — tested on December 28, 2026.

## What a decision model returns

Instead of text, you get one typed answer per question:

| Question type | Asks | Returns |
|---|---|---|
| `noul` (yes/no) | Does this condition hold? | a probability from 0 to 1, plus confidence |
| `choice` | Which option from a fixed list? | the picked option, per-option probabilities, confidence |
| `score` | Rate against an ordered rubric | expected score, per-level probabilities, confidence |
| `box` (Jev only) | Where is this object in the image? | four edges as fractions of width/height, confidence |

No reasoning trace, no explanation. Google's docs frame it as "generative models produce text for people to read; when your code needs a judgment to branch on, generating and parsing text adds latency and brittle parsing logic." Fair.

## The pricing, model by model

OpenRouter's model directory currently shows **Decisions 47** (the site's own count) with prices from **$0.004 to $0.24 per 1M input tokens**. The models API filtered by `output_modalities=decisions` returned **56 entries** on 2026-12-28 — 42 distinct models, 9 `~` aliases, and `:free` twins. A sample of the ladder:

| Model | Input / 1M | Output / 1M | Context |
|---|---|---|---|
| `celeris/celeris-1.1-decision` | $0.004 | $0 | 131K |
| `perplexity/pplx-decider-v1.2` | $0.02 | $0 | 262K |
| `liquid/d1.3` | $0.02 | $0 | 65K |
| `typesafe/jev-1.16` | **$0.021** (50% off badge) | $0 | 262K |
| `nvidia/nemotron-3.5-decision-8b` | $0.042 | $0 | 131K |
| `upstage/solar-decide` | $0.05 | $0 | 524K |
| `google/gemini-decision-2` | $0.10 | $0 | 262K |
| `openai/gpt-6-luna-decisions` | $0.10 | $0 | 1.05M |
| `cloudflare/clef-2` | $0.24 | $0 | 65K |
| `levanto/sage2` | $0.10 | **$1.00** | 32K |

Every row bills output at $0 except Levanto's Sage2, which is the one decision model that charges for output. On Google's side, [gemini-decision-2 and gemini-decision-1](https://aistudio.google.com/docs/models/gemini-decision-2) both list **$0.10 per 1M input**, free of charge on the free tier (where Google may use your content to improve its products), with a 262,144-token input limit and up to 1,000 questions per request.

**The free ones** (zero input price in the catalog on 2026-12-28): `langchain/raven-1:free` (5M context), `perplexity/pplx-decider-flash-v1.3:free`, `perplexity/pplx-decider-v1.3:free`, `antdigital/lingdt-decision-fast-1.0:free`, `parallel/decisions-fast`, and `respan/span-01-lite`. That is six distinct free models across nine zero-priced entries once aliases are counted.

## The two endpoints, and why your chat client won't work

**Google** exposes decisions only on `v1beta` through its own client call — `client.decisions.create(model="gemini-decision-2", input=..., questions={...})`. The docs are explicit: general-purpose Gemini text models are not supported on this route, questions are text-only, and the API has no context caching, no Batch API, no Flex and no Priority inference. Safety blocks come back as HTTP 400 with a `code` such as `safety` or `image_safety`.

**OpenRouter** takes plain HTTP:

```bash
curl https://openrouter.ai/api/v1/decisions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $OPENROUTER_API_KEY" \
  -d '{
    "model": "typesafe/jev-1.16",
    "state": "Customer: my invoice was charged twice.",
    "questions": {
      "is_billing": {"type": "noul", "instructions": "Is this a billing issue?"},
      "queue": {"type": "choice", "instructions": "Which queue?",
                "criteria": {"billing": "Payments", "technical": "Product bugs"}}
    }
  }'
```

Three request fields: `model`, `state` (string, object, or array), `questions` (a map, at least one). The same key also answers at `/api/v1/systemone` if you point the TypeSafe SDK at it. What it is **not**: a chat completion. The Decision models do not appear where an OpenAI-style `chat/completions` client looks, and Jev is explicitly documented as "not a drop-in replacement for a chat model" — it replaces the prompt-and-parse step, not the conversation.

## What it costs per thousand items

Say you classify 1,000 support tickets at 400 input tokens each (400K input tokens, no output billing):

| Route | Math | Cost per 1,000 tickets |
|---|---|---|
| `celeris/celeris-1.1-decision` | 0.4M × $0.004 | $0.0016 |
| `typesafe/jev-1.16` | 0.4M × $0.021 (+5.5% card fee) | $0.0084 (~$0.0089) |
| `gemini-decision-2` paid tier | 0.4M × $0.10 | $0.04 (free tier: $0) |
| Chat model, e.g. `gpt-6-luna` at Poixe 8.0 折 ($0.08/$0.40) | 0.4M in + 20K out | $0.04 |

At this volume the decision route is 4–5x cheaper than a cheap chat model, and the API returns a probability instead of a sentence you have to parse. Ask 50 questions in one request and Google still bills the shared input once — but each question adds its own instructions and criteria tokens, so long rubrics cost more than one-line questions.

![TypeSafe: Jev 1.16 on OpenRouter: $0.021 / $0 per 1M, 50% off badge, 262K context, released Dec 16, 2026](../../../assets/images/blog/decision-model-api-openrouter-2.png)

*The Jev 1.16 model page on OpenRouter, 2026-12-28. The 50% badge is doing the work here — 1.13 and 1.14 still list $0.042/1M.*

## What Poixe serves today: none of it

We checked the live gateway on 2026-12-28 at 07:11 CST:

- `GET /v1/models` returns **188 ids**, and none of them is a decision model — no `gemini-decision-*`, no `typesafe/*`, no `*-decisions`.
- `POST /v1/decisions` → **404 page not found**.
- `typesafe/jev-1.16`, `gemini-decision-1`, `gemini-decision-2` sent to `POST /v1/chat/completions` → **400 "The model you requested is unknown"**.

So the decision-model route is an OpenRouter or Google-direct purchase, not a Poixe one. If you use Poixe as your main relay, you can still get typed output the ordinary way — `response_format` with a JSON schema on a chat model — but you will pay output tokens for the label and you will not get a calibrated probability field. For the chat models that do sit behind Poixe, the pricing catalog is at [poixe.com/pricing](https://poixe.com/pricing), top-ups start at $5, and list prices carry the standard 8.0 折.

## The catches worth knowing before you switch

1. **`box` questions are Jev-only.** TypeSafe's docs say Jev 1.13 rejects `box` with a 400; you need `typesafe/jev-1.14` or newer. It's also the only decision model documented to support image questions of that kind.
2. **Long-context mode is slower and less accurate by TypeSafe's own description.** Requests over roughly 32KB of text, and every image request, run in that mode.
3. **Probabilities differ per model.** The docs warn that thresholds need to be re-picked for each decision model you try — a 0.8 cut-off on one is not the same policy on another.
4. **Google's Decision 2 has a batch-packing quirk:** adding or removing sibling questions in a multi-question request can shift numbers slightly. The model never sees question keys, so the whole question must live in `instructions`.
5. **Check the promo price.** Jev 1.16 was listed at $0.021 with a 50% off badge while older builds list $0.042. If a discount lapses, your per-ticket math changes 2x overnight — read the model page, not last month's blog post.
6. **OpenRouter's card fee is separate from model price.** The catalog carries no per-token markup over the provider, but top-ups by card add 5.5%, which is why the Jev row above doesn't come out to exactly $0.0084.

## Sources

- OpenRouter, Models directory filtered to Decisions (read 2026-12-28): https://openrouter.ai/models?output_modalities=decisions
- OpenRouter, Jev documentation and Decisions API fields (read 2026-12-28): https://openrouter.ai/docs/guides/community/jev
- OpenRouter, TypeSafe: Jev 1.16 model page — $0.021/M input, $0/M output, 262K context, released Dec 16, 2026 (read 2026-12-28): https://openrouter.ai/typesafe/jev-1.16
- OpenRouter models API, output_modalities=decisions — 56 entries pulled 2026-12-28: https://openrouter.ai/api/v1/models?output_modalities=decisions
- Google AI Studio, Decisions API (v1beta, 0 output tokens, question types, limits): https://aistudio.google.com/docs/decisions
- Google AI Studio, Gemini Decision 2 model page and pricing — $0.10/1M input, 262,144 input, up to 1,000 questions (read 2026-12-28): https://aistudio.google.com/docs/models/gemini-decision-2
- Poixe AI live model list (188 ids, 2026-12-28) and price table: https://api.poixe.com/v1/models · https://poixe.com/pricing
