---
title: "OpenAI API in China: What the Official List Says, How to Pay, and a Relay Setup (2026)"
pubDatetime: 2026-12-17T10:10:00Z
modDatetime: 2026-12-17T10:10:00Z
description: "OpenAI's supported-countries page does not list mainland China and warns that access from outside the list can get an account blocked or suspended. Here is how developers there call GPT models in practice: relay base URL, Alipay and WeChat top-up, 8.0 折 pricing and a copy-paste config."
tags: [openai-api, api-gateway, china, codex-cli]
draft: false
ogImage: "../../../assets/images/blog/openai-api-china-cover.png"
---

![OpenAI docs page "Supported countries and territories", captured 2026-12-17](../../../assets/images/blog/openai-api-china-cover.png)

*OpenAI's own API docs, captured 2026-12-17: "Accessing or offering access to our services outside of the countries and territories listed below may result in your account being blocked or suspended."*

Search "OpenAI API 国内" and most results jump straight to a proxy config. The policy question comes first, because it explains why every setup guide people share looks the same.

## What OpenAI's supported-countries page says

OpenAI keeps a page in its API docs called **Supported countries and territories**. Its subtitle reads: "Countries and territories that currently support access to our API services." Right under it sits the warning quoted above.

Checked on **2026-12-17**, the published list includes Singapore, Taiwan, Japan, South Korea, India and Brazil. It does not include mainland China or Hong Kong.

That leaves developers in mainland China with two realistic routes: a supported-country account, or an OpenAI-compatible relay that bills in USD. If your account's billing details sit outside the list, the page itself says access can be blocked or suspended — which is why "just use a VPN" is not the answer people think it is.

## The relay route, concretely

An OpenAI-compatible relay exposes the same `/v1/chat/completions` and `/v1/responses` endpoints and bills per token. Poixe AI is one: same OpenAI SDK, different `base_url`, no vendor prefix in model names.

### Base URLs and the 120-second limit

| Purpose | Base URL |
|---|---|
| Chat Completions, Responses (OpenAI SDK, Codex CLI) | `https://api.poixe.com/v1` |
| Anthropic Messages (Claude Code) | `https://api.poixe.com` — no `/v1` |
| Backup domains when the primary is blocked by mainland carriers | `https://de-fsn-std.api-px.com`, `https://nl-ams-cn.api-px.com` |
| Secondary endpoints, no 120s cutoff (about 600s) | `https://api-eu-central-1-dc8.poixe.com`, `https://api-eu-central-1-dc15.poixe.com` |

The primary endpoint runs behind Cloudflare and enforces a **120-second hard timeout**. Long reasoning runs or slow tool chains should switch to a secondary endpoint, which is bare-metal direct and not highly available — switch by hand if one stops answering. The backup domains are for when your carrier blocks the main domain; they are functionally identical.

### A working Python call

```python
from openai import OpenAI

client = OpenAI(
    api_key="sk-...",                      # token created at poixe.com/token
    base_url="https://api.poixe.com/v1",
)

resp = client.chat.completions.create(
    model="gpt-6.3-astra",
    messages=[{"role": "user", "content": "say hi in five words"}],
)
print(resp.choices[0].message.content)
```

Model names are checked against `GET https://api.poixe.com/v1/models`. On 2026-12-17 that list returned **186 IDs**, of which **75** are `gpt-*` or `o*` series (two of them, `gpt-oss-20b` and `gpt-oss-120b`, are open-weight). Use the exact string, for example `gpt-5.4-mini`, not `openai/gpt-5.4-mini`.

### Paying for it

Poixe's billing docs describe two top-up paths, and the payment section is the part people ask about most:

![Poixe docs Billing Top-Up page, Payment channels section](../../../assets/images/blog/openai-api-china-2.png)

*From Poixe's Billing Top-Up docs, captured 2026-12-17: online top-up runs through Stripe and the page lists Link, bank cards, ACH, Alipay and WeChat Pay.*

| Method | What the docs say (2026-12-17) |
|---|---|
| Online top-up | Self-service, powered by Stripe. The page says supported methods "usually include" Link, bank cards (Visa / Mastercard), ACH transfer, Alipay and WeChat Pay — the payment page is the final word. |
| Manual top-up | For invoices, contracts, corporate purchase or large top-ups; contact the team. |

Balance and top-ups are denominated in **USD**, and the minimum top-up is **$5**. That is the practical difference from opening an OpenAI account with a foreign card: the funding step takes Alipay or WeChat in the same flow.

## Price: official list vs 8.0 折

Poixe bills every paid model at **official USD list price × 0.8** (the "8.0 折" on poixe.com/pricing). Per million tokens, input / output:

| Model ID | OpenAI list | Poixe (8.0 折) |
|---|---:|---:|
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 |
| `gpt-6.2-sol` | $2.00 / $10.00 | $1.60 / $8.00 |
| `gpt-6.1-sol` | $2.00 / $10.00 | $1.60 / $8.00 |
| `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 |
| `gpt-5.4-mini` | $0.75 / $4.50 | $0.60 / $3.60 |
| `gpt-5.4-nano` | $0.20 / $1.25 | $0.16 / $1.00 |
| `gpt-5.3-codex` | $1.75 / $14.00 | $1.40 / $11.20 |

Official numbers come from OpenAI's API pricing page (standard tier, short context), read on 2026-12-17. Watch one edge: `gpt-6.3-astra` doubles to $16 / $60 per million once a request goes over 272K input tokens. A 100K-input + 10K-output request costs $1.20 at list and $0.96 at 8.0 折.

## The same key is not only for OpenAI models

One token speaks Chat Completions, Responses and Anthropic Messages, and the catalog is shared across vendors — which is why the Claude-side setup lives in [Claude API in China](https://poixeai.github.io/blog/posts/en/claude-api-china/) and the URL rules in the [base URL guide](https://poixeai.github.io/blog/posts/en/poixe-base-url-guide/). If you are still shopping, the [8 curl checks](https://poixeai.github.io/blog/posts/en/api-relay-test-checklist/) are a cheap way to test any relay before funding it.

## Checklist before you switch

1. Create a token at poixe.com/token, then top up — $5 minimum, USD balance.
2. Set `base_url` to `https://api.poixe.com/v1` for OpenAI SDKs; drop `/v1` for Anthropic Messages.
3. Confirm the model ID against `GET /v1/models` (186 IDs on 2026-12-17) before your first real request.
4. Send one small request, then read the usage line in the dashboard log to confirm billing.
5. For jobs over two minutes, move to a secondary endpoint so Cloudflare's 120-second cutoff does not return an HTML error page.

## Sources

- OpenAI API docs — Supported countries and territories: https://platform.openai.com/docs/supported-countries (captured 2026-12-17)
- OpenAI API pricing: https://developers.openai.com/api/docs/pricing
- Poixe AI docs — Base URL (primary, secondary, backup endpoints, 120s timeout): https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI docs — Text API protocol compatibility: https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe AI docs — Billing top-up (Stripe methods, manual top-up, USD): https://docs.poixe.com/en/docs/dashboard/top-up
- Poixe AI pricing (8.0 折, $5 minimum top-up): https://poixe.com/pricing
- Model list: https://api.poixe.com/v1/models (186 models, checked 2026-12-17)
