---
title: "DeepSeek Search API 支持图片搜索：$0.75/千次、和文本同价，调用与计费（2026）"
pubDatetime: 2026-12-25T22:20:00Z
modDatetime: 2026-12-25T22:20:00Z
description: "DeepSeek 12 月 25 日给 Search API 加上 text_to_image / image_to_image 图片搜索：每 1000 次成功请求 $0.75、和文本搜索同价，单次最多 50 条结果；请求字段、返回结构、7 天图片链接和几个计费坑一次说清。"
tags: [deepseek, api-pricing, search-api, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/deepseek-search-api-image-search-cover.png"
---

![DeepSeek API 文档 Image Search 小节截图：text_to_image 和 image_to_image 的请求字段与 curl 示例](../../../assets/images/blog/deepseek-search-api-image-search-cover.png)

*DeepSeek 文档 Web Search 页的 Image Search 小节（2026-12-26 截图）。图：api-docs.deepseek.com。*

12 月 25 日 DeepSeek 更新日志只有一行：「Search API now supports image search」。没有新模型，也没有新价格——还是同一个 `POST https://api.deepseek.com/v1/tools/search`，`type` 多了两个值：`text_to_image`（以文搜图）和 `image_to_image`（以图搜图），**计费和文本搜索一样：每 1000 次成功请求 $0.75**。

手头没有 DeepSeek key 实测，下面所有字段、限制和价格均抄自 DeepSeek 官方 API 文档与定价页（2026-12-26 核对）。

## 一个接口，三种搜索

Search API 是纯 JSON 接口，鉴权和 DeepSeek 对话 API 一样用 Bearer。

| `type` | 你发什么 | 你拿到什么 |
|---|---|---|
| `text`（默认） | 查询词 | 网页 |
| `text_to_image` | 查询词 | 带图片和文字的结果 |
| `image_to_image` | 一张图，可再加查询词和裁剪区域 | 带图片和文字的结果 |

两种图片搜索都由 DeepSeek 自研搜索引擎驱动，不是接的第三方视觉索引。

## 价格：就一个数

| 项目 | 单位 | 价格 |
|---|---|---|
| Search API（文本 + 图片搜索） | 每 1000 次成功请求 | $0.75 |
| Fetch API | 每 1000 次成功请求 | $0.75 |

![DeepSeek 定价页 Search & Fetch API Pricing 表格：Search API 每 1000 次 $0.75](../../../assets/images/blog/deepseek-search-api-image-search-2.png)

*DeepSeek 定价页的 Search & Fetch API Pricing 表格（2026-12-26 截图）。图：api-docs.deepseek.com。*

比价格更重要的是计费规则：

- 只有**返回 HTTP 200 且 `results` 非空**才计费。失败的请求、空结果、超时、图片搜索在开搜之前就失败（图挂了或格式不支持）都不收费。
- `count` 不影响价格：要 1 条还是 50 条都是每千次 $0.75。按 `count: 50` 算，一次请求最多带 50 张图，全部返回时摊下来约 $0.015 一张。
- 文本搜索和图片搜索**同价、而且共用同一个 QPS 配额**，图搜跑满文本搜索也会跟着被限。
- 10000 次成功调用 = $7.50。

## 以文搜图怎么调

`type` 和 `query` 必填，这里传 `image` 会直接 400。

```bash
curl https://api.deepseek.com/v1/tools/search \
  -H "Authorization: Bearer <DeepSeek API Key>" \
  -H "Content-Type: application/json" \
  -d '{
    "type": "text_to_image",
    "query": "DeepSeek V4 release poster",
    "count": 5
  }'
```

## 以图搜图怎么调

查询图用 `image.url` 或 `image.base64` 二选一（base64 不带 `data:` 前缀）。这时 `query` 变成可选，还可以用 `image.region` 相对坐标 `[0,1]` 只搜图片某一块。

```bash
curl https://api.deepseek.com/v1/tools/search \
  -H "Authorization: Bearer <DeepSeek API Key>" \
  -H "Content-Type: application/json" \
  -d '{
    "type": "image_to_image",
    "image": {
      "url": "https://example.com/poster.png",
      "region": {"x_min": 0.15, "y_min": 0.10, "x_max": 0.85, "y_max": 0.90}
    },
    "query": "same style poster",
    "count": 5
  }'
```

图片限制：JPEG / PNG / GIF（只取第一帧）/ WebP；单边 10～8192 像素；base64 解码后不超过 32 MiB；`image.url` 最长 8192 字符且不能带账号密码；请求体不超过 48 MiB。

## 返回什么

每条结果带最匹配的图所在页面信息：`image.originurl`、`image.image_alt`、`image.url`、`image.thumbnail_url`，0～3 的 `rerank_score`（1.5 以上算高质量），以及 `title`、`url`、`snippet`、`summary`、`site_name`、`site_icon`、`date`（UTC+8，RFC 3339）、`authority`（0～4，-1 未知）。注意 `content` 在这里是 **文图交错的数组**（`{"type":"text"}` 和 `{"type":"image","img_url","img_alt"}`），不是文本搜索那种纯字符串。

## 容易踩的 7 天链接

`image.url` 和 `image.thumbnail_url` 是 DeepSeek 图床的临时链接：不带 key 也能访问、不额外计费，但 7 天后过期（过期返回 410，篡改或无效返回 404），官方明确说链接格式不属于 API 合约的自定义前请当不透明字符串、别去解析。应用如果要存结果，把图片下载下来，别把链接当数据库字段存着。

## 会遇到的报错

| 状态码 | 含义 |
|---|---|
| 400 | 请求体或字段不合法；图搜时查询图不可用；图片被内容审核拦下会返回 `Content Exists Risk` |
| 401 / 402 | key 缺失或无效 / 余额不足 |
| 408 / 504 | 读请求体超时 / 下游超时 |
| 413 | 请求体超过 48 MiB |
| 429 | 超过 Search QPS 配额 |
| 503 | 图片预处理服务忙，稍后重试 |

接口只读。408、429、5xx 可以重试；402 去充值；其它 4xx 别原样重发。

## 最容易被忽略的计费细节

自 2026 年 11 月 18 日 12:00（北京时间）起，**调模型时触发的服务端搜索 / 抓取工具调用不再按次收费**，结果直接塞进上下文，按普通 token 计费。范围包括 web tools、Anthropic API 和 Responses API 里的 `web_search` 工具、Claude Code 里的 Web Search，以及 DeepSeek Harness 里搜索提供方选「服务端搜索」或「Auto」（默认）时的搜索。真正按 $0.75/千次收费的，是你的代码直接打 Search API 的那些调用——比如 DeepSeek Harness 把提供方设为 DeepSeek Search API，或 Codex Alpha Search。

所以「模型自己搜图不要钱」和「自己调接口 $0.75/千次」两句话都对，区别在调用是从哪发出的。

## 和 Poixe AI 这类网关的关系

Search API 是 `api.deepseek.com` 上的工具接口，用 DeepSeek 的 key 鉴权，不属于对话模型，所以不会出现在聚合平台的 `/v1/models` 里（[Poixe AI](https://poixe.com/pricing) 的模型列表也只有对话模型）。把 DeepSeek 对话模型走 Poixe AI 一样按官方价 8.0 折算（`deepseek-v4-flash` 标价约 $0.30/$1.19 每百万输入/输出 token，折后约 $0.24/$0.96），但图片搜索还是得直连 DeepSeek 调这个接口。

## 参考来源

- [DeepSeek API 更新日志 — 2026-12-25「Search API now supports image search」](https://api-docs.deepseek.com/updates/)
- [DeepSeek API 文档 — Web Search（图片搜索字段、限制、返回、报错、计费）](https://api-docs.deepseek.com/guides/search/)
- [DeepSeek API 文档 — Models & Pricing 的 Search & Fetch API Pricing](https://api-docs.deepseek.com/quick_start/pricing/)
- [Poixe AI 价格页（官方价 8.0 折）](https://poixe.com/pricing)
