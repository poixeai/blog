---
title: "Neovim + Claude Code and a relay: claudecode.nvim, avante.nvim or codecompanion.nvim (December 2026)"
pubDatetime: 2026-12-28T09:30:00Z
modDatetime: 2026-12-28T09:30:00Z
description: "Three working routes to Claude Code and an OpenAI- or Anthropic-compatible relay inside Neovim: coder/claudecode.nvim (3.2k stars) drives the claude CLI, avante.nvim (18.2k stars) takes a custom endpoint in providers.claude, and codecompanion.nvim (7k stars) extends the openai_compatible adapter. Config snippets for api.poixe.com."
tags: [neovim, claude-code, coding-agents, configuration, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/neovim-claude-code-setup-cover.png"
---

![GitHub: coder/claudecode.nvim, 3.2k stars](../../../assets/images/blog/neovim-claude-code-setup-cover.png)

*`coder/claudecode.nvim` on GitHub, captured 2026-12-28: 3.2k stars, MIT, latest release v0.4.0.*

Anthropic's Claude Code IDE integrations target VS Code and JetBrains. Neovim users rely on community plugins, and there are now three serious ones — each solving the problem differently, and each needing a different piece of configuration to point at a relay instead of the vendor API. All three work with Poixe AI's endpoints (`https://api.poixe.com` for Anthropic Messages, `https://api.poixe.com/v1` for OpenAI-compatible calls); the snippets below use that gateway, but the same keys apply to any compatible endpoint.

| Plugin | Stars (2026-12-28) | License | Approach |
|---|---|---|---|
| `coder/claudecode.nvim` | 3.2k | MIT | IDE integration that drives the local `claude` CLI over Claude Code's WebSocket MCP protocol |
| `avante-corp/avante.nvim` | 18.2k | Apache-2.0 | Own chat UI and agent loop; providers are plain API endpoints, plus ACP agents |
| `olimorris/codecompanion.nvim` | 7.0k | Apache-2.0 | Lua-native chat and inline assistant over HTTP adapters, plus ACP agents |

Star counts come from the GitHub API on 28 December 2026. Note that avante.nvim has moved: `yetone/avante.nvim` now redirects to `avante-corp/avante.nvim`.

## Route 1: claudecode.nvim — the CLI, inside the editor

This plugin is a Neovim re-implementation of Claude Code's own IDE protocol: it spawns the `claude` CLI as a terminal process and connects to it the same way the VS Code extension does, so diffs, `@`-mentions and model selection behave like the official integration. It requires the Claude Code CLI to be installed — that is the whole point, and also the catch: your relay configuration is the CLI's configuration.

```lua
{
  "coder/claudecode.nvim",
  dependencies = { "folke/snacks.nvim" },
  config = true,
  cmd = { "ClaudeCode", "ClaudeCodeFocus", "ClaudeCodeSelectModel", "ClaudeCodeAdd", "ClaudeCodeSend" },
  keys = {
    { "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "Toggle Claude" },
    { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Select Claude model" },
    { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add current buffer" },
    { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Send to Claude" },
  },
}
```

Because the plugin launches the CLI, pointing it at a relay is the same three environment variables you would use in a terminal:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-6
```

Start Neovim from that shell, and `:ClaudeCode` picks the settings up. `:ClaudeCodeSelectModel` shows whatever the CLI knows about; on a relay that list comes from the endpoint, so if a model ID is missing, check the gateway's `/v1/models` first. If you installed Claude Code with its local installer (`~/.claude/local/claude`), pass the path explicitly with `opts = { terminal_cmd = "~/.claude/local/claude" }`.

## Route 2: avante.nvim — a provider table you edit

Avante is closer to a Cursor-style sidebar: its own chat buffer, inline suggestions and an edit-apply flow. The `claude` provider is an ordinary endpoint in a table, so a relay is a two-line change — the README's own example does exactly this for Moonshot:

```lua
require("avante").setup({
  provider = "claude",
  providers = {
    claude = {
      endpoint = "https://api.poixe.com",
      model = "claude-sonnet-5-6",
      extra_request_body = { max_tokens = 20480 },
    },
  },
})
```

The API key comes from the environment: `ANTHROPIC_API_KEY`, or the scoped `AVANTE_ANTHROPIC_API_KEY` which only avante reads. Two things to know before you copy a config from a blog post. First, avante can log into a Claude Pro/Max subscription with `auth_type = "subscription"`, but the provider's source comments say subscription requests use a fixed Anthropic endpoint and do not support custom endpoints, headers, API keys or proxies — so leave `auth_type` on `api_key` for a relay. Second, timeouts: on the main `api.poixe.com` endpoint Cloudflare enforces a 120-second ceiling, so for long agent runs on avante use one of Poixe's direct endpoints (for example `https://api-eu-central-1-dc8.poixe.com`), which the docs describe as having no 120-second timeout and a ~600-second ceiling.

Avante also speaks ACP (Agent Client Protocol) with built-in providers such as `claude-code` and `codex`, configured under `acp_providers`. That route runs the actual CLI, so it inherits `ANTHROPIC_BASE_URL` the same way route 1 does.

![GitHub: avante-corp/avante.nvim, 18.2k stars](../../../assets/images/blog/neovim-claude-code-setup-2.png)

*`avante-corp/avante.nvim` after the repository move: 18.2k stars, Apache-2.0 (GitHub, 2026-12-28).*

## Route 3: codecompanion.nvim — extend the openai_compatible adapter

CodeCompanion is the most "Vim-native" of the three: everything is Lua, HTTP adapters handle the model calls, and ACP adapters hand off to agents like Claude Code or Codex. Its built-in adapter list includes `anthropic`, `openai` (Responses API), `openai_legacy` (Chat Completions), `gemini`, `deepseek`, `kimi`, `mistral`, `openrouter` and `xai`. For a relay, the documented path is to extend `openai_compatible`:

```lua
require("codecompanion").setup({
  adapters = {
    http = {
      poixe = function()
        return require("codecompanion.adapters").extend("openai_compatible", {
          env = {
            url = "https://api.poixe.com",
            api_key = "POIXE_API_KEY",      -- name of the env var, not the key
            chat_url = "/v1/chat/completions",
          },
          schema = { model = { default = "deepseek-v4-flash" } },
        })
      end,
    },
  },
  interactions = { chat = { adapter = "poixe" }, inline = { adapter = "poixe" } },
})
```

That gives you the plain OpenAI-compatible shapes — Chat Completions with chat, inline suggestions and tool calls — and any of the 188 model IDs the gateway returned on 28 December will work, from `deepseek-v4-flash` to `claude-sonnet-5-6`. If you would rather keep Claude Code's agent loop (file edits, shell tool, permissions), configure CodeCompanion's ACP adapter for it instead: as its docs put it, HTTP adapters send the whole conversation each time, ACP agents hold the state and CodeCompanion only sends new messages.

## Which one to pick

- **You already run Claude Code and want diffs in Neovim** → `claudecode.nvim`. Least new configuration, because your shell env and CLI settings are the config.
- **You want a chat sidebar and quick model switching across vendors** → `avante.nvim`. Keep `auth_type` on `api_key` and watch the 120-second timeout on long runs.
- **You live in Lua and want inline edits, tool calls or multiple adapters side by side** → `codecompanion.nvim`. Note its `url` and `chat_url` split: `https://api.poixe.com` plus `/v1/chat/completions`.

For the gateway side: Poixe AI bills list prices at 8 折 (0.8× list, 20% off), tops up from $5, and exposes Anthropic Messages at `https://api.poixe.com` without `/v1` — worth remembering, because avante's `claude` provider expects the host alone, whereas CodeCompanion wants the host and the path in two fields.

## Sources

- [coder/claudecode.nvim](https://github.com/coder/claudecode.nvim) — README, installation, requirements (Claude Code CLI), local install `terminal_cmd`; 3,196 stars via GitHub API 2026-12-28
- [avante-corp/avante.nvim](https://github.com/avante-corp/avante.nvim) — README provider configuration, `AVANTE_ANTHROPIC_API_KEY`, ACP support; `lua/avante/providers/claude.lua` on subscription endpoints; 18,229 stars via GitHub API 2026-12-28
- [olimorris/codecompanion.nvim](https://github.com/olimorris/codecompanion.nvim) — `doc/configuration/adapters-http.md` (built-in adapters, `openai_compatible` extension) and `doc/agent-client-protocol.md`; 7,000 stars via GitHub API 2026-12-28
- [Poixe AI — Claude Code setup](https://docs.poixe.com/cn/use-cases/code/claude-code), [Base URL](https://docs.poixe.com/cn/api-reference/introduction/base-url) (120s CDN timeout, direct endpoints), and `https://api.poixe.com/v1/models` (188 IDs), queried 2026-12-28
