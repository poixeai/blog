---
title: "MOSS-Live 1.1 发布：全双工实时交互系统，无关语音误接话率 2%，API 限免到 12 月 21 日"
pubDatetime: 2026-12-18T15:10:00Z
modDatetime: 2026-12-18T15:10:00Z
description: "模思智能 12 月 14 日发布 MOSS-Live 1.1：新增待机模式、主动视觉、可调接话积极度，支持 14 种回复语言。官方评测表、WebSocket/WebRTC 接法，以及限免结束后的真实价格。"
tags: [moss, voice-ai, model-release]
draft: false
ogImage: "../../../assets/images/blog/moss-live-1-1-cover.png"
---

![MOSS-Live 官网产品页](../../../assets/images/blog/moss-live-1-1-cover.png)

*MOSS-Live 官网产品页（moss.cn/models/moss-live），2026-12-18 截图。*

12 月 14 日，上海的模思智能（MOSS AI）发布全双工实时交互系统 **MOSS-Live 1.1**。宣传点很直接：边听边说、随时能打断。在官方公布的评测图里，它对「无关语音误接话率」只报 **2.00%**，同一组对比的五款系统是 68%–88%。更实在的是，官方文档站顶部写着 11 月底上线的新版本正在限免，预计到 **12 月 21 日 15:00** 恢复计费。

这篇把 1.1 改了什么、官方数字怎么读、怎么接进去、限免之后多少钱一次说清。

## MOSS-Live 1.1 改了什么

1.0 已经能做实时视听理解和打断，1.1 明显在往「常驻在线设备」上靠：

| 新能力 | 说明 |
|---|---|
| **Standby 待机模式** | 对话暂停达到设定时长（可配 5–60 秒）后自动进入更便宜的语音/视频待机，保持会话连接，再开口即可唤醒，不用重开对话。默认关闭。 |
| **接话积极度可调** | 按场景选 eager / normal / cautious 三档反应风格 |
| **主动视觉交互** | 对摄像头或共享屏幕内容响应更快，可按画面规则主动提醒、巡检或解说 |
| **多人对话识别** | 判断多人场景中谁在被对话，决定回应、附和还是继续安静 |
| **14 种回复语言** | 可按会话指定，也可自动识别 |
| **新接口** | 以图搜图、会话历史管理、播报进度感知、应用主动播报 |

架构没变，还是前后台协同：前台交互模型负责实时视听理解和语音交流，后台模型负责复杂推理、工具调用和长任务，两者共享记忆、上下文和任务状态——后台跑任务时你可以继续聊，结果就绪后前台再择机告知。

## 评测数字：节奏类很强，不是全面第一

官方在 6 个公开评测集（FDB v1、v1.5、v2、v3，Big-Bench Audio、τ-Voice）共 36 项指标上，与 GPT Realtime 2.1、GPT-Live-1、豆包 SeedDuplex 和两款 Qwen Audio 3.0 做了对比。有媒体按同一批表格统计，MOSS-Live 在 36 项里拿到 14 项第一（含 2 项并列）、24 项前二。

![MOSS-Live 官方全双工能力评测图](../../../assets/images/blog/moss-live-1-1-chart.jpg)

*MOSS-Live 官方全双工能力评测图，来源：moss.cn/models/moss-live（2026-12-18 取得）。*

挑几行关键数据看：

| 指标 | MOSS-Live | GPT Realtime 2.1 | GPT-Live-1 | 豆包 SeedDuplex |
|---|---|---|---|---|
| FDB v1 停顿抢话率（不含附和）↓ | **1.44%** | 3.83% | 10.37% | 14.29% |
| FDB v1.5 无关语音误接话率 ↓ | **2.00%** | 72.00% | 68.00% | 75.00% |
| FDB v1.5 无关打断拒识率 ↑ | **68.00%** | 5.00% | 21.00% | 13.00% |
| FDB v3 工具调用成功率 ↑ | **51.00%** | 39.00% | 45.00% | **51.00%** |
| τ-Voice 多轮任务成功率 ↑ | 57.93% | 49.39% | **67.68%** | 17.38% |
| Big-Bench Audio 总体准确率 ↑ | 88.40% | 90.10% | 80.80% | **90.50%** |

有两个前提得说清楚：这些全是厂商自己公布的评测，没有给样本量和误差范围；而且短板在同一张表里也看得到——GPT-Live-1 多轮任务成功率 67.68% 仍高于 MOSS-Live 的 57.93%，Big-Bench Audio 总体准确率豆包 90.50% 更高。准确说法是：MOSS-Live 最擅长判断「什么时候该开口」，而不是每一项都领先。

## 怎么接：WebSocket 或 WebRTC

平台给了两条路，域名都是 `api.mosi.cn`：

- **WebSocket**（`wss://api.mosi.cn/v1/realtime?model=moss-live-1.1`）：服务端场景，支持语音 + 摄像头/屏幕共享。音频按 16 kHz、单声道、无文件头 PCM S16LE 以二进制帧实时发送；说完话要继续发静音帧，模型才能判断停顿。API Key 放在握手请求头 `Authorization: Bearer` 里。
- **WebRTC**（业务服务端调用 `POST /v1/realtime/rtc/grants` 申请短期凭证）：适合桌面 Chrome/Safari 网页语音通话，官方 `@mossai/mosslive` SDK 处理播放、打断和重连。摄像头/视频输入只支持 WebSocket。

模型 ID 是 `moss-live-1.1`（快照 `moss-live-1.1-2026-12-03`，旧的 `moss-live-1.0` 自动映射到 1.1）。限制：每个用户 WebSocket 和 WebRTC 合计最多 3 条并发连接，单次连接最长 60 分钟。

## 限免之后的价格

12 月 18 日看到的平台公告是限免至 **12 月 21 日 15:00**，期间实时会话和会话内 WebSearch 都计 ¥0。原价按分钟算：

| 项目 | 价格 |
|---|---|
| 活跃语音 | ¥0.25 / 分钟 |
| 活跃视频 | ¥0.40 / 分钟 |
| 语音待机 | ¥0.05 / 分钟 |
| 视频待机 | ¥0.08 / 分钟 |
| WebSearch | ¥0.02 / 次 |

待机按对应活跃价原价的 20% 计费，计时从服务端返回 `session_attached` 开始到 `session.close` 或连接结束。换句话说，新加的待机模式本质上是个省钱功能，对常在线硬件才是重点。

一个实际情况：MOSS-Live 不在 Poixe 的模型列表里——12 月 18 日核对 `api.poixe.com/v1/models`，没有 moss 或实时语音类条目——想试它得直接去 MOSS 平台注册。如果你的应用只需要文字这半边（规划、工具调用、总结），Poixe 这几个文本模型一个 Key 就能用，按官方价 8 折计费、$5 起充。

## 参考来源

- MOSS AI，[MOSS-Live 产品页](https://www.moss.cn/models/moss-live) 与 [MOSS-Live-1.1 模型文档](https://platform.moss.cn/docs/models/moss-live-1.1)（2026-12-18 查阅）
- MOSS API 文档，[实时音视频对话](https://platform.moss.cn/docs/scenarios/moss-live)（2026-12-18 查阅）
- MOSS AI 新闻稿，[MOSS-Live 1.1](https://www.globenewswire.com/news-release/2026/12/18/3424445/0/en/moss-ai-introduces-moss-live-1-1-with-faster-responses-to-visual-cues-and-customizable-turn-taking.html)（2026-12-18）
- OpenMOSS，[MOSS-Live 评测 README](https://github.com/OpenMOSS/MOSS-Live)（2026-12-18 查阅）
- Poixe AI，[`/v1/models`](https://api.poixe.com/v1/models) 与 [价格页](https://poixe.com/pricing)（2026-12-18 核对）
