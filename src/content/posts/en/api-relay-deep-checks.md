---
title: "API relay test, part 2: 6 checks that catch hidden routing, dropped parameters and inflated token bills (December 2026)"
pubDatetime: 2026-12-26T15:12:00Z
modDatetime: 2026-12-26T15:12:00Z
description: "The checks most API relay guides stop before: read the fields nobody documents, send logprobs, count one prompt on three protocols, and inspect the last streaming chunk — all run against api.poixe.com on 2026-12-26."
tags: [api-relay, api-gateway, debugging, openai-api]
draft: false
ogImage: "../../../assets/images/blog/api-relay-deep-checks-cover.png"
---

![Poixe docs, Specifying a Model Provider (Routing)](../../../assets/images/blog/api-relay-deep-checks-cover.png)

*Poixe docs, "Specifying a Model Provider (Routing)": by default the relay picks any available upstream; a `provider/` prefix pins one — and may change the price.*

An API relay (中转站) is a black box between your code and a model. The first round of checks — does `/v1/models` answer, what does a bad key return, do all protocol routes exist, does `usage` match the price page, how long until the first byte, what happens at 120 seconds — is in our [earlier curl checklist](https://poixeai.github.io/blog/posts/en/api-relay-test-checklist/). This post assumes those pass and goes one level deeper: **which upstream actually answered, was my parameter honored, how many tokens am I really billed for, and what did the stream hide**.

Every number below comes from requests sent to `https://api.poixe.com/v1` between 23:00 and 23:10 CST on 2026-12-26 (the model list returned 188 IDs at that moment). No key material is printed.

![Poixe docs, List Models endpoint](../../../assets/images/blog/api-relay-deep-checks-2.png)

*Poixe docs, `GET /v1/models` — the list endpoint needs no key; on 2026-12-26 it returned 188 model IDs.*

## 1. Read the fields nobody documents

One normal `POST /v1/chat/completions` for `gpt-5.4-mini` with "Say OK." returned top-level keys:

`choices, created, id, model, object, prompt_filter_results, routing, service_tier, system_fingerprint, usage`

Look at two of them. `model` was **`gpt-5.4-mini-2026-03-17`** — the upstream snapshot, not the alias you asked for. And `routing.serving_pipereplica` changed between two back-to-back calls:

- call A: `d20261219161118-1f683388-default-r0-dp0-default`
- call B: `d20261212024548-1c4b549a-default-r2-dp0-default`

An Anthropic-style `POST /v1/messages` for `claude-haiku-5-5` exposed an even longer receipt: `model: "anthropic/claude-haiku-5.5"`, a `provider` field, `inference_geo: "global"`, `service_tier: "standard"`, `speed: "standard"`, `is_byok: false`, plus `usage.cost: 3.3e-06` and `cost_details.upstream_inference_cost: 3.3e-06` (prompt 1.3e-06 + completions 2e-06) for a 13-token prompt and 4-token answer.

**What to check:** is the upstream snapshot stable across ten calls? If the replica ID flips mid-day, expect output drift even with `temperature: 0`, and expect token counts to move (see probe 3). Poixe's docs list `provider/<model>` prefixes for pinning an upstream, and warn that a pinned provider "may change the price".

## 2. Send a parameter the upstream may ignore

Ask "Reply with one word: yes or no. Is 2+2=4?" with `logprobs: true, top_logprobs: 2`:

| Model | HTTP | `logprobs` in response | Verdict |
|---|---|---|---|
| `gpt-4o-mini` | 200 | yes | "Yes" at logprob -1.86e-06, "yes" at -13.50 |
| `gpt-5.4-mini` | 200 | yes | returned |
| `gpt-6.2-sol` | 200 | **no field at all** | silently dropped |
| `gemini-4-neon` (via `/chat/completions`) | 400 | — | Google's raw error: `Unknown name "logprobs"`, `Unknown name "seed"` |

Three different behaviors for one request: honored, silently ignored, or rejected by the upstream. A 200 only means someone answered; it never proves your parameter survived. If a parameter matters for billing or evals, diff the response keys, not the status code.

## 3. Count the same prompt on three protocols

A 60-word English prompt ending "Reply with one word only: yes or no":

| Model | Protocol | Prompt tokens | Completion tokens |
|---|---|---|---|
| `gpt-5.4-mini` | Chat Completions | 79 | 4 |
| `gpt-6.2-sol` | Chat Completions | 79 | 5 |
| `gpt-5.4-mini` | Responses | 79 | 5 |
| `gpt-6.2-sol` | Responses | **375** | 5 |
| `claude-haiku-5-5` | Messages | 123 | 3 |
| `claude-sonnet-5-6` | Messages | 123 | 21 |

`gpt-6.2-sol` through the Responses API counted 296 more input tokens than the same text through Chat Completions (4.7× the input bill). Our earlier run traced that to an injected tool and `store: false` on that route. At Poixe's 20%-off rate (`gpt-6.2-sol` input $2 → $1.60 per million), 296 tokens is $0.000474 per request, about **$0.47 per 1,000 requests** for tokens you never typed. Claude Messages counted 123 tokens for text that counted 79 on GPT.

Prompt counts are also not frozen. `claude-sonnet-5-6` measured **527** prompt tokens in our 22:08–22:14 run and **123** in the 23:05 re-run with the identical prompt — the same alias, a different route. Budget with that variance in mind and re-measure after any provider or channel change.

## 4. Stream once and inspect the last chunk

Call with `"stream": true, "stream_options": {"include_usage": true}`. The final SSE event has an empty `choices` array and a full usage block:

`"usage":{"prompt_tokens":9,"completion_tokens":4,"total_tokens":13}` — alongside `model`, `obfuscation` and `routing`. If a relay never sends a usage chunk, streamed calls cannot be audited at all; you are trusting the dashboard. Check this before moving a production agent to streaming.

## 5. Look at cache and cost fields on the second call

On the fresh requests above, `prompt_tokens_details.cached_tokens` was 0, and Claude returned `cache_creation_input_tokens: 0`, `cache_read_input_tokens: 0`, `ephemeral_5m_input_tokens: 0`, `ephemeral_1h_input_tokens: 0`. The fields exist and move — in our [cache test earlier the same day](https://poixeai.github.io/blog/posts/en/prompt-cache-hit-test-relay/) repeated prompts did register cache reads. If those fields stay at zero across identical long prompts, you are paying full input rate while assuming a discount. The Claude `usage.cost` / `cost_details.upstream_inference_cost` pair lets you compare what the upstream charged with what your balance was debited.

## 6. Repeat one request five times and diff everything

Temperature 0 is not a reproducibility guarantee through a relay: in [our morning test](https://poixeai.github.io/blog/posts/en/temperature-0-determinism-test/), 6 reachable models produced 5 different answers across 5 identical runs. Log `routing`, token counts and latency for each repeat — a changing replica ID explains the drift better than "the model got worse".

## The 6-probe checklist

1. `model` + `routing` fields present and stable across repeated calls?
2. `provider/` pin available, and does the price change when you use it?
3. Parameter sent → field present in response? (`logprobs`, `seed`, `top_logprobs`)
4. Same prompt counted per protocol (79 vs 375 vs 123 above)?
5. Streaming `include_usage` chunk delivered?
6. `cached_tokens`, `cache_creation_input_tokens`, `cache_read_input_tokens`, `usage.cost` exposed?

## Where Poixe stands on these six

- `GET /v1/models` returned 200 with 188 IDs; a typo model returns an explicit 400: "The model you requested is unknown. Please choose another model."
- Chat responses expose the upstream snapshot and replica; Anthropic responses expose `provider`, `inference_geo` and `usage.cost`.
- Parameters are not uniformly honored: `gpt-4o-mini` and `gpt-5.4-mini` return logprobs, `gpt-6.2-sol` drops them on a 200, and Gemini rejects `logprobs`/`seed` on the OpenAI-compatible path.
- Input token counts differ by protocol and can change with routing; the Responses route on `gpt-6.2-sol` added 296 tokens.
- Billing is official list price × 0.8, top-ups start at $5, base URL `https://api.poixe.com/v1`, Anthropic Messages at `https://api.poixe.com` (no `/v1`).

A relay that exposes this much is easier to audit than one that returns only `{"choices": [...]}`. If yours hides the replica, drops parameters silently and never sends `usage`, run the first checklist before you top up — then these six.

## Sources

- Poixe docs, Specifying a Model Provider (Routing): https://docs.poixe.com/en/docs/models-pricing/provider-routing
- Poixe docs, Protocol compatibility: https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe docs, List Models: https://docs.poixe.com/en/api-reference/extension-api/models/overview
- Poixe docs, Anthropic Messages: https://docs.poixe.com/en/api-reference/text-api/anthropic-messages/overview
- Poixe pricing: https://poixe.com/pricing
- Poixe blog, API relay test checklist: https://poixeai.github.io/blog/posts/en/api-relay-test-checklist/
- Poixe blog, prompt cache hit test: https://poixeai.github.io/blog/posts/en/prompt-cache-hit-test-relay/
- Poixe blog, temperature 0 determinism test: https://poixeai.github.io/blog/posts/en/temperature-0-determinism-test/
- All probe outputs quoted above: requests to `https://api.poixe.com/v1` on 2026-12-26, 22:08–23:10 CST.
