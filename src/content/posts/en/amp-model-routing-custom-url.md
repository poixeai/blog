---
title: "Amp model routing: add Poixe AI as a Custom URL provider (2026)"
pubDatetime: 2026-12-20T01:15:00Z
modDatetime: 2026-12-20T01:15:00Z
description: "Amp model routing lets you bring your own key on every tier, including the free Hobby plan. Add Poixe AI as a Custom URL connection: four API formats, model mapping arrows, Check Access, and what still bills Amp credits. Poixe: https://api.poixe.com/v1, 186 models, 20% off list (checked 2026-12-20)."
tags: [amp, ampcode, model-routing, openai-compatible, api-key, tutorial]
draft: false
ogImage: "../../../assets/images/blog/amp-model-routing-custom-url-cover.png"
---

![Amp homepage: The Agent for Companies of the Future](../../../assets/images/blog/amp-model-routing-custom-url-cover.png)

*Amp's homepage. Amp is an independent agent research lab's coding agent, with CLI, apps and cloud orbs. Source: ampcode.com, captured 2026-12-20.*

Amp is a coding agent that started at Sourcegraph and is now an independent company — its About page calls itself an independent agent research lab. You get a CLI, desktop and mobile apps, plus "orbs": cloud machines that run your repo. The part that matters for cost is **Model Routing**: on every tier except Enterprise, tokens served by your own API key carry no Amp fee and no Amp limit.

This guide wires Poixe AI into Amp as a **Custom URL** connection: the base URL, the exact model mapping lines, and the things that stay on Amp credits even after you add a key.

Poixe speaks OpenAI Chat Completions and Responses at `https://api.poixe.com/v1` and Anthropic Messages at `https://api.poixe.com`; `/v1/models` listed 186 model IDs on December 20, 2026, at 20% off official list price with a $5 minimum top-up.

## Where Model Routing lives

Open **Settings → Model Routing** on ampcode.com (personal connections), or **Workspace Model Routing** if you are a workspace admin. Each **connection** is one credential plus its settings. There are four kinds: single-provider API keys (Anthropic, OpenAI, Google AI Studio, xAI, Meta AI), subscriptions (ChatGPT, Claude, SuperGrok), cloud platforms (Bedrock, Vertex, Foundry), and **AI model routers and gateways** — OpenRouter, Vercel AI Gateway, Cloudflare AI Gateway, ngrok, Ollama Cloud, OpenCode Go, and any OpenAI- or Anthropic-compatible endpoint through **Custom URL**.

Custom URL connections are available on every tier, including free Hobby. You still need an Amp account to store connections and run the CLI (`amp login`, or an `AMP_API_KEY`), but Hobby costs nothing and Amp lists bring-your-own-keys on it.

## Add Poixe as a Custom URL connection

1. In **Model Routing**, choose **Add** → **Custom URL**.
2. Pick the API format: **`chat-completions`** (the default) for `https://api.poixe.com/v1`.
3. Paste the base URL. The form shows the exact request URL as you type — it should read `https://api.poixe.com/v1/chat/completions`. Amp warns if the base URL already contains the API path.
4. Paste your Poixe key. For the OpenAI and Anthropic formats Amp sends it as `Authorization: Bearer <key>`.
5. Add **model mappings** (next section). Leaving the mapping empty means the connection type's default, which is not what you want for an aggregator.
6. Click **Check Access**. It lists the provider's models when the mapping is broad; when the mapping names exact models, it sends a one-token request to one of them and reports which model the provider actually answered with.

Want the model list first? **Refresh Models List** calls the endpoint's model-list path (`<base URL>/models`, or `/v1/models` for the Anthropic format). On Poixe that returns 186 IDs. Models Amp does not recognize keep the endpoint's ID under `custom/` in the selector.

## The four formats, and which Poixe URL to use

| Format | Amp sends requests to | Poixe base URL |
|---|---|---|
| `chat-completions` (default) | `<base URL>/chat/completions` | `https://api.poixe.com/v1` |
| `responses` | `<base URL>/responses` | `https://api.poixe.com/v1` |
| `anthropic-messages` | `<base URL>/v1/messages` (a URL ending in `/v1` is not doubled) | `https://api.poixe.com` or `https://api.poixe.com/v1` |
| `google-genai` | `<base URL>/models/<model>:streamGenerateContent?alt=sse` | not applicable — use a Google AI Studio or Vertex connection |

![Amp docs: Custom URL Connections section listing the four API formats](../../../assets/images/blog/amp-model-routing-custom-url-2.png)

*Amp's Custom URL Connections doc: four formats, one base URL, Amp appends the path. Source: ampcode.com/docs/customize/model-routing, captured 2026-12-20.*

Most people should pick `chat-completions`. It is the default, it covers every Poixe model, and tool calling works. Pick `anthropic-messages` if you want Claude's native API shape for a Claude-only mapping.

## Model mapping: Amp's IDs vs Poixe's IDs

A mapping is one pattern per line, written in Amp's canonical `provider/model` IDs. `#` comments and blank lines are ignored, `*` is allowed only at the start or end (`openai/*`, `*/*`), a leading `-` excludes, and **the last matching line wins**. An exact include line can end with `-> providerModelID` to change the ID sent to the provider.

Poixe IDs are hyphenated and unprefixed. Amp's Claude IDs already match theirs, so the arrow is only needed where the provider prefix would leak through:

```text
anthropic/claude-sonnet-5-5 -> claude-sonnet-5-5
anthropic/claude-opus-5-5 -> claude-opus-5-5
anthropic/claude-haiku-5-5 -> claude-haiku-5-5
openai/gpt-6.3-astra -> gpt-6.3-astra
openai/gpt-6.1-terra -> gpt-6.1-terra
google/gemini-3.8-flash -> gemini-3.8-flash
google/gemini-4-neon -> gemini-4-neon
moonshotai/kimi-k3 -> kimi-k3
```

Leave out anything you do not want billed to Poixe: a model that matches no line is not served by that connection. Then open **Settings → Model Selector → Top Models** and pin the models you actually want; pick a new model per thread, or pass `--model` in the CLI:

```bash
amp -x "Review this repository" --model openai/gpt-6.3-astra --effort high
```

## Precedence, and what still uses Amp credits

Amp tries personal connections top to bottom, then workspace connections, then Amp itself. The first active connection whose mapping includes the model wins. Drag to reorder, or set `amp config model-providers set-priority <connection-id> 0`. Workspace admins can turn on **Block Amp-Billed Inference** so a request with no matching connection fails instead of silently falling back to Amp credits.

BYOK covers the agent's model requests. It does **not** cover everything in a thread: web search, reading web pages, image generation, dictation, Puck voice calls, orb, box and Mac satellite runtime stay on Amp credits. Painter (image generation) can use a Google AI Studio or Vertex connection for Nano Banana 3, but OpenRouter and the Google AI Ultra plan are skipped for that. Your Poixe key pays for tokens, not for Amp's tools.

## What a Poixe key costs through Amp

Poixe's published rates are official list × 0.8 (pricing endpoint, December 20, 2026):

| Model ID | Input / 1M | Output / 1M | 100K in + 10K out |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| gpt-6.1-terra | $0.80 | $4.00 | $0.120 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

Amp's own tiers, for comparison: Hobby free, Megawatt $20/month with $20 of Amp credits, Megawatt 50 $50, Megawatt 100 $100, Gigawatt $200 with $200 of credits, Teams at no extra charge, Enterprise custom. On Hobby, Individual and Teams, Amp adds no fee or limit to usage on your own key — your provider's charges apply instead.

Every request also carries an `x-amp-thread-id` header, and you can add static headers in the connection settings (mark credential values **Secret**). If your own gateway groups logs by thread, that header is already there.

## Sources

- [Amp docs — Model Routing](https://ampcode.com/docs/customize/model-routing): connection types, precedence, Block Amp-Billed Inference, model mappings, Models Amp Does Not Know, Custom URL Connections, `x-amp-thread-id` (last modified 2026-12-16, checked 2026-12-20)
- [Amp docs — Model Selector](https://ampcode.com/docs/model-selector): Top Models, effort, `--model` and `--effort` in execute mode (checked 2026-12-20)
- [Amp docs — CLI Getting Started](https://ampcode.com/docs/cli): install commands, `amp login`, accounts (checked 2026-12-20)
- [Amp pricing](https://ampcode.com/pricing) and [docs — Pricing](https://ampcode.com/docs/markdown/pricing): tiers, included credits, no Amp fee on own keys outside Enterprise (checked 2026-12-20)
- [Poixe AI models](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing): 186 model IDs, ×0.8, $5 minimum (checked 2026-12-20); [free models](https://poixe.com/products/free) (~106 models)
- Related on this blog: [Poixe base URLs explained](/blog/posts/en/poixe-base-url-guide/), [OpenRouter alternatives 2026](/blog/posts/en/openrouter-alternatives-2026/), [Claude Code + Poixe setup](/blog/posts/en/using-one-api-key-for-claude-code-and-codex-cli/)
