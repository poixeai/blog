---
title: "MiniMax M Plan with Claude Code: the settings.json, the two-key trap and what $22 a month buys (December 2026)"
pubDatetime: 2026-12-31T01:20:00Z
modDatetime: 2026-12-31T01:20:00Z
description: "MiniMax now ships a Claude Code setup page and a $22–$200/month M Plan subscription with 1M-context M4. Here is the tested settings.json, the M Plan API key vs pay-as-you-go key trap, quota windows, and when pay-as-you-go at $0.80/$3.10 is cheaper."
tags: [minimax, claude-code, api-gateway, pricing]
draft: false
ogImage: "../../../assets/images/blog/minimax-claude-code-setup-cover.png"
---

![MiniMax API platform pricing overview, LLM table with M4, M4-Highspeed and M3.1 Flash, captured 31 December 2026](../../../assets/images/blog/minimax-claude-code-setup-cover.png)

*MiniMax's API pricing overview, captured on 31 December 2026: M4 at $0.80 in / $3.10 out per million tokens, Highspeed and US-hosted variants beside it, M3.1 Flash at $0.15 / $0.60.*

MiniMax released M4 on December 3 — a 2.74-trillion-parameter open-weight flagship with a 1M-token context — and its docs now carry a dedicated Claude Code page. The pitch is simple: subscribe to **M Plan** for $22 to $200 a month, paste the M Plan API key into `~/.claude/settings.json`, and run Claude Code against M4 instead of paying per token.

Whether that is a good deal depends on details MiniMax buries in its FAQ. Here is the setup, the prices, and the traps, all checked on **31 December 2026**.

## M Plan tiers and the per-unit math

| Tier | Monthly | Yearly | Usage vs Go | Cost per 1× |
|---|---|---|---|---|
| Go | $22 | 10 months' price (2 free) | 1× | $22.00 |
| Explore | $55 | 10 months' price | 3× | $18.33 |
| Build | $132 | 10 months' price | 7.5× | $17.60 |
| Scale | $200 | 10 months' price | 11.5× | $17.39 |

Annual billing is "pay 10 months, get 2 free" — no separate annual list price. The per-1× column is my arithmetic, not MiniMax's: Explore downward is where the discount shows up (Go is the expensive tier per unit of quota), and Build to Scale is almost flat. There is no downgrade path; upgrades are prorated and take effect immediately.

![MiniMax M Plan page with Go, Explore, Build and Scale price cards, captured 31 December 2026](../../../assets/images/blog/minimax-claude-code-setup-2.png)

*The M Plan page on 31 December 2026: Go $22, Explore $55, Build $132, Scale $200. Yearly is two months free.*

MiniMax does **not** publish how many tokens a "1×" is. It only says quota use depends on model, context length, task complexity and reasoning effort, with M4 and video draining faster. So the honest answer to "is Go enough" is: subscribe for a month, then read the usage API (below). For scale, $22 buys roughly 27.5M M4 input tokens or 7.1M output tokens at list price.

## What the subscription covers, and what eats the quota

All four tiers include M4, M3.1 Flash, DeepSeek V4.1 Flash, H3 Image and the speech model, plus web search and multimodal understanding. Explore and up add the H3 video model and H3 Image Highspeed — Go has no video at all.

Quota runs on two windows, and this is the part people miss:

| Tier | 5-hour window | Weekly window |
|---|---|---|
| Go / Explore / Build | M3.1 Flash and other non-M4 models only | everything |
| Scale | none | everything |

On Go, Explore and Build, **M4, DeepSeek V4.1 Flash, image and video models consume only the weekly quota** — so you can keep coding on M4 after the 5-hour window is gone. Each window starts with your first use rather than on a fixed clock: a 5-hour window opened at 10:00 ends at 15:00 even if you exhaust it at noon. Unused quota does not roll over. Credits (which you can also buy standalone) last a year from purchase and are only touched after the included quota is used up.

## Pointing Claude Code at MiniMax

The manual route is `~/.claude/settings.json`:

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.minimax.io/anthropic",
    "ANTHROPIC_AUTH_TOKEN": "<MINIMAX_API_KEY>",
    "CLAUDE_CODE_AUTO_COMPACT_WINDOW": "524288",
    "CLAUDE_CODE_EFFORT_LEVEL": "max",
    "ANTHROPIC_MODEL": "MiniMax-M4[1m]",
    "ANTHROPIC_DEFAULT_SONNET_MODEL": "MiniMax-M4[1m]",
    "ANTHROPIC_DEFAULT_OPUS_MODEL": "MiniMax-M4[1m]",
    "ANTHROPIC_DEFAULT_HAIKU_MODEL": "MiniMax-M4[1m]"
  }
}
```

MiniMax's own docs recommend `MiniMax-M4[1m]` for the 1M-context form, a 512K auto-compaction window (524288), and effort `max`. Two alternatives: run `npx -y mmx-cli@latest agent setup`, which installs Claude Code if needed and rewrites settings.json; or use CC Switch's MiniMax preset and tick "Declare 1M". Verify inside Claude Code with `/status` (must show `api.minimax.io/anthropic`) and `/model` (must show `MiniMax-M4`).

## The two-key trap

There are two API keys on a MiniMax account and they are **not interchangeable**:

- **M Plan API key** (from Plan Details) — draws on subscription quota and Credits first.
- **Standard pay-as-you-go key** — bills your account balance at list price.

MiniMax's FAQ answers "why is my balance still being charged after subscribing" with exactly this: the tool is holding a pay-as-you-go key. Conversely, an M Plan key does not spend your balance when the quota runs out — it stops, then uses Credits if you enabled that.

## What breaks it (the "not working" list)

1. **Shell variables win over settings.json.** If `ANTHROPIC_BASE_URL` or `ANTHROPIC_AUTH_TOKEN` is exported in `~/.bashrc` or `~/.zshrc`, it overrides the file. The docs say to `unset` both and delete the lines.
2. **Model names without the suffix.** The docs pair `MiniMax-M4[1m]` with the 512K compaction setting; a bare `MiniMax-M4` may cap you at the default context.
3. **Trying to switch effort mid-session.** While `CLAUDE_CODE_EFFORT_LEVEL` is set, `/effort` has no effect — remove the variable first. MiniMax also warns that some Claude Code versions send `xhigh` as `high`, so `max` is the safe ceiling.
4. **Expecting thinking to turn off.** Thinking is always on for M4. `MAX_THINKING_TOKENS=0` and `alwaysThinkingEnabled: false` are ignored.
5. **Treating it like production capacity.** M Plan is for one person's interactive use; MiniMax recommends pay-as-you-go for production. RPM/TPM throttling recovers "within about a minute", but limits can tighten at peak.

Usage can be checked three ways: the console's Plan Usage page, `mmx quota` from MiniMax CLI, or the endpoint the docs document:

```bash
curl -H 'Authorization: Bearer <M_PLAN_KEY>' \
  'https://api.minimax.io/backend/account/token_plan/remains_percent'
```

It returns 5-hour and weekly used percentages with reset timestamps.

Also worth knowing: MiniMax Code runs a separate off-peak promo — during 7:00 AM–5:00 PM PST, MiniMax language models use **50% less subscription quota**. It only applies in MiniMax Code, to subscription usage (not Credits), and the end date is unpublished.

## When pay-as-you-go is cheaper

List prices on 31 December 2026, per million tokens:

| Model | Input | Cache read | Output | 1M in + 200k out |
|---|---|---|---|---|
| MiniMax-M4 | $0.80 | $0.05 | $3.10 | $1.42 |
| MiniMax-M4-Highspeed | $1.60 | $0.10 | $6.20 | $2.84 |
| MiniMax-M4 (US hosting) | $1.20 | $0.075 | $4.65 | $2.13 |
| MiniMax-M3.1-Flash | $0.15 | $0.015 | $0.60 | $0.27 |
| MiniMax-M3 (≤512K, legacy 50% off) | $0.30 | $0.06 | $1.20 | $0.54 |
| DeepSeek V4.1 Flash (Peak / Off-peak) | $0.30 / $0.15 | $0.006 / $0.003 | $1.20 / $0.60 | $0.54 / $0.27 |

The third-party **DeepSeek V4.1 Flash** rows follow DeepSeek's own peak schedule: peak is 01:00–04:00 and 06:00–10:00 UTC, Monday to Friday, excluding Chinese public holidays; everything else is off-peak at half price. That is a different 50% from the MiniMax Code promo above — one discounts quota, the other discounts the token price.

US hosting via `api-us.minimax.io` costs 50% more and keeps requests in the US with zero data retention on by default. MiniMax's model page describes M4 as an "open-weight flagship", but its Hugging Face org on 31 December listed weights up to M3.1-Flash, H3, H3-Image and Music3 — no M4 repository yet.

## On Poixe, meanwhile

Poixe AI's `/v1/models` on 31 December listed 188 IDs and none of them were MiniMax, so M4 is not reachable through a Poixe key today. The same DeepSeek V4.1 Flash workload is: `deepseek-v4-flash` on Poixe lists at $0.2985 / $1.194 and is billed at the 0.8× promotional rate, i.e. **$0.2388 in / $0.9552 out** all day — cheaper than MiniMax's peak price for the identical model, about 59% more expensive than MiniMax's off-peak rate. Poixe also has about 106 free models for testing and top-ups from $5; you can check the live price page before committing to a subscription.

## Sources

- MiniMax API pricing overview (queried 31 December 2026): https://platform.minimax.io/docs/pricing/overview
- MiniMax M Plan introduction, tiers and models: https://platform.minimax.io/docs/m-plan/intro
- M Plan FAQ (API key separation, Credits, resets): https://platform.minimax.io/docs/m-plan/faq
- M Plan usage rules and quota API: https://platform.minimax.io/docs/m-plan/usage-rules
- M Plan off-peak offer: https://platform.minimax.io/docs/m-plan/off-peak-offer
- Claude Code setup: https://platform.minimax.io/docs/m-plan/claude-code
- Anthropic SDK / Anthropic-compatible endpoint: https://platform.minimax.io/docs/api-reference/text-anthropic-api
- MiniMax models overview and release notes: https://platform.minimax.io/docs/guides/models-intro · /release-notes/models
- MiniMax M Plan pricing page: https://www.minimax.io/m-plan
- Poixe AI models (188 IDs) and pricing: https://api.poixe.com/v1/models · https://poixe.com/pricing
