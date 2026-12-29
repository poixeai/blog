---
title: "一个人 5 天做出 103 分钟《鬼灭之刃》AI 剧场版，被索尼下架：20 万 Kling 积分约 $2,000，1710 万播放"
pubDatetime: 2026-12-29T02:24:00Z
modDatetime: 2026-12-29T02:24:00Z
description: "12 月 26 日，X 用户 @Ezjie2 用 Kling 4.5、Antigravity、Claude 和 Suno，花 5 天、约 20 万积分（约 $2,000）把还没剧场版化的《鬼灭之刃》最终章做成了 103 分钟电影，两天内 1710 万播放，然后被索尼音乐娱乐日本以侵权下架。算一下每秒成片成本，以及为什么「非营利同人」救不了它。"
tags: [ai-video, kling, copyright, ai-anime]
draft: false
ogImage: "../../../assets/images/blog/demon-slayer-ai-fan-film-takedown-cover.jpg"
---

![《鬼灭之刃 无限城篇》官方剧照：蝴蝶忍](../../../assets/images/blog/demon-slayer-ai-fan-film-takedown-cover.jpg)

*《鬼灭之刃 无限城篇》官方剧照（Aniplex / ufotable，来自 Deadline 报道配图）。那部 AI 同人电影改编的是这部剧场版之后的原作最终章。*

**2026 年 12 月 26 日**，X 用户 **@Ezjie2** 发布了一部 103 分钟的 AI 同人电影，改编「日出倒数」篇——那是《鬼灭之刃》原作最终章，ufotable 还没把它做成剧场版。到 **12 月 28 日**，片子已经没了：Aniplex 的母公司索尼音乐娱乐日本以侵犯版权为由，把它从 X 和 YouTube 下架。

下架前，据 IGN 统计，这部片子拿到 **1710 万播放、约 2.1 万赞**，发布不到 48 小时就上了 Variety、Deadline、IGN 的稿子。

## 作者自己说的成本

援引 Variety 转述的发布帖：

> 「我一个人把整部《鬼灭之刃 日出倒数》最终章做成了 103 分钟电影。没有团队，花了大约 5 天、差不多 20 万积分，用了 Kling 4.5、Antigravity、Claude，原创配乐在 Suno 里做。一共生成了 1,519 个片段，这还没算上所有失败的生成。」（原文为英文，这里照译）他还补齐了全片日语配音和英/日文字幕。

工具栈就是：Kling 4.5 出视频，Antigravity（谷歌的编程 Agent）加 Claude 搭流程和写东西，Suno 做歌。下架后，Ezjie 放出了其中两首原创歌的 MV，画面是用 **Gemini Omni 1.2 Flash** 生成的，理由是他「Kling 积分彻底用完了」。

## 把账算一遍

| 项目 | 数字 |
| --- | --- |
| 成片时长 | 103 分钟 = 6,180 秒 |
| 消耗 Kling 积分 | 约 200,000 |
| 按作者自述的约 $2,000 折算 | 约 $0.01 / 积分 |
| 生成片段数 | 1,519 个（不含失败） |
| 平均每段长度 | 约 4.1 秒 |
| 成片每秒成本 | 约 $0.32 |
| 成片每分钟成本 | 约 $19.4 |
| 每百万播放的成本 | 约 $117 |

把每秒成本放到谷歌的价目表旁边看：Gemini Omni 1.2 Flash 视频输出每百万 token $12，720p 折算下来约**每秒 $0.07**，6,180 秒成片按谷歌的价大约是 **$433**。这部同人片的 $2,000 是它的 4.6 倍——但两者不能直接比：$2,000 里包含每一次失败生成，而 Kling 是按积分不是按 token 计费。它说明的是长片里重试有多吃钱：作者说 1,519 个片段是最后进了成片的那些。

## 为什么会被下架

下架请求来自索尼音乐娱乐日本（Aniplex 母公司）。据 IGN，X 上的视频被替换成「应版权方举报，该媒体已被停用」的提示，YouTube 上的上传也一并被移除；Variety 提到 YouTube 上仍有搬运版本在流传。

作者下架后的回应，见 Deadline 和 IGN 引述：

> 「片子被版权方下架了。说实话，连着 5 天没停手、还砸进去不少自己的钱，有点疼。但世界和角色本来就不是我的，这完全是我的问题……昂贵的教训，但值得。下一个项目会从零写我自己的故事，至少下次它真的属于我。」

发布帖里他说这是「纯非营利的同人动画」，「在等官方剧场版的时候图个开心」。非营利不改变角色版权归谁、也不影响版权方发下架通知；商业利害摆在那里，所以反应才这么快：上一部剧场版《鬼灭之刃 无限城篇》北美开画 **$7,060 万**，全球票房接近 **$7.94 亿**（Deadline）。IGN 引的回复也没多少同情——有人指责项目不尊重动画师和声优，Ezjie 回的是「说得对」。

![《鬼灭之刃 无限城篇》官方剧照：炭治郎](../../../assets/images/blog/demon-slayer-ai-fan-film-takedown-2.jpg)

*《鬼灭之刃 无限城篇》官方剧照中的炭治郎（Aniplex / ufotable，来自 Variety 报道配图）。*

## 钱到底花在哪一段

几乎全部 $2,000 都是视频积分。文字那一段——把原作篇章拆成镜头、写上千条提示词、保持角色描写一致、翻字幕——才是流水线里最便宜的部分，也是 API 网关能覆盖的部分。在 Poixe AI 上跑 10 万输出 token 的 `claude-sonnet-5-6`，按平台 8.0 折是 **约 $0.80**（输入 $1.60 / 输出 $8.00 每百万 token）；同站 `gemini-4-neon` 是 $2.40 / $12.00，`claude-opus-5-6` 是 $3.20 / $16.00，$5 起充。

边界要说清楚：Poixe 的公开模型列表（**2026-12-29 为 188 个**）只有文本和图像模型，**没有视频生成模型**。这个项目里视频那一半，仍然要直接买 Kling 积分或者谷歌的 Omni token；Poixe 替掉的是写作、提示词、字幕这半边，按 8.0 折。

## 这一周说明了什么

一个人 5 天、约 $2,000，做出 103 分钟，48 小时 1,710 万播放，然后被版权方一键下架。制作门槛是降下来了，归属问题一点没变。作者自己的总结对所有想拿别人的角色做 AI 电影的人都有用：下次，它真的属于他。

## 参考来源

- [Variety：Sony Takes Down 'Demon Slayer' AI-Generated Fan Movie Due to Copyright Infringement](https://variety.com/2026/film/news/sony-takes-down-demon-slayer-ai-fan-movie-1236985222/)（2026-12-28）
- [IGN：Sony Takes Down AI-Generated Demon Slayer Movie, Creator Responds](https://www.ign.com/articles/sony-takes-down-ai-generated-demon-slayer-movie-creator-responds)（2026-12-29 更新）
- [Deadline：Sony Music Entertainment Japan Pulls Down AI Fan-Made 'Demon Slayer' Pic](https://deadline.com/2026/12/demon-slayer-ai-fan-film-sony-pulled-1237259291/)（2026-12-28）
- 作者 X 帖：[发布帖](https://x.com/Ezjie2/status/2136947595197214846)（已下架，引文见 Variety）、[补充声明](https://x.com/Ezjie2/status/2137168501357875650)、[下架回应](https://x.com/Ezjie2/status/2137626265913905273)
- [Gemini API 定价 — Gemini Omni 1.2 Flash](https://aistudio.google.com/docs/pricing#gemini-omni-1.2-flash) 与 [Omni 模型页](https://aistudio.google.com/docs/models/gemini-omni-flash)（每秒折算，2026-12-28 读取）
- Poixe AI 价格数据：`https://backend.poixe.com/api/tool/price_v2` 与 `https://api.poixe.com/v1/models`（2026-12-29 查询）
- [Poixe AI 价格页](https://poixe.com/pricing)
