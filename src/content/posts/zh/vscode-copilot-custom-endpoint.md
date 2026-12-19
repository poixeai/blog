---
title: "VS Code Copilot 自定义模型配置：用 Custom Endpoint 接 Poixe AI，一把 Key 用 186 个模型（2026）"
pubDatetime: 2026-12-19T23:20:00Z
modDatetime: 2026-12-19T23:20:00Z
description: "VS Code Copilot 自带 Key（BYOK）接中转教程：Chat: Manage Language Models → Add Models → Custom Endpoint（vendor 填 customendpoint），apiType 选 chat-completions / responses / messages，chatLanguageModels.json 用 https://api.poixe.com/v1，Copilot harness 开关、企业策略，以及模型不出现在选择器的排查表。2026-12-20 核对。"
tags: [vscode, github-copilot, byok, custom-endpoint, api-key, tutorial]
draft: false
ogImage: "../../../assets/images/blog/vscode-copilot-custom-endpoint-cover.webp"
---

![VS Code 官方文档封面：Add model providers and local models](../../../assets/images/blog/vscode-copilot-custom-endpoint-cover.webp)

*VS Code 官方文档封面图。来源：code.visualstudio.com。*

VS Code 里的 GitHub Copilot 现在给中转 Key 开了正门。从 VS Code 1.122（2026 年 5 月 28 日）起，**Custom Endpoint** 提供商进入 Stable，而且 BYOK 不用登录 GitHub 账号也能用：选一种 API 类型（Chat Completions、Responses 或 Anthropic Messages），填好 Key，你的模型就会和 Copilot 自带模型一起出现在选择器里。

Poixe AI 在同一个 Key 上三种协议都通，所以配置下来大概十分钟：一个端点、186 个模型 ID（12 月 20 日查 `/v1/models`），官方价 8 折。

## BYOK 在 VS Code 里到底管什么

Bring Your Own Key（BYOK）把任何兼容的模型服务接进来，同时保留 VS Code 的聊天体验和工具。官方文档把边界写得很直白：BYOK 只作用在**聊天和 utility 任务**（生成标题、commit message、意图识别）。语义搜索、内联补全和任何依赖 embedding 的功能，仍然需要 GitHub 账号和 Copilot 订阅——这些不吃 BYOK。

另外：Custom Endpoint 取代了旧的 OpenAI Compatible 提供商，之前写在 `github.copilot.chat.customOAIModels` 里的模型会迁移成一个 OpenAI Compatible 分组。

## 把 Poixe AI 加进 Copilot

官方流程一共七步，前六步每台机器做一次。

![VS Code 文档「Add a custom endpoint model」章节：七步流程和 chatLanguageModels.json 示例](../../../assets/images/blog/vscode-copilot-custom-endpoint-2.png)

*VS Code 文档里 Custom Endpoint 的七步流程和配置示例。来源：code.visualstudio.com，2026-12-20 截图。*

1. 打开 Language Models 编辑器：点模型选择器里的齿轮图标，或命令面板运行 **Chat: Manage Language Models**。
2. 选 **Add Models**，再选 **Custom Endpoint**。
3. 输入分组名——模型选择器里显示的那个标签，比如 `Poixe AI`。
4. 输入端点的显示名和 API Key，VS Code 随后会打开 `chatLanguageModels.json`。
5. 选择 API 类型：**Chat Completions**、**Responses** 或 **Messages**。
6. 在 `chatLanguageModels.json` 里改模型条目，保存。
7. 在聊天模型选择器里选这个模型；没立刻出现就重启 VS Code。

下面是一份用 Chat Completions 接 Poixe 的配置。Key 用 `${input:...}` 变量，配置文件里不要写明文 Key：

```json
[
  {
    "name": "Poixe AI",
    "vendor": "customendpoint",
    "apiKey": "${input:poixeApiKey}",
    "apiType": "chat-completions",
    "models": [
      {
        "id": "claude-sonnet-5-5",
        "name": "Claude Sonnet 5.5 (Poixe)",
        "url": "https://api.poixe.com/v1/chat/completions",
        "toolCalling": true,
        "vision": true,
        "maxInputTokens": 200000,
        "maxOutputTokens": 64000
      }
    ]
  }
]
```

三个细节决定能不能跑起来：

- `vendor` 必须是 `customendpoint`，写错会悄悄变成别的类型。
- `url` 要填**完整端点地址**，带路径：`https://api.poixe.com/v1/chat/completions`，不能只填 base URL。只填域名的话 VS Code 会按 API 类型补路径、缺 `/v1` 时自动插入 `/v1`——能用，但三种 API 类型混用时别赌这个。
- `maxInputTokens + maxOutputTokens` 不能超过模型的上下文窗口，VS Code 拿两者之和当上下文长度显示。上面的数字是官方示例的写法，按你选的模型改。

要加模型就往 `models` 数组里继续追加同样结构的条目，比如 `gemini-3.8-flash`、`deepseek-v4-flash`、`gpt-6.3-astra`、`kimi-k3`。文档还列了一批可选项：`thinking`、`streaming`（默认开）、`supportsReasoningEffort`（加了会出现 Thinking Effort 选择）、`reasoningEffortFormat`、`editTools`（`find-replace`、`multi-find-replace`、`apply-patch`、`code-rewrite`）、`contextWindow`、`modelOptions`。

## Chat Completions、Responses 还是 Messages？

Poixe 三条路径都开了，而且 VS Code 按你选的 API 类型决定发哪种鉴权头：

| API 类型 | Poixe 地址 | VS Code 发的头 |
|---|---|---|
| `chat-completions` | `https://api.poixe.com/v1/chat/completions` | `Authorization: Bearer <key>` |
| `responses` | `https://api.poixe.com/v1/responses` | `Authorization: Bearer <key>` |
| `messages` | `https://api.poixe.com/v1/messages` | `x-api-key: <key>` |

Poixe 在 `/v1/messages` 上两种头都认：不带 Key 会返回 HTTP 400 `Incorrect API key provided`；带 `x-api-key: sk-test` 或 `Authorization: Bearer sk-test` 也是同一个 400（卡在 Key 校验，而不是拒收头部格式），12 月 20 日实测。Claude 系模型走 Messages 最原生，其余模型先用 Chat Completions。

Responses 有个坑：它默认是有状态的，VS Code 只发新历史加 `previous_response_id`。文档要求无状态服务器设 `"statefulResponses": false`，否则可能出现工具调用丢失的报错。Poixe 文档没写是否保留响应状态，所以如果 Responses 路径下工具调用开始报错，先把它设成 `false`，别急着怪模型。

如果网关需要非标准请求头，用 `requestHeaders` 配合 `${apiKey}` 占位符；填了这类常见鉴权头，VS Code 就不会再发默认推定的那个头，避免出现两份凭据。

## Copilot harness 要开开关（还有企业策略）

这一步最容易漏。不同 agent harness 下 BYOK 的行为不一样：

| Harness | 需要什么 |
|---|---|
| Copilot harness | 打开 `chat.agentHost.byokModels.enabled`（实验功能）；SSH、dev tunnel、WSL 这类远程会话还要 `chat.agentHost.byokModels.directEndpoints.enabled`（实验功能） |
| Claude 或 Codex harness | 按各自 harness 的要求另配，编辑器里加模型不会自动配好它的认证 |
| Local harness | 不用开开关、不用登录 GitHub、不需要 Copilot 计划；但 Local harness 计划下线，早晚要迁到 Copilot harness |

Copilot Business / Enterprise 账号的，管理员得先在 GitHub 的 Copilot policy settings 里启用 **Bring Your Own Language Model Key in VS Code** 策略，才能加 provider。

文档 FAQ 明确说：BYOK 模型不需要 Copilot 计划、不需要登录 GitHub 账号也能在聊天里选用；只是依赖 Copilot 服务的功能依旧锁着。

## 模型不出现在选择器、请求报错怎么办

| 现象 | 先查这里 |
|---|---|
| 选择器里没这个模型 | 给 Agent 用必须 `toolCalling: true`，不支持工具调用的模型不会出现在 Agent 的选择器 |
| 保存后还是没有 | 打开 `chat.agentHost.byokModels.enabled`，然后重载窗口 |
| 企业版：Add Models 是灰的 | 管理员策略没开 |
| 报 `Incorrect API key provided`（HTTP 400） | `${input:...}` 变量没填、Key 粘漏了，或者 `apiType` 对应的鉴权头不对 |
| 端点 404 | `url` 少了 API 路径，或者路径和 `apiType` 对不上 |
| Responses 下工具调用断掉 | 设 `"statefulResponses": false` |
| 聊天里报错看不清原因 | 看 Copilot 日志或 chat interaction，拿准确的 HTTP 状态码 |

## 用 Poixe Key 每轮任务多少钱

下表是官方价打 8 折后、每百万 Token 的单价（12 月 20 日价格接口核过）：

| 模型 | 输入 | 输出 | 10 万入 + 1 万出 |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| deepseek-v4-flash | $0.24 | $0.96 | $0.034 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

同一把 Key 覆盖整张模型清单：186 个模型、约 106 个带每日免费额度、$5 起充。同一把 Key 也能给 Claude Code（Anthropic Messages 用 `https://api.poixe.com`，不带 `/v1`）和 Codex CLI（`https://api.poixe.com/v1`）用，VS Code、终端和 Agent 共用一个钱包。

## 参考来源

- [VS Code 文档 — Add model providers and local models](https://code.visualstudio.com/docs/agent-customization/model-providers)（BYOK 范围、Custom Endpoint 步骤、`chatLanguageModels.json` 字段说明、鉴权头规则、`statefulResponses`、harness 与策略说明；页面标注 2026-12-15，2026-12-20 查）
- [VS Code 文档 — AI language models in VS Code](https://code.visualstudio.com/docs/copilot/customization/language-models)（模型选择器、`chat.utilityModel` / `chat.utilitySmallModel`、BYOK 的 utility 任务；2026-12-20 查）
- [Visual Studio Magazine — VS Code 1.122 Lets BYOK Work Without GitHub Sign-In](https://visualstudiomagazine.com/articles/2026/05/29/vs-code-1-122-lets-byok-work-without-github-sign-in.aspx)（Custom Endpoint 进 Stable；内联补全与 NES 仍需登录；2026-05-29）
- [microsoft/vscode #316189](https://github.com/microsoft/vscode/issues/316189)（Custom Endpoint：Chat Completions / Responses / Messages 支持）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [价格页](https://poixe.com/pricing)（186 个模型 ID、8 折、$5 起充，2026-12-20 查）；[免费模型](https://poixe.com/products/free)（约 106 个，2026-12-17 查）
- 本站相关：[JetBrains AI Assistant API Key](/blog/posts/zh/jetbrains-ai-assistant-api-key/)、[Warp 自定义推理端点](/blog/posts/zh/warp-custom-inference-endpoint/)、[Obsidian Copilot API Key](/blog/posts/zh/obsidian-copilot-api-key/)
