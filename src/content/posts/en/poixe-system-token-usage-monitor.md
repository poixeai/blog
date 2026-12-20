---
title: "Poixe API usage monitoring: system tokens, /api/account and /api/tokens (2026)"
pubDatetime: 2026-12-20T08:00:00Z
modDatetime: 2026-12-20T08:00:00Z
description: "Check balance, per-key spend and request counts from code with a Poixe system token: GET /api/account, /api/tokens, lookup, a cron alert script, plus invoicing notes for companies."
tags: [poixe-ai, api-gateway, usage-monitoring, api-keys, billing]
draft: false
ogImage: "../../../assets/images/blog/poixe-system-token-usage-monitor-cover.png"
---

![Poixe Docs: System tokens vs. API tokens comparison table (captured 2026-12-20)](../../../assets/images/blog/poixe-system-token-usage-monitor-cover.png)

*Poixe Docs, System Tokens page (captured 2026-12-20): two token types, two domains, nothing interchangeable.*

You share one Poixe account across a side project, a production bot and a teammate's Claude Code session. The console shows the total balance — but not which key is burning it, until the number is already zero. The fix is a **system token**: a second token type that talks to `sys.poixe.com` instead of `api.poixe.com` and can read your account and each API key's remaining budget from a script.

This is a walkthrough of what actually works as of 2026-12-20, including one endpoint the docs still get wrong.

## Two tokens, two domains

Poixe splits tokens by job. A business token (`sk-...`, created at poixe.com/token) calls models. A system token (poixe.com/setting/system) manages the account and can never call a model.

| | API token (business) | System token |
|---|---|---|
| Purpose | Call models | Account and system operations |
| Domain | `api.poixe.com` | `sys.poixe.com` |
| Create at | poixe.com/token | poixe.com/setting/system |
| Quota | Per-token budget, rate and model limits | No quota, cannot call models |
| Max per account | — | 5 |

Send the system token as `Authorization: Bearer $POIXE_SYSTEM_TOKEN`. Business tokens are rejected on the system domain, and system tokens are rejected on the inference domain.

## What the System API exposes

The docs page for system tokens says "currently only one feature is available", but the API reference lists more under **System APIs**: account, token list, token lookup, channels, vendor earnings and affiliate earnings. The read-only parts we could verify without a live token:

- `GET https://sys.poixe.com/api/account` — account `id`, `email`, `level`, `balance` (USD, 3 decimals), `timestamp`. Without a token it returns **401**, so the route exists.
- `GET https://sys.poixe.com/api/tokens?page=1&page_size=20&status=enabled` — paginated list (`page_size` max 100), filterable by `status`: `enabled`, `disabled`, `expired`, `exhausted`, `compromised`. Also returns **401** unauthenticated.
- `POST https://sys.poixe.com/api/tokens/lookup` — body `{"key": "sk-..."}` → token `id`; 404 if the key belongs to another account.
- `GET https://sys.poixe.com/api/channels/pricing-options` — valid channel price options (vendor-side).

**One docs bug to know about.** The System Tokens page still links a balance endpoint at `/api/account/balance`. On 2026-12-20 that path returned **404 page not found**, while `/api/account` answered **401**. Use `/api/account`.

Each item in `/api/tokens` carries the numbers you actually want:

![Poixe Docs: Token List & Get page with curl example and JSON response (captured 2026-12-20)](../../../assets/images/blog/poixe-system-token-usage-monitor-2.png)

*Token List & Get (captured 2026-12-20): `usage.remain_cash`, `used_cash`, `used_quota`, `request_count` per key.*

| Field | Meaning |
|---|---|
| `name`, `key_mask` | Label and masked key (`sk-...wxyz`) |
| `status`, `created_at`, `accessed_time` | Lifecycle and last use |
| `unlimited_quota` | Whether the key has a cap at all |
| `usage.remain_cash` / `used_cash` | Remaining and spent budget, USD |
| `usage.used_quota` / `request_count` | Billed quota units and request count |

## A 40-line balance and spend check

Save the system token in the environment, never in the repo:

```bash
export POIXE_SYSTEM_TOKEN="sys-..."
```

```python
import os, requests

BASE = "https://sys.poixe.com"
H = {"Authorization": f"Bearer {os.environ['POIXE_SYSTEM_TOKEN']}"}

acct = requests.get(f"{BASE}/api/account", headers=H, timeout=15).json()
print(f"balance: ${acct['balance']:.2f}")

rows, page = [], 1
while True:
    r = requests.get(f"{BASE}/api/tokens",
                     params={"page": page, "page_size": 100}, headers=H, timeout=15)
    r.raise_for_status()
    data = r.json()
    rows += data["items"]
    if len(rows) >= data["total"] or not data["items"]:
        break
    page += 1

for t in sorted(rows, key=lambda x: x["usage"]["used_cash"], reverse=True):
    u = t["usage"]
    print(f"{t['name']:<16} used ${u['used_cash']:>7.2f}  "
          f"left ${u['remain_cash']:>7.2f}  req {u['request_count']:>6}  {t['status']}")

low = [t["name"] for t in rows
       if not t["unlimited_quota"] and t["usage"]["remain_cash"] < 1.0]
if low:
    print("LOW:", ", ".join(low))  # wire this to WeChat / Telegram / email
```

Run it from cron every 15 minutes, or once a day for a spend digest. `page_size` caps at 100, so paginate instead of assuming one page. `used_quota` is a separate unit from USD cash — treat `used_cash` as the money view.

## Splitting one account across a team

The monitoring script is only useful if the keys are already split. When creating a token at poixe.com/token you can set:

- **Name** — `prod-backend`, `test-script`, `alice-claude-code`
- **Expiry** — short for throwaway tests
- **Authorized quota (USD)** — the per-key cap the script watches
- **Rate limit** — requests per N seconds, on top of the account-wide limit
- **Model restrictions** — keep a test key away from expensive models
- **Batch creation** — several tokens in one go for multi-env setups

Then use **disable** instead of delete when someone leaves a project, so the spend history stays readable. Delete only when you are sure the key is dead.

## For companies: invoices, transfers and contracts

If the card being used is a company card, the accounting side is manual on purpose. Poixe's billing page says:

- Invoices are only issued for orders of **¥500 or more**, through the **manual top-up / manual order** flow. Self-serve web orders cannot be invoiced.
- The only invoice item is **"Information Technology Services"** (信息技术服务). Reissuing an invoice is not supported; ask for a sample first.
- Corporate wire transfer: tell the team the amount, the team confirms the order and gives you the account, you send the receipt, then the balance is credited.
- Purchase contracts and framework agreements are supported — send company details, amount and period, and compliance requirements.

Plan for one business day of lead time if finance needs the invoice before the top-up.

## Baseline numbers (2026-12-20)

- `GET https://api.poixe.com/v1/models` returned **186** model IDs today; the free page advertises "57%+ free".
- List price × **0.8** on paid models; **$5** minimum top-up.
- OpenAI-compatible base: `https://api.poixe.com/v1`. Anthropic Messages base: `https://api.poixe.com` (no `/v1`).

## Sources

- Poixe Docs: [System Tokens](https://docs.poixe.com/en/docs/dashboard/system-tokens), [Create a token](https://docs.poixe.com/en/docs/dashboard/create-tokens), [System API overview](https://docs.poixe.com/en/api-reference/system-api/overview), [Account](https://docs.poixe.com/en/api-reference/system-api/account/overview), [Token List & Get](https://docs.poixe.com/en/api-reference/system-api/token/list), [Token Lookup](https://docs.poixe.com/en/api-reference/system-api/token/lookup), [Invoices and Contracts](https://docs.poixe.com/en/docs/enterprise/invoicing)
- Live checks by Poixe AI Blog on 2026-12-20: `GET https://sys.poixe.com/api/account` → 401, `GET https://sys.poixe.com/api/tokens` → 401, `GET https://sys.poixe.com/api/account/balance` → 404, `GET https://api.poixe.com/v1/models` → 186 ids
- Poixe AI: [pricing](https://poixe.com/pricing), [docs](https://docs.poixe.com/)
