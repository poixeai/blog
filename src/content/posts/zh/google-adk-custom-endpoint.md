---
title: "Google ADK 接入第三方 API：LiteLlm 的 api_base、原生 OpenAILlm，以及裸 claude-* 为什么会要求 Vertex（2026）"
pubDatetime: 2026-12-20T13:15:00Z
modDatetime: 2026-12-20T13:15:00Z
description: "Google ADK 2.17 接中转网关：LiteLlm(model=..., api_base=...)、原生 OpenAILlm(base_url=...)、带 AsyncAnthropic 客户端的 AnthropicLlm，以及每种错误 model 字符串会报什么错。Poixe AI 示例：https://api.poixe.com/v1，186 个模型，官方价 8 折。"
tags: [google-adk, python, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/google-adk-custom-endpoint-cover.png"
---

![Google ADK 文档：LiteLLM model connector for ADK agents](../../../assets/images/blog/google-adk-custom-endpoint-cover.png)

*ADK 的 LiteLLM 连接器文档页（2026-12-20 截图）：开头还写着 `LiteLlm(model="openai/gpt-4o")`。*

Google ADK（Agent Development Kit）Python 版 2026-12-17 发布 2.17.1（GitHub 22.7k star，Apache-2.0）。它是 Google 的 Agent 框架，默认给 Gemini 用；但模型注册表现在会把一个 model 字符串解析到多个不同的 provider 类，接 Poixe AI 这类 OpenAI 兼容网关（186 个模型、官方价 8 折、$5 起充）时，直接可用的只有其中两条路。裸写 `claude-opus-5-5` 会向你要 Google Cloud 项目，裸写 `gpt-6.3-astra` 会发往 `api.openai.com` 且传不了 `base_url`。下面按路由表拆开讲。

## 一个 model 字符串会被 ADK 解析到哪

`google/adk/models/__init__.py` 给每个类注册了正则，`LLMRegistry.resolve()` 按顺序匹配：

| `model=` | 解析到的类 | 协议 | 实际发往 |
|---|---|---|---|
| `gemini-4-neon`、`gemma-4-*` | `Gemini` | Gemini Content | Google AI Studio（`GOOGLE_API_KEY`）或 Vertex |
| `claude-opus-5-5`（裸 `claude-*`） | `Claude` | 经 Vertex 的 Anthropic Messages | `AsyncAnthropicVertex`，需要 `GOOGLE_CLOUD_PROJECT` + `GOOGLE_CLOUD_LOCATION` |
| `gpt-6.3-astra`、`o3-*` | `OpenAILlm`（需 `google-adk[openai]`） | Chat Completions | 默认 OpenAI，字符串本身传不了 `base_url` |
| `openai/gpt-6.3-astra`、`anthropic/claude-opus-5-5`、`deepseek/...` | `LiteLlm`（需 `google-adk[extensions]`） | 各 provider handler | LiteLLM，`api_base` 走关键字参数 |
| 其它裸名 | — | — | `ValueError: Model deepseek-v4-flash not found.` |

Claude 这一条官方文档写得很直白：Python 里"裸 `claude-*` 模型字符串路由到 Google Cloud 后端，需要 Google Cloud 项目配置；想从 Python 调用 Anthropic API，请传 `AnthropicLlm` 实例而不是字符串"。ADK Python 2.9.0 起所有 `claude-*` 字符串都进 `Claude` 类，没设 `GOOGLE_CLOUD_PROJECT` 时源码会报：

> `Model 'claude-opus-5-5' resolves to Claude served from Vertex AI, so GOOGLE_CLOUD_PROJECT and GOOGLE_CLOUD_LOCATION must be set ... To call the Anthropic API directly with an ANTHROPIC_API_KEY instead, pass a model instance configured for the Anthropic API rather than a bare model name.`

裸 `gpt-*` 只有在装了 `openai` 包（`pip install "google-adk[openai]"`）时才走原生 `OpenAILlm`，没装就落到 `Model gpt-6.3-astra not found.` 并提示装 `google-adk[openai]`。

![google/adk-python 仓库页](../../../assets/images/blog/google-adk-custom-endpoint-2.png)

*`google/adk-python` 仓库（2026-12-20 截图）：Apache-2.0，22.7k star，4.6k fork。*

## 方案一：LiteLlm + api_base（所有 Poixe 模型都能用）

```bash
pip install "google-adk[extensions]"   # 会装 litellm>=1.84,<1.106.3 与 anthropic>=0.78
export POIXE_API_KEY=...
```

```python
from google.adk.agents import LlmAgent
from google.adk.models.lite_llm import LiteLlm

agent = LlmAgent(
    name="poixe_agent",
    model=LiteLlm(
        model="openai/gpt-6.3-astra",          # 前缀决定 LiteLLM 用哪个 handler
        api_base="https://api.poixe.com/v1",   # openai/ 要带 /v1
        api_key=os.environ["POIXE_API_KEY"],
    ),
    instruction="用一两句话回答。",
)
```

`LiteLlm.__init__(model, **kwargs)` 把多余参数存进 `_additional_args` 再透传给 `litellm.completion()`，所以 `api_base`、`api_key`、`timeout`、`num_retries`、`drop_params` 的行为和 LiteLLM 一致，`api_base` 末尾的斜杠会被去掉。接 Poixe 有两个协议细节：

- `openai/<id>` 用 `https://api.poixe.com/v1`（Chat Completions 在 `/v1/chat/completions`），这是 Poixe 推荐的默认协议，GPT、Gemini、DeepSeek、Claude 的 ID 都能走。
- `anthropic/<id>` 指向 Messages 端点 `/v1/messages`，用 `https://api.poixe.com`，不带 `/v1`（和 Poixe Claude Code 文档里的 `ANTHROPIC_BASE_URL` 一致）。

不想写在构造函数里，也可以让 LiteLLM 读 `OPENAI_API_KEY` / `OPENAI_BASE_URL`。文档还提了两个坑：Windows 上可能因 cp1252 读缓存报 `UnicodeDecodeError`，设 `PYTHONUTF8=1`；另外 LiteLLM 1.82.7/1.82.8 在 2026-03-24 被投毒，所以 ADK 现在要求 `litellm>=1.84`。

## 方案二：原生 OpenAILlm + base_url

```python
from google.adk.integrations.openai import OpenAILlm

model = OpenAILlm(
    model="gpt-6.3-astra",
    base_url="https://api.poixe.com/v1",
    api_key=os.environ["POIXE_API_KEY"],
)
```

`OpenAILlm` 内部就是 `AsyncOpenAI(api_key=..., base_url=...)` 加 `chat.completions.create`（流式带 `stream_options.include_usage`）。`api_key`/`base_url` 留空时回落到 OpenAI SDK 的 `OPENAI_API_KEY` / `OPENAI_BASE_URL`。两个限制：只把 function declaration 当工具，其它类型会打警告并跳过；要用 Responses API 得换同包里的 `OpenAIResponsesLlm`。

## 方案三：AnthropicLlm + AsyncAnthropic 客户端

```python
from anthropic import AsyncAnthropic
from google.adk.models.anthropic_llm import AnthropicLlm

client = AsyncAnthropic(api_key=os.environ["POIXE_API_KEY"],
                        base_url="https://api.poixe.com")   # 不带 /v1，SDK 自己拼 /v1/messages
model = AnthropicLlm(model="claude-opus-5-5", client=client)
```

`AnthropicLlm`（ADK Python 1.20.0+）不传 client 时读 `ANTHROPIC_API_KEY`，`max_tokens` 默认 8192，支持 Anthropic 的五档 thinking effort（`AnthropicGenerateContentConfig`）。注意 `Claude` 子类要求 `AsyncAnthropicVertex`，硬塞普通 `AsyncAnthropic` 会报 `Claude requires an AsyncAnthropicVertex client.`。

## 报错对照表

| 报错 | 原因 | 改法 |
|---|---|---|
| `Model deepseek-v4-flash not found.` | 裸名没有匹配到任何注册正则 | 用 `LiteLlm(model="openai/deepseek-v4-flash", ...)` 或直接传模型实例 |
| `... requires the openai package ... google-adk[openai]` | `gpt-*` 字符串但没装 extra | `pip install "google-adk[openai]"` |
| `... GOOGLE_CLOUD_PROJECT and GOOGLE_CLOUD_LOCATION must be set` | 用了裸 `claude-*` 字符串 | 传 `AnthropicLlm(model=..., client=AsyncAnthropic(...))` |
| 请求出现在 `api.openai.com` | 裸 `gpt-*` 字符串，没有 `base_url` | 传 `OpenAILlm(base_url=...)` 或改用 `LiteLlm` |
| `Claude requires an AsyncAnthropicVertex client.` | `Claude(model=..., client=AsyncAnthropic(...))` | 用 `AnthropicLlm` |
| 网关 401 | key 放错环境变量 | `LiteLlm`/`OpenAILlm` 用 `api_key=`；`AnthropicLlm` 用 `ANTHROPIC_API_KEY` |

## Poixe 上的价格（2026-12-20）

Poixe 的 `price_v2` 里 2000 档 `level_config` 是 `0.8`，下面"折前"是官方价：

| 模型 ID | 官方价 $/百万 in · out | Poixe 8 折 |
|---|---|---|
| `claude-haiku-5-5` | 0.10 · 0.50 | 0.08 · 0.40 |
| `claude-sonnet-5-5` | 2 · 10 | 1.60 · 8 |
| `claude-opus-5-5` | 4 · 20 | 3.20 · 16 |
| `claude-fable-5-2` | 8 · 40 | 6.40 · 32 |
| `gpt-6.2-sol` | 2 · 10 | 1.60 · 8 |
| `gpt-6.3-astra` | 8 · 40 | 6.40 · 32 |
| `gemini-4-neon` | 3 · 15 | 2.40 · 12 |

2026-12-20 实测 `/v1/models` 返回 186 个 ID，约 106 个标注免费，$5 起充。四种文本协议共用域名但互不转换，长任务撞到主接口 120 秒 Cloudflare 超时，就把 `api_base` 换成副接口（`api-eu-central-1-dc8.poixe.com`，约 600 秒）。

## 参考来源

- Google ADK 文档：[LiteLLM 连接器](https://adk.dev/agents/models/litellm/)、[Anthropic Claude 模型](https://adk.dev/agents/models/anthropic/)、[OpenAI 模型](https://adk.dev/agents/models/openai/)、[模型总览](https://adk.dev/agents/models/)
- 源码：[adk-python `models/__init__.py`](https://github.com/google/adk-python/blob/main/src/google/adk/models/__init__.py)、[`registry.py`](https://github.com/google/adk-python/blob/main/src/google/adk/models/registry.py)、[`lite_llm.py`](https://github.com/google/adk-python/blob/main/src/google/adk/models/lite_llm.py)、[`anthropic_llm.py`](https://github.com/google/adk-python/blob/main/src/google/adk/models/anthropic_llm.py)、[`integrations/openai`](https://github.com/google/adk-python/tree/main/src/google/adk/integrations/openai)
- [google-adk on PyPI](https://pypi.org/project/google-adk/)、[github.com/google/adk-python](https://github.com/google/adk-python)（2026-12-20 查询）
- Poixe AI：[Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url)、[文本接口协议兼容性](https://docs.poixe.com/cn/api-reference/introduction/protocols)、[Claude Code](https://docs.poixe.com/en/use-cases/code/claude-code)、[定价](https://poixe.com/pricing)
