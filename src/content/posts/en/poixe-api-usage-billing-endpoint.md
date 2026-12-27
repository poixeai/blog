---
title: "Check your Poixe API spend with curl: /dashboard/billing/usage still answers, in cents (December 2026)"
pubDatetime: 2026-12-27T04:15:00Z
modDatetime: 2026-12-27T04:15:00Z
description: "Two undocumented legacy OpenAI billing endpoints answer on api.poixe.com with your normal key: GET /dashboard/billing/usage returns cumulative spend in cents and /dashboard/billing/subscription returns a stub. Measured against a 3,026-token gpt-4.1 request, the delta matched the 80% list price within 0.4%."
tags: [api-billing, api-usage, poixe, openai-api, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/poixe-api-usage-billing-endpoint-cover.png"
---

![Poixe Docs, System API → Account: GET https://sys.poixe.com/api/account with the curl example and JSON response](../../../assets/images/blog/poixe-api-usage-billing-endpoint-cover.png)

*Screenshot: docs.poixe.com, System API → Account, captured 2026-12-27. This is the documented way to read **balance** — it needs a system token and answers on `sys.poixe.com`. What it does not give you is spend so far.*

Every relay user asks the same question eventually: how much have I spent, and how much is left? Poixe's answer for the first half in the docs is the console log page, which keeps **only the last 3 days**. But there is a second door, and almost nobody knows it is unlocked: the billing endpoints from OpenAI's old dashboard API still answer on `api.poixe.com`, with an ordinary API key and plain `curl`.

I tested them on **December 27, 2026 (12:02–12:05 CST)** against the account used for this blog. Here is exactly what came back.

## The two endpoints that are not in the docs

```bash
curl https://api.poixe.com/dashboard/billing/usage \
  -H "Authorization: Bearer $POIXE_API_KEY"
# {"object":"list","total_usage":5942.096581045493}

curl https://api.poixe.com/dashboard/billing/subscription \
  -H "Authorization: Bearer $POIXE_API_KEY"
# {"object":"billing_subscription","has_payment_method":true,
#  "soft_limit_usd":100,"hard_limit_usd":100,"system_hard_limit_usd":100,
#  "access_until":0}
```

Both also work with a `/v1` prefix (`/v1/dashboard/billing/usage`), and both return the same numbers on the secondary domain `nl-ams-cn.api-px.com`. Neither path appears anywhere in `docs.poixe.com`.

| Probe | Result |
| :--- | :--- |
| `GET /dashboard/billing/usage` | 200, `total_usage` in cents |
| `GET /v1/dashboard/billing/usage` | 200, same value |
| `GET /dashboard/billing/subscription` | 200, stub object |
| `GET /dashboard/billing/credit_grants` | 404 `page not found` |
| `GET /dashboard/billing/credit_balance` | 404 |
| `GET /v1/credits`, `/v1/credits/balance`, `/v1/usage` | 404 |
| `?start_date=2026-01-01&end_date=2026-01-02` | 200, **same** total (filters ignored) |
| No key / wrong key | **400** `Incorrect API key provided.` |
| `x-api-key` or `x-goog-api-key` instead of Bearer | 200 |

The unit is **US cents**, not dollars, and the number is cumulative spend for the account: the test account read `5942.096581045493`, i.e. **$59.42** so far. The `subscription` object is decoration copied from OpenAI's old shape — three identical `100` limits and `access_until: 0` — so do not read it as your top-up ceiling.

## Does the number match the price list?

Yes. I sent one `gpt-4.1` request ("list the numbers 1 to 300") and read `total_usage` before and immediately after:

| Measure | Value |
| :--- | ---: |
| `total_usage` before | 5936.89129255 |
| `total_usage` after | 5937.6341932 |
| Delta | 0.74290065 cents = **$0.0074290** |
| Tokens reported by the response | 3,026 prompt / 400 completion |
| List price: $2 in / $8 out per 1M | $0.009252 |
| List price × 0.8 (Poixe's discount) | **$0.0074016** |

Measured is **0.37% above** the discounted list price — close enough that the endpoint is usable for reconciliation. The new value was already visible in the first sample (0–5 s after the response), and a `gpt-4o-mini:free` call in the same shape moved the counter by exactly `0`.

One caveat on measurement: `total_usage` is one number for the whole account, and during the same session a 20-second baseline sample moved by 0.16 cents before I sent anything — other scripts on the same account share the counter. A 15-token call costs about 0.0002 cents, far below that noise, which is why the test above used ~3,000 input tokens.

## Which model actually charged you

Response headers tell you the processor behind a request:

```
poixe-balancer-model: gpt-4o-mini
poixe-balancer-provider: azure
poixe-processed-model: gpt-4o-mini-2024-07-18
poixe-request-id: 2026122712080299314545
```

That `azure` value is the same vendor segment you see in the public price feed (`chatgpt/azure/gpt-4o-mini`), and `poixe-processed-model` is the model that was billed. They are not always the alias you typed: a `gemini-2.5-flash` call during this test came back with `poixe-processed-model: gemini-3.5-flash-lite`.

## What it cannot do, and where balance lives

- **No date range.** `start_date` and `end_date` are accepted and ignored — you get the lifetime total every time.
- **No breakdown.** Not by model, not by key, not by day. There is no `/v1/organization/costs`-style report here; OpenAI's own usage API at that path needs an admin key, and Poixe has no equivalent.
- **No remaining balance.** `credit_grants` and `credit_balance` are 404s.

Balance is a different host with a different token: `GET https://sys.poixe.com/api/account` returns `{"id":…,"email":…,"level":…,"balance":42.750,"timestamp":…}` with a system token created at poixe.com/setting/system. Balance comes in USD to three decimals; `level` is the discount tier. The mechanics of that side — plus per-key spend via `/api/tokens` — are in an earlier post, [Poixe API usage monitoring: system tokens, /api/account and /api/tokens](/blog/posts/en/poixe-system-token-usage-monitor/). One bug worth repeating: the System Tokens page still advertises `GET https://sys.poixe.com/api/account/balance`, which returns `404 page not found`; use `/api/account`.

For per-request detail, the console at poixe.com/log has token name, requested vs processed model, theoretical vs actual cost and the discount factor — but those rows roll off after three days, so anything you need for accounting has to be written down on your side.

![Poixe Docs, View Logs: Retention policy — logs are retained for the most recent 3 days only](../../../assets/images/blog/poixe-api-usage-billing-endpoint-2.png)

*Screenshot: docs.poixe.com, Dashboard → View Logs → Retention policy, captured 2026-12-27. Three days, rolling. Anything older has to come from your own records — or from the billing counter above.*

## A small spend logger

```python
import os, requests

B = "https://api.poixe.com"
H = {"Authorization": "Bearer " + os.environ["POIXE_API_KEY"]}

def spent_usd():
    r = requests.get(B + "/dashboard/billing/usage", headers=H, timeout=30)
    return r.json()["total_usage"] / 100.0

start = spent_usd()
# ... your batch of requests ...
print(f"this run cost ${spent_usd() - start:.6f}")
```

Because the counter is account-wide, subtract-and-diff only works reliably when the account is quiet or the batch is large; otherwise record `usage` from each response and price it yourself.

## Sources

- Poixe Docs, System API → Account (`GET https://sys.poixe.com/api/account`, balance in USD): https://docs.poixe.com/en/api-reference/system-api/account/overview
- Poixe Docs, System Tokens page (still shows the `/api/account/balance` card that 404s): https://docs.poixe.com/en/docs/dashboard/system-tokens
- Poixe Docs, View Logs (3-day rolling retention, cost fields): https://docs.poixe.com/en/docs/dashboard/logs
- Endpoint probes, 2026-12-27 12:02–12:05 CST: `GET/POST /dashboard/billing/*`, `/v1/credits`, `/v1/usage` on api.poixe.com and nl-ams-cn.api-px.com
- Price list: https://poixe.com/pricing and the public price feed (gpt-4.1: $2 in / $8 out per 1M, 80% discount applied)
- OpenAI API reference, Usage → Costs (`GET /v1/organization/costs`, admin key): https://developers.openai.com/api/reference/resources/admin/subresources/organization/subresources/usage/methods/costs/
