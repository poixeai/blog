---
title: "Gemini API 免费额度 2026：哪些 Gemini 4 模型免费、限流多少，什么时候用中转 Key 更划算"
pubDatetime: 2026-12-18T02:00:00Z
modDatetime: 2026-12-18T02:00:00Z
description: "Gemini 4 Hydrogen、Live 系列和 Transcribe 在 Gemini API 免费层仍免费，Carbon、Neon、Nano Banana 3 和 Lyria 4 不在免费层。整理官方公布的免费层限流、消费上限，以及同一批模型走中转 8 折的价格表。"
tags: [gemini, api-pricing, free-tier, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gemini-api-free-tier-2026-cover.png"
---

![Google AI Studio 的 Gemini Developer API 价格页，显示 Free / Paid / Enterprise 三档](../../../assets/images/blog/gemini-api-free-tier-2026-cover.png)

*Google AI Studio 价格页（2026 年 12 月 18 日截图）：免费层还在，但覆盖的模型比以前少多了。*

2026 年 12 月，Gemini API 仍然有免费层——只是不再是「全家桶」了。Google 价格页上，**Gemini 4 Hydrogen、Live 语音系列、Transcribe 系列标着「Free of charge」**，而**Gemini 4 Carbon 和 Gemini 4 Neon 明确写着「免费层不可用」**，Nano Banana 3、Lyria 4 这类图像/音乐模型直接标注「Not supported」。

下面把免费层到底给什么、官方公布的限流数字，以及什么时候改用中转 Key 更便宜，一次说清。

## 哪些 Gemini 模型还在免费层

出自 Gemini Developer API 价格页（Standard 档，单位 USD / 百万 Token，2026 年 12 月 18 日核对）：

| 模型 | 免费层 | 付费层 |
|---|---|---|
| Gemini 4 Carbon | 不可用 | 输入 $4.00 / 输出 $20.00，缓存 $0.20 |
| Gemini 4 Neon | 不可用 | $3.00 / $15.00，缓存 $0.15 |
| Gemini 4 Hydrogen | 免费 | $1.50 / $7.50，缓存 $0.075 |
| Gemini 3.8 Flash | 免费 | 2026-12-31 前 $0.75 / $3.75；2027-01-01 起 $1.50 / $7.50 |
| Gemini 3.5 Flash-Lite | 免费 | $0.30 / $2.50 |
| Gemini Live 1 | 免费 | 文本 $0.75 / $4.50；音频 $3.00 / $12.00 每百万（或每分钟 $0.005 / $0.018） |
| Gemini Live Duplex 1 | 免费 | 音频 $0.09/分钟，音频+视频（1 FPS）$0.105/分钟 |
| Gemini Transcribe 1 | 免费 | $1.25 / $7.50 每百万音频 Token |
| Nano Banana 3（图像） | 不支持 | 仅付费 |
| Lyria 4（音乐） | 不支持 | 仅付费 |

两个值得注意的点：旗舰推理档（Carbon、Neon）只在付费层，免费层基本是 Flash/Hydrogen 这一档；另外 3.8 Flash 和 3.6 Flash 从 2027 年 1 月 1 日起价格翻倍，现在的 $0.75 / $3.75 是月底到期的优惠价。

## 「免费」的代价写在哪

Google 免费层的卡片列了四条：模型受限、输入输出 Token 免费、可用 AI Studio，以及**「Content used to improve our products」**。具体到每个模型的表格也重复同一个标记：免费层「Used to improve our products: Yes」，付费层「No」。

这就是免费层真正的价格。周末小项目无所谓；涉及客户代码、客服对话或任何 NDA 内容，一般都会卡在这一行。另外 Gemini 3.x Flash 的 Google 搜索联网（Grounding with Google Search）在免费层也标着「Not available」。

## 官方公布的免费层限流

限流看三个维度：每分钟请求数（RPM）、每分钟输入 Token 数（TPM）、每天请求数（RPD），并且**按项目计，不按 API Key 计**。RPD 每天太平洋时间零点重置，预览版/实验版模型的限制更紧。

![Google AI Studio 限流说明页：三种计量方式与消费上限表](../../../assets/images/blog/gemini-api-free-tier-2026-2.png)

*限流页解释了三种计量和消费上限；标准文本模型的实时配额要在 AI Studio 仪表盘里看。截图 2026-12-18。*

官网页面上写明的免费层数字：

| 模型 | 免费层 |
|---|---|
| Gemini Live 1 | 5 RPM、65,000 TPM、每天 20 次；并发 5 路 |
| Gemini Live Duplex 1 | 并发 1 路、5 RPM、65,000 TPM、每天 5 次 |
| Gemini Transcribe 1 | 30 RPM、100,000 TPM、每天 300 次 |
| Gemini Transcribe Live 1 | 50,000 TPM |
| Gemini 4 Live | 65,000 TPM |
| Gemini Decision 2 | 200 RPM、50,000 TPM、每天 10,000 次 |
| Nano Banana 3、Lyria 4 | 不支持 |

Live 一天 20 次、Duplex 一天 5 次，这是演示额度，不是生产额度。标准文本模型的具体数字，Google 现在不再写在文档表里，只让你去 AI Studio 的限流仪表盘看。

付费账户还多一层**按消费算的限流**（滚动 10 分钟窗口）：Tier 1 每 10 分钟 $10，Tier 2/3 每 10 分钟 $200，免费账户标 N/A。撞上任何一条就返回 `429 RESOURCE_EXHAUSTED`。等级按预充值解锁：Tier 1 绑定账单并充 $5，Tier 2 累计 $100，Tier 3 累计 $1,000。

## 同一批模型走中转：8 折

Poixe AI 用官方同样的模型 ID 转售 Gemini（`gemini-4-hydrogen`、`gemini-4-neon`、`gemini-3.8-flash`、`gemini-3.5-flash-lite`、`gemini-2.5-flash` 等），统一 base 为 `https://api.poixe.com/v1`，2000 档充值享官方价 8 折。按每百万 Token 对比（Poixe 价格数据 2026-12-18 核对）：

| 模型 | 官方 输入 / 输出 | Poixe 8 折 |
|---|---|---|
| gemini-4-hydrogen | $1.50 / $7.50 | $1.20 / $6.00 |
| gemini-4-neon | $3.00 / $15.00 | $2.40 / $12.00 |
| gemini-3.8-flash | $0.75 / $3.75 | $0.60 / $3.00 |
| gemini-3.5-flash-lite | $0.30 / $2.50 | $0.24 / $2.00 |
| gemini-2.5-flash | $0.30 / $2.50 | $0.24 / $2.00 |

Gemini 4 Hydrogen 的缓存输入官方价 $0.075，8 折约 $0.06。起步最低充 $5，约等于 500 万 Hydrogen 输入 Token（或 550 万 3.5 Flash-Lite 输入 Token）；同一把 Key 能用 185 个模型（2026-12-18 核对），不用为了一个模型单独开 Google 账单。别把两件事混在一起：Poixe 自己的免费模型清单（2026-12-17 为 106 个）和 Google 免费层有重叠，但不是同一批。

## 什么情况继续用免费层

- 原型、脚本、课程项目、一天语音不到 20 次的机器人：留在免费层。
- 要用 Gemini 4 Neon / Carbon、Nano Banana 3、Lyria 4，或 Live 并发超过 5 路，或要给 Flash 模型开 Google 搜索联网：免费层做不了。
- 客户数据、代码、文档不希望被服务商拿去训练：走付费，直连或中转都行。
- 所在地区不方便开 Google Cloud 账单，或者想一把 Key 同时调 Gemini、Claude、GPT：中转更省事。

切换就两行：base 改成 `https://api.poixe.com/v1`，模型选 `gemini-4-hydrogen`，请求体不用动——Chat Completions、Responses、Anthropic Messages、Gemini Content 四种协议都支持。

## 参考来源

- Google AI Studio — Gemini Developer API pricing（免费层、各模型单价、2027 年 1 月涨价）：https://ai.google.dev/gemini-api/docs/pricing
- Google AI Studio — Rate limits（三种计量、按项目计、消费上限、使用等级）：https://ai.google.dev/gemini-api/docs/rate-limits
- Poixe 文档 — 计费说明（先官方价，再平台折扣）：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe 模型列表：https://api.poixe.com/v1/models（2026-12-18 为 185 个）
- Poixe 价格数据：https://backend.poixe.com/api/tool/price_v2（gemini/default，2026-12-18 核对）
- Poixe 免费模型页：https://poixe.com/products/free（2026-12-17 为 106 个）
