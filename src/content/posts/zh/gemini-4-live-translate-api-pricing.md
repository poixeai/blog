---
title: "Gemini 4 Live Translate API 价格：一分钟 $0.0368、一小时 $2.21，还只能走 WebSocket（2026）"
pubDatetime: 2026-12-27T22:15:00Z
modDatetime: 2026-12-27T22:15:00Z
description: "Google 的 gemini-4-live-translate 按音频 token 计费：输入 $3.50/百万、输出 $21/百万，按每秒 25 token 折算约 $0.0368 一分钟、$2.21 一小时。免费额度、60 分钟会话上限、这个接口拒绝做的事，以及同一场会议纪要便宜 41 倍的走法。"
tags: [gemini, google, api-pricing, speech-translation]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-live-translate-api-pricing-cover.png"
---

![Google 官方为 Gemini 4 Live 和 Gemini 4 Live Translate 发布的公告头图](../../../assets/images/blog/gemini-4-live-translate-api-pricing-cover.png)

*Google 2026 年 12 月 2 日发布 Gemini 4 Live / Live Translate 时用的公告图。来源：blog.google。*

Google 的实时语音翻译模型叫 `gemini-4-live-translate`。它不像聊天模型那样按对话轮次报价，而是按音频秒数收费。2026-12-28 查 Google AI Studio 模型页：音频输入 **$3.50 / 百万 token**，音频输出 **$21.00 / 百万 token**，折算下来大约 **$0.0368 一分钟**、**$2.21 一小时**——比普通 Gemini 4 文本贵 5 倍，也是“录完再总结”那条路的 40 倍。

下面把账单、上限，还有这个接口干脆不做的事一次讲清楚。

## 一张表看懂

| 项目 | `gemini-4-live-translate` |
| :--- | :--- |
| 音频输入 | $3.50 / 百万 token，约 **$0.0053 / 分钟** |
| 音频输出 | $21.00 / 百万 token，约 **$0.0315 / 分钟** |
| 实际单价 | **约 $0.0368 / 分钟**，**$2.21 / 小时** |
| 免费层 | 免费，但 Google 可能用这些内容改进产品 |
| Token 上限 | 输入 16,384 / 输出 32,768 |
| 单次会话 | 最长 60 分钟（断开前约 50 秒服务端发 `GoAway`） |
| 空闲超时 | 120 秒，之后 WebSocket `1008` / HTTP `409 ABORTED` |
| 协议 | 只能走 Live API 的 WebSocket（`BidiGenerateContent`），只收音频 |
| 最近更新 | 2026 年 12 月 |

## $0.0368 是怎么算出来的

Google 把音频按固定 **每秒 25 token** 计费，进出都算。所以一分钟对话等于 1,500 个输入 token 加 1,500 个输出 token：

- 输入：1,500 ÷ 1,000,000 × $3.50 = **$0.00525**
- 输出：1,500 ÷ 1,000,000 × $21.00 = **$0.0315**
- 合计：**每分钟 $0.03675**

由此有两个结论。第一，**账单里 86% 是翻译回来的那段音频**，不是你说出去的录音，优化输入基本省不出钱。第二，100 万 token 只对应大约 **667 分钟**音频（11 小时），一条客服热线一周就能跑掉一百万。

| 通话时长 | 花费 |
| :--- | ---: |
| 1 分钟 | $0.037 |
| 10 分钟 | $0.37 |
| 30 分钟 | $1.10 |
| 60 分钟（上限） | $2.21 |

## 钱花在哪

按 12 月 2 日发布会口径，模型支持 **70 多种语言、4,900+ 语言对**，开口延迟 **不到 2 秒**（大约是 Gemini 3.5 Live Translate 的一半），自带 **2,000 多个预置音色**。默认会用即时音色复刻去模仿每个说话人的语气和语速，也可以在 `speechConfig` 里固定一个预置音色。回声处理也有加强，方便在音箱和眼镜上边听边翻。要注意：通过 Voices API（`POST /v1beta/voices`）创建的音色在这里不支持。

![Google 在 Big Bench Audio 上测的首字延迟对比图](../../../assets/images/blog/gemini-4-live-translate-api-pricing-2.webp)

*Google 在 Big Bench Audio 上的首字延迟（TTFA）对比：Gemini 4 Live (High) 0.39 秒，Gemini 3.8 Live 1.18 秒。这张图测的是语音模型，不是翻译；Live Translate 的官方说法是“2 秒内开口”。*

## 它明确不做的事

这是个很窄的流式接口，不是万能模型。按模型卡：

| 能力 | `gemini-4-live-translate` |
| :--- | :--- |
| `generateContent` / `streamGenerateContent` | **400**，不支持 |
| Interactions API | **400**，不支持 |
| Function calling / 工具 | 不支持 |
| 上下文缓存 | 不支持 |
| Google 搜索接地 | 不支持 |
| Thinking / 推理档位 | 不支持 |
| 结构化输出、代码执行、图像输出 | 不支持 |
| Batch / Flex / Priority | 不支持 |

也就是说，你没法在同一个会话里一边翻译一边调工具写纪要。翻译结果只能以文本和音频出来，其余的事得另发一次普通文本请求。

## 会咬人的几个上限

- **单会话 60 分钟。** 服务端会提前 50 秒发 `GoAway`，两小时的会就得分两段，中间有明显接缝。
- **客户端闲置 120 秒直接断**，回 `1008`（或 HTTP `409 ABORTED`），而且不带 `GoAway`。重连逻辑得按硬断处理，别指望优雅退出。
- **上下文窗口很短。** 16,384 输入 token 按每秒 25 token 算只有约 11 分钟音频，32,768 输出 token 约 22 分钟，都远低于 60 分钟的会话上限。长会话靠服务端裁历史，不是靠你重发上下文。
- **有免费层**，但免费层内容可能被 Google 用于改进产品。客户通话基本不能走免费层。

## 从 Gemini 3.5 Live Translate 迁移

改一个字符串：`gemini-3.5-live-translate-preview` → `gemini-4-live-translate`。Google 说 token 价格不变、Tier 2/Tier 3 的 TPM 上限提高，不用改代码。想固定音色的话，用 `GET /v1beta/voices?type=prebuilt` 取预置列表。

## 能走中转 API 吗？

目前不行。Live Translate 只接 WebSocket 音频会话，而 Poixe 这类中转网关转发的是 HTTP 聊天请求。2026-12-28 拉 Poixe 的 `GET /v1/models`，共 **188 个 ID**，没有一个是 `live` 系列。

Poixe 上真正能用的，是 Gemini 4 文本家族，在 `price_v2` 里按 8 折计费：

| 模型 ID | 折前价（输入 / 输出，每百万） | Poixe 8 折 |
| :--- | ---: | ---: |
| `gemini-4-carbon` | $4.00 / $20.00 | **$3.20 / $16.00** |
| `gemini-4-neon` | $3.00 / $15.00 | **$2.40 / $12.00** |
| `gemini-4-hydrogen` | $1.50 / $7.50 | **$1.20 / $6.00** |

算一笔账就很清楚。一场一小时会议，假设转写已在别处做完（约 15,000 输入 token），让 `gemini-4-neon` 输出结构化纪要（1,500 token）：15,000 ÷ 1,000,000 × $2.40 = $0.036，加上 1,500 ÷ 1,000,000 × $12 = $0.018，**一小时 $0.054**，比实时翻译的 $2.21 便宜 **41 倍**。这条路不是实时的、也不含语音转写费，但“先录再总结”的产品用它才是常态；实时模型留给真的有人在等翻译的场景。

## 几个坑

- **你买的是输出，而且比输入贵 6 倍。** $21/M 对 $3.50/M，翻译话一多账单就飙。
- **免费层不是白给。** 免费层音频可能进 Google 的训练；不想这样就只能上付费层。
- **同一个连接里没工具。** 想翻译完顺手查库写表，要多发一次文本请求，预算里得留出来。
- **两个时钟在走。** 60 分钟会话上限和约 11 分钟的输入窗口是两回事，通话中途撞上后者才会直接出垃圾输出。

## 参考来源

- Gemini API 模型页，Gemini 4 Live Translate（价格、上限、能力、迁移）：https://aistudio.google.com/docs/models/gemini-4-live-translate
- Gemini Developer API 定价页（Live Translate 一行、免费层、每秒 25 token 说明）：https://aistudio.google.com/docs/pricing
- Google 官方博客，Introducing Gemini 4 Live and Gemini 4 Live Translate（2026-12-02）：https://blog.google/innovation-and-ai/models-and-research/gemini-models/gemini-4-live-gemini-4-live-translate
- Gemini 4 Live 模型页（TTFA 图表、音色库、Proactive Video）：https://aistudio.google.com/docs/models/gemini-4-live
- Poixe：https://poixe.com/pricing · `GET https://api.poixe.com/v1/models`（2026-12-28，188 个 ID）· `https://backend.poixe.com/api/tool/price_v2`
