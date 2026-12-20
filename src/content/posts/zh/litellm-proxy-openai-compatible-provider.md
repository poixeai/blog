---
title: "LiteLLM 配置 config.yaml 接入 Poixe AI：openai/ 前缀、api_base 与虚拟 Key 全流程（2026）"
pubDatetime: 2026-12-20T04:05:00Z
modDatetime: 2026-12-20T04:05:00Z
description: "在 LiteLLM Proxy 的 config.yaml 里加 Poixe AI：model 写 openai/ 前缀、api_base 带 /v1、os.environ 读 Key，附虚拟 Key、/v1/messages 走 /responses 的坑、Anthropic 原生路由和 4 个常见报错。"
tags: [litellm, openai-compatible, base-url, api-gateway, config, tutorial]
draft: false
ogImage: "../../../assets/images/blog/litellm-proxy-openai-compatible-provider-cover.png"
---

![LiteLLM 文档：OpenAI-Compatible Endpoints 页面，openai/ 前缀规则和 litellm.completion 示例](../../../assets/images/blog/litellm-proxy-openai-compatible-provider-cover.png)

*LiteLLM 文档 OpenAI-Compatible Endpoints（2026-12-20 截图）：provider 选 `openai`，模型名加 `openai/` 前缀，`api_base` 指向你的端点。*

LiteLLM 的 proxy 是很多团队自己架的开源 LLM 网关：一个 4000 端口的 OpenAI 兼容入口，前面挂虚拟 Key、失败回退和用量统计，后面接一百多家厂商。想把 Poixe AI 接到这个网关后面，只是五行 `config.yaml` 的事——再加两条 URL 规矩，写错就是 404。

事实核对（2026-12-20）：LiteLLM 最新版本 1.114.2，从 1.84.0 起要求 Python 3.10+；Poixe 有 186 个模型 ID，官方价 8 折，$5 起充。

## 安装

```bash
uv tool install 'litellm[proxy]'
litellm --version
```

`uv tool install` 会自动配一个 Python 3.10+ 环境；在老 Python 上用裸 `pip install 'litellm[proxy]'` 会悄悄退回 1.84 之前的版本。喜欢容器的话官方有镜像 `docker.litellm.ai/berriai/litellm` 和 Docker 快速上手文档。

## config.yaml

```yaml
model_list:
  - model_name: poixe-sonnet
    litellm_params:
      model: openai/claude-sonnet-5-5
      api_base: https://api.poixe.com/v1
      api_key: os.environ/POIXE_API_KEY
  - model_name: poixe-haiku
    litellm_params:
      model: openai/claude-haiku-5-5
      api_base: https://api.poixe.com/v1
      api_key: os.environ/POIXE_API_KEY
  - model_name: poixe-gpt
    litellm_params:
      model: openai/gpt-6.1-terra
      api_base: https://api.poixe.com/v1
      api_key: os.environ/POIXE_API_KEY

litellm_settings:
  drop_params: true
  use_chat_completions_url_for_anthropic_messages: true

general_settings:
  master_key: os.environ/LITELLM_MASTER_KEY
```

这份文件里有五个字段不是装饰：

- **`openai/` 是 provider 选择器。** 它告诉 LiteLLM 用 OpenAI 的 Python 客户端去打你的 URL，即 `api_base` + `/chat/completions`。不加前缀，LiteLLM 会把 `claude-sonnet-5-5` 当成它没听说过的模型名。
- **`api_base` 必须带 `/v1`。** Poixe 的 OpenAI 兼容根路径是 `https://api.poixe.com/v1`。LiteLLM 文档专门写了这一条：报 `Not Found Error` 先检查 `/v1` 后缀。别自己再拼 `/chat/completions`，客户端会加。
- **`os.environ/POIXE_API_KEY`** 启动时从环境变量读 Key，YAML 里不用留明文；任何 `os.environ/变量名` 都这么写。
- **`model_name` 是你起的别名。** 客户端请求 `poixe-sonnet`，真正的 Poixe 模型 ID 藏在 `litellm_params.model` 里。同一 `model_name` 写多条部署就是负载均衡。
- **`master_key`** 打开代理鉴权：客户端必须带 `Authorization: Bearer <LITELLM_MASTER_KEY>`，这把 Key 和你的 Poixe Key 是两回事。

`drop_params: true` 会把上游不认的参数丢掉而不是让请求失败，中转平台不接收某些 OpenAI 参数时很好用。`use_chat_completions_url_for_anthropic_messages` 下面单独讲。

![LiteLLM 文档：YAML configuration 页面，列出 model_list、router_settings、litellm_settings 和 general_settings](../../../assets/images/blog/litellm-proxy-openai-compatible-provider-2.png)

*LiteLLM 文档 YAML configuration（2026-12-20 截图）：config.yaml 的顶层字段，每个模型的配置都写在 `model_list` 里。*

## 启动并发一个请求

```bash
litellm --config config.yaml
# INFO: Proxy running on http://0.0.0.0:4000
```

```python
import openai

client = openai.OpenAI(
    api_key="sk-<your-litellm-master-key>",
    base_url="http://localhost:4000",
)

response = client.chat.completions.create(
    model="poixe-sonnet",
    messages=[{"role": "user", "content": "用五个字打个招呼。"}],
)
print(response.choices[0].message.content)
```

现在所有说 OpenAI 协议的 SDK、网关、应用都可以连 LiteLLM，LiteLLM 去连 Poixe。改模型别名就能换厂商，客户端代码不用动。

## 坑：/v1/messages 会被转到 /responses

如果你让 Claude Code 指向 LiteLLM 网关（`ANTHROPIC_BASE_URL=http://localhost:4000`，`ANTHROPIC_AUTH_TOKEN=sk-<虚拟Key>`），它发的是 Anthropic 的 `/v1/messages` 请求。对于用 `openai/` 前缀定义的模型，LiteLLM（2026-12-19 文档）会把 `/v1/messages` 走 **OpenAI Responses API**，也就是去请求 `api_base` 上的 `/responses`。

Poixe 用 `openai/` 条目能覆盖最多模型，但 Responses 只在厂商自己支持时才提供。模型不支持时，这条请求会拿上游的 404 或 400，而同一个模型的普通 `/chat/completions` 调用却正常。

解法就是配置里那一行：

```yaml
litellm_settings:
  use_chat_completions_url_for_anthropic_messages: true
```

或者设环境变量 `LITELLM_USE_CHAT_COMPLETIONS_URL_FOR_ANTHROPIC_MESSAGES=true`。这是代理级开关：打开后所有 `openai/` 模型的 `/v1/messages` 请求都改走 `/chat/completions`。

## Anthropic 原生路由

想要真正的 Messages 协议、不做转换，就用 `anthropic/` 前缀定义部署：

```yaml
  - model_name: poixe-claude-native
    litellm_params:
      model: anthropic/claude-sonnet-5-5
      api_base: https://api.poixe.com
      api_key: os.environ/POIXE_API_KEY
```

LiteLLM 的 Anthropic provider 会给自定义 base URL 自动补后缀（`https://your-host` → `https://your-host/v1/messages`）。注意和 `openai/` 条目的区别：**这里不带 `/v1`**，因为 Anthropic 客户端自己会拼 `/v1/messages`。Claude Code 用 `ANTHROPIC_BASE_URL=https://api.poixe.com` 也是同样的规矩。

## 费用

LiteLLM 按内置价目表统计用量。`openai/` 后面的自定义 ID 可能对不上内置价格，这时可以在部署的 `model_info` 下手填 `input_cost_per_token` 和 `output_cost_per_token`（单位：美元 / token）。你要近似的真实计费价（官方价 × 0.8，2026-12-20 快照，每百万 token）：

| 模型 ID | 输入 | 输出 | 10 万输入 + 1 万输出 |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| deepseek-v4-flash | $0.24 | $0.96 | $0.034 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| gemini-helium | $1.20 | $6.00 | $0.180 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

186 个模型里约 106 个免费，冒烟测试和评测先用免费 ID，定稿再切付费别名。

## 四个报错

- **每次调用都 `Not Found Error`** — `api_base` 少了 `/v1`，或者模型名没加 `openai/` 前缀，LiteLLM 根本没往 OpenAI 兼容地址发。
- **代理返回 401** — 客户端发的是 Poixe Key 而不是 LiteLLM 的 master key，或者设了 `master_key` 但没带请求头。
- **只有 Claude Code 等 Anthropic 客户端调用时报 400 / 404** — 撞上了上面 `/v1/messages` → `/responses` 的行为，打开 `use_chat_completions_url_for_anthropic_messages`。
- **上游 404 model not found** — `openai/` 后面的 ID 拼错，或者用了 OpenRouter 那种带命名空间的写法。Poixe 是扁平连字符 ID（`claude-sonnet-5-5`，不是 `claude-sonnet-5.5`），精确清单看 `GET https://api.poixe.com/v1/models`。

## 参考来源

- [LiteLLM 文档 — OpenAI-Compatible Endpoints](https://docs.litellm.ai/docs/providers/openai_compatible)：`openai/` 前缀、带 `/v1` 的 `api_base`、`/v1/messages` 路由与 `use_chat_completions_url_for_anthropic_messages`（2026-12-20 查）
- [LiteLLM 文档 — YAML configuration](https://docs.litellm.ai/docs/proxy/configs) 与 [config settings](https://docs.litellm.ai/docs/proxy/config_settings)：`model_list`、`os.environ/`、`master_key`、`model_info` 费用字段（2026-12-20 查）
- [LiteLLM 文档 — Quick start (litellm CLI)](https://docs.litellm.ai/docs/proxy/quick_start)：安装与 4000 端口（2026-12-20 查）
- [LiteLLM 文档 — Anthropic provider](https://docs.litellm.ai/docs/providers/anthropic)：自定义 `api_base` 自动补 `/v1/messages`（2026-12-20 查）
- [Poixe 文档 — Base URL](https://docs.poixe.com/cn/api-reference/introduction/base-url) 与[文本接口协议兼容性](https://docs.poixe.com/cn/api-reference/introduction/protocols)（2026-12-20 查）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)（186 个 ID）· [价格页](https://poixe.com/pricing)（8 折、$5 起充）· [免费模型](https://poixe.com/products/free)（约 106 个）（2026-12-20 查）
- 站内相关：[Vercel AI SDK 自定义 Base URL](/blog/posts/zh/vercel-ai-sdk-openai-compatible-provider/)、[Anthropic 兼容 API 端点](/blog/posts/zh/anthropic-compatible-api-endpoint/)、[Poixe API 报错与超时](/blog/posts/zh/poixe-api-errors-timeout-troubleshooting/)
