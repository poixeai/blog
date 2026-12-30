---
title: "字节 SeedWorld 1.0 Preview 是什么：可编程世界模型，键鼠和一句话就能操控（2026 年 12 月）"
pubDatetime: 2026-12-30T02:00:00Z
modDatetime: 2026-12-30T02:00:00Z
description: "字节 Seed 12 月 29 日晚发布 SeedWorld 1.0 Preview：能设场景规则、拖物体轨迹、让镜头穿过冻结的瞬间，还带原生音效。目前只给受邀企业，没有公开 API、没有价格、没有开源权重。"
tags: [seedworld, world-model, bytedance, ai-video]
draft: false
ogImage: "../../../assets/images/blog/seedworld-1-0-preview-cover.png"
---

![ByteDance SeedWorld 概念图：一张平面风景延伸成有空间深度的三维世界](../../../assets/images/blog/seedworld-1-0-preview-cover.png)

*SeedWorld 官方发布图：从一张平面图片延伸出带空间深度的场景。来源：字节 Seed 博客，2026-12-29。*

2026 年 12 月 29 日晚，字节跳动 Seed 团队发布 SeedWorld 1.0 Preview。它卖的不是「生成一段更好看的视频」，而是一个能编程的世界模型：你自己定场景规则，然后分别控制空间布局、物体运动、相机视角和事件逻辑。

Seed 把它叫 **Programmable World Model（可编程世界模型）**，并称同一套控制能力可以开放成接口，供下一代世界模型使用。这句话才是真正值得留意的地方。

## 官方列的三项能力

- **世界模拟**：生成逼真的场景，从不同视角一致地渲染；从物理预测到长时模拟。
- **精准控制与交互**：设定场景运行规则；用键盘、鼠标或自然语言控制角色；在画面里拖动物体来画出它的运动轨迹。
- **真机验证的机器人能力**：适配机器人的 SeedWorld 作为交互式模拟器，在其中用强化学习训练的 VLA 策略在真实机器人上成功率更高。

## 四个演示，看懂它想干什么

| 演示 | 画面 |
|---|---|
| 3D 布局变 4D 世界 | 输入可以是图片、视频、草图或 3D 形体。给一个 3D 布局加运动轨迹，就能把多个静态场景串成随时间展开的 4D 世界——官方例子是一个男孩跨过画框，走进一幅又一幅名画 |
| 新视角与子弹时间 | 给一段视频和一条相机轨迹，模型能渲染出原素材里根本没有的视角；另一种模式把某一瞬间冻结，相机继续移动 |
| 键盘加一句话 | 同一次连续交互里，先用键鼠让角色走过桌面，再用一句文字指令让它抓住茶包线爬上杯沿 |
| 物理、记忆与音频 | 重力、惯性、碰撞自己推演（球落在蹦床上，网面下陷回弹）；离开画面的物体在镜头回来时仍在原来的位置；环境声、人物对白、口型与音乐同时生成 |

页面里还有个餐桌多说话人切换的演示，以及三扇门分别通往黄金山林、雪山村落、红枫庭院的世界：镜头来回穿梭，每扇门后面的景色都和第一次见到时一致。

## 五项基准成绩

SeedWorld 1.0 Preview 在五个公开基准上宣称第一。下表的数字都是厂商自报，官方注明「数据截至 2026 年 12 月 15 日」，按各基准原本单位记分，还没有独立榜单复核。

| 基准 | 测什么 | SeedWorld 1.0 Preview | 此前最佳 |
|---|---|---|---|
| WBench | 交互式导航 | 87.64 | 85.68（MiracleVision-World） |
| Camera Movement | 镜头控制 | 1612 | 1434（Atlas） |
| Physics-IQ Verified | 物理预测 | 61.00 | 55.10（Cosmos3-Super） |
| AV-Phys Bench | 视听物理 | 82.46% | 63.43%（Seedance 2.5） |
| SANA-WM-Bench | 长时程模拟 | 83.01 | 81.86（LingBot-World） |

![SeedWorld 1.0 Preview 五项基准对比图](../../../assets/images/blog/seedworld-1-0-preview-2.png)

*SeedWorld 发布稿里的官方基准图，成绩均为厂商自报，数据截至 2026-12-15。*

机器人那边，Seed 用 SeedWorld 给 VLA 策略积累多步交互轨迹：策略选完动作，SeedWorld 预测环境会怎么变，策略再据此决定下一步。官方柱状图里，真机任务成功率随强化学习算力从 1× 扩到 64× 一路往上，起点虚线（starting policy）大约 42%，64× 时接近 71%。

## 坑在哪：没有 API、没有价格、没有权重

这是发布稿没有回避的现实：**SeedWorld 1.0 Preview 只对受邀企业合作伙伴开放**，候选名单在模型页 seed.bytedance.com/seedworld。整篇发布稿没有 API、没有价格、也没有开源权重。

第三方模型目录给出了官方博客里没有的细节：火山引擎 Ark 上的模型 ID `doubao-seed-world-1-0-preview-261215`、720p 16:9 / 24fps 输出、单次会话上限 60 秒、SDK 叫 `arkruntime` 和 `@volcengine/seed-world`、需要企业白名单。这些在 Seed 或火山引擎正式公布之前只能算未证实。

对今天就想调 API 的人来说，现在没有可调的东西。2026-12-30 查 Poixe 的 `/v1/models`，没有 SeedWorld 也没有 Seedance 视频模型 ID，字节系的条目是 `doubao-seed-1-6` 这类对话模型，另有 `nano-banana`、`nano-banana-pro` 等图片模型。Seed 的视频世界模型目前还只是演示视频的故事，不是 API 的故事。

## 为什么值得关注

多数生成视频给你一段剪好的片子；SeedWorld 是让人进去改的，而且空间布局、物体运动、相机、事件逻辑被拆成可以分别调用的部件。更有意思的是机器人那半：拿世界模型当真机的训练模拟器，而不是拿来生成更漂亮的画面。

如果受邀预览以后变成付费 API，它会和按秒计费的视频生成模型落在同一个价位区间。在那之前，「SeedWorld 多少钱」的诚实答案是：预览圈外没人知道。

## 参考来源

- 字节 Seed — [World Model SeedWorld Launch](https://seed.bytedance.com/en/blog/world-model-seedworld-launch)（2026-12-29，官方配图与基准图取自该文）
- 字节 Seed — [SeedWorld 模型页与候补名单](https://seed.bytedance.com/seedworld)
- Poixe — [模型列表](https://api.poixe.com/v1/models)（2026-12-30 查询）、[价格页](https://poixe.com/pricing)
