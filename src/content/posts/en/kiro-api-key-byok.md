---
title: "Kiro API key and BYOK: what KIRO_API_KEY really does, and why there is still no custom base URL (December 2026)"
pubDatetime: 2026-12-22T04:10:00Z
modDatetime: 2026-12-22T04:10:00Z
description: "Kiro's API key (ksk_…) is a Kiro-issued token for CI and headless CLI only — the IDE, CLI and Web have no BYOK and no custom base URL. What the key unlocks, how the $0.04 credit works against the $20–$200 plans, and which coding agents take a third-party relay instead."
tags: [kiro, byok, api-key, aws, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/kiro-api-key-byok-cover.png"
---

![Kiro pricing page, December 22, 2026: Free 50 credits, Pro $20 for 1,000 credits, Pro+ $40, Pro Max $100, Power $200](../../../assets/images/blog/kiro-api-key-byok-cover.png)

*Screenshot of kiro.dev/pricing captured 22 December 2026.*

Search "Kiro API key" and the second result is usually a guide to plugging your own OpenAI, Anthropic or Gemini key into Kiro. That is the wrong mental model: Kiro does ship an API key, but it is a **Kiro-issued credential** for running Kiro's own CLI in CI — not a door into someone else's model endpoint.

Here is what the key actually does, whether BYOK exists (it does not, as of 22 December 2026), and what the credit pricing works out to.

## What `KIRO_API_KEY` actually is

Kiro's [authentication docs](https://kiro.dev/docs/getting-started/authentication/) (updated 16 December 2026) are explicit. The key is created at `app.kiro.dev` under **API Keys**, starts with `ksk_`, and is scoped to **Kiro CLI non-interactive mode**:

```bash
export KIRO_API_KEY=ksk_xxxxxxxx
kiro-cli chat --no-interactive "your prompt here"
```

Three constraints people miss:

| What people assume | What Kiro documents |
|---|---|
| A key that replaces sign-in everywhere | CLI only; all other surfaces sign in through a browser |
| Can point at any model provider | Only Kiro's built-in model catalog |
| Billed per token by a provider | Deducted from your Kiro subscription credits |
| Available on Free | Pro, Pro+, Pro Max and Power only (admin must enable it on managed subscriptions) |

Precedence matters too: an active browser session beats the environment variable, so `kiro-cli whoami` is the honest check for which credential is live. Kiro Free (50 credits) cannot generate a key at all — a detail that trips up anyone trying to test CI on the free tier.

![Kiro authentication docs: API key authentication (CLI), the Generate an API key steps, and the KIRO_API_KEY / kiro-cli chat --no-interactive commands](../../../assets/images/blog/kiro-api-key-byok-2.png)

*Screenshot of kiro.dev/docs/getting-started/authentication, 22 December 2026.*

## Does Kiro support BYOK or a custom base URL? No

Across Kiro IDE, Kiro CLI, Kiro Web, Mobile, and Kiro Crew there is **no field for an API key, no base URL setting, and no provider picker**. The docs index carries no page for custom inference endpoints; `OPENAI_BASE_URL` and friends are simply not read. The model table is a fixed catalog where every entry has a credit multiplier instead of a price — that structure only makes sense if Kiro owns the endpoint.

Third-party client guides say the same thing. A roundup published 28 November 2026 calls custom API keys "not supported" on every Kiro surface and explains the `KIRO_API_KEY` confusion; gateway docs from other relays reach the same conclusion and redirect users to clients that do accept a base URL.

There is one workaround circulating: the community project `kiro-provider`, a local gateway that signs in to AWS Kiro accounts and re-serves them as OpenAI Responses and Anthropic Messages endpoints. It works in the sense that Codex CLI or Claude Code can point at `http://127.0.0.1:8787/v1` — but it is unofficial, it puts your AWS Builder ID or social login session behind a local HTTP server, it breaks when Kiro changes its API, and it is the kind of account pooling that subscription terms tend to frown on. It is not BYOK either; it just wraps Kiro's quota.

## The credit math: what $0.04 a credit buys

Kiro plans, from the pricing page on 22 December 2026:

| Plan | Price | Credits / month | Add-on |
|---|---|---|---|
| Free | $0 | 50 | — |
| Pro | $20 | 1,000 | $0.04 / credit |
| Pro+ | $40 | 2,000 | $0.04 / credit |
| Pro Max | $100 | 5,000 | $0.04 / credit |
| Power | $200 | 10,000 | $0.04 / credit |
| Teams | $20 / seat | 500 / seat (pooled) | $0.04 / credit |

A credit is **not a token**. Kiro defines it as a unit of work, metered to 0.01, where a simple prompt can cost less than one credit and a spec task usually costs more. Models consume credits at multipliers relative to Auto (1.0x): Claude Opus 5.5 is 2.0x, Sonnet 5.5 and Sonnet 4.6 are 1.3x, Haiku 5.5 is 0.06x up to 100K tokens, Qwen3 Coder Next is 0.05x, DeepSeek 3.2 and MiniMax M2.5 are 0.25x, Kimi K3 is 2.4x, Grok 4.7 is 2.7x, and GPT-5.6 Sol is 4.4x. Several models double above a context threshold (272K tokens for GPT-5.6, 100K for Haiku 5.5).

That is why nobody can print a "$ per million tokens" number for Kiro: 1,000 credits on Pro is roughly $20 of capacity, but you only learn how many credits a task eats after you run it. Add-on credits are $0.04 each and expire 12 months after purchase; unused plan credits reset monthly.

Worth noting: Kiro's model table (last updated 18 December 2026) still tops out at Opus 5.5 and Sonnet 5.5 — the Opus 5.6 and Sonnet 5.6 models Anthropic shipped on 21 December had not appeared in it on 22 December.

## If what you wanted was per-token pricing, use an agent with a base URL

The same models are sold per token elsewhere. On [Poixe AI](https://poixe.com/pricing) the list prices carry an 8.0 discount, snapshot 22 December 2026 (per 1M tokens):

| Model | List input / output | After 8.0 |
|---|---|---|
| claude-opus-5-5 | $4 / $20 | $3.20 / $16.00 |
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8.00 |
| claude-haiku-4-5 | $1 / $5 | $0.80 / $4.00 |
| gpt-5.6-sol | $5 / $30 | $4.00 / $24.00 |
| grok-4.7 | $2 / $6 | $1.60 / $4.80 |
| kimi-k3 | $2.94 / $14.71 | $2.35 / $11.77 |

Those IDs sit in the same 186-model `/v1/models` list checked on 22 December 2026. You spend them from a prepaid balance (from $5) with one key and no seat minimum.

If you need a custom endpoint, the practical route is to move the agent rather than fight the IDE: **Claude Code** reads `ANTHROPIC_BASE_URL` plus a key, **Codex CLI** takes a custom provider in `config.toml`, and **Cline, Roo Code, OpenCode and Continue** all expose a base-URL field. Our [Claude Code relay guide](https://poixeai.github.io/blog/posts/en/claude-code-china-relay-guide/) covers the six checks that actually distinguish relays.

Kiro is a good agent harness — specs, steering, hooks and a unified CLI are real features. But buy it as a subscription with its own credits, not as a way to bring a cheaper key.

## Sources

- [Kiro authentication docs](https://kiro.dev/docs/getting-started/authentication/) — API key creation, `KIRO_API_KEY`, precedence, plan requirement (last updated 16 Dec 2026)
- [Kiro models and credit multipliers](https://kiro.dev/docs/models/) (18 Dec 2026) and [available models](https://kiro.dev/docs/models/available-models/)
- [Kiro pricing](https://kiro.dev/pricing/) — plans, credits, add-on $0.04, teams pooling, checked 22 Dec 2026
- [SU8 Codes: Kiro available models and custom API key (BYOK)](https://www.su8.codes/blog/kiro-available-models-custom-api-key) — 28 Nov 2026, no BYOK on any surface
- [sunerpy/kiro-provider](https://github.com/sunerpy/kiro-provider) — unofficial local gateway, readable for how it works
- [Poixe AI pricing](https://poixe.com/pricing) and `backend.poixe.com/api/tool/price_v2` snapshot, 22 Dec 2026
