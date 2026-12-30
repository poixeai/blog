---
title: "Poixe provider prefix: how provider/model routing works and whether pinning an upstream changes the price (December 2026)"
pubDatetime: 2026-12-30T10:20:00Z
modDatetime: 2026-12-30T10:20:00Z
description: "A model name on Poixe is [prefix/]base_model[:free]. The prefix pins one upstream. What the docs promise, the 23 provider labels behind 188 model IDs on December 30, 2026, which two labels change the price, and what fails when you pin."
tags: [api-tips, api-gateway, routing, pricing]
draft: false
ogImage: "../../../assets/images/blog/poixe-provider-prefix-routing-cover.png"
---

![Poixe Docs: Specifying a Model Provider (Routing)](../../../assets/images/blog/poixe-provider-prefix-routing-cover.png)

*Poixe's provider-routing page, captured 2026-12-30. The whole feature is one prefix and one warning about pricing.*

Most people call `gpt-6.3-astra` and never think about who answered. The same string, sent as `openai/gpt-6.3-astra`, is a different request: it tells the relay to use one specific upstream, and to fail rather than fall back if that upstream is down. That prefix is documented in one short page, and it raises a fair question the page itself hints at — if the docs say specifying a provider "may change the price", does it?

## Three parts, one model name

Poixe's model-naming doc describes `[prefix/]<base_model>[:free]`:

| Form | What it means |
|---|---|
| `gpt-6.3-astra` | Default routing — the platform picks an available upstream per request |
| `default/gpt-6.3-astra` | Same thing; the docs say omitting the prefix and writing `default/` are equivalent |
| `openai/gpt-6.3-astra` | Pinned to the `openai` upstream, no fallback |
| `:free` suffix | Documented suffix for free models. Today's `/v1/models` returns 188 plain IDs and none of them contain `:free`, so don't expect to read the suffix off the catalog |

The docs are also blunt about the failure mode: if you pin a provider that is currently unavailable, or that doesn't support the protocol you're calling, "the request will fail." Default routing trades that risk for variance — the platform "balances requests across multiple providers", and "response details may differ slightly between providers."

## The labels that exist

The public price feed (`backend.poixe.com/api/tool/price_v2`, pulled 2026-12-30) keys models as family → provider label → model. It held 8 families (chatgpt, claude, deepseek, doubao, gemini, grok, kimi, qwen), 23 provider labels, and 188 model names — the same 188 IDs `/v1/models` returned the same day. A sample:

| Model | Provider labels (excluding `default`) | List price in / cache / out ($/1M) | At 8.0 折 |
|---|---|---|---|
| gpt-6.3-astra | 11 — azure, openai, openrouter, cerebras, fireworks, groq, nebius, novita, together, chutes, cli2api | 8 / 0.4 / 40 | 6.40 / 0.32 / 32.00 |
| claude-sonnet-5-6 | 6 — anthropic, aws-bedrock, aws-claude, azure, openrouter, cli2api | 2 / 0.1 / 10 | 1.60 / 0.08 / 8.00 |
| gemini-4-carbon | 3 — google, vertex, openrouter | 4 / 0.2 / 20 | 3.20 / 0.16 / 16.00 |
| deepseek-v4-pro | 5 — deepseek, aliyun, siliconflow, volcengine, chutes | 1.343 / 0.045 / 4.03 | 1.07 / 0.04 / 3.22 |
| kimi-k3 | 4 — moonshot, aliyun, siliconflow, chutes | 2.94 / 0.29 / 14.71 | 2.35 / 0.23 / 11.77 |
| qwen3-8b | 3 — aliyun, siliconflow, chutes | 0.08 / 0 / 0.27 | 0.064 / 0 / 0.216 |

## Does pinning change the price? Two labels, yes

![poixe.com/pricing ChatGPT tab: every row shows an 8.0 折 badge, a struck-through list price and the discounted price](../../../assets/images/blog/poixe-provider-prefix-routing-2.png)

*The public pricing page on 2026-12-30: list price struck through, discounted price next to an 8.0 折 badge.*

Across the feed, every label carried the same list price for the same model — a `groq/gpt-oss-120b` entry and a `default/gpt-oss-120b` entry both showed $0.15 in / $0.60 out. The multiplier that turns list into what you pay is 0.8 almost everywhere, 0.6 on the `cli2api` label (103 GPT/Claude model entries), and 1.0 on `siliconflow` for the qwen-long / qwen-max / qwen-plus rows.

So two real exceptions:

- `siliconflow/qwen-max` (and siblings) sit at 1.0 — no discount. Pinning `siliconflow` there is 25% dearer than letting the default route pick.
- `cli2api` is filed at 0.6, i.e. 40% off list instead of 20%. We have not tested whether `cli2api/<model>` is callable with a normal API key, and the docs describe neither label — treat it as a routing label, not a coupon.

## What pinning does change

Price is the least interesting part. What actually moves:

- **Response shape.** The pricing doc says a specified provider bills and responds "following that provider's standard pricing and response format." On a Gemini 4 route, a native Google call and an OpenAI-compatible call do not return identical envelopes.
- **Which server answered.** On 2026-12-27, `gemini-3.8-flash` answered with the header `poixe-balancer-provider: vertex` on the native Gemini endpoint and `google` on the OpenAI-compatible one. Same model, different upstream, visible in a header.
- **Your spot in a failure.** Pinned requests don't re-route. The docs' own "Before You Start" page adds that each request log records "the actual provider, token breakdown, and total cost", so you can check what served you after the fact.
- **Cache continuity.** Prompt caching on this platform is affinity-based routing; pinning changes which upstream holds your cached prefix.

## How I'd use it

Pin when you are chasing a behavior difference — the same prompt giving a different answer shape, a schema that validates on one upstream and not another, or a latency spike you want to attribute. Leave the prefix off for production traffic; a pinned provider that goes down is a hard error, and the pooled route exists to absorb exactly that.

One check before pinning: confirm the label actually carries the model, and confirm the multiplier. The feed is one unauthenticated GET:

```python
import json, urllib.request
feed = json.load(urllib.request.urlopen("https://backend.poixe.com/api/tool/price_v2"))
for label, models in feed["claude"].items():
    if "claude-sonnet-5-6" in models:
        e = models["claude-sonnet-5-6"]
        print(label, e["price_config"], e["level_config"])
```

Also worth remembering: the old Level discount system ended on December 8, 2026, and the docs say a top-up locks in the discount in effect at that moment — so the 0.8 you see today is the discount on top of whichever balance you're spending.

## Sources

- Poixe Docs, [Specifying a Model Provider (Routing)](https://docs.poixe.com/en/docs/models-pricing/provider-routing) and [Model Naming](https://docs.poixe.com/en/api-reference/introduction/model-naming) (fetched 2026-12-30)
- Poixe Docs, [Model Pricing](https://docs.poixe.com/en/docs/models-pricing/pricing) — billing order, the "different standard pricing per provider" note, the December 8, 2026 Level-system change
- Poixe Docs, [Before You Start](https://docs.poixe.com/en/docs/get-started/prerequisites) — per-request log fields
- `GET https://backend.poixe.com/api/tool/price_v2` and `GET https://api.poixe.com/v1/models`, both 2026-12-30
- [Prompt caching (affinity routing)](https://docs.poixe.com/en/api-reference/introduction/prompt-caching)
