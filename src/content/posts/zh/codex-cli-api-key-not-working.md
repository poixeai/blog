---
title: "Codex CLI API key 报错怎么修：Missing environment variable、401、404 逐条对照（2026）"
pubDatetime: 2026-12-18T09:20:00Z
modDatetime: 2026-12-18T09:20:00Z
description: "Codex CLI 接自定义网关，第一条消息就报错时，报错那一行其实已经说明了原因。Missing environment variable、unexpected status 401、/responses 上的 404、wire_api chat 已不支持分别是什么意思，以及一份能直接用的 config.toml。"
tags: [codex, api-gateway, troubleshooting, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-api-key-not-working-cover.png"
---

![OpenAI Codex CLI 文档页和终端示例](../../../assets/images/blog/codex-cli-api-key-not-working-cover.png)

*OpenAI Codex CLI 官方文档页。截图 2026-12-18。*

Codex CLI 报错不绕弯子：多半只打一行，但这一行会直接点出问题——是请求根本没发出去，还是发出去被拒了。下面把接第三方网关（以 Poixe AI 为例）时最常见的几条报错逐条拆开，内容核对自 OpenAI Codex 官方文档，报错原文来自 2026 年 12 月 18 日的真实请求。

## 先给一份能用的 config.toml

`~/.codex/config.toml`：

```toml
model = "gpt-5.2-codex"
model_provider = "codex"
model_reasoning_effort = "high"
disable_response_storage = true

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

```bash
echo 'export K_CODEX="sk-你的key"' >> ~/.bashrc
source ~/.bashrc
```

这十二行里藏着四条规则：`model`、`model_provider` 必须写在第一个 `[table]` 上面；`base_url` 到 `/v1` 为止；`wire_api` 是 `responses`；`env_key` 里填的是环境变量名，不是 key。违反哪条，就对应下面哪条报错。

| Codex 打印的报错 | 问题在哪 | 怎么修 |
|---|---|---|
| ``Missing environment variable: `K_CODEX`.`` | `env_key` 指向的变量没设置或是空的 | 在启动 Codex 的那个终端里 export |
| `unexpected status 401 Unauthorized ... url: https://api.poixe.com/v1/responses` | key 到达网关但被拒 | 重新复制 key，检查有没有引号或换行 |
| `401` 且 `url: https://api.openai.com/...` 或 `chatgpt.com/backend-api/codex/responses` | 自定义 provider 根本没生效 | 确认 `model_provider` 和表都在 `~/.codex/config.toml` |
| `unexpected status 404 Not Found ... url: https://api.poixe.com/responses` | `base_url` 少了 `/v1` | 改成 `https://api.poixe.com/v1` |
| `404 ... url: .../v1/responses/responses` | 把完整接口地址贴进 `base_url` 了 | `base_url` 到 `/v1` 为止 |
| `` `wire_api = "chat"` is no longer supported `` | 用的是老教程里的配置 | 改成 `responses`，或删掉这一行 |

## ``Missing environment variable: `K_CODEX`.``

这种情况**根本不会发请求**。Codex 从它启动时的环境里读取 `env_key` 指定的变量，没设置或者值只有空白就直接退出。常见原因有三个：把 key 直接写进了 `env_key`（于是 Codex 去找一个名字叫 `sk-...` 的变量）；把 `export` 写进了 shell 配置文件但当前终端没重新加载；在一个终端里设置了变量，却在另一个终端启动 Codex。在同一个窗口里 `printenv K_CODEX` 确认有值，再从这里启动即可。

## `unexpected status 401 Unauthorized`（url 是网关地址）

请求发出去了，网关返回 401。用空 key 真实请求 `https://api.poixe.com/v1/responses`，返回的就是这个格式：

```json
{"error":{"message":"Incorrect API key provided. ...","type":"invalid_request_error"}}
```

所以 url 指向网关的 401 就是凭证问题：key 被截断、复制时带了引号或末尾换行。还有一个坑：OpenAI 认证文档写得很清楚，`requires_openai_auth = true` 时 Codex 走 OpenAI 登录并**忽略 `env_key`**，用网关 key 的 provider 不要打开这个选项。

## `401` 但 url 是 api.openai.com 或 chatgpt.com

先看报错行最后的 `url:`。如果指向 OpenAI，说明 Codex 还在用内置的 `openai` provider，你写的 `[model_providers.codex]` 被忽略了。官方文档里的两个原因：

- **TOML 表作用域**：出现 `[model_providers.codex]` 之后，后面所有 `key = value` 都属于这个表，直到下一个表头。把 `model_provider = "codex"` 写在它下面，它只会变成 provider 的一个字段，顶层设置仍然是 `openai`。
- **文件放错**：配置参考列明，项目级的 `.codex/config.toml` 里 `model_provider`、`model_providers`、`openai_base_url` 会被忽略（启动时给警告）。这些键要放在 `~/.codex/config.toml`（或 `$CODEX_HOME/config.toml`），并且 provider 的 ID 不能占用保留名 `openai`、`ollama`、`lmstudio`。

## `404 Not Found` 且 url 里有 `/responses`

Codex 会在 `base_url` 后面自己拼上 `/responses`，所以面对 `/v1/responses` 的网关，`base_url` 必须是 `https://api.poixe.com/v1`。2026-12-18 实测：

| 请求 | 结果 |
|---|---|
| `POST https://api.poixe.com/responses` | `404 page not found` |
| `POST https://api.poixe.com/v1/responses`（不带 key） | `401` JSON：`Incorrect API key provided` |

如果 url 变成 `/v1/responses/responses`，说明你把完整接口地址填进了 `base_url`，截到 `/v1` 就行。

![Codex 高级配置文档里的 model_providers 示例](../../../assets/images/blog/codex-cli-api-key-not-working-2.png)

*OpenAI 的 Advanced Configuration 页面：`model_providers` 配置块与保留 ID。截图 2026-12-18。*

## `wire_api = "chat"` is no longer supported

这是配置加载阶段的错误，进程直接退出、不发任何请求，所以经常被误传成“升级后鉴权坏了”。现在的配置参考里 `wire_api` 只剩 `responses` 一个受支持的值，而且不写时默认就是 `responses`。把 `chat` 改掉或者删掉这一行。只提供 `/v1/chat/completions` 的网关，当前版本 Codex 没法直连。

## 回答到一半就断

如果第一条回答能流出开头然后断掉，配置没问题，是连接的问题。Poixe 的 Base URL 文档写明主域名 `api.poixe.com` 走 Cloudflare，有 **120 秒强制超时**，跑长任务不够用；备用直连节点 `https://api-eu-central-1-dc8.poixe.com` 和 `https://api-eu-central-1-dc15.poixe.com` 不过 CDN，理论超时约 600 秒。Codex 这边也可以在 provider 块里加大 `stream_idle_timeout_ms`（默认 300000），以及 `request_max_retries`、`stream_max_retries`。另外有一点是网关的预期行为、不是报错：Poixe 会过滤 Responses API 里的 `reasoning.encrypted_content`，因为加密推理片段本来就不能跨组织或跨 key 复用。

## 30 秒自测：先确认 key 和路径

打开 Codex 之前，用一个真正跑推理的接口测一下：

```bash
curl -s -o /dev/null -w "%{http_code}\n" -X POST https://api.poixe.com/v1/responses \
  -H "Authorization: Bearer $K_CODEX" -H "Content-Type: application/json" \
  -d '{"model":"gpt-5.2-codex","input":"ping","max_output_tokens":16}'
```

`200` 说明 key、路径、模型都对；`401` 是 key 的问题；`404` 是路径的问题。**不要拿 `GET /v1/models` 测 key**：在 Poixe 上即使完全不带头也会返回完整的模型目录（2026 年 12 月 18 日实测 185 个模型 ID），这里返回 200 证明不了你的 key 可用。Poixe 的付费模型按官方价 8.0 折计费，$5 起充，同一个 key、同一个 Base URL。

## 参考来源

- OpenAI Codex — Advanced Configuration（自定义 model provider、保留 ID、TOML 表作用域）：https://developers.openai.com/codex/config-file/config-advanced
- OpenAI Codex — Configuration Reference（`env_key`、`wire_api`、重试、项目级配置限制）：https://developers.openai.com/codex/config-file/config-reference
- OpenAI Codex — Authentication（`requires_openai_auth` 会忽略 `env_key`）：https://developers.openai.com/codex/auth
- Poixe 文档 — Codex CLI：https://docs.poixe.com/cn/use-cases/code/codex
- Poixe 文档 — Base URL 与 120 秒超时：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe 文档 — 加密推理内容过滤：https://docs.poixe.com/cn/api-reference/introduction/differences/reasoning-encrypted_content
- 2026-12-18 对 `api.poixe.com` 与 `/v1/models` 的实测请求
- Poixe AI 价格页：https://poixe.com/pricing
