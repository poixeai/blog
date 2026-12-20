---
title: "Factory Droid 自定义模型配置：用 BYOK 接 Poixe AI，Free 套餐一把 Key 跑 186 个模型（2026）"
pubDatetime: 2026-12-20T02:10:00Z
modDatetime: 2026-12-20T02:10:00Z
description: "Factory Droid 的 Custom Models (BYOK) 把自定义模型写在 ~/.factory/settings.json 的 customModels 里，Free 套餐就是自带推理。接 Poixe AI：baseUrl 填 https://api.poixe.com/v1，一把 Key 用 186 个模型，官方价 8 折（2026-12-20 核对）。"
tags: [factory, droid, byok, openai-compatible, api-key, tutorial]
draft: false
ogImage: "../../../assets/images/blog/factory-droid-custom-models-cover.png"
---

![Droid CLI 欢迎界面 v1.16.0](../../../assets/images/blog/factory-droid-custom-models-cover.png)

*Droid CLI 欢迎界面（v1.16.0）：右侧是当前模型，中间是输入框。来源：docs.factory.ai quickstart，2026-12-20 截图。*

Factory 的 Droid 是一个带桌面端的 Agent 编程 CLI，官方模型按「倍率」和滚动限额计费，但它也有一套完整的 BYOK：**Custom Models (BYOK)** 允许你把任意 OpenAI 或 Anthropic 兼容端点写进 `~/.factory/settings.json`，而 **Free** 套餐的官方描述就是「自带推理（bring your own inference）」。所以用中转站的思路很自然：一把 Poixe AI 的 Key，186 个模型 ID，官方价 8 折，$5 起充。

这篇给可直接复制的配置，以及真正会影响行为的字段和几个常见坑（模型不出现、`custom:` ID 跑错模型、旧 config.json 覆盖）。

## 三种添加方式，写的都是同一个文件

1. **CLI：** 输入 `/settings` 打开 **Custom models**，或 `/model` → **Manage custom models** → **Add model**，选 provider、填字段、保存。
2. **桌面端：** **Settings → Custom Models → Add Model**，用 Form 视图或切到 **JSON** 直接改对象。
3. **配置文件：** 手动往 `~/.factory/settings.json` 的 `customModels` 数组里加条目。文档说设置改动会通过文件监听自动生效。

保存后，模型会出现在 `/model` 的 **Custom Models** 分组里，名字就是 `displayName`。Key 只存在本机、不上传 Factory 服务器；个人自定义模型只在 Droid CLI 和桌面端可用，不会出现在 Factory 的网页端或手机端。

## Poixe 的配置

把下面这段加进 `~/.factory/settings.json`（文件里原有的其它内容保留）：

```json
{
  "customModels": [
    {
      "model": "claude-sonnet-5-5",
      "displayName": "Sonnet 5.5 [Poixe]",
      "baseUrl": "https://api.poixe.com/v1",
      "apiKey": "${POIXE_API_KEY}",
      "provider": "generic-chat-completion-api",
      "maxOutputTokens": 16384
    },
    {
      "model": "gpt-6.3-astra",
      "displayName": "GPT-6.3 Astra [Poixe]",
      "baseUrl": "https://api.poixe.com/v1",
      "apiKey": "${POIXE_API_KEY}",
      "provider": "generic-chat-completion-api",
      "maxOutputTokens": 32000
    }
  ]
}
```

然后在 shell 里导出 Key：`export POIXE_API_KEY=...`。`${VAR_NAME}` 会由 Droid 从环境变量展开，Key 不用写进文件。Poixe 的 `baseUrl` 是 `https://api.poixe.com/v1`（OpenAI Chat Completions 兼容基地址），路径由 Droid 自己拼。

![Factory 文档 Custom Models (BYOK)：三种添加方式与 customModels 配置示例](../../../assets/images/blog/factory-droid-custom-models-2.png)

*Factory 的 Custom Models (BYOK) 文档：CLI、桌面端和配置文件三条路径，以及 `customModels` JSON 配置。来源：docs.factory.ai/model-independence/byok，2026-12-20 截图。*

文档里一共四种 `provider`，选哪个决定了请求的线格式：

| `provider` | 接口格式 | 接 Poixe 时怎么用 |
|---|---|---|
| `generic-chat-completion-api` | OpenAI Chat Completions | 默认选它，`baseUrl` 填 `https://api.poixe.com/v1` |
| `openai` | OpenAI Responses API | 想走 `https://api.poixe.com/v1/responses` 时用 |
| `anthropic` | Anthropic Messages（`/v1/messages`） | 只放 Claude 条目，`baseUrl` 填 `https://api.poixe.com`（**不带** `/v1`） |
| `bedrock-converse` | AWS Bedrock Converse | 给 Bedrock 账号用的，不是 Poixe |

走 Anthropic 路线时注意 baseUrl 末尾不含 `/v1`，和 Claude Code 的 `ANTHROPIC_BASE_URL` 一致。Droid 默认用 `x-api-key` 头；如果网关要求 `Authorization: Bearer`，加 `"authMode": "bearer"`（只对非 Bedrock 的 `provider: "anthropic"` 有效）。

## 示例之外值得认识的字段

- **`id`**：可选。填了就必须以 `custom:` 开头，`droid exec` 和 `--model` 用它选模型；两个条目 ID 重复时选靠前的那个。
- **`maxOutputTokens` 与 `maxContextLimit`**：Droid 会把对话压缩到不超过 `maxContextLimit`。但压缩仍然从你的压缩 token 上限（默认 250,000）开始，所以调大 `maxContextLimit` 不会让压缩变晚。如果你的服务商把输出 token 也算进上下文窗口，`maxContextLimit` 要填「窗口减去 `maxOutputTokens`」。不填且 Droid 不认识这个模型时，它会按 250,000 或你的压缩上限中较大者估算。
- **`noImageSupport`**：`generic-chat-completion-api` 默认是 `true`，`anthropic`、`openai`、`bedrock-converse` 默认 `false`。想让 Chat Completions 模型支持图片输入，要显式设为 `false`。
- **`extraHeaders` / `extraArgs`**：附加 HTTP 头（例如无 Key 端点用 `Authorization` 头）或服务商特有参数（`temperature`、`top_p`）。
- **`apiKeyHelper`**：一条 shell 命令，stdout 当 Key 用，按 TTL（默认 5 分钟）刷新并在 401 后刷新一次。只在个人设置和 org 管理设置里生效，项目级、文件夹级设置会被剥掉，防止克隆来的仓库在你机器上执行命令。
- **`reasoningEffort` / `enableThinking` / `thinkingMaxTokens`**：模型和服务商支持时才有意义；文档明确说 `droid exec` 的 `-r` / `--reasoning-effort` 对自定义模型不生效。

## droid exec 与 `custom:` 前缀

无头运行时要传 `droid exec --help` 在 **Custom Models** 下打印的 ID：

```bash
droid exec --model "custom:Sonnet-5.5-[Poixe]-0" "summarize this repo"
```

不设 `id` 时，Droid 会用 `displayName`（没填就用 `model`）去掉首尾空格、把空白换成连字符，再加 `custom:` 前缀和序号。写错一个 `custom:` ID 可能会静默回退到别的模型（通常是默认模型），只给一条警告——从 `--help` 里复制，别自己按显示名拼。

## 不生效时按这几条排查

- **一个模型一条配置。** Droid 没有模型发现步骤，`customModels` 数组就是整个 `/model` 选择器。Vercel 的 AI Gateway 接入文档写得很直白：「Droid 不做模型发现，想用几个网关模型就加几条。」
- **模型没出现在选择器：** 先查 JSON 语法，再确认必填字段（`model`、`provider`；非 Bedrock 还需要 `baseUrl`）。设置改动会自动监听。
- **报 "Invalid provider"：** 只能是 `anthropic`、`openai`、`generic-chat-completion-api`、`bedrock-converse` 四个之一。
- **旧 `config.json`：** Droid 启动时会把 `~/.factory/config.json`（`custom_models`、`base_url` 这种下划线字段）里的模型拷到 `settings.json`，之后对已拷过的模型的修改会被忽略。后续都改 `settings.json`。
- **小模型：** Factory 文档提示，参数低于 30B 的模型在 Agent 编程任务上表现明显更差。
- **org 管理设置：** 在 org 管理的配置里，自定义模型不能用静态 `apiKey`，只能 `${VAR_NAME}`、`apiKeyHelper`、无 Key 端点或 Bedrock。Enterprise 还可以直接限制自定义模型、base URL 和 provider。
- **提示缓存与费用：** `anthropic` / `openai` 官方 provider 会尝试走官方提示缓存；`generic-chat-completion-api` 是否有缓存看服务商。在 CLI 里用 `/cost` 查缓存命中。

## 用 Poixe Key 跑 Droid 多少钱

Poixe 按官方价 × 0.8 计费（2026-12-20 查价格接口）。在 Free 套餐下，自定义端点由你自己的服务商计费，不扣 Factory 额度：

| 模型 ID | 输入 / 百万 | 输出 / 百万 | 100K 入 + 10K 出 |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| deepseek-v4-flash | $0.24 | $0.96 | $0.034 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| gpt-6.2-sol | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

对比 Factory 个人套餐：Free $0（自带推理）、Pro $20/月、Plus $100/月（约 5 倍 Pro 用量）、Max $200/月（约 10 倍 Pro 用量）；Teams 是 $60/月/团队 外加每人 $40/月。付费档买的是 Factory 托管推理，用 5 小时、7 天、30 天三个滚动限额控制用量，Extra Usage 是预付费额度，$10 起。只想用自己的 Key 跑 Droid，配 Free 档就够了。

## 参考来源

- [Factory 文档 — Custom Models (BYOK)](https://docs.factory.ai/model-independence/byok)：自定义模型、字段、provider、apiKeyHelper、Anthropic bearer 鉴权、Bedrock、提示缓存、排错（2026-12-20 查）
- [Factory 文档 — Available Models](https://docs.factory.ai/models) 与 [Factory Router](https://docs.factory.ai/model-independence/factory-router)：托管模型倍率与路由 BYOK（2026-12-20 查）
- [Factory 文档 — Individual Plans](https://docs.factory.ai/pricing) 与 [factory.com/pricing](https://factory.com/pricing)：Free/Pro/Plus/Max/Teams 档位、滚动限额、Extra Usage（2026-12-20 查）
- [Factory 文档 — Droid Exec 概览](https://docs.factory.ai/droid-exec/overview)：`custom:` ID、`--model`、推理档位说明（2026-12-20 查）
- [Vercel — Factory Droid with AI Gateway](https://vercel.com/docs/ai-gateway/coding-agents/droid)：「Droid does no model discovery」（2026-12-20 查）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [价格页](https://poixe.com/pricing)：186 个模型 ID、8 折、$5 起充（2026-12-20 查）；[免费模型](https://poixe.com/products/free)（约 106 个）
- 站内相关：[Amp Model Routing 自定义 URL](/blog/posts/zh/amp-model-routing-custom-url/)、[Poixe base URL 说明](/blog/posts/zh/poixe-base-url-guide/)、[Claude Code 接 Poixe](/blog/posts/zh/using-one-api-key-for-claude-code-and-codex-cli/)
