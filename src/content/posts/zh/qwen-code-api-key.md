---
title: "Qwen Code API Key 怎么配置：settings.json 接中转站、5 种认证方式与已经取消的免费额度（2026）"
pubDatetime: 2026-12-18T23:10:00Z
modDatetime: 2026-12-18T23:10:00Z
description: "Qwen Code 的免费 OAuth 额度早已取消，现在 OAuth 登录要 chat.qwen.ai 的 Plus 或 Pro 订阅。本文整理 5 种认证方式、用一份 ~/.qwen/settings.json 把 qwen 接到 OpenAI 兼容中转站（Poixe AI）的完整写法、模型 ID 与价格，以及 401、404、卡在认证界面的排查表。"
tags: [qwen-code, qwen, api-key, cli, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/qwen-code-api-key-cover.jpg"
---

![Qwen Code 官方宣传图：同一个编程 Agent 运行在终端、桌面/网页、聊天渠道与编辑器里](../../../assets/images/blog/qwen-code-api-key-cover.jpg)

*Qwen Code 官方 README 头图，2026-12-19 截取：终端、桌面/网页、聊天渠道和编辑器里的同一个 Agent。*

Qwen Code 是阿里开源的终端编程 Agent：在项目目录里敲 `qwen`，它就能读文件、做计划、改代码、调工具。项目另外还带桌面 App、网页端（`qwen serve`）以及 VS Code、Zed、JetBrains 插件。最新版本 **v0.30.6**（2026 年 12 月 17 日发布）。

但搜「Qwen Code API Key」出来的教程，大多漏掉了已经变了的那件事：以前免费的 Qwen OAuth 额度没了。按 2026 年 12 月 12 日更新的官方认证文档，Qwen OAuth 登录**需要 chat.qwen.ai 的 Plus 或 Pro 订阅**；项目 issue 区至今还挂着「登录界面仍在提供已停用的免费 OAuth 档位」的反馈。想按量付费，就得自己带 QwenCloud Key、Model Studio Key，或者任意一个 OpenAI 兼容 Key——中转站就是从这里接进来的。

## Qwen Code 的 5 种认证方式

首次启动的菜单（或会话里的 `/auth`）有五个一级选项：

| 方式 | 需要什么 | 怎么计费 |
|---|---|---|
| Qwen Account with Subscription | 带 chat.qwen.ai Plus 或 Pro 的 Qwen 账号 | 走订阅 |
| QwenCloud | Token Plan Key（`sk-sp-…`）或 Standard API Key；选中国（千问AI平台）还是国际（QwenCloud）要自己点 | 月度 Credit 或按量 |
| Alibaba ModelStudio | Coding Plan（周额度）、Token Plan 或 Standard API Key | 套餐或按量 |
| 第三方服务商 | 内置列表：DeepSeek、Grok、MiniMax、Z.AI、Kimi、Idealab、ModelScope、OpenRouter、Requesty | 对方定价 |
| Custom Provider | 任意 OpenAI / Anthropic / Gemini 兼容的 Base URL + Key | 对方定价 |

前四个是阿里自己的付费通道，第五个才是接中转站、本地服务或代理的入口。

## 一份文件搞定：~/.qwen/settings.json

所有配置都能写进一个文件，这样 `qwen` 启动时不用再走 `/auth`。下面这个例子把 Qwen Code 接到 [Poixe AI](https://poixe.com/pricing)：它的 OpenAI 兼容接口有 185 个模型，官方价 8.0 折：

```json
{
  "modelProviders": {
    "openai": [
      {
        "id": "qwen3-coder-480b-a35b-instruct",
        "name": "Qwen3 Coder 480B (Poixe)",
        "baseUrl": "https://api.poixe.com/v1",
        "description": "Qwen3 Coder via Poixe AI",
        "envKey": "OPENAI_API_KEY"
      }
    ]
  },
  "env": {
    "OPENAI_API_KEY": "sk-你的-poixe-key"
  },
  "security": {
    "auth": {
      "selectedType": "openai"
    }
  },
  "model": {
    "name": "qwen3-coder-480b-a35b-instruct"
  }
}
```

四个字段是关键：`modelProviders` 按协议（`openai`、`anthropic`、`gemini`）声明可用模型；`envKey` 指定存放 Key 的环境变量名；`security.auth.selectedType` 决定启动时走哪个协议；`model.name` 必须和某个 `id` 对得上。每个模型条目支持 `id`（必填）、`name`、`baseUrl`、`envKey`、`wireApi`（`chat-completions` 或 `responses`）和 `generationConfig`。

同一个文件里可以混用协议。要接 Anthropic 协议的模型，加一个 `anthropic` 条目，`baseUrl` 写 `https://api.poixe.com`——Anthropic Messages 的 Base URL **不带** `/v1`。

![Qwen Code 终端界面的 /auth「Connect a Provider」菜单](../../../assets/images/blog/qwen-code-api-key-2.jpg)

*Qwen Code 的 `/auth` 服务商菜单（官方截图）：ModelStudio、第三方服务商或自定义服务商。*

## 交互式配置，以及被删掉的 `qwen auth` 命令

选 `/auth` → **Custom Provider**，填 Base URL 和 Key 之后，Qwen Code 会自动拉取该端点的模型列表（5 秒超时的带鉴权请求，不跟随重定向）。端点列不出模型，就手动填 ID。如果直接手写 `security.auth.selectedType`，就不会安装服务商声明的能力信息，所以推理强度档位这类东西，还是走交互式配置更省事。

会话里用 `/model` 切换模型，`qwen --model "qwen3-coder-480b-a35b-instruct"` 可以按终端指定。两个容易踩的变更：独立的 `qwen auth` 命令行**已删除**（改用会话内 `/auth` 和 `/doctor`）；交互式登录失败后，`security.auth.selectedType` 可能留在文件里，导致下次启动卡在认证界面——删掉这个字段重启即可。

## 环境变量优先级，从高到低

官方文档给的顺序：

| 优先级 | 来源 | 说明 |
|---|---|---|
| 1 | 命令行参数（`--openai-api-key`） | 永远优先 |
| 2 | Shell `export` | 覆盖 `.env` 和 `settings.json` → `env` |
| 3 | `.env` 文件 | 只加载找到的第一个：`.qwen/.env`、`.env`，再退到 `~/.qwen/.env`、`~/.env` |
| 4 | `settings.json` → `env` | 仅兜底，明文保存 |

OpenAI 兼容协议的默认变量是 `OPENAI_API_KEY`、`OPENAI_BASE_URL`、`OPENAI_MODEL`，设 `OPENAI_WIRE_API=responses` 切到 Responses API。Poixe 同一把 Key 支持 Chat Completions、Responses 和 Anthropic Messages 三种协议。

## 用哪些模型，多少钱

价格取自 Poixe 公开价格接口（2026-12-19），美元/百万 Token，先官方原价后 8.0 折：

| 模型 ID | 原价 输入 / 输出 | Poixe（8.0 折）输入 / 输出 |
|---|---|---|
| qwen3-coder-480b-a35b-instruct | $0.82 / $3.28 | $0.66 / $2.62 |
| qwen3-235b-a22b-instruct-2507 | $0.27 / $1.10 | $0.22 / $0.88 |
| qwen-plus-latest | $0.11 / $0.27 | $0.09 / $0.22 |
| qwen-turbo | $0.04 / $0.08 | $0.03 / $0.06 |
| claude-sonnet-5 | $3.00 / $15.00 | $2.40 / $12.00 |

Poixe 另有约 106 个免费模型（免费页标注覆盖率 57%+，聊天类免费模型在 `model` 字段加 `:free` 后缀）、$5 起充、120 秒请求超时。写死 ID 之前先 `GET https://api.poixe.com/v1/models` 查一次。

## 报错排查（not working）

| 现象 | 原因 | 处理 |
|---|---|---|
| 401 鉴权失败 | `envKey` 指向的变量为空，或 Shell export 覆盖了文件 | `echo $OPENAI_API_KEY`；用 `--openai-api-key` 测试 |
| 404 / model not found | `baseUrl` 少了 `/v1`，或模型 ID 写错 | OpenAI 协议用 `https://api.poixe.com/v1` |
| 启动卡在认证界面 | 登录失败后 `security.auth.selectedType` 残留 | 删掉该字段重启 |
| 提示 `qwen auth` 不是命令 | 该命令行工具已删除 | 会话内用 `/auth`；`/doctor` 查看当前认证 |
| 公司网络报 TLS 错 | 代理拦截 TLS | 设 `NODE_EXTRA_CA_CERTS=/path/ca.crt`，或 `qwen --proxy <url>` |
| 加了插件/技能后出问题 | Hook、技能或 MCP 服务 | 用 `qwen --safe-mode` 隔离 |

## 参考来源

- Qwen Code 认证文档：https://qwenlm.github.io/qwen-code-docs/en/users/configuration/auth/（2026-12-12 更新，2026-12-19 访问）
- Qwen Code 排错文档：https://qwenlm.github.io/qwen-code-docs/en/users/support/troubleshooting/（2026-12-19 访问）
- Qwen Code 仓库与版本：https://github.com/QwenLM/qwen-code、https://api.github.com/repos/QwenLM/qwen-code/releases（v0.30.6，2026-12-17）
- 免费 OAuth 档位已停用的 issue：https://github.com/QwenLM/qwen-code/issues/17505
- QwenCloud 与 ModelStudio 端点：Qwen Code 认证文档 QwenCloud 一节（2026-12-19 访问）
- Poixe AI 模型列表、价格接口与免费页：https://api.poixe.com/v1/models、https://backend.poixe.com/api/tool/price_v2、https://poixe.com/products/free（2026-12-19 核对）
