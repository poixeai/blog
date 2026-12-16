---
title: "How to choose a Claude Code API relay in 2026: 6 checks before you top up"
pubDatetime: 2026-12-16T19:10:00Z
modDatetime: 2026-12-16T19:10:00Z
description: "Relay sites all quote one multiplier. The real difference shows up in protocol support, cache hits, 120-second timeouts and billing for interrupted requests. Six checks to run before paying."
tags: [claude-code, api-gateway, pricing, api-tips]
draft: false
ogImage: "../../../assets/images/blog/claude-code-relay-cover.png"
---

![status.poixe.com showing five API nodes with 90-day uptime bars](../../../assets/images/blog/claude-code-relay-cover.png)

*status.poixe.com on 2026-12-17: five API endpoints, each with a 90-day uptime history.*

Search for a Claude Code API relay (中转站) and you get hundreds of sites plus ranking posts, almost all competing on one number: the multiplier. That number says surprisingly little about what a month of Claude Code will cost you. These six checks are what actually show up on the bill — run them before you top up more than the minimum.

## 1. Does it speak Anthropic Messages natively?

Claude Code does not call OpenAI's Chat Completions. It sends Anthropic Messages requests to `ANTHROPIC_BASE_URL`, with **no `/v1`** on the base URL. Some stations accept Messages and convert it into another protocol upstream; tool calls, thinking blocks and `cache_control` are exactly the fields that get lost in a conversion.

Check the docs for a protocol list. Poixe AI's docs claim four protocols side by side — Chat Completions, Responses, Anthropic Messages and Gemini Content — with no format translation between them, so a Claude model receives a real Anthropic body. You can verify in one request:

```bash
curl -s https://api.poixe.com/v1/messages \
  -H "x-api-key: $KEY" \
  -H "anthropic-version: 2023-06-01" \
  -H "content-type: application/json" \
  -d '{"model":"claude-sonnet-4-6","max_tokens":16,
       "messages":[{"role":"user","content":"hi"}]}'
```

If that returns a proper Anthropic message object, Claude Code will work. If it needs a different model name than the one the vendor's own API uses, that is also a smell: names should match upstream (Poixe only adds an optional `provider/` prefix and a `:free` suffix).

## 2. Do prompt caching hits survive load balancing?

This is the single largest hidden cost. Providers bill cached input at roughly a tenth of the input price, but **the cache lives on one upstream channel** and is not shared between channels. A relay that round-robins requests across channels loses the cache on every turn, and you pay full input price for 25K tokens of unchanged context each time.

Poixe's answer, documented on its prompt caching page: bind **user + model** to the channel for **5 minutes or 100 requests**, whichever comes first, and drop the binding on any channel error. The docs' worked example — a Claude Code turn with 25,648 cached tokens — falls from **$0.1335** to **$0.01849**, an 86% saving. Ask any relay: is there affinity, how long does it last, and are cache-hit tokens billed at the official cache rate?

## 3. What happens at 60 seconds? At 120?

Long agent turns stream for minutes. Poixe's primary endpoint `https://api.poixe.com/` sits behind Cloudflare, which enforces a **hard 120-second timeout** — when a request hits it you get an HTML error page instead of JSON, which looks like a broken client but is the CDN. The docs list secondary bare-metal nodes without the CDN cap and two backup domains (`de-fsn-std.api-px.com`, `nl-ams-cn.api-px.com`). Same token, same protocols.

A station worth paying for publishes more than one endpoint and a status page. Screenshot above: five endpoints, each with 90-day uptime; the primary showed 99.995% at capture time. Live data is at status.poixe.com.

## 4. Do you get billed when the connection drops?

Here is a scenario pricing pages never mention. You send a non-streaming request; the connection breaks (laptop sleeps, CDN timeout, flaky Wi-Fi). Your client logs an error — but the upstream may have finished the request and billed it already. Retry blindly and you pay twice.

Poixe handles this with a recoveries extension API: the platform stores the request/response pair, you take the `request_id` from the logs, then `GET /v1/recoveries/{request_id}` fetches the finished answer (or `lookup` finds it from the original request body). This is a real differentiator. If a relay has no equivalent, budget for duplicate charges on every unstable connection.

## 5. Price: discount off official list, or a multiplier?

Multipliers are usually defined as the RMB you pay per $1 of official usage (`recharge rate × group rate`, per OpenPrice). That mixes currencies and recharge tiers, so two sites quoting "0.6x" can cost different amounts — and the lowest tier is often a promo group with narrow coverage.

Poixe takes the other route: compute each request at the provider's official price, then deduct **8.0 折 (20% off)** — official USD price × 0.8, with a **$5 minimum top-up**. On 2026-12-17 that covered **186 models**, of which **106 were free to call**, all on one key. Note that identical model names can be served by multiple providers at different standard prices; the `default` route balances across them, an explicit `provider/model` pins one.

## 6. Can you test small, and is there a paper trail?

Top up the minimum ($5), run one real Claude Code task, and read the logs. Errors from a good gateway tell you whose fault it is: Poixe formats 400 (conflicting auth headers), 403 (token locked), 503 (model overloaded) and attaches `Poixe-Error-Source` and `Poixe-Request-Id` — the two values support will ask for first. An unformatted HTML response is the CDN timeout from check 3, not a broken key.

| Check | Question to ask | Cost if you skip it |
|---|---|---|
| Protocol | Native Anthropic Messages, no conversion? | Broken tool calls, lost thinking |
| Caching | Cache affinity, and cache-hit price? | Pay full input on every turn |
| Timeouts | Second endpoint without a 120s cap? | Long turns die mid-task |
| Failures | Recovery for interrupted requests? | Double billing on retries |
| Pricing | Discount off official list, or multiplier? | Promo tier that ends next week |
| Transparency | Status page, request IDs, error docs? | Debugging blind |

The cheapest multiplier is rarely the cheapest week. A station that loses 90% of your cache hits, or makes you rerun a 30-minute turn, costs more than a 0.2x difference in rate — and the only way to know is to test with the smallest top-up the platform allows.

## Sources

- Poixe docs — Prompt caching (cache affinity routing): https://docs.poixe.com/en/api-reference/introduction/prompt-caching
- Poixe docs — Base URL (endpoints and timeouts): https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe docs — Protocols: https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe docs — Model naming: https://docs.poixe.com/en/api-reference/introduction/model-naming
- Poixe docs — Error types overview: https://docs.poixe.com/en/api-reference/introduction/errors/overview
- Poixe docs — Recoveries: https://docs.poixe.com/en/api-reference/extension-api/recoveries/overview
- Poixe docs — Billing top-up: https://docs.poixe.com/en/docs/dashboard/top-up
- Poixe AI pricing: https://poixe.com/pricing
- Poixe AI free models: https://poixe.com/products/free
- Poixe status page: https://status.poixe.com/
- OpenPrice open data (multiplier definition): https://openprice.club/open-data/relay.json
- Model list: https://api.poixe.com/v1/models (checked 2026-12-17)
