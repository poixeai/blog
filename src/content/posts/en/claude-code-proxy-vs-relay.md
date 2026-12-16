---
title: "Claude Code proxy vs API relay: which one to point ANTHROPIC_BASE_URL at (2026)"
pubDatetime: 2026-12-16T21:05:00Z
modDatetime: 2026-12-16T21:05:00Z
description: "Claude Code only speaks Anthropic Messages, and ANTHROPIC_BASE_URL is the one knob that sends it elsewhere. Three paths: a native relay, a local proxy that translates to other models (Claude Code Router), or a provider's own Anthropic-compatible endpoint (Ollama) — plus the setting that keeps billing your subscription."
tags: [claude-code, api-gateway, coding-agents, setup]
draft: false
ogImage: "../../../assets/images/blog/claude-code-proxy-vs-relay-cover.png"
---

![musistudio/claude-code-router GitHub repository page, 38.6k stars](../../../assets/images/blog/claude-code-proxy-vs-relay-cover.png)

*Screenshot: the Claude Code Router repository (38.6k stars, MIT licence, captured 2026-12-17). It runs a local gateway on 127.0.0.1:3456 that speaks Anthropic Messages to Claude Code and forwards to whatever provider you configure.*

"Claude Code proxy" is used for two products that do different jobs. One is a **relay**: a hosted endpoint that speaks the Anthropic Messages API natively, so Claude Code can be billed per token instead of through a subscription. The other is a **local translator**: a proxy on your machine that receives Anthropic Messages and converts them into OpenAI Chat Completions (or Gemini, or Ollama) so Claude Code can run non-Claude models.

Both plug into the same place. Claude Code decides where its model requests go with `ANTHROPIC_BASE_URL`; anything answering at that address in Anthropic Messages format is treated as the Claude API, and requests go to `POST /v1/messages` — the base URL is the bare host, no `/v1` appended. Which of the two you need depends on whether you are changing **who bills you** or changing **which model answers**.

## Path 1 — a native Anthropic-compatible relay

If you want Claude models, this is the shortest path. Three environment variables and nothing to install besides Claude Code itself:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-5
claude
```

Poixe AI's protocol docs say the system does not translate one protocol into another, so an Anthropic Messages request reaches the model as an Anthropic Messages request — `cache_control`, thinking blocks and tool definitions stay intact. Its prompt-caching doc describes affinity routing that pins a user and model to one upstream channel for 5 minutes or 100 requests, which is what makes the cache actually hit and cut a long context from full price to roughly a tenth.

Money side: all listed models bill at 8.0 折 (20% below the vendor's USD list price) from a prepaid balance with a $5 minimum top-up. The catalog returned 186 models on 2026-12-17, about 106 of them free within daily quotas — useful for smoke tests before you switch `ANTHROPIC_MODEL` to a paid one.

## Path 2 — a local proxy that translates to other models

![Ollama documentation, Claude Code integration page](../../../assets/images/blog/claude-code-proxy-vs-relay-2.png)

*Screenshot: Ollama's Claude Code integration page — "Ollama connects Claude Code to local and cloud models through its Anthropic-compatible API" (captured 2026-12-17).*

If the goal is Claude Code's interface on GPT, Gemini, DeepSeek or a local model, something has to convert messages, tool calls, tool results, streaming events and thinking blocks in both directions. **Claude Code Router** does that: it installs with `npm install -g @musistudio/claude-code-router@latest` (Node.js 22+), starts a browser management UI with `ccr ui` on `http://127.0.0.1:3458`, and exposes the model gateway Claude Code talks to on `http://127.0.0.1:3456`. There is also a desktop build. Its README describes routing rules, credential pools, key rotation, ordered fallback models and request logs, and lists OpenAI Chat/Responses, Anthropic Messages, Gemini, OpenRouter, DeepSeek and custom compatible providers among its backends. In the app you add a provider, start the server, then open Agent Config, pick Claude Code, select a model and apply the profile; the Logs view shows the resolved provider and token usage.

The cost of this path is the conversion itself. Anthropic-only fields — prompt-cache markers, server-side tools such as web search, thinking signatures — have no exact counterpart in an OpenAI-format request, so each adapter decides what to drop, emulate or reject. In practice a translator tends to lose the prompt-caching discounts the native path keeps. Anthropic publishes a compatibility guide listing exactly what a gateway has to forward, which is the checklist to hold a translator to.

## Path 3 — a provider's own Anthropic-compatible endpoint

Some providers now expose an Anthropic-format front themselves. Ollama is the easiest example: `ollama launch claude` wires Claude Code to a local model in one command. Manually it is `export ANTHROPIC_BASE_URL=http://localhost:11434` followed by `claude --model qwen3.5`; for Ollama's cloud models the base is `https://ollama.com` with `ANTHROPIC_AUTH_TOKEN="$OLLAMA_API_KEY"` and `ANTHROPIC_API_KEY=""`. No router process — but no fallback or routing rules either, and the model still has to be one that provider serves.

## The setting that keeps charging your subscription

Anthropic's docs point at the most common mistake: **setting `ANTHROPIC_BASE_URL` alone does not replace the subscription.** Without a gateway credential variable (or a company sign-in), the saved claude.ai login remains the active credential, so its usage limits and billing still apply. Once `ANTHROPIC_AUTH_TOKEN` or a gateway key is active, requests carry that credential instead and subscription limits no longer apply.

Second trap: Claude Code settings can override shell variables. If `~/.claude/settings.json` has an `env` block with an old base URL or key, your exported variables lose. Run `/status` after changing anything — it shows the endpoint and credential actually in use. For teams, `allowedProviders: ["customEndpoint"]` in managed settings pins the base URL so a session cannot point anywhere else (Claude Code v2.1.285+).

## Which path to pick

| Your goal | Use | Watch out for |
|---|---|---|
| Claude models, lower price, nothing to run | Native relay (`https://api.poixe.com`, no `/v1`) | 120-second cap on the main endpoint |
| GPT / Gemini / DeepSeek models inside Claude Code | Local translator (Claude Code Router) | Converted requests may lose cache and thinking fields |
| One local model, minimum setup | Ollama (`ollama launch claude`) | No routing or failover |

## Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| Still hits the claude.ai limit | Only `ANTHROPIC_BASE_URL` set, no credential variable | Export `ANTHROPIC_AUTH_TOKEN`; confirm with `/status` |
| 401 or "invalid key" | Settings `env` block overrides the shell | Check `~/.claude/settings.json`; `echo $ANTHROPIC_AUTH_TOKEN` |
| 404 model not found | Model ID not on the gateway | Compare with `GET https://api.poixe.com/v1/models` (186 models, 2026-12-17) |
| Request dies at 120 s, HTML comes back | Main endpoint's Cloudflare cap | Switch to the direct or backup base URL from the base URL docs |
| Connection refused on 3456 | Router's gateway not started | Start the router, or unset `ANTHROPIC_BASE_URL` before running `claude` |

One last detail: if you only want to change the billing path, don't add a translator "to be safe". Every extra hop is another place for cache markers and thinking blocks to disappear, and the relay already accepts Anthropic Messages natively.

## Sources

- Anthropic — Claude Code docs, Gateways overview: https://code.claude.com/docs/en/gateways
- Anthropic — Claude Code docs, Other LLM gateways: https://code.claude.com/docs/en/llm-gateway
- Anthropic — Claude Code docs, Gateway compatibility guide: https://code.claude.com/docs/en/llm-gateway-protocol
- Claude Code Router repository: https://github.com/musistudio/claude-code-router
- Ollama — Claude Code integration: https://docs.ollama.com/integrations/claude-code
- Poixe AI — text protocol compatibility: https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe AI — prompt caching (affinity routing): https://docs.poixe.com/cn/api-reference/introduction/prompt-caching
- Poixe AI — base URL: https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI — pricing: https://poixe.com/pricing
- Poixe AI model list: https://api.poixe.com/v1/models (186 models, checked 2026-12-17)
