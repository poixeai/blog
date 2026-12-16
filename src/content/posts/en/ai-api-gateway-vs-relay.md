---
title: "AI API gateway vs API relay: what the difference is and which one you need (2026)"
pubDatetime: 2026-12-16T21:05:00Z
modDatetime: 2026-12-16T21:05:00Z
description: "Both sit between your code and the model vendor, but a gateway is infrastructure you run and a relay is a service you buy. Four ways to call a model, what Anthropic means by gateway, the fees that don't show up in token prices, and a five-question checklist."
tags: [api-gateway, comparison, pricing, api-tips]
draft: false
ogImage: "../../../assets/images/blog/ai-api-gateway-vs-relay-cover.png"
---

![Claude Code Docs page: Run Claude Code through a gateway](../../../assets/images/blog/ai-api-gateway-vs-relay-cover.png)

*Screenshot: Anthropic's Claude Code docs define a gateway as "a proxy your organization runs between Claude Code and a model provider" (captured 2026-12-17).*

Search `ai api gateway` and one results page mixes three different products: hosted model aggregators, self-hosted proxy software, and observability tools from cloud vendors. All of them hand you a URL that sits between your code and the model provider — and that is roughly where the similarity ends. The questions that decide your bill are simpler than the vocabulary: who holds the upstream key, does the thing translate protocols or pass them through, and what does money-in cost?

## Four ways to reach a model

| Setup | Who holds the vendor key | What it adds | What you pay |
|---|---|---|---|
| Direct to vendor (OpenAI, Anthropic, Google consoles) | You | Nothing between you and the API | Official list price, one bill per vendor |
| Cloud platform (Amazon Bedrock, Google Cloud's Agent Platform, Microsoft Foundry) | Your cloud account | One cloud bill, IAM, compliance, region choice | Cloud rates |
| Self-hosted gateway (LiteLLM, Claude Code Router, Claude apps gateway) | The gateway you run | Budgets, logs, key rotation, provider switching, protocol translation | Upstream cost plus your ops time |
| Aggregator / relay (OpenRouter, Poixe AI) | The platform | One key for many vendors, free tier or discount, nothing to deploy | Your balance on the platform |

## What Anthropic means by "gateway"

The Claude Code documentation is explicit: "A gateway is a proxy your organization runs between Claude Code and a model provider." It lists what a gateway is for — credentials stay server-side, usage can be attributed per developer, budgets and rate limits are enforced in one place, every request can be audit-logged, and the provider can be switched in gateway config instead of on every laptop.

Two sentences further down come the costs of that design. The gateway becomes infrastructure your organization operates, and because Claude Code adds capabilities with each release, a gateway that doesn't forward them breaks the matching features. Anthropic also draws a hard line: it "doesn't endorse, maintain, or audit third-party gateway products, and doesn't support routing Claude Code to non-Claude models through any gateway."

So a gateway is something you run for control. A relay is something you buy to avoid running anything.

## What a relay adds

![BerriAI/litellm on GitHub: 65.2k stars](../../../assets/images/blog/ai-api-gateway-vs-relay-2.png)

*Screenshot: LiteLLM's GitHub repository (65.2k stars, captured 2026-12-17). It describes itself as an AI gateway that calls 100+ LLM APIs in OpenAI or native format, with cost tracking, guardrails, load balancing and logging.*

- **Nothing to deploy.** One key covers the whole catalog: Poixe AI's `/v1/models` returned 186 models on 2026-12-17, of which roughly 106 are free to call within daily quotas.
- **Pass-through, not translation.** Poixe's protocol docs state that the system does not convert one protocol into another — a Chat Completions request uses the vendor's own Chat Completions implementation. Four protocols are accepted: OpenAI Chat Completions, OpenAI Responses, Anthropic Messages and Google Gemini Content.
- **A discount on list price.** Every listed model is billed at 8.0 折 — 20% below the vendor's official USD price — against a prepaid balance with a $5 minimum top-up.

## The fees that aren't in the token price

| | OpenRouter | Poixe AI |
|---|---|---|
| Models returned by the models API | 473 IDs, including `:batch` variants | 186 |
| Token price | Provider list price, pass-through | Official list × 0.8 |
| Money-in fee | 5.5% on card purchases ($0.80 minimum); 5% on crypto | None stated; $5 minimum top-up |
| Free tier | No standing free quota | ~106 free models with daily caps |
| Protocols | OpenAI-compatible | Four protocols, no translation |

Snapshots: both models APIs read on 2026-12-16. On OpenRouter, $100 of card credit costs $105.50, so the comparison is list price plus 5.5% on the money you load. The comparison is model-by-model in practice: on the December 16 snapshot OpenRouter listed `deepseek/deepseek-v4-pro` below Poixe's discounted price, while GPT, Claude and Gemini models sat 20% higher. Check the specific model you run instead of trusting a platform-wide rule.

## Two operational questions: timeouts and dead requests

A relay adds a hop, and hops cap requests. Poixe's main endpoint sits behind Cloudflare with a 120-second hard cap — a long agent turn that crosses it returns an HTML page rather than JSON. Its direct and backup endpoints skip that cap, and status.poixe.com shows per-node uptime. The platform also keeps timed-out responses retrievable through its Recoveries API instead of charging for nothing. A self-hosted gateway has no CDN cap, but then the timeout policy is your configuration to own.

## Five questions before you pick

1. **Who holds the vendor key?** If compliance requires the key to stay in your account, a relay can't work for you.
2. **Pass-through or translation?** Look for a protocol table in the docs and test the path you actually use, e.g. `POST /v1/messages` with `cache_control` for Claude Code.
3. **What does money-in cost?** Card fees and minimum top-ups outlive any per-token discount.
4. **What happens at 120 seconds?** Long coding-agent sessions hit the cap first; know the alternate endpoint before you need it.
5. **Can you see per-request logs?** Both balance and request logs by key belong in a dashboard.

## Which one you need

- **Team of five or more, budget caps, audit requirements** → a gateway you run (or a cloud platform), with Anthropic Messages as the single front protocol.
- **One developer or a small team, several vendors, wanting a free tier and a lower list price** → a relay. The setup is a base URL and a key.
- **Claude Code running GPT, Gemini, DeepSeek or a local model** → neither a gateway nor a relay solves that alone; you need a translation layer. That is a different product, covered in [Claude Code proxy vs API relay](https://poixeai.github.io/blog/posts/en/claude-code-proxy-vs-relay/).

## Sources

- Anthropic — Claude Code docs, Run Claude Code through a gateway: https://code.claude.com/docs/en/gateways
- Anthropic — Claude Code docs, Other LLM gateways: https://code.claude.com/docs/en/llm-gateway
- LiteLLM repository: https://github.com/BerriAI/litellm
- OpenRouter — fees FAQ: https://openrouter.ai/docs/faq
- OpenRouter — models API (473 models, snapshot 2026-12-16): https://openrouter.ai/api/v1/models
- Poixe AI — text protocol compatibility: https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe AI — base URL and endpoints: https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI — pricing: https://poixe.com/pricing
- Poixe AI — free models: https://poixe.com/products/free
- Poixe AI model list: https://api.poixe.com/v1/models (186 models, checked 2026-12-17)
