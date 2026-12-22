---
title: "Claude Code subagents: the .claude/agents file, which model each one runs on, and what Haiku routing saves (2026)"
pubDatetime: 2026-12-22T17:15:00Z
modDatetime: 2026-12-22T17:15:00Z
description: "Claude Code subagents run in their own context window and send their own requests, which count toward your usage. Docs-checked guide to the .claude/agents file, scope priority, model precedence and CLAUDE_CODE_SUBAGENT_MODEL — plus the cost math: 100K in + 3K out is $0.01 on Haiku 5.5 and $0.46 on Opus 5.6, or $0.0092 vs $0.368 at Poixe AI's 8.0 折."
tags: [claude-code, subagents, haiku, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-subagents-cost-cover.png"
---

![Claude Code 官方文档 Create custom subagents 页面](../../../assets/images/blog/claude-code-subagents-cost-cover.png)

*Claude Code 官方文档「Create custom subagents」（code.claude.com/docs/en/sub-agents，2026-12-23 截取）。*

If you searched "claude code subagents", you probably landed on the official page, saw a YAML file, and closed the tab. The file is the easy part. What most guides skip is the billing question: a subagent sends its own requests, and the docs are explicit that those requests "count toward the same usage limits as your main conversation". So "use a subagent to save context" is true, and "use a subagent to save money" depends entirely on which model you put in the `model` field.

Here is the setup, the precedence rules, and the arithmetic, all from the docs as of 23 December 2026.

## The file, and where it goes

![Claude Code 文档 Write subagent files 章节：.claude/agents/code-reviewer.md 的 frontmatter 示例](../../../assets/images/blog/claude-code-subagents-cost-2.png)

*官方的示例一个子代理只需要四行 frontmatter（2026-12-23 截取）。*

```markdown
---
name: code-reviewer
description: Reviews code for quality and best practices
tools: Read, Glob, Grep
model: haiku
---

You are a code reviewer. When invoked, analyze the code and provide
specific, actionable feedback.
```

Only `name` and `description` are required. Everything after the closing `---` is the subagent's system prompt. Claude Code watches both `~/.claude/agents/` and `.claude/agents/` and picks up edits within seconds — except inside directories added with `--add-dir`, which need a restart.

Scope priority, highest first:

| Location | Scope | Priority |
|---|---|---|
| Managed settings | Organization | 1 |
| `--agents` CLI JSON | This session | 2 |
| `.claude/agents/` | This project | 3 |
| `~/.claude/agents/` | All your projects | 4 |
| A plugin's `agents/` | Where the plugin is on | 5 |

## Fields that change the bill

| Field | Default | What it does |
|---|---|---|
| `tools` / `disallowedTools` | inherits everything | Restricts what the subagent can touch |
| `model` | parent conversation's model | `sonnet`, `opus`, `haiku`, `fable`, a full ID, or `inherit` |
| `effort` | inherited | `low` to `max`; a cheaper model at `high` can cost more than a bigger one at `low` |
| `maxTurns` | unlimited | Stops runaway loops; output comes back marked partial |
| `background` | on for custom subagents | Runs while you keep working |
| `isolation: worktree` | off | Runs in a throwaway git worktree |
| `memory` | off | Persistent notes: `user`, `project` or `local` |
| `experimental.cacheTtl` | 5m | `1h` keeps the prompt cache alive longer for long runs |

## Which model a subagent actually runs on

Claude Code takes the first match in this order:

1. The per-invocation `model` parameter, when Claude passes one
2. The `model` field in the file
3. The `CLAUDE_CODE_SUBAGENT_MODEL` environment variable
4. The main conversation's model (or, for a nested subagent, the spawning subagent's model)

Two relays-specific traps. `CLAUDE_CODE_SUBAGENT_MODEL` alone does **not** change the built-in Explore and Plan agents; you also need `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1` (v2.1.257+). And built-in Explore is not cheap by default: when the parent conversation runs Fable and you are connected through an `ANTHROPIC_BASE_URL` gateway, Explore runs on the `opus` alias — which on a relay like Poixe maps to Opus prices. Set `model: haiku` on a user-level `Explore` subagent if you want that work cheap. `/tasks` shows each subagent's model (v2.1.242+).

## The cost math

A subagent that reads 100K tokens of code and returns 3K tokens of summary, at prompt ≤ 100K:

| Model | Official (in $0.10–$4 / out $0.50–$20) | Poixe at 8.0 折 |
|---|---|---|
| `claude-haiku-5-5` | **$0.0115** | **$0.0092** |
| `claude-sonnet-5-6` | $0.2300 | $0.1840 |
| `claude-opus-5-6` | **$0.4600** | **$0.3680** |

That is a 40x spread for the same delegation. A second table for the numbers that decide long sessions: cache reads are $0.01 / $0.10 / $0.20 per million tokens on Haiku 5.5 / Sonnet 5.6 / Opus 5.6, or $0.008 / $0.08 / $0.16 on Poixe.

Then the trap: **Haiku 5.5 has a higher tier above a 100K-token prompt** — $0.50 in / $2.50 out instead of $0.10 / $0.50. A 150K-token transcript costs $0.0825 instead of $0.0165, 5x, on the exact model you picked to save money. Give a Haiku subagent a narrow prompt, a small `tools` list and a `maxTurns`, rather than letting it ingest a whole repo.

Two more things people forget: every subagent's `description` sits in your main conversation's context (Claude Code warns past 15,000 combined tokens), and the concurrency cap is 64 on machines with more than 4 GB of RAM, 32 otherwise (`CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS`). Nesting defaults to three layers below main.

## Running it on a relay

Subagents use the same connection as the main session, so three env vars cover them:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com   # Anthropic Messages, no /v1
export ANTHROPIC_AUTH_TOKEN=sk-...                 # your Poixe API key
claude
```

Then write `model: claude-haiku-5-5` in the file and confirm with `/tasks`. Poixe lists `claude-haiku-5-5`, `claude-sonnet-5-6` and `claude-opus-5-6` at 8.0 折 off official list, $5 minimum top-up; the OpenAI-compatible endpoint is `https://api.poixe.com/v1`.

## Errors that cost an afternoon

- Unknown frontmatter fields are **silently ignored**. Run `claude --debug` and search the log for "does not recognize or apply" (v2.1.296+).
- A file with no `name` is treated as documentation; a `name` containing `:` is skipped.
- If no entry in `tools` resolves to a real tool, the subagent usually fails to launch.
- `name` must be unique within one `agents` directory; `/doctor` reports duplicates.
- Explore and Plan can finish without returning a resumable ID — for work you will resume, use `general-purpose` or a custom subagent.
- Results come back into your main context too. Ten verbose subagents cost you context even when their work stays out of it.

## Sources

- Claude Code Docs, "Create custom subagents" (frontmatter reference, scope table, model precedence, concurrency, `CLAUDE_CODE_SUBAGENT_MODEL_FORCE`), read 23 Dec 2026: https://code.claude.com/docs/en/sub-agents
- Claude Code Docs, "Costs" (plan usage breakdown): https://code.claude.com/docs/en/costs
- Poixe AI pricing and model list (snapshot 23 Dec 2026): https://poixe.com/pricing · https://docs.poixe.com · https://api.poixe.com/v1/models
