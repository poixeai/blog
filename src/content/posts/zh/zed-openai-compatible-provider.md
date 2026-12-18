---
title: "Zed 接中转 API 怎么配：OpenAI 兼容 Provider、Base URL 与 API Key（2026）"
pubDatetime: 2026-12-18T13:10:00Z
modDatetime: 2026-12-18T13:10:00Z
description: "Zed 的 OpenAI 兼容 Provider 只要四个字段：名称、API URL、模型 ID、上下文窗口。给出 settings.json 写法、API Key 该放哪（环境变量命名规则），以及会让视觉/推理模型悄悄失效的 7 个默认能力开关。"
tags: [zed, openai-compatible, api-gateway, setup]
draft: false
ogImage: "../../../assets/images/blog/zed-openai-compatible-provider-cover.png"
---

![Zed 文档的 Use API Access 页面](../../../assets/images/blog/zed-openai-compatible-provider-cover.png)

*Zed 的「Use API Access」文档把 OpenAI 兼容端点和 Anthropic 兼容端点都列为一等 Provider。来源：zed.dev/docs/ai/use-api-access，2026-12-18 截取。*

Zed 的 Agent 面板除了自家托管模型，也能接任何 **OpenAI 兼容端点**——入口在 **Settings → AI → LLM Providers**。如果你是按量买 Token（比如用中转站）而不是订阅，整个接入只要四个字段加一个环境变量。下面以 Poixe AI 为例（OpenAI 兼容地址 `https://api.poixe.com/v1`），把配置写法和几个容易踩的默认值一次说清。

## Zed 里哪些功能会用到这个 Provider

按官方文档，API access 管的是 Zed 自家功能：**Zed Agent**、Inline Assistant、Git 提交信息生成、对话摘要。External Agents 和 Terminal Threads（Claude Code、Codex CLI 那类）是另一套，它们读自己的配置，不走这里。

## 第一步：在 Agent Settings 里加 Provider

1. 命令面板执行 `agent: open settings`，直接跳到 **Settings → AI**。
2. 进 **LLM Providers → Add Provider**，填四项：Provider 名称、API URL、模型 ID、上下文窗口。
3. 在同一页填 API Key。Zed 把 Key 存在系统钥匙串里，**不写进 `settings.json`**。

## 第二步：或者直接改 settings.json

`zed: open settings file` 会打开 `~/.config/zed/settings.json`。等价的 JSON 长这样：

```json
{
  "language_models": {
    "openai_compatible": {
      "poixe": {
        "api_url": "https://api.poixe.com/v1",
        "available_models": [
          {
            "name": "gpt-6.3-astra",
            "display_name": "GPT-6.3 Astra",
            "max_tokens": 1050000
          }
        ]
      }
    }
  }
}
```

注意 `max_tokens` 填的是**上下文窗口**，不是最大输出：OpenAI 官方给 `gpt-6.3-astra` 的上下文是 1,050,000 token（最大输出 128,000）。模型 ID 必须和 `/v1/models` 返回的一致（`claude-sonnet-5-5`、`gpt-6.3-astra`、`deepseek-v4-flash` 之类）。`openai_compatible` 下面每个键都是一个独立 Provider，可以再加一条 `gpt-6.2-sol` 或第二个网关。

### API Key 放哪：环境变量有命名规则

文档写得很直白：**不要把 API Key 放进 `settings.json`**。用设置页（走钥匙串），或者用自动生成的环境变量——Provider ID 转大写加下划线，再接 `_API_KEY`。ID 叫 `poixe` 就读 `POIXE_API_KEY`：

```bash
export POIXE_API_KEY=sk-...
```

非空的环境变量优先级高于钥匙串；想停用它得 unset 变量再重启 Zed。SSH、dev container 这类远程项目，Key 读的是本地钥匙串和本地 Zed 进程的环境变量。

## 7 个默认能力开关，建议逐个确认

OpenAI 兼容模型默认继承下面这些 `capabilities`：

| 能力 | 默认值 | 什么时候要改 |
|---|---|---|
| `tools` | `true` | 保持开着，Agent 要靠它调工具 |
| `images` | `false` | 视觉模型要设 `true`；GPT-6.3 Astra 支持文本+图片输入 |
| `parallel_tool_calls` | `false` | 端点支持并发工具调用就设 `true` |
| `prompt_cache_key` | `false` | Poixe 服务端自己做缓存亲和路由，可以不开 |
| `chat_completions` | `true` | 只支持 Responses API 的模型要设 `false`，Zed 会改走 Responses 端点 |
| `interleaved_reasoning` | `false` | 端点要求把之前的思考放回 `reasoning_content` 时设 `true` |
| `max_tokens_parameter` | `false` | 端点认 `max_tokens` 而不是 `max_completion_tokens` 时设 `true` |

推理模型再补一个 `"reasoning_effort"`，可选值 `none`、`minimal`、`low`、`medium`、`high`、`xhigh`、`max`；GPT-6.3 Astra 支持 `low` 到 `max`。

![Zed 文档 OpenAI-Compatible Endpoints 一节与 settings.json 示例](../../../assets/images/blog/zed-openai-compatible-provider-2.png)

*Zed 文档的 OpenAI-Compatible Endpoints 一节：`api_url`、`available_models`，以及 JSON 后面跟着的默认能力列表。来源：zed.dev/docs/ai/use-api-access，2026-12-18 截取。*

## Claude 模型走 Anthropic 兼容 Provider

Poixe 上的 Claude 模型说的是 Anthropic Messages 协议，所以放在 `anthropic_compatible` 下面——而且这个 Base URL **不带 `/v1`**：

```json
{
  "language_models": {
    "anthropic_compatible": {
      "poixe-claude": {
        "api_url": "https://api.poixe.com",
        "available_models": [
          {
            "name": "claude-sonnet-5-5",
            "display_name": "Claude Sonnet 5.5",
            "max_tokens": 1000000,
            "max_output_tokens": 128000,
            "capabilities": { "tools": true, "images": true, "prompt_caching": true }
          }
        ]
      }
    }
  }
}
```

Provider 名称会生成环境变量：`poixe-claude` → `POIXE_CLAUDE_API_KEY`。`prompt_caching` 会发送显式 `cache_control` 断点；Anthropic 缓存读取按输入价的 1/10 计费，Poixe 文档还写了缓存亲和路由：同一用户 + 同一模型在 5 分钟或 100 次请求内尽量落在同一条上游通道。Zed 自己管理的请求头（如 `X-Api-Key`、`Anthropic-Version`）无法覆盖。

## 价格，以及那个 120 秒的坑

Poixe 付费调用按官方价 8.0 折计费，$5 起充。每百万 Token 单价（2026-12-18 核对）：

| 模型 | 官方 输入 / 输出 | Poixe 8 折 输入 / 输出 |
|---|---|---|
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `claude-sonnet-5-5` | $2 / $10 | $1.60 / $8.00 |
| `claude-opus-5-5` | $4 / $20 | $3.20 / $16.00 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |

长上下文会跳档：`gpt-6.3-astra` 输入超过 272,000 token 按官方 $16 / $60 计，`claude-haiku-5-5` 有超过 10 万 token 的一档。当天 `/v1/models` 共 185 个模型，其中 106 个免费。

跑 Agent 还有一个网络细节：主接口 `api.poixe.com` 在 Cloudflare 后面，有**硬性 120 秒超时**。如果 Zed 的回合经常超过两分钟，把 `api_url` 换成副接口 `https://api-eu-central-1-dc8.poixe.com` 或 `https://api-eu-central-1-dc15.poixe.com`（OpenAI 兼容记得仍加 `/v1`）——裸机直连、无 CDN，理论约 600 秒。

## 排错清单

- **配完还是 401**：环境变量名和 Provider ID 对不上。`poixe` 读 `POIXE_API_KEY`，`poixe-claude` 读 `POIXE_CLAUDE_API_KEY`。
- **模型下拉里找不到**：`name` 要填 `/v1/models` 里的原始 ID，不是显示名；改完 `settings.json` 重启 Zed。
- **上下文压得太早 / 回答被截**：`max_tokens` 填小了。Zed 默认在上下文用到 90% 时自动压缩，可以用 `agent.auto_compact.threshold` 调。
- **图片附件被拒**：`images` 默认是 `false`。
- **报 Responses 端点相关错误**：只支持 Responses 的模型把 `capabilities.chat_completions` 设成 `false`。

## 一句话总结

- Zed → **LLM Providers → Add Provider**，或在 `settings.json` 写 `language_models.openai_compatible`：`api_url`、模型 `name`、`max_tokens`（上下文窗口）。
- OpenAI 兼容地址 `https://api.poixe.com/v1`；Anthropic 兼容地址 `https://api.poixe.com`，不带 `/v1`。
- Key 放钥匙串或 `POIXE_API_KEY`，别写进 `settings.json`。
- 视觉模型开 `images: true`，Responses-only 模型设 `chat_completions: false`，推理模型加 `reasoning_effort`。
- 付费按官方价 8 折、$5 起充；185 个模型、106 个免费（2026-12-18）。主接口注意 120 秒超时。

## 参考来源

- Zed 文档，Use API Access（OpenAI/Anthropic 兼容端点、能力默认值、环境变量命名、custom headers）：https://zed.dev/docs/ai/use-api-access
- Zed 文档，Agent Settings（`agent: open settings`、`zed: open settings file`、自动压缩）：https://zed.dev/docs/ai/agent-settings
- Zed 文档，LLM Providers 模型接入路径：https://zed.dev/docs/ai/llm-providers
- Poixe AI 文档，Base URL 与 120 秒超时：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI 文档，提示词缓存与缓存亲和性路由：https://docs.poixe.com/cn/api-reference/introduction/prompt-caching
- Poixe AI 价格数据（官方价与 0.8 倍率，2026-12-18 核对）：https://poixe.com/pricing
- Poixe AI 模型列表（2026-12-18 为 185 个）：https://api.poixe.com/v1/models
- Poixe AI 免费模型：https://poixe.com/products/free
- OpenAI，GPT-6.3 Astra 模型页（1,050,000 上下文、128,000 最大输出、定价）：https://developers.openai.com/api/docs/models/gpt-6.3-astra
- Anthropic，模型总览（Claude Sonnet 5.5：1M 上下文、128K 输出）：https://platform.claude.com/docs/en/about-claude/models/overview
