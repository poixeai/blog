---
title: "goose 自定义模型提供商配置：给 Block 开源 Agent 接 Poixe AI，一把 Key 跑 186 个模型（2026）"
pubDatetime: 2026-12-19T19:11:00Z
modDatetime: 2026-12-19T19:11:00Z
description: "goose 自定义提供商（custom provider）配置教程：先在 ~/.config/goose/custom_providers 放一份 JSON，API URL 填 https://api.poixe.com/v1/chat/completions；或用 OPENAI_HOST + OPENAI_BASE_PATH 环境变量。含 404/401 报错排查、按 token 填价格的方法与 8 折后真实价格。"
tags: [goose, custom-provider, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/goose-custom-provider-cover.png"
---

![goose 的 GitHub 仓库页：开源可扩展 AI Agent，Apache-2.0，57.9k star，最新版本 v1.64.0](../../../assets/images/blog/goose-custom-provider-cover.png)

*goose 的 GitHub 仓库（截图，2026-12-20）：57.9k star、6.8k fork，最新版本 v1.64.0 发布日 2026-12-17。*

goose 是 Block 开源的 AI Agent：本地运行，能改文件、执行命令、跑测试，通过 MCP 扩展接工具。Apache-2.0 协议、Rust 写的。到 2026 年 12 月，项目已经搬到 `github.com/aaif-goose/goose`，挂在 Agentic AI Foundation（Linux 基金会旗下）名下；原来的 `block.github.io/goose` 文档地址会跳转到 `goose-docs.ai`。最新版本 v1.64.0（2026-12-17），约 57,900 star。

和大多数 Agent 框架一样，goose 不自带 Token，模型要自己接。如果你已经在用 Poixe AI 这样的中转站，官方文档给了两条路：用内置的 **OpenAI** 提供商加自定义 Host 变量，或者写一份 JSON **custom provider**（自定义提供商），让它像原生提供商一样出现在列表里。

## goose 要你提供什么

官方文档「Using Custom OpenAI Endpoints」一节写得很清楚：

| 字段 | Poixe AI 的填法 |
|---|---|
| Host | `https://api.poixe.com`（只填域名，不要带 `/v1`） |
| Base path | `v1/chat/completions`（这是默认值） |
| API Key | 你的 Poixe Key |
| 模型 ID | 从 `https://api.poixe.com/v1/models` 原样复制，比如 `claude-sonnet-5-5` |

goose 高度依赖工具调用（tool calling），文档建议按 Berkeley Function-Calling Leaderboard 选模型。Poixe 的模型 ID 用连字符而不是点号或斜杠，别自己拼厂商名，直接粘 ID。

## 路线一：用内置 OpenAI 提供商

只接一个端点时这条最快。文档说明：`OPENAI_API_KEY` 必填，`OPENAI_HOST` 可选（默认 `api.openai.com`），`OPENAI_BASE_PATH` 可选（默认 `v1/chat/completions`）：

```bash
export OPENAI_API_KEY="sk-你的-poixe-key"
export OPENAI_HOST="https://api.poixe.com"
export GOOSE_MODEL="claude-sonnet-5-5"

goose run --provider openai -t "列出这个仓库的文件，并总结 README"
```

三条报错最好提前知道：

| 报错 | 原因 | 解法 |
|---|---|---|
| 每个请求都 `404` | `OPENAI_BASE_PATH` 和端点实际路径对不上 | 用默认的 `v1/chat/completions`，别把路径塞进 `OPENAI_HOST` |
| `401`，提示「No api key passed in」 | Key 没被加载——写进 `config.yaml` 的 API Key 会被忽略 | 用 `OPENAI_API_KEY` 环境变量，或走 `goose configure` 存 Key |
| 连接被拒或 TLS 报错 | `OPENAI_HOST` 里带了路径或结尾斜杠 | 只填 `https://api.poixe.com` |

也可以交互式配置：`goose configure` → **Configure Providers** → **OpenAI**，输入 API Key 和 Host URL。goose Desktop 里是 **Settings** → **Models** → **Configure providers** → **OpenAI**，要填 API Key、Host URL、Organization ID 和 Project。

## 路线二：写一份自定义提供商 JSON

如果你要在多个中转站之间切、想在模型选择器里显示「Poixe AI」这个名字，或者想把配置提交进仓库，就用自定义提供商。官方文档要求这类提供商必须是 OpenAI、Anthropic 或 Ollama 兼容格式——Poixe 的 OpenAI Chat Completions 端点符合要求。

在 `custom_providers` 目录里建一个文件：

- macOS / Linux：`~/.config/goose/custom_providers/`
- Windows：`%APPDATA%\Block\goose\config\custom_providers\`

```json
{
  "name": "custom_poixe",
  "engine": "openai",
  "display_name": "Poixe AI",
  "description": "Poixe AI 中转",
  "api_key_env": "POIXE_API_KEY",
  "base_url": "https://api.poixe.com/v1/chat/completions",
  "models": [
    {
      "name": "claude-sonnet-5-5",
      "context_limit": 1000000,
      "input_token_cost": 0.0000016,
      "output_token_cost": 0.000008
    },
    {
      "name": "claude-haiku-5-5",
      "context_limit": 1000000,
      "input_token_cost": 0.00000008,
      "output_token_cost": 0.0000004
    }
  ],
  "supports_streaming": true,
  "requires_auth": true
}
```

注意这里的 `base_url` 是完整的 `/v1/chat/completions` 端点，和上面只填域名的 `OPENAI_HOST` 不一样。价格字段是**每 token** 的美元价，不是每百万 token：每百万输入 $1.60 要写成 `0.0000016`。`input_token_cost` 和 `output_token_cost` 两个都写了 goose 才会用；缺一个就退回目录价。缓存读、缓存写的价格是可选项。填好之后 goose 就能本地估算花费，在 `config.yaml` 里打开 `GOOSE_CLI_SHOW_COST: true` 会在命令行显示。

然后加载 Key 起会话：

```bash
export POIXE_API_KEY="sk-你的-poixe-key"
goose session start --provider custom_poixe
```

![goose 官方文档的 Configure Custom Provider 一节：好处说明、goose Desktop 配置步骤与 Custom Model Prices](../../../assets/images/blog/goose-custom-provider-2.png)

*goose 官方自定义提供商文档（截图，2026-12-20）。Desktop 里的路径是 Settings → Models → Configure providers → Add Custom Provider。*

goose Desktop 里就是一个表单：**Settings** → **Models** → **Configure providers** → **Add Custom Provider**，选 **OpenAI Compatible**，填显示名、API URL `https://api.poixe.com/v1/chat/completions`、Key、逗号分隔的模型名，打开 **Streaming Support**。自定义 Header 在 Desktop 界面里填不了，文档让创建完再改 JSON 文件。

## Poixe 这边一个 token 多少钱

Poixe AI 同时提供 OpenAI Chat Completions、Responses 和 Anthropic Messages 三种协议。OpenAI 兼容的 base URL 是 `https://api.poixe.com/v1`，Anthropic Messages 的 base 是 `https://api.poixe.com`（不带 `/v1`）。2026-12-20 核对：`/v1/models` 共 186 个模型，约 106 个免费，官方价 8 折，$5 起充。

| 模型 ID | Poixe 每百万 token（输入 / 输出） | 10 万输入 + 1 万输出 |
|---|---|---|
| `claude-haiku-5-5` | $0.08 / $0.40 | $0.012 |
| `deepseek-v4-flash` | $0.24 / $0.96 | $0.034 |
| `gemini-3.8-flash` | $0.60 / $3.00 | $0.090 |
| `claude-sonnet-5-5` | $1.60 / $8.00 | $0.240 |
| `claude-opus-5-5` | $3.20 / $16.00 | $0.480 |
| `gpt-6.3-astra` | $6.40 / $32.00 | $0.960 |

有两个 goose 专属的注意事项。第一，goose 在同一个 MCP 循环里读写，话多的一个回合会带很多上下文；中转站单次请求有 120 秒超时，特别长的单次调用可能被掐断，任务拆小一点更稳。第二，文档里有个 `OPENAI_STORE` 选项用来持久化 Responses API 的返回；接中转时除非确认端点支持，否则别开，上面写的 Chat Completions 路径才是文档推荐的。

如果你想同时挂多个后端——本地 Ollama 离线用，Poixe 跑 Claude 和 GPT——JSON 自定义提供商更合适：一个端点一个提供商、各自的 Key，模型列表还能拷到另一台机器。goose 最近还在同一个文档站发了 Open Intelligence Kit（oi-kit），给想用同一套 provider 机制自己搭 Agent 的人用。

## 参考来源

- [goose — Supported LLM Providers](https://goose-docs.ai/docs/getting-started/providers)（Using Custom OpenAI Endpoints、OPENAI_HOST / OPENAI_BASE_PATH / OPENAI_STORE、404 与 401 提示、Configure Custom Provider JSON、每 token 价格、命令式鉴权；2026-12-20 核对）
- [goose — Configuration Overview](https://goose-docs.ai/docs/guides/config-files)（config.yaml、active_provider/providers、GOOSE_PROVIDER / GOOSE_MODEL、config.yaml 里的 Key 不被读取、GOOSE_CLI_SHOW_COST；2026-12-20 核对）
- [goose — Install goose](https://goose-docs.ai/docs/getting-started/installation) 与 [CLI commands](https://goose-docs.ai/docs/guides/goose-cli-commands)（安装脚本、`goose run`、`goose configure`；2026-12-20 核对）
- [aaif-goose/goose on GitHub](https://github.com/aaif-goose/goose) 与 [GitHub API](https://api.github.com/repos/aaif-goose/goose)（Apache-2.0、Rust、57,890 star、v1.64.0 发布于 2026-12-17；2026-12-20 查询）
- [Agentic AI Foundation](https://aaif.io/)（Goose 列为 AAIF 项目；原 block.github.io/goose 页面现跳转 goose-docs.ai）
- [Poixe AI models](https://api.poixe.com/v1/models) 与 [Poixe pricing](https://poixe.com/pricing)（186 个模型、约 106 免费、8 折、$5 起充；2026-12-20 核对）
- 本站相关：[Poixe Base URL 指南](/blog/posts/zh/poixe-base-url-guide/)、[OpenHands 自定义模型接入](/blog/posts/zh/openhands-custom-model/)、[BoltAI 自定义服务商](/blog/posts/zh/boltai-custom-provider/)
