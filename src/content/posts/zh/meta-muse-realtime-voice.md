---
title: "Meta 上线 Muse Realtime Voice：按分钟卖 0.02 美元，对比 GPT-Live 与 Gemini Live 怎么收费"
pubDatetime: 2026-12-18T01:10:00Z
modDatetime: 2026-12-18T01:10:00Z
description: "12 月 17 日 Meta 在 Meta Model API 上线实时语音模型 Muse Realtime Voice：按连接时长每分钟 0.02 美元、沉默照算、没有待机价。会话限制、委托计费，以及与 OpenAI GPT-Live、Gemini Live 1 的每小时账。"
tags: [meta, voice-agents, realtime-api, api-pricing, gemini]
draft: false
ogImage: "../../../assets/images/blog/meta-muse-realtime-voice-cover.png"
---

![Meta Muse Realtime Voice 发布图](../../../assets/images/blog/meta-muse-realtime-voice-cover.png)

*Meta 的 Muse Realtime Voice 发布图（dev.meta.ai，2026 年 12 月 17 日）。*

12 月 17 日，Meta 把一个实时语音对话模型放上了自家的 Meta Model API：**Muse Realtime Voice**（模型 ID `muse-realtime-voice-1.0`），WebSocket 地址 `wss://api.meta.ai/v1/voice/realtime`，自己负责听和说，把真正的干活交给你的 Agent 或另一个模型。最抓眼的是价格：**每分钟 0.02 美元**，从握手到断开按秒计费。

这个价格对语音模型来说简单得少见，也容易误解——没人说话的时候照样在计费。下面把它到底怎么收钱、会话有哪些硬限制，以及和 OpenAI GPT-Live、Google Gemini Live 1 的账算清楚。

## Muse Realtime Voice 是什么

它是给已有 Agent 加的一层「嘴和耳朵」：对话轮次由它自己处理（200 多种音色，支持 11 种语言：英语、法语、德语、西班牙语、葡萄牙语、意大利语、普通话、日语、韩语、印地语、马来语）；遇到需要查询、推理或执行操作的请求，它就**委托**出去。

两种委托方式：

- **客户端委托**：语音模型把请求交给你自己的 Agent，你的工具、策略和工作流原样不动。
- **服务端委托**：把你的工具通过 Responses API 交给某个 Muse 模型，它干活的同时语音模型继续聊天。工具包括你应用里执行的 function 工具，以及 Muse 模型自己运行的 `web_search`。

握手时没有设置 `session.delegation` 就不会开启委托——这时它只能靠自己的知识回答，查不了任何东西。委托任务在后台跑，结果会在之后的轮次由语音模型用自己的话讲出来。双方的文字转录也会作为事件下发。

## 计费到底怎么算

| 项目 | 价格 |
|---|---|
| 会话时长 | 每分钟 0.02 美元，按秒计费，握手到断开 |
| 沉默时间 | 同价计费（没有待机价） |
| 服务端委托 | 按所选 Muse 模型的 Token 单价单独计费 |
| 联网搜索（服务端） | 每 1,000 次查询 2.50 美元 |
| Muse Voice Transcribe（离线转写） | 每小时音频 0.18 美元 |

连接一小时是 **1.20 美元**，10 分钟会话 0.20 美元。对比一下：Meta 自家转写模型一小时音频 0.18 美元——实时对话大约是同长度转写的 6.7 倍，这多出来的就是「实时聊」的溢价。

委托另算 Token，按所选 Muse 模型的标价：Muse Spark 每百万输入 1.25 美元、输出 4.25 美元；Muse Ember 1.1 是 0.07 / 0.35；Muse Wonder 是 4.00 / 20.00。一次 300K 输入 + 4K 输出的 Muse Spark 委托调用是 0.392 美元——跟长会话比不算多，跟短会话比就不便宜了。

## 上线前要知道的硬限制

对生产应用来说，这些限制比价格更要紧：

- **单会话 60 分钟**，然后服务端用 `1008` 关闭连接。
- **没有续传令牌**：超过一小时只能新开会话，把最近几轮或摘要放进 `session.preseeded_history`。
- **空闲掉线**：客户端约 2 分钟不发数据，连接会直接断开（没有 close 帧）。用户不说话时要发静音音频——反正都在计费。
- **只能实时音频**：如果发得比实时快很多（比如一次灌进整段录音），会话会被关闭。
- **握手限时 30 秒**。
- 上下文限制：`session.instructions` 16,384 Token，`session.delegation_instructions` 4,096，`session.preseeded_history` 8,192，单条文本 1,024。

## 和 GPT-Live、Gemini Live 对比

| 语音产品 | 计费方式 | 费率 | 连接 60 分钟 |
|---|---|---|---|
| Meta Muse Realtime Voice | 按会话秒数 | 0.02 美元/分钟（含沉默） | $1.20 |
| OpenAI GPT-Live 1.1 | 按秒，两档 | 活跃 0.05 美元/分钟，待机 0.02 美元/分钟 | 全活跃 $3.00，全待机 $1.20 |
| Google Gemini Live 1 | 按音频分钟（Token 费率） | 音频输入 0.005 + 音频输出 0.018 美元/分钟 | 约 $1.38 |

几点说明：OpenAI 的 GPT-Live 会话按秒计费，后端模型和工具的费用另算；它那条按 Token 计费的 GPT-Realtime 线（gpt-realtime-2.1，音频每百万输入 32 美元、输出 64 美元）是另一个产品。Gemini Live 1 按音频 Token 计费（每百万输入 3.00、输出 12.00 美元，Google 也折算成每分钟 0.005 和 0.018 美元），支持 70 多种语言、2,000+ 预置音色，还有免费层。Meta 这边是 200+ 音色、11 种语言，没有列出免费层。

真正有意思的差别不是标价，而是「计价形状」：OpenAI 待机比活跃便宜，Meta 一个价——用户说、Agent 说、没人说都一个价。一场 10 分钟、其中 3 分钟活跃的会话，GPT-Live 是 0.29 美元（3×0.05 + 7×0.02），Meta 的平价表还是 0.20 美元。话多的会话 Meta 更便宜，长时间安静挂着的会话 GPT-Live 更便宜；如果你的客户端能在对话结束后立刻关连接，Meta 这种简单计价反而是更省的默认值。

## 给语音层配一个「大脑」

Muse Realtime Voice 只负责对话，推理模型是另一笔钱、也是另一个选择。用客户端委托时模型由你来调，任何 OpenAI 兼容或 Responses 兼容的后端都能接。比如 Poixe AI 提供 Responses 接口 `https://api.poixe.com/v1/responses`（基址 `https://api.poixe.com/v1`），同时支持 Chat Completions、Anthropic Messages、Gemini Content 三种协议；截至 12 月 18 日有 185 个模型，统一 8 折。

一次 300K 输入 + 4K 输出的委托调用：

| 大脑 | 官方价 | Poixe 8 折 |
|---|---|---|
| Muse Spark（Meta 标价） | $0.392 | 未上架 |
| gpt-6-luna（长上下文档） | $0.063 | $0.050 |
| gemini-3.7-flash | $0.24 | $0.19 |

如实说明：Poixe AI 不转售实时语音，185 个模型都是文本和图片；语音那一分钟始终由 Meta 收费，中转只负责背后的思考。另外 Meta 定价页写明 Muse Wonder、Muse Spark 和 Muse Ember 1.1 没有长上下文溢价，委托成本好算。

最后是可用性：Meta Model API 并非所有地区都能访问。2026 年 12 月 18 日本网络访问时返回的是「Not available in your region」页面，上线前请先确认你部署所在地的覆盖和延迟。

## 参考来源

- Meta Model API — Speech to speech with Muse Realtime Voice（会话流程、限制、定价）：https://dev.meta.ai/docs/muse-realtime-voice
- Meta Model API — Pricing and rate limits（会话时长、Muse 模型 Token 价、搜索、转写）：https://dev.meta.ai/docs/pricing-rate-limits
- Meta — Introducing Muse Realtime Voice（2026 年 12 月 17 日）：https://dev.meta.ai/resources/blog/introducing-muse-realtime-voice
- Meta Model API 概览（模型 ID、端点）：https://dev.meta.ai/docs/overview
- OpenAI API 定价 — GPT-Live 每分钟费率与 GPT-Realtime 音频 Token 价：https://developers.openai.com/api/docs/pricing
- Google Gemini Developer API 定价 — Gemini Live 1 音频定价：https://ai.google.dev/gemini-api/docs/pricing
- Poixe 文档 — 计费逻辑（先算官方费用，再乘平台折扣）：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe 模型列表：https://api.poixe.com/v1/models（2026-12-18 实测 185 个）
