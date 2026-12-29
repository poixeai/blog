---
title: "Gemini 视频生成 API 多少钱：Omni 1.2 Flash 720p 每秒约 $0.07，一条能用的片子要按 3 次算（2026）"
pubDatetime: 2026-12-29T01:16:00Z
modDatetime: 2026-12-29T01:16:00Z
description: "Veo 3.1 预览版在 2026 年 10 月 22 日关停后，Gemini API 的视频模型换成了 gemini-omni-1.2-flash。它按输出 token 计费：视频输出 $12/百万 token，720p 每秒 5,792 token。本文给出各分辨率的每秒价格表、算上重试后一条能用的片子要多少钱，以及会改账单的那几个参数。"
tags: [gemini, video-generation, api-pricing, google]
draft: false
ogImage: "../../../assets/images/blog/gemini-video-generation-api-price-cover.png"
---

![Google 官方 Gemini Omni 1.2 Flash 示例视频的一帧：日出时分的雾中森林](../../../assets/images/blog/gemini-video-generation-api-price-cover.png)

*Google Omni 文档里官方示例视频（`omni_misty_mountains_1080p.mp4`）的一帧。来源：Google。*

搜「Gemini 视频生成 API 价格」的人，看到的大多是「每秒 $0.07」。这个数只对应一种情况：720p、第一次生成、不重试。下面所有数字都来自 Google 官方定价页和 Omni 文档（2026-12-29 读取），再补上会改账单的那几个参数。

先说模型。Gemini API 里的 Veo 3.1 预览端点已于 **2026 年 10 月 22 日关停**，官方推荐的替代是 **`gemini-omni-1.2-flash`**；旧的 `gemini-omni-1.1-flash` 请求会被路由到 1.2，按 1.2 的价格计费。没有免费额度：定价表的免费档在输入和输出两栏都写着「Not available」。

## 官方价目表

| 项目 | 免费档 | 付费档（美元 / 百万 token） |
| --- | --- | --- |
| 输入（文本 / 图片 / 视频） | 不可用 | $1.50 |
| 输出——文本（含思考 token） | 不可用 | $9.00 |
| 输出——视频 | 不可用 | $12.00 |
| 用于改进 Google 产品 | 是 | 否 |

Google 不按秒卖，而是按输出 token 计费，再用各分辨率的固定换算率折回秒数。官方脚注给的换算率是：**720p 每秒 5,792 token**，360p 为 1,931，1080p（上采样）8,688，4K（上采样）17,376。

![Google AI Studio 文档：Gemini Omni 1.2 Flash 定价表，以及把每百万视频 token $12 折算成每秒约 $0.07 的脚注](../../../assets/images/blog/gemini-video-generation-api-price-2.png)

*Google AI Studio 的 Gemini Omni Flash 文档页上的定价表和脚注，2026-12-29 截图。来源：Google。*

## 每秒和每条的价格

token 数 × $12/百万：

| 分辨率 | 每秒 token | 每秒价格 | 8 秒 | 10 秒 | 15 秒 |
| --- | --- | --- | --- | --- | --- |
| 360p | 1,931 | $0.023 | $0.19 | $0.23 | $0.35 |
| 720p（默认） | 5,792 | $0.070 | $0.56 | $0.70 | $1.04 |
| 1080p（上采样） | 8,688 | $0.104 | $0.83 | $1.04 | $1.56 |
| 4K（上采样） | 17,376 | $0.209 | $1.67 | $2.09 | $3.13 |

两点值得注意。默认就是 **720p、10 秒**，所以一条默认请求的视频输出约 $0.70，而不是 $0.07。另外 1080p 和 4K 都是上采样输出：同样时长，token 单价是 720p 的 1.5 倍和 3 倍。

## 一条「能用的片子」多少钱

没人会交付第一条。按每条成片生成 3 次（1 条选中 + 2 条废片）算，输出成本直接乘 3：

| 设置 | 10 秒 × 3 次 | 15 秒 × 3 次 |
| --- | --- | --- |
| 360p | $0.70 | $1.04 |
| 720p | $2.09 | $3.13 |
| 1080p | $3.13 | $4.69 |
| 4K | $6.26 | $9.38 |

放大看一下：200 条成片、每条 10 秒 720p、每条试 3 次，等于生成 6,000 秒——约 3,475 万视频 token，光输出就要 **$417**，还没算输入 token。同样的工作量换 4K，大约是 $1,252。批量生成也没有折扣，这一页的视频输出没有 batch 价。

## 会改账单的几个参数

来自 Omni 文档（2026-12-29）：

- **分辨率。** `response_format.resolution` 可选 `360p`、`720p`（默认）、`1080p`、`4k`。用 360p 打草稿、定稿再出 720p，草稿成本只有 720p 的三分之一左右。
- **时长。** `duration` 接受 3 到 15 之间的整数秒，默认 10 秒；超过 15 秒会直接报 invalid argument。首尾帧插值和逐轮视频延长只支持 3–10 秒，延长总时长最多 30 秒。
- **参考素材。** 各时长档位合计最多 6 张参考图。11–15 秒的片子只能带 1 段不超过 3 秒的参考视频；3–10 秒最多 3 段。
- **输入 token 另算。** 文本、图片、视频输入按 $1.50/百万 token 计费。拿一段 15 秒的源视频做编辑，或者每次生成都塞 6 张参考图，都会在输出账单之外再加一笔。
- **怎么调。** Omni 走的是 Interactions API，不是老的 `generateContent`：

```python
from google import genai

client = genai.Client()
interaction = client.interactions.create(
    model="gemini-omni-1.2-flash",
    input="A marble rolling fast on a chain reaction style track, continuous smooth shot.",
)
```

返回里带 base64 的视频（`interaction.output_video.data`）；同一次交互模型也会输出文本，按 $9/百万 token 的文本输出价算。

## 流程里便宜的部分该放哪

视频本身按 Google 这个每秒 $0.07 是合理的，自己租卡很难更便宜。但视频旁边的那堆活——把一句话扩成镜头表、给每个镜头写提示词、给候选打标签打评分、20 次生成里保持角色描述一致——都是纯文本工作，按 $1.50 / $9.00 每百万 token 来跑就太贵了。

在 Poixe AI 上，同系列 Gemini 模型按平台 8.0 折计费：`gemini-helium` **输入 $1.20 / 输出 $6.00 每百万 token**（官方 $1.50 / $7.50），`gemini-4-neon` 为 $2.40 / $12.00，Nano Banana 图片生成同一个 Key 就能用，折后输入 $0.24/百万 token 起。说清楚一个前提：Poixe 的公开模型列表（2026-12-29 为 188 个）只有文本和图像模型，**没有视频生成模型**——上面的 Omni 调用仍然要用 Google 官方的 API Key、按美元计费。Poixe 替掉的是同一条流水线里的文本和图片部分，8.0 折、$5 起充。

## 参考来源

- [Gemini API 定价 — Gemini Omni 1.2 Flash](https://aistudio.google.com/docs/pricing#gemini-omni-1.2-flash)（2026-12-29 读取）
- [Gemini Omni Flash 模型页（上限、版本、定价脚注）](https://aistudio.google.com/docs/models/gemini-omni-flash)（2026-12-29 读取）
- [Generate and edit videos with Gemini Omni Flash](https://aistudio.google.com/docs/omni)（分辨率、时长、参考素材上限、Interactions API 示例）
- [Gemini API 弃用清单 — Veo 模型 2026-10-22 关停](https://aistudio.google.com/docs/deprecations#veo-models)
- [封面所用的官方示例视频](https://storage.googleapis.com/generativeai-downloads/videos/omni_misty_mountains_1080p.mp4)
- Poixe AI 价格表：`https://backend.poixe.com/api/tool/price_v2` 与 `https://api.poixe.com/v1/models`（2026-12-29 查询）
- [Poixe AI 价格页](https://poixe.com/pricing)
