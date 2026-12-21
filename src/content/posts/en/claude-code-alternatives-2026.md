---
title: "Claude Code alternatives in 2026: 8 open-source coding agents that run on one API key"
pubDatetime: 2026-12-21T23:20:00Z
modDatetime: 2026-12-21T23:20:00Z
description: "Want a Claude Code alternative without another $20–$200 subscription? Codex CLI, OpenCode, Cline, Zoo Code, Aider, Continue, Qwen Code and Goose are all open source and all accept an OpenAI-compatible or Anthropic-compatible base URL. Licences, GitHub stars (queried 2026-12-22), the config file per tool, and one Poixe AI key at 8.0 折."
tags: [claude-code, coding-agents, open-source, api-gateway, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-code-alternatives-2026-cover.png"
---

![The openai/codex GitHub repository: 139.5k stars, Apache-2.0 license, latest release 0.179.0](../../../assets/images/blog/claude-code-alternatives-2026-cover.png)

*The `openai/codex` repository, captured 2026-12-22: 139.5k stars, Apache-2.0, 0.179.0 released four days earlier.*

The **Claude Code alternative** question usually gets answered with another subscription. That is the expensive way to read it. Claude Code itself costs $20/month for Pro, $100 for Max or $200 for Ultra (claude.com/pricing, 2026-12-22) — or it runs on an API key with no plan at all. What most "alternatives" lists forget is that the clients are free. Eight of them are open source, actively maintained, and accept either an OpenAI-compatible or an Anthropic-compatible base URL, which means one relay key can drive all of them.

Here is the current field, the licence and star count for each (GitHub API, queried 2026-12-22), and the file you edit to point it at a relay.

## The eight clients at a glance

| Client | Licence | Stars (2026-12-22) | Speaks | Where you configure it |
|---|---|---|---|---|
| Codex CLI (`openai/codex`) | Apache-2.0 | 139,513 | Responses | `~/.codex/config.toml` |
| OpenCode | MIT | 235,073 | OpenAI-compatible chat | `opencode.json` |
| Cline | Apache-2.0 | 72,280 | OpenAI-compatible chat | Settings → API Provider → OpenAI Compatible |
| Zoo Code (Roo Code's successor) | Apache-2.0 | — (Roo repo archived) | OpenAI-compatible chat | Settings → API Provider → OpenAI Compatible |
| Aider | Apache-2.0 | 50,562 | OpenAI-compatible chat | `.aider.conf.yml` or env |
| Continue | Apache-2.0 | 36,710 | OpenAI-compatible chat | `~/.continue/config.yaml` |
| Qwen Code | Apache-2.0 | 31,513 | OpenAI, Anthropic, Gemini | `~/.qwen/settings.json` |
| Goose | Apache-2.0 | 57,999 | OpenAI-compatible | `OPENAI_HOST` env or `goose configure` |

## What moved in December 2026

Three changes matter before you pick one. **Cline** was acquired by Replit on December 16; the client stays Apache 2.0, but new sign-ups are closed and Cline's own credits and ClinePass stop on **January 15, 2027** — a bring-your-own-key setup is now the only long-term route. **Roo Code** shut down on May 15, 2026 and its repository is read-only (24,221 stars at the freeze); the community fork **Zoo Code** carries the same settings panel forward and shipped v3.102.0 on December 12. And on the vendor side, Cursor was renamed **Grok Build** on November 30, so older Cursor instructions no longer match the menu.

## The setup is three fields, whichever tool you pick

Every client above boils down to a base URL, a key and a model ID. For Poixe AI the OpenAI-compatible root is `https://api.poixe.com/v1` and the Anthropic Messages root is `https://api.poixe.com` — note the missing `/v1`, that only applies to the Anthropic protocol.

- **Codex CLI**: `base_url = "https://api.poixe.com/v1"`, `wire_api = "responses"`, `env_key = "K_CODEX"` in `~/.codex/config.toml`.
- **OpenCode**: a `providers.poixe` block with `"package": "@opencode/ai/providers/openai-compatible"` and `settings.baseURL` set to the `/v1` root, key exported as `POIXE_API_KEY`.
- **Cline / Zoo Code**: API Provider → **OpenAI Compatible**, then Base URL `https://api.poixe.com/v1`, your key, and the exact model ID.
- **Aider**: `OPENAI_API_BASE=https://api.poixe.com/v1`, `OPENAI_API_KEY=...`, and prefix the model with `openai/` (`aider --model openai/claude-sonnet-5-5`) so LiteLLM routes to Chat Completions.
- **Continue**: a model entry in `~/.continue/config.yaml` with `provider: openai`, `apiBase: https://api.poixe.com/v1` and `capabilities: [tool_use]` — without `tool_use` the Agent mode quietly refuses tools.
- **Qwen Code**: `modelProviders` in `~/.qwen/settings.json`, with `baseUrl` for OpenAI-protocol models and `https://api.poixe.com` for Anthropic-protocol ones.
- **Goose**: `OPENAI_HOST="https://api.poixe.com"` as a bare host, leaving `OPENAI_BASE_PATH` at its `v1/chat/completions` default.

![Aider's "OpenAI compatible APIs" documentation page: install, set OPENAI_API_BASE and OPENAI_API_KEY, then run with the openai/ model prefix](../../../assets/images/blog/claude-code-alternatives-2026-2.png)

*Aider's OpenAI-compatible docs, captured 2026-12-22: two environment variables and an `openai/` prefix.*

## One key, one price list

Poixe lists 186 models on 2026-12-22, bills official list prices at 80% (8.0 折) and starts top-ups at $5. The free tier covers roughly 106 models according to the site's own "57%+" figure. Prices per million tokens after the discount:

| Model ID | Poixe in / out | Good for |
|---|---|---|
| `claude-sonnet-5-5` | $1.60 / $8.00 | multi-file edits, careful agent loops |
| `claude-opus-5-5` | $3.20 / $16.00 | hard refactors, long planning turns |
| `claude-haiku-5-5` | $0.08 / $0.40 | commit messages, summaries, autocomplete |
| `gpt-6.2-sol` | $1.60 / $8.00 | Codex CLI default class |
| `gpt-6.1-terra` | $0.80 / $4.00 | routine coding, tests |
| `gpt-6-luna` | $0.08 / $0.40 | cheap bulk edits |
| `gemini-helium` | $1.20 / $6.00 | 1M context, cheap long reads |
| `gemini-3.8-flash` | $0.60 / $3.00 | high-volume tasks (doubles Jan 1, 2027) |

Never guess an ID: `curl -s https://api.poixe.com/v1/models | grep -o '"id":"[^"]*"'` returns the live list, and the naming differs by platform (`claude-sonnet-5-5` here, `anthropic/claude-sonnet-5.5` on OpenRouter).

## What you actually give up

Not as much as the pricing pages imply, but be honest about three things. First, the subscription plans come with usage pools rather than per-token bills — and Anthropic's Holiday 2026 promotion is currently doubling Claude usage (running to January 3, 2027), which no pay-as-you-go key matches. Second, Claude Code has features the others only partly replicate, such as hooks, memory files and its own permission model; check the specific workflow before switching. Third, each client has its own quirk: Codex CLI wants the Responses protocol, Cline and Zoo Code require native tool calling, Aider needs the `openai/` prefix, and Poixe's main domain cuts a request at 120 seconds, so set timeouts below that rather than at the default.

The flip side: with one key you can run planning on `claude-opus-5-5`, bulk edits on `gpt-6-luna`, and long-context reads on `gemini-helium`, and switch clients without opening a new account. Claude Code itself still works this way too — `ANTHROPIC_BASE_URL=https://api.poixe.com` with no subscription — so "alternative" here means client choice, not vendor lock-in.

## Five-minute checklist

1. Pick the client from the table above; install it from its official repo.
2. Create a key on Poixe and top up $5.
3. Paste the base URL (`/v1` for OpenAI-compatible tools, no `/v1` for Anthropic).
4. Copy a model ID from `/v1/models`; set your main model and a cheap weak/summary model.
5. Check the request in the dashboard logs before trusting the chat reply.

## Sources

- GitHub REST API for `openai/codex`, `anomalyco/opencode`, `cline/cline`, `RooCodeInc/Roo-Code`, `Aider-AI/aider`, `continuedev/continue`, `QwenLM/qwen-code`, `aaif-goose/goose` (star counts and licences, queried 2026-12-22)
- Claude pricing: https://claude.com/pricing
- Codex CLI repository and docs: https://github.com/openai/codex · https://code.claude.com/docs/en/overview
- OpenCode product page: https://opencode.ai/product
- Aider OpenAI-compatible APIs: https://aider.chat/docs/llms/openai-compat.html
- Continue config reference: https://docs.continue.dev/reference
- Qwen Code auth docs: https://github.com/QwenLM/qwen-code/blob/main/docs/users/configuration/auth.md
- Poixe AI model list and price table (2026-12-22): https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2 · https://docs.poixe.com · https://poixe.com/pricing
