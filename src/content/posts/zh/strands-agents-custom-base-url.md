---
title: "Strands Agents 接入第三方 API：OpenAIModel 的 client_args、/v1 规则与仓库搬到 harness-sdk（2026）"
pubDatetime: 2026-12-21T12:00:00Z
modDatetime: 2026-12-21T12:00:00Z
description: "AWS 开源 Agent SDK Strands 怎么接到任意 OpenAI 兼容中转：OpenAIModel 里 client_args={'base_url': ...} 怎么写、为什么地址必须带 /v1、client= 与 client_args= 不能混用、写错顶层参数为什么只给警告不报错，以及仓库改名 strands-agents/harness-sdk 后源码路径怎么变。Poixe AI 示例：https://api.poixe.com/v1，186 个模型，官方价 8 折。"
tags: [strands-agents, openai-compatible, base-url, api-gateway, python]
draft: false
ogImage: "../../../assets/images/blog/strands-agents-custom-base-url-cover.png"
---

![strands-agents/harness-sdk 在 GitHub 上的社交预览图：10k star、2k fork、482 位贡献者](../../../assets/images/blog/strands-agents-custom-base-url-cover.png)

*GitHub 给 `strands-agents/harness-sdk` 生成的预览图，2026-12-21 下载：10k star、2k fork、482 位贡献者，Apache-2.0 协议。*

Strands Agents 是 AWS 开源的 Agent SDK：9,551 star（2026-12-21 查询），Apache-2.0，PyPI 包 **strands-agents 1.70.0** 于 2026 年 12 月 15 日发布。它默认走 Bedrock，但自带一个 OpenAI provider，能接任何 OpenAI 兼容端点。官方示例大多只写 `api_key`；想接中转——公司网关、自建 vLLM，或者 Poixe AI 这类聚合平台——只需要在 `client_args` 里多写一个键，外加两个决定第一次调用成不成的细节。

先说一个仓库变更：`github.com/strands-agents/sdk-python` 现在会跳转到 **strands-agents/harness-sdk**。README 里 SDK 代码按语言分在 `strands-py/`、`strands-ts/`（TypeScript）和 `strands-rs/`（Rust，开发者预览），另外还有 `harness-py/ts/rs`、`strands-cli`、`strands-mcp` 几个目录。搜源码时注意，原来的 `src/strands/models/openai.py` 现在是 `strands-py/src/strands/models/openai.py`。

## 七行代码接上

```python
import os
from strands import Agent
from strands.models.openai import OpenAIModel

model = OpenAIModel(
    client_args={
        "api_key": os.environ["POIXE_API_KEY"],
        "base_url": "https://api.poixe.com/v1",   # 必须带 /v1
    },
    model_id="deepseek-v4-flash",
    params={"max_tokens": 4096, "temperature": 0.7},
)
agent = Agent(model=model)
print(agent("Explain tool calling in one sentence."))
```

安装要带 extra：`pip install 'strands-agents[openai]'`。1.70.0 里这个 extra 会装 `openai>=1.68.0,<4.0.0` 和 `aws-bedrock-token-generator`。Strands 不会改写 `client_args`——`_get_client` 直接把它塞给 `openai.AsyncOpenAI(**client_args)`，所以 `base_url`、`api_key`、`timeout`、`max_retries`、`default_headers` 都是 OpenAI Python 客户端原来那套参数。如果干脆不传 `client_args`，OpenAI SDK 会读它惯例的 `OPENAI_API_KEY` 和 `OPENAI_BASE_URL` 环境变量。

## 为什么地址必须到 /v1 为止

OpenAI 客户端会在 base URL 后面拼 `/chat/completions`，Strands 不做任何归一化；官方文档自己的 OpenRouter 示例传的就是 `https://openrouter.ai/api/v1`。漏了 `/v1`，Strands 就会 POST 到 `https://api.poixe.com/chat/completions`，直接 404。带路径前缀的端点同理：你填的地址加上 `/chat/completions` 得是一个真实存在的路径。

项目自己排错帖（discussion #412）里还有两个高频坑：

- `api_key` 必须是非空字符串。OpenAI 客户端会拒绝 `""`，所以对接不校验鉴权的本地服务时，随便填个 `"not-needed"` 之类的占位符。
- `model_id` 必须和端点真实暴露的 id 一致，用 `GET <base_url>/models` 查。

## client= 和 client_args= 只能选一个

`OpenAIModel.__init__` 有三种入口：传预先建好的 `client`、传 `client_args` 字典（docstring 里标注为 "legacy approach"），或者都不传（走环境变量）。前两种混着用会直接抛 `ValueError("Only one of 'client' or 'client_args' should be provided, not both.")`。

什么时候值得自己传 client？Strands **每个请求都新建一个 `AsyncOpenAI`**，源码注释写明这是为了避免底层 httpx 连接在 asyncio event loop 之间共享。脚本或对话轮次不多的 Agent 无所谓，但高并发 worker 里这意味着每次模型调用都要重新 TCP/TLS 握手一次。传 `client=AsyncOpenAI(base_url=..., api_key=...)` 就能复用连接池，生命周期由你自己管（Strands 不会去关它）。

还有第四种入口 `bedrock_mantle_config`，走 Amazon Bedrock 的 OpenAI 兼容端点，由配置自己推导 `base_url` 和 `api_key`；它不能和现成的 `client` 同用，此时 `client_args` 里也不允许出现这两个键。

## 写错了只给警告的顶层参数

`OpenAIModel(**model_config)` 校验的是一个只有四个字段的 TypedDict：`model_id`、`params`、`stream`、`cache_config`（另加 `model_info` 覆盖）。

```python
OpenAIModel(client_args={...}, base_url="https://api.poixe.com/v1")  # 错的
```

这行会打出一条警告——*Invalid configuration parameters: ['base_url']. Valid parameters are: [...]*——然后忽略这个键。校验只是 warning 不是异常，所以脚本继续跑，然后悄悄去调 OpenAI 而不是你的中转。`base_url` 要放进 `client_args`，`model_id` 和 `params` 才是顶层参数。

![Strands Agents 官方文档 OpenAI provider 页，client_args 里传 api_key 与 base_url 的示例](../../../assets/images/blog/strands-agents-custom-base-url-2.png)

*Strands Agents 文档的 OpenAI provider 页，2026-12-21 截图：`base_url` 写在 `client_args` 里。*

## 一离开 api.openai.com 就会继承的默认值

- **流式默认带 usage。** 请求默认走流式（`stream` 默认 True），Strands 会加 `stream_options={"include_usage": True}`，除非你自己设了。如果兼容端点拒收这个字段，传 `params={"stream_options": None}`：Strands 发请求前会剔掉 `None` 值，这是关掉默认值的方式。
- **tools 与推理的那个兜底是有域名限制的。** 有些 OpenAI 模型在 Chat Completions 上只在推理关闭时接受 tools，Strands 会自动发 `reasoning_effort="none"` 并警告一次。这套逻辑只在客户端 host 匹配 `api.openai.com` 或 `bedrock-mantle.[region].api.aws`（正则 `_TOOL_LIMITS_HOST`）时生效。指向中转时既不会警告也不会注入——你要么自己设 `reasoning_effort`，要么按警告里建议的换 `OpenAIResponsesModel`。
- **LiteLLMModel 是另一个类。** 它包的是 litellm，要装自己的 extra（`strands-agents[litellm]`）。指向网关时记得在 `client_args` 里设 `use_litellm_proxy=True`，否则 litellm 会把 `base_url` 当成直连上游；打开后 Strands 会把 `model_id` 改写成 `litellm_proxy/<别名>`。
- **TypeScript 和 Rust 也有。** TypeScript 是 `new OpenAIModel({api: 'chat', apiKey, clientConfig: {baseURL}, modelId})`；Rust 用 `OpenAIClientConfig::builder().base_url(...)`。

## Poixe AI 的数字（2026-12-20 核对）

Poixe AI 四种协议各自直通、不做协议转换，所以 `OpenAIModel`（Chat Completions）只能用到走这条路由的模型。OpenAI 风格调用的 base URL 是 `https://api.poixe.com/v1`（Anthropic Messages 不带 `/v1`）；`/v1/models` 里 186 个模型 ID；约 106 个免费；$5 起充；2000 档官方价 8 折。

| 模型 | 官方价（输入 / 输出，每百万 Token） | Poixe 8 折 |
|---|---|---|
| deepseek-v4-flash | $0.2985 / $1.194 | $0.24 / $0.96 |
| gpt-6.3-astra | $8 / $40 | $6.40 / $32 |
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8 |
| gemini-helium | $1.50 / $7.50 | $1.20 / $6 |

## 参考来源

- Strands Agents 仓库与源码（main，2026-12-21）：https://github.com/strands-agents/harness-sdk —— `strands-py/src/strands/models/openai.py`、`_validation.py`、`litellm.py`、`strands-py/pyproject.toml`、`README.md`
- GitHub discussion #412「How to connect a custom OpenAI-compatible server」：https://github.com/strands-agents/harness-sdk/discussions/412
- OpenAI provider 文档：https://strandsagents.com/docs/user-guide/sdk/model-providers/openai/
- PyPI strands-agents 1.70.0（2026-12-15）：https://pypi.org/project/strands-agents/
- Poixe AI 价格与文档：https://poixe.com/pricing ，https://docs.poixe.com
