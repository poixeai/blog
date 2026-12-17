---
title: "Google 发布 Lyria 4：先写歌单再生成，能单独改一段、换乐器，$0.10 一首"
pubDatetime: 2026-12-17T06:23:00Z
modDatetime: 2026-12-17T06:23:00Z
description: "Lyria 4 是 Google 12 月 15 日发布的新音乐模型：先输出带时间戳的歌曲结构（歌单），再据此生成；支持上传自己的录音当参考、局部改写某一段、换乐器、换曲风、翻译歌词。Gemini API 定价 $0.10 一首。"
tags: [lyria, google, music-generation, model-release]
draft: false
ogImage: "../../../assets/images/blog/lyria-4-cover.png"
---

![Google Lyria 4 发布主视觉](../../../assets/images/blog/lyria-4-cover.png)

*图：Google 官方 Lyria 4 发布图（blog.google，2026-12-15）。*

Google 在 2026 年 12 月 15 日发布了 **Lyria 4**。这次的重点不是「一句话生成一首歌」，而是**能改**：以前的音乐模型给一段提示、吐一段音频，哪个小节不对就只能重来；Lyria 4 会先写出一份带时间戳的**歌单（Song Plan）**——段落、BPM、乐器、过渡、歌词——然后照着这份结构生成，所以你可以只改其中一段、只换一件乐器，甚至整首换曲风，其余部分不动。

它正在 Google Flow Music、Gemini API（模型 ID `lyria-4`）、Google AI Studio、Gemini App（面向符合条件的 Google AI Ultra 订阅者）和 YouTube Dream Track 陆续上线；Gemini for business 是 API 私有预览。

## 先有歌单，再有第一个音符

Lyria 4 会先把音频拆成带时间戳的段落，识别每段的乐器、过渡、速度、风格和歌词。生成音频之前，它先生成一份结构化大纲，把 intro、build-up、主歌、副歌、桥段、结尾排好，长度覆盖 **45 秒到 5 分钟**（模型卡注明默认输出上限约 3 分钟）。

![Lyria 4 官方博客里的 Song Plan 示例：48 秒、92 BPM 的《Cool Right Down》，分 Verse 1、Pre-Chorus、Chorus 三段并带歌词](../../../assets/images/blog/lyria-4-2.webp)

*图：Google 官方博客的 Song Plan 示例——一首 48 秒、92 BPM 的歌分成带时间戳的三段，每段配编曲提示和歌词（blog.google）。*

这份歌单是实用的关键：结构是显式的，所以你听完之后可以直接用自然语言指挥它改某一段，而不是整首重抽。

## 用自己的录音当起点

Lyria 4 不一定要从文字开始。你可以上传鼓点、吉他 riff、合成器旋律、人声片段、哼唱的旋律，或者 5–20 秒的风格片段作为参考，再在它周围一层层加乐器，或直接锚定这个片段生成完整编曲；也可以把哼出来的旋律变成一件乐器。

注意一个限制：**Gemini API 只支持上传器乐，不允许上传人声**。官方博客的脚注说，人声、哼唱和语音上传因产品和地区而异——想上传自己唱的部分，目前要走 Flow Music。

## 编辑能力：分段、分轨、换曲风、换语言

- **局部重做（in-painting）**：选中一个时间窗口，重写歌词或重做这段器乐，其余部分保持不变。
- **分轨编辑**：围绕人声或旋律，抽出、替换或重新编排某一层乐器；也能做保留人声、替换伴奏的翻唱版。
- **整首换曲风**：Google 给的例子是把 Island Pop 改成 R&B，旋律和人声保持不动。
- **歌词翻译**：副歌或整首歌词可在英语、西班牙语、法语、意大利语、葡萄牙语、日语之间翻译，同时保留歌手的音色、旋律和节奏。
- 输出 **48 kHz 立体声**，可以把 15 秒的动机扩展成完整编曲。

## 价格

Gemini API 价格页上，**Lyria 4（Full Song）每首 $0.10**，按请求计费，每一次编辑也算一次请求；被拦截的请求不计费，这个模型没有免费档。

| 模型 | 价格 | 免费档 |
|---|---|---|
| Lyria 4（Full Song） | 每首 $0.10 / 每请求 | 无 |
| Lyria 3.5（Full Song） | 每首 $0.08 | 无 |
| Lyria 3 Clip Preview（30 秒） | 每首 $0.04 | 无 |
| Lyria 3 Pro Preview（Full Song） | 每首 $0.08 | 无 |

因为每一次编辑都是单独的请求，账单差不多就是你迭代几轮：同一首歌改十次，大约一美元。和一遍遍重抽五分钟成品比，这个按次收费其实是在鼓励你多改。

## 安全和官方承认的短板

每首生成或编辑的曲子都带不可感知的 **SynthID** 音频水印，可以在 Gemini App 或 SynthID 检测站验证。提示里点名某个艺人时，模型只当作宽泛的灵感参考；在 API 上，提到某些艺人或歌曲的提示会被拦截。训练数据方面，Google 说使用的是 YouTube 和 Google 有权使用的素材。

官方也列了还在改进的地方：密集混音里很短小的局部修改、精细的混音调整、复杂拍号变化，以及部分语言的歌词发音。输入只支持文字和音频。

## 中转站能调 Lyria 4 吗

2026 年 12 月 17 日实测：Poixe AI 的 `/v1/models` 返回 186 个模型，里面没有任何 Lyria 的 ID，所以目前通过聚合网关调不到 Lyria 4。要用它得去 Google AI Studio 申请 Gemini API key，按上面的每首 $0.10 计费。文本和编码类模型走 Poixe AI 有 8.0 折和 106 个免费模型，但音乐生成现在只能直接买 Google 的。

## 参考来源

- Google 官方博客：Lyria 4 — https://blog.google/innovation-and-ai/models-and-research/google-deepmind/lyria-4/（2026-12-15）
- Lyria 4 登陆 Google Flow Music — https://blog.google/innovation-and-ai/models-and-research/google-labs/introducing-lyria-4/
- Gemini API 价格页 — https://ai.google.dev/gemini-api/docs/pricing（2026-12-17 核对）
- Lyria 4 模型页 — https://deepmind.google/models/lyria/
- Lyria 4 模型卡 — https://deepmind.google/models/model-cards/lyria-4/
- Poixe AI 模型列表 — https://api.poixe.com/v1/models（186 个模型，2026-12-17 实测）
