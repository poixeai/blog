---
title: "Warp custom inference endpoint: connect Poixe AI as an OpenAI-compatible endpoint with one API key (2026)"
pubDatetime: 2026-12-19T20:05:00Z
modDatetime: 2026-12-19T20:05:00Z
description: "Warp custom inference endpoint setup for 2026: point the Warp Agent at Poixe AI. Settings → search 'inference endpoint', base URL https://api.poixe.com/v1, one key, 186 models at 80% of list price. BYOK vs custom endpoint, plan limits, CLI caveats."
tags: [warp, custom-inference-endpoint, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/warp-custom-inference-endpoint-cover.png"
---

![Warp homepage: the software factory infrastructure platform](../../../assets/images/blog/warp-custom-inference-endpoint-cover.png)

*Warp's homepage (screenshot, 2026-12-20). Warp ships a terminal app and a Warp Agent CLI that run on the same account and model access.*

Warp started life as a modern terminal and is now an agentic development environment: a terminal with a built-in agent, plus a Warp Agent CLI that runs in any terminal on macOS and Linux. Since May 20, 2026, two things have been true: Bring Your Own API Key (BYOK) is available on the Free plan, and Warp supports **custom inference endpoints** that speak the OpenAI Chat Completions protocol.

That second feature is the one that matters if you run on a relay such as Poixe AI. Warp's BYOK form only takes a key for OpenAI, Anthropic or Google's official endpoints — there is no base-URL field there. A relay key goes in a custom inference endpoint instead.

## What Warp needs from an endpoint

Warp's docs are specific about a custom inference endpoint:

| Field | Value for Poixe AI |
|---|---|
| Endpoint URL | `https://api.poixe.com/v1` (the base URL that exposes `/v1/chat/completions`) |
| API key | Your Poixe key |
| Model identifier(s) | Exact IDs from `https://api.poixe.com/v1/models`, e.g. `claude-sonnet-5-5`, `gpt-6.3-astra` |
| Protocol | `POST /v1/chat/completions` (OpenAI Chat Completions) |
| Reachability | Public HTTPS URL. `localhost`, `127.0.0.1`, private networks and VPN-only gateways are rejected |

Poixe AI serves the Chat Completions format at `https://api.poixe.com/v1`, so it fits without any shim. The Anthropic Messages base is `https://api.poixe.com` (no `/v1`), but Warp's custom endpoint only asks for Chat Completions.

Requests are routed through Warp's servers, not straight from your laptop. That is why a local LiteLLM proxy or Ollama on port 11434 doesn't work as-is — the docs say to expose it at a public HTTPS URL first.

## Setup: four steps

![Warp docs, Custom inference endpoint: How it works, the Caution box, and the four configuration steps](../../../assets/images/blog/warp-custom-inference-endpoint-2.png)

*Warp's official docs for custom inference endpoints (screenshot, 2026-12-20). Last updated December 18, 2026.*

Per Warp's docs, in the Warp app:

1. Open **Settings** and search for `inference endpoint` to jump to the configuration.
2. Add your endpoint URL (`https://api.poixe.com/v1`) and your Poixe API key.
3. Specify the model identifier(s) you want to route through this endpoint.
4. Save. The models appear in the model picker, and picking one routes inference through Poixe instead of consuming Warp's included usage.

Two gotchas to know up front. **Auto models ignore your endpoint** — Warp's Auto routing always uses Warp-provided inference and consumes Warp usage, even with an endpoint configured. Pick the specific endpoint-routed model from the picker. And **custom routers can't target endpoint models** either; routing targets must be Warp-supported models.

## Who can use it, and what it costs

Warp's plan rules matter more than they do in most tutorials:

| Plan | Price | Personal custom endpoint |
|---|---|---|
| Free | $0/month | Yes (local Warp Agent runs) |
| Build | $20/mo ($18 annual) | Yes |
| Max | $200/mo ($180 annual) | Yes |
| Business | from $50/user/mo | Team-managed keys and endpoints |

Personal endpoints are for individuals and organizations with 10 or fewer employees. Bigger companies need Business or Enterprise, where admins configure shared keys in the Admin Panel. Inference is billed by your endpoint provider directly, but platform charges still apply: local endpoint-routed runs on Business and Enterprise incur platform charges, while Free, Build and Max do not.

The **Warp Agent CLI is a different story**. It supports BYOK in `/api-keys` (OpenAI, Anthropic, Google keys, or a SuperGrok subscription) and `warp --set-provider-api-key`, but Warp's pricing FAQ is blunt: "Custom inference endpoints are available only in the Warp app." If you want Poixe inside the terminal CLI rather than the Warp app, you can't point it at a custom endpoint today.

## What 1M tokens cost through Poixe

Poixe AI serves OpenAI Chat Completions, Responses and Anthropic Messages formats. Checked on 2026-12-20: 186 models on `/v1/models`, roughly 106 of them free, list price × 0.8, $5 minimum top-up.

| Model ID | Poixe per 1M tokens (in / out) | 100K in + 10K out |
|---|---|---|
| `claude-haiku-5-5` | $0.08 / $0.40 | $0.012 |
| `deepseek-v4-flash` | $0.24 / $0.96 | $0.034 |
| `gemini-3.8-flash` | $0.60 / $3.00 | $0.090 |
| `claude-sonnet-5-5` | $1.60 / $8.00 | $0.240 |
| `claude-opus-5-5` | $3.20 / $16.00 | $0.480 |
| `gpt-6.3-astra` | $6.40 / $32.00 | $0.960 |

## Limits worth knowing before you switch

- **Cloud runs and factory inference don't use personal endpoints.** Use team-managed endpoints for shared inference in factory runs.
- **Codebase Context still burns Warp inference.** Warp's BYOK page lists Codebase Context as using Warp-provided inference; personal endpoint settings don't change that feature.
- **Zero Data Retention doesn't carry over.** Warp's provider ZDR agreements don't apply to your own endpoint; retention is between you and Poixe (and the upstream model providers).
- **Keep turns scoped.** Poixe enforces a 120-second request timeout, and a terminal agent that runs tests and reads files can accumulate a lot of context per turn.
- **The endpoint is device-local per user.** It isn't synced as a team secret, and it isn't available to Warp's cloud agents.

If your workflow lives in the Warp app on the Free plan, this is one of the cheapest agent setups around: no Warp subscription, no credits, just a Poixe key and a $5 top-up. If you live in the CLI, Warp's BYOK with an official vendor key is still the documented path.

## Sources

- [Warp — Custom inference endpoint](https://docs.warp.dev/agents/inference/custom-inference-endpoint/) (OpenAI Chat Completions requirement, public URL rule, four setup steps, Auto routing, platform charges, ZDR note; last updated 2026-12-18)
- [Warp — Bring Your Own API Key](https://docs.warp.dev/agents/inference/bring-your-own-api-key/) (BYOK providers, key storage, Codebase Context, failover; checked 2026-12-20)
- [Warp — Bring your own inference to Warp](https://www.warp.dev/blog/bring-your-own-inference-to-warp) (Zach Lloyd, May 20, 2026: BYOK on Free, custom inference endpoints, 10-employee limit)
- [Warp — Pricing and pricing FAQ](https://www.warp.dev/pricing) (Free / Build / Max / Business prices; "Custom inference endpoints are available only in the Warp app"; checked 2026-12-20)
- [Warp — Warp Agent CLI quickstart](https://docs.warp.dev/agents/cli/quickstart/) and [Models and usage in the CLI](https://docs.warp.dev/agents/cli/models-and-usage/) (`/api-keys`, `--set-provider-api-key`; checked 2026-12-20)
- [Poixe AI models](https://api.poixe.com/v1/models) and [Poixe pricing](https://poixe.com/pricing) (186 models, ~106 free, ×0.8, $5 minimum; checked 2026-12-20)
- Related on this blog: [Poixe Base URL guide](/blog/posts/en/poixe-base-url-guide/), [goose custom provider setup](/blog/posts/en/goose-custom-provider/), [OpenHands custom model setup](/blog/posts/en/openhands-custom-model/)
