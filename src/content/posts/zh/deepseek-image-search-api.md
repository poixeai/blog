---
title: "DeepSeek 图片搜索 API 怎么用：以文搜图、以图搜图、圈选区域，千次 $0.75（2026）"
pubDatetime: 2026-12-28T02:11:00Z
modDatetime: 2026-12-28T02:11:00Z
description: "12 月 25 日起 DeepSeek Search API 支持图片搜索：text_to_image、image_to_image，可传 URL 或 base64，也能按相对坐标只搜截图的某个区域，入口仍是 POST /v1/tools/search。按成功请求计费，每千次 $0.75（约 5 元），空结果不收费，100 QPS 共用；附限制、返回字段、错误码，以及实测 Poixe AI 是否代理该接口（不代理，404）。"
tags: [deepseek, search-api, image-search, api-pricing, agents]
draft: false
ogImage: "../../../assets/images/blog/deepseek-image-search-api-cover.png"
---

![DeepSeek API 文档 Image Search 一节：text_to_image 的请求字段表，2026 年 12 月 28 日截取](../../../assets/images/blog/deepseek-image-search-api-cover.png)

*DeepSeek API 文档的 Image Search 一节（2026-12-28 截取）。请求方式和文本搜索一样，还是那个直接收发 JSON 的端点。*

12 月 25 日，DeepSeek 把 Search API 的另一半能力开出来了：**图片搜索**。没有新模型，也没有新端点——还是 `POST https://api.deepseek.com/v1/tools/search`，还是拿到 DeepSeek 对话接口用的那把 Bearer key，区别只在请求体里的 `type`。下面说清怎么调、多少钱、哪里会踩坑。

## 三种搜索，共用一个端点

| `type` 取值 | 作用 | 必填 |
|---|---|---|
| `text`（默认） | 搜索网页 | `query` |
| `text_to_image` | 以文搜图，用一句描述找图 | `query`（传 `image` 会直接 400） |
| `image_to_image` | 以图搜图，可以顺带文字提示，也可以只搜图里框出来的区域 | `image`（`image.url` 与 `image.base64` 二选一） |

鉴权不变：`Authorization: Bearer <DeepSeek API Key>` 加 `Content-Type: application/json`。`count` 默认 10，范围 1–50。请求里不认识的字段会被静默忽略而不是报错，所以字段拼错不会提示——可以用响应里的 `type` 字段确认到底跑了哪种搜索。

## 以文搜图：一条 curl

```bash
curl https://api.deepseek.com/v1/tools/search \
  -H "Authorization: Bearer $DEEPSEEK_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "type": "text_to_image",
    "query": "DeepSeek V4 release poster",
    "count": 5
  }'
```

## 以图搜图：URL、base64，或者圈一块区域

```bash
curl https://api.deepseek.com/v1/tools/search \
  -H "Authorization: Bearer $DEEPSEEK_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "type": "image_to_image",
    "image": {
      "url": "https://example.com/screenshot.png",
      "region": {"x_min": 0.15, "y_min": 0.10, "x_max": 0.85, "y_max": 0.90}
    },
    "query": "same style poster",
    "count": 5
  }'
```

`region` 用的是 0 到 1 的相对坐标，设了就只拿裁出来的那块去搜。这是给「看屏幕」的 Agent 准备的：操作电脑的 Agent 本来就一直在看截图，现在可以直接把一个零件框出来去网上找同款，不用先费劲写成文字。要内联传图就用 `image.base64`——标准 base64，**不能**带 `data:` 前缀，解码后不超过 32 MiB。

## 限制、计费与 QPS 预算

| 项目 | 官方数值 |
|---|---|
| 支持格式 | JPEG、PNG、GIF（只取首帧）、WebP |
| 图片尺寸 | 单边 10–8192 像素 |
| 单图 / 请求体上限 | 32 MiB / 48 MiB |
| `image.url` 长度 | ≤ 8192 字符，HTTP(S) 带 host，不能带账号密码 |
| `count` | 1–50，默认 10 |
| 价格 | **每 1,000 次成功请求 $0.75**（文本与图片搜索同价；中文页面口径 5 元） |
| 计费条件 | HTTP 200 **且** `results` 非空 |
| QPS | 每账号 100，文本与图片共用 |

![DeepSeek API 文档 Billing 一节：每千次成功请求 $0.75，只有 HTTP 200 且 results 非空才计费](../../../assets/images/blog/deepseek-image-search-api-2.png)

*同一页面的 Billing 一节（2026-12-28 截取）：只有「HTTP 200 且 `results` 非空」才算成功请求。*

计费口径相当厚道：请求失败、搜不到结果、超时，以及图片搜索在真正发起前就失败（图拉不到、格式不对），都不收钱；`count` 只影响返回条数，返回 1 条和 50 条同价。按 100 QPS 顶格跑，一小时 36 万次，约 $270。还有一个容易忽略的区别：模型通过**服务端工具**发起的搜索（web tools、Responses API 的 `web_search`、Claude Code 里的 Web Search、DeepSeek Harness 选服务端搜索）不按次收费，只算 token；你自己直接调 `/v1/tools/search`（比如 Codex Alpha Search，或 Harness 选「Search API」作为网页搜索提供方）才按 $0.75/千次计。

## 返回什么

每条结果都有 `title`、`url`、`snippet`、`summary`、`site_name`、`site_icon`、`date`、`rerank_score`（0–3，**1.5 及以上**算优质结果）和 `authority`（0–4，**3 及以上**为高权威来源，`-1` 表示未知）。图片搜索多一个 `image` 对象：

- `image.originurl`：源页面上的原图地址，可能没有，也不保证能打开。
- `image.url` / `image.thumbnail_url`：DeepSeek 图片服务发的临时链接，不带 API key 就能用，也不计费。**7 天后过期**（过期返回 410，被改过的链接返回 404），而且链接格式明确不属于 API 契约、不要解析。要么及时下载，要么重新搜一次。
- `image.image_alt`：匹配到的图片的 alt 文本。

`need_content: true` 时，文本搜索的 `content` 是字符串，图片搜索的 `content` 是**文字和图片交错的数组**（`{"type":"text","text":...}` / `{"type":"image","img_url":...,"img_alt":...}`）。这个顺序对 RAG 很有用：模型能看到图片在原文里出现的位置。

## 这些错误要单独处理

| 状态码 | 含义 |
|---|---|
| 400 | 头或请求体不合法、字段值不对；图片搜索还可能是查询图拉不到、无效或格式不支持。内容审核拦截返回 `400`，message 是 **`Content Exists Risk`** |
| 402 | 余额不足，充值后再试，别自动重试 |
| 408、429、5xx | 超时、超 QPS、内部错误，等一下重试 |
| 503 | 图片预处理服务忙（「The image preprocessing service is busy. Retry later.」） |
| 图片链接 410 / 404 | 链接过期或无效，不是搜索失败，重新搜 |

接口是只读的，没计费时重试成本为零。把 `Content Exists Risk` 单独在 UI 上区分出来，别让它变成一个莫名其妙的「搜索失败」。

## 走 Poixe AI 能调吗？目前不行

我们 12 月 28 日实测：`POST https://api.poixe.com/v1/tools/search` 返回 **404 page not found**。Poixe AI 代理的是对话模型（OpenAI 兼容入口 `https://api.poixe.com/v1`，原生 Anthropic Messages 入口不带 `/v1`，官方价 8 折、$5 起充，当天模型列表 188 个 ID），Search API 是另一个工具端点，不走它。所以两边都用的话要准备两把 key：`/v1/tools/search` 用 DeepSeek 官方 key，读结果的模型用任意对话服务（Poixe、DeepSeek 或其他）。

## 参考来源

- [DeepSeek API 更新日志 2026-12-25：Search API now supports image search](https://api-docs.deepseek.com/updates)
- [DeepSeek Web Search 指南](https://api-docs.deepseek.com/guides/search/)——请求字段、图片限制、返回字段、图片链接、错误码、计费、速率限制
- [DeepSeek Search API 参考](https://api-docs.deepseek.com/api/search/)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)（2026-12-28 共 188 个 ID）及 2026-12-28 对 `POST https://api.poixe.com/v1/tools/search` 的实测（404）；[Poixe 价格页](https://poixe.com/pricing)
