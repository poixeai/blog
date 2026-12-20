---
title: "AutoGen 已归档：自定义 base_url 与 model_info 报错，迁移到 Microsoft Agent Framework 要改的 7 个地方（2026）"
pubDatetime: 2026-12-20T14:05:00Z
modDatetime: 2026-12-20T14:05:00Z
description: "microsoft/autogen 已于 2026-11-20 归档。还能不能装、base_url 加 model_info 怎么接第三方中转、两个报错原文，以及 Microsoft Agent Framework 的等价写法和 1.26.1/1.26.2 投毒事件提醒。Poixe AI 示例：https://api.poixe.com/v1，186 个模型，官方价 8 折。"
tags: [autogen, microsoft-agent-framework, openai-compatible, base-url, tutorial, python]
draft: false
ogImage: "../../../assets/images/blog/autogen-archived-agent-framework-base-url-cover.png"
---

![GitHub：microsoft/autogen 于 2026-11-20 被归档](../../../assets/images/blog/autogen-archived-agent-framework-base-url-cover.png)

*github.com/microsoft/autogen，2026-12-20 截图：顶部黄条写着仓库已于 2026 年 11 月 20 日被所有者归档，现在是只读状态。*

AutoGen 的时代结束了。2026 年 11 月 20 日，`microsoft/autogen` 变成只读仓库，README 开头换成红色 Caution：「微软不再提供 bug 修复、安全修复、新功能或支持」。PyPI 上最后一个版本仍是 2025 年 9 月 30 日的 `autogen-agentchat 0.7.5`，最后一次提交停在 2026 年 11 月 12 日，star 数已经涨到 6.2 万——说明还有多少代码在 import 它。

![AutoGen README 的 Caution 归档提示](../../../assets/images/blog/autogen-archived-agent-framework-base-url-2.png)

*归档后的 README，2026-12-20 截图：新用户被指向 Microsoft Agent Framework，老用户被指向迁移指南。*

如果你的 agent 正通过中转站跑（比如 Poixe AI：`https://api.poixe.com/v1`，186 个模型、官方价 8 折、$5 起充），今天什么都不会坏。但有两套客户端类名要分清、一个几乎人人都会踩的报错，以及装后继框架之前必须先知道的一次供应链投毒事件。

## 归档对现有安装意味着什么

- `pip install autogen-agentchat` 依然能装到 0.7.5，归档不会下架已发布的包。
- 不会再有修复、安全补丁，issue 和 PR 全部冻结，出了 bug 只能自己维护。
- README 原话：「AutoGen was developed for research and experimentation and as it transitions to archived, we continue to advise against production use.」
- 锁文件里写死版本号；`>=0.7` 这种浮动写法现在只会增加风险。

## AutoGen 自定义端点：base_url 加 model_info

`autogen-ext[openai]` 提供 `OpenAIChatCompletionClient`。接非 OpenAI 模型，它要两样东西：`base_url` 和 `model_info`。

```python
from autogen_agentchat.agents import AssistantAgent
from autogen_ext.models.openai import OpenAIChatCompletionClient
from autogen_core.models import ModelFamily

client = OpenAIChatCompletionClient(
    model="deepseek-v4-flash",
    base_url="https://api.poixe.com/v1",   # 到 /v1 为止
    api_key="sk-...",                      # 不传则读 OPENAI_API_KEY
    model_info={
        "vision": False,
        "function_calling": True,
        "json_output": True,
        "family": ModelFamily.UNKNOWN,     # 等价于字符串 "unknown"
        "structured_output": True,
    },
)

agent = AssistantAgent(name="assistant", model_client=client)
print(await agent.run(task="Reply with: ok"))
```

构造函数在发请求之前就做完校验：v0.4.7 起 `vision`、`function_calling`、`json_output`、`family` 是必填，缺一个就抛 `ValueError: Missing required field 'family' in ModelInfo. Starting in v0.4.7, the required fields are enforced.`；`structured_output` 现在只警告「This field will be required in a future version of AutoGen」，建议一并写上。`model_capabilities` 已废弃，且与 `model_info` 互斥。

三个常见报错：

| 现象 | 原因 | 处理 |
|---|---|---|
| `ValueError: model_info is required when model name is not a valid OpenAI model` | `deepseek-v4-flash` 这类 id 不在 AutoGen 内置 OpenAI 模型表里 | 传 `model_info` |
| `ValueError: Missing required field 'family' in ModelInfo...` | `model_info` 缺字段 | 补齐上面 5 个键 |
| 400，抱怨 messages 里的 `name` 字段 | 服务商不接受消息里的 `name` | `include_name_in_message=False` |

AutoGen 源码的 docstring 自己写得很直白：「Using this client for non-OpenAI models is not tested or guaranteed.」

## Microsoft Agent Framework：两个客户端，别选错

Microsoft Agent Framework（MAF）是官方后继者，2026 年 4 月 3 日发布 1.0；当前 Python 版 `agent-framework 1.29.0`、`agent-framework-openai 1.19.1`，均为 2026-12-18 发布，要求 Python 3.11+。它沿用 `OpenAIChatCompletionClient` 这个名字，但把职责拆开了：

| AutoGen | Agent Framework |
|---|---|
| `OpenAIChatCompletionClient`（Chat Completions） | `OpenAIChatCompletionClient` |
| —（没有 Responses 客户端） | `OpenAIChatClient`（Responses API） |
| `AnthropicChatCompletionClient` | 计划中 / 用独立 provider 包 |
| 自定义模型必须给 `model_info` | 不需要 |

```python
from agent_framework import Agent
from agent_framework.openai import OpenAIChatCompletionClient

client = OpenAIChatCompletionClient(
    model="deepseek-v4-flash",
    base_url="https://api.poixe.com/v1",
    api_key="sk-...",
)

agent = Agent(name="assistant", client=client, instructions="回答简短一点。")
print(await agent.run("Reply with: ok"))
```

在转接站上，选哪个客户端很关键。Poixe 文档写明平台不做协议转换，Responses「只在你想调用的模型厂商本身支持 Responses 时才可用」；Chat Completions 是官方推荐的默认协议、覆盖全目录。所以 claude、gemini、deepseek 这些 id 用 `OpenAIChatCompletionClient`，只有 `gpt-6.3-astra` 这类确认有 `/v1/responses` 通路的模型才用 `OpenAIChatClient`。

默认值很隐蔽：`OpenAIChatCompletionClient` 依次读 `OPENAI_CHAT_COMPLETION_MODEL`、`OPENAI_MODEL`，`OpenAIChatClient` 依次读 `OPENAI_CHAT_MODEL`、`OPENAI_MODEL`，两者都会读 `OPENAI_BASE_URL` 和 `OPENAI_API_KEY`。都拿不到模型就抛 `SettingNotFoundError: Model must be specified via the 'model' parameter or the OPENAI_... environment variable.`。只有在显式传 `endpoint`/`credential`，或完全没有可用的 OpenAI API key 时，才会走 Azure 路由。

## 安装前先看：1.26.1 / 1.26.2 投毒事件

2026 年 11 月 17 日，`agent-framework` 1.26.1 和 1.26.2 被未经授权上传到 PyPI，里面含窃取凭据的代码；微软下架并发布公告（PYSEC-2026-4388）。仓库一度被设为私有，11 月 30 日恢复公开，但 issue 和 PR 至今关闭。只有 Python 元包受影响，1.26.0 及更早版本、.NET 包和 Semantic Kernel 都没事。微软公告让用户 pin `agent-framework==1.26.0`，并列出了 `site-packages` 里的特征文件 `agent_framework_meta.pth`、`af_runtime_diag.pth`。现在最新是 1.29.0，请精确锁定版本而不是写范围；如果你在 11 月中旬不加 pin 装过，去查一下 lockfile 里有没有这两个版本。

## 这条 base URL 背后的 Poixe 价格

按厂商官方价，再乘平台折扣。2026-12-20 的折扣是 8.0 折（× 0.8）：

| 模型 | 官方价 输入/输出（每百万） | Poixe 输入/输出（每百万） |
|---|---|---|
| `gpt-5.6-luna` | $0.20 / $1.20 | $0.16 / $0.96 |
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8.00 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `claude-sonnet-5-5` | $2 / $10 | $1.60 / $8.00 |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 |
| `deepseek-v4-flash` | $0.2985 / $1.194 | $0.24 / $0.96 |

2026-12-20 实测 `GET https://api.poixe.com/v1/models` 返回 186 个 id，官网口径约 106 个免费模型，$5 起充。主接口有 120 秒的 Cloudflare 强制超时，对多步协作的 AutoGen team 很致命：要么把 `timeout` 压在 120 秒以内，要么按文档换副接口 `https://api-eu-central-1-dc8.poixe.com`。

## 迁移清单

1. import 路径从 `autogen_ext.models.openai` 改成 `agent_framework.openai`。
2. 删掉 `model_info`，MAF 不要能力元数据。
3. 按模型选 chat 或 Responses 客户端，不要按框架默认。
4. `AssistantAgent` → `Agent`；`model_client=` → `client=`；`system_message=` → `instructions=`。
5. `Agent` 默认多轮；`AssistantAgent` 默认单轮，除非调过 `max_tool_iterations`。
6. 工具改用 `@tool` 装饰器，不再包 `FunctionTool`。
7. pin `agent-framework==1.29.0`，先用 `GET /v1/models` 核对模型 id，再排查其它问题。

## 参考来源

- [microsoft/autogen](https://github.com/microsoft/autogen)（归档横幅日期 2026-11-20、README Caution、6.2 万 star）与 [`README.md`](https://github.com/microsoft/autogen/blob/main/README.md)
- AutoGen 源码 [`_openai_client.py`](https://github.com/microsoft/autogen/blob/main/python/packages/autogen-ext/src/autogen_ext/models/openai/_openai_client.py)（`model_info` 要求、`base_url` 文档字符串）与 [`_model_client.py`](https://github.com/microsoft/autogen/blob/main/python/packages/autogen-core/src/autogen_core/models/_model_client.py)（`ModelInfo`、`validate_model_info`）
- PyPI [`autogen-agentchat`](https://pypi.org/project/autogen-agentchat/)（0.7.5，2025-09-30）
- [Microsoft Agent Framework 1.0](https://devblogs.microsoft.com/agent-framework/microsoft-agent-framework-version-1-0/)（2026-04-03）与 [AutoGen 迁移指南](https://learn.microsoft.com/en-us/agent-framework/migration-guide/from-autogen/)
- [Microsoft Agent Framework repository update](https://devblogs.microsoft.com/agent-framework/microsoft-agent-framework-repository-update/)（2026-11-25；1.26.1 / 1.26.2 公告与 pin 建议）与 [PYSEC-2026-4388](https://osv.dev/vulnerability/PYSEC-2026-4388)
- MAF 源码 [`_chat_completion_client.py` / `_chat_client.py`](https://github.com/microsoft/agent-framework/tree/main/python/packages/openai/agent_framework_openai) 与 PyPI [`agent-framework-openai`](https://pypi.org/project/agent-framework-openai/)（1.19.1，2026-12-18）
- [Poixe 文档 — Base URL](https://docs.poixe.com/cn/api-reference/introduction/base-url) 与 [文本接口协议兼容性](https://docs.poixe.com/cn/api-reference/introduction/protocols)
- 2026-12-20 Poixe 实测：`GET https://api.poixe.com/v1/models` 返回 186 个 id；价格接口（`backend.poixe.com/api/tool/price_v2`）上述模型折扣 0.8
