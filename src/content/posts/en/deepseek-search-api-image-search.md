---
title: "DeepSeek Search API image search: $0.75 per 1,000 requests, same price as text search (December 2026)"
pubDatetime: 2026-12-25T22:20:00Z
modDatetime: 2026-12-25T22:20:00Z
description: "DeepSeek added text-to-image and image-to-image search to its Search API on Dec 25, 2026: $0.75 per 1,000 successful requests, up to 50 results per call, request fields, response schema and the billing traps."
tags: [deepseek, api-pricing, search-api, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/deepseek-search-api-image-search-cover.png"
---

![DeepSeek API docs, Image Search section: text_to_image and image_to_image request fields plus a curl example](../../../assets/images/blog/deepseek-search-api-image-search-cover.png)

*DeepSeek's Web Search guide, Image Search section (screenshot 2026-12-26). Image: api-docs.deepseek.com.*

DeepSeek's December 25 changelog entry is one line: "Search API now supports image search". No new model, no new price — the same `POST https://api.deepseek.com/v1/tools/search` endpoint now accepts two extra `type` values, `text_to_image` and `image_to_image`, and image search is billed at the same rate as text search: **$0.75 per 1,000 successful requests**.

I did not have a DeepSeek key on hand to fire a live query, so every field, limit and price below is read off DeepSeek's API docs and pricing page (checked 2026-12-26).

## Three search types on one endpoint

The Search API is a raw JSON endpoint with the same bearer auth as the DeepSeek chat API.

| `type` | What you send | What you get back |
|---|---|---|
| `text` (default) | a query string | web pages |
| `text_to_image` | a query string | results containing images and text |
| `image_to_image` | one image, optionally plus a text query and a crop region | results containing images and text |

Both image modes are powered by DeepSeek's in-house search engine, not a third-party vision index.

## Pricing: one number, two units

| Item | Unit | Price |
|---|---|---|
| Search API (text and image search) | Per 1,000 successful requests | $0.75 |
| Fetch API | Per 1,000 successful requests | $0.75 |

![DeepSeek Models & Pricing page, Search & Fetch API Pricing table: Search API $0.75 per 1,000 requests](../../../assets/images/blog/deepseek-search-api-image-search-2.png)

*The Search & Fetch API Pricing table on DeepSeek's pricing page (screenshot 2026-12-26). Image: api-docs.deepseek.com.*

The billing rules matter more than the number:

- A request is billable **only when it returns HTTP 200 and a non-empty `results` array**. Failed requests, empty results, timeouts, and image searches that fail before the search (bad or unreachable query image) are free.
- `count` does not change the price. Whether you ask for 1 result or 50, it is $0.75 per 1,000 requests. At `count: 50`, a single request can carry up to 50 images, which works out to about $0.015 per image if every slot fills.
- Text search and image search share the same price **and** the same QPS quota — one busy image pipeline slows your text searches too.
- 10,000 successful calls cost $7.50.

## Calling text-to-image search

`type` and `query` are required; `image` is not accepted here and returns a 400.

```bash
curl https://api.deepseek.com/v1/tools/search \
  -H "Authorization: Bearer <DeepSeek API Key>" \
  -H "Content-Type: application/json" \
  -d '{
    "type": "text_to_image",
    "query": "DeepSeek V4 release poster",
    "count": 5
  }'
```

## Calling image-to-image search

Send the query image as exactly one of `image.url` or `image.base64` (raw base64, no `data:` prefix). `query` becomes optional, and `image.region` lets you search only part of the picture using relative `[0,1]` coordinates.

```bash
curl https://api.deepseek.com/v1/tools/search \
  -H "Authorization: Bearer <DeepSeek API Key>" \
  -H "Content-Type: application/json" \
  -d '{
    "type": "image_to_image",
    "image": {
      "url": "https://example.com/poster.png",
      "region": {"x_min": 0.15, "y_min": 0.10, "x_max": 0.85, "y_max": 0.90}
    },
    "query": "same style poster",
    "count": 5
  }'
```

Image limits: JPEG, PNG, GIF (first frame) or WebP; 10 px to 8192 px per side; decoded base64 up to 32 MiB; `image.url` at most 8,192 characters and no credentials; request body up to 48 MiB.

## What a result looks like

Each item in `results` carries the best-matching image and the page it came from: `image.originurl`, `image.image_alt`, `image.url`, `image.thumbnail_url`, a `rerank_score` from 0 to 3 (1.5+ counts as high quality), `title`, `url`, `snippet`, `summary`, `site_name`, `site_icon`, `date` (UTC+8, RFC 3339) and `authority` (0 to 4, -1 unknown). `content` here is an array of interleaved segments — `{"type":"text","text":"..."}` and `{"type":"image","img_url":"...","img_alt":"..."}` — not the plain string text search returns.

## The 7-day link trap

`image.url` and `image.thumbnail_url` are temporary links served by DeepSeek's image service. They work without an API key and are not billed, but they expire after 7 days (expired returns HTTP 410, invalid or modified returns 404) and the format is explicitly not part of the API contract. If your app stores results, download the bytes; do not keep the URL as a database column and hope.

## Errors worth handling

| Status | Meaning |
|---|---|
| 400 | Bad body or field value; for image search, an unusable query image; also `Content Exists Risk` when the query image is blocked by content review |
| 401 / 402 | Missing or invalid key / insufficient balance |
| 408 / 504 | Request body read timeout / downstream timeout |
| 413 | Body over 48 MiB |
| 429 | Search QPS limit exceeded |
| 503 | Image preprocessing service is busy — retry later |

The API is read-only. Retry 408, 429 and 5xx; top up on 402; do not retry other 4xx without changing the request.

## The billing detail people miss

Since 12:00 Beijing time on November 18, 2026, **server-side** search and fetch tool calls triggered while calling a model are not billed per request at all — results are appended to the model context and billed as normal token usage. That covers the web tools, the `web_search` tool in the Anthropic and Responses APIs, Web Search in Claude Code, and search in DeepSeek Harness when the web search provider is DeepSeek server-side search or Auto (the default). Calls your code makes directly to the Search API — DeepSeek Harness with the provider set to DeepSeek Search API, or Codex Alpha Search — are the ones billed at $0.75 per 1,000.

So "image search is free if the model does it" and "$0.75 per 1,000 if you do it" are both true, depending on where the call originates.

## Where a gateway like Poixe AI fits

The Search API is a tool endpoint on `api.deepseek.com`, authenticated with a DeepSeek key. It is not a chat model, so it does not appear in aggregator `/v1/models` lists — including [Poixe AI](https://poixe.com/pricing)'s, which lists chat models only. If you route DeepSeek chat models through Poixe AI you still pay the discounted official rate (8.0 折: `deepseek-v4-flash` lists at about $0.30/$1.19 per million input/output tokens, roughly $0.24/$0.96 after the discount), and you still call the Search API directly at DeepSeek for image search.

## Sources

- [DeepSeek API changelog — 2026-12-25, "Search API now supports image search"](https://api-docs.deepseek.com/updates/)
- [DeepSeek API docs — Web Search guide (image search request fields, limits, response, errors, billing)](https://api-docs.deepseek.com/guides/search/)
- [DeepSeek API docs — Models & Pricing, Search & Fetch API Pricing](https://api-docs.deepseek.com/quick_start/pricing/)
- [Poixe AI pricing (8.0 折, official list prices)](https://poixe.com/pricing)
