---
title: "Semantic Kernel 接入第三方 API：自定义 endpoint、SKEXP0010 与 Python async_client 配置（2026）"
pubDatetime: 2026-12-20T07:12:00Z
modDatetime: 2026-12-20T07:12:00Z
description: "Semantic Kernel 1.x 接 OpenAI 兼容中转：C# 的 endpoint 重载与 SKEXP0010、Python 没有 base_url 要用 AsyncOpenAI，以及 404/401/120 秒超时的排查表。"
tags: [semantic-kernel, dotnet, python, openai-compatible, base-url]
draft: false
ogImage: "../../../assets/images/blog/semantic-kernel-custom-endpoint-cover.png"
---

![微软 Semantic Kernel 文档：SKEXP0010 的 Important 提示与 C# AddOpenAIChatCompletion 自定义 endpoint 示例](../../../assets/images/blog/semantic-kernel-custom-endpoint-cover.png)

*微软 Learn 的 Chat completion 文档“Other”服务商标签（2026-12-20 截图）：OpenAI 连接器的自定义 endpoint 至今仍标着 experimental。*

Semantic Kernel 是微软的 C# / Python / Java 大模型 SDK。2026 年它的官方 README 已经把开发者引向继任者 Microsoft Agent Framework 1.0，但 SK 1.x 仍在更新（NuGet `Microsoft.SemanticKernel` 1.83.0、PyPI `semantic-kernel` 1.48.0 于 2026-12-08 发布、GitHub 28.9k star、MIT 许可），线上还有大量项目跑在它上面。把 SK 接到 OpenAI 兼容中转只有两行代码，但有两个各能坑掉一小时的细节。

![microsoft/semantic-kernel GitHub 仓库页：28.9k star、MIT 许可、最新 python-1.48.0 发布](../../../assets/images/blog/semantic-kernel-custom-endpoint-2.png)

*microsoft/semantic-kernel 仓库（2026-12-20 截图）：MIT、28.9k star、Python 最新版 1.48.0。*

以下内容于 2026-12-20 核对：微软 Learn 的 Chat completion 与 OpenAI Connector Migration Guide、GitHub 主分支连接器源码、NuGet/PyPI。文中 Poixe AI 的数据：`/v1/models` 186 个模型、官方价 8 折、$5 起充、OpenAI 兼容地址 `https://api.poixe.com/v1`。

## C#：endpoint 重载还是 experimental

先装 OpenAI 连接器（或 `Microsoft.SemanticKernel` 元包）：

```bash
dotnet add package Microsoft.SemanticKernel.Connectors.OpenAI
```

然后用 `Uri` 传入自定义端点：

```csharp
using Microsoft.SemanticKernel;

#pragma warning disable SKEXP0010
IKernelBuilder builder = Kernel.CreateBuilder();
builder.AddOpenAIChatCompletion(
    modelId: "claude-haiku-5-5",
    apiKey: Environment.GetEnvironmentVariable("POIXE_API_KEY")!,
    endpoint: new Uri("https://api.poixe.com/v1"),
    serviceId: "poixe"
);
Kernel kernel = builder.Build();
#pragma warning restore SKEXP0010
```

微软文档原话是：“Using custom endpoints with the OpenAI connector is currently experimental. To use it, you will need to add `#pragma warning disable SKEXP0010`。”不加 pragma，实验特性诊断会直接把构建拦下来。

URL 的规则在 SK 1.18 换用 OpenAI .NET SDK v2 时变了。迁移文档写明：自定义 endpoint 构造函数“will not attempt to auto-correct the endpoint and use it as is”。

| 你写的地址 | 结果 |
|---|---|
| `https://api.poixe.com/v1/chat/completions` | 错，SDK 自己会拼路由 |
| `https://api.poixe.com/` | 错，SK 1.18+ 不会帮你补 `/v1` |
| `https://api.poixe.com/v1` | 正确（OpenAI 连接器） |
| `https://api.poixe.com` | 正确（Anthropic 连接器），路径由 SDK 拼 `/v1/messages` |

## Python：根本没有 `base_url` 参数

`semantic-kernel` 1.48.0（需要 Python 3.11+）里，`OpenAIChatCompletion.__init__` 只接受 `ai_model_id`、`service_id`、`api_key`、`org_id`、`default_headers`、`async_client`、`env_file_path`、`env_file_encoding` 和 `instruction_role`。没有 `base_url`，也没有 `endpoint`。官方做法是自己建好 `openai` 客户端再注入：

```python
import os
from openai import AsyncOpenAI
from semantic_kernel import Kernel
from semantic_kernel.connectors.ai.open_ai import OpenAIChatCompletion

client = AsyncOpenAI(
    base_url="https://api.poixe.com/v1",
    api_key=os.environ["POIXE_API_KEY"],
)

kernel = Kernel()
kernel.add_service(
    OpenAIChatCompletion(
        ai_model_id="claude-haiku-5-5",
        service_id="poixe",
        async_client=client,
    )
)
```

取回服务可以用 id 或类型：`kernel.get_service(service_id="poixe")` 或 `kernel.get_service(type=ChatCompletionClientBase)`，之后按普通 SK 服务调用：

```python
from semantic_kernel.contents import ChatHistory

chat = kernel.get_service(service_id="poixe")
history = ChatHistory()
history.add_user_message("用五个字打个招呼")
reply = await chat.get_chat_message_content(chat_history=history)
print(reply)
```

如果不传 `async_client`，连接器会读 `OPENAI_` 前缀的环境变量（`OPENAI_API_KEY`、`OPENAI_CHAT_MODEL_ID`、`OPENAI_ORG_ID`）或 `.env`。对 OpenAI 很方便，但 Key 实际属于中转站时很容易搞混，显式传客户端更省事。

## 模型 ID 与 120 秒超时

SK 会把 `ai_model_id` 原样发给端点。Poixe 的模型 ID 是扁平连字符写法——`claude-haiku-5-5`、`claude-sonnet-5-5`、`gpt-6.2-sol`、`gemini-3.8-flash`、`deepseek-v4-flash`——不是 OpenRouter 那种 `anthropic/...` 命名空间。直接从 `GET https://api.poixe.com/v1/models` 复制；2026-12-20 实测 186 条，没有带 `:free` 后缀的条目。

主端点走 Cloudflare，硬超时 120 秒。Agent 回合太长超时会返回 HTML 错误页而不是 JSON；遇到就换副端点（`https://api-eu-central-1-dc8.poixe.com/v1` 或 `-dc15`），Key 不变。

函数调用按 SK 正常写法即可：Python 用 `@kernel_function`、C# 用 `[KernelFunction]` 标方法，加载插件后 SK 会自动执行工具调用。用推理模型时文档建议设 `instruction_role="developer"`，让系统指令以 developer 角色发出。

## 实际会遇到的报错

| 现象 | 常见原因 | 解决 |
|---|---|---|
| 编译报 SKEXP0010 | 自定义端点是实验特性 | 加 `#pragma warning disable SKEXP0010` |
| 404 Not Found | endpoint 漏了 `/v1`，或末尾拼了 `/chat/completions` | 原样写 `https://api.poixe.com/v1` |
| 400 model not found | 模型名带命名空间或拼错 | 用 `/v1/models` 里的扁平 ID |
| 401 | Key 没加载，或把 `Bearer ` 一起粘进去了 | 从环境变量读，不带前缀 |
| 约 2 分钟后返回 HTML | 主端点 120 秒 Cloudflare 超时 | 改用 `-dc8` 副端点 |

## 价格表

Poixe 按官方价 × 0.8 计费（USD / 百万 Token，2026-12-20 快照）：

| 模型 | 官方 in / out | Poixe in / out |
|---|---|---|
| `claude-haiku-5-5` | 0.10 / 0.50 | 0.08 / 0.40 |
| `deepseek-v4-flash` | 0.2985 / 1.194 | 0.24 / 0.96 |
| `gemini-3.8-flash` | 0.75 / 3.75 | 0.60 / 3.00 |
| `claude-sonnet-5-5` | 2.00 / 10.00 | 1.60 / 8.00 |
| `claude-opus-5-5` | 4.00 / 20.00 | 3.20 / 16.00 |
| `gpt-6.3-astra` | 8.00 / 40.00 | 6.40 / 32.00 |

## 参考来源

- 微软 Learn：[Chat completion](https://learn.microsoft.com/en-us/semantic-kernel/concepts/ai-services/chat-completion/?tabs=csharp)、[OpenAI Connector Migration Guide](https://learn.microsoft.com/en-us/semantic-kernel/support/migration/v2-openai-migration-guide)
- GitHub：[microsoft/semantic-kernel](https://github.com/microsoft/semantic-kernel) 主分支 `open_ai_chat_completion.py`、`open_ai_settings.py`（2026-12-20 查询）
- PyPI：[semantic-kernel](https://pypi.org/project/semantic-kernel/)（1.48.0，2026-12-08）；NuGet：Microsoft.SemanticKernel（1.83.0）
- Poixe AI：[文档](https://docs.poixe.com/)、[价格页](https://poixe.com/pricing)、`GET https://api.poixe.com/v1/models`（2026-12-20，186 个模型）
