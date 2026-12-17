---
title: "Continue 配置自定义 API：config.yaml 接中转站、apiBase 写法和报错排查（2026）"
pubDatetime: 2026-12-17T05:00:00Z
modDatetime: 2026-12-17T05:00:00Z
description: "Continue 没有设置面板，接第三方网关全靠 config.yaml：provider: openai + apiBase + apiKey 三行搞定。附可直接抄的配置、模型 ID 与价格，以及 404、401、Agent 模式不调工具的原因。"
tags: [continue-dev, coding-agents, api-gateway, setup]
draft: false
ogImage: "../../../assets/images/blog/continue-dev-config-cover.png"
---

![continuedev/continue 的 GitHub 仓库卡片](../../../assets/images/blog/continue-dev-config-cover.png)

*图：GitHub 上 continuedev/continue 仓库卡片（2026-12-17 截取），简介写着 open-source coding agent。*

Continue 是装进 VS Code 和 JetBrains 的开源编程 Agent，GitHub 上 3.7 万星。它和 Cline、Roo、Aider 有个明显区别：没有一堆输入框的设置面板，接哪个模型、用哪个地址，全都写在一个 `config.yaml` 里。听着麻烦，其实接任意 OpenAI 兼容网关就三个字段：`provider: openai`、`apiBase`、`apiKey`。

这篇讲怎么把 Continue 接到 Poixe AI（186 个模型、一个 Key、官方价 8 折），配置里该写哪些模型 ID，以及常见报错到底是谁的问题。

## 动手前先准备三样东西

| 项目 | Poixe AI 的值 |
|---|---|
| API Key | 在 `poixe.com/token` 生成 |
| API 地址（OpenAI 兼容） | `https://api.poixe.com/v1` |
| 模型 ID | 从 `GET https://api.poixe.com/v1/models` 里复制 |
| 起充金额 | $5 |
| 计费 | 8.0 折（官方美元牌价 × 0.8） |

`/v1` 不能少。Continue 的 OpenAI provider 会在 `apiBase` 后面拼 `/chat/completions`，写 `https://api.poixe.com/v1` 才是完整的 `https://api.poixe.com/v1/chat/completions`；写成 `/v1/v1` 就是 404。

## config.yaml 逐行看

Continue 官方文档对 OpenAI 兼容服务的最小写法就是 `provider: openai` 加一个 `apiBase`。接中转站、带聊天模型的完整例子：

```yaml
name: Poixe Relay
version: 0.0.1
schema: v1

models:
  - name: Claude Sonnet 5.5 (Poixe)
    provider: openai
    model: claude-sonnet-5-5
    apiBase: https://api.poixe.com/v1
    apiKey: YOUR_POIXE_API_KEY
    roles:
      - chat
      - edit
      - apply
    capabilities:
      - tool_use

  - name: GPT-6.3 Astra
    provider: openai
    model: gpt-6.3-astra
    apiBase: https://api.poixe.com/v1
    apiKey: YOUR_POIXE_API_KEY
    roles:
      - chat
```

真正起作用的是两个字段：

- **`roles`** 决定这个模型能给 Continue 的哪些功能用。`chat` 是侧边栏对话，`edit` 是行内改写，`apply` 是把模型给的 diff 落到文件上。`autocomplete` 先别加——补全几乎每次按键都会发请求，模型要够快够便宜才撑得住。
- **`capabilities`** 用来覆盖 Continue 的自动识别。**Agent 模式要调工具**，靠的就是工具调用能力，官方参考里列出的取值是 `tool_use`（还有 `image_input`）。如果 Agent 模式对自定义模型就是不调工具，多半是少了这一行。

配置文件放在用户目录的 Continue 文件夹下：macOS / Linux 是 `~/.continue/config.yaml`，Windows 是 `%USERPROFILE%\.continue\config.yaml`。当前文档用的是 YAML，旧的 `config.json` 有专门的迁移说明。改完保存，在聊天输入框上方的配置选择器里点一次 **Reload config**，或者直接重启插件。

## 配置里写哪些模型 ID

下面是 2026-12-16 抓的 Poixe 价格表，单位是每百万 token 的输入 / 输出，已经打了 8 折：

| 模型 ID | Poixe 价格（进 / 出） | 适合干什么 |
|---|---|---|
| `claude-sonnet-5-5` | $1.60 / $8.00 | 对话 + 编辑，跨文件小改动 |
| `gpt-6.3-astra` | $6.40 / $32.00 | 大重构、长时间 Agent 任务 |
| `gemini-4-neon` | $2.40 / $12.00 | 长上下文、便宜的计划 / 执行循环 |
| `deepseek-v4-flash` | $0.3582 / $1.0746 | 12 月价格表里单 token 最便宜的一档 |

ID 一定要和模型列表返回的完全一致。`claude-sonnet-5-5` 和 `claude-sonnet-5` 是两个不同价钱的模型；打错一个字符，网关直接 404，Continue 不会提示你「模型名有误」。

## 三个「配了但不好使」的情况

**1. 全是 404。** 先看 `apiBase` 是不是重复了 `/v1`（`/v1/v1`），或者漏了 `/v1`；再核对模型 ID，Continue 你写什么它就发什么，不会帮你校验。

**2. 提示 401 / 403。** `apiKey` 只填原始令牌，前面不要 `Bearer`，两头不要引号。同一个 Key 用 curl 能通、在 Continue 里不行，基本就是这个前缀的问题。

**3. GPT 系模型报「organization must be verified」之类的错误。** Continue 文档写明，对 o 系列和 gpt-5 级别模型默认走 OpenAI 的 `/responses` 接口；某些网关或账号在这条路径上会触发验证错误。这时候在对应模型下强制走 Chat Completions：

```yaml
    useResponsesApi: false
```

Poixe AI 三条协议都支持（Chat Completions、Responses、Anthropic Messages），写不写这一行都能调通，但排查故障时它是判断「问题在客户端还是模型侧」最快的一刀。

长时间 Agent 任务还要注意 **120 秒超时**：走主接口 `https://api.poixe.com` 的请求超过 120 秒会被 CDN 掐断，Continue 只会显示请求失败。做全仓重构时把 `apiBase` 换成裸机直连的副接口 `https://api-eu-central-1-dc8.poixe.com/v1`，它不过 CDN，理论上限约 600 秒。

## 先免费试，再充值

Poixe AI 目前返回 186 个模型，平台说其中 106 个可以免费用，模型 ID 后面加 `:free` 后缀。额度很紧：单次请求输入上限 4,000 token，大杯模型每天只有个位数请求，所以免费模型只适合验证「Continue 能不能读配置、能不能过认证、能不能流式回话」。只要是 Agent 模式动真代码，就该换付费模型——同一个 Key、同一个地址。

如果你同时用 Claude Code 或 Codex CLI，这个令牌在那边也能用：Claude Code 的 `ANTHROPIC_BASE_URL` 填 `https://api.poixe.com`（不带 `/v1`），Codex CLI 在 Responses 配置里填 `https://api.poixe.com/v1`。写法思路和 [Cline 接入指南](https://poixeai.github.io/blog/posts/zh/cline-openai-compatible/)、[OpenCode 自定义 provider](https://poixeai.github.io/blog/posts/zh/opencode-custom-provider-poixe/) 是同一套。

## 参考来源

- Continue 官方文档 · OpenAI provider（OpenAI 兼容 `apiBase`、`useResponsesApi`、`useLegacyCompletionsEndpoint`）：https://docs.continue.dev/customize/model-providers/top-level/openai
- Continue 官方文档 · Models 与模型角色：https://docs.continue.dev/customize/models
- Continue 官方文档 · config.yaml 参考（`apiBase`、`roles`、`capabilities`）：https://docs.continue.dev/reference
- continuedev/continue 仓库：https://github.com/continuedev/continue
- Poixe AI 模型列表（186 个，2026-12-17 核对）：https://api.poixe.com/v1/models
- Poixe AI 价格页：https://poixe.com/pricing
- Poixe AI 接口地址文档（主接口 / 副接口 / 备用接口，120 秒超时）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI 免费模型说明：https://poixe.com/products/free
