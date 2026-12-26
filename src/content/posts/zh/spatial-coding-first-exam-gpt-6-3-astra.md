---
title: "Spatial Coding First Exam 论文：给一张照片，让模型写 3D 场景代码——GPT-6.3 Astra 赢了 5 个深度模型，Max 思考贵 7 倍"
pubDatetime: 2026-12-26T11:30:00Z
modDatetime: 2026-12-26T11:30:00Z
description: "新基准 Spatial Coding First Exam（arXiv 2612.39846）要求视觉语言模型把 120 张真实照片重建成可执行的 Blender 场景程序。GPT-6.3 Astra 以 79.51 总分排第一，还打赢了 Depth Anything 3；但把思考档从 High 拉到 Max，单场景成本从 $0.81 涨到 $5.82。"
tags: [vision, benchmark, gpt-6-3-astra, spatial-reasoning]
draft: false
ogImage: "../../../assets/images/blog/spatial-coding-first-exam-gpt-6-3-astra-cover.png"
---

![Spatial Coding First Exam 论文题图](../../../assets/images/blog/spatial-coding-first-exam-gpt-6-3-astra-cover.png)

*论文 Figure 1：120 个场景、12 个 VLM 配置的排名，以及底部的 Sim2Sim2Sim / Real2Sim2Real 流程。来源：arXiv 2612.39846。*

大多数视觉评测还在用「问它这张图里有什么」的方式打分。**Spatial Coding First Exam**（2026 年 12 月 23 日挂上 arXiv）要求的是更难的活：给你一张不是你拍的普通 RGB 照片，写一段 Blender 程序把里面的房间、街道或桌面按**真实米制尺度**重建出来，顺便估出相机内参。程序渲出来之后，用深度、语义和 RGB 三方面跟真值比对打分。

结论是：12 个视觉语言模型配置里，**GPT-6.3 Astra 在 Max 思考档下拿到 79.51 总分第一**，也是唯一一个在两项深度指标上都赢过最强专用深度模型的 VLM。

## 先把设定摊开

| 项目 | 数值 |
|---|---|
| 真实场景 | 120 个（600 张 RGB 图） |
| 数据集 | YCB-Video、GraspNet（桌面）；ScanNet、ScanNet++（室内）；KITTI 2015、nuScenes（驾驶） |
| 三个领域 | 桌面 40、室内 40、驾驶 40 |
| 参评 VLM 配置 | 12 个 |
| 对比的专用深度模型 | 5 个（最强的是 Depth Anything 3） |
| 输入条件 | 未标定单视图、已标定单视图、三视图窄基线 / 宽基线 |

规则卡得很死：不许借用外部深度模型、分割模型、3D 生成模型，也不许检索现成资产，几何、尺度、布局、材质、光照全靠 VLM 自己推；不许把参考图投影或贴图到场景里（否则等于用原图作弊）。允许迭代——执行脚本、看渲染预览、改代码；但一次都没生成有效程序，就算生成失败。

## 分数

论文 Figure 1 和 4.2 节里的核心数字：

| 指标 | GPT-6.3 Astra（Max） | 第二名 / 基线 |
|---|---|---|
| Overall（0–100） | **79.51** | GPT-6 Astra（Max）68.14 |
| AbsRel（越低越好） | **0.082** | Depth Anything 3：0.161 |
| δ1 深度合格率 | **93.0%** | Depth Anything 3：74.1% |
| mIoU（语义） | **68.3%** | 第二 52.5% |
| LPIPS（外观，越低越好） | **0.262** | 第二 0.440 |
| 3D 点误差 | 平均 **1.155 米** | 六个数据集全部最低 |

比 GPT-6 Astra 高 11.37 分，其中 7.43 分来自几何指标。后面依次是 Claude Opus 5.5（High）、Kimi K3.1 Pro（Max）、GPT-6 Astra（High）、HY4（High）、Claude Opus 5（High）、Qwen3.8 Flash（XHigh）、Qwen3.8 Max（High）、DeepSeek v4.1 Flash（High）、GLM-5.3 Flash（Max）、GPT-5.6 Sol（High）。

## 会打进账单的那一段

论文在打分之外还给每个场景估了 API 成本。GPT-6 Astra 从 High 调到 Max 这一组，大概是这周最直观的成本表：

| GPT-6 Astra | High | Max |
|---|---|---|
| Overall | 56.64 | 68.14（+11.50） |
| δ1 深度 | 53.4% | 73.6% |
| mIoU | 51.2% | 62.3% |
| 平均 API 成本 / 场景 | $0.81 | **$5.82** |

**同一个模型、动一个参数，成本 7.2 倍换来 11.5 分。** 120 个场景全用 Max 跑一遍，大约 $700。而这类流程本身还会反复迭代——每次改完代码要执行、要渲染——乘数会落在每一轮上。

![KITTI 2015、ScanNet++、YCB-Video 的重建对比](../../../assets/images/blog/spatial-coding-first-exam-gpt-6-3-astra-2.png)

*同一张输入图的重建渲染：Kimi K3.1 Pro、GPT-6.3 Astra、Claude Opus 5.5，每张下面标 LPIPS。来源：arXiv 2612.39846。*

## 这些数字跟真实机器人有关系吗

论文最后两组实验就是为了回答这个。Sim2Sim2Sim（驾驶、室内导航、桌面操作）里，用深度辅助重建的场景几何误差更低，下游任务总成功率更高。Real2Sim2Real 更狠：把真实湿实验桌面的场景重建出来，在重建场景里规划倒液体的动作，再把这套轨迹搬回真机械臂上执行。也就是说，可执行的场景程序是真有用的，不是渲染得好看；论文还指出下游任务表现主要由几何质量决定，只靠 RGB 重建的效果明显更差。

## 几个不太舒服的地方

**12 个模型里有 5 个不在同一个账单上。** 12 月 26 日查 Poixe 的 188 个 model ID，这 12 个配置里能调用的是 gpt-6.3-astra、gpt-6-astra、gpt-5.6-sol、claude-opus-5、claude-opus-5-5；GLM-5.3 Flash、DeepSeek-V4.1 Flash、Kimi K3.1 Pro、Qwen3.8、HY4 都不在列表里（Kimi 只上到 kimi-k3）。想用一个接口复现整张榜，今天做不到。

**「Max」不是模型名。** 论文里方括号是思考档位，不是另一个 checkpoint。Poixe 上的 ID 就是 `gpt-6.3-astra`，靠 `reasoning_effort` 参数调档——同日实测 low 和 high 的思考 token 数确实不同。这对控成本是好消息，对从论文里直接抄模型名进配置的人是坏消息。

**Overall 再高，误差也是厘米到米级。** 最好成绩的 AbsRel 是 0.082，论文报的 3D 点误差平均 1.155 米。这不是测绘级精度，而且产出是 Blender 脚本不是 mesh——没有 Blender 在链路里，你什么都渲染不出来。

**新基准、自己报分。** 一篇论文、一套 harness、每个配置跑一次，剩下三个量化指标之外还要注意评的 12 个配置里同一家厂商占了好几个。79.51 这个数字，等独立复现之后再当定论更稳。

## 想自己试

Poixe 上 `gpt-6.3-astra` 标价 $8/百万输入、$40/百万输出，按 0.8 倍档位折后是 $6.40 / $32，跟论文里单场景 $5.82 的量级对得上（论文那边还含反复迭代的轮次）。接口就是标准 Chat Completions：`https://api.poixe.com/v1`，图片按 `image_url` 塞进去，代码从文本里拿。真要做，建议先拿论文公开数据集里的一个场景试，别一上来跑一个领域，并且把每一轮修订的 token 数记下来——这类任务的账单就是这样涨起来的。

## 参考来源

- 论文：Spatial Coding First Exam: Evaluating Native Spatial Coding of VLMs in Metric Space，arXiv 2612.39846（2026-12-23 提交）：https://arxiv.org/abs/2612.39846
- 论文 HTML（Figure 1、4.1–4.2 节）：https://arxiv.org/html/2612.39846v1
- Poixe 模型列表（188 个 ID）与价格，2026-12-26 查：https://api.poixe.com/v1/models ，https://poixe.com/pricing
