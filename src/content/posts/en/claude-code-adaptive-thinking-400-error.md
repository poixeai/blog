---
title: "Claude Code API error 400 adaptive thinking is not supported on this model: causes and fixes (December 2026)"
pubDatetime: 2026-12-24T07:15:00Z
modDatetime: 2026-12-24T07:15:00Z
description: "The exact 400 error adaptive thinking is not supported on this model means one thing: the request sent thinking {type: adaptive} to a model that only supports extended thinking (Claude 4.5 family) or to an upstream build that rejects the field. Here is which Claude models reject adaptive thinking, why Claude Code still sends it behind a relay, the three real world cases in Anthropic's issue tracker, and the six fixes that work, including CLAUDE_CODE_DISABLE_ADAPTIVE_THINKING and CLAUDE_CODE_DISABLE_THINKING."
tags: [claude-code, claude-api, api-errors, thinking, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-adaptive-thinking-400-error-cover.png"
---

![Anthropic's Thinking types by model table: Claude Opus 4.5 and Haiku 4.5 return 400 error for the adaptive value](../../../assets/images/blog/claude-code-adaptive-thinking-400-error-cover.png)

*Anthropic's "Thinking types by model" table, captured 24 December 2026: Opus 4.5 and Haiku 4.5 answer `400 error` in the `"adaptive"` column; every 4.7-and-later model answers `400 error` in the `"enabled"` column.*

If Claude Code stopped mid-session with:

```text
API Error: 400 adaptive thinking is not supported on this model
```

then the request carried `thinking: {"type": "adaptive"}` and the model that actually served it does not accept that value. It is a request-shape error, not a quota, balance or API-key error, so swapping keys or topping up will not change it. On Anthropic's side the same string is documented as the reply you get when a model supports **only extended thinking** — the Claude 4.5 family — and is asked for adaptive thinking. The fix is either to move to a model that supports adaptive thinking, or to stop sending the adaptive field.

## Which Claude models reject what

Anthropic's [thinking configuration reference](https://platform.claude.com/docs/en/build-with-claude/thinking/reference/configuration#thinking-types-by-model) lists the accepted `thinking.type` per model. Read the table by row, not by family name:

| Model | `"adaptive"` | `"enabled"` (legacy) |
|---|---|---|
| Opus 5.6 / Sonnet 5.6 | Adaptive | 400 error |
| Opus 5.5 / Sonnet 5.5 / Haiku 5.5 | Adaptive | 400 error |
| Opus 4.8 / Opus 4.7 | Adaptive | 400 error |
| Opus 4.6 / Sonnet 4.6 | Adaptive | Extended, deprecated |
| **Opus 4.5 / Haiku 4.5** | **400 error** | Extended |

Two failure modes live side by side. A 4.5-family model rejects `"adaptive"` with the message in this article's title; a 4.7-or-later model rejects the legacy `"enabled"` block with `"thinking.type.enabled" is not supported for this model. Use "thinking.type.adaptive" and "output_config.effort" to control thinking behavior.` Claude Code handles the second one by requiring a recent CLI version — Opus 4.7 needs v2.1.111, Opus 4.8 v2.1.154, Sonnet 5 v2.1.197, Opus 5 v2.1.219, Opus 5.5 v2.1.280, Sonnet 5.5 v2.1.284, and Opus 5.6 / Sonnet 5.6 need v2.1.354 or later.

## Why Claude Code sends adaptive thinking at all

Claude Code picks the thinking mode from the model it believes it is calling. Anthropic's [gateway protocol guide](https://code.claude.com/docs/en/llm-gateway-protocol) states that it sends `thinking: {"type": "adaptive"}` for Claude Opus 4.6, Sonnet 4.6, Haiku 5.5, Fable 5 and later models, and **treats model names it doesn't recognize, such as gateway aliases, as current models that receive the field**. That is where a 400 comes from on setups that look "new" on the surface:

1. **A 4.5-family model ID is selected.** `claude-sonnet-4-5`, `claude-opus-4-5` or `claude-haiku-4-5` still resolve on many relays (including Poixe, see below). Run `/status` in the session; if it says one of those, `/model` to a current ID.
2. **A relay or gateway serves an older upstream under a newer name.** The protocol guide's remediation row for adaptive reasoning is blunt: upgrade the upstream. When the request passes through a gateway, "the gateway" is often a model alias in someone else's config that points at a 4.5 build.
3. **An outdated Claude Code with a non-standard model string.** The [2.1.76 changelog](https://code.claude.com/docs/en/changelog) lists the fix verbatim: `Fixed "adaptive thinking is not supported on this model" error when using non-standard model strings`. Since v2.1.121 Claude Code also retries once with the other thinking type and keeps the switched type for the session until you exit.
4. **Sub-calls made by WebSearch and WebFetch.** Three issues in Anthropic's [claude-code tracker](https://github.com/anthropics/claude-code/issues) describe this: #89633 (`WebSearch` fails with this 400, opened 25 August 2026, closed as not planned 22 October), #95497 (WebSearch and WebFetch fail on two different models, opened 19 September, closed as not planned 29 November) and #56984 (a `CLAUDE_CODE_EXTRA_BODY` typing workaround broke both tools because the harness forwards the body to internal sub-requests, opened 7 May, closed 7 September). WebFetch summarises pages with a small, fast internal model, and that call has its own thinking configuration. If only the web tools fail while normal turns work, this is the group you are in; switching `/model` will not help.

![GitHub issue 89633 in anthropics/claude-code: WebSearch tool fails with adaptive thinking is not supported on this model, closed as not planned](../../../assets/images/blog/claude-code-adaptive-thinking-400-error-2.png)

*Issue #89633 in Anthropic's claude-code repository, opened 26 August 2026 and closed as "not planned" on 22 October: the failure only hits WebSearch, and changing `/model` does not clear it.*

## The fixes, in the order to try them

1. **Check which model the session is on.** `/status` shows the resolved model; `/model claude-sonnet-5-6` or `/model claude-opus-5-6` pins a current ID on relays that serve them. On Anthropic's own API, `opus` and `sonnet` map to Opus 5.6 and Sonnet 5.6 on v2.1.354+.
2. **Update the CLI.** `claude update` covers the non-standard model-string fix (v2.1.76), the automatic thinking-type retry (v2.1.121) and Opus/Sonnet 5.6 support (v2.1.354). If you are on the stable release channel, updating may not move you past the newest stable build.
3. **`CLAUDE_CODE_DISABLE_ADAPTIVE_THINKING=1`** — documented for Opus 4.6 and Sonnet 4.6 only, where it falls back to the fixed budget set by `MAX_THINKING_TOKENS`. It has no effect on Fable models, Sonnet 5 and later, Haiku 5.5, or Opus 4.7 and later, which always think adaptively. It is the right lever for a 4.6-era relay.
4. **`CLAUDE_CODE_DISABLE_THINKING=1`** — a compatibility switch for proxies and gateways that reject the `thinking` parameter entirely. It omits the field for main turns, subagents and compaction summaries. On models that think by default, Claude may still think; you are only changing what the client sends.
5. **Drop `thinking` from `CLAUDE_CODE_EXTRA_BODY`.** If you set a request override to get thinking summaries back (the workaround in #56984), remove the `thinking` key before blaming the relay — the harness passes the same body to WebSearch/WebFetch sub-calls.
6. **Map gateway aliases to Anthropic IDs.** For an alias like `my-proxy-claude`, add a [`modelOverrides`](https://code.claude.com/docs/en/errors) entry in settings so Claude Code applies the real model's capabilities instead of guessing. For raw API calls, the rule is: 4.5-family → `thinking: {"type": "enabled", "budget_tokens": N}`; 4.7-and-later → `thinking: {"type": "adaptive"}` plus `output_config.effort`, and never send `budget_tokens` with adaptive (`thinking.adaptive.budget_tokens: Extra inputs are not permitted`).

## What this looks like on a relay such as Poixe

`GET https://api.poixe.com/v1/models` returned **188 model IDs on 24 December 2026**, and it still lists `claude-opus-4-5`, `claude-sonnet-4-5` and `claude-haiku-4-5` next to `claude-opus-5-6`, `claude-sonnet-5-6`, `claude-opus-5-5` and `claude-sonnet-5-5`. A relay that resolves a model name to an older Claude build is exactly the scenario Anthropic's protocol guide calls out: the client assumes adaptive thinking, the upstream only does extended thinking, and the 400 comes back naming the `thinking` field.

| What you set | What to expect |
|---|---|
| `claude-sonnet-5-6`, `claude-opus-5-6`, `claude-sonnet-5-5` | adaptive thinking accepted; `"enabled"` returns 400 |
| `claude-opus-4-5`, `claude-sonnet-4-5`, `claude-haiku-4-5` | adaptive thinking can return this 400 |
| `claude-opus-4-6`, `claude-sonnet-4-6` | both accepted; extended deprecated; `CLAUDE_CODE_DISABLE_ADAPTIVE_THINKING=1` works |

For Claude Code over Poixe, the Messages endpoint is `https://api.poixe.com` (no `/v1`) with `ANTHROPIC_AUTH_TOKEN` or `ANTHROPIC_API_KEY`, pricing is official list price × 0.8, and top-ups start at $5. A 400 does not consume balance, but it does not get fixed by retrying the same request with the same model either — change the model ID, or stop the client from sending the field.

## Sources

- Claude Platform Docs, [Thinking configuration — Thinking types by model](https://platform.claude.com/docs/en/build-with-claude/thinking/reference/configuration#thinking-types-by-model) and [Thinking troubleshooting](https://platform.claude.com/docs/en/build-with-claude/thinking-troubleshooting) (read 2026-12-24)
- Claude Platform Docs, [API errors — Adaptive thinking not supported](https://platform.claude.com/docs/en/api/errors) (read 2026-12-24)
- Claude Code Docs, [Connect Claude Code to an LLM gateway — gateway protocol](https://code.claude.com/docs/en/llm-gateway-protocol) (read 2026-12-24)
- Claude Code Docs, [Environment variables](https://code.claude.com/docs/en/env-vars), [Errors](https://code.claude.com/docs/en/errors), [Model configuration](https://code.claude.com/docs/en/model-config) and [Changelog](https://code.claude.com/docs/en/changelog) (read 2026-12-24)
- GitHub, anthropics/claude-code issues [#89633](https://github.com/anthropics/claude-code/issues/89633), [#95497](https://github.com/anthropics/claude-code/issues/95497) and [#56984](https://github.com/anthropics/claude-code/issues/56984) (states and dates via the GitHub API, 2026-12-24)
- Poixe AI, `GET https://api.poixe.com/v1/models` (188 IDs, checked 2026-12-24) and [Pricing](https://poixe.com/pricing)
- Related on this blog: [Claude Code API error fixes](/blog/posts/en/claude-code-api-error-fix/) and [Anthropic-compatible API endpoint](/blog/posts/en/anthropic-compatible-api-endpoint/)
