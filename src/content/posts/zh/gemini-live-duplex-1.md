---
title: "Gemini Live Duplex 1 发布：边看边听边说的全双工模型，$0.09/分钟（2026）"
pubDatetime: 2026-12-17T06:00:00Z
modDatetime: 2026-12-17T06:00:00Z
description: "Google 12 月 16 日发布 Gemini Live 1 与 Gemini Live Duplex 1：后者能同时看、听、说，走 v1beta 的 Live Interactions API，按会话时长计费——纯音频 $0.09/分钟，通话 10 分钟 $0.90。"
tags: [gemini, google, model-release, pricing]
draft: false
ogImage: "../../../assets/images/blog/gemini-live-duplex-1-cover.png"
---

![Gemini Live 1 与 Gemini Live Duplex 1 官方发布图](../../../assets/images/blog/gemini-live-duplex-1-cover.png)

*Google 官方发布图：Gemini Live 1 与 Gemini Live Duplex 1，2026 年 12 月 16 日。来源：blog.google。*

Google 的 Gemini Live 系列在 **2026 年 12 月 16 日**拆成两个模型：**Gemini Live 1** 接替原来的生产级实时语音模型；**Gemini Live Duplex 1** 是 Google 第一个全双工（full-duplex）模型——能通过摄像头看、能听、能说，三件事同时进行，不用等你讲完轮到自己才开口。两个模型都能在 Google AI Studio 里试，都有免费档，而且计费方式跟普通文本模型完全不一样。

下面说清楚改了什么、Google 测出了什么、以及聊一分钟到底花多少钱。

## Gemini Live Duplex 1 是什么

这里的「全双工」是字面意思：模型说话的时候也在听，你给它看什么它当场反应，插话也自然。Google 说它建立在 Gemini 4 Live 的基础上，声音更暖更自然，实时视频和屏幕理解也做了升级。

- **语言**：主要针对英语优化，支持 2,000+ 预设音色。
- **接入**：`gemini-live-duplex-1`，以 `v1beta` 发布，走 **Live Interactions API**（WebRTC 与 WebSocket），AI Studio 可直接试，支持异步工具调用与 Google 搜索接地。
- **会话限制**：空闲或断开的会话会在 60 秒 `session_idle_timeout` 后自动结束；Google 明确说它不适合常开常驻的应用。

## Gemini Live 1：生产档

Gemini Live 1（`gemini-live-1`）覆盖 **70+ 种语言**、2,000+ 音色，同样走 Live Interactions API，也兼容 `BidiGenerateContent` 接口，并且已经接手手机 Gemini App 里的 Gemini Live。Google 给的招牌数字是：**Tau-Bench 3.0 Voice 任务完成率从上一代的 79.2% 提到 88.0%**。文档还特别提到，它在执行多步函数调用时旁白更顺、不会反复说「我帮你查一下」，多语言任务完成率也更强。

## Google 公布的跑分

Google 称 Gemini Live Duplex 1 在 **Artificial Analysis 语音对话指数（Speech-to-Speech Index）上首发第一**，Gemini Live 1 升到第三；两个模型在 Hume 的 Real-World VoiceEQ 榜上也领先。同时 Google 推出了 **LiveAV-Bench**，专门测实时音视频对话：一边推流视频，一边看模型的轮次衔接、打断处理、实时视觉问答和抗幻觉。

![Full-Duplex-Bench v1.5 图表：Gemini Live Duplex 1 为 88.4%，GPT-Live-1 为 80.1%](../../../assets/images/blog/gemini-live-duplex-1-2.webp)

*Google 的 Full-Duplex-Bench v1.5 图：Gemini Live Duplex 1（Medium）88.4%，GPT-Live-1 80.1%，四项任务平均分。厂商自报数据。来源：blog.google。*

以上都属于厂商自报，评测方法链接在 Google 的公告原文里。

## 价格：两套完全不同的表

Gemini Live 1 还是按 token 计费，音频和视频折算成每分钟价格：

| Gemini Live 1（付费档） | 每百万 token | 折算每分钟 |
|---|---|---|
| 输入 · 文本 | $0.75 | — |
| 输入 · 音频 | $3.00 | $0.005 |
| 输入 · 视频（1 FPS） | $1.00 | 约 $0.015 |
| 输出 · 文本 | $4.50 | — |
| 输出 · 音频 | $12.00 | $0.018 |
| 缓存输入 · 文本 / 音频 / 视频 | $0.0375 / $0.15 / $0.05 | — |

Gemini Live Duplex 1 的会话部分干脆不用 token，改按**会话时长按秒计费**：

| Gemini Live Duplex 1（付费档） | 价格 |
|---|---|
| 会话时长 · 纯音频 | $0.09/分钟（$5.40/小时） |
| 会话时长 · 音频 + 1 FPS 视频 | $0.105/分钟（$6.30/小时） |
| 会话时长 · 待机 | $0.02/分钟（即将上线） |
| 思考输入（文本） | $1.50 / 百万 token |
| 思考输出（含思考过程和函数调用） | $7.50 / 百万 token |
| 缓存思考输入 | $0.075 / 百万 token |

两套表同时跑：会话从连上到断开一直在计费，**没人说话也算**；后台推理和工具调用再按文本 token 另算。Google 给的例子：纯音频通话 10 分钟，会话费 **$0.90**，再加上思考 token。WebRTC 会话如果一句话没说就结束，收 15 秒最低消费；WebSocket 按整秒实算；建立失败不收费。

两个模型都有**免费档**，但免费档的内容 Google 可能用于改进产品；也都支持隐式上下文缓存，缓存输入打 95% 折扣。

## 中转站能调吗

目前不能。聚合网关转发的是 HTTP 聊天请求，而 Gemini Live 跑在实时 WebRTC/WebSocket 会话上。**2026-12-17** 查 Poixe AI 的模型列表共 **186 个模型**，其中没有 `gemini-live-1`，也没有 `gemini-live-duplex-1`——实时语音会话得直接走 Google AI Studio 或 Gemini API。文本模型如 Gemini 4 Carbon、Neon 照常在中转上可调。

## TL;DR

| 问题 | 答案 |
|---|---|
| 发布时间 | 2026 年 12 月 16 日 |
| 模型 ID | `gemini-live-duplex-1`（v1beta）、`gemini-live-1` |
| Duplex 怎么计费 | 音频 $0.09/分钟，音频+视频 $0.105/分钟，按秒 |
| Live 1 怎么计费 | 文本 $0.75 / $4.50 每百万；音频输入输出 $0.005 / $0.018 每分钟 |
| 中转站能调吗 | 不能，2026-12-17 Poixe 186 个模型里没有 |

## 参考来源

- Google 官方公告：Gemini Live 1 and Gemini Live Duplex 1（2026-12-16）：https://blog.google/innovation-and-ai/models-and-research/gemini-models/gemini-live-duplex-1/
- Gemini Developer API 价格页（Live 1 与 Live Duplex 1 单价、免费档、计费示例）：https://ai.google.dev/gemini-api/docs/pricing
- Live Interactions API 文档：https://aistudio.google.com/docs/live-api/live-interactions
- Gemini Live 1 模型页：https://aistudio.google.com/docs/models/gemini-live-1
- Artificial Analysis 语音对话指数：https://artificialanalysis.ai/speech-to-speech
- Poixe AI 模型列表（186 个，2026-12-17 实测）：https://api.poixe.com/v1/models
