---
title: "Claude Code usage: how to check tokens and cost with /usage, /insights and ccusage (2026)"
pubDatetime: 2026-12-25T00:10:00Z
modDatetime: 2026-12-25T00:10:00Z
description: "Claude Code /usage shows the current session at list price, /insights writes a report of how you work, and ccusage turns the local JSONL logs in ~/.claude/projects into daily, monthly and 5-hour block reports — plus how to make the number match an 0.8× relay bill."
tags: [claude-code, cost-tracking, api-tips, cli-tools]
draft: false
ogImage: "../../../assets/images/blog/claude-code-usage-ccusage-cover.png"
---

![ccusage homepage, a local CLI that turns coding-agent logs into token and cost reports](../../../assets/images/blog/claude-code-usage-ccusage-cover.png)

*ccusage.com, checked 25 December 2026: one local CLI covering Claude Code, Codex, OpenCode, Gemini CLI, Qwen and 15 more coding agents.*

Everyone who runs Claude Code all day eventually asks the same question: where did the money go? The answer is already on your disk, and there are two layers to reading it — the built-in `/usage` screen for the session in front of you, and [ccusage](https://ccusage.com/), a local CLI that aggregates every session in your Claude Code logs into daily, monthly and 5-hour-window reports.

Here is what each one actually shows, how to install the second, and why both numbers can be 25% higher than your real bill.

## What `/usage` gives you inside Claude Code

Type `/usage` at the prompt. The **Session** block reports tokens for the current conversation, broken down by model:

```text
Estimated cost:        $0.55
Usage by model:
   claude-sonnet-4-6:  1.2k input, 5.3k output, 940.0k cache read, 50.0k cache write ($0.55)
```

Three things to know about that figure:

- It is computed **locally at list price**. Unless an administrator has set a `modelPricing` table in managed settings (Claude Code v2.1.242+), the dollar number is Anthropic's public rate, not what your gateway charges.
- It resets when `/clear` starts a new session. Before v2.1.211 the totals kept accumulating for the life of the process, which is why old screenshots show absurd session totals.
- A request billed at the 1.1× data-residency rate is multiplied by 1.1 in this figure, and the same total appears in the status line's cost field and counts against `--max-budget-usd`.

Newer versions (v2.1.251+) add a `Prompt cache (main)` line: request count, share of input tokens served from cache, misses and whether the cache is warm. Agents live and die on cache hit rate, so this line is worth more than the dollar estimate.

If you're on a Pro, Max, Ultra, Team or Enterprise plan, `/usage` also shows plan usage bars, attribution by skill/subagent/MCP server, and recommendations with an `f` shortcut to apply them. On those plans the "Estimated cost" line is not your bill — the usage-credits row is.

## `/insights` and the token counter

`/insights` analyses up to 200 recent local sessions and writes an HTML report to `~/.claude/usage-data/report.html`. It describes what you work on and where sessions went wrong, not how many tokens you burned. The token count beside the spinner (`Deciphering… (10m 27s · ↓ 5.5k tokens)`) is a live estimate of one turn's *output* only; it will not match the per-model totals in `/usage`.

## ccusage: the history `/usage` forgot

![The ccusage/ccusage repository on GitHub, 20.0k stars and v20.1.4, December 2026](../../../assets/images/blog/claude-code-usage-ccusage-2.png)

*The `ccusage/ccusage` repository moved out of ryoppippi's account into its own org; 20,041 stars and release v20.1.4 when checked on 25 December 2026.*

Claude Code keeps a JSONL transcript per session under `~/.claude/projects/` (and `~/.config/claude/projects/`). ccusage reads those files — no upload, no account — and prints tables. It supports 20 agent CLIs now, Claude Code and Codex among them.

```bash
bunx ccusage                    # all detected sources by day (MIT, ~20k stars)
bunx ccusage claude monthly     # Claude Code only, by month
bunx ccusage claude session     # grouped by conversation
bunx ccusage blocks             # Claude Code 5-hour billing windows
bunx ccusage blocks --active    # just the current window + burn rate
bunx ccusage daily --json       # machine-readable, for your own scripts
```

Bun 1.3+ is the recommended runtime; `npx ccusage@latest` and `pnpm dlx` work too. Handy flags: `--since` / `--until`, `--last 1`, `--compact` for shareable output, `--breakdown` for per-model cost, `--mode calculate` to ignore stored costs, and `--offline` to skip the pricing refresh.

`blocks` is the report people keep open. It reconstructs Claude's 5-hour windows from timestamps: the first message starts a block rounded down to the hour, then `ACTIVE` shows elapsed and remaining time, `REMAINING` and `PROJECTED` show tokens left and burn rate against a limit (`--token-limit 500000` or `-t max`). There is no `blocks --live`; for a live one-liner, add ccusage to your Claude Code status line:

```json
{ "statusLine": { "type": "command", "command": "bun x ccusage statusline", "padding": 0 } }
```

## Why the number is not your bill (and how to fix it)

Both tools default to list price: Claude Code from its built-in table, ccusage from embedded LiteLLM and models.dev catalogues. If you run Claude Code against a relay such as [Poixe AI](https://poixe.com/pricing), where every model is billed at **0.8× official list**, your actual spend is 20% lower than both screens claim.

ccusage can be told the real rates. Create a config with `pricingOverrides` (rates are per token, so divide per-million prices by 1,000,000):

```json
{
  "$schema": "https://ccusage.com/config-schema.json",
  "defaults": {
    "pricingOverrides": {
      "claude-sonnet-5-6": {
        "inputCostPerToken": 0.0000016,
        "outputCostPerToken": 0.000008,
        "cacheReadInputTokenCost": 0.00000008
      }
    }
  }
}
```

Run `ccusage claude daily --json` first and copy the `modelName` from `modelBreakdowns` — names must match the label in the logs. On Poixe these are the numbers the override should encode, checked against `price_v2` on 2026-12-25:

| Model ID | Official in / out | Poixe in / out | Cached input |
|---|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |
| `claude-sonnet-5-6` | $2 / $10 | $1.60 / $8 | $0.08 |
| `claude-opus-5-6` | $4 / $20 | $3.20 / $16 | $0.16 |

Claude Code itself can also be shown contracted rates through the `modelPricing` managed setting, then the `/usage` figure carries the note "at your organization's configured rates".

## Pitfalls worth knowing before you trust the totals

- **Retention is 30 days by default.** Claude Code deletes old session files at startup per `cleanupPeriodDays`; raise it in settings before you need last quarter's numbers.
- **Logs are per machine.** Nothing from claude.ai or another laptop is included, on either tool.
- **Stored versus recalculated cost differ.** ccusage's default `--mode auto` prefers the `costUSD` recorded in the log, including a stored zero; `--mode calculate` prices the tokens itself.
- **Telemetry is on by default.** ccusage sends one anonymous ping per UTC day (version, OS, CPU, first command, random install ID), never log contents; disable with `ccusage telemetry disable` or `DO_NOT_TRACK=1`.
- **Sanity-check the scale.** Anthropic's own docs put enterprise Claude Code spend at about $13 per developer per active day and $150–250 per month, with 90% of users under $30 a day. If ccusage says $400 a month, look at cache misses before you blame the gateway.

To point Claude Code at Poixe, set `ANTHROPIC_BASE_URL=https://api.poixe.com` (no `/v1` on the Anthropic endpoint) and an API key from poixe.com; top-ups start at $5, and the same key works for the OpenAI-compatible endpoint at `https://api.poixe.com/v1`.

## Sources

- Anthropic, Manage costs effectively (`/usage`, `modelPricing`, `/insights`, enterprise averages): https://code.claude.com/docs/en/costs
- ccusage documentation (install, data sources, cost modes, pricing overrides, blocks, statusline): https://ccusage.com/guide/getting-started · https://ccusage.com/guide/claude · https://ccusage.com/guide/blocks-reports · https://ccusage.com/guide/config-files
- ccusage GitHub repository (stars, release, license), checked 2026-12-25: https://github.com/ccusage/ccusage
- Poixe AI pricing data (`price_v2`, 0.8× level) and docs, checked 2026-12-25: https://poixe.com/pricing · https://docs.poixe.com
