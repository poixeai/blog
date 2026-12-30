---
title: "阿里 Qwen-Audio-4 三连发：全双工 Live、TTS 双榜第一、ASR 153 语种，API 低至每分钟 0.18 元（2026 年 12 月）"
pubDatetime: 2026-12-30T06:12:00Z
modDatetime: 2026-12-30T06:12:00Z
description: "12 月 30 日阿里把新一代语音模型拆成三款：Qwen-Audio-4-Live（原生全双工）、Qwen-Audio-4-TTS（Artificial Analysis 语音合成榜 Quality Elo 1370 第一）、Qwen-Audio-4-ASR（153 种语言、重点语种错误率降 42.2%）。三款都已上千问 AI 平台 API，目前只公布了 Live 的价格：低至每分钟 0.18 元。"
tags: [qwen, 语音模型, api-pricing, 阿里, 语音]
draft: false
ogImage: "../../../assets/images/blog/qwen-audio-4-voice-models-cover.jpg"
---

![Artificial Analysis 语音竞技场偏好 Elo 榜（2026-12-30）](../../../assets/images/blog/qwen-audio-4-voice-models-cover.jpg)

*Artificial Analysis 的 Provider Voice Arena：Qwen-Audio-4-TTS 以 Elo 1370 排第一，比 Qwen-Audio-3.1-TTS-Plus 高 1 分。截图由 IT之家在 2026-12-30 转载。*

12 月 30 日，阿里发布新一代语音模型 **Qwen-Audio-4** 系列。跟以前一个模型管全部不同，这次直接拆成三款专项模型：**Live** 负责实时全双工对话，**TTS** 负责语音合成和声音复刻，**ASR** 负责语音识别与分角色转写。三款都已上千问 AI 平台提供 API；Artificial Analysis 的语音合成榜上，Qwen-Audio-4-TTS 目前是质量最高的一位，Quality Elo 1370。

| 模型 | 干什么 | 关键数字 | 公开价格 |
|---|---|---|---|
| Qwen-Audio-4-Live | 原生全双工语音对话，边聊边跑任务 | FDB 全双工评测 6 项拿 5 项第一 | 低至 0.18 元/分钟 |
| Qwen-Audio-4-TTS | 语音合成、声音复刻 | Quality Elo 1370，Artificial Analysis 第一 | 未公布 |
| Qwen-Audio-4-ASR | 识别、实时分离多说话人 | 153 种语言；16 个重点语种错误率降 42.2% | 未公布 |

## Live：一边说话，一边把活干了

Qwen-Audio-4-Live 是**原生全双工**模型——边听边说，不靠 VAD 静音切片轮流抢麦。官方说它会结合上下文、语气和停顿，自己判断什么时候该听、该接话或主动介入。

比延迟更有意思的是前后台协同：前台继续跟你聊，后台异步执行复杂任务，你可以随时插话补充条件、改参数甚至取消。阿里把这叫「言出码随」的语音编程——你嘴上说改一句，跑着的任务就跟着改。做客服、座舱、办公 Agent 的团队，真正该测的不是首包延迟，而是**新指令进来后后台任务有没有真的照做**。

在覆盖自然接话与停顿处理的三大真实场景 FDB 全双工评测里，阿里称它超过 GPT-Live-1.2 和 SeedDuplex，六项指标拿下五项第一。

## TTS：榜单双第一

TTS 支持 **138 种语言、24 种方言**，新增 7 种中英文口音。官方 DRAMA-Eval 数据：中文错字率 **2.16%**、英文词错误率 **3.69%**，参评模型里最低。

第三方数据更硬一点：Artificial Analysis 把它列为语音合成质量第一（**Quality Elo 1370**），排在 Qwen-Audio-3.1-TTS-Plus、Mistral Voxtral 3-TTS、Eleven v4 之前；另一个用同一批参考音色盲测的 Controlled Voice Arena 榜，它同样第一，**Elo 1274**（95% 置信区间 1255–1293）。

![Artificial Analysis Controlled Voice Arena 语音竞技场偏好 Elo 榜（2026-12-30）](../../../assets/images/blog/qwen-audio-4-voice-models-2.jpg)

*Controlled Voice Arena：同一批 8 个克隆音色横向比，Qwen-Audio-4-TTS 以 Elo 1274 第一（95% CI 1255–1293）。截图由 IT之家在 2026-12-30 转载。*

## ASR：153 种语言，还能看屏幕

ASR 可识别 **153 种语言**，并原生支持多人场景下的实时分角色转写，不用再单独跑一遍说话人分离。16 个重点语种的识别准确率上，平均错误率比上代**降了 42.2%**。

一个有意思的能力是**视觉上下文**：把共享屏幕里的 PPT、文档一起给它看，模型就能靠屏幕上的字认出光靠听辨不出来的专业术语、英文缩写和产品型号，而不是瞎猜。官方说「出口即成章」的书面化润色已经在千问办公、钉钉规模化上线。

## 怎么用，多少钱

三款都通过千问 AI 平台提供 API，也可以在 CosyVoice 里直接体验。价格目前只公开了一档：**Qwen-Audio-4-Live 每分钟低至 0.18 元**。截至发稿，Artificial Analysis 页面上 Qwen-Audio-4-TTS 的每百万字符价格是空的，中文报道里也没给出 TTS 和 ASR 的价签。

上手前有三点要留神：

- **部分后训练跑在国产芯片上。** 阿里说其中部分后训练在平头哥**真武 810** 上完成，单卡每小时能处理 465 万 token 和 60 小时语音。这是能力信号，不是你能直接比的规格表。
- **没有官方技术公告。** 这次发布是通过财经和科技媒体传出来的，发稿时没找到带模型 ID、上下文长度、速率限制的官方文档页。写进代码前先去平台上确认模型 ID。
- **榜单多为自测。** FDB 全双工排名和 DRAMA-Eval 错字率都是阿里自己的口径，第三方的是 Artificial Analysis 的 Elo。

顺便说下文本网关的现状：Poixe AI 的 `/v1/models` 在 2026-12-30 返回 **188 个模型 ID**，里面没有 Qwen-Audio-4——它是文本、图片、视频网关，没有语音端点。做语音优先的产品，最好把语音供应商和文本网关分开规划，别指望一个 key 全包。

## 参考来源

- IT之家，[用自研真武 810 练出世界最强音：阿里 Qwen-Audio-4-TTS 模型登顶权威 AI 榜单双第一](https://www.ithome.com/1/049/656.htm)（2026-12-30）
- 新浪科技，[阿里发布新一代语音模型 Qwen-Audio-4 系列](https://finance.sina.com.cn/7x24/2026-12-30/doc-inkfwqes1496656.shtml)（2026-12-30）
- 凤凰网科技，[阿里发布 Qwen-Audio-4 系列语音模型 含 Live、TTS、ASR 三款](https://tech.ifeng.com/c/8zH6hHHfaA7)（2026-12-30）
- Artificial Analysis，[Text to Speech 榜](https://artificialanalysis.ai/text-to-speech)（2026-12-30 访问，Quality Elo 1370）
- Poixe AI，[`/v1/models`](https://api.poixe.com/v1/models) 与 [价格页](https://poixe.com/pricing)（2026-12-30 拉取，188 个 ID、8.0 折、$5 起充）
