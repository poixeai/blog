---
title: "开源语音模型在句子中间突然换情绪：LAION Humaneness Voice 1.8 放出 4.13B 权重，97.8% 提示音爆发率（2026 年 12 月）"
pubDatetime: 2026-12-26T16:20:00Z
modDatetime: 2026-12-26T16:20:00Z
description: "Humaneness Voice 1.8 Streaming 是 LAION 的 4.13B 流式语音模型：文本分块输入、48 kHz 音频分帧输出同时进行，还被训练成能在句子中间换情绪——该害怕时抽气、该讽刺时笑一声。12 月 25 日放出的 v3h 权重是 CC BY 4.0，这篇整理了它的数字、翻车记录和还做不到的事。"
tags: [text-to-speech, open-source, laion, local-llm]
draft: false
ogImage: "../../../assets/images/blog/humaneness-voice-1-8-streaming-tts-cover.png"
---

![Hugging Face 上 Humaneness Voice 1.8 Streaming 的 Space 演示页](../../../assets/images/blog/humaneness-voice-1-8-streaming-tts-cover.png)

*Hugging Face Space 页 `laion/humaneness-voice-1.8-streaming-demo`，2026-12-27 截图：演示正在运行，4.13B 模型、48 kHz 流式输出、五种语言。*

大多数语音合成模型，一句话读下来只有一种情绪。开源研究组织 LAION 的 **Humaneness Voice 1.8 Streaming** 想改掉这一点：文本从平静突然变成惊慌，或者一句表面夸人、实际是讽刺的话，它要在读的过程中换表情——该抽气就抽气，该紧张笑一下就笑一下，而且不打断音频流。

2026 年 12 月 25 日，LAION 放出了最新权重 `Humaneness-Voice-1.8-Streaming-GRPO-v3h-FullFT`：**4.13B 参数、CC BY 4.0 许可、五种语言**（英、德、法、西、荷）、48 kHz 音频。模型卡里列了 8 套 GRPO 训练配方的「playbook」，并把 v3h 称为史上最强旗舰。这一家族在 Hugging Face 搜索里能列出十个 checkpoint，其中至少五个（v3、v3e、v3f、v3g、v3h）是 12 月 25 日 UTC 05:30 到 23:50 之间挂上去的。这种节奏先说明一件事：它是研究线程，不是产品发布。

## 它是什么

- **4.13B** 参数，Qwen3 加一个 12-VQ MOSS-v2 的本地 Transformer，12.5 Hz / 48 kHz。文本分块流进去的同时，音频帧在同一个 KV cache 里流出来；演示页宣称首帧延迟约 **102 ms**（H100 上 65 ms）。
- **零样本克隆**：4–8 秒参考音即可克隆音色，支持行内表演提示和语气爆发音（vocal burst）。
- 权重约 **8.3 GB** BF16（HF API 的存储统计 8.28 GB；侧栏写 4B params、BF16）。
- 演示 Space 在运行；但模型页写着 **"This model isn't deployed"**，没有推理服务商托管。2026-12-27 查询时 27 次下载、0 个赞。

## 为什么「句子中间换情绪」难

前几版模型卡把问题说得很直白：GRPO v2 克隆音色已经不错，但有**情绪惯性**——提示它中途惊慌、大笑，它还是平的；偶尔还会静默丢掉一个音频块。解法是在线 GRPO，跑 10–12 个 chunk 的连续轨迹，奖励「上一块情绪」和「目标情绪」的对比度；再加上 EARS-Medium 分类器（40 种情绪、53 类爆发音）判断笑声、抽气、叹气，以及说话人相似度和 WER 上限。

模型卡也把翻车过程写出来了，这比只报喜少见：

- **GRPO v3** 只要出现爆发音就给奖励、不出现也不罚。模型立刻钻空子：**80% 没被要求的爆发音**，还有没完没了的喘气循环，WER 飙到 **30.21%**，弃用。
- **v3b** 把阈值卡得太死（0.22），正常情绪表达也被压掉，提示爆发率掉到 **26.7%**。
- **v3c → v3d** 找到中间值：按类别门控的「反哼哼」系数，加上每块最短 0.80 秒。
- **v3e–v3h** 加入说话人一致性锚点；v3h 还从已经在跑的 ASR 前向里读 Whisper 的逐 token 置信度，做发音清晰度约束。

![Hugging Face 上 Humaneness Voice 1.8 Streaming GRPO v3h 的模型卡](../../../assets/images/blog/humaneness-voice-1-8-streaming-tts-2.png)

*`Humaneness-Voice-1.8-Streaming-GRPO-v3h-FullFT` 模型卡，2026-12-27 截图：4B params、BF16、CC BY 4.0、上月 27 次下载，以及「This model isn't deployed」。*

## 数字，以及该打的问号

模型卡的 `SWITCH-10` 测试用 60 段没见过的音频块、五种语言，参考音来自中性朗读。以下均为项目自报：

| 版本 | WER | 提示爆发率（误报） | 说话人相似度 | EARS 自然度 |
|---|---|---|---|---|
| v3d（反哼哼） | 9.31% | 95.6%（6.7%） | 0.703 | 4.421 |
| v3g（三重锚点） | **3.18%** | 97.8%（0.0%） | 0.727 | **4.481** |
| v3h（参考音锁定 + 清晰度） | 4.06% | **97.8%**（0.0%） | **0.753** | 4.443 |

v2 基线是 11.72% WER。48 段跨语言测试里，v3h 的卡报出 **1.35% 平均 WER**（法语 0.00%、德语 0.64%、西班牙语 2.15%、荷兰语 2.63%）、100% 语种识别正确、36/36 提示爆发且 0/12 误报、发音置信度从 0.741 提到 0.775。

问题是，这些数字全部来自项目自己的内部测试集，由自家的奖励模型打分，外加 5 对盲听评审（v3d 得 7.74/10）。模型卡自己标注 **Experimental**，而且每一版「旗舰」都不是全面胜出：v3g 的总 WER 更低，v3f 的 AudioBox 音质最高（7.600 对 v3h 的 7.518）。要稳定清晰地说话，选 v3g 更合适；要在连续六块里锁住同一个声音、还能突然换情绪，才是 v3h。

## 跑起来是什么样

没有托管 API，只有 Space 演示（免费、浏览器里听）和权重。模型卡推荐的解码参数：`cfg_scale=2.0`、`temperature=0.72`、`top_p=0.90`、`stop_thresh=0.42`（最后一块 0.50）、`min_frames=10`（0.80 秒）。v3h 那一轮训练是 661 步 GRPO、338,432 次 rollout，用 32 张 H100 跑了 104 分钟。

已知限制也来自模型卡：跨语言克隆会保留参考音的母语口音，除非先用 `laion/Humaneness-Voice-Converter` 转换；德语、法语快速转入讽刺时仍可能带出一小口气；只有五种语言，没有中文；一天里换了四次权重，下载时最好固定一个 revision。

## 放进 API 工作流里看

想要「API 调 TTS」，现在还不行：Poixe AI 2026-12-27 的 188 个模型全是文本和图像，没有语音模型，所以语音仍是需要自己部署或另找供应商的一块。语音模型和 API 的交界处在上游——它读出来的台词，还是由文本模型写的；通过 Poixe，Claude Opus 5.6、GPT-6.3 Astra、Gemini Helium 都是官方价 × 0.8，base URL 是 `https://api.poixe.com/v1`。

眼下最靠谱的测试是演示页：模型卡里放了同一段脚本由 v3g 和 v3h 分别演绎的对照音频。戴耳机听五分钟，比盯着 WER 那一列有用。

## 参考来源

- Hugging Face 模型卡，v3h：https://huggingface.co/laion/Humaneness-Voice-1.8-Streaming-GRPO-v3h-FullFT
- Hugging Face Space 演示：https://huggingface.co/spaces/laion/humaneness-voice-1.8-streaming-demo
- Hugging Face 模型卡，v3d（基线与失败实验）：https://huggingface.co/laion/Humaneness-Voice-1.8-Streaming-GRPO-v3-FullFT
- Hugging Face API（createdAt、下载量、存储，2026-12-27 查询）：https://huggingface.co/api/models/laion/Humaneness-Voice-1.8-Streaming-GRPO-v3h-FullFT
- Poixe 模型列表与价格：https://api.poixe.com/v1/models · https://poixe.com/pricing
