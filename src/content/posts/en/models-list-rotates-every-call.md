---
title: "/v1/models changes on every call: created is 'now', ?limit is ignored, the order rotates, and GET /v1/models/{id} is a 404 (December 2026)"
pubDatetime: 2026-12-27T02:15:00Z
modDatetime: 2026-12-27T02:15:00Z
description: "Four calls to api.poixe.com/v1/models in the same minute returned 188 IDs in four different orders, every entry stamped with the request's own timestamp as created. ?limit and ?offset do nothing, GET /v1/models/gpt-5.2 returns a plain 404, and the endpoint needs no API key at all."
tags: [api-gateway, openai, model-list, api-design]
draft: false
ogImage: "../../../assets/images/blog/models-list-rotates-every-call-cover.png"
---

![Poixe Docs, List Models page: GET https://api.poixe.com/v1/models with the JSON response example](../../../assets/images/blog/models-list-rotates-every-call-cover.png)

*Screenshot: docs.poixe.com, Extension APIs → List models. Note the response example: every model in it carries the identical `created` value, `1769695549`. Captured 2026-12-27.*

`GET /v1/models` is the endpoint every OpenAI-compatible client hits first: Cline, Continue, Cherry Studio, OpenCode, your own model picker. It has exactly the right shape — `{"object":"list","data":[{"id","created","object","owned_by"}]}` — and three behaviours that are easy to trip over.

I called it seven times in the same minute on **December 27, 2026 (10:04–10:05 CST)**, from one machine, with and without a key.

## 1. `created` is the moment you asked

Every entry in a response shares one `created` value, and that value is the current Unix time:

| Call | `created` | Actual time | IDs |
| :--- | ---: | :--- | ---: |
| 1 | 1798337072 | 10:04:32 CST | 188 |
| 2 | 1798337073 | 10:04:33 CST | 188 |
| 3 | 1798337074 | 10:04:34 CST | 188 |
| 4 | 1798337074 | 10:04:34 CST | 188 |

The docs describe `created` as "the model creation time (Unix timestamp in seconds)". In practice nothing is being created — the whole list is regenerated with the clock value on each request, and `gpt-4o-mini` gets the same "creation time" as `gpt-6.3-astra`. The docs' own example is consistent with this: all six models in it share `1769695549`, which resolves to 2026-01-29 14:05:49 UTC.

![Poixe Docs, List Models response structure: created integer — The model creation time (Unix timestamp in seconds)](../../../assets/images/blog/models-list-rotates-every-call-2.png)

*Screenshot: docs.poixe.com, List Models → Response structure (the `data[]` fields are hidden behind a "Show data[] fields" disclosure). `created` is documented as the model creation time; measured, it is the request time.*

## 2. The order is different every call

The list is grouped into eight family blocks, and those blocks always appear in the same cyclic order:

`kimi → openai → deepseek → claude → gemini → grok → doubao → qwen → (back to kimi)`

What changes is where the list starts and how the IDs inside each block are ordered. Four calls in one minute, four different sequences:

| Call | Starts with block | First five IDs |
| :--- | :--- | :--- |
| 1 | qwen | `qwen-max-2025-01-25`, `qwen-plus`, `qwen-plus-latest`, `qwen-turbo`, `qwen3-235b-a22b-instruct-2507` |
| 2 | grok | `grok-2-1212`, `grok-4-latest`, `grok-4.5`, `grok-3-mini`, `grok-3-mini-beta` |
| 3 | gemini | `gemini-helium`, `gemini-3.5-flash`, `gemini-3-pro-image`, `nano-banana-2`, `nano-banana` |
| 4 | gemini | `gemini-4-hydrogen`, `gemini-3.8-flash`, `gemini-3.5-flash-lite`, `gemini-4-carbon`, `gemini-3.6-flash` |

Hashes of the ID sequence differed on all four. Three more calls a few seconds later started with `kimi`, `claude` and `grok` — still 188 IDs, still a different sequence.

## 3. No auth, no pagination, no single-model lookup

- **No key required.** `curl https://api.poixe.com/v1/models` with no headers returns 200; so does a request with `Authorization: Bearer sk-invalid-test`. The docs say so explicitly ("This endpoint does not require authentication").
- **`?limit` and `?offset` are ignored.** `?limit=2`, `?limit=5`, `?offset=10` and `?limit=2&offset=10` each returned all 188 objects.
- **`GET /v1/models/gpt-5.2` is a 404** with the body `404 page not found` — plain text, not an OpenAI-style JSON error. OpenAI's own API has that endpoint (`GET /v1/models/{model}`), so SDK calls like `client.models.retrieve("gpt-5.2")` will fail here.
- **Nothing but four fields.** No price, no context window, no modality, no `:free` marker. A picker built only from this endpoint cannot show any of that.

## What breaks because of it

**"New model" alerts fire on every poll.** A watcher that compares the raw body (or the ID order) sees a change every single time, twice over: the order shuffles and `created` moves. Compare sorted ID sets instead:

```python
import json, pathlib, requests

ids = sorted(m["id"] for m in requests.get("https://api.poixe.com/v1/models").json()["data"])
p = pathlib.Path("models.json")
old = set(json.loads(p.read_text())) if p.exists() else set()
new = set(ids)
print("added:", sorted(new - old), "removed:", sorted(old - new))
p.write_text(json.dumps(ids))
```

**"Newest models first" sorting is a coin flip.** Every entry has the same `created`, so a sort by that field falls back to input order — which is random. Sort by anything stable, or keep your own snapshot.

**Pagination loops never end.** A client that keeps asking for `?limit=100&offset=0,100,200…` gets 188 records every round; if it appends without de-duplicating it builds a duplicate list, and if it stops on "fewer than limit returned", it never stops.

**ID validation has to go through the list.** With no retrieve endpoint, checking whether a model name exists means fetching all 188 and searching — which is fine, but cache it, because the list is not cheap to diff.

## A stable version, if you need one

Fetch once, sort, cache, and re-check on a schedule: the docs promise the contents change "as models are added to or removed", and the only stable parts of the response are the `id` and `owned_by` values. Prices are not in the endpoint at all — those live on poixe.com/pricing (80% of list price, top-up from $5) and in the price feed the site uses.

## Sources

- Poixe Docs, List models (`GET /v1/models`, response structure, "does not require authentication"): https://docs.poixe.com/en/api-reference/extension-api/models/overview
- Poixe model list: https://api.poixe.com/v1/models (7 calls, 2026-12-27 10:04–10:05 CST; 188 IDs each)
- OpenAI API reference, List models (for the `GET /v1/models/{model}` behaviour this endpoint lacks): https://platform.openai.com/docs/api-reference/models/list
- Poixe pricing and top-up: https://poixe.com/pricing — 80% of list price, top-up from $5
