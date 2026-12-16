---
title: "Timed out but already billed? Poixe's Recoveries API hands the response back"
pubDatetime: 2026-12-16T16:34:00Z
modDatetime: 2026-12-16T16:34:00Z
description: "A non-streaming LLM request can finish upstream and bill you even when your client never gets the reply. Poixe's free Recoveries API lists, looks up and fetches the stored response by request_id — here are the endpoints, cURL calls and the 3-day retention rules."
tags: [api-gateway, api-development, recoveries, error-handling]
draft: false
ogImage: "../../../assets/images/blog/recoveries-api-cover.png"
---

![Poixe docs page for Interrupted Response Recovery with the /v1/recoveries base URL](../../../assets/images/blog/recoveries-api-cover.png)

*The Poixe docs' Interrupted Response Recovery page. Image: Poixe docs screenshot.*

A non-streaming request goes out, the connection drops, your client reports a timeout. You retry — and pay twice, because the first call probably finished on the upstream provider and got billed anyway. This is the exact hole Poixe's Recoveries API fills: the gateway keeps the interrupted request's response for a few days so you can fetch it instead of recomputing it.

The feature lives at `https://api.poixe.com/v1/recoveries`, and the docs are explicit that the endpoints are free of charge and that a record is created only when a request is interrupted.

## What actually gets stored

Recoveries applies to **non-streaming requests** (`stream: false`). The sequence is simple:

1. You send a normal request over Chat Completions, Responses or another protocol.
2. The connection breaks — dropped client network, a proxy or CDN enforcing a timeout, a brief server-side blip, or your own client giving up before a long generation finishes.
3. Upstream may already have completed and billed the call. Poixe automatically stores the request and the response body as a recovery record. You do nothing special to enable this.
4. You grab the `request_id` and read the stored response in full.

That last point matters for cost control: when a long request times out, trying Recoveries first is cheaper than firing a duplicate.

## The five endpoints

| Method | Path | Purpose |
|---|---|---|
| `GET` | `/v1/recoveries` | List stored records for your account (ids only, no response bodies) |
| `GET` | `/v1/recoveries/{request_id}` | Get the original request and the full response body |
| `POST` | `/v1/recoveries/lookup` | Find candidate records by resubmitting the original request JSON |
| `DELETE` | `/v1/recoveries/{request_id}` | Delete one stored record |
| `DELETE` | `/v1/recoveries?all=true` | Delete all records; add `dry_run=true` to preview |

All of them take the same `Authorization: Bearer $POIXE_API_KEY` and `Content-Type: application/json` headers as your normal API calls.

## Getting your result back

Step one, list what is stored:

```bash
curl https://api.poixe.com/v1/recoveries \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json"
```

```json
{
  "count": 2,
  "items": [
    {
      "request_id": "2026012915290514121203",
      "created_at": 1769671758,
      "interrupted_reason": "context canceled",
      "request_body_hash": "6ded87ad1c72779a"
    }
  ]
}
```

Step two, fetch the full record by id:

```bash
curl https://api.poixe.com/v1/recoveries/2026012919284634345521 \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json"
```

The response contains `request.body_raw` (the original JSON string), `response.body_raw` (the complete upstream response, exactly as it would have been returned) and `response_body_size`. Parse `response.body_raw` as JSON and use it like any normal completion — the tokens were already billed, so no second charge.

You can also skip the list step if you kept the exact request payload. Post it to `/v1/recoveries/lookup`:

```bash
curl https://api.poixe.com/v1/recoveries/lookup \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-4o-mini","messages":[{"role":"user","content":"Prove Fermat'"'"'s Last Theorem."}],"stream":false}'
```

![Poixe docs page for the recoveries lookup endpoint with cURL and response examples](../../../assets/images/blog/recoveries-api-lookup.png)

*The lookup endpoint page, with the cURL body and a sample response. Image: Poixe docs screenshot.*

## How lookup matches your request

Lookup does not do fuzzy text comparison. It parses your JSON, serialises it with **object keys sorted**, computes a SHA-256 hash and keeps the **first 8 bytes (16 hex characters)** as `request_body_hash`. The practical consequences:

- Safe to change: whitespace, indentation, line breaks, the order of object keys.
- Changes the hash: any field value, an added or missing field, or a different order inside an array such as `messages`. One extra space inside `content` and it will not match.

So store the payload you sent (or log it), not a re-typed approximation.

## Retention, size limits and privacy

- Records are kept for **3 days** by default and then deleted automatically. Clean up sooner with the delete endpoints; the dry run returns `would_delete` without touching anything.
- If the original request body exceeded **20 MB**, Poixe does not store it — `request.body_raw` comes back as `__OMITTED_TOO_LARGE__`. Response recovery is unaffected.
- Records are scoped to the account that made the call; the docs state only the current user can access their own data and that it is not used or processed for anything else.

## The timeout half of the problem

Recovery is the fallback. The prevention is changing which endpoint you call for slow work. The primary endpoint `https://api.poixe.com` sits behind Cloudflare's CDN, which enforces a **120-second timeout**. Long reasoning chains, big outputs and heavy tool loops can cross that line. For those, Poixe documents bare-metal direct secondary endpoints with no CDN and roughly a 600-second ceiling:

```text
https://api-eu-central-1-dc8.poixe.com
https://api-eu-central-1-dc15.poixe.com
```

Both are single nodes rather than highly available, so the recommended pattern is client-side failover between dc8 and dc15. There are also backup domains `de-fsn-std.api-px.com` (throughput) and `nl-ams-cn.api-px.com` (routing) for networks where the main domain is throttled. Same keys, same protocols — only the hostname changes.

Pair the two: send long non-streaming jobs to the direct endpoints, and when a call still fails, check `/v1/recoveries` before paying for a retry.

## Sources

- Poixe docs — Interrupted Response Recovery: https://docs.poixe.com/en/api-reference/extension-api/recoveries/overview (checked 2026-12-16)
- Poixe docs — List stored responses: https://docs.poixe.com/en/api-reference/extension-api/recoveries/list
- Poixe docs — Look up stored responses: https://docs.poixe.com/en/api-reference/extension-api/recoveries/lookup
- Poixe docs — Get stored response details: https://docs.poixe.com/en/api-reference/extension-api/recoveries/get
- Poixe docs — Delete all stored responses: https://docs.poixe.com/en/api-reference/extension-api/recoveries/delete-all
- Poixe docs — Base URL: https://docs.poixe.com/en/api-reference/introduction/base-url
