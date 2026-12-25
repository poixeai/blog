---
title: "Claude Code plugins: install from the plugin marketplace with /plugin (2026)"
pubDatetime: 2026-12-25T01:10:00Z
modDatetime: 2026-12-25T01:10:00Z
description: "A Claude Code plugin is a folder of skills, agents, hooks and MCP servers installed as one unit. Here is how /plugin install works, where the files land, what the marketplace tier names mean, and how much context every enabled plugin quietly adds per turn."
tags: [claude-code, plugins, mcp, api-tips]
draft: false
ogImage: "../../../assets/images/blog/claude-code-plugins-cover.png"
---

![Claude Marketplace plugins catalog, 2,362 plugins listed, December 2026](../../../assets/images/blog/claude-code-plugins-cover.png)

*claude.com/marketplace/plugins on 25 December 2026: 2,362 plugins listed in the web catalog. Note that this site is not a marketplace you add with `/plugin marketplace add` — see below.*

Claude Code has shipped long enough that "install a plugin" now means two different things depending on who you ask: a folder of skills, agents and MCP servers that you load into a terminal session, or a connector card on claude.com. Only the first one is a **Claude Code plugin**. The docs are clear about the split, and mixing them up is the most common reason a new user ends up staring at `Plugin "x" not found in any marketplace`.

Here is the short path to a working plugin, the exact commands, and the one cost line nobody mentions before you install ten of them.

## What a plugin actually is

A plugin is a directory with a manifest at `.claude-plugin/plugin.json` plus any mix of components:

- **Skills** — `SKILL.md` instructions Claude loads when relevant, and you can also invoke as `/my-plugin:review`
- **Agents** — subagent definitions Claude can delegate to
- **Hooks** — shell commands on lifecycle events, such as after every edit
- **MCP servers** — tool servers Claude Code connects to while the plugin is enabled
- **Monitors and mods** — background commands and JavaScript that run inside Claude Code (a plugin with a mod is called a mod)

The manifest needs one required field, `name`, which also becomes the namespace prefix on every command (`/my-plugin:review`), so two plugins can both ship a `review` skill without colliding. `description`, `version` and `author` are optional.

If you only need one skill for yourself, keep it in `~/.claude/skills/` — no plugin required. A plugin is the packaging layer: it exists so the same setup can be shared across repos, installed once on three machines, or published with version numbers.

## Install a plugin: three commands that cover most cases

Claude Code adds Anthropic's official marketplace (`claude-plugins-official`) automatically the first time you start an interactive terminal session, so the fastest install needs no setup:

```bash
# inside a Claude Code session; user scope, no confirmation dialog (v2.1.339+)
/plugin install commit-commands@claude-plugins-official
```

If you would rather see what you are about to install and pick a scope, drop the `@marketplace` suffix:

```bash
/plugin install commit-commands
```

That opens the details pane in the `/plugin` panel, where you can read the **Will install** list (commands, agents, skills, hooks, MCP and LSP servers) and any context estimate before confirming.

For any marketplace that is not Anthropic's, add the catalog first. The source can be a GitHub `owner/repo`, a git URL, a local directory, or a hosted `marketplace.json`:

```bash
/plugin marketplace add anthropics/claude-plugins-official
/plugin marketplace add your-org/plugins#v1.2.0      # pin a tag
/plugin marketplace add ./my-marketplace             # local path, needs ./ or ../
/plugin marketplace add https://example.com/marketplace.json
```

Then install by name, or combine the two steps (`/plugin install deploy-helper --marketplace your-org/plugins`, v2.1.275+ in a session, v2.1.292+ from a shell). Since v2.1.337 you can also install straight from a git address with `/plugin install your-org/deploy-helper`.

Everything above has a script-friendly shell twin: `claude plugin marketplace add`, `claude plugin install formatter@your-org --scope project`, `claude plugin list`, `claude plugin enable|disable|uninstall`, `claude plugin details <name>`. Non-interactive runs (`claude -p`) do not have `/plugin` at all — Claude replies `/plugin isn't available in this environment` — but plugins you already installed still load, and `claude plugin` works fine from a setup script.

## Scopes, and where the files land

Three install scopes, in increasing precedence: **user** (every project on this machine), **project** (`.claude/settings.json`, committed), **local** (this repo, only you). Local beats project, project beats user.

Project scope is the one people get wrong. Committing the entry turns the plugin on for collaborators, it does **not** download anything to their machines — each of them still runs `claude plugin install <name>@<marketplace> --scope project` once per clone. Until they do, the session reports the plugin as enabled in project settings but not installed.

What Claude Code fetched lives under `~/.claude/plugins/`, with the installed copies in `~/.claude/plugins/cache/<marketplace>/<plugin>/<version>/`. Cloud sessions (including claude.ai/code) do not load your local plugins; add them at claude.ai/customize/plugins instead, and they come back to the terminal as `<name>@synced`. Plugins installed on your machine do not travel the other way.

![The anthropics/claude-plugins-official repository, 50.6k stars, 5.4k forks, Apache-2.0](../../../assets/images/blog/claude-code-plugins-2.png)

*`anthropics/claude-plugins-official`, checked 25 December 2026: 50.6k stars, 5.4k forks, 5,085 commits. Its README now says third-party submissions moved to claude.ai/directory/manage and `marketplace.json` is being reduced to Anthropic's own plugins.*

## Marketplace names are tiered — and that matters

Claude Code decides how much to trust a marketplace partly from its name. **Official** names (`claude-plugins-official`, `claude-code-marketplace`, `claude-code-plugins`, `anthropic-plugins`, `agent-skills`, `knowledge-work-plugins`, `claude-for-legal`, and a few more) and **community** names (`claude-community`, `claude-plugins-community`, `healthcare`) are only accepted from `github.com/anthropics/` repositories. If a marketplace uses one of those names from another source, Claude Code stops loading it and everything you installed from it, with the error `Marketplace is registered from an untrusted source`. Everything else is third-party by definition, including your own org's.

Two names are on the way out. `claude-community` is deprecated, and the older `claude-code-plugins` marketplace in `anthropics/claude-code` is deprecated too — the only tasks left are `ralph-wiggum` (renamed `ralph-loop`, install `ralph-loop@claude-plugins-official`) and removing the retired `claude-opus-4-5-migration` plugin. Any tutorial still telling you to run `/plugin marketplace add anthropics/claude-code` is out of date.

Also worth untangling: claude.com/marketplace is the website where you browse plugins, connectors and partners. Docs call that "Claude Marketplace", and explicitly say it is *not* a marketplace you add with `/plugin marketplace add`. The 2,362 plugins in the screenshot above are that web catalog, not a count of Claude Code marketplaces.

## The hidden cost: an enabled plugin is in every turn's context

The detail that turns a tidy install into a real bill: for every skill, agent and command a plugin adds that Claude can invoke on its own, the **name and description are in Claude's context on every turn**, in every session where the plugin is enabled — even the sessions where nothing from it runs. Full skill text loads only when used, but those headlines are always there, and they count toward your usage and consume window space.

For official-marketplace plugins the details pane shows two estimates: **Every turn** and **When invoked**. Anthropic lists plugins to reduce token usage and ships a **Not used recently** group in the Installed tab; `/doctor` flags unused plugins, and `/usage` attributes usage by skill and subagent.

Do the arithmetic on a ten-plugin setup: ten plugins with about 800 tokens of always-on descriptions is 8,000 tokens per turn. At 60 turns a day that is 480,000 extra input tokens per day. On `claude-sonnet-5-6` at list price ($2/M input) that is about $0.96 a day, or $0.77 at the 0.8× rate Poixe AI charges ($1.60/M input); if prompt caching is warm the same volume at the cached rate ($0.08/M) costs under $0.04. On `claude-opus-5-6` at list ($4/M) the same 480k is $1.92, vs $1.54 at Poixe's 0.8× ($3.20/M). Either way, the fix is to disable what you are not using, not to avoid plugins.

| Model | List in / out | Poixe 0.8× in / out | Cached input |
|---|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |
| `claude-sonnet-5-6` | $2 / $10 | $1.60 / $8 | $0.08 |
| `claude-opus-5-6` | $4 / $20 | $3.20 / $16 | $0.16 |

Prices verified against Poixe's `price_v2` feed on 25 December 2026; list prices and the 0.8× level are the same numbers the official Anthropic price table shows.

## Security: a plugin runs as you

Anthropic's own warning in the install pane says it plainly: plugins can run code on your computer with access to your files and shell, and Anthropic does not control the MCP servers or other software they bundle. Hooks, monitors and MCP/LSP servers run outside the sandbox, with your full user privileges; your permission rules govern Claude's tool calls, not the plugin's own processes. Installing also enables the plugin unless its manifest sets `defaultEnabled: false`.

Before installing something from a third-party marketplace: run `claude plugin marketplace list` to see where each catalog came from, read `hooks/hooks.json`, `.mcp.json` and `bin/` in the plugin's directory, then `claude --plugin-dir <dir> plugin details <name>` to print the component inventory without starting a session. Removing one is `claude plugin uninstall <plugin> --scope <scope>`, with `--prune` to clean up auto-installed dependencies; cached files stay on disk for at least 14 days before a background sweep removes them.

## Errors you will actually hit

- `Marketplace "claude-plugins-official" not found` — normal on a fresh machine before any interactive session, or when `CLAUDE_CODE_DISABLE_OFFICIAL_MARKETPLACE_AUTOINSTALL` is set. Add it by hand.
- `Plugin "<name>" not found in any marketplace` — the name isn't in any catalog you've added; check spelling and whether you added the third-party marketplace.
- `Plugin '<name>@<marketplace>' is already installed globally` — installed at user scope already; use `--scope local` or uninstall first.
- `Marketplace "<name>" is registered from an untrusted source` — a reserved official/community name from a non-`anthropics` repo. Remove it; don't rename your way around it.
- `/plugin isn't available in this environment` — you're in `claude -p`, the SDK, or JetBrains. Use `claude plugin` commands instead.

To send a request through Poixe AI, set `ANTHROPIC_BASE_URL=https://api.poixe.com` (no `/v1` on the Anthropic endpoint) plus a key from poixe.com; the same key works on the OpenAI-compatible endpoint at `https://api.poixe.com/v1`, top-ups start at $5, and all models bill at 0.8× official list.

## Sources

- Anthropic, Plugins overview, install & manage, security and trust, Anthropic's marketplaces, plugin costs (checked 2026-12-25): https://code.claude.com/docs/en/plugins/overview · https://code.claude.com/docs/en/plugins/install · https://code.claude.com/docs/en/plugins/security · https://code.claude.com/docs/en/plugins/anthropic-marketplaces · https://code.claude.com/docs/en/plugins/measure
- Anthropic, Create a plugin and Extend Claude Code (plugins vs skills vs MCP): https://code.claude.com/docs/en/plugins/create · https://code.claude.com/docs/en/features-overview
- Claude Marketplace web catalog and the 2,362-plugin count, checked 2026-12-25: https://claude.com/marketplace/plugins
- `anthropics/claude-plugins-official` repository (stars, forks, license, README), checked 2026-12-25: https://github.com/anthropics/claude-plugins-official
- Poixe AI pricing feed `price_v2` (0.8× level) and model list, checked 2026-12-25: https://poixe.com/pricing · https://docs.poixe.com
