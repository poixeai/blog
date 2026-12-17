---
title: "Responses API vs Chat Completions: which endpoint to call in 2026 (and how it works on a relay)"
pubDatetime: 2026-12-17T01:06:00Z
modDatetime: 2026-12-17T01:06:00Z
description: "One API key, two OpenAI endpoints: /v1/chat/completions and /v1/responses. What OpenAI recommends for new projects, the migration checklist, and how a relay handles both protocols without translating between them."
tags: [api-tips, openai, codex-cli, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/responses-vs-chat-protocols.png"
---

![Poixe docs, text protocol compatibility page](../../../assets/images/blog/responses-vs-chat-protocols.png)

*Poixe docs, 文本接口协议兼容性 (captured 2026-12-17): four text protocols on one base URL, and no translation between them.*

If you are wiring up an OpenAI-compatible API in 2026, you hit the same fork every time: `POST /v1/chat/completions` or `POST /v1/responses`? Both still exist, both work with the same key, and they return different shapes. Here is the practical difference, what OpenAI itself recommends, and the part people miss — how the choice behaves behind a relay.

## The short answer

- **New projects, reasoning models, tools and multi-turn agents** → Responses (`/v1/responses`).
- **Existing code, plain chat/classification, or widest vendor coverage** → Chat Completions (`/v1/chat/completions`) is still the safe default.
- **Claude Code** → neither: it speaks Anthropic Messages (`/v1/messages`).

## What OpenAI says now

The official migration guide is blunt: "While Chat Completions remains supported, Responses is recommended for all new projects."

![OpenAI Developers, Migrate to the Responses API](../../../assets/images/blog/responses-vs-chat-openai-migrate.png)

*OpenAI Developers, "Migrate to the Responses API" (captured 2026-12-17).*

The guide lists the concrete upsides over Chat Completions:

| Claim | Detail from the guide |
|---|---|
| Better performance | 3% SWE-bench improvement on reasoning models with the same prompt and setup |
| Agentic loop by default | Built-in tools (web search, file search, computer use, code interpreter, remote MCP) inside one request |
| Lower cost | 40%–80% better cache utilization in OpenAI's internal tests |
| Stateful context | `store: true` plus `previous_response_id` keeps reasoning and tool context between turns |
| Encrypted reasoning | Advanced reasoning without storing state |
| Flexible input | A string or a list of items; `developer` messages and top-level `instructions` |

## Side by side

| | Chat Completions | Responses |
|---|---|---|
| Endpoint | `POST /v1/chat/completions` | `POST /v1/responses` |
| Input | `messages[]` with roles | `input` string or items[]; `instructions` separately |
| Output | `choices[0].message.content` | `output[]` items; SDK gives `output_text` |
| History | You resend the whole message list | Client-side, or `previous_response_id` with `store: true` |
| Multiple generations | `n` parameter | Not supported, one generation per call |
| Audio | Input and output | Input only |
| Built-in tools | No | Yes (web/file search, computer use, code interpreter, MCP) |

The mental model helper from the docs: Chat Completions is an array of *messages*, Responses is an array of *items*, where a `function_call` or `function_call_output` sits next to a `message` as a peer, not glued into one object.

## Same prompt, two requests

```bash
# Chat Completions
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-5.2","messages":[{"role":"user","content":"Hello!"}]}'

# Responses
curl https://api.poixe.com/v1/responses \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-5.2","input":"Hello!"}'
```

The Responses reply carries `output[]`, a `status` field, and usage split into `input_tokens_details.cached_tokens` and `output_tokens_details.reasoning_tokens` — useful when you want to see how much of a bill was reasoning.

## How a relay handles both

This is where a gateway's documentation matters more than the SDK examples. Poixe runs **four text protocols on one base URL**: OpenAI Chat Completions, OpenAI Responses, Anthropic Messages and Google Gemini Content. Its docs state plainly that **no protocol translation happens**: a Chat Completions request is sent to the vendor's own Chat Completions implementation, not converted into another protocol after the fact.

That produces two rules:

1. **Protocol availability depends on the vendor and model.** The docs say Responses is only usable when the vendor behind the model supports it. If it does not, the request fails — fall back to Chat Completions, which the same docs call the most compatible and recommended default.
2. **Pinning a provider narrows your options.** A prefixed model ID such as `openai/gpt-5.2` forces one vendor; if that vendor is down or lacks the protocol, the call fails instead of routing around it.

## Migration checklist

| Chat Completions | Responses |
|---|---|
| `messages: [{role: "system", ...}]` | `instructions` (or a `developer` message) |
| `messages` | `input` |
| `max_tokens` | `max_output_tokens` |
| `response_format: {type: "json_schema"}` | `text.format: {type: "json_schema"}` |
| `choices[0].message.content` | `output_text` (SDK) or walking `output[]` |
| `n: 2` | Removed |
| `choices[].delta.content` stream chunks | Typed events: `response.created`, `response.output_item.done`, `response.completed` |

Keep the old endpoint in a branch while you test: point your client at `/v1/responses`, run one reasoning-heavy task, compare the usage object and the logged cost, then delete the branch.

## When Chat Completions is still the right call

- You already have working code and no agent loop. Switching buys you nothing today.
- You call many non-OpenAI models from one app. Chat Completions has the broadest support across vendors; the relay docs recommend it for ordinary generation.
- You depend on audio output or the `n` parameter — both are Chat Completions-only.
- You use Codex CLI. It sends Responses requests, so the model you pick has to support that protocol.

## Cost and logging

Protocol choice does not change the price list: billing is per token by model, at the platform's discount on official list (Poixe lists 186 models at 20% off official price, with about 106 of them also callable free with a `:free` suffix, $5 minimum top-up). What does change is how much you can see: Responses returns reasoning tokens separately, which is exactly what you want when auditing a bill. If a request is cut off by the CDN's 120-second timeout, fetch the stored result through the Recoveries API instead of resending it.

One tip that saved real money on long agent runs: check the cached-token field after your first prompt. If `cached_tokens` is zero on a repeated 50k-token context, your prompt caching is not hitting — fix that before you optimize anything else.

## Sources

- OpenAI Developers — Migrate to the Responses API: https://developers.openai.com/api/docs/guides/migrate-to-responses
- Poixe docs — Text protocol compatibility (four protocols, no translation): https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe docs — OpenAI Responses protocol: https://docs.poixe.com/en/api-reference/text-api/openai-responses/overview
- Poixe docs — OpenAI Chat Completions protocol: https://docs.poixe.com/en/api-reference/text-api/openai-completions/overview
- Poixe docs — Model naming and provider routing: https://docs.poixe.com/en/api-reference/introduction/model-naming
- Poixe docs — Base URL (main, direct and backup endpoints): https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI pricing page: https://poixe.com/pricing
- Poixe AI free models: https://poixe.com/products/free
- Model list: https://api.poixe.com/v1/models (186 models, checked 2026-12-17)
