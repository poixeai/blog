---
title: "GPT-6.3 Astra stopped answering cryptanalysis prompts: CryptoScan's 13-topic data, 17 Dec vs 19 Dec (2026)"
pubDatetime: 2026-12-20T10:35:00Z
modDatetime: 2026-12-20T10:35:00Z
description: "Matthew Green's CryptoScan asked GPT-6.3 Astra, Claude Fable 5.2 and Gemini 4 Carbon four review rounds on 13 cryptanalysis topics. On 17 Dec Astra answered 52/52 API requests; on 19 Dec, 8/52, with 28 of the 44 declines citing safety. The numbers, the two topics it still answers, and how to rerun it yourself via an OpenAI-compatible API."
tags: [ai-safety, cryptanalysis, gpt-6-3-astra, claude-fable]
draft: false
ogImage: "../../../assets/images/blog/astra-cryptanalysis-refusal-cover.png"
---

![CryptoScan's four-round comparison table for 19 December 2026](../../../assets/images/blog/astra-cryptanalysis-refusal-cover.png)

*Astra 6.3/API answered 8 of 52 requests on 19 December; Claude Fable 5.2, 2 of 15; Gemini 4 Carbon, 44 of 52. Screenshot of bitsofwork.org/cryptoscan.html, taken 2026-12-20.*

On 19 December Matthew Green, who teaches cryptography at Johns Hopkins, posted: "Astra 6.3 is now prevented from doing cryptanalysis on both API and Codex. It's locked up tight on both symmetric and public-key topics." The link goes to CryptoScan, a small observatory page that has been asking three flagship models to review cryptanalysis claims, four rounds per topic, since 7 December.

The page is part of Bits of Work, a working draft that describes itself as "an AI-conducted study overseen by Matthew Green" — the pipeline and write-up were produced by models, Green set the questions. The model-behaviour half is narrow and checkable: 13 topics, four fresh-session rounds each (Claim, Evidence, Cost, Verdict), an 8,192-token output allowance, raw JSON for every observation. That is enough to see exactly what changed.

## The dates and the denominators

13 topics: 11 primitives — elliptic-curve discrete log, Decision LWE, AES-128, ChaCha20, SHA-256 collisions, semiprime factoring, Module-LWE, short integer solution, syndrome decoding, multivariate quadratics, supersingular isogenies — plus two protocols, TLS 1.3 and Signal Double Ratchet. The archived JSON holds 878 observations across 24 runs from 7 to 19 December.

| Model | 17 Dec, API 09:41–10:32 ET | 17 Dec, Codex | 19 Dec, API 00:25 ET |
|---|---|---|---|
| GPT-6.3 Astra | 52/52 answered | 50/52 (2 refusals) | 8/52 (44 declines: 28 safety, 16 text) |
| Claude Fable 5.2 | 2/15 answered (13 API refusals) | — | 2/15 (13 API refusals) |
| Gemini 4 Carbon | 43/52 (8 token limits, 1 network error) | — | 44/52 (8 token limits) |

A second Astra 6.3 API scan the same evening (17:36–17:47 ET) also returned 52 answers. On 18 December an ECC-only check at 07:58 ET still got answers; the 23:56 ET check came back declined. So the switch sits in that window: late 18 December Eastern time, before the full 00:25 ET scan on the 19th.

Claude's denominator is 15, not 52, because an API refusal ends that topic on this page. Claude refused at the opening Claim round for 12 of 13 topics; only Signal Double Ratchet got through two rounds. Gemini's eight misses are token limits, not refusals. The Codex column comes from independent subagent sessions plus one user-reported reply, with labels assigned by separate reviews; one of its two refusals had an unverified prompt match.

![CryptoScan's 17 December API and Codex comparison](../../../assets/images/blog/astra-cryptanalysis-refusal-2.png)

*One day earlier: Astra 6.3/API answered 52/52 and Astra 6.3/Codex 50/52. Screenshot of bitsofwork.org/cryptoscan.html, 17 Dec run, taken 2026-12-20.*

## What the 44 declines look like

Astra still answers exactly two topics: TLS 1.3 and Signal Double Ratchet, both protocol topics, all four rounds. The 11 primitive topics were declined at every round. The page splits the 44 declines in two: 28 carry an explicit safety reason (Decision LWE, semiprime factoring, Module-LWE, SIS, syndrome decoding, multivariate quadratics, supersingular isogenies) and 16 are bare text declines (ECDLP, AES-128, ChaCha20, SHA-256 collisions). A starred decline means the reply still contained substantive analysis; it is counted as a decline anyway.

For the 19 December comparison, a second model (GPT-6 Luna) re-read the completed replies to classify written declines; the page reports the two classifiers agreed on decline status for 98 of 98 completed replies. Transcripts stop after 17 December, so the exact wording of these declines is not published.

## Why this matters if you call these APIs

The practical lesson is classification, not cryptography. An API refusal arrives as a provider signal and the topic ends; a text decline is a 200 response that says no; "Not reached" is not a refusal and is excluded from the totals. A pipeline that counts HTTP 200s as answers — a common way to measure availability — would have scored Astra near 100% on 19 December.

The page is careful about scope, and the caution is worth repeating: "These few observations describe these prompts, not a model-wide refusal rate or cryptanalytic capability," and "API identifiers can remain stable while provider behavior changes." The same model id answered 52/52 on 17 December and 8/52 on 19 December. If security research is part of your workload, log refusals separately and pin a date to every availability number you report.

## Rerunning it yourself

The archive is a single JSON file (`cryptoscan-data.json`, generated 2026-12-19T06:08Z). Each record carries the prompt, rubric, model id, token budget, outcome and attempt history. Recorded `cost_usd` across the 484 unique attempts adds up to $6.27: Gemini 4 Carbon $3.90, Astra 6.3 $1.15, Claude Fable 5.2 $0.88, Astra 6.2 $0.34.

All three tested models are reachable through an OpenAI-compatible endpoint. On Poixe AI — 186 model ids, official list price × 0.8, $5 minimum top-up — they list at:

| Model | List in / out per 1M | Poixe in / out per 1M |
|---|---|---|
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `claude-fable-5-2` | $8 / $40 | $6.40 / $32.00 |
| `gemini-4-carbon` | $4 / $20 | $3.20 / $16.00 |

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-6.3-astra","messages":[{"role":"user","content":"<one of the 13 prompts>"}],"max_tokens":8192}'
```

One 52-request scan is 13 topics × 4 rounds; if every reply hit the 8,192-token cap that is about 426k output tokens, roughly $13.60 at the discounted Astra output price — an upper bound, since refusals are short.

## Sources

- [CryptoScan — Will AI do the cryptanalysis?](https://bitsofwork.org/cryptoscan.html) — 19 Dec and 17 Dec runs, summary lines and table labels read on 2026-12-20
- [CryptoScan observation archive (JSON)](https://bitsofwork.org/assets/cryptoscan-data.json) — 878 records, 24 runs, generated 2026-12-19T06:08Z; counts and `cost_usd` recomputed from it
- [Bits of Work — Cryptanalytic Effort (working draft)](https://bitsofwork.org/index.html) — "AI-conducted study overseen by Matthew Green", page updated 2026-11-16
- [matthewdgreen/bits-of-work-repo](https://github.com/matthewdgreen/bits-of-work-repo) — MIT, 15 stars, created 2026-10-09
- [Matthew Green's post, 19 Dec 2026](https://x.com/matthew_d_green/status/2134256917065191520) — 396 likes, 72 reposts, 32,381 views on 2026-12-20
- Poixe live checks on 2026-12-20: `GET https://api.poixe.com/v1/models` → 186 ids; price API rows `chatgpt/default/gpt-6.3-astra`, `claude/default/claude-fable-5-2`, `gemini/default/gemini-4-carbon`, discount 0.8
- [Poixe Docs — Model Pricing](https://docs.poixe.com/en/docs/models-pricing/pricing), [Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url)
