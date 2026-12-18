---
title: "Kimi Code API key: how to get one, the base URLs, and Claude Code / Codex CLI / OpenCode setup (2026)"
pubDatetime: 2026-12-18T22:10:00Z
modDatetime: 2026-12-18T22:10:00Z
description: "A Kimi Code API key is not pay-as-you-go: it comes with a Kimi membership (Plus from ¥79/month). Here are the plans and prices vs Claude Code, the api.kimi.com/coding base URLs, config for Claude Code, Codex CLI and OpenCode, and fixes for 401, model not found and subagent errors."
tags: [kimi, kimi-code, claude-code, codex-cli, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/kimi-code-api-key-cover.png"
---

![Kimi Code plans page showing Plus ¥79, Pro ¥159, Max ¥559 and Ultra ¥1,119 per month with annual billing selected](../../../assets/images/blog/kimi-code-api-key-cover.png)

*Kimi Code's plans page, captured 2026-12-19: four tiers, with the annual toggle selected and the monthly-equivalent price shown on each card.*

Search "Kimi Code API key" and you land on a page that assumes you already know what product you are buying. Kimi Code is not Moonshot's pay-as-you-go API. The key you create in the Kimi Code console only works while a Kimi membership is active, the quota is shared with the Kimi app, and the base URL is `api.kimi.com/coding` — not the `api.moonshot.cn` endpoint most tutorials still show.

Here is what the key actually unlocks, what the plans cost in December 2026, and the exact config for Claude Code, Codex CLI and OpenCode, plus the errors people hit right after pasting it in.

## What a Kimi Code API key actually is

Kimi runs three separate products, and Moonshot's own docs ask you to keep them apart:

| Product | Billing | Key / access |
|---|---|---|
| Kimi membership + Kimi Code | Subscription (monthly or annual) | API key from the Kimi Code console, sharing the membership quota |
| Kimi API Open Platform | Pay-as-you-go per token | Separate key at platform.kimi.ai |
| Kimi app / web | Part of the membership | No key involved |

A Kimi Code API key is created at the [Kimi Code console](https://www.kimi.com/code/console). The docs state that up to **5 keys** can be created, that a key is shown in full **only once**, and that all logged-in devices and keys draw from the **same quota** as the Kimi app. Devices idle for more than 30 days are unbound automatically; run `/login` again to re-add them.

New plans dropped the weekly cap. According to the [membership docs](https://www.kimi.com/code/docs/kimi-code/membership.html), new subscribers keep a **5-hour rolling window** plus a **monthly total**, and when the month runs out Kimi Code freezes until the next cycle or an upgrade. The "Go" tier has no Kimi Code quota at all — coding starts at Plus.

## Kimi Code plans and prices (December 2026)

Prices from [kimi.com/code](https://www.kimi.com/code/), captured 2026-12-19. The page bills in CNY:

| Plan | Monthly | Annual (per month) | Annual total |
|---|---|---|---|
| Plus | ¥79 | ¥99 | ¥948 |
| Pro | ¥159 | ¥199 | ¥1,908 |
| Max | ¥559 | ¥699 | ¥6,708 |
| Ultra | ¥1,119 | ¥1,399 | ¥13,428 |

What the tiers unlock matters more than the price. Per the [model docs](https://www.kimi.com/code/docs/kimi-code/models.html):

| Model ID | Context | Minimum plan (new) |
|---|---|---|
| `k3.1-pro` | 262,144 on Plus; 1,048,576 on Pro and above | Plus |
| `k3.1-pro-highspeed` | 1,048,576 | Pro |
| `kimi-for-coding` (K2.8 Preview) | 1,048,576 | Plus |
| `kimi-for-coding-highspeed` (K2.7 Code Highspeed) | 262,144 | Pro |
| `k3`, `k3-256k` | Retired from Kimi Code on 2026-12-18, 20:00 Beijing time | — |

Two traps: `k3.1-pro` is thinking-only — a request with thinking disabled returns HTTP 400 — and a mistyped model ID silently falls back to the non-thinking K2.8 Preview instead of erroring. If you want the 1M window, the request has to use the `k3.1-pro[1m]` form on a Pro or higher plan.

## Kimi Code vs Claude Code: plan prices side by side

For comparison, Anthropic's Claude plans on [claude.com/pricing](https://claude.com/pricing) (USD, captured 2026-12-19):

| Plan | Price | What it includes |
|---|---|---|
| Claude Free | $0 | Limited usage every 5 hours and every week |
| Claude Pro | $20/mo ($17/mo annual, $200 up front) | Claude Code access, 5-hour + weekly limits |
| Claude Max | $100/mo | 5× Pro usage, $100/mo in API credits |
| Claude Ultra | $200/mo | 10× Pro weekly usage, no 5-hour limit for verified accounts |

Kimi Code's ¥79 Plus entry sits below Claude Pro at list price (¥79 is roughly $11), and it swaps Claude's weekly limits for a monthly cap. Whether it is enough depends on how much of your week is agent work — the Kimi plans meter "credits" without printing a token number, so the only honest way to compare is to run a normal week on the smallest tier and watch the console.

If you burn through the subscription, Kimi sells an "extra usage" top-up (加油包): minimum ¥25, up to 10 top-ups a day and ¥3,000 a day, balance capped at ¥10,000. It is priced close to the pay-as-you-go API and only available to subscribers.

![Kimi API Platform pricing page with the K3 model table: kimi-k3.1-pro at $2 input and $10 output per MTok](../../../assets/images/blog/kimi-code-api-key-2.png)

*The pay-as-you-go side: Kimi API Platform pricing, captured 2026-12-19 — `kimi-k3.1-pro` at $2 / $10 per MTok, `kimi-k3` at $3 / $15.*

## Base URLs

The Kimi Code API speaks both OpenAI and Anthropic protocols, with separate hosts for China and overseas accounts:

| Protocol | China | Overseas |
|---|---|---|
| OpenAI (Responses / Chat Completions) | `https://api.kimi.com/coding/v1` | `https://api.kimi.ai/coding/v1` |
| Anthropic-compatible | `https://api.kimi.com/coding/` | `https://api.kimi.ai/coding/` |

Note the trailing slash on the Anthropic URL and the `/v1` on the OpenAI URL. Tools that support the Responses API should use it natively — Kimi serves streaming, reasoning and function calling there, and Codex CLI works without any local translation proxy.

## Claude Code setup

Write this into `~/.claude/settings.json` (or the Windows equivalent), restart Claude Code, then check `/status` — the Base URL should read `https://api.kimi.com/coding/`:

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.kimi.com/coding/",
    "ANTHROPIC_API_KEY": "your-kimi-code-key",
    "ANTHROPIC_MODEL": "k3.1-pro",
    "ANTHROPIC_DEFAULT_FABLE_MODEL": "k3.1-pro",
    "ANTHROPIC_DEFAULT_OPUS_MODEL": "k3.1-pro",
    "ANTHROPIC_DEFAULT_SONNET_MODEL": "k3.1-pro",
    "ANTHROPIC_DEFAULT_HAIKU_MODEL": "k3.1-pro",
    "CLAUDE_CODE_SUBAGENT_MODEL": "k3.1-pro",
    "CLAUDE_CODE_EFFORT_LEVEL": "high",
    "CLAUDE_CODE_AUTO_COMPACT_WINDOW": "262144",
    "CLAUDE_CODE_MAX_CONTEXT_TOKENS": "262144"
  }
}
```

Three things the docs call out specifically. First, `env` in `settings.json` overrides variables exported in your shell, so an old `ANTHROPIC_BASE_URL` left over from another relay will quietly win — clear it. Second, Claude Code calls different model tiers for titles, summaries and subagents, so every `ANTHROPIC_DEFAULT_*` slot and `CLAUDE_CODE_SUBAGENT_MODEL` needs the same value; missing ones fail in the background. Third, `CLAUDE_CODE_AUTO_COMPACT_WINDOW` and `CLAUDE_CODE_MAX_CONTEXT_TOKENS` must match the context you actually bought: `262144` for Plus, `1048576` for `k3.1-pro[1m]` on Pro and up.

Inside a session, `/effort` switches thinking level. Claude Code's `medium` and `high` both map to Kimi's `high`; `xhigh` and `max` map to `max`.

## Codex CLI and OpenCode

**Codex CLI** reads a `~/.codex/config.toml` provider block:

```toml
model = "k3.1-pro"
model_provider = "kimi"
web_search = "live"
model_catalog_json = "~/.codex/models.json"

[model_providers.kimi]
name = "Kimi"
base_url = "https://api.kimi.com/coding/v1"
env_key = "KIMI_API_KEY"
wire_api = "responses"
```

Export `KIMI_API_KEY` in your shell (`env_key` holds the variable's *name*, not the key), and point `model_catalog_json` at a `models.json` that declares the `k3.1-pro` slug with a 1,048,576 context window and `["text", "image"]` inputs. Without it Codex warns `Model metadata not found`.

**OpenCode** needs no config file: run `opencode auth login`, pick **Kimi For Coding**, paste the key, then `/models` to choose `k3.1-pro` and `/variants` to change effort.

## "Not working" fixes

| Symptom | Cause | Fix |
|---|---|---|
| 401 authentication error | Wrong key, or not the Kimi Code key | Create a new key in the Kimi Code console; it is shown once |
| `model not found` | Typo or extra quotes in a model variable | Use the exact IDs: `k3.1-pro`, `k3.1-pro-highspeed`, `kimi-for-coding` |
| Answers got worse after a config edit | Bad model ID silently routed to non-thinking K2.8 Preview | Re-check the model string |
| Background tasks / subagents fail | `ANTHROPIC_DEFAULT_HAIKU_MODEL`, `FABLE` or `CLAUDE_CODE_SUBAGENT_MODEL` missing | Set all of them |
| HTTP 400 after turning thinking off | `k3.1-pro` only runs in thinking mode | Leave thinking on; use `low` effort instead |
| Context limit errors | Compact window set larger than the plan allows | Plus: 262144; Pro+: 1048576 with `k3.1-pro[1m]` |
| Model gone after December 18 | `k3` and `k3-256k` were retired from Kimi Code | Switch to `k3.1-pro` |

## If you would rather not subscribe

The [Kimi API Open Platform](https://platform.kimi.ai/docs/pricing/chat) is pay-as-you-go with no plan: `kimi-k3.1-pro` at $2 input / $10 output per million tokens (cached input $0.20), `kimi-k3` at $3 / $15, batch inference at 60% of list. You use a separate key from `platform.kimi.ai`, not the Kimi Code console key.

If you want one key across several vendors, a relay like [Poixe AI](https://poixe.com/pricing) exposes 185 models on `https://api.poixe.com/v1` (OpenAI format) and `https://api.poixe.com` (Anthropic Messages, no `/v1`), at 20% off list prices with $5 minimum top-up. As of December 19, 2026 its model list still includes `kimi-k3` but not `kimi-k3.1-pro` — check `/v1/models` before you migrate.

## Sources

- Kimi Code membership docs: https://www.kimi.com/code/docs/kimi-code/membership.html (accessed 2026-12-19)
- Kimi Code model docs: https://www.kimi.com/code/docs/kimi-code/models.html (accessed 2026-12-19)
- Kimi Code Claude Code guide: https://www.kimi.com/code/docs/third-party-tools/claude-code.html (accessed 2026-12-19)
- Kimi Code Codex guide: https://www.kimi.com/code/docs/third-party-tools/codex.html (accessed 2026-12-19)
- Kimi Code OpenCode guide: https://www.kimi.com/code/docs/third-party-tools/opencode.html (accessed 2026-12-19)
- Kimi Code plans page: https://www.kimi.com/code/ (captured 2026-12-19)
- Kimi API Platform pricing: https://platform.kimi.ai/docs/pricing/chat (captured 2026-12-19)
- Kimi API product comparison: https://platform.kimi.ai/docs/guide/product-plans (accessed 2026-12-19)
- Claude plans and pricing: https://claude.com/pricing (captured 2026-12-19)
- Poixe AI pricing and model list: https://poixe.com/pricing and https://api.poixe.com/v1/models (checked 2026-12-19)
