---
title: "Neovim 里用 Claude Code 和中转 API：claudecode.nvim、avante.nvim、codecompanion.nvim 怎么选（2026 年 12 月）"
pubDatetime: 2026-12-28T09:30:00Z
modDatetime: 2026-12-28T09:30:00Z
description: "在 Neovim 里同时用 Claude Code 和 OpenAI / Anthropic 兼容中转的三条路：coder/claudecode.nvim（3.2k star）直接驱动 claude CLI；avante.nvim（18.2k star）在 providers.claude 里改自定义端点；codecompanion.nvim（7k star）扩展 openai_compatible 适配器。附 api.poixe.com 配置片段。"
tags: [neovim, claude-code, coding-agents, configuration, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/neovim-claude-code-setup-cover.png"
---

![GitHub：coder/claudecode.nvim，3.2k star](../../../assets/images/blog/neovim-claude-code-setup-cover.png)

*GitHub 上的 `coder/claudecode.nvim`，2026-12-28 截：3.2k star、MIT、最新版本 v0.4.0。*

Anthropic 的 Claude Code IDE 集成只覆盖 VS Code 和 JetBrains，Neovim 用户靠社区插件。现在有三个做得比较认真的，思路各不相同，接中转时需要改的地方也不一样。下面三套配置都以 Poixe AI 的端点为例（Anthropic Messages 是 `https://api.poixe.com`，OpenAI 兼容是 `https://api.poixe.com/v1`），换成其它兼容网关改地址即可。

| 插件 | star（2026-12-28） | 协议 | 思路 |
|---|---|---|---|
| `coder/claudecode.nvim` | 3.2k | MIT | 通过 Claude Code 自己的 WebSocket MCP 协议驱动本地 `claude` CLI |
| `avante-corp/avante.nvim` | 18.2k | Apache-2.0 | 自带聊天界面和 agent 循环；provider 就是普通 API 端点，另支持 ACP agent |
| `olimorris/codecompanion.nvim` | 7.0k | Apache-2.0 | 纯 Lua 的聊天和内联助手，走 HTTP 适配器，也支持 ACP agent |

star 数是 2026 年 12 月 28 日从 GitHub API 查的。提醒一句：avante.nvim 搬家了，`yetone/avante.nvim` 现在会跳转到 `avante-corp/avante.nvim`。

## 路线一：claudecode.nvim —— 把 CLI 塞进编辑器

这个插件基本是 Claude Code 官方 IDE 协议的 Neovim 复刻：拉起 `claude` 终端进程，用和 VS Code 扩展一样的方式和它通信，所以 diff、`@` 引用、模型选择都和官方集成一致。它要求本机装了 Claude Code CLI——这既是前提也是关键点：**中转配置就是 CLI 的配置**。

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

因为插件拉起的是 CLI，接中转就是终端里那三个环境变量：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-6
```

从这个 shell 启动 Neovim，`:ClaudeCode` 就能读到。`:ClaudeCodeSelectModel` 里能看到 CLI 认识的模型；走中转时这份列表来自网关，缺模型先去查网关的 `/v1/models`。如果你是用本地安装器装 Claude Code（`~/.claude/local/claude`），用 `opts = { terminal_cmd = "~/.claude/local/claude" }` 指定路径。

## 路线二：avante.nvim —— 改一张 provider 表

Avante 更接近 Cursor 那种侧栏体验：自己的聊天 buffer、内联补全、改完能直接 apply。它的 `claude` provider 就是一个端点表，接中转只改两行——README 里给 Moonshot 的示例就是这个写法：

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

Key 从环境变量读：`ANTHROPIC_API_KEY`，或者只有 avante 会读的 `AVANTE_ANTHROPIC_API_KEY`。抄别人配置前注意两点。第一，avante 可以用 `auth_type = "subscription"` 登录 Claude Pro/Max 订阅，但 provider 源码注释写得很清楚：订阅请求走固定的 Anthropic 端点，不支持自定义端点、请求头、API Key 或代理——走中转就别开 subscription。第二，超时：主接口 `api.poixe.com` 有 Cloudflare 的 120 秒硬超时，长 agent 任务建议换 Poixe 的裸机副接口（如 `https://api-eu-central-1-dc8.poixe.com`），文档说它没有 120 秒限制、理论上限约 600 秒。

Avante 还支持 ACP（Agent Client Protocol），内置 `claude-code`、`codex` 等 agent，配在 `acp_providers` 里。那条路跑的是真正的 CLI，所以和路线一一样继承 `ANTHROPIC_BASE_URL`。

![GitHub：avante-corp/avante.nvim，18.2k star](../../../assets/images/blog/neovim-claude-code-setup-2.png)

*搬仓库之后的 `avante-corp/avante.nvim`：18.2k star，Apache-2.0（GitHub，2026-12-28）。*

## 路线三：codecompanion.nvim —— 扩展 openai_compatible 适配器

三个里最「Vim 原生」的一个：全是 Lua，模型调用走 HTTP 适配器，ACP 适配器则交给 Claude Code、Codex 这类 agent。内置适配器有 `anthropic`、`openai`（Responses API）、`openai_legacy`（Chat Completions）、`gemini`、`deepseek`、`kimi`、`mistral`、`openrouter`、`xai` 等。接中转的官方写法是扩展 `openai_compatible`：

```lua
require("codecompanion").setup({
  adapters = {
    http = {
      poixe = function()
        return require("codecompanion.adapters").extend("openai_compatible", {
          env = {
            url = "https://api.poixe.com",
            api_key = "POIXE_API_KEY",      -- 这里写环境变量名，不是 key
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

这样就有了标准 OpenAI 兼容的调用能力：Chat Completions、内联补全、工具调用都能用，网关 28 日返回的 188 个模型 ID 随便填，从 `deepseek-v4-flash` 到 `claude-sonnet-5-6` 都行。如果你想要的是 Claude Code 那套 agent 循环（改文件、跑 shell、权限控制），那就改用 CodeCompanion 的 ACP 适配器：按它的文档说法，HTTP 适配器每次把整段对话重发一遍，ACP agent 自己维护状态，CodeCompanion 只发新消息。

## 怎么选

- **已经在用 Claude Code，只想要 Neovim 里的 diff** → `claudecode.nvim`。环境变量和 CLI 设置就是全部配置。
- **想要聊天侧栏、跨厂商快速换模型** → `avante.nvim`。注意 `auth_type` 保持 `api_key`，长任务躲开 120 秒超时。
- **常驻 Lua 生态，要内联改写或同时挂多个适配器** → `codecompanion.nvim`。注意它的 `url` 和 `chat_url` 是分开的：`https://api.poixe.com` 加 `/v1/chat/completions`。

网关这边：Poixe AI 按官方价 8 折计费，$5 起充；Anthropic Messages 入口是 `https://api.poixe.com`（不带 `/v1`），这点容易记混——avante 的 `claude` provider 只填域名，CodeCompanion 要把域名和路径分成两个字段。

## 参考来源

- [coder/claudecode.nvim](https://github.com/coder/claudecode.nvim)：README、安装、依赖（Claude Code CLI）、本地安装 `terminal_cmd`；star 数 3,196，GitHub API 2026-12-28
- [avante-corp/avante.nvim](https://github.com/avante-corp/avante.nvim)：README 的 provider 配置、`AVANTE_ANTHROPIC_API_KEY`、ACP 支持；`lua/avante/providers/claude.lua` 的订阅端点说明；star 数 18,229，GitHub API 2026-12-28
- [olimorris/codecompanion.nvim](https://github.com/olimorris/codecompanion.nvim)：`doc/configuration/adapters-http.md`（内置适配器、`openai_compatible` 扩展）、`doc/agent-client-protocol.md`；star 数 7,000，GitHub API 2026-12-28
- [Poixe AI — Claude Code 接入](https://docs.poixe.com/cn/use-cases/code/claude-code)、[Base URL](https://docs.poixe.com/cn/api-reference/introduction/base-url)（120 秒 CDN 超时、裸机副接口）、`https://api.poixe.com/v1/models`（188 个 ID），2026-12-28 核对
