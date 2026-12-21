---
title: "Haystack 接入第三方 API：OpenAIChatGenerator 的 api_base_url、OPENAI_BASE_URL 与 404 踩坑（2026）"
pubDatetime: 2026-12-21T10:15:00Z
modDatetime: 2026-12-21T10:15:00Z
description: "Haystack 3.6 的 OpenAIChatGenerator 怎么接到任意 OpenAI 兼容中转：api_base_url 怎么传、不传时 OPENAI_BASE_URL 会不会生效、Secret 在 YAML 里怎么存、为什么重试会叠两层，以及 404/401 的几种典型原因。附 Poixe AI 示例与 2026 价格表。"
tags: [haystack, openai-compatible, api-gateway, rag, python]
draft: false
ogImage: "../../../assets/images/blog/haystack-custom-openai-base-url-cover.png"
---

![deepset-ai/haystack 在 GitHub 上的社交预览图：27k star、4k fork](../../../assets/images/blog/haystack-custom-openai-base-url-cover.png)

*GitHub 给 `deepset-ai/haystack` 生成的预览图，2026-12-21 下载：27k star、4k fork，Apache-2.0 协议。*

Haystack 是 deepset 开源的 RAG 与 Agent 编排框架，仓库 27,292 star，最新版本 **v3.6.0**（2026-12-10 发布）。默认它用 `OpenAIChatGenerator` 直连 OpenAI；想换成中转站、vLLM 或者公司内网代理，只要改一个参数。

这个参数就是 `api_base_url`，而官方文档对它的说明只有五个字级别的一句话："An optional base URL."。剩下的细节都在源码里，下面是 3.6.0 实际做的事。

## 构造函数参数逐条看

```python
from haystack.components.generators.chat import OpenAIChatGenerator
from haystack.dataclasses import ChatMessage
from haystack.utils import Secret

gen = OpenAIChatGenerator(
    api_key=Secret.from_env_var("POIXE_API_KEY"),
    model="deepseek-v4-flash",
    api_base_url="https://api.poixe.com/v1",
    timeout=60,
    max_retries=1,
    generation_kwargs={"max_completion_tokens": 512},
)
print(gen.run([ChatMessage.from_user("用一句话解释 reranker 是干什么的。")])["replies"][0].text)
```

| 参数 | 默认值 | 实际作用 |
|---|---|---|
| `api_key` | `Secret.from_env_var("OPENAI_API_KEY")` | 创建客户端时才解析，不是 import 时 |
| `model` | `gpt-5.6-terra` | 原样发给端点 |
| `api_base_url` | `None` | 作为 `base_url` 传给 OpenAI 客户端 |
| `timeout` | 30 秒（会读 `OPENAI_TIMEOUT`，已弃用） | 3.7 起不再读这个环境变量 |
| `max_retries` | 5（会读 `OPENAI_MAX_RETRIES`，已弃用） | 交给 OpenAI 客户端 |
| `generation_kwargs` | `{}` | 请求体附加参数；流式时 `stream_options` 默认 `{"include_usage": True}` |
| `http_client_kwargs` | `None` | 用来构造底层 httpx 客户端（代理、TLS、连接数） |
| `include_rate_limit_headers` | `False` | 把 `x-ratelimit-*` 头放进 `meta.rate_limit_headers` |

## api_base_url 和 OPENAI_BASE_URL 谁说话

显式传了 `api_base_url`，就以它为准。留空时 Haystack 把 `base_url=None` 交给 OpenAI 客户端，由 SDK 自己决定——SDK 会读环境变量 `OPENAI_BASE_URL`（本文核对的是 openai-python v3.74.1，2026-12-18 发布）。Haystack 自身没有定义任何 base URL 环境变量。

这个区别有三个实际影响：

- 序列化后的 pipeline YAML 里，显式 `api_base_url` 是看得见的；靠环境变量兜底则完全看不出来。
- 显式传值可以避免"worker 进程里少了环境变量，pipeline 其实还在打 OpenAI"这种典型事故。
- 地址写在 `/v1` 为止（或你的网关 API 根路径）。SDK 会自己拼 `/chat/completions`，把完整路径塞进 `api_base_url` 会得到重复路由，直接 404。

## Pipeline 里 key 为什么只存环境变量名

`to_dict()` 会把 `api_base_url` 原样写进 YAML，而 `api_key` 作为 `Secret` 序列化——只存变量名，不存值：

![Haystack 文档 In YAML 段落截图：api_base_url 为明文参数，api_key 是 env_var 形式的 Secret](../../../assets/images/blog/haystack-custom-openai-base-url-2.png)

*Haystack 文档 In YAML 段落截图，2026-12-21：`api_base_url` 是普通参数，`api_key` 仍以 `env_var` 引用保存。*

所以同一份 pipeline 在不同环境切换网关，只需要改 `api_base_url`，凭据继续留在环境变量里。变量缺失时，创建客户端那一刻就会抛：`ValueError: None of the following authentication environment variables are set: ('OPENAI_API_KEY',)`。

## 接中转站最容易踩的两处

**重试会叠两层。** Haystack 的 `max_retries` 默认 5，直接传给 OpenAI 客户端；网关自己通常也会重试。上游模型一慢，一次失败调用就被放大成一串重试。接第三方端点建议 `max_retries=1` 或 2 配 `timeout=60`。

**推理模型 + 工具在 Chat Completions 上的限制。** 源码 docstring 写得很直白：`gpt-5.6`、`gpt-6-sol`、`gpt-6-luna`、`gpt-6.1-terra` 这几个模型走 Chat Completions 时，只有 `reasoning_effort: "none"` 才接受 tools。如果你传了 `tools` 又没设 `reasoning_effort`，组件会替你发 `"none"`。既要推理又要工具，组件文档建议改用 `OpenAIResponsesChatGenerator`——它也支持 `api_base_url`，但走的是 Responses API，不是 Chat Completions。

## 常见报错对照

| 现象 | 多半是 |
|---|---|
| `ValueError: None of the following authentication environment variables are set: ('OPENAI_API_KEY',)` | 没传 `api_key`，且该进程里没有这个环境变量 |
| 网关返回 401 | `api_key` 仍是默认的 `OPENAI_API_KEY`，把 OpenAI 的 key 发到了网关 |
| 第一次调用就 404 | `api_base_url` 少了或多了 `/v1` |
| 报 model 不存在 | `model` 必须与网关 `/v1/models` 的 ID 完全一致 |
| 报 `max_completion_tokens` 不支持 | 有些后端仍要 `generation_kwargs` 里写 `max_tokens` |

## 同一族组件都是这一个参数

`api_base_url` 不只聊天生成器有：`OpenAIResponsesChatGenerator`、`OpenAIDocumentEmbedder`（默认 `text-embedding-3-small`）和 `OpenAIImageGenerator` 都接受它。另外，旧的补全式 `OpenAIGenerator` 在 3.6.0 的 `generators` 目录里已经不存在了——只剩 `chat/`、图片生成和 utils，照旧教程 import 会直接跑不起来。

## Poixe AI 的数字（2026-12-20 核对）

Poixe AI 四种协议各自转发、不做协议转换，Haystack 发的是 Chat Completions，挑支持该协议的模型即可。Base URL `https://api.poixe.com/v1`；`/v1/models` 共 186 个模型 ID，约 106 个免费，$5 起充，2000 档官方价 8 折（右列）。

| 模型 | 官方价（输入 / 输出 每百万） | Poixe 8 折 |
|---|---|---|
| deepseek-v4-flash | $0.2985 / $1.194 | $0.24 / $0.96 |
| gpt-6.3-astra | $8 / $40 | $6.40 / $32 |
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8 |
| gemini-helium | $1.50 / $7.50 | $1.20 / $6 |

## 参考来源

- Haystack 仓库与源码 v3.6.0（2026-12-10 发布）：https://github.com/deepset-ai/haystack —— `haystack/components/generators/chat/openai.py`、`openai_responses.py`、`haystack/utils/auth.py`
- OpenAIChatGenerator 文档：https://docs.haystack.deepset.ai/docs/openaichatgenerator
- openai-python v3.74.1（2026-12-18），`src/openai/lib/_client_auth.py`（读取 `OPENAI_BASE_URL`）：https://github.com/openai/openai-python
- Poixe AI 价格与文档：https://poixe.com/pricing 、https://docs.poixe.com
