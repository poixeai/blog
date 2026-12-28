---
title: "Amazon Ergo 1.0 API price: $1/$3 per million on Bedrock, and free through Perplexity until January 31, 2027"
pubDatetime: 2026-12-28T07:20:00Z
modDatetime: 2026-12-28T07:20:00Z
description: "Amazon Ergo 1.0 is a 1.1-trillion-parameter open-weights MoE (55B active, 1M context) that costs $1 per million input and $3 per million output tokens on Bedrock, with $0.03 cached reads. On December 27, 2026 Perplexity started waiving token charges for it in its Mac, Windows and CLI apps for paid subscribers until January 31, 2027. What is really free, what still bills, and where it is not for sale."
tags: [amazon-ergo, api-pricing, perplexity, open-weights, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/amazon-ergo-1-0-api-price-cover.jpg"
---

![AWS announcement graphic: Introducing Amazon Ergo, an open-weights model for agentic coding and professional work](../../../assets/images/blog/amazon-ergo-1-0-api-price-cover.jpg)

*AWS's own announcement graphic for Amazon Ergo, published 1 December 2026.*

**Amazon Ergo 1.0** is the most expensive "open-weights" model you can currently get for free — for about five weeks. On **27 December 2026**, Perplexity announced that paid Pro, Max and Enterprise subscribers can run **DeepSeek V4.1 Flash** or **Amazon Ergo 1.0** as the orchestrator model in its Mac app, Windows app and CLI "for free" through **31 January 2027**. Everywhere else, Ergo has a list price: **$1.00 per million input tokens, $3.00 per million output tokens, $0.03 per million cached input tokens** on Amazon Bedrock.

Here is the price sheet, what the free window actually covers, and the catch that sits next to the headline.

## What Amazon Ergo 1.0 costs

| Item | Amazon Ergo 1.0 | Source |
|---|---|---|
| Input | **$1.00** / 1M tokens | Bedrock, Hugging Face model card |
| Cached input | **$0.03** / 1M tokens | same |
| Output | **$3.00** / 1M tokens | same |
| Context window | 1,000,000 tokens | AWS Service Card, Perplexity docs |
| Max output | 131,072 tokens (Perplexity API) | Perplexity Orchestrator docs |
| Speed | over 400 output tokens/s on Bedrock | Hugging Face model card |
| Turbo mode | 2,200 output tokens/s, limited preview, price "to be announced" | Hugging Face model card |
| Params | 1.1T total, 55B active (MoE) | AWS Service Card |
| Inputs | text in, text out — no images or screenshots | AWS Service Card |

![Perplexity Orchestrator API pricing table showing amazon/ergo-1.0 at Tier 0, 1,000,000 context, 131,072 max output, $1.00 input, $3.00 output, $0.03 cache read](../../../assets/images/blog/amazon-ergo-1-0-api-price-2.png)

*Perplexity sells the same model on its Orchestrator API at exactly the Bedrock rates — Amazon tab of the "Orchestrator Models & Pricing" table, captured 28 December 2026.*

Perplexity bills cache writes on `amazon/ergo-1.0` at **1.25× the input rate**, and lists the model at **every usage tier**, including free-tier API accounts. So the "free" offer is a subscription perk, not a change in the API price list: a direct API call still costs $1/$3.

## What the free window covers — and what it does not

The announcement came from Perplexity's official account on 27 December: *"Code with DeepSeek V4.1 Flash and Amazon Ergo 1.0 for free in the Mac app, Windows app, and Perplexity CLI through January 31st. Paid Pro, Max, and Enterprise subscribers can select either model in the app model picker or with /model in the CLI."*

- **Only paying subscribers.** Free accounts are excluded, and the **web product is excluded** too.
- **Only as the orchestrator.** Token charges are waived for the model that plans and routes the session. If it hands a hard subtask to a frontier model, those delegated tokens bill normally — a session can show $0 on the orchestrator line and still cost money.
- **Only in the apps and CLI.** Perplexity's Orchestrator API still charges $1/$3 per million; the earlier API giveaway (DeepSeek V4.1 Flash and GLM 5.3 Flash at $0.00) ran 2–16 December and was not renewed.
- **It stacks with the holiday credits.** The $1,000 grant (100,000 credits) announced on 24 December expires 2 January 2027 at 23:59 PT — a separate pot on a separate clock.
- **Eligibility text conflicts.** A Perplexity help-center article modified 25 December says Ergo 1.0 is available in Computer on Pro and Max only, is *not* available on Enterprise Pro or Enterprise Max, and that "promotional access may not include it", while the announcement lists Enterprise as eligible. Check the model picker rather than either document.

## What you get for the API price

AWS introduced Ergo at re:Invent on **1 December 2026**. It is positioned for agentic coding and long professional tasks, and Amazon says it works with harnesses such as **Claude Code, Codex, Kiro and OpenCode**. Benchmarks are Amazon's own, from the Hugging Face model card:

| Benchmark | Ergo 1.0 | Kimi K3.1 Pro | GLM 5.3 |
|---|---|---|---|
| DeepSWE pass@1 | 74.2 | **77.9** | 69.5 |
| Terminal-Bench 4.0 pass@1 | 46.2 | **63.3** | 36.9 |
| FrontierSWE v2 score | **31.5** | 29.3 | 30.2 |
| Internal FMR-Bench AI SWE | **65.4** | 58.6 | 44.3 |

Two reading notes. AWS's Service Card says 32.0 on FrontierSWE v2 where the model card says 31.5, and on the public agentic coding benchmarks it prints, Ergo does **not** beat Kimi K3.1 Pro. The rest of the card cites 86.2% on GDPval and 70.0% on AutomationBench, again vendor-reported.

## The fine print worth knowing before you move a workflow onto it

- **It cannot see.** Ergo is text-only: no images, screenshots or diagrams. DeepSeek V4.1 Flash accepts image input.
- **Perplexity's own tool-calling limits apply.** On the Orchestrator API, more than 70 `strict: true` function tools — or more than 16 union-typed parameters across their schemas — silently turns strict mode off for every tool in the request. Earlier function-call arguments that are not JSON objects are replaced with `{}`. The model also does not support Perplexity's AI content watermarking.
- **Self-hosting is a hardware decision.** The checkpoints are 626 GB (MXFP4), 1.17 TB (MXFP8) and 2.22 TB (BF16); vLLM and SGLang support it day one. The license is the **Amazon Ergo Open-Weights License** — free to run, fine-tune and resell commercially under an acceptable-use policy — not MIT.
- **Third-party cost test.** A DataCamp comparison on 21 December ran a Python coding task end to end: DeepSeek V4.1 Flash finished in about 7 minutes for roughly **$0.10**; Ergo took about **$0.74** and 10 minutes, most of it spent planning. The reviewer also found the same security bug in both programs and said neither should get a private GitHub token without a fix.

## So what

For an API buyer the honest one-liner is: **Ergo is a mid-price model.** It sits well below Claude Opus 5.5 ($4/$20) and above DeepSeek V4.1 Flash ($0.30/$1.20), and from 27 December it is $0 on the orchestrator line if — and only if — you already pay for Perplexity and work inside its apps. Amazon sells it at $1/$3 on Bedrock, and Perplexity matches that on its API, so the cheapest way to *try* it without a subscription is a few million tokens of metered API.

We checked **188 model IDs** on Poixe AI on **28 December 2026**: `amazon/ergo-1.0` is not on the relay, and neither is DeepSeek V4.1 Flash under its own name. What is there is the same model under its legacy ID, `deepseek-v4-flash`, at **$0.2388 input / $0.9552 output per million** after Poixe's **8.0 折** discount, with Kimi K3 at $2.352 / $11.768 and Claude Opus 5.5 at $3.20 / $16.00. One key at `https://api.poixe.com/v1` covers all of them, with a $5 minimum top-up — useful if the point of your test is comparing orchestrator models rather than paying for a seat.

## Sources

- [Introducing Amazon Ergo and cyber-critical models — Amazon, 1 December 2026](https://www.aboutamazon.com/amazon-ergo)
- [Amazon Ergo — AWS AI Service Card (pricing, benchmarks, limits)](https://docs.aws.amazon.com/ai/responsible-ai/amazon-ergo/overview.html)
- [Amazon-FMR/Ergo — Hugging Face model card (pricing, speeds, benchmark table)](https://huggingface.co/Amazon-FMR/Ergo)
- [Perplexity Orchestrator Models & Pricing — amazon/ergo-1.0 row](https://docs.perplexity.ai/docs/orchestrator/models)
- [Perplexity API changelog — Amazon Ergo 1.0 on the Orchestrator API](https://docs.perplexity.ai/docs/resources/changelog)
- [Perplexity on X, 27 December 2026 — free Ergo 1.0 and DeepSeek V4.1 Flash through 31 January](https://x.com/perplexity_ai/status/2137306673471742213)
- [Perplexity help center: models included in subscriptions (modified 25 December 2026)](https://www.perplexity.ai/help-center/en/articles/10354919-what-advanced-ai-models-are-included-in-my-subscription)
- [Amazon Ergo vs. DeepSeek V4.1 Flash: coding, cost and speed — DataCamp, 21 December 2026](https://www.datacamp.com/blog/amazon-ergo-vs-deepseek-v4-1-flash)
- [AI Timeline daily brief, 28 December 2026](https://aitimeline.news/Daily/2026-12-28-X%E6%97%A5%E6%8A%A5)
- [Poixe AI pricing](https://poixe.com/pricing) · [Poixe AI docs](https://docs.poixe.com)
