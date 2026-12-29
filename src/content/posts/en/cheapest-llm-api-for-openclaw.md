---
title: "Cheapest LLM API for OpenClaw in 2027: the $705 heartbeat bill, recalculated at 20% off"
pubDatetime: 2026-12-29T20:10:00Z
modDatetime: 2026-12-29T20:10:00Z
description: "OpenClaw's scary $705-a-month heartbeat number assumes a full-context Opus turn 48 times a day. Current docs ship that job off. Same schedule on Poixe AI at 20% off: $564 on Opus, $282 on Sonnet, $14 on Haiku — with the CLI flags that get you there and two pricing traps."
tags: [openclaw, llm-api-pricing, api-gateway, cost, api-tips]
draft: false
ogImage: "../../../assets/images/blog/cheapest-llm-api-for-openclaw-cover.png"
---

![Poixe AI pricing page, Claude tab: list price struck through and the 8.0 折 discounted price on every row](../../../assets/images/blog/cheapest-llm-api-for-openclaw-cover.png)

*Poixe AI price list, Claude tab (captured 2026-12-30): every row shows the official list price and the ×0.8 price actually billed — `claude-opus-5-5` $4 → $3.20 input, $20 → $16 output.*

OpenClaw is free (MIT, ~396k stars on GitHub), so "how much does OpenClaw cost" always boils down to one thing: which model you point it at and how much it calls that model. The number that keeps getting quoted is **$705.60 a month** — one heartbeat, run every 30 minutes, carrying 120,000 tokens of context, on Claude Opus.

That figure comes from a worked example in the [clawdocs cost guide](https://clawdocs.github.io/docs/guides/cost-management) (updated 2026-10-18) and the arithmetic is right. What has changed since is everything around it: heartbeats are now ordinary automation jobs, a fresh install ships the check **turned off**, and a relay like Poixe AI bills 20% below the official list price. So let's redo the bill with current docs and current prices.

## The default that scares everyone is off

OpenClaw's own [Heartbeat migration](https://docs.openclaw.ai/gateway/heartbeat) page (read 2026-12-30) says periodic check-ins are plain automation jobs now, and: *"A new install has one Proactive check job, turned off."* Turn it on and it runs every 30 minutes in the agent's main conversation — that is the 48-times-a-day cadence behind the $705 number. Older `HEARTBEAT.md` files are retired; `openclaw doctor --fix` converts existing heartbeat monitors into editable jobs and keeps their history.

![OpenClaw docs, Heartbeat migration: a new install has one Proactive check job, turned off, 30 minutes by default once enabled](../../../assets/images/blog/cheapest-llm-api-for-openclaw-2.png)

*OpenClaw docs, "First setup" (captured 2026-12-30): the Proactive check job is off on a new install; enabled, it runs every 30 minutes in the main conversation.*

Worth knowing where tokens go at all, per [API usage and costs](https://docs.openclaw.ai/reference/api-usage-costs): core agent turns, automations, utility tasks (titles, recaps), media understanding, image/video generation, memory embeddings, web search, compaction summaries, and Talk mode. Chat is the bulk; the scheduled stuff is what runs while you sleep.

## The same six models at 20% off

Poixe AI bills official list price × 0.8 (price page snapshot 2026-12-30; `price_v2` API same day), with a $5 minimum top-up, a 120-second timeout on the primary endpoint, Anthropic Messages at `https://api.poixe.com` (no `/v1`) and OpenAI-compatible at `https://api.poixe.com/v1`.

| Model ID | Official list /1M | Poixe /1M | Cache read |
|---|---|---|---|
| claude-opus-5-5 | $4.00 / $20.00 | $3.20 / $16.00 | $0.16 |
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 | $0.08 |
| gemini-helium | $1.50 / $7.50 | $1.20 / $6.00 | $0.06 |
| deepseek-v4-flash | $0.2985 / $1.1940 | $0.2388 / $0.9552 | $0.0048 |
| claude-haiku-5-5 | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |
| gpt-6-luna | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |

All six IDs are in `/v1/models` on 2026-12-30 (188 IDs total, roughly 106 free to call according to the free-model page).

## The heartbeat bill, recomputed

Assumptions are the clawdocs ones, so you can check your own with `/usage full`: a **full-context** beat sends 120,000 input tokens and returns 500; a **lean** beat — isolated session, no workspace bootstrap files — sends 10,000 and returns 500. Multiply by 48 beats a day (30-minute schedule), 30 days.

| Model | Per full beat | Full, 48/day | Full, 24/day | Lean, 48/day | Lean, 24/day |
|---|---|---|---|---|---|
| claude-opus-5-5 | $0.3920 | $564.48 | $282.24 | $57.60 | $28.80 |
| claude-sonnet-5-5 | $0.1960 | $282.24 | $141.12 | $28.80 | $14.40 |
| gemini-helium | $0.1470 | $211.68 | $105.84 | $21.60 | $10.80 |
| deepseek-v4-flash | $0.0291 | $41.95 | $20.98 | $4.13 | $2.06 |
| claude-haiku-5-5 | $0.0098 | $14.11 | $7.06 | $1.44 | $0.72 |
| gpt-6-luna | $0.0098 | $14.11 | $7.06 | $1.44 | $0.72 |

The spread is the whole article: same schedule, same agent, **$564 vs $14 a month**. Trimming the cadence to one hour halves it; restricting `activeHours` to a 14-hour day removes about 42% of beats (Opus lean drops to $16.80).

## Two traps the table does not show

**Haiku's long-prompt tier.** Anthropic prices `claude-haiku-5-5` in two bands: $0.10/$0.50 up to 100,000 prompt tokens, $0.50/$2.50 above it ([Claude pricing](https://platform.claude.com/docs/en/about-claude/pricing)). A 120K full-context heartbeat crosses that line, which is why the clawdocs table lists Haiku at **$88.20** a month while the row above says $14.11: mine uses Poixe's listed single band ($0.10/$0.50, ×0.8). Whether a relay inherits the upstream tier is a billing-implementation detail the price page does not spell out, so either keep scheduled requests under 100K tokens or run them lean — don't build a budget on a price table with one row.

**Cache reads barely move a 120K heartbeat.** Making 90% of the input a cache hit at $0.16 still leaves Opus at $511.95 a month, because the un-cached 10% is 12,000 full-price tokens and Anthropic's cache default TTL is 5 minutes — an hourly job wakes up to a cold cache. Model choice and job scope beat caching here.

OpenClaw also has no built-in spend cap: the clawdocs guide warns there is no `daily_budget_usd` key and the config schema is strict, so set a limit in the provider console. Read what you actually spent with `openclaw gateway usage-cost --days 7` or `/usage cost` in chat ([usage tracking](https://docs.openclaw.ai/concepts/usage-tracking)).

## Three commands that fix the bill

Heartbeat jobs are automations, so the per-job model flag is where the money is ([payloads](https://docs.openclaw.ai/automation/cron-jobs/payloads)):

```bash
openclaw automations list --all
openclaw automations edit <job-id> --model "poixe/claude-haiku-5-5" \
  --thinking low --light-context --session isolated
openclaw automations edit <job-id> --message "Check for blocked work; reply NO_REPLY if nothing changed."
```

`--light-context` skips workspace bootstrap injection, `--thinking low` keeps reasoning tokens (billed as output) from snowballing, and an isolated session drops the history that makes the 120K beat. Add `--fallbacks "poixe/deepseek-v4-flash"` if you want an escape hatch: a job with `--model` and no fallback list runs with none. An unresolved or disallowed model fails the run, so check the agent's `modelPolicy.allow` first, and remember `--command` jobs cost zero model tokens when a shell script can do the check.

**A sensible split on Poixe:** `claude-sonnet-5-5` as the primary, `claude-haiku-5-5` or `gpt-6-luna` for automations and utility work at $0.08/$0.40, `deepseek-v4-flash` as the fallback. Connecting the provider is a 15-line JSON5 block in `~/.openclaw/openclaw.json` — the [custom provider walkthrough](https://poixeai.github.io/blog/posts/en/openclaw-custom-provider-poixe/) has the exact config and the model-ref rule (`poixe/claude-haiku-5-5`).

## Sources

- OpenClaw docs: [Heartbeat migration](https://docs.openclaw.ai/gateway/heartbeat), [API usage and costs](https://docs.openclaw.ai/reference/api-usage-costs), [Automation payloads](https://docs.openclaw.ai/automation/cron-jobs/payloads), [Token use and costs](https://docs.openclaw.ai/reference/token-use), [Usage tracking](https://docs.openclaw.ai/concepts/usage-tracking) (all read 2026-12-30)
- clawdocs, [Cost Management](https://clawdocs.github.io/docs/guides/cost-management) (last updated 2026-10-18) — heartbeat token assumptions and the $705.60 / $352.80 / $88.20 table
- Anthropic, [Claude pricing](https://platform.claude.com/docs/en/about-claude/pricing) (Haiku 5.5 100K-token tier)
- Poixe AI: [poixe.com/pricing](https://poixe.com/pricing) and `https://backend.poixe.com/api/tool/price_v2`, model list `https://api.poixe.com/v1/models` (snapshots 2026-12-30)
