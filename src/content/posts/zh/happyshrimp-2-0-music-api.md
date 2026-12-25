---
title: "阿里快乐虾米 HappyShrimp 2.0 发布：一首 ¥0.2，最长 10 分钟，改一句歌词不用重生成整首（2026）"
pubDatetime: 2026-12-25T17:20:00Z
modDatetime: 2026-12-25T17:20:00Z
description: "阿里巴巴 2026 年 12 月 25 日发布 HappyShrimp 2.0（快乐虾米）：能克隆唱法与口音的人声模仿、最多 3 段参考音频融合、歌词和旋律秒级局部编辑、单曲最长 10 分钟。API 已在千问 AI 平台上线，模型 ID happyshrimp-2.0，无参考音频 ¥0.2/首，有参考音频 ¥0.4/首，200 RPM，无免费额度。"
tags: [alibaba, happyshrimp, music-generation, api, pricing]
draft: false
ogImage: "../../../assets/images/blog/happyshrimp-2-0-music-api-cover.png"
---

![千问 AI 平台上的 HappyShrimp-2.0 模型页，定价一栏写着无参考音频 ¥0.2/首、有参考音频 ¥0.4/首](../../../assets/images/blog/happyshrimp-2-0-music-api-cover.png)

*千问 AI 平台的官方模型页：音乐生成（无参考音频）¥0.2/首，有参考音频 ¥0.4/首，RPM 200，且明确写着「该模型无免费试用权益」。截图时间 2026-12-25。*

阿里巴巴 **12 月 25 日** 发布音乐生成模型 **HappyShrimp 2.0**（中文名快乐虾米），同时上线 PC 网页端、安卓 App，并且这次把 API 也开了——挂在千问 AI 平台上按首收费。它的卖点不是「一句话出一首歌」，而是「整首歌都还行，就那一句我想改」。

## 2.0 到底改了什么

| 能力 | 具体是什么 |
|---|---|
| **人声模仿** | 不只是复刻音色，还抓唱法、咬字习惯、地域口音；支持双音色对唱，用自然语言指定谁唱主歌、谁接副歌、哪里和声 |
| **全能参考（最多 3 段）** | 分别指定每段参考音频里要保留的元素——旋律、人声、曲风、动机、采样、节奏、配器，再融合成新歌 |
| **精细化编辑** | 改指定那句歌词或那段旋律，精确到秒，其余音色、编曲、结构不动，不用重生成整首 |
| **长曲** | 单次最长 **10 分钟**，可以分段规划（前奏多长、用什么乐器、人声哪里进、哪里升调、结尾渐弱） |

这些能力在[千问 AI 平台的模型页](https://www.qianwenai.com/models/happyshrimp-2.0)上都有对应描述：文生音乐 + 参考生音乐、最多融合 3 条参考音频、最长 10 分钟、支持指定片段歌词和旋律的秒级编辑——所以这是厂商自己的口径，不是我照着 demo 猜的。

![HappyShrimp 2.0 发布海报：精准音色模仿、全能参考创作、单曲最长 10 分钟](../../../assets/images/blog/happyshrimp-2-0-music-api-2.jpg)

*阿里 HappyShrimp 2.0 的发布海报，来自 IT之家（2026-12-25）。*

## API：一首 ¥0.2，带参考音频 ¥0.4

模型页给出的信息很干脆，模型 ID `happyshrimp-2.0`，部署区域中国内地（cn-beijing）：

- **音乐生成（无参考音频）：¥0.2/首**
- **音乐生成（有参考音频）：¥0.4/首**
- **RPM 200**，输入文本 + 音频，输出音频 + 文本
- **无免费试用额度**（页面明确写「该模型无免费试用权益」）
- 页面更新时间 **2026-12-25**

因为是**按首**计费而不是按秒，3 分钟和 10 分钟一个价，都是 ¥0.2。调用是异步的：端点为 `https://cn-beijing.maas.qianwenaiapi.com/api/v1/services/aigc/music-generation/music-synthesis`，请求头带 `Authorization: Bearer <DASHSCOPE_API_KEY>` 和 `X-DashScope-Async: enable`，拿返回的 task id 去轮询结果——这是阿里系生成模型通用的 DashScope 异步模式。请求体建议直接点模型页的「调用 API」按钮生成；另有第三方报道称并发 5 路、异步队列 500 个任务，批量跑之前建议自己先压一遍确认。

## 三个要注意的地方

**没有公开评测。** 发布当天没有第三方盲听测试或 Elo 排名，所有音质说法都来自阿里。如果要拿它做产品，最稳的办法是同一批提示词在两个模型上各跑十首，自己听。

**人声克隆是版权问题，不只是功能。** 官方材料主打「复制某位歌手的唱法和口音」，但克隆知名歌手的声音恰恰是国内著作权和人格权纠纷的高发区；安全用法是自己录的声音，或者拿到了授权的参考音频。

**它还没进通用中转网关。** 音乐模型和聊天模型是两类。2026-12-25 查 Poixe AI 的实时模型列表是 188 个 ID，全是文本/多模态，没有音乐模型——所以现在 HappyShrimp 只能走阿里自己的 key。歌词、提示词、歌曲文案这些文本环节，[Poixe AI](https://poixe.com/pricing) 一把 key 覆盖 188 个模型、官方价 8 折、$5 起充，端点是 `https://api.poixe.com/v1`。

## 适合谁

做短剧、Vlog、播客转场配乐的人，最痛的是「改一句要重生成一整首」。¥0.2 一首加上秒级局部编辑，是目前最省的方案——省钱的地方不在单价，而在不用为了改一句歌词把整首重跑一遍。想做音乐产品的团队，值得关注的是那个异步 API：200 RPM 加 500 个异步任务队列，明显是给批量背景音乐准备的，而不是给人试听 demo 用的。

HappyShrimp 2.0 已在 happyshrimp.cn、安卓端上线，发布当天同步接入了鲸锐 AI、万镜一刻、updream、MVLAND、跳跃视界、Tunee 等平台。

## 参考来源

- 千问 AI 平台 — HappyShrimp-2.0 模型页（能力说明、¥0.2/¥0.4 每首、RPM 200、无免费额度、更新时间 2026-12-25）：https://www.qianwenai.com/models/happyshrimp-2.0 — 2026-12-25 截图与 HTML 核对
- IT之家 — 阿里快乐虾米 HappyShrimp 2.0 音乐模型发布，可对音色、旋律、歌词进行精细化编辑与组合（2026-12-25 16:52）：https://www.ithome.com/1/047/576.htm
- AICoder News — Alibaba releases HappyShrimp 2.0 with 10-minute tracks and DashScope API at 0.2 RMB/song（2026-12-25）：https://aicoder.com/news/news-20261225-alibaba-happyshrimp-2-0-music-model-api
- Poixe AI 模型列表，2026-12-25 查询：`GET https://api.poixe.com/v1/models` → 188 个 id，无音乐生成模型
- Poixe AI 定价：https://poixe.com/pricing
