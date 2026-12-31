---
title: "Qwen-Audio-4-ASR 登顶 AA-WER 榜：词错率 1.58%，每千分钟 1.68 美元（新加坡价 1.80 美元）（2026 年 12 月）"
pubDatetime: 2026-12-31T06:30:00Z
modDatetime: 2026-12-31T06:30:00Z
description: "Artificial Analysis 的非流式 AA-WER 榜上，阿里 Qwen-Audio-4-ASR 以 1.58% 词错率排第一，只比 Seed ASR 2.5 的 1.59% 低 0.01 个百分点。阿里云百炼的价格表也出来了：新加坡每秒钟音频 $0.00003，北京 $0.000028——这正好是 AA 表上 1.68 美元/千分钟的出处；速度 38.1 倍实时是它的短板。"
tags: [qwen, 语音识别, api-pricing, 阿里, asr]
draft: false
ogImage: "../../../assets/images/blog/qwen-audio-4-asr-api-pricing-cover.png"
---

![Artificial Analysis 非流式 AA-WER 榜（2026-12-31）：Qwen-Audio-4-ASR 与 Seed ASR 2.5 排在最前](../../../assets/images/blog/qwen-audio-4-asr-api-pricing-cover.png)

*Artificial Analysis 的非流式 AA-WER 指数（v2.2）截图，2026-12-31。柱状图上 Qwen-Audio-4-ASR 和 Seed ASR 2.5 都显示 1.6%，网页表格里给出的数字是 1.58% 和 1.59%。图片：Artificial Analysis。*

阿里 **Qwen-Audio-4-ASR** 登上 Artificial Analysis 语音转文字榜首，非流式 AA-WER 指数词错率 **1.58%**，只比字节 Seed ASR 2.5 的 1.59% 低 0.01 个百分点。这款模型 12 月 30 日发布时没公布价格；不到一天，榜单成绩和阿里云的价格表都齐了。

下面同一个榜的前几行，速度和价格照抄 Artificial Analysis 的表格（2026-12-31 核对）：

| 模型 | 提供方 | AA-WER | 速度倍数 | 每千分钟价格 |
|---|---|---|---|---|
| Qwen-Audio-4-ASR | 阿里云 | 1.58% | 38.1x | $1.68 |
| Seed ASR 2.5 | BytePlus | 1.59% | 28.1x | $2.00 |
| Scribe v3, ElevenLabs | ElevenLabs | 1.87% | 103.2x | $3.33 |
| MAI-Transcribe-2.5 | 微软 AI | 1.88% | 291.6x | $1.67 |
| MAI-Transcribe-2 | 微软 AI | 1.97% | 351.0x | $1.67 |
| Gemini Transcribe 1 | Google | 2.14% | 154.1x | $3.20 |
| Nova-3 | Deepgram | 3.31% | 678.0x | $4.30 |
| StepAudio 2.5 ASR | StepFun | 4.44% | 122.8x | $0.37 |

另有一款 Fun-Realtime-ASR-preview 词错率 1.67%，但它不在价格表里。

## 这个指数到底怎么算

AA-WER v2.2 是三个数据集、约 8 小时音频按时长加权的平均：**AA-AgentTalk 占 50%**，**VoxPopuli-Cleaned-AA 25%**，**Earnings22-Cleaned-AA 25%**。这个权重对阿里的「第一」影响很大——分数据集看，Artificial Analysis 给的排名是 **AA-AgentTalk 第 2、Earnings22 第 3、VoxPopuli 第 9**。总榜第一主要靠的是占比一半的对话类语料。

还有一条脚注：对 Earnings22，处理不了全长音频的模型会被切成约 9 分钟一段再测，AA 点名 Qwen-Audio-4-ASR（以及 Cohere Transcribe 2 和它的 Nano 版）属于这一类。切段之后它的 Earnings22 成绩仍然排第 3，但严格说这跟全长输入的模型不是同一套比法。

纵向对比一下：AA 同一指数上，阿里上一代 Qwen3 ASR Flash 是 3.94%，这次差不多把错误率砍了一半。

## 阿里云百炼上的官方价格

价格在 Model Studio 的模型计费页（2026-12-30 更新），不在发布稿里。语音类模型按**输入音频秒数**计费，不按 token：

| 模型 ID | 新加坡 | 中国北京 | 免费额度（仅新加坡） |
|---|---|---|---|
| qwen-audio-4-asr | $0.00003 / 秒 | $0.000028 / 秒 | 36,000 秒，90 天 |
| qwen-audio-4-asr-streaming | $0.00005 / 秒 | $0.000035 / 秒 | 36,000 秒，90 天 |
| qwen-audio-4-tts | $0.20 / 1 万字符 | $0.197866 / 1 万字符 | 1 万字符 |
| qwen-audio-4-live | 活跃 $0.000650 / 秒 + 待机 $0.000325 / 秒 | $0.000424 + $0.000212 | 36,000 秒 |

法兰克福节点非流式 ASR 也是 $0.00003 / 秒。计费规则有两条值得先看清：

- **非流式 ASR 按输入音频全长计费，静音也算钱。**
- **流式 ASR 从音频开头算到最后一句检测到的句子结束**，四舍五入到秒——开头的静音和句间停顿算，结尾的空白不算。

### 为什么 AA 表上写 1.68 而不是 1.80

按新加坡 $0.00003 / 秒算，1,000 分钟（60,000 秒）是 **$1.80**；按北京 $0.000028 / 秒算正好是 **$1.68**，也就是 Artificial Analysis 表上的数字。所以「比 Seed ASR 2.5 的 $2.00 便宜」在 $1.68 对 $2.00 时成立，但如果买的是新加坡节点，实际差距是 $1.80 对 $2.00。报价前先把区域定下来。

## 短板是速度，不是准确率

Qwen-Audio-4-ASR 的转写速度是 **38.1 倍实时**，比 Seed ASR 2.5 的 28.1 倍快，但比榜上最准的十个模型里的大多数都慢，更远不如吞吐量领先的那批：Nova-3 678 倍、MAI-Transcribe-2 351 倍、MAI-Transcribe-2.5 291.6 倍——而最后这个价格同样是每千分钟 $1.67，词错率 1.88%。

批量转写播客、会议、客服录音，38 倍实时完全够用：1 小时音频大约 94 秒出稿。要做实时字幕或客服实时流，就得用 `qwen-audio-4-asr-streaming`（新加坡价翻倍），别拿批处理模型扛。

## 模型卡里还写了什么

Model Studio 的官方 `qwen-audio-4-asr` 页面列的不只是转写：**说话人分离**（带说话人标签和时间戳，覆盖话轮重叠）、多语言与中文方言、中英混读、语言指令、**预编译热词和即时热词**，以及**上下文识别**——用之前的转写结果统一人名和同音词。能力表里输入模态写的是文本、图像、视频、音频，也就是发布时讲的「把幻灯片或文档上的文字一起给模型」，帮它认缩写和行话。

另外阿里 Qwen 官方账号 12 月 31 日说 **Qwen-Audio-4-TTS 已在阿里云全球上线**。一天前 Artificial Analysis 还注明 TTS 接口只在阿里云百炼（阿里云国际站还没开）；按 AA 的英文成绩，这款 TTS 在 Speech Arena 两个榜的英文榜都是第一（Provider Voice 与 Qwen-Audio-3.1-TTS-Plus 并列，Controlled Voice 第一），中文排第 3，排在 Seed TTS 3.0 和 MOSS-TTS-2.0-Pro-Preview 后面。

## 只要转写完再总结，成本是这样的

Poixe AI 的 `/v1/models` 在 2026-12-31 返回 **188 个模型 ID**，里面没有语音识别和语音合成——Poixe 是文本、图像、视频网关，转写这一步还是要走阿里云。

Poixe 适合的是下一步。音频变成文字后，总结很便宜：1,000 分钟语音大约 15 万词、折合约 20 万 token（粗估，不是实测数）。把这 0.2M 输入加 1 万 token 输出丢给 Poixe 上的 `qwen-turbo`，按 8 折价（输入 $0.032 / 百万 token，输出 $0.064 / 百万 token）算，摘要成本约 **$0.007**；换 `qwen-plus`（$0.088 / $0.216）约 **$0.02**。跟转写那 $1.68–$1.80 比，文本这侧基本是零头。Poixe 最低 $5 起充、OpenAI 兼容，直接接在 ASR 调用后面就能跑。

## 参考来源

- Artificial Analysis，[Speech to Text 榜](https://artificialanalysis.ai/speech-to-text)（2026-12-31 访问；AA-WER v2.2、速度倍数、每千分钟价格）
- Artificial Analysis，[关于 Qwen-Audio-4-ASR 的帖子](https://x.com/ArtificialAnlys/status/2138504748340740273)（2026-12-31；分数据集排名、上一代 Qwen3 ASR Flash 3.94%、$1.68 对 $2.00）
- Artificial Analysis，[关于 Qwen-Audio-4-TTS 的帖子](https://x.com/ArtificialAnlys/status/2138152552936124831)（2026-12-30；Speech Arena 排名、当时仅阿里云百炼可用）
- Qwen，[Qwen-Audio-4-TTS 上线全球](https://x.com/Alibaba_Qwen/status/2138474505819578682)（2026-12-31）及 [Qwen-Audio-4-ASR 榜单](https://x.com/Alibaba_Qwen/status/2138511056800755952)（2026-12-31）
- 阿里云 Model Studio，[模型调用价格](https://www.alibabacloud.com/help/en/model-studio/model-pricing)（2026-12-30 更新；全部每秒单价、免费额度、计费规则）
- 阿里云 Model Studio，[qwen-audio-4-asr 模型信息](https://www.alibabacloud.com/help/en/model-studio/qwen-audio-4-asr)（2026-12-30 更新；能力、说话人分离、热词）
- Poixe AI，[`/v1/models`](https://api.poixe.com/v1/models) 与 [价格页](https://poixe.com/pricing)（2026-12-31 拉取；188 个 ID、8 折、$5 起充）
