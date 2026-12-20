---
title: "Semantic Kernel custom endpoint: point the OpenAI connector at Poixe AI (2026)"
pubDatetime: 2026-12-20T07:12:00Z
modDatetime: 2026-12-20T07:12:00Z
description: "Semantic Kernel 1.x with a third-party OpenAI-compatible API: the C# endpoint overload and SKEXP0010, why Python has no base_url and takes AsyncOpenAI, plus the 404s you hit."
tags: [semantic-kernel, dotnet, python, openai-compatible, base-url]
draft: false
ogImage: "../../../assets/images/blog/semantic-kernel-custom-endpoint-cover.png"
---

![Microsoft Learn Semantic Kernel docs: the Important note for SKEXP0010 and the C# AddOpenAIChatCompletion example with a custom endpoint](../../../assets/images/blog/semantic-kernel-custom-endpoint-cover.png)

*Microsoft Learn's Chat completion page, "Other" provider tab (captured 2026-12-20): custom endpoints on the OpenAI connector are still marked experimental.*

Semantic Kernel is Microsoft's SDK for putting LLMs into C#, Python and Java apps. In 2026 its own README points developers to Microsoft Agent Framework 1.0 as the successor — yet SK 1.x keeps shipping (NuGet `Microsoft.SemanticKernel` 1.83.0, PyPI `semantic-kernel` 1.48.0 on 2026-12-08, 28.9k GitHub stars, MIT). Plenty of production code still runs on it, and pointing it at an OpenAI-compatible relay takes two lines. There are also two traps that cost an hour each.

![microsoft/semantic-kernel GitHub repository page, showing 28.9k stars, MIT license and latest python-1.48.0 release](../../../assets/images/blog/semantic-kernel-custom-endpoint-2.png)

*The microsoft/semantic-kernel repo on 2026-12-20: MIT license, 28.9k stars, latest Python release 1.48.0.*

Checked on 2026-12-20 against Microsoft Learn (Chat completion, OpenAI Connector Migration Guide), the current connector source on GitHub, and NuGet/PyPI. Poixe AI facts used below: 186 model IDs on `/v1/models`, official list price × 0.8, $5 minimum top-up, OpenAI-compatible base URL `https://api.poixe.com/v1`.

## C#: the endpoint overload is still experimental

Install the OpenAI connector (or the `Microsoft.SemanticKernel` meta package):

```bash
dotnet add package Microsoft.SemanticKernel.Connectors.OpenAI
```

Then pass your endpoint as a `Uri`:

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

Microsoft's docs spell out the warning: "Using custom endpoints with the OpenAI connector is currently experimental. To use it, you will need to add `#pragma warning disable SKEXP0010`." Without the pragma, the experimental diagnostic fails your build.

The URL rule changed in SK 1.18, when the connector moved to the OpenAI .NET SDK v2. The migration guide says the custom-endpoint constructor "will not attempt to auto-correct the endpoint and use it as is":

| You write | Result |
|---|---|
| `https://api.poixe.com/v1/chat/completions` | Wrong — the SDK already appends the route |
| `https://api.poixe.com/` | Wrong — SK 1.18+ will not add `/v1` for you |
| `https://api.poixe.com/v1` | Correct |
| `https://api.poixe.com` (Anthropic connector) | Correct — the Anthropic path builds `/v1/messages` itself |

## Python: there is no `base_url` parameter

In `semantic-kernel` 1.48.0 (Python 3.11+), `OpenAIChatCompletion.__init__` accepts `ai_model_id`, `service_id`, `api_key`, `org_id`, `default_headers`, `async_client`, `env_file_path`, `env_file_encoding` and `instruction_role`. No `base_url`, no `endpoint`. The supported route is to build the `openai` client yourself and inject it:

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

Retrieve it later by id or by type — `kernel.get_service(service_id="poixe")` or `kernel.get_service(type=ChatCompletionClientBase)` — and call it like any other SK service:

```python
from semantic_kernel.contents import ChatHistory

chat = kernel.get_service(service_id="poixe")
history = ChatHistory()
history.add_user_message("Say hi in five words.")
reply = await chat.get_chat_message_content(chat_history=history)
print(reply)
```

If you leave `async_client` empty, the connector falls back to the `OPENAI_` environment prefix (`OPENAI_API_KEY`, `OPENAI_CHAT_MODEL_ID`, `OPENAI_ORG_ID`), which is handy for OpenAI but confusing when the key actually belongs to a relay. Passing the client explicitly avoids that ambiguity.

## Model IDs and the 120-second timeout

SK sends `ai_model_id` to the endpoint verbatim. Poixe uses flat, hyphenated IDs — `claude-haiku-5-5`, `claude-sonnet-5-5`, `gpt-6.2-sol`, `gemini-3.8-flash`, `deepseek-v4-flash` — not OpenRouter-style `anthropic/...` names. Copy them from `GET https://api.poixe.com/v1/models`; today that list has 186 entries and no `:free` suffix.

The primary host sits behind Cloudflare with a 120-second hard timeout. Long agent turns that exceed it come back as an HTML error page, not JSON. If you hit that, switch the base URL to a secondary host (`https://api-eu-central-1-dc8.poixe.com/v1`, or `-dc15`) and keep the same key.

Function calling works through normal SK plugins: decorate methods with `@kernel_function` (Python) or `[KernelFunction]` (C#), add the plugin, and SK invokes the calls automatically. For reasoning models, the docs recommend `instruction_role="developer"` so system instructions go out with the developer role.

## Errors you will actually hit

| Symptom | Usual cause | Fix |
|---|---|---|
| Build error mentioning SKEXP0010 | Custom endpoint is experimental | Add `#pragma warning disable SKEXP0010` |
| 404 Not Found | Endpoint missing `/v1`, or ends in `/chat/completions` | Pass exactly `https://api.poixe.com/v1` |
| 400 model not found | Namespaced or misspelled model ID | Use the flat ID from `/v1/models` |
| 401 | Key not loaded, or `Bearer ` pasted into `api_key` | Read from an env var; no prefix |
| HTML page instead of JSON after ~2 min | 120s Cloudflare timeout on the primary host | Use the `-dc8` secondary host |

## What the models cost

Poixe bills official list price × 0.8 (USD per 1M tokens, snapshot 2026-12-20):

| Model | List in / out | Poixe in / out |
|---|---|---|
| `claude-haiku-5-5` | 0.10 / 0.50 | 0.08 / 0.40 |
| `deepseek-v4-flash` | 0.2985 / 1.194 | 0.24 / 0.96 |
| `gemini-3.8-flash` | 0.75 / 3.75 | 0.60 / 3.00 |
| `claude-sonnet-5-5` | 2.00 / 10.00 | 1.60 / 8.00 |
| `claude-opus-5-5` | 4.00 / 20.00 | 3.20 / 16.00 |
| `gpt-6.3-astra` | 8.00 / 40.00 | 6.40 / 32.00 |

## Sources

- Microsoft Learn: [Chat completion](https://learn.microsoft.com/en-us/semantic-kernel/concepts/ai-services/chat-completion/?tabs=csharp) and [OpenAI Connector Migration Guide](https://learn.microsoft.com/en-us/semantic-kernel/support/migration/v2-openai-migration-guide)
- GitHub: [microsoft/semantic-kernel](https://github.com/microsoft/semantic-kernel) — `open_ai_chat_completion.py` and `open_ai_settings.py` on `main` (queried 2026-12-20)
- PyPI: [semantic-kernel](https://pypi.org/project/semantic-kernel/) (1.48.0, 2026-12-08); NuGet: Microsoft.SemanticKernel (1.83.0)
- Poixe AI: [docs](https://docs.poixe.com/), [pricing](https://poixe.com/pricing), `GET https://api.poixe.com/v1/models` (186 IDs, 2026-12-20)
