---
title: "Claude Code 桌面版接入自定义网关：Developer 菜单里的第三方推理配置怎么填（2026）"
pubDatetime: 2026-12-25T03:10:00Z
modDatetime: 2026-12-25T03:10:00Z
description: "Claude Desktop 里的 Code 标签页按 Anthropic 的功能表本来需要 Claude 订阅，唯一例外是第三方推理：打开 Developer Mode，进 Developer → Configure Third-Party Inference，填一个实现了 POST /v1/messages 的网关，Code 标签页就能用自己的 API Key 跑。附 Poixe AI 的逐字段填法、模型选择器的过滤规则、以及接上网关后失效的四个功能。"
tags: [claude-code, claude-desktop, api-gateway, api-tips]
draft: false
ogImage: "../../../assets/images/blog/claude-code-desktop-gateway-cover.png"
---

![Claude Desktop 的「Configure third-party inference」窗口，Connection 分组，推理提供方已选 Gateway](../../../assets/images/blog/claude-code-desktop-gateway-cover.png)

*Claude Desktop 的第三方推理配置窗口，Connection 分组（图取自 Anthropic 官方文档，2026-12-25）：Gateway、base URL、凭证类型、模型发现。*

「Claude Code 桌面版」通常是 CLI 用顺手之后的下一个诉求：要窗口、要 diff 视图、要点选项目目录。但 Anthropic 自己的功能表把 Claude Code Desktop 列在**需要 Claude 订阅的功能**里——API Key 用不了。紧接着同一页又补了一句例外：Desktop 是部分例外，网关路由可以在应用里配置，Claude Desktop 的第三方（3P）模式也能让 Code 标签页跑在自建 LLM 网关上。

所以桌面版 Code 标签页确实能用中转 Key 跑。入口藏在一个要先打开开发者模式才出现的菜单里，表单只有六个字段。下面是完整路径，以及会踩到的几个坑。

## 打开 Developer 菜单，进入配置表单

1. 装 Claude Desktop（macOS、Windows 有正式包，Linux 还是 beta，apt / .deb）。走网关这条路**不需要**登 Pro / Max 账号，也不用先装 CLI 或 Node.js——应用里自带 Claude Code。
2. 菜单栏：**Help → Troubleshooting → Enable Developer Mode**，应用会重启，多出一个 **Developer** 菜单。
3. 点 **Developer → Configure Third-Party Inference…**，左侧选 **Connection**，**Inference provider** 选 **Gateway**，填下面的 **Gateway credentials**。
4. 点 **Test connection**，通过后 **Apply Changes**，再 **Save & Restart**，然后在 Code 标签页里发一条消息。

![请求经过 LLM 网关的路径：Claude Desktop 把请求和凭证发给网关，网关转发给模型提供方再把响应带回来](../../../assets/images/blog/claude-code-desktop-gateway-2.png)

*Anthropic 文档里的请求链路图（claude.com docs，2026-12-25）：Claude Desktop → LLM 网关 → 模型提供方。单点登录是可选项，用静态 Key 完全不经过身份提供方。*

## 六个字段，以及 Poixe AI 该填什么

表单里的六项就是配置文件里的 `inferenceGateway*` 那组键，今天手填的内容，以后管理员走 MDM 下发也是同一批键。

| 应用里的字段 | 配置键 | Poixe AI 取值 |
|---|---|---|
| Inference provider | `inferenceProvider` | `gateway` |
| Credential kind | `inferenceCredentialKind` | Static API key（`static`） |
| Gateway base URL | `inferenceGatewayBaseUrl` | `https://api.poixe.com` |
| Gateway API key | `inferenceGatewayApiKey` | 你的 Poixe 令牌 |
| Gateway auth scheme | `inferenceGatewayAuthScheme` | `x-api-key` |
| Model discovery | `modelDiscoveryEnabled` | 开（默认） |

最容易出事的是两点。第一，**base URL 末尾不要带 `/v1`**：文档写得很清楚，应用自己会拼 `/v1/messages`，填 `https://api.poixe.com/v1` 会拼成双 `/v1`，直接 404。第二，**认证方式选 `x-api-key` 而不是默认的 Bearer**：Poixe 的 Anthropic 兼容端点文档写的是 `X-Api-Key`（等价 `x-api-key`）加 `anthropic-version: 2023-06-01`，它的 Claude Code 指南设的也是 `ANTHROPIC_API_KEY`，同一个头。用默认 Bearer 只会拿到 401。

这条端点和 CLI 用的是同一条：Poixe 的 `POST https://api.poixe.com/v1/messages` 支持流式、工具调用和多模态块，所以网关这一侧并没有为 Desktop 特殊设卡。

## 网关必须实现什么

Anthropic 的 3P 文档列了契约，中转站满足这几项，Code 标签页就能跑：

| 端点 | 是否必需 | 用途 |
|---|---|---|
| `POST /v1/messages`，要支持流式与工具调用 | 必需 | Code 标签页的每个会话 |
| `GET /v1/models` | 可选 | 模型选择器自动发现 |
| `GET /api/oauth/usage` | 可选 | 给用户显示限额；静态 Key 用不上 |

Poixe 有 `/v1/messages`，`/v1/models` 返回 `{"data":[{"id":…}]}` 形状的 188 个模型 ID（2026-12-25 查），其中有 `claude-opus-5-6`、`claude-sonnet-5-6`、`claude-sonnet-5`、`claude-sonnet-5-5`、`claude-haiku-5-5`。

## 模型选择器只显示「像 Claude」的 ID

开了模型发现，应用会从网关的模型列表里挑，但**只保留 ID 长得像 Claude 的那些**。在 Poixe 上这不成问题——Claude 系列都叫 `claude-*`——但那一百五十多个 GPT、Gemini、Grok、Qwen 的 ID 不会出现在桌面端选择器里。想自定义清单，或者你的网关根本没有 `/v1/models`，就设 `inferenceModels`，第一项是默认模型：

```json
"inferenceModels": [
  {"name": "claude-opus-5-6", "supports1m": true},
  {"name": "claude-sonnet-5-6", "supports1m": true},
  "claude-sonnet-5"
]
```

`supports1m` 决定选择器里有没有 1M 上下文那一档。如果你要用 Auto mode，清单里最好留一个 `claude-sonnet-5`（或带 tier 标记的 Opus、旧版 Sonnet）：内置安全检查还在跑的时候，网关上的 Auto mode 会找这个模型。

## Code 标签页走网关的实际价格

Poixe 全部模型按官方价 0.8 折结算，预充值 $5 起。下面是 Desktop 会列出来的 Claude 模型，每百万 token（2026-12-25 查）：

| 模型 ID | 官方价 输入 / 输出 | Poixe 0.8 折 输入 / 输出 | 缓存读取（0.8 折） |
|---|---|---|---|
| `claude-opus-5-6` | $4 / $20 | **$3.20 / $16.00** | $0.16 |
| `claude-sonnet-5-6` | $2 / $10 | **$1.60 / $8.00** | $0.08 |
| `claude-haiku-5-5` | $0.10 / $0.50 | **$0.08 / $0.40** | $0.008 |

## 接上网关之后会变的四件事

- **Shell 里的环境变量不起作用**：Desktop 会自己给本地会话设 `ANTHROPIC_BASE_URL`，文档明确说把你的值挪进 settings 文件也没用。唯一开关就是应用里的这个表单。
- **Anthropic 托管的云端环境**会从环境选择器里消失，**Remote Control 也不可用**，会话只能跑在本地。
- **SSH 会话要求 Claude Desktop v1.40609.0 以上**，主机要写进 `sshHostAllowlist`，而且网关必须远程机器能访问到——挂在你自己本机 `localhost` 上的网关不行。
- **订阅专有功能保持关闭**：云端会话、手机端、Chrome 扩展、计算机操作、语音输入、Artifacts 都在「需要 claude.ai 账号」那一栏。Code 标签页本身能用，外围这些用不了。

如果应用报 `Gateway was unreachable`，意思是启动时连不上 base URL：先查 URL 和网络通路，再按文档对 `/v1/messages` 跑一次 curl。如果 Key 没问题、模型却不在列表里，那是选择器的过滤规则而不是网关——把确切 ID 写进 `inferenceModels`。

## 参考来源

- Claude Code 文档《Connect Claude Code to an LLM gateway》——Desktop app 一节与桌面端配置（2026-12-25 取）：https://code.claude.com/docs/en/llm-gateway-connect
- Claude Code 文档《Get started with the desktop app》（安装、Code 标签页、订阅说明、平台下载）：https://code.claude.com/docs/en/desktop-quickstart
- Claude Code 文档《Feature availability》——需要 Claude 订阅的功能与 Desktop 3P 的例外：https://code.claude.com/docs/en/feature-availability
- Claude 文档（3P）《Deploy Claude Desktop on 3P with an LLM gateway》（网关要求、base URL 规则、模型、应用内步骤）：https://claude.com/docs/third-party/claude-desktop/gateway
- Claude 文档（3P）《In-app configuration》（Enable Developer Mode 路径、表单截图、Apply Changes / Export）：https://claude.com/docs/third-party/claude-desktop/in-app-configuration
- Claude 文档（3P）《Configuration reference》——`inferenceGatewayBaseUrl`、`inferenceGatewayAuthScheme`、`inferenceModels`、`modelDiscoveryEnabled`：https://claude.com/docs/third-party/claude-desktop/configuration
- Claude Code 文档《Desktop application》——Desktop 自己设的 `ANTHROPIC_BASE_URL`：https://code.claude.com/docs/en/desktop
- Poixe AI 文档《Anthropic Messages 协议》（`POST https://api.poixe.com/v1/messages`、`X-Api-Key`、`anthropic-version`）：https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview
- Poixe AI 文档《Claude Code》（`ANTHROPIC_BASE_URL=https://api.poixe.com`、`ANTHROPIC_API_KEY`）：https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI 模型列表（188 个 ID）与 `price_v2` 价格数据（Claude 0.8 折价），2026-12-25 查：https://api.poixe.com/v1/models · https://poixe.com/pricing
