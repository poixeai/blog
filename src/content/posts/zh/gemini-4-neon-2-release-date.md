---
title: "Gemini 4 Neon 2 什么时候出：配额里泄漏的 ID、各端点实测 400，现在该用哪个（2026）"
pubDatetime: 2026-12-27T23:20:00Z
modDatetime: 2026-12-27T23:20:00Z
description: "gemini-4-neon-2-qcd 12 月 18 日出现在 Vertex AI 配额里、23 日被报道。Google 没发布 Neon 2，AI Studio 的模型页和定价页只有 gemini-4-neon，Poixe 对 gemini-4-neon-2 两个端点都回 400 unknown。这个命名透露了什么，以及现在该用哪个模型（含 8.0 折价格）。"
tags: [gemini, api-release, api-pricing, google]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-neon-2-release-date-cover.png"
---

![Google AI Studio 的 Models 页（2026-12-28）：Gemini 4 首屏三张卡是 Gemini Carbon（gemini-4-carbon）、Gemini Neon（gemini-4-neon）、Gemini Helium（gemini-helium），没有 Neon 2](../../../assets/images/blog/gemini-4-neon-2-release-date-cover.png)

*2026-12-28 截的 Google AI Studio Models 页：Gemini 4 三张卡，没有 Neon 2。*

"Gemini 4 Neon 2 release date" 这周开始出现在 Google 自动补全里，源头只是一个字符串：`gemini-4-neon-2-qcd`。它 **2026 年 12 月 18 日**出现在 Vertex AI 的配额列表里，**12 月 23 日**被追踪模型目录变动的账号报道出来。后面没有模型卡、没有价格、没有跑分，也没有 Google 的公告。下面只写能核实的东西、今早实测拿到的返回，以及现在该跑哪个。

## 一条一条对

| 说法 | 2026-12-28 的状态 |
|---|---|
| `gemini-4-neon-2-qcd` 出现在 Vertex AI 配额里 | 第三方报道（12-18 发现，12-23 发文），Google 未确认 |
| Google 发布了 Gemini 4 Neon 2 | 没有。Gemini API changelog、模型页、定价页都没有 |
| 有发布日期 | 没有。节假日上线的说法来自帖子，不是 Google |
| 有价格或上下文参数 | 没有 |
| Gemini App 里出现 "Neon 2 Early Access" | 一张来路不明的截图 |
| `gemini-4-neon-2` 能调通 | **不能**——400 unknown model，下面有实测 |

配额表里的一行是管理记录：它可能是待发布模型的容量预占、小范围预览，或者一个随时会被改名的内部标签。它不是一个你能调的模型。

## Google 自己的页面现在列着什么

12 月 28 日，Google AI Studio 的 Models 页首屏给 Gemini 4 三张卡：**Gemini Carbon**（`gemini-4-carbon`）、**Gemini Neon**（`gemini-4-neon`）、**Gemini Helium**（`gemini-helium`）。完整的 Gemini 4 表格里还有 Hydrogen（`gemini-4-hydrogen`）、Argon（`gemini-4-argon`，已标 Deprecated）、Live（`gemini-4-live`）和 Live Translate（`gemini-4-live-translate`）。定价页列的是 Carbon、Neon、Helium、Hydrogen。哪里都没有 Neon 2。

命名规律是另一个线索。Gemini 4 用元素名、不带版本号，Helium 的 code 干脆省掉 4（是 `gemini-helium`，不是 `gemini-4-helium`）。前面加个 `-2` 再跟 `-qcd` 是全新写法，更像 Neon 的一个重训快照或内部修订，而不是新档位。

## 中转实测：200、503、超时、400

2026-12-28 07:04–07:06 CST 向 api.poixe.com 发请求：

| 模型字符串 | 端点 | 结果 |
|---|---|---|
| `gemini-4-neon-2` | `POST /v1/chat/completions` | **400** "The model you requested is unknown" |
| `gemini-4-neon-2-qcd` | `POST /v1/chat/completions` | **400** unknown |
| `gemini-4-neon-2` | `POST /v1beta/models/…:generateContent` | **400** unknown |
| `gemini-4-neon` | 两个端点 | **200** |
| `gemini-4-carbon` | chat completions | **200** |
| `gemini-4-hydrogen` | chat completions | **503** model_overloaded |
| `gemini-helium` | chat completions | 70 秒内无返回 |

`GET /v1/models` 返回 **188 个 ID**，Neon 家族只有 `gemini-4-neon`。不是中转藏了个新名字，是 Google 还没上线，中转自然没法提供。

## 现在该用哪个，多少钱

官方牌价 vs Poixe 标准 8.0 折（2026-12-28 核）：

| 模型 | 官方 输入 / 输出 | 官方缓存读 | Poixe 8.0 折 |
|---|---|---|---|
| `gemini-4-carbon` | $4.00 / $20.00 | $0.20 | **$3.20 / $16.00**（缓存 $0.16） |
| `gemini-4-neon` | $3.00 / $15.00 | $0.15 | **$2.40 / $12.00**（缓存 $0.12） |
| `gemini-helium` | $1.50 / $7.50 | $0.075 | **$1.20 / $6.00**（缓存 $0.06） |
| `gemini-4-hydrogen` | $1.50 / $7.50 | $0.075 | **$1.20 / $6.00**（缓存 $0.06） |

比"少了一个模型"更值得记的两件事：**Helium 和 Hydrogen 在 Google 免费层是免费的**，Carbon 和 Neon 免费层完全不可用；这四个模型都只有隐式缓存，不能自己建显式缓存。另外 **2027 年 1 月 12 日**起 Gemini 4 的缓存写入按基础输入价 1.25 倍计费，默认 5 分钟 TTL 换 95% 的读取折扣（可以提前 opt out）。

一个 5 万 token 的提示词 + 2 千 token 的回答，按 8.0 折算：Carbon **$0.192**，Neon **$0.144**，Helium 或 Hydrogen **$0.072**。Helium 是当前在列的正牌 Gemini 4，带 100 万上下文和可配置思考档位，等待期用它更省——而不是去试那个泄漏的 ID。

## 想在新模型上线当天就跟上

1. **别把未发布的 ID 写死。** 模型名放配置里，留一个 fallback，就跟对待任何 preview 一样。
2. **盯三个页面，别盯时间线：** [Gemini API changelog](https://aistudio.google.com/docs/changelog)、[Models 页](https://aistudio.google.com/docs/models)、[定价页](https://aistudio.google.com/docs/pricing)。新模型先出现在这里，再出现在媒体上。
3. **别信 Neon 2 的跑分图。** 未发布模型没有公开成绩；传闻背后只有一行配额记录，没有模型卡、价格或评测表。
4. **现在就把 1 月 12 日的缓存改动算进预算**，它适用于你接下来选的任何 Gemini 4 模型——包括那天之后才上线的 Neon 2。
5. **Argon 已经被标 Deprecated。** 还在用 `gemini-4-argon` 的，迁移目标是 Carbon，不是传闻里的继任者。

## 参考来源

- Google AI Studio，Models 页——Gemini 4 卡片（Carbon、Neon、Helium），完整表含 Hydrogen、Argon（Deprecated）、Live、Live Translate（2026-12-28 读）：https://aistudio.google.com/docs/models
- Google AI Studio，Gemini Developer API 定价——Carbon $4/$20、Neon $3/$15、Helium 与 Hydrogen $1.50/$7.50、缓存价、免费层可用性、2027-01-12 缓存写入改动（2026-12-28 读）：https://aistudio.google.com/docs/pricing
- Gemini Neon 模型页 `gemini-4-neon`（2026-12-28 读）：https://aistudio.google.com/docs/models/gemini-4-neon
- 第三方关于 `gemini-4-neon-2-qcd` 的泄漏报道：https://shattered.io/gemini-4-neon-2-leak-one-quota-entry-zero-confirmations-dec-23/ 与 https://pasqualepillitteri.it/en/news/45772/gemini-4-neon-2-leak-model-id-shows-up
- Poixe AI 实时模型列表（188 个 ID）与价格表，2026-12-28 实测：https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing
