---
title: "Langflow 接入第三方 API：OpenAI Compatible 提供商的 Base URL、/v1 后缀规则与两个 host 白名单（2026）"
pubDatetime: 2026-12-21T09:22:00Z
modDatetime: 2026-12-21T09:22:00Z
description: "Langflow 1.14 怎么接任意 OpenAI 兼容中转：设置 → Model Providers → OpenAI Compatible，OPENAI_COMPATIBLE_BASE_URL 怎么写、manifest 的 /v1 后缀规则、为什么 localhost 默认被拦、LANGFLOW_SSRF_ALLOWED_HOSTS 与 LANGFLOW_PROVIDER_CREDENTIAL_ALLOWED_HOSTS 各管什么，以及保存时会遇到的每一条报错。Poixe AI 示例：https://api.poixe.com/v1，186 个模型，官方价 8 折。"
tags: [langflow, openai-compatible, base-url, self-hosted, tutorial]
draft: false
ogImage: "../../../assets/images/blog/langflow-openai-compatible-base-url-cover.png"
---

![langflow-ai/langflow 在 GitHub 上的社交预览图：157k star，简介为 building and deploying AI-powered agents and workflows](../../../assets/images/blog/langflow-openai-compatible-base-url-cover.png)

*GitHub 给 `langflow-ai/langflow` 生成的预览图，2026-12-21 下载：157k star、11k fork，MIT 协议。*

Langflow 最新版本是 **v1.14.1**（2026 年 12 月 15 日发布，157,407 star，MIT）。从 1.11 版本线开始，它自带一个独立的 **OpenAI Compatible** 模型提供商：填一个 Base URL，它会去探 `/v1/models`，把返回的模型 id 直接放进 Language Model 和 Embedding Model 的选择器里。对想把流程接到中转平台（比如 Poixe AI：`https://api.poixe.com/v1`，2026-12-20 核对 `/v1/models` 共 186 个 id、官方价 8 折、$5 起充）的人来说，这是最短的路径。

## 给 Langflow 换端点的两条路

| 入口 | 在哪 | 作用范围 | 什么时候用 |
|---|---|---|---|
| **OpenAI Compatible** 提供商 | 设置 → Model Providers → OpenAI Compatible，或环境变量 `OPENAI_COMPATIBLE_BASE_URL` | 整个 Langflow 实例一个端点，模型列表来自 `/v1/models` | 想让这个网关在所有组件里都像一个内置厂商 |
| **OpenAI** 包里的组件 | 组件的「OpenAI API Base」高级字段 | 单个组件实例 | 需要第二个端点，或按流程单独配 |

OpenAI Compatible 这个 bundle「不含任何组件」：按它的 `extension.json`，它只在 `providers[]` 里注册一个条目，由 Langflow 的 provider registry 合并进统一的模型系统。

## 配置 OpenAI Compatible 提供商

1. 点右上角头像 → **Settings** → **Model Providers** → **OpenAI Compatible**。
2. 填两个字段，或者在启动 Langflow 之前设环境变量：

![Langflow 文档 1.14.x：OpenAI Compatible 提供商的配置表，列出 Base URL（OPENAI_COMPATIBLE_BASE_URL）与 API Key（OPENAI_COMPATIBLE_API_KEY）](../../../assets/images/blog/langflow-openai-compatible-base-url-2.png)

*OpenAI Compatible 提供商的官方配置表，2026-12-21 截自 docs.langflow.org（版本 1.14.x）。*

| 字段 | 环境变量 | 必填 | 说明 |
|---|---|---|---|
| Base URL | `OPENAI_COMPATIBLE_BASE_URL` | 是 | 例如 `https://openrouter.ai/api/v1`、`http://localhost:8000/v1` |
| API Key | `OPENAI_COMPATIBLE_API_KEY` | 否 | 以 `Authorization: Bearer` 发送；本地无鉴权的服务可留空 |

3. 点 **Save**。Langflow 会请求端点的 `/v1/models`，把结果列到 **Language Models** 和 **Embedding Models** 下面。
4. 启用要用的模型，然后在 Language Model、Embedding Model 或 Agent 组件里选 **OpenAI Compatible** 加发现的模型 id。

```bash
export OPENAI_COMPATIBLE_BASE_URL=https://api.poixe.com/v1
export OPENAI_COMPATIBLE_API_KEY=sk-...
```

底层用的是 `langchain_openai.ChatOpenAI`（对话）和 `OpenAIEmbeddings`（向量）。`discovery.py` 里有个细节：`/v1/models` 本身分不出哪些是对话模型、哪些是向量模型，所以**每个 id 会同时出现在两个选择器里**。接中转无所谓，但目录混合时会看到对话模型出现在 Embedding Models 下。

另外这个提供商**一次只存一个端点**。要同时用第二个自定义端点，得用内置 OpenAI 组件的 Base URL 覆盖，或者 vLLM 提供商（`lfx-vllm`）。

## Base URL 到底怎么写（/v1 后缀规则）

manifest 里声明了 `base_url_suffix: "/v1"`，所以 Langflow 在你没写 `/v1` 时自动补上，已经写了就保留。探测 URL 的函数同样宽容：

```python
base_url = base_url.rstrip("/")
return f"{base_url}/models" if base_url.endswith("/v1") else f"{base_url}/v1/models"
```

所以 `https://api.poixe.com` 和 `https://api.poixe.com/v1` 都会去探 `https://api.poixe.com/v1/models`。不过还是建议带上 `/v1`，因为 **OpenAI 包里的组件不做归一化**：它把 `openai_api_base` 原样交给 `ChatOpenAI`，少了 `/v1` 请求就会打到 `/chat/completions` 而不是 `/v1/chat/completions`。

## 两个会拦住自定义端点的白名单

**1. SSRF 保护。** Langflow 的连接器策略默认拦截回环和私有地址。想保存 `http://localhost:8000/v1`，要先放行：

```bash
export LANGFLOW_SSRF_ALLOWED_HOSTS=localhost     # 或 127.0.0.1、10.0.0.0/8
```

同一条策略还要求带凭据的端点必须走 https：`Provider endpoint '...' must use https ... Use an https endpoint, or have an operator allowlist the host via LANGFLOW_SSRF_ALLOWED_HOSTS`。

**2. 环境变量来源密钥的外发限制。** 如果组件要发的 key 解析出来就是服务器环境里的值（OpenAI 组件的密钥字段默认就是 `OPENAI_API_KEY` 变量），Langflow 不允许把它发到厂商默认端点以外的主机——除非该主机在 `LANGFLOW_PROVIDER_CREDENTIAL_ALLOWED_HOSTS` 里：

```
Refusing to send a server-provisioned API credential to the non-default endpoint 'api.poixe.com'.
... which may only be sent to the provider's default endpoint or to a host the operator has allowlisted
via LANGFLOW_PROVIDER_CREDENTIAL_ALLOWED_HOSTS. Set an explicit API key to use a custom endpoint.
```

实际有两种干净的解法：把你自己的网关 key 直接粘进字段（或存成 Global Variable），它不属于环境变量来源，只要过了 SSRF 策略就能发到任意公网主机；或者把主机加进白名单，条目默认必须 https，只有你明确写成 `http://host:port` 才允许明文。`OPENAI_COMPATIBLE_API_KEY` 和 `OPENAI_API_KEY` 是两个不同变量，所以 OpenAI 组件那个来自环境的 key 不会串到自定义提供商里。

## 你实际会看到的报错

| 报错 | 原因 |
|---|---|
| `Authentication failed for the OpenAI-compatible endpoint. Check OPENAI_COMPATIBLE_API_KEY.` | `/v1/models` 探测返回 401 或 403 |
| `Could not connect to the OpenAI-compatible endpoint at ...` | DNS 错、连接被拒、主机写错 |
| `Connection to the OpenAI-compatible endpoint at ... timed out.` | 探测超时只有 **5 秒**，网关慢就会保存失败 |
| `... returned HTTP 404 for https://.../v1/models. Check that the base URL points to an OpenAI-compatible API.` | 路径不是 OpenAI API，或者 `/v1` 重复了 |
| `Invalid OpenAI-compatible base URL` | Base URL 为空 |
| `Provider endpoint '...' must use https` | 明文 HTTP 且没进 SSRF 白名单 |
| `Refusing to send a server-provisioned API credential ...` | 环境变量来源的 key 发往未放行的主机 |

还有一点：探测失败是「静默」的——`fetch_live_openai_compatible_models` 遇到任何传输错误都返回空列表，端点不通时只是发现不到模型，直到你点保存才会看到校验报错。

## Poixe AI 的数字（2026-12-20 核对）

Base URL `https://api.poixe.com/v1`；186 个模型 id；约 106 个免费；$5 起充；2000 档官方价 8 折。Poixe 的 Chat Completions、Responses、Anthropic Messages 三种协议各自转发、不互相转换，Langflow 用 Chat Completions，挑支持该协议的模型即可。

| 模型 | 官方价（输入 / 输出 每百万） | Poixe 8 折 |
|---|---|---|
| deepseek-v4-flash | $0.2985 / $1.194 | $0.24 / $0.96 |
| gpt-6.3-astra | $8 / $40 | $6.40 / $32 |
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8 |
| gemini-helium | $1.5 / $7.5 | $1.20 / $6 |

## 参考来源

- Langflow 仓库，v1.14.1（2026-12-15）：https://github.com/langflow-ai/langflow —— `src/bundles/openai-compatible/src/lfx_openai_compatible/extension.json`、`discovery.py`；`src/lfx/src/lfx/base/models/provider_ssrf.py`；`src/bundles/openai/src/lfx_openai/components/openai/openai_chat_model.py`
- OpenAI Compatible 文档：https://docs.langflow.org/bundles-openai-compatible
- OpenAI bundle 文档：https://docs.langflow.org/bundles-openai
- lfx-openai-compatible 0.2.1（PyPI）：https://pypi.org/project/lfx-openai-compatible/
- Poixe AI 价格与文档：https://poixe.com/pricing 、https://docs.poixe.com
