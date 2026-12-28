---
title: "DeepSeek image search API: text-to-image and image-to-image at $0.75 per 1,000 requests (2026)"
pubDatetime: 2026-12-28T02:11:00Z
modDatetime: 2026-12-28T02:11:00Z
description: "Since 25 December 2026 DeepSeek's Search API does image search: text_to_image, image_to_image, base64 or URL, and region cropping, all on POST /v1/tools/search. Billed at $0.75 per 1,000 successful requests (about RMB 5), empty results free, 100 QPS shared. Limits, response fields and errors, plus a direct test of whether Poixe AI proxies this endpoint (it does not, 404)."
tags: [deepseek, search-api, image-search, api-pricing, agents]
draft: false
ogImage: "../../../assets/images/blog/deepseek-image-search-api-cover.png"
---

![DeepSeek API docs, Image Search section: request fields for text_to_image, captured 28 December 2026](../../../assets/images/blog/deepseek-image-search-api-cover.png)

*DeepSeek's API docs, Image Search section (captured 28 December 2026). The request shape is the same raw JSON endpoint as text search.*

DeepSeek quietly added a second half to its Search API on **25 December 2026**: image search. It is not a new model and not a new endpoint — same `POST https://api.deepseek.com/v1/tools/search`, same Bearer key you already use for DeepSeek chat — just new values for the `type` field. Here is how it works, what it costs, and where it breaks.

## Three search types, one endpoint

| `type` | What it does | Required fields |
|---|---|---|
| `text` (default) | Web page search | `query` |
| `text_to_image` | Find images from a text description | `query` (sending `image` returns 400) |
| `image_to_image` | Find similar images from an image, optionally cropped to a region and/or with a text hint | `image` (exactly one of `image.url` or `image.base64`) |

Auth is unchanged: `Authorization: Bearer <DeepSeek API Key>` plus `Content-Type: application/json`. `count` defaults to 10 and accepts 1–50. Unknown fields are ignored rather than rejected, so a typo can silently drop your intent — check the response `type` field to confirm what actually ran.

## Text-to-image: one curl

```bash
curl https://api.deepseek.com/v1/tools/search \
  -H "Authorization: Bearer $DEEPSEEK_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "type": "text_to_image",
    "query": "DeepSeek V4 release poster",
    "count": 5
  }'
```

## Image-to-image: URL, base64, or a cropped region

```bash
curl https://api.deepseek.com/v1/tools/search \
  -H "Authorization: Bearer $DEEPSEEK_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "type": "image_to_image",
    "image": {
      "url": "https://example.com/screenshot.png",
      "region": {"x_min": 0.15, "y_min": 0.10, "x_max": 0.85, "y_max": 0.90}
    },
    "query": "same style poster",
    "count": 5
  }'
```

The `region` coordinates are relative `[0, 1]` values; only the cropped part is searched. That is the feature aimed at screen-reading agents — a computer-use agent can box a component in a screenshot and look for the same part online instead of describing it in words. For inline images use `image.base64` (standard base64, **no** `data:` prefix, decoded ≤ 32 MiB).

## Limits, billing, and the QPS budget

| Item | Official value |
|---|---|
| Formats | JPEG, PNG, GIF (first frame only), WebP |
| Image dimensions | 10 px – 8192 px per side |
| Image size / request body | 32 MiB / 48 MiB |
| `image.url` length | ≤ 8192 characters, HTTP(S) with a host, no credentials |
| `count` | 1–50, default 10 |
| Price | **$0.75 per 1,000 successful requests** (text and image search same price; DeepSeek's Chinese pages quote RMB 5) |
| Billable condition | HTTP 200 **and** non-empty `results` |
| QPS | 100 per account, shared between text and image search |

![DeepSeek API docs, Billing section: $0.75 per 1,000 successful requests, only HTTP 200 with non-empty results is billed](../../../assets/images/blog/deepseek-image-search-api-2.png)

*The Billing section of the same page, captured 28 December 2026: "only when it returns HTTP 200 and a non-empty `results` array".*

The billing rules are unusually generous: failed calls, empty results, timeouts, and image requests rejected before the search (bad URL, wrong format) are not charged, and returning 50 results costs the same as returning 1. At 100 QPS the ceiling is 360,000 requests an hour, or about $270. One more distinction worth knowing: searches DeepSeek's model runs through **server-side tools** (web tools, the Responses API `web_search`, Web Search in Claude Code, DeepSeek Harness on server-side search) are not billed per search — only tokens. Calls you make to `/v1/tools/search` yourself, such as Codex Alpha Search or Harness with the Search API provider, are billed at $0.75/1,000.

## What comes back

Each result has `title`, `url`, `snippet`, `summary`, `site_name`, `site_icon`, `date`, `rerank_score` (0–3, with **1.5 or above** considered high quality) and `authority` (0–4, **3 or above** highly authoritative, `-1` unknown). Image results add an `image` object:

- `image.originurl` — original image URL on the source page; may be missing and is not guaranteed to load.
- `image.url` / `image.thumbnail_url` — temporary links from DeepSeek's image service, usable without an API key and not billed. They **expire after 7 days** (an expired link returns HTTP 410; a modified link 404), and the URL format is explicitly not part of the API contract. Download what you need, or re-run the search.
- `image.image_alt` — alt text of the matched image.

With `need_content: true`, text search returns `content` as a string, while image search returns it as an **array of interleaved text and image segments** (`{"type":"text","text":...}` / `{"type":"image","img_url":...,"img_alt":...}`). That ordering is the useful part for RAG: the model sees where an image sat in the page.

## Errors to handle explicitly

| Status | Meaning |
|---|---|
| 400 | Bad headers/body/fields; for image search, the query image may be unavailable, invalid or unsupported. A content-review block returns `400` with message **`Content Exists Risk`** |
| 402 | Insufficient balance — top up, do not retry |
| 408, 429, 5xx | Timeout, QPS limit, internal error — wait and retry |
| 503 | "The image preprocessing service is busy. Retry later." |
| 410 / 404 on an image link | Expired / invalid LINK, not a failed search — run the search again |

The API is read-only, so retries are cheap when nothing was billed. Treat `Content Exists Risk` separately in your UI; a generic "search failed" message will confuse end users.

## Can you use it through Poixe AI? Not today

We tested on **28 December 2026**: `POST https://api.poixe.com/v1/tools/search` returns **404 page not found**. Poixe AI proxies chat models at OpenAI-compatible `https://api.poixe.com/v1` (and native Anthropic Messages without `/v1`, at 8 折 of list price, $5 minimum top-up, 188 model IDs listed that day), but the Search API is a separate tool endpoint and is not proxied. So plan for two keys if you use both: a DeepSeek official key for `/v1/tools/search`, and any chat provider (Poixe, DeepSeek, others) for the model that reads the results.

## Sources

- [DeepSeek API change log, 2026-12-25: Search API now supports image search](https://api-docs.deepseek.com/updates)
- [DeepSeek Web Search guide](https://api-docs.deepseek.com/guides/search/) — request fields, image limits, response fields, image links, errors, billing, rate limits
- [DeepSeek Search API reference](https://api-docs.deepseek.com/api/search/)
- [Poixe AI model list](https://api.poixe.com/v1/models) (188 IDs, queried 2026-12-28) and direct test of `POST https://api.poixe.com/v1/tools/search` returning 404 on 2026-12-28; [Poixe pricing](https://poixe.com/pricing)
