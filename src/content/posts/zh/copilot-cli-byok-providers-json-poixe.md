---
title: "GitHub Copilot CLI 接入自己的 API Key：providers.json 配置 Poixe 模型，三个协议实测"
pubDatetime: 2026-12-27T18:20:00Z
modDatetime: 2026-12-27T18:20:00Z
description: "GitHub Copilot CLI 没有 --base-url，要换自己的 API Key 只能写 ~/.copilot/providers.json（providers + models 两个数组）。本文给出 Poixe 的可用配置：OpenAI 兼容走 https://api.poixe.com/v1，Claude 走 type anthropic 的 https://api.poixe.com，并实测三个协议的返回结果、wireApi responses 的坑、apiKeyCommand 与常见报错。"
tags: [github-copilot, copilot-cli, byok, api-key, poixe]
draft: false
ogImage: "../../../assets/images/blog/copilot-cli-byok-providers-json-poixe-cover.png"
---

![GitHub Docs 页面「Adding LLM models to GitHub Copilot CLI」：三种 provider 类型表格与 providers.json 示例](../../../assets/images/blog/copilot-cli-byok-providers-json-poixe-cover.png)

*GitHub Copilot CLI 的 BYOK 文档：三种 provider 类型和 providers.json 示例。截图 docs.github.com，2026-12-28。*

Copilot CLI 没有 `--base-url` 参数。想让它用自己的中转 key，官方支持的做法是一个**模型供应商注册文件**：`~/.copilot/providers.json`，在「Adding LLM models to GitHub Copilot CLI」里有完整字段说明。配好之后，你的模型会和 GitHub 托管的模型一起出现在 `/model` 选择器里，也能用 `copilot --model 供应商/模型ID` 直接启动。

下面是把 Poixe AI 接进去的配置、三个协议各该走哪个，以及三个会「静默失败」的坑。

## Copilot CLI 的 BYOK 到底是什么

文档列了三种加模型的方式：

- **Ollama 自动发现**：CLI 默认探测 `http://127.0.0.1:11434`，扫到什么就加进选择器。
- **手动配置供应商（BYOK）**：用你自己的凭据和端点，写在 `providers.json` 里。
- **从选择器安装本地模型**：公测中、仅 Windows（MAI Code 1.1 Flash、Flint NVFP4），要 NVIDIA GPU。

只有第二种和「换一家 API」有关。文件里两个数组：`providers`（连接）和 `models`（选择器里的条目）。只要文件里有条目，它的优先级就高于旧的 `COPILOT_PROVIDER_*` 环境变量。

![GitHub Docs「CLI configuration directory」页：providers.json 小节、明文凭据警告、providers/models 顶层表](../../../assets/images/blog/copilot-cli-byok-providers-json-poixe-2.png)

*配置参考页：明文凭据警告、`COPILOT_PROVIDERS_CONFIG` 与 `providers`/`models` 结构。截图 docs.github.com，2026-12-28。*

## 一份能用的 Poixe providers.json

Poixe 同一笔余额有两种 URL 形态，所以这份文件声明了两个供应商：一个 OpenAI 兼容，一个 Anthropic 兼容。

```json
{
  "providers": [
    {
      "name": "poixe",
      "type": "openai",
      "baseUrl": "https://api.poixe.com/v1",
      "apiKeyCommand": "cat ~/.config/poixe/key",
      "wireApi": "completions"
    },
    {
      "name": "poixe-claude",
      "type": "anthropic",
      "baseUrl": "https://api.poixe.com",
      "apiKeyCommand": "cat ~/.config/poixe/key"
    }
  ],
  "models": [
    {
      "id": "gpt-6.3-astra",
      "provider": "poixe",
      "maxPromptTokens": 200000,
      "maxOutputTokens": 32000,
      "capabilities": { "supports": { "toolCalls": true, "streaming": true, "vision": true } }
    },
    {
      "id": "deepseek-v4-flash",
      "provider": "poixe",
      "maxPromptTokens": 110000,
      "maxOutputTokens": 16000,
      "capabilities": { "supports": { "toolCalls": true, "streaming": true } }
    },
    {
      "id": "claude-sonnet-5-6",
      "provider": "poixe-claude",
      "maxPromptTokens": 200000,
      "maxOutputTokens": 64000,
      "capabilities": { "supports": { "toolCalls": true, "streaming": true, "vision": true } }
    }
  ]
}
```

两个细节决定成败：

- **`baseUrl` 要带 API 前缀。** OpenAI 兼容类型文档要求写到 `https://api.poixe.com/v1`，和官方例子 `https://api.openai.com/v1` 一样；Anthropic 类型的官方例子是 `https://api.anthropic.com`，所以 Poixe 这里写 `https://api.poixe.com`，**不带 `/v1`**（Poixe 的 Messages 挂在 `/v1/messages`，前缀由它自己补）。
- **用 `apiKeyCommand` 而不是 `apiKey`。** 参考页明确写了：文件里的 key、bearer token、header 值都是明文，写成 `$MY_API_KEY` 只会被当成字面字符串，不会读环境变量。`apiKeyCommand` 会在每次请求前执行命令、取 stdout 当 key，可以把 key 留在文件外。文档还提醒：用了 `apiKeyCommand` 的供应商，CLI 不会去问它的模型列表，所以模型要自己全部声明。

## 走哪个协议：这里最容易踩坑

`wireApi` 默认是 `"completions"`；改成 `"responses"` 就会把 OpenAI 类型供应商切到 `/v1/responses`。在 Poixe 上这直接改变了允许范围——网关对每个 (供应商, 协议) 组合有硬白名单，Claude 的 ID 发到 Responses 路由，根本没到模型就被拒了。

我们用普通 Poixe key 在 **2026-12-28 02:02–02:05 CST（即 12-27 18:02–18:05 UTC）**测了三条路由，单次非流式请求，输出上限 16 token：

| 路由 | 模型 | 结果 |
|---|---|---|
| `POST /v1/chat/completions` | `gpt-6.3-astra` | 200，2.1 s |
| `POST /v1/chat/completions` | `deepseek-v4-flash` | 200，1.2 s |
| `POST /v1/chat/completions` | `claude-sonnet-5-6` | 503 `model_overloaded`，重试 6 次全 503 |
| `POST /v1/chat/completions` | `claude-opus-5-6`、`claude-haiku-5-5` | 503 `model_overloaded`，各 2 次全 503 |
| `POST /v1/responses` | `gpt-6.3-astra` | 200，2.2 s |
| `POST /v1/responses` | `gpt-4o-mini` | 200，2.9 s |
| `POST /v1/responses` | `claude-sonnet-5-6` | 400 `Model claude-sonnet-5-6 is not allowed for provider default under relay format openai_responses` |
| `POST /v1/messages` | `claude-sonnet-5-6` | 200，3.6 s |

所以今天能用的配置就是最朴素那种：**OpenAI 系模型走 `completions`，Claude 走 `anthropic` 类型。** 503 只出现在这个时间窗口里 Chat Completions 上的 Claude ID，当成「Claude 该走原生 Messages 路由」的理由即可，别当成这条路永久不可用。

## 每个模型值得填的字段

参考页里只有 `id` 和 `provider` 是必填，其余都是调优项：

| 字段 | 作用 |
|---|---|
| `id` | 你在 CLI 里选的名字（`poixe/gpt-6.3-astra`），同一供应商内唯一 |
| `wireModel` | 真正发给上游的模型名，`id` 是别名时用 |
| `modelId` | CLI 认识的模型名，用来套用它的能力默认值 |
| `maxPromptTokens` | 输入预算；未知模型默认 128000，可能超过模型实际上限 |
| `maxOutputTokens` | 输出预算，推理模型还会再压一层 |
| `capabilities.supports.toolCalls` | 声明函数调用，Copilot CLI 要用 |
| `capabilities.supports.streaming` | 流式，自定义模型基本必需 |
| `capabilities.supports.vision` | 图片输入，未知时默认 false |

另外两条小规则：供应商 `name` 里不能有 `/`；模型的 `provider` 必须与某个供应商的 `name` 完全一致。改完文件要重启 CLI。

## 选中它，以及不显示时怎么查

```bash
copilot --model poixe/gpt-6.3-astra     # 用 BYOK 模型启动
copilot --model poixe-claude/claude-sonnet-5-6
```

会话里用 `/model` 打开选择器，你的条目会排在 GitHub 托管模型旁边。删供应商前先用 `/model --global` 换个默认。

| 症状 | 原因 |
|---|---|
| 选择器里没有模型 | `provider` 与某个 `name` 不匹配，或没重启 CLI |
| 供应商配置被忽略 | `providers.json` 不是合法 JSON——参考页允许的只有标准 JSON，不像 `settings.json` 支持 JSONC |
| 担心 key 写进文件 | 用了 `$MY_API_KEY`，文档说那只是字面文本；改用 `apiKeyCommand` |
| 请求 404 | OpenAI 类型 `baseUrl` 少了 `/v1`，或 Anthropic 类型多写了 `/v1` |
| 400 is not allowed for provider default under relay format openai_responses | `wireApi: "responses"` 配了 Claude 模型 |
| 上下文超长 | 小模型没改 `maxPromptTokens`，吃了 128000 默认值 |

文件路径也可以用 `COPILOT_PROVIDERS_CONFIG` 指定，文档说这是显式覆盖：它优先于默认文件和旧的环境变量方式。我们查 npm 上 CLI 包的当前版本是 1.0.129（2026-12-28）。

## 这把 key 在 Copilot CLI 背后多少钱

每百万 token，Poixe 官方价 8 折，价格来自 2026-12-28 的价格接口：

| 模型 | 输入 | 输出 | 100K 输入 + 10K 输出 |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| deepseek-v4-flash | $0.24 | $0.96 | $0.034 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| claude-sonnet-5-6 | $1.60 | $8.00 | $0.240 |
| gemini-4-neon | $2.40 | $12.00 | $0.360 |
| claude-opus-5-6 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

同一把 key 在 `/v1/models` 有 188 个模型 ID，约 106 个带每日额度的免费模型，最低 $5 起充；它同时是 Claude Code（`https://api.poixe.com`）和 Codex CLI（`https://api.poixe.com/v1`）用的那把，所以终端、VS Code 和脚本可以共用一笔余额。

## 参考来源

- [GitHub Docs — Adding LLM models to GitHub Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/add-llm-models)（三种模型来源、provider 类型、`providers.json` 示例、明文凭据警告、重启与 `/model` 步骤、排错；2026-12-28 核对）
- [GitHub Docs — GitHub Copilot CLI configuration directory](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-config-dir-reference)（`~/.copilot/providers.json`、`COPILOT_PROVIDERS_CONFIG`、优先于 `COPILOT_PROVIDER_*`、`apiKeyCommand`、`wireApi`、`wireModel`、`modelId`、token 字段、`capabilities.supports`；2026-12-28 核对）
- [docs.poixe.com — 文本 API 协议](https://docs.poixe.com/en/api-reference/introduction/protocols) 与 [base URL](https://docs.poixe.com/en/api-reference/introduction/base-url)（四种文本协议、不做协议转换、`https://api.poixe.com/v1` 与 Anthropic 的 `https://api.poixe.com`）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)、[价格](https://poixe.com/pricing) 与 [免费模型](https://poixe.com/products/free)（188 个 ID、8 折、约 106 个免费、$5 起充；2026-12-28 核对）
- 站内相关：[VS Code Copilot 自定义端点](/blog/posts/zh/vscode-copilot-custom-endpoint/)、[JetBrains AI Assistant 用 API Key](/blog/posts/zh/jetbrains-ai-assistant-api-key/)、[Codex CLI API Key 配置](/blog/posts/zh/codex-cli-api-key-setup/)
