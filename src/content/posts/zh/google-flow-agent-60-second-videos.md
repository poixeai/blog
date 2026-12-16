---
title: "Google Flow 新 Agent：一条对话做出 60 秒多镜头视频"
pubDatetime: 2026-12-16T14:15:21Z
modDatetime: 2026-12-16T14:15:21Z
description: "Google 12 月 15 日改版 Flow Agent：在同一个对话线程里规划镜头表、生成画面、配音、加动态图形并混音，最长 60 秒；改单帧或配音时间点不用整个重做。"
tags: [news, google-flow, ai-video]
draft: false
ogImage: "../../../assets/images/blog/google-flow-agent-cover.png"
---

![Google Flow agent 官方头图](../../../assets/images/blog/google-flow-agent-cover.png)

*配图：Google 官方博客 Flow agent 更新头图（blog.google，2026-12-15）。*

Google Labs 在 **2026 年 12 月 15 日** 推出了改版后的 Google Flow Agent：从「生成单个镜头」变成「在一条对话线程里把多镜头视频规划、生成、配乐和剪辑做完」，时长最长 60 秒。当前在桌面网页版 flow.google.com 面向符合条件的 Google AI Ultra 订阅者早期开放。

## 更新了什么

据官方公告，新 Agent 可以**规划、生成、配乐并编辑最长 60 秒的多镜头视频**：

| 能力 | 说明 |
|---|---|
| 多镜头规划 | 生成完整镜头表，包括参考画面、片段、故事线和影像风格，合成一条成片 |
| 声音 | 生成旁白、添加动态图形（motion graphics），把背景配乐对齐到每个剪辑点 |
| 局部修改 | 单独修某帧或旁白时间点，不用把整个项目重做 |
| 上下文锚定 | 可以把参考图和自家 logo 上传进对话；Agent 能用网页检索和 Google Maps 辅助 |

## 为什么值得注意

AI 视频生成一直卡在「跨镜头一致性」：单个片段都好看，但要串成一条完整的 60 秒故事，还得人工剪辑、反复改提示词、在时间线上拼。Flow 这次的思路是让 Agent 把整个项目保持在上下文里——后期改动只影响局部，不用重启整条流水线。

如果这个流程在真实项目里站得住，AI 视频工具就会从「片段生成器」往「小剪辑团队」演变：镜头表、画面、配音、音乐、节奏都在一条对话里完成。只做单镜头生成的产品，压力会更大。

## 可用性与注意事项

- 这是早期开放，不是全面可用：面向符合条件的 **Google AI Ultra** 订阅者，桌面网页版，flow.google.com。
- 「最长 60 秒」是此次发布中多镜头视频的上限。
- 以上能力描述来自 Google 官方博客（Google Labs 自述），本文没有做独立实测。

## 参考来源

- Google 官方博客《A more helpful creative agent in Google Flow》（2026-12-15）：https://blog.google/innovation-and-ai/models-and-research/google-labs/google-flow-agent-preview/
- Google Flow：https://flow.google.com/
