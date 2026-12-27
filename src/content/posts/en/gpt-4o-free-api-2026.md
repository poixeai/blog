---
title: "gpt-4o free API in December 2026: gpt-4o:free still answers, bills $0 — and OpenAI shuts gpt-4o down on January 14"
pubDatetime: 2026-12-27T05:20:00Z
modDatetime: 2026-12-27T05:20:00Z
description: "Poixe's docs use gpt-4o:free as the example for the :free suffix. Tested on 2026-12-27: it still returns 200 as gpt-4o-2024-11-20, the billing counter does not move, nine :free IDs answer — then the daily cap hits with 429 rpd_limit_exceeded. OpenAI's deprecations page lists gpt-4o, gpt-4o-mini and gpt-4.1 for shutdown on Jan 14, 2027."
tags: [gpt-4o, free-models, openai, api-gateway, poixe]
draft: false
ogImage: "../../../assets/images/blog/gpt-4o-free-api-2026-cover.png"
---

![Poixe Docs, Model Naming — 3. Suffix: free models :free, with the gpt-4o:free example and three rules](../../../assets/images/blog/gpt-4o-free-api-2026-cover.png)

*Screenshot: docs.poixe.com, API Reference → Model Naming, the `:free` suffix section. The docs' own example is `gpt-4o:free`. Captured 2026-12-27.*

Search "gpt-4o free API" and you get a pile of pages that were true in 2024. It is December 2026: OpenAI's deprecations page has **gpt-4o, gpt-4o-mini, gpt-4.1 and gpt-4.1-mini on a January 14, 2027 shutdown date**, and Poixe's `:free` suffix is the only "free" that still exists on a relay. So I tried it: is `gpt-4o:free`, the exact string in Poixe's documentation, still callable, and is it still free?

Short answer: **yes, on December 27, 2026 it returned 200 as `gpt-4o-2024-11-20`, and it did not move the billing counter.** The longer answer is the daily cap you hit ten minutes later.

## What I ran

Between **13:04 and 13:14 CST on 2026-12-27** I sent 18 `:free` model IDs to `POST https://api.poixe.com/v1/chat/completions` with `max_tokens: 8` and the prompt "Reply with the single word OK." Two passes: the first at 13:04, a second at 13:09 and 13:11 to see what the 429s meant.

Nine of the 18 answered 200:

| Requested model | `response.model` returned | Status |
| :--- | :--- | :--- |
| `gpt-4o:free` | `gpt-4o-2024-11-20` | 200 |
| `gpt-4o-mini:free` | `gpt-4o-mini-2024-07-18` | 200 |
| `gpt-4.1:free` | `gpt-4.1-2025-04-14` | 200 |
| `gpt-4.1-mini:free` | `gpt-4.1-mini-2025-04-14` | 200 |
| `gpt-4.1-nano:free` | `gpt-4.1-nano-2025-04-14` | 200 |
| `gpt-5:free` | `gpt-5-2025-08-07` | 200 (2nd pass) |
| `gpt-5-mini:free` | `gpt-5-mini-2025-08-07` | 200 |
| `gpt-5-nano:free` | `gpt-5-nano-2025-08-07` | 200 |
| `gemini-2.5-flash:free` | `gemini-2.5-flash` | 200 |

The `:free` suffix is stripped before the request reaches the upstream, and the reply tells you which snapshot you actually got. `gpt-4o:free` is not a special free model — it is the same `gpt-4o-2024-11-20` snapshot that a paid `gpt-4o` call lands on, just not billed.

## Is it actually $0?

I read `GET /dashboard/billing/usage` before and after. The counter went from `5951.7506640553465` to `5951.7506640553465` — identical to the last digit, with a successful `gpt-4o-mini:free` call in between. Paid requests normally move that number within seconds; a free request does not move it at all.

Mind the caveat from the free page's bucket table (read 2026-12-26): free requests run on two shared buckets with their own RPM and daily counts (big cup 2 rpm / 5 rpd, small cup 20 rpm / 50 rpd on a free account) and small per-request token caps. Free is for smoke tests, not for a batch job.

## The rules the docs state — and what the API actually said

Poixe's Model Naming page lists three rules for `:free`: not every model supports it, it **can only use default routing** (no provider prefix), and it **can only use the OpenAI Chat Completions endpoint**. I tried to break all three:

- `POST /v1/responses` with `gpt-5-nano:free` → **400**, message: `Free models are only available via /v1/chat/completions.`
- `POST /v1/messages` with `gpt-5-nano:free` → **400**, `Model gpt-5-nano is not allowed for provider default under relay format anthropic_messages.` (the `:free` is stripped in the error text)
- `openai/gpt-5-nano:free` on chat completions → **404** from OpenAI: `The model \`gpt-5-nano\` has been deprecated`. The prefix wins, the suffix is dropped, and the request goes out as a paid call to that provider.
- Gemini native path `POST /v1beta/models/gemini-2.5-flash:free:generateContent` → **200** with `OK.` despite the "chat completions only" rule. I could not confirm which bucket paid for it, so treat this as an undocumented exception rather than a feature.

## Where the free IDs break

The rest of the list did not answer, and the error bodies are informative:

| `:free` ID | Result | Error type / message |
| :--- | :--- | :--- |
| `gpt-5:free`, `gpt-5.2:free`, `o4-mini:free` | 429 | `rpm_limit_exceeded` — "Too many requests. Please try again later or switch to a paid model." |
| `gpt-4o:free`, `gpt-4.1:free`, `gpt-5.2:free`, `o4-mini:free` (2nd pass) | 429 | `rpd_limit_exceeded` — "You have reached the daily limit for free requests. Please try again tomorrow or switch to a paid model." |
| `o3:free`, `claude-sonnet-5-6:free`, `gemini-3.5-flash:free`, `deepseek-flash:free`, `grok-4.7:free`, `kimi-k3:free` | 500 | `internal_error`, note: "This error was generated by the system, not from any upstream provider." |
| `qwen3-235b-a22b:free` | 503 | `model_overloaded` |

Two things are worth reading off that table.

**The quota is not one counter shared by every `:free` ID.** At 13:09:39 CST `gpt-4o:free` and `gpt-4.1:free` came back `rpd_limit_exceeded`, and in the same half-minute `gpt-4o-mini:free` returned 200 — twice. The buckets behind `:free` are separate, which is why one model's "daily limit" does not mean you are locked out of free calls altogether.

**A 500 from a `:free` ID means "not served", not "you broke it".** The response says the error came from the system and not from any upstream provider, so a valid model name still has no free route attached. Also: you cannot discover this list from `/v1/models` — **0 of the 188 IDs it returned today contain `:free`**. The free page claims roughly 106 of 188 models are free; our own tally on 2026-12-26 found 80 `:free` IDs that actually answer.

## What to do with this information

- **Smoke tests, prompt evaluations and "does my SDK send the right body" checks**: `gpt-4o:free` and `gpt-4o-mini:free` still work and cost nothing. Keep `max_tokens` small and expect 4,000-token input caps.
- **Anything that runs tomorrow**: gpt-4o, gpt-4o-mini, gpt-4.1 and gpt-4.1-mini all shut down at OpenAI on **January 14, 2027**; OpenAI's deprecation row points at `gpt-6-luna` as the replacement, which is already in the same model list.
- **CLI agents and structured output**: free models only speak Chat Completions on the default route, so Claude Code (Anthropic Messages) and Responses-API clients cannot use them.
- **When you need real work done**: the paid side of the same key is 8.0 折 on list price, from $5 top-up, and gets the full 188-ID list plus cloud model IDs. Point `OPENAI_BASE_URL` at `https://api.poixe.com/v1` and use `https://api.poixe.com` for Anthropic Messages (no `/v1`).

![Poixe Docs, Models page — Free models section: add the :free suffix to the model name](../../../assets/images/blog/gpt-4o-free-api-2026-2.png)

*Screenshot: docs.poixe.com, Models & Pricing → Models, the "Free models" section. Captured 2026-12-27.*

## Sources

- Poixe Docs, Model Naming (`:free` suffix rules and the `gpt-4o:free` example): https://docs.poixe.com/en/api-reference/introduction/model-naming
- Poixe Docs, Models (Free models section): https://docs.poixe.com/en/docs/models-pricing/models
- Poixe free model program and quotas: https://poixe.com/products/free
- OpenAI deprecations page (gpt-4o, gpt-4o-mini, gpt-4.1, gpt-4.1-mini → Jan 14, 2027; replacement gpt-6-luna): https://developers.openai.com/api/docs/deprecations
- Requests and billing reads, 2026-12-27 13:04–13:14 CST, `https://api.poixe.com` (18 `:free` IDs, plus `/v1/responses`, `/v1/messages` and Gemini Content probes)
- Earlier Poixe coverage on this blog: `poixe-free-models-list-2026` (106 claimed vs 80 working IDs, 2026-12-26), `gpt-4o-shutdown-legacy-model-prices` (legacy IDs and 503s, 2026-12-27)
