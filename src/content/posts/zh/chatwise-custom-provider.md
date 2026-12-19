---
title: "ChatWise 自定义提供商与 API Key 配置：用 OpenAI 兼容端点接入 Poixe AI（2026）"
pubDatetime: 2026-12-19T16:15:00Z
modDatetime: 2026-12-19T16:15:00Z
description: "ChatWise 接 Poixe AI 教程：设置 → 提供商 → + 新建 OpenAI Compatible，API Base URL 填 https://api.poixe.com/v1，拉取 186 个模型，给推理/识图模型打开对应能力与上下文，附免费版与 $29 买断价格、401/404/模型列表为空排查。"
tags: [chatwise, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/chatwise-custom-provider-cover.png"
---

![ChatWise 首页：Simple, Powerful and Privacy-Friendly AI Chat](../../../assets/images/blog/chatwise-custom-provider-cover.png)

*ChatWise 官网首页（2026-12-20 截图）。客户端用你自己的 API Key；v26 是 Electron 重写版，版本号改成「年.月.构建号」。*

ChatWise 是一款 macOS / Windows / Linux 桌面 AI 聊天客户端，聊天记录和文件都存在本机，模型走你自己的 API Key。它还带联网搜索、Artifacts、MCP 工具和 Agent 模式，很适合拿来当「一条聚合 Key 管所有模型」的前端。

官方文档写得很直白：Custom Provider 可以接「任何 OpenAI 兼容或 Anthropic 兼容的 AI 服务」——Poixe AI 两种协议都支持。下面按 2026 年的操作路径走一遍，顺带讲清楚几个容易填错的字段和常见的报错。

## 需要准备的东西

| 项目 | 值 |
|---|---|
| 客户端 | ChatWise 桌面版（chatwise.app），v26 版本线 |
| 提供商类型 | **OpenAI Compatible**（自定义提供商） |
| API Base URL | `https://api.poixe.com/v1` |
| API Key | 你的 Poixe Key（`sk-...`） |
| 模型 ID | 以 `https://api.poixe.com/v1/models` 返回的字符串为准 |
| Poixe 口径（2026-12-20 核对） | 186 个模型，约 106 个免费，官方价 8 折，$5 起充 |

## 添加自定义提供商

ChatWise 内置了 LM Studio、硅基流动（SiliconFlow）、Cerebras 等一堆预设，但没有 Poixe，所以要自己建一个空的。官方 Quick Start 是五步：

1. 打开 **设置 → 提供商**（Mac 上 `Cmd ,`）。
2. 点 **「+」** 新增提供商。
3. 选 **OpenAI Compatible**（或自定义配置），不要选内置预设。
4. 填 **API Key** 和 **端点**。
5. 添加模型：手动加，或点「获取模型」自动拉。

表单要填的无非三项：提供商名称（比如 `Poixe AI`）、API Base URL、Key。302.AI 官方帮助、Shannon、StarSea 等 2026 年的接入文档里这个字段都叫 **API Base URL**，并且要求带 `/v1`；老一点的教程叫 API Host，如果你的版本显示的是这个名字，填的是同一个框。

地址填 `https://api.poixe.com/v1`，不要带 `/chat/completions`，末尾也别加斜杠。Poixe 在同一个域名下提供了三种常见协议：`/v1/chat/completions`、`/v1/responses`，以及 Anthropic 风格的 `/v1/messages`。如果你想在 ChatWise 里走 Anthropic 兼容路线，base 填 `https://api.poixe.com`（不带 `/v1`，和 Anthropic 官方 SDK 的 base_url 约定一致）；不过模型选择器和自动拉取都是围绕 OpenAI 兼容这条线设计的，先用它更省事。

![ChatWise 官方文档 Custom Provider 页：五步快速开始](../../../assets/images/blog/chatwise-custom-provider-2.png)

*ChatWise 官方 Custom Provider 文档：添加提供商、填 Key 和端点、再拉取或手动添加模型（2026-12-20 截图）。*

## 拉取模型列表，或者手动填 ID

文档说，只要 API 支持 `/models` 端点，ChatWise 就能自动获取可用模型并加进来。Poixe 支持：`GET https://api.poixe.com/v1/models` 会返回全部 186 个 ID（不带鉴权头也能查，它只是模型名列表），点一下拉取就能拿到 Claude、GPT、Gemini、Grok、Qwen、DeepSeek、Kimi 这些条目。

手动添加时，文档给出的字段是：

| 字段 | 填什么 |
|---|---|
| 模型 ID | API 标识符，如 `claude-sonnet-5-5` |
| 显示名称 | 好认就行，如 `Claude Sonnet 5.5` |
| 功能 | 图像输入/输出、视频/音频输入、是否为推理模型 |
| 规格 | 上下文长度（Token 数） |
| 图像模型 | 模型 ID、显示名称、是否支持图像编辑 |

这些能力开关不是摆设：识图模型没开「图像输入」，你就发不了截图和 PDF；推理模型没开推理标记，思考过程那套开关就不会出现。用 `gemini-3.8-flash`、`gpt-6.3-astra` 就把图像输入打开；用 `claude-opus-5-5`、`claude-fable-5-1`、`deepseek-v4-flash` 就勾上推理模型。上下文长度也按真实窗口填——一个 1M 上下文的模型如果留在默认值，长对话会比预期更早被截断。

## v26 之后要注意的几点

- **新的桌面底座。** 从 26.3.0 起客户端改用 Electron 重写，版本号变成「年.月.构建号」（26.3.16 表示 2026 年 3 月第 16 个构建）。从 v0 升到 v26，聊天、文件和设置都保留，但要重新登录一次 ChatWise 账号。
- **OpenAI 和 xAI 固定走 Responses API。** 升级说明里写明，OpenAI 和 xAI 提供商「现在总是使用 Responses API」。只支持 Chat Completions 的网关在这里可能出错；Poixe 同时转发 `/v1/responses` 和 Chat Completions，两条路都能走。
- **MCP 与 Agent 模式。** v26 里 MCP 仍然不能在 Agent 模式中使用，尽管两个功能都列在主页上。
- **代理设置。** ChatWise 默认跟随系统 HTTP 代理，暂不支持 PAC 自动配置；可以在「设置 → 代理」里手动填 HTTP 或 SOCKS5 地址。它自带的 `ai-proxy.chatwise.app` 只覆盖 OpenAI / Anthropic / Gemini / Groq / Perplexity 官方端点，接 Poixe 这种自定义端点用不上。

## 价格

ChatWise 的软件授权和你自己的 Token 账单是分开的：

| ChatWise 档位 | 价格（2026-12-20） | 说明 |
|---|---|---|
| Free | $0 | 个人非商用；基础聊天功能 |
| Pro | $29 买断（原价标 $49） | 7 天免费试用；聊天记录搜索、自定义助手、联网搜索、Artifacts、不限量 MCP 工具、一年 Pro 功能更新 |

Pro 是一次性买断，不是订阅，也不含任何 API 额度。Token 用量由 Poixe 按各厂商官方价 8 折计费，$5 起充。同一条 Key 能开到的模型举例：

| 模型 ID | 官方标价（输入 / 输出，每百万 Token） | Poixe（×0.8） |
|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `gemini-3.8-flash` | $0.75 / $3.75 | $0.60 / $3.00 |
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |
| `claude-opus-5-5` | $4.00 / $20.00 | $3.20 / $16.00 |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 |

186 个模型里约 106 个免费，先拿免费模型试通端点，再把选择器切到付费模型，是最省事的验证方式。

## 常见问题排查

**报「Incorrect API key」或 401。** Key 必须是 Poixe 控制台创建的 Poixe Key，不是 OpenAI 的。每个 ChatWise 提供商各自存 Key，最常见的坑就是新提供商里还留着旧的 OpenAI Key。

**第一条消息就 404 / not found。** 基本是 Base URL 写错：应以 `/v1` 结尾，不带 `/chat/completions`，末尾无斜杠，也别把中文标点粘进去。

**模型列表是空的。** 先检查 Base URL。拉取一直失败就手动加，模型 ID 从 `/v1/models` 原样复制——186 个条目在选择器里也翻不过来，加自己常用的几个就够。

**老模型正常，新模型报错。** ChatWise v26 的 OpenAI 和 xAI 流量固定走 Responses API。Poixe 支持 `/v1/responses`；如果你同时还在测别的网关，先确认对方也支持，再回来怪客户端。

**发不了附件 / 没有思考开关。** 去模型条目里把图像输入、推理模型能力打开，然后重开对话。

**公司网络下请求超时。** ChatWise 只认系统 HTTP 代理，不读 PAC。在「设置 → 代理」里手动填 HTTP 或 SOCKS5，或者给 `api.poixe.com` 加个直连例外。

## 参考来源

- [ChatWise 文档 — Custom Provider](https://docs.chatwise.app/custom-provider.html)（快速开始、预设、拉取模型、手动添加字段；2026-12-20 核对）
- [ChatWise 文档 — 迁移到 v26](https://docs.chatwise.app/migrate-to-v26.html)（Electron 重写、版本号规则、Responses API 变更、Agent 模式里的 MCP）
- [ChatWise 文档 — 代理](https://docs.chatwise.app/proxy.html)（系统代理、PAC、自带 `ai-proxy` 端点）
- [ChatWise 官网](https://chatwise.app/) 与 [定价页](https://chatwise.app/pricing)（Free / Pro、$29 买断、7 天试用；2026-12-20 核对）
- [302.AI 帮助 — 接入 ChatWise](https://help.302.ai/docs/jie-ru-dao-ChatWise) 与 [Shannon 文档 — 在 ChatWise 中使用](https://shannon-ai.com/zh/docs/api/integrations/chatwise)（API Base URL 字段名与 `/v1` 写法）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [Poixe 价格页](https://poixe.com/pricing)（186 个模型、约 106 个免费、8 折、$5 起充；2026-12-20 核对）
- 站内相关：[Msty Studio 自定义模型配置](/blog/posts/zh/msty-custom-model/)、[Big-AGI 自定义端点配置](/blog/posts/zh/big-agi-custom-endpoint/)、[TypingMind 自定义模型配置](/blog/posts/zh/typingmind-custom-model/)
