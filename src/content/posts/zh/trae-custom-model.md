---
title: "Trae 自定义模型怎么配置：接入 Poixe AI / OpenAI 兼容 API 教程（2026）"
pubDatetime: 2026-12-19T10:15:00Z
modDatetime: 2026-12-19T10:15:00Z
description: "Trae 添加自定义模型完整教程：设置 → 模型 → 添加模型 → 自定义模型，API 格式、Base URL 与完整 URL 开关、Model ID、API Key 怎么填，以及 401/404 报错排查。"
tags: [trae, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/trae-custom-model-cover.png"
---

![TRAE 官网首页（2026-12-19 截图）](../../../assets/images/blog/trae-custom-model-cover.png)

*Trae 官网 trae.ai 首页，2026-12-19 截图。*

Trae 是字节跳动的 AI 编程 IDE 和 Agent 工具，内置了一批主流模型，同时也支持用自己的 API Key 添加自定义模型。只要服务商提供 OpenAI Chat Completions 或 Anthropic Messages 格式的接口，就能接进来——包括像 Poixe AI 这样的中转网关，一个 Key 同时用 Claude、GPT、Gemini、DeepSeek 和 Qwen。

这篇按 Trae 官方文档逐步说明「自定义模型」每个字段填什么，配置示例用 Poixe AI（`https://api.poixe.com/v1`）。换成 OpenRouter、DeepSeek 官方或其它 OpenAI 兼容服务，步骤完全一样。

## 开始前准备

| 项目 | 值 |
|---|---|
| Trae | IDE 或 Agent 窗口，设置 > 模型 |
| API 格式 | OpenAI Chat Completions 或 Anthropic Messages |
| Base URL（OpenAI） | `https://api.poixe.com/v1` |
| Base URL（Anthropic） | `https://api.poixe.com`（不带 `/v1`） |
| API Key | Poixe AI 控制台的密钥 |
| Model ID | 从 `https://api.poixe.com/v1/models` 复制 |
| Poixe 当前行情（2026-12-19） | 186 个模型、约 106 个免费、官方价 8 折、$5 起充 |

## 第一步：打开模型管理

在 IDE 或 Agent 窗口进入 **设置 > 模型**，点 **添加模型**。弹窗里可以先选 Trae 预置的服务商（OpenAI、Anthropic、DeepSeek、OpenRouter、Ollama、硅基流动等），或者选 **自定义模型**。

Poixe AI 不在预置列表里，所以这里选 **自定义模型**。

![Trae 官方文档中的「添加模型」弹窗，顶部即 Custom Model 选项（2026-12-19 截图）](../../../assets/images/blog/trae-custom-model-2.png)

*Trae 官方文档里的添加模型弹窗：最上方是 Custom Model，下面才是各个预置服务商。*

## 第二步：填自定义模型字段

自定义模型一共有五项基础配置：

| 字段 | 接入 Poixe AI 的填法 |
|---|---|
| API 格式 | GPT/DeepSeek/Qwen/Gemini 选 `OpenAI Chat Completions`；Claude 选 `Anthropic Messages` |
| 自定义请求地址 | 关掉「完整 URL」就填 Base URL；打开就填完整端点 |
| Model ID | `/v1/models` 里的精确 ID，如 `claude-sonnet-5-5`、`deepseek-v4-flash` |
| 显示名称 | 随便起，不填默认显示 Model ID |
| API Key | Poixe AI 的密钥 |

最容易错的是「完整 URL」开关。两种填法是二选一，不能混：

- **关闭完整 URL**：只填基础地址，Trae 按 API 格式自动拼路径。
  - OpenAI：`https://api.poixe.com/v1`
  - Anthropic：`https://api.poixe.com`（Trae 自动拼 `/v1/messages`）
- **打开完整 URL**：直接填完整端地址。
  - OpenAI：`https://api.poixe.com/v1/chat/completions`
  - Anthropic：`https://api.poixe.com/v1/messages`

千万不要在 Anthropic Messages 下关着开关却填 `https://api.poixe.com/v1`——Trae 会再拼一次 `/v1/messages`，请求变成 `/v1/v1/messages`，直接 404。

2026-12-19 在 `/v1/models` 核对过的模型 ID 示例：`claude-sonnet-5-5`、`claude-haiku-5-5`、`claude-opus-5-5`、`gpt-6.2-sol`、`gpt-6.3-astra`、`gemini-3.8-flash`、`deepseek-v4-flash`、`deepseek-v4-pro`、`qwen3-coder-480b-a35b-instruct`。其中 `deepseek-v4-flash` 在 Poixe 免费，186 个模型里约 106 个是免费模型。

点「添加模型」后，Trae 会调用服务商接口检查 API Key 是否有效：通了就加入模型列表，失败会在弹窗里显示错误信息和上游返回的日志。注意这一步只验证 Key，并不验证 Model ID 或协议是否正确。

## 第三步：高级设置（可跳过）

展开「高级设置」可以调模型行为，不填就用 Trae 默认值：

| 选项 | 作用 |
|---|---|
| 模型系列 | GPT-5 / Gemini-3 / Deepseek-4 三档官方优化预设 |
| 上下文窗口（Token） | 输入、输出 token 上限 |
| 工具调用轮数 | 单个任务里最多连续调用几轮工具 |
| 图片输入支持 | 模型本身支持视觉再开 |
| 思考模式 | 强制开/关推理，或跟随模型默认 |
| 超参数 | Temperature 0–2、Top P 0–1、Top K 1–100 |

模型系列预设值得说明一下：GPT-5 预设会把 `max_tokens` 自动转成 `max_completion_tokens`，并把 Temperature 固定为 1；Gemini-3 预设按 `thought_signature` 字段解析推理内容；Deepseek-4 预设默认开启思考模式并放大上下文，但官方文档写明该预设不支持图片等多模态输入。拿不准就保持默认。

## 费用参考

Poixe 按官方价 8 折计费，$5 起充。2026-12-19 的每百万 token 输入/输出价：

| 模型 | 官方价（入/出） | Poixe 8 折（入/出） |
|---|---|---|
| `deepseek-v4-flash` | 免费 | 免费 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `gemini-3.8-flash` | $0.75 / $3.75 | $0.60 / $3.00 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |

## 常见报错排查

| 现象 | 大概率原因 |
|---|---|
| 404 | Base URL 与协议不匹配，或 `/v1` 重复拼接 |
| 401 | API Key 填错，或把别家平台的 Key 填进了 Poixe 地址 |
| 402 | Poixe 账户余额不足 |
| 429 | 触发限流或该模型额度用尽 |
| 提示 model not found | Model ID 手打出错，从 `/v1/models` 逐字复制 |
| 添加时提示密钥错误 | Key 过期或无权限，看弹窗里上游返回的日志 |

另外注意：Poixe 主接口走 Cloudflare CDN，有 120 秒强制超时。特别长的 Agent 任务可能撞上；Poixe 的 Base URL 文档列了不带 120 秒限制的副接口（如 `https://api-eu-central-1-dc8.poixe.com`），需要时可换。

## 管理已添加的模型

模型加好后，可以在模型管理面板里编辑、删除、启用或禁用。禁用不会删除配置，只是从聊天输入框的模型列表里隐藏，适合保留配置但不希望天天出现在下拉列表里。

## 参考来源

- Trae 文档：Built-in models & custom models — https://docs.trae.ai/ide/models
- Trae 文档：Models（预置服务商） — https://docs.trae.ai/docs/models?_lang=en
- Poixe AI 模型列表与价格 — https://api.poixe.com/v1/models 与 https://poixe.com/pricing（2026-12-19 查询）
- Poixe AI 文档：接口地址（Base URL） — https://docs.poixe.com/cn/api-reference/introduction/base-url.md
- Poixe AI 文档：Anthropic Messages 协议 — https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview.md
