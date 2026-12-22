---
title: "GPT-Ada 做游戏：两周两款可玩原型，600 个能碎的物体，一个木鸭子 4 小时（2026 年 12 月）"
pubDatetime: 2026-12-22T13:00:00Z
modDatetime: 2026-12-22T13:00:00Z
description: "OpenAI 12 月 21 日发布《新一代游戏开发方式》：用 Voyager 首个模型 GPT-Ada 做了《CRITTERZ》电影改编原型和虚幻引擎 5.9 原创《Bite Size Town》，两周完成，约 600 个可破碎物体，木鸭子资产 4 小时（官方称美术师通常要几天到一周），并给出可复制的提示词工作流。"
tags: [openai, gpt-ada, voyager, 游戏开发, 虚幻引擎]
draft: false
ogImage: "../../../assets/images/blog/gpt-ada-game-development-2.png"
---

![OpenAI《新一代游戏开发方式》头图](../../../assets/images/blog/gpt-ada-game-development-2.png)

*OpenAI《新一代游戏开发方式》头图（openai.com，2026-12-21）。*

**2026 年 12 月 21 日**，OpenAI 发布《新一代游戏开发方式》，讲最新模型能给游戏工作室做什么。卖点是一组对比：**两周**做出两款可玩原型，都用了 **GPT-Ada**（OpenAI 通过需要审核的 **Voyager** 计划开放的第一个模型）配合 **Codex**。

## GPT-Ada 在文中做了什么

OpenAI 说 GPT-Ada 能创建可编辑的 3D 世界：角色与地形几何体、纹理、材质、动画、着色器和物理，同时让美术师保留细节控制权。展示了两个项目：

**1. CRITTERZ（电影改编）**：OpenAI 与 Native Foreign、Amersia 的制片人合作，把即将上映的动画长片《CRITTERZ》做成了可玩的小岛。GPT-Ada 根据电影素材和 2D 概念图还原了主角 **Skye** 和小岛，还能为电影里没出现过的情境生成动画（比如 Skye 从池塘爬出后抖水）。用 Codex 做的定制工具 **Character Studio** 可分别调眉毛、眼睑和嘴。任务则是在 3D 地图上用 Codex 里的 GPT-Ada 规划的——官方称把地图和细节交给模型后**约 1 小时**就在试玩这个任务了。游戏是研究预览版，Mac/Windows 可下载，约 1.8 GB。

![《CRITTERZ》主角 Skye：GPT-Ada 根据电影素材与概念图重建的 3D 角色](../../../assets/images/blog/gpt-ada-game-development-cover.webp)

*《CRITTERZ》主角 Skye，GPT-Ada 根据电影素材与概念图重建（openai.com，2026-12-21）。*

**2. Bite Size Town（原创）**：OpenAI 内部小团队在 **虚幻引擎 5.9** 里从零做，事前向 Epic Games 的美术、技术设计、玩法、光照、物理与渲染专家请教过。创意阶段用 ChatGPT 图像 2.6 出概念图；有了 GPT-Ada，一个下午就能玩到多个点子的早期原型，测试数十个原型后选了「从一台小订书机吃木苹果开始，越吃越大，最后能咬掉整栋房子」的玩法。难点在尺度：约 **600 个物体**，每个都要能在不同尺度下逼真地碎裂。

他们给的例子是木制鸭子：GPT-Ada 生成了 3D 模型、**16 个较大碎块和 37 个小碎片**、各自的网格和纹理、衔接的木纹、两面不同的反光、廉价碰撞体，再把嵌套几何体集合接进 Unreal Chaos 物理，并做好咬合动画——全程 **4 小时**；OpenAI 说美术师做同类资产通常要几天到一周。

## 演示工作流：概念图 → 3D → 动画 → 特效

文章还给出单资产任务的提示词示例，并说明推理强度更高、持续模式跑得更久（2h / 4h / 8h / 12h）质量会更好。例子包括：把雪貂宇航员的 2D 概念图变成带骨骼、材质可编辑的 3D 模型；做微重力下的待机、走、跳、落地动画；给磁力靴加特效并生成音效。提示词要求交付 GLB、10 秒环绕视频、可编辑 rig、可离线试玩的 demo 和预览 MP4；示例用 Unity CLI、虚幻引擎和 Blender 制作。

文中引用了 Unity 高级副总裁、首席 AI 官 **Felix Thé** 的评价：模型在空间推理上实现重大飞跃，用中间代码表示 3D 场景让创作者可以从空场景一路搭到一座城。

## 需要记住的边界

- 这是 **OpenAI 自家发布**：「4 小时 vs 一周」「一个下午 vs 数周」是官方对比口径，没有第三方复现。
- 两款都是**原型 / 研究预览**（《CRITTERZ》约 1.8 GB，官方注明部分设备可能跑不起来）。
- GPT-Ada 是受限开放的：通过 **Voyager** 给部分企业与研究机构；OpenAI 给工作室留了意向登记表，没有公开定价。

## 参考来源

- OpenAI《新一代游戏开发方式》（2026-12-21）：https://openai.com/zh-Hans-CN/index/next-generation-game-development/
- OpenAI Voyager（准入计划）：https://openai.com/index/voyager/
