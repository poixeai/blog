---
title: "Inference Cooperative: a member-governed AI API with $5 dues, a $15 monthly credit and open-weight models only"
pubDatetime: 2026-12-25T21:10:00Z
modDatetime: 2026-12-25T21:10:00Z
description: "Inference Cooperative (inference.coop) hit Hacker News on 25 December 2026. Members pay sliding-scale dues from $5/month and get a $15 monthly credit shared by chat and an OpenAI-compatible API at gateway.inference.coop/v1. What it costs, which models, how private it really is, and where it fails next to a pay-as-you-go gateway."
tags: [inference-cooperative, api-gateway, open-weights, privacy, pricing]
draft: false
ogImage: "../../../assets/images/blog/inference-cooperative-api-cover.jpg"
---

![Inference Cooperative homepage: $5 sliding-scale dues, $15 monthly credit, chat and API, 26 December 2026](../../../assets/images/blog/inference-cooperative-api-cover.jpg)

*inference.coop homepage (screenshot 26 December 2026): sliding-scale dues from $5/month, the same $15 monthly credit for every member, one vote.*

On 25 December a site called **Inference Cooperative** reached 73 points on Hacker News with the pitch "AI under users' control". It is not another OpenRouter clone. It is a co-op: members pay dues on a sliding scale, get one shared monthly credit for chat and API, and vote on how the thing is run.

Here is what the docs actually promise, what it costs, and where it will not fit.

## What it is

The co-op launched in September 2026 and grew out of Metagov's "Collective Governance for AI" research. It was founded by **Nathan Schneider** (who co-founded Social.coop and Start.coop, and teaches media studies at CU Boulder), is fiscally sponsored by the nonprofit Metagov, and handles dues through Open Collective. Members adopted a first charter in October 2026, with a commitment to redesign governance once membership passes 250. openDemocracy covered it on 11 December 2026.

The product is deliberately small: a chat, an OpenAI-compatible API gateway, a member dashboard, a Matrix server and a forum.

## The money: dues, allowance, packs

| Item | Detail |
|---|---|
| Membership dues | Sliding scale, **from $5/month**, paid via Open Collective; you pick the amount |
| Monthly allowance | **$15 of usage credit every month**, identical for all members, shared between chat and API; resets on your join day |
| Credit packs | One-off top-ups; never expire, carry over month to month, only used after the allowance |
| If dues stop | Reminder email → 7 days grace with unchanged access → access pauses, but account, data, API keys and unspent credits are kept |
| Guest access | Members can give a friend $2 of credit and 60 days |
| What you pay | "Usage credits are priced at what the co-op pays providers"; dues above usage cover co-op expenses |

Two honest readings of that table. First, $15 of credit for $5 of dues is not a 3x discount forever — the co-op says credits are billed at its own provider cost, and that the scale will have to change as usage grows (members will decide how). Second, this is a **subscription**, not pay-as-you-go: if you use $2 of API a month you still pay at least $5.

![Inference Cooperative docs: membership dues, the monthly allowance and what happens when dues stop, 26 December 2026](../../../assets/images/blog/inference-cooperative-api-2.jpg)

*The pricing page in the docs: $5/month minimum dues, $15 monthly credit, seven-day grace period.*

## The API

- Base URL: `https://gateway.inference.coop/v1`
- Auth: bearer key (`sk-…`), created in the Member Dashboard
- Shape: OpenAI chat completions — any OpenAI-compatible client works
- Aliases: `deepseek-flash-green`, `glm-flash-green`, `deepseek-flash-tee`, `glm-tee` (stable names the co-op re-points when a provider swaps models)

There are two extras beyond chat. `POST /v1/systemone` (Metis, GreenPT) and `POST /v1/systemone/regolo` (Clef-Flash, Regolo) are decision models that take a state plus typed questions and return probabilities; they are billed on input tokens only (€0.12 and €0.15 per 1M) and are **not** reachable through an OpenAI SDK's `chat.completions`. Embeddings live on `/v1/embeddings`, image generation on `/v1/images/generations` (`regolo/qwen-image`).

## Models and the numbers behind the credit

Every model is an open-weight one, served by one of three providers: **Tinfoil** (hardware enclaves / TEE, end-to-end encryption, remote attestation), **GreenPT** (EU, policy-based privacy, 100% renewable), **Regolo** (Italy, policy plus zero data retention, 100% renewable). Prices per 1M tokens, input / output / cached:

| Model | Provider | Price |
|---|---|---|
| `greenpt/deepseek-v4.1-flash` | GreenPT | €0.36 / €1.45 / €0.04 |
| `tinfoil/deepseek-v4-1-flash` | Tinfoil (TEE) | $0.60 / $1.45 / $0.01 |
| `greenpt/glm-5.3-flash` | GreenPT | €0.11 / €0.44 / €0.022 |
| `greenpt/glm-5.3` | GreenPT | €1.10 / €4.40 / €0.275 |
| `tinfoil/glm-5.3` | Tinfoil (TEE) | $1.80 / $5.75 / $0.45 |
| `greenpt/kimi-k3.1-pro` | GreenPT | €2.16 / €10.80 / €0.24 |
| `tinfoil/gpt-oss-120b` | Tinfoil (TEE) | $0.15 / $0.60 / — |
| `regolo/gemma4-31b` | Regolo | €0.40 / €0.60 / — |

At `tinfoil/deepseek-v4-1-flash` rates, $15 of credit is roughly 25M input tokens or 10.3M output tokens. EUR prices are converted to USD at the ECB daily rate, so the dollar cost moves with the exchange rate.

On privacy the docs are more precise than most vendors: the API path stores usage records only (model, token counts, cost, which key) and no prompts or responses; the chat app does save conversations. Protection beyond that depends on the provider — TEE is architectural, GreenPT is a policy promise, Regolo adds zero-data-retention.

## Where it does not fit

- **Not Anthropic-compatible.** The docs are explicit: pick "OpenAI compatible" as the API type, *not* "Anthropic" or "Responses". Claude Code speaks Anthropic's Messages API, so you would need a shim in front of it.
- **No server-side tools.** Same class of limitation as any self-hosted stack: hosted tools are not part of the deal.
- **Small catalogue.** About a dozen chat models, all open weights. No Claude, GPT-6 or Gemini flagship.
- **No independent benchmarks.** Nobody has published throughput or quality numbers for the gateway yet; treat the $15 promise as an allowance, not a performance claim.
- **We have not bought a key** for this article — everything above comes from the co-op's own docs, pricing page and charter, checked 26 December 2026.

## Head to head with a pay-as-you-go gateway

| | Inference Cooperative | Poixe AI |
|---|---|---|
| Payment model | Dues from $5/month → $15 monthly credit | Top-up from $5, pay as you go |
| Protocol | OpenAI-compatible only | OpenAI `/v1`, Anthropic `https://api.poixe.com` (no `/v1`), Gemini native |
| Claude Code | needs a shim | works directly |
| Catalogue | ~12 open-weight chat models | 188 model ids, ~106 free (checked 26 Dec 2026) |
| Price | at co-op cost, EUR/USD conversion | list price × 0.8 — e.g. `claude-sonnet-5-6` and open models on one bill |
| Distinctive bit | one member one vote, TEE and renewable routes | breadth, Anthropic entry, discount and free tier |

The co-op is the better answer if you care where the compute runs and who governs it, and you mostly use open-weight models. If you need Claude or Gemini tiers, an Anthropic-protocol entry, or you would rather not pay $5 for a month you barely use, a hosted gateway is still the practical choice — and the two can coexist: many people keep an OpenAI-compatible tool pointed at whichever one is cheaper for that week.

## Sources

- [Inference Cooperative homepage](https://inference.coop/)
- [Docs: API access](https://docs.inference.coop/guides/api-access/) · [Pricing](https://docs.inference.coop/guides/pricing/) · [Models](https://docs.inference.coop/guides/models/) · [Background](https://docs.inference.coop/background/)
- [Hacker News, 25 December 2026: "Inference Cooperative is AI under users' control"](https://news.ycombinator.com/front?day=2026-12-25)
- [openDemocracy, 11 December 2026: "Can co-ops save AI from our tech overlords?"](https://www.opendemocracy.net/bedroom-datacentres-chinese-models-can-co-ops-save-ai-from-our-tech-overlords/)
- [Poixe AI pricing](https://poixe.com/pricing) · [Poixe docs](https://docs.poixe.com) · `https://api.poixe.com/v1/models` (26 December 2026)
