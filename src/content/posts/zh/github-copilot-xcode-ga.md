---
title: "GitHub Copilot 正式进 Xcode 27.3：开关在哪、怎么开启、怎么填自己的 API Key（2026）"
pubDatetime: 2026-12-17T14:10:00Z
modDatetime: 2026-12-17T14:10:00Z
description: "GitHub Copilot 在 Xcode 27.3 正式可用：Intelligence 设置在哪、支持哪些套餐，以及怎么用自定义 Chat Provider 把 Poixe 的 API Key 填进 Xcode。"
tags: [github-copilot, xcode, ai-coding, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/github-copilot-xcode-ga-cover.png"
---

![GitHub Copilot 在 Xcode 的 Agent 选择器中](../../../assets/images/blog/github-copilot-xcode-ga-cover.png)

*GitHub 公告里 Xcode 编程助手的 Agent 选择界面。来源：GitHub Changelog，2026-12-16。*

**GitHub Copilot** 现在正式内置在 Xcode 27.3 里了。GitHub 在 12 月 16 日的[更新日志](https://blog.github.com/changelog/2026-12-16-github-copilot-in-xcode-now-in-stable-ga/)里宣布 GA，Xcode 27.3 的发布说明也把「GitHub Copilot is now available in the coding assistant」列为新功能。不需要再装 beta 版 Xcode。

有两样名字很像的东西，先分清楚：

| 东西 | 状态 |
|---|---|
| Xcode 内置编程助手里的 Copilot | 2026-12-16 起正式可用，需 Xcode 27.3 |
| 公测 | 2026-11-04 随 Xcode 27.3 beta 上线（要求 macOS Tahoe 26.6+） |
| 原来的 Copilot for Xcode 扩展（`github/CopilotForXcode`） | 仍然保留，是另一个独立选项 |
| 套餐 | GitHub 说所有 Copilot 套餐都支持 |

## 在 Xcode 27.3 里打开 Copilot

1. 升级到 Xcode 27.3。要求 macOS Tahoe 26.6 或更新，自带 Swift 6.4 和 iOS 27.3 / macOS 27.3 SDK。
2. 打开 **Xcode > Settings**，左侧选 **Intelligence**。
3. 在里面的 **GitHub Copilot** 一栏完成配置。具体字段 GitHub 指向 Apple 的《Setting up coding intelligence》文档。

开启之后，在编程助手里选中它就能直接提问。GitHub 描述的能力是写代码、浏览项目、跨文件修改。Xcode 27.3 还新增了一个 `macos-touch-gestures` 的 Coding Intelligence skill，给带触控屏的 Mac 加手势识别用。

## 这个 Intelligence 面板里还有什么

如果你已经在别处买了 token，这部分才是重点。Apple 的 [Setting up coding intelligence](https://developer.apple.com/documentation/xcode/setting-up-coding-intelligence) 文档写了四条把模型接进 Xcode 的路：

- **Agents**：可安装、用账号登录；*Add an Agent* 可以登记任何支持 ACP（Agent Client Protocol）的外部 Agent。
- **ChatGPT in Xcode**：可以不登录、也可以登录，部分模型还能选推理强度。
- **Claude Sonnet & Opus**：走 Anthropic 账号登录。
- **Add a Chat Provider**：分 "Internet Hosted" 和 "Locally Hosted"，就是一个普通的 API Key 输入框。

最后这个对话框按 Apple 截图有四个字段：**URL**、**API Key**、**API Key Header**（默认 `x-api-key`）和 **Description**。

![Xcode 的 Add a Model Provider 对话框](../../../assets/images/blog/github-copilot-xcode-ga-2.png)

*Xcode 里的 Add a Model Provider 对话框。来源：Apple Developer Documentation。*

## 用自己的 Key：以 Poixe 为例

Apple 文档写得很明确，自定义 provider 必须提供这两个接口：

- `{Model provider URL}/v1/models`
- `{Model provider URL}/v1/chat/completions`

所以整套配置就是：

| 字段 | 填什么 |
|---|---|
| URL | `https://api.poixe.com`（不要带 `/v1`，Xcode 会自己拼） |
| API Key | 你的 Poixe 令牌 |
| API Key Header | `x-api-key`（默认值不动） |
| Description | 随便起，比如 `Poixe` |

`x-api-key` 不用改，是因为 Poixe 三种鉴权头都收：`Authorization: Bearer <key>`、`x-api-key: <key>`、`x-goog-api-key: <key>`，任何协议都能用。但两个头里塞不同的 Key 会直接 400 "conflicting API keys"，所以别再加第二个。

有个副作用要提前知道：Xcode 从 `/v1/models` 拉模型列表，聚合平台会把全部模型都列出来。我们 2026-12-17 实测 Poixe 返回 185 个模型 ID，包括 `claude-sonnet-5-5`、`claude-opus-5-5`、`gpt-6.3-astra`、`gemini-4-neon`、`deepseek-flash`、`grok-4.7`、`kimi-k3`。这个数字每天都在变，以接口返回为准。

长会话还要注意一点：`api.poixe.com` 走 Cloudflare，有 **120 秒强制超时**。可能跑更久的请求，[接口地址文档](https://docs.poixe.com/cn/api-reference/introduction/base-url) 给了裸机直连的副接口（`api-eu-central-1-dc8.poixe.com`、`dc15`），没有 CDN 那一刀，上限约 600 秒。

## Copilot 订阅，还是自己的 Key？

这是两笔不同的账，不冲突：

- **Copilot** 提供 GitHub 这次发布的 Agent 集成，也就是编程助手里的那个入口，所有套餐都有。
- **自定义 Chat Provider** 是你自己的 token 计费。Poixe 按官方价算完再打平台折扣（[计费文档](https://docs.poixe.com/cn/docs/models-pricing/pricing)里举的例子是 8 折，官方 $1/M 的模型实际扣 $0.80/M），余额以美元记账，在线充值走 Stripe，需要发票或合同就走人工充值。

Xcode 不会把你的 Key 变成 Copilot 订阅，Copilot 也不会动你的 Poixe 余额。Intelligence 面板里当前启用的是哪一项，回答问题的就是哪一项。

## 参考来源

- GitHub Changelog — GitHub Copilot is now generally available in Xcode（2026-12-16）：https://blog.github.com/changelog/2026-12-16-github-copilot-in-xcode-now-in-stable-ga/
- GitHub Changelog — Copilot 进入 Xcode 编程助手公测（2026-11-04）：https://blog.github.com/changelog/2026-11-04-github-copilot-is-now-available-in-xcodes-coding-assistant/
- Apple Developer Documentation — Xcode 27.3 Release Notes：https://developer.apple.com/documentation/xcode-release-notes/xcode-27_3-release-notes
- Apple Developer Documentation — Setting up coding intelligence：https://developer.apple.com/documentation/xcode/setting-up-coding-intelligence
- Poixe 文档 — 文本接口协议兼容性：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe 文档 — 多个鉴权头冲突：https://docs.poixe.com/cn/api-reference/introduction/errors/common/auth-header-conflict
- Poixe 文档 — 接口地址（Base URL）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe 文档 — 模型价格：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe 模型列表（2026-12-17 实测 185 个）：https://api.poixe.com/v1/models
