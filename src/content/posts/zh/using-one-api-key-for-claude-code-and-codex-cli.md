---
title: 一个 API Key 同时跑 Claude Code 和 Codex CLI（2026 笔记）
pubDatetime: 2026-12-16T09:00:00Z
modDatetime: 2026-12-16T09:00:00Z
description: 用同一个同时支持 Anthropic Messages 与 OpenAI Responses 的网关配置 Claude Code 和 Codex CLI，并附上充值前要核对的价格细节。
tags: [claude-code, codex, api-gateway]
draft: false
---

2026 年底，Claude Code 和 Codex CLI 使用的是两套不同的 API 协议：Claude Code 说 Anthropic Messages，Codex 用 OpenAI Responses。如果两个都在用（或者按任务来回切），就得维护两个 Base URL、两把 Key 和两套账单。

这篇笔记记录如何让两个代理指向同一个网关，以及配置时真正容易踩的几个细节。

## Claude Code：Anthropic Messages

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-5
```

Claude Code 的 Base URL 不要带 `/v1`。价格页面上的 Anthropic 协议模型都可以用；想先低成本验证配置，可以用 `:free` 结尾的免费模型（例如 `claude-3-5-haiku-20241022:free`）。

## Codex CLI：OpenAI Responses

编辑 `~/.codex/config.toml`：

```toml
model_provider = "codex"
model = "gpt-5.2-codex"
model_reasoning_effort = "high"
disable_response_storage = true

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

然后把 Key 放进 `K_CODEX` 环境变量。这里 Base URL 带 `/v1`，`wire_api` 必须是 `responses` —— 只支持 Chat Completions 的网关是连不上的。

## 价格怎么样

| 项目 | 说明 |
|---|---|
| 平台折扣 | 官方价 8.0 折（例：GPT-6 Sol 输入 $2.00 → $1.60 / 百万 token） |
| 实时价格表 | [poixe.com/pricing](https://poixe.com/pricing) |
| 起充门槛 | $5 |
| 支付方式 | 支付宝、信用卡、加密货币 |
| 免费额度 | 约 100 个模型带 `:free` 后缀（每日限额） |

## 注意点

- 主接口走 Cloudflare CDN，存在 120 秒请求超时；超长流式任务请用文档里写的副接口/备用接口：[docs.poixe.com](https://docs.poixe.com)
- 模型名要和协议匹配：Codex 分组用 codex 系列模型（`gpt-5.2-codex`、`gpt-5.1-codex` 等），Claude Code 用 Anthropic 格式的模型。
- 如果两个代理共用一个 token，记得在控制台给 token 设置消费上限，避免 agent 循环跑飞把余额刷光。

更多配置说明：[docs.poixe.com](https://docs.poixe.com) · 平台：[poixe.com](https://poixe.com)

## 参考来源

- Claude Code 接入文档：https://docs.poixe.com/cn/use-cases/code/claude-code
- Codex CLI 接入文档：https://docs.poixe.com/cn/use-cases/code/codex
- 接口地址与超时说明：https://docs.poixe.com/cn/api-reference/introduction/base-url
- 价格与模型列表：https://poixe.com/pricing
- 免费模型与额度：https://poixe.com/products/free
