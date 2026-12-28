---
title: "Gemini 4 Hydrogen API 怎么接：模型 ID、每百万 Token 价格、免费吗（2026 年 12 月）"
pubDatetime: 2026-12-28T05:06:00Z
modDatetime: 2026-12-28T05:06:00Z
description: "Gemini 4 Hydrogen 的模型 ID 是 gemini-4-hydrogen，没有 preview 后缀，也不叫 gemini-hydrogen。Google 表价每百万 token 输入 $1.50、输出 $7.50、缓存读取 $0.075，免费层可用（但数据会被用于改进产品）；Poixe AI 八折 $1.20 / $6.00 / $0.06，且不在其免费名单里。附思考档位、统一 1M 上下文、迁移坑和两条能直接跑的 curl。"
tags: [gemini-4-hydrogen, gemini, api-pricing, poixe-ai, google-gemini]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-hydrogen-api-cover.png"
---

![Google AI Studio 的「What's new in Gemini Hydrogen」页面，2026 年 12 月 28 日截取](../../../assets/images/blog/gemini-4-hydrogen-api-cover.png)

*Google AI Studio 的 Gemini Hydrogen 页面（12 月 28 日截图）。蓝色提示框里那段迁移 prompt 是 Google 自己给的。*

Gemini 4 Hydrogen 这个名字踩了三个坑：有的模型 ID 带代数、有的不带；Hydrogen 听起来像代号而不是正式产品；免费层规则又和 Carbon、Neon 不一样。先把结论说完：API 里的字符串是 **`gemini-4-hydrogen`**，Google 表价 **输入 $1.50 / 输出 $7.50 每百万 token**，**在 Google 自己的免费层里免费，在 Poixe AI 上不免费**，Poixe 按 **$1.20 / $6.00**（八折）计费。

## 模型名和模型 ID

Google 更新日志把 Gemini Hydrogen 定在 **2026 年 11 月 12 日**，同时加了第四档思考强度 `xhigh`，并让它成为 Gemini Managed Agents 里 Antigravity agent 的默认模型。模型卡上只有一个稳定的写法：

- **模型 ID：** `gemini-4-hydrogen`
- **没有 `gemini-hydrogen` 这个 ID**。Gemini Helium 叫 `gemini-helium`（不带代数），所以按名字推 ID 一定会猜错。直接从文档里复制。
- Google 把 Hydrogen 定位成日常写代码、交互式网页应用、调用工具的 agent 和并行子 agent 的默认通用模型，也是 `gemini-3.8-flash` 的推荐升级路径。
- 在 Poixe AI 上这个 ID 直接能用：12 月 28 日查 `/v1/models` 共 **188 个模型 ID**，`gemini-4-hydrogen` 在内。

![Google AI Studio 的「New model」表格：gemini-4-hydrogen，思考档位 low、medium、high（默认）、xhigh](../../../assets/images/blog/gemini-4-hydrogen-api-2.png)

*Google 页面上「New model」那张表，12 月 28 日截取。*

## 每百万 Token 的价格

| 项目（标准版，每百万 token） | Google 表价 | Poixe AI 八折 |
|---|---|---|
| 输入 | $1.50 | **$1.20** |
| 输出（思考 token 算在这里） | $7.50 | **$6.00** |
| 上下文缓存读取（只有隐式缓存） | $0.075 | **$0.06** |
| 免费层 | 免费 | 不在 Poixe 免费名单 |

Google 按模型处理过的每个 token 计费，包括思考 token，以及开了 grounding 时它内部注入的工具说明。Google Search grounding 是另一笔账：所有 Gemini 3 及更新模型共享每月 5,000 次免费搜索请求，超出后每 1,000 次 $14，每天上限 1,500 次。Batch、Flex、Priority 这几种消费方式存在，但不会改动上面这张表。

Poixe 的数字来自它公开的价格表（`backend.poixe.com/api/tool/price_v2`，12 月 28 日查）：折前 $1.50 / $0.075 / $7.50，`level_config` 是 0.8，**$5 起充**。

## Gemini 4 Hydrogen 到底免费吗？

看走哪个门，这一点官方页面没给你写成一行：

- **Google AI Studio 免费层：免费。** 输入、输出、缓存读取都写「Free of charge」。但同一张表里，免费层「Used to improve our products（数据用于改进产品）」是 **Yes**，付费层是 No——免费流量就是训练数据。免费层的速率上限也更低，别照博客里的表做预算，去 AI Studio 的 rate-limit 页看你自己项目的实时数字。
- **Poixe AI：不免费。** Poixe 的价格表用 `free_group` 字段（`small_cup` / `large_cup`）标免费模型。12 月 28 日快照里，Gemini 系列带这个字段的只有 `gemini-2.5-flash`、`gemini-2.5-flash-lite` 和 `gemini-3-flash-preview`。Hydrogen 是计费的。

## 真实工作量多少钱

按 Poixe 八折价算两个例子，顺便和隔壁几个 Gemini 比一比：

| 用量 | `gemini-4-hydrogen` | `gemini-4-neon` | `gemini-4-carbon` | `gemini-3.8-flash` |
|---|---|---|---|---|
| 5 万输入 + 3 千输出 | **$0.078** | $0.156 | $0.208 | $0.039 |
| 100 万输入 + 100 万输出 | **$7.20** | $14.40 | $19.20 | $3.60 |
| 100 次（5 万输入 + 3 千输出） | **$7.80** | $15.60 | $20.80 | $3.90 |

有一个时间点会改变结论：**Gemini 3.8 Flash 的标价在 2027 年 1 月 1 日翻倍**到 $1.50 / $7.50，和 Hydrogen 一样。从那天起 Hydrogen 不再是「贵一点的那个」，而且缓存读取还是 $0.075（Flash 涨到 $0.15），加上统一 1M 窗口。手上跑着 3.8 Flash 的活要搬家，就按这张表比。

## 思考档位、上下文和几个坑

- **四档思考强度：** `low`、`medium`、`high`（默认）、`xhigh`。Hydrogen **会拒绝 `minimal` 并报错**，第五档是后来的 Gemini Helium 才加的。Hydrogen 默认 `high` 而不是 `medium`，从 Gemini 3 系列静默迁过来，token 消耗会变。
- **统一的 1,048,576 token 窗口**，输入、思考、输出共用一段，而不是 3.8 Flash 那种 100 万输入 + 6.4 万输出分开算。同步输出每一跳上限 65,536 token；再长要开 `background: true`（或用客户端续写）。只设 `background` 不设 `max_output_tokens` 的话，仍然停在 65,536。
- **采样参数被删了。** `temperature`、`top_p`、`top_k` 在合法范围内会被忽略，超范围直接 **400**。最稳的做法是删掉。
- **不支持显式缓存。** `cachedContents` 和 `caches.create` 都不能用，请求里的 `cached_content` 要拿掉。隐式缓存默认开启，门槛 **4,096 token**，命中读价打 95% 折。从 **2027 年 1 月 12 日**起，所有 Gemini 4 模型的缓存写入按输入价的 1.25 倍计费，默认 5 分钟 TTL。
- **能力边界：** 进文本、图片、视频、音频和文档，出文本。不能生图、没有 Live API、没有音频输出。代码执行、computer use、文件搜索、function calling、结构化输出、URL 读取、Search/Maps grounding 都有。
- **工具得申报。** 不给任何工具声明、只靠系统提示让模型吐 JSON 调工具，可能返回 `MALFORMED_FUNCTION_CALL`；走原生 function calling 或结构化输出。

## 怎么调用

走 Poixe AI 的 OpenAI 兼容接口：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gemini-4-hydrogen","messages":[{"role":"user","content":"ping"}],"max_tokens":16}'
```

要走原生接口（比如需要 `thinkingLevel` 这类 Gemini 专有字段）：

```bash
curl "https://api.poixe.com/v1beta/models/gemini-4-hydrogen:generateContent" \
  -H "x-goog-api-key: $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -X POST \
  -d '{"contents":[{"parts":[{"text":"ping"}]}]}'
```

Anthropic 兼容客户端的 base URL 是 `https://api.poixe.com`，**不带** `/v1`。上生产前先确认 ID 还在：

```bash
curl -s https://api.poixe.com/v1/models | grep -o '"id":"gemini-4-hydrogen"'
```

## 参考来源

- [What's new in Gemini Hydrogen（Google AI Studio）](https://aistudio.google.com/docs/whats-new-gemini-4-hydrogen)——模型表、思考档位、迁移清单、反模式
- [Gemini Hydrogen 模型卡](https://aistudio.google.com/docs/models/gemini-4-hydrogen)——token 上限、能力、最近更新 2026 年 11 月
- [Gemini Developer API pricing](https://ai.google.dev/gemini-api/docs/pricing)——$1.50 / $7.50 / $0.075、免费层、2027-01-12 缓存写入变更
- [Gemini API 更新日志](https://ai.google.dev/gemini-api/docs/changelog)——2026-11-12 的 `gemini-4-hydrogen` 条目
- [Gemini API rate limits](https://aistudio.google.com/docs/rate-limits)——免费层与付费层速率上限
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)（188 个 ID）与价格表 `https://backend.poixe.com/api/tool/price_v2`，均于 2026-12-28 查询；[Poixe 价格页](https://poixe.com/pricing)
