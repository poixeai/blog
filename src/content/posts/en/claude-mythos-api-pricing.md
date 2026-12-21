---
title: "Claude Mythos API pricing: $8/$40 per million on Poixe, verification required at Anthropic, and why Mythos 5.2 is still missing (December 2026)"
pubDatetime: 2026-12-21T18:10:00Z
modDatetime: 2026-12-21T18:10:00Z
description: "Claude Mythos is Anthropic's gated security model line: the same weights as Claude Fable, sold only to organizations verified through Anthropic's programs. Mythos 5 and 5.1 are listed on Poixe AI at 20% off list ($8/$40 per million tokens), while Mythos 5.2 ($8/$40 list since November 9) is not. Official prices, model IDs, a curl example, and the refusal behaviour that returns HTTP 200."
tags: [claude, mythos, api-pricing, poixe-ai, anthropic]
draft: false
ogImage: "../../../assets/images/blog/claude-mythos-api-pricing-cover.jpg"
---

![Claude Mythos official title card from Anthropic](../../../assets/images/blog/claude-mythos-api-pricing-cover.jpg)

*Anthropic's official Claude Mythos artwork, the og:image from anthropic.com/claude/mythos (downloaded 2026-12-22).*

"Claude Mythos API price" is a strange search, because Anthropic does not sell Mythos like a normal model. The docs are blunt: **Claude Mythos 5.1 is the same model as Claude Fable 5.1, available only to organizations verified through Anthropic's verification programs**, such as the Cyber Verification Program. Mythos is the name for the dual-use cybersecurity configuration; Fable is the generally available one.

That leaves two questions worth answering with numbers: what the official price is, and what a relay like [Poixe AI](https://poixe.com/pricing) actually lists and charges today.

## Official pricing, three Mythos generations

Anthropic's model docs list three active Mythos models, all marked **Active (verification required)**, all with a 1M-token context window, 128K max output, adaptive thinking always on, and default effort `high`:

| Model | Released | Anthropic list (input / output) | Cache read | On Poixe (2026-12-22) | Poixe after 20% off |
|---|---|---|---|---|---|
| Claude Mythos 5 | Jun 9, 2026 | $10 / $50 per MTok | $1 | Yes (`claude-mythos-5`) | $8 / $40, cache $0.80 |
| Claude Mythos 5.1 | Sep 1, 2026 | $10 / $50 per MTok | $0.25 | Yes (`claude-mythos-5-1`) | $8 / $40, cache $0.20 |
| Claude Mythos 5.2 | Nov 9, 2026 | $8 / $40 per MTok | $0.20 | No | — (only Fable 5.2 is listed, $6.40 / $32) |
| Claude Fable 5.2 (for comparison) | Nov 9, 2026 | $8 / $40 per MTok | $0.20 | Yes (`claude-fable-5-2`) | $6.40 / $32, cache $0.16 |

Two details get lost in the headline price. First, **cache reads are 2.5% of input on Mythos 5.1 and 5.2** ($0.25 and $0.20 per million), but a straight 10% on Mythos 5 ($1). Second, the Batch API is **50% off input and output**, while 5-minute cache writes cost $12.50/MTok on 5.1 and $10/MTok on 5.2. Knowledge cutoff is January 2026 on Mythos 5 and June 2026 on 5.1 and 5.2. None of the three can be retired before its first anniversary.

![Claude Platform Docs page for Claude Mythos 5.2 showing verification required and $8/$40 pricing](../../../assets/images/blog/claude-mythos-api-pricing-2.png)

*Anthropic's own model page for Claude Mythos 5.2, captured 2026-12-22: "Verification required", released November 9, 2026, $8 input / $40 output per million tokens.*

## What Poixe lists today

Checked on **December 22, 2026**: the `GET https://api.poixe.com/v1/models` list returned **186 model IDs**, including `claude-mythos-5`, `claude-mythos-5-1`, `claude-fable-5`, `claude-fable-5-1` and `claude-fable-5-2`. There is **no `claude-mythos-5-2`** in the list.

Poixe bills at the provider's official price multiplied by the platform discount. The price table's level entry is `2000: 0.8`, so every Mythos row lands at 20% off: $10/$50 becomes **$8/$40 per million tokens**, and the cache-read price is discounted the same way ($1 → $0.80 on Mythos 5, $0.25 → $0.20 on Mythos 5.1). For comparison, `claude-fable-5-2` comes to **$6.40/$32** — cheaper than either Mythos ID, because Anthropic cut the 5.2 family to $8/$40 in November.

So if you want the newest numbers, Fable 5.2 is the one on the shelf; if you specifically need a Mythos model ID, you get 5 or 5.1 at official prices minus 20%.

## The verification caveat

A gateway listing is not the same thing as clearing Anthropic's intake. Anthropic's docs tie Mythos 5, 5.1 and 5.2 to its verification programs and say the model is offered "only to organizations verified through Anthropic's verification programs". Poixe publishes the IDs and the discounted prices; whether a request is served depends on the upstream channel behind it. If your work needs documented, vendor-approved access — for example, vulnerability research that falls under the Cyber Verification Program — apply through Anthropic's program rather than assuming a relay listing waives it. For ordinary testing and benchmarking of the model ID, the relay route is the short path.

## How to call it

OpenAI-compatible endpoint (`https://api.poixe.com/v1/chat/completions`):

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "claude-mythos-5-1",
    "messages": [{"role": "user", "content": "Review this C function for an off-by-one bug."}],
    "max_tokens": 1024
  }'
```

For Claude Code and anything speaking the Anthropic Messages protocol, set the base URL **without `/v1`** — requests go to `https://api.poixe.com/v1/messages`:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model claude-mythos-5-1
```

Use `ANTHROPIC_AUTH_TOKEN` (Bearer header) or `ANTHROPIC_API_KEY` (x-api-key header), not both. One Poixe key covers the whole 186-model list, with a $5 minimum top-up.

## One behaviour nobody documents: refusals return HTTP 200

Because this is a security-class model, benign requests in cyber, life-sciences and math contexts can be declined by a safety classifier. Anthropic's "Refusals and fallback" docs spell out the shape: **the HTTP status is still 200**, `stop_reason` is `refusal`, and `stop_details` carries a `category` (for example `"cyber"`) plus an `explanation`. The content array can be empty or cut off partway.

If your script only checks for non-200 status codes, it will treat a refusal as a successful, empty answer. Check `stop_reason` before reading content, discard partial output, and — if your workload allows it — fall back to another model, which Anthropic says will usually answer because safeguards differ per model. That fallback is worth testing ahead of time on the cheaper IDs (`claude-sonnet-5-5`, `claude-haiku-5-5`) since Mythos tokens are priced at the top of the list.

**Bottom line:** Mythos API pricing is $10/$50 officially on 5 and 5.1, $8/$40 on 5.2, and 20% below that on Poixe for `claude-mythos-5` and `claude-mythos-5-1`. The newest model, Mythos 5.2, is not listed there yet, though its Fable twin — same weights, same price — is available at $6.40/$32. Budget for refusals, check `stop_reason`, and treat verification as a separate step from billing.

## Sources

- Anthropic Claude Platform Docs, "Claude Mythos 5.2" (specs, pricing, verification required, released 2026-11-09): https://platform.claude.com/docs/en/models/mythos-5-2/overview
- Anthropic Claude Platform Docs, "Claude Mythos 5.1" (verification programs, cache pricing, released 2026-09-01): https://platform.claude.com/docs/en/models/mythos-5-1/overview
- Anthropic Claude Platform Docs, "Claude Mythos 5" (released 2026-06-09, cache read $1): https://platform.claude.com/docs/en/models/mythos-5/overview
- Anthropic Claude Platform Docs, "Refusals and fallback" (HTTP 200, `stop_reason: refusal`, `stop_details`): https://platform.claude.com/docs/en/build-with-claude/refusals-and-fallback
- Anthropic, "Introducing Claude Fable 5.1 and Claude Mythos 5.1": https://www.anthropic.com/claude-fable-and-mythos-5-1
- Poixe AI model list and price data (186 IDs; `claude-mythos-5`/`claude-mythos-5-1` listed, `claude-mythos-5-2` absent; 0.8 level discount), checked 2026-12-22: https://api.poixe.com/v1/models and https://poixe.com/pricing
- Poixe docs, Claude Code setup (base URL without `/v1`): https://docs.poixe.com/cn/use-cases/code/claude-code
