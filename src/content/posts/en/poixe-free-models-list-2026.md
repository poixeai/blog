---
title: "Poixe free models list 2026: 106 names, 80 working IDs, 26 dead ones (and a typo)"
pubDatetime: 2026-12-26T19:20:00Z
modDatetime: 2026-12-26T19:20:00Z
description: "Poixe says 106 of its 188 models are free. Only 80 have a callable :free ID — 26 are retired or misspelled, including the sample ID on the free page itself. Full ID list, quotas, measured rpm, and the errors, checked 2026-12-27."
tags: [poixe, free-models, api-gateway, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/poixe-free-models-list-2026-cover.png"
---

![Poixe free models page](../../../assets/images/blog/poixe-free-models-list-2026-cover.png)

*Poixe's free-model page: two chat buckets (大杯 / 小杯) with separate quotas, plus the CLI2API buckets. The sample code at the bottom still points at a retired model. Screenshot 2026-12-27.*

Poixe's free tier is advertised as a number: **188 models in total, 106 of them free, coverage over 56%**. That is what the page prints in its footer, and the backend agrees — `GET https://backend.poixe.com/api/tool/model_statistics` returns exactly `{"free_models":106,"total_models":188}`.

The number is real. What it hides is that "106" is a list of *names*, while the ID you actually send is `<name>:free` — and on December 27, 2026 only **80** of those 106 names have a working `:free` ID. The other 26 are retired or misspelled, and one of them is the example on Poixe's own page.

## Where the numbers actually come from

The free page is a single-page app, so the data behind it is easier to read from the API it calls (no key needed):

| Source | What it returns (2026-12-27 03:00 CST) |
| :--- | :--- |
| `poixe.com/products/free` | Page text: 188 models, 106 free, 56%+; four quota cards |
| `/api/tool/model_statistics` | `{"free_models":106,"total_models":188}` |
| `/api/tool/free_models` | 106 bare names, **no** `:free` suffix |
| `/api/tool/free_paid_models` | 268 IDs = the 188 current models + 80 `:free` variants |
| `/api/tool/free_model_summaries` | The 4 quota blocks as JSON |
| `api.poixe.com/v1/models` | 188 IDs — **zero** containing `:free` |

That last row is the gotcha: the model list endpoint shows no free models at all. If you only read `/v1/models`, the free tier doesn't exist.

## The 80 IDs that answer today

Every callable free ID is `<base>:free`, and the 80 fall into a handful of families:

| Family | Free `:free` IDs | Examples |
| :--- | ---: | :--- |
| GPT (incl. `gpt-oss`) | 26 | `gpt-4o-mini:free`, `gpt-5.2:free`, `gpt-oss-120b:free` |
| Doubao | 12 | `doubao-seed-1-6-250615:free` |
| Qwen | 12 | `qwen-max:free`, `qwen-plus:free` |
| Qwen3 | 10 | `qwen3-8b:free`, `qwen3-coder-480b-a35b-instruct:free` |
| Grok | 5 | `grok-4:free`, `grok-3-mini:free` |
| Gemini | 4 | `gemini-2.5-flash:free`, `gemini-3-flash-preview:free` |
| QwQ | 3 | `qwq-plus:free` |
| Claude | 2 | `claude-sonnet-4-5-20250929:free`, `claude-sonnet-4-20250514:free` |
| o1 / o3 / o4 | 6 | `o4-mini:free`, `o3-mini:free` |

A `200 OK` from three of them, verified in the same session:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" -H "Content-Type: application/json" \
  -d '{"model":"gpt-4o-mini:free","messages":[{"role":"user","content":"Reply with one word: OK"}],"max_tokens":8}'
# → 200, model echoed as gpt-4o-mini-2024-07-18
```

`gemini-2.5-flash:free` and `qwen3-8b:free` also returned 200 (the Qwen reply came back with 230 reasoning tokens for a one-word prompt).

## The 26 that don't

The remaining names in the 106 list have no `:free` variant at all, and calling the bare name gets you a 400:

| Retired / broken names | Count | Error on the ones we sampled |
| :--- | ---: | :--- |
| Claude 3 / 3.5 / 3.7 | 5 | 400 "deprecated" (`claude-3-5-haiku-20241022`) |
| DeepSeek chat / R1 / V3 / reasoner | 7 | 400 "unknown" (`deepseek-r1`) |
| Gemini 1.5, 2.0, 2.5 previews, 3 Pro preview | 11 | 400 "deprecated" (`gemini-1.5-flash`) |
| Kimi K2 | 2 | 400 "unknown" (`kimi-k2`) |
| `laude-haiku-4-5-2025100` | 1 | 400 "unknown" |

The last one is a typo in Poixe's own list — missing the `c` in `claude` and a digit in the date. And the free page's Node.js sample uses `claude-3-5-haiku-20241022:free` as its default model selector; that exact request returns **400 "The model you requested has been deprecated."**

## What the free quota actually is

The backend exposes the same four cards the page draws:

| Bucket | Requests/min | Requests/day (no top-up → after top-up) | Max per request |
| :--- | ---: | :--- | :---: |
| 大杯 (big cup) | 2 | 5 → 20 | 4,000 in / 2,000 out |
| 小杯 (small cup) | 20 | 50 → 1,000 | 4,000 in / 4,000 out |
| CLI2API · Claude Code (Anthropic Messages) | 10 | 200 → 200 | 100k tok/min, 2M tok/day |
| CLI2API · Codex (OpenAI Responses) | 20 | 1,000 → 1,000 | 200k tok/min, 10M tok/day |

The two chat buckets are not labelled per model anywhere — the page's three "view models" buttons all link to the generic `/pricing` page. The only way to tell is to measure: we sent 22 simultaneous requests to `gemini-2.5-flash:free` and **20 succeeded, 2 came back 429 `rpm_limit_exceeded`** (small cup, 20 rpm). `gpt-5.2:free` answered twice and rejected the third with the same 429 (big cup, 2 rpm).

Other measured limits:

- **4,000 input tokens is enforced.** A ~5k-token prompt returns 400 `The number of input tokens exceeds the maximum allowed for the free model.`
- **No rate-limit headers.** The 429 carries only `poixe-request-id` and `poixe-error-source: system` — no `retry-after`, no `x-ratelimit-remaining`. Your backoff has to be blind.
- **Heavy load is common.** Of 11 distinct `:free` IDs we tried, 4 answered 200, 2 were rate-limited (big cup), and **5 returned 503 `model_overloaded`** — including `claude-sonnet-4-5-20250929:free`, `grok-4:free`, `doubao-1-5-lite-32k-250115:free` and `qwen3-coder-480b-a35b-instruct:free`.

## The fine print worth reading twice

![Poixe pricing page with free badges](../../../assets/images/blog/poixe-free-models-list-2026-2.png)

*The same models on `/pricing`: a pink `free` badge next to a normal 8.0 折 price line. Free is a runtime flag, not a zero price. Screenshot 2026-12-27.*

- **Free and paid prices are shown side by side.** `gpt-4o` appears with a `free` badge and, in the next columns, $2.50 → $2.00 input. Chat Completions responses carry no cost field, so there is no way to confirm from the response that a free call was billed at $0 — the only evidence is the `free` flag and the separate quota counters.
- **It's an allowance, not a guarantee.** The page's own disclaimer says free models are for testing and integration checks, are not a paid service, and that the platform reserves the right to change the rules.
- **Discovery is undocumented.** `/api/tool/free_models` is an internal endpoint of the web app. It works without a key today; treat it as a convenience for checking the list, not a contract.

## Sources

- [poixe.com/products/free](https://poixe.com/products/free) — quotas, disclaimer, sample code (captured 2026-12-27 03:00 CST)
- `https://backend.poixe.com/api/tool/free_models`, `/free_paid_models`, `/free_model_summaries`, `/model_statistics` — unauthenticated, 2026-12-27 03:00 CST
- [Poixe Docs — Model naming (`:free` suffix rules)](https://docs.poixe.com/en/api-reference/introduction/model-naming)
- `https://api.poixe.com/v1/models` — 188 IDs, 0 with `:free`, 2026-12-27 03:10 CST
- Own requests to `https://api.poixe.com/v1/chat/completions`, 2026-12-27 03:05–03:15 CST (plain 200s, 429 bursts, 400s for retired and oversized requests)
- [poixe.com/pricing](https://poixe.com/pricing) — 8.0 折 price lines with `free` badges
