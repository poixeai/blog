---
title: "Claude Code context window: /context, auto-compact at 400K and 1M-token models behind a relay (2026)"
pubDatetime: 2026-12-19T01:10:00Z
modDatetime: 2026-12-19T01:10:00Z
description: "Claude Code's context window fills before you type: system prompt, CLAUDE.md, auto memory, skills and MCP tools all load up front. What /context shows, how auto-compaction works (auto = 400K on native 1M models, /autocompact 1M runs to ~967K), what survives compaction, which models get 1M, and the env vars that fix the wrong window behind a relay."
tags: [claude-code, context-window, api-tips, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-context-window-cover.png"
---

![Claude Code docs: Explore the context window interactive simulator](../../../assets/images/blog/claude-code-context-window-cover.png)

*Claude Code docs, "Explore the context window" (captured 2026-12-19): the official session simulator that shows what loads into context, in what order, and what each file read adds.*

"Claude Code context window" is a search people make right before or right after they hit `Context limit reached · /compact or /clear to continue`. The window holds everything Claude knows about a session: your instructions, files it read, its own answers, and content that never shows up in your terminal. It starts filling before your first prompt, and the defaults changed in 2026: on the newest Claude models the window is 1M tokens, but Claude Code compacts around 400K unless you tell it otherwise.

## What is already in context before you type

Claude Code's docs publish an illustrative breakdown for a typical session:

| Loads before your first prompt | Example tokens |
|---|---:|
| System prompt | 4,200 |
| Auto memory (`MEMORY.md`) | 680 |
| Environment info | 280 |
| MCP tool names | 120 |
| Skill descriptions | 450 |
| `~/.claude/CLAUDE.md` | 320 |
| Project `CLAUDE.md` | 1,800 |
| Your first prompt | 45 |

`AGENTS.md` files can load in place of `CLAUDE.md`, and an output style or `--append-system-prompt` adds more. From there every file read, path-scoped rule and hook output lands in the same window; a subagent works in its own separate window and returns only a summary. In the docs' example, the session is at 22,225 tokens before `/compact` and 10,195 after — the "before you type" rows survive, the conversation turns into a 1,725-token summary.

## Check your own session

Run `/context` for a live breakdown by category with optimization suggestions, including which `CLAUDE.md` and auto memory files actually loaded. In fullscreen mode, `/context all` shows the per-file list. `/memory` opens those files for editing. `/autocompact` with no value prints the auto-compact window your session is using.

## Auto-compaction: what "auto" means now

The auto-compact window is how full the context window gets before Claude Code summarises the conversation. If you never set it, Claude Code compacts at the model's context limit — with these exceptions from the docs:

- **Current native-1M models** (Fable models, Sonnet 5 and later, Haiku 5.5, Opus 4.7 and later) use `auto`, which is **400K**; compaction actually runs at about **367K**.
- **Slower path:** `/autocompact 1M` moves the window to the full 1M, and compaction then runs at about **967K**.
- Sonnet 4.6 and Opus 4.6 without extended context compact at **200K**.
- With `CLAUDE_CODE_DISABLE_1M_CONTEXT=1`, models that normally run at 1M are treated as 200K and compact at that boundary.

![Claude Code docs: Compaction near 400K on a 1M model](../../../assets/images/blog/claude-code-context-window-2.png)

*Claude Code docs, Model configuration (captured 2026-12-19): the `auto` window is 400K on native-1M models; `/autocompact 1M` is the opt-out.*

You can set the window in five places, in increasing order of authority: `/autocompact 500k` for the current model (saved under `modelSettings`); `"autoCompactWindow": 200000` in `~/.claude/settings.json` for every model; `--autocompact 500k` for one launch; the `CLAUDE_CODE_AUTO_COMPACT_WINDOW=200000` environment variable in scripts; and per-subagent settings. Values accept a plain token count, a `k`/`M` suffix, or a bare number from 100 to 1000 meaning thousands — so `/autocompact 200` is 200,000, but `CLAUDE_CODE_AUTO_COMPACT_WINDOW=200` is read as 200 tokens. Whichever you use, the window is capped at the model's context window, and `/autocompact auto` returns to the tuned default.

## What survives compaction

Compaction replaces the conversation with a structured summary. The docs' table of what comes back:

| Mechanism | After compaction |
|---|---|
| System prompt and output style | Both still apply |
| Project-root `CLAUDE.md`, unscoped rules, auto memory | Reloaded from disk |
| Skill descriptions | Rebuilt and reloaded (v2.1.304+) |
| Plan written in plan mode | Reloaded from disk |
| Git status snapshot | Fresh snapshot if the session started with one |
| Path-scoped rules, nested `CLAUDE.md` | Reloaded on demand when their trigger file is touched |
| Files Claude read or edited | On v2.1.345+, Claude gets the paths of up to five recent files — only the paths |
| Background commands and subagents | Keep running |
| Context added earlier by hooks | Summarized with the rest |

If you see a `Referenced file` label after compaction, Claude has the path and can re-read it — not the contents. To compact on your own terms, run `/compact focus on the auth bug fix`, or use `/rewind` and pick **Summarize from here** / **Summarize up to here**. `/clear` between unrelated tasks is still the cheapest option: old conversation is re-read (and re-billed) on every message.

## Which models give you 1M — and when it costs more

Fable models, Sonnet 5 and later, Haiku 5.5, and Opus 4.7 and later run with the 1M window by default, with no `[1m]` suffix. Opus 4.6 and Sonnet 4.6 reach 1M only through a `[1m]` variant, and access depends on the plan: on Max, Ultra, Team and Enterprise, Opus 4.6 1M is included; Sonnet 4.6 1M needs usage credits on every plan, and Pro needs usage credits for both. Pay-as-you-go API keys get full access.

On the Anthropic API a 1M-token request uses standard pricing with no premium above 200K — except **Haiku 5.5**, which costs 5x above a 100,000-token prompt ($0.10/$0.50 becomes $0.50/$2.50 per 1M tokens). Claude Code also checks those plan entitlements only when it talks to Anthropic directly; behind a gateway the `[1m]` options stay in `/model` and the gateway decides.

## Behind a relay: the window Claude Code assumes

Point `ANTHROPIC_BASE_URL` at a relay such as Poixe AI and Claude Code gives each model ID it recognises the same window it has on the Anthropic API. So `claude-sonnet-5-5`, `claude-opus-5-5`, `claude-haiku-5-5` and `claude-fable-5-2` get 1M by default, while `claude-opus-4-6` runs at 200K without `[1m]`. What Claude Code cannot do is detect a lower limit enforced upstream. If the gateway rejects requests above 200K, set `CLAUDE_CODE_AUTO_COMPACT_WINDOW=200000` in the environment that starts Claude Code, and the session compacts at that line.

Custom aliases are the other trap. An unrecognised model ID gets a warning — `Model "..." isn't recognized · context assumed to be 1m tokens` — and Claude Code manages the session to fit that guess. Fix it by mapping the alias in `modelOverrides` (for example `"claude-sonnet-5-5": "my-gateway-sonnet"`), appending `[1m]` if it really has 1M, or declaring the size with `CLAUDE_CODE_MAX_CONTEXT_TOKENS=400000`. For an unknown ID that carries `[1m]`, Claude Code assumes 1M; you need `CLAUDE_CODE_DISABLE_1M_CONTEXT=1` for a smaller declared window to apply.

Connecting Claude Code to Poixe is three variables (the Anthropic Messages base URL has no `/v1`):

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-5
```

Official USD list price and the platform's **8.0 折** (20% off), from the 2026-12-19 price snapshot:

| Model ID | Context | Official in / out per 1M | Billed at 8.0 折 |
|---|---|---|---|
| claude-haiku-5-5 | 1M (pricier >100K prompt) | $0.10 / $0.50 → $0.50 / $2.50 | $0.08 / $0.40 → $0.40 / $2.00 |
| claude-sonnet-5-5 | 1M | $2.00 / $10.00 | $1.60 / $8.00 |
| claude-opus-5-5 | 1M | $4.00 / $20.00 | $3.20 / $16.00 |
| claude-fable-5-2 | 1M | $8.00 / $40.00 | $6.40 / $32.00 |

On 2026-12-19 the platform listed 185 models, about 106 of them free to call, with a $5 minimum top-up. Note that a 1M window is a capacity limit, not a price plan: you pay per token for everything in the window, and prompt caching is what keeps long sessions affordable — a model switch invalidates the cache, and `/compact` costs a full pass over the conversation.

## The short version

1. Run `/context` to see what is actually filling the window; `/memory` edits the instruction files.
2. On native-1M models the default is `auto` at 400K (~367K compaction). Use `/autocompact 1M` only when the task needs it; the cost of long sessions rises with every token you keep.
3. Behind a relay: recognised Claude model IDs keep their real window; set `CLAUDE_CODE_AUTO_COMPACT_WINDOW` if the gateway enforces less, and `modelOverrides` or `CLAUDE_CODE_MAX_CONTEXT_TOKENS` for custom alias IDs.
4. After compaction, only paths of recently read files come back — re-read what matters, or compact with a focus.

## Sources

- Claude Code docs, Explore the context window — https://code.claude.com/docs/en/context-window
- Claude Code docs, Model configuration: extended context, auto-compaction, gateway windows — https://code.claude.com/docs/en/model-config#context-window-and-auto-compaction
- Claude Code docs, Error reference: context limit messages — https://code.claude.com/docs/en/errors#prompt-is-too-long
- Claude Code docs, Prompt caching — https://code.claude.com/docs/en/prompt-caching
- Poixe AI docs, Claude Code setup — https://docs.poixe.com/en/use-cases/code/claude-code
- Poixe AI pricing (discount and model list, checked 2026-12-19) — https://poixe.com/pricing
