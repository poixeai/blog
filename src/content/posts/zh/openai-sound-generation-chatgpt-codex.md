---
title: "OpenAI 给 ChatGPT 和 Codex 加了声音生成：一句提示出音效、环境声和配乐，但 API 还用不了（2026 年 12 月）"
pubDatetime: 2026-12-24T09:20:00Z
modDatetime: 2026-12-24T09:20:00Z
description: "2026 年 12 月 23 日 OpenAI 上线了专门做声音生成的模型，ChatGPT 和 Codex 里用一句话就能生成带时序的立体声音效、环境声、纯音乐和配音。只对付费套餐开放、ChatGPT 里要用 Work + 高推理，而且 API 目前不支持——写了它的能力、实测数据和几个会让人抓狂的限制。"
tags: [openai, chatgpt, codex, 声音生成, api]
draft: false
ogImage: "../../../assets/images/blog/openai-sound-generation-chatgpt-codex-cover.jpg"
---

![长时间曝光下两束激光画出的声波驻留图形](../../../assets/images/blog/openai-sound-generation-chatgpt-codex-cover.jpg)

*两种颜色的激光在振动镜面上画出的驻波图形——声波的可视化版本，也是声音生成模型要在「脑子里」构建的东西。图片：Amanda.yuu，CC BY 4.0，来自 Wikimedia Commons（2019 Wiki Science Competition）。*

OpenAI 在 **2026 年 12 月 23 日**的 ChatGPT 更新日志里加了一条很短的更新：「在 ChatGPT 和 Codex 里给项目加声音」。这句话下面其实是一个专门做声音生成的模型，不是让文本模型「描述一下音效」。它能把**高保真立体声的音效、环境声、纯音乐和按脚本念的台词**写进你的项目，而且你说「什么时候响」，它就什么时候响。

官方帮助中心给的例子基本就是全部卖点：*「整个场景加轻轻的雨声，闪电亮起时打一声雷。」* 想改也还是用自然语言：*「雨声小一点，雷声推迟两秒。」*

## 它到底能生成什么

| 输出类型 | 支持 | 说明 |
|---|---|---|
| 音效 | 支持 | 可叠加到已有项目或新项目 |
| 环境声 | 支持 | 雨声、室内底噪、人群声这类持续铺底 |
| 纯音乐 | 支持 | 描述乐器、情绪和出现时间 |
| 台词 / 旁白 | 支持 | 用合成音色按脚本念 |
| 独立歌曲 / 歌词 / 演唱 | 不支持 | — |
| 模仿某位音乐人的风格 | 不支持 | 只能描述风格，不能点名 |
| 声音克隆 | 不支持 | 只有合成音色 |
| 上传音频、参考片段、编辑已有录音、降噪 | 不支持 | 只吃文字、只出新音频 |

最后一行最容易被忽略。**它不是音频编辑工具**：不能上传一段糙录让人去降噪，也不能拿一段音频当参考风格。输入只有文字，输出只有新生成的声音。

## 哪里能用，代价是什么

- **套餐**：所有付费 ChatGPT 套餐，网页端和桌面端，全球逐步开放，符合条件的账号默认开启。免费版没有。
- **在 ChatGPT 里**：必须用 **Work** 模式并打开高推理（higher reasoning）。Instant 模式下用不了。
- **额度**：声音生成消耗你套餐的用量额度。OpenAI 没有单独公布「每个套餐能出多少段」，所以现在没人能给你一个准确数字。
- **在 Codex 里**：直接在项目里要声音。命令行版里它以名为 Sound 的插件形式出现，实测者说可以直接用 `$audiogen:generate-audio` 调用。

OpenAI 说这套能力在所有推理模型上都能用，但和 **GPT-6.3 Astra** 搭配最强——因为它能看画面、听结果，把声音对上画面节拍，再逐个修音效。逻辑很简单：能看见视频的模型，才谈得上让雷声跟闪电对齐。

## 第三方实测的数据

12 月 24 日一篇上手评测（Sulat）给了几个值得先知道的数字：

- **单段大约最长三分钟**（评测者实测；公开帮助页没写最大时长）。
- **时间点很准**：三段素材九个定时音效，实际起始时间全部落在要求时间 ±0.2 秒内，其中六个误差在 0.17 秒以内。
- **改比重新生成便宜**：要求「雨声小一点、加一声雷」，模型只重新生成了雷声那一段，其余音轨重新混了一遍，用时约 50 秒。
- **每段都嵌了 Google DeepMind 的 SynthID 水印**；评测者也提到 OpenAI 的 Sound System Card 里说，片段很短或者几段混在一起时，水印更难检出。

时长和定时这些数字当一位评测者的观察看，不是官方规格。OpenAI 自己的安全数据（合成评测集上输入 + 输出双分类器合计拦截率 98.7%）来自系统卡，同样没有被第三方复现。

## 关键问题：API 没有

OpenAI 帮助页写得很清楚：**这项声音生成能力目前不通过 API 提供**。没有公布模型 ID，没有 token 单价，也没有 `/v1/audio/sound` 之类的接口。想做产品的话，今天唯一的入口就是：找个真人（或 Agent）在付费套餐的 ChatGPT / Codex 里操作。

中转这边暂时也补不上这个缺口：2026 年 12 月 24 日实测 Poixe 的 `/v1/models` 共 188 个模型 ID，没有任何声音生成模型。等 OpenAI 真开了 API，流程通常是这样——新 ID 出现在 `/v1/models` 里，`https://api.poixe.com/v1` 一把 Key 就能和平常的文本模型一起调。但今天要跑原型，比较务实的拆法是：声音在 ChatGPT / Codex 里生成，把素材写死进项目，其余逻辑照旧走 API。

如果现在就要从 API 出音频，那是另一个市场：语音转写和 TTS 已经有公开定价（比如 Mistral 的 Voxtral 系列，价格看我们这篇 [Voxtral 3.1 定价拆解](/blog/posts/zh/voxtral-3-1-api-pricing/)），但它做的是转写或配音，不是音效设计，替代不了这里的东西。

## 值得一试，但很难拿来做产品

对创作者来说，这确实省事：给游戏、视频、动画配音效和环境声，不用再翻素材库，而且能按画面节拍对时间——「闪电亮时打雷」这类要求总算能听了。对开发者来说，它现在更像演示而不是基础设施：没有模型 ID、没有价格，你应用里的声音层就只能卡在聊天窗口后面。

**结论**：能力是真的，控制粒度也罕见地具体（叠加、对时间点、选择性重新生成）；限制同样具体——没 API、没免费额度、不能唱、不能克隆声音、不吃音频，而且硬依赖高推理额度。

## 参考来源

- OpenAI 帮助中心 · ChatGPT 更新日志（2026 年 12 月 23 日）：https://help.openai.com/en/articles/6825453-chatgpt-release-notes
- OpenAI 帮助中心 · Generating sound in ChatGPT and Codex：https://help.openai.com/en/articles/20001764-generating-sound-in-chatgpt-and-codex
- OpenAI 开发者社区公告（2026 年 12 月 24 日）：https://community.openai.com/t/sound-generation-in-chatgpt-and-codex/1447015
- Sulat 上手评测（2026 年 12 月 24 日）：https://news.sulat.com/2026/12/24/chatgpt-codex-sound-generation/
- Poixe AI 模型列表（2026-12-24 实测 188 个 ID）：https://api.poixe.com/v1/models
- 封面图：Visualization of Sound Waves - 7 of 10，作者 Amanda.yuu，CC BY 4.0，Wikimedia Commons：https://commons.wikimedia.org/wiki/File:Visualization_of_Sound_Waves_-_7_of_10.jpg
