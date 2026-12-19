---
title: "SillyTavern 自定义 API 接入教程：接 Poixe AI 中转、选模型与报错排查（2026）"
pubDatetime: 2026-12-19T07:05:00Z
modDatetime: 2026-12-19T07:05:00Z
description: "SillyTavern 用自定义 OpenAI 兼容 API：填 https://api.poixe.com/v1、从 /v1/models 选模型、免费模型试用，以及 CHAT COMPLETION API NOT FOUND、状态检查警告、120 秒超时等常见报错的解决办法。"
tags: [sillytavern, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/sillytavern-api-setup-cover.png"
---

![SillyTavern GitHub 仓库 — 36.9k star，最新版本 1.19.1](../../../assets/images/blog/sillytavern-api-setup-cover.png)

*SillyTavern 的 GitHub 仓库页（2026-12-19 截图）：36,911 star，AGPL-3.0，最新版本 1.19.1。*

SillyTavern 是目前最流行的 LLM 聊天前端之一，GitHub 上有 3.69 万 star。很多人以为它只能接本地模型或 OpenRouter，其实它的 **Custom (OpenAI-compatible)** 连接可以指向任何 OpenAI 兼容接口——包括一个聚合 185 个模型（2026-12-19 查询）的 API 中转站。只要一个 Base URL 和一个 Key 就能接上，不用为每个厂商单独配置。

这篇把每一步写清楚：填什么、模型怎么选、报错怎么修。

## 需要准备什么

| 项目 | 填写内容 |
|---|---|
| SillyTavern | 最新版本（2026-12-19 时 GitHub 最新为 1.19.1） |
| API 类型 | Chat Completion |
| Chat Completion Source | Custom (OpenAI-compatible) |
| 端点地址 | `https://api.poixe.com/v1` |
| API Key | 在 poixe.com 后台创建的令牌 |
| 计费 | 官方价 8 折，$5 起充，约 106 个模型免费 |

## 一步步接入

1. 打开 SillyTavern，点击顶部栏的 **API Connections**（插头图标）。
2. **API** 选 `Chat Completion`。
3. **Chat Completion Source** 选 `Custom (OpenAI-compatible)`。
4. 端点 URL 填 `https://api.poixe.com/v1`。**不要**在后面加 `/chat/completions`——SillyTavern 会自己拼路径，官方文档明确提示不要加。
5. 填入你的 Poixe API Key。
6. 打开 **Available Models** 下拉框。Poixe 提供了 `/v1/models` 接口，模型列表会自动拉取（写稿时 185 个，以实时接口为准）。
7. 如果请求正常但界面提示状态检查失败，勾选 **Bypass API status check**，再点 **Test Message** 发一条测试消息。

看到测试回复就说明通了。

## 模型怎么选

Poixe 上架了 180 多个模型，覆盖 OpenAI、Anthropic、Google、DeepSeek、Moonshot、Qwen 等，统一按官方价 8 折计费。SillyTavern 的用法通常是长对话、角色卡、群聊，几个实际好用的：

| 模型 ID | 适合 | 说明 |
|---|---|---|
| `deepseek-v4-flash` | 日常角色扮演、长对话 | 便宜、响应快，角色卡遵循度高 |
| `kimi-k3` | 超长会话、中英文混用 | 上下文长，语气稳定 |
| `gemini-3.5-flash` | 快速回复、带图提示 | 支持图片输入 |
| `qwen3-235b-a22b` | 中文为主 | 中文写作自然 |
| `gpt-4o-mini` | 低成本基线 | 稳的经典选项 |
| `claude-haiku-4-5` | 文风细腻 | Claude 里最便宜的一档 |

模型 ID 会变，下拉框每次读的都是实时 `/v1/models`；找不到时也可以手动输入 ID。平台上有约 106 个免费模型，可以先跑几张角色卡再决定要不要充值。

## 常见报错与解决

### 提示 CHAT COMPLETION API NOT FOUND

基本是端点填错了。Reddit 上有人听信模型给的地址，把 `.../v4/chat/completions/` 整个填进了 Custom Endpoint，结果每次都报这个错。正确做法是只填到 `/v1`：`https://api.poixe.com/v1`。

另一个原因是 **Chat Completion Source** 选错。接通用中转必须选 `Custom (OpenAI-compatible)`，不要选 OpenAI、OpenRouter 或 Claude 预设——它们会各自套用自己的路径和鉴权方式。

### 能连上但模型列表是空的

`/v1/models` 没读到时下拉框就会空着。这时直接在手动输入框里填模型 ID 即可。Poixe 的 `/v1/models` 是公开的，列表为空通常是 URL 打错或本地网络到 `api.poixe.com` 不通。

### 能正常回复却提示状态检查警告

按官方文档，勾选 **Bypass API status check** 就不会再提示；用 **Test Message** 确认真实连通性。

### 报角色交替 / 提示格式错误

部分模型不接受连续两条 user 消息或多个 system 消息。在 SillyTavern 的 **Prompt Post-Processing** 里选 `Merge consecutive messages from the same role`，还不行再逐步升到 `Semi-strict` 或 `Strict`。文档里一共五档，从不过滤到严格交替。

### 请求 120 秒超时

Poixe 网关有 120 秒超时限制，超时会返回 HTML 错误页而不是 JSON。SillyTavern 会把 HTML 当成 JSON 解析失败，看起来像神秘报错，实际是超时。处理办法：调低单次最大回复长度、减少作为上下文的聊天条数、避免在一条回复里做超长总结续写。

### 报 401 / Key 无效

确认复制的是完整 Key，并且是 Poixe 后台创建的令牌。令牌绑定账户余额，余额为 0 的 Key 即使格式正确也会被拒绝。

## 中转站适合 SillyTavern 吗

SillyTavern 这端只说 OpenAI 协议，体验主要取决于后端。如果你希望一个 Key 同时用 Gemini、DeepSeek、Kimi、Qwen、Claude，不想给五家厂商分别绑卡，还想给同一张角色卡横向试模型，那聚合中转是省事的选择。已经有某家订阅的话，也可以直接把 Custom 端点指向它的 OpenAI 兼容地址，上面这些开关是通用的。

相关阅读：[Poixe Base URL 指南](/blog/posts/zh/poixe-base-url-guide/)、[OpenRouter 和 Poixe 对比 2026](/blog/posts/zh/openrouter-vs-poixe-ai-2026/)、[Poixe 免费模型说明](/blog/posts/zh/106-of-186-models-are-free-what-poixe-free-tier-covers/)。

## 参考来源

- SillyTavern 文档，Chat Completions / Custom OpenAI-compatible endpoint：https://docs.sillytavern.app/usage/api-connections/openai/
- SillyTavern GitHub 仓库（star 数与版本，查询于 2026-12-19）：https://github.com/SillyTavern/SillyTavern
- SillyTavern 文档源码 `Usage/API_Connections/openai.md`：https://github.com/SillyTavern/SillyTavern-Docs/blob/main/Usage/API_Connections/openai.md
- Reddit r/SillyTavernAI「GLM direct API not working」讨论（端点后缀踩坑）：https://www.reddit.com/r/SillyTavernAI/comments/1qcep9h/feeling_dumb_glm_direct_api_not_working/
- Poixe AI 文档：https://docs.poixe.com/ · 定价：https://poixe.com/pricing · 模型列表：https://api.poixe.com/v1/models（查询于 2026-12-19）
