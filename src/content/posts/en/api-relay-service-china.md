---
title: "API relay service in China: 8 checks before you top up (2026)"
pubDatetime: 2026-12-17T14:12:00Z
modDatetime: 2026-12-17T14:12:00Z
description: "Choosing an API relay service in China? Check how the price is calculated, top-up currency, main vs backup endpoints, the 120s timeout and what happens to failed requests."
tags: [api-relay, china, api-gateway, pricing]
draft: false
ogImage: "../../../assets/images/blog/api-relay-service-china-cover.png"
---

![Poixe base URL documentation showing primary, secondary and backup endpoints](../../../assets/images/blog/api-relay-service-china-cover.png)

*Poixe's base URL page lays out three endpoint tiers: primary (Cloudflare, 120-second cap), secondary (bare metal, ~600s) and backup domains. Source: Poixe docs.*

If you call Claude, GPT or Gemini from mainland China, the bottleneck is usually two things: paying an overseas bill, and getting a stable route to the API. An **API relay service** is the usual answer — one key, one balance, one endpoint that fans out to several vendors. But "relay" covers very different setups, and the differences only show up after you've paid.

Here are eight things to check before you top up, using [Poixe AI's documentation](https://docs.poixe.com/en/api-reference/introduction/base-url) as the worked example. (Disclosure: this blog belongs to Poixe. Every number below is from a page you can open yourself.)

## 1. How the price is actually calculated

Two models exist in the market. One is a **multiplier** on top of the vendor's official price ("0.8x", "1.2x"). The other applies a **platform discount** to the official list price of each token. They look similar and are easy to mix up when comparing two providers.

Poixe states the calculation explicitly: compute the official cost from the vendor's official per-token price, apply the platform discount to that cost, then deduct from the balance. Its docs use 20% off as the example — official cost $1 → deducted $0.80. Ask the provider where the discount is applied, and whether cache hits and cache writes are discounted the same way.

## 2. What currency your balance is in

A relay can bill in USD or in RMB at some fixed ratio. What matters is which one is shown on the top-up page and how the discount interacts with it.

Poixe keeps top-ups and balances in **USD**. Payment is handled by Stripe, and the methods usually listed are Link, bank cards (Visa / Mastercard), ACH transfer, Alipay and WeChat Pay — the docs say the payment page is the final word. If you need an **invoice, contract or corporate payment**, there is a separate manual top-up path for that. For a company buying in China, "can I get 发票" is a real selection criterion, not a footnote.

## 3. Main, secondary and backup endpoints

This is the China-specific part, and most comparison posts skip it. Poixe publishes three tiers that share the same token and protocols:

| Tier | Host | CDN | Timeout | High availability |
|---|---|---|---|---|
| Primary | `api.poixe.com` | Cloudflare | 120s forced | Yes |
| Secondary | `api-eu-central-1-dc8.poixe.com`, `dc15` | None (bare metal) | ~600s theoretical | No, single point each |
| Backup | `de-fsn-std.api-px.com` (throughput), `nl-ams-cn.api-px.com` (routing) | None | No 120s cap | Single point each |

The backup domains exist for one reason the docs name outright: when the primary domain is blocked by mainland carriers. If `api.poixe.com` is unreachable or crawling from your network, that's the first thing to try — same key, different host.

## 4. What happens to a request that dies mid-flight

The 120-second CDN cap can kill a non-streaming request after the upstream vendor has already finished generating — and billed you. Ask two questions: *do I pay for a response I never received, and can I fetch it afterwards?*

Poixe answers with a **Recoveries API** at `https://api.poixe.com/v1/recoveries`. Interrupted non-stream requests are stored automatically; you list them, look one up by request JSON, or call `GET /v1/recoveries/{request_id}` to pull the full response. The docs say the recovery endpoint costs nothing extra. Your `request_id` is also visible in the logs page.

## 5. Which protocols and auth headers are accepted

Poixe supports four text protocols on the same host: OpenAI Chat Completions, OpenAI Responses, Anthropic Messages and Google Gemini Content. It states that it does **not** translate one protocol into another — a Chat Completions request goes to the vendor's own Chat Completions implementation. That matters for caching, tool calls and reasoning fields, which don't map cleanly across protocols.

Auth accepts any one of `Authorization: Bearer <key>`, `x-api-key: <key>` or `x-goog-api-key: <key>`. Send two headers with different keys and the gateway rejects the request with 400 before it ever reaches a model. The Anthropic-style base URL is `https://api.poixe.com` (no `/v1`), which is what Claude Code expects.

## 6. Rate limits and what happens at the ceiling

Poixe's [rate limit doc](https://docs.poixe.com/en/docs/models-pricing/rate-limits) says the RPM ceiling is **account-wide**: every model and endpoint on your account draws from the same pool, and the size of that pool tracks your account tier. Capacity also varies per model, so one busy model can fail while another keeps answering. The practical checks: does a 429 tell you to back off, and is there a way to request more quota? Poixe suggests exponential backoff in the client and contacting the team for high-concurrency work.

## 7. Model coverage and how IDs are written

Aggregators don't name models the way the vendors do. On Poixe the ID uses hyphens — `claude-sonnet-5-5`, `claude-opus-5-5`, `gpt-6.3-astra`, `gemini-4-neon`, `deepseek-flash`, `grok-4.7`, `kimi-k3` — while OpenRouter would write `anthropic/claude-sonnet-5-5`. Always read the live `/v1/models` response instead of a blog snapshot: Poixe returned 185 IDs on December 17, 2026, and that number moves most days.

## 8. What you can see when something breaks

Ask where the status page lives, whether request-level logs are kept, and whether you can look up a failed request by ID. Poixe publishes a status page (`status.poixe.com`), a log view at `poixe.com/log`, and a per-model capacity page at `poixe.com/model`. Error docs are split by source — upstream vendor, the platform itself, unformatted HTML from a CDN — which tells you whether to retry or to change something.

## The checklist

| # | Question | Poixe answer (docs, December 2026) |
|---|---|---|
| 1 | Discount on official price, or multiplier? | Official price × platform discount (docs example: 20% off) |
| 2 | Balance currency, top-up methods, invoice? | USD; Stripe (Link, Visa/Mastercard, ACH, Alipay, WeChat Pay); manual top-up for invoices/contracts |
| 3 | Endpoint tiers for Chinese networks? | Primary + 2 bare-metal secondaries + 2 backup domains on `api-px.com` |
| 4 | Billed for interrupted requests? | Recoveries API stores interrupted non-stream responses, free to retrieve |
| 5 | Protocols and auth headers? | 4 protocols, no conversion; 3 accepted auth headers |
| 6 | Rate limit scope? | Account-wide RPM, tier-based |
| 7 | Model list and ID format? | `/v1/models`, hyphenated IDs, list changes daily |
| 8 | Status, logs, diagnostics? | `status.poixe.com`, `poixe.com/log`, `poixe.com/model` |

None of this is exotic. It's just the list of questions that stop being answerable after the money is in — so ask them before.

## Sources

- Poixe docs — Base URL (primary, secondary, backup endpoints): https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe docs — Pricing (official price × platform discount, USD billing): https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe docs — Billing top-up (Stripe, payment channels, manual top-up): https://docs.poixe.com/en/docs/dashboard/top-up
- Poixe docs — Protocols: https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe docs — Auth headers (conflicting API keys): https://docs.poixe.com/en/api-reference/introduction/errors/common/auth-header-conflict
- Poixe docs — Recoveries overview: https://docs.poixe.com/en/api-reference/extension-api/recoveries/overview
- Poixe docs — Rate limits: https://docs.poixe.com/en/docs/models-pricing/rate-limits
- Poixe model list (185 IDs on 2026-12-17): https://api.poixe.com/v1/models
- Poixe pricing page: https://poixe.com/pricing
- Poixe status page: https://status.poixe.com
