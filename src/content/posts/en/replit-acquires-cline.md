---
title: "Replit bought Cline: ClinePass and credits end January 15, 2027 — keep Cline running with your own API key"
pubDatetime: 2026-12-17T09:12:00Z
modDatetime: 2026-12-17T09:12:00Z
description: "Replit acquired Cline on December 16, 2026. Cline stays Apache 2.0, but sign-ups are closed and Cline credits and ClinePass stop on January 15, 2027. Here is the timeline, the refund path, and the three settings that move Cline to your own API key."
tags: [cline, coding-agents, api-gateway, news]
draft: false
ogImage: "../../../assets/images/blog/replit-acquires-cline-cover.png"
---

![Cline documentation page "Cline is joining Replit" with the shutdown timeline](../../../assets/images/blog/replit-acquires-cline-cover.png)

*Cline's own docs page, checked 2026-12-17: December 16, 2026 sign-ups closed, January 15, 2027 credits and ClinePass end, account data deleted by February 12, 2027. Source: docs.cline.bot/joining-replit.*

On **December 16, 2026**, Replit announced it had acquired Cline — the company behind the open-source coding agent — in what Replit calls its fourth and largest acquisition. The whole Cline team joins Replit immediately; the price was not disclosed. Replit's release cites more than 15 million downloads, over 100,000 daily active users, and engineering teams at Samsung, SAP and Oracle.

The code is not going away. Cline stays open source under Apache 2.0, with the VS Code extension, JetBrains plugin, CLI and desktop app all running locally. What **is** going away is the paid service around it: Cline accounts, Cline credits and ClinePass.

## What changes, and when

Cline's docs split the wind-down into three dates. This is the part worth reading twice:

| Date | What happens |
|---|---|
| Dec 16, 2026 | New account sign-ups close (existing accounts can still sign in). You cannot buy Cline credits, start ClinePass or create an organization. Subscription auto-renewal and credit auto top-up stop. Cline Cloud tasks are deprecated. Active Cline Teams purchases are refunded automatically. |
| Jan 15, 2027 | Cline credits and ClinePass end. Cline and ClinePass disappear from the apps' provider lists; a task using them stops with a message asking you to pick another provider. Sign-in and the account dashboard stop working. Cline Desktop connectors such as Gmail stop working. |
| By Feb 12, 2027 | Account data is deleted, unless retention is legally required. |

Two details from Cline's own announcement: existing Cline credits and ClinePass work until January 15, 2027, and ClinePass subscribers get a one-month free Replit Pro coupon for the move. Enterprise customers are being contacted separately. Refunds go through the refund request page instead of support email.

Your tasks, history, settings and saved API keys live on your machine and are not affected. But **update Cline to the latest version**: current builds show the end date in-app and help you pick another provider, while older builds will simply fail after January 15, 2027 without explaining why.

## Your options after January 15

Cline's docs suggest three replacements for the built-in Cline account: OpenRouter, Vercel AI Gateway, and local models. Changing provider does not touch your task history, rules or MCP servers.

![Cline docs table listing OpenRouter, Vercel AI Gateway and local models](../../../assets/images/blog/replit-acquires-cline-2.png)

*From the same Cline docs page: the three options it recommends, plus the reminder that changing provider leaves task history, rules and MCP servers alone.*

There is a fourth route the docs also mention in one line: any key from Anthropic, OpenAI, Google Gemini "or another provider". That is where an OpenAI-compatible relay fits — including Poixe AI. One balance covers the whole model list, and the billed price is visible per request in the dashboard log.

## Moving Cline to your own key

Cline's **OpenAI Compatible** provider takes three fields, and they are the same in the IDE extension, CLI and desktop app:

| Field | Value |
|---|---|
| Base URL | `https://api.poixe.com/v1` |
| API key | a token from `poixe.com/token` |
| Model ID | `gpt-5.3-codex`, `claude-sonnet-5-5`, `gpt-5.1-codex-mini`, `gpt-5-nano` … |

The model IDs matter more than usual: Cline sends whatever string you type, so check it against `GET https://api.poixe.com/v1/models` (186 IDs on 2026-12-17). The same key speaks Chat Completions, Responses and Anthropic Messages, and every paid model bills at **8.0 折** — official USD list price × 0.8 — from a $5 minimum top-up.

Useful per-1M-token billed prices for the migration decision (input / output, checked 2026-12-17):

- `gpt-5-nano` — $0.04 / $0.32
- `gpt-5.1-codex-mini` — $0.20 / $1.60
- `gpt-5.3-codex` — $1.40 / $11.20
- `claude-sonnet-5-5` — $1.60 / $8.00

For comparison, ClinePass was a $9.99/month flat subscription for curated open models. If your month is mostly small edits, an API key on a nano or codex-mini row lands well below that; if you run long frontier-model sessions, it will not.

## A short checklist before January 15

1. Update Cline so the app knows about the change.
2. Spend the remaining Cline credits, or request a refund if you have a balance you will not use.
3. Set another provider — an existing vendor key, a relay key, or local models (Cline's docs say the smallest recommended local model needs about 10 GB of memory, the best all-round one about 23 GB).
4. If you buy credits after January 15, you cannot: give yourself a margin before the cut-off.
5. If you are on a Cline Teams plan, note that active purchases were refunded automatically and the plan stays usable until January 15, 2027.

The open-source repo is still at github.com/cline/cline under Apache 2.0. The agent survives; the account does not.

## Sources

- Replit newsroom — Replit Acquires Cline (Dec 16, 2026): https://replit.com/news/replit-acquires-cline
- Cline docs — Cline is joining Replit (timeline, providers, data): https://docs.cline.bot/joining-replit
- Cline announcement — Cline is joining Replit (Q&A, refunds, ClinePass coupon): https://cline.bot/announcement
- Cline docs — OpenAI Compatible provider: https://docs.cline.bot/provider-config/openai-compatible
- Cline docs — ClinePass ($9.99/month, winding down): https://docs.cline.bot/getting-started/clinepass
- Poixe AI docs — Base URL: https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI pricing (8.0 折): https://poixe.com/pricing
- Model list: https://api.poixe.com/v1/models (186 models, checked 2026-12-17)
