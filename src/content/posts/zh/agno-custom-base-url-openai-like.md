---
title: "Agno 接入第三方 API：OpenAILike 与 OpenAIChat 的默认值差异、system 角色映射和 api_key 的坑（2026）"
pubDatetime: 2026-12-21T10:16:00Z
modDatetime: 2026-12-21T10:16:00Z
description: "Agno 怎么接 OpenAI 兼容中转站：OpenAILike 和 OpenAIChat 的默认值差在哪、为什么 OpenAILike 的 api_key 默认是字符串 not-provided、system 角色为什么被改成 system、OpenResponses 什么时候用，以及 57 个 provider 适配器和 Poixe AI 的 2026 价格。"
tags: [agno, openai-compatible, api-gateway, agents, python]
draft: false
ogImage: "../../../assets/images/blog/agno-custom-base-url-openai-like-cover.png"
---

![agno-agi/agno 在 GitHub 上的社交预览图：44k star、6k fork](../../../assets/images/blog/agno-custom-base-url-openai-like-cover.png)

*GitHub 给 `agno-agi/agno` 生成的预览图，2026-12-21 下载：44k star、6k fork，Apache-2.0 协议。*

Agno 是开源的 Agent 框架，仓库 43,570 star，最新版本 **v3.3.5**（2026-12-18 发布）。所有模型都挂在 `Agent` 的同一个 `model=` 位置上，官方文档说，接"任何暴露 OpenAI 兼容 Chat Completions API 的厂商"的办法就是 `OpenAILike` 加一个 `base_url`。

这个类很小——`agno/models/openai/like.py` 全文 32 行——实际踩坑基本都来自它继承和覆盖的默认值。下面按 v3.3.5 源码逐条过。

## 六行代码接上

```python
import os
from agno.agent import Agent
from agno.models.openai.like import OpenAILike

agent = Agent(
    model=OpenAILike(
        id="deepseek-v4-flash",
        api_key=os.environ["POIXE_API_KEY"],
        base_url="https://api.poixe.com/v1",
        timeout=60,
        max_retries=2,
    ),
    markdown=True,
)
agent.print_response("用两句话讲个恐怖故事。")
```

`base_url` 写到 `/v1` 为止，OpenAI 客户端会自己拼 `/chat/completions`；`id` 原样发出，所以必须和网关的模型列表完全一致。

## OpenAILike 和 OpenAIChat 差在哪

`OpenAILike` 是 `OpenAIChat` 的 dataclass 子类，只改了四处：

| | `OpenAIChat` | `OpenAILike` |
|---|---|---|
| `id` 默认值 | `gpt-5.4-mini` | `not-provided` |
| `name` 默认值 | `OpenAIChat` | `OpenAILike` |
| `api_key` 默认值 | `None` → 读 `OPENAI_API_KEY`，缺了抛 `ModelAuthenticationError` | 字面量字符串 `"not-provided"` |
| `system` / `developer` 角色 | 映射成 `developer` | 两者都映射成 `system` |

其余全部继承自 `OpenAIChat`：请求字段（`temperature`、`max_tokens`、`max_completion_tokens`、`reasoning_effort`、`seed`、`stop`）、客户端字段（`organization`、`timeout`、`max_retries`、`default_headers`、`default_query`、`http_client`、`client_params`）以及缓存的 `client` / `async_client`。

## api_key 默认值是一个字符串，不是 None

![Agno 文档：OpenAILike 加自定义 base_url 的 agent.py 示例](../../../assets/images/blog/agno-custom-base-url-openai-like-2.png)

*Agno 文档 "OpenAI-compatible models" 页面截图，2026-12-21：官方给的 `OpenAILike` 示例，改的就是 `base_url`。*

这一条最费时间。`OpenAIChat._get_client_params()` 开头是：

```python
if not self.api_key:
    self.api_key = getenv("OPENAI_API_KEY")
    if not self.api_key:
        raise ModelAuthenticationError(...)
```

而 `OpenAILike` 把 `api_key` 默认成 `"not-provided"`——一个真值字符串——那个读环境变量的分支永远不会进。于是不传 key 创建 `OpenAILike` 时本地不会报错，请求直接带着这个占位符当 Bearer token 发出去，网关回 401。默认 `id` 同理：忘了传，就是向端点要一个叫 `not-provided` 的模型。两个参数都显式传，最好从环境变量读，像上面的例子那样。

## 为什么 OpenAILike 要改 system 角色

`OpenAIChat.default_role_map` 把系统消息发成 `developer`，这是新版 OpenAI 模型期望的写法。第三方 Chat Completions 服务经常只认 `system`，所以 `OpenAILike` 自带：

```python
default_role_map = {
    "system": "system",
    "developer": "system",
    "user": "user",
    "assistant": "assistant",
    "tool": "tool",
}
```

如果某个端点还是不认角色，就自己传 `role_map`。Agno 文档里的 Mistral 示例把 `OpenAIChat` 指向 `https://api.mistral.ai/v1`，并在映射里加了 `{"model": "assistant"}`——`model` 是 Agno 内部表示助手消息的键，映射负责把它翻成厂商使用的名字。

## 端点实现的是 Responses API 时用 OpenResponses

如果端点实现的是 Open Responses 规范而不是 Chat Completions，用 `OpenResponses`：

```python
from agno.models.openai import OpenResponses

model = OpenResponses(id="your-model-id", base_url="https://api.poixe.com/v1", api_key="...")
```

这个类默认无状态（`store=False`），也不会用 `previous_response_id` 串请求——源码 docstring 的说法是大多数 OpenAI 兼容厂商不支持这种串联。它的 `id`、`api_key` 默认值同样是 `"not-provided"`。

## 专用适配器和 provider 注册表

Agno 3.3.5 带 57 个 provider 目录，`_PROVIDERS` 注册表有 70 多个 key，例如 `openai`、`openai-chat`、`openai-responses`、`openrouter`、`deepseek`、`together`、`vllm`、`ollama`、`litellm`。字符串写法 `Agent(model="openai:gpt-5.4")` 用的是这些默认值——注意 `openai` 映射到 `OpenAIResponses`，`openai-chat` 才映射到 `OpenAIChat`。

注册表里没有 `OpenAILike` 的 key，所以自定义端点只能实例化类。不少适配器本身就是 `OpenAILike` 子类：`DeepSeek` 声明为 `class DeepSeek(OpenAILike)`，`base_url = "https://api.deepseek.com"`，key 读 `DEEPSEEK_API_KEY`。流式场景补一条：如果厂商在最后一个 chunk 里返回累计 token 数而不是每块增量，设 `collect_metrics_on_completion=True`。

## 调用失败时查这几项

| 现象 | 检查 |
|---|---|
| 第一次请求就 401 | 没传 `api_key`——`OpenAILike` 默认 `"not-provided"`，不会去读 `OPENAI_API_KEY` |
| 报模型不存在 | `id` 必须等于网关的模型 ID；Poixe 是连字符写法，如 `claude-sonnet-5-5`，不是点号写法 |
| 400 说 `developer` 角色不对 | 换 `OpenAILike`，或自己传 `role_map` |
| 404 | `base_url` 少了 `/v1`，或者已经包含了 `/chat/completions` |
| 工具调用 / JSON schema 被拒 | 端点可能不支持原生结构化输出；`strict_output` 默认 `True`，文档说哪些参数可用取决于端点和模型，开之前先测 |

## Poixe AI 的数字（2026-12-20 核对）

Poixe AI 四种协议各自转发、不做协议转换；Agno 这几个类发的是 Chat Completions（选 `OpenResponses` 时走 Responses）。Base URL `https://api.poixe.com/v1`；`/v1/models` 共 186 个模型 ID，约 106 个免费，$5 起充，2000 档官方价 8 折。

| 模型 | 官方价（输入 / 输出 每百万） | Poixe 8 折 |
|---|---|---|
| deepseek-v4-flash | $0.2985 / $1.194 | $0.24 / $0.96 |
| gpt-6.3-astra | $8 / $40 | $6.40 / $32 |
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8 |
| gemini-helium | $1.50 / $7.50 | $1.20 / $6 |

## 参考来源

- Agno 仓库与源码 v3.3.5（2026-12-18 发布）：https://github.com/agno-agi/agno —— `libs/agno/agno/models/openai/chat.py`、`like.py`、`open_responses.py`、`libs/agno/agno/models/utils.py`
- OpenAI-compatible models 文档：https://docs.agno.com/models/providers/openai-like
- OpenAILike 参数参考：https://docs.agno.com/reference/models/openai-like
- 自定义 role_map 示例：https://docs.agno.com/examples/models/openai/chat/custom-role-map
- Poixe AI 价格与文档：https://poixe.com/pricing 、https://docs.poixe.com
