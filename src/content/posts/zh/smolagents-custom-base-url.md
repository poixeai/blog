---
title: "smolagents 接入第三方 API：OpenAIModel 的 api_base、OpenAIServerModel 改名与 CLI 的一个小坑（2026）"
pubDatetime: 2026-12-21T09:20:00Z
modDatetime: 2026-12-21T09:20:00Z
description: "Hugging Face smolagents 1.26 怎么接到任意 OpenAI 兼容中转：OpenAIModel(api_base=...) 怎么写、为什么老教程写 OpenAIServerModel、什么时候该用 LiteLLMModel，以及必须知道的三个默认值（tool_choice=required、stop 被吞、3 次重试）和 CLI 选错模型类型报错。Poixe AI 示例：https://api.poixe.com/v1，186 个模型，官方价 8 折。"
tags: [smolagents, openai-compatible, base-url, python, hugging-face]
draft: false
ogImage: "../../../assets/images/blog/smolagents-custom-base-url-cover.png"
---

![huggingface/smolagents 在 GitHub 上的社交预览图：31k star，标语“a barebones library for agents that think in code”](../../../assets/images/blog/smolagents-custom-base-url-cover.png)

*GitHub 给 `huggingface/smolagents` 生成的预览图，2026-12-21 下载：31k star、3k fork，Apache-2.0 协议。*

smolagents 是 Hugging Face 的“用代码思考的 Agent”库：核心 agent 逻辑大约 1,000 行，`CodeAgent` 把工具调用写成 Python 代码，`ToolCallingAgent` 写成 JSON。**v1.26.1** 于 2026 年 12 月 16 日发布，仓库 30,921 star（2026-12-21 查询）。

官方示例默认用 `InferenceClientModel` 走 Hugging Face 的 Inference Providers。想换成别的网关——公司中转、自建 vLLM、或者 Poixe AI 这类聚合平台——把模型类换成 `OpenAIModel`，填 `api_base` 就行。

## 四行代码接上

```python
from smolagents import CodeAgent, OpenAIModel

model = OpenAIModel(
    model_id="deepseek-v4-flash",                       # 直接写模型 id，不要厂商前缀
    api_base="https://api.poixe.com/v1",                # 到 /v1 为止
    api_key="sk-...",
)
agent = CodeAgent(tools=[], model=model)
print(agent.run("用两句话解释什么是 kernel。"))
```

`OpenAIModel` 继承 `ApiModel`，内部包的是 `openai.OpenAI`，请求走 `client.chat.completions.create`。base URL 必须带 `/v1`，因为 OpenAI SDK 会在你给的地址后面拼 `/chat/completions`。先装 extra：`pip install "smolagents[openai]"`，没装会直接报：

```
ModuleNotFoundError: Please install 'openai' extra to use OpenAIModel: `pip install 'smolagents[openai]'`
```

## OpenAIServerModel 已经改名成 OpenAIModel

现在类名是 `OpenAIModel`。v1.26.1 的 `src/smolagents/models.py` 里，旧名字只是一行别名：

```python
OpenAIServerModel = OpenAIModel
```

两个名字都在 `__all__` 里，所以老教程写的 `OpenAIServerModel(model_id=..., api_base=..., api_key=...)` 照样能跑。v1.26.1 的 API 文档只列 `OpenAIModel`，签名是：

```
OpenAIModel(model_id, api_base=None, api_key=None, organization=None,
            project=None, client_kwargs=None, custom_role_conversions=None,
            flatten_messages_as_text=False, **kwargs)
```

### api_base 在内部做了什么

`__init__` 会把显式参数拷进一个 `client_kwargs` 字典：`api_base` 变成 `base_url`，`api_key` 原样传，`organization` / `project` 一起带上。值为 `None` 的键不会被删掉，于是 SDK 自己的默认值生效——也就是说两个参数都留空时，`openai` 包会悄悄去读环境变量 `OPENAI_BASE_URL` 和 `OPENAI_API_KEY`。

这个字典也是个后门，SDK 支持的其它参数都能塞进去：

```python
model = OpenAIModel(
    model_id="gpt-6.2-sol",
    client_kwargs={"base_url": "https://api.poixe.com/v1", "api_key": "sk-...", "max_retries": 2},
)
```

### 三个容易踩的默认值

- **`tool_choice` 默认是 `"required"`。** 只要传了 tools，`_prepare_completion_kwargs` 就会发 `tools=[...]` 和 `tool_choice="required"`，除非你显式覆盖。有些中转或推理模型不接受强制工具选择，遇到 400 就在构造参数里传 `tool_choice=None` 或 `"auto"`。
- **o3/o4、gpt-5 和 grok 系列不传 `stop`。** `supports_stop_parameter()` 匹配 `o3*`（`o3-mini` 除外）、`o4*`、`gpt-5*`、`grok-*`，这些 id 不发 `stop` 参数，改成在本地把输出截断。
- **重试范围比想象窄。** `ApiModel` 在客户端自带重试之外再套一层 `Retrying(max_attempts=3, wait_seconds=60, exponential_base=2, jitter=True)`，但只对限流错误生效（`429`、`rate limit`、`too many requests`）；`insufficient_quota` 明确不重试。

构造时传的 kwargs（`temperature`、`max_tokens` 之类）优先级高于调用时传的 kwargs，源码注释写的是 `self.kwargs` → 显式 kwargs → 内置参数的顺序。

## 想让模型 id 带前缀，就用 LiteLLMModel

```python
from smolagents import LiteLLMModel

model = LiteLLMModel(
    model_id="openai/deepseek-v4-flash",
    api_base="https://api.poixe.com/v1",
    api_key="sk-...",
)
```

先 `pip install "smolagents[litellm]"`。LiteLLM 按斜杠前的厂商前缀路由，所以对接通用 OpenAI 兼容网关时要写 `openai/<模型 id>`；只写裸 id 的话 LiteLLM 会按名字猜厂商。`flatten_messages_as_text` 只对 `ollama`、`groq`、`cerebras` 开头的 id 默认 `True`。需要负载均衡时还有 `LiteLLMRouterModel`。

## CLI 有 --api-base，但别选 OpenAIServerModel

```bash
smolagent "总结这个 URL" \
  --model-type OpenAIModel --model-id deepseek-v4-flash \
  --api-base https://api.poixe.com/v1 --api-key "$POIXE_API_KEY"
```

v1.26.1 的 `cli.py` 里，交互式提示给的选项是 `["InferenceClientModel", "OpenAIServerModel", "LiteLLMModel", "TransformersModel"]`，而 `load_model()` 只判断 `model_type == "OpenAIModel"`，所以选了旧名字会直接抛 `ValueError: Unsupported model type: OpenAIServerModel`。此外 `OpenAIModel` 分支的默认 `api_base` 是 `https://api.fireworks.ai/inference/v1`、默认 key 读 `FIREWORKS_API_KEY`，记得把 `--api-base` 和 `--api-key` 都显式传上。

## Poixe AI 的数字（2026-12-20 核对）

Poixe AI 四种协议各自转发、不做协议转换，而 smolagents 只发 Chat Completions，所以挑支持该协议的模型即可。Base URL `https://api.poixe.com/v1`；`/v1/models` 共 186 个模型 id，约 106 个免费，$5 起充，2000 档官方价 8 折（下表右列）。

| 模型 | 官方价（输入 / 输出 每百万） | Poixe 8 折 |
|---|---|---|
| deepseek-v4-flash | $0.2985 / $1.194 | $0.24 / $0.96 |
| gpt-6.2-sol | $2 / $10 | $1.60 / $8 |
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8 |
| gemini-4-neon | $3 / $15 | $2.40 / $12 |

## 参考来源

- smolagents 仓库与源码，v1.26.1（2026-12-16 发布）：https://github.com/huggingface/smolagents —— `src/smolagents/models.py`、`src/smolagents/cli.py`
- smolagents Models API 文档：https://huggingface.co/docs/smolagents/en/reference/models
- smolagents 入门指南：https://huggingface.co/docs/smolagents/en/guided_tour
- Poixe AI 价格与模型列表：https://poixe.com/pricing 、https://docs.poixe.com
