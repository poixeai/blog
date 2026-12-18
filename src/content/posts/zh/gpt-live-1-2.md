---
title: "GPT-Live 1.2 发布：ChatGPT 语音能实时看摄像头了，API 每分钟 $0.05（2026 年 12 月）"
pubDatetime: 2026-12-18T18:20:00Z
modDatetime: 2026-12-18T18:20:00Z
description: "OpenAI 发布 GPT-Live-1.2：全双工视频，边听边说边看你手机摄像头。Plus/Pro/Business/Enterprise 默认，Free/Go 用 GPT-Live-1.2 Quip；API 模型 gpt-live-1.2 走 v1/live/sessions，$0.05/分钟，开视频 $0.07/分钟。"
tags: [openai, gpt-live, voice-api, news]
draft: false
ogImage: "../../../assets/images/blog/gpt-live-1-2-cover.jpg"
---

![ChatGPT 语音的实时视频功能——OpenAI 发布 GPT-Live-1.2 的官方配图](../../../assets/images/blog/gpt-live-1-2-cover.jpg)

*OpenAI 为 GPT-Live-1.2 发布的官方配图，2026 年 12 月 18 日。*

2026 年 12 月 18 日，OpenAI 发布 **GPT-Live-1.2**，是 GPT-Live 全双工语音系列的第三代模型。主打的是原生视频：语音对话时，ChatGPT 能一边听、一边说、一边看你的实时摄像头画面或共享的手机屏幕。比如对着正在组装的家具、路边的招牌，它可以在对话中途直接点评。

摄像头默认是关的，只有你打开才会工作。在 iOS / Android 的 ChatGPT App 里开始语音对话，点右上角的视频图标即可；共享屏幕在 `+` 菜单的「Share screen」。OpenAI 说对 Plus、Pro、Business 用户来说，开视频不会让语音额度消耗得更快。

## 谁用哪个版本

GPT-Live-1.2 现在是 ChatGPT 里 **Plus、Pro、Business、Enterprise** 的默认语音模型，Codex 的语音和 dot 的通话也换成了它。**Free 和 Go** 用户拿到的是 **GPT-Live-1.2 Quip**，官方说它在智能、音频感知和指令遵循上比 GPT-Live-1.1 更好。实时视频和共享屏幕仅限付费套餐。

这次还新增了 15 个声音：英语（英国、印度、澳大利亚、爱尔兰）、埃及阿拉伯语、普通话、西班牙语（西班牙）、土耳其语，ChatGPT 里一共 41 个声音、覆盖 11 种语言。实时视频和屏幕共享不再由 Advanced Voice 驱动——它已经在 12 月初被下掉了。

## 评测与客户反馈

OpenAI 自己的评测表里，GPT-Live-1.2 在 5 项视频基准中有 4 项高于或持平所有被测模型，5 项语音基准中有 4 项高于其他所有模型。文章只给出各基准的百分比表，没有一个「总分」；对手分数来自各自公开的论文或博客。

客户证言更具体一些：Fin 说语音生成的幻觉比 GPT-Live-1.1 降了一个数量级，回答可靠性提升约 20%；HubSpot 说 80 条口头请求里有 79 条成功委托给它的 CRM 助手 Breeze；Sable 说自家 AI 员工配合对话点击浏览器的时机准确率达到 94%；noon 说打断和说到一半改口处理得更干净；视障辅助 App Be My Eyes 正在测试实时视觉协助。文章还附了系统卡，写明了新增的视频输入安全训练和视频安全评测。

## API：v1/live/sessions 上的 gpt-live-1.2

开发者用同一个模型，ID 是 `gpt-live-1.2`，走 Live 端点 `v1/live/sessions`。输入支持音频、文本、视频，输出音频或文本，支持流式和函数调用。麦克风音频和视频走同一条 WebRTC 连接，通话中可以随时开关摄像头，不用重开会话。

API 更新日志和指南里三个值得注意的点：

- 新增 **`speech_eagerness`** 参数：`low`、`medium`（默认）、`high`，决定模型在停顿处多快接话，只能在会话启动时设置，中途改不了。`low` 给用户更多说话时间，`high` 适合快速的一问一答。
- **API 新增 10 个声音**（共 40 个），包括普通话的 `tanyang`、`bailin`，西班牙语的 `senda`、`lino`，土耳其语的 `yaz`、`orkun`，韩语的 `sandeul`，印度英语的 `aabha`，埃及阿拉伯语的 `yomna`、`nader`。通过 `session.audio.output.voice` 选择。
- **委托时带上音频**：用 Responses delegation 时，把 `session.delegation.responses.include_input_audio` 设为 `true`，最近一轮的用户音频会和转写文本一起传给后端模型。

![OpenAI Developers 的 GPT-Live-1.2 模型页，含价格，2026-12-19 截图](../../../assets/images/blog/gpt-live-1-2-2.jpg)

*OpenAI Developers 的 GPT-Live-1.2 模型页：音频、文本、视频输入，`v1/live/sessions`，以及每分钟价格。2026-12-19 截图。*

## 价格

| 模式 | 价格 |
|---|---|
| 活跃会话，纯音频 | $0.05 / 分钟 |
| 活跃会话，开视频 | $0.07 / 分钟（$0.05 音频 + $0.02 视频） |
| 待机 | $0.02 / 分钟 |

按秒计费，$0.02 的视频附加费只在用户共享视频时产生。被委托的后端模型和工具调用费用另算。官方 WebRTC 指南还提到：创建 WebRTC 会话时初始化会先计 15 秒语音时长，会话正式开始后会从时长费用里抵扣，不是额外多收 15 秒。

## 已知限制和下线时间表

OpenAI 自己列了短板：模型可能漏掉快速动作、看错小字，或者把你其实跳过的步骤说成已经完成。WebRTC 指南补充说 GPT-Live 会对输入画面采样并缩放，所以分辨率再高也不能根治这些误判。视频只是输入，模型不会回传视频。

7 月发布的 GPT-Live-1 已在 2026 年 12 月 1 日标记弃用，2027 年 6 月 1 日关停；GPT-Live-1.1 保持 $0.05/分钟，没有视频档。

## 12 月 19 日能从哪里调

2026 年 12 月 19 日 00:00 UTC 查 `GET https://api.poixe.com/v1/models`：185 个模型、约 106 个免费，暂时还没有 GPT-Live 系列——Live 是独立协议，跟中转常见的 Chat Completions、Responses、Anthropic Messages 三条路径不是一回事。想现在试 GPT-Live-1.2，得用 OpenAI 官方的 Key 走 `v1/live/sessions`；Poixe 已经上架的文本和音频模型按官方价 8 折计费，$5 起充。

## 参考来源

- OpenAI, [Introducing GPT-Live-1.2 with full-duplex video](https://openai.com/index/introducing-gpt-live-1-2)（2026-12-18 发布）
- OpenAI Developers, [GPT-Live-1.2 模型页](https://developers.openai.com/api/docs/models/gpt-live-1.2)（2026-12-19 读取）
- OpenAI Developers, [API Changelog，2026-12-18](https://developers.openai.com/api/docs/changelog)（2026-12-19 读取）
- OpenAI Developers, [GPT-Live 价格 → Live session duration](https://developers.openai.com/api/docs/pricing#live-session-duration)（2026-12-19 读取）
- OpenAI Developers, [Live conversations 指南](https://developers.openai.com/api/docs/guides/live-conversations)、[Voice with WebRTC → Share video](https://developers.openai.com/api/docs/guides/voice-webrtc?api=live#share-video)（2026-12-19 读取）
- OpenAI Developers, [Deprecations](https://developers.openai.com/api/docs/deprecations)（`gpt-live-1`，2027-06-01 关停；2026-12-19 读取）
- Poixe AI, `GET https://api.poixe.com/v1/models` 与 [Pricing](https://poixe.com/pricing)（2026-12-19 核对）
- 本站相关：[Gemini Live Duplex 1](/blog/posts/zh/gemini-live-duplex-1/)、[MOSS-Live 1.1](/blog/posts/zh/moss-live-1-1/)、[Meta Muse Realtime Voice](/blog/posts/zh/meta-muse-realtime-voice/)
