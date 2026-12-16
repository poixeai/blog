---
title: "Anthropic 兼容 API 端点怎么选：Claude Code 需要的 /v1/messages 支持清单"
pubDatetime: 2026-12-16T17:05:00Z
modDatetime: 2026-12-16T17:05:00Z
description: "Anthropic 兼容不只是换个地址：/v1/messages、x-api-key、SSE 事件、工具限制、提示词缓存和 120 秒超时，一份给 Claude Code 中转站的验收清单。"
tags: [api-gateway, claude-code, anthropic, protocols]
draft: false
ogImage: "../../../assets/images/blog/anthropic-compatible-api-endpoint-cover.png"
---

![Poixe Docs 文本接口协议兼容性页面，列出四种文本协议](../../../assets/images/blog/anthropic-compatible-api-endpoint-cover.png)

*截图：Poixe Docs 文本接口协议兼容性页面（2026-12-16 抓取）。*

搜「Anthropic 兼容 API 网关」，出来的大多是 OpenAI 兼容代理——请求进来再临时翻译。这和真正的 Anthropic 兼容端点是两回事。Claude Code 说的是 Anthropic Messages 协议：`POST /v1/messages`、`x-api-key`、`anthropic-version: 2023-06-01`，流式返回 `message_start`、`content_block_delta` 这类 SSE 事件。中转站如果翻译丢字段，Claude Code 报的错看起来会像客户端 bug。

下面是以 Poixe AI 文档为例的验收清单，接 Claude Code 前逐条对一遍。

## 「Anthropic 兼容」到底兼容什么

端点是 `https://api.poixe.com/v1/messages`。请求需要带：

- `X-Api-Key: YOUR_API_KEY`（等价于 `x-api-key`）
- `anthropic-version: 2023-06-01`
- `Content-Type: application/json`

请求体用 Anthropic 原生字段：`model`、`messages`、`max_tokens`，可选 `system`、`tools`、`tool_choice`、`stream`。响应也是 Anthropic 的结构：`type: "message"`、`stop_reason`、`content` 块，以及带 `input_tokens`、`output_tokens`、`cache_creation_input_tokens`、`cache_read_input_tokens` 的 `usage`。流式事件名同样遵循 Anthropic，而不是 OpenAI 的 `data: {...}` 分块。

有个容易踩的坑是 Base URL 写法不同：直接发 HTTP 请求是 `https://api.poixe.com/v1/messages`，但 Claude Code 的 `ANTHROPIC_BASE_URL` 要填 `https://api.poixe.com`——**不带 `/v1`**，版本路径由客户端自己拼。

![Poixe Docs Anthropic Messages 协议参考页与 curl 示例](../../../assets/images/blog/anthropic-compatible-api-endpoint-2.png)

*截图：Poixe Docs Anthropic Messages 协议参考——`POST https://api.poixe.com/v1/messages`。*

## 四种协议，不做协议转换

Poixe AI 在同一入口兼容四种文本协议：OpenAI Chat Completions、OpenAI Responses、Anthropic Messages、Google Gemini Content。文档明确说明**不做协议转换**：请求走哪种协议，就直接调用上游厂商该协议的原生实现。对 Claude Code 来说，这意味着不依赖一个「OpenAI 转 Anthropic」的中间层去猜工具调用和缓存 token 怎么映射。

| 协议 | 常见客户端 | Base URL 写法 |
|---|---|---|
| Chat Completions | 多数 SDK、聊天软件 | `https://api.poixe.com/v1` |
| OpenAI Responses | Codex CLI | `https://api.poixe.com/v1` |
| Anthropic Messages | Claude Code | `https://api.poixe.com`（不带 `/v1`） |
| Gemini Content | Gemini SDK | 按文档 |

模型 ID 沿用厂商原名（如 `claude-sonnet-5-5`、`claude-sonnet-4-6`），可选 `provider/` 前缀把请求固定到 Anthropic、Bedrock 等指定厂商。`:free` 后缀是另一回事——它只支持 Chat Completions，不适用于 Messages。

## 最容易把 Claude Code 搞挂的五件事

**1. 不认识的字段直接 400。** Claude Code 2.1.22/2.1.23 会带 `context_management` 等新字段，不少网关按严格 schema 拒绝，返回 `Extra inputs are not permitted`。Anthropic 在 2.1.27 修复了网关用户的问题；官方给的规避办法是设置 `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1`。选中转站要用当前版本 Claude Code 实测，而不是拿上一季度的兼容表。

**2. 提示词缓存要透传。** Claude Code 很依赖缓存，不通缓存成本和延迟都会飙。中转要透传 cache control 字段，在 `usage` 里如实返回 `cache_read_input_tokens` 和 `cache_creation_input_tokens`，并把同一缓存前缀的请求固定到同一上游——Poixe 把它叫缓存亲和性路由。

**3. 工具调用的边界。** 用户自定义的 `function` 工具不受限；厂商内置工具因为计费难，平台做了筛选：Anthropic Messages 下禁用 `code_execution_20250522` 和 `code_execution_20250825`，常用的 `web_search` 可用，计费同官方。

**4. 超时与找回。** Poixe 主接口在 Cloudflare 后面，有 120 秒超时。非流式请求可能撞上，且故障可能以 HTML 页而不是 JSON 返回。超时后可用 Recoveries API 找回响应；长会话建议用流式或文档里的直连/备用接口。

**5. 模型名与协议要匹配。** Messages 协议只能传 Anthropic 格式的模型：`claude-sonnet-5-5`、`claude-sonnet-5`、`claude-sonnet-4-6` 都行，OpenAI 风格的 ID 不行。

## 一条 curl 验收

```bash
curl https://api.poixe.com/v1/messages \
  -H "Content-Type: application/json" \
  -H "anthropic-version: 2023-06-01" \
  -H "X-Api-Key: $POIXE_API_KEY" \
  -d '{
    "model": "claude-sonnet-5-5",
    "max_tokens": 256,
    "messages": [{"role": "user", "content": "ping"}]
  }'
```

合规的响应会带 `type: "message"` 和 `usage` 字段。然后再用 `ANTHROPIC_BASE_URL=https://api.poixe.com`、`ANTHROPIC_API_KEY`、`ANTHROPIC_MODEL` 启动 `claude`，验证客户端链路。

## 跑这个端点的成本

| 项目 | 说明 |
|---|---|
| 模型数 | `/v1/models` 列出 186 个；其中 106 个可免费调用（有每日配额） |
| 折扣 | 8.0 折（官方价 × 0.8） |
| 起充 | $5（Stripe 支持信用卡、支付宝、加密货币） |
| Claude Code 免费桶 | 200 次/天、200 万 token/天、10 rpm |

价格是快照，具体模型 ID 以价格页为准。只想先验证兼容性，用免费的 CLI2API 桶即可，零成本。

## TL;DR

| 问题 | 验收点 |
|---|---|
| 是不是 Anthropic 兼容？ | 原生 `/v1/messages`、`x-api-key`、`anthropic-version`、Anthropic SSE 事件 |
| Claude Code 能不能跑？ | Base URL 不带 `/v1`；接受当前客户端版本；缓存透传 |
| 工具会不会坏？ | 自定义 function 不限；部分内置工具因计费被禁用 |
| 其他要问的 | 120 秒超时策略、Recoveries API、直连/备用端点 |

## 参考来源

- Poixe AI 文本接口协议兼容性（四种协议、不做协议转换）：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe AI Anthropic Messages 协议参考（`POST /v1/messages`、请求头、流式事件）：https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview
- Poixe AI 工具调用限制（禁用 code_execution、支持 web_search）：https://docs.poixe.com/cn/api-reference/introduction/differences/tools
- Poixe AI 模型命名与 `:free` 规则：https://docs.poixe.com/cn/api-reference/introduction/model-naming
- Poixe AI Claude Code 接入与报错处理：https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI Base URL、120 秒超时与备用接口：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI 提示词缓存：https://docs.poixe.com/cn/api-reference/introduction/prompt-caching
- Poixe AI 价格页：https://poixe.com/pricing
