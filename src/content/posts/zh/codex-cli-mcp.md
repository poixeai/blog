---
title: "Codex CLI 配置 MCP 服务器：config.toml 写法、codex mcp add 命令与常见问题（2026）"
pubDatetime: 2026-12-19T09:08:00Z
modDatetime: 2026-12-19T09:08:00Z
description: "给 Codex CLI 接 MCP 服务器：codex mcp add 命令、config.toml 里 stdio 与 Streamable HTTP 两种写法、env_vars、OAuth 登录、超时与工具白名单，以及接 Poixe AI 时的完整配置。"
tags: [codex, mcp, coding-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-mcp-cover.png"
---

![Codex CLI 的 MCP 文档页（2026-12-19 截图）](../../../assets/images/blog/codex-cli-mcp-cover.png)

*OpenAI Codex 的 MCP 文档页，2026-12-19 截图：一张图说明请求如何从 Codex（ChatGPT）经 MCP 服务器到达外部系统再返回结果。*

Codex CLI 是 OpenAI 开源的终端编程 Agent，默认能读仓库、改文件、跑命令；接上 MCP（Model Context Protocol）服务器之后，它还能查文档、读 Figma 设计稿、看 Sentry 报错、操作浏览器。ChatGPT 桌面端、Codex CLI 和 IDE 插件共用同一份 MCP 配置，所以在 `config.toml` 里配一次，三个客户端都能用。

本文讲两种添加方式、值得了解的字段，以及和 Poixe AI 这类自定义模型服务商搭配时的完整配置。

## 需要准备什么

| 项目 | 值 |
|---|---|
| Codex CLI | `npm install -g @openai/codex` |
| 全局配置 | `~/.codex/config.toml` |
| 项目级配置 | `.codex/config.toml`（仅限已信任项目） |
| 协议要求 | OpenAI Responses；Poixe 地址为 `https://api.poixe.com/v1` |
| Poixe 计费（2026-12-19） | `/v1/models` 186 个模型、约 106 个免费、官方价 8 折、$5 起充 |

## 两种添加方式

![MCP 请求示意：Codex 调用 MCP 服务器，服务器向外部系统取数据再返回](../../../assets/images/blog/codex-cli-mcp-2.webp)

*OpenAI 官方示意图：Agent 向 MCP 服务器发起请求，由服务器访问外部系统并把结果带回来。*

### 1. 用命令行添加

```bash
codex mcp add context7 -- npx -y @upstash/context7-mcp
codex mcp list
codex mcp --help
```

Context7 是免费的文档类 MCP 服务器，不需要账号，适合用来做第一次测试。需要传密钥就加 `--env KEY=VALUE`。在 Codex 的终端界面里输入 `/mcp` 可以查看当前生效的服务器。

需要 OAuth 的服务器用 `codex mcp login <server-name>` 登录。在没有本地浏览器的环境（远程服务器、容器）加 `--no-browser`，手动打开终端打印的授权链接，然后把完整回调地址粘回终端——即使浏览器打不开回调页也没关系。

### 2. 写进 config.toml

每个服务器是一个 `[mcp_servers.<name>]` 表。stdio 服务器由 Codex 启动一个本地命令：

```toml filename="~/.codex/config.toml"
[mcp_servers.context7]
command = "npx"
args = ["-y", "@upstash/context7-mcp"]
env_vars = ["LOCAL_TOKEN"]

[mcp_servers.context7.env]
MY_ENV_VAR = "MY_ENV_VALUE"
```

Streamable HTTP 服务器则填地址：

```toml filename="~/.codex/config.toml"
[mcp_servers.figma]
url = "https://mcp.figma.com/mcp"
bearer_token_env_var = "FIGMA_OAUTH_TOKEN"
http_headers = { "X-Figma-Region" = "us-east-1" }
```

## 常用字段

| 字段 | 适用类型 | 说明 |
|---|---|---|
| `command` | stdio | 必填，启动服务器的命令 |
| `args` | stdio | 传给命令的参数 |
| `env` | stdio | 直接写给服务器的环境变量 |
| `env_vars` | stdio | 从 Codex 自身环境转发给服务器的变量名 |
| `cwd` | stdio | 服务器启动时的工作目录 |
| `url` | HTTP | 必填，服务器地址 |
| `auth` | HTTP | `oauth`（默认）或 `chatgpt`（受信任的第一方服务） |
| `bearer_token_env_var` | HTTP | 该环境变量的值会作为 Bearer Token 发送 |
| `http_headers` / `env_http_headers` | HTTP | 静态请求头，或从环境变量取值 |
| `startup_timeout_sec` | 两者 | 启动超时，默认 `10` 秒 |
| `tool_timeout_sec` | 两者 | 工具执行超时，默认 `60` 秒 |
| `enabled` | 两者 | 设成 `false` 可临时停用而不删除 |
| `required` | 两者 | 设 `true` 后服务器未就绪会直接启动失败 |
| `enabled_tools` / `disabled_tools` | 两者 | 工具白名单与黑名单（黑名单后生效） |
| `default_tools_approval_mode` | 两者 | `auto`、`prompt`、`writes`、`approve` |
| `tools.<tool>.output_token_limit` | 两者 | 单个工具输出的 token 上限 |

## 搭配 Poixe AI 的完整配置

MCP 配置和模型服务商都在同一个 `config.toml` 里，接入 Poixe 的写法如下：

```toml filename="~/.codex/config.toml"
model_provider = "poixe"
model = "gpt-5.2-codex"
model_reasoning_effort = "high"

[model_providers.poixe]
name = "poixe"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"

[mcp_servers.context7]
command = "npx"
args = ["-y", "@upstash/context7-mcp"]
```

Key 放在 shell 环境变量里（`export K_CODEX="..."`），不要写进配置文件。MCP 服务器本身直连各自的服务地址，只有模型请求经过网关；`base_url` 记得带 `/v1`，`wire_api` 必须是 `responses`，`env_key` 是变量名而不是 Key 本身。

## 常见问题

- **服务器读不到我的 Token。** stdio 服务器只能拿到你在 `env` 或 `env_vars` 里显式列出的变量，Codex 不会把整个环境透传过去。
- **启动时服务器没就绪。** 第一次 `npx` 下载包很慢时调大 `startup_timeout_sec`（默认 10 秒）。只有在你希望「服务器没起来就别开始」时才设 `required = true`。
- **可选服务器拖慢每个会话。** `mcp_optional_startup_grace_ms` 默认 `1000`；可选 stdio 服务器支持首次调用工具时才启动（`features.mcp_lazy_stdio_startup`）。把它设成 `0` 会改为等待每个服务器自己的超时。
- **工具调用卡住。** `tool_timeout_sec` 默认 60 秒。浏览器类、长搜索类工具要调大，也可以用 `tools.<tool>` 单独设审批模式或输出上限。
- **OAuth 回调不匹配。** 必须注册 `codex mcp add` 打印出来的那个回调地址。用预注册的 OAuth 客户端时传 `--oauth-client-id`（`--oauth-client-secret` 走环境变量），Codex 会把回调写进 `[mcp_servers.<name>.oauth]`；固定端口或反向代理场景用 `mcp_oauth_callback_url`、`mcp_oauth_callback_port` 调整。
- **项目级配置不生效。** `.codex/config.toml` 只对已标记为信任的项目加载。
- **工具太多挤占上下文。** 先 `enabled_tools` 再 `disabled_tools` 收窄，或给浏览器驱动这类输出很多的工具降低 `output_token_limit`。

## 参考来源

- OpenAI Codex 文档：Model Context Protocol — https://developers.openai.com/codex/mcp
- OpenAI Codex 文档：Configuration Reference — https://developers.openai.com/codex/config-reference
- OpenAI Codex 文档：Config basics — https://developers.openai.com/codex/config-basic
- Context7 MCP 服务器 — https://github.com/upstash/context7
- Poixe AI 模型列表与价格 — https://api.poixe.com/v1/models 与 https://poixe.com/pricing（2026-12-19 查询）
