---
title: "Gemini CLI free tier is gone: what is actually free in December 2026 (Antigravity CLI, API keys, 250 requests a day)"
pubDatetime: 2026-12-18T19:15:00Z
modDatetime: 2026-12-18T19:15:00Z
description: "The Gemini CLI free tier for individual Google accounts ended on June 18, 2026. Here is what replaced it (Antigravity CLI's weekly free quota), the Gemini API key free tier at 250 requests a day on Flash models, the enterprise Code Assist limits, and how to keep using Gemini CLI on a relay key."
tags: [gemini-cli, antigravity, free-tier, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gemini-cli-free-tier-2026-cover.png"
---

![Google Antigravity pricing page showing the $0 Individual plan](../../../assets/images/blog/gemini-cli-free-tier-2026-cover.png)

*Google Antigravity's pricing page on December 19, 2026: the Individual plan costs $0/month, includes the CLI, and gets "baseline agent quota refreshed weekly".*

If you search "Gemini CLI free tier" today, you will find a table promising 1,000 requests a day on a personal Google account. That table is still on Google's docs site — and it no longer describes what happens when you run `gemini`. On **June 18, 2026**, Gemini CLI stopped serving free individual accounts and Google AI Pro / Ultra subscribers. The repo README now says it plainly: **"No free tier or Google AI plans."**

So what is actually free in December 2026? Three things, and they are not the ones the old guides describe.

## What the old free tier was

The Gemini CLI quota page (still live, checked December 19, 2026) lists these daily limits:

| Authentication | Tier | Requests per user per day |
|---|---|---|
| Google account | Gemini Code Assist (Individual) | 1,000 |
| Google account | Google AI Pro | 1,500 |
| Google account | Google AI Ultra | 2,000 |
| Gemini API key | Free tier (Unpaid) | 250, Flash models only |
| Vertex AI | Express mode (Free) | Varies |
| Google Workspace | Code Assist Standard / Enterprise | 1,500 / 2,000 |

![Gemini CLI Quotas and pricing page with the request table](../../../assets/images/blog/gemini-cli-free-tier-2026-2.png)

*The Gemini CLI "Quotas and pricing" page, screenshot 2026-12-19. The Google account rows are historical; the API key rows still apply.*

One prompt can consume several model requests, Google notes, and requests are also capped per minute and "subject to availability of the service in times of high demand." The API-key free tier was always the small one: 250 requests a day and Flash models only.

## What is free now

**1. Antigravity CLI, Individual plan — $0/month.** Google moved free, Pro and Ultra users to Antigravity CLI (`agy`) when Gemini CLI stopped serving individual accounts on June 18, 2026. The Antigravity pricing page (December 19, 2026) says the free plan includes the app, CLI, IDE extensions and Python SDK; parallel background agents, subagents, browser use and scheduled tasks; and a **"baseline agent quota refreshed weekly"** with Gemini Helium and Gemini Hydrogen. Google does not publish a number for that weekly quota, and warns that "free trials may receive lower quota entitlements and more limited model availability depending on capacity."

Install it with `curl -fsSL https://antigravity.google/cli/install.sh | bash` on macOS/Linux, or the PowerShell/cmd script on Windows. It auto-detects an existing Gemini CLI install and copies skills, MCP servers, agent profiles and `GEMINI.md` memory across.

**2. Gemini CLI with a Gemini API key.** Google says API-key authentication is "completely unaffected." The docs still list an unpaid API-key tier at 250 requests/day, Flash models only, and pay-as-you-go on a paid key. The README adds a caveat worth reading: Gemini CLI is "not optimized" for the Gemini 4 series, so do not use it to benchmark Gemini 4 models.

**3. Vertex AI Express mode** — 90 days before you have to enable billing, with account-specific limits.

For organizations, nothing changed: Code Assist Standard (1,500/day), Enterprise (2,000/day) and Workspace AI Ultra (2,000/day) keep Gemini CLI on the old daily-request model. Google AI Plus and Workspace AI Standard/Plus are explicitly not supported.

## Hitting the limit, and checking usage

The usual error is `API error: 429 - Resource exhausted`. The FAQ's answers are the boring ones: check usage in Google AI Studio or your Cloud dashboard, batch prompts or add delays, and request a quota increase if you need it permanently. Inside a session, `/stats model` shows token usage and the limits tied to your current quota; a summary also prints on exit.

Two mechanics are easy to miss. Model routing is on by default: when the selected model fails on quota or a server error, Gemini CLI offers a fallback (it prompts by default before switching). And the model you get is decided in this order: `--model` flag, `GEMINI_MODEL` env var, `model.name` in `settings.json`, the optional local Gemma router, then the default `auto`.

Also: do not try to recycle the Google login. The FAQ says pointing third-party tools such as Claude Code, OpenClaw or OpenCode at Gemini CLI's OAuth is a terms violation that can get the account suspended. If you want another coding agent on Gemini, use an API key.

## Past the cap: an API key through a relay

If you simply want a key that does not run out at 250 requests, the Gemini CLI route still works with a relay. Two environment variables:

```bash
export GOOGLE_GEMINI_BASE_URL="https://api.poixe.com"
export GEMINI_API_KEY="$POIXE_API_KEY"
```

Then run `gemini`, pick **Use Gemini API Key** under `/auth`, and keep the token on the Gemini Content protocol. The base is the bare origin — no `/v1beta`. You can park both lines in `~/.gemini/.env` so every project picks them up.

Poixe's model list returned 185 models on December 18, 2026, with about 106 of them free, billing at 8 折 (official list price × 0.8) and $5 minimum top-up. Gemini prices per 1M tokens, checked the same day:

| Model | Official in / out | Poixe at 8 折 |
|---|---|---|
| gemini-4-hydrogen | $1.50 / $7.50 | $1.20 / $6.00 |
| gemini-4-neon | $3.00 / $15.00 | $2.40 / $12.00 |
| gemini-3.8-flash | $0.75 / $3.75 | $0.60 / $3.00 |
| gemini-3.5-flash-lite | $0.30 / $2.50 | $0.24 / $2.00 |

Gemini Helium, the model Antigravity's free plan lists, is not in Poixe's `/v1/models` yet as of December 18, 2026 — Hydrogen and Neon are. And if you stay on Antigravity itself, its pricing page has an API-key tab for bringing your own Gemini API key on pay-as-you-go billing.

The short version: the 1,000-request free Google-account plan is over, the free path is Antigravity CLI with a weekly quota, and the 250/day API-key tier is alive. If neither suits you, a relay key is two environment variables away.

## Sources

- [google-gemini/gemini-cli README](https://github.com/google-gemini/gemini-cli) (checked 2026-12-19)
- [Gemini CLI — Quotas and pricing](https://geminicli.com/docs/resources/quota-and-pricing/) (checked 2026-12-19)
- [Gemini CLI — FAQ](https://geminicli.com/docs/resources/faq) (429 errors, `/stats`, OAuth tool policy)
- [Gemini CLI — Model routing](https://geminicli.com/docs/cli/model-routing) (fallback, model precedence)
- [Google Developers Blog — Transitioning Gemini CLI to Antigravity CLI](https://developers.googleblog.com/en/an-important-update-transitioning-gemini-cli-to-antigravity-cli/) (May 19, 2026; cutoff June 18, 2026)
- [GitHub Discussion #28017 — Gemini CLI stopped serving individual accounts](https://github.com/google-gemini/gemini-cli/discussions/28017) (June 18, 2026; install commands, migration)
- [Google Antigravity — Pricing](https://antigravity.google/pricing) (checked 2026-12-19)
- [Poixe Docs — Gemini CLI](https://docs.poixe.com/en/use-cases/code/gemini-cli), [Poixe models](https://api.poixe.com/v1/models), [Poixe pricing](https://poixe.com/pricing) (checked 2026-12-18/19)
- Related on this blog: [Gemini CLI + Poixe AI setup](/blog/posts/en/gemini-cli-poixe-ai-setup/), [Gemini API free tier in 2026](/blog/posts/en/gemini-api-free-tier-2026/)
