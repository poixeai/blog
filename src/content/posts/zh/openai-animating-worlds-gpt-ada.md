---
title: "OpenAI 的 Animating worlds：GPT-Ada 用代码和 3D 工具做「能逐项改」的动画（2026 年 12 月）"
pubDatetime: 2026-12-24T12:10:00Z
modDatetime: 2026-12-24T12:10:00Z
description: "OpenAI 12 月 23 日发文介绍 Animating worlds：Voyager 计划的 GPT-Ada 写代码加专业 3D 工具，做出来的不是视频文件而是可编辑的 3D 世界——角色、灯光、镜头、音效都能单独改。文中给了 9 百万流体网格、0.14 毫米表面张力、1200 万条光路的具体镜头，也留下了没公开的部分。今天能用什么、Poixe 上怎么调同类模型。"
tags: [openai, gpt-ada, voyager, 动画, 3d]
draft: false
ogImage: "../../../assets/images/blog/openai-animating-worlds-gpt-ada-cover.jpg"
---

![OpenAI Animating worlds in Voyager 主图](../../../assets/images/blog/openai-animating-worlds-gpt-ada-cover.jpg)

*OpenAI《Animating worlds in Voyager》的头图（openai.com，2026-12-23）。左边是线框场景，右边是渲染成片。*

OpenAI 在 2026 年 12 月 23 日发了 [Animating worlds](https://openai.com/index/animating-worlds/)，算 12 月 21 日那篇[游戏开发文](https://poixeai.github.io/blog/posts/zh/gpt-ada-game-development/)的动画版：同一个模型 GPT-Ada，同属 [Voyager 计划](https://openai.com/index/voyager/)——只给少数公司和研究机构提前开放。

一句话概括这篇稿子的卖点：给艺术家的不是一个视频文件，而是一个用代码搭出来的 3D 世界，里面每一块之后都能单独改。

## GPT-Ada 到底做了什么

官方原话是，GPT-Ada 能写代码、并用专业 3D 工具做出动画片里的角色、环境和镜头运动。因为每个元素是分开寻址的，改灯光、把角色的笑容往后挪几帧、换材质、移动机位，都不用动别的东西。OpenAI 自己的说法是：艺术家可以在整个制作过程里回头改创作决定，试另一个方向，同时保留已经满意的细节。

页面用一组可交互的片子把这件事讲实了：用方向键选片，按 Enter 在同一条镜头的**渲染图**和**线框网格（mesh）**之间切换，能直接看到画面底下的几何体。底下确实是资产、不是潜变量，这正是整个流程能被手动改的前提。

## 这是仿真问题，不是画画问题

全篇最有信息量的是几个数字，说的是为了让某个特定镜头成立，模型要仿什么。它们分别落在不同的物理尺度上：

| 镜头 | 要仿的东西 | 文中数字 |
| --- | --- | --- |
| 乘升降梯去冰层下的城市 | 流体网格里的水流，用来算升降梯尾迹里的气泡；玻璃窗两个面的折反射 | 900 万个网格单元 |
| 露珠脱离叶片 | 重力与表面张力，还算上风把叶片压弯 | 0.14 毫米分辨率 |
| 两只鸟在锈掉的机器里筑巢 | 巢材按纤维建模，每种纤维的刚度、空气阻力不同 | 4 种纤维 |
| 空间站坠落穿过木星云层 | 闪电照亮云层的光路，加上帆松脱瞬间的速度与自转 | 超过 1200 万条光路 |
| 把红围巾送到山羊角上 | 模型编排布料受力，由一整段连续仿真解出，包括挂上羊角那一刻 | — |

这些都不是图形性能指标：没有 fps、没有分辨率、没有面数、没和任何商用渲染器对比。数字只说明模型在做哪种推理——它在写仿真，不是在采样像素。

## 用说话改镜头

「Making a scene your own」一节用一部叫 *The Carry* 的片子演示迭代循环：Salt 走向 Bell，变成三角龙，长出一根弯角，最后变成一台机器。页面把产出这条线索的 11 句指令全列了出来：

1. 夕阳时给山谷打光
2. 给山谷种满树
3. 来一场暴雨
4. 把红沙扫过沙丘
5. 加雪和羽毛冠
6. 冠上再加铜刺
7. 给恐龙三只角
8. 改成弯角加颈盾
9. 花纹涂成蓝色
10. 镜头推近到眼睛
11. 把恐龙做成机械的

每一行都是一句话的提示词，不是拖滑块。OpenAI 说艺术家可以这样一直对话迭代，什么时候对话不是最快的路了，就自己接管手动改。

声音也一样处理。音效会按动作的时间点和物理去对，在 *The Manta Express* 那一段，页面直接给了一条音频时间轴，可以单独 Solo 某一轨。流程还是那一套：先用提示词要几个版本，再手动精修。

![The Manta Express 里魔鬼鱼和小型潜艇](../../../assets/images/blog/openai-animating-worlds-gpt-ada-2.jpg)

*文中动画短片《The Manta Express》的一帧。图片来源：OpenAI。*

## 文中没写的东西

留白比正文更值得读，因为它是一个 preview，不是产品发布：

- **没有获取方式。** GPT-Ada 不在任何 API 里，也不在 ChatGPT 里。Voyager 只对选定的公司和研究机构开放，入口是[一张联系表单](https://openai.com/form/voyager/)，价格、排队规则、上线时间一律没提。
- **没有点名工具链。** 最具体的说法就是「专业 3D 工具」。没写渲染器、没写场景格式、没写导出路径，也没说它写的脚本人类 TD 能不能看懂。
- **没有镜头耗时和成本。** 一个镜头要多久、要迭代几轮、哪些环节还靠人手，全都没给。
- **「哪里不行」只说了有，没说是什么。** 官方说动画师帮他们看到了模型哪里有用、哪里还不够，但具体短板一个没列。那就只能把画廊当日最优解看。
- **仍然是厂商自述。** 模型是 OpenAI 做的、也是 OpenAI 卖的，样例由 OpenAI 挑选，计划之外还没有独立动画师发过逐帧评测。

比较稳的读法是：这说明会写代码的模型能把真实 3D 管线推到能出成片的程度，而且产物在资产层面是可编辑的。它不说明哪家工作室能把一部片整个交出去，也不说明模型能顶掉绑定师。

## 现在想上手，能用什么

GPT-Ada 调不到，但它底下那项能力——强编码模型帮你写几何、物理脚本和管线胶水——现在就能用。Poixe AI 上可以用标准 OpenAI 兼容入口 `https://api.poixe.com/v1/chat/completions`，把 `model` 填成 `gpt-6.3-astra` 或 `gemini-3.1-pro-preview` 这类旗舰编码模型，让它写 [Blender bpy](https://docs.blender.org/api/current/) 脚本：搭网格、给镜头做动画、跑一遍物理烘焙。同一把 key，换 `model` 一个字段就能换模型对比同一个提示词的输出，具体单价见 [poixe.com/pricing](https://poixe.com/pricing)。

## 参考来源

- 官方：[Animating worlds — OpenAI](https://openai.com/index/animating-worlds/)（2026-12-23）
- 官方：[OpenAI Voyager](https://openai.com/index/voyager/)
- 官方：[The future of game development — OpenAI](https://openai.com/index/next-generation-game-development/)（2026-12-21）
- 官方：[Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [价格页](https://poixe.com/pricing)（2026-12-24 核对）
