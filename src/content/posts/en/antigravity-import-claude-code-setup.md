---
title: "Antigravity import from Claude Code: what /migrate-agent-settings copies, and the five things it leaves behind (December 2026)"
pubDatetime: 2026-12-23T05:12:00Z
modDatetime: 2026-12-23T05:12:00Z
description: "Google Antigravity can import your Claude Code setup in three clicks: MCP servers, skills, slash commands, subagents and the global CLAUDE.md land in one plugin at ~/.gemini/config/plugins/. Here is the exact mapping table, the CLI command for ~/.claude/plugins, and the five things that do not survive the move — workspace CLAUDE.md, auto memory, hooks/permissions, SSE MCP servers and rule files over 24 KB."
tags: [antigravity, claude-code, migration, ai-coding-agents]
draft: false
ogImage: "../../../assets/images/blog/antigravity-import-claude-code-setup-cover.png"
---

![Google Antigravity docs page "Migrate from Claude Code" with the three import entry points and the reversible-plugin callout](../../../assets/images/blog/antigravity-import-claude-code-setup-cover.png)

*Google's Antigravity docs page for the Claude Code migration, captured 23 December 2026. The whole import writes into one plugin folder and leaves `~/.claude/` untouched.*

If you have been running Claude Code for months, the annoying part of trying Google's Antigravity is not the new UI — it is that your MCP servers, skills, slash commands, subagents and that long `CLAUDE.md` all live in `~/.claude/`. Antigravity ships a built-in migration skill, `/migrate-agent-settings`, that reads those files and copies them into a plugin you own. The feature arrived with Antigravity App v2.30.0 on 9 November 2026, and the dedicated docs page (`antigravity.google/docs/migration/claude-code`) is the source for everything below.

## Three ways to start the import

Only the desktop Antigravity App runs the built-in skill — no terminal commands and no file copying:

1. **Home screen:** if you picked **Software Engineering** during onboarding, click **Bring over my setup from other Agentic Developer Tools** above the composer.
2. **Slash command:** type `/migrate-agent-settings` in any conversation.
3. **Plain English:** ask the agent "Import my setup from Claude Code into Antigravity."

Before writing anything, the agent scans your Claude Code paths (plus the open workspace's `.mcp.json`) and shows a summary grouped by category — including what it will skip and why. It says it never prints secret values such as API keys, tokens or `Authorization` headers into the chat. You then confirm which items to bring over and the name of the new plugin (default: `migrated-settings`).

The result is one folder at `~/.gemini/config/plugins/<plugin-name>/` containing `plugin.json`, `mcp_config.json`, `skills/`, `agents/` and `rules/`. Google's docs are explicit that the import is **reversible and non-destructive**: nothing under `~/.claude/` is edited or deleted, and turning the plugin off undoes the whole migration. One gotcha: if any imported MCP server declares `${VAR}` placeholders in a `variables` list, the plugin starts **disabled** — open the plugin page, fill in the values, then toggle it on.

## What actually gets copied

![Antigravity docs table mapping each Claude Code source path to its destination inside the imported plugin](../../../assets/images/blog/antigravity-import-claude-code-setup-2.png)

*The mapping table from Antigravity's migration docs, screenshot 23 December 2026.*

| Claude Code source | Destination in the plugin | Imported by |
|---|---|---|
| `~/.claude.json` (`mcpServers`) | `mcp_config.json` | Antigravity App |
| `<workspace>/.mcp.json` | `mcp_config.json` | Antigravity App |
| `~/.claude/skills/*/SKILL.md` | `skills/<skill>/SKILL.md` | Antigravity App |
| `~/.claude/commands/*.md` | `skills/<cmd>/SKILL.md` | Antigravity App |
| `~/.claude/agents/*.md` | `agents/<agent>.md` | Antigravity App |
| `~/.claude/CLAUDE.md` | `rules/claude.md` | Antigravity App |
| `~/.claude/plugins/` (optional) | `~/.gemini/config/plugins/<name>/` | Antigravity CLI |

The conversions are more than a file copy. Skills are copied whole, including `scripts/` and `references/`, and missing `name` / `description` frontmatter is filled in. Slash commands become skills named after the file, so `/my-cmd` still works, and `$ARGUMENTS` / `$1` placeholders are rewritten into natural-language instructions. Subagents keep their system prompt, gain `subagent: true`, and have Claude Code tool grants remapped — `Read`/`Glob`/`Grep` to `read_file`, `Edit`/`MultiEdit` to `edit_file`, `Bash` to `run_command` + `manage_task`, `WebSearch`/`WebFetch` to `search_web`. Name collisions with Antigravity's own servers or built-in agents (`self`, `browser`, `research`) get a `claude-` prefix.

Installed plugins are the exception: they need the CLI. `agy plugin import claude` imports enabled user-scope installs and top-level folders under `~/.claude/plugins/`, converts `plugin.json`, `commands/*.md` and `.mcp.json`, resolves `${CLAUDE_PLUGIN_ROOT}`, and translates supported hook events into `hooks.json`. Project-scope and local-scope installs are skipped on purpose, because an imported plugin applies to every workspace.

## The five things that do not come over

1. **Workspace `CLAUDE.md` and project `.claude/` folders.** Antigravity natively reads `AGENTS.md` and `GEMINI.md`; it ignores a workspace `CLAUDE.md`. Rename it to `AGENTS.md`, move workspace skills to `.agents/skills/` and subagents to `.agents/agents/`, and convert `.claude/rules/*.md` (`paths:`) to `.agents/rules/*.md` (`trigger: glob`).
2. **Auto memory.** `~/.claude/projects/*/memory/MEMORY.md` is not imported. Anything durable belongs in `AGENTS.md` or `.agents/rules/`.
3. **Hooks and permissions in `~/.claude/settings.json`.** Tool names and allow-list syntax differ; re-declare them in Antigravity's `hooks.json` and its `allow`/`ask`/`deny` permission rules.
4. **Legacy SSE MCP servers.** Entries using `"type": "sse"` or a bare `/sse` endpoint are flagged, not copied. Switch to the server's Streamable HTTP URL or bridge it with `npx -y mcp-remote <url>`.
5. **Rule files over 24 KB.** Antigravity rule files cap at 24 KB; an oversized `CLAUDE.md` is reported rather than silently truncated, so you have to split it.

Subagents also lose their `model` and `color` fields during conversion, which matters if your agents were pinned to a specific Claude model. And the muscle memory needs remapping: `/loop` becomes `/schedule` or `/automation`, `/batch` + `--worktree` become `/swarm` or `/run-workflow`, and the "keep going until it's done" loop is `/goal`.

## One thing migrations never move: the bill

Config files travel; your model access does not. The Antigravity App and IDE extensions run on a Google account and its Antigravity plan, while the `agy` CLI can run on a Gemini API key instead — set `modelProvider` to `gemini` in `~/.gemini/antigravity-cli/settings.json` and export `GEMINI_API_KEY`, with an optional `GOOGLE_GEMINI_BASE_URL` for a Gemini-compatible endpoint ([setup details](/blog/posts/en/antigravity-cli-api-key/)). That mode is Gemini-models-only; if you want a Claude model inside Antigravity, the App's partner models are the route, not a base-URL swap.

For reference, `GET https://api.poixe.com/v1/models` on 23 December 2026 returned 188 models across OpenAI-, Gemini- and Anthropic-compatible protocols at official list price × 0.8 with a $5 minimum top-up — useful if you keep Claude Code and Antigravity side by side and want one key for both. Reverting is one click in **Plugins → Installed**, or `agy plugin disable migrated-settings`.

## Sources

- Google Antigravity Docs, [Migrate from Claude Code](https://antigravity.google/docs/migration/claude-code) (read 2026-12-23)
- Google Antigravity, [Changelog — App v2.30.0, 9 November 2026](https://antigravity.google/changelog) (import feature entry; read 2026-12-23)
- Google Antigravity Docs, [Migration — Antigravity CLI](https://antigravity.google/docs/cli/gcli-migration) (read 2026-12-23)
- Poixe AI, `GET https://api.poixe.com/v1/models` and [Pricing](https://poixe.com/pricing) (checked 2026-12-23)
- Related on this blog: [Antigravity CLI API key](/blog/posts/en/antigravity-cli-api-key/), [Antigravity mobile app](/blog/posts/en/antigravity-mobile-app/)
