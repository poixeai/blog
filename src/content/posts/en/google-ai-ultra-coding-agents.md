---
title: "Google AI Ultra in coding agents: a separate monthly Gemini 4 allowance in OpenCode, Amp, Pi and Hermes Agent (pilot ends 9 January 2027)"
pubDatetime: 2026-12-25T11:09:00Z
modDatetime: 2026-12-25T11:09:00Z
description: "Since 9 December 2026, personal Google AI Ultra subscribers get an extra monthly allowance to run Gemini 4 Neon, Carbon, Hydrogen and Helium inside seven coding agents — Amp, fx from Vercel, Hermes Agent, omp, OpenClaw, OpenCode and Pi — without touching Antigravity limits. Here is who qualifies, how to connect, and what breaks."
tags: [google-ai-ultra, gemini, coding-agents, opencode, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/google-ai-ultra-coding-agents-cover.png"
---

![Google AI Ultra banner: use Gemini 4 directly in eligible coding agents — OpenCode, Hermes Agent, OpenClaw, Amp, Pi, omp, fx from Vercel](../../../assets/images/blog/google-ai-ultra-coding-agents-cover.png)

*Google's announcement banner for the pilot (9 December 2026): seven third-party coding agents.*

Since **9 December 2026**, a personal Google AI Ultra subscription does something it never did before: it logs into third-party coding agents. In a fixed 30-day pilot **running through 9 January 2027**, Ultra subscribers get an **added monthly allowance** for Gemini 4 models inside seven officially listed apps — **Amp, fx from Vercel, Hermes Agent, omp, OpenClaw, OpenCode and Pi** — and using it has **zero impact** on existing limits in the Gemini app, Google AI Studio or Google Antigravity.

That last part is the real product: not a discount, but a second bucket of quota you can spend in OpenCode without burning your Antigravity week.

## Who is eligible

| Plan or account | Eligible in the pilot? | How to get access |
|---|---|---|
| Google AI Ultra (individual, or the paying family-plan manager) | yes | connect it in the app's model provider settings |
| Google AI Ultra shared family member | no | only the paying manager; connect a separate personal Ultra account or a Gemini API key |
| Google AI Pro / AI Plus | no | upgrade to Ultra, or connect a Gemini API key |
| Workspace, Education, Ultra for Business | no | paid Gemini API key with Cloud Billing |

The account must be a personal `@gmail.com` with verified 18+ age, and you must be in a region where both Google AI Ultra and the Gemini API are supported. No waitlist — eligible subscribers connect immediately.

## Which Gemini 4 models you get

| Model | Model ID | Google's framing |
|---|---|---|
| Gemini Helium | `gemini-helium` | best-in-class intelligence for everyday interactive coding and parallel subagents |
| Gemini Neon | `gemini-4-neon` | deep reasoning with fast end-to-end completion |
| Gemini Carbon | `gemini-4-carbon` | most capable reasoning for long-horizon projects and deep debugging |
| Gemini Hydrogen | `gemini-4-hydrogen` | speed and efficiency for everyday coding and agentic loops |
| Gemini 3.5 Flash-Lite | `gemini-flash-lite-latest`, `gemini-3.5-flash-lite` | low-latency searches and lightweight background work |

The announcement post lists Neon, Carbon, Hydrogen and 3.5 Flash-Lite; the docs page adds `gemini-helium`. Either way, **all models and all seven apps share one monthly pool**, and larger reasoning models drain it faster. Google's own advice: start a fresh session per task and use Helium, Hydrogen or Flash-Lite for routine work.

![Google AI Studio docs page for the AI Ultra coding agent pilot, listing Amp, fx, Hermes Agent, omp, OpenClaw and OpenCode](../../../assets/images/blog/google-ai-ultra-coding-agents-2.png)

*The official docs page (screenshot 25 December 2026) with the eligible coding agents list.*

## How to connect (and the 7-day catch)

1. Open an eligible agent's model provider settings and pick **Google AI Ultra plan** (some CLIs call it "Sign in with Google (AI Ultra)" or "Continue with Google").
2. Your system browser opens; choose the personal Google Account holding the Ultra subscription.
3. Check the consent screen shows the app's own name and logo — not Antigravity's — then **Connect**. The grant is inference-only.
4. Return to the app and select a Gemini model under Google AI Ultra plan.

Two operational details that will bite you on a server:

- **The session is bound to the machine where you start it.** Copying the saved credential file to another box does not work. On a remote SSH machine or devbox, run the connect command there and forward the callback port (`ssh -L <port>:127.0.0.1:<port>`), or open the printed link locally and paste the final `http://127.0.0.1:...` URL back.
- **You have to reconnect every 7 days** (`invalid_grant` / `invalid_dpop_proof`). A skewed clock also breaks the proof, so keep NTP on.

To disconnect: "Sign out on this device" in the app, or "Disconnect Google Account" (also available in your Google Account's third-party connections page). Disconnecting blocks new requests immediately.

## What the connection does not give you

Inference only. The docs are explicit:

- No Gmail, Drive, Google Chat, Gemini app chats, Cloud Billing or API keys are shared.
- **Search grounding (`google_search`), server-side Deep Research, File Search, image generation and TTS are not supported.** Requests needing them return `400`, `403`, or a zero-quota `429`. Use a Gemini API key for those.
- Requests fall under the Gemini API **unpaid** terms: prompts, code context, tool calls and responses **may be logged** to improve Google products. Don't send confidential or regulated enterprise code through a personal Ultra plan — use a paid API key with Cloud Billing.
- There is an **undisclosed monthly allowance** (Google only says "pilot quota limits apply") plus a 1-minute burst limit that can return a short 429 even with allowance left. Check remaining quota in the app (`/usage` or `/status`).

## When a paying key is the better call

The pilot is a nice freebie if you already pay for Ultra. It is not a reason to buy Ultra, and it ends on 9 January 2027. After that — or once the monthly pool is gone — Google tells you to connect a **Gemini API key**; you can also claim the monthly Google Cloud credits included with the plan ($40/month on Ultra 5x, $100/month on Ultra 20x per Google's AI plans page, claimable in AI Studio).

Pay-as-you-go Gemini 4 list vs Poixe AI at 80% of list (USD per 1M tokens, 25 December 2026):

| Model | Google list (in / cached / out) | Poixe at 0.8× (in / cached / out) |
|---|---|---|
| `gemini-4-carbon` | $4.00 / $0.20 / $20.00 | $3.20 / $0.16 / $16.00 |
| `gemini-4-neon` | $3.00 / $0.15 / $15.00 | $2.40 / $0.12 / $12.00 |
| `gemini-4-hydrogen` | $1.50 / $0.075 / $7.50 | $1.20 / $0.06 / $6.00 |
| `gemini-helium` | $1.50 / $0.075 / $7.50 | $1.20 / $0.06 / $6.00 |

Poixe has all four IDs live on `/v1/models` (188 models on 25 December 2026) at the same 80% rate, OpenAI-compatible at `https://api.poixe.com/v1`, Anthropic-style at `https://api.poixe.com` without `/v1`, top-ups from $5. So the honest rule: **use the Ultra pilot allowance until it runs out, then point the same agent at an API key** — Google's or an aggregator's — rather than buying a second subscription.

## Traps

- **Do not reuse an Antigravity login or unofficial plugin.** The blog post and docs both warn that reusing an Antigravity token or a third-party proxy inside a coding agent violates Antigravity's terms and "may result in permanent loss of access to this feature" — the ToS also allows suspending Antigravity access.
- **Unlisted apps are out.** Amp, fx, Hermes Agent, omp, OpenClaw, OpenCode, Pi only. Anything else = API key.
- **Family members can't connect**, even if they have their own Ultra plan on an account that is also a non-paying family member — that combination may be blocked at consent.
- **"User location is not supported" (400)** usually means a VPN or proxy is exiting through a region where either Ultra or the Gemini API is unavailable.
- **Model not offered (400)**: the app asked for a model outside the pilot list. Update the app, then pick from the five above.

## FAQ

**Is this free?** No extra charge beyond your existing personal Google AI Ultra plan during the pilot; Google charges nothing for the connection. The apps may still charge for their own hosting or paid features.

**Does it count against my Antigravity limits?** No. Third-party usage draws from a separate added monthly allowance; hitting a limit there has zero effect on Antigravity, the Gemini app or AI Studio.

**What happens on 10 January 2027?** The fixed 30-day pilot ends. To keep using Gemini in those agents, connect a Gemini API key (and optionally claim the plan's monthly API credits).

**Can I use it on a remote devbox or CI runner?** You can, but the connection is machine-bound and expires every 7 days, so it is a poor fit for CI. Use an API key there.

**Can I use my Google AI Pro plan?** No. Only personal Google AI Ultra; Pro, Plus, family members and Workspace accounts are not eligible during the pilot.

## Sources

- [Google — Try your Google AI Ultra plan in eligible coding agents (9 December 2026)](https://blog.google/innovation-and-ai/technology/developers-tools/google-ai-ultra-eligible-coding-agents/) (pilot dates, seven apps, extra monthly allowance, connect flow, permissions, model list)
- [Google AI Studio Docs — Use your Google AI Ultra plan in eligible coding agents](https://aistudio.google.com/docs/google-ai-plan-in-other-apps) (eligibility table, model IDs, remote/SSH note, 7-day reconnect, unsupported features, data terms, troubleshooting), read 25 December 2026
- [Google AI Studio Docs — Google AI plans](https://aistudio.google.com/docs/google-ai-plans) (monthly API credits: $40 Ultra 5x / $100 Ultra 20x), read 25 December 2026
- Poixe AI `price_v2` API (`gemini/default/gemini-4-carbon|neon|hydrogen|helium`, `level_config 2000 = 0.8`) and [`/v1/models`](https://api.poixe.com/v1/models) (188 IDs), read 25 December 2026
- [Gemini API pricing](https://ai.google.dev/gemini-api/docs/pricing) (Gemini Carbon $4.00/$0.20/$20.00, Neon $3.00/$0.15/$15.00, Helium and Hydrogen $1.50/$0.075/$7.50 per 1M), read 25 December 2026
- [Poixe AI pricing](https://poixe.com/pricing) and [docs](https://docs.poixe.com)
