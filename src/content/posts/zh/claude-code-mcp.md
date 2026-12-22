---
title: "Claude Code 接入 MCP 教程（2026）：claude mcp add、三种作用域、.mcp.json 与连不上的排查"
pubDatetime: 2026-12-22T02:10:00Z
modDatetime: 2026-12-22T02:10:00Z
description: "Claude Code 配置 MCP 服务器：claude mcp add 的 HTTP、SSE、stdio、WebSocket 四种写法，local/project/user 三种作用域，.mcp.json 里哪些变量会被当成空值，以及 Failed to connect、Pending approval、401、中转网关下 400 defer_loading 的排查办法。"
tags: [claude-code, mcp, setup, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-mcp-cover.png"
---

![Claude Code 文档页：Connect Claude Code to tools via MCP](../../../assets/images/blog/claude-code-mcp-cover.png)

*Anthropic 的 Claude Code MCP 参考文档（code.claude.com/docs/en/mcp），2026-12-22 截图。*

Claude Code 配 MCP 服务器最短路径就两条命令加一个检查：

```bash
# 远程 HTTP 服务器
claude mcp add --transport http notion https://mcp.notion.com/mcp

# 本地 stdio 服务器（-- 后面的都原样传给服务器命令）
claude mcp add --env AIRTABLE_API_KEY=*** --transport stdio airtable -- npx -y airtable-mcp-server
```

然后在 Claude Code 里输入 `/mcp`（或终端里 `claude mcp list`），看那一行是不是 `✔ Connected`。如果是 `✘ Failed to connect`，用 `claude mcp get <名字>` 看 `Issue:` 行里服务器返回的错误（通常是 401、404 之类的 HTTP 状态码）。以下内容按 **2026 年 12 月 22 日** 的官方文档（Claude Code 最新版 v2.1.354，12 月 21 日发布）整理。

## 四种添加方式

| 传输方式 | 命令 | 注意 |
|---|---|---|
| 远程 HTTP | `claude mcp add --transport http <名字> <url>` | 远程服务器首选，支持 OAuth 和 `--header` |
| 远程 SSE | `claude mcp add --transport sse <名字> <url>` | 已弃用。用 `--transport http` 时，v2.1.265 以上会自动回退到 SSE |
| 本地 stdio | `claude mcp add <名字> -- npx -y <包名>` | 命令整段放在 `--` 后面，否则 `-y`、`--port` 会被 Claude Code 自己吃掉 |
| WebSocket | `claude mcp add-json <名字> '{"type":"ws","url":"wss://..."}'` | 只能写 `.mcp.json` 或用 `add-json`，`--transport` 不认 `ws` |

从别的客户端（Claude Desktop、Cursor）抄来的配置也能对上号：看到 URL 就用 `--transport http`；看到 `npx`/`uvx` 命令就写成 stdio；看到 `mcpServers` 的 JSON 块，就把里面那一层对象（不要带 `mcpServers` 外壳）交给 `claude mcp add-json`。

## local、project、user 三种作用域

![Claude Code 文档里的 MCP 三种作用域表格](../../../assets/images/blog/claude-code-mcp-2.png)

*同一文档页里的作用域对照表。*

| 作用域 | 在哪些项目生效 | 是否随仓库共享 | 存在哪里 |
|---|---|---|---|
| local（默认） | 仅当前项目 | 否 | `~/.claude.json` 里该项目的路径下 |
| project | 仅当前项目 | 是，可提交到 git | 项目根目录 `.mcp.json` |
| user | 你的所有项目 | 否 | `~/.claude.json` |

优先级是 **local → project → user → 插件自带的服务器 → claude.ai 连接器**，同名时整条配置取最高的那个，不会跨作用域合并字段。一个容易混的点：MCP 的 local 作用域存在 `~/.claude.json`，而普通 local 设置存在 `.claude/settings.local.json`，不是同一个文件。

project 作用域是给团队共享用的，所以 Claude Code 从仓库加载 `.mcp.json` 前会弹窗让你批准。在没信任过的工作区里，仓库里提交的 `enabledMcpjsonServers` 不生效，状态会停在 `⏸ Pending approval`——在该目录跑一次 `claude`、通过工作区信任并批准即可。`claude -p`、Agent SDK 这类无人值守会话没法弹窗，会直接加载 project 服务器；想只加载指定的服务器，用 `--strict-mcp-config` 配合 `--mcp-config`。

## 不会泄露 Key 的 .mcp.json

```json
{
  "mcpServers": {
    "api-server": {
      "type": "http",
      "url": "${API_BASE_URL:-https://api.example.com}/mcp",
      "headers": { "Authorization": "Bearer ${API_KEY}" }
    }
  }
}
```

`${VAR}` 和 `${VAR:-默认值}` 在 `command`、`args`、`env`、`url`、`headers` 里都会展开。两个坑：

- **远程服务器读不到 Claude Code 自己的凭据变量。** 远程 `url` 或 `headers` 里写 `ANTHROPIC_API_KEY`、`ANTHROPIC_AUTH_TOKEN`、`AWS_BEARER_TOKEN_BEDROCK`、`HTTPS_PROXY`、`NPM_TOKEN` 等名字时，Claude Code 按空值处理，`Bearer ${ANTHROPIC_AUTH_TOKEN}` 发出去就是 `Bearer `，服务器自然回 401。把值复制到自己命名的变量（比如 `MCP_TOKEN`）再引用。`ANTHROPIC_BASE_URL` 不受影响，照常展开。
- **设成空字符串也算“已设置”。** `API_BASE_URL=""` 时 `url` 会变成 `/mcp`，而不是用默认值；想要默认值就别 export 这个变量。

## 日常管理命令

| 命令 | 作用 |
|---|---|
| `claude mcp list` / `claude mcp get <名字>` | 查看每个服务器的健康状态；`get` 会带 `Issue:` 行显示失败原因 |
| `claude mcp remove <名字>` | 删除配置，同时删掉本地存的 OAuth token（不会去服务端吊销） |
| `claude mcp reset-project-choices` | 清空你对 `.mcp.json` 服务器的批准/拒绝记录 |
| `claude mcp login <名字>` / `logout` | 在终端里走 OAuth，SSH 下加 `--no-browser` |
| `claude mcp add-from-claude-desktop` | 从 Claude Desktop 导入现有服务器（仅 macOS 和 WSL） |
| `claude mcp serve` | 把 Claude Code 自己当成 stdio MCP 服务器给别的客户端用 |

单个服务器也可以在 `/mcp` 面板里临时关掉，不用删配置。

## 连不上时看哪几条报错

| 报错/状态 | 原因与处理 |
|---|---|
| `has a "url" but no "type"` | JSON 里只有 `url` 没 `type`，会被当成 stdio 然后跳过。补上 `"type": "http"`（或 `sse` / `ws`） |
| `Pending approval` | 在信任的工作区里批准 `.mcp.json` 服务器，或改用 user 作用域安装 |
| 配了 `Authorization` 还是 401 | 头里变量被当空值，或者复制 token 时带了换行——`claude mcp list` 会提示 `Leading or trailing whitespace in: headers.Authorization`，且不会帮你 trim |
| `already exists in local config` | 同一作用域下有同名服务器，先 `claude mcp remove 名字 --scope local` |
| `was not saved to ~/.claude.json` | 别的 Claude Code 进程占着文件锁；加 `CLAUDE_CODE_CONFIG_LOCK_WAIT_MS=60000` 重试 |
| `API Error: 400 ... defer_loading: Extra inputs are not permitted` | 中转网关丢了 `anthropic-beta` 头或拒绝了 beta 字段，见下节 |

工具名超过 128 个字符会被接口拒掉；`/mcp` 会显示有几个工具被漏掉。

## 工具搜索：走中转最容易撞上的 400

Tool search（工具搜索）会把 MCP 工具定义延后加载，会话开始时只载入工具名和服务器说明，省上下文。它默认开启，且 `ANTHROPIC_BASE_URL` 指向网关时也开启（v2.1.304 之前，网关后面默认是关的，除非设了 `ENABLE_TOOL_SEARCH`）。走网关时请求会带 `defer_loading` 字段、`tool_reference` 块以及 `anthropic-beta` 头，所以网关必须把这个头转发过去。v2.1.305 起，遇到 `400` / `422` 时 Claude Code 会自动去掉工具搜索重试一次，工具就改为全部提前加载。

几个相关开关：

| 设置 | 效果 |
|---|---|
| `ENABLE_TOOL_SEARCH=false` | 所有 MCP 工具直接全量加载 |
| `ENABLE_TOOL_SEARCH=auto` / `auto:5` | 工具定义超过上下文窗口 10%（或 N%）才启用延后加载 |
| 服务器配置 `"alwaysLoad": true` | 这个服务器的工具不延后 |
| `MAX_MCP_OUTPUT_TOKENS` | 默认上限 25,000 token（10,000 起有提示）；纯文本结果超 50,000 字符会写成文件并只留路径；HTTP/SSE 单次响应超 16 MiB 直接失败 |
| `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1` | 兜底：不发 beta 字段 |

## 只用一个 Key 走中转时的样子

MCP 服务器跑在你本地或它自己的地址上，中转只承载模型流量，所以多加几个服务器不会多出网关费用。在 Poixe AI 上，Anthropic 协议的入口是 `ANTHROPIC_BASE_URL=https://api.poixe.com`（不带 `/v1`），同一个 Key 也能调 OpenAI 兼容的 `https://api.poixe.com/v1`——Claude Code 会话里用到的 MCP 工具调用同样按模型 token 计费。

单价（每百万 token，官方价 vs Poixe 8 折，2026-12-22 核对）：

| 模型 | 官方 输入 / 输出 | Poixe 输入 / 输出 |
|---|---|---|
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8.00 |
| claude-opus-5-5 | $4 / $20 | $3.20 / $16.00 |
| claude-haiku-5-5 | $0.10 / $0.50 | $0.08 / $0.40 |
| gpt-6.2-sol | $2 / $10 | $1.60 / $8.00 |
| gpt-6.3-astra | $8 / $40 | $6.40 / $32.00 |

12 月 22 日 `/v1/models` 共 186 个 ID，还没上 `claude-opus-5-6` 和 `claude-sonnet-5-6`，设置里先钉死 `claude-opus-5-5` 或 `claude-sonnet-5-5` 比较稳。$5 起充。

## 参考来源

- [Claude Code 文档：Connect Claude Code to tools via MCP](https://code.claude.com/docs/en/mcp)
- [Claude Code 文档：MCP quickstart](https://code.claude.com/docs/en/mcp-quickstart)
- [Claude Code 文档：Errors — Extra inputs are not permitted](https://code.claude.com/docs/en/errors#extra-inputs-are-not-permitted)
- [Claude Code Releases（v2.1.354，2026-12-21）](https://github.com/anthropics/claude-code/releases)
- [Model Context Protocol](https://modelcontextprotocol.io/introduction)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [价格页](https://poixe.com/pricing)（2026-12-22 查询）
