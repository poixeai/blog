---
title: "Free LLM API with no signup and no key: 6 endpoints we actually called (December 2026)"
pubDatetime: 2026-12-26T00:10:00Z
modDatetime: 2026-12-26T00:10:00Z
description: "We sent real chat completions on 2026-12-26 with no Authorization header, no account and no card. Five of six answered; one 401'd asking for a credit card. Per-IP limits each endpoint reports, where third-party lists disagree with the API, and what disappeared from free tiers this month."
tags: [free-models, api, llm, openai-compatible, testing]
draft: false
ogImage: "../../../assets/images/blog/free-llm-api-no-key-cover.png"
---

![FLM landing page: free, OpenAI-compatible chat completions API, 60 requests/minute, 20K requests/day, 10M tokens/day per IP](../../../assets/images/blog/free-llm-api-no-key-cover.png)

*FLM's landing page, 2026-12-26: one endpoint, no account, limits per IP. Source: [flm.stonech.at](https://flm.stonech.at/).*

A free LLM endpoint that needs no signup and no key is useful for one narrow thing: checking whether an SDK, a proxy or a quick script works before you enter a card anywhere. So on **2026-12-26** we sent the same request — `Reply with exactly: PONG-1226`, `max_tokens: 32` — to six public endpoints from one IP, with **no `Authorization` header and no account at any of them**, and recorded what came back.

Five answered. One listed 34 models without auth and then refused to run any of them.

## The scorecard

Limits are what the endpoint or its own docs reported on 2026-12-26, not what a directory site claims.

| Endpoint | Base URL | Models listed without a key | Limits it reports | Our call |
|---|---|---|---|---|
| FLM | `https://flm.stonech.at/v1` | 1 (`auto`) | 60 req/min, 20k req/day, 10M tokens/day per IP; 65,536 in / 8,192 out | **200**, exact reply; 119 prompt tokens for a 6-word prompt |
| APIsFreeLLM | `https://api.apisfreellm.com/v1` | 1 (`free-ai`) | 10k requests or 10M tokens/day per address, reset 00:00 UTC; 32k context | **200**, exact reply; 740 prompt tokens |
| Free.ai | `https://api.free.ai/v1` | 14 ids | 30k tokens/day after email confirmation (docs call that 5× the anonymous bucket) | **200**, reply OK — but `model` came back as `Qwen/Qwen3-30B-A3B-Instruct` |
| BlockRun | `https://blockrun.ai/api/v1` | 126 ids, 9 flagged free | ~10 req/min, 100/hour per IP (free models, per third-party check) | **200** for `nvidia/nemotron-3.5-lightning`; 32 tokens went into `reasoning_content`, `content` empty |
| GrexLabs | `https://www.grexlabs.in/api/v1` | 304 ids, 30 flagged free | 60 req/min, 100 req/day per IP keyless | **200**, but it ignored the instruction |
| VLM Run | `https://gateway.vlm.run/openai` | 34 ids (19 text-capable) | third party says anonymous access is fine | **401** `model_not_entitled`: "requires a credit card on file" |

## What answered, and how well

**FLM** is the cleanest of the six. One model id (`auto`), an OpenAI-compatible `/v1/chat/completions`, and the limits are printed in the response itself: 60 requests a minute, 20,000 a day, 10 million tokens a day per IP, 64K input, 8K output. It does inject its own system prompt — a 6-word instruction billed 119 prompt tokens — and its page says the model is chosen for you and any `model` you send is ignored. Replying in an OpenAI SDK is a one-line base-URL change.

**APIsFreeLLM** is the same shape with a bigger prompt injection: one id (`free-ai`), 10,000 requests or 10 million tokens per day per address, 32K context, answers up to 16,000 tokens, and the homepage says the server runs a ~35B open-weight uncensored fine-tune. Our reply was correct, and 740 prompt tokens were counted before our 6-word message.

![APIsFreeLLM homepage listing no API key needed, OpenAI-compatible endpoint, 32k token context, 10,000 requests per day](../../../assets/images/blog/free-llm-api-no-key-2.png)

*APIsFreeLLM's homepage, 2026-12-26: "No API key needed", 32k context, 10,000 requests per day. Source: [apisfreellm.com](https://apisfreellm.com/).*

**Free.ai** answered without auth, but the response was honest about something the catalogue isn't: the list labels `auto` as "Qwen4 35B", while the `model` field in the completion said `Qwen/Qwen3-30B-A3B-Instruct`. Its docs say 30,000 tokens/day after you confirm an email, and the site's own copy calls that five times the anonymous daily bucket — i.e. about 6,000 tokens/day. Third-party write-ups describe a 577-model catalogue; `/v1/models` returned 14 ids on the day we checked, all 32,768 context, all priced at 0.

**BlockRun** lists 126 entries and flags 9 as free (`nvidia/nemotron-3-super-120b`, `nemotron-3-ultra-550b`, `nemotron-3.5-lightning`, `minimax-m3.1-flash`, `poolside/laguna-xs-2.1`, `stepfun/step-5-preview`, `thinkingmachines/inkling-2-small` and two more). The free ones answer keyless; the paid ones settle in USDC over x402. Our `nemotron-3.5-lightning` call returned 200 but spent all 32 output tokens on reasoning and returned empty `content` — a reminder that "free" here doesn't mean tuned for a short `max_tokens`.

**GrexLabs** has the widest free catalogue (30 of 304 ids flagged free, including `auto:free`, `deepseek/deepseek-v4:free` and `nvidia/nemotron-3-ultra-550b:free`) and three protocol shapes on one host. Its docs put keyless traffic at 60 requests a minute and 100 per day per IP. Our `auto:free` call returned 200 with an off-topic sentence instead of the requested token — the kind of routing that makes it fine for a curl smoke test and useless for anything you need to predict.

## Where the public lists disagree

- **VLM Run's catalogue is readable, its inference is not.** `GET /openai/models` returned 34 models (19 text-only capable) with no auth, which is why directories list it as keyless. `POST /openai/chat/completions` with the exact same no-key request returned **401**: "Model 'google/gemini-3.5-flash-lite' requires a credit card on file."
- **A directory's model count can be the site's marketing, not the API's.** Free.ai's "577 models" is not what its own `/v1/models` returns today.
- **The model you ask for may not be the model that answers.** Free.ai's label said Qwen4 35B; the completion said Qwen3-30B-A3B.
- **Hidden system prompts eat your free quota.** 119 and 740 prompt tokens for the same six-word request; on a per-token daily cap that's the difference between a few hundred and a few dozen calls.

## What changed in December

A free-tier directory that re-checked providers on 2026-12-22 reported: **Hetzner's Inference API free experiment ended on December 8** and is now billed per token; **Hyperbolic** and **Arli AI** left the free list; **Inception Labs** is listed as shut down; **Cloudflare** retired six older models; and OpenRouter reshuffled its free list again (GLM 5.3 and INTELLECT-4, both ~1M context, came in). New keyless or no-card entries it added: Vaaya (200k tokens/day, but the key needs a GitHub account at least 90 days old), GrexLabs, Plugsky, Hanzo (50 req/day) and OrcaRouter (10 req/min, 50/day).

The pattern across all of them: a free tier today is a per-IP allowance, not a contract. Limits move, models get swapped, and endpoints disappear — Hetzner kept its schedule, but most don't announce one.

## When a keyed free tier is less work

Keyless is great for a smoke test and bad for anything else: no key means no usage history you control, no model guarantee, no support, and every request from your IP (or your whole office NAT) shares one bucket.

If you want a key and a quota table, [Poixe AI](https://poixe.com/pricing) is the other model: **188 model ids** on `/v1/models` on 2026-12-26, about **106 free models** (its free page puts coverage at "57%+"), official list price at 0.8 (20% off) once you pay, and a **$5 minimum top-up**. Its free buckets separate chat models from coding agents — the platform's free page lists big-cup and small-cup chat caps plus CLI2API quotas for Claude Code (Anthropic Messages, 200 req/day) and Codex (Responses, 1,000 req/day), with a 4,000-token input cap per request. That's stricter than FLM's 10 million tokens/day, and it comes with a key, a model list and two protocol endpoints: `https://api.poixe.com/v1` for OpenAI-compatible clients, `https://api.poixe.com` for Anthropic Messages. Use the keyless ones to test the wiring; use a keyed tier when you need the same model to answer tomorrow.

## Sources

- FLM landing page and `/v1/models` rate-limit fields (60/min, 20k/day, 10M tokens/day, 64K in, 8K out), checked 2026-12-26: https://flm.stonech.at/ · https://flm.stonech.at/v1/models
- APIsFreeLLM homepage and `/v1/models` (10,000 requests or 10M tokens/day per address): https://apisfreellm.com/ · https://api.apisfreellm.com/v1/models
- Free.ai docs (30,000 tokens/day after email confirmation; anonymous bucket is 1/5 of that): https://free.ai/docs/
- BlockRun `/v1/models` (126 entries, 9 flagged free), checked 2026-12-26: https://blockrun.ai/api/v1/models
- GrexLabs docs (keyless 60/min, 100/day per IP) and `/api/v1/models` (304 ids, 30 free): https://www.grexlabs.in/docs · https://www.grexlabs.in/api/v1/models
- VLM Run gateway `/openai/models` (34 ids) and the 401 on chat completions, checked 2026-12-26: https://gateway.vlm.run/openai/models
- free-llm.com, "Free LLM APIs in December 2026: What Changed" (checked 2026-12-22): https://free-llm.com/guides/free-llm-apis-december-2026-what-changed
- dev.to, "8 No-Signup, No-Key Free LLM APIs Tested (Late 2026)" (third-party limits and 577-model claim): https://dev.to/kiyoru365/8-no-signup-no-key-free-llm-apis-tested-late-2026-live-http-200-benchmarks-rate-limits-and-3ipo
- Poixe AI free tier and pricing: https://poixe.com/products/free · https://poixe.com/pricing · https://api.poixe.com/v1/models
