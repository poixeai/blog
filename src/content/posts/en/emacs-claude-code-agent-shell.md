---
title: "Claude Code in Emacs: agent-shell, claude-code-ide.el or claude-code.el (2026)"
pubDatetime: 2026-12-28T10:13:00Z
modDatetime: 2026-12-28T10:13:00Z
description: "Three ways to keep Claude Code inside Emacs — an ACP client that also runs Codex, Gemini CLI and 20+ other agents, an MCP bridge that acts like the VS Code extension, and a plain CLI wrapper — plus a gptel backend for chat through an OpenAI-compatible relay."
tags: [emacs, claude-code, coding-agents, setup]
draft: false
ogImage: "../../../assets/images/blog/emacs-claude-code-agent-shell-cover.png"
---

![GitHub repository page for xenodium/agent-shell, 2.2k stars, GPL-3.0, description "Brings your favorite AI agents to Emacs"](../../../assets/images/blog/emacs-claude-code-agent-shell-cover.png)

*Screenshot of github.com/xenodium/agent-shell, captured 2026-12-28: 2.2k stars, GPL-3.0, last commit hours earlier. The repo's README says it works with 27 agents over ACP.*

Emacs users have three real options for Claude Code, and they are not three implementations of the same idea. One speaks ACP and treats Claude Code as just another agent; one reimplements the IDE protocol the VS Code extension uses; one wraps the terminal CLI. Which one you want depends on whether you care about multi-agent support, editor-aware tools, or simply staying in your buffer.

| Package | Stars (2026-12-28) | Approach | Last push |
| --- | --- | --- | --- |
| `xenodium/agent-shell` | 2.2k | ACP client (Agent Client Protocol) | 2026-12-27 |
| `manzaltu/claude-code-ide.el` | 1.7k | MCP bridge + embedded terminal | 2026-11-20 |
| `stevemolitor/claude-code.el` | 748 | Wrapper around the Claude Code CLI | 2026-04-30 |
| `karthink/gptel` | 3.6k | Plain chat, not an agent | 2026-12-22 |

All four are GPL-3.0 except `claude-code.el`, which is Apache-2.0.

## agent-shell: ACP, so the same buffer runs Claude, Codex or Gemini CLI

`agent-shell` is the most active of the three right now (commit "Bumping version" the same day as this post). It talks ACP, the Agent Client Protocol, through `xenodium/acp.el`; the README lists 27 supported agents including Claude Agent, Codex, Gemini CLI, Grok Build, Cursor CLI, Goose, Qwen Code, Kimi Code CLI, Mistral Vibe and opencode.

For Claude it needs the ACP adapter installed globally, not just the CLI:

```bash
npm install -g @agentclientprotocol/claude-agent-acp
which claude-agent-acp   # must be on PATH
```

Authentication is a separate variable, so you can use a subscription login, an API key, or a `claude setup-token` OAuth token:

```elisp
(setq agent-shell-anthropic-authentication
      (agent-shell-anthropic-make-authentication :api-key "sk-..."))
```

Pointing it at a third-party relay is documented in the README as an environment variable block. That is the cleanest part of the setup: `agent-shell-make-environment-variables` takes key/value pairs, and the agent process otherwise starts with a minimal environment, so `PATH` is not inherited unless you ask for it.

```elisp
(setq agent-shell-anthropic-claude-environment
      (agent-shell-make-environment-variables
       :inherit-env t
       :load-env "~/.env"
       "ANTHROPIC_BASE_URL" "https://api.poixe.com"
       "ANTHROPIC_MODEL" "claude-sonnet-5-6"
       "ANTHROPIC_SMALL_FAST_MODEL" "claude-haiku-5-5"))
```

The base URL is the bare host — Anthropic Messages clients don't add `/v1` in front of the host, the client appends `/v1/messages`. Values can also be functions, which is how the README suggests pulling keys from `auth-source-pass`; if a function returns nil, the variable is dropped and you get a warning in the shell buffer.

## claude-code-ide.el: the VS Code extension's job, done over MCP

`claude-code-ide.el` is a different bet. It creates a bidirectional WebSocket bridge using MCP, so Claude sees editor state the way it does inside VS Code: the active file, the region you selected, diagnostics, diffs, project info. It runs the CLI in an embedded `vterm`, `eat` or `ghostel` terminal and exposes Emacs itself as a tool server — arbitrary Elisp functions can be handed to Claude as MCP tools after `claude-code-ide-emacs-tools-setup`.

The interface is a transient menu on `M-x claude-code-ide-menu`: send a prompt, continue or resume a conversation, list sessions, switch buffers, insert the selected text at the mentioned region, toggle the Claude windows. Each project can run multiple instances, each with its own MCP server, so context is shared per project but actions target one instance.

Because it wraps the real CLI, the relay setup is the same as a normal Claude Code install: `ANTHROPIC_BASE_URL` and key in your shell or in the CLI's own settings, since the child process inherits them.

![GitHub repository page for manzaltu/claude-code-ide.el, 1.7k stars, GPL-3.0, "Claude Code IDE integration for Emacs"](../../../assets/images/blog/emacs-claude-code-agent-shell-2.png)

*Screenshot of github.com/manzaltu/claude-code-ide.el, captured 2026-12-28: 1.7k stars, 59 open issues, 14 contributors. The README describes MCP tools for file operations, editor state and Emacs commands.*

## claude-code.el: a native-feeling CLI wrapper

`stevemolitor/claude-code.el` (748 stars) sits closest to what people imagine by "Claude Code in Emacs": a transient menu, mode cycling between default, auto-accept edits and plan, resume and fork conversations, read-only mode for copying text, flycheck/flymake error fixing, `yank-media` to paste an image as an `@path` reference, notifications when Claude finishes. It requires Emacs 30.0 or higher plus `transient` and `inheritenv`, and it is optional to add Monet for IDE integration.

The caveat is maintenance: the last push to `main` was 2026-04-30. Nothing stops it from working — it drives the CLI that updates itself — but if you want the ACP or IDE-protocol features that landed this month, this is not where they land.

## And gptel, if you only want chat

None of the above replaces `gptel` for quick "explain this function" questions without spinning up an agent session. It registers an OpenAI-compatible backend with `gptel-make-openai`, which is exactly what a relay exposes:

```elisp
(gptel-make-openai "Poixe"
  :host "api.poixe.com"
  :endpoint "/v1/chat/completions"
  :key (gptel-api-key-from-environment)
  :stream t
  :models '("claude-sonnet-5-6" "deepseek-v4-flash" "gpt-6.2-sol"))
```

Model names must match the IDs returned by `GET /v1/models` exactly — Poixe uses hyphens where Anthropic's own docs write dots (`claude-sonnet-5-6`, not `claude-sonnet-5.6`). On 2026-12-28 that endpoint listed 188 IDs. Poixe bills listed models at 8 折 (20% under vendor list) from a prepaid balance, $5 minimum top-up, and its main endpoint has a 120-second Cloudflare timeout, so long agentic turns are better aimed at the bare-metal hosts (`api-eu-central-1-dc8.poixe.com`).

## Which one

Pick `agent-shell` if you switch between agents or want the package that is being worked on daily. Pick `claude-code-ide.el` if you want Claude to know about your selection, diagnostics and project from inside Emacs. Pick `claude-code.el` if you want the CLI's own UI with Emacs keybindings and don't need the newer protocols. Add `gptel` regardless; it costs nothing extra and it is the only one of the four that isn't an agent at all.

## Sources

- xenodium/agent-shell README (ACP, 27 agents, Anthropic auth and env config): https://github.com/xenodium/agent-shell
- manzaltu/claude-code-ide.el README (MCP bridge, commands): https://github.com/manzaltu/claude-code-ide.el
- stevemolitor/claude-code.el README (features, Emacs 30 requirement): https://github.com/stevemolitor/claude-code.el
- karthink/gptel README (OpenAI-compatible backends): https://github.com/karthink/gptel
- Poixe AI docs — Base URL: https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI model list and pricing: https://api.poixe.com/v1/models · https://poixe.com/pricing
