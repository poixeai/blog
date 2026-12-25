---
title: "Codex CLI 0.180.0: --effort in codex exec and codex review, --verbosity, and live progress for long MCP tasks (December 2026)"
pubDatetime: 2026-12-25T10:20:00Z
modDatetime: 2026-12-25T10:20:00Z
description: "openai/codex shipped 0.180.0 on 2026-12-23 (tag rust-v0.180.0). Headless runs can finally set reasoning effort with --effort, plus --verbosity and --reasoning-summary; workspace-write sessions default to automatic approval review; long-running MCP tasks now show live progress. What each flag does, the cloud-only limits, and a relay config."
tags: [codex-cli, news, release, cli]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-0-180-0-cover.png"
---

![Codex CLI 0.180.0 GitHub release page](../../../assets/images/blog/codex-cli-0-180-0-cover.png)

*The 0.180.0 release page, published 2026-12-23T01:47:07Z. Source: github.com/openai/codex/releases/tag/rust-v0.180.0, captured 2026-12-25.*

Codex CLI 0.180.0 landed on December 23, 2026 at 01:47 UTC, tag `rust-v0.180.0`, commit `cc8ab2e` — with 260 commits to main since 0.179.0. Unlike the last release, which was mostly TUI polish, this one changes how non-interactive `codex exec` runs are configured. If you drive Codex from scripts, CI or a cron job, the first two bullets are the interesting ones.

## New flags on `codex exec` and `codex review`

| Flag | Where | What it sets |
|---|---|---|
| `--effort <level>` | `codex exec`, `codex review` | Reasoning effort for the turn |
| `--verbosity <level>` | local `codex exec`, `codex review` | Output verbosity |
| `--reasoning-summary` | local `codex exec`, `codex review` | Whether a readable reasoning summary is emitted |

Until now, headless runs had to set effort through the config override `-c model_reasoning_effort=...`. PR #68370 explains why that wasn't enough: **cloud exec rejects `-c model_reasoning_effort`**, so callers had no way to pick effort at all. `--effort` is now passed when the turn starts and saved on the thread; the PR also makes `--effort` win over `-c model_reasoning_effort` for local and remote runs, even when the overridden value is invalid.

The caveat is in the validation message from that PR: cloud runs accept only `low`, `medium` or `high` ("Try low, medium, or high."), and unsupported cloud levels are rejected before the request is sent. Local runs keep the wider set of levels the model supports — the same model-dependent list as the API's `reasoning.effort`, so `gpt-5.3-codex` and `gpt-6.3-astra` don't have identical menus.

```bash
# Non-interactive run with explicit effort, on a third-party provider
codex exec --model gpt-6.3-astra --effort high "summarise the failing tests in ./ci.log"

# Code review at low effort
codex review --effort low
```

## Other changes in 0.180.0

- **Local `codex exec` gets more knobs.** You can now control service tier, approval reviewer, web search and memory reads directly from local `codex exec` commands (#68914, #68935, #68944, #68947) — previously those lived only in `config.toml` or the TUI.
- **Automated approval review by default for eligible `workspace-write` sessions.** This is the change most likely to surprise people (#68884). It still respects an explicit reviewer choice and managed policies, so if you pinned a reviewer or run under managed settings, nothing moves.
- **Long-running MCP tasks report progress.** Codex follows MCP tool calls that return a task through to completion and shows live progress in both the TUI and `codex exec` (#68372, #68972).
- **You can start a new session, resume a thread by name or ID, or open settings while a turn is still running** (#68939).
- **Split-view file links.** Opening a file link from either chat opens local documents and media in their desktop apps and keeps the source location in the sidebar (#68566, #68986, #68987).

## Fixes worth updating for

- Automatic context compaction now counts the incoming prompt text before starting a turn, which cuts context overflows on long sessions (#68618) — the one fix that changes daily behaviour.
- `/export` no longer silently drops messages when conversation history is only partially loaded (#68976).
- Reopening a disconnected Cloud thread stops resending already-confirmed messages and keeps interrupted input for review (#68767).
- Windows: Enter and Backspace behave correctly in external editors (#68642).
- Linux sandbox: permission enforcement now follows symlinks and bind mounts, and concurrent sandbox runs no longer remove mount points still in use (#68890, #68907).
- RTL rendering for Markdown tables and inline hex colors fixed (#68760, #68908); config discovery faster (#68969, #68970); rotating TUI diagnostic logs on by default (#68619, #68620).

## Running it against a relay

Nothing in 0.180.0 changes the provider block, so the Poixe AI `config.toml` still works as before — `base_url` with `/v1`, `wire_api = "responses"`, key in an env var:

```toml
model_provider = "codex"
model = "gpt-6.3-astra"
model_reasoning_effort = "high"
disable_response_storage = true

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

`/v1/models` listed 188 models on 2026-12-25, including `gpt-5.3-codex`, `gpt-5.1-codex-max` and `gpt-6.3-astra`; prices run at 20% off list (8.0 折) with top-ups from $5. Two practical notes: `--effort` is documented only for `exec` and `review` — interactive sessions still read `model_reasoning_effort` from `config.toml` or `/model`. And because the new default approval reviewer applies to "eligible" `workspace-write` sessions, check `approval_policy` after upgrading if a task suddenly runs without the confirmation prompt you expected.

## Sources

- OpenAI Codex CLI release 0.180.0: https://github.com/openai/codex/releases/tag/rust-v0.180.0 (published 2026-12-23T01:47:07Z)
- PR #68370, "Add `--effort` to `codex exec` and `codex review`": https://github.com/openai/codex/pull/68370
- Codex docs (config, non-interactive mode): https://developers.openai.com/codex/config-basic · https://developers.openai.com/codex/noninteractive
- Poixe AI model list `https://api.poixe.com/v1/models` and price table `https://backend.poixe.com/api/tool/price_v2` (queried 2026-12-25); https://poixe.com/pricing
