---
title: "Claude Managed Agents pricing: $0.08 per session-hour plus tokens, with a $0.58 worked example (2026)"
pubDatetime: 2026-12-28T00:00:00Z
modDatetime: 2026-12-28T00:00:00Z
description: "Claude Managed Agents bills two meters at once: tokens at the model's list rate plus $0.08 per session-hour, metered only while a session is running. Official worked examples, a Haiku session where 86% of the bill is runtime, an 8-hour job where it is 56%, and what the same tokens cost through Poixe AI at 8.0 折."
tags: [claude, managed-agents, api-pricing, anthropic, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-managed-agents-pricing-cover.png"
---

![Claude Managed Agents product page on claude.com, captured 2026-12-28](../../../assets/images/blog/claude-managed-agents-pricing-cover.png)

*claude.com/platform/claude-managed-agents, captured 2026-12-28: "Build and deploy long-running, secure agents." The page leaves the price to a FAQ answer: $0.08 per session-hour plus token rates.*

If you are budgeting a **Claude Managed Agents** job, the number that trips people up is not the token price — it is the second meter. Anthropic bills Managed Agents sessions on **two dimensions at once**: every token at the model's normal rate, plus **$0.08 per session-hour** of runtime. Here is the exact arithmetic from Anthropic's pricing page (read 2026-12-28), including the cases where the $0.08 is most of the invoice.

## The two meters

| Line item | Rate | Notes |
|---|---|---|
| Tokens | Model list price (Opus 5.6 $4 / $20, Sonnet 5.6 $2 / $10, Haiku 5.5 $0.10 / $0.50 per 1M in/out) | Prompt-caching multipliers apply unchanged |
| Session runtime | **$0.08 USD per session-hour**, metered to the millisecond | Only while the session's status is `running` |
| Web search | $10 per 1,000 searches | Same as the Messages API tool |
| Fast mode | Premium rate when an agent's `model.speed` is `"fast"` | $8 / $40 on Opus 5.6 |
| Data residency | 1.1x on tokens when `model.inference_geo` is pinned to `"us"` | Same multiplier as Messages API |

Two Messages API discounts do **not** exist here. There is no Batch discount — sessions are stateful and interactive, so there is no batch mode. And the section's cloud-platform pricing does not apply: Managed Agents is not sold on partner-operated clouds except Amazon Bedrock, where AWS bills sessions and Anthropic's rates don't apply. Self-hosted Managed Agents (the whole service on your own infrastructure) is contact-sales, not list price.

## Runtime: what the $0.08 actually counts

Anthropic's docs are specific: runtime accrues **only while the session status is `running`**. Time spent `idle` (waiting for your next message or a tool confirmation), `rescheduling`, or `terminated` does not count. One exception matters for anyone building approval-heavy agents: a session with async tools stays `running` while other work continues, even when a tool call is waiting for your answer — so the free time isn't as free as it looks. Session runtime also replaces the old code-execution container-hour billing, so you are not paying both.

![Claude Platform pricing docs, Session runtime section: $0.08 per session-hour and the $0.58 worked example](../../../assets/images/blog/claude-managed-agents-pricing-2.png)

*platform.claude.com/docs/en/about-claude/pricing, captured 2026-12-28: the runtime SKU, the `running`-only metering rule, and Anthropic's $0.58 Opus 5.6 example.*

## Worked examples: official bill vs the same tokens on Poixe AI

Anthropic's own example is a one-hour Opus 5.6 coding session with 50,000 input and 15,000 output tokens: $0.20 input + $0.30 output + $0.08 runtime = **$0.58**. The same traffic through Poixe AI's Claude Messages endpoint at the platform's 8.0 折 rate ($3.20 input / $16 output per 1M) is **$0.40**, because there is no runtime meter:

| Session | Anthropic Managed Agents | Same tokens on Poixe AI (8.0 折) | Runtime share |
|---|---|---|---|
| Opus 5.6, 1h, 50k in / 15k out | $0.58 | $0.40 | 14% |
| Sonnet 5.6, 1h, 50k in / 15k out | $0.33 | $0.20 | 24% |
| Haiku 5.5, 1h, 50k in / 15k out | $0.0925 | $0.010 | **86%** |
| Sonnet 5.6, 8h, 100k in / 30k out | $1.14 | $0.40 | **56%** |

Rows 3 and 4 are the point. On Haiku 5.5 the tokens cost $0.0125 and the runtime costs $0.08 — six times more, and 86% of the bill. On a long Sonnet session the runtime fee passes the token bill around the 4-hour mark. A Managed Agents job is priced by the clock as much as by the model, which is the opposite of how most developers budget API spend.

Caching softens the token side but not the runtime side. Anthropic's second worked example — same Opus 5.6 hour, with 40,000 of the 50,000 input tokens served as cache reads — totals **$0.428** ($0.04 uncached input + $0.008 cache read + $0.30 output + $0.08 runtime). The same shape on Poixe AI (cache read is 5% of the discounted input price): $0.032 + $0.0064 + $0.24 = **$0.2784**.

## When the $0.08 is worth paying

Managed Agents is a managed harness, sandbox and event history, so you are paying $0.08/hour to not run that yourself. It is a good deal for long-running, asynchronous work you would otherwise have to babysit — and for teams that want the sandbox, transcript storage and tool approvals handled. It is a bad deal for three common cases:

- **Short, high-volume jobs on cheap models.** At Haiku prices, runtime is the bill (see the table).
- **Batch-style work.** There is no Batch discount, so a 50% async discount that would normally halve your tokens is off the table.
- **Anything that needs Zero Data Retention or HIPAA.** Managed Agents is explicitly not eligible for either; sessions are stateful and transcripts persist until you delete them.

The alternative is to keep your own loop on the Messages API — Claude Code, the Agent SDK, or your own runner — and pay token rates only. On Poixe AI that is `ANTHROPIC_BASE_URL=https://api.poixe.com` (no `/v1` on the Anthropic endpoint), 188 model IDs as of 2026-12-28, 8.0 折 pricing and $5 minimum top-up. Worth knowing before you budget: Poixe does not proxy the Managed Agents endpoints — `POST /v1/sessions` and `POST /v1/agents` both return `404 page not found` (checked 2026-12-28), so the harness has to be yours.

## Before you open the dashboard

- All Managed Agents endpoints need the `managed-agents-2026-04-01` beta header (`anthropic-version: 2026-10-21` on the REST examples).
- Rate limits are per organization: 300 requests/minute for create endpoints (`/v1/agents`, `/v1/sessions`, `/v1/environments`), 1,200/minute for reads.
- Sessions can carry a budget, and `session.usage` events report cumulative usage plus the tracked cost — the only guardrail that catches a runaway clock.

## Sources

- [Claude Platform docs: Pricing — Claude Managed Agents pricing](https://platform.claude.com/docs/en/about-claude/pricing#claude-managed-agents-pricing) — two meters, $0.08 per session-hour, both worked examples, excluded modifiers (read 2026-12-28)
- [Claude Platform docs: Claude Managed Agents overview](https://platform.claude.com/docs/en/managed-agents/overview) — beta header, supported models, ZDR/HIPAA status, endpoints
- [Claude Platform docs: Managed Agents reference](https://platform.claude.com/docs/en/managed-agents/reference) — rate limits, `session.usage` event
- [Claude Platform docs: Start a session](https://platform.claude.com/docs/en/managed-agents/sessions) — `anthropic-version` and beta header in the cURL samples
- [Poixe AI price data](https://backend.poixe.com/api/tool/price_v2) and [model list](https://api.poixe.com/v1/models) — Claude rates and 188 IDs queried 2026-12-28; [poixe.com/pricing](https://poixe.com/pricing)
