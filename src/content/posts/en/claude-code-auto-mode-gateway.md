---
title: "Claude Code auto mode behind an API gateway: why the classifier notice appears, and the February 16, 2027 cutoff"
pubDatetime: 2026-12-21T16:10:00Z
modDatetime: 2026-12-21T16:10:00Z
description: "Claude Code auto mode server-side checks explained: the 'this session isn't eligible' notice, the /status check, what an LLM gateway must pass through (anthropic-beta, safeguards, safeguard_results), and the February 16, 2027 cutoff with the exact version table."
tags: [claude-code, api-gateway, llm-gateway, troubleshooting, anthropic]
draft: false
ogImage: "../../../assets/images/blog/claude-code-auto-mode-gateway-cover.png"
---

![Anthropic changelog entry 'Auto mode changes on February 16, 2027' published Dec 18, 2026, listing Claude Code 2.1.345, gateway pass-through and runner requirements](../../../assets/images/blog/claude-code-auto-mode-gateway-cover.png)

*Anthropic's changelog entry, published 2026-12-18: from February 16, 2027, auto mode requires server-side safety checks. Screenshot 2026-12-21.*

If you point Claude Code at a relay (any `ANTHROPIC_BASE_URL` gateway, Poixe included) and use auto mode, there is one notice worth reading twice:

```text
We're changing auto mode to no longer charge for classifier requests in Claude Code. However, this session isn't eligible.
```

It means the server is not reviewing your session's actions, so Claude Code falls back to running its own classifier — billed as normal token usage. That fallback has an end date: **February 16, 2027, 18:00 UTC**. Below is what the notice means, how to check a session in ten seconds, and what your gateway has to forward to keep auto mode alive.

## Server-side checks vs Claude Code's own classifier

In auto mode, a classifier reviews risky actions (shell commands, network requests) before they run. There are two places it can run:

| | Server-side review | Claude Code's own classifier |
|---|---|---|
| Runs as part of | the session's model requests | separate classifier requests from your machine |
| Default model | server decides | Claude Sonnet 5 ([docs](https://code.claude.com/docs/en/permission-modes#default-classifier-model)) |
| Billed as | included in session requests | token usage, visible in `/usage` by model |
| Who gets it | API-key accounts, gateways, cloud providers, as rollout reaches them | fallback when server review doesn't reach the session |

The notice never appears on Pro, Max, Ultra or Team subscription plans. It shows up on API-key and Console-billed sessions, most often because an LLM gateway or proxy sits in the path.

## Check your session with /status

Run `/status` inside Claude Code and read the **Auto mode server** row: `Enabled` means the server is reviewing; `Disabled` means the session has fallen back to Claude Code's own classifier.

Two more ways to confirm what is being billed:

- `/usage` in the terminal lists the classifier's model (Claude Sonnet 5 by default) under **Usage by model**.
- OpenTelemetry: filter `query_source` for `auxiliary` (cost/token metrics) or `auto_mode` in `api_request` events (needs Claude Code 2.1.349+).

![Claude Code documentation section 'Make the session eligible': gateway forwards the anthropic-beta header and safeguards body field unchanged, and keeps safeguard_results in responses](../../../assets/images/blog/claude-code-auto-mode-gateway-2.png)

*The two requirements Anthropic gives gateways. Screenshot of code.claude.com docs, 2026-12-21.*

## What a gateway must pass through

Auto mode's server review travels as a pair, and a gateway that strips either half breaks it:

- **Request:** forward the `anthropic-beta` header verbatim (the review value is currently `dangerous-tool-use-2026-09-03`) and keep the `safeguards` body field. Do not allowlist beta values by name — the set changes per release.
- **Response:** return responses and streaming events unchanged, keep `safeguard_results`, and do not rewrite tool-use IDs. If the gateway shortens responses or mangles results, you get denials with no verdict instead of the notice.
- **Route to a Claude model.** Anthropic does not support server-side checks on non-Claude models. If your "Claude Code" runs on DeepSeek, GLM or Qwen through a gateway, auto mode is already on borrowed time.

If `/status` says `Disabled`, send your provider the two bullets above and ask them to forward both halves unchanged. After they fix it, remove `CLAUDE_CODE_AUTO_MODE_SERVER=0` and `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1` (if you set them), then **restart Claude Code** — `/clear` is not enough. Pressing Enter at the notice does not stop later approval prompts either.

One honest note: we could not verify from outside whether a given relay already forwards `safeguards` and `safeguard_results`, Poixe included, because the check needs a live Claude Code session with a valid token. Run `/status`; that row is the answer. Writing to Poixe from Claude Code is still `ANTHROPIC_BASE_URL=https://api.poixe.com` (no `/v1` on Anthropic Messages) plus an API key, with `claude-sonnet-5-5`, `claude-opus-5-5` or `claude-haiku-5-5` as the model ID.

## The February 16, 2027 cutoff, with versions

From **2027-02-16 18:00 UTC**, the client-side fallback stops working in Claude Code 2.1.345 and later. Minimums per Anthropic's changelog:

| Component | Minimum version |
|---|---|
| Claude Code (CLI, `claude -p`) | 2.1.345 |
| Claude Desktop | 19.9903.1 |
| Agent SDK — TypeScript / Python | 0.3.345 / 0.2.192 |
| GitHub Actions | `@v1` or v1.0.298+ |
| Self-hosted runners | 2.1.345+, and delete `CLAUDE_CODE_AUTO_MODE_SERVER=0` |

Ask-the-server support already needs 2.1.271+ on subscription plans, 2.1.278+ on Enterprise/API-key accounts and behind a gateway, 2.1.281+ for Agent SDK and desktop. On an older build after the cutoff you get a permission prompt, a denial, or a request error.

What changes on the day: interactive sessions fall back to approval prompts, while `-p` scripts, background sessions, Desktop routines and Agent SDK runs **deny** the actions auto mode would have checked. Sessions with non-Claude models, or behind a gateway that does not forward the pair, never get server checks back.

## What to do between now and February

1. Upgrade everything that runs Claude Code to 2.1.345 or later — laptops, CI, self-hosted runners.
2. Run `/status` on a session behind your relay. If `Auto mode server` is `Disabled`, file the pass-through request with your provider.
3. Until it is fixed, switch to Manual or Accept edits mode, and for `-p` runs add `dontAsk` mode with allow rules so CI keeps working.
4. If you also rely on the 120-second Cloudflare timeout on the main endpoint, keep long agent runs on the secondary endpoint (`api-eu-central-1-dc8.poixe.com`, about 600s) — a truncated response can turn into a no-verdict denial.

Auto mode is not going away; the local safety net under it is. A relay that forwards `anthropic-beta` + `safeguards` + `safeguard_results` unchanged stays out of the way.

## Sources

- Anthropic changelog, "Auto mode changes on February 16, 2027" (2026-12-18): https://claude.com/changelog/auto-mode-changes-february-16
- Claude Code docs, "Auto mode classifier request charges": https://code.claude.com/docs/en/auto-mode-classifier-billing
- Claude Code docs, "Permission modes — server-side classifier review" and default classifier model: https://code.claude.com/docs/en/permission-modes
- Claude Code docs, "LLM gateway protocol — feature pass-through": https://code.claude.com/docs/en/llm-gateway-protocol
- Poixe docs, Claude Code setup: https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe docs, base URL and endpoints: https://docs.poixe.com/cn/api-reference/introduction/base-url
