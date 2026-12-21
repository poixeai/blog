---
title: "GLM 5.4 API pricing in 2026: $1.40/$4.40 on Z.ai, the same rate on Amazon Bedrock, and what the Loop Transformer actually changes"
pubDatetime: 2026-12-21T19:22:00Z
modDatetime: 2026-12-21T19:22:00Z
description: "Z.ai prices GLM 5.4 at $1.40 per million input and $4.40 per million output ($0.26 cached), the same rate as GLM 5.3. Amazon Bedrock added the model on December 4 and published an OpenAI-compatible walkthrough on December 18, with two cross-region price tiers and an eligibility gate. Full price table across Z.ai, Bedrock, Mistral and OpenRouter, model IDs, and the catches."
tags: [glm-5-4, z-ai, api-pricing, amazon-bedrock, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/glm-5-4-api-pricing-cover.jpg"
---

![Z.ai official GLM-5.4 LOOP key visual](../../../assets/images/blog/glm-5-4-api-pricing-cover.jpg)

*Z.ai's official GLM-5.4 "LOOP" artwork, the og:image from z.ai/blog/glm-5.4 (downloaded 2026-12-22).*

**GLM 5.4** is Z.ai's first flagship built on a "Loop Transformer", and the pricing is deliberately boring: **$1.40 per million input tokens, $4.40 per million output tokens, $0.26 for cached input** — exactly the GLM 5.3 rate card. What changed in December is where you can buy it. Amazon Bedrock's model card lists a launch date of **December 4, 2026**, and AWS published the "Introducing GLM 5.4 on Amazon Bedrock" post on **December 18** with Chat Completions, Responses and OpenCode examples.

Here is the price table across every official route we could verify on **December 22, 2026**, plus what the Loop Transformer does, the model IDs, and the catches that the headline price hides.

## GLM 5.4 API pricing, four routes

| Route | Input / 1M | Output / 1M | Cached input | Cache write | Notes |
|---|---|---|---|---|---|
| Z.ai API (`glm-5.4`) | $1.40 | $4.40 | $0.26 | Cached input storage free for a limited time | Same as GLM-5.3; 1M context |
| Amazon Bedrock — Global CRIS (`global.zai.glm-5.4`) | $1.40 | $4.40 | $0.26 | $1.75 (30 min) | Standard tier; cross-Region only |
| Amazon Bedrock — US CRIS (`us.zai.glm-5.4`) | $1.54 | $4.84 | $0.286 | $1.925 (30 min) | US inference routing |
| Mistral Cloud (`zai-glm-5-4`) | $1.40 | $4.40 | $0.14 | — | EU-hosted since Dec 2 |
| OpenRouter (`z-ai/glm-5.4`) | $1.20 (Prime Intellect) / $1.40 (Z.ai) | $4.00 / $4.40 | $0.22 / $0.26 | — | Listed Dec 2; provider-dependent |

Two observations. First, Bedrock's Global profile matches Z.ai's list price exactly, but the **US geographic profile is 10% more expensive** on every line. Second, Mistral Cloud's cached-input rate is almost half Z.ai's ($0.14 vs $0.26), and its release note says data stays on EU infrastructure and is never shared with Z.ai — a real differentiator for EU teams.

## What GLM 5.4 is, and what the Loop Transformer does

Z.ai's own docs describe the architecture plainly: GLM-5.4 **reuses 28 layers of the GLM-5 base model across two iterations** instead of stacking new layers, so it reasons deeper "without increasing parameter count". Z.ai puts it at the **750B-parameter scale** and claims intelligence comparable to 2T–3T-parameter models. Combined with optimized KV caching and sparse attention, the company says deployment costs stay under control at 1M context.

The spec sheet:

- **Context:** 1,000,000 tokens; **max output:** 128K tokens.
- **Modalities:** video, image, text and file in; text out. Vision is new versus text-only GLM-5.3.
- **Thinking:** cannot be turned off — `thinking.type` only accepts `enabled`. Z.ai recommends `temperature: 1`, `top_p: 0.95`, `reasoning_effort: max`; on Bedrock, reasoning effort is configurable (`low` / `high` / `max`, default `max`).
- **Speed:** Z.ai quotes up to 200 tokens/s during off-peak hours and 70–80 tokens/s at peak.
- **Coding Plan:** weekly-quota subscribers get 1.5× the GLM-5.4 allowance of GLM-5.3; Z.ai's Lite plan starts at $18/month (lower on quarterly/yearly terms).

Timeline: GLM 5.4 launched in Z.ai's Coding Plan, ZCode and chat on **November 23**; the pay-as-you-go API opened on **December 2** at GLM-5.3 prices; on **December 4** the Bedrock model card went live. The weights are **not published** — Z.ai says it will release them "responsibly" after safety hardening, with no date. Bedrock's model card adds that until the GLM 5.4 licence lands on Hugging Face, the GLM 5.3 licence applies.

![Amazon Bedrock Workbench answering a prompt with GLM 5.4 selected, from the AWS blog post](../../../assets/images/blog/glm-5-4-api-pricing-2.png)

*Amazon Bedrock's Workbench with GLM 5.4 selected, as shown in AWS's "Introducing GLM 5.4 on Amazon Bedrock" post (published 2026-12-18).*

## Calling GLM 5.4 on Bedrock

The Bedrock model card recommends the OpenAI-compatible **Chat Completions** and **Responses** APIs through `bedrock-runtime`; **Converse** and **Invoke** also work. Two region rules matter:

- **Cross-Region inference only.** Requests must use either `global.zai.glm-5.4` or `us.zai.glm-5.4`. In-Region on-demand inference is not supported.
- **Access is limited to eligible customers.** The card tells you to contact your AWS account team — this is not a self-serve checkbox.

Features confirmed on the card include streaming, implicit and explicit prompt caching (explicit checkpoints need at least 1,024 tokens and cache retention is at least 30 minutes), structured outputs, client-side tool calling, a server-side web-search tool, Guardrails, and application inference profiles. Notably **not** supported: Count tokens, Knowledge bases, and Intelligent prompt routing. Bedrock's zero-operator-access (ZOA) model means Z.ai has no access to your prompts or logs, and your data is not used for training.

For coding agents, AWS's walkthrough connects **OpenCode v2** through its native `amazon-bedrock` provider via `opencode.jsonc` — no API key, just AWS credentials — and loads GLM 5.4 alone to build a browser game prototype.

## The catches

- **No open weights yet.** Anyone pinning "open-weight GLM" to a self-hosted pipeline is still waiting. The licence defaults to GLM 5.3 until Z.ai publishes 5.4 weights.
- **Bedrock's cheapest tier is not self-serve.** "Limited to eligible customers" can block a Bedrock-only plan; Z.ai's own API has no such gate.
- **Cache write is a real line item.** On Bedrock, writing a cache costs $1.75 per million tokens (30 min TTL) even though the Global read is $0.26; Z.ai currently makes cache *storage* free "for a limited time", which is a promotion with no published end date.
- **Thinking is mandatory.** With `thinking.type` fixed to `enabled`, latency-sensitive classification tasks pay for reasoning tokens whether they want them or not.
- **Benchmarks are vendor-charted.** Z.ai's public comparisons are win-rate charts without a named task set; Artificial Analysis' public index scores it 37.2 on Intelligence Index v5.1 at max effort (as reported by Fello AI's availability check). Treat performance claims as vendor-reported.
- **Not on Poixe AI (yet).** A `GET https://api.poixe.com/v1/models` check on 2026-12-22 returned 186 IDs and no GLM models at all — the catalog covers Claude, GPT, Gemini, Grok, DeepSeek, Qwen, Kimi and Doubao lines. If you want one key and the standard 20% discount, GLM 5.4 is not part of that bundle; if you are routing coding agents and want a cheap GLM, you need Z.ai, Bedrock, Mistral or an aggregator separately.

The short version: if you were going to pay GLM 5.3 prices anyway, GLM 5.4 costs the same on Z.ai (and on Bedrock's Global profile) and buys you 1M context, vision input and the loop architecture. If you need self-hosting, a turnkey single-key gateway, or per-call budgeting without mandatory thinking, the December 2026 reality is more complicated than the $1.40/$4.40 headline.

## Sources

- Z.ai docs — Pricing (fetched 2026-12-22): https://docs.z.ai/guides/overview/pricing
- Z.ai docs — GLM-5.4 model page (architecture, modalities, recommended parameters): https://docs.z.ai/guides/llm/glm-5.4
- Z.ai — GLM-5.4 blog post: https://z.ai/blog/glm-5.4
- AWS Machine Learning Blog — "Introducing GLM 5.4 on Amazon Bedrock" (2026-12-18): https://aws.amazon.com/blogs/machine-learning/introducing-glm-5-4-on-amazon-bedrock/
- Amazon Bedrock User Guide — GLM 5.4 model card (launch date Dec 4, 2026; pricing, regions, features, eligibility): https://docs.aws.amazon.com/bedrock/latest/userguide/model-card-zai-glm-5-4.html
- Mistral AI docs — "Z.ai GLM 5.4 available on Mistral Cloud and the API" (2026-12-02): https://docs.mistral.ai/resources/release-notes/2026-12-02-zai-glm-5-4-release
- OpenRouter — GLM 5.4 model page: https://openrouter.ai/z-ai/glm-5.4
- Poixe AI — model list (`GET https://api.poixe.com/v1/models`, 186 IDs, checked 2026-12-22): https://poixe.com/pricing
