---
title: "Codex CLI free tier: what $0 gets you on ChatGPT Free vs a free API (December 2026)"
pubDatetime: 2026-12-18T14:00:00Z
modDatetime: 2026-12-18T14:00:00Z
description: "Codex is included on ChatGPT Free, but the CLI isn't part of the Free sign-in. The real free-tier limits, two free models on a relay, and the config.toml that works."
tags: [codex-cli, free-tier, openai-responses, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-free-tier-cover.png"
---

![OpenAI's Codex pricing docs showing the Free and Go plans](../../../assets/images/blog/codex-cli-free-tier-cover.png)

*OpenAI's pricing docs list Free ($0) and Go ($8) with one line each: GPT-6 Luna at Standard speed in the desktop app, subject to rollout. Source: learn.chatgpt.com/docs/pricing, captured 2026-12-18.*

"Codex CLI free" splits into two different questions, and most posts answer only one of them. OpenAI now includes **Codex** on every ChatGPT plan, including Free. The **Codex CLI** is not part of the Free sign-in — but the CLI itself is open source and will happily run on a free API key from a relay. Here are the exact limits on both routes, and the `config.toml` that uses the free one.

## What the Codex CLI free tier actually includes

OpenAI's Help Center article [Using Codex with your ChatGPT plan](https://help.openai.com/en/articles/11369540-using-codex-with-your-chatgpt-plan) says it plainly: "Codex is included across ChatGPT plans, including Free and Go." The same page adds that **Codex Cloud is not included with Free or Go**.

The pricing docs spell out what the Free card gets:

| Plan | Price | Codex surfaces | Models |
|---|---|---|---|
| Free | $0 | Desktop app only, "subject to rollout" | GPT-6 Luna at Standard speed |
| Go | $8/month | Desktop app only, "subject to rollout" | GPT-6 Luna at Standard speed |
| Plus | $20/month | Web, CLI, IDE extension, iOS | GPT-6.3 Astra, GPT-6.2 Sol, GPT-6 Luna |
| API key | Pay per token | CLI, SDK, IDE extension | Whatever your key can call |

The feature matrix on the same docs page marks **Codex CLI** as available on Plus, Pro, Business, Enterprise and API key. Free and Go are not in that matrix at all. In other words: a Free ChatGPT account can use Codex inside the desktop app, but signing in with it will not unlock the terminal.

Two more caveats from the docs:

- OpenAI publishes local-message estimates only for Plus and Standard Business (for example GPT-6.3 Astra 18–150 and GPT-6 Luna 350–3,000 per five-hour window). There is **no published number for Free** — you find the ceiling by hitting it.
- The Free plan doesn't include built-in image generation in Codex.

## The free-API route: two models, 1,000 requests a day

If you want the CLI without a $20 subscription, the working option is an OpenAI Responses-compatible endpoint with a free bucket. On Poixe AI's [free models page](https://poixe.com/products/free), the CLI2API section lists a Codex (OpenAI Responses) bucket with the same quotas for Level 0 and paid levels:

- 20 requests per minute
- 1,000 requests per day
- 200,000 tokens per minute
- 10,000,000 tokens per day

The models behind that bucket, read from Poixe's own free-model list on 2026-12-18, are **`gpt-5.4`** and **`gpt-5.4-mini`**. That detail matters: Poixe's Codex CLI doc example uses `model = "gpt-5.2-codex"`, which is not in the CLI2API free list. Change the `model` line to `gpt-5.4-mini` (or `gpt-5.4`) or you'll be billed.

Also skip the `:free` suffix here. Poixe uses `:free` on Chat Completions model names; Codex talks to `/v1/responses`, and the free list is written as plain model IDs.

## The config.toml that works

![Poixe Docs Codex CLI page with the config.toml skeleton](../../../assets/images/blog/codex-cli-free-tier-2.png)

*Poixe's Codex CLI doc gives the config.toml skeleton. Swap `model` to `gpt-5.4-mini` or `gpt-5.4` to hit the CLI2API free bucket. Source: docs.poixe.com/en/use-cases/code/codex, captured 2026-12-18.*

Install (`npm install -g @openai/codex`), create `~/.codex/config.toml`, and set:

```toml
model_provider = "codex"
model = "gpt-5.4-mini"          # or gpt-5.4 — both are in the free bucket
model_reasoning_effort = "high"
disable_response_storage = true

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"             # the key lives in an env var, not this file
```

Then `export K_CODEX="your-token"` and run `codex` from your project directory. The base URL keeps `/v1` for Responses; the key comes from the Poixe console token page. If the CLI reports a missing environment variable, a 401 or a 404, the fixes are in [Codex CLI API key not working](/blog/posts/en/codex-cli-api-key-not-working/) — 404 almost always means the protocol or base URL is off, not a bad key.

## Limits you will actually hit on the free bucket

1,000 requests a day sounds generous until you let an agent read files and call tools; 200k tokens per minute is the real cap for big context turns. Two practical workarounds:

- **Short, scoped tasks.** Ask for one change at a time instead of a full branch review. A turn that reads ten files can burn the token budget in a few requests.
- **Switch to a secondary endpoint for long runs.** Poixe's main domain `api.poixe.com` sits behind Cloudflare with a 120-second forced timeout. Its [Base URL docs](https://docs.poixe.com/en/api-reference/introduction/base-url) list direct endpoints with no 120-second limit (about 600 seconds theoretical): `https://api-eu-central-1-dc8.poixe.com` and `https://api-eu-central-1-dc15.poixe.com`. Drop either in `base_url` if long agent turns keep timing out.

The free bucket covers only those two models. Anything else on the platform — all 185 models in `/v1/models`, 106 of which are free in some form — is billed at official list price with Poixe's standard 20% discount, starting from a $5 top-up. If you do cross that line, the paid rates for the two free-bucket models are:

| Model | Input / 1M | Cached input / 1M | Output / 1M |
|---|---|---|---|
| gpt-5.4 (list → 20% off) | $2.50 → $2.00 | $0.25 → $0.20 | $15.00 → $12.00 |
| gpt-5.4-mini (list → 20% off) | $0.75 → $0.60 | $0.075 → $0.06 | $4.50 → $3.60 |

## So is Codex CLI free?

Yes, with a clear asterisk. **ChatGPT Free gives you Codex in the desktop app with GPT-6 Luna — not the CLI.** To get the terminal agent at $0, point Codex CLI at a free Responses bucket (Poixe's CLI2API Codex bucket: two models, 1,000 requests and 10M tokens per day) or use your own API key on a pay-per-token plan. If you also use Claude Code, the same ideas apply — [Claude Code API key free](/blog/posts/en/claude-code-api-key-free/) walks through its free bucket and the traps in its Docs examples.

## Sources

- OpenAI Help Center, [Using Codex with your ChatGPT plan](https://help.openai.com/en/articles/11369540-using-codex-with-your-chatgpt-plan) (read 2026-12-18)
- ChatGPT Learn, [Pricing](https://learn.chatgpt.com/docs/pricing) and [Codex CLI](https://learn.chatgpt.com/docs/codex/cli) (read 2026-12-18)
- Poixe AI, [Free models](https://poixe.com/products/free) and [Codex CLI docs](https://docs.poixe.com/en/use-cases/code/codex) (read 2026-12-18)
- Poixe AI, [Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url) and `api.poixe.com/v1/models` (185 models, 106 free, checked 2026-12-18)
- Poixe AI pricing endpoint (`backend.poixe.com/api/tool/price_v2`): gpt-5.4 and gpt-5.4-mini list prices, Level 2000 = 20% off (checked 2026-12-18)
