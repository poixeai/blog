---
title: "Fast mode API pricing in 2026: Claude Opus 5.5 and GPT-6.3 Astra at 2x — the cache trap and when paying double is worth it"
pubDatetime: 2026-12-22T00:15:00Z
modDatetime: 2026-12-22T00:15:00Z
description: "Fast mode costs 2x the standard per-token rate on Claude Opus 5.5/5.6, Fable 5.2 and GPT-6.3 Astra: $8/$40 and $16/$80 per million. Here is the official price table, the 8.0 折 price on Poixe AI, the separate-cache trap that re-bills your conversation, the gateway check that silently disables fast mode, and when the premium pays off."
tags: [fast-mode, api-pricing, claude-opus-5-5, gpt-6-3-astra, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/fast-mode-api-pricing-2026-cover.png"
---

![OpenAI's pricing page with the Speed filter set to Fast: gpt-6.3-astra at $16.00/$80.00 and gpt-6.2-sol at $4.00/$20.00 per million tokens](../../../assets/images/blog/fast-mode-api-pricing-2026-cover.png)

*OpenAI pricing page, Speed = Fast, Short context, captured 2026-12-22.*

If you searched for **fast mode API pricing**, the headline is simple: fast mode is the same model on faster inference, and you pay **twice the standard rate** for up to **2.5x higher output tokens per second**. On Claude that is `$8/$40` per million tokens for Opus 5.6 and Opus 5.5, and `$16/$80` for Fable 5.2 and Mythos 5.2. On OpenAI it is `service_tier: "fast"`, with GPT-6.3 Astra at `$16/$80` short-context. The price is easy; the billing edge cases are where people get burned. Everything below comes from `platform.claude.com`, `code.claude.com` and `developers.openai.com` (captured 2026-12-22), plus the Poixe AI price table from the same day.

## What "fast mode" actually is

Two vendors, two names, one idea: the weights do not change, only the serving configuration prioritises throughput.

- **Anthropic:** set `speed: "fast"` on a Messages API request (or `{"id": "claude-opus-5-5", "speed": "fast"}` on Managed Agents). The docs say the gain is in **output tokens per second, not time to first token**, and it is most visible when streaming. In Claude Code the switch is `/fast`, or `"fastMode": true` in settings, or a CLI run like `claude -p "..." --model claude-opus-5-5 --settings '{"fastMode": true}'`.
- **OpenAI:** set `service_tier: "fast"` on Responses or Chat Completions (Priority processing was renamed Fast mode on 2026-07-30; `priority` still works on supported models). You can also set the project's default tier to Fast. The response's `service_tier` field tells you which tier actually ran the request.

![Claude Code docs page "Speed up responses with fast mode", showing the /fast toggle and the Opus 5.6 availability note](../../../assets/images/blog/fast-mode-api-pricing-2026-2.png)

*Claude Code docs, "Speed up responses with fast mode", captured 2026-12-22: fast mode is not generally available for Opus 5.6 on the Anthropic API.*

## Official price table (per 1M tokens, input / output)

| Model | Standard | Fast | Fast worth it? |
|---|---|---|---|
| Claude Opus 5.6 | $4 / $20 | **$8 / $40** | Claude API: not GA (see below) |
| Claude Opus 5.5 | $4 / $20 | **$8 / $40** | Claude API, Claude Code, Google Cloud |
| Claude Fable 5.2 | $8 / $40 | **$16 / $80** | Claude API, Google Cloud |
| Claude Mythos 5.2 | $8 / $40 | **$16 / $80** | Claude API, Google Cloud |
| Claude Opus 5 | $5 / $25 | **$10 / $50** | Research preview; beta header `fast-mode-2026-02-01` |
| GPT-6.3 Astra (short ctx) | $8 / $40 | **$16 / $80** | `service_tier: fast` |
| GPT-6.3 Astra (>272K ctx) | $16 / $60 | **$32 / $120** | Long-context rates apply to the whole request |
| GPT-6.2 Sol (short ctx) | $2 / $10 | **$4 / $20** | `service_tier: fast` |
| GPT-5.6 Sol | $5 / $30 | **$10 / $60** | `service_tier: fast` |

Anthropic says fast mode is priced at a flat multiplier **across the full context window, including requests over 200K input tokens**, and that prompt-caching and data-residency multipliers stack on top of fast prices. OpenAI still applies cached-input discounts in fast mode (GPT-6.3 Astra fast cached input is $0.80/M), and Batch is the opposite direction: half price, standard speed only.

## Run the bill: 10M input + 2M output a month

| Workload | Standard | Fast | Extra |
|---|---|---|---|
| Claude Opus 5.5 | $80 | $160 | +$80 |
| Claude Fable 5.2 | $160 | $320 | +$160 |
| GPT-6.3 Astra | $160 | $320 | +$160 |
| GPT-6.3 Astra on Poixe AI (8.0 折) | $128 | $256 | +$128 |

A single 1M-input / 200K-output call on GPT-6.3 Astra goes from $16 at standard to $32 in fast mode. The premium only makes sense if the wall-clock wait is the bottleneck — interactive debugging, tight deadlines, a live stream a human is staring at.

## What Poixe AI charges (8.0 折)

Poixe lists 186 models as of 2026-12-22, bills official prices at 80%, and takes top-ups from $5. The price table has a useful detail: for GPT models it lists **separate Fast (×2.00) rows**, including the long-context variant.

| Model on Poixe | Standard | Fast | Fast, >272K context |
|---|---|---|---|
| `gpt-6.3-astra` | $6.40 / $32.00 | **$12.80 / $64.00** | $25.60 / $96.00 |
| `gpt-6.2-sol` | $1.60 / $8.00 | **$3.20 / $16.00** | $6.40 / $24.00 |
| `claude-opus-5-5` | $3.20 / $16.00 | not listed | — |
| `claude-fable-5-2` | $6.40 / $32.00 | not listed | — |

`claude-opus-5-6` is not in `/v1/models` yet as of 2026-12-22, and the Claude rows in the price table only carry a standard condition — if you want Claude fast mode through a relay, test the `speed` parameter yourself before budgeting for it.

## The traps: separate caches, downgrades and silent off switches

**1. Fast and standard keep separate prompt caches.** In Claude Code, the first time you enable fast mode in a conversation, the conversation so far is billed as a **cache write at fast-mode pricing**, and part or all of it is billed again on each later toggle. If fast mode hits a rate limit and you retry at standard speed, you take a cache miss. Rule: decide at the start of a session, not mid-conversation.

**2. OpenAI can downgrade you and bill standard.** Fast mode shares rate limits with standard, and the ramp-rate limiter may move bursty traffic back to `default` speeds — the response then shows `service_tier: "default"`, and you pay standard rates. OpenAI's rule of thumb: above 1M input tokens per minute, grow traffic by no more than 50% every 15 minutes. Don't run ETL or batch jobs in fast mode.

**3. It stacks badly with other modes.** Anthropic: fast mode is not available with the Batch API or a Priority Tier commitment, and Claude Code reports "Fast mode is not available on this provider" on Amazon Bedrock, Microsoft Foundry and Claude Platform on AWS. OpenAI: no fine-tuned models or embeddings in fast mode.

**4. Claude mode availability depends on the platform, not the model name.** On the Claude API, fast mode is generally available for Fable 5.2, Mythos 5.2 and Opus 5.5; Opus 5 is research preview. **Opus 5.6 fast mode is only on Claude Models on Google Cloud** (Anthropic-managed and Google-managed) as of 2026-12-22 — not on the Claude API. In Claude Code with fast mode on, Opus 5.6 sessions fall back to Opus 5.5 where possible. Opus 4.8 fast mode was removed on 2026-11-30 and now returns errors.

**5. Behind a relay, Claude Code's `/fast` may say unavailable for network reasons.** The docs are explicit: before offering fast mode, Claude Code checks your organisation's availability with a request **directly to `api.anthropic.com`**, and that check does not follow `ANTHROPIC_BASE_URL`. If you point Claude Code at a gateway with a gateway-issued key (not in Anthropic API key format), or set `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`, the check is skipped and requests run at standard speed. The fix is `CLAUDE_CODE_SKIP_FAST_MODE_NETWORK_ERRORS=1`.

## The news: GPT-6.3 Astra Fast got 48% faster on December 21

On 2026-12-21 the @OpenAIDevs account reported that GPT-6.3 Astra's median output speed in Fast mode rose **from 124 to 183 tokens per second (+48%)**, measured by Vercel AI Gateway on live traffic between December 16 and December 18. Existing fast requests get the speedup with no code change. Two caveats: this is output tokens per second, not end-to-end latency, and developers on X immediately pushed back that they see far lower numbers in real coding sessions. Measure your own prompts at both tiers before paying the 2x.

## When to pay double, when not to

- **Pay:** interactive coding, live debugging, streaming UIs where a human is waiting; incident response.
- **Don't:** background agents, CI, batch backfills, anything that can queue — use standard, Batch (OpenAI, 50% off) or a cheaper model.
- **Try first:** lower reasoning effort at standard speed is often a better trade than fast mode; Anthropic's docs let you combine both for maximum speed on easy tasks.
- On Poixe, start with `gpt-6.3-astra` fast at $12.80/$64 (8.0 折) instead of list $16/$80, and keep an eye on the response's `service_tier` to confirm the fast tier actually ran.

## Sources

- Anthropic, Fast mode (Messages API): https://platform.claude.com/docs/en/build-with-claude/fast-mode
- Anthropic, Fast mode pricing section: https://platform.claude.com/docs/en/build-with-claude/fast-mode#pricing
- Anthropic, Claude pricing reference: https://platform.claude.com/docs/en/about-claude/pricing
- Claude Code docs, Speed up responses with fast mode: https://code.claude.com/docs/en/fast-mode
- OpenAI, Fast mode guide: https://developers.openai.com/api/docs/guides/fast-mode
- OpenAI, API pricing (Speed = Fast): https://developers.openai.com/api/docs/pricing?latest-pricing=fast
- OpenAI Developers on X, GPT-6.3 Astra Fast mode speed, 2026-12-21: https://x.com/OpenAIDevs/status/2135080508904329337
- Poixe AI model list (186 models, 2026-12-22): https://api.poixe.com/v1/models
- Poixe AI price table (2026-12-22): https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing
