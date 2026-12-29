---
title: "Step Code 自定义模型接入：StepFun 编程 Agent 怎么接到中转 API（models.json 配置全解）"
pubDatetime: 2026-12-29T05:26:00Z
modDatetime: 2026-12-29T05:26:00Z
description: "StepFun 12 月 28 日发布 Step Code Desktop：macOS/Windows 桌面端加一个 step 命令行，共用 ~/.stepcode 配置。模型可以走 Step Plan 套餐额度、开放平台 API Key，也可以走自定义模型提供方——models.json 支持 OpenAI Chat Completions、OpenAI Responses、Anthropic Messages、Google Generative AI 四种协议。本文给出接到 Poixe（188 个模型、官方价 8 折、$5 起充）的完整配置、两个默认值会配错的字段，以及踩坑清单。"
tags: [stepfun, step-code, api-gateway, coding-agent, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/step-code-custom-model-provider-cover.png"
---

![Step Code 桌面端的新建任务界面](../../../assets/images/blog/step-code-custom-model-provider-cover.png)

*Step Code 桌面端的新建任务界面（图来自 StepFun 产品页）。*

StepFun 在 2026 年 12 月 28 日发布了 **Step Code Desktop**（X 上发帖时间 14:52 UTC，北京时间晚上 10 点 52 分）。它不是一个新模型，而是一套 Agent 外壳：macOS / Windows 桌面工作区，加一个 `step` 命令行，能做长时间任务、把跨文件改动分给子 Agent 并行处理、通过 SSH 连远程机器、一条命令发布静态站点。对已经在按量付 API 费的人来说，重点在于它支持**自定义模型提供方**——也就是说，可以让它跑在中转 API 上，而不是绑死 StepFun 自家计费。

## 出了什么，试用要多少钱

- **桌面端**：macOS（Apple Silicon 与 Intel）、Windows 10 以上（x64，NSIS 安装包），版本 0.3.1，发布于 2026-12-28。发布帖还给了一个当日限量的免费额度活动：不需要订阅、每账号一次、每日限量。
- **命令行**：macOS / Linux 用 `curl -fsSL https://static-openapi.stepfun.com/stepcode/install.sh | bash`，Windows 用 `irm https://static-openapi.stepfun.com/stepcode/install.ps1 | iex`（beta）。官方文档按 CLI 0.1.9 校验，默认提供方是 `step`，默认模型是 `step-5`。
- 两端共用 `~/.stepcode/config.toml`、`models.json` 和会话记录。
- 三条计费路径：Step Plan 订阅额度、开放平台 API Key 按量付费、自定义提供方。切换模型后，后续请求按新选的提供方计费。

## 桌面端里把 Poixe 加成自定义模型

设置 → 模型（Models）→ **Add provider**，然后填：

| 字段 | 值 |
|---|---|
| Provider ID | `poixe`（小写、唯一，请求里用它标识提供方） |
| 显示名 | `Poixe AI` |
| API 地址 | `https://api.poixe.com/v1` |
| API 协议 | `OpenAI Chat Completions` |
| API Key | 你的 Poixe 令牌 |

然后点 **Fetch available models** 拉模型列表，勾你要的；展开每个模型条目可以改**上下文窗口、最大输出、压缩阈值、输入类型**。开会话前先点 **Test connection**。另外注意：提供方地址、协议、模型目录的改动一般只对新会话生效；关掉或换掉官方模型的 API Key 才可能立刻影响当前会话。

桌面端的模型页和命令行读的是同一个文件——模型页右上角 **Open config file** 就直接打开 `~/.stepcode/models.json`。

![Step Code 设置 → 模型 里的自定义提供方面板，来自 StepFun 官方文档](../../../assets/images/blog/step-code-custom-model-provider-2.png)

*StepFun 官方文档里的自定义提供方面板截图：Provider ID、API 地址、协议、Key，下面是模型目录。*

## 命令行版：~/.stepcode/models.json

改完文件，在命令行里重新打开 `/model` 让它重新加载：

```json
{
  "providers": {
    "poixe": {
      "baseUrl": "https://api.poixe.com/v1",
      "api": "openai-completions",
      "apiKey": "sk-...",
      "models": [
        { "id": "gpt-6-luna", "name": "GPT-6 Luna" },
        { "id": "claude-sonnet-5-6", "name": "Claude Sonnet 5.6" },
        { "id": "deepseek-v4-flash", "name": "DeepSeek V4 Flash" }
      ]
    }
  }
}
```

文档里点名的提供方字段：`baseUrl`（OpenAI 兼容端点要带 `/v1`；`google-generative-ai` 用 `/v1beta` 根路径）、`api`、`apiKey`、`headers`、`models`、`modelOverrides`、`compat`、`cacheRetention`（`none` / `short` / `long`）。模型字段有 `id`（必填）、`name`、`reasoning`、`contextWindow`、`maxTokens`、`cost`、`thinkingLevelMap`、`samplingParams`。

**两个默认值最容易配错：** `contextWindow` 默认 **128,000**，`maxTokens` 默认 **16,384**。如果你经中转跑长上下文模型而不改这两项，Step Code 会在远早于模型真实上限的地方开始压缩上下文、截断输出。建议逐个模型手动填。

## 四种协议，怎么选

桌面端和 `models.json` 都支持 `openai-completions`、`openai-responses`、`anthropic-messages`、`google-generative-ai`。

- **OpenAI Chat Completions**：新建提供方的默认选项，也是接中转最稳的：`baseUrl` 填 `https://api.poixe.com/v1`，Poixe 上每个模型都说这套协议。
- **Anthropic Messages**：想用 Claude 那套报文格式时用。Poixe 的 Anthropic 兼容入口是 `https://api.poixe.com`（不带 `/v1`），就是 Claude Code 里 `ANTHROPIC_BASE_URL` 填的那个地址。
- **OpenAI Responses**：先测再信。Poixe 的 Responses 是按白名单放行的：裸模型 ID 基本只放 OpenAI 系，`deepseek/deepseek-v4-flash` 这种 `provider/model` 前缀能额外解锁少数厂商。如果某个模型在 Chat Completions 下能用、换成 Responses 报 400，就是撞到白名单了。
- **Google Generative AI**：给 Gemini 原生端点用（`/v1beta` 根路径），不是给它的 OpenAI 兼容入口用的。

本地后端（Ollama、vLLM、SGLang）经常要在 `compat` 里加 `supportsDeveloperRole = false`、`supportsReasoningEffort = false`；模仿 OpenAI 接口的中转一般不需要。

## 走中转要花多少钱

Poixe 的 `/v1/models` 在 2026-12-29 是 188 个 ID，按官方价 8 折计费、$5 起充。折后编程 Agent 常用的几个是：

| Poixe 上的模型 | 官方标价（输入/输出，每百万） | 8 折后实付 |
|---|---|---|
| `gpt-6-luna` | $0.10 / $0.50 | **$0.08 / $0.40** |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `claude-sonnet-5-6` | $2.00 / $10.00 | **$1.60 / $8.00** |

免费模型也一视同仁——Poixe 官网写着目录里约 106 个免费模型，自定义提供方会一起拉到列表里，所以你可以先用便宜模型探索、改到 diff 阶段再切强模型。

## 接中转前要知道的坑

- **联网搜索会换服务。** 用自定义模型时，Step Code 会「自动使用一个免费搜索服务」，而不是 StepFun 自家搜索。想固定就在 `~/.stepcode/config.toml` 里设 `[search] provider = "auto" | "step" | "exa" | "firecrawl" | "parallel" | "tavily" | "tinyfish" | "off"`。
- **权限模式不是沙箱。** 新的交互会话默认「Approve for Me」：常规操作自动跑，检测到危险或无法分析的命令仍会问；`/permissions` 可以切成逐条确认的 Ask。文档明说权限模式不是操作系统级沙箱，只在可信目录里跑。
- **无头环境登录方式不同。** SSH、服务器或容器终端里用 `step login --no-browser` 拿授权链接。用 API Key 的话，环境变量按提供方分开（`STEP_API_KEY`、`OPENAI_API_KEY`、`ANTHROPIC_API_KEY`、`DEEPSEEK_API_KEY`、`OPENROUTER_API_KEY`、`KIMI_API_KEY` 等），再用 `--provider` 选：`step --provider poixe --model claude-sonnet-5-6`。
- **密钥会落盘。** Step 登录保存的凭据在 `~/.stepcode/auth.json`，自定义提供方的 Key 在 `models.json` 里，两个都别提交进仓库。
- **连远程服务器会装后台服务。** 第一次 SSH 连接会在远端注册用户级服务（Linux 是 `systemd`，macOS 是 `launchd`，Windows 是任务计划程序），之后连接不会重装。断开只关隧道，远端进程继续跑。

## 结论

Step Code Desktop 是一套完整的 Agent 工作区，而且留了后门：手里已有 Poixe 的 Key 的话，`models.json`（或者设置里的「Add provider」）用 `openai-completions` 一分钟就能接上，`gpt-6-luna`、`claude-sonnet-5-6` 按 8 折计费，长时间跑任务也敢开着。记得手动填 `contextWindow` 和 `maxTokens`，不测过白名单就别换 Responses 协议，让它跑命令前先看一眼权限预设。

## 参考来源

- [StepFun 在 X 的发布帖，2026-12-28：Introducing Step Code Desktop（含当日免费额度条款）](https://x.com/StepFun_ai/status/2137562420566806965)
- [Step Code 产品页 — 下载与命令行安装命令](https://platform.stepfun.ai/step-code)
- [Step Code 概览 — 桌面端与命令行的差异、核心能力](https://platform.stepfun.ai/docs/en/step-code/overview)
- [认证与模型 — 连接方式、协议、models.json 字段](https://platform.stepfun.ai/docs/en/step-code/configuration/models)
- [模型（桌面端）— Add provider 步骤与协议表](https://platform.stepfun.ai/docs/en/step-code/desktop/models)
- [step 命令 — --provider、--model、-p、--list-models](https://platform.stepfun.ai/docs/en/step-code/reference/cli)
- [发布说明 — v0.3.1，2026-12-28](https://platform.stepfun.ai/docs/en/step-code/release-notes)
- [远程服务器 — SSH 接入与后台服务](https://platform.stepfun.ai/docs/en/step-code/desktop/remote-servers)
- [Poixe AI 定价](https://poixe.com/pricing) · `/v1/models`（188 个 ID）与 `price_v2` 核对于 2026-12-29
