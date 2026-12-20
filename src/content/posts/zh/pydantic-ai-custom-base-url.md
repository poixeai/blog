---
title: "Pydantic AI 接入第三方 API：OpenAICompatibleProvider 配置 base_url、模型 profile 与 6 个常见报错（2026）"
pubDatetime: 2026-12-20T11:15:00Z
modDatetime: 2026-12-20T11:15:00Z
description: "用 OpenAICompatibleProvider + OpenAIChatModel 把 Pydantic AI 接到 OpenAI 兼容网关：base_url 到 /v1 为止、Responses 什么时候才能用、模型 profile 怎么补，以及 401/404/工具调用等 6 个报错的对照表。Poixe AI 示例：https://api.poixe.com/v1，186 个模型，官方价 8 折。"
tags: [pydantic-ai, python, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/pydantic-ai-custom-base-url-cover.png"
---

![Pydantic AI 文档 Other endpoints：OpenAICompatibleProvider 的 base_url 与 api_key](../../../assets/images/blog/pydantic-ai-custom-base-url-cover.png)

*Pydantic AI 文档的「Other endpoints」小节（截图于 2026-12-20）：`OpenAICompatibleProvider` 接收服务名、`base_url` 和 `api_key`，`OpenAIChatModel` 走 Chat Completions。*

Pydantic AI 最新版是 2.83.0（PyPI，2026-12-19 发布）。它给 OpenAI 准备了两条路：一条给 OpenAI 自己，一条给所有「长得像 OpenAI」的服务。文档写得很直白：`OpenAIProvider` 也能传 `base_url`，但那处是给 OpenAI 本体或透明代理用的——它默认对面是 OpenAI 的模型和特性，还会把 OpenAI 的加密推理内容、compaction 条目往你填的地址发。接第三方网关（比如 Poixe AI，186 个模型、官方价 8 折、$5 起充）应该用 `OpenAICompatibleProvider`。下面是能跑通的配置、真正要做对的选择，以及每个选错时的报错。

## 安装与最短可用配置

```bash
pip install "pydantic-ai-slim[openai]"
```

主仓库 `pydantic/pydantic-ai` 为 MIT 协议，21.8k star、3.5k fork（2026-12-20 查询）；完整包 `pydantic-ai` 需要 Python 3.11+，slim 包 3.9+。

![pydantic/pydantic-ai 仓库页](../../../assets/images/blog/pydantic-ai-custom-base-url-2.png)

*GitHub 上的 `pydantic/pydantic-ai` 仓库（截图于 2026-12-20）：MIT 协议，21.8k star，3.5k fork。*

```python
import os
from pydantic_ai import Agent
from pydantic_ai.models.openai import OpenAIChatModel
from pydantic_ai.providers.openai_compatible import OpenAICompatibleProvider

provider = OpenAICompatibleProvider(
    "poixe",                                 # 固定不变的服务名，见下文
    base_url="https://api.poixe.com/v1",     # 到 /v1 为止
    api_key=os.environ["POIXE_API_KEY"],
)
model = OpenAIChatModel("gemini-4-neon", provider=provider)
agent = Agent(model, instructions="回答控制在十个字以内。")

print(agent.run_sync("只回复 OK 两个字母。").output)
```

第一个参数是服务名。按文档说明，它会记到每条响应的 `provider_name` 和 OpenTelemetry 属性里，并决定哪些历史数据能回传给该服务：响应/条目的 ID 只回传给同名 provider，加密推理内容只回传给同一个 canonical system 的 provider。所以名字要稳定，别随手改。

## Provider、模型类、字符串前缀是三件不同的事

| 选择 | 该选哪个 | 原因 |
|---|---|---|
| Provider 类 | `OpenAICompatibleProvider` | 专为 Pydantic AI 没有专属 provider 的端点设计，按你选的 Chat Completions 或 Responses 协议发包 |
| Provider 类 | `OpenAIProvider` | 只用于 OpenAI 本体或透明代理；假设对面是 OpenAI，会回放加密推理内容 |
| 模型类 | `OpenAIChatModel` | Chat Completions，Poixe 文档推荐的默认协议，兼容面最广 |
| 模型类 | `OpenAIResponsesModel` | 仅当网关背后那个厂商真的支持 Responses；Poixe 不做协议转换 |
| 字符串前缀 | `openai:`、`openai-chat:`、`openai-responses:` | 只是解析默认 provider 的简写，不会帮你改 `base_url` |

最后一行最容易踩：`Agent("openai:gpt-6.1-sol")` 解析出来是 `OpenAIResponsesModel` + 默认 `OpenAIProvider`，地址指向 `https://api.openai.com/v1`。接网关时必须像上面那样显式实例化模型和 provider。

## 模型名与 profile

`OpenAICompatibleProvider` 会按模型名挑 profile。`vendor/model` 这种带前缀的名字（很多网关和 Hugging Face 仓库用这种）会套对应厂商家族的 profile；其余名字落到通用的 OpenAI 兼容 profile，不带 OpenAI 官方接口独有的特性。Poixe 的 ID（`gemini-4-neon`、`gpt-6.3-astra`、`claude-sonnet-5-5`）没有厂商前缀，所以走的是通用 profile。如果发现 `thinking` 不生效、严格 schema 被拒，用 profile 明确告诉它，而不是猜：

```python
from pydantic_ai.profiles.openai import OpenAIModelProfile

model = OpenAIChatModel(
    "gpt-6.2-sol",
    provider=provider,
    profile=OpenAIModelProfile(openai_supports_strict_tool_definition=False),
)
```

文档同一节还列了两个网关常见开关：`openai_chat_supports_max_completion_tokens=False`（有些服务只认旧的 `max_tokens`），`openai_chat_supports_multiple_system_messages=False`（有些服务只允许一条开头 system 消息）。

## Claude 走 Anthropic 协议

Poixe 的 Anthropic Messages 端点是 `https://api.poixe.com/v1/messages`，所以 Anthropic SDK 的 base URL 填 `https://api.poixe.com`——不带 `/v1`，版本路径由客户端自己拼：

```python
from anthropic import AsyncAnthropic
from pydantic_ai.models.anthropic import AnthropicModel
from pydantic_ai.providers.anthropic import AnthropicProvider

client = AsyncAnthropic(api_key=os.environ["POIXE_API_KEY"], base_url="https://api.poixe.com")
model = AnthropicModel("claude-sonnet-5-5", provider=AnthropicProvider(anthropic_client=client))
```

## 六个常见报错，分别是谁的锅

| 现象 | 原因 | 处理 |
|---|---|---|
| `ModelAuthenticationError`（401/403） | Key 没传进去，或默认 provider 读了残留的 `OPENAI_API_KEY` | 显式传 `api_key=`，确认默认 provider 读的是哪个环境变量 |
| `ModelNotFoundError`（404） | 模型 id 写错，或 base URL 少了/重复了 `/v1` | 文档特别说明 404 也可能是 base URL 错；先 `GET <base_url>/models` 验证 |
| 请求还没发出就抛 `ModelRequestRejectedError` | GPT-6 系列在 Chat Completions 上开推理时拒绝工具；`gpt-6.3-astra`、`gpt-6.2-sol` 不接受推理 `'none'` | 厂商支持时改用 Responses 模型类；或对允许的模型用 `thinking=False` 关推理 |
| 加密推理/中途 system 消息行为异常 | 拿 `OpenAIProvider(base_url=...)` 接了第三方网关 | 换 `OpenAICompatibleProvider` |
| Batch 请求打到了网关 | `OpenAIProvider` 即使传了自定义 `base_url` 也会设上 `openai_supports_batch_api` | 端点没有 `/v1/files`、`/v1/batches` 就在 profile 里关掉 |
| HEIC/AVIF 图片或 Office 文档被拒 | `OpenAIProvider` 的媒体类型表是写死的（图片仅 JPEG/PNG/GIF/WebP，文档仅 PDF） | 用 `OpenAICompatibleProvider`，或扩 `supported_image_media_types` / `supported_document_media_types` |

还有一个隐藏的重复重试：provider 里的 OpenAI 客户端默认自己会重试（`max_retries=2`，单次请求最多发三次，覆盖 408/409/429/5xx 和超时，不重试 400/401），和 Pydantic AI 自己的重试叠在一起。想只留一层，就设 `ModelSettings(max_retries=...)` 或 `AsyncOpenAI(max_retries=0)`。

## 这条 base_url 背后的 Poixe 价格

计费分三步：按厂商官方价计算，乘以平台折扣，再从 USD 余额扣。2026-12-20 当天折扣是 8.0 折（× 0.8）：

| 模型 | 官方 入/出（每百万 Token） | Poixe 入/出（每百万 Token） |
|---|---|---|
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 |
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8.00 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `deepseek-v4-flash` | $0.2985 / $1.194 | $0.24 / $0.96 |

2026-12-20 的目录共 186 个模型 id，一把 Key 全通，站上标称约 106 个免费模型，$5 起充。

## 参考来源

- [Pydantic AI — OpenAI models](https://pydantic.dev/docs/ai/models/openai/) 与 [Other compatible APIs / Other endpoints](https://pydantic.dev/docs/ai/models/compatible-apis/#other-endpoints)，2026-12-20 核对
- [Pydantic AI — Models overview](https://pydantic.dev/docs/ai/models/overview/)（provider 列表、字符串前缀）与 [Anthropic models](https://pydantic.dev/docs/ai/models/anthropic/)（自定义 `AsyncAnthropic` base URL）
- [Pydantic AI — Exceptions](https://pydantic.dev/docs/ai/api/pydantic-ai/exceptions/)（`ModelAuthenticationError`、`ModelNotFoundError`、`ModelRequestRejectedError`）
- [PyPI: pydantic-ai](https://pypi.org/project/pydantic-ai/)（2.83.0，2026-12-19）与 [GitHub: pydantic/pydantic-ai](https://github.com/pydantic/pydantic-ai)（MIT，21.8k star，2026-12-20 查询）
- [Poixe 文档 — 文本接口协议兼容性](https://docs.poixe.com/cn/api-reference/introduction/protocols)、[OpenAI Responses](https://docs.poixe.com/cn/api-reference/text-api/openai-responses/overview)、[Anthropic Messages](https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview)
- Poixe 实测（2026-12-20）：`GET https://api.poixe.com/v1/models` → 186 个 id；价格接口 `backend.poixe.com/api/tool/price_v2` 上述模型折扣均为 0.8
