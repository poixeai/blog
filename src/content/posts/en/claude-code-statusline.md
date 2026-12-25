---
title: "Claude Code statusline: the statusLine setting, the JSON fields worth showing, and why its cost number isn't your bill (December 2026)"
pubDatetime: 2026-12-25T10:10:00Z
modDatetime: 2026-12-25T10:10:00Z
description: "How to configure Claude Code's statusline: the /statusline command, the statusLine block in settings.json, the JSON Claude Code pipes to your script, a 15-line jq script, and the two fields that lie when you run Claude Code through an API relay (cost.total_cost_usd and rate_limits)."
tags: [claude-code, configuration, statusline, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-statusline-cover.png"
---

![Claude Code docs: Customize your status line](../../../assets/images/blog/claude-code-statusline-cover.png)

*Screenshot: code.claude.com/docs/en/statusline, captured 2026-12-25. The page's own examples are the fastest way to see what a status line looks like.*

Claude Code's bottom bar is a script you write. The docs call it the status line, the setting is `statusLine`, and it works the same on a Claude subscription and on an API key pointed at a relay. It takes about a minute to set up and it answers the two questions you actually have mid-session: how much context is left, and how much has this session cost.

## Two ways to set it up

Fastest: type a sentence into the prompt.

```text
/statusline show model name and context percentage with a progress bar
```

Claude Code writes a script into `~/.claude/` and adds the `statusLine` block to your settings. To remove it later, run `/statusline delete`.

Manual: put the block in `~/.claude/settings.json` yourself.

```json
{
  "statusLine": {
    "type": "command",
    "command": "~/.claude/statusline.sh",
    "padding": 2,
    "refreshInterval": 5
  }
}
```

`command` runs in a shell, so an inline `jq` one-liner works too. `padding` is horizontal spacing in characters, `refreshInterval` (minimum 1 second) re-runs the command on a timer, and `hideVimModeIndicator` turns off the built-in `-- INSERT --` text if your script prints vim mode itself. Settings reload as soon as you save the file — no restart.

## What Claude Code pipes in

Your script gets one JSON object on stdin. The fields that matter for a daily-use bar:

| Field | What it gives you |
|---|---|
| `model.display_name` | e.g. `Opus`, `Sonnet` |
| `workspace.current_dir`, `workspace.repo.name` | Folder and repo name |
| `context_window.used_percentage` | Percentage used, pre-calculated |
| `context_window.context_window_size` | Window size in tokens |
| `cost.total_cost_usd`, `cost.total_duration_ms` | Session cost estimate and wall-clock time |
| `effort.level` | `low` / `medium` / `high` / `xhigh` / `max` |
| `prompt_cache.hit_ratio`, `prompt_cache.warm` | Cache hit ratio and whether the prefix is still warm |
| `rate_limits.five_hour.used_percentage` | Subscription 5-hour window usage |

A 15-line Bash version, straight from the docs' pattern:

```bash
#!/bin/bash
input=$(cat)
MODEL=$(echo "$input" | jq -r '.model.display_name')
DIR=$(echo "$input" | jq -r '.workspace.current_dir')
PCT=$(echo "$input" | jq -r '.context_window.used_percentage // 0' | cut -d. -f1)
CACHE=$(echo "$input" | jq -r '.prompt_cache.hit_ratio // empty' | cut -c1-4)
echo "[$MODEL] ${DIR##*/} | ${PCT}% context${CACHE:+ | cache $CACHE}"
```

Make it executable, point `statusLine.command` at it, done. Multiple `echo` lines become multiple rows, ANSI colors work, and OSC 8 escape sequences make text clickable in iTerm2, Kitty or WezTerm. The script runs locally and costs no API tokens.

![Official status line example: model, directory, branch, context bar and cost](../../../assets/images/blog/claude-code-statusline-2.png)

*A multi-line status line from the Claude Code docs: model, folder, git branch on row one; context bar, cost and duration on row two. Source: code.claude.com/docs/en/statusline.*

## Two fields that lie on a relay

This is where the docs deserve a closer read.

**`cost.total_cost_usd` is a client-side estimate at list price.** The docs say it is "computed client-side at list price unless a `modelPricing` table is in effect" and "may differ from your actual bill". On Poixe AI, where Claude models run at 20% off list (8.0 折, e.g. Opus 5.6 at $3.20/$16.00 per Mtok instead of $4/$20), the status line will show the list-price number and overstate your spend by 25%. If you want the bar to match the bill, declare a `modelPricing` table in settings; otherwise treat it as a relative gauge, not an invoice. The number also resets to $0 on `/clear`, and `/cost` is not a billing statement either — your gateway's dashboard is.

**`rate_limits` is absent unless you're a subscriber.** The 5-hour and 7-day windows only appear for claude.ai Pro/Max/Ultra sessions, or behind a Claude apps gateway that exposes a spend limit. On an API key aimed at a relay, `rate_limits` is simply missing — write the `jq` with `// empty` so the line doesn't print `null%`. The `spend_limit` fields need v2.1.251 (percent) or v2.1.284 (dollar amounts) on both sides.

One more surprise in the docs: in a local session `used_percentage` measures against your **auto-compact window**, not the model's full context window. That changed before v2.1.336, when it was a straight fraction of `context_window_size`. So a bar that reads 100% means a compaction is due, not that the model is out of room. `prompt_cache` works on every provider and is the honest health check for a relay: if `warm` flips false and `hit_ratio` drops, something upstream is breaking prefix caching.

## Update timing, and where to point it

The script re-runs on session start and resume, on each assistant message, after `/compact`, when permission or vim mode changes, when you edit `command`, and when a rate-limit or cache window expires. Updates are debounced 300ms and an in-flight script gets cancelled by the next trigger, so it can't block the UI. Use `COLUMNS` and `LINES` (not `stty size`) to size output.

For a relay setup, one settings file does both jobs:

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.poixe.com",
    "ANTHROPIC_MODEL": "claude-sonnet-5-6"
  },
  "statusLine": { "type": "command", "command": "~/.claude/statusline.sh" }
}
```

Anthropic-protocol clients use `https://api.poixe.com` with no `/v1`, the model IDs are hyphenated (`claude-opus-5-6`, `claude-sonnet-5-6`), and `/v1/models` listed 188 models on 2026-12-25. Top-ups start at $5.

## Sources

- Claude Code docs, Customize your status line: https://code.claude.com/docs/en/statusline
- Claude Code settings reference (`modelPricing`, `statusLine`): https://code.claude.com/docs/en/settings-reference
- Claude Code costs and prompt cache statistics: https://code.claude.com/docs/en/costs
- Anthropic Claude pricing docs: https://platform.claude.com/docs/en/about-claude/pricing (Opus 5.6 $4/$20, Sonnet 5.6 $2/$10 per Mtok, checked 2026-12-25)
- Poixe AI pricing: https://poixe.com/pricing · model list `https://api.poixe.com/v1/models` (188 IDs, checked 2026-12-25)
