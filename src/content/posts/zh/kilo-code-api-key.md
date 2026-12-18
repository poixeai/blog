---
title: "Kilo Code API Key 怎么设置：自带 Key、自定义 OpenAI 兼容服务商与 kilo.json 配置（2026）"
pubDatetime: 2026-12-18T23:12:00Z
modDatetime: 2026-12-18T23:12:00Z
description: "Kilo Code 既可以用官方 Gateway，也可以自带 Key。本文整理 Kilo Gateway 与个人 Key 的区别、在 VS Code 里添加 OpenAI 兼容服务商（如 Poixe AI）的步骤、CLI 的 kilo.json 写法、Chat Completions / Responses / Anthropic Messages 三种协议怎么选，以及「Invalid API Key」「Model Not Found」的排查表。"
tags: [kilo-code, api-key, cli, vs-code, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/kilo-code-api-key-cover.png"
---

![Kilo Code 的 Custom provider 弹窗：Provider ID、Display name、Base URL 与 API key](../../../assets/images/blog/kilo-code-api-key-cover.png)

*Kilo Code 的自定义服务商弹窗（官方文档截图，2026-12-19）：Provider ID、显示名称、Base URL 和 API Key。*

Kilo Code 是开源的编程 Agent，支持 VS Code、JetBrains、终端（Kilo CLI 1.0）、桌面端和网页端。装好之后它默认让你登录 Kilo 账号，走官方 Kilo Gateway 计费：500+ 模型按服务商原价透传、不加价，另有 Kilo Pass 月付订阅，1:1 换成额度。但它同时支持 **30 多个服务商**的自带 Key（BYOK），还有一个 **Custom provider** 入口，任何 OpenAI 兼容接口都能接。

所以「Kilo Code API Key」其实是两件事：Kilo Gateway 的令牌，或者你自己从模型服务商拿的 Key。这篇把两条路都讲完，包括在插件和 CLI 里把 Kilo 接到中转站（比如 [Poixe AI](https://poixe.com/pricing)）的具体步骤。

![Kilo Code 官方文档的 OpenAI 兼容服务商页面](../../../assets/images/blog/kilo-code-api-key-2.png)

*本文对照的官方文档页，2026-12-19 截取；VS Code 和 CLI 两个标签页配的是同一个自定义服务商。*

## Kilo Gateway 令牌与自有 Key 的区别

| 凭据 | 格式 | 什么时候用 |
|---|---|---|
| Kilo 账号登录 | 无（浏览器流程） | 日常使用插件或 CLI；`kilo account login` |
| Personal access token | `kilo_pat_…` | 在插件之外调用 Kilo Gateway，比如用 OpenAI SDK；有效期 1–365 天，默认 90 天 |
| 组织 Bot Key | `kilo_bot_…` | 组织共享负载，仅用于推理 |
| Legacy API Key | 30 天 JWT | 只给旧客户端，官方建议改用 PAT |
| 服务商 API Key | `sk-…`（各家不同） | 自带 Key：Anthropic、OpenAI、OpenRouter 或自定义端点 |

登录和 Key 是两回事。VS Code 里点一次 **Sign In**，插件自己就配好了；CLI 里用 `kilo account login` 走浏览器流程，`kilo account status` 查看登录状态。SSH 或无图形界面的 Linux 会自动改用设备码登录，也可以用 `kilo account login --device` 强制；Linux 下凭据存在 `~/.local/share/kilo-uts`。

## 方式一：在 VS Code 里填自己的 Key

1. 打开 **Settings**（齿轮图标），切到 **Providers** 标签页。
2. 滚到底部，点 **Custom provider**。
3. 在弹窗里填：**Provider ID**、**Display name**、**Provider API**、**Base URL**、**API key**（用 Header 鉴权时可留空）、**Models**，以及可选的 **Headers**。
4. 点 **Submit**。Kilo 会去请求该 Base URL 的 `/v1/models`，弹出可搜索的模型选择器；之后点 **Fetch models** 可以重新拉取。

**Provider API** 选哪个比想象中重要：

| Provider API | 适用 |
|---|---|
| OpenAI Compatible | Chat Completions 接口——大多数中转站和自建服务 |
| OpenAI Responses | 支持 Responses API 的 OpenAI、xAI 模型 |
| Anthropic Messages | Anthropic、MiniMax 等模型 |

用 Poixe AI 时选 **OpenAI Compatible**，Base URL 填 `https://api.poixe.com/v1`；它家的 Anthropic Messages 地址是 `https://api.poixe.com`，**不带** `/v1`。文档还特别提醒：Azure 的 GPT-5 不要用通用的 OpenAI 兼容服务商，因为 Azure 不接受这类服务商发送的 `max_tokens` 参数，要改用 Kilo 原生的 `azure` 服务商。

## 方式二：CLI 里写 kilo.json

先 `npm install -g @kilocode/cli` 安装（Kilo CLI 1.0，基于 OpenCode 分支），然后运行 `kilo`，用 `/connect` 交互式添加凭据。也可以直接写配置文件：全局是 `~/.config/kilo/kilo.json` 或 `kilo.jsonc`，项目里是 `./kilo.jsonc`，项目级优先。旧版 `opencode.json` 不再读取，老配置要搬进 `~/.config/kilo/`。

```json
{
  "$schema": "https://app.kilo.ai/config.json",
  "model": "poixe/claude-sonnet-5",
  "provider": {
    "poixe": {
      "npm": "@ai-sdk/openai-compatible",
      "env": ["POIXE_API_KEY"],
      "models": {
        "claude-sonnet-5": {
          "name": "Claude Sonnet 5",
          "limit": { "context": 200000, "output": 16000 }
        },
        "qwen3-coder-480b-a35b-instruct": {
          "name": "Qwen3 Coder 480B",
          "limit": { "context": 256000, "output": 16000 }
        }
      },
      "options": { "baseURL": "https://api.poixe.com/v1" }
    }
  }
}
```

启动前 `export POIXE_API_KEY`，或者把 `env` 换成 `"options": {"apiKey": "…", "baseURL": "…"}`。`npm` 决定协议包：Chat Completions 用 `@ai-sdk/openai-compatible`，Responses 用 `@ai-sdk/openai`，Anthropic Messages 用 `@ai-sdk/anthropic`。`limit` 只用于 Kilo 的上下文管理，请按所选模型的真实窗口填。模型名固定是 `provider-id/model-id`；Base URL 也支持完整端点，如 `https://api.poixe.com/v1/chat/completions`。

## 这把 Key 的单价

Poixe AI 公开价格接口，2026-12-19，美元/百万 Token，先官方原价后 8.0 折：

| 模型 ID | 原价 输入 / 输出 | Poixe 输入 / 输出 |
|---|---|---|
| claude-sonnet-5 | $3.00 / $15.00 | $2.40 / $12.00 |
| claude-haiku-4-5 | $1.00 / $5.00 | $0.80 / $4.00 |
| qwen3-coder-480b-a35b-instruct | $0.82 / $3.28 | $0.66 / $2.62 |

平台在 `https://api.poixe.com/v1` 列出 185 个模型（2026-12-19 核对），约 106 个免费（`model` 字段加 `:free` 后缀），$5 起充，120 秒超时。Kilo Gateway 本身是按服务商原价透传、不加价，所以哪边便宜要看具体模型——差价就在那个 8.0 折上。

## 报错排查

| 提示 | 可能原因 | 处理 |
|---|---|---|
| 「Invalid API Key」 | Key 复制带了空格，或选错了服务商 | 重新粘贴；CLI 里确认 `env` 指定的环境变量已 export |
| 「you must provide a valid api key」 | 选了服务商但没填 Key | CLI 用 `/connect`，VS Code 在 Providers 页补齐 |
| 「Model Not Found」 | 模型 ID 写错，或该端点没有这个模型 | 从 `/v1/models` 拉列表选 |
| Connection errors | Base URL 少了 `/v1`，或协议选错 | OpenAI Compatible → `…/v1`；Anthropic Messages → 不带 `/v1` |
| Azure GPT-5 报 `max_tokens` | 用了通用 OpenAI 兼容服务商 | 改用原生 `azure` 服务商，用模型 `id` 映射部署名 |
| 想看加载了什么 | 配置路径、服务商和版本 | CLI 里 `/about` 会打印路径和服务商详情 |

## 参考来源

- Kilo Code 认证文档：https://kilo.ai/docs/getting-started/setup-authentication（2026-12-19 访问）
- Kilo Code 安装文档：https://kilo.ai/docs/getting-started/installing（2026-12-19 访问）
- Kilo Code 的 OpenAI 兼容服务商：https://kilo.ai/docs/ai-providers/openai-compatible（2026-12-19 访问）
- Kilo Code CLI 参考与配置：https://kilo.ai/docs/code-with-ai/platforms/cli（2026-12-19 访问）
- Kilo 价格与 Gateway FAQ：https://kilo.ai/pricing（2026-12-19 访问）
- Poixe AI 价格接口与模型列表：https://backend.poixe.com/api/tool/price_v2、https://api.poixe.com/v1/models（2026-12-19 核对）
