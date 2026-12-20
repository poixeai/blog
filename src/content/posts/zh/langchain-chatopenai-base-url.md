---
title: "LangChain ChatOpenAI 接第三方 API：base_url 配置、环境变量与 5 个常见报错（2026）"
pubDatetime: 2026-12-20T00:12:00Z
modDatetime: 2026-12-20T00:12:00Z
description: "LangChain 的 ChatOpenAI 指向任意 OpenAI 兼容接口：base_url 与 OPENAI_API_BASE / OPENAI_BASE_URL 的优先级、stream_usage 默认关闭的坑、max_completion_tokens、结构化输出，以及 5 个报错对照表。示例用 Poixe AI（https://api.poixe.com/v1，186 个模型，2026-12-20 核对）。"
tags: [langchain, openai-compatible, base-url, api-key, tutorial, python]
draft: false
ogImage: "../../../assets/images/blog/langchain-chatopenai-base-url-cover.png"
---

![LangChain 官方文档：ChatOpenAI integration 页面](../../../assets/images/blog/langchain-chatopenai-base-url-cover.png)

*LangChain 的 ChatOpenAI 集成文档。黄色那段「API scope」提示，是把它指向中转前最该读的一行。来源：docs.langchain.com，2026-12-20 截图。*

大多数「换一把 Key 就能跑」的 LangChain 教程都漏了三件事：两个环境变量到底谁生效、为什么流式输出时 token 用量突然变空、以及哪些非标准字段会被 LangChain 悄悄丢掉。这篇把配置和默认行为一次讲清。

示例打的是 Poixe AI：OpenAI Chat Completions 协议，地址 `https://api.poixe.com/v1`，`/v1/models` 列出 186 个模型 ID（2026-12-20 实测），官方价 8 折，$5 起充。

## 三行代码

```python
import os
from langchain_openai import ChatOpenAI

llm = ChatOpenAI(
    model="claude-sonnet-5-5",
    base_url="https://api.poixe.com/v1",
    api_key=os.environ["POIXE_API_KEY"],
)

print(llm.invoke("Reply with: connection test passed.").content)
```

安装：`pip install -U langchain-openai`（PyPI 当前 1.8.11，2026-12-20 查）。改动就三个参数：`base_url`、`api_key`、`model`。

## base_url、OPENAI_API_BASE、OPENAI_BASE_URL 谁先谁后

LangChain 文档给了明确的优先级，先匹配先生效：

| 顺序 | 设置 | 谁读它 |
|---|---|---|
| 1 | `base_url`（或 `openai_api_base`）参数 | LangChain，初始化时 |
| 2 | `OPENAI_API_BASE` | LangChain，初始化时 |
| 3 | `OPENAI_BASE_URL` | 底层的 `openai` SDK 客户端 |

注意第 3 条有个副作用：LangChain 会检查 `OPENAI_BASE_URL` 来决定是否默认开启 `stream_usage`，一旦设了这个变量，默认就变成**关闭**——因为很多非 OpenAI 端点不上报流式 token 用量。所以如果你用 `OPENAI_BASE_URL` 配好端点，之后发现 `AIMessage.usage_metadata` 是空的，那不是 bug，显式打开就行：

```python
llm = ChatOpenAI(model="claude-sonnet-5-5", base_url="https://api.poixe.com/v1", api_key=key, stream_usage=True)
```

一个设置对应两个变量，就是「我本地好好的」的起点。建议代码里写死 `base_url`，环境变量只放 Key。

## 模型 ID：照接口列出来的抄

中转和官方的写法不统一。Poixe 用连字符，很多 OpenAI 风格文档里写的是点号：`claude-sonnet-5-5`、`claude-opus-5-5`、`claude-haiku-5-5`、`gpt-6.1-terra`、`gpt-6.3-astra`、`gemini-helium`、`gemini-3.8-flash`、`deepseek-v4-flash`、`kimi-k3`。先用 `GET https://api.poixe.com/v1/models` 拉实时清单核对，再排查别的——ID 写错返回的 404 看起来很像地址错了。

`base_url` 要带 `/v1`。`ChatOpenAI` 自己会拼 `/chat/completions`（或 `/responses`），所以写 `https://api.poixe.com/v1` 是对的，写 `https://api.poixe.com/v1/chat/completions` 反而 404。

![LangChain 文档：OpenAI-compatible endpoints 小节和 base_url 示例代码](../../../assets/images/blog/langchain-chatopenai-base-url-2.png)

*官方「OpenAI-compatible endpoints」示例，以及那句「非标准字段不会被保留」的警告。来源：docs.langchain.com，2026-12-20 截图。*

## 流式、token 上限和超时

- `max_tokens` 已被 OpenAI 弃用，LangChain 内部会转成 `max_completion_tokens`。对推理模型来说，这个上限包含思考 token，所以老习惯 `max_tokens=512` 可能直接返回空的 `content`。要么留 `None`，要么给足。
- `timeout` 和 `max_retries` 是构造参数，会透传给 SDK。Poixe 主端点有 120 秒超时，长输出请用流式，别指望把客户端超时调大。
- 流式用量还能在调用时开：`llm.invoke("...", stream_usage=True)`。

## 过中转时哪些东西会丢

文档写得很直白：`ChatOpenAI` 只对齐 OpenAI 官方规范。第三方扩展的响应字段——`reasoning_content`、`reasoning`、`reasoning_details`——**不会被提取或保留**。要拿厂商的思考过程，就用对应厂商的包（`langchain-deepseek`、`langchain-anthropic`）或者路由类包；标准 Chat Completions 的模型继续用 `ChatOpenAI` 就好。

工具调用和结构化输出照常可用，但各有前提：`with_structured_output(Schema)` 默认走 function calling，`method="json_schema"` 要求端点真的实现了 OpenAI 的 JSON schema 版 `response_format`，依赖严格模式前先确认。另外 `ChatOpenAI` 会把多段 `SystemMessage` 发成文本块数组；如果对方代理只接受字符串形式的 `system.content`，要先把消息拍平。

## 五个报错，真正的原因

| 现象 | 先查什么 |
|---|---|
| 401 `Incorrect API key provided` | Key 拿错平台，或环境变量没设、传了个 `None` |
| 404 `model_not_found` | ID 抄成了点号格式（`claude-sonnet-5.5`），端点里是 `claude-sonnet-5-5` |
| `/chat/completions` 404 | `base_url` 少了 `/v1`，或者已经带上了 `/chat/completions` |
| `content` 为空但不报错 | 推理模型被 `max_tokens` / `max_completion_tokens` 卡住 |
| 流式时 `usage_metadata` 为 `None` | 设了 `OPENAI_BASE_URL` 导致 `stream_usage` 默认关闭，显式传 `stream_usage=True` |

## 一把 Poixe Key 每百万 Token 多少钱

Poixe 公开价 = 官方标价 × 0.8（价格接口，2026-12-20）：

| 模型 ID | 输入 / 1M | 输出 / 1M | 10 万输入 + 1 万输出 |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| gpt-6.1-terra | $0.80 | $4.00 | $0.120 |
| gemini-helium | $1.20 | $6.00 | $0.180 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

一把 Key 覆盖全部 186 个 ID，其中约 106 个免费、带每日额度。同一个 Key 也能给 Claude Code（`https://api.poixe.com`，不带 `/v1`，Anthropic Messages）和 OpenAI SDK（`https://api.poixe.com/v1`）用，LangChain 脚本和命令行 Agent 可以共用一个钱包。

## 参考来源

- [LangChain 文档 — ChatOpenAI integration](https://docs.langchain.com/oss/python/integrations/chat/openai)：base URL 解析顺序与 `stream_usage` 默认值、`max_tokens` → `max_completion_tokens`、`with_structured_output` 方法、非标准字段的「API scope」说明、多段 system 消息（2026-12-20 核对）
- [LangChain 文档 — Providers and models：OpenAI-compatible endpoints](https://docs.langchain.com/oss/python/concepts/providers-and-models)（`ChatOpenAI(base_url=...)` 示例；2026-12-20 核对）
- [PyPI — langchain-openai](https://pypi.org/project/langchain-openai/)（1.8.11，2026-12-20 查）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [价格](https://poixe.com/pricing)（186 个模型 ID、8 折、$5 起充；2026-12-20 核对）；[免费模型](https://poixe.com/products/free)（约 106 个）
- 本站相关：[OpenAI SDK base_url 配置](/blog/posts/zh/openai-sdk-base-url-relay/)、[Responses API 与 Chat Completions 区别](/blog/posts/zh/responses-api-vs-chat-completions/)、[Poixe Base URL 说明](/blog/posts/zh/poixe-base-url-guide/)
