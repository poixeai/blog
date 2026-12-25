---
title: "vLLM 0.36.0 serves Anthropic /v1/messages: point Claude Code at your own GPU (setup, env vars, 5 errors)"
pubDatetime: 2026-12-25T21:05:00Z
modDatetime: 2026-12-25T21:05:00Z
description: "vLLM 0.36.0 (25 December 2026) puts the Anthropic Messages API in its Rust frontend: /v1/messages, /v1/messages/count_tokens, tool_addition and Claude Code billing-header stripping. How to run Claude Code on a self-hosted vLLM — env vars, the model-name slash rule, max_tokens:0, WebSearch 400, and what it really costs."
tags: [vllm, claude-code, anthropic-api, self-hosting, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/vllm-anthropic-messages-claude-code-cover.jpg"
---

![vLLM v0.36.0 release notes on GitHub, 25 December 2026](../../../assets/images/blog/vllm-anthropic-messages-claude-code-cover.jpg)

*vLLM v0.36.0 release notes, 25 December 2026: 1,055 commits, and the "Rust frontend & API" bullet that adds Anthropic `/v1/messages`.*

If you want Claude Code's agent loop running against a model on your own box, the missing piece has always been the protocol. Claude Code speaks Anthropic's Messages API (`/v1/messages`), not OpenAI's `/v1/chat/completions`. The **vLLM 0.36.0** release (25 December 2026) ships that piece in its Rust frontend — and it is a much easier path than patching headers into a proxy.

Here is what actually changed, the config that works, and the five errors that will bite you.

## What vLLM 0.36.0 changed

The release covers 1,055 commits from 427 contributors, and the relevant section is **Rust frontend & API**:

- **Anthropic Messages API** in `vllm-rs`: `/v1/messages`, `/v1/messages/render` and `/v1/messages/count_tokens` (PR #64998), plus disaggregated prefill/decode parameter forwarding (#71279, #71286).
- **Mid-conversation `tool_addition`** (#73833): when Claude Code declares a new tool mid-session, the new tool is attached to the developer turn instead of mutating the top-of-prompt tool list — which used to bust the whole prefix KV cache.
- **Claude Code billing header stripping** (#71828): Claude Code injects a per-request `x-anthropic-billing-header` (`cch=...`) into the system prompt. That changed the prefix on every request; vLLM now strips it on both the chat and response routes.
- **`VLLM_USE_RUST_FRONTEND=auto`** (#72401), backed by `vllm-rs frontend --dry-run` (#72400): pick Rust when the config is supported, fall back to Python otherwise.

One thing that does *not* change: the Rust frontend is still opt-in. `VLLM_USE_RUST_FRONTEND` defaults to `0`, i.e. the Python frontend, which already supported the Anthropic Messages API since earlier this year.

![vLLM documentation for Claude Code: environment variables and the prefix-caching warning, 26 December 2026](../../../assets/images/blog/vllm-anthropic-messages-claude-code-2.jpg)

*vLLM's official Claude Code integration page: the six environment variables and the prefix-caching warning.*

## Starting the server

```bash
# Rust frontend on; keep the tool-call parser your model needs
VLLM_USE_RUST_FRONTEND=1 vllm serve openai/gpt-oss-120b \
  --served-model-name my-model \
  --enable-auto-tool-choice --tool-call-parser openai
```

Tool calling is not optional here — Claude Code's whole loop is tool calls, so `--enable-auto-tool-choice` and the correct `--tool-call-parser` are mandatory. The official docs use `openai/gpt-oss-120b` as the example.

## The six Claude Code environment variables

From the [official Claude Code integration page](https://docs.vllm.ai/en/stable/serving/integrations/claude_code):

| Variable | Value |
|---|---|
| `ANTHROPIC_BASE_URL` | your vLLM server, default port 8000 |
| `ANTHROPIC_API_KEY` | anything — vLLM does not require auth by default |
| `ANTHROPIC_AUTH_TOKEN` | required, can be any value |
| `ANTHROPIC_DEFAULT_OPUS_MODEL` | name for Opus-tier requests |
| `ANTHROPIC_DEFAULT_SONNET_MODEL` | name for Sonnet-tier requests |
| `ANTHROPIC_DEFAULT_HAIKU_MODEL` | name for Haiku-tier requests |

```bash
ANTHROPIC_BASE_URL=http://localhost:8000 \
ANTHROPIC_API_KEY=dummy \
ANTHROPIC_AUTH_TOKEN=dummy \
ANTHROPIC_DEFAULT_OPUS_MODEL=my-model \
ANTHROPIC_DEFAULT_SONNET_MODEL=my-model \
ANTHROPIC_DEFAULT_HAIKU_MODEL=my-model \
claude
```

## Five errors you will hit

**1. "Model not found" even though the model is loaded.** Claude Code cannot take a model name containing a slash. If you served `openai/gpt-oss-120b` without `--served-model-name`, the Hugging Face id will not match — serve it under a flat alias.

**2. `max_tokens: 0` returns a 400.** Anthropic's API accepts `max_tokens: 0` to warm the prompt cache without generating output. vLLM always samples at least one token, so it rejects it: *"max_tokens=0 (prompt-cache pre-warming) is not supported"*. Use `max_tokens: 1`.

**3. WebSearch fails with `tool type 'web_search_...' is not supported`.** Claude Code's WebSearch tool is an Anthropic server-side tool; vLLM does not run server tools and rejects the request with 400. Wire an MCP web-search server instead.

**4. Tool calls never fire.** Usually the tool-call parser flag is wrong or missing. Check `--tool-call-parser` against the vLLM tool-calling docs for your architecture before blaming Claude Code.

**5. Rust and Python fronts disagree on disabled thinking.** On the Rust frontend, `thinking: {"type": "disabled"}` is lowered to `reasoning_effort="none"`; the Python frontend may choose `"low"` depending on how the model's prompt is rendered. If your model cannot turn reasoning off at all, that is where a request breaks — validate your model, renderer and reasoning parser rather than assuming the two frontends are interchangeable. On older vLLM (before 0.17.1) you also needed `"CLAUDE_CODE_ATTRIBUTION_HEADER": "0"` in `~/.claude/settings.json` to stop the prompt hash from killing prefix cache.

## Self-host or hosted gateway?

Self-hosting makes sense only when you already own the GPUs or the data cannot leave your network. Everything else — a 220B-class MoE, a nightly Cursor-style loop — is usually cheaper as API calls.

| | Self-hosted vLLM 0.36.0 | Poixe AI gateway |
|---|---|---|
| Protocol | Anthropic `/v1/messages` (Rust/Python front) | Anthropic entry `https://api.poixe.com` (no `/v1`), OpenAI-compatible `https://api.poixe.com/v1` |
| Claude Code | `ANTHROPIC_BASE_URL` → your server | `ANTHROPIC_BASE_URL=https://api.poixe.com` |
| Models | Whatever your VRAM allows | 188 model ids (checked 26 Dec 2026), ~106 free |
| Price example | hardware + ops | `gpt-oss-120b` list $0.15 / $0.60 per 1M tokens, 20% off ⇒ $0.12 / $0.48 |
| Billing | power, idle GPU time | pay as you go, top-up from $5 |

The hosted side also removes two of the five errors above for free: billing-header stripping, prefix-cache handling and Anthropic-native tiers are the gateway's job. If you just want Claude Code on `gpt-oss-120b` or `claude-sonnet-5-6` today, a base URL and a token is the whole setup; self-hosting is for the cases where the box itself is the point.

## Sources

- [vLLM v0.36.0 release notes (25 December 2026)](https://github.com/vllm-project/vllm/releases/tag/v0.36.0)
- [vLLM docs: Claude Code integration](https://docs.vllm.ai/en/stable/serving/integrations/claude_code)
- [vLLM docs source at tag v0.36.0 (claude_code.md)](https://raw.githubusercontent.com/vllm-project/vllm/v0.36.0/docs/serving/integrations/claude_code.md)
- [vLLM PR #64998 — Rust frontend `/v1/messages`](https://github.com/vllm-project/vllm/pull/64998)
- [vLLM `rust/README.md` — `VLLM_USE_RUST_FRONTEND`](https://github.com/vllm-project/vllm/blob/main/rust/README.md)
- [Poixe AI pricing](https://poixe.com/pricing) · [Poixe docs](https://docs.poixe.com) · model list `https://api.poixe.com/v1/models` (queried 26 December 2026)
