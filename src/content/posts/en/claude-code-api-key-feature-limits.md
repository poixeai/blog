---
title: "Claude Code on an API key: 15 features that still require a claude.ai subscription"
pubDatetime: 2026-12-29T00:15:00Z
modDatetime: 2026-12-29T00:15:00Z
description: "Anthropic's feature-availability page lists 15 Claude Code features that need a claude.ai login — cloud sessions, Desktop, /schedule, Remote Control, MCP events, computer use, voice. What an API key or a relay still gets, and where the break-even against $20 Pro sits."
tags: [claude-code, api-key, configuration, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-api-key-feature-limits-cover.png"
---

![Claude Code docs, Feature availability: Features that require a Claude subscription](../../../assets/images/blog/claude-code-api-key-feature-limits-cover.png)

*Claude Code docs → Administration → Feature availability, section "Features that require a Claude subscription". Captured 2026-12-29.*

There are two ways to pay for Claude Code: a claude.ai plan (Pro $20, Max $100, Ultra $200 per month, and the free plan does not include Claude Code), or an API key from Anthropic's Console or from a relay such as Poixe AI. The binary is identical. What differs is the list of features the login can reach.

Anthropic's own [feature-availability page](https://code.claude.com/docs/en/feature-availability) now spells that out: **15 features require signing in with a claude.ai account** and, in its words, "are not reachable with an Anthropic Console API key or from a third-party provider". People searching "Claude Code without subscription" usually get the setup answer; this is the answer to the question they ask next — what breaks.

## The 15 subscription-only features

| # | Feature | What stops on an API key |
|---|---|---|
| 1 | Cloud sessions and Claude Code on mobile | `claude --cloud` and `--teleport` need `claude auth login`; cloud sessions always use subscription credentials, an env key does not override them |
| 2 | Claude Code Desktop | The Code tab needs a claude.ai login (one partial exception below) |
| 3 | Cloud scheduled tasks (`/schedule`) | routines need a claude.ai login; a local `/loop` or `claude -p` in cron keeps working |
| 4 | Ultrareview | subscription only |
| 5 | Code Review | Team and Enterprise plans |
| 6 | PR Steward | Team and Enterprise plans |
| 7 | Claude Approvals | Team and Enterprise plans |
| 8 | Remote Control | docs: "API keys are not supported" |
| 9 | MCP events (beta) | Pro, Max and Ultra; servers must be added directly to Claude Code; gateways are ineligible |
| 10 | Chrome extension | subscription only |
| 11 | Computer use | subscription only |
| 12 | Artifacts | Pro, Max, Ultra, Team and Enterprise |
| 13 | Voice dictation | `/voice` requires a claude.ai account |
| 14 | `/access` command | subscription only |
| 15 | `/eval-builder` command | subscription only |

## What an API key still gets

![Claude Code docs: features available on every provider](../../../assets/images/blog/claude-code-api-key-feature-limits-2.png)

*The same page's "Features available on every provider" list, which is what a relay-based setup actually uses. Captured 2026-12-29.*

The everyday tool is never gated: the CLI and Agent SDK, the VS Code and JetBrains extensions, subagents, hooks, commands and skills, CLAUDE.md memory, plugins, locally configured MCP servers, checkpoints, sandboxing, workflows, OpenTelemetry metrics and the managed settings file. Headless `claude -p` works the same way, which is what CI pipelines use.

Three details decide whether your setup feels complete:

- **claude.ai connectors** load only when the subscription is the active authentication method. MCP servers you add yourself load on any provider.
- **Web search** is a server-side tool: it is marked available on a Claude subscription and on a Console key, unavailable on Bedrock. Through a relay it depends on whether the relay passes that tool through.
- **Desktop is the partial exception.** Gateway routing can be configured in the app or by an administrator, and Claude Desktop on a third-party setup runs the Code tab against supported cloud providers or a self-hosted LLM gateway.

## Subscription or token bill: the money

Claude Code models, official list price and what Poixe AI charges at its 8.0 折 (20% off) discount, per 1M tokens, checked 2026-12-29:

| Model | Official in / cache / out | At 8.0 折 |
|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.01 / $0.50 | $0.08 / $0.008 / $0.40 |
| `claude-sonnet-5-6` | $2.00 / $0.10 / $10.00 | $1.60 / $0.08 / $8.00 |
| `claude-opus-5-6` | $4.00 / $0.20 / $20.00 | $3.20 / $0.16 / $16.00 |

At those rates, a month on `claude-sonnet-5-6` with no cache hits looks like this:

| Input / output per month | API bill | Closest plan |
|---|---|---|
| 5M / 0.5M | $12 | under Pro |
| 10M / 1M | $24 | Pro $20 is cheaper |
| 10M / 1M, 70% of input cached | $13.36 | under Pro |
| 40M / 4M | $96 | about Max $100 |

Pro is $20 a month, or $17 a month billed annually ($200 up front), and gives 1x usage across 5-hour and weekly limits. Max is $100 for 5x Pro usage plus $100 a month in Claude Platform API credits; Ultra is $200 with no 5-hour limit on verified accounts, 10x Pro weekly usage and $200 in credits. The break-even against Pro sits near 7M input + 0.7M output tokens a month at 8.0 折 with no cache. Until January 3, 2027 paid plans also count usage at half toward both limits (the holiday 2x promotion) — the API is excluded from it.

One catch on those bundled credits: Max and Ultra credits sit on the Claude Platform balance and **cannot be spent in Claude Code**. For Claude Code you buy Console credits separately ($5 minimum, expire after a year, non-refundable), or top up a relay account.

## Switching in three lines

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com   # Anthropic protocol: no /v1
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY        # or ANTHROPIC_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-6
claude
```

Run `/status` and check the login line: if it still names your Claude account, the export did not reach the process. Claude Code resolves credentials in a fixed order — cloud provider flags, `ANTHROPIC_AUTH_TOKEN` (Bearer), `ANTHROPIC_API_KEY` (X-Api-Key), `apiKeyHelper`, `CLAUDE_CODE_OAUTH_TOKEN`, then the `/login` session. When both a subscription login and a key exist, the key wins once you approve it; `unset ANTHROPIC_API_KEY` goes back. Poixe's free CLI2API bucket covers 200 requests a day, 10 requests a minute and 2M tokens a day on `claude-sonnet-4-6` and `claude-haiku-4-5-20251001`; paid models run at 8.0 折 with a $5 minimum top-up (188 model IDs on the platform, 106 of them free, 2026-12-29).

## Three things to settle before you cancel

- **Organisation policy wins.** If your machine's managed settings set `forceLoginMethod` or `forceLoginOrgUUID`, sessions that authenticate with `ANTHROPIC_API_KEY`, `ANTHROPIC_AUTH_TOKEN` or `apiKeyHelper` are blocked at startup, because membership can't be verified.
- **MCP events and gateway eligibility.** MCP event subscriptions are a gateway-ineligible beta, so a relay cannot turn them on later.
- **Auto mode is moving server-side.** Anthropic's notice says server-side checks become mandatory on February 16, 2027 and a gateway must pass requests and responses through unchanged and route to a Claude model; see our [earlier write-up on the gateway requirement](https://poixeai.github.io/blog/posts/en/claude-code-auto-mode-gateway/).

## TL;DR

- 15 Claude Code features need a claude.ai login; an API key and a relay cannot reach cloud sessions, Desktop's Code tab, `/schedule`, Remote Control, MCP events, computer use, voice dictation or Artifacts.
- CLI, Agent SDK, VS Code/JetBrains, subagents, hooks, skills, local MCP servers, sandboxing and headless `-p` all work on an API key.
- At 8.0 折, `claude-sonnet-5-6` runs $1.60 in / $8.00 out per 1M; Pro $20 breaks even around 7M input + 0.7M output a month.
- Base URL for Claude Code is `https://api.poixe.com` with no `/v1`; verify with `/status`.

## Sources

- Claude Code docs, Feature availability (15 subscription-gated features; features available on every provider; Desktop partial exception): https://code.claude.com/docs/en/feature-availability
- Claude Code docs, Authentication (credential precedence, cloud sessions use subscription credentials, env sources blocked under org policy): https://code.claude.com/docs/en/authentication
- Claude Code docs, Remote Control ("API keys are not supported"): https://code.claude.com/docs/en/remote-control
- Claude Code docs, Claude Code on the web (`--cloud` requires claude.ai sign-in): https://code.claude.com/docs/en/claude-code-on-the-web
- Claude Code docs, MCP events: https://code.claude.com/docs/en/mcp
- Claude plans and pricing (Pro $20 / $17 annual, Max $100, Ultra $200; usage-credit and API-credit columns): https://claude.com/pricing
- Claude Platform docs, API credits for Max, Ultra and Team subscribers (credits cannot be used in Claude Code): https://platform.claude.com/docs/en/about-claude/api-credits-for-subscribers
- Anthropic Help Center, Holiday 2026 usage promotion: https://support.claude.com/en/articles/19096155-holiday-2026-usage-promotion
- Poixe AI pricing feed (Claude snapshot 2026-12-29): https://backend.poixe.com/api/tool/price_v2 and https://poixe.com/pricing
- Poixe AI free CLI2API quotas (Coding-agent bucket): https://backend.poixe.com/api/tool/cli2api_free_model_summaries
- Poixe AI model statistics (106 free of 188, 2026-12-29): https://backend.poixe.com/api/tool/model_statistics
- Poixe AI model list: https://api.poixe.com/v1/models
