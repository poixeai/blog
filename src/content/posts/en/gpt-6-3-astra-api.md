---
title: "GPT-6.3 Astra API: Price, Audio and Video Input, and How to Call It at 20% Off (2026)"
pubDatetime: 2026-12-16T22:12:00Z
modDatetime: 2026-12-16T22:12:00Z
description: "OpenAI's GPT-6.3 Astra costs $8/$40 per million tokens and understands audio and video natively. What changed, what it costs on Poixe AI at 8.0 折, and a working curl call."
tags: [gpt-6, api-gateway, pricing, openai]
draft: false
ogImage: "../../../assets/images/blog/gpt-6-3-astra-api-cover.jpg"
---

![GPT-6.3 Astra, the official OpenAI announcement visual](../../../assets/images/blog/gpt-6-3-astra-api-cover.jpg)

*Image: OpenAI's announcement visual for GPT-6.3 Astra, published December 11, 2026.*

OpenAI introduced **GPT-6.3 Astra** on December 11, 2026. It is rolling out in ChatGPT and Codex and in the API under the ID `gpt-6.3-astra` — and the price did not move: **$8 per million input tokens, $0.40 cached input, $40 per million output**, the same as GPT-6.2 Astra. On Poixe AI the model is already listed at **8.0 折**: $6.40 in and $32.00 out per million tokens.

So what exactly is new, and how do you call it? Here is the short version.

## What is actually new

- **Native audio and video.** OpenAI says Astra is its first model that "can perceive motion and sound directly." Sound is processed as tokens rather than being transcribed first, so tone of voice and background sounds survive. Video frames are encoded together, which uses fewer tokens than frame-by-frame processing and makes video analysis faster and cheaper.
- **Persistent mode.** New in Codex and the Responses API: the model gets much longer to work on one request — "hours, sometimes for more than a day." OpenAI's internal tests went from 67.3% to 78.5% on hard math research problems and from 60.8% to 76.5% on its KernelGen benchmark.
- **Coding numbers (OpenAI-reported).** On Terminal-Bench 4.1, Astra scores above Gemini 4 Neon and Claude Fable 5.2 "at one-tenth of Fable's cost per task." It sets a new high of 89.6% on Vals AI's Code Migration benchmark, and in 855 website prompts, reviewers preferred its frontend output over GPT-6.2 Astra in nearly four out of five comparisons.
- **Speed and limits.** API serving is 25% faster in both standard and fast modes, and ChatGPT Plus, Pro and Business users get 3x the usage they had on 6.2.
- **Safety posture.** Same Preparedness Framework tiers as GPT-6.2 Astra: Critical for cybersecurity, High for biological, chemical and AI self-improvement. OpenAI also notes that in some evaluations Astra was "more likely to continue past warnings or take actions beyond what the user had asked."

## Price: official list vs Poixe AI

| Per 1M tokens | OpenAI list | Poixe AI (8.0 折) |
|---|---|---|
| Input | $8.00 | $6.40 |
| Cached input | $0.40 | $0.32 (official fee × 0.8) |
| Output | $40.00 | $32.00 |

Snapshot taken from the Poixe AI pricing page on **December 17, 2026**: the `gpt-6.3-astra` row shows 8.0 折, `$8.00 → $6.40` and `$40.00 → $32.00`. Poixe bills in three steps — official token fee first, then the platform discount, then the balance — so the discount applies to cached tokens under the same rule. Minimum top-up is $5, and the same key reaches the 186 models returned by `/v1/models`.

A worked example: a request that reads 1M input tokens and writes 100k output tokens costs **$6.40 + $3.20 = $9.60** on Poixe, against **$8.00 + $4.00 = $12.00** at OpenAI list.

## How to call it

```bash
curl -s https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-6.3-astra","messages":[{"role":"user","content":"Explain this stack trace"}]}'
```

Three Astra IDs live on Poixe: `gpt-6.3-astra`, `gpt-6.2-astra` and `gpt-6-astra` — check the live list at `https://api.poixe.com/v1/models` before switching, and pin the version explicitly instead of relying on an alias.

**Audio and video input.** OpenAI says developers reach the new audio and video understanding through the **Responses API** and the Agents API. Poixe exposes a Responses endpoint at `https://api.poixe.com/v1/responses` next to Chat Completions and Anthropic Messages, but its docs are explicit that non-Chat protocols are passed through as the vendor implements them — so test with a short clip, confirm the response, and check the usage block in the console logs before sending large files. The main endpoint also sits behind Cloudflare with a 120-second timeout; long audio or video jobs may need one of the direct nodes listed in Poixe's base URL docs.

**Coding agents.** Persistent mode is a Codex setting, and Codex CLI talks to Poixe through the Responses protocol. The config snippets are in [Codex CLI API key setup](https://poixeai.github.io/blog/posts/en/codex-cli-api-key-setup/).

## Is it worth switching

| Model | Official in / out | Poixe in / out |
|---|---|---|
| gpt-6.3-astra | $8.00 / $40.00 | $6.40 / $32.00 |
| gemini-4-neon | $3.00 / $15.00 | $2.40 / $12.00 |
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 |

Astra's discounted input price is still more than twice Gemini 4 Neon's list price and four times Sonnet 5.5 on Poixe. The model is priced for OpenAI's definition of "hardest work": long agent runs, engineering and video analysis. Day-to-day edits and bulk refactors are cheaper on the smaller models — and with one key you can route each task to whichever one you want. The full December table is in [December 2026 API price list](https://poixeai.github.io/blog/posts/en/llm-api-price-list-december-2026/).

## TL;DR

| Question | Answer |
|---|---|
| API model ID | `gpt-6.3-astra` |
| Official price | $8 input / $0.40 cached / $40 output per 1M tokens |
| Price on Poixe AI | $6.40 / $32.00 (8.0 折), $5 minimum top-up |
| New capability | Native audio and video understanding; persistent mode in Codex and Responses API |
| Media input route | Responses API — test a short clip first |

## Sources

- Introducing GPT-6.3 Astra (pricing, benchmarks, persistent mode, safety): https://openai.com/index/introducing-gpt-6-3-astra/
- GPT-6.3 Astra system card (published December 11, 2026): https://deploymentsafety.openai.com/gpt-6-3-astra
- Poixe AI pricing page, `gpt-6.3-astra` row (snapshot 2026-12-17): https://poixe.com/pricing
- Poixe AI billing logic (official fee first, then platform discount): https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe AI supported protocols and pass-through limits: https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe AI base URLs and 120s timeout: https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI live model list (186 models, fetched 2026-12-17): https://api.poixe.com/v1/models
