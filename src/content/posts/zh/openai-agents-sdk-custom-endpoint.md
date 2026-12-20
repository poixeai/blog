---
title: "OpenAI Agents SDK 接入第三方 API：set_default_openai_client、OpenAIChatCompletionsModel 与 tracing 401 报错（2026）"
pubDatetime: 2026-12-20T11:15:00Z
modDatetime: 2026-12-20T11:15:00Z
description: "把 OpenAI Agents SDK 接到任意 OpenAI 兼容网关：单个 Agent 用 AsyncOpenAI(base_url=...) + OpenAIChatCompletionsModel，全局用 set_default_openai_client 与 set_default_openai_api，再处理两个最先撞上的报错——tracing 401 和 Responses 404。Poixe AI 示例：https://api.poixe.com/v1，186 个模型，官方价 8 折。"
tags: [openai-agents-sdk, python, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/openai-agents-sdk-custom-endpoint-cover.png"
---

![OpenAI Agents SDK 文档 Non-OpenAI models：set_default_openai_client、ModelProvider、Agent.model](../../../assets/images/blog/openai-agents-sdk-custom-endpoint-cover.png)

*Agents SDK 文档的「Non-OpenAI models」对照表（截图于 2026-12-20）：`set_default_openai_client` 是全局默认，`ModelProvider` 按 run 生效，`Agent.model` 按 Agent 生效。*

OpenAI Agents SDK（`openai-agents` 0.28.0）默认假设三件事：你的端点说 Responses 协议、用 OpenAI 的 Key 鉴权、trace 传回 OpenAI。把地址换成中转网关（比如 Poixe AI，186 个模型、官方价 8 折、$5 起充），这三个假设会各自变成一个问题——要换的 client、可能要换的模型形态、以及必然 401 的 tracing 上报。官方文档三处都写了，下面按能跑通的顺序一次改完。

## 安装

```bash
pip install openai-agents
```

包版本 0.28.0（PyPI 最新，2026-12-20 查询），需要 Python 3.10+。仓库 `openai/openai-agents-python` 为 MIT 协议，31.4k star、5.3k fork（2026-12-20 查询）。

![openai/openai-agents-python 仓库页](../../../assets/images/blog/openai-agents-sdk-custom-endpoint-2.png)

*GitHub 上的 `openai/openai-agents-python` 仓库（截图于 2026-12-20）：MIT 协议，31.4k star，最新 Release v0.28.0。*

## 单个 Agent 接一个网关：最短可用配置

```python
import asyncio, os
from agents import (
    Agent,
    AsyncOpenAI,
    OpenAIChatCompletionsModel,
    Runner,
    set_tracing_disabled,
)

set_tracing_disabled(True)   # 这个项目没有 platform.openai.com 的 Key

client = AsyncOpenAI(
    base_url="https://api.poixe.com/v1",
    api_key=os.environ["POIXE_API_KEY"],
)
model = OpenAIChatCompletionsModel(model="deepseek-v4-flash", openai_client=client)
agent = Agent(name="Helper", instructions="回答要简短。", model=model)

async def main():
    result = await Runner.run(agent, "2 + 2 等于几？")
    print(result.final_output)

asyncio.run(main())
```

这段几乎就是文档里的 `custom_example_agent.py`，只是换成了 Poixe 的 base URL 和 `GET https://api.poixe.com/v1/models` 里的模型 id。`set_tracing_disabled(True)` 是文档特意加的一行，因为这个示例项目没有 OpenAI 官方平台的 Key。

## 三种接法：全局、按 run、按 Agent

| 作用域 | 写法 | 适用场景 |
|---|---|---|
| 全局默认 | `set_default_openai_client(client, use_for_tracing=False)` + `set_default_openai_api("chat_completions")` | 几乎所有 Agent 都走同一个网关 |
| 按 run | 把 `ModelProvider` 作为 `RunConfig(model_provider=...)` 传入 | 某一次 run 要换 provider |
| 按 Agent | `Agent(model=OpenAIChatCompletionsModel(...))` | 同一个工作流里不同 Agent 用不同模型或服务 |

走全局这条时，文档的原话是 `set_default_openai_api("chat_completions")`「在通过环境变量设置 `OPENAI_API_KEY` 和 `OPENAI_BASE_URL` 时可用」——默认 client 是从环境变量构建的，所以两个都 export 就行。注意 `use_for_tracing` 默认是 `True`：这个 client 的 Key 会同时被拿去上传 trace，而在中转让它会上传到错误的地址。传 `False`，然后要么关 tracing，要么用真正的 OpenAI Key 调 `set_tracing_export_api_key()`。

如果网关要求带命名空间的字面 id（`openai/...` 或 `vendor/...`），文档指向 `MultiProvider(openai_base_url=..., openai_api_key=..., openai_prefix_mode="model_id", unknown_prefix_mode="model_id")`；默认情况下未知前缀会抛 `UserError` 而不是原样透传。Poixe 的 id 没有前缀，用普通 client 更简单。

## 报错一：tracing 401

tracing 默认开启，会把事件上传到 OpenAI 的服务器。没有 platform.openai.com 的 Key，就会冒出一堆和模型调用无关的 401。文档给了三个办法：

1. 直接关掉：`set_tracing_disabled(True)`、环境变量 `OPENAI_AGENTS_DISABLE_TRACING=1`，或单次 run 用 `RunConfig(tracing_disabled=True)`。
2. 保留 tracing，但用 `set_tracing_export_api_key(...)` 单独给一个 OpenAI 官方 Key。
3. 换成非 OpenAI 的 trace 处理器（文档列了 Langfuse、Logfire、MLflow、Braintrust 等）。

tracing 文档里还有一句提醒：关掉之后不再产生新的 trace，但默认批量处理器已经缓冲的数据仍可能被发出——退出前调 `flush_traces()` 时会把它送出去。

## 报错二：Responses 404

SDK 默认走 Responses API，只实现了 Chat Completions 的第三方服务会直接 404。两条路：调 `set_default_openai_api("chat_completions")`，或者像上面那样用 `OpenAIChatCompletionsModel` 包一层 client。Poixe 同时提供四种协议且不做互转（Chat Completions、Responses、Anthropic Messages、Gemini Content），文档把 Chat Completions 定为推荐默认，所以即使 `/v1/responses` 存在，用 Chat Completions 模型类也是最稳的。

## 文档点名的 Chat Completions 坑

- 不要传 `conversation_id` 和 `previous_response_id`，并保持 `auto_previous_response_id=False`；否则 runner 可能发出一个找不到对应调用的工具结果。
- 还没产出文本、工具调用或拒答就以 `finish_reason="length"` 结束的响应，会抛 `ModelBehaviorError`，被当作预算耗尽而不是内容拒答——拒答处理器不会触发。
- Chat Completions 上的音频输出会抛 `AgentsException("Audio is not currently supported")`；音频请走 voice 或 Realtime 路径。
- `OpenAIProvider(use_responses=False, strict_feature_validation=True)` 可以把被静默忽略的特性（conversation id、旧 prompt 配置）变成明确报错。
- 跨 run 保留历史用 session 或 `result.to_input_list()`，这是文档给的替代服务端状态的做法。

## 值得手动覆盖的默认值

如果 `Agent` 不传 model，SDK 会用 `gpt-5.6-luna`，并带 `reasoning.effort="none"` 和 `verbosity="low"`。这个 id 在 Poixe 上恰好存在（官方价 $0.20 / $1.20，8 折后 $0.16 / $0.96），所以不设 model 不会报错，只会按 OpenAI 的默认形态跑。建议显式指定模型——全局用 `OPENAI_DEFAULT_MODEL` 或 `RunConfig(model=...)`；GPT-5/6 上要控制推理强度就传 `ModelSettings(reasoning=Reasoning(effort=...))`。

## 这条 base_url 背后的 Poixe 价格

| 模型 | 官方 入/出（每百万 Token） | Poixe 入/出（每百万 Token） |
|---|---|---|
| `gpt-5.6-luna` | $0.20 / $1.20 | $0.16 / $0.96 |
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8.00 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 |
| `deepseek-v4-flash` | $0.2985 / $1.194 | $0.24 / $0.96 |

价格是厂商官方价乘以平台折扣（2026-12-20 为 8.0 折，× 0.8），从 USD 余额扣。当天目录共 186 个 id，站上标称约 106 个免费模型，$5 起充。

## 参考来源

- [OpenAI Agents SDK — Models](https://openai.github.io/openai-agents-python/models/)（Non-OpenAI models、Chat Completions 兼容性、排错、`MultiProvider`），2026-12-20 核对
- [OpenAI Agents SDK — Tracing](https://openai.github.io/openai-agents-python/tracing/)（默认开启、关闭方式、缓冲数据提醒）
- [OpenAI Agents SDK — API reference](https://openai.github.io/openai-agents-python/ref/)（`set_default_openai_client(client, use_for_tracing=True)`、`set_default_openai_api`、`set_tracing_disabled`）
- [PyPI: openai-agents](https://pypi.org/project/openai-agents/)（0.28.0）与 [GitHub: openai/openai-agents-python](https://github.com/openai/openai-agents-python)（MIT，31.4k star，2026-12-20 查询）
- [Poixe 文档 — 文本接口协议兼容性](https://docs.poixe.com/cn/api-reference/introduction/protocols)、[OpenAI Responses](https://docs.poixe.com/cn/api-reference/text-api/openai-responses/overview)
- Poixe 实测（2026-12-20）：`GET https://api.poixe.com/v1/models` → 186 个 id，含 `gpt-5.6-luna`、`gpt-6.2-sol`、`gpt-6.3-astra`、`gemini-4-neon`、`deepseek-v4-flash`；价格接口折扣 0.8
