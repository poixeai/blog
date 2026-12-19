---
title: "Dify 接入 OpenAI 兼容 API：插件配置、Base URL 与 300 秒超时解决（2026）"
pubDatetime: 2026-12-19T02:15:00Z
modDatetime: 2026-12-19T02:15:00Z
description: "在 Dify 里接中转平台（比如 Poixe AI）走的是 OpenAI-API-compatible 插件。哪些字段真的要填对（API Base URL、Completion mode、Function calling、上下文长度）、Embedding/Rerank 为什么不能带 /v1，以及自托管时 300 秒读超时到底藏在哪一层。"
tags: [dify, api-gateway, troubleshooting, llm-api]
draft: false
ogImage: "../../../assets/images/blog/dify-openai-compatible-cover.png"
---

![Dify 添加 OpenAI-API-compatible 模型的表单](../../../assets/images/blog/dify-openai-compatible-cover.png)

*Dify 官方 OpenAI-API-compatible 插件 README（2026-12-19 截取）：Model Type、Model Name、API Key、API Base URL、Completion mode 和上下文长度，决定中转能不能跑通。*

Dify 自带几十家厂商的连接器，但接 API 中转站或任意 OpenAI 兼容端点，都要通过同一个插件：**OpenAI-API-compatible**（`openai_api_compatible`），在 Dify Marketplace 里可以装。它是通用适配器——不会自动发现模型，每个模型都靠手填，字段填错往往不会在保存时报错，而是在运行时报一个看不懂的错。下面是我们接 Poixe AI 时踩过的字段、Embedding/Rerank 的 `/v1` 坑，以及自托管时最常遇到的 300 秒读超时。

## 插件能接什么，怎么添加模型

一个插件覆盖五种模型类型：**LLM**、**Rerank**、**Text Embedding**、**Speech2text** 和 **TTS**。在 Marketplace 安装（或 **Integrations > Model Provider > Install model providers**），然后在供应商卡片上添加自定义模型、填凭据。保存时 Dify 会发一次真实请求校验凭据，Key 或 URL 写错会当场失败，不会留到上线才炸。Dify 文档也提醒：只有工作空间所有者和管理员能管理供应商，API Key 加密存储。

![Dify 文档「环境变量」页](../../../assets/images/blog/dify-openai-compatible-2.png)

*Dify 文档「Environment Variables」页（2026-12-19 截取）：`PLUGIN_DAEMON_TIMEOUT` 默认 600.0；插件自己的 300 秒读超时在另一个 `.env` 里，下文会讲。*

## 真正决定能不能用的字段

| 字段 | 填什么 | 说明 |
|---|---|---|
| Model Type | `LLM` | 同一插件也负责 Rerank、Text Embedding、Speech2text、TTS，每种类型单独添加一个模型 |
| Model Name | 照抄 `GET /v1/models` 里的 ID，如 `deepseek-flash`、`claude-sonnet-5-5` | 中转平台的 ID 用连字符，不是点号：`claude-sonnet-5.5` 在这里不存在 |
| API Key | 你的 Poixe 令牌 | Dify 以 Bearer 头发送 |
| API Base URL | `https://api.poixe.com/v1` | LLM 用；插件会在后面拼 `/chat/completions` 或 `/responses`。有些版本这个字段叫「API endpoint URL」 |
| Completion mode | `Chat` | `Completion` 走的是旧版 `/completions` |
| Model context size | 模型真实窗口，`deepseek-flash` 填 `1000000` | 必填；默认 4096 会悄悄截断长提示词 |
| Upper bound for max tokens | 如 `8192`，或模型的最大输出 | 限制单次回复长度 |
| Function calling | `Tool Call` 或 `Function Call` | 填了 `Not Support`，Agent 永远不会调用工具 |
| Vision Support | 带视觉的模型（如 `deepseek-flash`）选 `Support` | 否则图片块会被拒绝 |
| API Type | `Chat Completions API (/chat/completions)` 或 `Responses API (/responses)` | 供应商级开关；需要原生联网搜索时选 Responses |
| Token parameter name | `Auto`、`max_tokens` 或 `max_completion_tokens` | 新模型上自动检测可能猜错 |
| Enable request metadata | `Enabled`（可选，默认关闭） | 附带 `x-dify-app-id` 和 `x-dify-user-id` 请求头，方便网关按应用统计用量 |

插件 README 里有两条容易忽略的规则。第一，**非 LLM 类型会在内部自己拼 API 版本**：Text Embedding、Rerank、STT、TTS 的 Base URL 要填裸域名（`https://api.poixe.com`）而不是 `/v1`，否则会请求到 `/v1/v1`。第二，推理模型要声明 `Thinking Mode Support`，选「Both Modes」才会出现思考模式开关。

保存后记得去供应商页右上角的 **Default Models**，设置 **System Reasoning Model**，用到 Embedding、Rerank、STT、TTS 也各自设好。应用和节点不指定模型时就用这里的默认值；默认值为空，对应功能会直接不可用。

## 300 秒超时

LLM 节点的运行日志里通常是这句：

```text
[models] Connection Error, HTTPConnectionPool(host='...', port=1234): Read timed out. (read timeout=300)
```

或者被插件再包一层：

```text
Run failed: [openai_api_compatible] Error: PluginInvokeError: {"args":{},"error_type":"ConnectionError","message":"HTTPConnectionPool(host='...', port=1234): Read timed out."}
```

这个 `300` 不是 Dify 主 `docker/.env` 里的变量。它来自插件自己的 `.env`：仓库的 `.env.example` 写着 `MAX_REQUEST_TIMEOUT=300` 和 `MAX_INVOCATION_TIMEOUT=300`，GitHub 上多个帖子都确认改 Dify 的变量没用。一次请求要穿过好几层限制，最小那个先触发：

| 限制 | 默认值 | 设置位置 |
|---|---|---|
| 插件读超时 `MAX_REQUEST_TIMEOUT` | 300 秒 | 插件自己的 `.env`（插件目录下），不是 `docker/.env` |
| `MAX_INVOCATION_TIMEOUT` | 300 秒 | 同上 |
| `PLUGIN_DAEMON_TIMEOUT` | 600.0 秒 | Dify API 服务（`docker/.env`） |
| `PLUGIN_MAX_EXECUTION_TIMEOUT` | 600 秒 | Plugin daemon 侧，要和上面保持一致 |
| `GUNICORN_TIMEOUT` | 360 秒 | Dify API 服务；长 SSE 连接需要 |
| `APP_MAX_EXECUTION_TIME` | 3600 秒 | 整个应用单次运行 |
| `NGINX_PROXY_READ_TIMEOUT` | 3600 秒 | Dify 自带的 Nginx |

自托管 Docker 环境下，Dify discussion #35246 里给出的解法是：打开 `docker/volumes/plugin_daemon/cwd/langgenius/<openai_api_xxxx 目录>/`，把 `.env.example` 复制成 `.env`，调大 `MAX_REQUEST_TIMEOUT` 和 `MAX_INVOCATION_TIMEOUT`，然后 `docker compose down && docker compose up -d` 重启。如果是工作流或 SSE 在更晚的时候被切断，再成对调大 `PLUGIN_DAEMON_TIMEOUT` 和 `PLUGIN_MAX_EXECUTION_TIMEOUT`，必要时加 `GUNICORN_TIMEOUT`。Dify Cloud 这些值都改不了，只能缩短提示词或换更快的模型。

## 真正卡住你的可能不是 Dify

调大 Dify 的限制，并不会调大上游的限制。Poixe 主接口经过 Cloudflare，有 **120 秒强制超时**；触发后返回的是 HTML 页面而不是 JSON，在 Dify 里表现为运行失败或流式输出中途没了下文。Poixe 文档给了不经 CDN 的副接口（约 600 秒），长生成任务可以把 **API Base URL** 换成副接口，同时保持流式打开、限制 **Upper bound for max tokens**。换个更快的模型也有用：8 折后 `deepseek-flash` 高峰输入只要 $0.24/百万 Token。

## 参考来源

- Dify 官方插件仓库，OpenAI-API-compatible README — https://github.com/langgenius/dify-official-plugins/tree/main/models/openai_api_compatible
- Dify 插件 `.env.example`（MAX_REQUEST_TIMEOUT / MAX_INVOCATION_TIMEOUT）— https://github.com/langgenius/dify-official-plugins/blob/main/models/openai_api_compatible/.env.example
- Dify 文档，Model Providers（自托管）— https://docs.dify.ai/en/self-host/use-dify/workspace/model-providers
- Dify 文档，Environment Variables — https://docs.dify.ai/en/self-host/deploy/configuration/environments
- Dify GitHub Discussion #35246，300 秒读超时 — https://github.com/langgenius/dify/discussions/35246
- Dify GitHub Issue #1705，PluginInvokeError 读超时 — https://github.com/langgenius/dify-official-plugins/issues/1705
- Dify Marketplace，OpenAI-API-compatible — https://marketplace.dify.ai/plugins/langgenius/openai_api_compatible
- Poixe AI 文档，接口地址（120 秒 CDN 超时）— https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI 模型列表 — https://api.poixe.com/v1/models
- Poixe AI 定价页 — https://poixe.com/pricing
