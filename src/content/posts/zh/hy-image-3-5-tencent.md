---
title: "腾讯混元 Hy Image 3.5 正式版：2K 一张只要 0.2 元，透明底、组图和「圈哪改哪」都补上了"
pubDatetime: 2026-12-17T22:12:00Z
modDatetime: 2026-12-17T22:12:00Z
description: "腾讯混元 Hy Image 3.5 正式版 12 月 17 日发布：腾讯云 API 2K 图 0.2 元/张（国际站 0.032 美元），输入不收费；新增视觉指代、透明底 PNG、组图生成，最多 5 张参考图。附与 Poixe 上 Nano Banana 的价格对照。"
tags: [tencent, hy-image, image-generation, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/hy-image-3-5-cover.png"
---

![腾讯混元 Hy Image3.5 正式版发布页封面](../../../assets/images/blog/hy-image-3-5-cover.png)

*腾讯混元 Hy Image3.5 官方发布页，2026 年 12 月 17 日。图片来源：hunyuan.tencent.com。*

腾讯混元 12 月 17 日把 9 月的 Hy Image3.5 preview 转正了——**Hy Image3.5 正式版**上线。最抓人的还是价格：腾讯云 API 出 2K 图 **0.2 元/张**，国际站 0.032 美元/张，**输入不收费，只对输出图片计费**。

## 正式版比预览版多了什么

三项新能力，针对的都是「靠图吃饭」的人——不是生成一张就完事，而是要反复改：

- **视觉指代**：直接在图上框选、涂抹，用箭头标方向或者画草图，模型只改你圈出来的区域，不用写一大段坐标描述。
- **透明图**：直接输出带 Alpha 通道的透明底图，也能高精度抠图和拆图层。官方说内部评测里发丝、烟雾和玻璃、薄纱这类半透明材质的保留度在同类模型里最好——这是自报数据，不是第三方榜单。
- **组图**：给一个核心创意，一次出一组风格统一的图——同一产品在不同场景、同一主视觉的多种配色、同一角色的不同表情，或者一段连续分镜。

基础能力这边也都在：文生图、图生图，单次最多 **5 张参考图**，多种尺寸比例，最高 **2K**，支持带历史上下文的多轮编辑；提示词支持英语、日语、韩语、法语等 10 多种语言，画面里的文字也能渲染。

![官方发布页的 Hy Image 3.5 文生图示例：红色羽毛耳环的侧脸人像，来自页面公开的中文提示词](../../../assets/images/blog/hy-image-3-5-2.jpg)

*官方发布页的示例图之一：按长段中文提示词生成的人像，发丝飘动方向、红色羽毛耳环都是提示词里指定的。图片来源：腾讯混元。*

## 官方给的数字

腾讯组织了数百名设计师做盲测对比预览版：综合提升 **+30%**，拆开是文生图 +20%、图生图 +27%、多轮一致性提升近 50%。官方对自己的定位说得挺实在：国内第一梯队，大幅领先 Kling Image 4.0，和 Seedream 5.5 整体持平，跟 GPT-Image 2.6 在指令遵循和画面美感上还有差距。

在 Agentic 创作那边，模型能把一张成品图拆成深度图、法线图、实体遮罩和透明图——这是把静态图片交给智能体做成可交互页面或应用的前置素材。

## 价格：和 Nano Banana 摆在一起看

| | Hy Image 3.5 | nano-banana | nano-banana-2 | nano-banana-pro |
|---|---|---|---|---|
| 在哪调 | 腾讯云 API | Poixe AI（Gemini Content） | Poixe AI | Poixe AI |
| 官方价 | 0.2 元 / 2K 图；国际站 $0.032 | 图像输出 $30 / 百万 Token，1024² 约 $0.039 | 图像输出 $60 / 百万 Token | 图像输出 $120 / 百万 Token |
| 计费口径 | 只收输出图片，输入免费 | 输入 + 文本输出 + 图像输出 | 同左 | 同左 |
| Poixe 8 折后 | 未上架（12-18 查） | 1024² 约 $0.031 | — | — |
| 最高输出 | 2K | 1K | 4K | 4K |
| 参考图 | 最多 5 张 | 最多 3 张 | 最多 14 张 | 最多 14 张 |

大白话：腾讯云上 2 毛钱一张 2K 图，Poixe 上敲完 8 折的 Nano Banana 一张 1024² 约 0.031 美元，钱差不多、像素差四倍。反过来 Nano Banana 的优势是省事——同一个 Poixe Key 就能和聊天、编程模型一起调，参考图还多。Poixe 的 `/v1/models`（12 月 18 日实测 185 个模型）里没有腾讯条目，想用 Hy Image 3.5 得另开腾讯云账号。Nano Banana 三兄弟的单价和算法在那篇 [Nano Banana API 指南](/blog/posts/zh/nano-banana-api-guide/) 里。

## 去哪儿调

API 已经上了 **腾讯云 TokenHub** 和腾讯云 **WAND**（媒体处理 MPS + 云点播 VOD）。站内这边，元宝、WorkBuddy、Miora、腾讯妙思、ima、WorkRally、OnSolo、LAP 都已经接上。要注意的是：发布页没写视觉指代、透明图这些新能力对应的 API 参数名，它们是否全部通过 API 开放、怎么计费，动手之前得去腾讯云文档核对一下。

## 参考来源

- 腾讯混元，[Hy Image3.5 正式版发布](https://hunyuan.tencent.com/research/hy-image35?langVersion=zh)（2026-12-17，价格表与能力清单）
- 科创板日报，[腾讯混元发布图像生成模型 Hy Image3.5](https://www.cls.cn/detail/2565434)；量子位，[腾讯混元发布 Hy Image3.5](https://www.qbitai.com/2026/12/517675.html)（2026-12-17）
- Poixe AI，[模型列表](https://api.poixe.com/v1/models)、[价格](https://poixe.com/pricing)、[Nano Banana API 指南](/blog/posts/zh/nano-banana-api-guide/)（2026-12-18 核对）
