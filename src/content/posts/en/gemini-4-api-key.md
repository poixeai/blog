---
title: "Gemini 4 API key: how to get one, which model IDs work, and five errors you will hit (December 2026)"
pubDatetime: 2026-12-29T16:10:00Z
modDatetime: 2026-12-29T16:10:00Z
description: "How to get a Gemini 4 API key in December 2026: Google AI Studio's new authorization keys, the free tier on Helium and Hydrogen, the four IDs that exist (gemini-4-carbon, gemini-4-neon, gemini-4-hydrogen, gemini-helium), where the key goes in each protocol, and the five errors that trip people up."
tags: [gemini, google, api-key, llm-api]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-api-key-cover.png"
---

![Google AI Studio documentation page "Using Gemini API keys"](../../../assets/images/blog/gemini-4-api-key-cover.png)

*Google AI Studio's API keys page, captured 2026-12-30: standard keys versus authorization keys, and the "Get API key" button. Screenshot by the author.*

"Gemini 4 API key" sounds like one question. It is really three: where the key comes from, which model ID goes in the request, and what to do when the first call fails. This is the setup sheet for the December 2026 generation — Carbon, Neon, Hydrogen and Helium — checked against Google's documentation and Poixe's live catalog on **December 30, 2026**.

## Two ways to get a Gemini 4 key

| | Google AI Studio | Poixe AI |
| :--- | :--- | :--- |
| Where to get it | `aistudio.google.com/apikey` → Get API key | token in the poixe.com dashboard |
| Gemini 4 IDs | `gemini-4-carbon`, `gemini-4-neon`, `gemini-4-hydrogen`, `gemini-helium` | the same four (catalog: 188 IDs, 2026-12-30) |
| List price per 1M in / out | $4/$20, $3/$15, $1.50/$7.50, $1.50/$7.50 | 8.0折: $3.20/$16, $2.40/$12, $1.20/$6, $1.20/$6 |
| Free tier | Helium and Hydrogen free of charge; Carbon and Neon have none | about 106 models on the free-models page; the Gemini 4 IDs are billed at the discounted rate |
| Billing setup | Google Cloud project; billing needed for the paid tier | $5 minimum top-up, no Google Cloud account |
| Endpoint styles | Gemini native; OpenAI-compatible layer | OpenAI-compatible `/v1`, Gemini native `/v1beta`, Anthropic at `https://api.poixe.com` |

## Getting the key in AI Studio (and the 2026 key-type change)

1. Open `aistudio.google.com/apikey` and click **Get API key**.
2. New Google accounts get a default Cloud project created with the key after accepting the Terms of Service; if you already have Cloud projects you have to **import** one first (Dashboard → Projects → Import projects), and imported projects may need project verification before the free tier works.
3. Copy the key once. AI Studio shows keys only if they are unrestricted or restricted to the Generative Language API, and the list stops at 100 keys / 50 projects; you can create at most 10 projects from its Projects page.

Two 2026 rules matter more than the steps:

- **All new keys are authorization (auth) keys.** Since May 28, 2026 every key created in AI Studio is bound to a service account, and the API **rejects unrestricted standard keys**. Old standard keys keep working only if they carry an explicit API restriction (AI Studio → API Keys → Add restrictions → Restrict to Gemini API only).
- **Auth keys need a minute to activate.** Google's docs warn that a freshly created auth key can return `401 UNAUTHENTICATED` for about a minute; retry, don't rotate keys. Requests signed by auth keys also stop appearing in Cloud service account usage metrics, which surprises people watching billing dashboards. Unrestricted standard keys dormant for a long time have been blocked since May 7, 2026.

Then put the key in the environment, as Google's client libraries expect:

```bash
export GEMINI_API_KEY="your-key"
```

Libraries read `GEMINI_API_KEY` or `GOOGLE_API_KEY` — if both exist, `GOOGLE_API_KEY` wins — while the `gemini-api` CLI reads only `GEMINI_API_KEY`.

## The four IDs that exist

| Model ID | What Google says it is for | Free tier |
| :--- | :--- | :--- |
| `gemini-4-carbon` | Most capable reasoning model: deep software engineering, math and science, multi-step agents, long decode up to 1M tokens | No |
| `gemini-4-neon` | Frontier intelligence with fast end-to-end completion, unified 1M context | No |
| `gemini-4-hydrogen` | Everyday coding and agentic workflows, unified 1M context | Yes |
| `gemini-helium` | High-volume workloads and parallel subagents, five thinking levels | Yes |

There is no `gemini-4-pro` — the frontier pair is Carbon and Neon, and the smaller pair is Hydrogen and Helium. Note that `gemini-helium` carries **no `4-` prefix**; copying a guessed `gemini-4-helium` gets you a model-not-found error. Argon was retired in favour of Carbon ([what happened to Gemini 4 Argon](/blog/posts/en/gemini-4-argon-deprecated-carbon/)).

## First call: where the key goes in each protocol

On Poixe, one key works across three protocols (Poixe lists 188 IDs as of December 30; see the [base URL guide](/blog/posts/en/poixe-base-url-guide/) for the full matrix):

```bash
# Gemini native
curl "https://api.poixe.com/v1beta/models/gemini-4-neon:generateContent" \
  -H "x-goog-api-key: $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -X POST -d '{"contents":[{"parts":[{"text":"Reply with OK"}]}]}'
```

- **OpenAI-compatible:** `POST https://api.poixe.com/v1/chat/completions`, key in `Authorization: Bearer …`, model in the body.
- **Gemini native:** `POST https://api.poixe.com/v1beta/models/<id>:generateContent`, key in `x-goog-api-key`, model in the URL. On Google's own API the same path lives under `https://generativelanguage.googleapis.com/v1beta`.
- **Anthropic:** base `https://api.poixe.com` (no `/v1`), key in `x-api-key`.

![Poixe docs page for the Google Gemini Content protocol showing the v1beta endpoint and x-goog-api-key header](../../../assets/images/blog/gemini-4-api-key-2.png)

*Poixe's Google Gemini Content protocol page: model name in the URL, key in `x-goog-api-key`. Screenshot 2026-12-30.*

## Five errors you will hit

**1. `401 UNAUTHENTICATED` on a brand-new key.** Auth key activation takes up to a minute. Wait, then retry.

**2. `404` / model not found.** Either you typed `gemini-4-pro` (it does not exist), `gemini-4-helium` (the real ID is `gemini-helium`), or an old Argon name. Check the ID against a models list before blaming your key.

**3. `400 Unknown name "seed"` or `"logprobs"` on the OpenAI-compatible endpoint.** In our December 26 relay tests, Gemini through `/v1/chat/completions` rejected `seed`, `logprobs` and `top_logprobs` with Google's "Unknown name" error. The native `/v1beta` endpoint accepts `seed`, but `logprobs` still returns `400 Logprobs is not enabled for this model`. If your code sets sampling params blindly for every provider, strip them for Gemini.

**4. Empty `content` with `finish_reason=length`.** On Carbon and Neon with long reading prompts, `max_tokens` of 1024 or 4096 came back with `completion_tokens` exactly at the cap and no text at all — thinking tokens ate the budget. Give at least 8192, as we measured in [Gemini 4 empty responses](/blog/posts/en/gemini-4-empty-response-max-tokens/).

**5. Cache hits that never show up.** Implicit caching only kicks in above 4,096 prompt tokens, and below that the `cached_tokens` field does not even appear in `usage`. Even above it, a hit covers about 59% of a repeated prefix in our test (5,038 → 2,969). And from January 12, 2027, cache writes on Gemini 4 models cost 1.25× the input rate with a default 5-minute TTL — see [Gemini prompt caching on Poixe](/blog/posts/en/gemini-prompt-caching-poixe/).

A note on price: `gemini-3.8-flash` and `gemini-3.6-flash` double on January 1, and the full per-model table lives in yesterday's [Gemini 4 API price list](/blog/posts/en/gemini-4-api-price-list/). If you want the free route, use Hydrogen or Helium on Google's free tier; if you want a single key across many vendors at 20% below list, the relay is the other answer. Neither is cheaper free than free.

## Sources

- [Using Gemini API keys — Google AI Studio docs](https://aistudio.google.com/docs/api-key), read 2026-12-30 (auth keys since May 28, 2026; unrestricted standard keys rejected; dormant keys blocked; activation time; project and key limits; env vars)
- [Gemini Developer API pricing](https://ai.google.dev/gemini-api/docs/pricing), read 2026-12-29 (Carbon/Neon no free tier; Helium/Hydrogen free of charge; prices)
- `https://api.poixe.com/v1/models` — 188 IDs, 2026-12-30; `https://backend.poixe.com/api/tool/price_v2` — 8.0折 levels, same day
- [Poixe docs: Google Gemini Content protocol](https://docs.poixe.com/en/api-reference/text-api/google-gemini-content/overview)
- [Poixe docs: how billing works](https://docs.poixe.com/en/docs/models-pricing/pricing)
