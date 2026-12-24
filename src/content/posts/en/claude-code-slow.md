---
title: "Claude Code slow? Eight fixes, from the 2.5GB memory warning to a 120-second relay timeout (December 2026)"
pubDatetime: 2026-12-24T10:15:00Z
modDatetime: 2026-12-24T10:15:00Z
description: "Claude Code slow today, or only on your machine? Check Anthropic's status data first, then the 2.5GB heap warning, auto-compact thrashing, effort levels, WSL search and the 120-second timeout on a relay — with the command that fixes each."
tags: [claude-code, troubleshooting, performance, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-slow-cover.png"
---

![Claude Status page showing All Systems Operational and 30-day uptime for the Claude API classes](../../../assets/images/blog/claude-code-slow-cover.png)

*Claude Status on 2026-12-24: all systems operational, with 30-day uptime between 99.94% and 99.99% per model class. Source: status.claude.com, captured 2026-12-24.*

"Claude Code is slow" can mean three completely different things: Anthropic is having an incident, your own session is choking on a large context, or a network hop — often the relay in front of the API — is adding the delay. Each has its own fix, and the first check takes ten seconds.

## 1. First check whether it's slow for everyone today

Open [status.claude.com](https://status.claude.com). When I pulled it on December 24, 2026 at 08:59 UTC, the banner read **All Systems Operational** and the 30-day window (Nov 24 – Dec 24) showed:

| Service | 30-day uptime |
|---|---|
| Claude API — Haiku-class | 99.99% |
| Claude API — Sonnet-class | 99.98% |
| Claude API — Opus-class | 99.98% |
| Claude API — Fable-class | 99.94% |
| claude.ai conversations / login | 99.99% |

December was not quiet. On **December 7 at 07:16 UTC** a critical "Elevated errors for multiple models" incident took down errors across claude.ai, the Claude API, Claude Code and Cowork for about 53 minutes. On **December 18**, Claude Mythos 5.2 and Fable 5.2 returned elevated errors for 19 minutes. If your slowdown lines up with one of those windows, nothing on your laptop is broken — wait it out, or route to a different model with `/model`.

## 2. Slowing down your computer: the 2.5GB memory warning

If the slowdown is local, Claude Code's own troubleshooting page starts with memory. A session whose heap passes **2.5GB** shows a critical memory usage warning. The documented steps, in order:

1. Run `/compact` to shrink the context.
2. Close and restart Claude Code between major tasks.
3. Add large build directories to `.gitignore`.
4. Start with `claude --safe-mode` to see whether a plugin, MCP server or hook is responsible, then check `/doctor`.

After a restart, `claude --continue` picks the same conversation back up in a fresh process. If memory stays high, `/heapdump` writes `<session-id>.heapsnapshot` and `<session-id>-diagnostics.json` to `~/Desktop` (your home directory on Linux without one). Attach only the `-diagnostics.json` file to a bug report: the heap snapshot contains your whole conversation and credentials.

![Claude Code troubleshooting docs, Performance and stability section](../../../assets/images/blog/claude-code-slow-2.png)

*The documented order of operations for a slow, memory-hungry session. Source: code.claude.com/docs/en/troubleshooting, captured 2026-12-24.*

## 3. Auto-compact thrashing looks exactly like "slow"

When you see `Autocompact is thrashing: the context refilled to the limit`, compaction worked but the context immediately filled again. Usually one oversized file or tool output is the cause. Ask for the file in line ranges, run `/compact keep only the plan and the diff`, move that work to a subagent, or run `/autocompact 1M` if `/autocompact` reports `auto (400k tokens)`. Then compare the `Messages` row in `/context` with the rows above it: if `Messages` is the biggest row, a fresh large output is the culprit.

## 4. Slower than Codex CLI? Look at the model and effort level

Since v2.1.354, the `opus` alias resolves to Opus 5.6 and `sonnet` to Sonnet 5.6 on the Anthropic API, with Haiku 5.5 behind `haiku`. Effort levels (`low` through `max`) default to `medium` on Fable 5.2, Opus 5.5+, Sonnet 5.5+ and Haiku 5.5. A quick edit does not need the same level as a refactor: `/effort low` (or `--effort low`) for one turn, `sonnet` or `haiku` for smaller work. Note that `xhigh` and `max` are meant to buy accuracy with time. One thing that is not a speed problem: Anthropic removed Sonnet 4.6 from the Pro/Max/Ultra model list on December 17, so sessions that quietly moved to Sonnet 5.6 are running a different model, not a slower one.

## 5. Slow search, slow WSL, slow terminal

- **Search misses or crawls**: install your platform's `ripgrep` and set `USE_BUILTIN_RIPGREP=0` in the `env` block of `settings.json`; `claude doctor` should show the system binary instead of `OK (bundled)`.
- **WSL**: projects under `/mnt/c/` pay a disk-read penalty. Move them under `/home/` or run Claude Code natively on Windows.
- **Garbled or laggy rendering** in the VS Code, Cursor or Devin Desktop terminal: `/terminal-setup` sets `terminal.integrated.gpuAcceleration` to `"off"`.
- **Scroll lag** in fullscreen rendering: `/scroll-speed`, or `/tui default` for the classic renderer. Tables above 200 rows only render the first 200 (the rest is a display cap, fixed for slow re-renders in v2.1.208).

## 6. Slow responses through a relay: the 120-second wall

If you call Claude models through a gateway, the slow layer is often the hop in front. On Poixe AI the main endpoint sits behind Cloudflare with a **hard 120-second request timeout**; long agent runs should use a backup endpoint (`api-eu-central-1-dc8.poixe.com` or `api-eu-central-1-dc15.poixe.com`, roughly 600 seconds). Claude Code talks Anthropic Messages, so the base URL is `https://api.poixe.com` with no `/v1`, and stream the response rather than waiting for one big body. The model list showed **188 model IDs, 106 of them free**, on 2026-12-24; paid models bill at 20% off list price (8.0 折) with a $5 minimum top-up.

## Quick checklist

| Symptom | First move |
|---|---|
| Everyone is slow | status.claude.com |
| Machine fans / memory warning | `/compact`, restart, `claude --safe-mode` |
| Thrashing error | split the big file, `/autocompact 1M` |
| Slower than expected | `/model sonnet`, `/effort low` |
| Search or WSL lag | system `ripgrep`, move off `/mnt/c/` |
| Long requests die at ~2 min | backup endpoint, stream |

## Sources

- Claude status page and incident history: https://status.claude.com/
- Claude Code docs, Troubleshooting: https://code.claude.com/docs/en/troubleshooting
- Claude Code docs, model and effort configuration: https://code.claude.com/docs/en/model-config
- Poixe AI docs, base URLs and the 120-second timeout: https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI pricing (8.0 折, $5 minimum): https://poixe.com/pricing
- Poixe AI model list (188 IDs, 106 free, 2026-12-24): https://api.poixe.com/v1/models
