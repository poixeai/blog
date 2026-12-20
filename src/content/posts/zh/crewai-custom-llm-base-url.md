---
title: "CrewAI 接入第三方 API：LLM 的 base_url、custom_openai 与 7 种模型前缀会走错到哪条路（2026）"
pubDatetime: 2026-12-20T12:10:00Z
modDatetime: 2026-12-20T12:10:00Z
description: "用 LLM(model=..., custom_openai=True, base_url=...) 把 CrewAI 1.15 接到 OpenAI 兼容网关：LLM() 怎么按模型字符串选原生 SDK 还是 LiteLLM、为什么 openai/ 前缀只认构造函数里的 base_url，以及每个写错时的真实报错。Poixe AI 示例：https://api.poixe.com/v1，186 个模型，官方价 8 折。"
tags: [crewai, python, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/crewai-custom-llm-base-url-cover.png"
---

![CrewAI 文档：Custom OpenAI-Compatible Endpoint，LLM 配合 custom_openai 和 base_url](../../../assets/images/blog/crewai-custom-llm-base-url-cover.png)

*CrewAI 文档的 LLM 页面（截图于 2026-12-20）：「Custom OpenAI-Compatible Endpoint」这段把 `custom_openai=True` 和 `base_url`、`api_key` 一起传。*

CrewAI 1.15.54 在 2026-12-19 上传到 PyPI（62.1k star，MIT）。这一版的 `LLM` 类不再把所有请求都塞给 LiteLLM：OpenAI、Anthropic、Gemini、Azure、Bedrock、Snowflake Cortex 走各自的官方 SDK，其它厂商才回落 LiteLLM。好处是稳定，坏处是旧教程失效——同一个 `LLM(model=...)` 字符串现在能落到三条完全不同的代码路径。下面是在 OpenAI 兼容网关（以 Poixe AI 为例：186 个模型、官方价 8 折、$5 起充）上能跑通的写法，以及每个写错的字符串到底会发生什么。

## 安装与最短可用配置

```bash
pip install crewai
export POIXE_API_KEY=...
```

OpenAI SDK 是 `crewai` 的基础依赖（`openai>=2.30,<3`）；`litellm`、`anthropic`、`google-genai` 是可选 extra（`crewai[litellm]` 等）。

![crewAIInc/crewAI 仓库页](../../../assets/images/blog/crewai-custom-llm-base-url-2.png)

*GitHub 上的 `crewAIInc/crewAI` 仓库（截图于 2026-12-20）：MIT 协议，62.1k star，9.6k fork。*

```python
import os
from crewai import Agent, LLM

llm = LLM(
    model="deepseek-v4-flash",                   # Poixe 的模型 id，不带厂商前缀
    custom_openai=True,                          # 强制走官方 OpenAI SDK
    base_url="https://api.poixe.com/v1",         # 到 /v1 为止
    api_key=os.environ["POIXE_API_KEY"],
)

agent = Agent(
    role="Research analyst",
    goal="用最短的正确回答回答问题",
    backstory="你读 API 文档，不靠猜。",
    llm=llm,
)
```

`custom_openai=True` 就是文档里给「Custom OpenAI-Compatible Endpoint」的那颗开关。它会强制选官方 OpenAI provider，要求必须有端点（`base_url`、`api_base`、`OPENAI_BASE_URL`、`OPENAI_API_BASE` 四选一），并且把 `model` 原样发出去——所以像 `deepseek-v4-flash` 这样的裸 id 在请求里还是 `deepseek-v4-flash`。

## LLM() 是怎么从模型字符串选 provider 的

读 1.15.54 的 `LLM.__new__` 源码，路由顺序是：`custom_openai=True` 最优先；其次显式传的 `provider=`；再其次带斜杠的 `前缀/模型`；最后才按裸模型名推断。

| `model=` 写法 | CrewAI 实际创建什么 | 要注意 |
|---|---|---|
| `deepseek-v4-flash` | 官方 OpenAI SDK（不认识的裸名字默认归它） | 不传 `base_url` 或 `OPENAI_BASE_URL` 就会打到 `api.openai.com`，然后 404 |
| `gpt-6.3-astra` | 官方 OpenAI SDK（靠 `gpt-` 前缀匹配） | 配自定义 `base_url` 可用 |
| `claude-opus-5-5` | 官方 Anthropic SDK | 要 `ANTHROPIC_API_KEY` 或 `api_key=`；不走 OpenAI 那条路 |
| `gemini-4-neon` | 官方 Gemini SDK | 同样不是 OpenAI 聊天路径 |
| `openai/deepseek-v4-flash` | **只有**在 `LLM(...)` 里传了 `base_url` 或 `api_base` 才走官方 OpenAI SDK | 只设环境变量 `OPENAI_BASE_URL` 时，这一行会掉进 LiteLLM |
| `openai/gpt-6.3-astra` | 官方 OpenAI SDK，`base_url` 可以来自环境变量 | 认识的 `gpt-*` 名字不会走 LiteLLM 回落 |
| `anthropic/claude-opus-5-5` | 官方 Anthropic SDK，指向 `base_url` | Poixe 的 Anthropic 基址是 `https://api.poixe.com`，不带 `/v1` |
| `poixe/deepseek-v4-flash` | LiteLLM 回落 | LiteLLM 里没有 `poixe` 这个 provider；没装 `crewai[litellm]` 会直接 `ImportError` |

`openai/` 那一行最容易踩。源码只在三个条件同时满足时，才把 `openai/...` 当作自定义端点请求：前缀是 `openai`、模型名不是它认识的 OpenAI 模型、并且 `base_url` 或 `api_base` 是作为构造参数传进来的——这里不检查环境变量。所以下面这段不用 `custom_openai=True` 也能跑：

```python
llm = LLM(
    model="openai/deepseek-v4-flash",
    base_url="https://api.poixe.com/v1",
    api_key=os.environ["POIXE_API_KEY"],
)
```

把 URL 挪进 `OPENAI_BASE_URL`，同样一行就变成 LiteLLM 路径了。想只用环境变量，就保留 `custom_openai=True`，让它去读 `OPENAI_BASE_URL`。

## 7 个报错与原因对照

| 现象 | 原因 | 怎么修 |
|---|---|---|
| `ValueError: custom_openai=True requires base_url, api_base, OPENAI_BASE_URL, or OPENAI_API_BASE` | 开了开关但哪里都没给端点 | 传 `base_url=` 或导出 `OPENAI_BASE_URL` |
| `ImportError: Unable to initialize LLM with model '...'` | 字符串没匹配到任何原生 provider，又没装 `litellm` | 改前缀，或 `pip install 'crewai[litellm]'` |
| `MissingAPIKeyError` 点名 `OPENAI_API_KEY` | 没传 `api_key=`，环境里也没有 key；旧版 `crewai create flow` 生成的 `YOUR_API_KEY` 占位符也算没 key | 显式传 `api_key=`，或导出报错里点名的变量 |
| 每次调用几秒内就 404 | 裸模型名 + 没有 `base_url`，官方 OpenAI SDK 打到了 `api.openai.com` | 传 `base_url="https://api.poixe.com/v1"` |
| 400 提到 `reasoning_effort` 或 "Function tools with reasoning_effort are not supported" | `reasoning_effort` 发给了不接受的模型/端点；GPT-6 系在 `/v1/chat/completions` 上也不接受它和工具调用同时出现 | CrewAI 会自动重试一次：去掉 `reasoning_effort`，或按报错提示改成 `none`，并在本进程内按「端点+模型」记住；但 `custom_openai=True` 时它不会自动切到 Responses，需要你自己设 `api="responses"`（且厂商本身支持 Responses 才有用） |
| 日志警告模型不在目录里，随后工具输出被截断 | 模型不在 CrewAI 内置上下文目录，按默认 8,192 tokens 的 85% 估算 | 用 `context_window_size` 填模型真实窗口，例如 `gemini-4-neon` 填 `1048576` |
| 偶发空回复 | 模型某次没返回内容和工具调用 | CrewAI 会原样重发一次，再失败抛 `EmptyLLMResponseError`（`ValueError` 子类） |

另外两个源码里的行为，调试不稳定的 crew 前值得知道：`max_retries` 默认是 2，上游慢的时候叠上 OpenAI SDK 自己的重试，等待时间会翻倍；Poixe 主接口有 120 秒的 Cloudflare 强制超时，所以把 `timeout` 设在 120 秒以内，宁愿拿到可重试的客户端超时，也不要被网关切断——长流式任务按文档换副接口。

## Poixe 这条 base URL 背后的价格

按厂商官方价、再乘平台折扣，从美元余额扣。2026-12-20 的折扣是 8.0 折（× 0.8）：

| 模型 | 官方价 输入/输出（每百万） | Poixe 输入/输出（每百万） |
|---|---|---|
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 |
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8.00 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `claude-sonnet-5-5` | $2 / $10 | $1.60 / $8.00 |
| `deepseek-v4-flash` | $0.2985 / $1.194 | $0.24 / $0.96 |

2026-12-20 实测 `GET https://api.poixe.com/v1/models` 返回 186 个 id，官网口径约 106 个免费模型，$5 起充。

## 参考来源

- [CrewAI 文档 — LLMs](https://docs.crewai.com/en/concepts/llms)（原生 SDK 列表、Custom OpenAI-Compatible Endpoint、上下文窗口、常见问题），2026-12-20 核对
- [CrewAI 源码 `llm.py`](https://github.com/crewAIInc/crewAI/blob/main/lib/crewai/src/crewai/llm.py)（路由顺序、`custom_openai` 的端点要求、前缀处理）与 [`openai/completion.py`](https://github.com/crewAIInc/crewAI/blob/main/lib/crewai/src/crewai/llms/providers/openai/completion.py)（reasoning 重试、`api` 默认值、缺 key 报错）
- [PyPI `crewai`](https://pypi.org/project/crewai/)（1.15.54，2026-12-19；基础依赖 `openai>=2.30,<3`）与 [GitHub crewAIInc/crewAI](https://github.com/crewAIInc/crewAI)（MIT，62.1k star，2026-12-20 查询）
- [Poixe 文档 — Base URL](https://docs.poixe.com/cn/api-reference/introduction/base-url) 与 [文本接口协议兼容性](https://docs.poixe.com/cn/api-reference/introduction/protocols)（不做协议转换；Chat Completions 为推荐默认）
- 2026-12-20 Poixe 实测：`GET https://api.poixe.com/v1/models` 返回 186 个 id；价格接口（`backend.poixe.com/api/tool/price_v2`）上述模型折扣 0.8
