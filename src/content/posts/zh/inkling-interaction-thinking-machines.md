---
title: "Thinking Machines 开放 Inkling Interaction：一边聊天一边干活的实时全双工模型，工具调用交给 fork 分支"
pubDatetime: 2026-12-17T21:25:00Z
modDatetime: 2026-12-17T21:25:00Z
description: "12 月 17 日 Thinking Machines 开放 Inkling Interaction：410B 总参 / 11.6B 激活的全双工模型，边听边说边看，用 fork 分支并行调工具，主对话不停。美国 Playground 免费开放，API 仍需候补。"
tags: [thinking-machines, inkling, real-time, voice]
draft: false
ogImage: "../../../assets/images/blog/inkling-interaction-cover.jpg"
---

![Inkling Interaction 官方封面图](../../../assets/images/blog/inkling-interaction-cover.jpg)

*Thinking Machines 在 2026-12-17 为 Inkling Interaction 配的封面图。*

12 月 17 日，Thinking Machines Lab 把 **Inkling Interaction** 开放给公众测试。它是个全双工模型：听、看、说三件事同时进行——而真正让它区别于「语音模式聊天机器人」的是，它会在主对话不停的前提下，派生出一个短暂的 fork 分支去调工具、或者跑更长的后台会话。

## 今天实际开放了什么

目前的 Playground 还是预览版，且只对美国开放。要求 18 岁以上、绑定一个已验证的支付方式（卡上可能出现预授权，但不收费），有 Tinker 账号就能用。每天最多 15 个会话，每个最长 6 分钟，语音、摄像头和整套工具都能用；部分功能手机端不可用。生成的产物只存在当次会话里、不能导出；生成的网页是单个 HTML 文件，链接不出站。主动调用 MCP 工具只在 API 里提供，Playground 没有。会话数据会被录制、可能用于安全审查，官方说 Playground 会话不用于训练模型。

**Interaction API** 目前是面向一小批设计合作伙伴的预览，候补名单已开放。官方称会分阶段放量：先合作伙伴和企业客户，其余开发者「未来几个月」开放。API 比 Playground 灵活：可以带自己的工具、自己的 system prompt、自己的后端模型，会话更长、视频帧率更高。

## 模型本身

Inkling Interaction 属于 Inkling 2 系列，约 **410B 总参数、11.6B 激活参数**。视觉走 Perception Encoder 做 tokenize；音频干脆不用独立编码器，走 dMel，音频词元率从 20Hz 砍半到 10Hz——每 200ms 一帧、输入输出各 2 个词元，原来是 4 个。序列短了推理就更便宜，官方说同样的 Token 预算能多训约 1.5 倍音频，音质损失可忽略。

全双工预训练数据扩大了 4 倍，到 **400B Token**，多人录音被拆成两条干净通道：模型听到的、模型要说的。之后又做了 500B Token 的长上下文中期训练，覆盖视频对话、STEM、Agent 与多语言。还有个我挺喜欢的细节：他们把实时「智能」和「交互性」分开建缩放律，把预训练损失拆成「说什么」和「什么时候说」两项——因为一句内容正确的话，说得时机不对照样是错的。

## fork 分支是关键

服务端设计才是最有意思的部分。任意一个微轮次，模型都能从主流派派生一个短命分支。这个 fork 是同一棵 radix tree 上的新分支，按引用分出，已发生的对话不用复制也不用重读。主流只花一个 Token 启动 fork；分支负责写出完整工具调用，或拉起更长的后台会话；结果一到就合回主流。这期间模型照常听、照常说。

于是它变成了官方所说的「实时 harness」：能同时启动、引导、协调多个短任务和长周期会话。为了撑住长会话，系统做异步上下文压缩——历史送到另一个模型压缩的同时当前会话继续，压缩完成后新会话通过处理这期间到达的帧追平实时，再无缝切过去。团队还给 SGLang 提交了 fork 支持（PR 55134、55135），并对非音频 Token 做推测解码、把 flow-matching 头蒸馏成一步，用来压低每帧延迟。

## 分数，照例带一句前提

下面是官方自己的表，标注 Artificial Analysis 的为第三方分数。「单机」指不接后端模型，「+ Inkling 2」指把难任务交给内部 Inkling 2（medium 推理档）。

| 基准 | Inkling 单机 / + 后端 | GPT-Live-1 + Astra | Gemini 4 Live（high） | Gemini 3.8 Live | Grok Voice 3 | GPT-Realtime-2.1 |
|---|---|---|---|---|---|---|
| AA Speech-to-Speech Index | 86.9 / **87.4** | 83.6 | 86.6 | 76.0 / 79.1 | 85.5 | 73.4 |
| τ-Voice 2.0（语音 Agent 带工具） | 78.9 / **88.4** | 80.4 | 79.3 | 35.6 / 65.1 | 66.9 | 35.8 |
| τ-Banking | 12.4 / **34.0** | 32.0 | – | 5.2 / 24.7 | 13.4 | 7.2 |
| Big Bench Audio | 97.7 / **99.1** | 90.1 | 98.3 | 91.7 / 97.7 | 98.5 | 95.8 |
| ProactiveQA | **52.3** / – | N/A | 49.8 | 46.1 / 42.5 | N/A | 44.7 |
| InteractionBench | **48.9** / – | – | 31.3 | – | – | – |

另外，Artificial Analysis 在 Big Bench Audio 清晰问题上的测量显示它大约半秒开始出声；在 mTEDx 的实时语音转英文评测里，它是官方测过延迟最短的模型——质量略逊于专门训练的 Gemini 4 Live Translate，但延迟更低。

## 还不行的地方

官方很直接列了四条限制。工具调用时机：它经常等你把话说完才动手，哪怕意图已经很清楚（官方例子是「帮我找办公室附近的拉面店，要素食选项」）——强化学习阶段发现多余调用会增推理成本，目前更倾向等。复杂工具链：单机模式下遇到几十个有依赖的连续调用会跟丢，这时接后端模型效果更好。帧率：Playground 只有 1 FPS，快速动作可能落在两帧之间（API 支持更高帧率）。识字：字迹只是「大概能看清」时，它可能一本正经地编，而不是说看不清，单机模式更明显。

安全方面：固定参考音色、不设计成模仿真人；摄像头默认关闭；不满足 HIPAA 合规。

## 对做 API 的人意味着什么

Interaction API 还没公开，**Inkling Interaction 也不在 Poixe AI 的模型目录里**——2026-12-18 查 `/v1/models` 共 185 个模型，没有 Inkling 条目。今天要上线实时语音，现实路径仍然是主流实时接口；想先体验 fork 并行这套机制的，只能去美国区的免费 Playground。

更大的意义是：「全双工」已经从语音功能变成架构属性——听、说、用工具是并行解码，而不是轮流排队。但这条架构的账还没人算过：一次陪聊背后跑了多少 fork Token，因为 API 还没公开定价。

## 参考来源

- https://thinkingmachines.ai/news/inkling-interaction/（2026-12-17 发布，2026-12-18 核对）
- https://thinkingmachines.ai/news/inkling-2-small/
- https://api.poixe.com/v1/models（185 个模型，2026-12-18 核对）
- https://poixe.com/pricing
