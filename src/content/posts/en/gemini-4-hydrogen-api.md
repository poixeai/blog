---
title: "Gemini 4 Hydrogen API: exact model name, price per million tokens, and whether it's free (December 2026)"
pubDatetime: 2026-12-28T05:06:00Z
modDatetime: 2026-12-28T05:06:00Z
description: "Gemini 4 Hydrogen's model ID is gemini-4-hydrogen — no preview suffix, and not gemini-hydrogen. Google lists $1.50 input / $7.50 output / $0.075 cache reads per million tokens and includes it on the free tier (data used to improve products); Poixe AI charges $1.20 / $6.00 / $0.06 at 8 折 and does not list it as free. Thinking levels, the unified 1M window, migration traps and two working curl requests."
tags: [gemini-4-hydrogen, gemini, api-pricing, poixe-ai, google-gemini]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-hydrogen-api-cover.png"
---

![Google AI Studio's "What's new in Gemini Hydrogen" page, captured 28 December 2026](../../../assets/images/blog/gemini-4-hydrogen-api-cover.png)

*Google AI Studio's Gemini Hydrogen page, captured 28 December 2026. The migration prompt in the callout is Google's own suggestion.*

"Gemini 4 Hydrogen" has three smells of a name that trips people up: the number is in the model ID for some models and not others, the word "Hydrogen" sounds like a code name rather than a shipping product, and the free tier rules differ from Carbon and Neon. Here is the short version: the API string is **`gemini-4-hydrogen`**, it costs **$1.50 / $7.50 per million input/output tokens** on Google's list, it is **free on Google's free tier but not free on Poixe AI**, and Poixe bills it at **$1.20 / $6.00** (8 折).

## Model name and model ID

Google's changelog dates Gemini Hydrogen to **12 November 2026**, when it also introduced a fourth `xhigh` thinking level and became the default model behind the Antigravity agent in Gemini Managed Agents. The model card lists the code as a single stable string:

- **Model ID:** `gemini-4-hydrogen`
- **There is no `gemini-hydrogen`.** Gemini Helium ships as `gemini-helium` with no generation number, which is exactly why people guess wrong here. Copy the string from the docs instead of deducing it from the marketing name.
- Google calls Hydrogen its default general-purpose model for everyday coding, interactive web apps, tool-using agents and parallel subagents, and the recommended upgrade path from `gemini-3.8-flash`.
- On Poixe AI the same string works: the gateway listed **188 model IDs** in total when checked on **28 December 2026**, `gemini-4-hydrogen` among them.

![Google AI Studio's "New model" table: gemini-4-hydrogen with thinking levels low, medium, high (default) and xhigh](../../../assets/images/blog/gemini-4-hydrogen-api-2.png)

*The "New model" table on Google's Gemini Hydrogen page, 28 December 2026.*

## Price per million tokens

| Line (Standard, per 1M tokens) | Google list price | Poixe AI at 8 折 |
|---|---|---|
| Input | $1.50 | **$1.20** |
| Output (thinking tokens billed here) | $7.50 | **$6.00** |
| Context cache read (implicit only) | $0.075 | **$0.06** |
| Free tier | Free of charge | Not in Poixe's free list |

Google counts every token the model processes, including thinking tokens and the internal tool instructions it injects when grounding is on. Grounding with Google Search is separate: 5,000 free search requests per month shared across all Gemini 3 and newer models, then $14 per 1,000 requests with a daily cap of 1,500. Batch, Flex and Priority tiers exist but do not change the per-token table above.

Poixe's numbers come from its public price table (`backend.poixe.com/api/tool/price_v2`, queried 28 December 2026): list $1.50 / $0.075 / $7.50, `level_config` 0.8. Top-ups start at **$5**.

## Is Gemini 4 Hydrogen free?

It depends which door you come through, and this is the part the marketing page does not spell out in one line:

- **Google AI Studio free tier: yes.** Input, output and cache reads are listed as "Free of charge". But the same table says **"Used to improve our products: Yes"** on the free tier and "No" on paid — so free traffic is training data. Rate limits are also lower on the free tier; check the live numbers for your project in AI Studio's rate-limit page rather than budgeting on a blog table.
- **Poixe AI: no.** Poixe's price table marks free models with a `free_group` field (`small_cup` or `large_cup`). On the 28 December snapshot, the only Gemini models carrying it were `gemini-2.5-flash`, `gemini-2.5-flash-lite` and `gemini-3-flash-preview`. Hydrogen is metered.

## What it costs in real workloads

Two worked examples at Poixe's 8 折 prices, compared with the neighbouring Gemini models:

| Workload | `gemini-4-hydrogen` | `gemini-4-neon` | `gemini-4-carbon` | `gemini-3.8-flash` |
|---|---|---|---|---|
| 50k input + 3k output | **$0.078** | $0.156 | $0.208 | $0.039 |
| 1M input + 1M output | **$7.20** | $14.40 | $19.20 | $3.60 |
| 100 × (50k in + 3k out) | **$7.80** | $15.60 | $20.80 | $3.90 |

One timing detail matters for budgets: **Gemini 3.8 Flash's list price doubles on 1 January 2027** to $1.50 / $7.50 — the same as Hydrogen. From that date Hydrogen is not the expensive option any more, and it keeps a cheaper cache read ($0.075 versus Flash's new $0.15) plus the unified 1M window. If you are deciding where to move a 3.8 Flash workload, this is the comparison to run.

## Thinking levels, context and the traps

- **Four thinking levels:** `low`, `medium`, `high` (default) and `xhigh`. Hydrogen **rejects `minimal` with an error** — that fifth level was added later by Gemini Helium. Hydrogen defaults to `high`, not `medium`, which changes token spend if you migrate silently from a Gemini 3 model.
- **One 1,048,576-token window** shared by input, thinking and output, instead of the split 1M-in / 64K-out budget on 3.8 Flash. Synchronous output caps at 65,536 tokens per hop; longer answers need `background: true` (or client-side continuation). Setting `background` without `max_output_tokens` still stops at 65,536.
- **Sampling parameters are gone.** `temperature`, `top_p` and `top_k` are ignored if in range and return a **400** if out of range. Removing them is the safe move.
- **No explicit caching.** `cachedContents` and `caches.create` are unsupported — drop `cached_content` from requests. Implicit caching runs by default on prompts of at least **4,096 tokens** with a 95% read discount. From **12 January 2027**, Google charges 1.25× the input rate for cache writes on all Gemini 4 models with a default five-minute TTL.
- **Capability gaps:** text, image, video, audio and documents in, text out. No image generation, no Live API, no audio output. Code execution, computer use, file search, function calling, structured outputs, URL context and Search/Maps grounding are supported.
- **Tool calls must be declared.** Prompting the model to emit raw JSON tool calls with zero declared tools can return `MALFORMED_FUNCTION_CALL`; use native function calling or structured outputs.

## How to call it

OpenAI-compatible request against Poixe AI:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gemini-4-hydrogen","messages":[{"role":"user","content":"ping"}],"max_tokens":16}'
```

Gemini-native request, if you need `thinkingLevel` and other Gemini-only fields:

```bash
curl "https://api.poixe.com/v1beta/models/gemini-4-hydrogen:generateContent" \
  -H "x-goog-api-key: $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -X POST \
  -d '{"contents":[{"parts":[{"text":"ping"}]}]}'
```

Anthropic-compatible clients use `https://api.poixe.com` as the base URL **without** `/v1`. Confirm the ID is live before you wire anything permanent:

```bash
curl -s https://api.poixe.com/v1/models | grep -o '"id":"gemini-4-hydrogen"'
```

## Sources

- [What's new in Gemini Hydrogen (Google AI Studio)](https://aistudio.google.com/docs/whats-new-gemini-4-hydrogen) — model table, thinking levels, migration checklist, antipatterns
- [Gemini Hydrogen model card](https://aistudio.google.com/docs/models/gemini-4-hydrogen) — token limits, capabilities, latest update November 2026
- [Gemini Developer API pricing](https://ai.google.dev/gemini-api/docs/pricing) — $1.50 / $7.50 / $0.075, free tier rows, 12 January 2027 cache-write change
- [Gemini API release notes](https://ai.google.dev/gemini-api/docs/changelog) — 12 November 2026 entry for `gemini-4-hydrogen`
- [Gemini API rate limits](https://aistudio.google.com/docs/rate-limits) — free and paid tier limits
- [Poixe AI model list](https://api.poixe.com/v1/models) (188 IDs) and price table `https://backend.poixe.com/api/tool/price_v2`, both queried 2026-12-28; [Poixe pricing](https://poixe.com/pricing)
