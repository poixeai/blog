---
title: "Claude API 401 invalid x-api-key: what to check first, and the header that changed (December 2026)"
pubDatetime: 2026-12-25T04:15:00Z
modDatetime: 2026-12-25T04:15:00Z
description: "A 401 authentication_error in the Claude API covers a narrower set of causes than people assume: Anthropic's docs now show Authorization: Bearer as the primary auth header (x-api-key is the legacy form), keys can be created with a 3-hour to 30-day expiry and an expired key can only be deleted, an Admin key can never call Claude, and a browser-blocked request returns 401 too. Plus the 400 a relay returns instead, measured against a live endpoint."
tags: [claude, api-errors, api-key, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-api-401-invalid-x-api-key-cover.png"
---

![Claude Platform Docs, Developer API keys: key types, scope and key expiration](../../../assets/images/blog/claude-api-401-invalid-x-api-key-cover.png)

*Screenshot: platform.claude.com/docs/en/manage-claude/api-keys, captured 2026-12-25.*

A 401 is the error everyone fixes by minting a new key, which works about half the time. The other half is documented on three separate Anthropic pages — the errors reference, the authentication page, and the Developer API keys page — and every cause looks identical from the client side. Here is the whole list, plus what happens when the request goes through a relay instead of `api.anthropic.com`.

## What a 401 authentication_error covers

Anthropic's error reference defines 401 as an issue with your credential — "for example, an API key that's malformed, revoked, or expired". The body keeps one shape:

```json
{
  "type": "error",
  "error": { "type": "authentication_error", "message": "..." },
  "request_id": "req_011CSHoEeqs5C35K2UUqR7Fy"
}
```

The message text does not tell you which cause you hit, so the `request_id` (also in the `request-id` response header) is the thing support will ask for. Log it before you retry.

## The header changed: Bearer first, x-api-key legacy

The API keys page now describes auth like this: the SDK and CLI read `ANTHROPIC_API_KEY`, and a direct HTTP request sends the key in the `Authorization` header after `Bearer`. It "can send it in the legacy `x-api-key` header instead. Send only one."

That last sentence matters more than it looks. A client that sets `Authorization` from an env var while an SDK or middleware also injects `x-api-key` is a problem on Anthropic's side and a hard error on some relays (more below).

## The key expired, because keys now expire

Expiration is chosen when you create a key on `platform.claude.com/keys/api-keys` and cannot be changed afterwards. The presets are 3 hours, 1 day, 7 days or 30 days, plus a custom date and time, plus **Never** for keys kept in a secrets manager and rotated by hand. If your organization sets a maximum expiration policy, the Console limits the presets to that maximum and won't offer Never at all.

After expiry, requests return 401 `authentication_error`, and "an expired key can only be deleted, not turned back on". If a key lasts at least 3 days, Anthropic emails its creator before it lapses. The Admin API reports `expires_at` on List API Keys and Retrieve API Key, which is how you rotate before the pager goes off.

## It's the wrong kind of key

Two more cases from the same page:

- **Admin API keys can't call Claude.** They manage the organization (Admin API, Compliance API). Messages needs a Developer API key.
- **Scoped to the organization?** Then every Claude API request must name a workspace in the `anthropic-workspace-id` header. A key scoped to a single workspace can leave that header out; if you send it, it has to match the key's own workspace.

Keys also stop working when their owner leaves the organization, when a service account is archived, or when the workspace they're scoped to is archived. Legacy workspace keys stop when the workspace is archived.

## Your old key wins over your new one

Credential precedence is the cause nobody suspects: "If `ANTHROPIC_API_KEY` is set, the SDK and the CLI use it and don't look for a CLI sign-in or Workload Identity Federation. A credential that your code passes to the SDK comes before that variable." So a hardcoded key in a config file silently beats the fresh export in your shell. To kill it, unset `ANTHROPIC_API_KEY` everywhere your code runs, then run `ant auth status` to see which credential is left.

## The 401 that isn't about the key

A request that carries an `Origin` header (any browser, or a server that forwards the browser's headers as-is) is a CORS request. If the organization or workspace blocks browser requests — legacy zero data retention and HIPAA readiness both do — the API returns **401 `authentication_error`** even though the credential is fine. The message starts with `CORS requests are not allowed for this Organization` and ends with `because of custom retention settings` or `because of its settings`.

Fixes: send the request from your own back end; a browser request needs `anthropic-dangerous-direct-browser-access: true` (the TypeScript SDK sets it with `dangerouslyAllowBrowser: true`), and no Console setting overrides a blocked one.

## Stop retrying: 401 is not on the retry list

SDK defaults: up to two retries (three attempts total), and unless the response carries `x-should-retry`, the SDK retries connection errors, timeouts and statuses 408, 409, 429 and 500-and-above. 401 is not one of them — a retry loop around an auth failure only burns time and rate-limit budget. Adjacent codes worth knowing: 402 `billing_error`, 403 `permission_error`, 429 `rate_limit_error` (a console-set spend cap also arrives there, flagged with `details.error_code: "enforced_spend_limit_reached"` on Messages), 500 `api_error`, 529 `overloaded_error`.

## On a relay you get 400, not 401

Tested against `https://api.poixe.com/v1/messages` on 2026-12-25 with a deliberately bogus key:

```bash
curl https://api.poixe.com/v1/messages \
  -H "x-api-key: sk-bogus-test-key" -H "anthropic-version: 2023-06-01" \
  -H "content-type: application/json" \
  -d '{"model":"claude-sonnet-5-6","max_tokens":16,"messages":[{"role":"user","content":"hi"}]}'
```

The status is **400**, not 401, and the body is `{"error":{"message":"Incorrect API key provided.","type":"invalid_request_error","source":"system",...}}`. Omit the header entirely and the message adds the fix: "Ensure your key is valid and passed via Authorization: Bearer, x-api-key, or x-goog-api-key."

![Poixe docs, Conflicting Auth Headers (400): the platform-level error when several auth headers disagree](../../../assets/images/blog/claude-api-401-invalid-x-api-key-2.png)

*Screenshot: docs.poixe.com/en/api-reference/introduction/errors/common/auth-header-conflict, captured 2026-12-25.*

Poixe accepts any of the three headers with any protocol, per its docs. Send two with **different** values and the platform answers instead of the model: 400, "Conflicting API keys found across multiple auth headers (Authorization, x-api-key, x-goog-api-key)". Send several with identical values and it passes. That is the concrete version of Anthropic's "send only one", and it is why a client that sets both headers occasionally works and occasionally doesn't.

The relay side of the setup: Anthropic base URL is `https://api.poixe.com` (no `/v1`, the SDK appends `/v1/messages`), OpenAI-compatible base is `https://api.poixe.com/v1`, and model IDs are bare — `claude-sonnet-5-6`, `claude-opus-5-6`. `GET /v1/models` returned 188 IDs on 2026-12-25. Billing is the official list price at 0.8x: Sonnet 5.6 goes from $2 / $0.10 cached / $10 to **$1.60 / $0.08 / $8.00** per million tokens, Opus 5.6 from $4 / $0.20 / $20 to **$3.20 / $0.16 / $16.00**.

## 60-second checklist

1. In the failing process, print `len(key)` and the first 6 characters — never the whole key — and check the base URL it's actually using.
2. `curl` `/v1/models` with the same key. 200 means auth is fine and the bug is elsewhere; 401 (or 400 on a relay) means the credential itself.
3. On the Console API keys page, check status and expiration. Disabled → re-enable. Expired or deleted → new key, because expired keys can't be reactivated.
4. Confirm the key is a Developer key, and that an org-scoped key sends `anthropic-workspace-id`.
5. Count the auth headers your client sends. One.
6. If there's an `Origin` header, move the call to a server.
7. If you're on a relay, log the body, not the status code: `error.source: system` means the platform rejected it before any model was called.

## Sources

- Claude API errors (401 definition, error shape, retries, request IDs, spend-cap code): https://platform.claude.com/docs/en/api/errors (2026-12-25)
- Authentication (which credential is used, Admin vs Developer keys, CORS-blocked 401): https://platform.claude.com/docs/en/manage-claude/authentication (2026-12-25)
- Developer API keys (header change, key types, scope, key expiration): https://platform.claude.com/docs/en/manage-claude/api-keys (2026-12-25)
- Poixe AI docs, Conflicting Auth Headers (400): https://docs.poixe.com/en/api-reference/introduction/errors/common/auth-header-conflict.md (2026-12-25)
- Poixe AI docs, Anthropic Messages protocol: https://docs.poixe.com/en/api-reference/text-api/anthropic-messages/overview.md (2026-12-25)
- Live tests on https://api.poixe.com/v1/messages and GET /v1/models (188 IDs), 2026-12-25; prices from https://backend.poixe.com/api/tool/price_v2 (8折 = `level_config` 0.8)
