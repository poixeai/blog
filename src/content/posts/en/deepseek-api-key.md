---
title: "DeepSeek API key: how to get one, the 2026 peak and off-peak prices, and both base URLs"
pubDatetime: 2026-12-19T00:10:00Z
modDatetime: 2026-12-19T00:10:00Z
description: "DeepSeek API keys are created at platform.deepseek.com and billed per token, with prices that halve off-peak. How to get a key, what deepseek-flash and deepseek-v4-pro cost in USD and CNY, the OpenAI and Anthropic base URLs, Claude Code setup, and when a relay like Poixe AI fits."
tags: [deepseek, api-key, api-pricing, claude-code, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/deepseek-api-key-cover.png"
---

![DeepSeek API docs: Models & Pricing table for deepseek-flash and deepseek-v4-pro](../../../assets/images/blog/deepseek-api-key-cover.png)

*DeepSeek's official Models & Pricing page, captured 2026-12-19: two models, peak and off-peak rates, and concurrency limits.*

DeepSeek's API is one of the few places where a Chinese lab's flagship model is priced in yuan **and** exposed through both the OpenAI and Anthropic protocols. If you searched "DeepSeek API key 怎么获取", "deepseek api key free" or "deepseek api key pricing", this is the practical version: where the key comes from, what it really costs in 2026, and how to point an agent at it.

## How to get a DeepSeek API key

1. Sign in to the DeepSeek platform at [platform.deepseek.com](https://platform.deepseek.com/) and open **API keys** ([platform.deepseek.com/api_keys](https://platform.deepseek.com/api_keys)).
2. Create a new key and copy it. The key is the only credential you need for OpenAI-compatible and Anthropic-compatible calls.
3. Add balance. The billing rules list two buckets — a topped-up balance and a granted balance — and **the granted balance is deducted first** when both exist.
4. Test it with the curl example from the docs:

```bash
export DEEPSEEK_API_KEY="sk-..."
curl https://api.deepseek.com/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer ${DEEPSEEK_API_KEY}" \
  -d '{"model":"deepseek-flash","messages":[{"role":"user","content":"Hello!"}],"stream":false}'
```

## Is there a free DeepSeek API key?

Short answer: **DeepSeek does not publish a fixed free grant.** The pricing page only says fees are taken from the topped-up balance or the granted balance; it never promises an amount or an expiry for new accounts. Whether you have free credit is account-level and only visible in your dashboard.

You can check it programmatically. The balance endpoint returns both buckets:

```bash
curl https://api.deepseek.com/user/balance -H "Authorization: Bearer ${DEEPSEEK_API_KEY}"
# {"is_available":true,"balance_infos":[{"currency":"CNY","total_balance":"110.00","granted_balance":"10.00","topped_up_balance":"100.00"}]}
```

If `granted_balance` is `0.00`, there is nothing free on your account. If you want free models without topping up, a relay's free bucket is the easier route — Poixe AI's free page advertises 57%+ of its catalogue as free (see [how the free tier works](https://poixeai.github.io/blog/posts/en/106-of-186-models-are-free-what-poixe-free-tier-covers/)).

## DeepSeek API pricing: peak vs off-peak

Two models are for sale as of 2026-12-19: **`deepseek-flash`** (served by DeepSeek-V4.1-Flash-1214) and **`deepseek-v4-pro`** (DeepSeek-V4-Pro-0813). Both have a 1M-token context, 384K max output, tool calls, JSON output, the Responses API and the Anthropic API; only Flash accepts images. Thinking mode is on by default.

Prices are per million tokens, and **off-peak is exactly half of peak**. Peak hours are 09:00–12:00 and 14:00–18:00 Beijing time, Monday to Friday (excluding Chinese public holidays); everything else, including weekends, is off-peak.

| Model | Tier | Cache hit | Cache miss | Output |
|---|---|---|---|---|
| deepseek-flash | Peak | $0.006 | $0.30 | $1.20 |
| deepseek-flash | Off-peak | $0.003 | $0.15 | $0.60 |
| deepseek-v4-pro | Peak | $0.044 | $1.32 | $3.96 |
| deepseek-v4-pro | Off-peak | $0.022 | $0.66 | $1.98 |

The Chinese pricing page quotes the same numbers in yuan: ¥0.04 / ¥2.00 / ¥8.00 per million for Flash at peak, ¥0.30 / ¥9.00 / ¥27.00 for V4 Pro. Concurrency is capped at 2,500 requests for Flash and 500 for V4 Pro per account.

## Both base URLs and the right model names

DeepSeek ships two compatible endpoints:

| Protocol | Base URL | Model IDs |
|---|---|---|
| OpenAI (Chat Completions, Responses) | `https://api.deepseek.com` | `deepseek-flash`, `deepseek-v4-pro` |
| Anthropic Messages | `https://api.deepseek.com/anthropic` | same IDs |

Two quirks worth knowing. Legacy names `deepseek-v4-flash` and `deepseek-v4-flash-vision-exp` still resolve, but they are served by V4.1-Flash-1214 and billed at Flash rates. On the Anthropic endpoint, unknown `claude-*` names are silently mapped (`claude-opus*` → `deepseek-v4-pro`, other `claude*` → `deepseek-flash`) while unknown non-Claude names return HTTP 400 — a common cause of "why does my model not exist".

![DeepSeek docs: Using the Anthropic API, with ANTHROPIC_BASE_URL set to https://api.deepseek.com/anthropic](../../../assets/images/blog/deepseek-api-key-2.png)

*DeepSeek's official "Using the Anthropic API" page, captured 2026-12-19: one base URL and two environment variables.*

## Using the DeepSeek key in Claude Code

DeepSeek documents the Claude Code migration as a block of environment variables:

```bash
export ANTHROPIC_BASE_URL=https://api.deepseek.com/anthropic
export ANTHROPIC_AUTH_TOKEN="<DeepSeek API Key>"
export ANTHROPIC_MODEL=deepseek-flash[1m]
export ANTHROPIC_DEFAULT_OPUS_MODEL=deepseek-flash[1m]
export ANTHROPIC_DEFAULT_SONNET_MODEL=deepseek-flash[1m]
export ANTHROPIC_DEFAULT_HAIKU_MODEL=deepseek-flash
export CLAUDE_CODE_EFFORT_LEVEL=max
export CLAUDE_CODE_AUTO_COMPACT_WINDOW=786432
```

Same pattern for Codex CLI, OpenCode and other agents: swap the base URL and key, keep the protocol. The docs list integrations for Claude Code, Codex, OpenCode and several more.

## When a relay like Poixe AI makes more sense

If you want one key across vendors — or do not want to manage yuan balance and two peak windows — a relay is the alternative. [Poixe AI](https://poixe.com/pricing) lists 185 models in `/v1/models` today (2026-12-19), including `deepseek-flash`, `deepseek-v4-flash` and `deepseek-v4-pro`, bills at 80% of official list price, and starts from $5. Base URLs: `https://api.poixe.com/v1` for OpenAI format, `https://api.poixe.com` for Anthropic (no `/v1`).

| DeepSeek model | Official peak | Official off-peak | Poixe (official × 0.8) |
|---|---|---|---|
| deepseek-flash input / output | $0.30 / $1.20 | $0.15 / $0.60 | ~$0.24 / ~$0.96 |
| deepseek-v4-pro input / output | $1.32 / $3.96 | $0.66 / $1.98 | ~$1.07 / ~$3.22 |

The table tells the honest story: Poixe's DeepSeek price tracks the **peak** rate discounted 20%, so during DeepSeek's off-peak hours (evenings, nights, weekends) the official endpoint is cheaper. A relay wins on convenience — one key, one invoice, free models, no per-vendor dashboards — not on DeepSeek's night rate.

## Common DeepSeek API errors

| Code | Meaning | Fix |
|---|---|---|
| 401 | Auth failed | Key wrong, revoked, or wrong header (`Authorization: Bearer` / `x-api-key`) |
| 402 | Insufficient balance | Top up on the platform |
| 429 | Rate or concurrency limit | Respect 2,500 / 500 concurrency per account; back off and retry |
| 400 | Bad request / unknown model | Check the model ID; non-Claude unknown names are rejected |
| 503 | Server busy | Retry later |

## Sources

- DeepSeek API Docs — Models & Pricing: https://api-docs.deepseek.com/quick_start/pricing (zh: https://api-docs.deepseek.com/zh-cn/quick_start/pricing)
- DeepSeek API Docs — Your First API Call: https://api-docs.deepseek.com/
- DeepSeek API Docs — Using the Anthropic API: https://api-docs.deepseek.com/guides/anthropic_api
- DeepSeek API Docs — Claude Code integration: https://api-docs.deepseek.com/zh-cn/quick_start/agent_integrations/claude_code/
- DeepSeek API Docs — Rate Limit & Isolation: https://api-docs.deepseek.com/zh-cn/quick_start/rate_limit
- DeepSeek API Docs — Error Codes: https://api-docs.deepseek.com/zh-cn/quick_start/error_codes
- DeepSeek API Docs — Get User Balance: https://api-docs.deepseek.com/zh-cn/api/get-user-balance
- Poixe AI pricing and models: https://poixe.com/pricing · https://api.poixe.com/v1/models (snapshot 2026-12-19, 185 models)
