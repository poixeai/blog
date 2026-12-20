---
title: "LlamaIndex 接入第三方 API：OpenAILike 配置 api_base、Settings.llm 与 6 个常见报错（2026）"
pubDatetime: 2026-12-20T10:40:00Z
modDatetime: 2026-12-20T10:40:00Z
description: "用 OpenAILike 把 LlamaIndex 接到任意 OpenAI 兼容网关：装 llama-index-llms-openai-like，设 api_base、is_chat_model=True 和真实的 context_window，再塞进 Settings.llm 当全局模型。附 6 个报错对照表。Poixe AI 示例：https://api.poixe.com/v1，186 个模型，官方价 8 折。"
tags: [llamaindex, python, rag, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/llamaindex-openai-compatible-base-url-cover.png"
---

![LlamaIndex OpenAILike API 参考页](../../../assets/images/blog/llamaindex-openai-compatible-base-url-cover.png)

*LlamaIndex 的 OpenAILike 接口参考页（截图于 2026-12-20）：`api_base` 默认 `https://api.openai.com/v1`，`is_chat_model` 默认 `False`，`context_window` 默认 3900。*

LlamaIndex 自带的 `OpenAI` 类是照着 OpenAI 官方写的：它会拿模型名去对 OpenAI 的模型表、查元数据。要接的是 OpenAI 兼容网关（比如 Poixe AI，186 个模型、官方价 8 折、$5 起充），就该用另一个类：`llama-index-llms-openai-like` 里的 `OpenAILike`。官方文档对它的定义是「兼容提供 openai-compatible API 的第三方服务」的薄封装。下面是一次能跑通的配置、真正重要的 6 个字段，以及每个默认值会引发的报错。

## 安装与最短可用配置

```bash
pip install llama-index-llms-openai-like
```

适配包在 PyPI 上的版本是 0.9.0（2026-11-14），核心包 `llama-index-core` 为 0.14.26；主仓库 `run-llama/llama_index` 为 MIT 协议，53.3k star（2026-12-20 查询）。

![run-llama/llama_index 仓库页](../../../assets/images/blog/llamaindex-openai-compatible-base-url-2.png)

*GitHub 上的 `run-llama/llama_index` 仓库（截图于 2026-12-20）：MIT 协议，53.3k star，8.9k fork。*

```python
import os
from llama_index.core import Settings
from llama_index.llms.openai_like import OpenAILike

llm = OpenAILike(
    model="gemini-4-neon",                      # 用 GET /v1/models 里的完整 id
    api_base="https://api.poixe.com/v1",        # 到 /v1 为止
    api_key=os.environ["POIXE_API_KEY"],
    is_chat_model=True,
    is_function_calling_model=True,
    context_window=1048576,
    max_tokens=4096,
    timeout=120.0,
)
Settings.llm = llm

print(llm.complete("回复 OK").text)
```

设成 `Settings.llm` 之后，索引、查询引擎和 Agent 默认都用它；也可以单独给某个查询引擎指定 `index.as_query_engine(llm=llm)`。

## 真正要改的字段和它们的默认值

| 字段 | 默认值 | 接网关时填什么 |
|---|---|---|
| `model` | `DEFAULT_OPENAI_MODEL` | `GET https://api.poixe.com/v1/models` 里的准确 id（`gemini-4-neon`、`claude-opus-5-5`、`gpt-6.3-astra` 等） |
| `api_base` | `https://api.openai.com/v1` | `https://api.poixe.com/v1`，不要拼 `/chat/completions` |
| `api_key` | 从环境变量读 | 你的网关 Key |
| `is_chat_model` | `False` | 对话模型一律 `True` |
| `is_function_calling_model` | `False` | 只有模型支持工具调用才设 `True` |
| `context_window` | `3900` | 模型的真实上下文（如 `gemini-4-neon` 是 `1048576`） |
| `timeout` | `60.0` | `120.0` 或更长 |
| `max_retries` | `3` | 默认即可 |
| `temperature` | `0.1` | 默认即可 |
| `max_tokens` | `None` | 设一个明确输出上限 |

最常见的两个坑都在默认值里：`is_chat_model=False` 会把 `chat()` 走成旧版 completions 协议；`context_window=3900` 会被 LlamaIndex 用来算提示词预算和 `max_tokens`，根本还没轮到你的模型就先把上下文截了。

## 环境变量读的是 `OPENAI_API_BASE`，不是 `OPENAI_BASE_URL`

翻源码，凭据解析优先级是：参数 → 环境变量 → `openai` 模块 → 默认值，读的环境变量只有 `OPENAI_API_KEY`、`OPENAI_API_BASE`、`OPENAI_API_VERSION`（见 `openai/utils.py` 的 `resolve_openai_credentials`）。`OPENAI_BASE_URL` 它不看。所以别的工具留下的 `OPENAI_API_BASE` 有可能把你的请求引到别处——建议 `api_base` 和 `api_key` 都显式传。

## 放进 RAG 索引里

```python
from llama_index.core import VectorStoreIndex, SimpleDirectoryReader

documents = SimpleDirectoryReader("data").load_data()
index = VectorStoreIndex.from_documents(documents)
answer = index.as_query_engine().query("定价文档里改了什么？")
```

回答问题的模型就是 `Settings.llm` 里那个。Embedding 是另一回事：Poixe 公开的 `/v1/models` 列表（2026-12-20 为 186 个 id）里没有 embedding 模型，API 参考里也没有 `/v1/embeddings` 页面，所以建议生成模型走网关、向量化用本地模型（例如 `HuggingFaceEmbedding`）或另找 embedding 服务商。`llama-index-embeddings-openai-like` 里确实有 `OpenAILikeEmbedding`，但它的参数是 `model_name` 加 `api_base`（不是 `model`），且服务端得真提供 embedding 接口。

## Responses 协议和其他形态

Poixe 的协议兼容页写明同一入口支持 4 种文本协议、不做协议转换：Chat Completions、Responses、Anthropic Messages、Gemini Content。`OpenAILike` 走的是 Chat Completions。要用 Responses API，就从同一个包导入 `OpenAILikeResponses`，传同样的 `api_base`、`model`、`api_key` 和 `is_function_calling_model`，它的输出上限字段叫 `max_output_tokens`。

## 6 个报错对照表

| 现象 | 原因 | 处理 |
|---|---|---|
| 第一次调用就 404 `model_not_found` | `api_base` 少了 `/v1`，或模型 id 不在目录里 | 写 `https://api.poixe.com/v1`；id 从 `/v1/models` 复制 |
| 请求打到 `/completions` 报 404 / 400 | `is_chat_model` 还是 `False` | 设 `True` |
| 401，或 JSON 里 `error.source` 为 `system` | Key 没进环境变量；令牌过期/被禁用 | 显式传 `api_key`；去控制台看令牌状态 |
| 提示词莫名被截断、`max_tokens` 算得不对 | `context_window` 还是 3900 | 填模型真实窗口 |
| Agent 从不调用工具 | `is_function_calling_model` 是 `False` | 支持工具的模型设 `True` |
| 客户端 60 秒超时，或到 120 秒左右收到一页 HTML | LlamaIndex 默认 60 秒；Poixe 主接口挂在 CDN 后，有 120 秒强制超时且返回 HTML | 把 `timeout` 提到 `120.0`；更长任务换副接口（`api-eu-central-1-dc8.poixe.com`） |

## 这个 `api_base` 后面的计费

Poixe 的计费分三步：先按厂商官方价算费用，再乘平台折扣，最后从美元余额扣除。2026-12-20 的平台折扣是 8.0 折（× 0.8）：

| 模型 | 官方价 输入 / 输出（每百万） | Poixe 输入 / 输出（每百万） |
|---|---|---|
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 |
| `claude-opus-5-5` | $4 / $20 | $3.20 / $16.00 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `deepseek-v4-flash` | $0.2985 / $1.194 | $0.24 / $0.96 |

这是折后价，不是免费额度：站点页面口径是 57%+ 的模型免费（约 106 个），同一个 Key 能调全部 186 个 id，充值 $5 起。

## 参考来源

- [LlamaIndex — OpenAILike API 参考](https://developers.llamaindex.ai/python/framework-api-reference/llms/openai_like/)（参数与默认值，2026-12-20 核对）
- [LlamaIndex — Using LLMs](https://developers.llamaindex.ai/python/framework/module_guides/models/llms/) 与 [Customizing LLMs](https://developers.llamaindex.ai/python/framework/module_guides/models/llms/usage_custom/)
- [llama-index-llms-openai-like（PyPI，0.9.0）](https://pypi.org/project/llama-index-llms-openai-like/)、[run-llama/llama_index（GitHub，MIT，53.3k star，2026-12-20 查询）](https://github.com/run-llama/llama_index)
- 源码：`llama_index/llms/openai/utils.py`（`resolve_openai_credentials` 读 `OPENAI_API_KEY`、`OPENAI_API_BASE`）与 `llama_index/llms/openai_like/base.py`
- [Poixe 文档 — 模型价格](https://docs.poixe.com/cn/docs/models-pricing/pricing)、[接口地址 Base URL](https://docs.poixe.com/cn/api-reference/introduction/base-url)、[文本接口协议兼容性](https://docs.poixe.com/cn/api-reference/introduction/protocols)、[错误类型概览](https://docs.poixe.com/cn/api-reference/introduction/errors/overview)
- Poixe 实测（2026-12-20）：`GET https://api.poixe.com/v1/models` 返回 186 个 id，无 embedding 模型；价格接口 `gemini/default/gemini-4-neon`、`claude/default/claude-opus-5-5`、`chatgpt/default/gpt-6.3-astra`、`deepseek/default/deepseek-v4-flash` 折扣均为 0.8
