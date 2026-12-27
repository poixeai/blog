---
title: "Poixe API 端点实测：三个文本协议返回 200，embeddings、语音、图片生成、batch 全是 404（2026-12-28）"
pubDatetime: 2026-12-27T16:20:00Z
modDatetime: 2026-12-27T16:20:00Z
description: "一把普通 sk- key，2026-12-28 对 api.poixe.com 发了 16 个请求：/v1/models 列出 188 个 ID，chat/completions、responses、messages 和 Gemini generateContent 路由返回 200；/v1/models/<id>、embeddings、audio/speech、images/generations、moderations、rerank、batches、files、count_tokens、input_tokens 全是 404 page not found。每一类缺口该换什么方案，一并列清楚。"
tags: [poixe, api-gateway, openai-compatible, endpoints, troubleshooting]
draft: false
ogImage: "../../../assets/images/blog/poixe-api-endpoints-tested-cover.png"
---

![Poixe 文档「Text API Protocol Compatibility」页：Chat Completions、Responses、Anthropic Messages、Google Gemini Content 四个文本协议](../../../assets/images/blog/poixe-api-endpoints-tested-cover.png)

*Poixe 的 API 参考写着四个文本协议共用一个 base URL，且不在中间做协议转换。截图自 docs.poixe.com，2026-12-28。*

中转站比价格容易，比「接口覆盖面」难。把应用迁过去之前真正要问的是：这把 key 背后到底有哪些 OpenAI 端点？chat 肯定有，那 `embeddings` 呢？`audio/speech`？`batches`？

我们用一把普通 `sk-` 令牌，在 **2026 年 12 月 28 日 00:05–00:12（CST）**（即 12 月 27 日 16:05–16:12 UTC）对 `https://api.poixe.com` 发了 16 个请求，每个都是单次、非流式、极小输出。结果如下。

## 实测结果

| 请求 | 结果 |
|---|---|
| `GET /v1/models` | 200，188 个模型 ID |
| `GET /v1/models/<id>`（如 `/v1/models/gpt-4o-mini`） | 404 page not found |
| `POST /v1/chat/completions`（`gpt-4o-mini`） | 200，1.4 秒 |
| `POST /v1/responses`（`gpt-4o-mini`） | 200，2.5 秒 |
| `POST /v1/messages`（`claude-sonnet-5-5`，`x-api-key`） | 200，约 1 秒 |
| `POST /v1beta/models/gemini-3.8-flash:generateContent` | 200，3.1 秒 |
| `GET /v1beta/models` | 404 page not found |
| `POST /v1/embeddings` | 404 page not found |
| `POST /v1/moderations` | 404 page not found |
| `POST /v1/audio/speech` | 404 page not found |
| `POST /v1/images/generations`（`nano-banana`） | 404 page not found |
| `POST /v1/rerank` | 404 page not found |
| `POST /v1/batches` | 404 page not found |
| `GET /v1/files` | 404 page not found |
| `POST /v1/messages/count_tokens` | 404 page not found |
| `POST /v1/responses/input_tokens` | 404 page not found |
| `POST /v1/tokenize` | 404 page not found |

能用的是「模型列表 + 四条文本路由」，其它全是 Go 风格的纯文本 `404 page not found`，不是 JSON 错误对象——说明是路由没注册，不是模型或参数被拒。

## 原因：目录里就没有非文本模型

12 月 28 日 `/v1/models` 返回 188 个 ID，唯一的非对话条目是 8 个图片模型：`gemini-3-pro-image`、`gemini-3-pro-image-preview`、`gemini-3.1-flash-image`、`gemini-3.1-flash-image-preview`、`gemini-2.5-flash-image`、`nano-banana`、`nano-banana-2`、`nano-banana-pro`。列表里没有任何 embedding、rerank、moderation、语音或视频 ID，所以端点缺失和目录是一致的，不像路由漏配。

图片也是同一个道理。`/v1/images/generations` 是 404，而把 `nano-banana` 发到 `/v1/chat/completions` 会返回 400，错误信息是系统自己生成的：`nano-banana is not allowed for provider default under relay format openai_completions`。Poixe 上的图片模型要走 Gemini Content 路由（`/v1beta/models/<id>:generateContent` 配 `x-goog-api-key` 头），我们同一时间用这条路由调 `gemini-3.8-flash` 文本请求，3.1 秒返回 200。注意 `GET /v1beta/models` 同样是 404，Gemini 的列表接口没暴露，查目录用 `/v1/models`。

## 四条文本路由之间的细微差别

- **响应里的 `model` 字段不一定是你传的 ID。** Chat Completions 返回 `"model": "gpt-4o-mini-2024-07-18"`（解析后的快照名），Responses 原样回 `"gpt-4o-mini"`，Anthropic Messages 返回 `"model": "anthropic/claude-sonnet-5.5"`——带厂商前缀，和你调用的 ID 不同。别拿这个字段做判断或计费。
- **有些 Claude 模型是过载，不是坏了。** 00:05（CST）测的时候 `claude-haiku-5-5`、`claude-haiku-4-5` 返回 503 `This model is currently under heavy load. Please switch to another model or try again later.`，`claude-sonnet-5-5` 正常。这个 503 文档里有，重试或换 ID，别急着怀疑 key 和 base URL。
- **两种协议都没有 token 计数路由。** `/v1/messages/count_tokens` 和 `/v1/responses/input_tokens` 都是 404，只能在本地算（tiktoken 或对应厂商的 tokenizer），再拿响应里的 `usage` 核对。
- **账户类接口不认普通 key。** 用同一把 `sk-` 令牌请求 `GET https://sys.poixe.com/api/account`，返回 401：`Unauthorized: service key (sk-) detected. Access to system APIs requires a system key (sys-).` 账户、令牌、渠道这些在另一套 system API 里，需要另一种令牌。

## 缺的那些该换什么

| 需求 | 替代方案 |
|---|---|
| Embeddings / rerank | 换别家或本地模型，Poixe 目录里没有 embedding ID |
| 音频（TTS、转写） | 换别家，既没有语音端点也没有音频模型 ID |
| 图片 | 走 Gemini Content 路由，传图片模型 ID + `x-goog-api-key` |
| Batch | 自己循环发请求（五折批处理是厂商侧能力，Poixe 没这个路由） |
| Moderation | 客户端自己做，或用厂商官方接口 |
| Token 计数 | 本地 tokenizer，再用响应 `usage` 校验 |

## 这些路由可以指到的 base URL

Poixe 文档给了三档 base URL，令牌和协议都一样：

| 端点 | URL | 特点 / 限制 |
|---|---|---|
| 主端点 | `https://api.poixe.com/` | 走 Cloudflare CDN、高可用，**强制 120 秒超时** |
| 备用端点（2 个节点） | `api-eu-central-1-dc8.poixe.com`、`api-eu-central-1-dc15.poixe.com` | 裸金属直连、不走 CDN，理论约 600 秒，各自单点 |
| 备用域名（2 个节点） | `de-fsn-std.api-px.com`、`nl-ams-cn.api-px.com` | 给国内运营商封锁时用；DE 吞吐高、NL 路由稳 |

长推理或慢工具链如果在 120 秒左右断掉，那是 CDN 的限制，不是模型限制，把这类负载挪到备用端点就行。

![Poixe 文档「Base URL」页：主端点 https://api.poixe.com/ 与 120 秒强制超时](../../../assets/images/blog/poixe-api-endpoints-tested-2.png)

*Base URL 页：三档主机、同一套令牌，超时和可用性不同。截图自 docs.poixe.com，2026-12-28。*

最后留个余地：以上只有一个时间窗口的实测。12 月 28 日 404 只代表今天这把 key 的答案，不代表 Poixe 永远不上。复测成本就四条 curl，改架构之前先测一遍。

## 参考来源

- Poixe 文档，文本接口协议兼容性：https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe 文档，接口地址（主/备/备用域名与 120 秒超时）：https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe 文档，与官方接口的兼容性与差异：https://docs.poixe.com/en/api-reference/introduction/differences/overview
- Poixe 文档，模型过载错误：https://docs.poixe.com/en/api-reference/introduction/errors/common/model-overloaded
- 实测请求：`https://api.poixe.com`，2026-12-28 00:05–00:12 CST（12-27 16:05–16:12 UTC），含 `GET /v1/models`（188 个 ID）、`/v1/chat/completions`、`/v1/responses`、`/v1/messages`、`/v1beta/models/gemini-3.8-flash:generateContent` 及上表所有 404 路由
- Poixe 定价（官方价 8.0 折，$5 起充）：https://poixe.com/pricing
