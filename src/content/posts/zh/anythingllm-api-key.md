---
title: "AnythingLLM API Key 怎么填：自定义 OpenAI 兼容接口接入 Poixe AI 中转教程（2026）"
pubDatetime: 2026-12-19T08:35:00Z
modDatetime: 2026-12-19T08:35:00Z
description: "AnythingLLM 用 Generic OpenAI 接入 API 中转站：Base URL 填 https://api.poixe.com/v1、API Key 与模型 ID 怎么填、上下文窗口和 Max Tokens 的区别、Docker 环境变量，以及 GenericOpenAI 报错和 404 的排查方法。"
tags: [anythingllm, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/anythingllm-api-key-cover.png"
---

![AnythingLLM 官网首页（2026-12-19 截图）](../../../assets/images/blog/anythingllm-api-key-cover.png)

*AnythingLLM 官网首页（2026-12-19 截图）：MIT 协议开源，GitHub `Mintplex-Labs/anything-llm` 已有 69.4k star，最新版本 v1.21.0。*

AnythingLLM 是很多人自建本地知识库时的选择：把 PDF、笔记、表格丢进去，用大模型对着自己的文档问答，文件不用上传到别人家的 SaaS。它内置了 OpenAI、Anthropic、Gemini 等十几个厂家的预设，但如果你想接 API 中转站，要用的选项藏在下一级——**Generic OpenAI**（通用 OpenAI 兼容接口）。只要填 Base URL、API Key 和模型 ID 三个东西就能通。

这篇以 Poixe AI 的 `https://api.poixe.com/v1` 为例，五个输入框逐个讲清楚；换成任何 OpenAI 兼容网关，填法一样。

## 需要准备什么

| 项目 | 取值 |
|---|---|
| AnythingLLM | v1.21.0（GitHub 2026-12-11 发布）或更新版本 |
| LLM 提供商 | Generic OpenAI |
| Base URL | `https://api.poixe.com/v1` |
| API Key | poixe.com 后台创建的 Key |
| 计费 | 官方价 × 0.8，$5 起充，约 106 个免费模型 |

## 为什么选 Generic OpenAI，不是 OpenAI

`OpenAI` 这个选项写死了 OpenAI 自己的域名，界面上只让你填一个 Key。`Generic OpenAI` 才是给"其它所有兼容接口"准备的包装器，文档里专门加了红色警告框——"面向开发者，不懂每个字段就别用"——因为它不会帮你填默认值，上下文窗口和输出上限都得自己给。

![AnythingLLM 官方文档 OpenAI (Generic) LLM 页面（2026-12-19 截图）](../../../assets/images/blog/anythingllm-api-key-2.png)

*AnythingLLM 文档的 Generic OpenAI 页面（2026-12-19 截图）。它讲了环境变量和两个限制，但没有手把手的界面步骤。*

## 一步步填

1. 打开 AnythingLLM，点左下角 **Settings**。
2. 在 **AI Providers** 下打开 **LLM**。
3. **LLM Provider** 选 `Generic OpenAI`。
4. 填这五个框：

| 输入框 | 填什么 |
|---|---|
| Base URL | `https://api.poixe.com/v1`，API 根地址。不要带 `/chat/completions`，结尾也不要加斜杠 |
| API Key | Poixe 后台创建的 Key（`sk-...`） |
| Model context window | 模型的真实上下文长度；不填默认按 4096 算 |
| Max Tokens | 每次请求的输出上限，默认 1024 |
| Selected Model | 精确的模型 ID，比如 `deepseek-v4-flash`。下拉框没拉到列表就直接在文本框里输 |

5. 回到主界面新建一个**空工作区**，进工作区设置，**Chat mode** 先保持 `Chat`。
6. 发一句短提示（"17 加 25 等于多少"）。能回话说明连接正常，再去传文档。

Poixe 实现了 `/v1/models`（2026-12-19 查询共 185 个模型 ID），所以下拉框通常能自动加载。列表是空的，多半是 Base URL 写错或 Key 没填。

## 上下文窗口和 Max Tokens 别搞混

"能用，但回答总是被截断"基本都是这两个字段的锅，官方文档也专门拆开讲了：

- **Model context window**（环境变量 `GENERIC_OPEN_AI_MODEL_TOKEN_LIMIT`）是 AnythingLLM 拼 prompt 加历史记录时用的预算。填大了不会让模型变强，要填模型真实的上下文长度；不填默认 4096。
- **Max Tokens**（`GENERIC_OPEN_AI_MAX_TOKENS`）是每次聊天和 Agent 请求带上的输出上限，默认 1024。填 `0` 表示这个字段整个不发，用服务商自己的默认值——它既不关闭生成，也不等于限制花费。

有些较新的端点不接受 `max_tokens`，要的是 `max_completion_tokens`。不用改代码，在服务器环境变量里设 `GENERIC_OPEN_AI_MODEL_MAX_TOKEN_KEY` 再重启即可：它只改请求字段名，数值还是取 Max Tokens。

## Docker 部署的环境变量

用 Docker 或 Compose 部署时，界面上填的东西对应这些变量。AnythingLLM 在启动时读取，改完要重启容器。

| 变量 | 作用 |
|---|---|
| `LLM_PROVIDER` | `generic-openai` |
| `GENERIC_OPEN_AI_BASE_PATH` | 必填，必须带 `/v1`，不设直接抛错 |
| `GENERIC_OPEN_AI_API_KEY` | 作为 Bearer token 发送的 Key |
| `GENERIC_OPEN_AI_MODEL_PREF` | 精确的模型 ID，不设会抛错 |
| `GENERIC_OPEN_AI_MODEL_TOKEN_LIMIT` | 上下文窗口，默认 4096 |
| `GENERIC_OPEN_AI_MAX_TOKENS` | 输出上限，默认 1024 |
| `GENERIC_OPEN_AI_MODEL_MAX_TOKEN_KEY` | 改输出 token 字段名（如 `max_completion_tokens`） |
| `GENERIC_OPEN_AI_REPORT_USAGE` | 设为 `true` 会在流式请求里加 `stream_options.include_usage`（需端点支持） |
| `GENERIC_OPEN_AI_CUSTOM_HEADERS` | 额外请求头，格式 `Name:value,Other:value2` |
| `GENERIC_OPENAI_STREAMING_DISABLED` | 设为 `true` 关闭该 provider 的流式 |

## 向量模型：保持内置默认

Generic OpenAI 这个设置只管聊天。RAG 建索引用的是另一套 embedder：AnythingLLM 默认的内置 embedder 在本地跑，不花 API 钱。Poixe 的 `/v1/models`（2026-12-19 共 185 个 ID）里没有 embedding 模型 ID，所以别把 embedder 也指到同一个端点，保持本地默认，只把聊天走中转即可。流式默认开启，只有端点不支持 SSE 时才需要关。

## 常见报错排查

| 现象 | 原因 | 解决 |
|---|---|---|
| `GenericOpenAI must have a valid base path to use for the api` | 环境变量模式下没设 `GENERIC_OPEN_AI_BASE_PATH` | 设上并带 `/v1`，重启 |
| `GenericOpenAI must have a valid model set` | 界面没选模型，或没设 `GENERIC_OPEN_AI_MODEL_PREF` | 选或输入一个模型 ID |
| 每次聊天都 404 | 路径少了 `/v1`、重复（`/v1/v1`），或结尾带了 `/chat/completions/` | 原样填 `https://api.poixe.com/v1` |
| 请求路径被拼接两次 | `/v1` 后面多了斜杠 | 去掉结尾斜杠 |
| 回答在 1024 token 左右被截断 | Max Tokens 默认值 | 调大 Max Tokens |
| 流式失败、非流式正常 | 端点不支持 SSE | 设 `GENERIC_OPENAI_STREAMING_DISABLED=true` |
| 400 报 `max_tokens` 不支持 | 端点要的是 `max_completion_tokens` | 设 `GENERIC_OPEN_AI_MODEL_MAX_TOKEN_KEY` |
| 界面还显示旧的提供商 | 环境变量只在启动时读，或工作区单独覆盖了系统 LLM | 重启，检查工作区的聊天设置 |

## 在 Poixe 上要花多少钱

Poixe 按各厂商官方价的 8 折计费，$5 起充，目前约 106 个模型免费。下面是每百万 token 的价格，2026-12-19 对 Poixe 价格接口核对：

| 模型 ID | 官方价 输入 / 输出 | Poixe（×0.8） |
|---|---|---|
| `deepseek-v4-flash` | $0 / $0 | 免费 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `gpt-4o-mini` | $0.15 / $0.60 | $0.12 / $0.48 |
| `qwen3-235b-a22b` | $0.27 / $1.10 | $0.22 / $0.88 |
| `gemini-4-hydrogen` | $1.50 / $7.50 | $1.20 / $6.00 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |
| `claude-opus-5-5` | $4.00 / $20.00 | $3.20 / $16.00 |

做文档问答的话，每月主要的开销是聊天模型反复读检索出来的片段，embedding 只是一次性的小头，所以预算重点放在聊天模型上。相关阅读：[Open WebUI 接 OpenAI 兼容接口](/blog/posts/zh/open-webui-openai-api-setup/)、[LobeHub 自定义服务商](/blog/posts/zh/lobehub-api-key/)、[Poixe Base URL 填法](/blog/posts/zh/poixe-base-url-guide/)。

## 参考来源

- AnythingLLM 文档，OpenAI (Generic) LLM：https://docs.useanything.com/setup/llm-configuration/cloud/openai-generic
- AnythingLLM 文档，Embedder 概览：https://docs.useanything.com/setup/embedder-configuration/overview
- AnythingLLM 源码 `server/utils/AiProviders/genericOpenAi/index.js`（报错文案、默认值、环境变量）：https://github.com/Mintplex-Labs/anything-llm/blob/main/server/utils/AiProviders/genericOpenAi/index.js
- AnythingLLM 源码 `frontend/src/components/LLMSelection/GenericOpenAiOptions/index.jsx`（字段名称）：https://github.com/Mintplex-Labs/anything-llm/blob/main/frontend/src/components/LLMSelection/GenericOpenAiOptions/index.jsx
- AnythingLLM GitHub 仓库，star 数与最新版本 v1.21.0（2026-12-19 查询）：https://github.com/Mintplex-Labs/anything-llm
- Poixe AI 文档：https://docs.poixe.com/ · 价格页：https://poixe.com/pricing · 模型列表：https://api.poixe.com/v1/models（2026-12-19 查询）
