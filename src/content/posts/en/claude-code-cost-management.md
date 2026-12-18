---
title: "Claude Code cost in 2026: what $13 an active day buys, what /usage shows, and how to spend less"
pubDatetime: 2026-12-18T03:10:00Z
modDatetime: 2026-12-18T03:10:00Z
description: "Anthropic's cost docs put Claude Code at about $13 per developer per active day. How to read /usage and prompt-cache stats, where tokens leak, and the settings that cut spend."
tags: [claude-code, pricing, api-tips, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-cost-management-cover.png"
---

![Claude Code docs: Manage costs effectively, with the $13 per developer per active day average](../../../assets/images/blog/claude-code-cost-management-cover.png)

*Anthropic's Claude Code cost page, screenshot 2026-12-18. Source: code.claude.com.*

Claude Code bills by token. Anthropic's own cost page gives the only public benchmark: across enterprise deployments the average is about **$13 per developer per active day** and **$150–250 per developer per month**, with 90% of users staying under $30 per active day. That number is the anchor for every "is this expensive?" argument — and the starting point for cutting it.

## What $13 a day actually means

| Metric | Anthropic's published average | Same usage at Poixe's 8.0 折 |
|---|---|---|
| Per active day | $13 | $10.40 |
| Per month | $150–250 | $120–200 |
| 90% of users stay under | $30/day | $24/day |

The docs don't publish token counts, so model a day instead: 1.5M input tokens (90% served from cache) and 100k output, run on a relay that bills 80% of list price.

| Model | Official | Poixe (8.0 折) |
|---|---|---|
| Claude Opus 5.5 | $2.87 | $2.30 |
| Claude Sonnet 5.5 | $1.44 | $1.15 |
| Claude Haiku 5.5 (prompts ≤ 100k) | $0.08 | $0.06 |

A day like that is nowhere near $13 on Sonnet — hitting the published average takes roughly 14M input tokens a day at list price (17M at 8.0 折), with 90% cache hits and output at a fifteenth of input. In other words: the average developer is running long sessions with big contexts, and that is exactly where the levers below apply.

## Read /usage before you optimize anything

Run `/usage` at the Claude Code prompt. The **Session** block shows token usage and a dollar estimate computed locally from token counts at list price — unless an admin installed a `modelPricing` table with your contracted rates. It is an estimate, not a bill, and the totals reset on `/clear` (since v2.1.211). If a response is billed at Anthropic's 1.1x data-residency rate, Claude Code applies that multiplier too, and the same figure counts toward `--max-budget-usd`.

![Claude Code docs: the /usage Session block, Estimated cost and Usage by model](../../../assets/images/blog/claude-code-cost-management-2.png)

*The Session block in /usage, from Anthropic's docs: token counts per model, cache reads, and a locally computed cost. Source: code.claude.com.*

After the first API response, Claude Code also adds a **Prompt cache (main)** line (v2.1.251+): request count, share of input tokens served from cache, misses, expected rebuilds from compaction, and whether the cache is warm. It reads cache token fields from API responses, so it works through any provider or gateway — including a relay — but covers the main conversation only, not subagents. On paid plans, `/usage` additionally attributes recent usage to MCP servers, skills, subagents and plugins, and lists recommendations such as `25% Trim ~/code/api/CLAUDE.md · 49k tokens per request`. The percentage tells you how much usage the row applies to, not how much you would save, and rows can overlap. Press `f` to apply the ones Claude Code can act on (v2.1.305+).

## Cache hits are 5% of input on Opus 5.5 and Sonnet 5.5

Anthropic's price table lists cache hits at 0.05x the base input price for Opus 5.5 and Sonnet 5.5, and 0.1x for most other models. Writes cost 1.25x for the five-minute cache and 2x for the one-hour cache.

| Model (USD / MTok) | Input | 5m cache write | Cache hit | Output |
|---|---|---|---|---|
| Claude Opus 5.5 | $4 / $3.20 | $5 / $4 | $0.20 / $0.16 | $20 / $16 |
| Claude Sonnet 5.5 | $2 / $1.60 | $2.50 / $2 | $0.10 / $0.08 | $10 / $8 |
| Claude Haiku 5.5 (≤ 100k prompt) | $0.10 / $0.08 | $0.125 / $0.10 | $0.01 / $0.008 | $0.50 / $0.40 |
| Claude Haiku 5.5 (> 100k prompt) | $0.50 / $0.40 | $0.625 / $0.50 | $0.05 / $0.04 | $2.50 / $2 |

Official / Poixe 8.0 折, checked 2026-12-18. Take one Sonnet 5.5 request with an 80k prompt, 60k of it cached, and 2k output: $0.066 at list, $0.053 on Poixe. The same request on a cache miss is $0.18 — 2.7x more. Haiku's threshold is per request and counts cache reads in the prompt, so a session that pushes the whole context past 100k jumps to the higher row.

## Seven changes that cut the bill

1. **`/clear` between unrelated tasks.** Stale context is re-sent on every message, and clearing costs nothing. `/compact Focus on code samples and API usage` lets you tell Claude what to keep when it summarizes instead.
2. **Keep CLAUDE.md under 200 lines.** It loads at session start whether you need it or not. Move workflow-specific instructions into skills, which load on demand.
3. **Match the model to the task.** Anthropic recommends Opus for complex multi-step work and Sonnet for lighter, well-scoped tasks; simple subagents can be pinned to `model: haiku`.
4. **Lower thinking.** Thinking tokens are billed as output. `/effort` (or `/model`) lowers the budget; on fixed-budget models `MAX_THINKING_TOKENS=8000` works, while adaptive-reasoning models ignore nonzero budgets.
5. **Trim MCP and add hooks.** MCP tool definitions are deferred by default, but CLI tools like `gh` or `aws` cost no per-tool listing, and `/mcp` disables unused servers. A `PreToolUse` hook can grep a 10,000-line log down to the matching lines — tens of thousands of tokens to hundreds.
6. **Delegate verbose work to subagents.** Test runs, doc fetches and log processing can stay in a subagent's context with only a summary returning. Agent teams are the opposite: Anthropic says they use roughly 7x the tokens of a standard session.
7. **Write specific prompts and use plan mode.** Vague requests trigger broad scans. Plan mode, pressing Escape early to course-correct, and giving verification targets all avoid paying twice for a wrong path.

## Where tokens leak when nobody is typing

Anthropic lists the usual suspects: scheduled tasks that fire on their interval, background-command check-ins, cross-session messages (set `crossSessionInbound` to `hold`), and goal check-ins (`CLAUDE_CODE_GOAL_CHECKIN_MINUTES=0` turns those off; idle check-ins are capped at three per goal since v2.1.246). Prompt suggestions reuse the cache and are mostly cache reads. And a first message after a break longer than the cache lifetime reprocesses the full context — so a session left open all day still pays for the whole conversation on a one-line question.

## Putting it on a relay

Point `ANTHROPIC_BASE_URL` at the gateway and keep the same Claude Code workflow: Poixe AI bills every listed model at 8.0 折 of official price, with a $5 minimum top-up and 185 models behind one key (2026-12-18). Because `/usage` and `Prompt cache (main)` read token fields from the API response, both keep working through the relay. Keep long sessions streaming: the main endpoint has a 120-second Cloudflare timeout that returns HTML, not JSON.

## TL;DR

| If you want to… | Do this |
|---|---|
| See what one session cost | `/usage` → Session block; check the Prompt cache line |
| Cut the biggest line item | `/clear` between tasks, shrink CLAUDE.md, move instructions to skills |
| Cut output tokens | `/effort` down, route simple work to Sonnet or Haiku subagents |
| Stop silent spend | Disable scheduled tasks and goal check-ins; stop background commands |
| Pay less per token | 8.0 折 on Poixe, $5 minimum top-up, same `ANTHROPIC_BASE_URL` setup |

## Sources

- Manage costs effectively (Claude Code docs): https://code.claude.com/docs/en/costs
- Claude pricing, cache multipliers and long-context Haiku pricing: https://platform.claude.com/docs/en/about-claude/pricing
- Claude Code prompt caching: https://code.claude.com/docs/en/prompt-caching
- Poixe AI protocols and pricing: https://docs.poixe.com , https://poixe.com/pricing
- Poixe AI model list: https://api.poixe.com/v1/models (185 models, 2026-12-18)
- Poixe AI pricing snapshot: https://backend.poixe.com/api/tool/price_v2 (2026-12-18)
