---
title: "BoltAI 自定义服务商接入 Poixe AI：Custom 里填 Base URL 和一把 Key，186 个模型随便切（2026）"
pubDatetime: 2026-12-19T18:06:00Z
modDatetime: 2026-12-19T18:06:00Z
description: "BoltAI 自定义服务商（Custom provider）配置教程：设置 › AI Providers › + › Other Providers › Custom，Friendly Name 填 Poixe AI，Base URL 填 https://api.poixe.com/v1，一把 Key 拉出全部模型。含 /v1 报错、Thinking Off 三档策略与 8 折后真实价格。"
tags: [boltai, custom-provider, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/boltai-custom-provider-cover.png"
---

![BoltAI 官网首页：Mac 与 Windows 上的原生 AI 工作台，支持 300+ 模型，提供 14 天试用](../../../assets/images/blog/boltai-custom-provider-cover.png)

*BoltAI 官网首页（截图，2026-12-20）。买断制授权，Mac 与 Windows 都能装，先试 14 天。*

BoltAI 是一个原生桌面 AI 客户端：聊天、在其它应用里直接划词调用、Agent Skills、MCP 连接器、生图，以及可选的本地模型，全在一个窗口里。官网首页主打「300+ 模型」，最新版本是 BoltAI 3.1.2（build 306，2026-11-30）。

如果你已经在用中转站买 Token，而不是一家一家直接充值，真正要用的功能就是 **Custom**（自定义服务商）。它是 BoltAI 给任何 OpenAI 兼容端点留的入口，官方文档给了九步流程。下面把同一条路指到 Poixe AI，外加两个最常被绊倒的设置。

## Custom 服务商要你填什么

官方文档说，从你要接入的服务那里拿三样东西：

| 项目 | Poixe AI 的填法 |
|---|---|
| **带版本路径**的 Base URL | `https://api.poixe.com/v1` |
| API Key | 你的 Poixe Key（`sk-...`） |
| 模型 ID | 只有服务不返回模型列表时才需要手填——Poixe 会返回，点 **Next** 就自动列出来 |

最关键的是那条 Base URL 规则。BoltAI 的排查文档写得很直白：地址必须带上 API 路径，比如 `/v1`。只填 `https://api.poixe.com`，连接测试会直接失败。

## 九步配置

![BoltAI 帮助文档《How to add an OpenAI-compatible provider to BoltAI》：九步配置流程和 API Configuration 表单截图](../../../assets/images/blog/boltai-custom-provider-2.png)

*BoltAI 官方 Custom 服务商指南（截图，2026-12-20）。表单里要填 Friendly Name、可选的 API Key 和 Base URL。*

1. 打开 **Settings › AI Providers**，点 **+**。
2. 在 **Other Providers** 里选 **Custom**（或在 **Filter providers** 里输入 `openai compatible`）。
3. **Friendly Name** 填个好认的名字，比如 `Poixe AI`，模型选择器里就按这个名字分组。
4. Key 粘到 **API Key (Optional)**。
5. **Base URL** 填 `https://api.poixe.com/v1`。
6. 点 **Next**，BoltAI 会测试连接并把模型列表拉回来。
7. 勾上要用的模型；列表里没有的，点 **Add Models Manually**，一行一个 ID 手动加。
8. 鼠标悬停在想默认用的模型上，点 **Set as Default**。
9. 点 **Add Service**。

聊天里切换模型：点输入框里的模型名，或按 **⇧⌘M**，或直接输入 `/model`。

## 三条报错分别是什么意思

| 报错 | 原因 | 处理 |
|---|---|---|
| Custom didn't return the response BoltAI expected | Base URL 指错了地方 | 检查地址，补上 `/v1` |
| BoltAI couldn't verify this API key | Key 没复制完整 | 重新粘到 API Key (Optional) |
| 模型能拉出来，但一发消息就失败 | Base URL 少了版本路径 | **⋯ → Edit Configuration**，补 `/v1` |

另外两个按钮能省不少事：**⋯ → Test Connection** 随时重测；服务商上了新模型，点 **Refresh Model List** 刷新。

## 没人提但很要命的一档：Thinking Off Strategy

BoltAI 允许按服务商关掉思考，但各家的服务器关法不一样。服务商设置里有 **Thinking Off Strategy** 三选一：

- **OpenAI reasoning effort**：默认项，走 OpenAI 风格参数。
- **Extra body override**：给读 `enable_thinking` 的端点用。
- **Chat template override**：给 vLLM 和 Qwen 系服务器用。

如果中转站的推理模型在你关掉思考后还在「想」，改的就是这里。BoltAI 3.1 还加了自动压缩上下文（把旧消息摘要）、`/compact` 命令，以及麦克风旁边那个显示「下一条要发多少上下文」的圆环——按 Token 付费时这三个都挺实用。

## 中转站那边的情况

Poixe AI 的 OpenAI Chat Completions 端点是 `https://api.poixe.com/v1`，正好对上 Custom 服务商。2026-12-20 核对：`/v1/models` 上 186 个模型，约 106 个免费，官方价 8 折，$5 起充。模型 ID 用连字符，不是点号也不是斜杠，从模型列表里复制原串最稳。

| 模型 ID | Poixe 每百万 Token（输入 / 输出） |
|---|---|
| `claude-haiku-5-5` | $0.08 / $0.40 |
| `deepseek-v4-flash` | $0.24 / $0.96 |
| `gemini-3.8-flash` | $0.60 / $3.00 |
| `claude-sonnet-5-5` | $1.60 / $8.00 |
| `claude-opus-5-5` | $3.20 / $16.00 |
| `kimi-k3` | $2.35 / $11.77 |
| `gpt-6.3-astra` | $6.40 / $32.00 |

一个容易搞错的点：BoltAI 也有 **Anthropic** 服务商，但它的官方文档要求 Base URL **留空**——那个入口是写死给 Anthropic 官方端点的。中转站的 Key 要放进 **Custom**，不是 Anthropic。好处是一个 Custom 服务就能把中转站上的 Claude、GPT、Gemini、DeepSeek、Kimi 全放进同一个模型选择器。

BoltAI 不是免费软件：Pro $99 买断（2 台桌面 + 1 台手机）、Pro+ $199、Lifetime $399、Team 每席 $99（起售 5 席），之前有 14 天试用、30 天退款。只想要一个对着自己的 Key 聊天的窗口，免费客户端也能干；想要划词工作流、MCP 连接器和本地模型兜底都在一个应用里，Custom 服务商就是把自家网关接进来的那条路。

## 参考来源

- [BoltAI — How to add an OpenAI-compatible provider to BoltAI](https://help.boltai.com/en/articles/4838413-how-to-add-an-openai-compatible-provider-to-boltai)（步骤、Base URL 规则、报错、Thinking Off Strategy；2026-12-20 核对）
- [BoltAI — Add an AI provider and API key](https://help.boltai.com/en/articles/8306364-add-an-ai-provider-and-api-key) 与 [How to use Anthropic in BoltAI](https://help.boltai.com/en/articles/8800138-how-to-use-anthropic-in-boltai)（Anthropic 入口 Base URL 留空；2026-12-20 核对）
- [BoltAI 更新日志](https://boltai.com/changelog)（BoltAI 3.1.2，build 306，2026-11-30；3.1 自动压缩与 OCR；3.0 本地模型、Skills、MCP）
- [BoltAI 定价](https://boltai.com/pricing)（Pro $99、Pro+ $199、Lifetime $399、Team $99/席起、14 天试用、30 天退款；2026-12-20 核对）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [Poixe 价格页](https://poixe.com/pricing)（186 个模型、约 106 个免费、8 折、$5 起充；2026-12-20 核对）
- 本站相关：[Msty 自定义模型接入](/blog/posts/zh/msty-custom-model/)、[ChatWise 自定义提供商](/blog/posts/zh/chatwise-custom-provider/)、[Poixe Base URL 指南](/blog/posts/zh/poixe-base-url-guide/)
