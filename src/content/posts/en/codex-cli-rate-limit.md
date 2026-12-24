---
title: "Codex CLI rate limit: how to check it with /status, when it resets, and how to keep coding (2026)"
pubDatetime: 2026-12-24T23:12:00Z
modDatetime: 2026-12-24T23:12:00Z
description: "Codex CLI's \"You've hit your usage limit\" is a plan allowance, not an API error. Where the 5-hour and weekly windows come from, how to read /status and the usage dashboard, and when an API key is the cheaper escape hatch."
tags: [codex, rate-limits, coding-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-rate-limit-cover.png"
---

![OpenAI's per-model Codex usage estimates for Plus and Standard Business](../../../assets/images/blog/codex-cli-rate-limit-cover.png)

*OpenAI's own table: local messages per five-hour window, by model. Image: learn.chatgpt.com/docs/pricing.*

Codex CLI stopped mid-task and printed `You've hit your usage limit. Try again at ...`. That line is not a network problem and it is not a 429. It is your ChatGPT plan allowance running out — a completely different system from API rate limits, with its own clocks. Here is how to read it, when it actually resets, and the three ways out.

## Two limit systems that people keep confusing

| | Subscription login | API key |
|---|---|---|
| What is metered | Messages/allowance per ChatGPT plan | RPM and TPM on the API organization |
| Windows | Five-hour window, plus weekly (plan-dependent) | Per-minute and per-day |
| Error you see | `You've hit your usage limit` with a reset time | HTTP `429`, `error.code` in the body |
| Where to check | `chatgpt.com/codex/settings/usage`, `/status` | Response headers, platform limits page |
| Cost model | Included in $20/$100+ plan, then credits | Pay per token |

OpenAI's pricing page says it plainly: API-key sessions use separate API pricing, not your ChatGPT allowance — and API prices don't estimate included tasks. So switching between the two changes which limit you hit, not how fast Codex runs.

## Check what you actually have left

- **`/status` in a session.** It prints the active model, approval policy, writable roots and current token usage; OpenAI's FAQ points to it as the in-session way to see remaining limits.
- **`/usage` in a session.** Opens the usage menu, where you can view token activity or redeem an earned reset. `/usage daily`, `/usage weekly` and `/usage cumulative` jump straight to a view.
- **The usage dashboard.** `chatgpt.com/codex/settings/usage` is the authoritative page for current limits and reset times. OpenAI suggests checking it every week or two to see your pace.

Two things to note before you panic. The five-hour window starts when you send your first message after the previous one ends — it is not aligned to the clock. And the reset time printed in the error is your local time; compare it against every row on the usage page, because on Plus there are two rows that expire independently.

## The five-hour window versus the weekly one

OpenAI's pricing page describes the windows like this: Plus and Standard Business get a five-hour window plus a weekly limit that may also apply; **Pro plans currently have no five-hour limit**; Enterprise/Edu on flexible pricing have no fixed rate limits and scale with credits. Plus, Pro and Business now share one allowance between ChatGPT and Codex — Instant text replies don't count toward it, but higher-reasoning replies and image generation do, even if you started on Instant.

The official estimates below are *local messages per five-hour period* for Plus and Standard Business. They are ranges, not fixed counts:

| Model | Plus | Standard Business |
|---|---:|---:|
| GPT-6.3 Astra | 18–150 | 18–150 |
| GPT-6.2 Astra | 6–50 | 6–50 |
| GPT-6.2 Sol | 17–180 | 17–180 |
| GPT-6 Astra | 5–45 | 5–45 |
| GPT-6.1 Sol | 15–160 | 15–160 |
| GPT-6.1 Terra | 35–285 | 35–285 |
| GPT-6 Sol | 15–150 | 15–150 |
| GPT-6 Luna | 350–3,000 | 350–3,000 |

Read that table twice. GPT-6 Luna gives you 20× the messages of GPT-6 Astra on the same plan, and GPT-6.2 Astra costs you roughly three times what GPT-6.2 Sol does. Picking a smaller model is the cheapest fix there is.

## What drains the allowance faster

| Setting | Included usage | Credits / PAYG |
|---|---|---|
| Fast — GPT-6.3 Astra, GPT-6.2 Astra/Sol | 2× | 2× |
| Fast — GPT-6.1 Sol/Terra, GPT-6 Astra/Sol/Luna | 2.5× | 2× |
| Ultrafast — GPT-6.2 Astra/Sol | 6× | 3× (to Feb 28, 2027, then 6×) |
| Ultrafast — GPT-6 Astra, GPT-6.1 Sol | 8× | 6× |

Built-in image generation averages **3–5×** the allowance of a similar turn without an image. Long sessions holding more context burn more per message than small scripts. OpenAI's own advice is unglamorous: trim prompts, drop files you don't need, shrink `AGENTS.md` by nesting it per directory, and disable MCP servers you aren't using — every MCP server injects context into every message.

## Three ways to keep working

1. **Wait for the reset.** Check which row is empty first; on Plus it is usually the five-hour window, which refills five hours after it began.
2. **Credits.** On Plus and Pro, eligible requests automatically fall back to credits you already hold once the included limit is gone, and you can buy more without changing plans.
3. **An API key.** OpenAI explicitly allows running extra local chats on an API key at standard API rates. This is the option that never shares a meter with ChatGPT.

Pointing Codex CLI at a gateway such as Poixe AI takes four lines in `~/.codex/config.toml`:

```toml
model_provider = "codex"
model = "gpt-6.2-sol"
model_reasoning_effort = "high"

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

The `/v1` matters, and `wire_api = "responses"` is what Codex speaks. Export `K_CODEX` in your shell rather than pasting the key into the file.

## API-key mode has limits too

![OpenAI API rate limits documentation cover](../../../assets/images/blog/codex-cli-rate-limit-2.png)

*API-key mode swaps the plan allowance for RPM/TPM limits. Image: developers.openai.com.*

Don't assume a key means infinite throughput. OpenAI's developer docs list three paid tiers plus Free, and the model's tier limit is usually what you meet:

| Tier | Qualification | Monthly usage limit | Astra/Sol/Terra | Luna |
|---|---|---:|---|---|
| Free | Allowed geography | $100 | — | — |
| Build | $5 in credit purchases | $500 | 5,000 RPM / 1M TPM | 5,000 / 2M |
| Launch | $100 in credit purchases | $5,000 | 10,000 RPM / 4M TPM | 10,000 / 10M |
| Grow | $500 in credit purchases | $200,000 | 15,000 RPM / 40M TPM | 30,000 / 180M |

A hard spend limit also returns `429`, so read `error.code` before retrying: `rate_limit_exceeded` means slow down or shorten the request, `slow_down` means your traffic ramped too fast (a 429 even under your RPM/TPM), while `credit_balance_exhausted` and `billing_not_active` won't be fixed by any number of retries. SDKs retry twice by default and honour `retry-after`, `retry-after-ms` and `x-should-retry: false` headers.

## Is the API-key route actually cheaper?

On Poixe AI every model is billed at **0.8× the official list price**, prepaid from $5. Prices per million tokens, checked 2026-12-25:

| Model ID | Official in / out | Poixe in / out |
|---|---|---|
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8 |
| `gpt-6-sol` | $2 / $10 | $1.60 / $8 |
| `gpt-6.1-terra` | $1 / $5 | $0.80 / $4 |
| `gpt-6.2-astra` | $8 / $40 | $6.40 / $32 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32 |
| `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 |

Cached input is cheaper still — `gpt-6.2-sol` caches at $0.08 per million on Poixe, which is where agent loops spend most of their tokens. Run the arithmetic before switching, though: a heavy day of agent work can move 10M+ input tokens, and at $1.60 per million that is $16 a day — well past a $20 Plus plan. The API-key route wins for bursty or spiky workloads, not for constant all-day coding.

## Sources

- OpenAI, Pricing (ChatGPT and Codex plans, included usage, speed multipliers): https://learn.chatgpt.com/docs/pricing
- OpenAI, Developer commands (`/status`, `/usage`): https://learn.chatgpt.com/docs/developer-commands
- OpenAI API, Rate limits (tiers, headers, 429 error codes): https://developers.openai.com/api/docs/guides/rate-limits
- Poixe AI pricing data (`price_v2`, 0.8× level config) and `/v1/models`, checked 2026-12-25: https://poixe.com/pricing · https://docs.poixe.com
