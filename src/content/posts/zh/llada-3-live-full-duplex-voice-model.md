---
title: "蚂蚁开源 LLaDA3.0-Live：边说边听的全双工语音模型，7.9B MoE、打断后 600 毫秒停下"
pubDatetime: 2026-12-29T10:35:00Z
modDatetime: 2026-12-29T10:35:00Z
description: "蚂蚁集团 Inclusion AI 12 月 28 日开源 LLaDA3.0-Live：中文/英文全双工语音模型，Thinker 为 7.9B MoE（每 token 激活 1.3B），Talker 输出 24 kHz 音频；Artificial Analysis 对话动态指数 94.3/100，被打断后平均 600 毫秒停止。权重已上 Hugging Face，推理代码 Apache 2.0，暂无托管 API 和价格表。"
tags: [voice-ai, open-source, ant-group, full-duplex, ai-models]
draft: false
ogImage: "../../../assets/images/blog/llada-3-live-full-duplex-cover.webp"
---

![LLaDA3.0-Live 任务委派演示图（Inclusion AI 官方）](../../../assets/images/blog/llada-3-live-full-duplex-cover.webp)

*Inclusion AI 给 LLaDA3.0-Live 做的演示卡片：模型边说边听，用户开口就能切掉后台任务。*

蚂蚁集团旗下的 Inclusion AI 12 月 28 日开源了 **LLaDA3.0-Live**，一句话卖点是：它能一边说、一边听。你可以在它说到一半时插话，也可以在它后台干活时说「算了，改成周五」，不用等它把话说完。技术报告在 [arXiv:2612.44721](https://arxiv.org/abs/2612.44721)，权重已上 [Hugging Face](https://huggingface.co/inclusionAI/LLaDA3.0-Live)，推理代码在 [GitHub](https://github.com/inclusionAI/LLaDA3.0-Live)；截至发稿没有托管 API，也没有价格表。

## 官方公布的数字

| 项目 | 数值 |
| :- | :- |
| 架构 | Thinker（7.9B 参数 MoE，每 token 激活 1.3B）+ Talker |
| 音频输入 | 16 kHz 单声道，每 400 毫秒切一块，转成 5 个 embedding |
| 音频输出 | 24 kHz，每帧 80 毫秒；合成开始后约 10 毫秒出第一帧 |
| 语言 | 中文、英文 |
| 对话动态指数（Artificial Analysis） | 94.3 / 100 |
| Full-Duplex-Bench v3 | 53.0% Pass@1（三个 agent 后端各测一次） |
| 被打断后停下 | 平均 600 毫秒 |
| 打断结束后接话 | 平均 990 毫秒 |
| 平均轮次切换 | 0.73 秒 |
| 自投机解码 | 每次前向 2.63 个 token |
| 硬件 | 演示 1 张 GPU；并发对话 2 张 GPU |

94.3 这个数来自模型卡里的自测柱状图，旁边第二高是 GPT-Realtime 的 93.9。同一张图也写明：托管 API 的延迟不含网络往返，所以别把它当成你线上听到的毫秒数。

![LLaDA3.0-Live（深蓝）与七个基线模型在音频、推理、识别、对话、委派和合成基准上的对比](../../../assets/images/blog/llada-3-live-full-duplex-2.png)

*Inclusion AI 技术报告的 Figure 1：左半是通用能力，右半是全双工交互，深蓝色柱为 LLaDA3.0-Live。*

## 「边说边听」到底难在哪

现在大多数语音产品是三段拼接：语音识别把你的话变文字，大模型写回复，语音合成念出来。合成念完之前，模型是听不见你的——所以打断语音助手常常像在跟一段录音吵架。

LLaDA3.0-Live 的分工不一样。每 400 毫秒，编码器把最新音频变成 embedding 交给 Thinker，由它决定：安静听着、继续说、开口回答，还是先「嗯嗯」一声接话。Talker 只把审核过的回复文字变成 80 毫秒一帧的音频。关键是最后一步——Thinker 决定让出话筒时，服务端停止合成，客户端把排队没播完的音频丢掉；少了这一步，你仍会听到它已经打算删掉的那半句话。

另外两个细节：

- **边聊边委派任务。** Thinker 可以不说话、直接吐一个任务请求给外部 agent。官方演示里，Agent-Venus 在 Mac 上改表格，用户用语音纠错（「不对，身高改成 180，体重 85 公斤」），对话一直没断。委派后端是一个 Responses 兼容端点，论文里分别用 Qwen3.5-9B、DeepSeek4.1-Flash、Ling3.2-Flash 测过。
- **自投机解码。** Thinker 先用块扩散起草 token，再用自回归在同一条主干上验证，平均每次前向出 2.63 个 token——低打断延迟主要靠这个。

## 自己跑要什么配置

[模型卡](https://huggingface.co/inclusionAI/LLaDA3.0-Live)把硬件写得很直白：

- 只从 WAV 生成「要说的话」：Thinker 占 1 张 GPU。
- 完整说一句回来：Thinker 和 Talker 共用 1 张 GPU。
- 并发多路对话：2 张 GPU，每个模型一张。[SGLang 部署文档](https://github.com/inclusionAI/LLaDA3.0-Live/blob/HEAD/sglang/docs/cookbook/llada_live.md)写的测试机是 2× NVIDIA H20-3e、Ubuntu 24.04、Python 3.12、CUDA 13，权重之外还要预留至少 100 GiB 工作空间。
- 只用 Talker 合成：CPU 或 1 张 GPU 都行。

环境要 Python 3.12、Transformers 5.2、支持 BF16 的 CUDA 显卡。官方文档专门提醒了一句：checkpoint 里带自定义 Python 代码，加载时会执行，设 `trust_remote_code=True` 之前先把代码读一遍。

## 几个要留意的坑

- **没有 API，也没有定价。** 截至 12 月 29 日，官方给的是权重、代码和一段 4 分 30 秒的演示视频，没有 endpoint、没有每 token 价格。我们同日查了 Poixe 的 `/v1/models`：188 个模型 ID 里没有语音或 realtime 类模型，所以 LLaDA3.0-Live 只能自托管。委派后端的文字部分倒是可以走 Poixe（DeepSeek V4 Flash、Qwen3 等，按平台常规 8 折），但「听」和「说」在你自己的卡上。
- **许可证只写了一半。** 推理代码是 Apache 2.0；Hugging Face 模型元数据里没有 license 字段（12 月 29 日查）。仓库没设 gated，能直接下，但商用前先把权重的授权问题弄清楚。
- **数据都是自测。** 上表全部来自 Inclusion AI 的论文和模型卡，截至 12 月 29 日没看到第三方复现。
- **作者自己列出的短板。** 会听错人名和数字、会念错词、偶尔在不该打断的时候抢话；方言控制在 6 项语音控制里得分最低（58.40%）。做 agent 时记得加沙箱：模型只负责生成请求，搜索服务、凭证和执行器都得你的应用提供。

如果你在做语音 agent，这是第一个把「打断」当主要问题去做的开源权重模型，而不是拿三个闭源模型绕一圈。如果只想今天就用上中文语音助手，那还得等哪家把它托管出来。

## 参考来源

- [arXiv:2612.44721 — LLaDA3.0-Live: Listening, Speaking, and Delegating in Real-Time Full Duplex](https://arxiv.org/abs/2612.44721)
- [Hugging Face 模型卡 — inclusionAI/LLaDA3.0-Live](https://huggingface.co/inclusionAI/LLaDA3.0-Live)
- [Inclusion AI 官方博客 — Introducing LLaDA3.0-Live](https://www.inclusion-ai.org/LLaDA-Research/blog/llada3-live/)
- [GitHub — inclusionAI/LLaDA3.0-Live](https://github.com/inclusionAI/LLaDA3.0-Live)
- [SGLang 部署 cookbook](https://github.com/inclusionAI/LLaDA3.0-Live/blob/HEAD/sglang/docs/cookbook/llada_live.md)
- [Poixe API 模型列表（2026-12-29 查询）](https://api.poixe.com/v1/models)
